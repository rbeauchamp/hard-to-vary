module

public import LeanIntent.Required
public import HardToVarySpecification.Adequacy
public import HardToVarySpecification.BlindSecondModel

@[expose] public section

namespace HardToVarySpecification.Comparison

open LeanIntent
open HardToVary
open HardToVarySpecification.Records
open HardToVarySpecification.Adequacy
open HardToVarySpecification.BlindSecondModel

def fiveKeyHeaderInput : String :=
  "```yaml" ++ "\n" ++
  ("STATUS: VERIFIED" ++ "\n" ++
  ("EXECUTED: true" ++ "\n" ++
  ("TOOLING: Lean" ++ "\n" ++
  ("OBLIGATIONS_DISCHARGED: 5/5" ++ "\n" ++
  ("REPAIR_ROUNDS_USED: 0/3" ++ "\n" ++
  "```")))))

def fiveKeyHeader : Header where
  status := .verified
  mode := .formalProof
  executed := true
  tooling := "Lean"
  obligationsDischarged := 5
  repairRoundsUsed := 0

theorem fiveKeyHeaderInput_records_lines :
    Records.splitLines fiveKeyHeaderInput =
      [ "```yaml"
      , "STATUS: VERIFIED"
      , "EXECUTED: true"
      , "TOOLING: Lean"
      , "OBLIGATIONS_DISCHARGED: 5/5"
      , "REPAIR_ROUNDS_USED: 0/3"
      , "```" ] := by
  unfold fiveKeyHeaderInput
  rw [splitLines_cons_nl "```yaml" _ (by decide)]
  rw [splitLines_cons_nl "STATUS: VERIFIED" _ (by decide)]
  rw [splitLines_cons_nl "EXECUTED: true" _ (by decide)]
  rw [splitLines_cons_nl "TOOLING: Lean" _ (by decide)]
  rw [splitLines_cons_nl "OBLIGATIONS_DISCHARGED: 5/5" _ (by decide)]
  rw [splitLines_cons_nl "REPAIR_ROUNDS_USED: 0/3" _ (by decide)]
  decide

theorem fiveKeyHeaderInput_missingMode :
    HeaderRefusal fiveKeyHeaderInput (.missingKey "MODE") := by
  refine .missingKey (body :=
      [ "STATUS: VERIFIED"
      , "EXECUTED: true"
      , "TOOLING: Lean"
      , "OBLIGATIONS_DISCHARGED: 5/5"
      , "REPAIR_ROUNDS_USED: 0/3" ]) (tail := [])
    fiveKeyHeaderInput_records_lines (by decide) (by decide) ?_
  decide

theorem blind_splitLinesAux_cons_ne (acc : List Char) {c : Char} (hc : c ≠ '\n') (rest : List Char) :
    ParseHeaderIntent.splitLinesAux acc (c :: rest) =
      ParseHeaderIntent.splitLinesAux (c :: acc) rest := by
  conv => lhs; unfold ParseHeaderIntent.splitLinesAux
  split <;> rename_i heq
  · cases heq
  · exfalso; exact hc (List.cons.inj heq).1
  · cases heq; rfl

theorem blind_splitLinesAux_append_nl (acc pre rest : List Char) (hpre : '\n' ∉ pre) :
    ParseHeaderIntent.splitLinesAux acc (pre ++ '\n' :: rest) =
      (acc.reverse ++ pre) :: ParseHeaderIntent.splitLinesAux [] rest := by
  induction pre generalizing acc with
  | nil => simp [ParseHeaderIntent.splitLinesAux]
  | cons c cs ih =>
    have hc : c ≠ '\n' := fun heq => hpre (heq ▸ List.mem_cons_self)
    have hcs : '\n' ∉ cs := fun hm => hpre (List.mem_cons_of_mem _ hm)
    simp only [List.cons_append]
    rw [blind_splitLinesAux_cons_ne acc hc, ih (c :: acc) hcs]
    simp [List.reverse_cons, List.append_assoc]

theorem blind_splitLines_cons_nl (a b : String) (ha : '\n' ∉ a.toList) :
    ParseHeaderIntent.splitLines (a ++ "\n" ++ b) =
      ParseHeaderIntent.charsToString (ParseHeaderIntent.stripCRChars a.toList) ::
        ParseHeaderIntent.splitLines b := by
  unfold ParseHeaderIntent.splitLines
  have hlist : (a ++ "\n" ++ b).toList = a.toList ++ '\n' :: b.toList := by
    simp [String.toList_append, List.append_assoc]
  rw [hlist, blind_splitLinesAux_append_nl [] a.toList b.toList ha]
  simp

theorem fiveKeyHeaderInput_blind_body :
    ParseHeaderIntent.extractClosedHeaderBody fiveKeyHeaderInput =
      some [ "STATUS: VERIFIED"
           , "EXECUTED: true"
           , "TOOLING: Lean"
           , "OBLIGATIONS_DISCHARGED: 5/5"
           , "REPAIR_ROUNDS_USED: 0/3" ] := by
  have hl : ParseHeaderIntent.splitLines fiveKeyHeaderInput =
      [ "```yaml"
      , "STATUS: VERIFIED"
      , "EXECUTED: true"
      , "TOOLING: Lean"
      , "OBLIGATIONS_DISCHARGED: 5/5"
      , "REPAIR_ROUNDS_USED: 0/3"
      , "```" ] := by
    unfold fiveKeyHeaderInput
    rw [blind_splitLines_cons_nl "```yaml" _ (by decide)]
    rw [blind_splitLines_cons_nl "STATUS: VERIFIED" _ (by decide)]
    rw [blind_splitLines_cons_nl "EXECUTED: true" _ (by decide)]
    rw [blind_splitLines_cons_nl "TOOLING: Lean" _ (by decide)]
    rw [blind_splitLines_cons_nl "OBLIGATIONS_DISCHARGED: 5/5" _ (by decide)]
    rw [blind_splitLines_cons_nl "REPAIR_ROUNDS_USED: 0/3" _ (by decide)]
    decide
  unfold ParseHeaderIntent.extractClosedHeaderBody ParseHeaderIntent.linesAfterOpeningFence
  rw [hl]
  decide

theorem fiveKeyHeaderInput_blind_valid :
    ParseHeaderIntent.validHeaderWithoutMode fiveKeyHeaderInput fiveKeyHeader := by
  let b : List String :=
    [ "STATUS: VERIFIED"
    , "EXECUTED: true"
    , "TOOLING: Lean"
    , "OBLIGATIONS_DISCHARGED: 5/5"
    , "REPAIR_ROUNDS_USED: 0/3" ]
  have hnb : ParseHeaderIntent.nonBlankLines b = b := by decide
  have hpe : ParseHeaderIntent.parsedEntries b =
      [ ("STATUS", "VERIFIED")
      , ("EXECUTED", "true")
      , ("TOOLING", "Lean")
      , ("OBLIGATIONS_DISCHARGED", "5/5")
      , ("REPAIR_ROUNDS_USED", "0/3") ] := by decide
  refine ⟨b, fiveKeyHeaderInput_blind_body, ?_, ?_, rfl⟩
  · refine ⟨?_, ?_, ?_, ?_,
      ⟨"VERIFIED", by unfold ParseHeaderIntent.hasEntry; rw [hpe]; decide, rfl⟩,
      ⟨"true", by unfold ParseHeaderIntent.hasEntry; rw [hpe]; decide, rfl⟩,
      ⟨by unfold ParseHeaderIntent.hasEntry; rw [hpe]; decide,
       by unfold ParseHeaderIntent.validToolingValue; decide,
       by decide⟩,
      ⟨"5/5", by unfold ParseHeaderIntent.hasEntry; rw [hpe]; decide, rfl⟩,
      ⟨"0/3", by unfold ParseHeaderIntent.hasEntry; rw [hpe]; decide, rfl⟩,
      rfl⟩
    · intro line hmem
      rw [hnb] at hmem
      simp only [b, List.mem_cons, List.not_mem_nil, or_false] at hmem
      rcases hmem with rfl | rfl | rfl | rfl | rfl
      · exact ⟨("STATUS", "VERIFIED"), by decide⟩
      · exact ⟨("EXECUTED", "true"), by decide⟩
      · exact ⟨("TOOLING", "Lean"), by decide⟩
      · exact ⟨("OBLIGATIONS_DISCHARGED", "5/5"), by decide⟩
      · exact ⟨("REPAIR_ROUNDS_USED", "0/3"), by decide⟩
    · intro kv hkv
      rw [hpe] at hkv
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hkv
      rcases hkv with rfl | rfl | rfl | rfl | rfl <;> decide
    · intro k hk
      simp only [ParseHeaderIntent.knownKeys, List.mem_cons, List.not_mem_nil, or_false] at hk
      rcases hk with rfl | rfl | rfl | rfl | rfl | rfl <;> decide
    · intro k hk
      simp only [ParseHeaderIntent.requiredKeys, List.mem_cons, List.not_mem_nil, or_false] at hk
      rcases hk with rfl | rfl | rfl | rfl | rfl <;> decide
  · rintro ⟨v, hv⟩
    rw [hpe] at hv
    simp at hv

theorem parseHeader_separates_blind :
    parseHeaderRecord.Meets parseHeaderModel ∧ ¬ blindParseHeaderRecord.Meets parseHeaderModel := by
  refine ⟨parseHeaderModel_meets, fun hblind => ?_⟩
  have hprop := hblind.2
    { name := "accepts_valid_default_deductive_header"
      holds := fun parseHeader =>
        ∀ s h, ParseHeaderIntent.validHeaderWithoutMode s h → parseHeader s = .ok h }
    (by simp [blindParseHeaderRecord, ParseHeaderIntent.parseHeaderIntent])
  have hok : parseHeaderModel fiveKeyHeaderInput = .ok fiveKeyHeader :=
    hprop fiveKeyHeaderInput fiveKeyHeader fiveKeyHeaderInput_blind_valid
  have hv : ValidHeader fiveKeyHeaderInput fiveKeyHeader :=
    parseHeaderModel_meets.2 _ List.mem_cons_self fiveKeyHeaderInput fiveKeyHeader hok
  exact validHeader_and_refusal_disjoint hv fiveKeyHeaderInput_missingMode

def blindParseHeaderBody (body : List String) : Except HeaderError Header :=
  let nb := ParseHeaderIntent.nonBlankLines body
  match nb.find? (fun line => (ParseHeaderIntent.splitKeyValue line).isNone) with
  | some bad => .error (.malformedLine bad)
  | none =>
    let entries := ParseHeaderIntent.parsedEntries body
    match entries.find? (fun kv => !(kv.1 ∈ ParseHeaderIntent.knownKeys)) with
    | some kv => .error (.unknownKey kv.1)
    | none =>
      match ParseHeaderIntent.knownKeys.find? (fun k => decide (ParseHeaderIntent.keyCount entries k ≥ 2)) with
      | some k => .error (.duplicateKey k)
      | none =>
        match ParseHeaderIntent.requiredKeys.find? (fun k => entries.all (fun kv => kv.1 != k)) with
        | some k => .error (.missingKey k)
        | none =>
          let getVal (k : String) : Option String :=
            (entries.find? (fun kv => kv.1 == k)).map Prod.snd
          match getVal "STATUS" with
          | none => .error (.missingKey "STATUS")
          | some sv =>
            match ParseHeaderIntent.parseStatusValue sv with
            | none => .error (.invalidStatus sv)
            | some st =>
              match getVal "EXECUTED" with
              | none => .error (.missingKey "EXECUTED")
              | some ev =>
                match ParseHeaderIntent.parseExecutedValue ev with
                | none => .error (.invalidExecuted ev)
                | some ex =>
                  match getVal "TOOLING" with
                  | none => .error (.missingKey "TOOLING")
                  | some tv =>
                    if tv == "" then
                      .error (.invalidTooling tv)
                    else if ex == false && tv != "none" then
                      .error (.unexecutedNonNoneTooling tv)
                    else
                      match getVal "OBLIGATIONS_DISCHARGED" with
                      | none => .error (.missingKey "OBLIGATIONS_DISCHARGED")
                      | some ov =>
                        match ParseHeaderIntent.parseObligationsValue ov with
                        | none => .error (.invalidObligationsDischarged ov)
                        | some ob =>
                          match getVal "REPAIR_ROUNDS_USED" with
                          | none => .error (.missingKey "REPAIR_ROUNDS_USED")
                          | some rv =>
                            match ParseHeaderIntent.parseRepairRoundsValue rv with
                            | none => .error (.invalidRepairRoundsUsed rv)
                            | some rep =>
                              match getVal "MODE" with
                              | none =>
                                .ok ({ status := st
                                       mode := .formalProof
                                       executed := ex
                                       tooling := tv
                                       obligationsDischarged := ob
                                       repairRoundsUsed := rep } : Header)
                              | some mv =>
                                match ParseHeaderIntent.parseModeWithTokens "FORMAL_PROOF" "EMPIRICAL" mv with
                                | none => .error (.invalidMode mv)
                                | some md =>
                                  .ok ({ status := st
                                         mode := md
                                         executed := ex
                                         tooling := tv
                                         obligationsDischarged := ob
                                         repairRoundsUsed := rep } : Header)

def blindParseHeaderModel : ParseHeaderFn :=
  fun s =>
    match ParseHeaderIntent.linesAfterOpeningFence s with
    | none => .error .missingOpeningFence
    | some rest =>
      match ParseHeaderIntent.splitAtClosingFence rest with
      | none => .error .missingClosingFence
      | some (body, _) => blindParseHeaderBody body

theorem splitAtClosingFence_takeUntil {rest body tail : List String}
    (h : ParseHeaderIntent.splitAtClosingFence rest = some (body, tail)) :
    ParseHeaderIntent.takeUntilClosingFence rest = body := by
  induction rest generalizing body tail with
  | nil => simp [ParseHeaderIntent.splitAtClosingFence] at h
  | cons line ls ih =>
    unfold ParseHeaderIntent.splitAtClosingFence at h
    unfold ParseHeaderIntent.takeUntilClosingFence
    split at h
    · rename_i ht
      cases h
      simp [ht]
    · rename_i hnt
      have hntF : (ParseHeaderIntent.trimHoriz line == "```") = false := Bool.eq_false_iff.mpr hnt
      simp only [hntF, Bool.false_eq_true, ↓reduceIte]
      cases hsp : ParseHeaderIntent.splitAtClosingFence ls with
      | none => simp [hsp] at h
      | some p =>
        cases p with
        | mk b t =>
          simp only [hsp, Option.some.injEq, Prod.mk.injEq] at h
          rcases h with ⟨rfl, rfl⟩
          rw [ih hsp]

theorem extractHeaderBodyPrefix_of_closed {s : String} {body : List String}
    (h : ParseHeaderIntent.extractClosedHeaderBody s = some body) :
    ParseHeaderIntent.extractHeaderBodyPrefix s = some body := by
  unfold ParseHeaderIntent.extractClosedHeaderBody at h
  unfold ParseHeaderIntent.extractHeaderBodyPrefix
  cases ho : ParseHeaderIntent.linesAfterOpeningFence s with
  | none => simp [ho] at h
  | some rest =>
    simp only [ho] at h ⊢
    cases hc : ParseHeaderIntent.splitAtClosingFence rest with
    | none => simp [hc] at h
    | some p =>
      simp only [hc, Option.some.injEq] at h
      subst h
      simp [splitAtClosingFence_takeUntil hc]

theorem keyCount_le_one_unique {entries : List (String × String)} {k v1 v2 : String}
    (hcnt : ParseHeaderIntent.keyCount entries k ≤ 1)
    (h1 : (k, v1) ∈ entries) (h2 : (k, v2) ∈ entries) : v1 = v2 := by
  unfold ParseHeaderIntent.keyCount at hcnt
  induction entries with
  | nil => cases h1
  | cons kv rest ih =>
    by_cases hkf : kv.1 == k
    · have hkEq : kv.1 = k := beq_iff_eq.mp hkf
      have hlen : (rest.filter (fun p => p.1 == k)).length = 0 := by
        rw [List.filter_cons, ite_eq_left_iff.mpr (fun h => absurd hkf h), List.length_cons] at hcnt
        omega
      have hnone : ∀ p ∈ rest, p.1 ≠ k := by
        intro p hp hpk
        have hmem : p ∈ rest.filter (fun q => q.1 == k) :=
          List.mem_filter.mpr ⟨hp, beq_iff_eq.mpr hpk⟩
        have hpos : 0 < (rest.filter (fun q => q.1 == k)).length :=
          List.length_pos_of_mem hmem
        omega
      rcases List.mem_cons.mp h1 with h1e | h1r <;> rcases List.mem_cons.mp h2 with h2e | h2r
      · rw [← h1e] at h2e; exact (Prod.mk.inj h2e).2.symm
      · exact absurd rfl (hnone _ h2r)
      · exact absurd rfl (hnone _ h1r)
      · exact absurd rfl (hnone _ h1r)
    · have hkfb : (kv.1 == k) = false := Bool.eq_false_iff.mpr hkf
      have hne : kv.1 ≠ k := fun heq => hkf (beq_iff_eq.mpr heq)
      have hcnt' : (rest.filter (fun p => p.1 == k)).length ≤ 1 := by
        simpa [List.filter_cons, hkfb] using hcnt
      rcases List.mem_cons.mp h1 with h1e | h1r
      · subst h1e; exact absurd rfl hne
      · rcases List.mem_cons.mp h2 with h2e | h2r
        · subst h2e; exact absurd rfl hne
        · exact ih hcnt' h1r h2r

theorem find_key_eq_some_of_unique {entries : List (String × String)} {k v : String}
    (hcnt : ParseHeaderIntent.keyCount entries k ≤ 1)
    (hmem : (k, v) ∈ entries) :
    (entries.find? (fun kv => kv.1 == k)).map Prod.snd = some v := by
  cases hf : entries.find? (fun kv => kv.1 == k) with
  | none =>
    exfalso
    have hall := List.find?_eq_none.mp hf (k, v) hmem
    simp at hall
  | some kv =>
    have hkvMem := List.mem_of_find?_eq_some hf
    have hkvBeq := List.find?_some hf
    have hkvEq : kv.1 = k := beq_iff_eq.mp (by simpa using hkvBeq)
    have hkvIn : (k, kv.2) ∈ entries := by
      cases kv
      simp only at hkvEq
      subst hkvEq
      exact hkvMem
    have hvEq : kv.2 = v := keyCount_le_one_unique hcnt hkvIn hmem
    simp [hvEq]

theorem find_key_eq_none_of_not_hasKey {entries : List (String × String)} {k : String}
    (hno : ¬ ParseHeaderIntent.hasKey entries k) :
    (entries.find? (fun kv => kv.1 == k)).map Prod.snd = none := by
  cases hf : entries.find? (fun kv => kv.1 == k) with
  | none => rfl
  | some kv =>
    exfalso
    have hkvMem := List.mem_of_find?_eq_some hf
    have hkvBeq := List.find?_some hf
    have hkvEq : kv.1 = k := beq_iff_eq.mp (by simpa using hkvBeq)
    have hkvIn : (k, kv.2) ∈ entries := by
      cases kv
      simp only at hkvEq
      subst hkvEq
      exact hkvMem
    exact hno ⟨kv.2, hkvIn⟩

theorem blindParseHeaderBody_of_validBase {body : List String} {h : Header}
    (hv : ParseHeaderIntent.validBaseEntries body h) :
    blindParseHeaderBody body =
      match ((ParseHeaderIntent.parsedEntries body).find? (fun kv => kv.1 == "MODE")).map Prod.snd with
      | none => .ok { h with mode := .formalProof }
      | some mv =>
        match ParseHeaderIntent.parseModeWithTokens "FORMAL_PROOF" "EMPIRICAL" mv with
        | none => .error (.invalidMode mv)
        | some md => .ok { h with mode := md } := by
  rcases hv with ⟨hwf, hknown, hle1, hreq1, ⟨sv, hsMem, hps⟩, ⟨ev, heMem, hpe⟩,
    ⟨htMem, htNe, hunex⟩, ⟨ov, hoMem, hpo⟩, ⟨rv, hrMem, hpr⟩, hesNone⟩
  let entries := ParseHeaderIntent.parsedEntries body
  have hnbNone : (ParseHeaderIntent.nonBlankLines body).find?
      (fun line => (ParseHeaderIntent.splitKeyValue line).isNone) = none := by
    rw [List.find?_eq_none]
    intro line hline
    obtain ⟨kv, hkv⟩ := hwf line hline
    simp [hkv]
  have hunkNone : entries.find? (fun kv => !(kv.1 ∈ ParseHeaderIntent.knownKeys)) = none := by
    rw [List.find?_eq_none]
    intro kv hkv
    simp [hknown kv hkv]
  have hdupNone : ParseHeaderIntent.knownKeys.find?
      (fun k => decide (ParseHeaderIntent.keyCount entries k ≥ 2)) = none := by
    rw [List.find?_eq_none]
    intro k hk hge
    have hle : ParseHeaderIntent.keyCount entries k ≤ 1 := hle1 k hk
    have hge' : ParseHeaderIntent.keyCount entries k ≥ 2 := of_decide_eq_true hge
    omega
  have hmissNone : ParseHeaderIntent.requiredKeys.find?
      (fun k => entries.all (fun kv => kv.1 != k)) = none := by
    rw [List.find?_eq_none]
    intro k hk
    have h1 := hreq1 k hk
    unfold ParseHeaderIntent.keyCount at h1
    have hne : entries.filter (fun kv => kv.1 == k) ≠ [] := by
      intro hemp
      rw [hemp] at h1
      cases h1
    obtain ⟨kv, hkv⟩ := List.exists_mem_of_ne_nil _ hne
    obtain ⟨hkvMem, hkvEq⟩ := List.mem_filter.mp hkv
    intro hall
    have := List.all_eq_true.mp hall kv hkvMem
    simp [beq_iff_eq.mp hkvEq] at this
  have hgetS : (entries.find? (fun kv => kv.1 == "STATUS")).map Prod.snd = some sv :=
    find_key_eq_some_of_unique (hle1 "STATUS" (by decide)) hsMem
  have hgetE : (entries.find? (fun kv => kv.1 == "EXECUTED")).map Prod.snd = some ev :=
    find_key_eq_some_of_unique (hle1 "EXECUTED" (by decide)) heMem
  have hgetT : (entries.find? (fun kv => kv.1 == "TOOLING")).map Prod.snd = some h.tooling :=
    find_key_eq_some_of_unique (hle1 "TOOLING" (by decide)) htMem
  have hgetO : (entries.find? (fun kv => kv.1 == "OBLIGATIONS_DISCHARGED")).map Prod.snd = some ov :=
    find_key_eq_some_of_unique (hle1 "OBLIGATIONS_DISCHARGED" (by decide)) hoMem
  have hgetR : (entries.find? (fun kv => kv.1 == "REPAIR_ROUNDS_USED")).map Prod.snd = some rv :=
    find_key_eq_some_of_unique (hle1 "REPAIR_ROUNDS_USED" (by decide)) hrMem
  have htEmpty : (h.tooling == "") = false := beq_eq_false_iff_ne.mpr htNe
  have hunexBool : (h.executed == false && h.tooling != "none") = false := by
    cases hex : h.executed
    · simp [hunex hex]
    · simp
  unfold blindParseHeaderBody
  dsimp only
  rw [hnbNone]
  dsimp only
  change (match entries.find? (fun kv => !(kv.1 ∈ ParseHeaderIntent.knownKeys)) with
    | some kv => Except.error (HeaderError.unknownKey kv.1)
    | none => _) = _
  rw [hunkNone]
  dsimp only
  rw [hdupNone]
  dsimp only
  rw [hmissNone]
  dsimp only
  simp only [entries, hgetS, hps, hgetE, hpe, hgetT, htEmpty, hunexBool, hgetO, hpo, hgetR, hpr,
    Bool.false_eq_true, ↓reduceIte]
  cases h
  simp only at hesNone
  subst hesNone
  rfl

