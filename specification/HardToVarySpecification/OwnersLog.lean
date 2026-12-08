module

public import LeanIntent.Confirmation
public import HardToVarySpecification.OwnersLogEntries

@[expose] public section

namespace HardToVarySpecification.OwnersLog

open LeanIntent

def hardToVaryOwnersLog : OwnersLog where
  statements :=
    [ OwnersLogEntries.ownersStmt
    , OwnersLogEntries.originStmt
    , OwnersLogEntries.toolSpecVerifyStmt
    , OwnersLogEntries.restatement_parseHeader
    , OwnersLogEntries.answer_fork1_requireMode
    , OwnersLogEntries.answer_amend_invalidEarlyStop
    , OwnersLogEntries.restatement_parseSections
    , OwnersLogEntries.restatement_validateReport
    , OwnersLogEntries.answer_fork2_formalProofPartial
    , OwnersLogEntries.answer_amend_earlyStopOnVerified
    , OwnersLogEntries.answer_amend_prematureFormalProofExit
    , OwnersLogEntries.answer_amend_iterationLog ]

end HardToVarySpecification.OwnersLog
