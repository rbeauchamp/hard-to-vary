module

public import LeanIntent.Record
public import HardToVary.Types

@[expose] public section

namespace HardToVarySpecification.Records

open LeanIntent
open HardToVary

abbrev ParseHeaderFn : Type := String → Except HeaderError Header

abbrev ParseSectionsFn : Type := String → Except SectionsError (List Section)

abbrev ValidateReportFn : Type := Report → Except ValidationError Unit

def splitLinesChars (acc : List Char) : List Char → List String
  | [] => [String.ofList acc.reverse]
  | '\n' :: rest => String.ofList acc.reverse :: splitLinesChars [] rest
  | c :: rest => splitLinesChars (c :: acc) rest

def stripTrailingCR (s : String) : String :=
  match s.toList.reverse with
  | '\r' :: rest => String.ofList rest.reverse
  | _ => s

def splitLines (s : String) : List String :=
  (splitLinesChars [] s.toList).map stripTrailingCR

def joinLines : List String → String
  | [] => ""
  | [x] => x
  | x :: rest => x ++ "\n" ++ joinLines rest

def HasNonWhitespace (s : String) : Prop :=
  ∃ c ∈ s.toList, c.isWhitespace = false ∧ 32 ≤ c.toNat ∧ c.toNat ≠ 127

def ValidToolingString (s : String) : Prop :=
  s ≠ "" ∧
    (∀ c ∈ s.toList, 32 ≤ c.toNat ∧ c.toNat ≠ 127) ∧
    (s.toList.head?.map Char.isWhitespace) ≠ some true ∧
    (s.toList.getLast?.map Char.isWhitespace) ≠ some true

def requiredHeaderKeys : List String :=
  [ "STATUS"
  , "MODE"
  , "EXECUTED"
  , "TOOLING"
  , "OBLIGATIONS_DISCHARGED"
  , "REPAIR_ROUNDS_USED" ]

def allowedHeaderKeys : List String :=
  requiredHeaderKeys ++ ["EARLY_STOP"]

def splitKeyValueChars (acc : List Char) : List Char → Option (String × String)
  | [] => none
  | ':' :: ' ' :: rest =>
      if acc.isEmpty then none else some (String.ofList acc.reverse, String.ofList rest)
  | ':' :: _ => none
  | c :: rest => splitKeyValueChars (c :: acc) rest

def splitKeyValue (line : String) : Option (String × String) :=
  splitKeyValueChars [] line.toList

def parseStatusValue : String → Option Status
  | "VERIFIED" => some .verified
  | "PARTIAL" => some .partial_
  | "FAILED" => some .failed
  | _ => none

def parseModeValue : String → Option Mode
  | "FORMAL_PROOF" => some .formalProof
  | "EMPIRICAL" => some .empirical
  | _ => none

def parseExecutedValue : String → Option Bool
  | "true" => some true
  | "false" => some false
  | _ => none

def parseObligationsValue : String → Option Nat
  | "0/5" => some 0
  | "1/5" => some 1
  | "2/5" => some 2
  | "3/5" => some 3
  | "4/5" => some 4
  | "5/5" => some 5
  | _ => none

def parseRepairRoundsValue : String → Option Nat
  | "0/3" => some 0
  | "1/3" => some 1
  | "2/3" => some 2
  | "3/3" => some 3
  | _ => none

def parseEarlyStopValue : String → Option EarlyStopReason
  | "PROVED_IMPOSSIBLE" => some .provedImpossible
  | "EXTERNAL_BLOCKER" => some .externalBlocker
  | _ => none

