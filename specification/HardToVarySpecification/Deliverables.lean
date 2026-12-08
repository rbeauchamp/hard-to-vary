module

public import LeanIntent.Confirmation
public import HardToVarySpecification.Explanations

@[expose] public section

namespace HardToVarySpecification.Deliverables

open LeanIntent
open HardToVary
open HardToVarySpecification.Records
open HardToVarySpecification.Comparison
open HardToVarySpecification.Explanations

theorem emptyKeeps {W : Type} (r : IntentRecord W) : Keeps r [] :=
  (keeps_iff r []).mpr fun _ h => nomatch h

theorem consKeeps {W : Type} {r : IntentRecord W} {a : Answer W} {rest : List (Answer W)}
    (ha : a.KeptBy r) (hrest : Keeps r rest) :
    Keeps r (a :: rest) :=
  (keeps_iff r (a :: rest)).mpr fun x hx => by
    rcases List.mem_cons.mp hx with rfl | hx
    · exact ha
    · exact (keeps_iff r rest).mp hrest x hx

def parseHeaderAnswers : List (Attributed ParseHeaderFn) :=
  [ ⟨⟨⟨"refuses five-key header omitting MODE", .entailment,
      fun f => ∀ hdr, f fiveKeyHeaderInput ≠ .ok hdr⟩, .confirmed⟩, ownerAnswerer⟩
  , ⟨⟨⟨"refuses invalid EARLY_STOP header value", .entailment,
      fun f => ∀ hdr, f invalidEarlyStopHeaderInput ≠ .ok hdr⟩, .confirmed⟩, ownerAnswerer⟩ ]

def parseHeaderDeliverable : Deliverable ParseHeaderFn where
  record := parseHeaderRecord
  explanation := parseHeaderExplained
  answers := parseHeaderAnswers
  keeps := consKeeps parseHeader_refuses_fiveKeyHeader
    (consKeeps parseHeader_refuses_invalid_earlyStop (emptyKeeps _))

def parseSectionsDeliverable : Deliverable ParseSectionsFn where
  record := parseSectionsRecord
  explanation := parseSectionsExplained
  answers := []
  keeps := emptyKeeps _

def validateReportAnswers : List (Attributed ValidateReportFn) :=
  [ ⟨⟨⟨"accepts FORMAL_PROOF PARTIAL report without Minimality, Local Rigidity, or Novel Reach", .entailment,
      fun f => f formalProofPartialNoObligSectionsReport = .ok ()⟩, .confirmed⟩, ownerAnswerer⟩
  , ⟨⟨⟨"refuses EARLY_STOP on VERIFIED report", .entailment,
      fun f => ∀ (r : Report), r.header.status = .verified → r.header.earlyStop ≠ none → f r ≠ .ok ()⟩, .confirmed⟩, ownerAnswerer⟩
  , ⟨⟨⟨"refuses premature FORMAL_PROOF exit without 3 repair rounds or EARLY_STOP", .entailment,
      fun f => ∀ (r : Report), r.header.mode = .formalProof → r.header.executed = true →
        r.header.status ≠ .verified → r.header.repairRoundsUsed ≠ 3 →
        r.header.earlyStop = none → f r ≠ .ok ()⟩, .confirmed⟩, ownerAnswerer⟩
  , ⟨⟨⟨"requires Iteration Log whenever repair rounds > 0 or status != VERIFIED", .entailment,
      fun f => ∀ (r : Report), (r.header.repairRoundsUsed > 0 ∨ r.header.status ≠ .verified) →
        SectionKind.iterationLog ∉ r.sections.map Section.kind → f r ≠ .ok ()⟩, .confirmed⟩, ownerAnswerer⟩ ]

def validateReportDeliverable : Deliverable ValidateReportFn where
  record := validateReportRecord
  explanation := validateReportExplained
  answers := validateReportAnswers
  keeps := consKeeps validateReport_accepts_formalProof_partial_without_oblig_sections
    (consKeeps validateReport_refuses_earlyStop_on_verified
      (consKeeps validateReport_refuses_premature_formalProof_exit
        (consKeeps validateReport_requires_iterationLog (emptyKeeps _))))

end HardToVarySpecification.Deliverables
