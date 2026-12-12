module

public import HardToVary.Types

@[expose] public section

namespace HardToVarySpecification.Healthy

open HardToVary

def splitLinesAux (acc : List Char) : List Char → List String
  | [] => [String.ofList acc.reverse]
  | '\n' :: rest => String.ofList acc.reverse :: splitLinesAux [] rest
  | c :: rest => splitLinesAux (c :: acc) rest

def dropTrailingCR (s : String) : String :=
  match s.toList.reverse with
  | '\r' :: rest => String.ofList rest.reverse
  | _ => s

def docLines (s : String) : List String :=
  (splitLinesAux [] s.toList).map dropTrailingCR

def joinLines : List String → String
  | [] => ""
  | [x] => x
  | x :: rest => x ++ "\n" ++ joinLines rest

def hasNonWhitespace (s : String) : Prop :=
  ∃ c ∈ s.toList, c.isWhitespace = false ∧ 32 ≤ c.toNat ∧ c.toNat ≠ 127

def isSingleLineTooling (s : String) : Prop :=
  s ≠ "" ∧
    (∀ c ∈ s.toList, 32 ≤ c.toNat ∧ c.toNat ≠ 127) ∧
    (s.toList.head?.map Char.isWhitespace) ≠ some true ∧
    (s.toList.getLast?.map Char.isWhitespace) ≠ some true

def HealthyHeaderInput (input : String) : Prop :=
  ∃ statusVal modeVal execVal toolVal obVal repVal earlyStopLine headerLines rest,
    statusVal ∈ ["VERIFIED", "PARTIAL", "FAILED"] ∧
    modeVal ∈ ["FORMAL_PROOF", "EMPIRICAL"] ∧
    execVal ∈ ["true", "false"] ∧
    isSingleLineTooling toolVal ∧
    (execVal = "false" → toolVal = "none") ∧
    obVal ∈ ["0/5", "1/5", "2/5", "3/5", "4/5", "5/5"] ∧
    repVal ∈ ["0/3", "1/3", "2/3", "3/3"] ∧
    (earlyStopLine = [] ∨
      earlyStopLine = ["EARLY_STOP: PROVED_IMPOSSIBLE"] ∨
      earlyStopLine = ["EARLY_STOP: EXTERNAL_BLOCKER"]) ∧
    docLines input = "```yaml" :: headerLines ++ "```" :: rest ∧
    headerLines.Perm
      ([ "STATUS: " ++ statusVal
       , "MODE: " ++ modeVal
       , "EXECUTED: " ++ execVal
       , "TOOLING: " ++ toolVal
       , "OBLIGATIONS_DISCHARGED: " ++ obVal
       , "REPAIR_ROUNDS_USED: " ++ repVal ] ++ earlyStopLine)

def leadingSpacesChars : List Char → Nat
  | ' ' :: rest => leadingSpacesChars rest + 1
  | _ => 0

def leadingBackticksChars : List Char → Nat
  | '`' :: rest => leadingBackticksChars rest + 1
  | _ => 0

def leadingTildesChars : List Char → Nat
  | '~' :: rest => leadingTildesChars rest + 1
  | _ => 0

def fenceOpenCount? (line : String) : Option Nat :=
  let n := leadingBackticksChars line.toList
  let rest := line.toList.drop n
  if n ≥ 3 ∧ '`' ∉ rest then some n else none

def isDisallowedOutsideFenceLine (line : String) : Prop :=
  let cs := line.toList
  let s := leadingSpacesChars cs
  let afterSpaces := cs.drop s
  let t := leadingTildesChars afterSpaces
  let b := leadingBackticksChars afterSpaces
  let afterTicks := afterSpaces.drop b
  s ≤ 3 ∧ (t ≥ 3 ∨ (s ≥ 1 ∧ b ≥ 3 ∧ '`' ∉ afterTicks))

def isFenceCloseLine (k : Nat) (line : String) : Prop :=
  let n := leadingBackticksChars line.toList
  let rest := line.toList.drop n
  n ≥ k ∧ rest = []

def isInvalidFenceCloseLine (k : Nat) (line : String) : Prop :=
  let cs := line.toList
  let s := leadingSpacesChars cs
  let afterSpaces := cs.drop s
  let n := leadingBackticksChars afterSpaces
  let rest := afterSpaces.drop n
  s ≤ 3 ∧ n ≥ k ∧ (s ≥ 1 ∨ rest ≠ [])