def ValidHeader (input : String) (hdr : Header) : Prop :=
  ∃ (body tail : List String) (kvs : List (String × String))
      (statusStr modeStr execStr obStr repStr : String),
    splitLines input = "```yaml" :: body ++ "```" :: tail ∧
    "```" ∉ body ∧
    body.map splitKeyValue = kvs.map some ∧
    (∀ kv ∈ kvs, kv.1 ∈ allowedHeaderKeys) ∧
    (kvs.map Prod.fst).Nodup ∧
    (∀ k ∈ requiredHeaderKeys, k ∈ kvs.map Prod.fst) ∧
    ("STATUS", statusStr) ∈ kvs ∧ parseStatusValue statusStr = some hdr.status ∧
    ("MODE", modeStr) ∈ kvs ∧ parseModeValue modeStr = some hdr.mode ∧
    ("EXECUTED", execStr) ∈ kvs ∧ parseExecutedValue execStr = some hdr.executed ∧
    ("TOOLING", hdr.tooling) ∈ kvs ∧ ValidToolingString hdr.tooling ∧
    (hdr.executed = false → hdr.tooling = "none") ∧
    ("OBLIGATIONS_DISCHARGED", obStr) ∈ kvs ∧
      parseObligationsValue obStr = some hdr.obligationsDischarged ∧
    ("REPAIR_ROUNDS_USED", repStr) ∈ kvs ∧
      parseRepairRoundsValue repStr = some hdr.repairRoundsUsed ∧
    (("EARLY_STOP" ∉ kvs.map Prod.fst ∧ hdr.earlyStop = none) ∨
      (∃ esStr es, ("EARLY_STOP", esStr) ∈ kvs ∧
        parseEarlyStopValue esStr = some es ∧ hdr.earlyStop = some es))

inductive HeaderRefusal (input : String) : HeaderError → Prop where
  | missingOpeningFence :
      (splitLines input).head? ≠ some "```yaml" →
      HeaderRefusal input .missingOpeningFence
  | missingClosingFence {rest} :
      splitLines input = "```yaml" :: rest →
      "```" ∉ rest →
      HeaderRefusal input .missingClosingFence
  | malformedLine {body tail line} :
      splitLines input = "```yaml" :: body ++ "```" :: tail →
      "```" ∉ body →
      line ∈ body →
      splitKeyValue line = none →
      HeaderRefusal input (.malformedLine line)
  | unknownKey {body tail line k v} :
      splitLines input = "```yaml" :: body ++ "```" :: tail →
      "```" ∉ body →
      line ∈ body →
      splitKeyValue line = some (k, v) →
      k ∉ allowedHeaderKeys →
      HeaderRefusal input (.unknownKey k)
  | duplicateKey {body tail k} :
      splitLines input = "```yaml" :: body ++ "```" :: tail →
      "```" ∉ body →
      ((body.filterMap splitKeyValue).map Prod.fst).count k ≥ 2 →
      HeaderRefusal input (.duplicateKey k)
  | missingKey {body tail k} :
      splitLines input = "```yaml" :: body ++ "```" :: tail →
      "```" ∉ body →
      k ∈ requiredHeaderKeys →
      k ∉ (body.filterMap splitKeyValue).map Prod.fst →
      HeaderRefusal input (.missingKey k)
  | invalidStatus {body tail v} :
      splitLines input = "```yaml" :: body ++ "```" :: tail →
      "```" ∉ body →
      ("STATUS", v) ∈ body.filterMap splitKeyValue →
      parseStatusValue v = none →
      HeaderRefusal input (.invalidStatus v)
  | invalidMode {body tail v} :
      splitLines input = "```yaml" :: body ++ "```" :: tail →
      "```" ∉ body →
      ("MODE", v) ∈ body.filterMap splitKeyValue →
      parseModeValue v = none →
      HeaderRefusal input (.invalidMode v)
  | invalidExecuted {body tail v} :
      splitLines input = "```yaml" :: body ++ "```" :: tail →
      "```" ∉ body →
      ("EXECUTED", v) ∈ body.filterMap splitKeyValue →
      parseExecutedValue v = none →
      HeaderRefusal input (.invalidExecuted v)
  | invalidTooling {body tail v} :
      splitLines input = "```yaml" :: body ++ "```" :: tail →
      "```" ∉ body →
      ("TOOLING", v) ∈ body.filterMap splitKeyValue →
      ¬ ValidToolingString v →
      HeaderRefusal input (.invalidTooling v)
  | unexecutedNonNoneTooling {body tail v} :
      splitLines input = "```yaml" :: body ++ "```" :: tail →
      "```" ∉ body →
      ("EXECUTED", "false") ∈ body.filterMap splitKeyValue →
      ("TOOLING", v) ∈ body.filterMap splitKeyValue →
      v ≠ "none" →
      HeaderRefusal input (.unexecutedNonNoneTooling v)
  | invalidObligationsDischarged {body tail v} :
      splitLines input = "```yaml" :: body ++ "```" :: tail →
      "```" ∉ body →
      ("OBLIGATIONS_DISCHARGED", v) ∈ body.filterMap splitKeyValue →
      parseObligationsValue v = none →
      HeaderRefusal input (.invalidObligationsDischarged v)
  | invalidRepairRoundsUsed {body tail v} :
      splitLines input = "```yaml" :: body ++ "```" :: tail →
      "```" ∉ body →
      ("REPAIR_ROUNDS_USED", v) ∈ body.filterMap splitKeyValue →
      parseRepairRoundsValue v = none →
      HeaderRefusal input (.invalidRepairRoundsUsed v)
  | invalidEarlyStop {body tail v} :
      splitLines input = "```yaml" :: body ++ "```" :: tail →
      "```" ∉ body →
      ("EARLY_STOP", v) ∈ body.filterMap splitKeyValue →
      parseEarlyStopValue v = none →
      HeaderRefusal input (.invalidEarlyStop v)

