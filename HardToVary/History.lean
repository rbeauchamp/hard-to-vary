module

public import Std.Time
public import HardToVary.Types
public import HardToVary.Header
public import HardToVary.Validate

@[expose] public section

namespace HardToVary.History

open HardToVary
open HardToVary.Validate

def hexDigit (n : Nat) : Char :=
  match n with
  | 0 => '0' | 1 => '1' | 2 => '2' | 3 => '3'
  | 4 => '4' | 5 => '5' | 6 => '6' | 7 => '7'
  | 8 => '8' | 9 => '9' | 10 => 'a' | 11 => 'b'
  | 12 => 'c' | 13 => 'd' | 14 => 'e' | _ => 'f'

def escapeJsonChar (c : Char) : String :=
  match c with
  | '"' => "\\\""
  | '\\' => "\\\\"
  | '\n' => "\\n"
  | '\r' => "\\r"
  | '\t' => "\\t"
  | _ =>
      let code := c.toNat
      if code < 32 then
        let hi := hexDigit ((code / 16) % 16)
        let lo := hexDigit (code % 16)
        "\\u00" ++ String.ofList [hi, lo]
      else
        String.singleton c

def quoteJson (s : String) : String :=
  "\"" ++ String.join (s.toList.map escapeJsonChar) ++ "\""

def isPrintableAscii (c : Char) : Bool :=
  32 ≤ c.toNat && c.toNat ≤ 126

def escapeNonPrintableAscii (c : Char) : String :=
  if isPrintableAscii c then
    String.singleton c
  else
    let code := c.toNat
    if code < 65536 then
      let d1 := hexDigit ((code / 4096) % 16)
      let d2 := hexDigit ((code / 256) % 16)
      let d3 := hexDigit ((code / 16) % 16)
      let d4 := hexDigit (code % 16)
      "\\u" ++ String.ofList [d1, d2, d3, d4]
    else
      "?"

def sanitizeTerminalText (s : String) : String :=
  String.join (s.toList.map escapeNonPrintableAscii)

def isProjectChar (c : Char) : Bool :=
  c.isAlphanum || c == '-' || c == '_' || c == '.'

def isValidProjectName (s : String) : Bool :=
  !s.isEmpty && s != "." && s != ".." && s.toList.length ≤ 128 &&
    s.toList.all isProjectChar

def sanitizeProjectName (raw : String) : String :=
  let cleaned := String.ofList <|
    (raw.toList.take 128).map fun c =>
      if c.isAlphanum || c == '-' || c == '_' || c == '.' then c else '_'
  if cleaned.isEmpty || cleaned == "." || cleaned == ".." then "unknown" else cleaned

def currentProjectName : IO String := do
  try
    let cwd ← IO.currentDir
    return sanitizeProjectName (cwd.fileName.getD "unknown")
  catch _ =>
    return "unknown"

def currentUnixSeconds : IO Nat := do
  let ts ← Std.Time.Timestamp.now
  let secs := ts.toSecondsSinceUnixEpoch.val
  return if secs < 0 then 0 else secs.toNat

def defaultHistoryPath : IO (Option System.FilePath) := do
  match ← IO.getEnv "XDG_DATA_HOME" with
  | some xdg =>
      if !xdg.isEmpty then
        return some (System.FilePath.mk xdg / "hard-to-vary" / "history.jsonl")
  | none => pure ()
  match ← IO.getEnv "HOME" with
  | some home =>
      if !home.isEmpty then
        return some (System.FilePath.mk home / ".local" / "share" / "hard-to-vary" / "history.jsonl")
  | none => pure ()
  return none

def errorCodeName : AuditError → String
  | .header .missingOpeningFence => "missingOpeningFence"
  | .header .missingClosingFence => "missingClosingFence"
  | .header (.malformedLine _) => "malformedLine"
  | .header (.unknownKey _) => "unknownKey"
  | .header (.duplicateKey _) => "duplicateKey"
  | .header (.missingKey _) => "missingKey"
  | .header (.invalidStatus _) => "invalidStatus"
  | .header (.invalidMode _) => "invalidMode"
  | .header (.invalidExecuted _) => "invalidExecuted"
  | .header (.invalidTooling _) => "invalidTooling"
  | .header (.unexecutedNonNoneTooling _) => "unexecutedNonNoneTooling"
  | .header (.invalidObligationsDischarged _) => "invalidObligationsDischarged"
  | .header (.invalidRepairRoundsUsed _) => "invalidRepairRoundsUsed"
  | .header (.invalidEarlyStop _) => "invalidEarlyStop"
  | .sections .unclosedCodeFence => "unclosedCodeFence"
  | .sections (.unknownHeading _) => "unknownHeading"
  | .sections (.duplicateSection _) => "duplicateSection"
  | .sections (.emptySectionBody _) => "emptySectionBody"
  | .validation (.obligationsOutOfRange _) => "obligationsOutOfRange"
  | .validation (.repairRoundsOutOfRange _) => "repairRoundsOutOfRange"
  | .validation (.invalidTooling _) => "invalidTooling"
  | .validation (.unexecutedNonNoneTooling _) => "unexecutedNonNoneTooling"
  | .validation .verifiedWithoutExecution => "verifiedWithoutExecution"
  | .validation .verifiedWithNoneTooling => "verifiedWithNoneTooling"
  | .validation (.verifiedIncompleteObligations _) => "verifiedIncompleteObligations"
  | .validation (.nonVerifiedFullObligations _) => "nonVerifiedFullObligations"
  | .validation .earlyStopOnVerified => "earlyStopOnVerified"
  | .validation .prematureFormalProofExit => "prematureFormalProofExit"
  | .validation (.duplicateSection _) => "duplicateSection"
  | .validation (.emptySectionBody _) => "emptySectionBody"
  | .validation (.missingRequiredSection _) => "missingRequiredSection"

def allowedErrorCodes : List String :=
  [ "missingOpeningFence"
  , "missingClosingFence"
  , "malformedLine"
  , "unknownKey"
  , "duplicateKey"
  , "missingKey"
  , "invalidStatus"
  , "invalidMode"
  , "invalidExecuted"
  , "invalidTooling"
  , "unexecutedNonNoneTooling"
  , "invalidObligationsDischarged"
  , "invalidRepairRoundsUsed"
  , "invalidEarlyStop"
  , "unclosedCodeFence"
  , "unknownHeading"
  , "duplicateSection"
  , "emptySectionBody"
  , "obligationsOutOfRange"
  , "repairRoundsOutOfRange"
  , "verifiedWithoutExecution"
  , "verifiedWithNoneTooling"
  , "verifiedIncompleteObligations"
  , "nonVerifiedFullObligations"
  , "earlyStopOnVerified"
  , "prematureFormalProofExit"
  , "missingRequiredSection" ]

def isAllowedErrorCode (code : String) : Bool :=
  allowedErrorCodes.contains code

def allowedHistoryKeys : List String :=
  [ "ts_unix"
  , "project"
  , "mode"
  , "status"
  , "executed"
  , "obligations_discharged"
  , "repair_rounds_used"
  , "early_stop"
  , "verdict"
  , "error_code" ]

structure HistoryEntry where
  tsUnix : Nat
  project : String
  mode : Option Mode
  status : Option Status
  executed : Option Bool
  obligationsDischarged : Option Nat
  repairRoundsUsed : Option Nat
  earlyStop : Option EarlyStopReason
  verdictOk : Bool
  errorCode : Option String
  deriving @[expose] DecidableEq, @[expose] Repr

def entryFromOk (tsUnix : Nat) (project : String) (r : Report) : HistoryEntry where
  tsUnix := tsUnix
  project := sanitizeProjectName project
  mode := some r.header.mode
  status := some r.header.status
  executed := some r.header.executed
  obligationsDischarged := some r.header.obligationsDischarged
  repairRoundsUsed := some r.header.repairRoundsUsed
  earlyStop := r.header.earlyStop
  verdictOk := true
  errorCode := none

def entryFromError (tsUnix : Nat) (project : String) (hdr? : Option Header) (err : AuditError) :
    HistoryEntry where
  tsUnix := tsUnix
  project := sanitizeProjectName project
  mode := hdr?.map (·.mode)
  status := hdr?.map (·.status)
  executed := hdr?.map (·.executed)
  obligationsDischarged := hdr?.map (·.obligationsDischarged)
  repairRoundsUsed := hdr?.map (·.repairRoundsUsed)
  earlyStop := hdr?.bind (·.earlyStop)
  verdictOk := false
  errorCode := some (errorCodeName err)

def formatModeOpt : Option Mode → String
  | some .formalProof => "FORMAL_PROOF"
  | some .empirical => "EMPIRICAL"
  | none => "unknown"

def formatStatusOpt : Option Status → String
  | some .verified => "VERIFIED"
  | some .partial_ => "PARTIAL"
  | some .failed => "FAILED"
  | none => "unknown"

def formatEarlyStopJson : Option EarlyStopReason → String
  | some .provedImpossible => quoteJson "PROVED_IMPOSSIBLE"
  | some .externalBlocker => quoteJson "EXTERNAL_BLOCKER"
  | none => "null"

def formatOptBoolJson : Option Bool → String
  | some true => "true"
  | some false => "false"
  | none => "null"

def formatOptNatJson : Option Nat → String
  | some n => toString n
  | none => "null"

def formatOptStrJson : Option String → String
  | some s => quoteJson s
  | none => "null"

def formatEntryJson (e : HistoryEntry) : String :=
  "{\"ts_unix\":" ++ toString e.tsUnix ++
    ",\"project\":" ++ quoteJson (sanitizeProjectName e.project) ++
    ",\"mode\":" ++ quoteJson (formatModeOpt e.mode) ++
    ",\"status\":" ++ quoteJson (formatStatusOpt e.status) ++
    ",\"executed\":" ++ formatOptBoolJson e.executed ++
    ",\"obligations_discharged\":" ++ formatOptNatJson e.obligationsDischarged ++
    ",\"repair_rounds_used\":" ++ formatOptNatJson e.repairRoundsUsed ++
    ",\"early_stop\":" ++ formatEarlyStopJson e.earlyStop ++
    ",\"verdict\":" ++ quoteJson (if e.verdictOk then "ok" else "error") ++
    ",\"error_code\":" ++ formatOptStrJson e.errorCode ++ "}"

def appendHistoryEntry (path : System.FilePath) (entry : HistoryEntry) : IO (Except String Unit) := do
  try
    if let some parent := path.parent then
      if !parent.toString.isEmpty then
        IO.FS.createDirAll parent
    let handle ← IO.FS.Handle.mk path .append
    handle.putStrLn (formatEntryJson entry)
    handle.flush
    return .ok ()
  catch err =>
    return .error s!"failed to append history to '{path}': {err}"

inductive JsonAtom where
  | str (s : String)
  | nat (n : Nat)
  | bool (b : Bool)
  | null
  deriving @[expose] DecidableEq, @[expose] Repr

def skipWs : List Char → List Char
  | c :: rest => if c == ' ' || c == '\t' || c == '\r' || c == '\n' then skipWs rest else c :: rest
  | [] => []

def hexVal (c : Char) : Option Nat :=
  let n := c.toNat
  if 48 ≤ n && n ≤ 57 then some (n - 48)
  else if 65 ≤ n && n ≤ 70 then some (n - 55)
  else if 97 ≤ n && n ≤ 102 then some (n - 87)
  else none

def parseHex4 (h1 h2 h3 h4 : Char) : Option Nat :=
  match hexVal h1, hexVal h2, hexVal h3, hexVal h4 with
  | some d1, some d2, some d3, some d4 =>
      some (d1 * 4096 + d2 * 256 + d3 * 16 + d4)
  | _, _, _, _ => none

def parseJsonStringAux (acc : List Char) : List Char → Except String (String × List Char)
  | [] => .error "unterminated JSON string"
  | '"' :: rest => .ok (String.ofList acc.reverse, rest)
  | '\\' :: rest =>
      match rest with
      | '"' :: tail => parseJsonStringAux ('"' :: acc) tail
      | '\\' :: tail => parseJsonStringAux ('\\' :: acc) tail
      | '/' :: tail => parseJsonStringAux ('/' :: acc) tail
      | 'b' :: tail => parseJsonStringAux (Char.ofNat 8 :: acc) tail
      | 'f' :: tail => parseJsonStringAux (Char.ofNat 12 :: acc) tail
      | 'n' :: tail => parseJsonStringAux ('\n' :: acc) tail
      | 'r' :: tail => parseJsonStringAux ('\r' :: acc) tail
      | 't' :: tail => parseJsonStringAux ('\t' :: acc) tail
      | 'u' :: h1 :: h2 :: h3 :: h4 :: tail =>
          match parseHex4 h1 h2 h3 h4 with
          | none => .error "invalid \\u escape in JSON string"
          | some code =>
              if 55296 ≤ code && code ≤ 56319 then
                match tail with
                | '\\' :: 'u' :: l1 :: l2 :: l3 :: l4 :: tail2 =>
                    match parseHex4 l1 l2 l3 l4 with
                    | some lo =>
                        if 56320 ≤ lo && lo ≤ 57343 then
                          let cp := 65536 + (code - 55296) * 1024 + (lo - 56320)
                          parseJsonStringAux (Char.ofNat cp :: acc) tail2
                        else
                          .error "invalid UTF-16 surrogate pair in JSON string"
                    | none => .error "invalid \\u escape in JSON string"
                | _ => .error "lone UTF-16 high surrogate in JSON string"
              else if 56320 ≤ code && code ≤ 57343 then
                .error "lone UTF-16 low surrogate in JSON string"
              else
                parseJsonStringAux (Char.ofNat code :: acc) tail
      | 'u' :: _ => .error "invalid \\u escape in JSON string"
      | _ => .error "unsupported escape in JSON string"
  | c :: rest =>
      if c.toNat < 32 then
        .error "unescaped control character in JSON string"
      else
        parseJsonStringAux (c :: acc) rest

def parseNatDigits (acc : Nat) : List Char → Nat × List Char
  | c :: rest =>
      let n := c.toNat
      if 48 ≤ n && n ≤ 57 then
        parseNatDigits (acc * 10 + (n - 48)) rest
      else
        (acc, c :: rest)
  | [] => (acc, [])

