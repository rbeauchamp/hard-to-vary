module

public import LeanIntent.Explain
public import HardToVarySpecification.Records
public import HardToVarySpecification.Adequacy
public import HardToVarySpecification.Comparison

@[expose] public section

namespace HardToVarySpecification.Explanations

open LeanIntent
open HardToVary
open HardToVarySpecification.Healthy
open HardToVarySpecification.Records
open HardToVarySpecification.Adequacy
open HardToVarySpecification.Comparison

def ownerId : LeanIntent.Ident := .of "rbeauchamp"

def ownerStanding : Restatement := .confirmed ownerId

def ownerAnswerer : Answerer := .owner ownerId

theorem parseHeader_refuses_fiveKeyHeader :
    ∀ f : ParseHeaderFn, parseHeaderRecord.Meets f →
      ∀ hdr, f fiveKeyHeaderInput ≠ .ok hdr := by
  intro f hf hdr hok
  exact validHeader_and_refusal_disjoint
    (hf.2 _ List.mem_cons_self fiveKeyHeaderInput hdr hok)
    fiveKeyHeaderInput_missingMode

theorem parseHeader_accepts_healthy_sample :
    ∀ f : ParseHeaderFn, parseHeaderRecord.Meets f →
      f sampleHeaderInput = .ok sampleHeader := by
  intro f hf
  obtain ⟨hdr, hok⟩ := parseHeader_healthy_owed f sampleHeaderInput hf sampleHeaderInput_healthy
  have hv := hf.2 _ List.mem_cons_self sampleHeaderInput hdr hok
  have heq := validHeader_unique hv sampleHeaderInput_valid
  rw [heq] at hok
  exact hok

def invalidEarlyStopHeaderInput : String :=
  "```yaml" ++ "\n" ++
  ("STATUS: PARTIAL" ++ "\n" ++
  ("MODE: FORMAL_PROOF" ++ "\n" ++
  ("EXECUTED: true" ++ "\n" ++
  ("TOOLING: Lean 4.36.0" ++ "\n" ++
  ("OBLIGATIONS_DISCHARGED: 2/5" ++ "\n" ++
  ("REPAIR_ROUNDS_USED: 1/3" ++ "\n" ++
  ("EARLY_STOP: LAZY" ++ "\n" ++
  "```")))))))

theorem invalidEarlyStopHeaderInput_lines :
    Records.splitLines invalidEarlyStopHeaderInput =
      [ "```yaml"
      , "STATUS: PARTIAL"
      , "MODE: FORMAL_PROOF"
      , "EXECUTED: true"
      , "TOOLING: Lean 4.36.0"
      , "OBLIGATIONS_DISCHARGED: 2/5"
      , "REPAIR_ROUNDS_USED: 1/3"
      , "EARLY_STOP: LAZY"
      , "```" ] := by
  unfold invalidEarlyStopHeaderInput
  rw [splitLines_cons_nl "```yaml" _ (by decide)]
  rw [splitLines_cons_nl "STATUS: PARTIAL" _ (by decide)]
  rw [splitLines_cons_nl "MODE: FORMAL_PROOF" _ (by decide)]
  rw [splitLines_cons_nl "EXECUTED: true" _ (by decide)]
  rw [splitLines_cons_nl "TOOLING: Lean 4.36.0" _ (by decide)]
  rw [splitLines_cons_nl "OBLIGATIONS_DISCHARGED: 2/5" _ (by decide)]
  rw [splitLines_cons_nl "REPAIR_ROUNDS_USED: 1/3" _ (by decide)]
  rw [splitLines_cons_nl "EARLY_STOP: LAZY" _ (by decide)]
  decide

theorem parseHeader_refuses_invalid_earlyStop :
    ∀ f : ParseHeaderFn, parseHeaderRecord.Meets f →
      ∀ hdr, f invalidEarlyStopHeaderInput ≠ .ok hdr := by
  intro f hf hdr hok
  have href : HeaderRefusal invalidEarlyStopHeaderInput (.invalidEarlyStop "LAZY") :=
    .invalidEarlyStop
      (body :=
        [ "STATUS: PARTIAL"
        , "MODE: FORMAL_PROOF"
        , "EXECUTED: true"
        , "TOOLING: Lean 4.36.0"
        , "OBLIGATIONS_DISCHARGED: 2/5"
        , "REPAIR_ROUNDS_USED: 1/3"
        , "EARLY_STOP: LAZY" ])
      (tail := [])
      invalidEarlyStopHeaderInput_lines (by decide) (by decide) rfl
  exact validHeader_and_refusal_disjoint
    (hf.2 _ List.mem_cons_self invalidEarlyStopHeaderInput hdr hok) href