theorem blindParseHeaderBody_ok_implies {body : List String} {h : Header}
    (hok : blindParseHeaderBody body = .ok h) :
    ParseHeaderIntent.validBaseEntries body h ∧
    (¬ ParseHeaderIntent.hasKey (ParseHeaderIntent.parsedEntries body) "MODE" → h.mode = .formalProof) := by
  unfold blindParseHeaderBody at hok
  dsimp only at hok
  cases hnb : (ParseHeaderIntent.nonBlankLines body).find?
      (fun line => (ParseHeaderIntent.splitKeyValue line).isNone) with
  | some _ => simp [hnb] at hok
  | none =>
    simp only [hnb] at hok
    let entries := ParseHeaderIntent.parsedEntries body
    cases hunk : entries.find? (fun kv => !(kv.1 ∈ ParseHeaderIntent.knownKeys)) with
    | some _ => simp [entries, hunk] at hok
    | none =>
      simp only [entries, hunk] at hok
      cases hdup : ParseHeaderIntent.knownKeys.find?
          (fun k => decide (ParseHeaderIntent.keyCount entries k ≥ 2)) with
      | some _ => simp [entries, hdup] at hok
      | none =>
        simp only [entries, hdup] at hok
        cases hmiss : ParseHeaderIntent.requiredKeys.find?
            (fun k => entries.all (fun kv => kv.1 != k)) with
        | some _ => simp [entries, hmiss] at hok
        | none =>
          simp only [entries, hmiss] at hok
          have hwf : ParseHeaderIntent.allLinesWellFormed body := by
            intro line hline
            have hno := List.find?_eq_none.mp hnb line hline
            cases hkv : ParseHeaderIntent.splitKeyValue line with
            | none => simp [hkv] at hno
            | some kv => exact ⟨kv, rfl⟩
          have hknown : ∀ kv ∈ entries, kv.1 ∈ ParseHeaderIntent.knownKeys := by
            intro kv hkv
            have hno := List.find?_eq_none.mp hunk kv hkv
            simpa using hno
          have hle1 : ∀ k ∈ ParseHeaderIntent.knownKeys, ParseHeaderIntent.keyCount entries k ≤ 1 := by
            intro k hk
            have hno := List.find?_eq_none.mp hdup k hk
            exact Classical.byContradiction fun hgt =>
              hno (decide_eq_true (by omega))
          have hreq1 : ∀ k ∈ ParseHeaderIntent.requiredKeys, ParseHeaderIntent.keyCount entries k = 1 := by
            intro k hk
            have hno := List.find?_eq_none.mp hmiss k hk
            have hle : ParseHeaderIntent.keyCount entries k ≤ 1 :=
              hle1 k (by
                simp only [ParseHeaderIntent.requiredKeys, List.mem_cons, List.not_mem_nil, or_false] at hk
                rcases hk with rfl | rfl | rfl | rfl | rfl <;> decide)
            have hex : ∃ kv ∈ entries, kv.1 = k := by
              apply Classical.byContradiction
              intro hnot
              apply hno
              apply List.all_eq_true.mpr
              intro kv hkv
              have hne : kv.1 ≠ k := fun heq => hnot ⟨kv, hkv, heq⟩
              simpa using hne
            obtain ⟨kv, hkv, hkveq⟩ := hex
            have hpos : 0 < ParseHeaderIntent.keyCount entries k :=
              List.length_pos_of_mem (List.mem_filter.mpr ⟨hkv, beq_iff_eq.mpr hkveq⟩)
            omega
          have findMem : ∀ (k v : String),
              (entries.find? (fun kv => kv.1 == k)).map Prod.snd = some v → (k, v) ∈ entries := by
            intro k v hf
            cases hfd : entries.find? (fun kv => kv.1 == k) with
            | none => simp [hfd] at hf
            | some kv =>
              simp only [hfd, Option.map_some, Option.some.injEq] at hf
              have hm := List.mem_of_find?_eq_some hfd
              have hkBeq := List.find?_some hfd
              have hkEq : kv.1 = k := beq_iff_eq.mp (by simpa using hkBeq)
              cases kv
              simp only at hf hkEq
              subst hf hkEq
              exact hm
          cases hs : (entries.find? (fun kv => kv.1 == "STATUS")).map Prod.snd with
          | none => simp [entries, hs] at hok
          | some sv =>
            simp only [entries, hs] at hok
            cases hps : ParseHeaderIntent.parseStatusValue sv with
            | none => simp [hps] at hok
            | some st =>
              simp only [hps] at hok
              cases he : (entries.find? (fun kv => kv.1 == "EXECUTED")).map Prod.snd with
              | none => simp [entries, he] at hok
              | some ev =>
                simp only [entries, he] at hok
                cases hpe : ParseHeaderIntent.parseExecutedValue ev with
                | none => simp [hpe] at hok
                | some ex =>
                  simp only [hpe] at hok
                  cases ht : (entries.find? (fun kv => kv.1 == "TOOLING")).map Prod.snd with
                  | none => simp [entries, ht] at hok
                  | some tv =>
                    simp only [entries, ht] at hok
                    by_cases hte : tv == ""
                    · simp [hte] at hok
                    · have hteF : (tv == "") = false := Bool.eq_false_iff.mpr hte
                      have htvNe : tv ≠ "" := fun heq => hte (beq_iff_eq.mpr heq)
                      simp only [hteF, Bool.false_eq_true, ↓reduceIte] at hok
                      by_cases hun : (ex == false && tv != "none") = true
                      · rw [ite_eq_left_iff.mpr (fun h => absurd hun h)] at hok
                        cases hok
                      · have hunF : (ex == false && tv != "none") = false := Bool.eq_false_iff.mpr hun
                        have hunex : ex = false → tv = "none" := by
                          intro hexF
                          subst hexF
                          exact Classical.byContradiction fun hne => hun (by simp [hne])
                        simp only [hunF, Bool.false_eq_true, ↓reduceIte] at hok
                        cases ho : (entries.find? (fun kv => kv.1 == "OBLIGATIONS_DISCHARGED")).map Prod.snd with
                        | none => simp [entries, ho] at hok
                        | some ov =>
                          simp only [entries, ho] at hok
                          cases hpo : ParseHeaderIntent.parseObligationsValue ov with
                          | none => simp [hpo] at hok
                          | some ob =>
                            simp only [hpo] at hok
                            cases hr : (entries.find? (fun kv => kv.1 == "REPAIR_ROUNDS_USED")).map Prod.snd with
                            | none => simp [entries, hr] at hok
                            | some rv =>
                              simp only [entries, hr] at hok
                              cases hpr : ParseHeaderIntent.parseRepairRoundsValue rv with
                              | none => simp [hpr] at hok
                              | some rep =>
                                simp only [hpr] at hok
                                cases hm : (entries.find? (fun kv => kv.1 == "MODE")).map Prod.snd with
                                | none =>
                                  simp only [entries, hm, Except.ok.injEq] at hok
                                  subst hok
                                  exact ⟨⟨hwf, hknown, hle1, hreq1,
                                    ⟨sv, findMem _ _ hs, hps⟩,
                                    ⟨ev, findMem _ _ he, hpe⟩,
                                    ⟨findMem _ _ ht, htvNe, hunex⟩,
                                    ⟨ov, findMem _ _ ho, hpo⟩,
                                    ⟨rv, findMem _ _ hr, hpr⟩, rfl⟩, fun _ => rfl⟩
                                | some mv =>
                                  simp only [entries, hm] at hok
                                  cases hpm : ParseHeaderIntent.parseModeWithTokens "FORMAL_PROOF" "EMPIRICAL" mv with
                                  | none => simp [hpm] at hok
                                  | some md =>
                                    simp only [hpm, Except.ok.injEq] at hok
                                    subst hok
                                    refine ⟨⟨hwf, hknown, hle1, hreq1,
                                      ⟨sv, findMem _ _ hs, hps⟩,
                                      ⟨ev, findMem _ _ he, hpe⟩,
                                      ⟨findMem _ _ ht, htvNe, hunex⟩,
                                      ⟨ov, findMem _ _ ho, hpo⟩,
                                      ⟨rv, findMem _ _ hr, hpr⟩, rfl⟩, fun hnoMode => ?_⟩
                                    exact absurd ⟨mv, findMem _ _ hm⟩ hnoMode

theorem blindParseHeaderBody_error_witness {s : String} {body : List String} {err : HeaderError}
    (hclosed : ParseHeaderIntent.extractClosedHeaderBody s = some body)
    (herr : blindParseHeaderBody body = .error err) :
    match err with
    | .missingOpeningFence => False
    | .missingClosingFence => False
    | .malformedLine line => ParseHeaderIntent.malformedLineWitness s line
    | .unknownKey key => ParseHeaderIntent.unknownKeyWitness s key
    | .duplicateKey key => ParseHeaderIntent.duplicateKeyWitness s key
    | .missingKey key => ParseHeaderIntent.missingKeyWitness s key
    | .invalidStatus val => ParseHeaderIntent.invalidStatusWitness s val
    | .invalidMode val => ParseHeaderIntent.invalidModeWitness "FORMAL_PROOF" "EMPIRICAL" s val
    | .invalidExecuted val => ParseHeaderIntent.invalidExecutedWitness s val
    | .invalidTooling val => ParseHeaderIntent.invalidToolingWitness s val
    | .unexecutedNonNoneTooling val => ParseHeaderIntent.unexecutedNonNoneToolingWitness s val
    | .invalidObligationsDischarged val => ParseHeaderIntent.invalidObligationsWitness s val
    | .invalidRepairRoundsUsed val => ParseHeaderIntent.invalidRepairRoundsWitness s val
    | .invalidEarlyStop _ => False := by
  have hpfx := extractHeaderBodyPrefix_of_closed hclosed
  let entries := ParseHeaderIntent.parsedEntries body
  have findMem : ∀ (k v : String),
      (entries.find? (fun kv => kv.1 == k)).map Prod.snd = some v → (k, v) ∈ entries := by
    intro k v hf
    cases hfd : entries.find? (fun kv => kv.1 == k) with
    | none => simp [hfd] at hf
    | some kv =>
      simp only [hfd, Option.map_some, Option.some.injEq] at hf
      have hm := List.mem_of_find?_eq_some hfd
      have hkBeq := List.find?_some hfd
      have hkEq : kv.1 = k := beq_iff_eq.mp (by simpa using hkBeq)
      cases kv
      simp only at hf hkEq
      subst hf hkEq
      exact hm
  have findNoneNotHasKey : ∀ (k : String),
      (entries.find? (fun kv => kv.1 == k)).map Prod.snd = none → ¬ ParseHeaderIntent.hasKey entries k := by
    intro k hf ⟨v, hv⟩
    cases hfd : entries.find? (fun kv => kv.1 == k) with
    | some _ => simp [hfd] at hf
    | none =>
      have := List.find?_eq_none.mp hfd (k, v) hv
      simp at this
  unfold blindParseHeaderBody at herr
  dsimp only at herr
  cases hnb : (ParseHeaderIntent.nonBlankLines body).find?
      (fun line => (ParseHeaderIntent.splitKeyValue line).isNone) with
  | some bad =>
    simp only [hnb, Except.error.injEq] at herr
    subst herr
    have hm := List.mem_of_find?_eq_some hnb
    have hisn := List.find?_some hnb
    have hsp := Option.isNone_iff_eq_none.mp (by simpa using hisn)
    exact ⟨body, bad, hpfx, hm, hsp, Or.inl rfl⟩
  | none =>
    simp only [hnb] at herr
    cases hunk : entries.find? (fun kv => !(kv.1 ∈ ParseHeaderIntent.knownKeys)) with
    | some kv =>
      simp only [entries, hunk, Except.error.injEq] at herr
      subst herr
      have hm := List.mem_of_find?_eq_some hunk
      have hnin : kv.1 ∉ ParseHeaderIntent.knownKeys := by simpa using List.find?_some hunk
      exact ⟨body, kv.2, hpfx, by cases kv; exact hm, hnin⟩
    | none =>
      simp only [entries, hunk] at herr
      cases hdup : ParseHeaderIntent.knownKeys.find?
          (fun k => decide (ParseHeaderIntent.keyCount entries k ≥ 2)) with
      | some k =>
        simp only [entries, hdup, Except.error.injEq] at herr
        subst herr
        have hdec := List.find?_some hdup
        have hcnt : ParseHeaderIntent.keyCount entries k ≥ 2 :=
          of_decide_eq_true (by simpa using hdec)
        exact ⟨body, hpfx, hcnt⟩
      | none =>
        simp only [entries, hdup] at herr
        cases hmiss : ParseHeaderIntent.requiredKeys.find?
            (fun k => entries.all (fun kv => kv.1 != k)) with
        | some k =>
          simp only [entries, hmiss, Except.error.injEq] at herr
          subst herr
          have hreq := List.mem_of_find?_eq_some hmiss
          have hall := List.find?_some hmiss
          refine ⟨body, hclosed, hreq, fun ⟨v, hv⟩ => ?_⟩
          have := List.all_eq_true.mp hall (k, v) hv
          simp at this
        | none =>
          simp only [entries, hmiss] at herr
          cases hs : (entries.find? (fun kv => kv.1 == "STATUS")).map Prod.snd with
          | none =>
            simp only [entries, hs, Except.error.injEq] at herr
            subst herr
            exact ⟨body, hclosed, by decide, findNoneNotHasKey "STATUS" hs⟩
          | some sv =>
            simp only [entries, hs] at herr
            cases hps : ParseHeaderIntent.parseStatusValue sv with
            | none =>
              simp only [hps, Except.error.injEq] at herr
              subst herr
              exact ⟨body, hpfx, findMem _ _ hs, hps⟩
            | some st =>
              simp only [hps] at herr
              cases he : (entries.find? (fun kv => kv.1 == "EXECUTED")).map Prod.snd with
              | none =>
                simp only [entries, he, Except.error.injEq] at herr
                subst herr
                exact ⟨body, hclosed, by decide, findNoneNotHasKey "EXECUTED" he⟩
              | some ev =>
                simp only [entries, he] at herr
                cases hpe : ParseHeaderIntent.parseExecutedValue ev with
                | none =>
                  simp only [hpe, Except.error.injEq] at herr
                  subst herr
                  exact ⟨body, hpfx, findMem _ _ he, hpe⟩
                | some ex =>
                  simp only [hpe] at herr
                  cases ht : (entries.find? (fun kv => kv.1 == "TOOLING")).map Prod.snd with
                  | none =>
                    simp only [entries, ht, Except.error.injEq] at herr
                    subst herr
                    exact ⟨body, hclosed, by decide, findNoneNotHasKey "TOOLING" ht⟩
                  | some tv =>
                    simp only [entries, ht] at herr
                    by_cases hte : tv == ""
                    · simp only [hte, ↓reduceIte, Except.error.injEq] at herr
                      subst herr
                      have heq : tv = "" := beq_iff_eq.mp hte
                      exact ⟨body, hpfx, findMem _ _ ht, fun hne => hne heq⟩
                    · have hteF : (tv == "") = false := Bool.eq_false_iff.mpr hte
                      have htvNe : tv ≠ "" := fun heq => hte (beq_iff_eq.mpr heq)
                      simp only [hteF, Bool.false_eq_true, ↓reduceIte] at herr
                      by_cases hun : ex == false && tv != "none"
                      · simp only [hun, ↓reduceIte, Except.error.injEq] at herr
                        subst herr
                        have hexF : ex = false := by
                          simp only [Bool.and_eq_true, beq_iff_eq, bne_iff_ne] at hun
                          exact hun.1
                        have htvNn : tv ≠ "none" := by
                          simp only [Bool.and_eq_true, beq_iff_eq, bne_iff_ne] at hun
                          exact hun.2
                        have hevF : ev = "false" := by
                          subst hexF
                          unfold ParseHeaderIntent.parseExecutedValue at hpe
                          split at hpe <;> simp_all
                        subst hevF
                        exact ⟨body, hpfx, findMem _ _ he, findMem _ _ ht, htvNe, htvNn⟩
                      · have hunF : (ex == false && tv != "none") = false := Bool.eq_false_iff.mpr hun
                        simp only [hunF, Bool.false_eq_true, ↓reduceIte] at herr
                        cases ho : (entries.find? (fun kv => kv.1 == "OBLIGATIONS_DISCHARGED")).map Prod.snd with
                        | none =>
                          simp only [entries, ho, Except.error.injEq] at herr
                          subst herr
                          exact ⟨body, hclosed, by decide, findNoneNotHasKey "OBLIGATIONS_DISCHARGED" ho⟩
                        | some ov =>
                          simp only [entries, ho] at herr
                          cases hpo : ParseHeaderIntent.parseObligationsValue ov with
                          | none =>
                            simp only [hpo, Except.error.injEq] at herr
                            subst herr
                            exact ⟨body, hpfx, findMem _ _ ho, hpo⟩
                          | some ob =>
                            simp only [hpo] at herr
                            cases hr : (entries.find? (fun kv => kv.1 == "REPAIR_ROUNDS_USED")).map Prod.snd with
                            | none =>
                              simp only [entries, hr, Except.error.injEq] at herr
                              subst herr
                              exact ⟨body, hclosed, by decide, findNoneNotHasKey "REPAIR_ROUNDS_USED" hr⟩
                            | some rv =>
                              simp only [entries, hr] at herr
                              cases hpr : ParseHeaderIntent.parseRepairRoundsValue rv with
                              | none =>
                                simp only [hpr, Except.error.injEq] at herr
                                subst herr
                                exact ⟨body, hpfx, findMem _ _ hr, hpr⟩
                              | some rep =>
                                simp only [hpr] at herr
                                cases hm : (entries.find? (fun kv => kv.1 == "MODE")).map Prod.snd with
                                | none => simp [entries, hm] at herr
                                | some mv =>
                                  simp only [entries, hm] at herr
                                  cases hpm : ParseHeaderIntent.parseModeWithTokens "FORMAL_PROOF" "EMPIRICAL" mv with
                                  | none =>
                                    rw [hpm] at herr
                                    cases herr
                                    have hne1 : mv ≠ "FORMAL_PROOF" := by
                                      intro heq; subst heq; simp [ParseHeaderIntent.parseModeWithTokens] at hpm
                                    have hne2 : mv ≠ "EMPIRICAL" := by
                                      intro heq; subst heq; simp [ParseHeaderIntent.parseModeWithTokens] at hpm
                                    exact ⟨body, hpfx, findMem _ _ hm, hne1, hne2⟩
                                  | some md =>
                                    rw [hpm] at herr
                                    cases herr

theorem blindParseHeaderModel_of_closed {s : String} {body : List String}
    (h : ParseHeaderIntent.extractClosedHeaderBody s = some body) :
    blindParseHeaderModel s = blindParseHeaderBody body := by
  unfold ParseHeaderIntent.extractClosedHeaderBody at h
  unfold blindParseHeaderModel
  cases ho : ParseHeaderIntent.linesAfterOpeningFence s with
  | none => simp [ho] at h
  | some rest =>
    simp only [ho] at h ⊢
    cases hc : ParseHeaderIntent.splitAtClosingFence rest with
    | none => simp [hc] at h
    | some p =>
      simp only [hc, Option.some.injEq] at h
      subst h
      rfl

theorem blindParseHeaderModel_meets : blindParseHeaderRecord.Meets blindParseHeaderModel := by
  have errHelper : ∀ s err, blindParseHeaderModel s = .error err →
      err ≠ .missingOpeningFence → err ≠ .missingClosingFence →
      ∃ body, ParseHeaderIntent.extractClosedHeaderBody s = some body ∧
        blindParseHeaderBody body = .error err := by
    intro s err herr h1 h2
    unfold blindParseHeaderModel at herr
    cases ho : ParseHeaderIntent.linesAfterOpeningFence s with
    | none => simp [ho] at herr; exact absurd herr.symm h1
    | some rest =>
      simp only [ho] at herr
      cases hc : ParseHeaderIntent.splitAtClosingFence rest with
      | none => simp [hc] at herr; exact absurd herr.symm h2
      | some p =>
        cases p with
        | mk b t =>
          refine ⟨b, ?_, by simpa [hc] using herr⟩
          simp [ParseHeaderIntent.extractClosedHeaderBody, ho, hc]
  refine ⟨(fun _ h => nomatch h), fun p hp => ?_⟩
  simp only [blindParseHeaderRecord, ParseHeaderIntent.parseHeaderIntent,
    List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · intro s
    constructor
    · intro h ⟨rest, ho⟩
      unfold blindParseHeaderModel at h
      rw [ho] at h
      cases hc : ParseHeaderIntent.splitAtClosingFence rest with
      | none => simp [hc] at h
      | some p =>
        cases p with
        | mk b t =>
          have hcl : ParseHeaderIntent.extractClosedHeaderBody s = some b := by
            simp [ParseHeaderIntent.extractClosedHeaderBody, ho, hc]
          have hb : blindParseHeaderBody b = .error .missingOpeningFence := by
            simpa [hc] using h
          exact blindParseHeaderBody_error_witness hcl hb
    · intro hno
      cases ho : ParseHeaderIntent.linesAfterOpeningFence s with
      | none => simp [blindParseHeaderModel, ho]
      | some rest => exact absurd ⟨rest, ho⟩ hno
  · intro s
    constructor
    · intro h
      unfold blindParseHeaderModel at h
      cases ho : ParseHeaderIntent.linesAfterOpeningFence s with
      | none => simp [ho] at h
      | some rest =>
        simp only [ho] at h
        cases hc : ParseHeaderIntent.splitAtClosingFence rest with
        | none =>
          refine ⟨⟨rest, ho⟩, fun ⟨body, hcl⟩ => ?_⟩
          simp [ParseHeaderIntent.extractClosedHeaderBody, ho, hc] at hcl
        | some p =>
          cases p with
          | mk b t =>
            have hcl : ParseHeaderIntent.extractClosedHeaderBody s = some b := by
              simp [ParseHeaderIntent.extractClosedHeaderBody, ho, hc]
            have hb : blindParseHeaderBody b = .error .missingClosingFence := by
              simpa [hc] using h
            exact (blindParseHeaderBody_error_witness hcl hb).elim
    · rintro ⟨⟨rest, ho⟩, hncl⟩ h hok
      unfold blindParseHeaderModel at hok
      rw [ho] at hok
      cases hc : ParseHeaderIntent.splitAtClosingFence rest with
      | none => simp [hc] at hok
      | some p =>
        cases p with
        | mk b t =>
          exact hncl ⟨b, by simp [ParseHeaderIntent.extractClosedHeaderBody, ho, hc]⟩
  · rintro s1 s2 ⟨body, h1, h2⟩
    rw [blindParseHeaderModel_of_closed h1, blindParseHeaderModel_of_closed h2]
  · rintro s h ⟨body, hcl, hvb, hnoMode, hmd⟩
    rw [blindParseHeaderModel_of_closed hcl, blindParseHeaderBody_of_validBase hvb]
    rw [find_key_eq_none_of_not_hasKey hnoMode]
    cases h
    simp only at hmd
    subst hmd
    rfl
  · refine ⟨"FORMAL_PROOF", "EMPIRICAL",
      ⟨⟨by decide, by decide, by decide, by decide⟩,
       ⟨by decide, by decide, by decide, by decide⟩, by decide⟩, ?_, ?_, ?_⟩
    · rintro s h ⟨body, val, hcl, hvb, hmem, hpm⟩
      rw [blindParseHeaderModel_of_closed hcl, blindParseHeaderBody_of_validBase hvb]
      have hle := hvb.2.2.1 "MODE" (by decide)
      have hget : ((ParseHeaderIntent.parsedEntries body).find? (fun kv => kv.1 == "MODE")).map Prod.snd =
          some val := find_key_eq_some_of_unique hle hmem
      rw [hget]
      dsimp only
      rw [hpm]
    · rintro s val ⟨body, h, hcl, hvb, hmem, hne1, hne2⟩
      rw [blindParseHeaderModel_of_closed hcl, blindParseHeaderBody_of_validBase hvb]
      have hle := hvb.2.2.1 "MODE" (by decide)
      have hget : ((ParseHeaderIntent.parsedEntries body).find? (fun kv => kv.1 == "MODE")).map Prod.snd =
          some val := find_key_eq_some_of_unique hle hmem
      have hpm : ParseHeaderIntent.parseModeWithTokens "FORMAL_PROOF" "EMPIRICAL" val = none := by
        simp [ParseHeaderIntent.parseModeWithTokens, beq_eq_false_iff_ne.mpr hne1,
          beq_eq_false_iff_ne.mpr hne2]
      rw [hget]
      dsimp only
      rw [hpm]
    · intro s val herr
      obtain ⟨body, hcl, hb⟩ := errHelper s _ herr (fun h => by cases h) (fun h => by cases h)
      exact blindParseHeaderBody_error_witness hcl hb
  · intro s h hok
    unfold blindParseHeaderModel at hok
    cases ho : ParseHeaderIntent.linesAfterOpeningFence s with
    | none => simp [ho] at hok
    | some rest =>
      simp only [ho] at hok
      cases hc : ParseHeaderIntent.splitAtClosingFence rest with
      | none => simp [hc] at hok
      | some p =>
        cases p with
        | mk b t =>
          have hb : blindParseHeaderBody b = .ok h := by simpa [hc] using hok
          have hres := blindParseHeaderBody_ok_implies hb
          exact ⟨b, by simp [ParseHeaderIntent.extractClosedHeaderBody, ho, hc], hres.1, hres.2⟩
  · intro s line herr
    obtain ⟨body, hcl, hb⟩ := errHelper s _ herr (fun h => by cases h) (fun h => by cases h)
    exact blindParseHeaderBody_error_witness hcl hb
  · intro s key herr
    obtain ⟨body, hcl, hb⟩ := errHelper s _ herr (fun h => by cases h) (fun h => by cases h)
    exact blindParseHeaderBody_error_witness hcl hb
  · intro s key herr
    obtain ⟨body, hcl, hb⟩ := errHelper s _ herr (fun h => by cases h) (fun h => by cases h)
    exact blindParseHeaderBody_error_witness hcl hb
  · intro s key herr
    obtain ⟨body, hcl, hb⟩ := errHelper s _ herr (fun h => by cases h) (fun h => by cases h)
    exact blindParseHeaderBody_error_witness hcl hb
  · intro s val herr
    obtain ⟨body, hcl, hb⟩ := errHelper s _ herr (fun h => by cases h) (fun h => by cases h)
    exact blindParseHeaderBody_error_witness hcl hb
  · intro s val herr
    obtain ⟨body, hcl, hb⟩ := errHelper s _ herr (fun h => by cases h) (fun h => by cases h)
    exact blindParseHeaderBody_error_witness hcl hb
  · intro s val herr
    obtain ⟨body, hcl, hb⟩ := errHelper s _ herr (fun h => by cases h) (fun h => by cases h)
    exact blindParseHeaderBody_error_witness hcl hb
  · intro s val herr
    obtain ⟨body, hcl, hb⟩ := errHelper s _ herr (fun h => by cases h) (fun h => by cases h)
    exact blindParseHeaderBody_error_witness hcl hb
  · intro s val herr
    obtain ⟨body, hcl, hb⟩ := errHelper s _ herr (fun h => by cases h) (fun h => by cases h)
    exact blindParseHeaderBody_error_witness hcl hb
  · intro s val herr
    obtain ⟨body, hcl, hb⟩ := errHelper s _ herr (fun h => by cases h) (fun h => by cases h)
    exact blindParseHeaderBody_error_witness hcl hb

theorem parseHeader_blind_separates :
    blindParseHeaderRecord.Meets blindParseHeaderModel ∧
      ¬ parseHeaderRecord.Meets blindParseHeaderModel := by
  refine ⟨blindParseHeaderModel_meets, fun hmine => ?_⟩
  have hok : blindParseHeaderModel fiveKeyHeaderInput = .ok fiveKeyHeader :=
    blindParseHeaderModel_meets.2
      { name := "accepts_valid_default_deductive_header"
        holds := fun parseHeader =>
          ∀ s h, ParseHeaderIntent.validHeaderWithoutMode s h → parseHeader s = .ok h }
      (by simp [blindParseHeaderRecord, ParseHeaderIntent.parseHeaderIntent])
      fiveKeyHeaderInput fiveKeyHeader fiveKeyHeaderInput_blind_valid
  have hv := hmine.2 _ List.mem_cons_self fiveKeyHeaderInput fiveKeyHeader hok
  exact validHeader_and_refusal_disjoint hv fiveKeyHeaderInput_missingMode

def trailingSpaceCloseFenceInput : String := "```yaml" ++ "\n" ++ "``` "

theorem trailingSpaceCloseFence_raw :
    rawSectionsOf trailingSpaceCloseFenceInput = ([], .invalid) := by
  unfold rawSectionsOf trailingSpaceCloseFenceInput
  rw [splitLines_cons_nl "```yaml" "``` " (by decide)]
  decide

theorem trailingSpaceCloseFence_blind_balanced :
    ParseSectionsIntent.hasBalancedBacktickFences trailingSpaceCloseFenceInput := by
  unfold ParseSectionsIntent.hasBalancedBacktickFences trailingSpaceCloseFenceInput
  decide

theorem parseSections_separates_blind :
    parseSectionsRecord.Meets parseSectionsModel ∧
      ¬ blindParseSectionsRecord.Meets parseSectionsModel := by
  refine ⟨parseSectionsModel_meets, fun hblind => ?_⟩
  cases hf : parseSectionsModel trailingSpaceCloseFenceInput with
  | ok secs =>
    have hv := parseSectionsModel_meets.2 _ List.mem_cons_self trailingSpaceCloseFenceInput secs hf
    exact validSections_and_refusal_disjoint hv
      (.unclosedCodeFence (by rw [trailingSpaceCloseFence_raw]; decide))
  | error err =>
    have href := parseSectionsModel_meets.2 _ (List.mem_cons_of_mem _ List.mem_cons_self)
      trailingSpaceCloseFenceInput err hf
    cases href with
    | unclosedCodeFence _ =>
      have hprop := hblind.2
        { name := "unclosedCodeFence error only when code fences are not cleanly balanced"
          holds := fun f =>
            ∀ input,
              f input = .error .unclosedCodeFence →
              ¬ ParseSectionsIntent.hasBalancedBacktickFences input }
        (by
          unfold blindParseSectionsRecord ParseSectionsIntent.parseSectionsIntent
          exact List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _
            (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _
              (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _
                (List.mem_cons_of_mem _ List.mem_cons_self))))))))))
      exact hprop trailingSpaceCloseFenceInput hf trailingSpaceCloseFence_blind_balanced
    | unknownHeading hmem _ =>
      rw [trailingSpaceCloseFence_raw] at hmem
      cases hmem
    | duplicateSection hcnt =>
      rw [trailingSpaceCloseFence_raw] at hcnt
      simp at hcnt
    | emptySectionBody hmem _ _ =>
      rw [trailingSpaceCloseFence_raw] at hmem
      cases hmem