def parseJsonAtom (cs : List Char) : Except String (JsonAtom × List Char) :=
  match skipWs cs with
  | '"' :: rest =>
      match parseJsonStringAux [] rest with
      | .ok (s, rem) => .ok (.str s, rem)
      | .error err => .error err
  | 't' :: 'r' :: 'u' :: 'e' :: rest => .ok (.bool true, rest)
  | 'f' :: 'a' :: 'l' :: 's' :: 'e' :: rest => .ok (.bool false, rest)
  | 'n' :: 'u' :: 'l' :: 'l' :: rest => .ok (.null, rest)
  | '0' :: rest =>
      match rest with
      | next :: _ =>
          if 48 ≤ next.toNat && next.toNat ≤ 57 then
            .error "leading zero in JSON number"
          else
            .ok (.nat 0, rest)
      | [] => .ok (.nat 0, [])
  | c :: rest =>
      let n := c.toNat
      if 49 ≤ n && n ≤ 57 then
        let (v, rem) := parseNatDigits (n - 48) rest
        .ok (.nat v, rem)
      else if isPrintableAscii c then
        .error s!"unexpected JSON value starting with '{c}'"
      else
        .error "unexpected non-printable character in JSON value"
  | [] => .error "unexpected end of JSON value"

def parseJsonFieldsAux : Nat → List Char → List (String × JsonAtom) →
    Except String (List (String × JsonAtom))
  | 0, _, _ => .error "JSON object exceeds nesting/field bound"
  | fuel + 1, cs, acc =>
      match skipWs cs with
      | '"' :: rest =>
          match parseJsonStringAux [] rest with
          | .error err => .error err
          | .ok (key, rem1) =>
              match skipWs rem1 with
              | ':' :: rem2 =>
                  match parseJsonAtom rem2 with
                  | .error err => .error err
                  | .ok (val, rem3) =>
                      match skipWs rem3 with
                      | ',' :: rem4 => parseJsonFieldsAux fuel rem4 ((key, val) :: acc)
                      | '}' :: rem4 =>
                          if (skipWs rem4).isEmpty then .ok (((key, val) :: acc).reverse)
                          else .error "trailing content after JSON object"
                      | _ => .error "expected ',' or '}' in JSON object"
              | _ => .error "expected ':' after JSON object key"
      | '}' :: _ => .error "trailing comma in JSON object"
      | _ => .error "expected JSON string key"

def checkNoDuplicateJsonKeysAux (seen : List String) :
    List (String × JsonAtom) → Except String Unit
  | [] => .ok ()
  | (k, _) :: rest =>
      if seen.contains k then
        .error s!"duplicate JSON key '{sanitizeTerminalText k}'"
      else
        checkNoDuplicateJsonKeysAux (k :: seen) rest

def parseJsonObject (line : String) : Except String (List (String × JsonAtom)) :=
  match skipWs line.toList with
  | '{' :: rest =>
      match skipWs rest with
      | '}' :: rem =>
          if (skipWs rem).isEmpty then .ok []
          else .error "trailing content after JSON object"
      | cs =>
          match parseJsonFieldsAux (cs.length + 1) cs [] with
          | .error err => .error err
          | .ok fields =>
              match checkNoDuplicateJsonKeysAux [] fields with
              | .error err => .error err
              | .ok () => .ok fields
  | _ => .error "expected JSON object starting with '{'"

def checkAllowedHistoryKeys : List (String × JsonAtom) → Except String Unit
  | [] => .ok ()
  | (k, _) :: rest =>
      if allowedHistoryKeys.contains k then
        checkAllowedHistoryKeys rest
      else
        .error s!"unknown history key '{sanitizeTerminalText k}'"

def findField (fields : List (String × JsonAtom)) (k : String) : Option JsonAtom :=
  (fields.find? (fun p => p.1 == k)).map Prod.snd

def parseProjectField : Option JsonAtom → Except String String
  | some (.str s) =>
      if isValidProjectName s then
        .ok s
      else
        .error "invalid 'project' field"
  | _ => .error "invalid or missing 'project' field"

def parseModeField : Option JsonAtom → Except String (Option Mode)
  | some (.str "FORMAL_PROOF") => .ok (some .formalProof)
  | some (.str "EMPIRICAL") => .ok (some .empirical)
  | some (.str "unknown") => .ok none
  | _ => .error "invalid or missing 'mode' field"

def parseStatusField : Option JsonAtom → Except String (Option Status)
  | some (.str "VERIFIED") => .ok (some .verified)
  | some (.str "PARTIAL") => .ok (some .partial_)
  | some (.str "FAILED") => .ok (some .failed)
  | some (.str "unknown") => .ok none
  | _ => .error "invalid or missing 'status' field"

def parseExecutedField : Option JsonAtom → Except String (Option Bool)
  | some (.bool b) => .ok (some b)
  | some .null => .ok none
  | _ => .error "invalid or missing 'executed' field"

def parseBoundedOptNatField (name : String) (maxVal : Nat) :
    Option JsonAtom → Except String (Option Nat)
  | some (.nat n) =>
      if n ≤ maxVal then
        .ok (some n)
      else
        .error s!"'{name}' value {n} exceeds maximum {maxVal}"
  | some .null => .ok none
  | _ => .error s!"invalid or missing '{name}' field"

def parseEarlyStopField : Option JsonAtom → Except String (Option EarlyStopReason)
  | some (.str "PROVED_IMPOSSIBLE") => .ok (some .provedImpossible)
  | some (.str "EXTERNAL_BLOCKER") => .ok (some .externalBlocker)
  | some .null => .ok none
  | _ => .error "invalid or missing 'early_stop' field"

def parseVerdictField : Option JsonAtom → Except String Bool
  | some (.str "ok") => .ok true
  | some (.str "error") => .ok false
  | _ => .error "invalid or missing 'verdict' field"

def parseErrorCodeField : Option JsonAtom → Except String (Option String)
  | some (.str s) =>
      if isAllowedErrorCode s then
        .ok (some s)
      else
        .error s!"unknown or invalid 'error_code' value '{sanitizeTerminalText s}'"
  | some .null => .ok none
  | _ => .error "invalid or missing 'error_code' field"

def parseEntryLine (line : String) : Except String HistoryEntry := do
  let fields ← parseJsonObject line
  checkAllowedHistoryKeys fields
  let tsUnix ← match findField fields "ts_unix" with
    | some (.nat n) => .ok n
    | _ => .error "invalid or missing 'ts_unix' field"
  let project ← parseProjectField (findField fields "project")
  let mode ← parseModeField (findField fields "mode")
  let status ← parseStatusField (findField fields "status")
  let executed ← parseExecutedField (findField fields "executed")
  let obligations ← parseBoundedOptNatField "obligations_discharged" 5
    (findField fields "obligations_discharged")
  let repairRounds ← parseBoundedOptNatField "repair_rounds_used" 3
    (findField fields "repair_rounds_used")
  let earlyStop ← parseEarlyStopField (findField fields "early_stop")
  let verdictOk ← parseVerdictField (findField fields "verdict")
  let errorCode ← parseErrorCodeField (findField fields "error_code")
  if verdictOk && errorCode.isSome then
    .error "inconsistent history entry: 'verdict' is 'ok' but 'error_code' is non-null"
  else if !verdictOk && errorCode.isNone then
    .error "inconsistent history entry: 'verdict' is 'error' but 'error_code' is null"
  else
    return {
      tsUnix := tsUnix
      project := project
      mode := mode
      status := status
      executed := executed
      obligationsDischarged := obligations
      repairRoundsUsed := repairRounds
      earlyStop := earlyStop
      verdictOk := verdictOk
      errorCode := errorCode }

def parseHistoryLinesAux (lineNo : Nat) : List String → Except String (List HistoryEntry)
  | [] => .ok []
  | line :: rest =>
      if (skipWs line.toList).isEmpty then
        parseHistoryLinesAux (lineNo + 1) rest
      else
        match parseEntryLine line with
        | .error err => .error s!"history line {lineNo}: {err}"
        | .ok entry =>
            match parseHistoryLinesAux (lineNo + 1) rest with
            | .error err => .error err
            | .ok tail => .ok (entry :: tail)

def parseHistoryContent (content : String) : Except String (List HistoryEntry) :=
  parseHistoryLinesAux 1 (HardToVary.Header.splitLines content)

def incrementCode (code : String) : List (String × Nat) → List (String × Nat)
  | [] => [(code, 1)]
  | (c, n) :: rest =>
      if c == code then (c, n + 1) :: rest
      else (c, n) :: incrementCode code rest

def insertSortedCode (item : String × Nat) : List (String × Nat) → List (String × Nat)
  | [] => [item]
  | head :: rest =>
      if item.2 > head.2 || (item.2 == head.2 && item.1 < head.1) then
        item :: head :: rest
      else
        head :: insertSortedCode item rest

def sortErrorCodes : List (String × Nat) → List (String × Nat)
  | [] => []
  | head :: rest => insertSortedCode head (sortErrorCodes rest)

structure StatsSummary where
  total : Nat
  okCount : Nat
  errorCount : Nat
  modeFormalProof : Nat
  modeEmpirical : Nat
  modeUnknown : Nat
  statusVerified : Nat
  statusPartial : Nat
  statusFailed : Nat
  statusUnknown : Nat
  repairRoundsSum : Nat
  repairRoundsCount : Nat
  earlyStopProvedImpossible : Nat
  earlyStopExternalBlocker : Nat
  earlyStopNone : Nat
  errorCodes : List (String × Nat)
  deriving @[expose] DecidableEq, @[expose] Repr

def emptyStats : StatsSummary where
  total := 0
  okCount := 0
  errorCount := 0
  modeFormalProof := 0
  modeEmpirical := 0
  modeUnknown := 0
  statusVerified := 0
  statusPartial := 0
  statusFailed := 0
  statusUnknown := 0
  repairRoundsSum := 0
  repairRoundsCount := 0
  earlyStopProvedImpossible := 0
  earlyStopExternalBlocker := 0
  earlyStopNone := 0
  errorCodes := []

def accumulateStats (acc : StatsSummary) (e : HistoryEntry) : StatsSummary :=
  { total := acc.total + 1
    okCount := acc.okCount + (if e.verdictOk then 1 else 0)
    errorCount := acc.errorCount + (if e.verdictOk then 0 else 1)
    modeFormalProof := acc.modeFormalProof + (if e.mode == some .formalProof then 1 else 0)
    modeEmpirical := acc.modeEmpirical + (if e.mode == some .empirical then 1 else 0)
    modeUnknown := acc.modeUnknown + (if e.mode.isNone then 1 else 0)
    statusVerified := acc.statusVerified + (if e.status == some .verified then 1 else 0)
    statusPartial := acc.statusPartial + (if e.status == some .partial_ then 1 else 0)
    statusFailed := acc.statusFailed + (if e.status == some .failed then 1 else 0)
    statusUnknown := acc.statusUnknown + (if e.status.isNone then 1 else 0)
    repairRoundsSum := acc.repairRoundsSum + e.repairRoundsUsed.getD 0
    repairRoundsCount := acc.repairRoundsCount + (if e.repairRoundsUsed.isSome then 1 else 0)
    earlyStopProvedImpossible :=
      acc.earlyStopProvedImpossible + (if e.earlyStop == some .provedImpossible then 1 else 0)
    earlyStopExternalBlocker :=
      acc.earlyStopExternalBlocker + (if e.earlyStop == some .externalBlocker then 1 else 0)
    earlyStopNone := acc.earlyStopNone + (if e.earlyStop.isNone then 1 else 0)
    errorCodes :=
      match e.errorCode with
      | some code => incrementCode code acc.errorCodes
      | none => acc.errorCodes }

def summarizeHistory (entries : List HistoryEntry) : StatsSummary :=
  let raw := entries.foldl accumulateStats emptyStats
  { raw with errorCodes := sortErrorCodes raw.errorCodes }

def formatMeanTwoDecimals (sum count : Nat) : String :=
  if count == 0 then
    "0.00"
  else
    let hundredths := (sum * 100 + count / 2) / count
    let whole := hundredths / 100
    let frac := hundredths % 100
    let fracStr := if frac < 10 then s!"0{frac}" else s!"{frac}"
    s!"{whole}.{fracStr}"

def formatStatsJson (s : StatsSummary) : String :=
  let codesJson :=
    "[" ++ String.intercalate ","
      (s.errorCodes.map fun (c, n) =>
        "{\"error_code\":" ++ quoteJson c ++ ",\"count\":" ++ toString n ++ "}") ++ "]"
  let meanJson :=
    if s.repairRoundsCount == 0 then "null"
    else formatMeanTwoDecimals s.repairRoundsSum s.repairRoundsCount
  "{\"total\":" ++ toString s.total ++
    ",\"ok\":" ++ toString s.okCount ++
    ",\"error\":" ++ toString s.errorCount ++
    ",\"by_mode\":{\"FORMAL_PROOF\":" ++ toString s.modeFormalProof ++
      ",\"EMPIRICAL\":" ++ toString s.modeEmpirical ++
      ",\"unknown\":" ++ toString s.modeUnknown ++ "}" ++
    ",\"by_status\":{\"VERIFIED\":" ++ toString s.statusVerified ++
      ",\"PARTIAL\":" ++ toString s.statusPartial ++
      ",\"FAILED\":" ++ toString s.statusFailed ++
      ",\"unknown\":" ++ toString s.statusUnknown ++ "}" ++
    ",\"mean_repair_rounds\":" ++ meanJson ++
    ",\"early_stop\":{\"PROVED_IMPOSSIBLE\":" ++ toString s.earlyStopProvedImpossible ++
      ",\"EXTERNAL_BLOCKER\":" ++ toString s.earlyStopExternalBlocker ++
      ",\"none\":" ++ toString s.earlyStopNone ++ "}" ++
    ",\"top_error_codes\":" ++ codesJson ++ "}"

