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

def toolVersion : String := "0.2.0"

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
  | .unclosedCodeFence => "sections: unclosed or malformed code fence"
  | .unknownHeading heading =>
      let trimmed := String.ofList (heading.toList.dropWhile (· == ' '))
      if trimmed.startsWith "##" &&
          (heading.startsWith " " || heading == "##" || heading.startsWith "##\t") then
        s!"sections: unrecognized section heading '{heading}'"
      else
        s!"sections: unrecognized section heading '## {heading}'"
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

def renderTemplateSections : List (SectionKind × String) → List String
  | [] => []
  | [(kind, body)] => ["## " ++ formatSectionKind kind, body]
  | (kind, body) :: rest => ("## " ++ formatSectionKind kind) :: body :: "" :: renderTemplateSections rest

def templateHeaderLines (modeStr : String) : List String :=
  [ "```yaml"
  , "STATUS: PARTIAL"
  , "MODE: " ++ modeStr
  , "EXECUTED: false"
  , "TOOLING: none"
  , "OBLIGATIONS_DISCHARGED: 0/5"
  , "REPAIR_ROUNDS_USED: 0/3"
  , "```" ]

def formalProofHeaderLines : List String :=
  templateHeaderLines "FORMAL_PROOF"

def formalProofTemplateSections : List (SectionKind × String) :=
  [ (.framework,
      "TODO: Lock the problem statement, " ++ "background assumptions (Gamma), " ++
      "observations/target (O), and " ++ "candidate explanatory core (E).")
  , (.executionEvidence,
      "TODO: Replace EXECUTED: false and " ++ "TOOLING: none after running your real " ++
      "Lean/verifier commands, and paste " ++ "exact commands and raw outputs here.")
  , (.minimality,
      "TODO: For each premise in E, state " ++ "what breaks when that premise is " ++
      "removed (required once STATUS reaches " ++ "VERIFIED).")
  , (.localRigidity,
      "TODO: Show how small variations to E " ++ "break entailment or consistency " ++
      "(required once STATUS reaches " ++ "VERIFIED).")
  , (.novelReach,
      "TODO: State a non-trivial consequence " ++ "or prediction beyond O (required once " ++
      "STATUS reaches VERIFIED).")
  , (.trustedComputingBase,
      "TODO: List the toolchain, axioms, and " ++ "unverified boundaries trusted by this " ++
      "proof.")
  , (.globalLimits,
      "TODO: State the scope boundary and " ++ "conditions under which this " ++
      "explanation does not apply.")
  , (.falsificationProtocol,
      "TODO: Record (a) Executed Active " ++ "Falsification Probe(s) (raw command and " ++
      "outcome probing the boundary) and (b) " ++ "Open External Falsifier (concrete check " ++
      "that would falsify this explanation).")
  , (.iterationLog,
      "- Round 0 (template): Replace " ++ "placeholders, run real tools, iterate " ++
      "up to 3 bounded repair rounds on any " ++ "failing required check, and update " ++
      "header counts.")
  , (.failClosedDiagnosis,
      "TODO: Remove this section once STATUS " ++ "reaches VERIFIED (5/5); otherwise " ++
      "state the exact unverified obligation " ++ "and blocker.") ]

def formalProofTemplate : String :=
  HardToVary.Sections.joinLines
    (formalProofHeaderLines ++ [""] ++ renderTemplateSections formalProofTemplateSections)

def empiricalHeaderLines : List String :=
  templateHeaderLines "EMPIRICAL"

def empiricalTemplateSections : List (SectionKind × String) :=
  [ (.framework,
      "TODO: Lock the failure symptom, " ++ "system scope, and candidate " ++
      "root-cause explanation.")
  , (.executionEvidence,
      "TODO: Replace EXECUTED: false and " ++ "TOOLING: none after running real " ++
      "diagnostics, and paste exact commands " ++ "and raw outputs here.")
  , (.codePremiseChecks,
      "TODO: Record each code/runtime " ++ "premise verified directly against the " ++
      "system (required in EMPIRICAL mode).")
  , (.minimality,
      "TODO: Show why each causal premise is " ++ "necessary and no simpler mechanism " ++
      "explains all observations (required " ++ "in EMPIRICAL mode).")
  , (.localRigidity,
      "TODO: Run pre-registered perturbation " ++ "sweeps (parameter/scale ladders and " ++
      "boundary checks) and flag any surviving " ++ "free parameters (required once STATUS " ++
      "reaches VERIFIED).")
  , (.novelReach,
      "TODO: State and check a novel " ++ "diagnostic prediction separating this " ++
      "root cause from rivals (required in " ++ "EMPIRICAL mode).")
  , (.trustedComputingBase,
      "TODO: List the instrumentation, " ++ "environment assumptions, and " ++
      "unverified layers trusted by this " ++ "diagnosis.")
  , (.globalLimits,
      "TODO: State the boundary conditions " ++ "where this diagnosis does not apply.")
  , (.falsificationProtocol,
      "TODO: Record (a) Executed Active " ++ "Falsification Probe(s) (raw command and " ++
      "outcome probing the boundary) and (b) " ++ "Open External Falsifier (experiment or " ++
      "check that would refute this diagnosis).")
  , (.iterationLog,
      "- Round 0 (template): Replace " ++ "placeholders, run real diagnostics, " ++
      "iterate up to 3 bounded repair rounds " ++ "on any failing mandatory check, and " ++
      "update header counts.")
  , (.failClosedDiagnosis,
      "TODO: State what remains unverified, " ++ "or remove this section only if all " ++
      "5/5 obligations are formally " ++ "discharged.") ]

def empiricalTemplate : String :=
  HardToVary.Sections.joinLines
    (empiricalHeaderLines ++ [""] ++ renderTemplateSections empiricalTemplateSections)

def usageText : String :=
  "Usage:\n" ++
  "  hard-to-vary check <file|-> [--json] [--no-record] [--history <path>] [--project <name>]\n" ++
  "  hard-to-vary audit <file|-> [--json] [--no-record] [--history <path>] [--project <name>]\n" ++
  "  hard-to-vary init --mode <formal-proof|empirical>\n" ++
  "  hard-to-vary stats [--history <path>] [--json]\n" ++
  "  hard-to-vary --version\n" ++
  "  hard-to-vary --help"

inductive Command where
  | version
  | help
  | audit (path : String) (asJson : Bool) (noRecord : Bool)
      (historyPath? : Option String) (project? : Option String)
  | init (mode : Mode)
  | stats (historyPath? : Option String) (asJson : Bool)
  deriving @[expose] DecidableEq, @[expose] Repr

def isInvalidFlagValue (value : String) : Bool :=
  value.isEmpty || value.startsWith "-" || !HardToVary.Sections.hasNonWhitespace value

