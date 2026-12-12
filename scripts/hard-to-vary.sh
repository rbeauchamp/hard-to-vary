#!/bin/sh
set -eu

if [ "${_HARD_TO_VARY_VERSION_PROBE:-0}" = "1" ]; then
  exit 1
fi

SCRIPT_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH='' cd -- "$SCRIPT_DIR/.." && pwd)"
LOCAL_BIN="$REPO_ROOT/.lake/build/bin/hard-to-vary"
PLUGIN_MANIFEST="$REPO_ROOT/plugin.json"

if [ ! -f "$PLUGIN_MANIFEST" ] || [ ! -r "$PLUGIN_MANIFEST" ]; then
  echo "hard-to-vary: unable to read valid SemVer version from $PLUGIN_MANIFEST" >&2
  exit 1
fi
VERSION="$(sed -n 's/^[[:space:]]*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' < "$PLUGIN_MANIFEST" | head -n 1)"
if ! printf '%s\n' "$VERSION" | grep -Eq '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'; then
  echo "hard-to-vary: unable to read valid SemVer version from $PLUGIN_MANIFEST" >&2
  exit 1
fi

NL='
'

binary_matches_version() {
  candidate="$1"
  expected_ver="$2"
  if ! ver_out="$(_HARD_TO_VARY_VERSION_PROBE=1 "$candidate" --version </dev/null 2>/dev/null)"; then
    return 1
  fi
  case "$ver_out" in
    *"$NL"*)
      return 1
      ;;
    "hard-to-vary $expected_ver ("*)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

if [ ! -L "$LOCAL_BIN" ] && [ -f "$LOCAL_BIN" ] && [ -x "$LOCAL_BIN" ]; then
  if binary_matches_version "$LOCAL_BIN" "$VERSION"; then
    exec "$LOCAL_BIN" "$@"
  fi
  echo "hard-to-vary: ignoring local binary $LOCAL_BIN (does not match version $VERSION); falling back" >&2
fi