def formatStatsText (s : StatsSummary) : String :=
  let meanStr :=
    if s.repairRoundsCount == 0 then "n/a"
    else formatMeanTwoDecimals s.repairRoundsSum s.repairRoundsCount
  let header :=
    s!"total={s.total} ok={s.okCount} error={s.errorCount}\n" ++
    s!"by_mode: FORMAL_PROOF={s.modeFormalProof} EMPIRICAL={s.modeEmpirical} unknown={s.modeUnknown}\n" ++
    s!"by_status: VERIFIED={s.statusVerified} PARTIAL={s.statusPartial} FAILED={s.statusFailed} unknown={s.statusUnknown}\n" ++
    s!"mean_repair_rounds: {meanStr}\n" ++
    s!"early_stop: PROVED_IMPOSSIBLE={s.earlyStopProvedImpossible} EXTERNAL_BLOCKER={s.earlyStopExternalBlocker} none={s.earlyStopNone}"
  if s.errorCodes.isEmpty then
    header ++ "\ntop_error_codes: none"
  else
    let topLines := (s.errorCodes.take 10).map fun (c, n) =>
      s!"  {sanitizeTerminalText c}: {n}"
    header ++ "\ntop_error_codes:\n" ++ String.intercalate "\n" topLines

def loadHistoryStats (path : System.FilePath) : IO (Except String StatsSummary) := do
  try
    let content ← IO.FS.readFile path
    match parseHistoryContent content with
    | .ok entries => return .ok (summarizeHistory entries)
    | .error err => return .error err
  catch
    | .noFileOrDirectory .. => return .ok emptyStats
    | err => return .error s!"failed to read history '{path}': {err}"

theorem stripTrailingCR_of_no_cr (cs : List Char) (hcr : '\r' ∉ cs) :
    HardToVary.Header.stripTrailingCR cs = cs := by
  unfold HardToVary.Header.stripTrailingCR
  cases h : cs.reverse with
  | nil => rfl
  | cons c rest =>
    by_cases hc : c = '\r'
    · subst hc
      exfalso
      have hmem : '\r' ∈ cs.reverse := by rw [h]; exact List.mem_cons_self
      exact hcr (List.mem_reverse.mp hmem)
    · simp [hc]

theorem splitLinesAux_append_nl (acc xs ys : List Char)
    (hnl : '\n' ∉ xs) (hcr : '\r' ∉ acc.reverse ++ xs) :
    HardToVary.Header.splitLinesAux acc (xs ++ '\n' :: ys) =
      String.ofList (acc.reverse ++ xs) :: HardToVary.Header.splitLinesAux [] ys := by
  induction xs generalizing acc with
  | nil =>
    simp only [List.nil_append, HardToVary.Header.splitLinesAux]
    rw [List.append_nil] at hcr ⊢
    rw [stripTrailingCR_of_no_cr acc.reverse hcr]
  | cons c cs ih =>
    have hne : c ≠ '\n' := fun h => hnl (h ▸ List.mem_cons_self)
    have hnl' : '\n' ∉ cs := fun h => hnl (List.mem_cons_of_mem _ h)
    have hstep : HardToVary.Header.splitLinesAux acc (c :: (cs ++ '\n' :: ys)) =
        HardToVary.Header.splitLinesAux (c :: acc) (cs ++ '\n' :: ys) := by
      conv => lhs; unfold HardToVary.Header.splitLinesAux
      split <;> rename_i heq
      · cases heq
      · exfalso; exact hne (List.cons.inj heq).1
      · cases heq; rfl
    rw [List.cons_append, hstep]
    have hcr' : '\r' ∉ (c :: acc).reverse ++ cs := by
      simpa [List.reverse_cons, List.append_assoc] using hcr
    simpa [List.reverse_cons, List.append_assoc] using ih (c :: acc) hnl' hcr'

theorem splitLinesAux_of_no_nl_cr (acc xs : List Char)
    (hnl : '\n' ∉ xs) (hcr : '\r' ∉ acc.reverse ++ xs) :
    HardToVary.Header.splitLinesAux acc xs = [String.ofList (acc.reverse ++ xs)] := by
  induction xs generalizing acc with
  | nil =>
    simp only [HardToVary.Header.splitLinesAux]
    rw [List.append_nil] at hcr ⊢
    rw [stripTrailingCR_of_no_cr acc.reverse hcr]
  | cons c cs ih =>
    have hne : c ≠ '\n' := fun h => hnl (h ▸ List.mem_cons_self)
    have hnl' : '\n' ∉ cs := fun h => hnl (List.mem_cons_of_mem _ h)
    have hstep : HardToVary.Header.splitLinesAux acc (c :: cs) =
        HardToVary.Header.splitLinesAux (c :: acc) cs := by
      conv => lhs; unfold HardToVary.Header.splitLinesAux
      split <;> rename_i heq
      · cases heq
      · exfalso; exact hne (List.cons.inj heq).1
      · cases heq; rfl
    rw [hstep]
    have hcr' : '\r' ∉ (c :: acc).reverse ++ cs := by
      simpa [List.reverse_cons, List.append_assoc] using hcr
    simpa [List.reverse_cons, List.append_assoc] using ih (c :: acc) hnl' hcr'

theorem splitLines_append_nl (line rest : String)
    (hnl : '\n' ∉ line.toList) (hcr : '\r' ∉ line.toList) :
    HardToVary.Header.splitLines (line ++ "\n" ++ rest) =
      line :: HardToVary.Header.splitLines rest := by
  unfold HardToVary.Header.splitLines
  have htoList : (line ++ "\n" ++ rest).toList = line.toList ++ '\n' :: rest.toList := by
    simp [String.toList_append]
  rw [htoList, splitLinesAux_append_nl [] line.toList rest.toList hnl (by simpa using hcr)]
  simp

theorem splitLines_joinLines (xs : List String) (hne : xs ≠ [])
    (hclean : ∀ s ∈ xs, '\n' ∉ s.toList ∧ '\r' ∉ s.toList) :
    HardToVary.Header.splitLines (HardToVary.Sections.joinLines xs) = xs := by
  induction xs with
  | nil => contradiction
  | cons line rest ih =>
    obtain ⟨hnl, hcr⟩ := hclean line List.mem_cons_self
    cases rest with
    | nil =>
      simp only [HardToVary.Sections.joinLines, HardToVary.Header.splitLines]
      rw [splitLinesAux_of_no_nl_cr [] line.toList hnl (by simpa using hcr)]
      simp
    | cons next tail =>
      simp only [HardToVary.Sections.joinLines]
      rw [splitLines_append_nl line (HardToVary.Sections.joinLines (next :: tail)) hnl hcr]
      exact congrArg (line :: ·)
        (ih (List.cons_ne_nil _ _) (fun s hs => hclean s (List.mem_cons_of_mem _ hs)))

abbrev SafeJsonString (s : String) : Prop :=
  ∀ c ∈ s.toList, c ≠ '"' ∧ c ≠ '\\' ∧ 32 ≤ c.toNat

theorem safeJsonString_no_nl_cr {s : String} (hs : SafeJsonString s) :
    '\n' ∉ s.toList ∧ '\r' ∉ s.toList := by
  refine ⟨?_, ?_⟩
  · intro h
    have hge := (hs '\n' h).2.2
    have hval : '\n'.toNat = 10 := rfl
    omega
  · intro h
    have hge := (hs '\r' h).2.2
    have hval : '\r'.toNat = 13 := rfl
    omega

theorem isProjectChar_safe (c : Char)
    (h : (c.isAlphanum || c == '-' || c == '_' || c == '.') = true) :
    c ≠ '"' ∧ c ≠ '\\' ∧ 32 ≤ c.toNat := by
  have hdisj :
      (65 ≤ c.toNat ∧ c.toNat ≤ 90) ∨
      (97 ≤ c.toNat ∧ c.toNat ≤ 122) ∨
      (48 ≤ c.toNat ∧ c.toNat ≤ 57) ∨
      c = '-' ∨ c = '_' ∨ c = '.' := by
    simp only [Bool.or_eq_true, Char.isAlphanum, Char.isAlpha, Char.isUpper, Char.isLower,
      Char.isDigit, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at h
    rcases h with (((((hu | hl) | hd) | hdash) | hunder) | hdot)
    · left
      exact ⟨UInt32.le_iff_toNat_le.mp hu.1, UInt32.le_iff_toNat_le.mp hu.2⟩
    · right; left
      exact ⟨UInt32.le_iff_toNat_le.mp hl.1, UInt32.le_iff_toNat_le.mp hl.2⟩
    · right; right; left
      exact ⟨UInt32.le_iff_toNat_le.mp hd.1, UInt32.le_iff_toNat_le.mp hd.2⟩
    · exact Or.inr (Or.inr (Or.inr (Or.inl hdash)))
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl hunder))))
    · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr hdot))))
  have hq : '"'.toNat = 34 := rfl
  have hb : '\\'.toNat = 92 := rfl
  rcases hdisj with h1 | h2 | h3 | rfl | rfl | rfl
  · exact ⟨fun he => by rw [he, hq] at h1; omega, fun he => by rw [he, hb] at h1; omega, by omega⟩
  · exact ⟨fun he => by rw [he, hq] at h2; omega, fun he => by rw [he, hb] at h2; omega, by omega⟩
  · exact ⟨fun he => by rw [he, hq] at h3; omega, fun he => by rw [he, hb] at h3; omega, by omega⟩
  · decide
  · decide
  · decide

theorem sanitizeProjectName_safe (raw : String) : SafeJsonString (sanitizeProjectName raw) := by
  unfold sanitizeProjectName
  dsimp only
  split
  · decide
  · intro c hc
    rw [String.toList_ofList, List.mem_map] at hc
    rcases hc with ⟨x, _, rfl⟩
    by_cases hx : (x.isAlphanum || x == '-' || x == '_' || x == '.') = true
    · simp only [hx, ↓reduceIte]
      exact isProjectChar_safe x hx
    · simp only [hx, Bool.false_eq_true, ↓reduceIte]
      decide

theorem sanitizeProjectName_idempotent (raw : String) :
    sanitizeProjectName (sanitizeProjectName raw) = sanitizeProjectName raw := by
  let cleaned := String.ofList ((raw.toList.take 128).map fun c =>
    if (c.isAlphanum || c == '-' || c == '_' || c == '.') = true then c else '_')
  have hdef : sanitizeProjectName raw =
      if (cleaned.isEmpty || cleaned == "." || cleaned == "..") = true then "unknown" else cleaned := rfl
  rw [hdef]
  by_cases hbad : (cleaned.isEmpty || cleaned == "." || cleaned == "..") = true
  · simp only [hbad, ↓reduceIte]
    decide
  · have hfalse : (cleaned.isEmpty || cleaned == "." || cleaned == "..") = false :=
      Bool.eq_false_iff.mpr hbad
    simp only [hfalse, Bool.false_eq_true, ↓reduceIte]
    have hlen : cleaned.toList.length ≤ 128 := by
      simp [cleaned]
      omega
    have htake : cleaned.toList.take 128 = cleaned.toList := List.take_of_length_le hlen
    have hall : ∀ c ∈ cleaned.toList, (c.isAlphanum || c == '-' || c == '_' || c == '.') = true := by
      intro c hc
      simp only [cleaned, String.toList_ofList, List.mem_map] at hc
      rcases hc with ⟨x, _, rfl⟩
      by_cases hx : (x.isAlphanum || x == '-' || x == '_' || x == '.') = true
      · simp [hx]
      · simp [hx]
    have hmap : (cleaned.toList.map fun c =>
        if (c.isAlphanum || c == '-' || c == '_' || c == '.') = true then c else '_') =
        cleaned.toList := by
      rw [List.map_congr_left (g := id) (fun c hc => by simp [hall c hc])]
      exact List.map_id cleaned.toList
    unfold sanitizeProjectName
    dsimp only
    rw [htake, hmap, String.ofList_toList]
    simp only [hfalse, Bool.false_eq_true, ↓reduceIte]

theorem isValidProjectName_sanitizeProjectName (raw : String) :
    isValidProjectName (sanitizeProjectName raw) = true := by
  let cleaned := String.ofList ((raw.toList.take 128).map fun c =>
    if (c.isAlphanum || c == '-' || c == '_' || c == '.') = true then c else '_')
  have hdef : sanitizeProjectName raw =
      if (cleaned.isEmpty || cleaned == "." || cleaned == "..") = true then "unknown" else cleaned := rfl
  rw [hdef]
  by_cases hbad : (cleaned.isEmpty || cleaned == "." || cleaned == "..") = true
  · simp only [hbad, ↓reduceIte]
    decide
  · have hfalse : (cleaned.isEmpty || cleaned == "." || cleaned == "..") = false :=
      Bool.eq_false_iff.mpr hbad
    simp only [hfalse, Bool.false_eq_true, ↓reduceIte]
    simp only [Bool.or_eq_false_iff] at hfalse
    obtain ⟨⟨hne, hnd1⟩, hnd2⟩ := hfalse
    have hlen : cleaned.toList.length ≤ 128 := by
      simp [cleaned]
      omega
    have hall : cleaned.toList.all isProjectChar = true := by
      rw [List.all_eq_true]
      intro c hc
      simp only [cleaned, String.toList_ofList, List.mem_map] at hc
      rcases hc with ⟨x, _, rfl⟩
      by_cases hx : (x.isAlphanum || x == '-' || x == '_' || x == '.') = true
      · simp [isProjectChar, hx]
      · simp [isProjectChar, hx]
    unfold isValidProjectName
    simp [hne, bne, hnd1, hnd2, hlen, hall]

theorem isValidProjectName_safe {s : String} (h : isValidProjectName s = true) :
    SafeJsonString s ∧ sanitizeProjectName s = s := by
  unfold isValidProjectName at h
  simp only [Bool.and_eq_true, Bool.not_eq_true', bne_iff_ne, decide_eq_true_eq,
    List.all_eq_true] at h
  obtain ⟨⟨⟨⟨hne, hnd1⟩, hnd2⟩, hlen⟩, hall⟩ := h
  refine ⟨?_, ?_⟩
  · intro c hc
    exact isProjectChar_safe c (hall c hc)
  · have htake : s.toList.take 128 = s.toList := List.take_of_length_le hlen
    have hmap : (s.toList.map fun c =>
        if (c.isAlphanum || c == '-' || c == '_' || c == '.') = true then c else '_') =
        s.toList := by
      rw [List.map_congr_left (g := id) (fun c hc => by
        have hpc : (c.isAlphanum || c == '-' || c == '_' || c == '.') = true := hall c hc
        simp [hpc])]
      exact List.map_id s.toList
    have hbad : (s.isEmpty || s == "." || s == "..") = false := by
      have h1 : (s == ".") = false := beq_false_of_ne hnd1
      have h2 : (s == "..") = false := beq_false_of_ne hnd2
      simp [hne, h1, h2]
    unfold sanitizeProjectName
    dsimp only
    rw [htake, hmap, String.ofList_toList]
    simp [hbad]