def parseAuditArgs (args : List String) (path? : Option String) (asJson : Bool)
    (noRecord : Bool) (historyPath? : Option String) (project? : Option String) :
    Except String Command :=
  match args with
  | [] =>
      match path? with
      | some p => .ok (.audit p asJson noRecord historyPath? project?)
      | none => .error "missing report path (pass a file path or '-' for stdin)"
  | "--json" :: rest => parseAuditArgs rest path? true noRecord historyPath? project?
  | "--no-record" :: rest => parseAuditArgs rest path? asJson true historyPath? project?
  | "--history" :: rest =>
      match historyPath? with
      | some _ => .error "duplicate '--history' flag"
      | none =>
          match rest with
          | [] => .error "missing path after '--history'"
          | p :: tail =>
              if isInvalidFlagValue p then
                .error s!"missing or invalid path after '--history': '{p}'"
              else
                parseAuditArgs tail path? asJson noRecord (some p) project?
  | "--project" :: rest =>
      match project? with
      | some _ => .error "duplicate '--project' flag"
      | none =>
          match rest with
          | [] => .error "missing project name after '--project'"
          | name :: tail =>
              if isInvalidFlagValue name then
                .error s!"missing or invalid project name after '--project': '{name}'"
              else
                parseAuditArgs tail path? asJson noRecord historyPath? (some (sanitizeProjectName name))
  | arg :: rest =>
      if arg != "-" && arg.startsWith "-" then
        .error s!"unknown flag '{arg}'"
      else
        match path? with
        | none => parseAuditArgs rest (some arg) asJson noRecord historyPath? project?
        | some _ => .error s!"unexpected extra argument '{arg}'"

def parseInitMode (raw : String) : Option Mode :=
  match raw with
  | "formal-proof" => some .formalProof
  | "empirical" => some .empirical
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
  | arg :: _ => .error s!"unknown argument '{arg}' for 'init'"

def parseStatsArgs (args : List String) (historyPath? : Option String) (asJson : Bool) :
    Except String Command :=
  match args with
  | [] => .ok (.stats historyPath? asJson)
  | "--json" :: rest => parseStatsArgs rest historyPath? true
  | "--history" :: rest =>
      match historyPath? with
      | some _ => .error "duplicate '--history' flag"
      | none =>
          match rest with
          | [] => .error "missing path after '--history'"
          | p :: tail =>
              if isInvalidFlagValue p then
                .error s!"missing or invalid path after '--history': '{p}'"
              else
                parseStatsArgs tail (some p) asJson
  | arg :: _ => .error s!"unknown argument '{arg}' for 'stats'"

def parseArgs : List String → Except String Command
  | ["--version"] => .ok .version
  | ["--help"] => .ok .help
  | "audit" :: rest => parseAuditArgs rest none false false none none
  | "check" :: rest => parseAuditArgs rest none false false none none
  | "init" :: rest => parseInitArgs rest none
  | "stats" :: rest => parseStatsArgs rest none false
  | [] => .error "missing command (expected 'check', 'audit', 'init', 'stats', '--version', or '--help')"
  | cmd :: _ => .error s!"unknown command '{cmd}' (expected 'check', 'audit', 'init', 'stats', '--version', or '--help')"

def readInput (path : String) : IO (Except String String) := do
  try
    if path == "-" then
      let stdin ← IO.getStdin
      let content ← stdin.readToEnd
      return .ok content
    else
      let content ← IO.FS.readFile path
      return .ok content
  catch err =>
    return .error s!"failed to read '{path}': {err}"

def resolveHistoryPath (override? : Option String) : IO (Option System.FilePath) := do
  match override? with
  | some p => return some (System.FilePath.mk p)
  | none => defaultHistoryPath

def resolveProjectName (override? : Option String) : IO String := do
  match override? with
  | some name => return sanitizeProjectName name
  | none => currentProjectName

def formatStderrDiagnostic (msg : String) : String :=
  sanitizeTerminalText ("hard-to-vary: " ++ msg)

def eprintlnDiagnostic (msg : String) : IO Unit :=
  IO.eprintln (formatStderrDiagnostic msg)

def recordOutcome (noRecord : Bool) (historyPath? : Option String) (project? : Option String)
    (content : String) (outcome : Except AuditError Report) : IO Unit := do
  if noRecord then
    return
  match ← resolveHistoryPath historyPath? with
  | none => return
  | some path =>
      let tsUnix ← currentUnixSeconds
      let project ← resolveProjectName project?
      let entry := match outcome with
        | .ok report => entryFromOk tsUnix project report
        | .error err =>
            let hdr? := match HardToVary.Header.parseHeader content with
              | .ok h => some h
              | .error _ => none
            entryFromError tsUnix project hdr? err
      match ← appendHistoryEntry path entry with
      | .ok () => pure ()
      | .error warn => eprintlnDiagnostic ("warning: " ++ warn)

def run (args : List String) : IO UInt32 := do
  match parseArgs args with
  | .error msg =>
      eprintlnDiagnostic msg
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
                eprintlnDiagnostic msg
              return 1
  | .ok (.audit path asJson noRecord historyPath? project?) =>
      match ← readInput path with
      | .error msg =>
          if asJson then
            IO.println ("{\"ok\":false,\"stage\":\"io\",\"error\":" ++ quoteJson msg ++ "}")
          else
            eprintlnDiagnostic msg
          return 1
      | .ok content =>
          let outcome := auditReport content
          recordOutcome noRecord historyPath? project? content outcome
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
                eprintlnDiagnostic (formatAuditError err)
              return 1

abbrev NoLineBreak (s : String) : Prop :=
  '\n' ∉ s.toList ∧ '\r' ∉ s.toList

theorem noLineBreak_append {a b : String} (ha : NoLineBreak a) (hb : NoLineBreak b) :
    NoLineBreak (a ++ b) := by
  refine ⟨?_, ?_⟩
  · intro h
    rw [String.toList_append, List.mem_append] at h
    exact h.elim ha.1 hb.1
  · intro h
    rw [String.toList_append, List.mem_append] at h
    exact h.elim ha.2 hb.2

def startsPlainChar (s : String) : Bool :=
  match s.toList with
  | c :: _ => c != '`' && c != '~' && c != '#' && !c.isWhitespace && !HardToVary.Header.isControlChar c
  | [] => false

def PlainBodyLine (s : String) : Prop :=
  NoLineBreak s ∧
    HardToVary.Sections.fenceOpen? s = none ∧
    HardToVary.Sections.isDisallowedOutsideFence s = false ∧
    HardToVary.Sections.headingTitle? s = none ∧
    HardToVary.Sections.hasNonWhitespace s = true