if PATH_BIN="$(command -v hard-to-vary 2>/dev/null)" && [ -n "$PATH_BIN" ]; then
  case "$PATH_BIN" in
    /*) ;;
    *) PATH_BIN="$PWD/$PATH_BIN" ;;
  esac
  if [ "$PATH_BIN" != "$LOCAL_BIN" ] && [ -f "$PATH_BIN" ] && [ -x "$PATH_BIN" ]; then
    if binary_matches_version "$PATH_BIN" "$VERSION"; then
      exec "$PATH_BIN" "$@"
    fi
    echo "hard-to-vary: ignoring PATH binary $PATH_BIN (does not match version $VERSION); falling back" >&2
  fi
fi

OS="$(uname -s)"
ARCH="$(uname -m)"
TARGET=""
if [ "$OS" = "Linux" ] && [ "$ARCH" = "x86_64" ]; then
  TARGET="linux-x86_64"
elif [ "$OS" = "Darwin" ] && [ "$ARCH" = "arm64" ]; then
  TARGET="darwin-arm64"
fi

if [ -n "${XDG_CACHE_HOME:-}" ]; then
  CACHE_ROOT="$XDG_CACHE_HOME"
elif [ -n "${HOME:-}" ]; then
  CACHE_ROOT="$HOME/.cache"
else
  echo "hard-to-vary: neither XDG_CACHE_HOME nor HOME is set" >&2
  exit 1
fi
case "$CACHE_ROOT" in
  /*) ;;
  *) CACHE_ROOT="$PWD/$CACHE_ROOT" ;;
esac
CACHE_APP_DIR="$CACHE_ROOT/hard-to-vary"
CACHE_BASE="$CACHE_APP_DIR/v$VERSION"
CACHED_BIN="$CACHE_BASE/hard-to-vary"

if [ -L "$CACHE_APP_DIR" ] || [ -L "$CACHE_BASE" ]; then
  echo "hard-to-vary: refusing symlink cache directory: $CACHE_BASE" >&2
  exit 1
fi
if [ -L "$CACHED_BIN" ] || { [ -e "$CACHED_BIN" ] && [ ! -f "$CACHED_BIN" ]; }; then
  echo "hard-to-vary: refusing unsafe cache target: $CACHED_BIN" >&2
  exit 1
fi
if [ ! -L "$CACHED_BIN" ] && [ -f "$CACHED_BIN" ] && [ -x "$CACHED_BIN" ]; then
  if binary_matches_version "$CACHED_BIN" "$VERSION"; then
    exec "$CACHED_BIN" "$@"
  fi
  echo "hard-to-vary: ignoring cached binary $CACHED_BIN (does not match version $VERSION); falling back" >&2
fi

TMP_DIR=""
CACHED_TMP=""

cleanup() {
  if [ -n "$CACHED_TMP" ]; then
    rm -f -- "$CACHED_TMP"
    CACHED_TMP=""
  fi
  if [ -n "$TMP_DIR" ]; then
    rm -rf -- "$TMP_DIR"
    TMP_DIR=""
  fi
}

extract_sha256() {
  checksum_file="$1"
  asset_name="$2"
  awk -v a="$asset_name" '
    NF == 2 && $2 == a {
      count++
      sha = $1
    }
    END {
      if (count == 1) {
        print sha
      } else {
        exit 1
      }
    }
  ' < "$checksum_file"
}

verify_sha256() {
  expected_sha="$1"
  work_dir="$2"
  file_name="$3"
  if command -v sha256sum >/dev/null 2>&1; then
    (cd -- "$work_dir" && printf '%s  %s\n' "$expected_sha" "$file_name" | sha256sum -c - >/dev/null)
  elif command -v shasum >/dev/null 2>&1; then
    (cd -- "$work_dir" && printf '%s  %s\n' "$expected_sha" "$file_name" | shasum -a 256 -c - >/dev/null)
  else
    echo "hard-to-vary: neither sha256sum nor shasum is available to verify $file_name" >&2
    return 1
  fi
}

is_installed_plugin_dir() {
  case "$1" in
    */.gemini/config/plugins/*|*/.gemini/antigravity/plugins/*|*/.gemini/plugins/*|*/.agents/plugins/*|*/.agent/plugins/*|*/_agents/plugins/*|*/_agent/plugins/*)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

if [ -n "$TARGET" ]; then
  ASSET="hard-to-vary-v$VERSION-$TARGET.tar.gz"
  RELEASE_BASE_URL="https://github.com/rbeauchamp/hard-to-vary/releases/download/v$VERSION"
  ASSET_URL="$RELEASE_BASE_URL/$ASSET"
  SUMS_URL="$RELEASE_BASE_URL/SHA256SUMS.txt"
  PINNED_CHECKSUMS="$REPO_ROOT/scripts/release-checksums.txt"
  EXPECTED_SHA=""
  CHECKSUM_SOURCE=""
  HAVE_TARBALL=0

  TMP_ROOT="${TMPDIR:-/tmp}"
  case "$TMP_ROOT" in
    /*) ;;
    *) TMP_ROOT="$PWD/$TMP_ROOT" ;;
  esac

  if [ -e "$PINNED_CHECKSUMS" ] || [ -L "$PINNED_CHECKSUMS" ]; then
    if [ ! -f "$PINNED_CHECKSUMS" ] || [ ! -r "$PINNED_CHECKSUMS" ]; then
      echo "hard-to-vary: unreadable checksum file: $PINNED_CHECKSUMS" >&2
      exit 1
    fi
    CHECKSUM_SOURCE="$PINNED_CHECKSUMS"
    if ! EXPECTED_SHA="$(extract_sha256 "$PINNED_CHECKSUMS" "$ASSET")"; then
      echo "hard-to-vary: missing or ambiguous SHA-256 entry for $ASSET in $CHECKSUM_SOURCE" >&2
      exit 1
    fi
    if ! printf '%s\n' "$EXPECTED_SHA" | grep -Eq '^[0-9a-fA-F]{64}$'; then
      echo "hard-to-vary: invalid SHA-256 digest for $ASSET in $CHECKSUM_SOURCE" >&2
      exit 1
    fi
    if ! command -v curl >/dev/null 2>&1; then
      echo "hard-to-vary: curl is required to download verified release $ASSET" >&2
      exit 1
    fi
    trap cleanup EXIT
    trap 'cleanup; exit 129' HUP
    trap 'cleanup; exit 130' INT
    trap 'cleanup; exit 143' TERM
    TMP_DIR="$(mktemp -d -- "$TMP_ROOT/hard-to-vary.XXXXXX")"
    if ! curl -sSfL --proto '=https' --tlsv1.2 --connect-timeout 15 --retry 2 --retry-delay 2 -o "$TMP_DIR/$ASSET" "$ASSET_URL"; then
      echo "hard-to-vary: failed to download release archive $ASSET_URL" >&2
      exit 1
    fi
    HAVE_TARBALL=1
  elif command -v curl >/dev/null 2>&1; then
    trap cleanup EXIT
    trap 'cleanup; exit 129' HUP
    trap 'cleanup; exit 130' INT
    trap 'cleanup; exit 143' TERM
    TMP_DIR="$(mktemp -d -- "$TMP_ROOT/hard-to-vary.XXXXXX")"
    if curl -sSfL --proto '=https' --tlsv1.2 --connect-timeout 15 --retry 2 --retry-delay 2 -o "$TMP_DIR/SHA256SUMS.txt" "$SUMS_URL"; then
      CHECKSUM_SOURCE="$SUMS_URL"
      if ! EXPECTED_SHA="$(extract_sha256 "$TMP_DIR/SHA256SUMS.txt" "$ASSET")"; then
        echo "hard-to-vary: missing or ambiguous SHA-256 entry for $ASSET in $CHECKSUM_SOURCE" >&2
        exit 1
      fi
      if ! printf '%s\n' "$EXPECTED_SHA" | grep -Eq '^[0-9a-fA-F]{64}$'; then
        echo "hard-to-vary: invalid SHA-256 digest for $ASSET in $CHECKSUM_SOURCE" >&2
        exit 1
      fi
      if ! curl -sSfL --proto '=https' --tlsv1.2 --connect-timeout 15 --retry 2 --retry-delay 2 -o "$TMP_DIR/$ASSET" "$ASSET_URL"; then
        echo "hard-to-vary: failed to download release archive $ASSET_URL" >&2
        exit 1
      fi
      HAVE_TARBALL=1
    else
      cleanup
      trap - EXIT HUP INT TERM
    fi
  fi

  if [ "$HAVE_TARBALL" = "1" ]; then
    if ! verify_sha256 "$EXPECTED_SHA" "$TMP_DIR" "$ASSET"; then
      echo "hard-to-vary: SHA-256 verification failed for $ASSET (source: $CHECKSUM_SOURCE)" >&2
      exit 1
    fi
    if command -v gh >/dev/null 2>&1 && gh attestation --help >/dev/null 2>&1 && gh auth status --hostname github.com >/dev/null 2>&1; then
      if ! gh attestation verify "$TMP_DIR/$ASSET" \
        --hostname github.com \
        --repo rbeauchamp/hard-to-vary \
        --signer-workflow "rbeauchamp/hard-to-vary/.github/workflows/release.yml" \
        --source-ref "refs/tags/v$VERSION" \
        --deny-self-hosted-runners >/dev/null; then
        echo "hard-to-vary: SLSA build provenance attestation failed for $ASSET" >&2
        exit 1
      fi
    fi
    mkdir -p -- "$TMP_DIR/extract"
    tar -xzf "$TMP_DIR/$ASSET" -C "$TMP_DIR/extract"
    if [ -L "$TMP_DIR/extract/hard-to-vary" ] || [ ! -f "$TMP_DIR/extract/hard-to-vary" ]; then
      echo "hard-to-vary: release archive $ASSET does not contain a regular hard-to-vary binary" >&2
      exit 1
    fi
    if [ -L "$CACHE_APP_DIR" ] || [ -L "$CACHE_BASE" ]; then
      echo "hard-to-vary: refusing symlink cache directory: $CACHE_BASE" >&2
      exit 1
    fi
    mkdir -p -- "$CACHE_BASE"
    if [ -L "$CACHE_APP_DIR" ] || [ -L "$CACHE_BASE" ] || [ ! -d "$CACHE_BASE" ]; then
      echo "hard-to-vary: invalid cache directory: $CACHE_BASE" >&2
      exit 1
    fi
    if [ -L "$CACHED_BIN" ] || { [ -e "$CACHED_BIN" ] && [ ! -f "$CACHED_BIN" ]; }; then
      echo "hard-to-vary: refusing unsafe cache target: $CACHED_BIN" >&2
      exit 1
    fi
    CACHED_TMP="$(mktemp -- "$CACHE_BASE/hard-to-vary.tmp.XXXXXX")"
    cp -- "$TMP_DIR/extract/hard-to-vary" "$CACHED_TMP"
    chmod -- 0755 "$CACHED_TMP"
    if ! binary_matches_version "$CACHED_TMP" "$VERSION"; then
      echo "hard-to-vary: downloaded release binary does not match version $VERSION" >&2
      exit 1
    fi
    if [ -L "$CACHED_BIN" ] || { [ -e "$CACHED_BIN" ] && [ ! -f "$CACHED_BIN" ]; }; then
      echo "hard-to-vary: refusing unsafe cache target: $CACHED_BIN" >&2
      exit 1
    fi
    mv -f -- "$CACHED_TMP" "$CACHED_BIN"
    CACHED_TMP=""
    cleanup
    trap - EXIT HUP INT TERM
    if [ -L "$CACHED_BIN" ] || [ ! -f "$CACHED_BIN" ] || [ ! -x "$CACHED_BIN" ]; then
      echo "hard-to-vary: cached binary is not an executable regular file: $CACHED_BIN" >&2
      exit 1
    fi
    exec "$CACHED_BIN" "$@"
  fi
fi

if [ -f "$REPO_ROOT/lakefile.toml" ] && command -v lake >/dev/null 2>&1; then
  if is_installed_plugin_dir "$REPO_ROOT" && [ "${HARD_TO_VARY_ALLOW_PLUGIN_BUILD:-0}" != "1" ]; then
    echo "hard-to-vary: prebuilt release binary could not be downloaded and automatic 'lake build' is disabled inside installed plugin directory $REPO_ROOT (set HARD_TO_VARY_ALLOW_PLUGIN_BUILD=1 to override)." >&2
    exit 1
  fi
  (cd -- "$REPO_ROOT" && lake build --wfail hard-to-vary) >&2
  if [ ! -L "$LOCAL_BIN" ] && [ -f "$LOCAL_BIN" ] && [ -x "$LOCAL_BIN" ]; then
    if binary_matches_version "$LOCAL_BIN" "$VERSION"; then
      exec "$LOCAL_BIN" "$@"
    fi
    echo "hard-to-vary: built binary $LOCAL_BIN does not match version $VERSION" >&2
    exit 1
  fi
fi

echo "hard-to-vary: no native binary found. Ensure HTTPS access to https://github.com/rbeauchamp/hard-to-vary/releases/tag/v$VERSION (with curl and sha256sum/shasum), install a signed release binary on PATH, or build from a source checkout with Lean 4 ('lake build --wfail hard-to-vary')." >&2
exit 1
