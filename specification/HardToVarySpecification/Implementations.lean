module

public import LeanIntent.Implementation
public import HardToVarySpecification.Deliverables
public import HardToVarySpecification.Refinement

@[expose] public section

namespace HardToVarySpecification.Implementations

open LeanIntent
open HardToVarySpecification.Deliverables
open HardToVarySpecification.Refinement

def parseHeaderImplementation : Implementation parseHeaderDeliverable where
  subject := HardToVary.Header.parseHeader
  meets := parseHeader_meets

def parseSectionsImplementation : Implementation parseSectionsDeliverable where
  subject := HardToVary.Sections.parseSections
  meets := parseSections_meets

def validateReportImplementation : Implementation validateReportDeliverable where
  subject := HardToVary.Validate.validateReport
  meets := validateReport_meets

end HardToVarySpecification.Implementations