theorem plainBodyLine_of_noLineBreak_start {s : String} (hnl : NoLineBreak s)
    (hstart : startsPlainChar s = true) : PlainBodyLine s := by
  unfold startsPlainChar at hstart
  cases h : s.toList with
  | nil => simp [h] at hstart
  | cons c cs =>
    rw [h] at hstart
    have ⟨⟨⟨⟨hbt, htilde⟩, hhash⟩, hws⟩, hctrl⟩ :
        (((c ≠ '`' ∧ c ≠ '~') ∧ c ≠ '#') ∧ !c.isWhitespace = true) ∧
          !HardToVary.Header.isControlChar c = true := by
      simpa [Bool.and_eq_true, bne_iff_ne] using hstart
    have hwsF : c.isWhitespace = false := by
      cases hc : c.isWhitespace
      · rfl
      · rw [hc] at hws; cases hws
    have hspNe : c ≠ ' ' := by
      intro hsp
      subst hsp
      simp at hwsF
    have hsp0 : HardToVary.Sections.leadingSpaces (c :: cs) = 0 := by
      unfold HardToVary.Sections.leadingSpaces
      split <;> rename_i heq
      · exact absurd (List.cons.inj heq).1 hspNe
      · rfl
    have hbt0 : HardToVary.Sections.leadingBackticks (c :: cs) = 0 := by
      unfold HardToVary.Sections.leadingBackticks
      split <;> rename_i heq
      · exact absurd (List.cons.inj heq).1 hbt
      · rfl
    have htl0 : HardToVary.Sections.leadingTildes (c :: cs) = 0 := by
      unfold HardToVary.Sections.leadingTildes
      split <;> rename_i heq
      · exact absurd (List.cons.inj heq).1 htilde
      · rfl
    refine ⟨hnl, ?_, ?_, ?_, ?_⟩
    · unfold HardToVary.Sections.fenceOpen?
      rw [h]
      simp [hbt0]
    · unfold HardToVary.Sections.isDisallowedOutsideFence
      rw [h]
      simp [hsp0, htl0]
    · unfold HardToVary.Sections.headingTitle?
      rw [h]
      simp only [hsp0, Nat.zero_le, ↓reduceIte, List.drop_zero]
      split <;> rename_i heq
      · exact absurd (List.cons.inj heq).1 hhash
      · exact absurd (List.cons.inj heq).1 hhash
      · exact absurd (List.cons.inj heq).1 hhash
      · rfl
    · unfold HardToVary.Sections.hasNonWhitespace
      rw [h]
      have hctrlF : HardToVary.Header.isControlChar c = false := by
        cases hc : HardToVary.Header.isControlChar c
        · rfl
        · rw [hc] at hctrl; cases hctrl
      simp [hwsF, hctrlF]

theorem startsPlainChar_append_right {a b : String} (ha : startsPlainChar a = true) :
    startsPlainChar (a ++ b) = true := by
  unfold startsPlainChar at ha ⊢
  cases h : a.toList with
  | nil => simp [h] at ha
  | cons c cs =>
    rw [String.toList_append, h, List.cons_append]
    simpa [h] using ha

theorem parseSectionKind_formatSectionKind (k : SectionKind) :
    HardToVary.Sections.parseSectionKind? (formatSectionKind k) = some k := by
  cases k <;> rfl

theorem headingLine_noLineBreak (k : SectionKind) :
    NoLineBreak ("## " ++ formatSectionKind k) := by
  cases k <;> decide

theorem headingLine_fenceOpen (k : SectionKind) :
    HardToVary.Sections.fenceOpen? ("## " ++ formatSectionKind k) = none := by
  cases k <;> decide

theorem headingLine_disallowedOutsideFence (k : SectionKind) :
    HardToVary.Sections.isDisallowedOutsideFence ("## " ++ formatSectionKind k) = false := by
  cases k <;> decide

theorem headingLine_title (k : SectionKind) :
    HardToVary.Sections.headingTitle? ("## " ++ formatSectionKind k) = some (formatSectionKind k) := by
  cases k <;> decide

theorem hasNonWhitespace_joinLines_pair {b : String}
    (hb : HardToVary.Sections.hasNonWhitespace b = true) :
    HardToVary.Sections.hasNonWhitespace (HardToVary.Sections.joinLines [b, ""]) = true := by
  unfold HardToVary.Sections.hasNonWhitespace at hb ⊢
  unfold HardToVary.Sections.joinLines
  simp [String.toList_append, List.any_append, hb]

theorem annotateFences_append (state : HardToVary.Sections.FenceState) (xs ys : List String) :
    HardToVary.Sections.annotateFences state (xs ++ ys) =
      let ax := HardToVary.Sections.annotateFences state xs
      let ay := HardToVary.Sections.annotateFences ax.2 ys
      (ax.1 ++ ay.1, ay.2) := by
  induction xs generalizing state with
  | nil => simp [HardToVary.Sections.annotateFences]
  | cons x rest ih =>
    simp [HardToVary.Sections.annotateFences, ih]

theorem groupRawSectionsAux_none_skip (xs ys : List (HardToVary.Sections.FenceState × String))
    (h : ∀ p ∈ xs, p.1 ≠ .outside ∨ HardToVary.Sections.headingTitle? p.2 = none) :
    HardToVary.Sections.groupRawSectionsAux none (xs ++ ys) =
      HardToVary.Sections.groupRawSectionsAux none ys := by
  induction xs with
  | nil => rfl
  | cons p rest ih =>
    rcases p with ⟨st, line⟩
    have hp := h (st, line) List.mem_cons_self
    have hrest : ∀ q ∈ rest, q.1 ≠ .outside ∨ HardToVary.Sections.headingTitle? q.2 = none :=
      fun q hq => h q (List.mem_cons_of_mem _ hq)
    cases st with
    | inside k =>
      simp only [List.cons_append, HardToVary.Sections.groupRawSectionsAux, Option.map_none]
      exact ih hrest
    | invalid =>
      simp only [List.cons_append, HardToVary.Sections.groupRawSectionsAux, Option.map_none]
      exact ih hrest
    | outside =>
      rcases hp with hne | hnone
      · exact absurd rfl hne
      · simp only [List.cons_append, HardToVary.Sections.groupRawSectionsAux, hnone, Option.map_none]
        exact ih hrest

def expectedRawSections : List (SectionKind × String) → List (String × List String)
  | [] => []
  | [(k, body)] => [(formatSectionKind k, [body])]
  | (k, body) :: rest => (formatSectionKind k, [body, ""]) :: expectedRawSections rest

def expectedTemplateSections : List (SectionKind × String) → List Section
  | [] => []
  | [(k, body)] => [Section.mk k (HardToVary.Sections.joinLines [body])]
  | (k, body) :: rest =>
      Section.mk k (HardToVary.Sections.joinLines [body, ""]) :: expectedTemplateSections rest

theorem renderTemplateSections_noLineBreak (secs : List (SectionKind × String))
    (h : ∀ p ∈ secs, PlainBodyLine p.2) :
    ∀ s ∈ renderTemplateSections secs, NoLineBreak s := by
  induction secs with
  | nil => intro _ hs; cases hs
  | cons p rest ih =>
    rcases p with ⟨k, body⟩
    have hpb := h (k, body) List.mem_cons_self
    cases rest with
    | nil =>
      intro s hs
      simp only [renderTemplateSections, List.mem_cons, List.not_mem_nil, or_false] at hs
      rcases hs with rfl | rfl
      · exact headingLine_noLineBreak k
      · exact hpb.1
    | cons q tail =>
      intro s hs
      simp only [renderTemplateSections, List.mem_cons] at hs
      rcases hs with rfl | rfl | rfl | htail
      · exact headingLine_noLineBreak k
      · exact hpb.1
      · decide
      · exact ih (fun x hx => h x (List.mem_cons_of_mem _ hx)) s htail

theorem annotateFences_renderTemplateSections (secs : List (SectionKind × String))
    (h : ∀ p ∈ secs, PlainBodyLine p.2) :
    HardToVary.Sections.annotateFences .outside (renderTemplateSections secs) =
      ((renderTemplateSections secs).map (.outside, ·), .outside) := by
  induction secs with
  | nil => rfl
  | cons p rest ih =>
    rcases p with ⟨k, body⟩
    have hpb := h (k, body) List.mem_cons_self
    cases rest with
    | nil =>
      simp [renderTemplateSections, HardToVary.Sections.annotateFences,
        HardToVary.Sections.stepFence, headingLine_fenceOpen, headingLine_disallowedOutsideFence,
        hpb.2.1, hpb.2.2.1]
    | cons q tail =>
      have hblank : HardToVary.Sections.fenceOpen? "" = none := rfl
      have hblankDis : HardToVary.Sections.isDisallowedOutsideFence "" = false := by decide
      have hih := ih (fun x hx => h x (List.mem_cons_of_mem _ hx))
      simp [renderTemplateSections, HardToVary.Sections.annotateFences,
        HardToVary.Sections.stepFence, headingLine_fenceOpen, headingLine_disallowedOutsideFence,
        hpb.2.1, hpb.2.2.1, hblank, hblankDis, hih]

