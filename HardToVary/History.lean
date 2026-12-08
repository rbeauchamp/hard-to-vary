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

def parseJsonStringAux (acc : List Char) : List Char → Except String (String × List Char)
  | [] => .error "unterminated JSON string"
  | '"' :: rest => .ok (String.ofList acc.reverse, rest)
  | '\\' :: '"' :: rest => parseJsonStringAux ('"' :: acc) rest
  | '\\' :: '\\' :: rest => parseJsonStringAux ('\\' :: acc) rest
  | '\\' :: '/' :: rest => parseJsonStringAux ('/' :: acc) rest
  | '\\' :: 'n' :: rest => parseJsonStringAux ('\n' :: acc) rest
  | '\\' :: 'r' :: rest => parseJsonStringAux ('\r' :: acc) rest
  | '\\' :: 't' :: rest => parseJsonStringAux ('\t' :: acc) rest
  | '\\' :: 'u' :: h1 :: h2 :: h3 :: h4 :: rest =>
      match hexVal h1, hexVal h2, hexVal h3, hexVal h4 with
      | some d1, some d2, some d3, some d4 =>
          let code := d1 * 4096 + d2 * 256 + d3 * 16 + d4
          parseJsonStringAux (Char.ofNat code :: acc) rest
      | _, _, _, _ => .error "invalid \\u escape in JSON string"
  | '\\' :: _ => .error "unsupported escape in JSON string"
  | c :: rest => parseJsonStringAux (c :: acc) rest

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
  | c :: rest =>
      let n := c.toNat
      if 48 ≤ n && n ≤ 57 then
        let (v, rem) := parseNatDigits (n - 48) rest
        .ok (.nat v, rem)
      else
        .error s!"unexpected JSON value starting with '{c}'"
  | [] => .error "unexpected end of JSON value"

def parseJsonFieldsAux : Nat → List Char → List (String × JsonAtom) →
    Except String (List (String × JsonAtom))
  | 0, _, _ => .error "JSON object exceeds nesting/field bound"
  | fuel + 1, cs, acc =>
      match skipWs cs with
      | '}' :: rest =>
          if (skipWs rest).isEmpty then .ok acc.reverse
          else .error "trailing content after JSON object"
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
      | _ => .error "expected JSON string key or '}'"

def parseJsonObject (line : String) : Except String (List (String × JsonAtom)) :=
  let cs := skipWs line.toList
  match cs with
  | '{' :: rest => parseJsonFieldsAux (rest.length + 1) rest []
  | _ => .error "expected JSON object starting with '{'"

def findField (fields : List (String × JsonAtom)) (k : String) : Option JsonAtom :=
  (fields.find? (fun p => p.1 == k)).map Prod.snd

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

def parseOptNatField (name : String) : Option JsonAtom → Except String (Option Nat)
  | some (.nat n) => .ok (some n)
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
  | some (.str s) => .ok (some s)
  | some .null => .ok none
  | _ => .error "invalid or missing 'error_code' field"

def parseEntryLine (line : String) : Except String HistoryEntry := do
  let fields ← parseJsonObject line
  let tsUnix ← match findField fields "ts_unix" with
    | some (.nat n) => .ok n
    | _ => .error "invalid or missing 'ts_unix' field"
  let project ← match findField fields "project" with
    | some (.str s) => .ok s
    | _ => .error "invalid or missing 'project' field"
  let mode ← parseModeField (findField fields "mode")
  let status ← parseStatusField (findField fields "status")
  let executed ← parseExecutedField (findField fields "executed")
  let obligations ← parseOptNatField "obligations_discharged" (findField fields "obligations_discharged")
  let repairRounds ← parseOptNatField "repair_rounds_used" (findField fields "repair_rounds_used")
  let earlyStop ← parseEarlyStopField (findField fields "early_stop")
  let verdictOk ← parseVerdictField (findField fields "verdict")
  let errorCode ← parseErrorCodeField (findField fields "error_code")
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
    let topLines := (s.errorCodes.take 10).map fun (c, n) => s!"  {c}: {n}"
    header ++ "\ntop_error_codes:\n" ++ String.intercalate "\n" topLines

def loadHistoryStats (path : System.FilePath) : IO (Except String StatsSummary) := do
  if !(← path.pathExists) then
    return .ok emptyStats
  try
    let content ← IO.FS.readFile path
    match parseHistoryContent content with
    | .ok entries => return .ok (summarizeHistory entries)
    | .error err => return .error err
  catch err =>
    return .error s!"failed to read history '{path}': {err}"

end HardToVary.History
