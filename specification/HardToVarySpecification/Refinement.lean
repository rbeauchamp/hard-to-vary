module

public import LeanIntent.Refinement
public import HardToVary.Header
public import HardToVary.Sections
public import HardToVary.Validate
public import HardToVarySpecification.Records

@[expose] public section

namespace HardToVarySpecification.Refinement

open LeanIntent
open HardToVary
open HardToVarySpecification.Records

theorem header_stripTrailingCR_eq (cs : List Char) :
    String.ofList (HardToVary.Header.stripTrailingCR cs) =
      Records.stripTrailingCR (String.ofList cs) := by
  unfold HardToVary.Header.stripTrailingCR Records.stripTrailingCR
  simp only [String.toList_ofList]
  cases h : cs.reverse with
  | nil => rfl
  | cons c rest =>
    by_cases hcr : c = '\r'
    · subst hcr; rfl
    · simp [hcr]

theorem header_splitLinesAux_eq (acc rest : List Char) :
    HardToVary.Header.splitLinesAux acc rest =
      (Records.splitLinesChars acc rest).map Records.stripTrailingCR := by
  induction rest generalizing acc with
  | nil =>
    simp [HardToVary.Header.splitLinesAux, Records.splitLinesChars, header_stripTrailingCR_eq]
  | cons c cs ih =>
    by_cases hnl : c = '\n'
    · subst hnl
      simp [HardToVary.Header.splitLinesAux, Records.splitLinesChars,
        header_stripTrailingCR_eq, ih]
    · have h1 : HardToVary.Header.splitLinesAux acc (c :: cs) =
          HardToVary.Header.splitLinesAux (c :: acc) cs := by
        conv => lhs; unfold HardToVary.Header.splitLinesAux
        split <;> rename_i heq
        · cases heq
        · exfalso; exact hnl (List.cons.inj heq).1
        · cases heq; rfl
      have h2 : Records.splitLinesChars acc (c :: cs) =
          Records.splitLinesChars (c :: acc) cs := by
        conv => lhs; unfold Records.splitLinesChars
        split <;> rename_i heq
        · cases heq
        · exfalso; exact hnl (List.cons.inj heq).1
        · cases heq; rfl
      rw [h1, h2, ih]

theorem header_splitLines_eq (s : String) :
    HardToVary.Header.splitLines s = Records.splitLines s :=
  header_splitLinesAux_eq [] s.toList

theorem header_splitColonSpaceAux_eq (acc rest : List Char) :
    HardToVary.Header.splitColonSpaceAux acc rest = Records.splitKeyValueChars acc rest := by
  induction rest generalizing acc with
  | nil => rfl
  | cons c cs ih =>
    by_cases hc : c = ':'
    · subst hc
      cases cs with
      | nil => rfl
      | cons c2 cs2 =>
        by_cases h2 : c2 = ' '
        · subst h2; rfl
        · have h1 : HardToVary.Header.splitColonSpaceAux acc (':' :: c2 :: cs2) = none := by
            conv => lhs; unfold HardToVary.Header.splitColonSpaceAux
            split <;> rename_i heq
            · cases heq
            · exfalso; exact h2 (List.cons.inj (List.cons.inj heq).2).1
            · rfl
            · cases heq; contradiction
          have h2' : Records.splitKeyValueChars acc (':' :: c2 :: cs2) = none := by
            conv => lhs; unfold Records.splitKeyValueChars
            split <;> rename_i heq
            · cases heq
            · exfalso; exact h2 (List.cons.inj (List.cons.inj heq).2).1
            · rfl
            · cases heq; contradiction
          rw [h1, h2']
    · have h1 : HardToVary.Header.splitColonSpaceAux acc (c :: cs) =
          HardToVary.Header.splitColonSpaceAux (c :: acc) cs := by
        conv => lhs; unfold HardToVary.Header.splitColonSpaceAux
        split <;> rename_i heq
        · cases heq
        · exfalso; exact hc (List.cons.inj heq).1
        · exfalso; exact hc (List.cons.inj heq).1
        · cases heq; rfl
      have h2 : Records.splitKeyValueChars acc (c :: cs) =
          Records.splitKeyValueChars (c :: acc) cs := by
        conv => lhs; unfold Records.splitKeyValueChars
        split <;> rename_i heq
        · cases heq
        · exfalso; exact hc (List.cons.inj heq).1
        · exfalso; exact hc (List.cons.inj heq).1
        · cases heq; rfl
      rw [h1, h2, ih]

theorem header_splitKeyValue_eq (line : String) :
    HardToVary.Header.splitKeyValue line = Records.splitKeyValue line :=
  header_splitColonSpaceAux_eq [] line.toList

theorem header_splitAtClosingFence_none (revBody rest : List String)
    (h : HardToVary.Header.splitAtClosingFenceAux revBody rest = none) :
    "```" ∉ rest := by
  induction rest generalizing revBody with
  | nil => exact List.not_mem_nil
  | cons line tail ih =>
    unfold HardToVary.Header.splitAtClosingFenceAux at h
    by_cases heq : line = "```"
    · subst heq; simp at h
    · have hbeq : (line == "```") = false := beq_eq_false_iff_ne.mpr heq
      simp only [hbeq, Bool.false_eq_true, ↓reduceIte] at h
      intro hmem
      rcases List.mem_cons.mp hmem with rfl | htail
      · exact heq rfl
      · exact ih (line :: revBody) h htail

theorem header_splitAtClosingFence_some (revBody rest body tail : List String)
    (hrev : "```" ∉ revBody)
    (h : HardToVary.Header.splitAtClosingFenceAux revBody rest = some (body, tail)) :
    revBody.reverse ++ rest = body ++ "```" :: tail ∧ "```" ∉ body := by
  induction rest generalizing revBody with
  | nil => simp [HardToVary.Header.splitAtClosingFenceAux] at h
  | cons line rest' ih =>
    unfold HardToVary.Header.splitAtClosingFenceAux at h
    by_cases heq : line = "```"
    · subst heq
      simp only [beq_self_eq_true, ↓reduceIte, Option.some.injEq, Prod.mk.injEq] at h
      rcases h with ⟨rfl, rfl⟩
      exact ⟨rfl, fun hm => hrev (List.mem_reverse.mp hm)⟩
    · have hbeq : (line == "```") = false := beq_eq_false_iff_ne.mpr heq
      simp only [hbeq, Bool.false_eq_true, ↓reduceIte] at h
      have hrev' : "```" ∉ line :: revBody := by
        intro hm
        rcases List.mem_cons.mp hm with h1 | h2
        · exact heq h1.symm
        · exact hrev h2
      obtain ⟨happ, hnotin⟩ := ih (line :: revBody) hrev' h
      refine ⟨?_, hnotin⟩
      simpa [List.reverse_cons, List.append_assoc] using happ

theorem header_parseBodyPairs_ok (body : List String) (kvs : List (String × String))
    (h : HardToVary.Header.parseBodyPairs body = .ok kvs) :
    body.map Records.splitKeyValue = kvs.map some ∧
      body.filterMap Records.splitKeyValue = kvs := by
  induction body generalizing kvs with
  | nil =>
    simp [HardToVary.Header.parseBodyPairs] at h
    subst h
    exact ⟨rfl, rfl⟩
  | cons line rest ih =>
    unfold HardToVary.Header.parseBodyPairs at h
    rw [header_splitKeyValue_eq] at h
    cases hkv : Records.splitKeyValue line with
    | none => simp [hkv] at h
    | some kv =>
      simp only [hkv] at h
      cases hrest : HardToVary.Header.parseBodyPairs rest with
      | error err => simp [hrest] at h
      | ok restKvs =>
        simp only [hrest, Except.ok.injEq] at h
        subst h
        obtain ⟨hmap, hfm⟩ := ih restKvs hrest
        exact ⟨by simp [hkv, hmap], by simp [hkv, hfm]⟩

theorem header_parseBodyPairs_error (body : List String) (err : HeaderError)
    (h : HardToVary.Header.parseBodyPairs body = .error err) :
    ∃ line ∈ body, err = .malformedLine line ∧ Records.splitKeyValue line = none := by
  induction body with
  | nil => simp [HardToVary.Header.parseBodyPairs] at h
  | cons line rest ih =>
    unfold HardToVary.Header.parseBodyPairs at h
    rw [header_splitKeyValue_eq] at h
    cases hkv : Records.splitKeyValue line with
    | none =>
      simp only [hkv, Except.error.injEq] at h
      exact ⟨line, List.mem_cons_self, h.symm, hkv⟩
    | some kv =>
      simp only [hkv] at h
      cases hrest : HardToVary.Header.parseBodyPairs rest with
      | ok _ => simp [hrest] at h
      | error e =>
        simp only [hrest, Except.error.injEq] at h
        subst h
        obtain ⟨l, hl, herr, hnone⟩ := ih hrest
        exact ⟨l, List.mem_cons_of_mem _ hl, herr, hnone⟩

theorem header_checkAllowedKeys_ok (kvs : List (String × String))
    (h : HardToVary.Header.checkAllowedKeys kvs = .ok ()) :
    ∀ kv ∈ kvs, kv.1 ∈ Records.allowedHeaderKeys := by
  induction kvs with
  | nil => intro _ hm; cases hm
  | cons kv rest ih =>
    rcases kv with ⟨k, v⟩
    unfold HardToVary.Header.checkAllowedKeys at h
    cases hmem : HardToVary.Header.allowedKeys.contains k with
    | true =>
      simp only [hmem, ↓reduceIte] at h
      intro x hx
      rcases List.mem_cons.mp hx with rfl | htail
      · exact List.contains_iff_mem.mp hmem
      · exact ih h x htail
    | false => rw [hmem] at h; simp at h

theorem header_checkAllowedKeys_error (kvs : List (String × String)) (err : HeaderError)
    (h : HardToVary.Header.checkAllowedKeys kvs = .error err) :
    ∃ kv ∈ kvs, err = .unknownKey kv.1 ∧ kv.1 ∉ Records.allowedHeaderKeys := by
  induction kvs with
  | nil => simp [HardToVary.Header.checkAllowedKeys] at h
  | cons kv rest ih =>
    rcases kv with ⟨k, v⟩
    unfold HardToVary.Header.checkAllowedKeys at h
    by_cases hmem : HardToVary.Header.allowedKeys.contains k = true
    · simp only [hmem, ↓reduceIte] at h
      obtain ⟨x, hx, he, hnot⟩ := ih h
      exact ⟨x, List.mem_cons_of_mem _ hx, he, hnot⟩
    · have hfalse : HardToVary.Header.allowedKeys.contains k = false :=
        Bool.eq_false_iff.mpr hmem
      simp only [hfalse, Bool.false_eq_true, ↓reduceIte, Except.error.injEq] at h
      exact ⟨(k, v), List.mem_cons_self, h.symm, fun hm => hmem (List.contains_iff_mem.mpr hm)⟩

theorem nodup_of_count_lt_two {α : Type} [DecidableEq α] (xs : List α)
    (h : ∀ x ∈ xs, xs.count x < 2) : xs.Nodup := by
  induction xs with
  | nil => exact List.nodup_nil
  | cons a rest ih =>
    rw [List.nodup_cons]
    refine ⟨?_, ih (fun x hx => ?_)⟩
    · intro hm
      have hpos : 0 < rest.count a := List.count_pos_iff.mpr hm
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

theorem header_checkNoDuplicateKeys_ok (allKeys ks : List String)
    (h : HardToVary.Header.checkNoDuplicateKeys allKeys ks = .ok ()) :
    ∀ k ∈ ks, allKeys.count k < 2 := by
  induction ks with
  | nil => intro _ hm; cases hm
  | cons k rest ih =>
    unfold HardToVary.Header.checkNoDuplicateKeys at h
    by_cases hge : allKeys.count k ≥ 2
    · simp [hge] at h
    · simp only [hge, ↓reduceIte] at h
      intro x hx
      rcases List.mem_cons.mp hx with rfl | htail
      · omega
      · exact ih h x htail

theorem header_checkNoDuplicateKeys_error (allKeys ks : List String) (err : HeaderError)
    (h : HardToVary.Header.checkNoDuplicateKeys allKeys ks = .error err) :
    ∃ k, err = .duplicateKey k ∧ allKeys.count k ≥ 2 := by
  induction ks with
  | nil => simp [HardToVary.Header.checkNoDuplicateKeys] at h
  | cons k rest ih =>
    unfold HardToVary.Header.checkNoDuplicateKeys at h
    by_cases hge : allKeys.count k ≥ 2
    · simp only [hge, ↓reduceIte, Except.error.injEq] at h
      exact ⟨k, h.symm, hge⟩
    · simp only [hge, ↓reduceIte] at h
      exact ih h

theorem header_lookupKey_some (kvs : List (String × String)) (k v : String)
    (h : HardToVary.Header.lookupKey kvs k = some v) :
    (k, v) ∈ kvs := by
  unfold HardToVary.Header.lookupKey at h
  cases hf : kvs.find? (fun kv => kv.1 == k) with
  | none => simp [hf] at h
  | some kv =>
    simp only [hf, Option.map_some, Option.some.injEq] at h
    have hmem := List.mem_of_find?_eq_some hf
    have heq : kv.1 = k := by
      have hs := List.find?_some hf
      simpa using hs
    rcases kv with ⟨k', v'⟩
    simp only at heq h
    subst heq h
    exact hmem

theorem header_lookupKey_none (kvs : List (String × String)) (k : String)
    (h : HardToVary.Header.lookupKey kvs k = none) :
    k ∉ kvs.map Prod.fst := by
  unfold HardToVary.Header.lookupKey at h
  cases hf : kvs.find? (fun kv => kv.1 == k) with
  | some kv => simp [hf] at h
  | none =>
    intro hm
    obtain ⟨kv, hkvMem, hkvFst⟩ := List.mem_map.mp hm
    have hneq := List.find?_eq_none.mp hf kv hkvMem
    exact hneq (by simp [hkvFst])

theorem list_getLast?_eq_reverse_head? {α : Type} (xs : List α) :
    xs.getLast? = xs.reverse.head? := by
  induction xs with
  | nil => rfl
  | cons a rest ih =>
    cases rest with
    | nil => rfl
    | cons b tail =>
      simp only [List.getLast?_cons_cons, List.reverse_cons]
      rw [ih]
      cases hrev : (b :: tail).reverse with
      | nil =>
        have : b :: tail = [] := by simpa using congrArg List.reverse hrev
        cases this
      | cons d ds => rw [← List.reverse_cons, hrev]; rfl

theorem header_isControlChar_eq_false_iff (c : Char) :
    HardToVary.Header.isControlChar c = false ↔ 32 ≤ c.toNat ∧ c.toNat ≠ 127 := by
  unfold HardToVary.Header.isControlChar
  simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not, beq_eq_false_iff_ne]
  constructor <;> rintro ⟨h1, h2⟩ <;> exact ⟨by omega, h2⟩

