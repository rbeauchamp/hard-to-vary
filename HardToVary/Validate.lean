module

public import HardToVary.Types
public import HardToVary.Header
public import HardToVary.Sections

@[expose] public section

namespace HardToVary.Validate

open HardToVary

inductive AuditError where
  | header (err : HeaderError)
  | sections (err : SectionsError)
  | validation (err : ValidationError)
  deriving @[expose] DecidableEq, @[expose] Repr

def isNoneTooling (s : String) : Bool :=
  s.toList.map Char.toLower == ['n', 'o', 'n', 'e']

def isRequiredSection (h : Header) : SectionKind → Bool
  | .framework => true
  | .executionEvidence => h.executed || h.status == .verified
  | .codePremiseChecks => h.mode == .empirical
  | .minimality => h.status == .verified || h.mode == .empirical
  | .localRigidity => h.status == .verified
  | .novelReach => h.status == .verified || h.mode == .empirical
  | .trustedComputingBase => true
  | .globalLimits => true
  | .falsificationProtocol => true
  | .failClosedDiagnosis => h.status == .partial_ || h.status == .failed
  | .iterationLog => h.repairRoundsUsed > 0 || h.status != .verified

def allSectionKinds : List SectionKind :=
  [ .framework
  , .executionEvidence
  , .codePremiseChecks
  , .minimality
  , .localRigidity
  , .novelReach
  , .trustedComputingBase
  , .globalLimits
  , .falsificationProtocol
  , .failClosedDiagnosis
  , .iterationLog ]

def checkDuplicateSections (allKinds : List SectionKind) :
    List SectionKind → Except ValidationError Unit
  | [] => .ok ()
  | k :: rest =>
      if allKinds.count k ≥ 2 then
        .error (.duplicateSection k)
      else
        checkDuplicateSections allKinds rest

def checkSectionBodies : List Section → Except ValidationError Unit
  | [] => .ok ()
  | s :: rest =>
      if HardToVary.Sections.hasNonWhitespace s.body then
        checkSectionBodies rest
      else
        .error (.emptySectionBody s.kind)

def checkRequiredSections (h : Header) (present : List SectionKind) :
    List SectionKind → Except ValidationError Unit
  | [] => .ok ()
  | k :: rest =>
      if isRequiredSection h k && !present.contains k then
        .error (.missingRequiredSection k)
      else
        checkRequiredSections h present rest

@[noinline] def validateReport (r : Report) : Except ValidationError Unit :=
  if r.header.obligationsDischarged > 5 then
    .error (.obligationsOutOfRange r.header.obligationsDischarged)
  else if r.header.repairRoundsUsed > 3 then
    .error (.repairRoundsOutOfRange r.header.repairRoundsUsed)
  else if !HardToVary.Header.isValidToolingString r.header.tooling then
    .error (.invalidTooling r.header.tooling)
  else if r.header.executed == false && r.header.tooling != "none" then
    .error (.unexecutedNonNoneTooling r.header.tooling)
  else if r.header.status == .verified && r.header.executed == false then
    .error .verifiedWithoutExecution
  else if r.header.status == .verified && isNoneTooling r.header.tooling then
    .error .verifiedWithNoneTooling
  else if r.header.status == .verified && r.header.obligationsDischarged != 5 then
    .error (.verifiedIncompleteObligations r.header.obligationsDischarged)
  else if (r.header.status == .partial_ || r.header.status == .failed) &&
      r.header.obligationsDischarged == 5 then
    .error (.nonVerifiedFullObligations r.header.status)
  else if r.header.status == .verified && r.header.earlyStop.isSome then
    .error .earlyStopOnVerified
  else if r.header.mode == .formalProof && r.header.executed && r.header.status != .verified &&
      r.header.repairRoundsUsed != 3 && r.header.earlyStop.isNone then
    .error .prematureFormalProofExit
  else
    let kinds := r.sections.map (·.kind)
    match checkDuplicateSections kinds kinds with
    | .error err => .error err
    | .ok () =>
        match checkSectionBodies r.sections with
        | .error err => .error err
        | .ok () => checkRequiredSections r.header kinds allSectionKinds

def auditReport (input : String) : Except AuditError Report :=
  match HardToVary.Header.parseHeader input with
  | .error err => .error (.header err)
  | .ok header =>
      match HardToVary.Sections.parseSections input with
      | .error err => .error (.sections err)
      | .ok sections =>
          let report : Report := { header, sections }
          match validateReport report with
          | .error err => .error (.validation err)
          | .ok () => .ok report

end HardToVary.Validate