theorem groupRawSectionsAux_renderTemplateSections
    (cur : Option (String × List String)) (secs : List (SectionKind × String))
    (h : ∀ p ∈ secs, PlainBodyLine p.2) :
    HardToVary.Sections.groupRawSectionsAux cur ((renderTemplateSections secs).map (.outside, ·)) =
      (match cur with | none => [] | some (t, rb) => [(t, rb.reverse)]) ++
        expectedRawSections secs := by
  induction secs generalizing cur with
  | nil =>
    cases cur <;> simp [renderTemplateSections, expectedRawSections,
      HardToVary.Sections.groupRawSectionsAux]
  | cons p rest ih =>
    rcases p with ⟨k, body⟩
    have hpb := h (k, body) List.mem_cons_self
    cases rest with
    | nil =>
      cases cur <;> simp [renderTemplateSections, expectedRawSections,
        HardToVary.Sections.groupRawSectionsAux, headingLine_title, hpb.2.2.2.1]
    | cons q tail =>
      have hblank : HardToVary.Sections.headingTitle? "" = none := by decide
      have hih := ih (some (formatSectionKind k, ["", body]))
        (fun x hx => h x (List.mem_cons_of_mem _ hx))
      cases cur <;> simp [renderTemplateSections, expectedRawSections,
        HardToVary.Sections.groupRawSectionsAux, headingLine_title, hpb.2.2.2.1, hblank, hih]

theorem decodeRawSections_expectedRawSections (secs : List (SectionKind × String)) :
    HardToVary.Sections.decodeRawSections (expectedRawSections secs) =
      .ok (expectedTemplateSections secs) := by
  induction secs with
  | nil => rfl
  | cons p rest ih =>
    rcases p with ⟨k, body⟩
    cases rest with
    | nil =>
      simp [expectedRawSections, expectedTemplateSections,
        HardToVary.Sections.decodeRawSections, parseSectionKind_formatSectionKind]
    | cons q tail =>
      simp [expectedRawSections, expectedTemplateSections,
        HardToVary.Sections.decodeRawSections, parseSectionKind_formatSectionKind, ih]

theorem expectedTemplateSections_map_kind (secs : List (SectionKind × String)) :
    (expectedTemplateSections secs).map (·.kind) = secs.map Prod.fst := by
  induction secs with
  | nil => rfl
  | cons p rest ih =>
    rcases p with ⟨k, body⟩
    cases rest with
    | nil => rfl
    | cons q tail =>
      simp [expectedTemplateSections, ih]

theorem checkNonEmptyBodies_expectedTemplateSections (secs : List (SectionKind × String))
    (h : ∀ p ∈ secs, PlainBodyLine p.2) :
    HardToVary.Sections.checkNonEmptyBodies (expectedTemplateSections secs) = .ok () := by
  induction secs with
  | nil => rfl
  | cons p rest ih =>
    rcases p with ⟨k, body⟩
    have hpb := h (k, body) List.mem_cons_self
    cases rest with
    | nil =>
      simp [expectedTemplateSections, HardToVary.Sections.checkNonEmptyBodies,
        HardToVary.Sections.joinLines, hpb.2.2.2.2]
    | cons q tail =>
      simp [expectedTemplateSections, HardToVary.Sections.checkNonEmptyBodies,
        hasNonWhitespace_joinLines_pair hpb.2.2.2.2,
        ih (fun x hx => h x (List.mem_cons_of_mem _ hx))]

theorem checkSectionBodies_expectedTemplateSections (secs : List (SectionKind × String))
    (h : ∀ p ∈ secs, PlainBodyLine p.2) :
    HardToVary.Validate.checkSectionBodies (expectedTemplateSections secs) = .ok () := by
  induction secs with
  | nil => rfl
  | cons p rest ih =>
    rcases p with ⟨k, body⟩
    have hpb := h (k, body) List.mem_cons_self
    cases rest with
    | nil =>
      simp [expectedTemplateSections, HardToVary.Validate.checkSectionBodies,
        HardToVary.Sections.joinLines, hpb.2.2.2.2]
    | cons q tail =>
      simp [expectedTemplateSections, HardToVary.Validate.checkSectionBodies,
        hasNonWhitespace_joinLines_pair hpb.2.2.2.2,
        ih (fun x hx => h x (List.mem_cons_of_mem _ hx))]

theorem formalProofTemplateSections_plain :
    ∀ p ∈ formalProofTemplateSections, PlainBodyLine p.2 := by
  intro p hp
  simp only [formalProofTemplateSections, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (by decide)))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (by decide)))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (by decide)))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide)))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide)))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide))))

theorem empiricalTemplateSections_plain :
    ∀ p ∈ empiricalTemplateSections, PlainBodyLine p.2 := by
  intro p hp
  simp only [empiricalTemplateSections, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (by decide)))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (by decide)))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide)))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (by decide) (by decide))
      (startsPlainChar_append_right (by decide))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide)))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide)))))
  · exact plainBodyLine_of_noLineBreak_start
      (noLineBreak_append (noLineBreak_append (noLineBreak_append (by decide) (by decide)) (by decide)) (by decide))
      (startsPlainChar_append_right (startsPlainChar_append_right (startsPlainChar_append_right (by decide))))

theorem empiricalTemplate_includes_localRigidity :
    SectionKind.localRigidity ∈ empiricalTemplateSections.map Prod.fst := by
  decide

theorem parseSections_template (headerLines : List String) (secs : List (SectionKind × String))
    (hheadClean : ∀ s ∈ headerLines, NoLineBreak s)
    (hheadNe : headerLines ≠ [])
    (hheadFence : (HardToVary.Sections.annotateFences .outside (headerLines ++ [""])).2 = .outside)
    (hheadSkip : ∀ p ∈ (HardToVary.Sections.annotateFences .outside (headerLines ++ [""])).1,
      p.1 ≠ .outside ∨ HardToVary.Sections.headingTitle? p.2 = none)
    (hsecsPlain : ∀ p ∈ secs, PlainBodyLine p.2)
    (hnodup : HardToVary.Sections.checkNoDuplicateKinds (secs.map Prod.fst) (secs.map Prod.fst) = .ok ()) :
    HardToVary.Sections.parseSections
      (HardToVary.Sections.joinLines (headerLines ++ [""] ++ renderTemplateSections secs)) =
      .ok (expectedTemplateSections secs) := by
  have hallNe : headerLines ++ [""] ++ renderTemplateSections secs ≠ [] := by
    intro h
    simp only [List.append_eq_nil_iff] at h
    exact hheadNe h.1.1
  have hallClean : ∀ s ∈ headerLines ++ [""] ++ renderTemplateSections secs,
      '\n' ∉ s.toList ∧ '\r' ∉ s.toList := by
    intro s hs
    simp only [List.mem_append] at hs
    rcases hs with (h1 | h2) | h3
    · exact hheadClean s h1
    · simp only [List.mem_singleton] at h2
      subst h2
      decide
    · exact renderTemplateSections_noLineBreak secs hsecsPlain s h3
  have hsplit := splitLines_joinLines (headerLines ++ [""] ++ renderTemplateSections secs)
    hallNe hallClean
  unfold HardToVary.Sections.parseSections
  rw [hsplit, annotateFences_append]
  dsimp only
  rw [hheadFence, annotateFences_renderTemplateSections secs hsecsPlain]
  simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
  rw [groupRawSectionsAux_none_skip _ _ hheadSkip,
    groupRawSectionsAux_renderTemplateSections none secs hsecsPlain]
  simp only [List.nil_append, decodeRawSections_expectedRawSections,
    expectedTemplateSections_map_kind, hnodup,
    checkNonEmptyBodies_expectedTemplateSections secs hsecsPlain]