theorem errorCodeName_safe (err : AuditError) : SafeJsonString (errorCodeName err) := by
  cases err with
  | header e => cases e <;> (simp only [errorCodeName]; decide)
  | sections e => cases e <;> (simp only [errorCodeName]; decide)
  | validation e => cases e <;> (simp only [errorCodeName]; decide)

theorem errorCodeName_mem_allowedErrorCodes (err : AuditError) :
    errorCodeName err ∈ allowedErrorCodes := by
  cases err with
  | header e => cases e <;> (simp only [errorCodeName]; decide)
  | sections e => cases e <;> (simp only [errorCodeName]; decide)
  | validation e => cases e <;> (simp only [errorCodeName]; decide)

theorem isAllowedErrorCode_iff (s : String) :
    isAllowedErrorCode s = true ↔ s ∈ allowedErrorCodes := by
  unfold isAllowedErrorCode
  exact List.contains_iff_mem

theorem allowedErrorCodes_safe {s : String} (hs : s ∈ allowedErrorCodes) :
    SafeJsonString s := by
  have hall : ∀ x ∈ allowedErrorCodes, SafeJsonString x := by decide
  exact hall s hs

theorem allowedErrorCodes_printable {s : String} (hs : s ∈ allowedErrorCodes) :
    ∀ c ∈ s.toList, isPrintableAscii c = true := by
  have hall : ∀ x ∈ allowedErrorCodes, ∀ c ∈ x.toList, isPrintableAscii c = true := by decide
  exact hall s hs

theorem hexDigit_printable (n : Nat) : isPrintableAscii (hexDigit n) = true := by
  match n with
  | 0 => decide | 1 => decide | 2 => decide | 3 => decide
  | 4 => decide | 5 => decide | 6 => decide | 7 => decide
  | 8 => decide | 9 => decide | 10 => decide | 11 => decide
  | 12 => decide | 13 => decide | 14 => decide | 15 => decide
  | _ + 16 => simp only [hexDigit]; decide

theorem escapeNonPrintableAscii_printable (c : Char) :
    ∀ ch ∈ (escapeNonPrintableAscii c).toList, isPrintableAscii ch = true := by
  unfold escapeNonPrintableAscii
  split
  · rename_i hp
    intro ch hch
    rw [String.toList_singleton, List.mem_singleton] at hch
    subst hch
    exact hp
  · dsimp only
    split
    · intro ch hch
      simp only [String.toList_append, String.toList_ofList, List.mem_append] at hch
      rcases hch with hpre | hhex
      · have hp : ∀ x ∈ "\\u".toList, isPrintableAscii x = true := by decide
        exact hp ch hpre
      · simp only [List.mem_cons, List.not_mem_nil, or_false] at hhex
        rcases hhex with rfl | rfl | rfl | rfl
        · exact hexDigit_printable _
        · exact hexDigit_printable _
        · exact hexDigit_printable _
        · exact hexDigit_printable _
    · intro ch hch
      have hp : ∀ x ∈ "?".toList, isPrintableAscii x = true := by decide
      exact hp ch hch

theorem sanitizeTerminalText_printable (s : String) :
    ∀ ch ∈ (sanitizeTerminalText s).toList, isPrintableAscii ch = true := by
  unfold sanitizeTerminalText
  intro ch hch
  rw [String.toList_join, List.mem_flatMap] at hch
  rcases hch with ⟨part, hpart, hch⟩
  rw [List.mem_map] at hpart
  rcases hpart with ⟨c, _, rfl⟩
  exact escapeNonPrintableAscii_printable c ch hch

theorem flatMap_escapeNonPrintableAscii_of_printable (cs : List Char)
    (hcs : ∀ c ∈ cs, isPrintableAscii c = true) :
    (cs.map escapeNonPrintableAscii).flatMap String.toList = cs := by
  induction cs with
  | nil => rfl
  | cons c rest ih =>
    have hc := hcs c List.mem_cons_self
    simp only [List.map_cons, List.flatMap_cons, escapeNonPrintableAscii, hc, ↓reduceIte,
      String.toList_singleton, List.singleton_append]
    exact congrArg (c :: ·) (ih (fun x hx => hcs x (List.mem_cons_of_mem _ hx)))

theorem sanitizeTerminalText_of_printable {s : String}
    (h : ∀ c ∈ s.toList, isPrintableAscii c = true) :
    sanitizeTerminalText s = s := by
  unfold sanitizeTerminalText
  have hlist : (String.join (s.toList.map escapeNonPrintableAscii)).toList = s.toList := by
    rw [String.toList_join, flatMap_escapeNonPrintableAscii_of_printable s.toList h]
  exact String.ext_iff.mpr hlist

theorem escapeJsonChar_of_safe {c : Char} (h1 : c ≠ '"') (h2 : c ≠ '\\') (h3 : 32 ≤ c.toNat) :
    escapeJsonChar c = String.singleton c := by
  have hnl : c ≠ '\n' := fun h => by subst h; exact absurd h3 (by decide)
  have hcr : c ≠ '\r' := fun h => by subst h; exact absurd h3 (by decide)
  have htb : c ≠ '\t' := fun h => by subst h; exact absurd h3 (by decide)
  have hnotlt : ¬ (c.toNat < 32) := by omega
  unfold escapeJsonChar
  split
  · exact absurd rfl h1
  · exact absurd rfl h2
  · exact absurd rfl hnl
  · exact absurd rfl hcr
  · exact absurd rfl htb
  · simp [hnotlt]

theorem flatMap_escapeJsonChar_of_safe (cs : List Char)
    (hcs : ∀ c ∈ cs, c ≠ '"' ∧ c ≠ '\\' ∧ 32 ≤ c.toNat) :
    (cs.map escapeJsonChar).flatMap String.toList = cs := by
  induction cs with
  | nil => rfl
  | cons c rest ih =>
    obtain ⟨h1, h2, h3⟩ := hcs c List.mem_cons_self
    simp only [List.map_cons, List.flatMap_cons, escapeJsonChar_of_safe h1 h2 h3,
      String.toList_singleton, List.singleton_append]
    exact congrArg (c :: ·) (ih (fun x hx => hcs x (List.mem_cons_of_mem _ hx)))

theorem quoteJson_toList_of_safe {s : String} (hs : SafeJsonString s) :
    (quoteJson s).toList = '"' :: (s.toList ++ ['"']) := by
  unfold quoteJson
  rw [String.toList_append, String.toList_append, String.toList_join,
    flatMap_escapeJsonChar_of_safe s.toList hs]
  simp

theorem parseJsonStringAux_safe (acc cs rest : List Char)
    (hcs : ∀ c ∈ cs, c ≠ '"' ∧ c ≠ '\\' ∧ 32 ≤ c.toNat) :
    parseJsonStringAux acc (cs ++ '"' :: rest) =
      .ok (String.ofList (acc.reverse ++ cs), rest) := by
  induction cs generalizing acc with
  | nil => simp [parseJsonStringAux]
  | cons c cs ih =>
    obtain ⟨hq, hb, hge⟩ := hcs c List.mem_cons_self
    have hcs' : ∀ x ∈ cs, x ≠ '"' ∧ x ≠ '\\' ∧ 32 ≤ x.toNat :=
      fun x hx => hcs x (List.mem_cons_of_mem _ hx)
    have hnotlt : ¬ c.toNat < 32 := by omega
    have hstep : parseJsonStringAux acc (c :: (cs ++ '"' :: rest)) =
        parseJsonStringAux (c :: acc) (cs ++ '"' :: rest) := by
      conv => lhs; unfold parseJsonStringAux
      split <;> rename_i heq
      · cases heq
      · exact absurd (List.cons.inj heq).1 hq
      · exact absurd (List.cons.inj heq).1 hb
      · cases heq
        simp [hnotlt]
    rw [List.cons_append, hstep]
    simpa [List.reverse_cons, List.append_assoc] using ih (c :: acc) hcs'

theorem parseJsonStringAux_rejects_control (acc : List Char) (c : Char) (rest : List Char)
    (hlt : c.toNat < 32) :
    parseJsonStringAux acc (c :: rest) = .error "unescaped control character in JSON string" := by
  have hq : c ≠ '"' := fun h => by subst h; exact absurd hlt (by decide)
  have hb : c ≠ '\\' := fun h => by subst h; exact absurd hlt (by decide)
  conv => lhs; unfold parseJsonStringAux
  split <;> rename_i heq
  · cases heq
  · exact absurd (List.cons.inj heq).1 hq
  · exact absurd (List.cons.inj heq).1 hb
  · cases heq
    simp [hlt]

theorem parseJsonStringAux_rejects_lone_low_surrogate (acc : List Char)
    (h1 h2 h3 h4 : Char) (rest : List Char) (code : Nat)
    (hhex : parseHex4 h1 h2 h3 h4 = some code)
    (hlo : 56320 ≤ code ∧ code ≤ 57343) :
    parseJsonStringAux acc ('\\' :: 'u' :: h1 :: h2 :: h3 :: h4 :: rest) =
      .error "lone UTF-16 low surrogate in JSON string" := by
  unfold parseJsonStringAux
  have hnotHi : (decide (55296 ≤ code) && decide (code ≤ 56319)) = false := by
    cases hb : (decide (55296 ≤ code) && decide (code ≤ 56319)) with
    | false => rfl
    | true =>
      exfalso
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hb
      omega
  have hisLo : (decide (56320 ≤ code) && decide (code ≤ 57343)) = true := by
    simp [hlo.1, hlo.2]
  simp [hhex, hnotHi, hisLo]

theorem parseJsonStringAux_rejects_lone_high_surrogate_quote (acc : List Char)
    (h1 h2 h3 h4 : Char) (rest : List Char) (code : Nat)
    (hhex : parseHex4 h1 h2 h3 h4 = some code)
    (hhi : 55296 ≤ code ∧ code ≤ 56319) :
    parseJsonStringAux acc ('\\' :: 'u' :: h1 :: h2 :: h3 :: h4 :: '"' :: rest) =
      .error "lone UTF-16 high surrogate in JSON string" := by
  unfold parseJsonStringAux
  have hisHi : (decide (55296 ≤ code) && decide (code ≤ 56319)) = true := by
    simp [hhi.1, hhi.2]
  simp [hhex, hisHi]

theorem parseJsonAtom_quoteJson {s : String} (hs : SafeJsonString s) (rest : List Char) :
    parseJsonAtom ((quoteJson s).toList ++ rest) = .ok (.str s, rest) := by
  rw [quoteJson_toList_of_safe hs, List.cons_append, List.append_assoc, List.singleton_append]
  unfold parseJsonAtom
  have hws : skipWs ('"' :: (s.toList ++ '"' :: rest)) = '"' :: (s.toList ++ '"' :: rest) := rfl
  rw [hws]
  simp only [parseJsonStringAux_safe [] s.toList rest hs,
    List.reverse_nil, List.nil_append, String.ofList_toList]

theorem digitChar_spec (d : Nat) (hd : d < 10) :
    48 ≤ (Nat.digitChar d).toNat ∧ (Nat.digitChar d).toNat ≤ 57 ∧ (Nat.digitChar d).toNat - 48 = d := by
  match d with
  | 0 => rw [Nat.digitChar_eq_zero.mpr rfl]; decide
  | 1 => rw [Nat.digitChar_eq_one.mpr rfl]; decide
  | 2 => rw [Nat.digitChar_eq_two.mpr rfl]; decide
  | 3 => rw [Nat.digitChar_eq_three.mpr rfl]; decide
  | 4 => rw [Nat.digitChar_eq_four.mpr rfl]; decide
  | 5 => rw [Nat.digitChar_eq_five.mpr rfl]; decide
  | 6 => rw [Nat.digitChar_eq_six.mpr rfl]; decide
  | 7 => rw [Nat.digitChar_eq_seven.mpr rfl]; decide
  | 8 => rw [Nat.digitChar_eq_eight.mpr rfl]; decide
  | 9 => rw [Nat.digitChar_eq_nine.mpr rfl]; decide
  | _ + 10 => omega

theorem toString_nat_all_digits (n : Nat) :
    ∀ c ∈ (toString n).toList, 48 ≤ c.toNat ∧ c.toNat ≤ 57 := by
  change ∀ c ∈ (Nat.repr n).toList, 48 ≤ c.toNat ∧ c.toNat ≤ 57
  by_cases hlt : n < 10
  · rw [Nat.repr_of_lt hlt, String.toList_singleton]
    intro c hc
    rw [List.mem_singleton] at hc
    subst hc
    exact ⟨(digitChar_spec n hlt).1, (digitChar_spec n hlt).2.1⟩
  · have hge : 10 ≤ n := by omega
    rw [Nat.repr_of_ge hge, String.toList_append, String.toList_singleton]
    intro c hc
    rcases List.mem_append.mp hc with h1 | h2
    · exact toString_nat_all_digits (n / 10) c h1
    · rw [List.mem_singleton] at h2
      subst h2
      have hdig := digitChar_spec (n % 10) (Nat.mod_lt n (by omega))
      exact ⟨hdig.1, hdig.2.1⟩
termination_by n

theorem parseNatDigits_toString_nat (n : Nat) (ds : List Char) :
    parseNatDigits 0 ((toString n).toList ++ ds) = parseNatDigits n ds := by
  change parseNatDigits 0 ((Nat.repr n).toList ++ ds) = parseNatDigits n ds
  by_cases hlt : n < 10
  · rw [Nat.repr_of_lt hlt, String.toList_singleton, List.singleton_append]
    have hdig := digitChar_spec n hlt
    conv => lhs; unfold parseNatDigits
    simp [hdig.1, hdig.2.1, hdig.2.2]
  · have hge : 10 ≤ n := by omega
    rw [Nat.repr_of_ge hge, String.toList_append, String.toList_singleton,
      List.append_assoc, List.singleton_append]
    have ih := parseNatDigits_toString_nat (n / 10) ((n % 10).digitChar :: ds)
    change parseNatDigits 0 ((Nat.repr (n / 10)).toList ++ (n % 10).digitChar :: ds) =
      parseNatDigits (n / 10) ((n % 10).digitChar :: ds) at ih
    rw [ih]
    have hdig := digitChar_spec (n % 10) (Nat.mod_lt n (by omega))
    conv => lhs; unfold parseNatDigits
    have hrec : n / 10 * 10 + ((n % 10).digitChar.toNat - 48) = n := by
      rw [hdig.2.2]; omega
    simp [hdig.1, hdig.2.1, hrec]
