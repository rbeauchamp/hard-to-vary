module

public import HardToVary.Types
public import HardToVary.Header
public import HardToVary.Validate
public import HardToVary.History

@[expose] public section

namespace HardToVary.CLI

open HardToVary
open HardToVary.Validate
open HardToVary.History

def toolVersion : String := "0.1.0"

def formatStatus : Status → String
  | .verified => "VERIFIED"
  | .partial_ => "PARTIAL"
  | .failed => "FAILED"

def formatMode : Mode → String
  | .formalProof => "FORMAL_PROOF"
  | .empirical => "EMPIRICAL"

def formatEarlyStop : EarlyStopReason → String
  | .provedImpossible => "PROVED_IMPOSSIBLE"
  | .externalBlocker => "EXTERNAL_BLOCKER"

def formatSectionKind : SectionKind → String
  | .framework => "Framework"
  | .executionEvidence => "Execution Evidence"
  | .codePremiseChecks => "Code Premise Checks"
  | .minimality => "Minimality"
  | .localRigidity => "Local Rigidity"
  | .novelReach => "Novel Reach"
  | .trustedComputingBase => "Trusted Computing Base"
  | .globalLimits => "Global Limits"
  | .falsificationProtocol => "Falsification Protocol"
  | .failClosedDiagnosis => "Fail-Closed Diagnosis"
  | .iterationLog => "Iteration Log"

def formatHeaderError : HeaderError → String
  | .missingOpeningFence => "header: missing opening ```yaml fence on line 1"
  | .missingClosingFence => "header: missing closing ``` fence"
  | .malformedLine line => s!"header: malformed line (expected 'KEY: value'): {line}"
  | .unknownKey key => s!"header: unknown key '{key}'"
  | .duplicateKey key => s!"header: duplicate key '{key}'"
  | .missingKey key => s!"header: missing required key '{key}'"
  | .invalidStatus value => s!"header: invalid STATUS '{value}' (expected VERIFIED, PARTIAL, or FAILED)"
  | .invalidMode value => s!"header: invalid MODE '{value}' (expected FORMAL_PROOF or EMPIRICAL)"
  | .invalidExecuted value => s!"header: invalid EXECUTED '{value}' (expected true or false)"
  | .invalidTooling value => s!"header: invalid TOOLING '{value}'"
  | .unexecutedNonNoneTooling value => s!"header: EXECUTED is false but TOOLING is '{value}' (expected 'none')"
  | .invalidObligationsDischarged value => s!"header: invalid OBLIGATIONS_DISCHARGED '{value}' (expected 0/5..5/5)"
  | .invalidRepairRoundsUsed value => s!"header: invalid REPAIR_ROUNDS_USED '{value}' (expected 0/3..3/3)"
  | .invalidEarlyStop value => s!"header: invalid EARLY_STOP '{value}' (expected PROVED_IMPOSSIBLE or EXTERNAL_BLOCKER)"

def formatSectionsError : SectionsError → String
  | .unclosedCodeFence => "sections: unclosed backtick code fence"
  | .unknownHeading heading => s!"sections: unrecognized section heading '## {heading}'"
  | .duplicateSection kind => s!"sections: duplicate section '## {formatSectionKind kind}'"
  | .emptySectionBody kind => s!"sections: empty body in section '## {formatSectionKind kind}'"

def formatValidationError : ValidationError → String
  | .obligationsOutOfRange count => s!"validation: OBLIGATIONS_DISCHARGED {count} exceeds 5"
  | .repairRoundsOutOfRange rounds => s!"validation: REPAIR_ROUNDS_USED {rounds} exceeds 3"
  | .invalidTooling value => s!"validation: invalid TOOLING '{value}'"
  | .unexecutedNonNoneTooling value => s!"validation: EXECUTED is false but TOOLING is '{value}' (expected 'none')"
  | .verifiedWithoutExecution => "validation: STATUS is VERIFIED but EXECUTED is false"
  | .verifiedWithNoneTooling => "validation: STATUS is VERIFIED but TOOLING is 'none'"
  | .verifiedIncompleteObligations count => s!"validation: STATUS is VERIFIED but OBLIGATIONS_DISCHARGED is {count}/5 (expected 5/5)"
  | .nonVerifiedFullObligations st => s!"validation: STATUS is {formatStatus st} but OBLIGATIONS_DISCHARGED is 5/5 (expected < 5/5)"
  | .earlyStopOnVerified => "validation: EARLY_STOP is forbidden when STATUS is VERIFIED"
  | .prematureFormalProofExit => "validation: executed non-VERIFIED FORMAL_PROOF report must exhaust 3/3 repair rounds or declare EARLY_STOP"
  | .duplicateSection kind => s!"validation: duplicate section '## {formatSectionKind kind}'"
  | .emptySectionBody kind => s!"validation: empty body in section '## {formatSectionKind kind}'"
  | .missingRequiredSection kind => s!"validation: missing required section '## {formatSectionKind kind}'"