def formalProofTemplateHeader : Header where
  status := .partial_
  mode := .formalProof
  executed := false
  tooling := "none"
  obligationsDischarged := 0
  repairRoundsUsed := 0
  earlyStop := none

def empiricalTemplateHeader : Header where
  status := .partial_
  mode := .empirical
  executed := false
  tooling := "none"
  obligationsDischarged := 0
  repairRoundsUsed := 0
  earlyStop := none

theorem splitColonSpaceAux_append (acc ks vs : List Char)
    (hnc : ':' ∉ ks) (hne : (acc.reverse ++ ks) ≠ []) :
    HardToVary.Header.splitColonSpaceAux acc (ks ++ ':' :: ' ' :: vs) =
      some (String.ofList (acc.reverse ++ ks), String.ofList vs) := by
  induction ks generalizing acc with
  | nil =>
    have haccNe : acc.isEmpty = false := by
      cases acc with
      | nil => simp at hne
      | cons _ _ => rfl
    simp [HardToVary.Header.splitColonSpaceAux, haccNe]
  | cons c rest ih =>
    have hc : c ≠ ':' := fun h => hnc (h ▸ List.mem_cons_self)
    have hnc' : ':' ∉ rest := fun h => hnc (List.mem_cons_of_mem _ h)
    have hstep : HardToVary.Header.splitColonSpaceAux acc (c :: (rest ++ ':' :: ' ' :: vs)) =
        HardToVary.Header.splitColonSpaceAux (c :: acc) (rest ++ ':' :: ' ' :: vs) := by
      conv => lhs; unfold HardToVary.Header.splitColonSpaceAux
      split <;> rename_i heq
      · cases heq
      · exact absurd (List.cons.inj heq).1 hc
      · exact absurd (List.cons.inj heq).1 hc
      · cases heq; rfl
    rw [List.cons_append, hstep]
    have hne' : ((c :: acc).reverse ++ rest) ≠ [] := by
      simp [List.reverse_cons, List.append_assoc]
    simpa [List.reverse_cons, List.append_assoc] using ih (c :: acc) hnc' hne'

theorem splitKeyValue_pair (k v : String) (hk : k.toList ≠ []) (hnc : ':' ∉ k.toList) :
    HardToVary.Header.splitKeyValue (k ++ ": " ++ v) = some (k, v) := by
  unfold HardToVary.Header.splitKeyValue
  have hto : (k ++ ": " ++ v).toList = k.toList ++ ':' :: ' ' :: v.toList := by
    simp [String.toList_append]
  rw [hto, splitColonSpaceAux_append [] k.toList v.toList hnc (by simpa using hk)]
  simp

theorem splitKeyValue_lit {line k v : String} (heq : line = k ++ ": " ++ v)
    (hk : k.toList ≠ []) (hnc : ':' ∉ k.toList) :
    HardToVary.Header.splitKeyValue line = some (k, v) := by
  rw [heq]
  exact splitKeyValue_pair k v hk hnc

theorem parseBodyPairs_template (modeStr : String) :
    HardToVary.Header.parseBodyPairs
      [ "STATUS: PARTIAL"
      , "MODE: " ++ modeStr
      , "EXECUTED: false"
      , "TOOLING: none"
      , "OBLIGATIONS_DISCHARGED: 0/5"
      , "REPAIR_ROUNDS_USED: 0/3" ] =
      .ok
        [ ("STATUS", "PARTIAL")
        , ("MODE", modeStr)
        , ("EXECUTED", "false")
        , ("TOOLING", "none")
        , ("OBLIGATIONS_DISCHARGED", "0/5")
        , ("REPAIR_ROUNDS_USED", "0/3") ] := by
  have h1 : HardToVary.Header.splitKeyValue "STATUS: PARTIAL" = some ("STATUS", "PARTIAL") :=
    splitKeyValue_lit (by decide) (by decide) (by decide)
  have h2 : HardToVary.Header.splitKeyValue ("MODE: " ++ modeStr) = some ("MODE", modeStr) :=
    splitKeyValue_pair "MODE" modeStr (by decide) (by decide)
  have h3 : HardToVary.Header.splitKeyValue "EXECUTED: false" = some ("EXECUTED", "false") :=
    splitKeyValue_lit (by decide) (by decide) (by decide)
  have h4 : HardToVary.Header.splitKeyValue "TOOLING: none" = some ("TOOLING", "none") :=
    splitKeyValue_lit (by decide) (by decide) (by decide)
  have h5 : HardToVary.Header.splitKeyValue "OBLIGATIONS_DISCHARGED: 0/5" =
      some ("OBLIGATIONS_DISCHARGED", "0/5") :=
    splitKeyValue_lit (by decide) (by decide) (by decide)
  have h6 : HardToVary.Header.splitKeyValue "REPAIR_ROUNDS_USED: 0/3" =
      some ("REPAIR_ROUNDS_USED", "0/3") :=
    splitKeyValue_lit (by decide) (by decide) (by decide)
  simp only [HardToVary.Header.parseBodyPairs, h1, h2, h3, h4, h5, h6]

