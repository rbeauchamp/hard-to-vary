module

public import LeanIntent.Execution
public import HardToVarySpecification.Deliverables

@[expose] public section

namespace HardToVarySpecification.Execution

open LeanIntent
open HardToVarySpecification.Deliverables

def parseHeaderRuns : Runs parseHeaderDeliverable where
  executable := `«hard-to-vary»

def parseSectionsRuns : Runs parseSectionsDeliverable where
  executable := `«hard-to-vary»

def validateReportRuns : Runs validateReportDeliverable where
  executable := `«hard-to-vary»

end HardToVarySpecification.Execution