def stripAllTrailingCR (cs : List Char) : List Char :=
  (cs.reverse.dropWhile (fun c => c == '\r')).reverse

def blindHeadingTitleChars? (cs : List Char) : Option String :=
  match stripAllTrailingCR cs with
  | '#' :: '#' :: ' ' :: rest => some (String.ofList rest)
  | _ => none

def blindHeadingKind? (cs : List Char) : Option SectionKind :=
  (blindHeadingTitleChars? cs).bind parseSectionKind?

def blindJoinCharLines : List (List Char) → String
  | [] => ""
  | [l] => String.ofList l
  | l :: ls => String.ofList l ++ "\n" ++ blindJoinCharLines ls

def blindGroupSectionsAux (cur : Option (List Char × List (List Char))) :
    List (ParseSectionsIntent.FenceScanState × List Char) →
    List (List Char × List (List Char))
  | [] =>
      match cur with
      | none => []
      | some (hdr, revBody) => [(hdr, revBody.reverse)]
  | (st, cs) :: rest =>
      match st, blindHeadingTitleChars? cs with
      | .outside, some _ =>
          let done := match cur with
            | none => []
            | some (prevHdr, revBody) => [(prevHdr, revBody.reverse)]
          done ++ blindGroupSectionsAux (some (cs, [])) rest
      | _, _ =>
          let nextCur := cur.map fun (h, rb) => (h, cs :: rb)
          blindGroupSectionsAux nextCur rest

def blindParseSectionsModel : ParseSectionsFn :=
  fun input =>
    if ParseSectionsIntent.fenceStateOf input != .outside then
      .error .unclosedCodeFence
    else
      let ann := ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars input)
      let chunks := blindGroupSectionsAux none ann
      match chunks.find? (fun p => (blindHeadingKind? p.1).isNone) with
      | some bad => .error (.unknownHeading (String.ofList bad.1))
      | none =>
        let parsed := chunks.filterMap fun p =>
          (blindHeadingKind? p.1).map fun k => (k, p.2)
        let kinds := parsed.map Prod.fst
        match kinds.find? (fun k => decide (kinds.count k ≥ 2)) with
        | some dupK => .error (.duplicateSection dupK)
        | none =>
          match parsed.find? (fun p => (ParseSectionsIntent.trimChars (blindJoinCharLines p.2).toList).isEmpty) with
          | some emptyP => .error (.emptySectionBody emptyP.1)
          | none => .ok (parsed.map fun p => Section.mk p.1 (blindJoinCharLines p.2))

theorem noDuplicates_iff_nodup {α : Type} (xs : List α) :
    ParseSectionsIntent.noDuplicates xs ↔ xs.Nodup := by
  induction xs with
  | nil => simp [ParseSectionsIntent.noDuplicates]
  | cons x rest ih =>
    rw [ParseSectionsIntent.noDuplicates, List.nodup_cons, ih]
    constructor
    · rintro ⟨h, hnd⟩
      exact ⟨fun hm => h x hm rfl, hnd⟩
    · rintro ⟨hn, hnd⟩
      exact ⟨fun y hy heq => hn (heq ▸ hy), hnd⟩

theorem hasTwoMatches_iff_count_ge_two {α : Type} [DecidableEq α] (xs : List α) (x : α) :
    ParseSectionsIntent.hasTwoMatches (fun y => y = x) xs ↔ xs.count x ≥ 2 := by
  induction xs with
  | nil => simp [ParseSectionsIntent.hasTwoMatches]
  | cons a rest ih =>
    rw [ParseSectionsIntent.hasTwoMatches, ih]
    by_cases hax : a = x
    · subst hax
      simp only [true_and, List.count_cons_self]
      constructor
      · rintro (⟨y, hy, rfl⟩ | hge)
        · have hpos : 0 < rest.count y := List.count_pos_iff.mpr hy
          omega
        · omega
      · intro hge
        have hpos : 0 < rest.count a := by omega
        exact Or.inl ⟨a, List.count_pos_iff.mp hpos, rfl⟩
    · simp only [hax, false_and, false_or]
      rw [List.count_cons_of_ne hax]

theorem hasTwoMatches_of_map {α β : Type} [DecidableEq β] {f : α → Option β} {P : α → Prop} {b : β}
    (xs : List α) (h : ∀ a ∈ xs, f a = some b → P a)
    (hcnt : (xs.filterMap f).count b ≥ 2) :
    ParseSectionsIntent.hasTwoMatches P xs := by
  induction xs with
  | nil => simp at hcnt
  | cons a rest ih =>
    rw [ParseSectionsIntent.hasTwoMatches]
    have hrest : ∀ z ∈ rest, f z = some b → P z :=
      fun z hz => h z (List.mem_cons_of_mem _ hz)
    cases hfa : f a with
    | none =>
      simp only [List.filterMap_cons, hfa] at hcnt
      exact Or.inr (ih hrest hcnt)
    | some y =>
      simp only [List.filterMap_cons, hfa] at hcnt
      by_cases hyb : y = b
      · subst hyb
        simp only [List.count_cons_self] at hcnt
        have hpos : 0 < (rest.filterMap f).count y := by omega
        have hmem := List.count_pos_iff.mp hpos
        obtain ⟨z, hzMem, hfz⟩ := List.mem_filterMap.mp hmem
        exact Or.inl ⟨h a List.mem_cons_self hfa, z, hzMem, hrest z hzMem hfz⟩
      · rw [List.count_cons_of_ne hyb] at hcnt
        exact Or.inr (ih hrest hcnt)

theorem count_ge_two_of_hasTwoMatches {α β : Type} [DecidableEq β]
    {f : α → Option β} {P : α → Prop} {b : β}
    (xs : List α) (h : ∀ a ∈ xs, P a → f a = some b)
    (htwo : ParseSectionsIntent.hasTwoMatches P xs) :
    (xs.filterMap f).count b ≥ 2 := by
  induction xs with
  | nil => cases htwo
  | cons a rest ih =>
    have hrest : ∀ z ∈ rest, P z → f z = some b :=
      fun z hz => h z (List.mem_cons_of_mem _ hz)
    rcases htwo with ⟨hpa, y, hyMem, hpy⟩ | htail
    · have hfa : f a = some b := h a List.mem_cons_self hpa
      have hfy : f y = some b := hrest y hyMem hpy
      have hbMem : b ∈ rest.filterMap f := List.mem_filterMap.mpr ⟨y, hyMem, hfy⟩
      have hpos : 0 < (rest.filterMap f).count b := List.count_pos_iff.mpr hbMem
      simp only [List.filterMap_cons, hfa, List.count_cons_self]
      omega
    · have hih := ih hrest htail
      cases hfa : f a with
      | none =>
        simp only [List.filterMap_cons, hfa]
        exact hih
      | some y =>
        simp only [List.filterMap_cons, hfa]
        by_cases hyb : y = b
        · subst hyb
          simp only [List.count_cons_self]
          omega
        · rw [List.count_cons_of_ne hyb]
          exact hih

theorem nodup_of_count_lt_two {α : Type} [DecidableEq α] (xs : List α)
    (h : ∀ x ∈ xs, xs.count x < 2) : xs.Nodup := by
  induction xs with
  | nil => exact List.nodup_nil
  | cons a rest ih =>
    rw [List.nodup_cons]
    refine ⟨?_, ih (fun x hx => ?_)⟩
    · intro hmem
      have hpos : 0 < rest.count a := List.count_pos_iff.mpr hmem
      have hlt := h a List.mem_cons_self
      simp only [List.count_cons_self] at hlt
      omega
    · have hlt := h x (List.mem_cons_of_mem _ hx)
      by_cases hax : a = x
      · subst hax
        simp only [List.count_cons_self] at hlt
        omega
      · rw [List.count_cons_of_ne hax] at hlt
        exact hlt

theorem my_count_le_one_of_nodup {α : Type} [DecidableEq α] {xs : List α}
    (h : xs.Nodup) (x : α) : xs.count x ≤ 1 := by
  induction xs with
  | nil => simp
  | cons a rest ih =>
    rw [List.nodup_cons] at h
    by_cases hax : a = x
    · subst hax
      simp only [List.count_cons_self]
      have hzero : rest.count a = 0 := List.count_eq_zero.mpr h.1
      omega
    · rw [List.count_cons_of_ne hax]
      exact ih h.2

theorem my_mem_of_mem_dropWhile {α : Type} {p : α → Bool} {xs : List α} {x : α}
    (h : x ∈ xs.dropWhile p) : x ∈ xs := by
  induction xs with
  | nil => simp at h
  | cons a rest ih =>
    simp only [List.dropWhile_cons] at h
    cases hp : p a
    · simp only [hp, Bool.false_eq_true, ↓reduceIte] at h
      exact h
    · simp only [hp, ↓reduceIte] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem my_mem_dropWhile_of_not_pred {α : Type} {p : α → Bool} {xs : List α} {x : α}
    (hx : x ∈ xs) (hp : p x = false) : x ∈ xs.dropWhile p := by
  induction xs with
  | nil => cases hx
  | cons a rest ih =>
    simp only [List.dropWhile_cons]
    cases hpa : p a
    · simp only [Bool.false_eq_true, ↓reduceIte]
      exact hx
    · simp only [↓reduceIte]
      rcases List.mem_cons.mp hx with rfl | hrest
      · rw [hp] at hpa; cases hpa
      · exact ih hrest

theorem my_dropWhile_eq_nil_iff {α : Type} {p : α → Bool} {xs : List α} :
    xs.dropWhile p = [] ↔ ∀ x ∈ xs, p x = true := by
  induction xs with
  | nil => simp
  | cons a rest ih =>
    simp only [List.dropWhile_cons]
    cases hpa : p a
    · simp only [Bool.false_eq_true, ↓reduceIte, reduceCtorEq, false_iff]
      intro hall
      have := hall a List.mem_cons_self
      rw [hpa] at this; cases this
    · simp only [↓reduceIte, ih]
      constructor
      · intro hall x hx
        rcases List.mem_cons.mp hx with rfl | hr
        · exact hpa
        · exact hall x hr
      · intro hall x hx
        exact hall x (List.mem_cons_of_mem _ hx)