theorem parseHeader_of_template (input modeStr : String) (md : Mode) (tail : List String)
    (hsplit : HardToVary.Header.splitLines input = templateHeaderLines modeStr ++ tail)
    (hnotFence : ("MODE: " ++ modeStr == "```") = false)
    (hmode : HardToVary.Header.parseModeValue modeStr = some md) :
    HardToVary.Header.parseHeader input =
      .ok { status := .partial_
            mode := md
            executed := false
            tooling := "none"
            obligationsDischarged := 0
            repairRoundsUsed := 0
            earlyStop := none } := by
  unfold HardToVary.Header.parseHeader
  rw [hsplit]
  have hclose : HardToVary.Header.splitAtClosingFenceAux []
      ("STATUS: PARTIAL" :: ("MODE: " ++ modeStr) :: "EXECUTED: false" :: "TOOLING: none" ::
        "OBLIGATIONS_DISCHARGED: 0/5" :: "REPAIR_ROUNDS_USED: 0/3" :: "```" :: tail) =
      some
        ( [ "STATUS: PARTIAL"
          , "MODE: " ++ modeStr
          , "EXECUTED: false"
          , "TOOLING: none"
          , "OBLIGATIONS_DISCHARGED: 0/5"
          , "REPAIR_ROUNDS_USED: 0/3" ]
        , tail ) := by
    have hne1 : ("STATUS: PARTIAL" == "```") = false := rfl
    have hne3 : ("EXECUTED: false" == "```") = false := rfl
    have hne4 : ("TOOLING: none" == "```") = false := rfl
    have hne5 : ("OBLIGATIONS_DISCHARGED: 0/5" == "```") = false := rfl
    have hne6 : ("REPAIR_ROUNDS_USED: 0/3" == "```") = false := rfl
    have heq7 : ("```" == "```") = true := rfl
    simp only [HardToVary.Header.splitAtClosingFenceAux, hne1, hnotFence, hne3, hne4, hne5, hne6,
      heq7, Bool.false_eq_true, ↓reduceIte, List.reverse_cons, List.reverse_nil, List.nil_append,
      List.cons_append]
  have hcheckAllowed :
      HardToVary.Header.checkAllowedKeys
        [ ("STATUS", "PARTIAL"), ("MODE", modeStr), ("EXECUTED", "false"),
          ("TOOLING", "none"), ("OBLIGATIONS_DISCHARGED", "0/5"), ("REPAIR_ROUNDS_USED", "0/3") ] =
        .ok () := rfl
  have hcheckDup :
      HardToVary.Header.checkNoDuplicateKeys
        ["STATUS", "MODE", "EXECUTED", "TOOLING", "OBLIGATIONS_DISCHARGED", "REPAIR_ROUNDS_USED"]
        ["STATUS", "MODE", "EXECUTED", "TOOLING", "OBLIGATIONS_DISCHARGED", "REPAIR_ROUNDS_USED"] =
        .ok () := rfl
  have hlStatus :
      HardToVary.Header.lookupKey
        [ ("STATUS", "PARTIAL"), ("MODE", modeStr), ("EXECUTED", "false"),
          ("TOOLING", "none"), ("OBLIGATIONS_DISCHARGED", "0/5"), ("REPAIR_ROUNDS_USED", "0/3") ]
        "STATUS" = some "PARTIAL" := rfl
  have hlMode :
      HardToVary.Header.lookupKey
        [ ("STATUS", "PARTIAL"), ("MODE", modeStr), ("EXECUTED", "false"),
          ("TOOLING", "none"), ("OBLIGATIONS_DISCHARGED", "0/5"), ("REPAIR_ROUNDS_USED", "0/3") ]
        "MODE" = some modeStr := rfl
  have hlExec :
      HardToVary.Header.lookupKey
        [ ("STATUS", "PARTIAL"), ("MODE", modeStr), ("EXECUTED", "false"),
          ("TOOLING", "none"), ("OBLIGATIONS_DISCHARGED", "0/5"), ("REPAIR_ROUNDS_USED", "0/3") ]
        "EXECUTED" = some "false" := rfl
  have hlTool :
      HardToVary.Header.lookupKey
        [ ("STATUS", "PARTIAL"), ("MODE", modeStr), ("EXECUTED", "false"),
          ("TOOLING", "none"), ("OBLIGATIONS_DISCHARGED", "0/5"), ("REPAIR_ROUNDS_USED", "0/3") ]
        "TOOLING" = some "none" := rfl
  have hlOb :
      HardToVary.Header.lookupKey
        [ ("STATUS", "PARTIAL"), ("MODE", modeStr), ("EXECUTED", "false"),
          ("TOOLING", "none"), ("OBLIGATIONS_DISCHARGED", "0/5"), ("REPAIR_ROUNDS_USED", "0/3") ]
        "OBLIGATIONS_DISCHARGED" = some "0/5" := rfl
  have hlRep :
      HardToVary.Header.lookupKey
        [ ("STATUS", "PARTIAL"), ("MODE", modeStr), ("EXECUTED", "false"),
          ("TOOLING", "none"), ("OBLIGATIONS_DISCHARGED", "0/5"), ("REPAIR_ROUNDS_USED", "0/3") ]
        "REPAIR_ROUNDS_USED" = some "0/3" := rfl
  have hlEs :
      HardToVary.Header.lookupKey
        [ ("STATUS", "PARTIAL"), ("MODE", modeStr), ("EXECUTED", "false"),
          ("TOOLING", "none"), ("OBLIGATIONS_DISCHARGED", "0/5"), ("REPAIR_ROUNDS_USED", "0/3") ]
        "EARLY_STOP" = none := rfl
  have htool : HardToVary.Header.isValidToolingString "none" = true := by decide
  simp only [templateHeaderLines, List.cons_append, List.nil_append, hclose,
    parseBodyPairs_template, hcheckAllowed, List.map_cons, List.map_nil, hcheckDup,
    hlStatus, hlMode, hlExec, hlTool, hlOb, hlRep, hlEs,
    HardToVary.Header.parseStatusValue, hmode, HardToVary.Header.parseExecutedValue, htool,
    HardToVary.Header.parseObligationsValue, HardToVary.Header.parseRepairRoundsValue]
  rfl

theorem validateReport_of_template (hdr : Header) (secs : List (SectionKind × String))
    (hsecsPlain : ∀ p ∈ secs, PlainBodyLine p.2)
    (h1 : ¬ hdr.obligationsDischarged > 5)
    (h2 : ¬ hdr.repairRoundsUsed > 3)
    (h3 : HardToVary.Header.isValidToolingString hdr.tooling = true)
    (h4 : (hdr.executed == false && hdr.tooling != "none") = false)
    (h5 : (hdr.status == .verified && hdr.executed == false) = false)
    (h6 : (hdr.status == .verified && isNoneTooling hdr.tooling) = false)
    (h7 : (hdr.status == .verified && hdr.obligationsDischarged != 5) = false)
    (h8 : ((hdr.status == .partial_ || hdr.status == .failed) && hdr.obligationsDischarged == 5) = false)
    (h9 : (hdr.status == .verified && hdr.earlyStop.isSome) = false)
    (h10 : (hdr.mode == .formalProof && hdr.executed && hdr.status != .verified &&
      hdr.repairRoundsUsed != 3 && hdr.earlyStop.isNone) = false)
    (hdup : checkDuplicateSections (secs.map Prod.fst) (secs.map Prod.fst) = .ok ())
    (hreq : checkRequiredSections hdr (secs.map Prod.fst) allSectionKinds = .ok ()) :
    validateReport { header := hdr, sections := expectedTemplateSections secs } = .ok () := by
  unfold validateReport
  simp only [h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, Bool.not_true, Bool.false_eq_true, ↓reduceIte,
    expectedTemplateSections_map_kind, hdup,
    checkSectionBodies_expectedTemplateSections secs hsecsPlain, hreq]

theorem auditReport_of_parts (input : String) (hdr : Header) (secs : List Section)
    (hhdr : HardToVary.Header.parseHeader input = .ok hdr)
    (hsecs : HardToVary.Sections.parseSections input = .ok secs)
    (hval : validateReport { header := hdr, sections := secs } = .ok ()) :
    auditReport input = .ok { header := hdr, sections := secs } := by
  unfold auditReport
  rw [hhdr, hsecs]
  simp only [hval]

