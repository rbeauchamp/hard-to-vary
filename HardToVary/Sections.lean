module

public import HardToVary.Types
public import HardToVary.Header

@[expose] public section

namespace HardToVary.Sections

open HardToVary

def joinLines : List String → String
  | [] => ""
  | [line] => line
  | line :: rest => line ++ "\n" ++ joinLines rest

def hasNonWhitespace (s : String) : Bool :=
  s.toList.any (fun c => !c.isWhitespace && !HardToVary.Header.isControlChar c)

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
  if n ≥ 3 && !rest.contains '`' then some n else none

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

def decodeRawSections : List (String × List String) → Except SectionsError (List Section)
  | [] => .ok []
  | (title, bodyLines) :: rest =>
      match parseSectionKind? title with
      | none => .error (.unknownHeading title)
      | some kind =>
          match decodeRawSections rest with
          | .error err => .error err
          | .ok secs => .ok (Section.mk kind (joinLines bodyLines) :: secs)

def checkNoDuplicateKinds (allKinds : List SectionKind) :
    List SectionKind → Except SectionsError Unit
  | [] => .ok ()
  | k :: rest =>
      if allKinds.count k ≥ 2 then
        .error (.duplicateSection k)
      else
        checkNoDuplicateKinds allKinds rest

def checkNonEmptyBodies : List Section → Except SectionsError Unit
  | [] => .ok ()
  | s :: rest =>
      if hasNonWhitespace s.body then
        checkNonEmptyBodies rest
      else
        .error (.emptySectionBody s.kind)

@[noinline] def parseSections (input : String) : Except SectionsError (List Section) :=
  let (annotated, finalFence) := annotateFences .outside (HardToVary.Header.splitLines input)
  if finalFence != .outside then
    .error .unclosedCodeFence
  else
    let raw := groupRawSectionsAux none annotated
    match decodeRawSections raw with
    | .error err => .error err
    | .ok secs =>
        let kinds := secs.map (·.kind)
        match checkNoDuplicateKinds kinds kinds with
        | .error err => .error err
        | .ok () =>
            match checkNonEmptyBodies secs with
            | .error err => .error err
            | .ok () => .ok secs

end HardToVary.Sections