theorem blind_splitLinesCharsAux_no_nl (cs acc : List Char) (hacc : '\n' ∉ acc) :
    ∀ l ∈ ParseSectionsIntent.splitLinesCharsAux cs acc, '\n' ∉ l := by
  induction cs generalizing acc with
  | nil =>
    intro l hl
    simp only [ParseSectionsIntent.splitLinesCharsAux, List.mem_singleton] at hl
    subst hl
    simpa using hacc
  | cons c rest ih =>
    by_cases hnl : c = '\n'
    · subst hnl
      intro l hl
      simp only [ParseSectionsIntent.splitLinesCharsAux, List.mem_cons] at hl
      rcases hl with rfl | hl'
      · simpa using hacc
      · exact ih [] List.not_mem_nil l hl'
    · by_cases hcr : c = '\r'
      · subst hcr
        cases rest with
        | nil =>
          intro l hl
          have hstep : ParseSectionsIntent.splitLinesCharsAux ['\r'] acc =
              ParseSectionsIntent.splitLinesCharsAux [] ('\r' :: acc) := rfl
          rw [hstep] at hl
          simp only [ParseSectionsIntent.splitLinesCharsAux, List.mem_singleton] at hl
          subst hl
          intro hmem
          rw [List.mem_reverse, List.mem_cons] at hmem
          rcases hmem with h | h
          · cases h
          · exact hacc h
        | cons c2 rest2 =>
          by_cases h2 : c2 = '\n'
          · subst h2
            intro l hl
            simp only [ParseSectionsIntent.splitLinesCharsAux, List.mem_cons] at hl
            rcases hl with rfl | hl'
            · simpa using hacc
            · exact ih [] List.not_mem_nil l (List.mem_cons_of_mem _ hl')
          · have hstep : ParseSectionsIntent.splitLinesCharsAux ('\r' :: c2 :: rest2) acc =
                ParseSectionsIntent.splitLinesCharsAux (c2 :: rest2) ('\r' :: acc) := by
              conv => lhs; unfold ParseSectionsIntent.splitLinesCharsAux
              split <;> rename_i heq
              · cases heq
              · cases heq
              · exfalso; exact h2 (List.cons.inj (List.cons.inj heq).2).1
              · cases heq; rfl
            rw [hstep]
            apply ih ('\r' :: acc)
            intro hm
            rcases List.mem_cons.mp hm with h | h
            · cases h
            · exact hacc h
      · have hstep : ParseSectionsIntent.splitLinesCharsAux (c :: rest) acc =
            ParseSectionsIntent.splitLinesCharsAux rest (c :: acc) := by
          conv => lhs; unfold ParseSectionsIntent.splitLinesCharsAux
          split <;> rename_i heq
          · cases heq
          · exfalso; exact hnl (List.cons.inj heq).1
          · exfalso; exact hcr (List.cons.inj heq).1
          · cases heq; rfl
        rw [hstep]
        apply ih (c :: acc)
        intro hm
        rcases List.mem_cons.mp hm with rfl | h
        · exact hnl rfl
        · exact hacc h

theorem blind_linesChars_no_nl (s : String) :
    ∀ l ∈ ParseSectionsIntent.linesChars s, '\n' ∉ l :=
  blind_splitLinesCharsAux_no_nl s.toList [] List.not_mem_nil

theorem blind_splitLinesCharsAux_cons_ne (c : Char) (rest acc : List Char)
    (hnl : c ≠ '\n') (hcr : c ≠ '\r') :
    ParseSectionsIntent.splitLinesCharsAux (c :: rest) acc =
      ParseSectionsIntent.splitLinesCharsAux rest (c :: acc) := by
  conv => lhs; unfold ParseSectionsIntent.splitLinesCharsAux
  split <;> rename_i heq
  · cases heq
  · exfalso; exact hnl (List.cons.inj heq).1
  · exfalso; exact hcr (List.cons.inj heq).1
  · cases heq; rfl

theorem blind_splitLinesCharsAux_append_nl_no_cr (pre rest acc : List Char)
    (hnl : '\n' ∉ pre) (hcr : '\r' ∉ pre) :
    ParseSectionsIntent.splitLinesCharsAux (pre ++ '\n' :: rest) acc =
      (acc.reverse ++ pre) :: ParseSectionsIntent.splitLinesCharsAux rest [] := by
  induction pre generalizing acc with
  | nil => simp [ParseSectionsIntent.splitLinesCharsAux]
  | cons c cs ih =>
    have hc1 : c ≠ '\n' := fun h => hnl (h ▸ List.mem_cons_self)
    have hc2 : c ≠ '\r' := fun h => hcr (h ▸ List.mem_cons_self)
    have hcs1 : '\n' ∉ cs := fun hm => hnl (List.mem_cons_of_mem _ hm)
    have hcs2 : '\r' ∉ cs := fun hm => hcr (List.mem_cons_of_mem _ hm)
    simp only [List.cons_append]
    rw [blind_splitLinesCharsAux_cons_ne c _ acc hc1 hc2, ih (c :: acc) hcs1 hcs2]
    simp [List.reverse_cons, List.append_assoc]

theorem blind_splitLinesCharsAux_no_nl_cr (pre acc : List Char)
    (hnl : '\n' ∉ pre) (hcr : '\r' ∉ pre) :
    ParseSectionsIntent.splitLinesCharsAux pre acc = [acc.reverse ++ pre] := by
  induction pre generalizing acc with
  | nil => simp [ParseSectionsIntent.splitLinesCharsAux]
  | cons c cs ih =>
    have hc1 : c ≠ '\n' := fun h => hnl (h ▸ List.mem_cons_self)
    have hc2 : c ≠ '\r' := fun h => hcr (h ▸ List.mem_cons_self)
    have hcs1 : '\n' ∉ cs := fun hm => hnl (List.mem_cons_of_mem _ hm)
    have hcs2 : '\r' ∉ cs := fun hm => hcr (List.mem_cons_of_mem _ hm)
    rw [blind_splitLinesCharsAux_cons_ne c _ acc hc1 hc2, ih (c :: acc) hcs1 hcs2]
    simp [List.reverse_cons, List.append_assoc]

theorem blind_splitLinesCharsAux_append_nl_any (pre rest acc : List Char) (hnl : '\n' ∉ pre) :
    ∃ trimmed,
      ParseSectionsIntent.splitLinesCharsAux (pre ++ '\n' :: rest) acc =
        trimmed :: ParseSectionsIntent.splitLinesCharsAux rest [] ∧
      ParseSectionsIntent.trimChars trimmed = ParseSectionsIntent.trimChars (acc.reverse ++ pre) := by
  induction pre generalizing acc with
  | nil =>
    exact ⟨acc.reverse, by simp [ParseSectionsIntent.splitLinesCharsAux], by simp⟩
  | cons c cs ih =>
    have hc1 : c ≠ '\n' := fun h => hnl (h ▸ List.mem_cons_self)
    have hcs1 : '\n' ∉ cs := fun hm => hnl (List.mem_cons_of_mem _ hm)
    by_cases hcr : c = '\r'
    · subst hcr
      cases cs with
      | nil =>
        refine ⟨acc.reverse, by simp [ParseSectionsIntent.splitLinesCharsAux], ?_⟩
        unfold ParseSectionsIntent.trimChars
        have hws : ParseSectionsIntent.isWhitespaceChar '\r' = true := by decide
        cases h0 : List.dropWhile ParseSectionsIntent.isWhitespaceChar acc.reverse with
        | nil =>
          have hnil : List.dropWhile ParseSectionsIntent.isWhitespaceChar (acc.reverse ++ ['\r']) = [] := by
            have hall : ∀ x ∈ acc.reverse, ParseSectionsIntent.isWhitespaceChar x = true :=
              my_dropWhile_eq_nil_iff.mp h0
            have hall2 : ∀ x ∈ acc.reverse ++ ['\r'], ParseSectionsIntent.isWhitespaceChar x = true := by
              intro x hx
              rcases List.mem_append.mp hx with h | h
              · exact hall x h
              · simp only [List.mem_singleton] at h; subst h; exact hws
            exact my_dropWhile_eq_nil_iff.mpr hall2
          simp [hnil]
        | cons d ds =>
          have hdw2 : List.dropWhile ParseSectionsIntent.isWhitespaceChar (acc.reverse ++ ['\r']) =
              (d :: ds) ++ ['\r'] := by
            have happ := List.dropWhile_append (p := ParseSectionsIntent.isWhitespaceChar)
              (xs := acc.reverse) (ys := ['\r'])
            rw [h0] at happ
            simpa using happ
          rw [hdw2]
          simp [List.reverse_append, hws]
      | cons c2 cs2 =>
        have hc2 : c2 ≠ '\n' := fun h => hcs1 (h ▸ List.mem_cons_self)
        have hstep : ParseSectionsIntent.splitLinesCharsAux ('\r' :: c2 :: (cs2 ++ '\n' :: rest)) acc =
            ParseSectionsIntent.splitLinesCharsAux (c2 :: cs2 ++ '\n' :: rest) ('\r' :: acc) := by
          conv => lhs; unfold ParseSectionsIntent.splitLinesCharsAux
          split <;> rename_i heq
          · cases heq
          · cases heq
          · exfalso; exact hc2 (List.cons.inj (List.cons.inj heq).2).1
          · cases heq; rfl
        simp only [List.cons_append]
        rw [hstep]
        obtain ⟨tr, hsp, htr⟩ := ih ('\r' :: acc) hcs1
        exact ⟨tr, hsp, by simpa [List.reverse_cons, List.append_assoc] using htr⟩
    · simp only [List.cons_append]
      rw [blind_splitLinesCharsAux_cons_ne c _ acc hc1 hcr]
      obtain ⟨tr, hsp, htr⟩ := ih (c :: acc) hcs1
      exact ⟨tr, hsp, by simpa [List.reverse_cons, List.append_assoc] using htr⟩

theorem blind_splitLinesCharsAux_no_nl_eq (pre acc : List Char) (hnl : '\n' ∉ pre) :
    ParseSectionsIntent.splitLinesCharsAux pre acc = [acc.reverse ++ pre] := by
  induction pre generalizing acc with
  | nil => simp [ParseSectionsIntent.splitLinesCharsAux]
  | cons c cs ih =>
    have hc1 : c ≠ '\n' := fun h => hnl (h ▸ List.mem_cons_self)
    have hcs1 : '\n' ∉ cs := fun hm => hnl (List.mem_cons_of_mem _ hm)
    by_cases hcr : c = '\r'
    · subst hcr
      cases cs with
      | nil =>
        have hstep : ParseSectionsIntent.splitLinesCharsAux ['\r'] acc =
            ParseSectionsIntent.splitLinesCharsAux [] ('\r' :: acc) := rfl
        rw [hstep]
        simp [ParseSectionsIntent.splitLinesCharsAux, List.reverse_cons]
      | cons c2 cs2 =>
        have hc2 : c2 ≠ '\n' := fun h => hcs1 (h ▸ List.mem_cons_self)
        have hstep : ParseSectionsIntent.splitLinesCharsAux ('\r' :: c2 :: cs2) acc =
            ParseSectionsIntent.splitLinesCharsAux (c2 :: cs2) ('\r' :: acc) := by
          conv => lhs; unfold ParseSectionsIntent.splitLinesCharsAux
          split <;> rename_i heq
          · cases heq
          · cases heq
          · exfalso; exact hc2 (List.cons.inj (List.cons.inj heq).2).1
          · cases heq; rfl
        rw [hstep, ih ('\r' :: acc) hcs1]
        simp [List.reverse_cons, List.append_assoc]
    · rw [blind_splitLinesCharsAux_cons_ne c cs acc hc1 hcr, ih (c :: acc) hcs1]
      simp [List.reverse_cons, List.append_assoc]

theorem blind_linesChars_append_nl_no_cr (a b : String) (hcr : '\r' ∉ a.toList) :
    ParseSectionsIntent.linesChars (a ++ "\n" ++ b) =
      ParseSectionsIntent.linesChars a ++ ParseSectionsIntent.linesChars b := by
  unfold ParseSectionsIntent.linesChars
  have hlist : (a ++ "\n" ++ b).toList = a.toList ++ '\n' :: b.toList := by
    simp [String.toList_append, List.append_assoc]
  rw [hlist]
  suffices ∀ (xs acc : List Char), '\r' ∉ xs →
      ParseSectionsIntent.splitLinesCharsAux (xs ++ '\n' :: b.toList) acc =
        ParseSectionsIntent.splitLinesCharsAux xs acc ++
          ParseSectionsIntent.splitLinesCharsAux b.toList [] from
    this a.toList [] hcr
  intro xs
  induction xs with
  | nil =>
    intro acc _
    simp [ParseSectionsIntent.splitLinesCharsAux]
  | cons c cs ih =>
    intro acc hcr'
    have hc2 : c ≠ '\r' := fun h => hcr' (h ▸ List.mem_cons_self)
    have hcs2 : '\r' ∉ cs := fun hm => hcr' (List.mem_cons_of_mem _ hm)
    by_cases hnl : c = '\n'
    · subst hnl
      simp only [List.cons_append, ParseSectionsIntent.splitLinesCharsAux]
      rw [ih [] hcs2]
    · simp only [List.cons_append]
      rw [blind_splitLinesCharsAux_cons_ne c _ acc hnl hc2,
        blind_splitLinesCharsAux_cons_ne c _ acc hnl hc2]
      exact ih (c :: acc) hcs2

theorem blind_splitLinesCharsAux_ne_nil (cs acc : List Char) :
    ParseSectionsIntent.splitLinesCharsAux cs acc ≠ [] := by
  induction cs generalizing acc with
  | nil => simp [ParseSectionsIntent.splitLinesCharsAux]
  | cons c rest ih =>
    by_cases hnl : c = '\n'
    · subst hnl; simp [ParseSectionsIntent.splitLinesCharsAux]
    · by_cases hcr : c = '\r'
      · subst hcr
        cases rest with
        | nil => simp [ParseSectionsIntent.splitLinesCharsAux]
        | cons c2 rest2 =>
          by_cases h2 : c2 = '\n'
          · subst h2; simp [ParseSectionsIntent.splitLinesCharsAux]
          · have hstep : ParseSectionsIntent.splitLinesCharsAux ('\r' :: c2 :: rest2) acc =
                ParseSectionsIntent.splitLinesCharsAux (c2 :: rest2) ('\r' :: acc) := by
              conv => lhs; unfold ParseSectionsIntent.splitLinesCharsAux
              split <;> rename_i heq
              · cases heq
              · cases heq
              · exfalso; exact h2 (List.cons.inj (List.cons.inj heq).2).1
              · cases heq; rfl
            rw [hstep]
            exact ih ('\r' :: acc)
      · rw [blind_splitLinesCharsAux_cons_ne c rest acc hnl hcr]
        exact ih (c :: acc)

theorem blind_joinCharLines_cons_ne_nil (l : List Char) {ls : List (List Char)} (hne : ls ≠ []) :
    blindJoinCharLines (l :: ls) = String.ofList l ++ "\n" ++ blindJoinCharLines ls := by
  cases ls with
  | nil => exact absurd rfl hne
  | cons _ _ => rfl

theorem blind_joinCharLines_linesChars_no_cr (s : String) (hcr : '\r' ∉ s.toList) :
    blindJoinCharLines (ParseSectionsIntent.linesChars s) = s := by
  suffices ∀ (xs acc : List Char), '\r' ∉ xs →
      blindJoinCharLines (ParseSectionsIntent.splitLinesCharsAux xs acc) =
        String.ofList (acc.reverse ++ xs) by
    simpa [ParseSectionsIntent.linesChars, String.ofList_toList] using this s.toList [] hcr
  intro xs
  induction xs with
  | nil =>
    intro acc _
    simp [ParseSectionsIntent.splitLinesCharsAux, blindJoinCharLines]
  | cons c cs ih =>
    intro acc hcr'
    have hc2 : c ≠ '\r' := fun h => hcr' (h ▸ List.mem_cons_self)
    have hcs2 : '\r' ∉ cs := fun hm => hcr' (List.mem_cons_of_mem _ hm)
    by_cases hnl : c = '\n'
    · subst hnl
      simp only [ParseSectionsIntent.splitLinesCharsAux]
      rw [blind_joinCharLines_cons_ne_nil _ (blind_splitLinesCharsAux_ne_nil cs []),
        ih [] hcs2]
      simp only [List.reverse_nil, List.nil_append]
      rw [← String.ofList_toList (s := String.ofList acc.reverse ++ "\n" ++ String.ofList cs)]
      simp [String.toList_append, String.toList_ofList, List.append_assoc]
    · rw [blind_splitLinesCharsAux_cons_ne c cs acc hnl hc2, ih (c :: acc) hcs2]
      simp [List.reverse_cons, List.append_assoc]

theorem blind_bodyLinesAppearInInput_of_subset (input : String) (ls : List (List Char))
    (hsub : ∀ l ∈ ls, l ∈ ParseSectionsIntent.linesChars input) :
    ParseSectionsIntent.bodyLinesAppearInInput input (blindJoinCharLines ls) := by
  induction ls with
  | nil =>
    intro line hline hne
    simp [blindJoinCharLines, ParseSectionsIntent.linesChars,
      ParseSectionsIntent.splitLinesCharsAux] at hline
    subst hline
    exact absurd rfl hne
  | cons l rest ih =>
    have hlIn : l ∈ ParseSectionsIntent.linesChars input := hsub l List.mem_cons_self
    have hlNoNl : '\n' ∉ l := blind_linesChars_no_nl input l hlIn
    cases rest with
    | nil =>
      intro line hline _
      simp only [blindJoinCharLines, ParseSectionsIntent.linesChars, String.toList_ofList] at hline
      rw [blind_splitLinesCharsAux_no_nl_eq l [] hlNoNl] at hline
      simp only [List.reverse_nil, List.nil_append, List.mem_singleton] at hline
      rw [hline]
      exact ⟨l, hlIn, rfl⟩
    | cons l2 rest2 =>
      intro line hline hne
      have hlist : (blindJoinCharLines (l :: l2 :: rest2)).toList =
          l ++ '\n' :: (blindJoinCharLines (l2 :: rest2)).toList := by
        simp [blindJoinCharLines, String.toList_append, String.toList_ofList, List.append_assoc]
      unfold ParseSectionsIntent.linesChars at hline
      rw [hlist] at hline
      obtain ⟨tr, hsp, htr⟩ := blind_splitLinesCharsAux_append_nl_any l
        (blindJoinCharLines (l2 :: rest2)).toList [] hlNoNl
      rw [hsp, List.mem_cons] at hline
      rcases hline with rfl | htail
      · exact ⟨l, hlIn, by simpa using htr.symm⟩
      · exact ih (fun x hx => hsub x (List.mem_cons_of_mem _ hx)) line htail hne

theorem blind_scanFenceLines_append (st : ParseSectionsIntent.FenceScanState)
    (xs ys : List (List Char)) :
    ParseSectionsIntent.scanFenceLines st (xs ++ ys) =
      ParseSectionsIntent.scanFenceLines (ParseSectionsIntent.scanFenceLines st xs) ys := by
  induction xs generalizing st with
  | nil => rfl
  | cons x rest ih =>
    simp [ParseSectionsIntent.scanFenceLines, ih]

theorem blind_annotateFenceLines_append (st : ParseSectionsIntent.FenceScanState)
    (xs ys : List (List Char)) :
    ParseSectionsIntent.annotateFenceLines st (xs ++ ys) =
      ParseSectionsIntent.annotateFenceLines st xs ++
        ParseSectionsIntent.annotateFenceLines (ParseSectionsIntent.scanFenceLines st xs) ys := by
  induction xs generalizing st with
  | nil => rfl
  | cons x rest ih =>
    simp [ParseSectionsIntent.annotateFenceLines, ParseSectionsIntent.scanFenceLines, ih]

theorem blind_annotateFenceLines_map_snd (st : ParseSectionsIntent.FenceScanState)
    (xs : List (List Char)) :
    (ParseSectionsIntent.annotateFenceLines st xs).map Prod.snd = xs := by
  induction xs generalizing st with
  | nil => rfl
  | cons x rest ih =>
    simp [ParseSectionsIntent.annotateFenceLines, ih]

theorem blind_groupSectionsAux_hdr_mem (cur : Option (List Char × List (List Char)))
    (ann : List (ParseSectionsIntent.FenceScanState × List Char))
    (hcur : ∀ hdr rb, cur = some (hdr, rb) → (blindHeadingTitleChars? hdr).isSome = true) :
    ∀ p ∈ blindGroupSectionsAux cur ann,
      (p.1 ∈ (match cur with | none => [] | some (h, _) => [h]) ∨
        (.outside, p.1) ∈ ann) ∧
      (blindHeadingTitleChars? p.1).isSome = true ∧
      ∀ l ∈ p.2, l ∈ (match cur with | none => [] | some (_, rb) => rb) ∨
        ∃ st, (st, l) ∈ ann := by
  induction ann generalizing cur with
  | nil =>
    intro p hp
    cases cur with
    | none => simp [blindGroupSectionsAux] at hp
    | some c =>
      cases c with
      | mk hdr rb =>
        simp only [blindGroupSectionsAux, List.mem_singleton] at hp
        subst hp
        exact ⟨Or.inl List.mem_cons_self, hcur hdr rb rfl,
          fun l hl => Or.inl (List.mem_reverse.mp hl)⟩
  | cons pair rest ih =>
    cases pair with
    | mk st cs =>
      cases st with
      | outside =>
        cases ht : blindHeadingTitleChars? cs with
        | some title =>
          intro p hp
          simp only [blindGroupSectionsAux, ht, List.mem_append] at hp
          rcases hp with hdone | hrest
          · cases cur with
            | none => simp at hdone
            | some c =>
              cases c with
              | mk hdr rb =>
                simp only [List.mem_singleton] at hdone
                subst hdone
                exact ⟨Or.inl List.mem_cons_self, hcur hdr rb rfl,
                  fun l hl => Or.inl (List.mem_reverse.mp hl)⟩
          · obtain ⟨h1, h2, h3⟩ := ih (some (cs, [])) (fun _ _ heq => by cases heq; simp [ht]) p hrest
            refine ⟨?_, h2, ?_⟩
            · rcases h1 with hcs | hmem
              · simp only [List.mem_singleton] at hcs
                subst hcs
                exact Or.inr List.mem_cons_self
              · exact Or.inr (List.mem_cons_of_mem _ hmem)
            · intro l hl
              rcases h3 l hl with hnil | ⟨st', hmem⟩
              · cases hnil
              · exact Or.inr ⟨st', List.mem_cons_of_mem _ hmem⟩
        | none =>
          intro p hp
          simp only [blindGroupSectionsAux, ht] at hp
          have hcur' : ∀ hdr rb, (cur.map fun x => (x.1, cs :: x.2)) = some (hdr, rb) →
              (blindHeadingTitleChars? hdr).isSome = true := by
            intro hdr rb heq
            cases cur with
            | none => simp at heq
            | some c =>
              cases c with
              | mk h0 rb0 =>
                simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq] at heq
                exact heq.1 ▸ hcur h0 rb0 rfl
          obtain ⟨h1, h2, h3⟩ := ih _ hcur' p hp
          refine ⟨?_, h2, ?_⟩
          · rcases h1 with hcurMem | hrestMem
            · cases cur with
              | none => simp at hcurMem
              | some c => exact Or.inl (by simpa using hcurMem)
            · exact Or.inr (List.mem_cons_of_mem _ hrestMem)
          · intro l hl
            rcases h3 l hl with hcurL | ⟨st', hrestL⟩
            · cases cur with
              | none => simp at hcurL
              | some c =>
                simp only [Option.map_some, List.mem_cons] at hcurL
                rcases hcurL with rfl | hcL
                · exact Or.inr ⟨.outside, List.mem_cons_self⟩
                · exact Or.inl hcL
            · exact Or.inr ⟨st', List.mem_cons_of_mem _ hrestL⟩
      | inside =>
        intro p hp
        simp only [blindGroupSectionsAux] at hp
        have hcur' : ∀ hdr rb, (cur.map fun x => (x.1, cs :: x.2)) = some (hdr, rb) →
            (blindHeadingTitleChars? hdr).isSome = true := by
          intro hdr rb heq
          cases cur with
          | none => simp at heq
          | some c =>
            cases c with
            | mk h0 rb0 =>
              simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq] at heq
              exact heq.1 ▸ hcur h0 rb0 rfl
        obtain ⟨h1, h2, h3⟩ := ih _ hcur' p hp
        refine ⟨?_, h2, ?_⟩
        · rcases h1 with hcurMem | hrestMem
          · cases cur with
            | none => simp at hcurMem
            | some c => exact Or.inl (by simpa using hcurMem)
          · exact Or.inr (List.mem_cons_of_mem _ hrestMem)
        · intro l hl
          rcases h3 l hl with hcurL | ⟨st', hrestL⟩
          · cases cur with
            | none => simp at hcurL
            | some c =>
              simp only [Option.map_some, List.mem_cons] at hcurL
              rcases hcurL with rfl | hcL
              · exact Or.inr ⟨.inside, List.mem_cons_self⟩
              · exact Or.inl hcL
          · exact Or.inr ⟨st', List.mem_cons_of_mem _ hrestL⟩
      | ambiguous =>
        intro p hp
        simp only [blindGroupSectionsAux] at hp
        have hcur' : ∀ hdr rb, (cur.map fun x => (x.1, cs :: x.2)) = some (hdr, rb) →
            (blindHeadingTitleChars? hdr).isSome = true := by
          intro hdr rb heq
          cases cur with
          | none => simp at heq
          | some c =>
            cases c with
            | mk h0 rb0 =>
              simp only [Option.map_some, Option.some.injEq, Prod.mk.injEq] at heq
              exact heq.1 ▸ hcur h0 rb0 rfl
        obtain ⟨h1, h2, h3⟩ := ih _ hcur' p hp
        refine ⟨?_, h2, ?_⟩
        · rcases h1 with hcurMem | hrestMem
          · cases cur with
            | none => simp at hcurMem
            | some c => exact Or.inl (by simpa using hcurMem)
          · exact Or.inr (List.mem_cons_of_mem _ hrestMem)
        · intro l hl
          rcases h3 l hl with hcurL | ⟨st', hrestL⟩
          · cases cur with
            | none => simp at hcurL
            | some c =>
              simp only [Option.map_some, List.mem_cons] at hcurL
              rcases hcurL with rfl | hcL
              · exact Or.inr ⟨.ambiguous, List.mem_cons_self⟩
              · exact Or.inl hcL
          · exact Or.inr ⟨st', List.mem_cons_of_mem _ hrestL⟩

theorem blind_groupSectionsAux_headers_eq (cur : Option (List Char × List (List Char)))
    (ann : List (ParseSectionsIntent.FenceScanState × List Char)) :
    (blindGroupSectionsAux cur ann).map Prod.fst =
      (match cur with | none => [] | some (h, _) => [h]) ++
      ann.filterMap fun p =>
        match p.1, blindHeadingTitleChars? p.2 with
        | .outside, some _ => some p.2
        | _, _ => none := by
  induction ann generalizing cur with
  | nil =>
    cases cur <;> simp [blindGroupSectionsAux]
  | cons pair rest ih =>
    cases pair with
    | mk st cs =>
      cases st with
      | outside =>
        cases ht : blindHeadingTitleChars? cs with
        | some title =>
          simp only [blindGroupSectionsAux, ht, List.map_append, List.filterMap_cons]
          rw [ih (some (cs, []))]
          cases cur <;> simp
        | none =>
          simp only [blindGroupSectionsAux, ht, List.filterMap_cons]
          rw [ih _]
          cases cur <;> simp
      | inside =>
        simp only [blindGroupSectionsAux, List.filterMap_cons]
        rw [ih _]
        cases cur <;> simp
      | ambiguous =>
        simp only [blindGroupSectionsAux, List.filterMap_cons]
        rw [ih _]
        cases cur <;> simp

theorem blind_groupSectionsAux_no_heading_none
    (ax ay : List (ParseSectionsIntent.FenceScanState × List Char))
    (hno : ∀ p ∈ ax, p.1 = .outside → blindHeadingTitleChars? p.2 = none) :
    blindGroupSectionsAux none (ax ++ ay) = blindGroupSectionsAux none ay := by
  induction ax with
  | nil => rfl
  | cons pair rest ih =>
    have hrest : ∀ q ∈ rest, q.1 = .outside → blindHeadingTitleChars? q.2 = none :=
      fun q hq => hno q (List.mem_cons_of_mem _ hq)
    cases pair with
    | mk st cs =>
      cases st with
      | outside =>
        have hh := hno (.outside, cs) List.mem_cons_self rfl
        simp [List.cons_append, blindGroupSectionsAux, hh, ih hrest]
      | inside =>
        simp [List.cons_append, blindGroupSectionsAux, ih hrest]
      | ambiguous =>
        simp [List.cons_append, blindGroupSectionsAux, ih hrest]

theorem blind_groupSectionsAux_no_heading_some (hdr : List Char) (revBody : List (List Char))
    (ax ay : List (ParseSectionsIntent.FenceScanState × List Char))
    (hno : ∀ p ∈ ax, p.1 = .outside → blindHeadingTitleChars? p.2 = none) :
    blindGroupSectionsAux (some (hdr, revBody)) (ax ++ ay) =
      blindGroupSectionsAux (some (hdr, (ax.map Prod.snd).reverse ++ revBody)) ay := by
  induction ax generalizing revBody with
  | nil => simp
  | cons pair rest ih =>
    have hrest : ∀ q ∈ rest, q.1 = .outside → blindHeadingTitleChars? q.2 = none :=
      fun q hq => hno q (List.mem_cons_of_mem _ hq)
    cases pair with
    | mk st cs =>
      cases st with
      | outside =>
        have hh := hno (.outside, cs) List.mem_cons_self rfl
        simp only [List.cons_append, blindGroupSectionsAux, hh, Option.map_some, List.map_cons,
          List.reverse_cons, List.append_assoc]
        exact ih (cs :: revBody) hrest
      | inside =>
        simp only [List.cons_append, blindGroupSectionsAux, Option.map_some, List.map_cons,
          List.reverse_cons, List.append_assoc]
        exact ih (cs :: revBody) hrest
      | ambiguous =>
        simp only [List.cons_append, blindGroupSectionsAux, Option.map_some, List.map_cons,
          List.reverse_cons, List.append_assoc]
        exact ih (cs :: revBody) hrest

theorem trimChars_eq_nil_iff (cs : List Char) :
    ParseSectionsIntent.trimChars cs = [] ↔
      ∀ c ∈ cs, ParseSectionsIntent.isWhitespaceChar c = true := by
  unfold ParseSectionsIntent.trimChars
  constructor
  · intro h c hc
    have hrev : (List.dropWhile ParseSectionsIntent.isWhitespaceChar cs).reverse.dropWhile
        ParseSectionsIntent.isWhitespaceChar = [] := by
      have := congrArg List.reverse h
      simpa using this
    have hallRev := my_dropWhile_eq_nil_iff.mp hrev
    exact Classical.byContradiction fun hne => by
      have hneF : ParseSectionsIntent.isWhitespaceChar c = false := Bool.eq_false_iff.mpr hne
      have hmem := my_mem_dropWhile_of_not_pred (p := ParseSectionsIntent.isWhitespaceChar) hc hneF
      have hws := hallRev c (List.mem_reverse.mpr hmem)
      rw [hneF] at hws
      cases hws
  · intro hall
    have hnil : cs.dropWhile ParseSectionsIntent.isWhitespaceChar = [] :=
      my_dropWhile_eq_nil_iff.mpr hall
    simp [hnil]

theorem blindJoinCharLines_trim_nil_iff (ls : List (List Char)) :
    ParseSectionsIntent.trimChars (blindJoinCharLines ls).toList = [] ↔
      ∀ l ∈ ls, ParseSectionsIntent.trimChars l = [] := by
  rw [trimChars_eq_nil_iff]
  induction ls with
  | nil => simp [blindJoinCharLines]
  | cons l rest ih =>
    cases rest with
    | nil =>
      simp [blindJoinCharLines, String.toList_ofList, trimChars_eq_nil_iff]
    | cons l2 rest2 =>
      have hlist : (blindJoinCharLines (l :: l2 :: rest2)).toList =
          l ++ '\n' :: (blindJoinCharLines (l2 :: rest2)).toList := by
        simp [blindJoinCharLines, String.toList_append, String.toList_ofList, List.append_assoc]
      rw [hlist]
      constructor
      · intro hall x hx
        rcases List.mem_cons.mp hx with rfl | hx'
        · rw [trimChars_eq_nil_iff]
          exact fun c hc => hall c (List.mem_append_left _ hc)
        · exact ih.mp (fun c hc => hall c (List.mem_append_right _ (List.mem_cons_of_mem _ hc))) x hx'
      · intro hall c hc
        rcases List.mem_append.mp hc with h1 | h2
        · exact (trimChars_eq_nil_iff l).mp (hall l List.mem_cons_self) c h1
        · rcases List.mem_cons.mp h2 with rfl | h3
          · decide
          · exact ih.mpr (fun x hx => hall x (List.mem_cons_of_mem _ hx)) c h3

theorem stripAllTrailingCR_eq_self {cs : List Char} (h : '\r' ∉ cs) :
    stripAllTrailingCR cs = cs := by
  unfold stripAllTrailingCR
  cases hrev : cs.reverse with
  | nil =>
    have : cs = [] := by simpa using congrArg List.reverse hrev
    subst this; rfl
  | cons d ds =>
    have hd : d ≠ '\r' := by
      intro heq
      subst heq
      have hmem : '\r' ∈ cs.reverse := hrev ▸ List.mem_cons_self
      exact h (List.mem_reverse.mp hmem)
    have hdw : List.dropWhile (fun c => c == '\r') (d :: ds) = d :: ds := by
      simp [beq_eq_false_iff_ne.mpr hd]
    rw [hdw, ← hrev, List.reverse_reverse]

theorem stripAllTrailingCR_dropOneCR (cs : List Char) :
    stripAllTrailingCR (match cs.reverse with | '\r' :: rest => rest.reverse | _ => cs) =
      stripAllTrailingCR cs := by
  unfold stripAllTrailingCR
  cases hrev : cs.reverse with
  | nil => simp [hrev]
  | cons d ds =>
    by_cases hd : d = '\r'
    · subst hd
      simp
    · simp [hd, hrev]

theorem stripAllTrailingCR_startsWithHash {cs : List Char} {title : String}
    (h : blindHeadingTitleChars? cs = some title) :
    ParseSectionsIntent.startsWithHashAfterSpaces cs = true := by
  unfold blindHeadingTitleChars? at h
  cases hst : stripAllTrailingCR cs with
  | nil => simp [hst] at h
  | cons c1 r1 =>
    cases r1 with
    | nil => simp [hst] at h
    | cons c2 r2 =>
      cases r2 with
      | nil => simp [hst] at h
      | cons c3 r3 =>
        by_cases h1 : c1 = '#'
        · subst h1
          have hpre : cs = stripAllTrailingCR cs ++
              (cs.reverse.takeWhile (fun c => c == '\r')).reverse := by
            unfold stripAllTrailingCR
            rw [← List.reverse_append, List.takeWhile_append_dropWhile, List.reverse_reverse]
          rw [hpre, hst]
          rfl
        · unfold blindHeadingTitleChars? at *
          simp [hst, h1] at h