def parseHeaderExplained : Explanation parseHeaderRecord where
  shape :=
    { requires := "parseHeader is a total pure function from String to Except HeaderError Header."
      rulesOut := "Subjects with side effects, partiality, or another signature."
      allows := "Any total pure function of type String -> Except HeaderError Header."
      freedom := "Fixes only the pure function signature." }
  dom := []
  props :=
    [ { requires := "For every input and returned header, ok_valid_header requires ValidHeader input hdr: the input begins with a closed ```yaml ... ``` block whose lines are key-value pairs for the six required keys STATUS, MODE (FORMAL_PROOF or EMPIRICAL), EXECUTED, TOOLING, OBLIGATIONS_DISCHARGED, REPAIR_ROUNDS_USED plus optional EARLY_STOP (PROVED_IMPOSSIBLE or EXTERNAL_BLOCKER), with no duplicates, unknown keys, or malformed values, and with EXECUTED: false forcing TOOLING: none."
        rulesOut := "Accepting unclosed or missing fences, missing MODE or other required keys, duplicate or unknown keys, invalid EARLY_STOP tokens, malformed field values (including C0/DEL control characters in TOOLING), or EXECUTED: false with non-none TOOLING."
        allows := "Any total parser that accepts valid six-key (or seven-key with optional EARLY_STOP) fenced YAML headers and returns the exact parsed Header."
        freedom := "Fixes the returned Header uniquely whenever an input is accepted." }
    , { requires := "For every input and returned HeaderError, refusal_sound requires HeaderRefusal input err to witness an actual header defect matching the error constructor."
        rulesOut := "Refusing a valid header or returning a HeaderError whose defect does not hold of the input."
        allows := "Any deterministic error choice when an invalid input has multiple simultaneous header defects."
        freedom := "When multiple HeaderRefusal causes hold on the same invalid input, any matching HeaderError constructor is permitted (HeaderFreedom)." } ]
  vocab :=
    [ { requires := "ValidHeader holds of (input, hdr) iff input starts with a closed ```yaml block with no inner ``` fence, every body line parses as a valid key-value pair among the six required keys plus optional EARLY_STOP without duplicates, every field parses to the corresponding field of hdr (with omitted EARLY_STOP giving none), and executed = false implies tooling = \"none\"."
        rulesOut := "Headers omitting MODE or any other required key, headers with duplicate or unknown keys, invalid values including invalid EARLY_STOP, or unexecuted non-none tooling."
        allows := "Any well-formed six-key or seven-key fenced YAML header block with arbitrary trailing report lines after the closing fence."
        freedom := "Predicate defining exact header acceptance and decoded Header value." }
    , { requires := "HeaderRefusal holds of (input, err) iff err is one of the fourteen closed HeaderError constructors and its corresponding structural or value defect holds of input."
        rulesOut := "Inventing errors not grounded in the input lines."
        allows := "Any matching error constructor among defects present in input."
        freedom := "Predicate defining grounded error diagnostics." } ]
  restatement := ownerStanding
  consequences :=
    [ { consequence := ⟨"refuses five-key header omitting MODE", .entailment,
          fun f => ∀ hdr, f fiveKeyHeaderInput ≠ .ok hdr⟩
        holds := parseHeader_refuses_fiveKeyHeader
        gloss :=
          { requires := "Any subject meeting parseHeaderRecord refuses a five-key header that omits MODE."
            rulesOut := "Defaulting a missing MODE key to FORMAL_PROOF."
            allows := "Refusing with missingKey \"MODE\" or another holding HeaderRefusal."
            freedom := "Owner-confirmed Fork 1 answer (2026-12-08): MODE is explicitly required in every header." }
        settled := .answered ownerAnswerer .confirmed }
    , { consequence := ⟨"refuses invalid EARLY_STOP header value", .entailment,
          fun f => ∀ hdr, f invalidEarlyStopHeaderInput ≠ .ok hdr⟩
        holds := parseHeader_refuses_invalid_earlyStop
        gloss :=
          { requires := "Any subject meeting parseHeaderRecord refuses a header whose optional EARLY_STOP value is not PROVED_IMPOSSIBLE or EXTERNAL_BLOCKER."
            rulesOut := "Accepting unrecognized or free-text EARLY_STOP tokens."
            allows := "Refusing with invalidEarlyStop or another holding HeaderRefusal."
            freedom := "Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08)." }
        settled := .answered ownerAnswerer .confirmed }
    , { consequence := ⟨"accepts healthy six-key FORMAL_PROOF header", .entailment,
          fun f => f sampleHeaderInput = .ok sampleHeader⟩
        holds := parseHeader_accepts_healthy_sample
        gloss :=
          { requires := "Any subject meeting parseHeaderRecord accepts sampleHeaderInput (with EARLY_STOP omitted) and returns sampleHeader."
            rulesOut := "Refusing valid six-key FORMAL_PROOF headers."
            allows := "Exact decoding of valid six-key headers with earlyStop = none."
            freedom := "Fixed uniquely to .ok sampleHeader." }
        settled := .derived } ]