termination_by n

theorem toString_nat_head_nonzero (n : Nat) (hpos : 0 < n) (d : Char) (ds : List Char)
    (h : (toString n).toList = d :: ds) :
    49 ≤ d.toNat ∧ d.toNat ≤ 57 := by
  change (Nat.repr n).toList = d :: ds at h
  by_cases hlt : n < 10
  · rw [Nat.repr_of_lt hlt, String.toList_singleton] at h
    have hd : d = Nat.digitChar n := (List.cons.inj h).1.symm
    subst hd
    have hdig := digitChar_spec n hlt
    omega
  · have hge : 10 ≤ n := by omega
    rw [Nat.repr_of_ge hge, String.toList_append, String.toList_singleton] at h
    have hne : (Nat.repr (n / 10)).toList ≠ [] := by
      rw [Nat.repr_eq_ofList_toDigits, String.toList_ofList]
      exact Nat.toDigits_ne_nil
    cases hsub : (Nat.repr (n / 10)).toList with
    | nil => exact absurd hsub hne
    | cons d' ds' =>
      rw [hsub, List.cons_append] at h
      have hd : d' = d := (List.cons.inj h).1
      subst hd
      exact toString_nat_head_nonzero (n / 10) (by omega) d' ds' hsub
termination_by n

theorem parseJsonAtom_rejects_leading_zero (d : Char) (rest : List Char)
    (hd : 48 ≤ d.toNat ∧ d.toNat ≤ 57) :
    parseJsonAtom ('0' :: d :: rest) = .error "leading zero in JSON number" := by
  unfold parseJsonAtom
  have hws : skipWs ('0' :: d :: rest) = '0' :: d :: rest := rfl
  rw [hws]
  simp [hd.1, hd.2]

theorem parseJsonAtom_toString_nat (n : Nat) (c : Char) (rest : List Char)
    (hnotDigit : ¬ (48 ≤ c.toNat ∧ c.toNat ≤ 57)) :
    parseJsonAtom ((toString n).toList ++ c :: rest) = .ok (.nat n, c :: rest) := by
  by_cases hn0 : n = 0
  · subst hn0
    have hzero : (toString (0 : Nat)).toList = ['0'] := by
      change (Nat.repr 0).toList = ['0']
      rw [Nat.repr_of_lt (by omega), Nat.digitChar_eq_zero.mpr rfl]
      rfl
    rw [hzero, List.singleton_append]
    unfold parseJsonAtom
    have hws : skipWs ('0' :: c :: rest) = '0' :: c :: rest := rfl
    rw [hws]
    have hfalse : (decide (48 ≤ c.toNat) && decide (c.toNat ≤ 57)) = false := by
      cases hb : (decide (48 ≤ c.toNat) && decide (c.toNat ≤ 57)) with
      | false => rfl
      | true =>
        exfalso
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hb
        exact hnotDigit hb
    simp [hfalse]
  · have hpos : 0 < n := by omega
    have hne : (toString n).toList ≠ [] := by
      change (Nat.repr n).toList ≠ []
      rw [Nat.repr_eq_ofList_toDigits, String.toList_ofList]
      exact Nat.toDigits_ne_nil
    cases hlist : (toString n).toList with
    | nil => exact absurd hlist hne
    | cons d ds =>
      have hd : 49 ≤ d.toNat ∧ d.toNat ≤ 57 :=
        toString_nat_head_nonzero n hpos d ds hlist
      have hd48 : 48 ≤ d.toNat ∧ d.toNat ≤ 57 := ⟨by omega, hd.2⟩
      have hws : skipWs (d :: (ds ++ c :: rest)) = d :: (ds ++ c :: rest) := by
        have h1 : d ≠ ' ' := fun h => by subst h; exact absurd hd48 (by decide)
        have h2 : d ≠ '\t' := fun h => by subst h; exact absurd hd48 (by decide)
        have h3 : d ≠ '\r' := fun h => by subst h; exact absurd hd48 (by decide)
        have h4 : d ≠ '\n' := fun h => by subst h; exact absurd hd48 (by decide)
        unfold skipWs
        simp [h1, h2, h3, h4]
      have hparseStep : parseJsonAtom (d :: (ds ++ c :: rest)) =
          .ok (.nat (parseNatDigits (d.toNat - 48) (ds ++ c :: rest)).1,
            (parseNatDigits (d.toNat - 48) (ds ++ c :: rest)).2) := by
        unfold parseJsonAtom
        rw [hws]
        split <;> rename_i heq
        · have hq : d = '"' := (List.cons.inj heq).1
          subst hq; exact absurd hd48 (by decide)
        · have ht : d = 't' := (List.cons.inj heq).1
          subst ht; exact absurd hd48 (by decide)
        · have hf : d = 'f' := (List.cons.inj heq).1
          subst hf; exact absurd hd48 (by decide)
        · have hn : d = 'n' := (List.cons.inj heq).1
          subst hn; exact absurd hd48 (by decide)
        · have hz : d = '0' := (List.cons.inj heq).1
          subst hz; exact absurd hd (by decide)
        · cases heq
          simp [hd.1, hd.2]
        · cases heq
      rw [List.cons_append, hparseStep]
      have hzero : parseNatDigits (d.toNat - 48) (ds ++ c :: rest) =
          parseNatDigits 0 ((toString n).toList ++ c :: rest) := by
        rw [hlist, List.cons_append]
        conv => rhs; unfold parseNatDigits
        simp [hd48.1, hd48.2]
      rw [hzero, parseNatDigits_toString_nat n (c :: rest)]
      unfold parseNatDigits
      have hfalse : (decide (48 ≤ c.toNat) && decide (c.toNat ≤ 57)) = false := by
        cases hb : (decide (48 ≤ c.toNat) && decide (c.toNat ≤ 57)) with
        | false => rfl
        | true =>
          exfalso
          simp only [Bool.and_eq_true, decide_eq_true_eq] at hb
          exact hnotDigit hb
      simp [hfalse]

theorem parseJsonFieldsAux_step_comma (fuel : Nat) (key : String) (valChars rest : List Char)
    (val : JsonAtom) (acc : List (String × JsonAtom))
    (hkey : SafeJsonString key)
    (hval : parseJsonAtom (valChars ++ ',' :: rest) = .ok (val, ',' :: rest)) :
    parseJsonFieldsAux (fuel + 1)
      ('"' :: (key.toList ++ ('"' :: (':' :: (valChars ++ ',' :: rest))))) acc =
    parseJsonFieldsAux fuel rest ((key, val) :: acc) := by
  conv => lhs; unfold parseJsonFieldsAux
  have hws1 : skipWs ('"' :: (key.toList ++ ('"' :: (':' :: (valChars ++ ',' :: rest))))) =
      '"' :: (key.toList ++ ('"' :: (':' :: (valChars ++ ',' :: rest)))) := rfl
  have hws2 : skipWs (':' :: (valChars ++ ',' :: rest)) = ':' :: (valChars ++ ',' :: rest) := rfl
  have hws3 : skipWs (',' :: rest) = ',' :: rest := rfl
  simp only [hws1,
    parseJsonStringAux_safe [] key.toList (':' :: (valChars ++ ',' :: rest)) hkey,
    List.reverse_nil, List.nil_append, String.ofList_toList, hws2, hval, hws3]

theorem parseJsonFieldsAux_step_close (fuel : Nat) (key : String) (valChars : List Char)
    (val : JsonAtom) (acc : List (String × JsonAtom))
    (hkey : SafeJsonString key)
    (hval : parseJsonAtom (valChars ++ ['}']) = .ok (val, ['}'])) :
    parseJsonFieldsAux (fuel + 1)
      ('"' :: (key.toList ++ ('"' :: (':' :: (valChars ++ ['}']))))) acc =
    .ok (((key, val) :: acc).reverse) := by
  conv => lhs; unfold parseJsonFieldsAux
  have hws1 : skipWs ('"' :: (key.toList ++ ('"' :: (':' :: (valChars ++ ['}']))))) =
      '"' :: (key.toList ++ ('"' :: (':' :: (valChars ++ ['}'])))) := rfl
  have hws2 : skipWs (':' :: (valChars ++ ['}'])) = ':' :: (valChars ++ ['}']) := rfl
  have hws3 : skipWs ['}'] = ['}'] := rfl
  simp only [hws1,
    parseJsonStringAux_safe [] key.toList (':' :: (valChars ++ ['}'])) hkey,
    List.reverse_nil, List.nil_append, String.ofList_toList, hws2, hval, hws3]
  rfl

theorem parseJsonFieldsAux_rejects_trailing_comma (fuel : Nat) (rest : List Char)
    (acc : List (String × JsonAtom)) :
    parseJsonFieldsAux (fuel + 1) ('}' :: rest) acc = .error "trailing comma in JSON object" := rfl

theorem checkNoDuplicateJsonKeysAux_nodup (seen : List String)
    (fields : List (String × JsonAtom))
    (hok : checkNoDuplicateJsonKeysAux seen fields = .ok ()) :
    (fields.map Prod.fst).Nodup ∧ ∀ k ∈ fields.map Prod.fst, k ∉ seen := by
  induction fields generalizing seen with
  | nil =>
    exact ⟨List.nodup_nil, fun _ hm => by cases hm⟩
  | cons p rest ih =>
    rcases p with ⟨k, v⟩
    unfold checkNoDuplicateJsonKeysAux at hok
    split at hok
    · cases hok
    · rename_i hnot
      have hkNotSeen : k ∉ seen := by
        intro hmem
        exact hnot (List.contains_iff_mem.mpr hmem)
      obtain ⟨hnodupRest, hnotSeenRest⟩ := ih (k :: seen) hok
      have hkNotRest : k ∉ rest.map Prod.fst := by
        intro hmem
        exact hnotSeenRest k hmem List.mem_cons_self
      refine ⟨List.nodup_cons.mpr ⟨hkNotRest, hnodupRest⟩, ?_⟩
      intro x hx
      rcases List.mem_cons.mp hx with rfl | hxRest
      · exact hkNotSeen
      · intro hxSeen
        exact hnotSeenRest x hxRest (List.mem_cons_of_mem _ hxSeen)

theorem parseJsonObject_keys_nodup {line : String} {fields : List (String × JsonAtom)}
    (h : parseJsonObject line = .ok fields) :
    (fields.map Prod.fst).Nodup := by
  unfold parseJsonObject at h
  split at h
  · split at h
    · split at h
      · cases h
        exact List.nodup_nil
      · cases h
    · split at h
      · cases h
      · rename_i fs _
        split at h
        · cases h
        · rename_i hnodup
          cases h
          exact (checkNoDuplicateJsonKeysAux_nodup [] fields hnodup).1
  · cases h

theorem checkAllowedHistoryKeys_sound {fields : List (String × JsonAtom)}
    (hok : checkAllowedHistoryKeys fields = .ok ()) :
    ∀ p ∈ fields, p.1 ∈ allowedHistoryKeys := by
  induction fields with
  | nil => intro _ hp; cases hp
  | cons p rest ih =>
    rcases p with ⟨k, v⟩
    unfold checkAllowedHistoryKeys at hok
    split at hok
    · rename_i hallow
      intro q hq
      rcases List.mem_cons.mp hq with rfl | hrest
      · exact List.contains_iff_mem.mp hallow
      · exact ih hok q hrest
    · cases hok

theorem parseJsonAtom_formatOptBoolJson (ob : Option Bool) (rest : List Char) :
    parseJsonAtom ((formatOptBoolJson ob).toList ++ rest) =
      .ok (match ob with | some b => .bool b | none => .null, rest) := by
  cases ob with
  | none => rfl
  | some b => cases b <;> rfl

theorem parseJsonAtom_formatOptNatJson (on : Option Nat) (c : Char) (rest : List Char)
    (hnotDigit : ¬ (48 ≤ c.toNat ∧ c.toNat ≤ 57)) :
    parseJsonAtom ((formatOptNatJson on).toList ++ c :: rest) =
      .ok (match on with | some n => .nat n | none => .null, c :: rest) := by
  cases on with
  | none => rfl
  | some n => exact parseJsonAtom_toString_nat n c rest hnotDigit

theorem parseJsonAtom_formatEarlyStopJson (oes : Option EarlyStopReason) (rest : List Char) :
    parseJsonAtom ((formatEarlyStopJson oes).toList ++ rest) =
      .ok (match oes with
        | some .provedImpossible => .str "PROVED_IMPOSSIBLE"
        | some .externalBlocker => .str "EXTERNAL_BLOCKER"
        | none => .null, rest) := by
  cases oes with
  | none => rfl
  | some r =>
    cases r with
    | provedImpossible => exact parseJsonAtom_quoteJson (by decide) rest
    | externalBlocker => exact parseJsonAtom_quoteJson (by decide) rest

theorem parseJsonAtom_formatOptStrJson (os : Option String)
    (hs : ∀ s, os = some s → SafeJsonString s) (rest : List Char) :
    parseJsonAtom ((formatOptStrJson os).toList ++ rest) =
      .ok (match os with | some s => .str s | none => .null, rest) := by
  cases os with
  | none => rfl
  | some s => exact parseJsonAtom_quoteJson (hs s rfl) rest

theorem formatModeOpt_safe (m : Option Mode) : SafeJsonString (formatModeOpt m) := by
  cases m with
  | none => decide
  | some md => cases md <;> decide

theorem formatStatusOpt_safe (st : Option Status) : SafeJsonString (formatStatusOpt st) := by
  cases st with
  | none => decide
  | some s => cases s <;> decide

theorem no_nl_cr_append {a b : String}
    (ha : '\n' ∉ a.toList ∧ '\r' ∉ a.toList)
    (hb : '\n' ∉ b.toList ∧ '\r' ∉ b.toList) :
    '\n' ∉ (a ++ b).toList ∧ '\r' ∉ (a ++ b).toList := by
  refine ⟨?_, ?_⟩
  · intro h
    rw [String.toList_append, List.mem_append] at h
    exact h.elim ha.1 hb.1
  · intro h
    rw [String.toList_append, List.mem_append] at h
    exact h.elim ha.2 hb.2