def isHeadingLine (line : String) : Prop :=
  let cs := line.toList
  let s := leadingSpacesChars cs
  s ≤ 3 ∧
    ((∃ rest, cs.drop s = '#' :: '#' :: ' ' :: rest) ∨
     (∃ rest, cs.drop s = '#' :: '#' :: '\t' :: rest) ∨
     cs.drop s = ['#', '#'])

def knownSectionTitle (title : String) : Prop :=
  title ∈
    [ "Framework"
    , "Execution Evidence"
    , "Code Premise Checks"
    , "Minimality"
    , "Local Rigidity"
    , "Novel Reach"
    , "Trusted Computing Base"
    , "Global Limits"
    , "Falsification Protocol"
    , "Fail-Closed Diagnosis"
    , "Iteration Log" ]

inductive BalancedBody : List String → Prop where
  | nil : BalancedBody []
  | plain {line rest} :
      fenceOpenCount? line = none →
      ¬ isDisallowedOutsideFenceLine line →
      ¬ isHeadingLine line →
      BalancedBody rest →
      BalancedBody (line :: rest)
  | fenced {openLine inner closeLine rest k} :
      fenceOpenCount? openLine = some k →
      (∀ l ∈ inner, ¬ isFenceCloseLine k l ∧ ¬ isInvalidFenceCloseLine k l) →
      isFenceCloseLine k closeLine →
      BalancedBody rest →
      BalancedBody (openLine :: inner ++ closeLine :: rest)

inductive SectionBlocks : List String → List String → Prop where
  | nil : SectionBlocks [] []
  | cons {title body rest titles} :
      knownSectionTitle title →
      BalancedBody body →
      hasNonWhitespace (joinLines body) →
      SectionBlocks rest titles →
      title ∉ titles →
      SectionBlocks (("## " ++ title) :: (body ++ rest)) (title :: titles)

def HealthySectionsInput (input : String) : Prop :=
  ∃ preamble rest titles,
    docLines input = preamble ++ rest ∧
    BalancedBody preamble ∧
    SectionBlocks rest titles

def isNoneTooling (s : String) : Prop :=
  s.toList.map Char.toLower = ['n', 'o', 'n', 'e']

def requiredForHeader (h : Header) : List SectionKind :=
  [ .framework, .trustedComputingBase, .globalLimits, .falsificationProtocol ] ++
    (if h.executed = true ∨ h.status = .verified then [.executionEvidence] else []) ++
    (if h.mode = .empirical then [.codePremiseChecks] else []) ++
    (if h.status = .verified ∨ h.mode = .empirical then [.minimality, .novelReach] else []) ++
    (if h.status = .verified then [.localRigidity] else []) ++
    (if h.status = .partial_ ∨ h.status = .failed then [.failClosedDiagnosis] else []) ++
    (if h.repairRoundsUsed > 0 ∨ h.status ≠ .verified then [.iterationLog] else [])

def HealthyReport (r : Report) : Prop :=
  r.header.obligationsDischarged ≤ 5 ∧
  r.header.repairRoundsUsed ≤ 3 ∧
  isSingleLineTooling r.header.tooling ∧
  (r.header.executed = false → r.header.tooling = "none") ∧
  (r.header.status = .verified →
    r.header.executed = true ∧ ¬ isNoneTooling r.header.tooling ∧ r.header.obligationsDischarged = 5) ∧
  (r.header.status = .partial_ ∨ r.header.status = .failed →
    r.header.obligationsDischarged < 5) ∧
  (r.header.status = .verified → r.header.earlyStop = none) ∧
  (r.header.mode = .formalProof ∧ r.header.executed = true ∧ r.header.status ≠ .verified →
    r.header.repairRoundsUsed = 3 ∨ r.header.earlyStop.isSome = true) ∧
  (r.sections.map (·.kind)).Nodup ∧
  (∀ s ∈ r.sections, hasNonWhitespace s.body) ∧
  (∀ k ∈ requiredForHeader r.header, k ∈ r.sections.map (·.kind))

end HardToVarySpecification.Healthy