theorem blindHeadingTitleChars_no_fence {cs : List Char} {title : String}
    (h : blindHeadingTitleChars? cs = some title) :
    ParseSectionsIntent.isTildeFenceLine cs = false ∧
    ParseSectionsIntent.isBacktickFencePrefix cs = false ∧
    ParseSectionsIntent.isExactThreeBacktickOpen cs = false := by
  have hpre : cs = stripAllTrailingCR cs ++
      (cs.reverse.takeWhile (fun c => c == '\r')).reverse := by
    unfold stripAllTrailingCR
    rw [← List.reverse_append, List.takeWhile_append_dropWhile, List.reverse_reverse]
  unfold blindHeadingTitleChars? at h
  cases hst : stripAllTrailingCR cs with
  | nil => simp [hst] at h
  | cons c1 r1 =>
    cases r1 with
    | nil => simp [hst] at h
    | cons c2 r2 =>
      cases r2 with
      | nil => simp [hst] at h
      | cons c3 r3 =>
        by_cases h1 : c1 = '#'
        · subst h1
          rw [hpre, hst]
          refine ⟨?_, ?_, ?_⟩ <;>
            simp [ParseSectionsIntent.isTildeFenceLine, ParseSectionsIntent.isBacktickFencePrefix,
              ParseSectionsIntent.isExactThreeBacktickOpen,
              ParseSectionsIntent.stripLeadingHorizontalSpace,
              ParseSectionsIntent.isHorizontalSpace]
        · simp [hst, h1] at h

theorem blind_canonical_recognizesHeading (title : String) (k : SectionKind)
    (hk : parseSectionKind? title = some k) :
    ParseSectionsIntent.recognizesHeading blindParseSectionsModel ("## " ++ title) k := by
  have hTitleProps : '\n' ∉ title.toList ∧ '\r' ∉ title.toList ∧
      ParseSectionsIntent.trimChars title.toList ≠ [] := by
    unfold parseSectionKind? at hk
    split at hk <;> (try cases hk) <;> decide
  refine ⟨⟨2, by decide, by decide, ?_, ?_, ?_, ?_⟩, ?_⟩
  · simp [String.toList_append, hTitleProps.1]
  · simp [String.toList_append, hTitleProps.2.1]
  · simp [String.toList_append]
  · simp [String.toList_append, hTitleProps.2.2]
  · intro body hbody
    rcases hbody with ⟨hbnl, hbcr, hbne, hbnh, hbnf⟩
    have hlines : ParseSectionsIntent.linesChars (("## " ++ title) ++ "\n" ++ body) =
        [("## " ++ title).toList, body.toList] := by
      rw [blind_linesChars_append_nl_no_cr ("## " ++ title) body (by simp [String.toList_append, hTitleProps.2.1])]
      unfold ParseSectionsIntent.linesChars
      rw [blind_splitLinesCharsAux_no_nl_cr _ [] (by simp [String.toList_append, hTitleProps.1])
        (by simp [String.toList_append, hTitleProps.2.1]),
        blind_splitLinesCharsAux_no_nl_cr _ [] hbnl hbcr]
      simp
    have hnoFenceH : ParseSectionsIntent.stepFenceState .outside ("## " ++ title).toList = .outside := by
      simp [ParseSectionsIntent.stepFenceState, ParseSectionsIntent.isTildeFenceLine,
        ParseSectionsIntent.isBacktickFencePrefix, ParseSectionsIntent.isExactThreeBacktickOpen,
        ParseSectionsIntent.stripLeadingHorizontalSpace, String.toList_append,
        ParseSectionsIntent.isHorizontalSpace]
    have hnoFenceB : ParseSectionsIntent.stepFenceState .outside body.toList = .outside := by
      simp only [ParseSectionsIntent.isAnyFenceMarkerLine, Bool.or_eq_false_iff] at hbnf
      have hopenF : ParseSectionsIntent.isExactThreeBacktickOpen body.toList = false := by
        cases hb : body.toList with
        | nil => rfl
        | cons c1 r1 =>
          cases r1 with
          | nil => unfold ParseSectionsIntent.isExactThreeBacktickOpen; split <;> simp_all
          | cons c2 r2 =>
            cases r2 with
            | nil => unfold ParseSectionsIntent.isExactThreeBacktickOpen; split <;> simp_all
            | cons c3 r3 =>
              by_cases h1 : c1 = '`' ∧ c2 = '`' ∧ c3 = '`'
              · rcases h1 with ⟨rfl, rfl, rfl⟩
                have hbp : ParseSectionsIntent.isBacktickFencePrefix ('`' :: '`' :: '`' :: r3) = true := by
                  simp [ParseSectionsIntent.isBacktickFencePrefix,
                    ParseSectionsIntent.stripLeadingHorizontalSpace, ParseSectionsIntent.isHorizontalSpace]
                rw [hb, hbp] at hbnf
                cases hbnf.1
              · unfold ParseSectionsIntent.isExactThreeBacktickOpen
                split <;> rename_i heq
                · exfalso
                  have := List.cons.inj heq
                  have := List.cons.inj this.2
                  have := List.cons.inj this.2
                  exact h1 ⟨(List.cons.inj heq).1, (List.cons.inj (List.cons.inj heq).2).1, this.1⟩
                · rfl
      simp [ParseSectionsIntent.stepFenceState, hbnf.1, hbnf.2, hopenF]
    have hfs : ParseSectionsIntent.fenceStateOf (("## " ++ title) ++ "\n" ++ body) = .outside := by
      unfold ParseSectionsIntent.fenceStateOf
      rw [hlines, ParseSectionsIntent.scanFenceLines, hnoFenceH, ParseSectionsIntent.scanFenceLines,
        hnoFenceB, ParseSectionsIntent.scanFenceLines]
    have hann : ParseSectionsIntent.annotateFenceLines .outside
        (ParseSectionsIntent.linesChars (("## " ++ title) ++ "\n" ++ body)) =
        [(.outside, ("## " ++ title).toList), (.outside, body.toList)] := by
      rw [hlines, ParseSectionsIntent.annotateFenceLines, hnoFenceH,
        ParseSectionsIntent.annotateFenceLines, ParseSectionsIntent.annotateFenceLines]
    have hht : blindHeadingTitleChars? ("## " ++ title).toList = some title := by
      unfold blindHeadingTitleChars?
      rw [stripAllTrailingCR_eq_self (by simp [String.toList_append, hTitleProps.2.1])]
      simp [String.toList_append, String.ofList_toList]
    have hhk : blindHeadingKind? ("## " ++ title).toList = some k := by
      unfold blindHeadingKind?
      rw [hht]
      exact hk
    have hbht : blindHeadingTitleChars? body.toList = none := by
      cases hh : blindHeadingTitleChars? body.toList with
      | none => rfl
      | some t =>
        exfalso
        have hsh := stripAllTrailingCR_startsWithHash hh
        rw [hbnh] at hsh
        cases hsh
    have hchunks : blindGroupSectionsAux none
        [(.outside, ("## " ++ title).toList), (.outside, body.toList)] =
        [(("## " ++ title).toList, [body.toList])] := by
      simp only [blindGroupSectionsAux, hht, hbht, List.nil_append, Option.map_some,
        List.reverse_cons, List.reverse_nil]
    have htrimNe : (ParseSectionsIntent.trimChars body.toList).isEmpty = false :=
      List.isEmpty_eq_false_iff.mpr hbne
    refine ⟨body, ?_, rfl⟩
    unfold blindParseSectionsModel
    simp only [hfs, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, hann, hchunks, hhk,
      Option.isNone_some, List.find?_cons_of_neg, List.find?_nil, Option.map_some,
      List.filterMap_cons, List.filterMap_nil, List.map_cons, List.map_nil, List.count_cons_self,
      List.count_nil, Nat.zero_add, show ¬ (1 ≥ 2) by decide, decide_false, not_false_eq_true,
      blindJoinCharLines, String.ofList_toList, htrimNe]

theorem blind_lineRecognizedAs_iff {cs : List Char} (hnl : '\n' ∉ cs) (k : SectionKind) :
    ParseSectionsIntent.lineRecognizedAs blindParseSectionsModel cs k ↔
      blindHeadingKind? cs = some k := by
  constructor
  · rintro ⟨_, h, hcs, hbody⟩
    have hx : ParseSectionsIntent.isPlainBodyLine "x" := by
      unfold ParseSectionsIntent.isPlainBodyLine
      decide
    obtain ⟨outBody, hok, _⟩ := hbody "x" hx
    unfold blindParseSectionsModel at hok
    by_cases hfs : ParseSectionsIntent.fenceStateOf (h ++ "\n" ++ "x") = .outside
    · have hfsB : (ParseSectionsIntent.fenceStateOf (h ++ "\n" ++ "x") != .outside) = false := by
        simp [hfs]
      simp only [hfsB, Bool.false_eq_true, ↓reduceIte] at hok
      have hlist : (h ++ "\n" ++ "x").toList = cs ++ '\n' :: ['x'] := by
        simp [String.toList_append, hcs]
      obtain ⟨l0, hsp, htr⟩ := blind_splitLinesCharsAux_append_nl_any cs ['x'] [] (by simpa using hnl)
      have hlines : ParseSectionsIntent.linesChars (h ++ "\n" ++ "x") = [l0, ['x']] := by
        unfold ParseSectionsIntent.linesChars
        rw [hlist, hsp]
        rfl
      have hstripEq : stripAllTrailingCR l0 = stripAllTrailingCR cs := by
        have hcrCheck : l0 = cs ∨ (∃ pre, cs = pre ++ ['\r'] ∧ l0 = pre) := by
          clear hok hfs hfsB hlines hbody htr
          suffices ∀ (xs acc : List Char), '\n' ∉ xs →
              (ParseSectionsIntent.splitLinesCharsAux (xs ++ '\n' :: ['x']) acc).head? =
                some (acc.reverse ++ xs) ∨
              ∃ pre, xs = pre ++ ['\r'] ∧
                (ParseSectionsIntent.splitLinesCharsAux (xs ++ '\n' :: ['x']) acc).head? =
                  some (acc.reverse ++ pre) by
            have := this cs [] hnl
            rw [hsp] at this
            simp only [List.head?_cons, Option.some.injEq, List.reverse_nil, List.nil_append] at this
            rcases this with h1 | ⟨pre, h2, h3⟩
            · exact Or.inl h1
            · exact Or.inr ⟨pre, h2, h3⟩
          intro xs
          induction xs with
          | nil => intro acc _; exact Or.inl (by simp [ParseSectionsIntent.splitLinesCharsAux])
          | cons c rest ih =>
            intro acc hnl'
            have hc1 : c ≠ '\n' := fun heq => hnl' (heq ▸ List.mem_cons_self)
            have hr1 : '\n' ∉ rest := fun hm => hnl' (List.mem_cons_of_mem _ hm)
            by_cases hcr : c = '\r'
            · subst hcr
              cases rest with
              | nil =>
                exact Or.inr ⟨[], rfl, by simp [ParseSectionsIntent.splitLinesCharsAux]⟩
              | cons c2 rest2 =>
                have hc2 : c2 ≠ '\n' := fun heq => hr1 (heq ▸ List.mem_cons_self)
                have hstep : ParseSectionsIntent.splitLinesCharsAux ('\r' :: c2 :: (rest2 ++ '\n' :: ['x'])) acc =
                    ParseSectionsIntent.splitLinesCharsAux (c2 :: rest2 ++ '\n' :: ['x']) ('\r' :: acc) := by
                  conv => lhs; unfold ParseSectionsIntent.splitLinesCharsAux
                  split <;> rename_i heq
                  · cases heq
                  · cases heq
                  · exfalso; exact hc2 (List.cons.inj (List.cons.inj heq).2).1
                  · cases heq; rfl
                simp only [List.cons_append]
                rw [hstep]
                rcases ih ('\r' :: acc) hr1 with h1 | ⟨pre, h2, h3⟩
                · exact Or.inl (by simpa [List.reverse_cons, List.append_assoc] using h1)
                · exact Or.inr ⟨'\r' :: pre, by simp [h2],
                    by simpa [List.reverse_cons, List.append_assoc] using h3⟩
            · simp only [List.cons_append]
              rw [blind_splitLinesCharsAux_cons_ne c _ acc hc1 hcr]
              rcases ih (c :: acc) hr1 with h1 | ⟨pre, h2, h3⟩
              · exact Or.inl (by simpa [List.reverse_cons, List.append_assoc] using h1)
              · exact Or.inr ⟨c :: pre, by simp [h2],
                  by simpa [List.reverse_cons, List.append_assoc] using h3⟩
        rcases hcrCheck with rfl | ⟨pre, rfl, rfl⟩
        · rfl
        · unfold stripAllTrailingCR
          simp [List.reverse_append]
      have hhkEq : blindHeadingKind? l0 = blindHeadingKind? cs := by
        unfold blindHeadingKind? blindHeadingTitleChars?
        rw [hstripEq]
      have hann : ParseSectionsIntent.annotateFenceLines .outside
          (ParseSectionsIntent.linesChars (h ++ "\n" ++ "x")) =
          [(.outside, l0), (ParseSectionsIntent.stepFenceState .outside l0, ['x'])] := by
        simp [hlines, ParseSectionsIntent.annotateFenceLines]
      rw [hann] at hok
      have hxNoHead : blindHeadingTitleChars? ['x'] = none := by decide
      cases hht : blindHeadingTitleChars? l0 with
      | none =>
        have hchunks : blindGroupSectionsAux none
            [(.outside, l0), (ParseSectionsIntent.stepFenceState .outside l0, ['x'])] = [] := by
          cases ParseSectionsIntent.stepFenceState .outside l0 <;>
            simp [blindGroupSectionsAux, hht, hxNoHead]
        rw [hchunks] at hok
        simp at hok
      | some title =>
        have hchunks : blindGroupSectionsAux none
            [(.outside, l0), (ParseSectionsIntent.stepFenceState .outside l0, ['x'])] = [(l0, [['x']])] := by
          cases ParseSectionsIntent.stepFenceState .outside l0 <;>
            simp [blindGroupSectionsAux, hht, hxNoHead]
        rw [hchunks] at hok
        cases hkind : blindHeadingKind? l0 with
        | none => simp [hkind] at hok
        | some k' =>
          simp only [hkind, Option.isNone_some, List.find?_cons_of_neg, List.find?_nil,
            Option.map_some, List.filterMap_cons, List.filterMap_nil, List.map_cons, List.map_nil,
            List.count_cons_self, List.count_nil, Nat.zero_add,
            show ¬ (1 ≥ 2) by decide, decide_false, Bool.false_eq_true, not_false_eq_true,
            blindJoinCharLines, String.toList_ofList,
            show (ParseSectionsIntent.trimChars ['x']).isEmpty = false by decide,
            Except.ok.injEq, List.cons.injEq, Section.mk.injEq, and_true] at hok
          rw [← hhkEq, hkind, hok.1]
    · have hfsB : (ParseSectionsIntent.fenceStateOf (h ++ "\n" ++ "x") != .outside) = true := by
        simp [hfs]
      simp [hfsB] at hok
  · intro hhk
    unfold blindHeadingKind? at hhk
    cases hht : blindHeadingTitleChars? cs with
    | none => simp [hht] at hhk
    | some title =>
      simp only [hht, Option.bind_some] at hhk
      refine ⟨stripAllTrailingCR_startsWithHash hht, String.ofList cs, String.toList_ofList, ?_⟩
      intro body hbody
      have hcan := (blind_canonical_recognizesHeading title k hhk).2 body hbody
      obtain ⟨outBody, hcanOk, htrim⟩ := hcan
      have hcrStrip : stripAllTrailingCR cs = ("## " ++ title).toList := by
        unfold blindHeadingTitleChars? at hht
        cases hst : stripAllTrailingCR cs with
        | nil => simp [hst] at hht
        | cons c1 r1 =>
          cases r1 with
          | nil => simp [hst] at hht
          | cons c2 r2 =>
            cases r2 with
            | nil => simp [hst] at hht
            | cons c3 r3 =>
              by_cases h1 : c1 = '#'
              · subst h1
                by_cases h2 : c2 = '#'
                · subst h2
                  by_cases h3 : c3 = ' '
                  · subst h3
                    simp only [hst, Option.some.injEq] at hht
                    subst hht
                    simp [String.toList_append, String.toList_ofList]
                  · simp [hst, h3] at hht
                · simp [hst, h2] at hht
              · simp [hst, h1] at hht
      rcases hbody with ⟨hbnl, hbcr, hbne, hbnh, hbnf⟩
      have hlist : (String.ofList cs ++ "\n" ++ body).toList = cs ++ '\n' :: body.toList := by
        simp [String.toList_append, String.toList_ofList, List.append_assoc]
      obtain ⟨l0, hsp, _⟩ := blind_splitLinesCharsAux_append_nl_any cs body.toList [] hnl
      have hlines : ParseSectionsIntent.linesChars (String.ofList cs ++ "\n" ++ body) =
          [l0, body.toList] := by
        unfold ParseSectionsIntent.linesChars
        rw [hlist, hsp, blind_splitLinesCharsAux_no_nl_cr _ [] hbnl hbcr]
        simp
      have hstripEq : stripAllTrailingCR l0 = stripAllTrailingCR cs := by
        suffices ∀ (xs acc : List Char), '\n' ∉ xs →
            (ParseSectionsIntent.splitLinesCharsAux (xs ++ '\n' :: body.toList) acc).head? =
              some (acc.reverse ++ xs) ∨
            ∃ pre, xs = pre ++ ['\r'] ∧
              (ParseSectionsIntent.splitLinesCharsAux (xs ++ '\n' :: body.toList) acc).head? =
                some (acc.reverse ++ pre) by
          have := this cs [] hnl
          rw [hsp] at this
          simp only [List.head?_cons, Option.some.injEq, List.reverse_nil, List.nil_append] at this
          rcases this with h1 | ⟨pre, rfl, h2⟩
          · rw [h1]
          · rw [h2]; unfold stripAllTrailingCR; simp [List.reverse_append]
        intro xs
        induction xs with
        | nil => intro acc _; exact Or.inl (by simp [ParseSectionsIntent.splitLinesCharsAux])
        | cons c rest ih =>
          intro acc hnl'
          have hc1 : c ≠ '\n' := fun heq => hnl' (heq ▸ List.mem_cons_self)
          have hr1 : '\n' ∉ rest := fun hm => hnl' (List.mem_cons_of_mem _ hm)
          by_cases hcr : c = '\r'
          · subst hcr
            cases rest with
            | nil =>
              exact Or.inr ⟨[], rfl, by simp [ParseSectionsIntent.splitLinesCharsAux]⟩
            | cons c2 rest2 =>
              have hc2 : c2 ≠ '\n' := fun heq => hr1 (heq ▸ List.mem_cons_self)
              have hstep : ParseSectionsIntent.splitLinesCharsAux ('\r' :: c2 :: (rest2 ++ '\n' :: body.toList)) acc =
                  ParseSectionsIntent.splitLinesCharsAux (c2 :: rest2 ++ '\n' :: body.toList) ('\r' :: acc) := by
                conv => lhs; unfold ParseSectionsIntent.splitLinesCharsAux
                split <;> rename_i heq
                · cases heq
                · cases heq
                · exfalso; exact hc2 (List.cons.inj (List.cons.inj heq).2).1
                · cases heq; rfl
              simp only [List.cons_append]
              rw [hstep]
              rcases ih ('\r' :: acc) hr1 with h1 | ⟨pre, h2, h3⟩
              · exact Or.inl (by simpa [List.reverse_cons, List.append_assoc] using h1)
              · exact Or.inr ⟨'\r' :: pre, by simp [h2],
                  by simpa [List.reverse_cons, List.append_assoc] using h3⟩
          · simp only [List.cons_append]
            rw [blind_splitLinesCharsAux_cons_ne c _ acc hc1 hcr]
            rcases ih (c :: acc) hr1 with h1 | ⟨pre, h2, h3⟩
            · exact Or.inl (by simpa [List.reverse_cons, List.append_assoc] using h1)
            · exact Or.inr ⟨c :: pre, by simp [h2],
                by simpa [List.reverse_cons, List.append_assoc] using h3⟩
      have hhtL0 : blindHeadingTitleChars? l0 = some title := by
        unfold blindHeadingTitleChars?; rw [hstripEq]; exact hht
      have hhkL0 : blindHeadingKind? l0 = some k := by simp [blindHeadingKind?, hhtL0, hhk]
      have hnfL0 := blindHeadingTitleChars_no_fence hhtL0
      have hstepL0 : ParseSectionsIntent.stepFenceState .outside l0 = .outside := by
        simp [ParseSectionsIntent.stepFenceState, hnfL0.1, hnfL0.2.1, hnfL0.2.2]
      have hnoFenceB : ParseSectionsIntent.stepFenceState .outside body.toList = .outside := by
        simp only [ParseSectionsIntent.isAnyFenceMarkerLine, Bool.or_eq_false_iff] at hbnf
        have hopenF : ParseSectionsIntent.isExactThreeBacktickOpen body.toList = false := by
          cases hb : body.toList with
          | nil => rfl
          | cons c1 r1 =>
            cases r1 with
            | nil => unfold ParseSectionsIntent.isExactThreeBacktickOpen; split <;> simp_all
            | cons c2 r2 =>
              cases r2 with
              | nil => unfold ParseSectionsIntent.isExactThreeBacktickOpen; split <;> simp_all
              | cons c3 r3 =>
                by_cases h1 : c1 = '`' ∧ c2 = '`' ∧ c3 = '`'
                · rcases h1 with ⟨rfl, rfl, rfl⟩
                  have hbp : ParseSectionsIntent.isBacktickFencePrefix ('`' :: '`' :: '`' :: r3) = true := by
                    simp [ParseSectionsIntent.isBacktickFencePrefix,
                      ParseSectionsIntent.stripLeadingHorizontalSpace, ParseSectionsIntent.isHorizontalSpace]
                  rw [hb, hbp] at hbnf
                  cases hbnf.1
                · unfold ParseSectionsIntent.isExactThreeBacktickOpen
                  split <;> rename_i heq
                  · exfalso
                    have := List.cons.inj heq
                    have := List.cons.inj this.2
                    have := List.cons.inj this.2
                    exact h1 ⟨(List.cons.inj heq).1, (List.cons.inj (List.cons.inj heq).2).1, this.1⟩
                  · rfl
        simp [ParseSectionsIntent.stepFenceState, hbnf.1, hbnf.2, hopenF]
      have hfs : ParseSectionsIntent.fenceStateOf (String.ofList cs ++ "\n" ++ body) = .outside := by
        simp [ParseSectionsIntent.fenceStateOf, hlines, ParseSectionsIntent.scanFenceLines,
          hstepL0, hnoFenceB]
      have hann : ParseSectionsIntent.annotateFenceLines .outside
          (ParseSectionsIntent.linesChars (String.ofList cs ++ "\n" ++ body)) =
          [(.outside, l0), (.outside, body.toList)] := by
        simp [hlines, ParseSectionsIntent.annotateFenceLines, hstepL0]
      have hbht : blindHeadingTitleChars? body.toList = none := by
        cases hh : blindHeadingTitleChars? body.toList with
        | none => rfl
        | some t =>
          exfalso
          have hsh := stripAllTrailingCR_startsWithHash hh
          rw [hbnh] at hsh
          cases hsh
      have hchunks : blindGroupSectionsAux none [(.outside, l0), (.outside, body.toList)] =
          [(l0, [body.toList])] := by
        simp [blindGroupSectionsAux, hhtL0, hbht]
      have htrimNe : (ParseSectionsIntent.trimChars body.toList).isEmpty = false :=
        List.isEmpty_eq_false_iff.mpr hbne
      refine ⟨body, ?_, rfl⟩
      unfold blindParseSectionsModel
      simp only [hfs, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, hann, hchunks, hhkL0,
        Option.isNone_some, List.find?_cons_of_neg, List.find?_nil, Option.map_some,
        List.filterMap_cons, List.filterMap_nil, List.map_cons, List.map_nil, List.count_cons_self,
        List.count_nil, Nat.zero_add, show ¬ (1 ≥ 2) by decide, decide_false, not_false_eq_true,
        blindJoinCharLines, String.ofList_toList, htrimNe]