def formatAuditError : AuditError → String
  | .header err => formatHeaderError err
  | .sections err => formatSectionsError err
  | .validation err => formatValidationError err

def errorStage : AuditError → String
  | .header _ => "header"
  | .sections _ => "sections"
  | .validation _ => "validation"

def joinJsonArray (items : List String) : String :=
  "[" ++ String.intercalate "," items ++ "]"

def formatReportJson (r : Report) : String :=
  let secs := joinJsonArray (r.sections.map fun s => quoteJson (formatSectionKind s.kind))
  let execStr := if r.header.executed then "true" else "false"
  let earlyStopJson := match r.header.earlyStop with
    | none => "null"
    | some reason => quoteJson (formatEarlyStop reason)
  "{\"ok\":true" ++
    ",\"status\":" ++ quoteJson (formatStatus r.header.status) ++
    ",\"mode\":" ++ quoteJson (formatMode r.header.mode) ++
    ",\"executed\":" ++ execStr ++
    ",\"tooling\":" ++ quoteJson r.header.tooling ++
    ",\"obligations_discharged\":" ++ toString r.header.obligationsDischarged ++
    ",\"repair_rounds_used\":" ++ toString r.header.repairRoundsUsed ++
    ",\"early_stop\":" ++ earlyStopJson ++
    ",\"sections\":" ++ secs ++ "}"

def formatErrorJson (err : AuditError) : String :=
  "{\"ok\":false" ++
    ",\"stage\":" ++ quoteJson (errorStage err) ++
    ",\"error_code\":" ++ quoteJson (errorCodeName err) ++
    ",\"error\":" ++ quoteJson (formatAuditError err) ++ "}"

def formatReportText (r : Report) : String :=
  let execStr := if r.header.executed then "true" else "false"
  let esPart := match r.header.earlyStop with
    | none => ""
    | some reason => s!" early_stop={formatEarlyStop reason}"
  s!"ok: status={formatStatus r.header.status} mode={formatMode r.header.mode} executed={execStr} tooling={r.header.tooling} obligations={r.header.obligationsDischarged}/5 repair_rounds={r.header.repairRoundsUsed}/3{esPart} sections={r.sections.length}"

def formalProofTemplate : String :=
  "```yaml\n" ++
  "STATUS: PARTIAL\n" ++
  "MODE: FORMAL_PROOF\n" ++
  "EXECUTED: false\n" ++
  "TOOLING: none\n" ++
  "OBLIGATIONS_DISCHARGED: 0/5\n" ++
  "REPAIR_ROUNDS_USED: 0/3\n" ++
  "```\n\n" ++
  "## Framework\n" ++
  "TODO: Lock the problem statement, background assumptions (Gamma), observations/target (O), and candidate explanatory core (E).\n\n" ++
  "## Execution Evidence\n" ++
  "TODO: Replace EXECUTED: false and TOOLING: none after running your real Lean/verifier commands, and paste exact commands and raw outputs here.\n\n" ++
  "## Minimality\n" ++
  "TODO: For each premise in E, state what breaks when that premise is removed (required once STATUS reaches VERIFIED).\n\n" ++
  "## Local Rigidity\n" ++
  "TODO: Show how small variations to E break entailment or consistency (required once STATUS reaches VERIFIED).\n\n" ++
  "## Novel Reach\n" ++
  "TODO: State a non-trivial consequence or prediction beyond O (required once STATUS reaches VERIFIED).\n\n" ++
  "## Trusted Computing Base\n" ++
  "TODO: List the toolchain, axioms, and unverified boundaries trusted by this proof.\n\n" ++
  "## Global Limits\n" ++
  "TODO: State the scope boundary and conditions under which this explanation does not apply.\n\n" ++
  "## Falsification Protocol\n" ++
  "TODO: Provide a concrete executable check that would falsify this explanation.\n\n" ++
  "## Iteration Log\n" ++
  "- Round 0 (template): Replace placeholders, run real tools, iterate up to 3 bounded repair rounds on any failing required check, and update header counts.\n\n" ++
  "## Fail-Closed Diagnosis\n" ++
  "TODO: Remove this section once STATUS reaches VERIFIED (5/5); otherwise state the exact unverified obligation and blocker."