theorem quoteJson_no_nl_cr {s : String} (hs : SafeJsonString s) :
    '\n' ∉ (quoteJson s).toList ∧ '\r' ∉ (quoteJson s).toList := by
  rw [quoteJson_toList_of_safe hs]
  obtain ⟨hnl, hcr⟩ := safeJsonString_no_nl_cr hs
  refine ⟨?_, ?_⟩
  · intro h
    rcases List.mem_cons.mp h with h1 | h2
    · exact absurd h1 (by decide)
    · rcases List.mem_append.mp h2 with h3 | h4
      · exact hnl h3
      · simp at h4
  · intro h
    rcases List.mem_cons.mp h with h1 | h2
    · exact absurd h1 (by decide)
    · rcases List.mem_append.mp h2 with h3 | h4
      · exact hcr h3
      · simp at h4

theorem toString_nat_no_nl_cr (n : Nat) :
    '\n' ∉ (toString n).toList ∧ '\r' ∉ (toString n).toList := by
  refine ⟨?_, ?_⟩
  · intro h
    have hd := toString_nat_all_digits n '\n' h
    exact absurd hd (by decide)
  · intro h
    have hd := toString_nat_all_digits n '\r' h
    exact absurd hd (by decide)

theorem formatOptBoolJson_no_nl_cr (ob : Option Bool) :
    '\n' ∉ (formatOptBoolJson ob).toList ∧ '\r' ∉ (formatOptBoolJson ob).toList := by
  cases ob with
  | none => decide
  | some b => cases b <;> decide

theorem formatOptNatJson_no_nl_cr (on : Option Nat) :
    '\n' ∉ (formatOptNatJson on).toList ∧ '\r' ∉ (formatOptNatJson on).toList := by
  cases on with
  | none => decide
  | some n => exact toString_nat_no_nl_cr n

theorem formatEarlyStopJson_no_nl_cr (oes : Option EarlyStopReason) :
    '\n' ∉ (formatEarlyStopJson oes).toList ∧ '\r' ∉ (formatEarlyStopJson oes).toList := by
  cases oes with
  | none => decide
  | some r =>
    cases r with
    | provedImpossible => exact quoteJson_no_nl_cr (by decide)
    | externalBlocker => exact quoteJson_no_nl_cr (by decide)

theorem formatOptStrJson_no_nl_cr (os : Option String)
    (hs : ∀ s, os = some s → SafeJsonString s) :
    '\n' ∉ (formatOptStrJson os).toList ∧ '\r' ∉ (formatOptStrJson os).toList := by
  cases os with
  | none => decide
  | some s => exact quoteJson_no_nl_cr (hs s rfl)

theorem formatEntryJson_no_nl_cr (e : HistoryEntry)
    (hcode : ∀ s, e.errorCode = some s → SafeJsonString s) :
    '\n' ∉ (formatEntryJson e).toList ∧ '\r' ∉ (formatEntryJson e).toList := by
  unfold formatEntryJson
  refine no_nl_cr_append (no_nl_cr_append (no_nl_cr_append (no_nl_cr_append
    (no_nl_cr_append (no_nl_cr_append (no_nl_cr_append (no_nl_cr_append
    (no_nl_cr_append (no_nl_cr_append (no_nl_cr_append (no_nl_cr_append
    (no_nl_cr_append (no_nl_cr_append (no_nl_cr_append (no_nl_cr_append
    (no_nl_cr_append (no_nl_cr_append (no_nl_cr_append (no_nl_cr_append
      (by decide)
      (toString_nat_no_nl_cr e.tsUnix))
      (by decide))
      (quoteJson_no_nl_cr (sanitizeProjectName_safe e.project)))
      (by decide))
      (quoteJson_no_nl_cr (formatModeOpt_safe e.mode)))
      (by decide))
      (quoteJson_no_nl_cr (formatStatusOpt_safe e.status)))
      (by decide))
      (formatOptBoolJson_no_nl_cr e.executed))
      (by decide))
      (formatOptNatJson_no_nl_cr e.obligationsDischarged))
      (by decide))
      (formatOptNatJson_no_nl_cr e.repairRoundsUsed))
      (by decide))
      (formatEarlyStopJson_no_nl_cr e.earlyStop))
      (by decide))
      (quoteJson_no_nl_cr (by cases e.verdictOk <;> (simp only [↓reduceIte, Bool.false_eq_true]; decide))))
      (by decide))
      (formatOptStrJson_no_nl_cr e.errorCode hcode))
      (by decide)

theorem parseJsonObject_of_quote_list (line : String) (tail : List Char)
    (h : line.toList = '{' :: '"' :: tail) :
    parseJsonObject line =
      match parseJsonFieldsAux (('"' :: tail).length + 1) ('"' :: tail) [] with
      | .error err => .error err
      | .ok fields =>
          match checkNoDuplicateJsonKeysAux [] fields with
          | .error err => .error err
          | .ok () => .ok fields := by
  unfold parseJsonObject
  rw [h]
  rfl

theorem parseJsonObject_formatEntryJson (e : HistoryEntry)
    (hcode : ∀ s, e.errorCode = some s → SafeJsonString s) :
    parseJsonObject (formatEntryJson e) =
      .ok
        [ ("ts_unix", .nat e.tsUnix)
        , ("project", .str (sanitizeProjectName e.project))
        , ("mode", .str (formatModeOpt e.mode))
        , ("status", .str (formatStatusOpt e.status))
        , ("executed", match e.executed with | some b => .bool b | none => .null)
        , ("obligations_discharged", match e.obligationsDischarged with | some n => .nat n | none => .null)
        , ("repair_rounds_used", match e.repairRoundsUsed with | some n => .nat n | none => .null)
        , ("early_stop", match e.earlyStop with
            | some .provedImpossible => .str "PROVED_IMPOSSIBLE"
            | some .externalBlocker => .str "EXTERNAL_BLOCKER"
            | none => .null)
        , ("verdict", .str (if e.verdictOk then "ok" else "error"))
        , ("error_code", match e.errorCode with | some s => .str s | none => .null) ] := by
  have hline : (formatEntryJson e).toList =
      '{' :: '"' :: ("ts_unix".toList ++ '"' :: ':' :: ((toString e.tsUnix).toList ++
        ',' :: '"' :: ("project".toList ++ '"' :: ':' :: ((quoteJson (sanitizeProjectName e.project)).toList ++
        ',' :: '"' :: ("mode".toList ++ '"' :: ':' :: ((quoteJson (formatModeOpt e.mode)).toList ++
        ',' :: '"' :: ("status".toList ++ '"' :: ':' :: ((quoteJson (formatStatusOpt e.status)).toList ++
        ',' :: '"' :: ("executed".toList ++ '"' :: ':' :: ((formatOptBoolJson e.executed).toList ++
        ',' :: '"' :: ("obligations_discharged".toList ++ '"' :: ':' :: ((formatOptNatJson e.obligationsDischarged).toList ++
        ',' :: '"' :: ("repair_rounds_used".toList ++ '"' :: ':' :: ((formatOptNatJson e.repairRoundsUsed).toList ++
        ',' :: '"' :: ("early_stop".toList ++ '"' :: ':' :: ((formatEarlyStopJson e.earlyStop).toList ++
        ',' :: '"' :: ("verdict".toList ++ '"' :: ':' :: ((quoteJson (if e.verdictOk then "ok" else "error")).toList ++
        ',' :: '"' :: ("error_code".toList ++ '"' :: ':' :: ((formatOptStrJson e.errorCode).toList ++ ['}'])))))))))))))))))))) := by
    unfold formatEntryJson
    simp only [String.toList_append, List.append_assoc]
    have hopen : ("{\"ts_unix\":".toList : List Char) =
        '{' :: '"' :: ("ts_unix".toList ++ ['"', ':']) := rfl
    have hk2 : (",\"project\":".toList : List Char) =
        ',' :: '"' :: ("project".toList ++ ['"', ':']) := rfl
    have hk3 : (",\"mode\":".toList : List Char) =
        ',' :: '"' :: ("mode".toList ++ ['"', ':']) := rfl
    have hk4 : (",\"status\":".toList : List Char) =
        ',' :: '"' :: ("status".toList ++ ['"', ':']) := rfl
    have hk5 : (",\"executed\":".toList : List Char) =
        ',' :: '"' :: ("executed".toList ++ ['"', ':']) := rfl
    have hk6 : (",\"obligations_discharged\":".toList : List Char) =
        ',' :: '"' :: ("obligations_discharged".toList ++ ['"', ':']) := rfl
    have hk7 : (",\"repair_rounds_used\":".toList : List Char) =
        ',' :: '"' :: ("repair_rounds_used".toList ++ ['"', ':']) := rfl
    have hk8 : (",\"early_stop\":".toList : List Char) =
        ',' :: '"' :: ("early_stop".toList ++ ['"', ':']) := rfl
    have hk9 : (",\"verdict\":".toList : List Char) =
        ',' :: '"' :: ("verdict".toList ++ ['"', ':']) := rfl
    have hk10 : (",\"error_code\":".toList : List Char) =
        ',' :: '"' :: ("error_code".toList ++ ['"', ':']) := rfl
    have hclose : ("}".toList : List Char) = ['}'] := rfl
    rw [hopen, hk2, hk3, hk4, hk5, hk6, hk7, hk8, hk9, hk10, hclose]
    simp only [List.cons_append, List.append_assoc, List.nil_append]
  rw [parseJsonObject_of_quote_list _ _ hline]
  have hlen : ∀ t : List Char,
      ('"' :: ("ts_unix".toList ++ '"' :: ':' :: t)).length + 1 = (t.length + 1) + 10 := by
    intro t
    have hts : "ts_unix".toList.length = 7 := rfl
    simp only [List.length_cons, List.length_append, hts]
    omega
  rw [hlen]
  rw [parseJsonFieldsAux_step_comma _ "ts_unix" (toString e.tsUnix).toList _ (.nat e.tsUnix) []
    (by decide) (parseJsonAtom_toString_nat e.tsUnix ',' _ (by decide))]
  rw [parseJsonFieldsAux_step_comma _ "project" (quoteJson (sanitizeProjectName e.project)).toList _
    (.str (sanitizeProjectName e.project)) _ (by decide)
    (parseJsonAtom_quoteJson (sanitizeProjectName_safe e.project) _)]
  rw [parseJsonFieldsAux_step_comma _ "mode" (quoteJson (formatModeOpt e.mode)).toList _
    (.str (formatModeOpt e.mode)) _ (by decide)
    (parseJsonAtom_quoteJson (formatModeOpt_safe e.mode) _)]
  rw [parseJsonFieldsAux_step_comma _ "status" (quoteJson (formatStatusOpt e.status)).toList _
    (.str (formatStatusOpt e.status)) _ (by decide)
    (parseJsonAtom_quoteJson (formatStatusOpt_safe e.status) _)]
  rw [parseJsonFieldsAux_step_comma _ "executed" (formatOptBoolJson e.executed).toList _ _ _
    (by decide) (parseJsonAtom_formatOptBoolJson e.executed _)]
  rw [parseJsonFieldsAux_step_comma _ "obligations_discharged"
    (formatOptNatJson e.obligationsDischarged).toList _ _ _ (by decide)
    (parseJsonAtom_formatOptNatJson e.obligationsDischarged ',' _ (by decide))]
  rw [parseJsonFieldsAux_step_comma _ "repair_rounds_used"
    (formatOptNatJson e.repairRoundsUsed).toList _ _ _ (by decide)
    (parseJsonAtom_formatOptNatJson e.repairRoundsUsed ',' _ (by decide))]
  rw [parseJsonFieldsAux_step_comma _ "early_stop" (formatEarlyStopJson e.earlyStop).toList _ _ _
    (by decide) (parseJsonAtom_formatEarlyStopJson e.earlyStop _)]
  rw [parseJsonFieldsAux_step_comma _ "verdict"
    (quoteJson (if e.verdictOk then "ok" else "error")).toList _
    (.str (if e.verdictOk then "ok" else "error")) _ (by decide)
    (parseJsonAtom_quoteJson (by cases e.verdictOk <;> (simp only [↓reduceIte, Bool.false_eq_true]; decide)) _)]
  rw [parseJsonFieldsAux_step_close _ "error_code" (formatOptStrJson e.errorCode).toList _ _
    (by decide) (parseJsonAtom_formatOptStrJson e.errorCode hcode ['}'])]
  rcases e with ⟨_, _, _, _, _, _, _, _, _, ec⟩
  cases ec <;> rfl

def ValidHistoryEntry (e : HistoryEntry) : Prop :=
  (∀ n, e.obligationsDischarged = some n → n ≤ 5) ∧
  (∀ n, e.repairRoundsUsed = some n → n ≤ 3) ∧
  (e.verdictOk = true ↔ e.errorCode = none) ∧
  (∀ s, e.errorCode = some s → s ∈ allowedErrorCodes)