theorem blind_usesHeadingLevel_eq_two {lvl : Nat}
    (h : ParseSectionsIntent.usesHeadingLevel blindParseSectionsModel lvl) : lvl = 2 := by
  rcases h with ⟨hd, k, ⟨hge, hle, hnl, hcr, htake, hdrop⟩, hrec⟩
  have hlineRec : ParseSectionsIntent.lineRecognizedAs blindParseSectionsModel hd.toList k := by
    refine ⟨?_, hd, rfl, hrec.2⟩
    have hhd : hd.toList.take lvl = List.replicate lvl '#' := htake
    cases hcs : hd.toList with
    | nil =>
      rw [hcs] at hhd
      cases lvl with
      | zero => omega
      | succ m => simp at hhd
    | cons c rest =>
      rw [hcs] at hhd
      cases lvl with
      | zero => omega
      | succ m =>
        simp only [List.take_succ_cons, List.replicate_succ, List.cons.injEq] at hhd
        rcases hhd with ⟨rfl, _⟩
        simp [ParseSectionsIntent.startsWithHashAfterSpaces,
          ParseSectionsIntent.stripLeadingHorizontalSpace, ParseSectionsIntent.isHorizontalSpace]
  have hhk := (blind_lineRecognizedAs_iff hnl k).mp hlineRec
  unfold blindHeadingKind? blindHeadingTitleChars? at hhk
  rw [stripAllTrailingCR_eq_self hcr] at hhk
  cases hcs : hd.toList with
  | nil => simp [hcs] at hhk
  | cons c1 r1 =>
    cases r1 with
    | nil => simp [hcs] at hhk
    | cons c2 r2 =>
      cases r2 with
      | nil => simp [hcs] at hhk
      | cons c3 r3 =>
        by_cases h1 : c1 = '#'
        · subst h1
          by_cases h2 : c2 = '#'
          · subst h2
            by_cases h3 : c3 = ' '
            · subst h3
              rw [hcs] at htake hdrop
              match lvl with
              | 1 => simp at hdrop
              | 2 => rfl
              | 3 => simp at htake
              | 4 => simp at htake
              | 5 => simp at htake
              | 6 => simp at htake
              | n + 7 => omega
            · simp [hcs, h3] at hhk
          · simp [hcs, h2] at hhk
        · simp [hcs, h1] at hhk