def empiricalTemplate : String :=
  "```yaml\n" ++
  "STATUS: PARTIAL\n" ++
  "MODE: EMPIRICAL\n" ++
  "EXECUTED: false\n" ++
  "TOOLING: none\n" ++
  "OBLIGATIONS_DISCHARGED: 0/5\n" ++
  "REPAIR_ROUNDS_USED: 0/3\n" ++
  "```\n\n" ++
  "## Framework\n" ++
  "TODO: Lock the failure symptom, system scope, and candidate root-cause explanation.\n\n" ++
  "## Execution Evidence\n" ++
  "TODO: Replace EXECUTED: false and TOOLING: none after running real diagnostics, and paste exact commands and raw outputs here.\n\n" ++
  "## Code Premise Checks\n" ++
  "TODO: Record each code/runtime premise verified directly against the system (required in EMPIRICAL mode).\n\n" ++
  "## Minimality\n" ++
  "TODO: Show why each causal premise is necessary and no simpler mechanism explains all observations (required in EMPIRICAL mode).\n\n" ++
  "## Novel Reach\n" ++
  "TODO: State and check a novel diagnostic prediction separating this root cause from rivals (required in EMPIRICAL mode).\n\n" ++
  "## Trusted Computing Base\n" ++
  "TODO: List the instrumentation, environment assumptions, and unverified layers trusted by this diagnosis.\n\n" ++
  "## Global Limits\n" ++
  "TODO: State the boundary conditions where this diagnosis does not apply.\n\n" ++
  "## Falsification Protocol\n" ++
  "TODO: Provide a concrete experiment or check that would refute this diagnosis.\n\n" ++
  "## Iteration Log\n" ++
  "- Round 0 (template): Replace placeholders, run real diagnostics, iterate up to 3 bounded repair rounds on any failing mandatory check, and update header counts.\n\n" ++
  "## Fail-Closed Diagnosis\n" ++
  "TODO: State what remains unverified, or remove this section only if all 5/5 obligations are formally discharged."

def usageText : String :=
  "Usage:\n" ++
  "  hard-to-vary check <file|-> [--json] [--no-record] [--history <path>]\n" ++
  "  hard-to-vary audit <file|-> [--json] [--no-record] [--history <path>]\n" ++
  "  hard-to-vary init --mode <formal-proof|empirical>\n" ++
  "  hard-to-vary stats [--history <path>] [--json]\n" ++
  "  hard-to-vary --version\n" ++
  "  hard-to-vary --help"

inductive Command where
  | version
  | help
  | audit (path : String) (asJson : Bool) (noRecord : Bool) (historyPath? : Option String)
  | init (mode : Mode)
  | stats (historyPath? : Option String) (asJson : Bool)
  deriving @[expose] DecidableEq, @[expose] Repr

def parseAuditArgs (args : List String) (path? : Option String) (asJson : Bool)
    (noRecord : Bool) (historyPath? : Option String) : Except String Command :=
  match args with
  | [] =>
      match path? with
      | some p => .ok (.audit p asJson noRecord historyPath?)
      | none => .error "missing report path (pass a file path or '-' for stdin)"
  | "--json" :: rest => parseAuditArgs rest path? true noRecord historyPath?
  | "--no-record" :: rest => parseAuditArgs rest path? asJson true historyPath?
  | "--history" :: p :: rest => parseAuditArgs rest path? asJson noRecord (some p)
  | ["--history"] => .error "missing path after '--history'"
  | arg :: rest =>
      if arg != "-" && arg.startsWith "-" then
        .error s!"unknown flag '{arg}'"
      else
        match path? with
        | none => parseAuditArgs rest (some arg) asJson noRecord historyPath?
        | some _ => .error s!"unexpected extra argument '{arg}'"

def parseInitMode (raw : String) : Option Mode :=
  match raw with
  | "formal-proof" | "FORMAL_PROOF" => some .formalProof
  | "empirical" | "EMPIRICAL" => some .empirical
  | _ => none

def parseInitArgs (args : List String) (mode? : Option Mode) : Except String Command :=
  match args with
  | [] =>
      match mode? with
      | some md => .ok (.init md)
      | none => .error "missing '--mode formal-proof|empirical'"
  | "--mode" :: raw :: rest =>
      match parseInitMode raw with
      | some md => parseInitArgs rest (some md)
      | none => .error s!"invalid mode '{raw}' (expected 'formal-proof' or 'empirical')"
  | ["--mode"] => .error "missing value after '--mode' (expected 'formal-proof' or 'empirical')"
  | arg :: rest =>
      if arg.startsWith "--mode=" then
        let raw := (arg.drop 7).toString
        match parseInitMode raw with
        | some md => parseInitArgs rest (some md)
        | none => .error s!"invalid mode '{raw}' (expected 'formal-proof' or 'empirical')"
      else
        .error s!"unknown argument '{arg}' for 'init'"