theorem parseSections_accepts_healthy_sample :
    ∀ f : ParseSectionsFn, parseSectionsRecord.Meets f →
      f sampleSectionsInput = .ok sampleSections := by
  intro f hf
  obtain ⟨secs, hok⟩ := parseSections_healthy_owed f sampleSectionsInput hf sampleSectionsInput_healthy
  have hv := hf.2 _ List.mem_cons_self sampleSectionsInput secs hok
  have heq := validSections_unique hv sampleSectionsInput_valid
  rw [heq] at hok
  exact hok

theorem parseSections_refuses_unclosed_fence :
    ∀ f : ParseSectionsFn, parseSectionsRecord.Meets f →
      ∀ secs, f "```yaml\nSTATUS: VERIFIED" ≠ .ok secs := by
  intro f hf secs hok
  exact validSections_and_refusal_disjoint
    (hf.2 _ List.mem_cons_self "```yaml\nSTATUS: VERIFIED" secs hok)
    (.unclosedCodeFence (by decide))

def parseSectionsExplained : Explanation parseSectionsRecord where
  shape :=
    { requires := "parseSections is a total pure function from String to Except SectionsError (List Section)."
      rulesOut := "Subjects with side effects, partiality, or another signature."
      allows := "Any total pure function of type String -> Except SectionsError (List Section)."
      freedom := "Fixes only the pure function signature." }
  dom := []
  props :=
    [ { requires := "For every input and returned section list, ok_valid_sections requires ValidSections input secs: all backtick code fences close cleanly without trailing characters or leading indentation (refusing tilde and indented fences), every level-2 heading ## <Title> outside fences (including indented or tab-separated ## lines) matches one of the eleven closed SectionKind titles (including Iteration Log) without duplicates, and every section body contains at least one printable non-whitespace character (excluding C0/DEL control characters)."
        rulesOut := "Accepting unclosed code fences, unrecognized ## headings outside fences, duplicate section kinds, or empty/whitespace-only section bodies."
        allows := "Any total parser that tracks backtick fences, ignores headings inside fences, and returns the exact ordered list of parsed sections."
        freedom := "Fixes the returned List Section uniquely whenever an input is accepted." }
    , { requires := "For every input and returned SectionsError, refusal_sound requires SectionsRefusal input err to witness an actual section-parsing defect matching the error constructor."
        rulesOut := "Refusing valid sections or returning a SectionsError whose defect does not hold of the input."
        allows := "Any deterministic error choice when an invalid input has multiple simultaneous section defects."
        freedom := "When multiple SectionsRefusal causes hold on the same invalid input, any matching SectionsError constructor is permitted (SectionsFreedom)." } ]
  vocab :=
    [ { requires := "ValidSections holds of (input, secs) iff rawSectionsOf input ends with finalFence = FenceState.outside, every raw section header maps via parseSectionKind? to the corresponding Section in secs with body equal to joinLines of its raw body lines, the section kinds are duplicate-free, and every section body has non-whitespace content (excluding C0/DEL control characters)."
        rulesOut := "Unclosed fences (including fences with trailing spaces on closing fence lines), unrecognized headings, duplicate section kinds, or blank section bodies."
        allows := "Any input with balanced backtick fences and zero or more distinct, non-blank recognized ## sections."
        freedom := "Predicate defining exact section extraction and validity." }
    , { requires := "SectionsRefusal holds of (input, err) iff err is one of the four closed SectionsError constructors and its corresponding fence, unknown-heading, duplicate-section, or empty-body defect holds of rawSectionsOf input."
        rulesOut := "Fabricated or mismatched section errors."
        allows := "Any matching error constructor among defects present in input."
        freedom := "Predicate defining grounded section diagnostics." } ]
  restatement := ownerStanding
  consequences :=
    [ { consequence := ⟨"accepts healthy sections input", .entailment,
          fun f => f sampleSectionsInput = .ok sampleSections⟩
        holds := parseSections_accepts_healthy_sample
        gloss :=
          { requires := "Any subject meeting parseSectionsRecord accepts sampleSectionsInput and returns sampleSections."
            rulesOut := "Refusing valid fenced Markdown section inputs."
            allows := "Exact extraction of recognized sections outside code fences."
            freedom := "Fixed uniquely to .ok sampleSections." }
        settled := .derived }
    , { consequence := ⟨"refuses unclosed backtick code fence", .entailment,
          fun f => ∀ secs, f "```yaml\nSTATUS: VERIFIED" ≠ .ok secs⟩
        holds := parseSections_refuses_unclosed_fence
        gloss :=
          { requires := "Any subject meeting parseSectionsRecord refuses an input with an unclosed backtick fence."
            rulesOut := "Accepting inputs whose code fence never closes."
            allows := "Refusing with unclosedCodeFence or another holding SectionsRefusal."
            freedom := "Fixes refusal on unclosed fences." }
        settled := .derived } ]

