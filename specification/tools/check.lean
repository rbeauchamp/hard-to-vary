module

import Lake.Load.Package
import LeanIntent.Cone
import LeanIntent.CodeAudit
import LeanIntent.Confirmation.Read
import LeanIntent.Implementation.Read
import LeanIntent.Required.Read
import LeanIntent.Execution.Lake
import LeanIntent.Execution.Read
import HardToVarySpecification

open Lean
open LeanIntent

def allowedAxioms : List Name :=
  [``propext, ``Classical.choice, ``Quot.sound]

def recordNames : List Name :=
  [ `HardToVarySpecification.Records.parseHeaderRecord
  , `HardToVarySpecification.Records.parseSectionsRecord
  , `HardToVarySpecification.Records.validateReportRecord ]

def implModules : List Name :=
  [ `HardToVary.Header
  , `HardToVary.Sections
  , `HardToVary.Validate ]

def cliModules : List Name :=
  [ `HardToVary.History
  , `HardToVary.CLI
  , `HardToVary.Main ]

def hasMatchComponent : Name → Bool
  | .anonymous => false
  | .str parent s => s.startsWith "match_" || hasMatchComponent parent
  | .num parent _ => hasMatchComponent parent

def isExcludedImplName (userName : Name) : Bool :=
  hasMatchComponent userName ||
  match userName with
  | .str _ last =>
      last == "mk" || last == "inj" || last == "injEq" ||
      last == "rec" || last == "recOn" || last == "casesOn" ||
      last == "noConfusion" || last == "noConfusionType" ||
      last == "sizeOf_spec" || last == "elim" ||
      last == "below" || last == "ibelow" ||
      last == "brecOn" || last == "binductionOn"
  | _ => false

def implDecls (env : Environment) : CoreM (List Name) := do
  let mut acc : List Name := []
  for modName in implModules do
    let some modIdx := env.getModuleIdx? modName
      | throwError "implementation module {modName} is not imported in environment"
    let some modData := env.header.moduleData[modIdx.toNat]?
      | throwError "missing moduleData for {modName}"
    let mut modCount := 0
    for ci in modData.constants do
      match ci with
      | .defnInfo _ | .thmInfo _ | .opaqueInfo _ | .axiomInfo _ =>
        let userName := privateToUserName ci.name
        if env.isProjectionFn ci.name || userName.isInternalDetail ||
            isExcludedImplName userName then
          pure ()
        else
          unless (env.find? ci.name).isSome do
            throwError "implementation constant {ci.name} from {modName} is missing from environment"
          acc := ci.name :: acc
          modCount := modCount + 1
      | _ => pure ()
    if modCount == 0 then
      throwError "no implementation declarations found in {modName}"
  return acc.reverse

def checkOwnerAuthority (confirmed : Confirmation.Report) : MetaM Unit := do
  let ownerId : LeanIntent.Ident := HardToVarySpecification.Explanations.ownerId
  let expectedCount := 9
  unless confirmed.counted.length == expectedCount do
    throwError "expected {expectedCount} counted owner answers, got {confirmed.counted.length}"
  for (stmt, ans) in confirmed.counted do
    unless stmt.source.recorded do
      throwError "counted answer {stmt.id.toString} is missing source provenance"
    unless ans.author == ⟨ownerId, none⟩ && ans.verdict == .confirmed do
      throwError "answer {stmt.id.toString} on {ans.record} requires direct confirmed owner authority"

section ExpectedRequired

open HardToVarySpecification.Adequacy
open HardToVarySpecification.Comparison
open HardToVarySpecification.Explanations
open HardToVarySpecification.Refinement

def expectedRequired : List (Name × Name × List Name) :=
  [ (``HardToVarySpecification.Required.parseHeaderRequired,
      ``HardToVarySpecification.Deliverables.parseHeaderDeliverable,
      [ ``parseHeader_o2, ``parseHeader_o2Run, ``parseHeader_o3
      , ``parseHeader_o4, ``parseHeader_o5
      , ``parseHeader_separates_blind, ``parseHeader_blind_separates
      , ``parseHeader_not_o5_eq
      , ``parseHeader_oPair_whole
      , ``parseHeader_perInput_ok_pairOf, ``parseHeader_perInput_ok_oPair
      , ``parseHeader_perInput_ok_table_attack
      , ``parseHeader_perInput_refusal_pairOf, ``parseHeader_perInput_refusal_oPair
      , ``parseHeader_perInput_refusal_table_attack
      , ``parseHeader_interim_const_fails
      , ``parseHeader_extraTest_attack_fails, ``parseHeader_refuseGood_attack_fails
      , ``parseHeader_healthy_owed, ``parseHeader_positive_model
      , ``parseHeader_negative_model, ``parseHeader_outside_healthy
      , ``parseHeader_reason_classified
      , ``parseHeader_refuses_fiveKeyHeader, ``parseHeader_refuses_invalid_earlyStop
      , ``parseHeader_accepts_healthy_sample
      , ``parseHeader_meets, ``parseHeader_fulfilled, ``parseHeader_refines ])
  , (``HardToVarySpecification.Required.parseSectionsRequired,
      ``HardToVarySpecification.Deliverables.parseSectionsDeliverable,
      [ ``parseSections_o2, ``parseSections_o2Run, ``parseSections_o3
      , ``parseSections_o4, ``parseSections_o5
      , ``parseSections_separates_blind, ``parseSections_blind_separates
      , ``parseSections_not_o5_eq
      , ``parseSections_oPair_whole
      , ``parseSections_perInput_ok_pairOf, ``parseSections_perInput_ok_oPair
      , ``parseSections_perInput_ok_table_attack
      , ``parseSections_perInput_refusal_pairOf, ``parseSections_perInput_refusal_oPair
      , ``parseSections_perInput_refusal_table_attack
      , ``parseSections_interim_const_fails
      , ``parseSections_extraTest_attack_fails, ``parseSections_refuseGood_attack_fails
      , ``parseSections_healthy_owed, ``parseSections_positive_model
      , ``parseSections_negative_model, ``parseSections_outside_healthy
      , ``parseSections_reason_classified
      , ``parseSections_accepts_healthy_sample, ``parseSections_refuses_unclosed_fence
      , ``parseSections_meets, ``parseSections_fulfilled, ``parseSections_refines ])
  , (``HardToVarySpecification.Required.validateReportRequired,
      ``HardToVarySpecification.Deliverables.validateReportDeliverable,
      [ ``validateReport_o2, ``validateReport_o2Run, ``validateReport_o3
      , ``validateReport_o4, ``validateReport_o5
      , ``validateReport_separates_blind, ``validateReport_blind_separates
      , ``validateReport_not_o5_eq
      , ``validateReport_oPair_whole
      , ``validateReport_perInput_ok_pairOf, ``validateReport_perInput_ok_oPair
      , ``validateReport_perInput_ok_table_attack
      , ``validateReport_perInput_refusal_pairOf, ``validateReport_perInput_refusal_oPair
      , ``validateReport_perInput_refusal_table_attack
      , ``validateReport_interim_const_fails
      , ``validateReport_extraTest_attack_fails, ``validateReport_refuseGood_attack_fails
      , ``validateReport_healthy_owed, ``validateReport_positive_model
      , ``validateReport_negative_model, ``validateReport_outside_healthy
      , ``validateReport_reason_classified
      , ``validateReport_refuses_verified_mixedCase_none
      , ``validateReport_empirical_partial_requires_sections
      , ``validateReport_accepts_formalProof_partial_without_oblig_sections
      , ``validateReport_refuses_earlyStop_on_verified
      , ``validateReport_refuses_premature_formalProof_exit
      , ``validateReport_requires_iterationLog
      , ``validateReport_refuses_verified_anyCase_none
      , ``validateReport_requires_empirical_sections
      , ``validateReport_meets, ``validateReport_fulfilled, ``validateReport_refines ]) ]

end ExpectedRequired

def checkRequiredMembership (built : Array Name)
    (actual : List (Name × Implementation.Constant)) : MetaM Unit := do
  let expectedEntries := expectedRequired.map Prod.fst
  let expectedDelivs := expectedRequired.map (·.2.1)
  unless expectedDelivs.Nodup do
    throwError "duplicate deliverable in expectedRequired"
  let builtDelivs ← Confirmation.Read.declaredIn built ``LeanIntent.Deliverable
  unless (builtDelivs.qsort Name.lt).toList == (expectedDelivs.toArray.qsort Name.lt).toList do
    throwError "built deliverables mismatch expectedRequired deliverables"
  for (r, _) in actual do
    unless expectedEntries.contains r do
      throwError "unexpected Required entry in report: {r}"
  for (reqName, delivName, expectedThms) in expectedRequired do
    let ci ← getConstInfo reqName
    let reqType ← LeanIntent.Render.readWhnf ci.type
    unless reqType.isAppOfArity ``LeanIntent.Required 2 do
      throwError "{reqName} does not have type LeanIntent.Required <deliverable>"
    unless reqType.appArg!.consumeMData.isConstOf delivName do
      throwError "{reqName} is bound to wrong deliverable (expected {delivName})"
    unless expectedThms.Nodup do
      throwError "duplicate theorem in expectedRequired for {reqName}"
    let foundThms := actual.filterMap fun (r, c) => if r == reqName then some c.name else none
    for thm in expectedThms do
      unless foundThms.contains thm do
        throwError "missing required theorem {thm} under {reqName}"
    for thm in foundThms do
      unless expectedThms.contains thm do
        throwError "unexpected required theorem {thm} under {reqName}"
    unless foundThms.length == expectedThms.length do
      throwError "required theorem count mismatch under {reqName}: expected {expectedThms.length}, got {foundThms.length}"

def specCheckTargets (env : Environment) : List Name :=
  env.constants.fold (init := []) fun acc n ci =>
    let s := n.toString
    if s.startsWith "HardToVarySpecification." && !n.isInternal then
      match ci with
      | .defnInfo _ | .thmInfo _ => n :: acc
      | _ => acc
    else acc

def checkConstantAxioms (n : Name) : CoreM Unit := do
  let env ← getEnv
  unless (env.find? n).isSome do
    throwError "axiom audit target {n} is missing from environment"
  let axioms ← collectAxioms n
  for ax in axioms do
    unless allowedAxioms.contains ax do
      throwError "disallowed axiom {ax} used by {n}"

def checkAxioms (built : Array Name) : CoreM Nat := do
  let env ← getEnv
  let targets := specCheckTargets env
  if targets.isEmpty then
    throwError "discovered zero HardToVarySpecification axiom targets"
  for n in targets do
    checkConstantAxioms n
  for modName in built do
    let some modIdx := env.getModuleIdx? modName
      | throwError "built specification module {modName} is not imported in environment"
    let some modData := env.header.moduleData[modIdx.toNat]?
      | throwError "missing moduleData for {modName}"
    for ci in modData.constants do
      match ci with
      | .defnInfo _ | .thmInfo _ =>
        checkConstantAxioms ci.name
      | .axiomInfo _ =>
        throwError "disallowed axiom declaration {ci.name} in {modName}"
      | .opaqueInfo _ =>
        throwError "disallowed opaque declaration {ci.name} in {modName}"
      | _ => pure ()
  pure targets.length

def checkCliAxioms : CoreM Nat := do
  let env ← getEnv
  let mut audited := 0
  for modName in cliModules do
    let some modIdx := env.getModuleIdx? modName
      | throwError "CLI module {modName} is not imported in environment"
    let some modData := env.header.moduleData[modIdx.toNat]?
      | throwError "missing moduleData for {modName}"
    let mut modCount := 0
    for ci in modData.constants do
      match ci with
      | .defnInfo _ | .thmInfo _ =>
        checkConstantAxioms ci.name
        modCount := modCount + 1
      | .axiomInfo _ =>
        throwError "disallowed axiom declaration {ci.name} in {modName}"
      | .opaqueInfo _ =>
        throwError "disallowed opaque declaration {ci.name} in {modName}"
      | _ => pure ()
    if modCount == 0 then
      throwError "discovered zero axiom targets in {modName}"
    audited := audited + modCount
  pure audited

def hasCodeAuditTarget (ci : ConstantInfo) : Bool :=
  let consts := ci.type.getUsedConstants
  consts.contains ``LeanIntent.Verdicts ||
    consts.contains ``LeanIntent.WitnessVerdicts ||
    consts.contains ``LeanIntent.HasCode ||
    consts.contains ``LeanIntent.ExactCode

def loadLibModules (pkgDir : System.FilePath) (libName : Name) : IO (Array Name) := do
  let out ← IO.Process.output {
    cmd := "lake"
    args := #["query", "--json", s!"@/{libName}:modules"]
    cwd := some pkgDir
  }
  unless out.exitCode == 0 do
    throw <| IO.userError s!"lake query failed for {libName} in {pkgDir}:\n{out.stderr}"
  match Required.Read.queryModules out.stdout with
  | .ok ms =>
    if ms.isEmpty then
      throw <| IO.userError s!"lake query returned zero modules for {libName} in {pkgDir}"
    return ms
  | .error err => throw <| IO.userError s!"invalid lake module list for {libName}: {err}"

def loadPackages (cwd parentDir : System.FilePath) : IO (Lake.Package × Lake.Package) := do
  let (elan?, lean?, lake?) ← Lake.findInstall?
  let some lean := lean? | throw <| IO.userError "Lake found no Lean installation"
  let some lake := lake? | throw <| IO.userError "Lake found no Lake installation"
  let lakeEnv ← match ← (Lake.Env.compute lake lean elan?).toBaseIO with
    | .ok e => pure e
    | .error err => throw <| IO.userError err
  let some parentPkg ← (Lake.loadPackage {
    lakeEnv, wsDir := parentDir, relConfigFile := "lakefile.toml", configLang? := some .toml
  }).toBaseIO
    | throw <| IO.userError s!"Lake could not load {parentDir / "lakefile.toml"}"
  let some specPkg ← (Lake.loadPackage {
    lakeEnv, wsDir := cwd, relConfigFile := "lakefile.toml", configLang? := some .toml
  }).toBaseIO
    | throw <| IO.userError s!"Lake could not load {cwd / "lakefile.toml"}"
  return (parentPkg, specPkg)

public unsafe def main (args : List String) : IO Unit := do
  unless args.isEmpty do
    throw <| IO.userError s!"unexpected spec-check arguments: {args}"
  let cwd ← IO.currentDir
  let parentDir := cwd / ".."
  let (parentPkg, specPkg) ← loadPackages cwd parentDir
  initSearchPath (← findSysroot) [specPkg.leanLibDir, parentPkg.leanLibDir]
  enableInitializersExecution
  let built ← loadLibModules cwd `HardToVarySpecification
  let exes := Execution.lakeExecutables parentPkg
  let mods : Array Import :=
    #[ { module := `HardToVary.Header, importAll := true }
     , { module := `HardToVary.Sections, importAll := true }
     , { module := `HardToVary.Validate, importAll := true }
     , { module := `HardToVary.History, importAll := true }
     , { module := `HardToVary.CLI, importAll := true }
     , { module := `HardToVary.Main, importAll := true }
     , { module := `HardToVarySpecification, importAll := true } ]
  let env ← importModules mods {} (loadExts := true)
  let ctx : Core.Context := { fileName := "<check>", fileMap := default }
  let ((implCountDecls, auditCount, axCount, cliAxCount, confCount, implCount, reqCount, execCount), _) ←
      (Meta.MetaM.run' (do
    let impl ← implDecls (← getEnv)
    for recName in recordNames do
      Cone.requireIndependent recName impl
    let auditTargets := env.constants.fold (init := []) fun acc n ci =>
      let userName := privateToUserName n
      if userName.toString.startsWith "HardToVarySpecification." && !userName.isInternal &&
          hasCodeAuditTarget ci then
        n :: acc
      else acc
    for tgt in auditTargets do
      CodeAudit.requireCodes tgt
    let confirmed ← Confirmation.Read.check built
    unless confirmed.findings.isEmpty do
      throwError "confirmation findings: {confirmed.findings.length}"
    checkOwnerAuthority confirmed
    let implemented ← Implementation.Read.check built
    unless implemented.findings.isEmpty do
      throwError "implementation findings: {repr implemented.findings}"
    unless implemented.awaiting.isEmpty do
      throwError "deliverables still awaiting implementation: {repr implemented.awaiting}"
    unless implemented.implementations.length == recordNames.length do
      throwError "implementation count mismatch: expected {recordNames.length}, got {implemented.implementations.length}"
    let required ← Required.Read.check built
    unless required.findings.isEmpty do
      throwError "required-theorems findings:\n{"\n".intercalate (required.findings.map (·.message))}"
    unless required.deferredO2Run.isEmpty do
      throwError "deliverables still defer O2Run: {repr required.deferredO2Run}"
    unless required.casesComparisons.isEmpty do
      throwError "deliverables still use cases comparisons: {repr required.casesComparisons}"
    unless required.unprovedComparisons.isEmpty do
      throwError "deliverables have unproved comparison directions: {repr required.unprovedComparisons}"
    checkRequiredMembership built required.theorems
    let executed ← Execution.Read.checkStrict built exes
    unless executed.findings.isEmpty do
      throwError "execution findings: {repr executed.findings}"
    unless executed.notRun.isEmpty do
      throwError "deliverables not claimed by any executable: {repr executed.notRun}"
    unless executed.reached.length == recordNames.length do
      throwError "execution count mismatch: expected {recordNames.length}, got {executed.reached.length}"
    unless executed.reached.all (fun (_, exe, _) => exe == `«hard-to-vary») do
      throwError "unexpected executable in execution report: {repr executed.reached}"
    let axCount ← checkAxioms built
    let cliAxCount ← checkCliAxioms
    pure (impl.length, auditTargets.length, axCount, cliAxCount, confirmed.counted.length,
      implemented.implementations.length, required.theorems.length, executed.reached.length)
    : Meta.MetaM (Nat × Nat × Nat × Nat × Nat × Nat × Nat × Nat))).toIO ctx { env := env }
  IO.println s!"check ok: records={recordNames.length} impl_excluded={implCountDecls} code_audited={auditCount} confirmed_answers={confCount} implemented={implCount} required_theorems={reqCount} executed={execCount} axiom_checked={axCount} cli_decls_checked={cliAxCount}"