def parseHeaderRecord : IntentRecord ParseHeaderFn where
  shape := .function _ _
  dom := []
  props :=
    [ ⟨"ok_valid_header", fun f => ∀ input hdr, f input = .ok hdr → ValidHeader input hdr⟩
    , ⟨"refusal_sound", fun f => ∀ input err, f input = .error err → HeaderRefusal input err⟩ ]
  vocab :=
    [ ⟨"ValidHeader", String × Header, fun p => ValidHeader p.1 p.2⟩
    , ⟨"HeaderRefusal", String × HeaderError, fun p => HeaderRefusal p.1 p.2⟩ ]

inductive FenceState where
  | outside
  | inside (ticks : Nat)
  | invalid
  deriving @[expose] DecidableEq, @[expose] Repr

def leadingSpaces : List Char → Nat
  | ' ' :: rest => leadingSpaces rest + 1
  | _ => 0

def leadingBackticks : List Char → Nat
  | '`' :: rest => leadingBackticks rest + 1
  | _ => 0

def leadingTildes : List Char → Nat
  | '~' :: rest => leadingTildes rest + 1
  | _ => 0

def fenceOpen? (line : String) : Option Nat :=
  let n := leadingBackticks line.toList
  let rest := line.toList.drop n
  if n ≥ 3 ∧ '`' ∉ rest then some n else none

def isDisallowedOutsideFence (line : String) : Bool :=
  let cs := line.toList
  let s := leadingSpaces cs
  let afterSpaces := cs.drop s
  if s ≤ 3 then
    let t := leadingTildes afterSpaces
    let b := leadingBackticks afterSpaces
    let afterTicks := afterSpaces.drop b
    t ≥ 3 || (s ≥ 1 && b ≥ 3 && !afterTicks.contains '`')
  else
    false

def isFenceClose (k : Nat) (line : String) : Bool :=
  let n := leadingBackticks line.toList
  let rest := line.toList.drop n
  n ≥ k && rest.isEmpty

def isInvalidFenceClose (k : Nat) (line : String) : Bool :=
  let cs := line.toList
  let s := leadingSpaces cs
  let afterSpaces := cs.drop s
  let n := leadingBackticks afterSpaces
  let rest := afterSpaces.drop n
  s ≤ 3 && n ≥ k && (s ≥ 1 || !rest.isEmpty)

def stepFence (state : FenceState) (line : String) : FenceState :=
  match state with
  | .outside =>
      if isDisallowedOutsideFence line then
        .invalid
      else
        match fenceOpen? line with
        | some k => .inside k
        | none => .outside
  | .inside k =>
      if isFenceClose k line then
        .outside
      else if isInvalidFenceClose k line then
        .invalid
      else
        .inside k
  | .invalid => .invalid

def headingTitle? (line : String) : Option String :=
  let cs := line.toList
  let s := leadingSpaces cs
  if s ≤ 3 then
    match cs.drop s with
    | '#' :: '#' :: ' ' :: rest =>
        if s == 0 then some (String.ofList rest) else some line
    | '#' :: '#' :: '\t' :: _ => some line
    | ['#', '#'] => some line
    | _ => none
  else
    none

def parseSectionKind? : String → Option SectionKind
  | "Framework" => some .framework
  | "Execution Evidence" => some .executionEvidence
  | "Code Premise Checks" => some .codePremiseChecks
  | "Minimality" => some .minimality
  | "Local Rigidity" => some .localRigidity
  | "Novel Reach" => some .novelReach
  | "Trusted Computing Base" => some .trustedComputingBase
  | "Global Limits" => some .globalLimits
  | "Falsification Protocol" => some .falsificationProtocol
  | "Fail-Closed Diagnosis" => some .failClosedDiagnosis
  | "Iteration Log" => some .iterationLog
  | _ => none