theorem blind_groupSectionsAux_some_head (hdr : List Char) (rb : List (List Char))
    (rest : List (ParseSectionsIntent.FenceScanState × List Char)) :
    ∃ bodyLines tail,
      blindGroupSectionsAux (some (hdr, rb)) rest = (hdr, bodyLines) :: tail ∧
      ((∀ l ∈ bodyLines, ParseSectionsIntent.trimChars l = []) →
        ParseSectionsIntent.blankUntilNextHeadingOrEnd rest) := by
  induction rest generalizing rb with
  | nil =>
    exact ⟨rb.reverse, [], rfl, fun _ => trivial⟩
  | cons pair rest' ih =>
    cases pair with
    | mk st cs =>
      cases st with
      | outside =>
        cases ht : blindHeadingTitleChars? cs with
        | some title =>
          refine ⟨rb.reverse, blindGroupSectionsAux (some (cs, [])) rest', ?_, fun _ => ?_⟩
          · simp [blindGroupSectionsAux, ht]
          · exact Or.inl (by
              simp [ParseSectionsIntent.isHeadingOutsideFence,
                stripAllTrailingCR_startsWithHash ht])
        | none =>
          obtain ⟨bl, tl, hgrp, hblank⟩ := ih (cs :: rb)
          have hmemCs : cs ∈ bl := by
            clear hblank
            suffices ∀ (r1 r2 : List (List Char)) (xs : List (ParseSectionsIntent.FenceScanState × List Char)),
                ∀ b t, blindGroupSectionsAux (some (hdr, r1)) xs = (hdr, b) :: t →
                  ∀ x ∈ r1, x ∈ b from
              this (cs :: rb) rb rest' bl tl hgrp cs List.mem_cons_self
            intro r1 _ xs
            induction xs generalizing r1 with
            | nil =>
              intro b t h x hx
              simp only [blindGroupSectionsAux, List.cons.injEq, Prod.mk.injEq] at h
              rw [← h.1.2]
              exact List.mem_reverse.mpr hx
            | cons pr xs' ihx =>
              intro b t h x hx
              cases pr with
              | mk st' cs' =>
                cases st' with
                | outside =>
                  cases ht' : blindHeadingTitleChars? cs' with
                  | some _ =>
                    simp only [blindGroupSectionsAux, ht', List.singleton_append, List.cons.injEq,
                      Prod.mk.injEq] at h
                    rw [← h.1.2]
                    exact List.mem_reverse.mpr hx
                  | none =>
                    simp only [blindGroupSectionsAux, ht', Option.map_some] at h
                    exact ihx (cs' :: r1) b t h x (List.mem_cons_of_mem _ hx)
                | inside =>
                  simp only [blindGroupSectionsAux, Option.map_some] at h
                  exact ihx (cs' :: r1) b t h x (List.mem_cons_of_mem _ hx)
                | ambiguous =>
                  simp only [blindGroupSectionsAux, Option.map_some] at h
                  exact ihx (cs' :: r1) b t h x (List.mem_cons_of_mem _ hx)
          refine ⟨bl, tl, by simpa [blindGroupSectionsAux, ht] using hgrp, fun hemp => ?_⟩
          exact Or.inr ⟨hemp cs hmemCs, hblank hemp⟩
      | inside =>
        obtain ⟨bl, tl, hgrp, hblank⟩ := ih (cs :: rb)
        have hmemCs : cs ∈ bl := by
          clear hblank
          suffices ∀ (r1 : List (List Char)) (xs : List (ParseSectionsIntent.FenceScanState × List Char)),
              ∀ b t, blindGroupSectionsAux (some (hdr, r1)) xs = (hdr, b) :: t →
                ∀ x ∈ r1, x ∈ b from
            this (cs :: rb) rest' bl tl hgrp cs List.mem_cons_self
          intro r1 xs
          induction xs generalizing r1 with
          | nil =>
            intro b t h x hx
            simp only [blindGroupSectionsAux, List.cons.injEq, Prod.mk.injEq] at h
            rw [← h.1.2]; exact List.mem_reverse.mpr hx
          | cons pr xs' ihx =>
            intro b t h x hx
            cases pr with
            | mk st' cs' =>
              cases st' with
              | outside =>
                cases ht' : blindHeadingTitleChars? cs' with
                | some _ =>
                  simp only [blindGroupSectionsAux, ht', List.singleton_append, List.cons.injEq,
                    Prod.mk.injEq] at h
                  rw [← h.1.2]; exact List.mem_reverse.mpr hx
                | none =>
                  simp only [blindGroupSectionsAux, ht', Option.map_some] at h
                  exact ihx (cs' :: r1) b t h x (List.mem_cons_of_mem _ hx)
              | inside =>
                simp only [blindGroupSectionsAux, Option.map_some] at h
                exact ihx (cs' :: r1) b t h x (List.mem_cons_of_mem _ hx)
              | ambiguous =>
                simp only [blindGroupSectionsAux, Option.map_some] at h
                exact ihx (cs' :: r1) b t h x (List.mem_cons_of_mem _ hx)
        refine ⟨bl, tl, by simpa [blindGroupSectionsAux] using hgrp, fun hemp => ?_⟩
        exact Or.inr ⟨hemp cs hmemCs, hblank hemp⟩
      | ambiguous =>
        obtain ⟨bl, tl, hgrp, hblank⟩ := ih (cs :: rb)
        have hmemCs : cs ∈ bl := by
          clear hblank
          suffices ∀ (r1 : List (List Char)) (xs : List (ParseSectionsIntent.FenceScanState × List Char)),
              ∀ b t, blindGroupSectionsAux (some (hdr, r1)) xs = (hdr, b) :: t →
                ∀ x ∈ r1, x ∈ b from
            this (cs :: rb) rest' bl tl hgrp cs List.mem_cons_self
          intro r1 xs
          induction xs generalizing r1 with
          | nil =>
            intro b t h x hx
            simp only [blindGroupSectionsAux, List.cons.injEq, Prod.mk.injEq] at h
            rw [← h.1.2]; exact List.mem_reverse.mpr hx
          | cons pr xs' ihx =>
            intro b t h x hx
            cases pr with
            | mk st' cs' =>
              cases st' with
              | outside =>
                cases ht' : blindHeadingTitleChars? cs' with
                | some _ =>
                  simp only [blindGroupSectionsAux, ht', List.singleton_append, List.cons.injEq,
                    Prod.mk.injEq] at h
                  rw [← h.1.2]; exact List.mem_reverse.mpr hx
                | none =>
                  simp only [blindGroupSectionsAux, ht', Option.map_some] at h
                  exact ihx (cs' :: r1) b t h x (List.mem_cons_of_mem _ hx)
              | inside =>
                simp only [blindGroupSectionsAux, Option.map_some] at h
                exact ihx (cs' :: r1) b t h x (List.mem_cons_of_mem _ hx)
              | ambiguous =>
                simp only [blindGroupSectionsAux, Option.map_some] at h
                exact ihx (cs' :: r1) b t h x (List.mem_cons_of_mem _ hx)
        refine ⟨bl, tl, by simpa [blindGroupSectionsAux] using hgrp, fun hemp => ?_⟩
        exact Or.inr ⟨hemp cs hmemCs, hblank hemp⟩

theorem blind_groupSectionsAux_empty_hasEmpty
    (cur : Option (List Char × List (List Char)))
    (ann : List (ParseSectionsIntent.FenceScanState × List Char))
    (hnl : ∀ p ∈ ann, '\n' ∉ p.2)
    (hdr : List Char) (bodyLines : List (List Char)) (k : SectionKind)
    (hhk : blindHeadingKind? hdr = some k)
    (hemp : ∀ l ∈ bodyLines, ParseSectionsIntent.trimChars l = [])
    (hmem : (hdr, bodyLines) ∈ blindGroupSectionsAux cur ann) :
    (match cur with
      | none => False
      | some (ch, rb) =>
        ∃ tl, blindGroupSectionsAux (some (ch, rb)) ann = (hdr, bodyLines) :: tl) ∨
      ParseSectionsIntent.hasEmptySectionInAnnotated blindParseSectionsModel k ann := by
  induction ann generalizing cur with
  | nil =>
    cases cur with
    | none => simp [blindGroupSectionsAux] at hmem
    | some c =>
      cases c with
      | mk ch rb =>
        simp only [blindGroupSectionsAux, List.mem_singleton] at hmem
        exact Or.inl ⟨[], by simp [blindGroupSectionsAux, hmem]⟩
  | cons pair rest ih =>
    have hnlRest : ∀ p ∈ rest, '\n' ∉ p.2 := fun p hp => hnl p (List.mem_cons_of_mem _ hp)
    cases pair with
    | mk st cs =>
      cases st with
      | outside =>
        cases ht : blindHeadingTitleChars? cs with
        | some title =>
          simp only [blindGroupSectionsAux, ht, List.mem_append] at hmem
          rcases hmem with hdone | hrest
          · cases cur with
            | none => simp at hdone
            | some c =>
              cases c with
              | mk ch rb =>
                simp only [List.mem_singleton] at hdone
                exact Or.inl ⟨blindGroupSectionsAux (some (cs, [])) rest,
                  by simp [blindGroupSectionsAux, ht, hdone]⟩
          · rcases ih (some (cs, [])) hnlRest hrest with ⟨tl, hhead⟩ | htail
            · obtain ⟨bl, tl2, hgrp, hblank⟩ := blind_groupSectionsAux_some_head cs [] rest
              rw [hgrp] at hhead
              simp only [List.cons.injEq, Prod.mk.injEq] at hhead
              rcases hhead with ⟨⟨rfl, rfl⟩, rfl⟩
              refine Or.inr (Or.inl ⟨(fun h => by cases h), ?_, hblank hemp⟩)
              exact (blind_lineRecognizedAs_iff (hnl (.outside, cs) List.mem_cons_self) k).mpr hhk
            · exact Or.inr (Or.inr htail)
        | none =>
          simp only [blindGroupSectionsAux, ht] at hmem
          rcases ih (cur.map fun x => (x.1, cs :: x.2)) hnlRest hmem with hhead | htail
          · cases cur with
            | none => simp at hhead
            | some c =>
              cases c with
              | mk ch rb =>
                obtain ⟨tl, htl⟩ := hhead
                exact Or.inl ⟨tl, by simpa [blindGroupSectionsAux, ht] using htl⟩
          · exact Or.inr (Or.inr htail)
      | inside =>
        simp only [blindGroupSectionsAux] at hmem
        rcases ih (cur.map fun x => (x.1, cs :: x.2)) hnlRest hmem with hhead | htail
        · cases cur with
          | none => simp at hhead
          | some c =>
            cases c with
            | mk ch rb =>
              obtain ⟨tl, htl⟩ := hhead
              exact Or.inl ⟨tl, by simpa [blindGroupSectionsAux] using htl⟩
        · exact Or.inr (Or.inr htail)
      | ambiguous =>
        simp only [blindGroupSectionsAux] at hmem
        rcases ih (cur.map fun x => (x.1, cs :: x.2)) hnlRest hmem with hhead | htail
        · cases cur with
          | none => simp at hhead
          | some c =>
            cases c with
            | mk ch rb =>
              obtain ⟨tl, htl⟩ := hhead
              exact Or.inl ⟨tl, by simpa [blindGroupSectionsAux] using htl⟩
        · exact Or.inr (Or.inr htail)

theorem blind_unambiguousUnknownLine_is_heading {cs : List Char}
    (h : ParseSectionsIntent.isUnambiguousUnknownHeadingLine blindParseSectionsModel cs) :
    (blindHeadingTitleChars? cs).isSome = true ∧ blindHeadingKind? cs = none := by
  rcases h with ⟨lvl, u, rfl, huses, hcan, hnorec⟩
  have hlvl : lvl = 2 := blind_usesHeadingLevel_eq_two huses
  subst hlvl
  rcases hcan with ⟨_, _, hnl, hcr, htake, hdrop⟩
  cases hcs : u.toList with
  | nil => rw [hcs] at htake; simp at htake
  | cons c1 r1 =>
    cases r1 with
    | nil => rw [hcs] at htake; simp at htake
    | cons c2 r2 =>
      rw [hcs] at htake hdrop
      simp only [List.take_succ_cons, List.take_zero, List.replicate_succ, List.replicate_zero,
        List.cons.injEq, and_true] at htake
      rcases htake with ⟨rfl, rfl⟩
      simp only [List.drop_succ_cons, List.drop_zero] at hdrop
      cases r2 with
      | nil => exact hdrop.elim
      | cons c3 r3 =>
        by_cases h3 : c3 = ' '
        · subst h3
          cases r3 with
          | nil => exact hdrop.elim
          | cons c4 r4 =>
            have hht : blindHeadingTitleChars? u.toList = some (String.ofList (c4 :: r4)) := by
              unfold blindHeadingTitleChars?
              rw [stripAllTrailingCR_eq_self hcr, hcs]
              rfl
            refine ⟨by rw [← hcs]; simp [hht], ?_⟩
            cases hhk : blindHeadingKind? u.toList with
            | none => rw [← hcs]; exact hhk
            | some k =>
              exfalso
              unfold blindHeadingKind? at hhk
              rw [hht] at hhk
              simp only [Option.bind_some] at hhk
              have huEq : u = "## " ++ String.ofList (c4 :: r4) := by
                rw [← String.ofList_toList (s := u), hcs]
                rw [← String.ofList_toList (s := "## " ++ String.ofList (c4 :: r4))]
                simp [String.toList_append, String.toList_ofList]
              rw [huEq] at hnorec
              exact hnorec k (blind_canonical_recognizesHeading (String.ofList (c4 :: r4)) k hhk)
        · simp [h3] at hdrop

theorem blind_blankUntilUnambiguous_emptyChunk (hdr : List Char) (rb : List (List Char))
    (rest : List (ParseSectionsIntent.FenceScanState × List Char))
    (hnl : ∀ p ∈ rest, '\n' ∉ p.2)
    (hrb : ∀ l ∈ rb, ParseSectionsIntent.trimChars l = [])
    (hbu : ParseSectionsIntent.blankUntilUnambiguousHeadingOrEnd blindParseSectionsModel rest) :
    ∃ bodyLines,
      (hdr, bodyLines) ∈ blindGroupSectionsAux (some (hdr, rb)) rest ∧
      ∀ l ∈ bodyLines, ParseSectionsIntent.trimChars l = [] := by
  induction rest generalizing rb with
  | nil =>
    exact ⟨rb.reverse, List.mem_cons_self, fun l hl => hrb l (List.mem_reverse.mp hl)⟩
  | cons pair rest' ih =>
    cases pair with
    | mk st cs =>
      rcases hbu with hbound | ⟨hblank, hbu'⟩
      · rcases hbound with ⟨rfl, ⟨k', hrec⟩ | hunk⟩
        · have hhk := (blind_lineRecognizedAs_iff (hnl (.outside, cs) List.mem_cons_self) k').mp hrec
          unfold blindHeadingKind? at hhk
          cases ht : blindHeadingTitleChars? cs with
          | none => simp [ht] at hhk
          | some title =>
            exact ⟨rb.reverse, by simp [blindGroupSectionsAux, ht],
              fun l hl => hrb l (List.mem_reverse.mp hl)⟩
        · obtain ⟨hsome, _⟩ := blind_unambiguousUnknownLine_is_heading hunk
          cases ht : blindHeadingTitleChars? cs with
          | none => simp [ht] at hsome
          | some title =>
            exact ⟨rb.reverse, by simp [blindGroupSectionsAux, ht],
              fun l hl => hrb l (List.mem_reverse.mp hl)⟩
      · cases st with
        | outside =>
          cases ht : blindHeadingTitleChars? cs with
          | some title =>
            exact ⟨rb.reverse, by simp [blindGroupSectionsAux, ht],
              fun l hl => hrb l (List.mem_reverse.mp hl)⟩
          | none =>
            have hrb' : ∀ l ∈ cs :: rb, ParseSectionsIntent.trimChars l = [] := by
              intro l hl
              rcases List.mem_cons.mp hl with rfl | h
              · exact hblank
              · exact hrb l h
            obtain ⟨bl, hmem, hemp⟩ := ih (cs :: rb) (fun p hp => hnl p (List.mem_cons_of_mem _ hp)) hrb' hbu'
            exact ⟨bl, by simpa [blindGroupSectionsAux, ht] using hmem, hemp⟩
        | inside =>
          have hrb' : ∀ l ∈ cs :: rb, ParseSectionsIntent.trimChars l = [] := by
            intro l hl
            rcases List.mem_cons.mp hl with rfl | h
            · exact hblank
            · exact hrb l h
          obtain ⟨bl, hmem, hemp⟩ := ih (cs :: rb) (fun p hp => hnl p (List.mem_cons_of_mem _ hp)) hrb' hbu'
          exact ⟨bl, by simpa [blindGroupSectionsAux] using hmem, hemp⟩
        | ambiguous =>
          have hrb' : ∀ l ∈ cs :: rb, ParseSectionsIntent.trimChars l = [] := by
            intro l hl
            rcases List.mem_cons.mp hl with rfl | h
            · exact hblank
            · exact hrb l h
          obtain ⟨bl, hmem, hemp⟩ := ih (cs :: rb) (fun p hp => hnl p (List.mem_cons_of_mem _ hp)) hrb' hbu'
          exact ⟨bl, by simpa [blindGroupSectionsAux] using hmem, hemp⟩

theorem blind_hasUnambiguousEmpty_implies_emptyChunk
    (cur : Option (List Char × List (List Char)))
    (ann : List (ParseSectionsIntent.FenceScanState × List Char))
    (hnl : ∀ p ∈ ann, '\n' ∉ p.2) (k : SectionKind)
    (hemp : ParseSectionsIntent.hasUnambiguousEmptySectionInAnnotated blindParseSectionsModel k ann) :
    ∃ hdr bodyLines,
      (hdr, bodyLines) ∈ blindGroupSectionsAux cur ann ∧
      blindHeadingKind? hdr = some k ∧
      ∀ l ∈ bodyLines, ParseSectionsIntent.trimChars l = [] := by
  induction ann generalizing cur with
  | nil => cases hemp
  | cons pair rest ih =>
    have hnlRest : ∀ p ∈ rest, '\n' ∉ p.2 := fun p hp => hnl p (List.mem_cons_of_mem _ hp)
    cases pair with
    | mk st cs =>
      rcases hemp with ⟨rfl, hrec, hbu⟩ | htail
      · have hhk := (blind_lineRecognizedAs_iff (hnl (.outside, cs) List.mem_cons_self) k).mp hrec
        unfold blindHeadingKind? at hhk
        cases ht : blindHeadingTitleChars? cs with
        | none => simp [ht] at hhk
        | some title =>
          obtain ⟨bl, hmem, hbl⟩ := blind_blankUntilUnambiguous_emptyChunk cs [] rest hnlRest
            (fun _ h => nomatch h) hbu
          exact ⟨cs, bl, by simp [blindGroupSectionsAux, ht, hmem],
            by unfold blindHeadingKind?; rw [ht]; simpa [ht] using hhk, hbl⟩
      · cases st with
        | outside =>
          cases ht : blindHeadingTitleChars? cs with
          | some title =>
            obtain ⟨hdr, bl, hmem, hhk, hbl⟩ := ih (some (cs, [])) hnlRest htail
            exact ⟨hdr, bl, by simp [blindGroupSectionsAux, ht, hmem], hhk, hbl⟩
          | none =>
            obtain ⟨hdr, bl, hmem, hhk, hbl⟩ := ih (cur.map fun x => (x.1, cs :: x.2)) hnlRest htail
            exact ⟨hdr, bl, by simpa [blindGroupSectionsAux, ht] using hmem, hhk, hbl⟩
        | inside =>
          obtain ⟨hdr, bl, hmem, hhk, hbl⟩ := ih (cur.map fun x => (x.1, cs :: x.2)) hnlRest htail
          exact ⟨hdr, bl, by simpa [blindGroupSectionsAux] using hmem, hhk, hbl⟩
        | ambiguous =>
          obtain ⟨hdr, bl, hmem, hhk, hbl⟩ := ih (cur.map fun x => (x.1, cs :: x.2)) hnlRest htail
          exact ⟨hdr, bl, by simpa [blindGroupSectionsAux] using hmem, hhk, hbl⟩

theorem blind_isBlank_lines_only_ws (input : String) (hb : ParseSectionsIntent.isBlank input) :
    ∀ l ∈ ParseSectionsIntent.linesChars input,
      ParseSectionsIntent.isTildeFenceLine l = false ∧
      ParseSectionsIntent.isBacktickFencePrefix l = false ∧
      ParseSectionsIntent.isExactThreeBacktickOpen l = false ∧
      blindHeadingTitleChars? l = none := by
  have hall : ∀ c ∈ input.toList, ParseSectionsIntent.isWhitespaceChar c = true :=
    (trimChars_eq_nil_iff input.toList).mp hb
  have hlinesWs : ∀ l ∈ ParseSectionsIntent.linesChars input,
      ∀ c ∈ l, ParseSectionsIntent.isWhitespaceChar c = true := by
    suffices ∀ (cs acc : List Char),
        (∀ c ∈ cs, ParseSectionsIntent.isWhitespaceChar c = true) →
        (∀ c ∈ acc, ParseSectionsIntent.isWhitespaceChar c = true) →
        ∀ l ∈ ParseSectionsIntent.splitLinesCharsAux cs acc,
          ∀ c ∈ l, ParseSectionsIntent.isWhitespaceChar c = true from
      this input.toList [] hall (fun _ h => nomatch h)
    intro cs
    induction cs with
    | nil =>
      intro acc _ hacc l hl c hc
      simp only [ParseSectionsIntent.splitLinesCharsAux, List.mem_singleton] at hl
      subst hl
      exact hacc c (List.mem_reverse.mp hc)
    | cons ch rest ih =>
      intro acc hcs hacc l hl c hc
      have hch : ParseSectionsIntent.isWhitespaceChar ch = true := hcs ch List.mem_cons_self
      have hrest : ∀ x ∈ rest, ParseSectionsIntent.isWhitespaceChar x = true :=
        fun x hx => hcs x (List.mem_cons_of_mem _ hx)
      by_cases hnl : ch = '\n'
      · subst hnl
        simp only [ParseSectionsIntent.splitLinesCharsAux, List.mem_cons] at hl
        rcases hl with rfl | hl'
        · exact hacc c (List.mem_reverse.mp hc)
        · exact ih [] hrest (fun _ h => nomatch h) l hl' c hc
      · by_cases hcr : ch = '\r'
        · subst hcr
          cases rest with
          | nil =>
            have hstep : ParseSectionsIntent.splitLinesCharsAux ['\r'] acc =
                [('\r' :: acc).reverse] := rfl
            rw [hstep, List.mem_singleton] at hl
            subst hl
            rcases List.mem_cons.mp (List.mem_reverse.mp hc) with rfl | h
            · decide
            · exact hacc c h
          | cons c2 rest2 =>
            by_cases h2 : c2 = '\n'
            · subst h2
              simp only [ParseSectionsIntent.splitLinesCharsAux, List.mem_cons] at hl
              rcases hl with rfl | hl'
              · exact hacc c (List.mem_reverse.mp hc)
              · exact ih [] hrest (fun _ h => nomatch h) l (List.mem_cons_of_mem _ hl') c hc
            · have hstep : ParseSectionsIntent.splitLinesCharsAux ('\r' :: c2 :: rest2) acc =
                  ParseSectionsIntent.splitLinesCharsAux (c2 :: rest2) ('\r' :: acc) := by
                conv => lhs; unfold ParseSectionsIntent.splitLinesCharsAux
                split <;> rename_i heq
                · cases heq
                · cases heq
                · exfalso; exact h2 (List.cons.inj (List.cons.inj heq).2).1
                · cases heq; rfl
              rw [hstep] at hl
              apply ih ('\r' :: acc) hrest _ l hl c hc
              intro x hx
              rcases List.mem_cons.mp hx with rfl | hx'
              · decide
              · exact hacc x hx'
        · rw [blind_splitLinesCharsAux_cons_ne ch rest acc hnl hcr] at hl
          apply ih (ch :: acc) hrest _ l hl c hc
          intro x hx
          rcases List.mem_cons.mp hx with rfl | hx'
          · exact hch
          · exact hacc x hx'
  intro l hl
  have hlWs := hlinesWs l hl
  have hnoChar : ∀ (c : Char), ParseSectionsIntent.isWhitespaceChar c = false → c ∉ l :=
    fun c hc hm => by have := hlWs c hm; rw [hc] at this; cases this
  have hnoTilde : '~' ∉ l := hnoChar '~' (by decide)
  have hnoBt : '`' ∉ l := hnoChar '`' (by decide)
  have hnoHash : '#' ∉ l := hnoChar '#' (by decide)
  have hdropSub : ∀ x ∈ ParseSectionsIntent.stripLeadingHorizontalSpace l, x ∈ l :=
    fun x hx => my_mem_of_mem_dropWhile hx
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold ParseSectionsIntent.isTildeFenceLine
    cases hd : ParseSectionsIntent.stripLeadingHorizontalSpace l with
    | nil => rfl
    | cons c1 r1 =>
      have h1 : c1 ≠ '~' := fun heq => hnoTilde (heq ▸ hdropSub c1 (hd ▸ List.mem_cons_self))
      split <;> rename_i heq
      · exfalso; exact h1 (List.cons.inj heq).1
      · rfl
  · unfold ParseSectionsIntent.isBacktickFencePrefix
    cases hd : ParseSectionsIntent.stripLeadingHorizontalSpace l with
    | nil => rfl
    | cons c1 r1 =>
      have h1 : c1 ≠ '`' := fun heq => hnoBt (heq ▸ hdropSub c1 (hd ▸ List.mem_cons_self))
      split <;> rename_i heq
      · exfalso; exact h1 (List.cons.inj heq).1
      · rfl
  · unfold ParseSectionsIntent.isExactThreeBacktickOpen
    cases hl' : l with
    | nil => rfl
    | cons c1 r1 =>
      have h1 : c1 ≠ '`' := fun heq => hnoBt (hl' ▸ heq ▸ List.mem_cons_self)
      split <;> rename_i heq
      · exfalso; exact h1 (List.cons.inj heq).1
      · rfl
  · unfold blindHeadingTitleChars?
    cases hs : stripAllTrailingCR l with
    | nil => rfl
    | cons c1 r1 =>
      have h1 : c1 ≠ '#' := fun heq => by
        have hm : c1 ∈ l := by
          have : c1 ∈ (l.reverse.dropWhile (fun c => c == '\r')) := by
            have hmem : c1 ∈ stripAllTrailingCR l := hs ▸ List.mem_cons_self
            exact List.mem_reverse.mp hmem
          exact List.mem_reverse.mp (my_mem_of_mem_dropWhile this)
        exact hnoHash (heq ▸ hm)
      split <;> rename_i heq
      · exfalso; exact h1 (List.cons.inj heq).1
      · rfl

theorem blind_recognizesHeading_kind {hd : String} {k : SectionKind}
    (h : ParseSectionsIntent.recognizesHeading blindParseSectionsModel hd k) :
    blindHeadingKind? hd.toList = some k := by
  rcases h with ⟨⟨lvl, hge, _, hnl, _, htake, _⟩, hrec⟩
  have hstarts : ParseSectionsIntent.startsWithHashAfterSpaces hd.toList = true := by
    cases hcs : hd.toList with
    | nil =>
      rw [hcs] at htake
      cases lvl with
      | zero => omega
      | succ m => simp at htake
    | cons c rest =>
      rw [hcs] at htake
      cases lvl with
      | zero => omega
      | succ m =>
        simp only [List.take_succ_cons, List.replicate_succ, List.cons.injEq] at htake
        rcases htake with ⟨rfl, _⟩
        simp [ParseSectionsIntent.startsWithHashAfterSpaces,
          ParseSectionsIntent.stripLeadingHorizontalSpace, ParseSectionsIntent.isHorizontalSpace]
  exact (blind_lineRecognizedAs_iff hnl k).mp ⟨hstarts, hd, rfl, hrec⟩

theorem blind_renderSections_valid (entries : List (String × SectionKind × String))
    (hvalid : ParseSectionsIntent.validSectionEntries blindParseSectionsModel entries) :
    (∀ l ∈ ParseSectionsIntent.linesChars (ParseSectionsIntent.renderSections entries), '\n' ∉ l) ∧
    ParseSectionsIntent.fenceStateOf (ParseSectionsIntent.renderSections entries) = .outside ∧
    blindGroupSectionsAux none
      (ParseSectionsIntent.annotateFenceLines .outside
        (ParseSectionsIntent.linesChars (ParseSectionsIntent.renderSections entries))) =
      entries.map (fun e => (e.1.toList, ParseSectionsIntent.linesChars e.2.2)) := by
  refine ⟨blind_linesChars_no_nl _, ?_⟩
  rcases hvalid with ⟨hnodup, hall⟩
  clear hnodup
  induction entries with
  | nil =>
    simp [ParseSectionsIntent.renderSections, ParseSectionsIntent.fenceStateOf,
      ParseSectionsIntent.linesChars, ParseSectionsIntent.splitLinesCharsAux,
      ParseSectionsIntent.scanFenceLines, ParseSectionsIntent.stepFenceState,
      ParseSectionsIntent.isTildeFenceLine, ParseSectionsIntent.isBacktickFencePrefix,
      ParseSectionsIntent.isExactThreeBacktickOpen, ParseSectionsIntent.stripLeadingHorizontalSpace,
      ParseSectionsIntent.annotateFenceLines, blindGroupSectionsAux,
      blindHeadingTitleChars?, stripAllTrailingCR]
  | cons entry rest ih =>
    rcases entry with ⟨hd, k, body⟩
    have hentry := hall (hd, k, body) List.mem_cons_self
    have hhkH : blindHeadingKind? hd.toList = some k :=
      blind_recognizesHeading_kind hentry.1
    rcases hentry with ⟨⟨⟨lvl, _, _, hnlH, hcrH, _, _⟩, hrecH⟩, ⟨hcontB, hcrB, hbalB, hnoHashB⟩⟩
    have hbodyNe : body ≠ "" := by
      intro heq; subst heq; exact hcontB rfl
    have hhtH : ∃ title, blindHeadingTitleChars? hd.toList = some title := by
      unfold blindHeadingKind? at hhkH
      cases ht : blindHeadingTitleChars? hd.toList with
      | none => simp [ht] at hhkH
      | some title => exact ⟨title, rfl⟩
    obtain ⟨title, hhtH⟩ := hhtH
    have hnfH := blindHeadingTitleChars_no_fence hhtH
    have hstepH : ParseSectionsIntent.stepFenceState .outside hd.toList = .outside := by
      simp [ParseSectionsIntent.stepFenceState, hnfH.1, hnfH.2.1, hnfH.2.2]
    have hnoHeadB : ∀ p ∈ ParseSectionsIntent.annotateFenceLines .outside
        (ParseSectionsIntent.linesChars body), p.1 = .outside → blindHeadingTitleChars? p.2 = none := by
      intro p hp hp0
      have hnh := hnoHashB p hp hp0
      cases hh : blindHeadingTitleChars? p.2 with
      | none => rfl
      | some t =>
        exfalso
        have hsh := stripAllTrailingCR_startsWithHash hh
        rw [hnh] at hsh
        cases hsh
    have hrenEntry : ParseSectionsIntent.renderEntry hd body = hd ++ "\n" ++ body := by
      simp [ParseSectionsIntent.renderEntry, hbodyNe]
    have hlinesEntry : ParseSectionsIntent.linesChars (hd ++ "\n" ++ body) =
        hd.toList :: ParseSectionsIntent.linesChars body := by
      rw [blind_linesChars_append_nl_no_cr hd body hcrH]
      unfold ParseSectionsIntent.linesChars
      rw [blind_splitLinesCharsAux_no_nl_cr hd.toList [] hnlH hcrH]
      simp
    have hscanEntry : ParseSectionsIntent.scanFenceLines .outside
        (ParseSectionsIntent.linesChars (hd ++ "\n" ++ body)) = .outside := by
      rw [hlinesEntry, ParseSectionsIntent.scanFenceLines, hstepH]
      exact hbalB
    cases rest with
    | nil =>
      simp only [ParseSectionsIntent.renderSections, hrenEntry]
      refine ⟨hscanEntry, ?_⟩
      rw [hlinesEntry, ParseSectionsIntent.annotateFenceLines, hstepH]
      simp only [blindGroupSectionsAux, hhtH, List.nil_append]
      have hgrp := blind_groupSectionsAux_no_heading_some hd.toList []
        (ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars body)) [] hnoHeadB
      simp only [List.append_nil] at hgrp
      rw [hgrp, blind_annotateFenceLines_map_snd]
      simp [blindGroupSectionsAux]
    | cons entry2 rest2 =>
      obtain ⟨hrestScan, hrestGrp⟩ := ih (fun e he => hall e (List.mem_cons_of_mem _ he))
      have hrenCons : ParseSectionsIntent.renderSections ((hd, k, body) :: entry2 :: rest2) =
          (hd ++ "\n" ++ body) ++ "\n" ++ ParseSectionsIntent.renderSections (entry2 :: rest2) := by
        simp [ParseSectionsIntent.renderSections, hrenEntry]
      rw [hrenCons]
      have hcrEntry : '\r' ∉ (hd ++ "\n" ++ body).toList := by
        intro hm
        simp only [String.toList_append, List.mem_append] at hm
        rcases hm with (h | h) | h
        · exact hcrH h
        · simp at h
        · exact hcrB h
      have hlinesAll : ParseSectionsIntent.linesChars
            ((hd ++ "\n" ++ body) ++ "\n" ++ ParseSectionsIntent.renderSections (entry2 :: rest2)) =
          hd.toList :: (ParseSectionsIntent.linesChars body ++
            ParseSectionsIntent.linesChars (ParseSectionsIntent.renderSections (entry2 :: rest2))) := by
        rw [blind_linesChars_append_nl_no_cr _ _ hcrEntry, hlinesEntry]
        rfl
      have hbalB' : ParseSectionsIntent.scanFenceLines .outside
          (ParseSectionsIntent.linesChars body) = .outside := hbalB
      refine ⟨?_, ?_⟩
      · unfold ParseSectionsIntent.fenceStateOf
        rw [hlinesAll, ParseSectionsIntent.scanFenceLines, hstepH,
          blind_scanFenceLines_append, hbalB']
        exact hrestScan
      · rw [hlinesAll, ParseSectionsIntent.annotateFenceLines, hstepH,
          blind_annotateFenceLines_append, hbalB']
        simp only [blindGroupSectionsAux, hhtH, List.nil_append]
        rw [blind_groupSectionsAux_no_heading_some hd.toList [] _ _ hnoHeadB,
          blind_annotateFenceLines_map_snd, List.append_nil]
        rcases entry2 with ⟨hd2, k2, body2⟩
        have hentry2 := hall (hd2, k2, body2) (List.mem_cons_of_mem _ List.mem_cons_self)
        have hhkH2 : blindHeadingKind? hd2.toList = some k2 :=
          blind_recognizesHeading_kind hentry2.1
        rcases hentry2 with ⟨⟨⟨lvl2, _, _, hnlH2, hcrH2, _, _⟩, hrecH2⟩, ⟨hcontB2, hcrB2, _, _⟩⟩
        have hbody2Ne : body2 ≠ "" := by intro heq; subst heq; exact hcontB2 rfl
        have hhtH2 : ∃ title2, blindHeadingTitleChars? hd2.toList = some title2 := by
          unfold blindHeadingKind? at hhkH2
          cases ht : blindHeadingTitleChars? hd2.toList with
          | none => simp [ht] at hhkH2
          | some title2 => exact ⟨title2, rfl⟩
        obtain ⟨title2, hhtH2⟩ := hhtH2
        have hheadRest : ∃ tailLines,
            ParseSectionsIntent.linesChars (ParseSectionsIntent.renderSections ((hd2, k2, body2) :: rest2)) =
              hd2.toList :: tailLines := by
          cases rest2 with
          | nil =>
            refine ⟨ParseSectionsIntent.linesChars body2, ?_⟩
            simp only [ParseSectionsIntent.renderSections, ParseSectionsIntent.renderEntry, hbody2Ne, ↓reduceIte]
            rw [blind_linesChars_append_nl_no_cr hd2 body2 hcrH2]
            unfold ParseSectionsIntent.linesChars
            rw [blind_splitLinesCharsAux_no_nl_cr hd2.toList [] hnlH2 hcrH2]
            simp
          | cons e3 r3 =>
            refine ⟨ParseSectionsIntent.linesChars body2 ++
              ParseSectionsIntent.linesChars (ParseSectionsIntent.renderSections (e3 :: r3)), ?_⟩
            simp only [ParseSectionsIntent.renderSections, ParseSectionsIntent.renderEntry, hbody2Ne, ↓reduceIte]
            have hcrE2 : '\r' ∉ (hd2 ++ "\n" ++ body2).toList := by
              intro hm
              simp only [String.toList_append, List.mem_append] at hm
              rcases hm with (h | h) | h
              · exact hcrH2 h
              · simp at h
              · exact hcrB2 h
            rw [blind_linesChars_append_nl_no_cr _ _ hcrE2, blind_linesChars_append_nl_no_cr hd2 body2 hcrH2]
            unfold ParseSectionsIntent.linesChars
            rw [blind_splitLinesCharsAux_no_nl_cr hd2.toList [] hnlH2 hcrH2]
            simp
        obtain ⟨tailLines, htailLines⟩ := hheadRest
        rw [htailLines] at hrestGrp ⊢
        simp only [ParseSectionsIntent.annotateFenceLines, blindGroupSectionsAux, hhtH2,
          List.singleton_append, List.nil_append, List.reverse_reverse] at hrestGrp ⊢
        rw [hrestGrp]
        rfl

theorem blind_parsed_map_fst (chunks : List (List Char × List (List Char))) :
    (chunks.filterMap fun p => (blindHeadingKind? p.1).map fun k => (k, p.2)).map Prod.fst =
      (chunks.map Prod.fst).filterMap blindHeadingKind? := by
  induction chunks with
  | nil => rfl
  | cons p rest ih =>
    cases hk : blindHeadingKind? p.1 with
    | none => simp [hk, ih]
    | some k => simp [hk, ih]

theorem blind_kinds_eq_ann_filterMap (ann : List (ParseSectionsIntent.FenceScanState × List Char)) :
    ((blindGroupSectionsAux none ann).filterMap fun p =>
      (blindHeadingKind? p.1).map fun k => (k, p.2)).map Prod.fst =
      ann.filterMap fun p => if p.1 == .outside then blindHeadingKind? p.2 else none := by
  rw [blind_parsed_map_fst, blind_groupSectionsAux_headers_eq]
  simp only [List.nil_append]
  induction ann with
  | nil => rfl
  | cons pair rest ih =>
    cases pair with
    | mk st cs =>
      cases st with
      | outside =>
        cases ht : blindHeadingTitleChars? cs with
        | none =>
          have hhk : blindHeadingKind? cs = none := by simp [blindHeadingKind?, ht]
          simp [ht, hhk, ih]
        | some title =>
          rw [List.filterMap_cons, List.filterMap_cons]
          simp only [ht, beq_self_eq_true, ↓reduceIte, List.filterMap_cons]
          rw [ih]
      | inside =>
        simp [ih]
      | ambiguous =>
        simp [ih]

theorem blind_isBlank_scan_and_ann (ls : List (List Char))
    (hws : ∀ l ∈ ls,
      ParseSectionsIntent.isTildeFenceLine l = false ∧
      ParseSectionsIntent.isBacktickFencePrefix l = false ∧
      ParseSectionsIntent.isExactThreeBacktickOpen l = false ∧
      blindHeadingTitleChars? l = none) :
    ParseSectionsIntent.scanFenceLines .outside ls = .outside ∧
    ∀ p ∈ ParseSectionsIntent.annotateFenceLines .outside ls,
      p.1 = .outside ∧ blindHeadingTitleChars? p.2 = none := by
  induction ls with
  | nil =>
    exact ⟨rfl, fun _ h => nomatch h⟩
  | cons l rest ih =>
    have hl := hws l List.mem_cons_self
    have hstep : ParseSectionsIntent.stepFenceState .outside l = .outside := by
      simp [ParseSectionsIntent.stepFenceState, hl.1, hl.2.1, hl.2.2.1]
    obtain ⟨hscan, hann⟩ := ih (fun x hx => hws x (List.mem_cons_of_mem _ hx))
    refine ⟨?_, ?_⟩
    · simp [ParseSectionsIntent.scanFenceLines, hstep, hscan]
    · intro p hp
      simp only [ParseSectionsIntent.annotateFenceLines, hstep, List.mem_cons] at hp
      rcases hp with rfl | hp'
      · exact ⟨rfl, hl.2.2.2⟩
      · exact hann p hp'

theorem blindParseSectionsModel_of_chunks_eq
    (input : String) (entries : List (String × SectionKind × String))
    (hvalid : ParseSectionsIntent.validSectionEntries blindParseSectionsModel entries)
    (hfs : ParseSectionsIntent.fenceStateOf input = .outside)
    (hchunks : blindGroupSectionsAux none
        (ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars input)) =
        entries.map (fun e => (e.1.toList, ParseSectionsIntent.linesChars e.2.2))) :
    blindParseSectionsModel input = .ok (entries.map fun e => Section.mk e.2.1 e.2.2) ∧
    ParseSectionsIntent.matchesEntries entries (entries.map fun e => Section.mk e.2.1 e.2.2) := by
  rcases hvalid with ⟨hnodup, hall⟩
  have hfindBad : (entries.map (fun e => (e.1.toList, ParseSectionsIntent.linesChars e.2.2))).find?
      (fun p => (blindHeadingKind? p.1).isNone) = none := by
    rw [List.find?_eq_none]
    intro p hp
    obtain ⟨e, heMem, rfl⟩ := List.mem_map.mp hp
    have hhk := blind_recognizesHeading_kind (hall e heMem).1
    simp [hhk]
  have hparsed : (entries.map (fun e => (e.1.toList, ParseSectionsIntent.linesChars e.2.2))).filterMap
      (fun p => (blindHeadingKind? p.1).map fun k => (k, p.2)) =
      entries.map (fun e => (e.2.1, ParseSectionsIntent.linesChars e.2.2)) := by
    clear hnodup hfindBad hfs hchunks
    induction entries with
    | nil => rfl
    | cons e rest ih =>
      have hhk := blind_recognizesHeading_kind (hall e List.mem_cons_self).1
      simp [hhk, ih (fun x hx => hall x (List.mem_cons_of_mem _ hx))]
  have hkEq : (entries.map (fun e => (e.2.1, ParseSectionsIntent.linesChars e.2.2))).map Prod.fst =
      entries.map (fun e => e.2.1) := by
    simp [List.map_map]
  have hnd : (entries.map (fun e => e.2.1)).Nodup := (noDuplicates_iff_nodup _).mp hnodup
  have hfindDup : (entries.map (fun e => e.2.1)).find?
      (fun k => decide ((entries.map (fun e => e.2.1)).count k ≥ 2)) = none := by
    rw [List.find?_eq_none]
    intro k hk
    have hle : (entries.map (fun e => e.2.1)).count k ≤ 1 := my_count_le_one_of_nodup hnd k
    simp only [decide_eq_true_eq]
    omega
  have hfindEmp : (entries.map (fun e => (e.2.1, ParseSectionsIntent.linesChars e.2.2))).find?
      (fun p => (ParseSectionsIntent.trimChars (blindJoinCharLines p.2).toList).isEmpty) = none := by
    rw [List.find?_eq_none]
    intro p hp
    obtain ⟨e, heMem, rfl⟩ := List.mem_map.mp hp
    rcases (hall e heMem).2 with ⟨hcont, hcr, _, _⟩
    rw [blind_joinCharLines_linesChars_no_cr e.2.2 hcr, List.isEmpty_iff]
    exact hcont
  have hmapOut : (entries.map (fun e => (e.2.1, ParseSectionsIntent.linesChars e.2.2))).map
      (fun p => Section.mk p.1 (blindJoinCharLines p.2)) =
      entries.map (fun e => Section.mk e.2.1 e.2.2) := by
    clear hnodup hfindBad hparsed hkEq hnd hfindDup hfindEmp hfs hchunks
    induction entries with
    | nil => rfl
    | cons e rest ih =>
      have hcr := (hall e List.mem_cons_self).2.2.1
      simp [blind_joinCharLines_linesChars_no_cr e.2.2 hcr,
        ih (fun x hx => hall x (List.mem_cons_of_mem _ hx))]
  refine ⟨?_, ?_⟩
  · unfold blindParseSectionsModel
    simp only [hfs, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, hchunks, hfindBad,
      hparsed, hkEq, hfindDup, hfindEmp, hmapOut]
  · clear hnodup hall hfindBad hparsed hkEq hnd hfindDup hfindEmp hmapOut hfs hchunks
    induction entries with
    | nil => trivial
    | cons e rest ih =>
      rcases e with ⟨hd, k, body⟩
      exact ⟨rfl, rfl, ih⟩

theorem blindParseSectionsModel_meets :
    blindParseSectionsRecord.Meets blindParseSectionsModel := by
  change ParseSectionsIntent.parseSectionsIntent.Meets blindParseSectionsModel
  refine ⟨(fun _ h => nomatch h), fun prop hprop => ?_⟩
  simp only [ParseSectionsIntent.parseSectionsIntent, List.mem_cons, List.not_mem_nil, or_false] at hprop
  rcases hprop with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · intro input sections hok
    unfold blindParseSectionsModel at hok
    split at hok
    · cases hok
    · dsimp only at hok
      split at hok
      · cases hok
      · split at hok
        · cases hok
        · rename_i hnoDup
          split at hok
          · cases hok
          · cases hok
            unfold ParseSectionsIntent.hasUniqueSectionKinds
            rw [noDuplicates_iff_nodup]
            have hmap : ∀ xs : List (SectionKind × List (List Char)),
                (xs.map (fun p => Section.mk p.1 (blindJoinCharLines p.2))).map Section.kind =
                  xs.map Prod.fst := by
              intro xs; simp [List.map_map]
            rw [hmap]
            apply nodup_of_count_lt_two
            intro k hk
            have hf := List.find?_eq_none.mp hnoDup k hk
            simp only [decide_eq_true_eq] at hf
            omega
  · intro input sections hok
    unfold blindParseSectionsModel at hok
    split at hok
    · cases hok
    · dsimp only at hok
      split at hok
      · cases hok
      · split at hok
        · cases hok
        · split at hok
          · cases hok
          · rename_i hnoEmp
            cases hok
            intro s hs
            obtain ⟨p, hpMem, rfl⟩ := List.mem_map.mp hs
            have hf := List.find?_eq_none.mp hnoEmp p hpMem
            unfold ParseSectionsIntent.hasContent
            intro hnil
            exact hf (by simp [hnil])
  · intro input sections hok s hs
    unfold blindParseSectionsModel at hok
    split at hok
    · cases hok
    · dsimp only at hok
      split at hok
      · cases hok
      · split at hok
        · cases hok
        · split at hok
          · cases hok
          · cases hok
            obtain ⟨p, hpMem, rfl⟩ := List.mem_map.mp hs
            obtain ⟨ch, hchMem, hchEq⟩ := List.mem_filterMap.mp hpMem
            cases hhk : blindHeadingKind? ch.1 with
            | none => simp [hhk] at hchEq
            | some k =>
              simp only [hhk, Option.map_some, Option.some.injEq] at hchEq
              have hpk : p.1 = k := (Prod.mk.inj hchEq).1.symm
              have hpb : p.2 = ch.2 := (Prod.mk.inj hchEq).2.symm
              subst hpk
              have hchInfo := blind_groupSectionsAux_hdr_mem none
                (ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars input))
                (fun _ _ h => by cases h) ch hchMem
              rcases hchInfo with ⟨hheadMem, _, hbodyMem⟩
              simp only [List.not_mem_nil, false_or] at hheadMem
              have hlinesAnn : ∀ pair ∈ ParseSectionsIntent.annotateFenceLines .outside
                  (ParseSectionsIntent.linesChars input), pair.2 ∈ ParseSectionsIntent.linesChars input := by
                intro pair hpair
                have hm := List.mem_map_of_mem (f := Prod.snd) hpair
                rw [blind_annotateFenceLines_map_snd] at hm
                exact hm
              have hnlCh : '\n' ∉ ch.1 :=
                blind_linesChars_no_nl input ch.1 (hlinesAnn (.outside, ch.1) hheadMem)
              refine ⟨⟨(.outside, ch.1), hheadMem, (fun h => by cases h),
                (blind_lineRecognizedAs_iff hnlCh p.1).mpr hhk⟩, ?_⟩
              rw [hpb]
              apply blind_bodyLinesAppearInInput_of_subset
              intro l hl
              rcases hbodyMem l hl with hnil | ⟨st', hmem⟩
              · cases hnil
              · exact hlinesAnn (st', l) hmem
  · intro input hblank
    have hws := blind_isBlank_lines_only_ws input hblank
    obtain ⟨hscan, hann⟩ := blind_isBlank_scan_and_ann (ParseSectionsIntent.linesChars input) hws
    have hchunks : blindGroupSectionsAux none
        (ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars input)) = [] := by
      have hgrp := blind_groupSectionsAux_no_heading_none
        (ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars input)) []
        (fun p hp _ => (hann p hp).2)
      simpa [blindGroupSectionsAux] using hgrp
    unfold blindParseSectionsModel
    have hfs : ParseSectionsIntent.fenceStateOf input = .outside := hscan
    simp [hfs, hchunks]
  · intro k
    cases k with
    | framework => exact ⟨"## Framework", blind_canonical_recognizesHeading "Framework" .framework rfl⟩
    | executionEvidence =>
      exact ⟨"## Execution Evidence", blind_canonical_recognizesHeading "Execution Evidence" .executionEvidence rfl⟩
    | codePremiseChecks =>
      exact ⟨"## Code Premise Checks", blind_canonical_recognizesHeading "Code Premise Checks" .codePremiseChecks rfl⟩
    | minimality => exact ⟨"## Minimality", blind_canonical_recognizesHeading "Minimality" .minimality rfl⟩
    | localRigidity =>
      exact ⟨"## Local Rigidity", blind_canonical_recognizesHeading "Local Rigidity" .localRigidity rfl⟩
    | novelReach => exact ⟨"## Novel Reach", blind_canonical_recognizesHeading "Novel Reach" .novelReach rfl⟩
    | trustedComputingBase =>
      exact ⟨"## Trusted Computing Base", blind_canonical_recognizesHeading "Trusted Computing Base" .trustedComputingBase rfl⟩
    | globalLimits => exact ⟨"## Global Limits", blind_canonical_recognizesHeading "Global Limits" .globalLimits rfl⟩
    | falsificationProtocol =>
      exact ⟨"## Falsification Protocol", blind_canonical_recognizesHeading "Falsification Protocol" .falsificationProtocol rfl⟩
    | failClosedDiagnosis =>
      exact ⟨"## Fail-Closed Diagnosis", blind_canonical_recognizesHeading "Fail-Closed Diagnosis" .failClosedDiagnosis rfl⟩
    | iterationLog =>
      exact ⟨"## Iteration Log", blind_canonical_recognizesHeading "Iteration Log" .iterationLog rfl⟩
  · intro entries hvalid
    obtain ⟨_, hfs, hchunks⟩ := blind_renderSections_valid entries hvalid
    refine ⟨⟨entries.map fun e => Section.mk e.2.1 e.2.2,
      blindParseSectionsModel_of_chunks_eq (ParseSectionsIntent.renderSections entries) entries hvalid hfs hchunks⟩, ?_⟩
    intro lead ⟨hblankLead, hcrLead⟩
    have hwsLead := blind_isBlank_lines_only_ws lead hblankLead
    obtain ⟨hscanLead, hannLead⟩ := blind_isBlank_scan_and_ann (ParseSectionsIntent.linesChars lead) hwsLead
    have hlinesJoin : ParseSectionsIntent.linesChars (lead ++ "\n" ++ ParseSectionsIntent.renderSections entries) =
        ParseSectionsIntent.linesChars lead ++ ParseSectionsIntent.linesChars (ParseSectionsIntent.renderSections entries) :=
      blind_linesChars_append_nl_no_cr lead (ParseSectionsIntent.renderSections entries) hcrLead
    have hfsJoin : ParseSectionsIntent.fenceStateOf (lead ++ "\n" ++ ParseSectionsIntent.renderSections entries) = .outside := by
      unfold ParseSectionsIntent.fenceStateOf
      rw [hlinesJoin, blind_scanFenceLines_append, hscanLead]
      exact hfs
    have hchunksJoin : blindGroupSectionsAux none
        (ParseSectionsIntent.annotateFenceLines .outside
          (ParseSectionsIntent.linesChars (lead ++ "\n" ++ ParseSectionsIntent.renderSections entries))) =
        entries.map (fun e => (e.1.toList, ParseSectionsIntent.linesChars e.2.2)) := by
      rw [hlinesJoin, blind_annotateFenceLines_append, hscanLead]
      rw [blind_groupSectionsAux_no_heading_none _ _ (fun p hp _ => (hannLead p hp).2)]
      exact hchunks
    exact ⟨entries.map fun e => Section.mk e.2.1 e.2.2,
      blindParseSectionsModel_of_chunks_eq _ entries hvalid hfsJoin hchunksJoin⟩
  · intro input sections hunclosed hok
    unfold blindParseSectionsModel at hok
    unfold ParseSectionsIntent.hasUnclosedBacktickFence at hunclosed
    rw [hunclosed] at hok
    simp at hok
  · intro input sections ⟨k, hdup⟩ hok
    unfold blindParseSectionsModel at hok
    split at hok
    · cases hok
    · dsimp only at hok
      split at hok
      · cases hok
      · split at hok
        · cases hok
        · rename_i hnoDup
          let ann := ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars input)
          have hlinesAnn : ∀ pair ∈ ann, '\n' ∉ pair.2 := by
            intro pair hpair
            have hm := List.mem_map_of_mem (f := Prod.snd) hpair
            rw [blind_annotateFenceLines_map_snd] at hm
            exact blind_linesChars_no_nl input pair.2 hm
          have hge : (ann.filterMap fun p => if p.1 == .outside then blindHeadingKind? p.2 else none).count k ≥ 2 := by
            apply count_ge_two_of_hasTwoMatches ann _ hdup
            intro p hp ⟨hpOut, hrec⟩
            simp [hpOut, (blind_lineRecognizedAs_iff (hlinesAnn p hp) k).mp hrec]
          rw [← blind_kinds_eq_ann_filterMap ann] at hge
          have hpos : 0 < (((blindGroupSectionsAux none ann).filterMap fun p =>
              (blindHeadingKind? p.1).map fun k => (k, p.2)).map Prod.fst).count k := by omega
          have hkMem := List.count_pos_iff.mp hpos
          have hf := List.find?_eq_none.mp hnoDup k hkMem
          simp only [decide_eq_true_eq] at hf
          exact hf hge
  · intro input sections ⟨k, hemp⟩ hok
    unfold blindParseSectionsModel at hok
    split at hok
    · cases hok
    · dsimp only at hok
      split at hok
      · cases hok
      · split at hok
        · cases hok
        · split at hok
          · cases hok
          · rename_i hnoEmp
            let ann := ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars input)
            have hlinesAnn : ∀ pair ∈ ann, '\n' ∉ pair.2 := by
              intro pair hpair
              have hm := List.mem_map_of_mem (f := Prod.snd) hpair
              rw [blind_annotateFenceLines_map_snd] at hm
              exact blind_linesChars_no_nl input pair.2 hm
            obtain ⟨hdr, bodyLines, hmemChunk, hhk, hblankBody⟩ :=
              blind_hasUnambiguousEmpty_implies_emptyChunk none ann hlinesAnn k hemp
            have hpMem : (k, bodyLines) ∈ (blindGroupSectionsAux none ann).filterMap
                (fun p => (blindHeadingKind? p.1).map fun k => (k, p.2)) :=
              List.mem_filterMap.mpr ⟨(hdr, bodyLines), hmemChunk, by simp [hhk]⟩
            have hnil : ParseSectionsIntent.trimChars (blindJoinCharLines bodyLines).toList = [] :=
              (blindJoinCharLines_trim_nil_iff bodyLines).mpr hblankBody
            have hf := List.find?_eq_none.mp hnoEmp (k, bodyLines) hpMem
            exact hf (by simp [hnil])
  · intro input sections hunk hok
    unfold blindParseSectionsModel at hok
    split at hok
    · cases hok
    · dsimp only at hok
      split at hok
      · cases hok
      · rename_i hnoBad
        rcases hunk with ⟨pair, hpMem, hpOut, hunkLine⟩
        obtain ⟨hSome, hNone⟩ := blind_unambiguousUnknownLine_is_heading hunkLine
        let ann := ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars input)
        have hp2Mem : pair.2 ∈ (blindGroupSectionsAux none ann).map Prod.fst := by
          rw [blind_groupSectionsAux_headers_eq]
          simp only [List.nil_append]
          apply List.mem_filterMap.mpr
          refine ⟨pair, hpMem, ?_⟩
          cases ht : blindHeadingTitleChars? pair.2 with
          | none => simp [ht] at hSome
          | some _ => simp [hpOut]
        obtain ⟨ch, hchMem, hchFst⟩ := List.mem_map.mp hp2Mem
        have hf := List.find?_eq_none.mp hnoBad ch hchMem
        rw [hchFst, hNone] at hf
        exact hf rfl
  · intro input herr hbal
    unfold blindParseSectionsModel at herr
    unfold ParseSectionsIntent.hasBalancedBacktickFences at hbal
    rw [hbal] at herr
    simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte] at herr
    split at herr
    · cases herr
    · split at herr
      · cases herr
      · split at herr
        · cases herr
        · cases herr
  · intro input msg herr
    unfold blindParseSectionsModel at herr
    split at herr
    · cases herr
    · dsimp only at herr
      split at herr
      · rename_i bad hfind
        cases herr
        have hbadMem := List.mem_of_find?_eq_some hfind
        have hbadNone : (blindHeadingKind? bad.1).isNone = true := by
          have h := List.find?_some hfind
          simpa using h
        have hhkNone : blindHeadingKind? bad.1 = none := by
          cases hh : blindHeadingKind? bad.1 with
          | none => rfl
          | some _ => simp [hh] at hbadNone
        let ann := ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars input)
        have hinfo := blind_groupSectionsAux_hdr_mem none ann (fun _ _ h => by cases h) bad hbadMem
        rcases hinfo with ⟨hheadMem, htitleSome, _⟩
        simp only [List.not_mem_nil, false_or] at hheadMem
        have hlinesAnn : ∀ pair ∈ ann, pair.2 ∈ ParseSectionsIntent.linesChars input := by
          intro pair hpair
          have hm := List.mem_map_of_mem (f := Prod.snd) hpair
          rw [blind_annotateFenceLines_map_snd] at hm
          exact hm
        have hnlBad : '\n' ∉ bad.1 :=
          blind_linesChars_no_nl input bad.1 (hlinesAnn (.outside, bad.1) hheadMem)
        have hstarts : ParseSectionsIntent.startsWithHashAfterSpaces bad.1 = true := by
          cases ht : blindHeadingTitleChars? bad.1 with
          | none => simp [ht] at htitleSome
          | some t => exact stripAllTrailingCR_startsWithHash ht
        refine ⟨(.outside, bad.1), hheadMem, (fun h => by cases h), hstarts, ?_, ?_⟩
        · intro k hrec
          have hhk := (blind_lineRecognizedAs_iff hnlBad k).mp hrec
          rw [hhkNone] at hhk
          cases hhk
        · exact Or.inl (by simp [String.toList_ofList])
      · split at herr
        · cases herr
        · split at herr
          · cases herr
          · cases herr
  · intro input k herr
    unfold blindParseSectionsModel at herr
    split at herr
    · cases herr
    · dsimp only at herr
      split at herr
      · cases herr
      · split at herr
        · rename_i dupK hfind
          cases herr
          have hge : (((blindGroupSectionsAux none
              (ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars input))).filterMap
              fun p => (blindHeadingKind? p.1).map fun k => (k, p.2)).map Prod.fst).count k ≥ 2 := by
            have h := List.find?_some hfind
            simpa using h
          let ann := ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars input)
          rw [blind_kinds_eq_ann_filterMap ann] at hge
          have hlinesAnn : ∀ pair ∈ ann, '\n' ∉ pair.2 := by
            intro pair hpair
            have hm := List.mem_map_of_mem (f := Prod.snd) hpair
            rw [blind_annotateFenceLines_map_snd] at hm
            exact blind_linesChars_no_nl input pair.2 hm
          unfold ParseSectionsIntent.hasDuplicateRecognizedHeading
          apply hasTwoMatches_of_map ann _ hge
          intro p hp hfp
          cases hst : p.1 with
          | outside =>
            simp only [hst, beq_self_eq_true, ↓reduceIte] at hfp
            exact ⟨(fun h => by cases h), (blind_lineRecognizedAs_iff (hlinesAnn p hp) k).mpr hfp⟩
          | inside => simp [hst] at hfp
          | ambiguous => simp [hst] at hfp
        · split at herr
          · cases herr
          · cases herr
  · intro input k herr
    unfold blindParseSectionsModel at herr
    split at herr
    · cases herr
    · dsimp only at herr
      split at herr
      · cases herr
      · split at herr
        · cases herr
        · split at herr
          · rename_i emptyP hfind
            cases herr
            have hempMem := List.mem_of_find?_eq_some hfind
            have hempBool : (ParseSectionsIntent.trimChars (blindJoinCharLines emptyP.2).toList).isEmpty = true := by
              have h := List.find?_some hfind
              simpa using h
            have hnil : ParseSectionsIntent.trimChars (blindJoinCharLines emptyP.2).toList = [] :=
              List.isEmpty_iff.mp hempBool
            have hblankLines := (blindJoinCharLines_trim_nil_iff emptyP.2).mp hnil
            obtain ⟨ch, hchMem, hchEq⟩ := List.mem_filterMap.mp hempMem
            cases hhk : blindHeadingKind? ch.1 with
            | none => simp [hhk] at hchEq
            | some k' =>
              simp only [hhk, Option.map_some, Option.some.injEq] at hchEq
              have hkEq : emptyP.1 = k' := (Prod.mk.inj hchEq).1.symm
              have hbEq : emptyP.2 = ch.2 := (Prod.mk.inj hchEq).2.symm
              rw [hkEq] at ⊢
              rw [hbEq] at hblankLines
              let ann := ParseSectionsIntent.annotateFenceLines .outside (ParseSectionsIntent.linesChars input)
              have hlinesAnn : ∀ pair ∈ ann, '\n' ∉ pair.2 := by
                intro pair hpair
                have hm := List.mem_map_of_mem (f := Prod.snd) hpair
                rw [blind_annotateFenceLines_map_snd] at hm
                exact blind_linesChars_no_nl input pair.2 hm
              rcases blind_groupSectionsAux_empty_hasEmpty none ann hlinesAnn ch.1 ch.2 k' hhk
                  hblankLines hchMem with hfalse | hres
              · exact hfalse.elim
              · exact hres
          · cases herr

theorem parseSections_blind_separates :
    blindParseSectionsRecord.Meets blindParseSectionsModel ∧
      ¬ parseSectionsRecord.Meets blindParseSectionsModel := by
  refine ⟨blindParseSectionsModel_meets, fun hmine => ?_⟩
  have hok : blindParseSectionsModel trailingSpaceCloseFenceInput = .ok [] := rfl
  have hv := hmine.2 _ List.mem_cons_self trailingSpaceCloseFenceInput [] hok
  exact validSections_and_refusal_disjoint hv
    (.unclosedCodeFence (by rw [trailingSpaceCloseFence_raw]; decide))




def formalProofPartialNoObligSectionsReport : Report where
  header :=
    { status := .partial_
      mode := .formalProof
      executed := true
      tooling := "Lean 4.36.0"
      obligationsDischarged := 2
      repairRoundsUsed := 3 }
  sections :=
    [ ⟨.framework, "ok"⟩
    , ⟨.executionEvidence, "ok"⟩
    , ⟨.trustedComputingBase, "ok"⟩
    , ⟨.globalLimits, "ok"⟩
    , ⟨.falsificationProtocol, "ok"⟩
    , ⟨.failClosedDiagnosis, "ok"⟩
    , ⟨.iterationLog, "ok"⟩ ]

theorem formalProofPartialNoObligSectionsReport_valid :
    ValidReport formalProofPartialNoObligSectionsReport := by
  refine ⟨by decide, by decide, ?_, by decide, (fun h => by cases h), by decide,
    (fun h => by cases h), (fun _ => Or.inl rfl), by decide, ?_, ?_⟩
  · refine ⟨by decide, fun c hc => ?_, by decide, by decide⟩
    simp only [formalProofPartialNoObligSectionsReport, String.reduceToList, List.mem_cons,
      List.not_mem_nil, or_false] at hc
    rcases hc with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
  · intro s hs
    simp only [formalProofPartialNoObligSectionsReport, List.mem_cons, List.not_mem_nil, or_false] at hs
    rcases hs with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      exact ⟨'o', by decide, by decide⟩
  · intro k hk
    cases k <;> simp [formalProofPartialNoObligSectionsReport, RequiredSection] at hk ⊢

theorem validateReport_separates_blind :
    validateReportRecord.Meets validateReportModel ∧
      ¬ blindValidateReportRecord.Meets validateReportModel := by
  refine ⟨validateReportModel_meets, fun hblind => ?_⟩
  have hok : validateReportModel formalProofPartialNoObligSectionsReport = .ok () :=
    validateReport_healthy_owed validateReportModel formalProofPartialNoObligSectionsReport
      validateReportModel_meets
      ((validReport_iff_healthy _).mp formalProofPartialNoObligSectionsReport_valid)
  have hprop := hblind.2
    { name := "requires minimality section"
      holds := fun validateReport =>
        ∀ r, ¬ ValidateReportIntent.hasSection r.sections .minimality →
          ValidateReportIntent.isRejected (validateReport r) }
    (by simp [blindValidateReportRecord, ValidateReportIntent.validateReportIntent])
  have hnoMin : ¬ ValidateReportIntent.hasSection formalProofPartialNoObligSectionsReport.sections .minimality := by
    rintro ⟨s, hs, hk⟩
    simp only [formalProofPartialNoObligSectionsReport, List.mem_cons, List.not_mem_nil, or_false] at hs
    rcases hs with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> cases hk
  obtain ⟨err, herr⟩ := hprop formalProofPartialNoObligSectionsReport hnoMin
  rw [hok] at herr
  cases herr

noncomputable def blindValidateReportModel : ValidateReportFn :=
  open Classical in
  fun r =>
    if h : ∃ err, ValidateReportIntent.errorWitnessesFault r err then
      .error (Classical.choose h)
    else
      .ok ()

theorem blindValidateReportModel_meets :
    blindValidateReportRecord.Meets blindValidateReportModel := by
  have rejOf : ∀ r err, ValidateReportIntent.errorWitnessesFault r err →
      ValidateReportIntent.isRejected (blindValidateReportModel r) := by
    intro r err herr
    have hex : ∃ e, ValidateReportIntent.errorWitnessesFault r e := ⟨err, herr⟩
    exact ⟨Classical.choose hex, by simp [blindValidateReportModel, hex]⟩
  refine ⟨(fun _ h => nomatch h), fun p hp => ?_⟩
  simp only [blindValidateReportRecord, ValidateReportIntent.validateReportIntent,
    List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
    rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact fun r h => rejOf r (.obligationsOutOfRange r.header.obligationsDischarged) ⟨rfl, h⟩
  · exact fun r h => rejOf r (.repairRoundsOutOfRange r.header.repairRoundsUsed) ⟨rfl, h⟩
  · exact fun r h => rejOf r (.invalidTooling r.header.tooling) ⟨rfl, fun hw => hw.1 h⟩
  · exact fun r h1 h2 => rejOf r (.unexecutedNonNoneTooling r.header.tooling) ⟨rfl, h1, h2⟩
  · exact fun r h1 h2 => rejOf r .verifiedWithoutExecution ⟨h1, h2⟩
  · exact fun r h1 h2 => rejOf r .verifiedWithNoneTooling ⟨h1, h2⟩
  · exact fun r h1 h2 => rejOf r (.verifiedIncompleteObligations r.header.obligationsDischarged) ⟨h1, rfl, h2⟩
  · exact fun r h1 h2 => rejOf r (.nonVerifiedFullObligations r.header.status) ⟨rfl, h1, h2⟩
  · exact fun r kind h => rejOf r (.duplicateSection kind) h
  · exact fun r kind h => rejOf r (.emptySectionBody kind) h
  · exact fun r h => rejOf r (.missingRequiredSection .framework) ⟨trivial, h⟩
  · exact fun r h1 h2 => rejOf r (.missingRequiredSection .executionEvidence) ⟨h1, h2⟩
  · exact fun r h1 h2 => rejOf r (.missingRequiredSection .codePremiseChecks) ⟨h1, h2⟩
  · exact fun r h => rejOf r (.missingRequiredSection .minimality) ⟨trivial, h⟩
  · exact fun r h1 h2 => rejOf r (.missingRequiredSection .localRigidity) ⟨h1, h2⟩
  · exact fun r h => rejOf r (.missingRequiredSection .novelReach) ⟨trivial, h⟩
  · exact fun r h => rejOf r (.missingRequiredSection .trustedComputingBase) ⟨trivial, h⟩
  · exact fun r h => rejOf r (.missingRequiredSection .globalLimits) ⟨trivial, h⟩
  · exact fun r h => rejOf r (.missingRequiredSection .falsificationProtocol) ⟨trivial, h⟩
  · exact fun r h1 h2 => rejOf r (.missingRequiredSection .failClosedDiagnosis) ⟨h1, h2⟩
  · intro r err herr
    dsimp [blindValidateReportModel] at herr
    split at herr
    · rename_i hex
      cases herr
      exact Classical.choose_spec hex
    · cases herr
  · intro r hc
    rcases hc with ⟨hob, hrep, htool, hunex, hexecTool, hverExec, hverIff, hnodup, hnonemp, hreq⟩
    have hno : ¬ ∃ err, ValidateReportIntent.errorWitnessesFault r err := by
      rintro ⟨err, herr⟩
      cases err with
      | obligationsOutOfRange c => exact herr.2 (herr.1 ▸ hob)
      | repairRoundsOutOfRange n => exact herr.2 (herr.1 ▸ hrep)
      | invalidTooling v => exact herr.2 (herr.1 ▸ htool)
      | unexecutedNonNoneTooling v =>
        rcases herr with ⟨rfl, hexF, hnn⟩
        have hnoneEq := hunex hexF
        rw [hnoneEq] at hnn
        exact hnn (by unfold ValidateReportIntent.isNoneTooling; decide)
      | verifiedWithoutExecution =>
        have := hverExec herr.1
        rw [herr.2] at this
        cases this
      | verifiedWithNoneTooling =>
        exact hexecTool (hverExec herr.1) herr.2
      | verifiedIncompleteObligations c =>
        rcases herr with ⟨hst, rfl, hlt⟩
        have hfive := hverIff.mp hst
        omega
      | nonVerifiedFullObligations st =>
        rcases herr with ⟨rfl, hne, hfive⟩
        exact hne (hverIff.mpr hfive)
      | earlyStopOnVerified => cases herr
      | prematureFormalProofExit => cases herr
      | duplicateSection k => exact hnodup k herr
      | emptySectionBody k => exact hnonemp k herr
      | missingRequiredSection k => exact herr.2 (hreq k herr.1)
    simp [ValidateReportIntent.isAccepted, blindValidateReportModel, hno]

theorem validateReport_blind_separates :
    blindValidateReportRecord.Meets blindValidateReportModel ∧
      ¬ validateReportRecord.Meets blindValidateReportModel := by
  refine ⟨blindValidateReportModel_meets, fun hmine => ?_⟩
  have hok : blindValidateReportModel formalProofPartialNoObligSectionsReport = .ok () :=
    validateReport_healthy_owed blindValidateReportModel formalProofPartialNoObligSectionsReport
      hmine ((validReport_iff_healthy _).mp formalProofPartialNoObligSectionsReport_valid)
  have hnoMin : ¬ ValidateReportIntent.hasSection formalProofPartialNoObligSectionsReport.sections .minimality := by
    rintro ⟨s, hs, hk⟩
    simp only [formalProofPartialNoObligSectionsReport, List.mem_cons, List.not_mem_nil, or_false] at hs
    rcases hs with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> cases hk
  have herr : ∃ err, ValidateReportIntent.errorWitnessesFault formalProofPartialNoObligSectionsReport err :=
    ⟨.missingRequiredSection .minimality, ⟨trivial, hnoMin⟩⟩
  simp [blindValidateReportModel, herr] at hok

noncomputable def parseHeaderBlindComparison : LeanIntent.BlindComparison parseHeaderRecord :=
  .records blindParseHeaderRecord
    (.separates parseHeaderModel parseHeader_separates_blind)
    (.separates blindParseHeaderModel parseHeader_blind_separates)

noncomputable def parseSectionsBlindComparison : LeanIntent.BlindComparison parseSectionsRecord :=
  .records blindParseSectionsRecord
    (.separates parseSectionsModel parseSections_separates_blind)
    (.separates blindParseSectionsModel parseSections_blind_separates)

noncomputable def validateReportBlindComparison : LeanIntent.BlindComparison validateReportRecord :=
  .records blindValidateReportRecord
    (.separates validateReportModel validateReport_separates_blind)
    (.separates blindValidateReportModel validateReport_blind_separates)

end HardToVarySpecification.Comparison