theorem parseEntryLine_formatEntryJson (e : HistoryEntry)
    (hvalid : ValidHistoryEntry e) :
    parseEntryLine (formatEntryJson e) =
      .ok { e with project := sanitizeProjectName e.project } := by
  obtain ⟨hobBound, hrepBound, hvConsistent, hcodeAllowed⟩ := hvalid
  have hcodeSafe : ∀ s, e.errorCode = some s → SafeJsonString s :=
    fun s hs => allowedErrorCodes_safe (hcodeAllowed s hs)
  have hproj : parseProjectField (some (.str (sanitizeProjectName e.project))) =
      .ok (sanitizeProjectName e.project) := by
    simp [parseProjectField, isValidProjectName_sanitizeProjectName]
  have hmd : parseModeField (some (.str (formatModeOpt e.mode))) = .ok e.mode := by
    cases e.mode with
    | none => rfl
    | some m => cases m <;> rfl
  have hst : parseStatusField (some (.str (formatStatusOpt e.status))) = .ok e.status := by
    cases e.status with
    | none => rfl
    | some s => cases s <;> rfl
  have hex : parseExecutedField (some (match e.executed with | some b => .bool b | none => .null)) =
      .ok e.executed := by
    cases e.executed <;> rfl
  have hob : parseBoundedOptNatField "obligations_discharged" 5
      (some (match e.obligationsDischarged with | some n => .nat n | none => .null)) =
      .ok e.obligationsDischarged := by
    cases h : e.obligationsDischarged with
    | none => rfl
    | some n =>
      have hle := hobBound n h
      simp [parseBoundedOptNatField, hle]
  have hrep : parseBoundedOptNatField "repair_rounds_used" 3
      (some (match e.repairRoundsUsed with | some n => .nat n | none => .null)) =
      .ok e.repairRoundsUsed := by
    cases h : e.repairRoundsUsed with
    | none => rfl
    | some n =>
      have hle := hrepBound n h
      simp [parseBoundedOptNatField, hle]
  have hes : parseEarlyStopField
      (some (match e.earlyStop with
        | some .provedImpossible => .str "PROVED_IMPOSSIBLE"
        | some .externalBlocker => .str "EXTERNAL_BLOCKER"
        | none => .null)) = .ok e.earlyStop := by
    cases e.earlyStop with
    | none => rfl
    | some r => cases r <;> rfl
  have hvok : parseVerdictField (some (.str (if e.verdictOk then "ok" else "error"))) =
      .ok e.verdictOk := by
    cases e.verdictOk <;> rfl
  have hec : parseErrorCodeField
      (some (match e.errorCode with | some s => .str s | none => .null)) = .ok e.errorCode := by
    cases h : e.errorCode with
    | none => rfl
    | some s =>
      have ha : isAllowedErrorCode s = true := (isAllowedErrorCode_iff s).mpr (hcodeAllowed s h)
      simp [parseErrorCodeField, ha]
  have hcheckAllow : ∀ (v1 v2 v3 v4 v5 v6 v7 v8 v9 v10 : JsonAtom),
      checkAllowedHistoryKeys
        [ ("ts_unix", v1), ("project", v2), ("mode", v3), ("status", v4), ("executed", v5),
          ("obligations_discharged", v6), ("repair_rounds_used", v7), ("early_stop", v8),
          ("verdict", v9), ("error_code", v10) ] = .ok () := fun _ _ _ _ _ _ _ _ _ _ => rfl
  have hcon1 : (e.verdictOk && e.errorCode.isSome) = false := by
    cases hv : e.verdictOk with
    | false => rfl
    | true =>
      have hnone : e.errorCode = none := hvConsistent.mp hv
      simp [hnone]
  have hcon2 : (!e.verdictOk && e.errorCode.isNone) = false := by
    cases hv : e.verdictOk with
    | true => rfl
    | false =>
      cases hc : e.errorCode with
      | some _ => rfl
      | none =>
        have ht : e.verdictOk = true := hvConsistent.mpr hc
        rw [hv] at ht
        cases ht
  unfold parseEntryLine
  rw [parseJsonObject_formatEntryJson e hcodeSafe]
  simp only [hcheckAllow, findField, List.find?, beq_self_eq_true, Option.map_some,
    bind, Except.bind, pure, Except.pure]
  have hne1 : ("ts_unix" == "project") = false := rfl
  have hne2 : ("ts_unix" == "mode") = false := rfl
  have hne3 : ("project" == "mode") = false := rfl
  have hne4 : ("ts_unix" == "status") = false := rfl
  have hne5 : ("project" == "status") = false := rfl
  have hne6 : ("mode" == "status") = false := rfl
  have hne7 : ("ts_unix" == "executed") = false := rfl
  have hne8 : ("project" == "executed") = false := rfl
  have hne9 : ("mode" == "executed") = false := rfl
  have hne10 : ("status" == "executed") = false := rfl
  have hne11 : ("ts_unix" == "obligations_discharged") = false := rfl
  have hne12 : ("project" == "obligations_discharged") = false := rfl
  have hne13 : ("mode" == "obligations_discharged") = false := rfl
  have hne14 : ("status" == "obligations_discharged") = false := rfl
  have hne15 : ("executed" == "obligations_discharged") = false := rfl
  have hne16 : ("ts_unix" == "repair_rounds_used") = false := rfl
  have hne17 : ("project" == "repair_rounds_used") = false := rfl
  have hne18 : ("mode" == "repair_rounds_used") = false := rfl
  have hne19 : ("status" == "repair_rounds_used") = false := rfl
  have hne20 : ("executed" == "repair_rounds_used") = false := rfl
  have hne21 : ("obligations_discharged" == "repair_rounds_used") = false := rfl
  have hne22 : ("ts_unix" == "early_stop") = false := rfl
  have hne23 : ("project" == "early_stop") = false := rfl
  have hne24 : ("mode" == "early_stop") = false := rfl
  have hne25 : ("status" == "early_stop") = false := rfl
  have hne26 : ("executed" == "early_stop") = false := rfl
  have hne27 : ("obligations_discharged" == "early_stop") = false := rfl
  have hne28 : ("repair_rounds_used" == "early_stop") = false := rfl
  have hne29 : ("ts_unix" == "verdict") = false := rfl
  have hne30 : ("project" == "verdict") = false := rfl
  have hne31 : ("mode" == "verdict") = false := rfl
  have hne32 : ("status" == "verdict") = false := rfl
  have hne33 : ("executed" == "verdict") = false := rfl
  have hne34 : ("obligations_discharged" == "verdict") = false := rfl
  have hne35 : ("repair_rounds_used" == "verdict") = false := rfl
  have hne36 : ("early_stop" == "verdict") = false := rfl
  have hne37 : ("ts_unix" == "error_code") = false := rfl
  have hne38 : ("project" == "error_code") = false := rfl
  have hne39 : ("mode" == "error_code") = false := rfl
  have hne40 : ("status" == "error_code") = false := rfl
  have hne41 : ("executed" == "error_code") = false := rfl
  have hne42 : ("obligations_discharged" == "error_code") = false := rfl
  have hne43 : ("repair_rounds_used" == "error_code") = false := rfl
  have hne44 : ("early_stop" == "error_code") = false := rfl
  have hne45 : ("verdict" == "error_code") = false := rfl
  simp only [hne1, hne2, hne3, hne4, hne5, hne6, hne7, hne8, hne9, hne10,
    hne11, hne12, hne13, hne14, hne15, hne16, hne17, hne18, hne19, hne20,
    hne21, hne22, hne23, hne24, hne25, hne26, hne27, hne28, hne29, hne30,
    hne31, hne32, hne33, hne34, hne35, hne36, hne37, hne38, hne39, hne40,
    hne41, hne42, hne43, hne44, hne45,
    Option.map_some, hproj, hmd, hst, hex, hob, hrep, hes, hvok, hec,
    hcon1, hcon2, Bool.false_eq_true, ↓reduceIte]

theorem validateReport_bounds {r : Report} (h : validateReport r = .ok ()) :
    r.header.obligationsDischarged ≤ 5 ∧ r.header.repairRoundsUsed ≤ 3 := by
  unfold validateReport at h
  split at h
  · cases h
  · rename_i hob
    split at h
    · cases h
    · rename_i hrep
      omega

theorem auditReport_bounds {input : String} {r : Report} (h : auditReport input = .ok r) :
    r.header.obligationsDischarged ≤ 5 ∧ r.header.repairRoundsUsed ≤ 3 := by
  unfold auditReport at h
  split at h
  · cases h
  · split at h
    · cases h
    · dsimp only at h
      split at h
      · cases h
      · rename_i hval
        cases h
        exact validateReport_bounds hval

theorem parseObligationsValue_le {s : String} {n : Nat}
    (h : HardToVary.Header.parseObligationsValue s = some n) : n ≤ 5 := by
  unfold HardToVary.Header.parseObligationsValue at h
  split at h <;> cases h <;> decide

theorem parseRepairRoundsValue_le {s : String} {n : Nat}
    (h : HardToVary.Header.parseRepairRoundsValue s = some n) : n ≤ 3 := by
  unfold HardToVary.Header.parseRepairRoundsValue at h
  split at h <;> cases h <;> decide

theorem parseHeader_bounds {input : String} {h : Header}
    (hp : HardToVary.Header.parseHeader input = .ok h) :
    h.obligationsDischarged ≤ 5 ∧ h.repairRoundsUsed ≤ 3 := by
  unfold HardToVary.Header.parseHeader at hp
  split at hp
  · split at hp
    · cases hp
    · split at hp
      · cases hp
      · split at hp
        · cases hp
        · dsimp only at hp
          split at hp
          · cases hp
          · split at hp
            · cases hp
            · split at hp
              · cases hp
              · split at hp
                · cases hp
                · split at hp
                  · cases hp
                  · split at hp
                    · cases hp
                    · split at hp
                      · cases hp
                      · split at hp
                        · cases hp
                        · split at hp
                          · cases hp
                          · split at hp
                            · cases hp
                            · split at hp
                              · cases hp
                              · split at hp
                                · cases hp
                                · split at hp
                                  · cases hp
                                  · rename_i hobEq
                                    split at hp
                                    · cases hp
                                    · rename_i hrepEq
                                      split at hp
                                      · cases hp
                                        exact ⟨parseObligationsValue_le hobEq, parseRepairRoundsValue_le hrepEq⟩
                                      · split at hp
                                        · cases hp
                                        · cases hp
                                          exact ⟨parseObligationsValue_le hobEq, parseRepairRoundsValue_le hrepEq⟩
  · cases hp

theorem parseEntryLine_entryFromOk (ts : Nat) (project : String) (r : Report)
    (hob : r.header.obligationsDischarged ≤ 5)
    (hrep : r.header.repairRoundsUsed ≤ 3) :
    parseEntryLine (formatEntryJson (entryFromOk ts project r)) =
      .ok (entryFromOk ts project r) := by
  have hvalid : ValidHistoryEntry (entryFromOk ts project r) := by
    refine ⟨?_, ?_, ?_, ?_⟩
    · intro n hn
      simp only [entryFromOk, Option.some.injEq] at hn
      omega
    · intro n hn
      simp only [entryFromOk, Option.some.injEq] at hn
      omega
    · simp [entryFromOk]
    · intro s hs
      simp [entryFromOk] at hs
  rw [parseEntryLine_formatEntryJson _ hvalid]
  simp [entryFromOk, sanitizeProjectName_idempotent]

theorem parseEntryLine_entryFromOk_of_auditReport (ts : Nat) (project input : String)
    {r : Report} (haudit : auditReport input = .ok r) :
    parseEntryLine (formatEntryJson (entryFromOk ts project r)) =
      .ok (entryFromOk ts project r) := by
  obtain ⟨hob, hrep⟩ := auditReport_bounds haudit
  exact parseEntryLine_entryFromOk ts project r hob hrep

theorem parseEntryLine_entryFromError (ts : Nat) (project : String)
    (hdr? : Option Header) (err : AuditError)
    (hbounds : ∀ h, hdr? = some h → h.obligationsDischarged ≤ 5 ∧ h.repairRoundsUsed ≤ 3) :
    parseEntryLine (formatEntryJson (entryFromError ts project hdr? err)) =
      .ok (entryFromError ts project hdr? err) := by
  have hvalid : ValidHistoryEntry (entryFromError ts project hdr? err) := by
    refine ⟨?_, ?_, ?_, ?_⟩
    · intro n hn
      cases hdr? with
      | none => simp [entryFromError] at hn
      | some h =>
        simp only [entryFromError, Option.map_some, Option.some.injEq] at hn
        have hb := (hbounds h rfl).1
        omega
    · intro n hn
      cases hdr? with
      | none => simp [entryFromError] at hn
      | some h =>
        simp only [entryFromError, Option.map_some, Option.some.injEq] at hn
        have hb := (hbounds h rfl).2
        omega
    · simp [entryFromError]
    · intro s hs
      simp only [entryFromError, Option.some.injEq] at hs
      subst hs
      exact errorCodeName_mem_allowedErrorCodes err
  rw [parseEntryLine_formatEntryJson _ hvalid]
  simp [entryFromError, sanitizeProjectName_idempotent]

theorem parseEntryLine_entryFromError_of_parseHeader (ts : Nat) (project input : String)
    (err : AuditError) :
    let hdr? := match HardToVary.Header.parseHeader input with
      | .ok h => some h
      | .error _ => none
    parseEntryLine (formatEntryJson (entryFromError ts project hdr? err)) =
      .ok (entryFromError ts project hdr? err) := by
  dsimp only
  cases hp : HardToVary.Header.parseHeader input with
  | error _ =>
    exact parseEntryLine_entryFromError ts project none err (fun _ h => by cases h)
  | ok h =>
    exact parseEntryLine_entryFromError ts project (some h) err (fun h' heq => by
      cases heq
      exact parseHeader_bounds hp)