theorem formalProofTemplate_valid :
    auditReport formalProofTemplate =
      .ok { header := formalProofTemplateHeader
            sections := expectedTemplateSections formalProofTemplateSections } := by
  have hallClean : ∀ s ∈ formalProofHeaderLines ++ [""] ++ renderTemplateSections formalProofTemplateSections,
      '\n' ∉ s.toList ∧ '\r' ∉ s.toList := by
    intro s hs
    simp only [List.mem_append] at hs
    rcases hs with (h1 | h2) | h3
    · have hclean : ∀ x ∈ formalProofHeaderLines, '\n' ∉ x.toList ∧ '\r' ∉ x.toList := by decide
      exact hclean s h1
    · simp only [List.mem_singleton] at h2; subst h2; decide
    · exact renderTemplateSections_noLineBreak _ formalProofTemplateSections_plain s h3
  have hsplit0 := splitLines_joinLines
    (formalProofHeaderLines ++ [""] ++ renderTemplateSections formalProofTemplateSections)
    (by simp [formalProofHeaderLines, templateHeaderLines]) hallClean
  have hsplit : HardToVary.Header.splitLines formalProofTemplate =
      templateHeaderLines "FORMAL_PROOF" ++ ("" :: renderTemplateSections formalProofTemplateSections) := by
    unfold formalProofTemplate
    rw [hsplit0]
    simp only [formalProofHeaderLines, List.append_assoc, List.singleton_append]
  have hhdr : HardToVary.Header.parseHeader formalProofTemplate = .ok formalProofTemplateHeader :=
    parseHeader_of_template formalProofTemplate "FORMAL_PROOF" .formalProof _ hsplit (by decide) rfl
  have hsecs : HardToVary.Sections.parseSections formalProofTemplate =
      .ok (expectedTemplateSections formalProofTemplateSections) :=
    parseSections_template formalProofHeaderLines formalProofTemplateSections
      (by decide) (by decide) (by decide) (by decide)
      formalProofTemplateSections_plain rfl
  have hval : validateReport
      { header := formalProofTemplateHeader
        sections := expectedTemplateSections formalProofTemplateSections } = .ok () :=
    validateReport_of_template formalProofTemplateHeader formalProofTemplateSections
      formalProofTemplateSections_plain
      (by decide) (by decide) (by decide) rfl rfl rfl rfl rfl rfl rfl rfl rfl
  exact auditReport_of_parts formalProofTemplate formalProofTemplateHeader
    (expectedTemplateSections formalProofTemplateSections) hhdr hsecs hval

theorem empiricalTemplate_valid :
    auditReport empiricalTemplate =
      .ok { header := empiricalTemplateHeader
            sections := expectedTemplateSections empiricalTemplateSections } := by
  have hallClean : ∀ s ∈ empiricalHeaderLines ++ [""] ++ renderTemplateSections empiricalTemplateSections,
      '\n' ∉ s.toList ∧ '\r' ∉ s.toList := by
    intro s hs
    simp only [List.mem_append] at hs
    rcases hs with (h1 | h2) | h3
    · have hclean : ∀ x ∈ empiricalHeaderLines, '\n' ∉ x.toList ∧ '\r' ∉ x.toList := by decide
      exact hclean s h1
    · simp only [List.mem_singleton] at h2; subst h2; decide
    · exact renderTemplateSections_noLineBreak _ empiricalTemplateSections_plain s h3
  have hsplit0 := splitLines_joinLines
    (empiricalHeaderLines ++ [""] ++ renderTemplateSections empiricalTemplateSections)
    (by simp [empiricalHeaderLines, templateHeaderLines]) hallClean
  have hsplit : HardToVary.Header.splitLines empiricalTemplate =
      templateHeaderLines "EMPIRICAL" ++ ("" :: renderTemplateSections empiricalTemplateSections) := by
    unfold empiricalTemplate
    rw [hsplit0]
    simp only [empiricalHeaderLines, List.append_assoc, List.singleton_append]
  have hhdr : HardToVary.Header.parseHeader empiricalTemplate = .ok empiricalTemplateHeader :=
    parseHeader_of_template empiricalTemplate "EMPIRICAL" .empirical _ hsplit (by decide) rfl
  have hsecs : HardToVary.Sections.parseSections empiricalTemplate =
      .ok (expectedTemplateSections empiricalTemplateSections) :=
    parseSections_template empiricalHeaderLines empiricalTemplateSections
      (by decide) (by decide) (by decide) (by decide)
      empiricalTemplateSections_plain rfl
  have hval : validateReport
      { header := empiricalTemplateHeader
        sections := expectedTemplateSections empiricalTemplateSections } = .ok () :=
    validateReport_of_template empiricalTemplateHeader empiricalTemplateSections
      empiricalTemplateSections_plain
      (by decide) (by decide) (by decide) rfl rfl rfl rfl rfl rfl rfl rfl rfl
  exact auditReport_of_parts empiricalTemplate empiricalTemplateHeader
    (expectedTemplateSections empiricalTemplateSections) hhdr hsecs hval

theorem isInvalidFlagValue_of_startsWith_dash {v : String} (h : v.startsWith "-" = true) :
    isInvalidFlagValue v = true := by
  simp [isInvalidFlagValue, h]

theorem parseArgs_check_eq_audit (rest : List String) :
    parseArgs ("check" :: rest) = parseArgs ("audit" :: rest) := rfl

theorem parseAuditArgs_project_missing (path? : Option String) (asJson noRecord : Bool)
    (historyPath? : Option String) :
    parseAuditArgs ["--project"] path? asJson noRecord historyPath? none =
      .error "missing project name after '--project'" := rfl

theorem parseAuditArgs_project_duplicate (rest : List String) (path? : Option String)
    (asJson noRecord : Bool) (historyPath? : Option String) (existing : String) :
    parseAuditArgs ("--project" :: rest) path? asJson noRecord historyPath? (some existing) =
      .error "duplicate '--project' flag" := rfl

theorem parseAuditArgs_project_invalid_value (v : String) (rest : List String)
    (path? : Option String) (asJson noRecord : Bool) (historyPath? : Option String)
    (hv : isInvalidFlagValue v = true) :
    parseAuditArgs ("--project" :: v :: rest) path? asJson noRecord historyPath? none =
      .error s!"missing or invalid project name after '--project': '{v}'" := by
  simp [parseAuditArgs, hv]

theorem parseAuditArgs_history_missing (path? : Option String) (asJson noRecord : Bool)
    (project? : Option String) :
    parseAuditArgs ["--history"] path? asJson noRecord none project? =
      .error "missing path after '--history'" := rfl

theorem parseAuditArgs_history_duplicate (rest : List String) (path? : Option String)
    (asJson noRecord : Bool) (existing : String) (project? : Option String) :
    parseAuditArgs ("--history" :: rest) path? asJson noRecord (some existing) project? =
      .error "duplicate '--history' flag" := rfl

theorem parseAuditArgs_history_invalid_value (v : String) (rest : List String)
    (path? : Option String) (asJson noRecord : Bool) (project? : Option String)
    (hv : isInvalidFlagValue v = true) :
    parseAuditArgs ("--history" :: v :: rest) path? asJson noRecord none project? =
      .error s!"missing or invalid path after '--history': '{v}'" := by
  simp [parseAuditArgs, hv]

theorem parseInitArgs_ne_audit (args : List String) (mode? : Option Mode)
    (p : String) (j nr : Bool) (h proj? : Option String) :
    parseInitArgs args mode? ≠ .ok (.audit p j nr h proj?) := by
  intro hok
  unfold parseInitArgs at hok
  split at hok
  · cases mode? with
    | none => cases hok
    | some _ => cases hok
  · split at hok
    · exact parseInitArgs_ne_audit _ _ p j nr h proj? hok
    · cases hok
  · cases hok
  · cases hok