theorem validateReport_accepts_formalProof_partial_without_oblig_sections :
    ∀ f : ValidateReportFn, validateReportRecord.Meets f →
      f formalProofPartialNoObligSectionsReport = .ok () := by
  intro f hf
  exact validateReport_healthy_owed f formalProofPartialNoObligSectionsReport hf
    ((validReport_iff_healthy _).mp formalProofPartialNoObligSectionsReport_valid)

theorem validateReport_refuses_verified_anyCase_none :
    ∀ f : ValidateReportFn, validateReportRecord.Meets f →
      ∀ r, r.header.status = .verified → IsNoneTooling r.header.tooling → f r ≠ .ok () := by
  intro f hf r hst hnone hok
  exact ((hf.2 _ List.mem_cons_self r hok).2.2.2.2.1 hst).2.1 hnone

theorem validateReport_requires_empirical_sections :
    ∀ f : ValidateReportFn, validateReportRecord.Meets f →
      ∀ r, r.header.mode = .empirical →
        (SectionKind.codePremiseChecks ∉ r.sections.map (·.kind) ∨
          SectionKind.minimality ∉ r.sections.map (·.kind) ∨
          SectionKind.novelReach ∉ r.sections.map (·.kind)) →
        f r ≠ .ok () := by
  intro f hf r hmode hmiss hok
  have hvalid := hf.2 _ List.mem_cons_self r hok
  have hreq := hvalid.2.2.2.2.2.2.2.2.2.2
  rcases hmiss with hc | hm | hn
  · exact hc (hreq .codePremiseChecks (by simp [RequiredSection, hmode]))
  · exact hm (hreq .minimality (by simp [RequiredSection, hmode]))
  · exact hn (hreq .novelReach (by simp [RequiredSection, hmode]))

theorem validateReport_refuses_earlyStop_on_verified :
    ∀ f : ValidateReportFn, validateReportRecord.Meets f →
      ∀ r, r.header.status = .verified → r.header.earlyStop ≠ none → f r ≠ .ok () := by
  intro f hf r hst hne hok
  have hvalid := hf.2 _ List.mem_cons_self r hok
  exact hne (hvalid.2.2.2.2.2.2.1 hst)

theorem validateReport_refuses_premature_formalProof_exit :
    ∀ f : ValidateReportFn, validateReportRecord.Meets f →
      ∀ r, r.header.mode = .formalProof → r.header.executed = true →
        r.header.status ≠ .verified → r.header.repairRoundsUsed ≠ 3 →
        r.header.earlyStop = none → f r ≠ .ok () := by
  intro f hf r hmd hex hst hrep hnone hok
  have hvalid := hf.2 _ List.mem_cons_self r hok
  rcases hvalid.2.2.2.2.2.2.2.1 ⟨hmd, hex, hst⟩ with h3 | hsome
  · exact hrep h3
  · rw [hnone] at hsome; cases hsome

