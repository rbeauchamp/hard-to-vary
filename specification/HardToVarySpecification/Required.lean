module

public import LeanIntent.Required
public import HardToVarySpecification.Deliverables
public import HardToVarySpecification.Adequacy
public import HardToVarySpecification.Comparison
public import HardToVarySpecification.Explanations
public import HardToVarySpecification.Refinement

@[expose] public section

namespace HardToVarySpecification.Required

open LeanIntent
open HardToVarySpecification.Adequacy
open HardToVarySpecification.BlindSecondModel
open HardToVarySpecification.Comparison
open HardToVarySpecification.Explanations
open HardToVarySpecification.Deliverables
open HardToVarySpecification.Refinement

noncomputable def parseHeaderRequired : Required parseHeaderDeliverable where
  o2 := parseHeader_o2
  o2Run := .proved parseHeader_o2Run
  o3 := parseHeader_o3
  o4 := parseHeader_o4
  freedom := ParseHeaderFreedom
  o5 := parseHeader_o5
  comparison := .records blindParseHeaderRecord
    (.separates parseHeaderModel parseHeader_separates_blind)
    (.separates blindParseHeaderModel parseHeader_blind_separates)
  additional :=
    [ ⟨parseHeader_not_o5_eq⟩
    , ⟨parseHeader_oPair_whole⟩
    , ⟨parseHeader_perInput_ok_pairOf⟩
    , ⟨parseHeader_perInput_ok_oPair⟩
    , ⟨parseHeader_perInput_ok_table_attack⟩
    , ⟨parseHeader_perInput_refusal_pairOf⟩
    , ⟨parseHeader_perInput_refusal_oPair⟩
    , ⟨parseHeader_perInput_refusal_table_attack⟩
    , ⟨parseHeader_interim_const_fails⟩
    , ⟨parseHeader_extraTest_attack_fails⟩
    , ⟨parseHeader_refuseGood_attack_fails⟩
    , ⟨parseHeader_healthy_owed⟩
    , ⟨parseHeader_positive_model⟩
    , ⟨parseHeader_negative_model⟩
    , ⟨parseHeader_outside_healthy⟩
    , ⟨parseHeader_reason_classified⟩
    , ⟨parseHeader_refuses_fiveKeyHeader⟩
    , ⟨parseHeader_refuses_invalid_earlyStop⟩
    , ⟨parseHeader_accepts_healthy_sample⟩
    , ⟨parseHeader_meets⟩
    , ⟨parseHeader_fulfilled⟩
    , ⟨parseHeader_refines⟩ ]

noncomputable def parseSectionsRequired : Required parseSectionsDeliverable where
  o2 := parseSections_o2
  o2Run := .proved parseSections_o2Run
  o3 := parseSections_o3
  o4 := parseSections_o4
  freedom := ParseSectionsFreedom
  o5 := parseSections_o5
  comparison := .records blindParseSectionsRecord
    (.separates parseSectionsModel parseSections_separates_blind)
    (.separates blindParseSectionsModel parseSections_blind_separates)
  additional :=
    [ ⟨parseSections_not_o5_eq⟩
    , ⟨parseSections_oPair_whole⟩
    , ⟨parseSections_perInput_ok_pairOf⟩
    , ⟨parseSections_perInput_ok_oPair⟩
    , ⟨parseSections_perInput_ok_table_attack⟩
    , ⟨parseSections_perInput_refusal_pairOf⟩
    , ⟨parseSections_perInput_refusal_oPair⟩
    , ⟨parseSections_perInput_refusal_table_attack⟩
    , ⟨parseSections_interim_const_fails⟩
    , ⟨parseSections_extraTest_attack_fails⟩
    , ⟨parseSections_refuseGood_attack_fails⟩
    , ⟨parseSections_healthy_owed⟩
    , ⟨parseSections_positive_model⟩
    , ⟨parseSections_negative_model⟩
    , ⟨parseSections_outside_healthy⟩
    , ⟨parseSections_reason_classified⟩
    , ⟨parseSections_accepts_healthy_sample⟩
    , ⟨parseSections_refuses_unclosed_fence⟩
    , ⟨parseSections_meets⟩
    , ⟨parseSections_fulfilled⟩
    , ⟨parseSections_refines⟩ ]

noncomputable def validateReportRequired : Required validateReportDeliverable where
  o2 := validateReport_o2
  o2Run := .proved validateReport_o2Run
  o3 := validateReport_o3
  o4 := validateReport_o4
  freedom := ValidateReportFreedom
  o5 := validateReport_o5
  comparison := .records blindValidateReportRecord
    (.separates validateReportModel validateReport_separates_blind)
    (.separates blindValidateReportModel validateReport_blind_separates)
  additional :=
    [ ⟨validateReport_not_o5_eq⟩
    , ⟨validateReport_oPair_whole⟩
    , ⟨validateReport_perInput_ok_pairOf⟩
    , ⟨validateReport_perInput_ok_oPair⟩
    , ⟨validateReport_perInput_ok_table_attack⟩
    , ⟨validateReport_perInput_refusal_pairOf⟩
    , ⟨validateReport_perInput_refusal_oPair⟩
    , ⟨validateReport_perInput_refusal_table_attack⟩
    , ⟨validateReport_interim_const_fails⟩
    , ⟨validateReport_extraTest_attack_fails⟩
    , ⟨validateReport_refuseGood_attack_fails⟩
    , ⟨validateReport_healthy_owed⟩
    , ⟨validateReport_positive_model⟩
    , ⟨validateReport_negative_model⟩
    , ⟨validateReport_outside_healthy⟩
    , ⟨validateReport_reason_classified⟩
    , ⟨validateReport_refuses_verified_mixedCase_none⟩
    , ⟨validateReport_empirical_partial_requires_sections⟩
    , ⟨validateReport_accepts_formalProof_partial_without_oblig_sections⟩
    , ⟨validateReport_refuses_earlyStop_on_verified⟩
    , ⟨validateReport_refuses_premature_formalProof_exit⟩
    , ⟨validateReport_requires_iterationLog⟩
    , ⟨validateReport_refuses_verified_anyCase_none⟩
    , ⟨validateReport_requires_empirical_sections⟩
    , ⟨validateReport_meets⟩
    , ⟨validateReport_fulfilled⟩
    , ⟨validateReport_refines⟩ ]

end HardToVarySpecification.Required