def annotateFences : FenceState → List String → List (FenceState × String) × FenceState
  | state, [] => ([], state)
  | state, line :: rest =>
      let (tail, finalFence) := annotateFences (stepFence state line) rest
      ((state, line) :: tail, finalFence)

def groupRawSectionsAux (current : Option (String × List String)) :
    List (FenceState × String) → List (String × List String)
  | [] =>
      match current with
      | none => []
      | some (title, revBody) => [(title, revBody.reverse)]
  | (.outside, line) :: rest =>
      match headingTitle? line with
      | some title =>
          let done := match current with
            | none => []
            | some (prevTitle, revBody) => [(prevTitle, revBody.reverse)]
          done ++ groupRawSectionsAux (some (title, [])) rest
      | none =>
          let nextCur := current.map fun (t, rb) => (t, line :: rb)
          groupRawSectionsAux nextCur rest
  | (.inside _, line) :: rest =>
      let nextCur := current.map fun (t, rb) => (t, line :: rb)
      groupRawSectionsAux nextCur rest
  | (.invalid, line) :: rest =>
      let nextCur := current.map fun (t, rb) => (t, line :: rb)
      groupRawSectionsAux nextCur rest

def rawSectionsOf (input : String) : List (String × List String) × FenceState :=
  let (annotated, finalFence) := annotateFences .outside (splitLines input)
  (groupRawSectionsAux none annotated, finalFence)

def ValidSections (input : String) (secs : List Section) : Prop :=
  let (raw, finalFence) := rawSectionsOf input
  finalFence = .outside ∧
  raw.map (fun p => (parseSectionKind? p.1).map fun k => Section.mk k (joinLines p.2)) =
    secs.map some ∧
  (secs.map (·.kind)).Nodup ∧
  (∀ s ∈ secs, HasNonWhitespace s.body)

inductive SectionsRefusal (input : String) : SectionsError → Prop where
  | unclosedCodeFence :
      (rawSectionsOf input).2 ≠ .outside →
      SectionsRefusal input .unclosedCodeFence
  | unknownHeading {title bodyLines} :
      (title, bodyLines) ∈ (rawSectionsOf input).1 →
      parseSectionKind? title = none →
      SectionsRefusal input (.unknownHeading title)
  | duplicateSection {kind} :
      ((rawSectionsOf input).1.filterMap fun p => parseSectionKind? p.1).count kind ≥ 2 →
      SectionsRefusal input (.duplicateSection kind)
  | emptySectionBody {title bodyLines kind} :
      (title, bodyLines) ∈ (rawSectionsOf input).1 →
      parseSectionKind? title = some kind →
      ¬ HasNonWhitespace (joinLines bodyLines) →
      SectionsRefusal input (.emptySectionBody kind)

def parseSectionsRecord : IntentRecord ParseSectionsFn where
  shape := .function _ _
  dom := []
  props :=
    [ ⟨"ok_valid_sections", fun f => ∀ input secs, f input = .ok secs → ValidSections input secs⟩
    , ⟨"refusal_sound", fun f => ∀ input err, f input = .error err → SectionsRefusal input err⟩ ]
  vocab :=
    [ ⟨"ValidSections", String × List Section, fun p => ValidSections p.1 p.2⟩
    , ⟨"SectionsRefusal", String × SectionsError, fun p => SectionsRefusal p.1 p.2⟩ ]

def IsNoneTooling (s : String) : Prop :=
  s.toList.map Char.toLower = ['n', 'o', 'n', 'e']

def RequiredSection (h : Header) : SectionKind → Prop
  | .framework => True
  | .executionEvidence => h.executed = true ∨ h.status = .verified
  | .codePremiseChecks => h.mode = .empirical
  | .minimality => h.status = .verified ∨ h.mode = .empirical
  | .localRigidity => h.status = .verified
  | .novelReach => h.status = .verified ∨ h.mode = .empirical
  | .trustedComputingBase => True
  | .globalLimits => True
  | .falsificationProtocol => True
  | .failClosedDiagnosis => h.status = .partial_ ∨ h.status = .failed
  | .iterationLog => h.repairRoundsUsed > 0 ∨ h.status ≠ .verified