theorem validateReport_requires_iterationLog :
    ∀ f : ValidateReportFn, validateReportRecord.Meets f →
      ∀ r, (r.header.repairRoundsUsed > 0 ∨ r.header.status ≠ .verified) →
        SectionKind.iterationLog ∉ r.sections.map Section.kind → f r ≠ .ok () := by
  intro f hf r hneed hmiss hok
  have hvalid := hf.2 _ List.mem_cons_self r hok
  exact hmiss (hvalid.2.2.2.2.2.2.2.2.2.2 .iterationLog hneed)

def validateReportExplained : Explanation validateReportRecord where
  shape :=
    { requires := "validateReport is a total pure function from Report to Except ValidationError Unit."
      rulesOut := "Subjects with side effects, partiality, or another signature."
      allows := "Any total pure function of type Report -> Except ValidationError Unit."
      freedom := "Fixes only the pure function signature." }
  dom := []
  props :=
    [ { requires := "For every report accepted with Except.ok (), ok_valid_report requires ValidReport r: obligationsDischarged <= 5, repairRoundsUsed <= 3, ValidToolingString tooling, executed = false -> tooling = \"none\", status = verified -> executed = true ∧ ¬ IsNoneTooling tooling ∧ obligationsDischarged = 5 ∧ earlyStop = none, status = partial_ ∨ failed -> obligationsDischarged < 5, FORMAL_PROOF ∧ executed = true ∧ status ≠ verified -> repairRoundsUsed = 3 ∨ earlyStop.isSome, section kinds are duplicate-free, every section body has non-whitespace content, and every RequiredSection r.header k (including Iteration Log when repairRoundsUsed > 0 ∨ status ≠ verified) appears in r.sections."
        rulesOut := "Accepting out-of-range counts, malformed tooling (including C0/DEL control characters), unexecuted non-none tooling, VERIFIED with executed=false or any case variant of \"none\" tooling or <5 obligations or EARLY_STOP, PARTIAL/FAILED with 5 obligations, premature FORMAL_PROOF exits with <3 repair rounds and no EARLY_STOP, duplicate or blank/control-only sections, or missing required sections."
        allows := "Accepting every report satisfying ValidReport r, including FORMAL_PROOF PARTIAL/FAILED reports without Minimality, Local Rigidity, or Novel Reach sections once repair rounds are exhausted or EARLY_STOP is declared."
        freedom := "Fixes acceptance uniquely on every report." }
    , { requires := "For every report and returned ValidationError, refusal_sound requires ValidationRefusal r err to witness an actual validation violation matching the error constructor."
        rulesOut := "Refusing a valid report or returning a ValidationError whose violation does not hold of r."
        allows := "Any deterministic error choice when an invalid report violates multiple rules simultaneously."
        freedom := "When multiple ValidationRefusal causes hold on the same invalid report, any matching ValidationError constructor is permitted (ValidationFreedom)." } ]
  vocab :=
    [ { requires := "ValidReport holds of r iff all header bounds, tooling and status/execution/obligation/anti-quitting invariants, section uniqueness and non-blankness, and RequiredSection coverage (including Iteration Log) hold of r."
        rulesOut := "Reports violating any header, anti-quitting, or section invariant."
        allows := "Every compliant FORMAL_PROOF or EMPIRICAL report."
        freedom := "Predicate defining exact report compliance." }
    , { requires := "ValidationRefusal holds of (r, err) iff err is one of the thirteen closed ValidationError constructors and its corresponding invariant violation holds of r."
        rulesOut := "Fabricated or mismatched validation errors."
        allows := "Any matching error constructor among violations present in r."
        freedom := "Predicate defining grounded validation diagnostics." } ]
  restatement := ownerStanding
  consequences :=
    [ { consequence := ⟨"accepts FORMAL_PROOF PARTIAL report without Minimality, Local Rigidity, or Novel Reach", .entailment,
          fun f => f formalProofPartialNoObligSectionsReport = .ok ()⟩
        holds := validateReport_accepts_formalProof_partial_without_oblig_sections
        gloss :=
          { requires := "Any subject meeting validateReportRecord accepts a FORMAL_PROOF PARTIAL report (with 3/3 repair rounds and Iteration Log) omitting Minimality, Local Rigidity, and Novel Reach while providing Framework, Execution Evidence, Trusted Computing Base, Global Limits, Falsification Protocol, Fail-Closed Diagnosis, and Iteration Log."
            rulesOut := "Requiring Minimality, Local Rigidity, or Novel Reach on FORMAL_PROOF PARTIAL or FAILED reports."
            allows := "Accepting fail-closed partial or failed formal-proof diagnoses without those three sections."
            freedom := "Owner-confirmed Fork 2 answer (2026-12-08)." }
        settled := .answered ownerAnswerer .confirmed }
    , { consequence := ⟨"refuses EARLY_STOP on VERIFIED report", .entailment,
          fun f => ∀ (r : Report), r.header.status = .verified → r.header.earlyStop ≠ none → f r ≠ .ok ()⟩
        holds := validateReport_refuses_earlyStop_on_verified
        gloss :=
          { requires := "Any subject meeting validateReportRecord refuses a VERIFIED report that declares EARLY_STOP."
            rulesOut := "Combining STATUS: VERIFIED with EARLY_STOP."
            allows := "Refusing with earlyStopOnVerified or another holding ValidationRefusal."
            freedom := "Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08)." }
        settled := .answered ownerAnswerer .confirmed }
    , { consequence := ⟨"refuses premature FORMAL_PROOF exit without 3 repair rounds or EARLY_STOP", .entailment,
          fun f => ∀ (r : Report), r.header.mode = .formalProof → r.header.executed = true →
            r.header.status ≠ .verified → r.header.repairRoundsUsed ≠ 3 →
            r.header.earlyStop = none → f r ≠ .ok ()⟩
        holds := validateReport_refuses_premature_formalProof_exit
        gloss :=
          { requires := "Any subject meeting validateReportRecord refuses an executed non-VERIFIED FORMAL_PROOF report with fewer than 3 repair rounds and no EARLY_STOP."
            rulesOut := "Quitting a formal-proof verification early without exhausting 3 repair rounds or declaring PROVED_IMPOSSIBLE/EXTERNAL_BLOCKER."
            allows := "Refusing with prematureFormalProofExit or another holding ValidationRefusal."
            freedom := "Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08)." }
        settled := .answered ownerAnswerer .confirmed }
    , { consequence := ⟨"requires Iteration Log whenever repair rounds > 0 or status != VERIFIED", .entailment,
          fun f => ∀ (r : Report), (r.header.repairRoundsUsed > 0 ∨ r.header.status ≠ .verified) →
            SectionKind.iterationLog ∉ r.sections.map Section.kind → f r ≠ .ok ()⟩
        holds := validateReport_requires_iterationLog
        gloss :=
          { requires := "Any subject meeting validateReportRecord refuses any report with repairRoundsUsed > 0 or status != VERIFIED that omits ## Iteration Log."
            rulesOut := "Omitting the repair trajectory log after repairs or on PARTIAL/FAILED outcomes."
            allows := "Refusing with missingRequiredSection .iterationLog or another holding ValidationRefusal."
            freedom := "Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08)." }
        settled := .answered ownerAnswerer .confirmed }
    , { consequence := ⟨"refuses VERIFIED report with case-variant none tooling", .entailment,
          fun f => ∀ (r : Report), r.header.status = .verified → IsNoneTooling r.header.tooling → f r ≠ .ok ()⟩
        holds := validateReport_refuses_verified_anyCase_none
        gloss :=
          { requires := "Any subject meeting validateReportRecord refuses a VERIFIED report whose tooling equals \"none\" under case-folding."
            rulesOut := "Bypassing the VERIFIED non-none tooling check via \"None\" or \"NONE\"."
            allows := "Refusing with verifiedWithNoneTooling or another holding ValidationRefusal."
            freedom := "Fixes refusal on every case variant of none tooling when status is verified." }
        settled := .derived }
    , { consequence := ⟨"requires Code Premise Checks, Minimality, and Novel Reach on EMPIRICAL reports", .entailment,
          fun f => ∀ (r : Report), r.header.mode = .empirical →
            (SectionKind.codePremiseChecks ∉ r.sections.map Section.kind ∨
              SectionKind.minimality ∉ r.sections.map Section.kind ∨
              SectionKind.novelReach ∉ r.sections.map Section.kind) →
            f r ≠ .ok ()⟩
        holds := validateReport_requires_empirical_sections
        gloss :=
          { requires := "Any subject meeting validateReportRecord refuses any EMPIRICAL report missing Code Premise Checks, Minimality, or Novel Reach."
            rulesOut := "Accepting EMPIRICAL reports (including PARTIAL or FAILED) that omit Code Premise Checks, Minimality, or Novel Reach."
            allows := "Refusing with missingRequiredSection or another holding ValidationRefusal."
            freedom := "Fixes refusal on EMPIRICAL reports missing any of those three sections." }
        settled := .derived } ]

end HardToVarySpecification.Explanations
