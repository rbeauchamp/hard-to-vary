#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH='' cd -- "$SCRIPT_DIR/.." && pwd)"
LOCAL_BIN="$REPO_ROOT/.lake/build/bin/hard-to-vary"

if [ -x "$LOCAL_BIN" ]; then
  exec "$LOCAL_BIN" "$@"
fi

if command -v hard-to-vary >/dev/null 2>&1; then
  exec hard-to-vary "$@"
fi

VERSION="$(sed -n 's/^[[:space:]]*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$REPO_ROOT/plugin.json" | head -n 1)"
if [ -z "$VERSION" ]; then
  echo "hard-to-vary: unable to read version from $REPO_ROOT/plugin.json" >&2
  exit 1
fi

OS="$(uname -s)"
ARCH="$(uname -m)"
TARGET=""
if [ "$OS" = "Linux" ] && [ "$ARCH" = "x86_64" ]; then
  TARGET="linux-x86_64"
elif [ "$OS" = "Darwin" ] && [ "$ARCH" = "arm64" ]; then
  TARGET="darwin-arm64"
fi

CACHE_BASE="${XDG_CACHE_HOME:-$HOME/.cache}/hard-to-vary/v$VERSION"
CACHED_BIN="$CACHE_BASE/hard-to-vary"
if [ -x "$CACHED_BIN" ]; then
  exec "$CACHED_BIN" "$@"
fi

if [ -n "$TARGET" ] && [ -f "$REPO_ROOT/scripts/release-checksums.txt" ] && command -v curl >/dev/null 2>&1; then
  ASSET="hard-to-vary-v$VERSION-$TARGET.tar.gz"
  EXPECTED_SHA="$(awk -v a="$ASSET" '$2 == a { print $1; exit }' "$REPO_ROOT/scripts/release-checksums.txt")"
  if [ -n "$EXPECTED_SHA" ]; then
    TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/hard-to-vary.XXXXXX")"
    trap 'rm -rf -- "$TMP_DIR"' EXIT HUP INT TERM
    URL="https://github.com/rbeauchamp/hard-to-vary/releases/download/v$VERSION/$ASSET"
    if curl -sSfL --proto '=https' --tlsv1.2 -o "$TMP_DIR/$ASSET" "$URL"; then
      if command -v sha256sum >/dev/null 2>&1; then
        printf '%s  %s\n' "$EXPECTED_SHA" "$TMP_DIR/$ASSET" | sha256sum -c - >/dev/null
      else
        printf '%s  %s\n' "$EXPECTED_SHA" "$TMP_DIR/$ASSET" | shasum -a 256 -c - >/dev/null
      fi
      tar -xzf "$TMP_DIR/$ASSET" -C "$TMP_DIR"
      if [ -f "$TMP_DIR/hard-to-vary" ]; then
        mkdir -p "$CACHE_BASE"
        cp "$TMP_DIR/hard-to-vary" "$CACHED_BIN.tmp.$$"
        chmod 0755 "$CACHED_BIN.tmp.$$"
        mv "$CACHED_BIN.tmp.$$" "$CACHED_BIN"
        rm -rf -- "$TMP_DIR"
        trap - EXIT HUP INT TERM
        exec "$CACHED_BIN" "$@"
      fi
    fi
  fi
fi

if [ -f "$REPO_ROOT/lakefile.toml" ] && command -v lake >/dev/null 2>&1; then
  (cd "$REPO_ROOT" && lake build --wfail hard-to-vary) >&2
  if [ -x "$LOCAL_BIN" ]; then
    exec "$LOCAL_BIN" "$@"
  fi
fi

echo "hard-to-vary: no native binary found. Install Lean 4 (elan) and run 'lake build hard-to-vary' in $REPO_ROOT, or install a signed release from https://github.com/rbeauchamp/hard-to-vary/releases." >&2
exit 1
