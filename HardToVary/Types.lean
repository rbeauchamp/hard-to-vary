module

public section

namespace HardToVary

inductive Status where
  | verified
  | partial_
  | failed
  deriving @[expose] DecidableEq, @[expose] Repr

inductive Mode where
  | formalProof
  | empirical
  deriving @[expose] DecidableEq, @[expose] Repr

inductive EarlyStopReason where
  | provedImpossible
  | externalBlocker
  deriving @[expose] DecidableEq, @[expose] Repr

structure Header where
  status : Status
  mode : Mode
  executed : Bool
  tooling : String
  obligationsDischarged : Nat
  repairRoundsUsed : Nat
  earlyStop : Option EarlyStopReason := none
  deriving @[expose] DecidableEq, @[expose] Repr

inductive SectionKind where
  | framework
  | executionEvidence
  | codePremiseChecks
  | minimality
  | localRigidity
  | novelReach
  | trustedComputingBase
  | globalLimits
  | falsificationProtocol
  | failClosedDiagnosis
  | iterationLog
  deriving @[expose] DecidableEq, @[expose] Repr

structure Section where
  kind : SectionKind
  body : String
  deriving @[expose] DecidableEq, @[expose] Repr

structure Report where
  header : Header
  sections : List Section
  deriving @[expose] DecidableEq, @[expose] Repr

inductive HeaderError where
  | missingOpeningFence
  | missingClosingFence
  | malformedLine (line : String)
  | unknownKey (key : String)
  | duplicateKey (key : String)
  | missingKey (key : String)
  | invalidStatus (value : String)
  | invalidMode (value : String)
  | invalidExecuted (value : String)
  | invalidTooling (value : String)
  | unexecutedNonNoneTooling (value : String)
  | invalidObligationsDischarged (value : String)
  | invalidRepairRoundsUsed (value : String)
  | invalidEarlyStop (value : String)
  deriving @[expose] DecidableEq, @[expose] Repr

inductive SectionsError where
  | unclosedCodeFence
  | unknownHeading (heading : String)
  | duplicateSection (kind : SectionKind)
  | emptySectionBody (kind : SectionKind)
  deriving @[expose] DecidableEq, @[expose] Repr

inductive ValidationError where
  | obligationsOutOfRange (count : Nat)
  | repairRoundsOutOfRange (rounds : Nat)
  | invalidTooling (value : String)
  | unexecutedNonNoneTooling (value : String)
  | verifiedWithoutExecution
  | verifiedWithNoneTooling
  | verifiedIncompleteObligations (count : Nat)
  | nonVerifiedFullObligations (status : Status)
  | earlyStopOnVerified
  | prematureFormalProofExit
  | duplicateSection (kind : SectionKind)
  | emptySectionBody (kind : SectionKind)
  | missingRequiredSection (kind : SectionKind)
  deriving @[expose] DecidableEq, @[expose] Repr

end HardToVary