theorem parseEntryLine_sound {line : String} {e : HistoryEntry}
    (h : parseEntryLine line = .ok e) :
    ValidHistoryEntry e ∧ isValidProjectName e.project = true := by
  unfold parseEntryLine at h
  simp only [bind, Except.bind, pure, Except.pure] at h
  cases hobj : parseJsonObject line with
  | error _ => simp only [hobj] at h; cases h
  | ok fields =>
    simp only [hobj] at h
    cases hallow : checkAllowedHistoryKeys fields with
    | error _ => simp only [hallow] at h; cases h
    | ok _ =>
      simp only [hallow] at h
      cases hts : findField fields "ts_unix" with
      | none => simp only [hts] at h; cases h
      | some a =>
        simp only [hts] at h
        cases a with
        | str _ | bool _ | null => cases h
        | nat tsUnix =>
          dsimp only at h
          cases hproj : parseProjectField (findField fields "project") with
          | error _ => simp only [hproj] at h; cases h
          | ok project =>
            simp only [hproj] at h
            cases hmd : parseModeField (findField fields "mode") with
            | error _ => simp only [hmd] at h; cases h
            | ok mode =>
              simp only [hmd] at h
              cases hst : parseStatusField (findField fields "status") with
              | error _ => simp only [hst] at h; cases h
              | ok status =>
                simp only [hst] at h
                cases hex : parseExecutedField (findField fields "executed") with
                | error _ => simp only [hex] at h; cases h
                | ok executed =>
                  simp only [hex] at h
                  cases hob : parseBoundedOptNatField "obligations_discharged" 5
                      (findField fields "obligations_discharged") with
                  | error _ => simp only [hob] at h; cases h
                  | ok obligations =>
                    simp only [hob] at h
                    cases hrep : parseBoundedOptNatField "repair_rounds_used" 3
                        (findField fields "repair_rounds_used") with
                    | error _ => simp only [hrep] at h; cases h
                    | ok repairRounds =>
                      simp only [hrep] at h
                      cases hes : parseEarlyStopField (findField fields "early_stop") with
                      | error _ => simp only [hes] at h; cases h
                      | ok earlyStop =>
                        simp only [hes] at h
                        cases hv : parseVerdictField (findField fields "verdict") with
                        | error _ => simp only [hv] at h; cases h
                        | ok verdictOk =>
                          simp only [hv] at h
                          cases hec : parseErrorCodeField (findField fields "error_code") with
                          | error _ => simp only [hec] at h; cases h
                          | ok errorCode =>
                            simp only [hec] at h
                            split at h
                            · cases h
                            · rename_i hnot1
                              split at h
                              · cases h
                              · rename_i hnot2
                                cases h
                                have hprojValid : isValidProjectName project = true := by
                                  unfold parseProjectField at hproj
                                  split at hproj
                                  · split at hproj
                                    · rename_i hvP
                                      cases hproj
                                      exact hvP
                                    · cases hproj
                                  · cases hproj
                                have hobValid : ∀ n, obligations = some n → n ≤ 5 := by
                                  intro n hn
                                  unfold parseBoundedOptNatField at hob
                                  split at hob
                                  · split at hob
                                    · rename_i hle
                                      cases hob
                                      cases hn
                                      exact hle
                                    · cases hob
                                  · cases hob; cases hn
                                  · cases hob
                                have hrepValid : ∀ n, repairRounds = some n → n ≤ 3 := by
                                  intro n hn
                                  unfold parseBoundedOptNatField at hrep
                                  split at hrep
                                  · split at hrep
                                    · rename_i hle
                                      cases hrep
                                      cases hn
                                      exact hle
                                    · cases hrep
                                  · cases hrep; cases hn
                                  · cases hrep
                                have hcodeValid : ∀ s, errorCode = some s → s ∈ allowedErrorCodes := by
                                  intro s hs
                                  unfold parseErrorCodeField at hec
                                  split at hec
                                  · split at hec
                                    · rename_i ha
                                      cases hec
                                      cases hs
                                      exact (isAllowedErrorCode_iff s).mp ha
                                    · cases hec
                                  · cases hec; cases hs
                                  · cases hec
                                have hvCons : verdictOk = true ↔ errorCode = none := by
                                  constructor
                                  · intro ht
                                    cases hc : errorCode with
                                    | none => rfl
                                    | some _ =>
                                      exfalso
                                      exact hnot1 (by simp [ht, hc])
                                  · intro hn
                                    cases hvb : verdictOk with
                                    | true => rfl
                                    | false =>
                                      exfalso
                                      exact hnot2 (by simp [hvb, hn])
                                exact ⟨⟨hobValid, hrepValid, hvCons, hcodeValid⟩, hprojValid⟩

def formatHistoryLines : List HistoryEntry → String
  | [] => ""
  | e :: rest => formatEntryJson e ++ "\n" ++ formatHistoryLines rest

theorem splitLines_formatHistoryLines (entries : List HistoryEntry)
    (hcode : ∀ e ∈ entries, ∀ s, e.errorCode = some s → SafeJsonString s) :
    HardToVary.Header.splitLines (formatHistoryLines entries) =
      entries.map formatEntryJson ++ [""] := by
  induction entries with
  | nil => rfl
  | cons e rest ih =>
    obtain ⟨hnl, hcr⟩ := formatEntryJson_no_nl_cr e (hcode e List.mem_cons_self)
    simp only [formatHistoryLines, List.map_cons, List.cons_append]
    rw [splitLines_append_nl (formatEntryJson e) (formatHistoryLines rest) hnl hcr]
    exact congrArg (formatEntryJson e :: ·)
      (ih (fun x hx => hcode x (List.mem_cons_of_mem _ hx)))

theorem parseHistoryLinesAux_formatEntries (lineNo : Nat) (entries : List HistoryEntry)
    (hsan : ∀ e ∈ entries, e.project = sanitizeProjectName e.project)
    (hvalid : ∀ e ∈ entries, ValidHistoryEntry e) :
    parseHistoryLinesAux lineNo (entries.map formatEntryJson ++ [""]) = .ok entries := by
  induction entries generalizing lineNo with
  | nil => rfl
  | cons e rest ih =>
    simp only [List.map_cons, List.cons_append]
    unfold parseHistoryLinesAux
    have hnonEmpty : (skipWs (formatEntryJson e).toList).isEmpty = false := by
      unfold formatEntryJson
      simp only [String.toList_append, List.append_assoc]
      have hopen : ("{\"ts_unix\":".toList : List Char) =
          '{' :: '"' :: 't' :: 's' :: '_' :: 'u' :: 'n' :: 'i' :: 'x' :: '"' :: ':' :: [] := rfl
      rw [hopen]
      rfl
    rw [hnonEmpty]
    simp only [Bool.false_eq_true, ↓reduceIte]
    rw [parseEntryLine_formatEntryJson e (hvalid e List.mem_cons_self)]
    have heq : { e with project := sanitizeProjectName e.project } = e := by
      have hp := hsan e List.mem_cons_self
      cases e
      simp only at hp ⊢
      rw [← hp]
    rw [heq]
    dsimp only
    rw [ih (lineNo + 1)
      (fun x hx => hsan x (List.mem_cons_of_mem _ hx))
      (fun x hx => hvalid x (List.mem_cons_of_mem _ hx))]

theorem parseHistoryContent_formatHistoryLines (entries : List HistoryEntry)
    (hsan : ∀ e ∈ entries, e.project = sanitizeProjectName e.project)
    (hvalid : ∀ e ∈ entries, ValidHistoryEntry e) :
    parseHistoryContent (formatHistoryLines entries) = .ok entries := by
  unfold parseHistoryContent
  have hcode : ∀ e ∈ entries, ∀ s, e.errorCode = some s → SafeJsonString s :=
    fun e he s hs => allowedErrorCodes_safe ((hvalid e he).2.2.2 s hs)
  rw [splitLines_formatHistoryLines entries hcode]
  exact parseHistoryLinesAux_formatEntries 1 entries hsan hvalid

theorem incrementCode_sum (code : String) (xs : List (String × Nat)) :
    ((incrementCode code xs).map Prod.snd).sum = (xs.map Prod.snd).sum + 1 := by
  induction xs with
  | nil => rfl
  | cons p rest ih =>
    rcases p with ⟨c, n⟩
    unfold incrementCode
    split
    · simp; omega
    · simp [ih]; omega

theorem insertSortedCode_sum (item : String × Nat) (xs : List (String × Nat)) :
    ((insertSortedCode item xs).map Prod.snd).sum = item.2 + (xs.map Prod.snd).sum := by
  induction xs with
  | nil => simp [insertSortedCode]
  | cons head rest ih =>
    unfold insertSortedCode
    split
    · simp
    · simp [ih]; omega

theorem sortErrorCodes_sum (xs : List (String × Nat)) :
    ((sortErrorCodes xs).map Prod.snd).sum = (xs.map Prod.snd).sum := by
  induction xs with
  | nil => rfl
  | cons head rest ih =>
    simp [sortErrorCodes, insertSortedCode_sum, ih]

theorem foldl_accumulateStats_invariants (entries : List HistoryEntry) (acc : StatsSummary) :
    let res := entries.foldl accumulateStats acc
    res.total = acc.total + entries.length ∧
    res.okCount = acc.okCount + (entries.filter (·.verdictOk)).length ∧
    res.errorCount = acc.errorCount + (entries.filter (!·.verdictOk)).length ∧
    res.modeFormalProof + res.modeEmpirical + res.modeUnknown =
      acc.modeFormalProof + acc.modeEmpirical + acc.modeUnknown + entries.length ∧
    res.statusVerified + res.statusPartial + res.statusFailed + res.statusUnknown =
      acc.statusVerified + acc.statusPartial + acc.statusFailed + acc.statusUnknown + entries.length ∧
    res.earlyStopProvedImpossible + res.earlyStopExternalBlocker + res.earlyStopNone =
      acc.earlyStopProvedImpossible + acc.earlyStopExternalBlocker + acc.earlyStopNone + entries.length ∧
    res.repairRoundsCount ≤ acc.repairRoundsCount + entries.length ∧
    (res.errorCodes.map Prod.snd).sum =
      (acc.errorCodes.map Prod.snd).sum + (entries.filter (·.errorCode.isSome)).length := by
  induction entries generalizing acc with
  | nil => simp
  | cons e rest ih =>
    rcases e with ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩
    simp only [List.foldl_cons, List.length_cons, List.filter_cons]
    obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8⟩ :=
      ih (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩)
    have hmode :
        (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).modeFormalProof +
          (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).modeEmpirical +
          (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).modeUnknown =
        acc.modeFormalProof + acc.modeEmpirical + acc.modeUnknown + 1 := by
      cases md with
      | none => simp [accumulateStats]; omega
      | some m => cases m <;> (simp [accumulateStats]; omega)
    have hstatus :
        (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).statusVerified +
          (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).statusPartial +
          (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).statusFailed +
          (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).statusUnknown =
        acc.statusVerified + acc.statusPartial + acc.statusFailed + acc.statusUnknown + 1 := by
      cases st with
      | none => simp [accumulateStats]; omega
      | some s => cases s <;> (simp [accumulateStats]; omega)
    have hes :
        (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).earlyStopProvedImpossible +
          (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).earlyStopExternalBlocker +
          (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).earlyStopNone =
        acc.earlyStopProvedImpossible + acc.earlyStopExternalBlocker + acc.earlyStopNone + 1 := by
      cases es with
      | none => simp [accumulateStats]; omega
      | some r => cases r <;> (simp [accumulateStats]; omega)
    have hrep :
        (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).repairRoundsCount ≤
          acc.repairRoundsCount + 1 := by
      cases rep <;> simp [accumulateStats]
    have hok :
        (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).okCount +
            (rest.filter (·.verdictOk)).length =
          acc.okCount +
            ((if vok then ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩ :: rest.filter (·.verdictOk)
              else rest.filter (·.verdictOk)).length) := by
      cases vok with
      | false => simp [accumulateStats]
      | true => simp [accumulateStats]; omega
    have herr :
        (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).errorCount +
            (rest.filter (!·.verdictOk)).length =
          acc.errorCount +
            ((if (!vok) then ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩ :: rest.filter (!·.verdictOk)
              else rest.filter (!·.verdictOk)).length) := by
      cases vok with
      | true => simp [accumulateStats]
      | false => simp [accumulateStats]; omega
    have hcodes :
        ((accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).errorCodes.map Prod.snd).sum +
            (rest.filter (·.errorCode.isSome)).length =
          (acc.errorCodes.map Prod.snd).sum +
            ((if ec.isSome then ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩ :: rest.filter (·.errorCode.isSome)
              else rest.filter (·.errorCode.isSome)).length) := by
      cases ec with
      | none => simp [accumulateStats]
      | some code => simp [accumulateStats, incrementCode_sum]; omega
    have htot :
        (accumulateStats acc ⟨ts, proj, md, st, ex, ob, rep, es, vok, ec⟩).total =
          acc.total + 1 := rfl
    refine ⟨by omega,
      by rw [h2, hok],
      by rw [h3, herr],
      by omega,
      by omega,
      by omega,
      by omega,
      by rw [h8, hcodes]⟩

theorem summarizeHistory_total (entries : List HistoryEntry) :
    (summarizeHistory entries).total = entries.length := by
  have h := (foldl_accumulateStats_invariants entries emptyStats).1
  simpa [summarizeHistory, emptyStats] using h

theorem summarizeHistory_okCount (entries : List HistoryEntry) :
    (summarizeHistory entries).okCount = (entries.filter (·.verdictOk)).length := by
  have h := (foldl_accumulateStats_invariants entries emptyStats).2.1
  simpa [summarizeHistory, emptyStats] using h

theorem summarizeHistory_errorCount (entries : List HistoryEntry) :
    (summarizeHistory entries).errorCount = (entries.filter (!·.verdictOk)).length := by
  have h := (foldl_accumulateStats_invariants entries emptyStats).2.2.1
  simpa [summarizeHistory, emptyStats] using h

theorem summarizeHistory_ok_add_error (entries : List HistoryEntry) :
    (summarizeHistory entries).okCount + (summarizeHistory entries).errorCount = entries.length := by
  rw [summarizeHistory_okCount, summarizeHistory_errorCount]
  induction entries with
  | nil => rfl
  | cons e rest ih =>
    cases hv : e.verdictOk <;> (simp [hv]; omega)

theorem summarizeHistory_modes_sum (entries : List HistoryEntry) :
    (summarizeHistory entries).modeFormalProof + (summarizeHistory entries).modeEmpirical +
      (summarizeHistory entries).modeUnknown = entries.length := by
  have h := (foldl_accumulateStats_invariants entries emptyStats).2.2.2.1
  simpa [summarizeHistory, emptyStats] using h

theorem summarizeHistory_statuses_sum (entries : List HistoryEntry) :
    (summarizeHistory entries).statusVerified + (summarizeHistory entries).statusPartial +
      (summarizeHistory entries).statusFailed + (summarizeHistory entries).statusUnknown =
      entries.length := by
  have h := (foldl_accumulateStats_invariants entries emptyStats).2.2.2.2.1
  simpa [summarizeHistory, emptyStats] using h

theorem summarizeHistory_earlyStops_sum (entries : List HistoryEntry) :
    (summarizeHistory entries).earlyStopProvedImpossible +
      (summarizeHistory entries).earlyStopExternalBlocker +
      (summarizeHistory entries).earlyStopNone = entries.length := by
  have h := (foldl_accumulateStats_invariants entries emptyStats).2.2.2.2.2.1
  simpa [summarizeHistory, emptyStats] using h

theorem summarizeHistory_repairRoundsCount_le (entries : List HistoryEntry) :
    (summarizeHistory entries).repairRoundsCount ≤ entries.length := by
  have h := (foldl_accumulateStats_invariants entries emptyStats).2.2.2.2.2.2.1
  simpa [summarizeHistory, emptyStats] using h

theorem summarizeHistory_errorCodes_sum (entries : List HistoryEntry) :
    ((summarizeHistory entries).errorCodes.map Prod.snd).sum =
      (entries.filter (·.errorCode.isSome)).length := by
  have h := (foldl_accumulateStats_invariants entries emptyStats).2.2.2.2.2.2.2
  simp only [summarizeHistory, sortErrorCodes_sum]
  simpa [emptyStats] using h

end HardToVary.History