def ValidReport (r : Report) : Prop :=
  r.header.obligationsDischarged ≤ 5 ∧
  r.header.repairRoundsUsed ≤ 3 ∧
  ValidToolingString r.header.tooling ∧
  (r.header.executed = false → r.header.tooling = "none") ∧
  (r.header.status = .verified →
    r.header.executed = true ∧ ¬ IsNoneTooling r.header.tooling ∧ r.header.obligationsDischarged = 5) ∧
  (r.header.status = .partial_ ∨ r.header.status = .failed →
    r.header.obligationsDischarged < 5) ∧
  (r.header.status = .verified → r.header.earlyStop = none) ∧
  (r.header.mode = .formalProof ∧ r.header.executed = true ∧ r.header.status ≠ .verified →
    r.header.repairRoundsUsed = 3 ∨ r.header.earlyStop.isSome = true) ∧
  (r.sections.map (·.kind)).Nodup ∧
  (∀ s ∈ r.sections, HasNonWhitespace s.body) ∧
  (∀ k, RequiredSection r.header k → k ∈ r.sections.map (·.kind))

inductive ValidationRefusal (r : Report) : ValidationError → Prop where
  | obligationsOutOfRange :
      r.header.obligationsDischarged > 5 →
      ValidationRefusal r (.obligationsOutOfRange r.header.obligationsDischarged)
  | repairRoundsOutOfRange :
      r.header.repairRoundsUsed > 3 →
      ValidationRefusal r (.repairRoundsOutOfRange r.header.repairRoundsUsed)
  | invalidTooling :
      ¬ ValidToolingString r.header.tooling →
      ValidationRefusal r (.invalidTooling r.header.tooling)
  | unexecutedNonNoneTooling :
      r.header.executed = false →
      r.header.tooling ≠ "none" →
      ValidationRefusal r (.unexecutedNonNoneTooling r.header.tooling)
  | verifiedWithoutExecution :
      r.header.status = .verified →
      r.header.executed = false →
      ValidationRefusal r .verifiedWithoutExecution
  | verifiedWithNoneTooling :
      r.header.status = .verified →
      IsNoneTooling r.header.tooling →
      ValidationRefusal r .verifiedWithNoneTooling
  | verifiedIncompleteObligations :
      r.header.status = .verified →
      r.header.obligationsDischarged ≠ 5 →
      ValidationRefusal r (.verifiedIncompleteObligations r.header.obligationsDischarged)
  | nonVerifiedFullObligations :
      (r.header.status = .partial_ ∨ r.header.status = .failed) →
      r.header.obligationsDischarged = 5 →
      ValidationRefusal r (.nonVerifiedFullObligations r.header.status)
  | earlyStopOnVerified :
      r.header.status = .verified →
      r.header.earlyStop ≠ none →
      ValidationRefusal r .earlyStopOnVerified
  | prematureFormalProofExit :
      r.header.mode = .formalProof →
      r.header.executed = true →
      r.header.status ≠ .verified →
      r.header.repairRoundsUsed ≠ 3 →
      r.header.earlyStop = none →
      ValidationRefusal r .prematureFormalProofExit
  | duplicateSection {k} :
      (r.sections.map (·.kind)).count k ≥ 2 →
      ValidationRefusal r (.duplicateSection k)
  | emptySectionBody {s} :
      s ∈ r.sections →
      ¬ HasNonWhitespace s.body →
      ValidationRefusal r (.emptySectionBody s.kind)
  | missingRequiredSection {k} :
      RequiredSection r.header k →
      k ∉ r.sections.map (·.kind) →
      ValidationRefusal r (.missingRequiredSection k)

def validateReportRecord : IntentRecord ValidateReportFn where
  shape := .function _ _
  dom := []
  props :=
    [ ⟨"ok_valid_report", fun f => ∀ r, f r = .ok () → ValidReport r⟩
    , ⟨"refusal_sound", fun f => ∀ r err, f r = .error err → ValidationRefusal r err⟩ ]
  vocab :=
    [ ⟨"ValidReport", Report, ValidReport⟩
    , ⟨"ValidationRefusal", Report × ValidationError, fun p => ValidationRefusal p.1 p.2⟩ ]

end HardToVarySpecification.Records