termination_by args.length

theorem parseStatsArgs_ne_audit (args : List String) (historyPath? : Option String) (asJson : Bool)
    (p : String) (j nr : Bool) (h proj? : Option String) :
    parseStatsArgs args historyPath? asJson ≠ .ok (.audit p j nr h proj?) := by
  intro hok
  unfold parseStatsArgs at hok
  split at hok
  · cases hok
  · exact parseStatsArgs_ne_audit _ _ _ p j nr h proj? hok
  · cases historyPath? with
    | some _ => cases hok
    | none =>
        rename_i rest
        cases rest with
        | nil => cases hok
        | cons hp tail =>
            dsimp only at hok
            split at hok
            · cases hok
            · exact parseStatsArgs_ne_audit tail (some hp) asJson p j nr h proj? hok
  · cases hok
termination_by args.length

theorem parseAuditArgs_project_sanitized (args : List String) (path? : Option String)
    (asJson noRecord : Bool) (historyPath? project? : Option String)
    (hinit : ∀ p, project? = some p → SafeJsonString p ∧ sanitizeProjectName p = p)
    {p : String} {j nr : Bool} {h : Option String} {proj : String}
    (hok : parseAuditArgs args path? asJson noRecord historyPath? project? =
      .ok (.audit p j nr h (some proj))) :
    SafeJsonString proj ∧ sanitizeProjectName proj = proj := by
  unfold parseAuditArgs at hok
  split at hok
  · cases path? with
    | none => cases hok
    | some _ =>
        cases hok
        exact hinit proj rfl
  · exact parseAuditArgs_project_sanitized _ path? true noRecord historyPath? project? hinit hok
  · exact parseAuditArgs_project_sanitized _ path? asJson true historyPath? project? hinit hok
  · cases historyPath? with
    | some _ => cases hok
    | none =>
        rename_i rest
        cases rest with
        | nil => cases hok
        | cons hp tail =>
            dsimp only at hok
            split at hok
            · cases hok
            · exact parseAuditArgs_project_sanitized tail path? asJson noRecord (some hp) project? hinit hok
  · cases project? with
    | some _ => cases hok
    | none =>
        rename_i rest
        cases rest with
        | nil => cases hok
        | cons name tail =>
            dsimp only at hok
            split at hok
            · cases hok
            · refine parseAuditArgs_project_sanitized tail path? asJson noRecord historyPath?
                (some (sanitizeProjectName name)) ?_ hok
              intro q hq
              cases hq
              exact ⟨sanitizeProjectName_safe name, sanitizeProjectName_idempotent name⟩
  · split at hok
    · cases hok
    · cases path? with
      | some _ => cases hok
      | none =>
          exact parseAuditArgs_project_sanitized _ (some _) asJson noRecord historyPath? project? hinit hok
termination_by args.length

theorem parseAuditArgs_project_none_when_omitted (args : List String) (path? : Option String)
    (asJson noRecord : Bool) (historyPath? : Option String)
    (hno : "--project" ∉ args)
    {p : String} {j nr : Bool} {h proj? : Option String}
    (hok : parseAuditArgs args path? asJson noRecord historyPath? none =
      .ok (.audit p j nr h proj?)) :
    proj? = none := by
  unfold parseAuditArgs at hok
  split at hok
  · cases path? with
    | none => cases hok
    | some _ => cases hok; rfl
  · exact parseAuditArgs_project_none_when_omitted _ path? true noRecord historyPath?
      (fun hm => hno (List.mem_cons_of_mem _ hm)) hok
  · exact parseAuditArgs_project_none_when_omitted _ path? asJson true historyPath?
      (fun hm => hno (List.mem_cons_of_mem _ hm)) hok
  · cases historyPath? with
    | some _ => cases hok
    | none =>
        rename_i rest
        cases rest with
        | nil => cases hok
        | cons hp tail =>
            dsimp only at hok
            split at hok
            · cases hok
            · exact parseAuditArgs_project_none_when_omitted tail path? asJson noRecord (some hp)
                (fun hm => hno (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ hm))) hok
  · exact absurd List.mem_cons_self hno
  · split at hok
    · cases hok
    · cases path? with
      | some _ => cases hok
      | none =>
          exact parseAuditArgs_project_none_when_omitted _ (some _) asJson noRecord historyPath?
            (fun hm => hno (List.mem_cons_of_mem _ hm)) hok
termination_by args.length

theorem parseArgs_audit_project_sanitized (args : List String)
    {p : String} {j nr : Bool} {h : Option String} {proj : String}
    (hok : parseArgs args = .ok (.audit p j nr h (some proj))) :
    SafeJsonString proj ∧ sanitizeProjectName proj = proj := by
  unfold parseArgs at hok
  split at hok
  · cases hok
  · cases hok
  · exact parseAuditArgs_project_sanitized _ none false false none none (fun _ h => by cases h) hok
  · exact parseAuditArgs_project_sanitized _ none false false none none (fun _ h => by cases h) hok
  · exact absurd hok (parseInitArgs_ne_audit _ none p j nr h (some proj))
  · exact absurd hok (parseStatsArgs_ne_audit _ none false p j nr h (some proj))
  · cases hok
  · cases hok

theorem parseStatsArgs_history_missing (asJson : Bool) :
    parseStatsArgs ["--history"] none asJson = .error "missing path after '--history'" := rfl

theorem parseStatsArgs_history_duplicate (rest : List String) (existing : String) (asJson : Bool) :
    parseStatsArgs ("--history" :: rest) (some existing) asJson =
      .error "duplicate '--history' flag" := rfl

theorem parseStatsArgs_history_invalid_value (v : String) (rest : List String) (asJson : Bool)
    (hv : isInvalidFlagValue v = true) :
    parseStatsArgs ("--history" :: v :: rest) none asJson =
      .error s!"missing or invalid path after '--history': '{v}'" := by
  simp [parseStatsArgs, hv]

theorem formatStderrDiagnostic_printable (msg : String) :
    ∀ c ∈ (formatStderrDiagnostic msg).toList, isPrintableAscii c = true :=
  sanitizeTerminalText_printable ("hard-to-vary: " ++ msg)

theorem formatStderrDiagnostic_noLineBreak (msg : String) :
    NoLineBreak (formatStderrDiagnostic msg) := by
  refine ⟨?_, ?_⟩
  · intro h
    have hp := formatStderrDiagnostic_printable msg '\n' h
    exact absurd hp (by decide)
  · intro h
    have hp := formatStderrDiagnostic_printable msg '\r' h
    exact absurd hp (by decide)

theorem formatStderrDiagnostic_of_printable {msg : String}
    (h : ∀ c ∈ msg.toList, isPrintableAscii c = true) :
    formatStderrDiagnostic msg = "hard-to-vary: " ++ msg := by
  apply sanitizeTerminalText_of_printable
  intro c hc
  rw [String.toList_append, List.mem_append] at hc
  rcases hc with hpre | hmsg
  · have hp : ∀ x ∈ "hard-to-vary: ".toList, isPrintableAscii x = true := by decide
    exact hp c hpre
  · exact h c hmsg

end HardToVary.CLI
