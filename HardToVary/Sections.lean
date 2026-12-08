module

public import HardToVary.Types

@[expose] public section

namespace HardToVary.Sections

open HardToVary

def stripTrailingCR (cs : List Char) : List Char :=
  match cs.reverse with
  | '\r' :: rest => rest.reverse
  | _ => cs

def splitLinesAux (acc : List Char) : List Char → List String
  | [] => [String.ofList (stripTrailingCR acc.reverse)]
  | '\n' :: rest =>
      String.ofList (stripTrailingCR acc.reverse) :: splitLinesAux [] rest
  | c :: rest => splitLinesAux (c :: acc) rest

def splitLines (s : String) : List String :=
  splitLinesAux [] s.toList

def joinLines : List String → String
  | [] => ""
  | [line] => line
  | line :: rest => line ++ "\n" ++ joinLines rest

def hasNonWhitespace (s : String) : Bool :=
  s.toList.any (fun c => !c.isWhitespace)

def leadingBackticks : List Char → Nat
  | '`' :: rest => leadingBackticks rest + 1
  | _ => 0

def fenceOpen? (line : String) : Option Nat :=
  let n := leadingBackticks line.toList
  let rest := line.toList.drop n
  if n ≥ 3 && !rest.contains '`' then some n else none

def isFenceClose (k : Nat) (line : String) : Bool :=
  let n := leadingBackticks line.toList
  let rest := line.toList.drop n
  n ≥ k && rest.isEmpty

def stepFence (fence? : Option Nat) (line : String) : Option Nat :=
  match fence? with
  | none => fenceOpen? line
  | some k => if isFenceClose k line then none else some k

def headingTitle? (line : String) : Option String :=
  match line.toList with
  | '#' :: '#' :: ' ' :: rest => some (String.ofList rest)
  | _ => none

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

def annotateFences : Option Nat → List String → List (Option Nat × String) × Option Nat
  | fence?, [] => ([], fence?)
  | fence?, line :: rest =>
      let (tail, finalFence) := annotateFences (stepFence fence? line) rest
      ((fence?, line) :: tail, finalFence)

def groupRawSectionsAux (current : Option (String × List String)) :
    List (Option Nat × String) → List (String × List String)
  | [] =>
      match current with
      | none => []
      | some (title, revBody) => [(title, revBody.reverse)]
  | (none, line) :: rest =>
      match headingTitle? line with
      | some title =>
          let done := match current with
            | none => []
            | some (prevTitle, revBody) => [(prevTitle, revBody.reverse)]
          done ++ groupRawSectionsAux (some (title, [])) rest
      | none =>
          let nextCur := current.map fun (t, rb) => (t, line :: rb)
          groupRawSectionsAux nextCur rest
  | (some _, line) :: rest =>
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
  let (annotated, finalFence) := annotateFences none (splitLines input)
  if finalFence.isSome then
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