theorem header_isValidToolingString_iff (s : String) :
    HardToVary.Header.isValidToolingString s = true ↔ Records.ValidToolingString s := by
  unfold HardToVary.Header.isValidToolingString Records.ValidToolingString
  rw [list_getLast?_eq_reverse_head?]
  cases hcs : s.toList with
  | nil =>
    have hs : s = "" := by
      have := congrArg String.ofList hcs
      simpa using this
    simp [hs]
  | cons first rest =>
    have hsNe : s ≠ "" := by
      intro heq
      subst heq
      simp at hcs
    have hrevNe : (first :: rest).reverse ≠ [] := by
      intro heq
      have := congrArg List.reverse heq
      simp at this
    cases hrev : (first :: rest).reverse with
    | nil => exact absurd hrev hrevNe
    | cons last rtail =>
      dsimp only
      rw [hrev]
      simp only [hsNe, ne_eq, not_false_eq_true, true_and, List.head?_cons, Option.map_some,
        Option.some.injEq, Bool.and_eq_true, List.all_eq_true, Bool.not_eq_true']
      constructor
      · rintro ⟨⟨hall, hfirst⟩, hlast⟩
        refine ⟨fun c hc => (header_isControlChar_eq_false_iff c).mp (hall c hc),
          by rw [hfirst]; decide, by rw [hlast]; decide⟩
      · rintro ⟨hall, hfirst, hlast⟩
        refine ⟨⟨fun c hc => (header_isControlChar_eq_false_iff c).mpr (hall c hc), ?_⟩, ?_⟩
        · cases hf : first.isWhitespace with
          | false => rfl
          | true => exact absurd hf hfirst
        · cases hl : last.isWhitespace with
          | false => rfl
          | true => exact absurd hl hlast

theorem parseStatusValue_eq (s : String) :
    HardToVary.Header.parseStatusValue s = Records.parseStatusValue s := by
  unfold HardToVary.Header.parseStatusValue Records.parseStatusValue
  split <;> simp_all

theorem parseModeValue_eq (s : String) :
    HardToVary.Header.parseModeValue s = Records.parseModeValue s := by
  unfold HardToVary.Header.parseModeValue Records.parseModeValue
  split <;> simp_all

theorem parseExecutedValue_eq (s : String) :
    HardToVary.Header.parseExecutedValue s = Records.parseExecutedValue s := by
  unfold HardToVary.Header.parseExecutedValue Records.parseExecutedValue
  split <;> simp_all

theorem parseObligationsValue_eq (s : String) :
    HardToVary.Header.parseObligationsValue s = Records.parseObligationsValue s := by
  unfold HardToVary.Header.parseObligationsValue Records.parseObligationsValue
  split <;> simp_all

theorem parseRepairRoundsValue_eq (s : String) :
    HardToVary.Header.parseRepairRoundsValue s = Records.parseRepairRoundsValue s := by
  unfold HardToVary.Header.parseRepairRoundsValue Records.parseRepairRoundsValue
  split <;> simp_all

theorem parseEarlyStopValue_eq (s : String) :
    HardToVary.Header.parseEarlyStopValue s = Records.parseEarlyStopValue s := by
  unfold HardToVary.Header.parseEarlyStopValue Records.parseEarlyStopValue
  split <;> simp_all

theorem parseHeader_meets : parseHeaderRecord.Meets HardToVary.Header.parseHeader := by
  refine ⟨(fun _ h => nomatch h), fun p hp => ?_⟩
  simp only [parseHeaderRecord, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with rfl | rfl
  · intro input hdr hok
    unfold HardToVary.Header.parseHeader at hok
    rw [header_splitLines_eq] at hok
    cases hsl : Records.splitLines input with
    | nil => simp [hsl] at hok
    | cons first rest =>
      rw [hsl] at hok
      by_cases hopen : first = "```yaml"
      · subst hopen
        dsimp only at hok
        cases hclose : HardToVary.Header.splitAtClosingFenceAux [] rest with
        | none => simp [hclose] at hok
        | some pair =>
          rcases pair with ⟨body, tail⟩
          simp only [hclose] at hok
          obtain ⟨hsplit, hnoFence⟩ := header_splitAtClosingFence_some [] rest body tail
            List.not_mem_nil hclose
          simp only [List.reverse_nil, List.nil_append] at hsplit
          rw [hsplit] at hsl
          cases hpairs : HardToVary.Header.parseBodyPairs body with
          | error _ => simp [hpairs] at hok
          | ok kvs =>
            simp only [hpairs] at hok
            obtain ⟨hmapKvs, _⟩ := header_parseBodyPairs_ok body kvs hpairs
            cases hallow : HardToVary.Header.checkAllowedKeys kvs with
            | error _ => simp [hallow] at hok
            | ok u =>
              cases u
              simp only [hallow] at hok
              have hallAllowed := header_checkAllowedKeys_ok kvs hallow
              cases hdup : HardToVary.Header.checkNoDuplicateKeys (kvs.map Prod.fst) (kvs.map Prod.fst) with
              | error _ => simp [hdup] at hok
              | ok u =>
                cases u
                simp only [hdup] at hok
                have hnd : (kvs.map Prod.fst).Nodup :=
                  nodup_of_count_lt_two _ (header_checkNoDuplicateKeys_ok _ _ hdup)
                cases hstL : HardToVary.Header.lookupKey kvs "STATUS" with
                | none => simp [hstL] at hok
                | some statusStr =>
                  simp only [hstL] at hok
                  cases hmdL : HardToVary.Header.lookupKey kvs "MODE" with
                  | none => simp [hmdL] at hok
                  | some modeStr =>
                    simp only [hmdL] at hok
                    cases hexL : HardToVary.Header.lookupKey kvs "EXECUTED" with
                    | none => simp [hexL] at hok
                    | some execStr =>
                      simp only [hexL] at hok
                      cases htlL : HardToVary.Header.lookupKey kvs "TOOLING" with
                      | none => simp [htlL] at hok
                      | some toolingStr =>
                        simp only [htlL] at hok
                        cases hobL : HardToVary.Header.lookupKey kvs "OBLIGATIONS_DISCHARGED" with
                        | none => simp [hobL] at hok
                        | some obStr =>
                          simp only [hobL] at hok
                          cases hrpL : HardToVary.Header.lookupKey kvs "REPAIR_ROUNDS_USED" with
                          | none => simp [hrpL] at hok
                          | some repStr =>
                            simp only [hrpL] at hok
                            cases hps : HardToVary.Header.parseStatusValue statusStr with
                            | none => simp [hps] at hok
                            | some st =>
                              simp only [hps] at hok
                              cases hpm : HardToVary.Header.parseModeValue modeStr with
                              | none => simp [hpm] at hok
                              | some md =>
                                simp only [hpm] at hok
                                cases hpe : HardToVary.Header.parseExecutedValue execStr with
                                | none => simp [hpe] at hok
                                | some ex =>
                                  simp only [hpe] at hok
                                  cases hvt : HardToVary.Header.isValidToolingString toolingStr with
                                  | false => simp [hvt] at hok
                                  | true =>
                                    simp only [hvt, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hok
                                    cases hunex : (ex == false && toolingStr != "none") with
                                    | true => rw [hunex] at hok; simp at hok
                                    | false =>
                                      simp only [hunex, Bool.false_eq_true, ↓reduceIte] at hok
                                      cases hpo : HardToVary.Header.parseObligationsValue obStr with
                                      | none => simp [hpo] at hok
                                      | some ob =>
                                        simp only [hpo] at hok
                                        cases hpr : HardToVary.Header.parseRepairRoundsValue repStr with
                                        | none => simp [hpr] at hok
                                        | some rep =>
                                          simp only [hpr] at hok
                                          have hstM := header_lookupKey_some kvs "STATUS" statusStr hstL
                                          have hmdM := header_lookupKey_some kvs "MODE" modeStr hmdL
                                          have hexM := header_lookupKey_some kvs "EXECUTED" execStr hexL
                                          have htlM := header_lookupKey_some kvs "TOOLING" toolingStr htlL
                                          have hobM := header_lookupKey_some kvs "OBLIGATIONS_DISCHARGED" obStr hobL
                                          have hrpM := header_lookupKey_some kvs "REPAIR_ROUNDS_USED" repStr hrpL
                                          have hallReq : ∀ k ∈ Records.requiredHeaderKeys, k ∈ kvs.map Prod.fst := by
                                            intro k hk
                                            simp only [Records.requiredHeaderKeys, List.mem_cons,
                                              List.not_mem_nil, or_false] at hk
                                            rcases hk with rfl | rfl | rfl | rfl | rfl | rfl
                                            · exact List.mem_map.mpr ⟨("STATUS", statusStr), hstM, rfl⟩
                                            · exact List.mem_map.mpr ⟨("MODE", modeStr), hmdM, rfl⟩
                                            · exact List.mem_map.mpr ⟨("EXECUTED", execStr), hexM, rfl⟩
                                            · exact List.mem_map.mpr ⟨("TOOLING", toolingStr), htlM, rfl⟩
                                            · exact List.mem_map.mpr ⟨("OBLIGATIONS_DISCHARGED", obStr), hobM, rfl⟩
                                            · exact List.mem_map.mpr ⟨("REPAIR_ROUNDS_USED", repStr), hrpM, rfl⟩
                                          have hexNone : ex = false → toolingStr = "none" := by
                                            intro hfalse
                                            apply Classical.byContradiction
                                            intro hne
                                            have : (ex == false && toolingStr != "none") = true := by
                                              simp [hfalse, bne_iff_ne, hne]
                                            rw [hunex] at this
                                            cases this
                                          cases hesL : HardToVary.Header.lookupKey kvs "EARLY_STOP" with
                                          | none =>
                                            simp only [hesL, Except.ok.injEq] at hok
                                            subst hok
                                            exact ⟨body, tail, kvs, statusStr, modeStr, execStr, obStr, repStr,
                                              hsl, hnoFence, hmapKvs, hallAllowed, hnd, hallReq,
                                              hstM, by rw [← parseStatusValue_eq]; exact hps,
                                              hmdM, by rw [← parseModeValue_eq]; exact hpm,
                                              hexM, by rw [← parseExecutedValue_eq]; exact hpe,
                                              htlM, (header_isValidToolingString_iff toolingStr).mp hvt,
                                              hexNone,
                                              hobM, by rw [← parseObligationsValue_eq]; exact hpo,
                                              hrpM, by rw [← parseRepairRoundsValue_eq]; exact hpr,
                                              Or.inl ⟨header_lookupKey_none kvs "EARLY_STOP" hesL, rfl⟩⟩
                                          | some esStr =>
                                            simp only [hesL] at hok
                                            cases hpes : HardToVary.Header.parseEarlyStopValue esStr with
                                            | none => simp [hpes] at hok
                                            | some es =>
                                              simp only [hpes, Except.ok.injEq] at hok
                                              subst hok
                                              have hesM := header_lookupKey_some kvs "EARLY_STOP" esStr hesL
                                              exact ⟨body, tail, kvs, statusStr, modeStr, execStr, obStr, repStr,
                                                hsl, hnoFence, hmapKvs, hallAllowed, hnd, hallReq,
                                                hstM, by rw [← parseStatusValue_eq]; exact hps,
                                                hmdM, by rw [← parseModeValue_eq]; exact hpm,
                                                hexM, by rw [← parseExecutedValue_eq]; exact hpe,
                                                htlM, (header_isValidToolingString_iff toolingStr).mp hvt,
                                                hexNone,
                                                hobM, by rw [← parseObligationsValue_eq]; exact hpo,
                                                hrpM, by rw [← parseRepairRoundsValue_eq]; exact hpr,
                                                Or.inr ⟨esStr, es, hesM,
                                                  by rw [← parseEarlyStopValue_eq]; exact hpes, rfl⟩⟩
      · have : HardToVary.Header.parseHeader input = .error .missingOpeningFence := by
          unfold HardToVary.Header.parseHeader
          rw [header_splitLines_eq, hsl]
          split <;> rename_i heq
          · exfalso; exact hopen (List.cons.inj heq).1
          · rfl
        unfold HardToVary.Header.parseHeader at this
        rw [header_splitLines_eq, hsl] at this
        rw [this] at hok
        cases hok
  · intro input err herr
    cases hsl : Records.splitLines input with
    | nil =>
      unfold HardToVary.Header.parseHeader at herr
      rw [header_splitLines_eq, hsl] at herr
      cases herr
      exact .missingOpeningFence (by rw [hsl]; simp)
    | cons first rest =>
      by_cases hopen : first = "```yaml"
      · subst hopen
        unfold HardToVary.Header.parseHeader at herr
        rw [header_splitLines_eq, hsl] at herr
        dsimp only at herr
        cases hclose : HardToVary.Header.splitAtClosingFenceAux [] rest with
        | none =>
          simp only [hclose, Except.error.injEq] at herr
          subst herr
          exact .missingClosingFence hsl (header_splitAtClosingFence_none [] rest hclose)
        | some pair =>
          rcases pair with ⟨body, tail⟩
          simp only [hclose] at herr
          obtain ⟨hsplit, hnoFence⟩ := header_splitAtClosingFence_some [] rest body tail
            List.not_mem_nil hclose
          simp only [List.reverse_nil, List.nil_append] at hsplit
          rw [hsplit] at hsl
          cases hpairs : HardToVary.Header.parseBodyPairs body with
          | error e =>
            simp only [hpairs, Except.error.injEq] at herr
            subst herr
            obtain ⟨line, hlineMem, rfl, hnone⟩ := header_parseBodyPairs_error body e hpairs
            exact .malformedLine hsl hnoFence hlineMem hnone
          | ok kvs =>
            simp only [hpairs] at herr
            obtain ⟨hmapKvs, hfmKvs⟩ := header_parseBodyPairs_ok body kvs hpairs
            cases hallow : HardToVary.Header.checkAllowedKeys kvs with
            | error e =>
              simp only [hallow, Except.error.injEq] at herr
              subst herr
              obtain ⟨kv, hkvMem, rfl, hnotReq⟩ := header_checkAllowedKeys_error kvs e hallow
              have hkvFm : kv ∈ body.filterMap Records.splitKeyValue := hfmKvs.symm ▸ hkvMem
              obtain ⟨line, hlineMem, hkvLine⟩ := List.mem_filterMap.mp hkvFm
              exact .unknownKey hsl hnoFence hlineMem hkvLine hnotReq
            | ok u =>
              cases u
              simp only [hallow] at herr
              cases hdup : HardToVary.Header.checkNoDuplicateKeys (kvs.map Prod.fst) (kvs.map Prod.fst) with
              | error e =>
                simp only [hdup, Except.error.injEq] at herr
                subst herr
                obtain ⟨k, rfl, hge⟩ := header_checkNoDuplicateKeys_error _ _ e hdup
                exact .duplicateKey hsl hnoFence (by rw [hfmKvs]; exact hge)
              | ok u =>
                cases u
                simp only [hdup] at herr
                cases hstL : HardToVary.Header.lookupKey kvs "STATUS" with
                | none =>
                  simp only [hstL, Except.error.injEq] at herr
                  subst herr
                  exact .missingKey hsl hnoFence (by decide)
                    (by rw [hfmKvs]; exact header_lookupKey_none kvs "STATUS" hstL)
                | some statusStr =>
                  simp only [hstL] at herr
                  cases hmdL : HardToVary.Header.lookupKey kvs "MODE" with
                  | none =>
                    simp only [hmdL, Except.error.injEq] at herr
                    subst herr
                    exact .missingKey hsl hnoFence (by decide)
                      (by rw [hfmKvs]; exact header_lookupKey_none kvs "MODE" hmdL)
                  | some modeStr =>
                    simp only [hmdL] at herr
                    cases hexL : HardToVary.Header.lookupKey kvs "EXECUTED" with
                    | none =>
                      simp only [hexL, Except.error.injEq] at herr
                      subst herr
                      exact .missingKey hsl hnoFence (by decide)
                        (by rw [hfmKvs]; exact header_lookupKey_none kvs "EXECUTED" hexL)
                    | some execStr =>
                      simp only [hexL] at herr
                      cases htlL : HardToVary.Header.lookupKey kvs "TOOLING" with
                      | none =>
                        simp only [htlL, Except.error.injEq] at herr
                        subst herr
                        exact .missingKey hsl hnoFence (by decide)
                          (by rw [hfmKvs]; exact header_lookupKey_none kvs "TOOLING" htlL)
                      | some toolingStr =>
                        simp only [htlL] at herr
                        cases hobL : HardToVary.Header.lookupKey kvs "OBLIGATIONS_DISCHARGED" with
                        | none =>
                          simp only [hobL, Except.error.injEq] at herr
                          subst herr
                          exact .missingKey hsl hnoFence (by decide)
                            (by rw [hfmKvs]; exact header_lookupKey_none kvs "OBLIGATIONS_DISCHARGED" hobL)
                        | some obStr =>
                          simp only [hobL] at herr
                          cases hrpL : HardToVary.Header.lookupKey kvs "REPAIR_ROUNDS_USED" with
                          | none =>
                            simp only [hrpL, Except.error.injEq] at herr
                            subst herr
                            exact .missingKey hsl hnoFence (by decide)
                              (by rw [hfmKvs]; exact header_lookupKey_none kvs "REPAIR_ROUNDS_USED" hrpL)
                          | some repStr =>
                            simp only [hrpL] at herr
                            cases hps : HardToVary.Header.parseStatusValue statusStr with
                            | none =>
                              simp only [hps, Except.error.injEq] at herr
                              subst herr
                              exact .invalidStatus hsl hnoFence
                                (by rw [hfmKvs]; exact header_lookupKey_some kvs "STATUS" statusStr hstL)
                                (by rw [← parseStatusValue_eq]; exact hps)
                            | some st =>
                              simp only [hps] at herr
                              cases hpm : HardToVary.Header.parseModeValue modeStr with
                              | none =>
                                simp only [hpm, Except.error.injEq] at herr
                                subst herr
                                exact .invalidMode hsl hnoFence
                                  (by rw [hfmKvs]; exact header_lookupKey_some kvs "MODE" modeStr hmdL)
                                  (by rw [← parseModeValue_eq]; exact hpm)
                              | some md =>
                                simp only [hpm] at herr
                                cases hpe : HardToVary.Header.parseExecutedValue execStr with
                                | none =>
                                  simp only [hpe, Except.error.injEq] at herr
                                  subst herr
                                  exact .invalidExecuted hsl hnoFence
                                    (by rw [hfmKvs]; exact header_lookupKey_some kvs "EXECUTED" execStr hexL)
                                    (by rw [← parseExecutedValue_eq]; exact hpe)
                                | some ex =>
                                  simp only [hpe] at herr
                                  cases hvt : HardToVary.Header.isValidToolingString toolingStr with
                                  | false =>
                                    simp only [hvt, Bool.not_false, ↓reduceIte, Except.error.injEq] at herr
                                    subst herr
                                    exact .invalidTooling hsl hnoFence
                                      (by rw [hfmKvs]; exact header_lookupKey_some kvs "TOOLING" toolingStr htlL)
                                      (fun hv => by
                                        have ht := (header_isValidToolingString_iff toolingStr).mpr hv
                                        rw [hvt] at ht
                                        cases ht)
                                  | true =>
                                    simp only [hvt, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at herr
                                    cases hunex : (ex == false && toolingStr != "none") with
                                    | true =>
                                      simp only [hunex, ↓reduceIte, Except.error.injEq] at herr
                                      subst herr
                                      have ⟨hexF, hne⟩ : ex = false ∧ toolingStr ≠ "none" := by
                                        simpa [Bool.and_eq_true, bne_iff_ne] using hunex
                                      subst hexF
                                      have hexStr : execStr = "false" := by
                                        unfold HardToVary.Header.parseExecutedValue at hpe
                                        split at hpe <;> simp_all
                                      subst hexStr
                                      exact .unexecutedNonNoneTooling hsl hnoFence
                                        (by rw [hfmKvs]; exact header_lookupKey_some kvs "EXECUTED" "false" hexL)
                                        (by rw [hfmKvs]; exact header_lookupKey_some kvs "TOOLING" toolingStr htlL)
                                        hne
                                    | false =>
                                      simp only [hunex, Bool.false_eq_true, ↓reduceIte] at herr
                                      cases hpo : HardToVary.Header.parseObligationsValue obStr with
                                      | none =>
                                        simp only [hpo, Except.error.injEq] at herr
                                        subst herr
                                        exact .invalidObligationsDischarged hsl hnoFence
                                          (by rw [hfmKvs]; exact header_lookupKey_some kvs "OBLIGATIONS_DISCHARGED" obStr hobL)
                                          (by rw [← parseObligationsValue_eq]; exact hpo)
                                      | some ob =>
                                        simp only [hpo] at herr
                                        cases hpr : HardToVary.Header.parseRepairRoundsValue repStr with
                                        | none =>
                                          simp only [hpr, Except.error.injEq] at herr
                                          subst herr
                                          exact .invalidRepairRoundsUsed hsl hnoFence
                                            (by rw [hfmKvs]; exact header_lookupKey_some kvs "REPAIR_ROUNDS_USED" repStr hrpL)
                                            (by rw [← parseRepairRoundsValue_eq]; exact hpr)
                                        | some rep =>
                                          simp only [hpr] at herr
                                          cases hesL : HardToVary.Header.lookupKey kvs "EARLY_STOP" with
                                          | none => simp [hesL] at herr
                                          | some esStr =>
                                            simp only [hesL] at herr
                                            cases hpes : HardToVary.Header.parseEarlyStopValue esStr with
                                            | none =>
                                              simp only [hpes, Except.error.injEq] at herr
                                              subst herr
                                              exact .invalidEarlyStop hsl hnoFence
                                                (by rw [hfmKvs]; exact header_lookupKey_some kvs "EARLY_STOP" esStr hesL)
                                                (by rw [← parseEarlyStopValue_eq]; exact hpes)
                                            | some es => simp [hpes] at herr
      · have hfail : HardToVary.Header.parseHeader input = .error .missingOpeningFence := by
          unfold HardToVary.Header.parseHeader
          rw [header_splitLines_eq, hsl]
          split <;> rename_i heq
          · exfalso; exact hopen (List.cons.inj heq).1
          · rfl
        rw [hfail] at herr
        cases herr
        exact .missingOpeningFence (by rw [hsl]; simp [hopen])

theorem parseHeader_fulfilled : parseHeaderRecord.Fulfilled HardToVary.Header.parseHeader :=
  fun _ => parseHeader_meets.2

theorem parseHeader_refines :
    Refines parseHeaderRecord id (fun f => f = HardToVary.Header.parseHeader) := by
  intro f hf
  subst hf
  exact parseHeader_fulfilled

theorem sections_joinLines_eq (xs : List String) :
    HardToVary.Sections.joinLines xs = Records.joinLines xs := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    cases rest with
    | nil => rfl
    | cons y ys =>
      simp [HardToVary.Sections.joinLines, Records.joinLines, ih]

theorem sections_hasNonWhitespace_iff (s : String) :
    HardToVary.Sections.hasNonWhitespace s = true ↔ Records.HasNonWhitespace s := by
  unfold HardToVary.Sections.hasNonWhitespace Records.HasNonWhitespace
  simp [List.any_eq_true, header_isControlChar_eq_false_iff]

def mapFenceState : HardToVary.Sections.FenceState → Records.FenceState
  | .outside => .outside
  | .inside k => .inside k
  | .invalid => .invalid

theorem sections_leadingSpaces_eq (cs : List Char) :
    HardToVary.Sections.leadingSpaces cs = Records.leadingSpaces cs := by
  induction cs with
  | nil => rfl
  | cons c rest ih =>
    by_cases hc : c = ' '
    · subst hc; simp [HardToVary.Sections.leadingSpaces, Records.leadingSpaces, ih]
    · have h1 : HardToVary.Sections.leadingSpaces (c :: rest) = 0 := by
        unfold HardToVary.Sections.leadingSpaces
        split <;> rename_i heq
        · exfalso; exact hc (List.cons.inj heq).1
        · rfl
      have h2 : Records.leadingSpaces (c :: rest) = 0 := by
        unfold Records.leadingSpaces
        split <;> rename_i heq
        · exfalso; exact hc (List.cons.inj heq).1
        · rfl
      rw [h1, h2]

theorem sections_leadingBackticks_eq (cs : List Char) :
    HardToVary.Sections.leadingBackticks cs = Records.leadingBackticks cs := by
  induction cs with
  | nil => rfl
  | cons c rest ih =>
    by_cases hc : c = '`'
    · subst hc; simp [HardToVary.Sections.leadingBackticks, Records.leadingBackticks, ih]
    · have h1 : HardToVary.Sections.leadingBackticks (c :: rest) = 0 := by
        unfold HardToVary.Sections.leadingBackticks
        split <;> rename_i heq
        · exfalso; exact hc (List.cons.inj heq).1
        · rfl
      have h2 : Records.leadingBackticks (c :: rest) = 0 := by
        unfold Records.leadingBackticks
        split <;> rename_i heq
        · exfalso; exact hc (List.cons.inj heq).1
        · rfl
      rw [h1, h2]

theorem sections_leadingTildes_eq (cs : List Char) :
    HardToVary.Sections.leadingTildes cs = Records.leadingTildes cs := by
  induction cs with
  | nil => rfl
  | cons c rest ih =>
    by_cases hc : c = '~'
    · subst hc; simp [HardToVary.Sections.leadingTildes, Records.leadingTildes, ih]
    · have h1 : HardToVary.Sections.leadingTildes (c :: rest) = 0 := by
        unfold HardToVary.Sections.leadingTildes
        split <;> rename_i heq
        · exfalso; exact hc (List.cons.inj heq).1
        · rfl
      have h2 : Records.leadingTildes (c :: rest) = 0 := by
        unfold Records.leadingTildes
        split <;> rename_i heq
        · exfalso; exact hc (List.cons.inj heq).1
        · rfl
      rw [h1, h2]

theorem sections_fenceOpen_eq (line : String) :
    HardToVary.Sections.fenceOpen? line = Records.fenceOpen? line := by
  unfold HardToVary.Sections.fenceOpen? Records.fenceOpen?
  rw [sections_leadingBackticks_eq]
  by_cases h : Records.leadingBackticks line.toList ≥ 3 ∧
      '`' ∉ line.toList.drop (Records.leadingBackticks line.toList)
  · simp [h]
  · simp [h]

theorem sections_isDisallowedOutsideFence_eq (line : String) :
    HardToVary.Sections.isDisallowedOutsideFence line = Records.isDisallowedOutsideFence line := by
  unfold HardToVary.Sections.isDisallowedOutsideFence Records.isDisallowedOutsideFence
  simp only [sections_leadingSpaces_eq, sections_leadingTildes_eq, sections_leadingBackticks_eq]

theorem sections_isFenceClose_eq (k : Nat) (line : String) :
    HardToVary.Sections.isFenceClose k line = Records.isFenceClose k line := by
  unfold HardToVary.Sections.isFenceClose Records.isFenceClose
  rw [sections_leadingBackticks_eq]

theorem sections_isInvalidFenceClose_eq (k : Nat) (line : String) :
    HardToVary.Sections.isInvalidFenceClose k line = Records.isInvalidFenceClose k line := by
  unfold HardToVary.Sections.isInvalidFenceClose Records.isInvalidFenceClose
  simp only [sections_leadingSpaces_eq, sections_leadingBackticks_eq]

theorem sections_stepFence_eq (st : HardToVary.Sections.FenceState) (line : String) :
    mapFenceState (HardToVary.Sections.stepFence st line) =
      Records.stepFence (mapFenceState st) line := by
  cases st with
  | outside =>
    simp only [HardToVary.Sections.stepFence, Records.stepFence, mapFenceState,
      sections_isDisallowedOutsideFence_eq, sections_fenceOpen_eq]
    cases Records.isDisallowedOutsideFence line with
    | true => rfl
    | false =>
      cases Records.fenceOpen? line <;> rfl
  | inside k =>
    simp only [HardToVary.Sections.stepFence, Records.stepFence, mapFenceState,
      sections_isFenceClose_eq, sections_isInvalidFenceClose_eq]
    cases Records.isFenceClose k line <;> cases Records.isInvalidFenceClose k line <;> rfl
  | invalid => rfl

theorem sections_annotateFences_eq (st : HardToVary.Sections.FenceState) (lines : List String) :
    ((HardToVary.Sections.annotateFences st lines).1.map (fun p => (mapFenceState p.1, p.2)),
      mapFenceState (HardToVary.Sections.annotateFences st lines).2) =
      Records.annotateFences (mapFenceState st) lines := by
  induction lines generalizing st with
  | nil => rfl
  | cons line rest ih =>
    simp only [HardToVary.Sections.annotateFences, Records.annotateFences, List.map_cons,
      ← sections_stepFence_eq]
    have hih := ih (HardToVary.Sections.stepFence st line)
    have h1 := congrArg Prod.fst hih
    have h2 := congrArg Prod.snd hih
    simp only at h1 h2
    rw [h1, h2]

theorem sections_headingTitle_eq (line : String) :
    HardToVary.Sections.headingTitle? line = Records.headingTitle? line := by
  unfold HardToVary.Sections.headingTitle? Records.headingTitle?
  simp only [sections_leadingSpaces_eq]
  rfl

theorem sections_parseSectionKind_eq (title : String) :
    HardToVary.Sections.parseSectionKind? title = Records.parseSectionKind? title := by
  unfold HardToVary.Sections.parseSectionKind? Records.parseSectionKind?
  split <;> simp_all

theorem sections_groupRawSectionsAux_eq (cur : Option (String × List String))
    (ann : List (HardToVary.Sections.FenceState × String)) :
    HardToVary.Sections.groupRawSectionsAux cur ann =
      Records.groupRawSectionsAux cur (ann.map fun p => (mapFenceState p.1, p.2)) := by
  induction ann generalizing cur with
  | nil => rfl
  | cons pair rest ih =>
    rcases pair with ⟨st, line⟩
    cases st with
    | outside =>
      change (match HardToVary.Sections.headingTitle? line with
        | some title =>
            (match cur with | none => [] | some (prevTitle, revBody) => [(prevTitle, revBody.reverse)]) ++
              HardToVary.Sections.groupRawSectionsAux (some (title, [])) rest
        | none => HardToVary.Sections.groupRawSectionsAux (cur.map fun (t, rb) => (t, line :: rb)) rest) =
        (match Records.headingTitle? line with
        | some title =>
            (match cur with | none => [] | some (prevTitle, revBody) => [(prevTitle, revBody.reverse)]) ++
              Records.groupRawSectionsAux (some (title, [])) (rest.map fun (p : HardToVary.Sections.FenceState × String) => (mapFenceState p.1, p.2))
        | none => Records.groupRawSectionsAux (cur.map fun (t, rb) => (t, line :: rb)) (rest.map fun (p : HardToVary.Sections.FenceState × String) => (mapFenceState p.1, p.2)))
      rw [sections_headingTitle_eq]
      cases Records.headingTitle? line with
      | none => exact ih _
      | some title => dsimp only; rw [ih]
    | inside k => exact ih _
    | invalid => exact ih _

theorem sections_decodeRawSections_ok (raw : List (String × List String)) (secs : List Section)
    (h : HardToVary.Sections.decodeRawSections raw = .ok secs) :
    raw.map (fun p => (Records.parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)) =
      secs.map some ∧
    raw.filterMap (fun p => Records.parseSectionKind? p.1) = secs.map (·.kind) ∧
    ∀ s ∈ secs, ∃ title bodyLines,
      (title, bodyLines) ∈ raw ∧
      Records.parseSectionKind? title = some s.kind ∧
      s.body = Records.joinLines bodyLines := by
  induction raw generalizing secs with
  | nil =>
    simp [HardToVary.Sections.decodeRawSections] at h
    subst h
    exact ⟨rfl, rfl, fun _ hm => nomatch hm⟩
  | cons p rest ih =>
    rcases p with ⟨title, bodyLines⟩
    unfold HardToVary.Sections.decodeRawSections at h
    rw [sections_parseSectionKind_eq] at h
    cases hk : Records.parseSectionKind? title with
    | none => simp [hk] at h
    | some kind =>
      simp only [hk] at h
      cases hrest : HardToVary.Sections.decodeRawSections rest with
      | error _ => simp [hrest] at h
      | ok restSecs =>
        simp only [hrest, Except.ok.injEq] at h
        subst h
        obtain ⟨hmap, hfm, hmem⟩ := ih restSecs hrest
        refine ⟨by simp [hk, sections_joinLines_eq, hmap], by simp [hk, hfm], ?_⟩
        intro s hs
        rcases List.mem_cons.mp hs with rfl | htail
        · exact ⟨title, bodyLines, List.mem_cons_self, hk, sections_joinLines_eq bodyLines⟩
        · obtain ⟨t, bl, htMem, htk, htb⟩ := hmem s htail
          exact ⟨t, bl, List.mem_cons_of_mem _ htMem, htk, htb⟩

theorem sections_decodeRawSections_error (raw : List (String × List String)) (err : SectionsError)
    (h : HardToVary.Sections.decodeRawSections raw = .error err) :
    ∃ title bodyLines, (title, bodyLines) ∈ raw ∧
      err = .unknownHeading title ∧ Records.parseSectionKind? title = none := by
  induction raw with
  | nil => simp [HardToVary.Sections.decodeRawSections] at h
  | cons p rest ih =>
    rcases p with ⟨title, bodyLines⟩
    unfold HardToVary.Sections.decodeRawSections at h
    rw [sections_parseSectionKind_eq] at h
    cases hk : Records.parseSectionKind? title with
    | none =>
      simp only [hk, Except.error.injEq] at h
      exact ⟨title, bodyLines, List.mem_cons_self, h.symm, hk⟩
    | some kind =>
      simp only [hk] at h
      cases hrest : HardToVary.Sections.decodeRawSections rest with
      | ok _ => simp [hrest] at h
      | error e =>
        simp only [hrest, Except.error.injEq] at h
        subst h
        obtain ⟨t, bl, hmem, herr, hnone⟩ := ih hrest
        exact ⟨t, bl, List.mem_cons_of_mem _ hmem, herr, hnone⟩

theorem sections_checkNoDuplicateKinds_ok (allKinds ks : List SectionKind)
    (h : HardToVary.Sections.checkNoDuplicateKinds allKinds ks = .ok ()) :
    ∀ k ∈ ks, allKinds.count k < 2 := by
  induction ks with
  | nil => intro _ hm; cases hm
  | cons k rest ih =>
    unfold HardToVary.Sections.checkNoDuplicateKinds at h
    by_cases hge : allKinds.count k ≥ 2
    · simp [hge] at h
    · simp only [hge, ↓reduceIte] at h
      intro x hx
      rcases List.mem_cons.mp hx with rfl | htail
      · omega
      · exact ih h x htail

theorem sections_checkNoDuplicateKinds_error (allKinds ks : List SectionKind) (err : SectionsError)
    (h : HardToVary.Sections.checkNoDuplicateKinds allKinds ks = .error err) :
    ∃ k, err = .duplicateSection k ∧ allKinds.count k ≥ 2 := by
  induction ks with
  | nil => simp [HardToVary.Sections.checkNoDuplicateKinds] at h
  | cons k rest ih =>
    unfold HardToVary.Sections.checkNoDuplicateKinds at h
    by_cases hge : allKinds.count k ≥ 2
    · simp only [hge, ↓reduceIte, Except.error.injEq] at h
      exact ⟨k, h.symm, hge⟩
    · simp only [hge, ↓reduceIte] at h
      exact ih h

theorem sections_checkNonEmptyBodies_ok (secs : List Section)
    (h : HardToVary.Sections.checkNonEmptyBodies secs = .ok ()) :
    ∀ s ∈ secs, Records.HasNonWhitespace s.body := by
  induction secs with
  | nil => intro _ hm; cases hm
  | cons s rest ih =>
    unfold HardToVary.Sections.checkNonEmptyBodies at h
    cases hnw : HardToVary.Sections.hasNonWhitespace s.body with
    | false => simp [hnw] at h
    | true =>
      simp only [hnw, ↓reduceIte] at h
      intro x hx
      rcases List.mem_cons.mp hx with rfl | htail
      · exact (sections_hasNonWhitespace_iff x.body).mp hnw
      · exact ih h x htail

theorem sections_checkNonEmptyBodies_error (secs : List Section) (err : SectionsError)
    (h : HardToVary.Sections.checkNonEmptyBodies secs = .error err) :
    ∃ s ∈ secs, err = .emptySectionBody s.kind ∧ ¬ Records.HasNonWhitespace s.body := by
  induction secs with
  | nil => simp [HardToVary.Sections.checkNonEmptyBodies] at h
  | cons s rest ih =>
    unfold HardToVary.Sections.checkNonEmptyBodies at h
    by_cases hnw : HardToVary.Sections.hasNonWhitespace s.body = true
    · simp only [hnw, ↓reduceIte] at h
      obtain ⟨x, hx, he, hnot⟩ := ih h
      exact ⟨x, List.mem_cons_of_mem _ hx, he, hnot⟩
    · have hfalse : HardToVary.Sections.hasNonWhitespace s.body = false :=
        Bool.eq_false_iff.mpr hnw
      simp only [hfalse, Bool.false_eq_true, ↓reduceIte, Except.error.injEq] at h
      exact ⟨s, List.mem_cons_self, h.symm, fun hw => hnw ((sections_hasNonWhitespace_iff s.body).mpr hw)⟩

theorem parseSections_meets : parseSectionsRecord.Meets HardToVary.Sections.parseSections := by
  refine ⟨(fun _ h => nomatch h), fun p hp => ?_⟩
  simp only [parseSectionsRecord, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with rfl | rfl
  · intro input secs hok
    unfold HardToVary.Sections.parseSections at hok
    rw [header_splitLines_eq] at hok
    have hannMap := sections_annotateFences_eq .outside (Records.splitLines input)
    change ((HardToVary.Sections.annotateFences .outside (Records.splitLines input)).1.map
        (fun p => (mapFenceState p.1, p.2)),
      mapFenceState (HardToVary.Sections.annotateFences .outside (Records.splitLines input)).2) =
      Records.annotateFences .outside (Records.splitLines input) at hannMap
    have hrawEq : Records.rawSectionsOf input =
        (Records.groupRawSectionsAux none (Records.annotateFences .outside (Records.splitLines input)).1,
          (Records.annotateFences .outside (Records.splitLines input)).2) := rfl
    cases hann : HardToVary.Sections.annotateFences .outside (Records.splitLines input) with
    | mk annotated finalFence =>
      rw [hann] at hok hannMap
      dsimp only at hok hannMap
      rw [← hannMap] at hrawEq
      dsimp only at hrawEq
      cases hff : finalFence with
      | inside _ => simp [hff] at hok
      | invalid => simp [hff] at hok
      | outside =>
        rw [hff] at hok hrawEq
        simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte,
          sections_groupRawSectionsAux_eq] at hok
        cases hdec : HardToVary.Sections.decodeRawSections
            (Records.groupRawSectionsAux none (annotated.map fun p => (mapFenceState p.1, p.2))) with
        | error _ => simp [hdec] at hok
        | ok decoded =>
          simp only [hdec] at hok
          obtain ⟨hmap, _, _⟩ := sections_decodeRawSections_ok _ decoded hdec
          cases hdup : HardToVary.Sections.checkNoDuplicateKinds (decoded.map (·.kind)) (decoded.map (·.kind)) with
          | error _ => simp [hdup] at hok
          | ok u =>
            cases u
            simp only [hdup] at hok
            cases hemp : HardToVary.Sections.checkNonEmptyBodies decoded with
            | error _ => simp [hemp] at hok
            | ok u =>
              cases u
              simp only [hemp, Except.ok.injEq] at hok
              subst hok
              unfold Records.ValidSections
              rw [hrawEq]
              exact ⟨rfl, hmap,
                nodup_of_count_lt_two _ (sections_checkNoDuplicateKinds_ok _ _ hdup),
                sections_checkNonEmptyBodies_ok _ hemp⟩
  · intro input err herr
    unfold HardToVary.Sections.parseSections at herr
    rw [header_splitLines_eq] at herr
    have hannMap := sections_annotateFences_eq .outside (Records.splitLines input)
    change ((HardToVary.Sections.annotateFences .outside (Records.splitLines input)).1.map
        (fun p => (mapFenceState p.1, p.2)),
      mapFenceState (HardToVary.Sections.annotateFences .outside (Records.splitLines input)).2) =
      Records.annotateFences .outside (Records.splitLines input) at hannMap
    have hrawEq : Records.rawSectionsOf input =
        (Records.groupRawSectionsAux none (Records.annotateFences .outside (Records.splitLines input)).1,
          (Records.annotateFences .outside (Records.splitLines input)).2) := rfl
    cases hann : HardToVary.Sections.annotateFences .outside (Records.splitLines input) with
    | mk annotated finalFence =>
      rw [hann] at herr hannMap
      dsimp only at herr hannMap
      rw [← hannMap] at hrawEq
      dsimp only at hrawEq
      cases hff : finalFence with
      | inside k =>
        rw [hff] at herr hrawEq
        simp only [bne_iff_ne, ne_eq, reduceCtorEq, not_false_eq_true, ↓reduceIte,
          Except.error.injEq] at herr
        subst herr
        exact .unclosedCodeFence (by rw [hrawEq]; simp [mapFenceState])
      | invalid =>
        rw [hff] at herr hrawEq
        simp only [bne_iff_ne, ne_eq, reduceCtorEq, not_false_eq_true, ↓reduceIte,
          Except.error.injEq] at herr
        subst herr
        exact .unclosedCodeFence (by rw [hrawEq]; simp [mapFenceState])
      | outside =>
        rw [hff] at herr hrawEq
        simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte,
          sections_groupRawSectionsAux_eq] at herr
        cases hdec : HardToVary.Sections.decodeRawSections
            (Records.groupRawSectionsAux none (annotated.map fun p => (mapFenceState p.1, p.2))) with
        | error e =>
          simp only [hdec, Except.error.injEq] at herr
          subst herr
          obtain ⟨title, bodyLines, hmem, rfl, hnone⟩ := sections_decodeRawSections_error _ e hdec
          exact .unknownHeading (by rw [hrawEq]; exact hmem) hnone
        | ok decoded =>
          simp only [hdec] at herr
          obtain ⟨_, hfm, hmemBody⟩ := sections_decodeRawSections_ok _ decoded hdec
          cases hdup : HardToVary.Sections.checkNoDuplicateKinds (decoded.map (·.kind)) (decoded.map (·.kind)) with
          | error e =>
            simp only [hdup, Except.error.injEq] at herr
            subst herr
            obtain ⟨k, rfl, hge⟩ := sections_checkNoDuplicateKinds_error _ _ e hdup
            exact .duplicateSection (by rw [hrawEq]; dsimp only; rw [hfm]; exact hge)
          | ok u =>
            cases u
            simp only [hdup] at herr
            cases hemp : HardToVary.Sections.checkNonEmptyBodies decoded with
            | ok _ => simp [hemp] at herr
            | error e =>
              simp only [hemp, Except.error.injEq] at herr
              subst herr
              obtain ⟨s, hsMem, rfl, hnotNw⟩ := sections_checkNonEmptyBodies_error decoded e hemp
              obtain ⟨title, bodyLines, hrawMem, hkind, hbodyEq⟩ := hmemBody s hsMem
              exact .emptySectionBody (by rw [hrawEq]; exact hrawMem) hkind (hbodyEq ▸ hnotNw)

theorem parseSections_fulfilled : parseSectionsRecord.Fulfilled HardToVary.Sections.parseSections :=
  fun _ => parseSections_meets.2

theorem parseSections_refines :
    Refines parseSectionsRecord id (fun f => f = HardToVary.Sections.parseSections) := by
  intro f hf
  subst hf
  exact parseSections_fulfilled

theorem validate_isNoneTooling_iff (s : String) :
    HardToVary.Validate.isNoneTooling s = true ↔ Records.IsNoneTooling s := by
  unfold HardToVary.Validate.isNoneTooling Records.IsNoneTooling
  simp

theorem validate_isRequiredSection_iff (h : Header) (k : SectionKind) :
    HardToVary.Validate.isRequiredSection h k = true ↔ Records.RequiredSection h k := by
  cases k <;> simp [HardToVary.Validate.isRequiredSection, Records.RequiredSection]

theorem validate_allSectionKinds_complete (k : SectionKind) :
    k ∈ HardToVary.Validate.allSectionKinds := by
  cases k <;> decide

theorem validate_checkDuplicateSections_ok (allKinds ks : List SectionKind)
    (h : HardToVary.Validate.checkDuplicateSections allKinds ks = .ok ()) :
    ∀ k ∈ ks, allKinds.count k < 2 := by
  induction ks with
  | nil => intro _ hm; cases hm
  | cons k rest ih =>
    unfold HardToVary.Validate.checkDuplicateSections at h
    by_cases hge : allKinds.count k ≥ 2
    · simp [hge] at h
    · simp only [hge, ↓reduceIte] at h
      intro x hx
      rcases List.mem_cons.mp hx with rfl | htail
      · omega
      · exact ih h x htail

theorem validate_checkDuplicateSections_error (allKinds ks : List SectionKind) (err : ValidationError)
    (h : HardToVary.Validate.checkDuplicateSections allKinds ks = .error err) :
    ∃ k, err = .duplicateSection k ∧ allKinds.count k ≥ 2 := by
  induction ks with
  | nil => simp [HardToVary.Validate.checkDuplicateSections] at h
  | cons k rest ih =>
    unfold HardToVary.Validate.checkDuplicateSections at h
    by_cases hge : allKinds.count k ≥ 2
    · simp only [hge, ↓reduceIte, Except.error.injEq] at h
      exact ⟨k, h.symm, hge⟩
    · simp only [hge, ↓reduceIte] at h
      exact ih h

theorem validate_checkSectionBodies_ok (secs : List Section)
    (h : HardToVary.Validate.checkSectionBodies secs = .ok ()) :
    ∀ s ∈ secs, Records.HasNonWhitespace s.body := by
  induction secs with
  | nil => intro _ hm; cases hm
  | cons s rest ih =>
    unfold HardToVary.Validate.checkSectionBodies at h
    cases hnw : HardToVary.Sections.hasNonWhitespace s.body with
    | false => simp [hnw] at h
    | true =>
      simp only [hnw, ↓reduceIte] at h
      intro x hx
      rcases List.mem_cons.mp hx with rfl | htail
      · exact (sections_hasNonWhitespace_iff x.body).mp hnw
      · exact ih h x htail

theorem validate_checkSectionBodies_error (secs : List Section) (err : ValidationError)
    (h : HardToVary.Validate.checkSectionBodies secs = .error err) :
    ∃ s ∈ secs, err = .emptySectionBody s.kind ∧ ¬ Records.HasNonWhitespace s.body := by
  induction secs with
  | nil => simp [HardToVary.Validate.checkSectionBodies] at h
  | cons s rest ih =>
    unfold HardToVary.Validate.checkSectionBodies at h
    cases hnw : HardToVary.Sections.hasNonWhitespace s.body with
    | true =>
      simp only [hnw, ↓reduceIte] at h
      obtain ⟨x, hx, he, hnot⟩ := ih h
      exact ⟨x, List.mem_cons_of_mem _ hx, he, hnot⟩
    | false =>
      simp only [hnw, Bool.false_eq_true, ↓reduceIte, Except.error.injEq] at h
      exact ⟨s, List.mem_cons_self, h.symm, fun hw => by
        have ht := (sections_hasNonWhitespace_iff s.body).mpr hw
        rw [hnw] at ht
        cases ht⟩

theorem validate_checkRequiredSections_ok (hdr : Header) (present ks : List SectionKind)
    (h : HardToVary.Validate.checkRequiredSections hdr present ks = .ok ()) :
    ∀ k ∈ ks, Records.RequiredSection hdr k → k ∈ present := by
  induction ks with
  | nil => intro _ hm; cases hm
  | cons k rest ih =>
    unfold HardToVary.Validate.checkRequiredSections at h
    cases hmiss : (HardToVary.Validate.isRequiredSection hdr k && !present.contains k) with
    | true => rw [hmiss] at h; simp at h
    | false =>
      simp only [hmiss, Bool.false_eq_true, ↓reduceIte] at h
      intro x hx hreq
      rcases List.mem_cons.mp hx with rfl | htail
      · apply Classical.byContradiction
        intro hnot
        have hreqB : HardToVary.Validate.isRequiredSection hdr x = true :=
          (validate_isRequiredSection_iff hdr x).mpr hreq
        have hnotB : present.contains x = false :=
          Bool.eq_false_iff.mpr fun hc => hnot (List.contains_iff_mem.mp hc)
        have htrue : (HardToVary.Validate.isRequiredSection hdr x && !present.contains x) = true := by
          rw [hreqB, hnotB]; rfl
        rw [hmiss] at htrue
        cases htrue
      · exact ih h x htail hreq

theorem validate_checkRequiredSections_error (hdr : Header) (present ks : List SectionKind)
    (err : ValidationError)
    (h : HardToVary.Validate.checkRequiredSections hdr present ks = .error err) :
    ∃ k, err = .missingRequiredSection k ∧ Records.RequiredSection hdr k ∧ k ∉ present := by
  induction ks with
  | nil => simp [HardToVary.Validate.checkRequiredSections] at h
  | cons k rest ih =>
    unfold HardToVary.Validate.checkRequiredSections at h
    cases hmiss : (HardToVary.Validate.isRequiredSection hdr k && !present.contains k) with
    | true =>
      simp only [hmiss, ↓reduceIte, Except.error.injEq] at h
      have ⟨hreqB, hnotB⟩ : HardToVary.Validate.isRequiredSection hdr k = true ∧
          present.contains k = false := by
        simpa [Bool.and_eq_true] using hmiss
      exact ⟨k, h.symm, (validate_isRequiredSection_iff hdr k).mp hreqB,
        fun hm => by have ht := List.contains_iff_mem.mpr hm; rw [hnotB] at ht; cases ht⟩
    | false =>
      simp only [hmiss, Bool.false_eq_true, ↓reduceIte] at h
      exact ih h

theorem validateReport_meets : validateReportRecord.Meets HardToVary.Validate.validateReport := by
  refine ⟨(fun _ h => nomatch h), fun p hp => ?_⟩
  simp only [validateReportRecord, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with rfl | rfl
  · intro r hok
    unfold HardToVary.Validate.validateReport at hok
    by_cases h1 : r.header.obligationsDischarged > 5
    · simp [h1] at hok
    · simp only [h1, ↓reduceIte] at hok
      by_cases h2 : r.header.repairRoundsUsed > 3
      · simp [h2] at hok
      · simp only [h2, ↓reduceIte] at hok
        cases h3 : HardToVary.Header.isValidToolingString r.header.tooling with
        | false => simp [h3] at hok
        | true =>
          simp only [h3, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hok
          cases h4 : (r.header.executed == false && r.header.tooling != "none") with
          | true => rw [h4] at hok; simp at hok
          | false =>
            simp only [h4, Bool.false_eq_true, ↓reduceIte] at hok
            cases h5 : (r.header.status == .verified && r.header.executed == false) with
            | true => rw [h5] at hok; simp at hok
            | false =>
              simp only [h5, Bool.false_eq_true, ↓reduceIte] at hok
              cases h6 : (r.header.status == .verified && HardToVary.Validate.isNoneTooling r.header.tooling) with
              | true => rw [h6] at hok; simp at hok
              | false =>
                simp only [h6, Bool.false_eq_true, ↓reduceIte] at hok
                cases h7 : (r.header.status == .verified && r.header.obligationsDischarged != 5) with
                | true => rw [h7] at hok; simp at hok
                | false =>
                  simp only [h7, Bool.false_eq_true, ↓reduceIte] at hok
                  cases h8 : ((r.header.status == .partial_ || r.header.status == .failed) && r.header.obligationsDischarged == 5) with
                  | true => rw [h8] at hok; simp at hok
                  | false =>
                    simp only [h8, Bool.false_eq_true, ↓reduceIte] at hok
                    cases h9 : (r.header.status == .verified && r.header.earlyStop.isSome) with
                    | true => rw [h9] at hok; simp at hok
                    | false =>
                      simp only [h9, Bool.false_eq_true, ↓reduceIte] at hok
                      cases h10 : (r.header.mode == .formalProof && r.header.executed && r.header.status != .verified &&
                          r.header.repairRoundsUsed != 3 && r.header.earlyStop.isNone) with
                      | true => rw [h10] at hok; simp at hok
                      | false =>
                        simp only [h10, Bool.false_eq_true, ↓reduceIte] at hok
                        cases hdup : HardToVary.Validate.checkDuplicateSections (r.sections.map (·.kind)) (r.sections.map (·.kind)) with
                        | error _ => simp [hdup] at hok
                        | ok u =>
                          cases u
                          simp only [hdup] at hok
                          cases hbod : HardToVary.Validate.checkSectionBodies r.sections with
                          | error _ => simp [hbod] at hok
                          | ok u =>
                            cases u
                            simp only [hbod] at hok
                            have hreqOk := validate_checkRequiredSections_ok r.header (r.sections.map (·.kind))
                              HardToVary.Validate.allSectionKinds hok
                            refine ⟨by omega, by omega, (header_isValidToolingString_iff _).mp h3, ?_, ?_, ?_, ?_, ?_,
                              nodup_of_count_lt_two _ (validate_checkDuplicateSections_ok _ _ hdup),
                              validate_checkSectionBodies_ok _ hbod,
                              fun k hk => hreqOk k (validate_allSectionKinds_complete k) hk⟩
                            · intro hexF
                              apply Classical.byContradiction
                              intro hne
                              have ht : (r.header.executed == false && r.header.tooling != "none") = true := by
                                simp [hexF, bne_iff_ne, hne]
                              rw [h4] at ht; cases ht
                            · intro hver
                              refine ⟨?_, ?_, ?_⟩
                              · cases hex : r.header.executed with
                                | true => rfl
                                | false =>
                                  have ht : (r.header.status == .verified && r.header.executed == false) = true := by
                                    simp [hver, hex]
                                  rw [h5] at ht; cases ht
                              · intro hnone
                                have ht : (r.header.status == .verified && HardToVary.Validate.isNoneTooling r.header.tooling) = true := by
                                  simp [hver, (validate_isNoneTooling_iff _).mpr hnone]
                                rw [h6] at ht; cases ht
                              · apply Classical.byContradiction
                                intro hne
                                have ht : (r.header.status == .verified && r.header.obligationsDischarged != 5) = true := by
                                  simp [hver, bne_iff_ne, hne]
                                rw [h7] at ht; cases ht
                            · intro hpf
                              have hne5 : r.header.obligationsDischarged ≠ 5 := by
                                intro h5eq
                                have ht : ((r.header.status == .partial_ || r.header.status == .failed) && r.header.obligationsDischarged == 5) = true := by
                                  rcases hpf with hp' | hf'
                                  · simp [hp', h5eq]
                                  · simp [hf', h5eq]
                                rw [h8] at ht; cases ht
                              omega
                            · intro hver
                              cases hes : r.header.earlyStop with
                              | none => rfl
                              | some es =>
                                have ht : (r.header.status == .verified && r.header.earlyStop.isSome) = true := by
                                  simp [hver, hes]
                                rw [h9] at ht; cases ht
                            · rintro ⟨hmd, hex, hst⟩
                              cases hes : r.header.earlyStop with
                              | some es => exact Or.inr (by simp)
                              | none =>
                                left
                                apply Classical.byContradiction
                                intro hne3
                                have ht : (r.header.mode == .formalProof && r.header.executed && r.header.status != .verified &&
                                    r.header.repairRoundsUsed != 3 && r.header.earlyStop.isNone) = true := by
                                  simp [hmd, hex, bne_iff_ne, hst, hne3, hes]
                                rw [h10] at ht; cases ht
  · intro r err herr
    unfold HardToVary.Validate.validateReport at herr
    by_cases h1 : r.header.obligationsDischarged > 5
    · simp only [h1, ↓reduceIte, Except.error.injEq] at herr
      subst herr
      exact .obligationsOutOfRange h1
    · simp only [h1, ↓reduceIte] at herr
      by_cases h2 : r.header.repairRoundsUsed > 3
      · simp only [h2, ↓reduceIte, Except.error.injEq] at herr
        subst herr
        exact .repairRoundsOutOfRange h2
      · simp only [h2, ↓reduceIte] at herr
        cases h3 : HardToVary.Header.isValidToolingString r.header.tooling with
        | false =>
          simp only [h3, Bool.not_false, ↓reduceIte, Except.error.injEq] at herr
          subst herr
          exact .invalidTooling (fun hv => by
            have ht := (header_isValidToolingString_iff _).mpr hv
            rw [h3] at ht; cases ht)
        | true =>
          simp only [h3, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at herr
          cases h4 : (r.header.executed == false && r.header.tooling != "none") with
          | true =>
            simp only [h4, ↓reduceIte, Except.error.injEq] at herr
            subst herr
            have ⟨hexF, hne⟩ : r.header.executed = false ∧ r.header.tooling ≠ "none" := by
              simpa [Bool.and_eq_true, bne_iff_ne] using h4
            exact .unexecutedNonNoneTooling hexF hne
          | false =>
            simp only [h4, Bool.false_eq_true, ↓reduceIte] at herr
            cases h5 : (r.header.status == .verified && r.header.executed == false) with
            | true =>
              simp only [h5, ↓reduceIte, Except.error.injEq] at herr
              subst herr
              have ⟨hver, hexF⟩ : r.header.status = .verified ∧ r.header.executed = false := by
                simpa [Bool.and_eq_true] using h5
              exact .verifiedWithoutExecution hver hexF
            | false =>
              simp only [h5, Bool.false_eq_true, ↓reduceIte] at herr
              cases h6 : (r.header.status == .verified && HardToVary.Validate.isNoneTooling r.header.tooling) with
              | true =>
                simp only [h6, ↓reduceIte, Except.error.injEq] at herr
                subst herr
                have ⟨hver, hnone⟩ : r.header.status = .verified ∧ HardToVary.Validate.isNoneTooling r.header.tooling = true := by
                  simpa [Bool.and_eq_true] using h6
                exact .verifiedWithNoneTooling hver ((validate_isNoneTooling_iff _).mp hnone)
              | false =>
                simp only [h6, Bool.false_eq_true, ↓reduceIte] at herr
                cases h7 : (r.header.status == .verified && r.header.obligationsDischarged != 5) with
                | true =>
                  simp only [h7, ↓reduceIte, Except.error.injEq] at herr
                  subst herr
                  have ⟨hver, hne⟩ : r.header.status = .verified ∧ r.header.obligationsDischarged ≠ 5 := by
                    simpa [Bool.and_eq_true, bne_iff_ne] using h7
                  exact .verifiedIncompleteObligations hver hne
                | false =>
                  simp only [h7, Bool.false_eq_true, ↓reduceIte] at herr
                  cases h8 : ((r.header.status == .partial_ || r.header.status == .failed) && r.header.obligationsDischarged == 5) with
                  | true =>
                    simp only [h8, ↓reduceIte, Except.error.injEq] at herr
                    subst herr
                    have ⟨hpf, h5eq⟩ : (r.header.status = .partial_ ∨ r.header.status = .failed) ∧ r.header.obligationsDischarged = 5 := by
                      simpa [Bool.and_eq_true, Bool.or_eq_true] using h8
                    exact .nonVerifiedFullObligations hpf h5eq
                  | false =>
                    simp only [h8, Bool.false_eq_true, ↓reduceIte] at herr
                    cases h9 : (r.header.status == .verified && r.header.earlyStop.isSome) with
                    | true =>
                      simp only [h9, ↓reduceIte, Except.error.injEq] at herr
                      subst herr
                      have ⟨hver, hsome⟩ : r.header.status = .verified ∧ r.header.earlyStop.isSome = true := by
                        simpa [Bool.and_eq_true] using h9
                      have hne : r.header.earlyStop ≠ none := by
                        intro hnone
                        rw [hnone] at hsome
                        cases hsome
                      exact .earlyStopOnVerified hver hne
                    | false =>
                      simp only [h9, Bool.false_eq_true, ↓reduceIte] at herr
                      cases h10 : (r.header.mode == .formalProof && r.header.executed && r.header.status != .verified &&
                          r.header.repairRoundsUsed != 3 && r.header.earlyStop.isNone) with
                      | true =>
                        simp only [h10, ↓reduceIte, Except.error.injEq] at herr
                        subst herr
                        have ⟨⟨⟨⟨hmd, hex⟩, hst⟩, hrepNe⟩, hnoneB⟩ :
                            (((r.header.mode = .formalProof ∧ r.header.executed = true) ∧
                              r.header.status ≠ .verified) ∧
                              r.header.repairRoundsUsed ≠ 3) ∧
                              r.header.earlyStop.isNone = true := by
                          simpa [Bool.and_eq_true, bne_iff_ne] using h10
                        have hnone : r.header.earlyStop = none := by
                          cases hes : r.header.earlyStop with
                          | none => rfl
                          | some _ => rw [hes] at hnoneB; cases hnoneB
                        exact .prematureFormalProofExit hmd hex hst hrepNe hnone
                      | false =>
                        simp only [h10, Bool.false_eq_true, ↓reduceIte] at herr
                        cases hdup : HardToVary.Validate.checkDuplicateSections (r.sections.map (·.kind)) (r.sections.map (·.kind)) with
                        | error e =>
                          simp only [hdup, Except.error.injEq] at herr
                          subst herr
                          obtain ⟨k, rfl, hge⟩ := validate_checkDuplicateSections_error _ _ e hdup
                          exact .duplicateSection hge
                        | ok u =>
                          cases u
                          simp only [hdup] at herr
                          cases hbod : HardToVary.Validate.checkSectionBodies r.sections with
                          | error e =>
                            simp only [hbod, Except.error.injEq] at herr
                            subst herr
                            obtain ⟨s, hsMem, rfl, hnotNw⟩ := validate_checkSectionBodies_error r.sections e hbod
                            exact .emptySectionBody hsMem hnotNw
                          | ok u =>
                            cases u
                            simp only [hbod] at herr
                            obtain ⟨k, rfl, hreq, hnotIn⟩ :=
                              validate_checkRequiredSections_error r.header (r.sections.map (·.kind))
                                HardToVary.Validate.allSectionKinds err herr
                            exact .missingRequiredSection hreq hnotIn

theorem validateReport_fulfilled : validateReportRecord.Fulfilled HardToVary.Validate.validateReport :=
  fun _ => validateReport_meets.2

theorem validateReport_refines :
    Refines validateReportRecord id (fun f => f = HardToVary.Validate.validateReport) := by
  intro f hf
  subst hf
  exact validateReport_fulfilled

end HardToVarySpecification.Refinement