def parseStatsArgs (args : List String) (historyPath? : Option String) (asJson : Bool) :
    Except String Command :=
  match args with
  | [] => .ok (.stats historyPath? asJson)
  | "--json" :: rest => parseStatsArgs rest historyPath? true
  | "--history" :: p :: rest => parseStatsArgs rest (some p) asJson
  | ["--history"] => .error "missing path after '--history'"
  | arg :: _ => .error s!"unknown argument '{arg}' for 'stats'"

def parseArgs : List String → Except String Command
  | ["--version"] | ["-V"] => .ok .version
  | ["--help"] | ["-h"] => .ok .help
  | "audit" :: rest => parseAuditArgs rest none false false none
  | "check" :: rest => parseAuditArgs rest none false false none
  | "init" :: rest => parseInitArgs rest none
  | "stats" :: rest => parseStatsArgs rest none false
  | [] => .error "missing command (expected 'check', 'audit', 'init', 'stats', '--version', or '--help')"
  | cmd :: _ => .error s!"unknown command '{cmd}' (expected 'check', 'audit', 'init', 'stats', '--version', or '--help')"

def readInput (path : String) : IO (Except String String) := do
  if path == "-" then
    let stdin ← IO.getStdin
    let content ← stdin.readToEnd
    return .ok content
  else
    try
      let content ← IO.FS.readFile path
      return .ok content
    catch err =>
      return .error s!"failed to read '{path}': {err}"

def resolveHistoryPath (override? : Option String) : IO (Option System.FilePath) := do
  match override? with
  | some p => return some (System.FilePath.mk p)
  | none => defaultHistoryPath

def recordOutcome (noRecord : Bool) (historyPath? : Option String) (content : String)
    (outcome : Except AuditError Report) : IO Unit := do
  if noRecord then
    return
  match ← resolveHistoryPath historyPath? with
  | none => return
  | some path =>
      let tsUnix ← currentUnixSeconds
      let project ← currentProjectName
      let entry := match outcome with
        | .ok report => entryFromOk tsUnix project report
        | .error err =>
            let hdr? := match HardToVary.Header.parseHeader content with
              | .ok h => some h
              | .error _ => none
            entryFromError tsUnix project hdr? err
      match ← appendHistoryEntry path entry with
      | .ok () => pure ()
      | .error warn => IO.eprintln s!"hard-to-vary: warning: {warn}"

def run (args : List String) : IO UInt32 := do
  match parseArgs args with
  | .error msg =>
      IO.eprintln s!"hard-to-vary: {msg}"
      IO.eprintln usageText
      return 1
  | .ok .version =>
      IO.println s!"hard-to-vary {toolVersion} (Lean {Lean.versionString})"
      return 0
  | .ok .help =>
      IO.println usageText
      return 0
  | .ok (.init mode) =>
      match mode with
      | .formalProof => IO.println formalProofTemplate
      | .empirical => IO.println empiricalTemplate
      return 0
  | .ok (.stats historyPath? asJson) =>
      match ← resolveHistoryPath historyPath? with
      | none =>
          let summary := emptyStats
          if asJson then
            IO.println (formatStatsJson summary)
          else
            IO.println (formatStatsText summary)
          return 0
      | some path =>
          match ← loadHistoryStats path with
          | .ok summary =>
              if asJson then
                IO.println (formatStatsJson summary)
              else
                IO.println (formatStatsText summary)
              return 0
          | .error msg =>
              if asJson then
                IO.println ("{\"ok\":false,\"stage\":\"history\",\"error\":" ++ quoteJson msg ++ "}")
              else
                IO.eprintln s!"hard-to-vary: {msg}"
              return 1
  | .ok (.audit path asJson noRecord historyPath?) =>
      match ← readInput path with
      | .error msg =>
          if asJson then
            IO.println ("{\"ok\":false,\"stage\":\"io\",\"error\":" ++ quoteJson msg ++ "}")
          else
            IO.eprintln s!"hard-to-vary: {msg}"
          return 1
      | .ok content =>
          let outcome := auditReport content
          recordOutcome noRecord historyPath? content outcome
          match outcome with
          | .ok report =>
              if asJson then
                IO.println (formatReportJson report)
              else
                IO.println (formatReportText report)
              return 0
          | .error err =>
              if asJson then
                IO.println (formatErrorJson err)
              else
                IO.eprintln s!"hard-to-vary: {formatAuditError err}"
              return 1

end HardToVary.CLI
