module

public import LeanIntent.Obligations
public import LeanIntent.Pairs
public import LeanIntent.Progress
public import HardToVarySpecification.Healthy
public import HardToVarySpecification.Records

@[expose] public section

namespace HardToVarySpecification.Adequacy

open LeanIntent
open HardToVary
open HardToVarySpecification.Healthy
open HardToVarySpecification.Records

theorem healthy_splitLinesAux_eq (acc cs : List Char) :
    Healthy.splitLinesAux acc cs = Records.splitLinesChars acc cs := by
  induction cs generalizing acc with
  | nil => rfl
  | cons c rest ih =>
    by_cases h : c = '\n'
    · subst h
      simp [Healthy.splitLinesAux, Records.splitLinesChars, ih]
    · have h1 : Healthy.splitLinesAux acc (c :: rest) = Healthy.splitLinesAux (c :: acc) rest := by
        conv => lhs; unfold Healthy.splitLinesAux
        split <;> rename_i heq
        · cases heq
        · exfalso; exact h (List.cons.inj heq).1
        · cases heq; rfl
      have h2 : Records.splitLinesChars acc (c :: rest) = Records.splitLinesChars (c :: acc) rest := by
        conv => lhs; unfold Records.splitLinesChars
        split <;> rename_i heq
        · cases heq
        · exfalso; exact h (List.cons.inj heq).1
        · cases heq; rfl
      rw [h1, h2]
      exact ih (c :: acc)

theorem healthy_dropTrailingCR_eq (s : String) :
    Healthy.dropTrailingCR s = Records.stripTrailingCR s := rfl

theorem healthy_docLines_eq (s : String) :
    Healthy.docLines s = Records.splitLines s := by
  simp [Healthy.docLines, Records.splitLines, healthy_splitLinesAux_eq, healthy_dropTrailingCR_eq]

theorem healthy_joinLines_eq (xs : List String) :
    Healthy.joinLines xs = Records.joinLines xs := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    cases rest with
    | nil => rfl
    | cons y ys =>
      simp [Healthy.joinLines, Records.joinLines, ih]

theorem healthy_hasNonWhitespace_iff (s : String) :
    Healthy.hasNonWhitespace s ↔ Records.HasNonWhitespace s := Iff.rfl

theorem healthy_isSingleLineTooling_iff (s : String) :
    Healthy.isSingleLineTooling s ↔ Records.ValidToolingString s := Iff.rfl

theorem healthy_isNoneTooling_iff (s : String) :
    Healthy.isNoneTooling s ↔ Records.IsNoneTooling s := Iff.rfl

theorem healthy_leadingSpaces_eq (cs : List Char) :
    Healthy.leadingSpacesChars cs = Records.leadingSpaces cs := by
  induction cs with
  | nil => rfl
  | cons c rest ih =>
    by_cases h : c = ' '
    · subst h
      simp [Healthy.leadingSpacesChars, Records.leadingSpaces, ih]
    · simp [Healthy.leadingSpacesChars, Records.leadingSpaces, h]

theorem healthy_leadingBackticks_eq (cs : List Char) :
    Healthy.leadingBackticksChars cs = Records.leadingBackticks cs := by
  induction cs with
  | nil => rfl
  | cons c rest ih =>
    by_cases h : c = '`'
    · subst h
      simp [Healthy.leadingBackticksChars, Records.leadingBackticks, ih]
    · simp [Healthy.leadingBackticksChars, Records.leadingBackticks, h]

theorem healthy_leadingTildes_eq (cs : List Char) :
    Healthy.leadingTildesChars cs = Records.leadingTildes cs := by
  induction cs with
  | nil => rfl
  | cons c rest ih =>
    by_cases h : c = '~'
    · subst h
      simp [Healthy.leadingTildesChars, Records.leadingTildes, ih]
    · simp [Healthy.leadingTildesChars, Records.leadingTildes, h]

theorem healthy_fenceOpen_eq (line : String) :
    Healthy.fenceOpenCount? line = Records.fenceOpen? line := by
  simp [Healthy.fenceOpenCount?, Records.fenceOpen?, healthy_leadingBackticks_eq]

theorem healthy_isDisallowedOutsideFence_iff (line : String) :
    Healthy.isDisallowedOutsideFenceLine line ↔ Records.isDisallowedOutsideFence line = true := by
  unfold Healthy.isDisallowedOutsideFenceLine Records.isDisallowedOutsideFence
  simp only [healthy_leadingSpaces_eq, healthy_leadingTildes_eq, healthy_leadingBackticks_eq]
  by_cases hs : Records.leadingSpaces line.toList ≤ 3
  · simp [hs, Bool.or_eq_true, Bool.and_eq_true, and_assoc]
  · simp [hs]

theorem healthy_isFenceClose_iff (k : Nat) (line : String) :
    Healthy.isFenceCloseLine k line ↔ Records.isFenceClose k line = true := by
  simp [Healthy.isFenceCloseLine, Records.isFenceClose, healthy_leadingBackticks_eq,
    List.isEmpty_iff]

theorem healthy_isInvalidFenceClose_iff (k : Nat) (line : String) :
    Healthy.isInvalidFenceCloseLine k line ↔ Records.isInvalidFenceClose k line = true := by
  unfold Healthy.isInvalidFenceCloseLine Records.isInvalidFenceClose
  simp only [healthy_leadingSpaces_eq, healthy_leadingBackticks_eq, Bool.and_eq_true,
    Bool.or_eq_true, decide_eq_true_eq, Bool.not_eq_true', List.isEmpty_eq_false_iff, and_assoc]

theorem headingTitle_of_canonical (title : String) :
    Records.headingTitle? ("## " ++ title) = some title := by
  unfold Records.headingTitle?
  simp [String.toList_append, Records.leadingSpaces, String.ofList_toList]

theorem leadingSpaces_pos_head {cs : List Char} (h : 1 ≤ Records.leadingSpaces cs) :
    ∃ rest, cs = ' ' :: rest := by
  cases cs with
  | nil => simp [Records.leadingSpaces] at h
  | cons c rest =>
    by_cases hc : c = ' '
    · subst hc; exact ⟨rest, rfl⟩
    · simp [Records.leadingSpaces, hc] at h

theorem leadingBackticks_pos_head {cs : List Char} (h : 1 ≤ Records.leadingBackticks cs) :
    ∃ rest, cs = '`' :: rest := by
  cases cs with
  | nil => simp [Records.leadingBackticks] at h
  | cons c rest =>
    by_cases hc : c = '`'
    · subst hc; exact ⟨rest, rfl⟩
    · simp [Records.leadingBackticks, hc] at h

theorem knownSectionTitle_not_space_or_hash {title : String} (hk : Healthy.knownSectionTitle title) :
    (∀ r, title.toList ≠ ' ' :: r) ∧ (∀ r, title.toList ≠ '#' :: r) := by
  unfold Healthy.knownSectionTitle at hk
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hk
  rcases hk with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    exact ⟨fun r h => by simp at h, fun r h => by simp at h⟩

theorem headingTitle_eq_some_of_known {line title : String}
    (h : Records.headingTitle? line = some title) (hk : Healthy.knownSectionTitle title) :
    line = "## " ++ title := by
  have ⟨hnoSp, hnoHash⟩ := knownSectionTitle_not_space_or_hash hk
  unfold Records.headingTitle? at h
  by_cases hs : Records.leadingSpaces line.toList ≤ 3
  · simp only [hs, ↓reduceIte] at h
    cases hdrop : line.toList.drop (Records.leadingSpaces line.toList) with
    | nil => simp [hdrop] at h
    | cons c1 r1 =>
      cases r1 with
      | nil => simp [hdrop] at h
      | cons c2 r2 =>
        by_cases h1 : c1 = '#'
        · subst h1
          by_cases h2 : c2 = '#'
          · subst h2
            cases r2 with
            | nil =>
              simp [hdrop] at h
              subst h
              cases hsz : Records.leadingSpaces line.toList with
              | zero =>
                rw [hsz, List.drop_zero] at hdrop
                exact absurd hdrop (hnoHash ['#'])
              | succ m =>
                obtain ⟨rest, hcs⟩ := leadingSpaces_pos_head (cs := line.toList) (by omega)
                exact absurd hcs (hnoSp rest)
            | cons c3 r3 =>
              by_cases h3 : c3 = ' '
              · subst h3
                simp only [hdrop] at h
                cases hsz : Records.leadingSpaces line.toList with
                | zero =>
                  simp only [hsz, beq_self_eq_true, ↓reduceIte, Option.some.injEq] at h
                  subst h
                  rw [hsz, List.drop_zero] at hdrop
                  have hstr : String.ofList line.toList = line := String.ofList_toList
                  have hcat : ("## " ++ String.ofList r3).toList = '#' :: '#' :: ' ' :: r3 := by
                    simp [String.toList_append]
                  rw [← String.ofList_toList (s := "## " ++ String.ofList r3), hcat, ← hdrop, hstr]
                | succ m =>
                  simp only [hsz, Nat.succ_ne_zero, beq_iff_eq, ↓reduceIte, Option.some.injEq] at h
                  subst h
                  obtain ⟨rest, hcs⟩ := leadingSpaces_pos_head (cs := line.toList) (by omega)
                  exact absurd hcs (hnoSp rest)
              · by_cases h3t : c3 = '\t'
                · subst h3t
                  simp only [hdrop, Option.some.injEq] at h
                  subst h
                  cases hsz : Records.leadingSpaces line.toList with
                  | zero =>
                    rw [hsz, List.drop_zero] at hdrop
                    exact absurd hdrop (hnoHash ('#' :: '\t' :: r3))
                  | succ m =>
                    obtain ⟨rest, hcs⟩ := leadingSpaces_pos_head (cs := line.toList) (by omega)
                    exact absurd hcs (hnoSp rest)
                · simp [hdrop, h3, h3t] at h
          · simp [hdrop, h2] at h
        · simp [hdrop, h1] at h
  · simp [hs] at h

theorem healthy_isHeadingLine_iff (line : String) :
    Healthy.isHeadingLine line ↔ (Records.headingTitle? line).isSome = true := by
  unfold Healthy.isHeadingLine Records.headingTitle?
  simp only [healthy_leadingSpaces_eq]
  by_cases hs : Records.leadingSpaces line.toList ≤ 3
  · simp only [hs, true_and, ↓reduceIte]
    cases hdrop : line.toList.drop (Records.leadingSpaces line.toList) with
    | nil => simp
    | cons c1 r1 =>
      cases r1 with
      | nil => simp
      | cons c2 r2 =>
        by_cases h1 : c1 = '#'
        · subst h1
          by_cases h2 : c2 = '#'
          · subst h2
            cases r2 with
            | nil => simp
            | cons c3 r3 =>
              by_cases h3 : c3 = ' '
              · subst h3
                cases Records.leadingSpaces line.toList <;> simp
              · by_cases h3t : c3 = '\t'
                · subst h3t; simp
                · simp [h3, h3t]
          · simp [h2]
        · simp [h1]
  · simp [hs]

theorem healthy_knownSectionTitle_iff (title : String) :
    Healthy.knownSectionTitle title ↔ (Records.parseSectionKind? title).isSome = true := by
  unfold Healthy.knownSectionTitle Records.parseSectionKind?
  split <;> simp_all

theorem parseSectionKind_injective {t1 t2 : String} {k : SectionKind}
    (h1 : Records.parseSectionKind? t1 = some k)
    (h2 : Records.parseSectionKind? t2 = some k) : t1 = t2 := by
  unfold Records.parseSectionKind? at h1 h2
  split at h1 <;> split at h2 <;> simp_all <;>
    exact absurd (h1.trans h2.symm) (by decide)

theorem healthy_requiredForHeader_iff (h : Header) (k : SectionKind) :
    k ∈ Healthy.requiredForHeader h ↔ Records.RequiredSection h k := by
  cases k <;> simp [Healthy.requiredForHeader, Records.RequiredSection]

theorem nodup_of_map {α β : Type} (f : α → β) {xs : List α} (h : (xs.map f).Nodup) : xs.Nodup := by
  induction xs with
  | nil => exact List.nodup_nil
  | cons x rest ih =>
    rw [List.map_cons, List.nodup_cons] at h
    exact List.nodup_cons.mpr ⟨fun hm => h.1 (List.mem_map.mpr ⟨x, hm, rfl⟩), ih h.2⟩

theorem nodup_map_of_inj {α β : Type} {f : α → β} (hinj : ∀ a b, f a = f b → a = b)
    {xs : List α} (h : xs.Nodup) : (xs.map f).Nodup := by
  induction xs with
  | nil => exact List.nodup_nil
  | cons x rest ih =>
    rw [List.nodup_cons] at h
    rw [List.map_cons, List.nodup_cons]
    refine ⟨?_, ih h.2⟩
    intro hm
    obtain ⟨y, hy, hfy⟩ := List.mem_map.mp hm
    have heq := hinj y x hfy
    subst heq
    exact h.1 hy

theorem list_nodup_iff_count_le_one {α : Type} [DecidableEq α] (xs : List α) :
    xs.Nodup ↔ ∀ x, xs.count x ≤ 1 := by
  induction xs with
  | nil => simp
  | cons a rest ih =>
    rw [List.nodup_cons, ih]
    constructor
    · rintro ⟨hna, hrest⟩ x
      by_cases hxa : x = a
      · subst hxa
        have hzero : rest.count x = 0 := List.count_eq_zero.mpr hna
        simp [hzero]
      · rw [List.count_cons_of_ne (Ne.symm hxa)]
        exact hrest x
    · intro h
      refine ⟨?_, fun x => ?_⟩
      · intro hmem
        have hpos : 0 < rest.count a := List.count_pos_iff.mpr hmem
        have hle := h a
        simp at hle
        omega
      · have hle := h x
        by_cases hxa : x = a
        · subst hxa
          simp at hle
          omega
        · rw [List.count_cons_of_ne (Ne.symm hxa)] at hle
          exact hle

theorem list_not_nodup_iff_exists_count_ge_two {α : Type} [DecidableEq α] (xs : List α) :
    ¬ xs.Nodup ↔ ∃ x, xs.count x ≥ 2 := by
  rw [list_nodup_iff_count_le_one]
  constructor
  · intro h
    obtain ⟨x, hx⟩ := Classical.not_forall.mp h
    exact ⟨x, by omega⟩
  · rintro ⟨x, hx⟩ hall
    have := hall x
    omega

theorem split_before_first_unique {α : Type} {x : α} {b1 t1 b2 t2 : List α}
    (heq : b1 ++ x :: t1 = b2 ++ x :: t2)
    (hb1 : x ∉ b1) (hb2 : x ∉ b2) : b1 = b2 ∧ t1 = t2 := by
  induction b1 generalizing b2 with
  | nil =>
    cases b2 with
    | nil =>
      simp only [List.nil_append, List.cons.injEq] at heq
      exact ⟨rfl, heq.2⟩
    | cons y ys =>
      simp only [List.nil_append, List.cons_append, List.cons.injEq] at heq
      exfalso
      exact hb2 (heq.1 ▸ List.mem_cons_self)
  | cons y ys ih =>
    cases b2 with
    | nil =>
      simp only [List.nil_append, List.cons_append, List.cons.injEq] at heq
      exfalso
      exact hb1 (heq.1.symm ▸ List.mem_cons_self)
    | cons z zs =>
      simp only [List.cons_append, List.cons.injEq] at heq
      have hnb1 : x ∉ ys := fun hm => hb1 (List.mem_cons_of_mem _ hm)
      have hnb2 : x ∉ zs := fun hm => hb2 (List.mem_cons_of_mem _ hm)
      obtain ⟨rfl, rfl⟩ := ih heq.2 hnb1 hnb2
      exact ⟨by rw [heq.1], rfl⟩

theorem exists_split_before_first {α : Type} [DecidableEq α] {x : α} (xs : List α) (hx : x ∈ xs) :
    ∃ b t, xs = b ++ x :: t ∧ x ∉ b := by
  induction xs with
  | nil => cases hx
  | cons y ys ih =>
    by_cases hy : y = x
    · subst hy
      exact ⟨[], ys, rfl, List.not_mem_nil⟩
    · have hmem : x ∈ ys := by
        rcases List.mem_cons.mp hx with rfl | h
        · exact absurd rfl hy
        · exact h
      obtain ⟨b, t, rfl, hnb⟩ := ih hmem
      refine ⟨y :: b, t, rfl, fun hm => ?_⟩
      rcases List.mem_cons.mp hm with rfl | h
      · exact hy rfl
      · exact hnb h

theorem map_eq_map_some_filterMap {α β : Type} {f : α → Option β} {xs : List α} {ys : List β}
    (h : xs.map f = ys.map some) : xs.filterMap f = ys := by
  induction xs generalizing ys with
  | nil =>
    cases ys with
    | nil => rfl
    | cons _ _ => simp at h
  | cons x rest ih =>
    cases ys with
    | nil => simp at h
    | cons y yrs =>
      simp only [List.map_cons, List.cons.injEq] at h
      simp [h.1, ih h.2]

theorem map_eq_map_some_of_all_isSome {α β : Type} {f : α → Option β} (xs : List α)
    (h : ∀ x ∈ xs, (f x).isSome = true) : xs.map f = (xs.filterMap f).map some := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    have hx := h x List.mem_cons_self
    cases hfx : f x with
    | none => simp [hfx] at hx
    | some y =>
      simp only [List.map_cons, List.filterMap_cons, hfx, List.cons.injEq, true_and]
      exact ih fun z hz => h z (List.mem_cons_of_mem _ hz)

theorem nodup_key_unique_val {α β : Type} {kvs : List (α × β)}
    (hnd : (kvs.map Prod.fst).Nodup) {k : α} {v1 v2 : β}
    (h1 : (k, v1) ∈ kvs) (h2 : (k, v2) ∈ kvs) : v1 = v2 := by
  induction kvs with
  | nil => cases h1
  | cons kv rest ih =>
    rw [List.map_cons, List.nodup_cons] at hnd
    rcases List.mem_cons.mp h1 with h1e | h1r <;> rcases List.mem_cons.mp h2 with h2e | h2r
    · rw [← h1e] at h2e
      exact (Prod.mk.inj h2e).2.symm
    · subst h1e
      exfalso
      exact hnd.1 (List.mem_map.mpr ⟨(k, v2), h2r, rfl⟩)
    · subst h2e
      exfalso
      exact hnd.1 (List.mem_map.mpr ⟨(k, v1), h1r, rfl⟩)
    · exact ih hnd.2 h1r h2r

theorem splitLinesChars_cons_ne (acc : List Char) {c : Char} (hc : c ≠ '\n') (rest : List Char) :
    splitLinesChars acc (c :: rest) = splitLinesChars (c :: acc) rest := by
  conv => lhs; unfold splitLinesChars
  split <;> rename_i heq
  · cases heq
  · exfalso; exact hc (List.cons.inj heq).1
  · cases heq; rfl

theorem splitLinesChars_append_nl (acc pre rest : List Char) (hpre : '\n' ∉ pre) :
    splitLinesChars acc (pre ++ '\n' :: rest) =
      String.ofList (acc.reverse ++ pre) :: splitLinesChars [] rest := by
  induction pre generalizing acc with
  | nil =>
    simp [splitLinesChars]
  | cons c cs ih =>
    have hc : c ≠ '\n' := fun heq => hpre (heq ▸ List.mem_cons_self)
    have hcs : '\n' ∉ cs := fun hm => hpre (List.mem_cons_of_mem _ hm)
    simp only [List.cons_append]
    rw [splitLinesChars_cons_ne acc hc, ih (c :: acc) hcs]
    simp [List.reverse_cons, List.append_assoc]

theorem splitLines_cons_nl (a b : String) (ha : '\n' ∉ a.toList) :
    splitLines (a ++ "\n" ++ b) = stripTrailingCR a :: splitLines b := by
  unfold splitLines
  have hlist : (a ++ "\n" ++ b).toList = a.toList ++ '\n' :: b.toList := by
    simp [String.toList_append, List.append_assoc]
  rw [hlist, splitLinesChars_append_nl [] a.toList b.toList ha]
  simp [String.ofList_toList]

theorem splitKeyValueChars_cons_ne (acc : List Char) {c : Char} (hc : c ≠ ':') (rest : List Char) :
    splitKeyValueChars acc (c :: rest) = splitKeyValueChars (c :: acc) rest := by
  conv => lhs; unfold splitKeyValueChars
  split <;> rename_i heq
  · cases heq
  · exfalso; exact hc (List.cons.inj heq).1
  · exfalso; exact hc (List.cons.inj heq).1
  · cases heq; rfl

theorem splitKeyValueChars_append (acc pre rest : List Char)
    (hpre : ':' ∉ pre) (hne : acc ≠ [] ∨ pre ≠ []) :
    splitKeyValueChars acc (pre ++ ':' :: ' ' :: rest) =
      some (String.ofList (acc.reverse ++ pre), String.ofList rest) := by
  induction pre generalizing acc with
  | nil =>
    have hacc : acc ≠ [] := by
      rcases hne with h | h
      · exact h
      · exact absurd rfl h
    have hempty : acc.isEmpty = false := List.isEmpty_eq_false_iff.mpr hacc
    simp [splitKeyValueChars, hempty]
  | cons c cs ih =>
    have hc : c ≠ ':' := fun heq => hpre (heq ▸ List.mem_cons_self)
    have hcs : ':' ∉ cs := fun hm => hpre (List.mem_cons_of_mem _ hm)
    simp only [List.cons_append]
    rw [splitKeyValueChars_cons_ne acc hc, ih (c :: acc) hcs (Or.inl (List.cons_ne_nil c acc))]
    simp [List.reverse_cons, List.append_assoc]

theorem splitKeyValue_of_colon_space {k v : String} (hne : k ≠ "") (hnc : ':' ∉ k.toList) :
    splitKeyValue (k ++ ": " ++ v) = some (k, v) := by
  unfold splitKeyValue
  have hlist : (k ++ ": " ++ v).toList = k.toList ++ ':' :: ' ' :: v.toList := by
    simp [String.toList_append, List.append_assoc]
  rw [hlist]
  have hkne : k.toList ≠ [] := by
    intro h
    apply hne
    rw [← String.ofList_toList (s := k), h]
  simpa [String.ofList_toList] using
    splitKeyValueChars_append [] k.toList v.toList hnc (Or.inr hkne)

theorem splitKeyValueChars_eq_some_iff (acc cs : List Char) (k v : String) :
    splitKeyValueChars acc cs = some (k, v) →
      ∃ pre, cs = pre ++ ':' :: ' ' :: v.toList ∧ ':' ∉ pre ∧
        String.ofList (acc.reverse ++ pre) = k ∧ (acc.reverse ++ pre) ≠ [] := by
  induction cs generalizing acc with
  | nil =>
    intro h
    simp [splitKeyValueChars] at h
  | cons c rest ih =>
    intro h
    by_cases hc : c = ':'
    · subst hc
      cases rest with
      | nil => simp [splitKeyValueChars] at h
      | cons c2 rest2 =>
        by_cases hc2 : c2 = ' '
        · subst hc2
          unfold splitKeyValueChars at h
          by_cases hemp : acc.isEmpty = true
          · simp [hemp] at h
          · simp [hemp] at h
            rcases h with ⟨hk, hv⟩
            have hne : acc ≠ [] := fun ha => hemp (by simp [ha])
            have hrv : rest2 = v.toList := by
              rw [← hv, String.toList_ofList]
            refine ⟨[], by simp [hrv], List.not_mem_nil, ?_, ?_⟩
            · simpa using hk
            · simpa [List.reverse_eq_nil_iff] using hne
        · unfold splitKeyValueChars at h
          simp [hc2] at h
    · rw [splitKeyValueChars_cons_ne acc hc] at h
      obtain ⟨pre, hrest, hnc, hk, hne⟩ := ih (c :: acc) h
      refine ⟨c :: pre, by simp [hrest], ?_, ?_, ?_⟩
      · intro hm
        rcases List.mem_cons.mp hm with rfl | h'
        · exact hc rfl
        · exact hnc h'
      · simpa [List.reverse_cons, List.append_assoc] using hk
      · simp

theorem splitKeyValue_eq_some_line {line k v : String} (h : splitKeyValue line = some (k, v)) :
    line = k ++ ": " ++ v := by
  obtain ⟨pre, hlist, _, hk, _⟩ := splitKeyValueChars_eq_some_iff [] line.toList k v h
  simp only [List.reverse_nil, List.nil_append] at hk
  have h1 : (k ++ ": " ++ v).toList = pre ++ ':' :: ' ' :: v.toList := by
    rw [← hk]
    simp [String.toList_append, List.append_assoc]
  rw [← String.ofList_toList (s := line), ← String.ofList_toList (s := k ++ ": " ++ v), hlist, h1]

theorem validHeader_unique {input : String} {h1 h2 : Header}
    (hv1 : ValidHeader input h1) (hv2 : ValidHeader input h2) : h1 = h2 := by
  rcases hv1 with ⟨b1, t1, kvs1, s1, m1, e1, o1, r1, hl1, hnf1, hmap1, _, hnd1, _,
    hs1, hps1, hm1, hpm1, he1, hpe1, ht1, _, _, ho1, hpo1, hr1, hpr1, hes1⟩
  rcases hv2 with ⟨b2, t2, kvs2, s2, m2, e2, o2, r2, hl2, hnf2, hmap2, _, _, _,
    hs2, hps2, hm2, hpm2, he2, hpe2, ht2, _, _, ho2, hpo2, hr2, hpr2, hes2⟩
  rw [hl1] at hl2
  have hl2' : b1 ++ "```" :: t1 = b2 ++ "```" :: t2 := (List.cons.inj hl2).2
  obtain ⟨hb, _⟩ := split_before_first_unique hl2' hnf1 hnf2
  subst hb
  have hkvs : kvs1 = kvs2 := (map_eq_map_some_filterMap hmap1).symm.trans
    (map_eq_map_some_filterMap hmap2)
  subst hkvs
  have hsEq : s1 = s2 := nodup_key_unique_val hnd1 hs1 hs2
  have hmEq : m1 = m2 := nodup_key_unique_val hnd1 hm1 hm2
  have heEq : e1 = e2 := nodup_key_unique_val hnd1 he1 he2
  have htEq : h1.tooling = h2.tooling := nodup_key_unique_val hnd1 ht1 ht2
  have hoEq : o1 = o2 := nodup_key_unique_val hnd1 ho1 ho2
  have hrEq : r1 = r2 := nodup_key_unique_val hnd1 hr1 hr2
  have hesEq : h1.earlyStop = h2.earlyStop := by
    rcases hes1 with ⟨hnin1, h1none⟩ | ⟨esStr1, es1, hmem1, hp1, h1some⟩
    · rcases hes2 with ⟨_, h2none⟩ | ⟨esStr2, _, hmem2, _, _⟩
      · rw [h1none, h2none]
      · exact absurd (List.mem_map.mpr ⟨("EARLY_STOP", esStr2), hmem2, rfl⟩) hnin1
    · rcases hes2 with ⟨hnin2, _⟩ | ⟨esStr2, es2, hmem2, hp2, h2some⟩
      · exact absurd (List.mem_map.mpr ⟨("EARLY_STOP", esStr1), hmem1, rfl⟩) hnin2
      · have hstrEq : esStr1 = esStr2 := nodup_key_unique_val hnd1 hmem1 hmem2
        subst hstrEq
        rw [hp1] at hp2
        cases hp2
        rw [h1some, h2some]
  subst hsEq hmEq heEq hoEq hrEq
  rw [hps1] at hps2
  rw [hpm1] at hpm2
  rw [hpe1] at hpe2
  rw [hpo1] at hpo2
  rw [hpr1] at hpr2
  cases h1
  cases h2
  simp only at hps2 hpm2 hpe2 htEq hpo2 hpr2 hesEq
  cases hps2
  cases hpm2
  cases hpe2
  cases hpo2
  cases hpr2
  subst htEq
  subst hesEq
  rfl

theorem validHeader_and_refusal_disjoint {input : String} {hdr : Header} {err : HeaderError}
    (hv : ValidHeader input hdr) (hr : HeaderRefusal input err) : False := by
  rcases hv with ⟨body, tail, kvs, sStr, mStr, eStr, oStr, rStr, hlines, hnf, hmap, hkeys, hnd, hall,
    hs, hps, hm, hpm, he, hpe, ht, htv, hunexec, ho, hpo, hrep, hprep, hes⟩
  have hfm : body.filterMap splitKeyValue = kvs := map_eq_map_some_filterMap hmap
  cases hr with
  | missingOpeningFence hno =>
    exact hno (by simp [hlines])
  | missingClosingFence hrest hnin =>
    rw [hlines] at hrest
    cases hrest
    exact hnin (by simp)
  | malformedLine hlines2 hnf2 hmem hnone =>
    rw [hlines] at hlines2
    obtain ⟨hb, _⟩ := split_before_first_unique (List.cons.inj hlines2).2 hnf hnf2
    subst hb
    have hnoneMem : (none : Option (String × String)) ∈ body.map splitKeyValue :=
      List.mem_map.mpr ⟨_, hmem, hnone⟩
    rw [hmap] at hnoneMem
    obtain ⟨_, _, hcontra⟩ := List.mem_map.mp hnoneMem
    cases hcontra
  | unknownKey hlines2 hnf2 hmem hsome hnin =>
    rw [hlines] at hlines2
    obtain ⟨hb, _⟩ := split_before_first_unique (List.cons.inj hlines2).2 hnf hnf2
    subst hb
    have hkvMem : some (_, _) ∈ body.map splitKeyValue := List.mem_map.mpr ⟨_, hmem, hsome⟩
    rw [hmap] at hkvMem
    obtain ⟨kv, hkv, heq⟩ := List.mem_map.mp hkvMem
    cases heq
    exact hnin (hkeys _ hkv)
  | @duplicateKey _ _ k hlines2 hnf2 hcnt =>
    rw [hlines] at hlines2
    obtain ⟨hb, _⟩ := split_before_first_unique (List.cons.inj hlines2).2 hnf hnf2
    subst hb
    rw [hfm] at hcnt
    have hle := (list_nodup_iff_count_le_one (kvs.map Prod.fst)).mp hnd k
    omega
  | missingKey hlines2 hnf2 hreq hnin =>
    rw [hlines] at hlines2
    obtain ⟨hb, _⟩ := split_before_first_unique (List.cons.inj hlines2).2 hnf hnf2
    subst hb
    rw [hfm] at hnin
    exact hnin (hall _ hreq)
  | invalidStatus hlines2 hnf2 hmem hnone =>
    rw [hlines] at hlines2
    obtain ⟨hb, _⟩ := split_before_first_unique (List.cons.inj hlines2).2 hnf hnf2
    subst hb
    rw [hfm] at hmem
    have heq := nodup_key_unique_val hnd hmem hs
    rw [heq, hps] at hnone
    cases hnone
  | invalidMode hlines2 hnf2 hmem hnone =>
    rw [hlines] at hlines2
    obtain ⟨hb, _⟩ := split_before_first_unique (List.cons.inj hlines2).2 hnf hnf2
    subst hb
    rw [hfm] at hmem
    have heq := nodup_key_unique_val hnd hmem hm
    rw [heq, hpm] at hnone
    cases hnone
  | invalidExecuted hlines2 hnf2 hmem hnone =>
    rw [hlines] at hlines2
    obtain ⟨hb, _⟩ := split_before_first_unique (List.cons.inj hlines2).2 hnf hnf2
    subst hb
    rw [hfm] at hmem
    have heq := nodup_key_unique_val hnd hmem he
    rw [heq, hpe] at hnone
    cases hnone
  | invalidTooling hlines2 hnf2 hmem hnv =>
    rw [hlines] at hlines2
    obtain ⟨hb, _⟩ := split_before_first_unique (List.cons.inj hlines2).2 hnf hnf2
    subst hb
    rw [hfm] at hmem
    have heq := nodup_key_unique_val hnd hmem ht
    rw [heq] at hnv
    exact hnv htv
  | unexecutedNonNoneTooling hlines2 hnf2 hexMem htMem hne =>
    rw [hlines] at hlines2
    obtain ⟨hb, _⟩ := split_before_first_unique (List.cons.inj hlines2).2 hnf hnf2
    subst hb
    rw [hfm] at hexMem htMem
    have heEq := nodup_key_unique_val hnd hexMem he
    have htEq := nodup_key_unique_val hnd htMem ht
    subst heEq htEq
    have hexFalse : hdr.executed = false := by
      simp [parseExecutedValue] at hpe
      exact hpe
    exact hne (hunexec hexFalse)
  | invalidObligationsDischarged hlines2 hnf2 hmem hnone =>
    rw [hlines] at hlines2
    obtain ⟨hb, _⟩ := split_before_first_unique (List.cons.inj hlines2).2 hnf hnf2
    subst hb
    rw [hfm] at hmem
    have heq := nodup_key_unique_val hnd hmem ho
    rw [heq, hpo] at hnone
    cases hnone
  | invalidRepairRoundsUsed hlines2 hnf2 hmem hnone =>
    rw [hlines] at hlines2
    obtain ⟨hb, _⟩ := split_before_first_unique (List.cons.inj hlines2).2 hnf hnf2
    subst hb
    rw [hfm] at hmem
    have heq := nodup_key_unique_val hnd hmem hrep
    rw [heq, hprep] at hnone
    cases hnone
  | invalidEarlyStop hlines2 hnf2 hmem hnone =>
    rw [hlines] at hlines2
    obtain ⟨hb, _⟩ := split_before_first_unique (List.cons.inj hlines2).2 hnf hnf2
    subst hb
    rw [hfm] at hmem
    rcases hes with ⟨hnin, _⟩ | ⟨esStr, es, hesMem, hpes, _⟩
    · exact hnin (List.mem_map.mpr ⟨_, hmem, rfl⟩)
    · have heq := nodup_key_unique_val hnd hmem hesMem
      rw [heq, hpes] at hnone
      cases hnone

theorem validHeader_total (input : String) :
    (∃ hdr, ValidHeader input hdr) ∨ (∃ err, HeaderRefusal input err) := by
  cases hlines : splitLines input with
  | nil =>
    exact .inr ⟨.missingOpeningFence, .missingOpeningFence (by simp [hlines])⟩
  | cons first rest =>
    by_cases hfirst : first = "```yaml"
    · subst hfirst
      by_cases hclose : "```" ∈ rest
      · obtain ⟨body, tail, rfl, hnf⟩ := exists_split_before_first rest hclose
        by_cases hmal : ∃ line ∈ body, splitKeyValue line = none
        · obtain ⟨line, hmem, hnone⟩ := hmal
          exact .inr ⟨.malformedLine line, .malformedLine hlines hnf hmem hnone⟩
        · have hallSome : ∀ line ∈ body, (splitKeyValue line).isSome = true := by
            intro line hmem
            cases hkv : splitKeyValue line with
            | none => exact absurd ⟨line, hmem, hkv⟩ hmal
            | some _ => rfl
          let kvs := body.filterMap splitKeyValue
          have hmap : body.map splitKeyValue = kvs.map some :=
            map_eq_map_some_of_all_isSome body hallSome
          by_cases hunk : ∃ kv ∈ kvs, kv.1 ∉ allowedHeaderKeys
          · obtain ⟨⟨k, v⟩, hkvMem, hnin⟩ := hunk
            have hlineMem : ∃ line ∈ body, splitKeyValue line = some (k, v) := by
              have hsm : some (k, v) ∈ body.map splitKeyValue := by
                rw [hmap]
                exact List.mem_map.mpr ⟨(k, v), hkvMem, rfl⟩
              exact List.mem_map.mp hsm
            obtain ⟨line, hlm, hls⟩ := hlineMem
            exact .inr ⟨.unknownKey k, .unknownKey hlines hnf hlm hls hnin⟩
          · have hkeys : ∀ kv ∈ kvs, kv.1 ∈ allowedHeaderKeys := by
              intro kv hkv
              exact Classical.byContradiction fun hnin => hunk ⟨kv, hkv, hnin⟩
            by_cases hnd : (kvs.map Prod.fst).Nodup
            · by_cases hreq : ∀ k ∈ requiredHeaderKeys, k ∈ kvs.map Prod.fst
              · have lookupKey : ∀ k ∈ requiredHeaderKeys, ∃ v, (k, v) ∈ kvs := by
                  intro k hk
                  obtain ⟨⟨k', v⟩, hmem, hfst⟩ := List.mem_map.mp (hreq k hk)
                  dsimp at hfst
                  subst hfst
                  exact ⟨v, hmem⟩
                obtain ⟨sStr, hsMem⟩ := lookupKey "STATUS" (by decide)
                obtain ⟨mStr, hmMem⟩ := lookupKey "MODE" (by decide)
                obtain ⟨eStr, heMem⟩ := lookupKey "EXECUTED" (by decide)
                obtain ⟨tStr, htMem⟩ := lookupKey "TOOLING" (by decide)
                obtain ⟨oStr, hoMem⟩ := lookupKey "OBLIGATIONS_DISCHARGED" (by decide)
                obtain ⟨rStr, hrMem⟩ := lookupKey "REPAIR_ROUNDS_USED" (by decide)
                cases hps : parseStatusValue sStr with
                | none =>
                  exact .inr ⟨.invalidStatus sStr, .invalidStatus hlines hnf hsMem hps⟩
                | some st =>
                  cases hpm : parseModeValue mStr with
                  | none =>
                    exact .inr ⟨.invalidMode mStr, .invalidMode hlines hnf hmMem hpm⟩
                  | some md =>
                    cases hpe : parseExecutedValue eStr with
                    | none =>
                      exact .inr ⟨.invalidExecuted eStr, .invalidExecuted hlines hnf heMem hpe⟩
                    | some ex =>
                      by_cases htv : ValidToolingString tStr
                      · cases hpo : parseObligationsValue oStr with
                        | none =>
                          exact .inr ⟨.invalidObligationsDischarged oStr,
                            .invalidObligationsDischarged hlines hnf hoMem hpo⟩
                        | some ob =>
                          cases hpr : parseRepairRoundsValue rStr with
                          | none =>
                            exact .inr ⟨.invalidRepairRoundsUsed rStr,
                              .invalidRepairRoundsUsed hlines hnf hrMem hpr⟩
                          | some rep =>
                            by_cases hunex : ex = false → tStr = "none"
                            · by_cases hesIn : "EARLY_STOP" ∈ kvs.map Prod.fst
                              · obtain ⟨⟨k', esStr⟩, hesMem, hfst⟩ := List.mem_map.mp hesIn
                                dsimp at hfst
                                subst hfst
                                cases hpes : parseEarlyStopValue esStr with
                                | none =>
                                  exact .inr ⟨.invalidEarlyStop esStr,
                                    .invalidEarlyStop hlines hnf hesMem hpes⟩
                                | some es =>
                                  let hdr : Header :=
                                    { status := st
                                      mode := md
                                      executed := ex
                                      tooling := tStr
                                      obligationsDischarged := ob
                                      repairRoundsUsed := rep
                                      earlyStop := some es }
                                  exact .inl ⟨hdr, body, tail, kvs, sStr, mStr, eStr, oStr, rStr,
                                    hlines, hnf, hmap, hkeys, hnd, hreq,
                                    hsMem, hps, hmMem, hpm, heMem, hpe, htMem, htv, hunex,
                                    hoMem, hpo, hrMem, hpr,
                                    Or.inr ⟨esStr, es, hesMem, hpes, rfl⟩⟩
                              · let hdr : Header :=
                                  { status := st
                                    mode := md
                                    executed := ex
                                    tooling := tStr
                                    obligationsDischarged := ob
                                    repairRoundsUsed := rep
                                    earlyStop := none }
                                exact .inl ⟨hdr, body, tail, kvs, sStr, mStr, eStr, oStr, rStr,
                                  hlines, hnf, hmap, hkeys, hnd, hreq,
                                  hsMem, hps, hmMem, hpm, heMem, hpe, htMem, htv, hunex,
                                  hoMem, hpo, hrMem, hpr,
                                  Or.inl ⟨hesIn, rfl⟩⟩
                            · have ⟨hexF, htNe⟩ := Classical.not_imp.mp hunex
                              have heStrEq : eStr = "false" := by
                                subst hexF
                                unfold parseExecutedValue at hpe
                                split at hpe <;> simp_all
                              subst heStrEq
                              exact .inr ⟨.unexecutedNonNoneTooling tStr,
                                .unexecutedNonNoneTooling hlines hnf heMem htMem htNe⟩
                      · exact .inr ⟨.invalidTooling tStr, .invalidTooling hlines hnf htMem htv⟩
              · obtain ⟨k, hnk⟩ := Classical.not_forall.mp hreq
                obtain ⟨hkr, hkn⟩ := Classical.not_imp.mp hnk
                exact .inr ⟨.missingKey k, .missingKey hlines hnf hkr hkn⟩
            · obtain ⟨k, hcnt⟩ := (list_not_nodup_iff_exists_count_ge_two (kvs.map Prod.fst)).mp hnd
              exact .inr ⟨.duplicateKey k, .duplicateKey hlines hnf hcnt⟩
      · exact .inr ⟨.missingClosingFence, .missingClosingFence hlines hclose⟩
    · exact .inr ⟨.missingOpeningFence, .missingOpeningFence (by simp [hlines, hfirst])⟩

theorem validHeader_iff_healthy {input : String} :
    (∃ hdr, ValidHeader input hdr) ↔ Healthy.HealthyHeaderInput input := by
  constructor
  · rintro ⟨hdr, body, tail, kvs, sStr, mStr, eStr, oStr, rStr,
      hlines, _, hmap, hkeys, hnd, hall,
      hs, hps, hm, hpm, he, hpe, ht, htv, hunex, ho, hpo, hr, hpr, hes⟩
    have hsIn : sStr ∈ ["VERIFIED", "PARTIAL", "FAILED"] := by
      unfold parseStatusValue at hps; split at hps <;> simp_all
    have hmIn : mStr ∈ ["FORMAL_PROOF", "EMPIRICAL"] := by
      unfold parseModeValue at hpm; split at hpm <;> simp_all
    have heIn : eStr ∈ ["true", "false"] := by
      unfold parseExecutedValue at hpe; split at hpe <;> simp_all
    have hoIn : oStr ∈ ["0/5", "1/5", "2/5", "3/5", "4/5", "5/5"] := by
      unfold parseObligationsValue at hpo; split at hpo <;> simp_all
    have hrIn : rStr ∈ ["0/3", "1/3", "2/3", "3/3"] := by
      unfold parseRepairRoundsValue at hpr; split at hpr <;> simp_all
    have hunexStr : eStr = "false" → hdr.tooling = "none" := by
      intro hef
      subst hef
      have hexF : hdr.executed = false := by
        simp [parseExecutedValue] at hpe
        exact hpe
      exact hunex hexF
    have hbodyEq : body = kvs.map fun kv => kv.1 ++ ": " ++ kv.2 := by
      suffices ∀ (bs : List String) (ps : List (String × String)),
          bs.map splitKeyValue = ps.map some → bs = ps.map fun kv => kv.1 ++ ": " ++ kv.2 from
        this body kvs hmap
      intro bs
      induction bs with
      | nil =>
        intro ps hm'
        cases ps with
        | nil => rfl
        | cons _ _ => simp at hm'
      | cons l ls ih =>
        intro ps hm'
        cases ps with
        | nil => simp at hm'
        | cons kv kvs' =>
          simp only [List.map_cons, List.cons.injEq] at hm' ⊢
          exact ⟨splitKeyValue_eq_some_line hm'.1, ih kvs' hm'.2⟩
    have hndKvs : kvs.Nodup := nodup_of_map Prod.fst hnd
    rcases hes with ⟨hninEs, _⟩ | ⟨esStr, es, hesMem, hpes, _⟩
    · let canonicalKvs : List (String × String) :=
        [ ("STATUS", sStr)
        , ("MODE", mStr)
        , ("EXECUTED", eStr)
        , ("TOOLING", hdr.tooling)
        , ("OBLIGATIONS_DISCHARGED", oStr)
        , ("REPAIR_ROUNDS_USED", rStr) ]
      have hndCanon : canonicalKvs.Nodup := by
        apply nodup_of_map Prod.fst
        change ["STATUS", "MODE", "EXECUTED", "TOOLING", "OBLIGATIONS_DISCHARGED",
          "REPAIR_ROUNDS_USED"].Nodup
        decide
      have hpermKvs : kvs.Perm canonicalKvs := by
        refine (List.perm_ext_iff_of_nodup hndKvs hndCanon).mpr fun ⟨k, v⟩ => ?_
        constructor
        · intro hmem
          have hk := hkeys (k, v) hmem
          simp only [allowedHeaderKeys, requiredHeaderKeys, List.cons_append,
            List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at hk
          rcases hk with rfl | rfl | rfl | rfl | rfl | rfl | rfl
          · have := nodup_key_unique_val hnd hmem hs; subst this; simp [canonicalKvs]
          · have := nodup_key_unique_val hnd hmem hm; subst this; simp [canonicalKvs]
          · have := nodup_key_unique_val hnd hmem he; subst this; simp [canonicalKvs]
          · have := nodup_key_unique_val hnd hmem ht; subst this; simp [canonicalKvs]
          · have := nodup_key_unique_val hnd hmem ho; subst this; simp [canonicalKvs]
          · have := nodup_key_unique_val hnd hmem hr; subst this; simp [canonicalKvs]
          · exact absurd (List.mem_map.mpr ⟨("EARLY_STOP", v), hmem, rfl⟩) hninEs
        · intro hmem
          simp only [canonicalKvs, List.mem_cons, List.not_mem_nil, or_false] at hmem
          rcases hmem with h | h | h | h | h | h <;> cases h
          · exact hs
          · exact hm
          · exact he
          · exact ht
          · exact ho
          · exact hr
      have hpermBody : body.Perm (canonicalKvs.map fun kv => kv.1 ++ ": " ++ kv.2) := by
        rw [hbodyEq]
        exact hpermKvs.map _
      refine ⟨sStr, mStr, eStr, hdr.tooling, oStr, rStr, [], body, tail,
        hsIn, hmIn, heIn, (healthy_isSingleLineTooling_iff _).mpr htv, hunexStr, hoIn, hrIn,
        Or.inl rfl, by simpa [healthy_docLines_eq] using hlines,
        by simpa [canonicalKvs] using hpermBody⟩
    · have hesStrIn : esStr = "PROVED_IMPOSSIBLE" ∨ esStr = "EXTERNAL_BLOCKER" := by
        unfold parseEarlyStopValue at hpes; split at hpes <;> simp_all
      let canonicalKvs : List (String × String) :=
        [ ("STATUS", sStr)
        , ("MODE", mStr)
        , ("EXECUTED", eStr)
        , ("TOOLING", hdr.tooling)
        , ("OBLIGATIONS_DISCHARGED", oStr)
        , ("REPAIR_ROUNDS_USED", rStr)
        , ("EARLY_STOP", esStr) ]
      have hndCanon : canonicalKvs.Nodup := by
        apply nodup_of_map Prod.fst
        change ["STATUS", "MODE", "EXECUTED", "TOOLING", "OBLIGATIONS_DISCHARGED",
          "REPAIR_ROUNDS_USED", "EARLY_STOP"].Nodup
        decide
      have hpermKvs : kvs.Perm canonicalKvs := by
        refine (List.perm_ext_iff_of_nodup hndKvs hndCanon).mpr fun ⟨k, v⟩ => ?_
        constructor
        · intro hmem
          have hk := hkeys (k, v) hmem
          simp only [allowedHeaderKeys, requiredHeaderKeys, List.cons_append,
            List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at hk
          rcases hk with rfl | rfl | rfl | rfl | rfl | rfl | rfl
          · have := nodup_key_unique_val hnd hmem hs; subst this; simp [canonicalKvs]
          · have := nodup_key_unique_val hnd hmem hm; subst this; simp [canonicalKvs]
          · have := nodup_key_unique_val hnd hmem he; subst this; simp [canonicalKvs]
          · have := nodup_key_unique_val hnd hmem ht; subst this; simp [canonicalKvs]
          · have := nodup_key_unique_val hnd hmem ho; subst this; simp [canonicalKvs]
          · have := nodup_key_unique_val hnd hmem hr; subst this; simp [canonicalKvs]
          · have := nodup_key_unique_val hnd hmem hesMem; subst this; simp [canonicalKvs]
        · intro hmem
          simp only [canonicalKvs, List.mem_cons, List.not_mem_nil, or_false] at hmem
          rcases hmem with h | h | h | h | h | h | h <;> cases h
          · exact hs
          · exact hm
          · exact he
          · exact ht
          · exact ho
          · exact hr
          · exact hesMem
      have hpermBody : body.Perm (canonicalKvs.map fun kv => kv.1 ++ ": " ++ kv.2) := by
        rw [hbodyEq]
        exact hpermKvs.map _
      have hesLineChoice : ["EARLY_STOP: " ++ esStr] = [] ∨
          ["EARLY_STOP: " ++ esStr] = ["EARLY_STOP: PROVED_IMPOSSIBLE"] ∨
          ["EARLY_STOP: " ++ esStr] = ["EARLY_STOP: EXTERNAL_BLOCKER"] := by
        rcases hesStrIn with rfl | rfl
        · exact Or.inr (Or.inl rfl)
        · exact Or.inr (Or.inr rfl)
      refine ⟨sStr, mStr, eStr, hdr.tooling, oStr, rStr, ["EARLY_STOP: " ++ esStr], body, tail,
        hsIn, hmIn, heIn, (healthy_isSingleLineTooling_iff _).mpr htv, hunexStr, hoIn, hrIn,
        hesLineChoice, by simpa [healthy_docLines_eq] using hlines,
        by simpa [canonicalKvs] using hpermBody⟩
  · rintro ⟨sStr, mStr, eStr, tStr, oStr, rStr, earlyStopLine, body, tail,
      hsIn, hmIn, heIn, htv, hunexStr, hoIn, hrIn, hesChoice, hlines, hperm⟩
    have hst : ∃ st, parseStatusValue sStr = some st := by
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hsIn
      rcases hsIn with rfl | rfl | rfl <;> exact ⟨_, rfl⟩
    have hmd : ∃ md, parseModeValue mStr = some md := by
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hmIn
      rcases hmIn with rfl | rfl <;> exact ⟨_, rfl⟩
    have hex : ∃ ex, parseExecutedValue eStr = some ex := by
      simp only [List.mem_cons, List.not_mem_nil, or_false] at heIn
      rcases heIn with rfl | rfl <;> exact ⟨_, rfl⟩
    have hob : ∃ ob, parseObligationsValue oStr = some ob := by
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hoIn
      rcases hoIn with rfl | rfl | rfl | rfl | rfl | rfl <;> exact ⟨_, rfl⟩
    have hrep : ∃ rep, parseRepairRoundsValue rStr = some rep := by
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hrIn
      rcases hrIn with rfl | rfl | rfl | rfl <;> exact ⟨_, rfl⟩
    obtain ⟨st, hps⟩ := hst
    obtain ⟨md, hpm⟩ := hmd
    obtain ⟨ex, hpe⟩ := hex
    obtain ⟨ob, hpo⟩ := hob
    obtain ⟨rep, hpr⟩ := hrep
    have hunex : ex = false → tStr = "none" := by
      intro hexF
      apply hunexStr
      subst hexF
      unfold parseExecutedValue at hpe
      split at hpe <;> simp_all
    have h1 : splitKeyValue ("STATUS" ++ ": " ++ sStr) = some ("STATUS", sStr) :=
      splitKeyValue_of_colon_space (by decide) (by decide)
    have h2 : splitKeyValue ("MODE" ++ ": " ++ mStr) = some ("MODE", mStr) :=
      splitKeyValue_of_colon_space (by decide) (by decide)
    have h3 : splitKeyValue ("EXECUTED" ++ ": " ++ eStr) = some ("EXECUTED", eStr) :=
      splitKeyValue_of_colon_space (by decide) (by decide)
    have h4 : splitKeyValue ("TOOLING" ++ ": " ++ tStr) = some ("TOOLING", tStr) :=
      splitKeyValue_of_colon_space (by decide) (by decide)
    have h5 : splitKeyValue ("OBLIGATIONS_DISCHARGED" ++ ": " ++ oStr) =
        some ("OBLIGATIONS_DISCHARGED", oStr) :=
      splitKeyValue_of_colon_space (by decide) (by decide)
    have h6 : splitKeyValue ("REPAIR_ROUNDS_USED" ++ ": " ++ rStr) =
        some ("REPAIR_ROUNDS_USED", rStr) :=
      splitKeyValue_of_colon_space (by decide) (by decide)
    rcases hesChoice with rfl | rfl | rfl
    · let canonLines : List String :=
        [ "STATUS: " ++ sStr
        , "MODE: " ++ mStr
        , "EXECUTED: " ++ eStr
        , "TOOLING: " ++ tStr
        , "OBLIGATIONS_DISCHARGED: " ++ oStr
        , "REPAIR_ROUNDS_USED: " ++ rStr ]
      let canonKvs : List (String × String) :=
        [ ("STATUS", sStr)
        , ("MODE", mStr)
        , ("EXECUTED", eStr)
        , ("TOOLING", tStr)
        , ("OBLIGATIONS_DISCHARGED", oStr)
        , ("REPAIR_ROUNDS_USED", rStr) ]
      have hperm' : body.Perm canonLines := by simpa [canonLines] using hperm
      have hnfCanon : "```" ∉ canonLines := by
        intro hmem
        simp only [canonLines, List.mem_cons, List.not_mem_nil, or_false] at hmem
        rcases hmem with h | h | h | h | h | h <;>
          have hch := congrArg String.toList h <;>
          simp [String.toList_append] at hch
      have hnf : "```" ∉ body := fun hm => hnfCanon (hperm'.mem_iff.mp hm)
      have hcanonMap : canonLines.map splitKeyValue = canonKvs.map some := by
        simp only [canonLines, canonKvs, List.map_cons, List.map_nil, List.cons.injEq, and_true]
        exact ⟨h1, h2, h3, h4, h5, h6⟩
      have hallSome : ∀ line ∈ body, (splitKeyValue line).isSome = true := by
        intro line hmem
        have hmem' : line ∈ canonLines := hperm'.mem_iff.mp hmem
        have hopt : splitKeyValue line ∈ canonLines.map splitKeyValue :=
          List.mem_map.mpr ⟨line, hmem', rfl⟩
        rw [hcanonMap] at hopt
        obtain ⟨_, _, heq⟩ := List.mem_map.mp hopt
        rw [← heq]
        rfl
      let kvs := body.filterMap splitKeyValue
      have hmap : body.map splitKeyValue = kvs.map some :=
        map_eq_map_some_of_all_isSome body hallSome
      have hpermOpt : (kvs.map some).Perm (canonKvs.map some) := by
        rw [← hmap, ← hcanonMap]
        exact hperm'.map splitKeyValue
      have hpermKvs : kvs.Perm canonKvs := by
        have hfm := hpermOpt.map (fun o => o.getD ("", ""))
        have hl : (kvs.map some).map (fun o => o.getD ("", "")) = kvs := by
          induction kvs with
          | nil => rfl
          | cons _ _ ih => simp [ih]
        have hr : (canonKvs.map some).map (fun o => o.getD ("", "")) = canonKvs := by
          simp [canonKvs]
        rw [hl, hr] at hfm
        exact hfm
      have hkeys : ∀ kv ∈ kvs, kv.1 ∈ allowedHeaderKeys := by
        intro kv hkv
        have hm := hpermKvs.mem_iff.mp hkv
        simp only [canonKvs, List.mem_cons, List.not_mem_nil, or_false] at hm
        rcases hm with rfl | rfl | rfl | rfl | rfl | rfl <;>
          simp [allowedHeaderKeys, requiredHeaderKeys]
      have hnd : (kvs.map Prod.fst).Nodup := by
        apply (hpermKvs.map Prod.fst).nodup_iff.mpr
        change ["STATUS", "MODE", "EXECUTED", "TOOLING", "OBLIGATIONS_DISCHARGED",
          "REPAIR_ROUNDS_USED"].Nodup
        decide
      have hall : ∀ k ∈ requiredHeaderKeys, k ∈ kvs.map Prod.fst := by
        intro k hk
        exact (hpermKvs.map Prod.fst).mem_iff.mpr (by simpa [canonKvs, requiredHeaderKeys] using hk)
      have hninEs : "EARLY_STOP" ∉ kvs.map Prod.fst := by
        intro hm
        have hm' := (hpermKvs.map Prod.fst).mem_iff.mp hm
        simp [canonKvs] at hm'
      let hdr : Header :=
        { status := st
          mode := md
          executed := ex
          tooling := tStr
          obligationsDischarged := ob
          repairRoundsUsed := rep
          earlyStop := none }
      exact ⟨hdr, body, tail, kvs, sStr, mStr, eStr, oStr, rStr,
        by simpa [healthy_docLines_eq] using hlines, hnf, hmap, hkeys, hnd, hall,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hps,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hpm,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hpe,
        hpermKvs.mem_iff.mpr (by simp [canonKvs, hdr]),
        (healthy_isSingleLineTooling_iff _).mp htv, hunex,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hpo,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hpr,
        Or.inl ⟨hninEs, rfl⟩⟩
    · let canonLines : List String :=
        [ "STATUS: " ++ sStr
        , "MODE: " ++ mStr
        , "EXECUTED: " ++ eStr
        , "TOOLING: " ++ tStr
        , "OBLIGATIONS_DISCHARGED: " ++ oStr
        , "REPAIR_ROUNDS_USED: " ++ rStr
        , "EARLY_STOP: PROVED_IMPOSSIBLE" ]
      let canonKvs : List (String × String) :=
        [ ("STATUS", sStr)
        , ("MODE", mStr)
        , ("EXECUTED", eStr)
        , ("TOOLING", tStr)
        , ("OBLIGATIONS_DISCHARGED", oStr)
        , ("REPAIR_ROUNDS_USED", rStr)
        , ("EARLY_STOP", "PROVED_IMPOSSIBLE") ]
      have hperm' : body.Perm canonLines := by simpa [canonLines] using hperm
      have hnfCanon : "```" ∉ canonLines := by
        intro hmem
        simp only [canonLines, List.mem_cons, List.not_mem_nil, or_false] at hmem
        rcases hmem with h | h | h | h | h | h | h <;>
          have hch := congrArg String.toList h <;>
          simp [String.toList_append] at hch
      have hnf : "```" ∉ body := fun hm => hnfCanon (hperm'.mem_iff.mp hm)
      have h7 : splitKeyValue ("EARLY_STOP" ++ ": " ++ "PROVED_IMPOSSIBLE") =
          some ("EARLY_STOP", "PROVED_IMPOSSIBLE") :=
        splitKeyValue_of_colon_space (by decide) (by decide)
      have hcanonMap : canonLines.map splitKeyValue = canonKvs.map some := by
        simp only [canonLines, canonKvs, List.map_cons, List.map_nil, List.cons.injEq, and_true]
        exact ⟨h1, h2, h3, h4, h5, h6, h7⟩
      have hallSome : ∀ line ∈ body, (splitKeyValue line).isSome = true := by
        intro line hmem
        have hmem' : line ∈ canonLines := hperm'.mem_iff.mp hmem
        have hopt : splitKeyValue line ∈ canonLines.map splitKeyValue :=
          List.mem_map.mpr ⟨line, hmem', rfl⟩
        rw [hcanonMap] at hopt
        obtain ⟨_, _, heq⟩ := List.mem_map.mp hopt
        rw [← heq]
        rfl
      let kvs := body.filterMap splitKeyValue
      have hmap : body.map splitKeyValue = kvs.map some :=
        map_eq_map_some_of_all_isSome body hallSome
      have hpermOpt : (kvs.map some).Perm (canonKvs.map some) := by
        rw [← hmap, ← hcanonMap]
        exact hperm'.map splitKeyValue
      have hpermKvs : kvs.Perm canonKvs := by
        have hfm := hpermOpt.map (fun o => o.getD ("", ""))
        have hl : (kvs.map some).map (fun o => o.getD ("", "")) = kvs := by
          induction kvs with
          | nil => rfl
          | cons _ _ ih => simp [ih]
        have hr : (canonKvs.map some).map (fun o => o.getD ("", "")) = canonKvs := by
          simp [canonKvs]
        rw [hl, hr] at hfm
        exact hfm
      have hkeys : ∀ kv ∈ kvs, kv.1 ∈ allowedHeaderKeys := by
        intro kv hkv
        have hm := hpermKvs.mem_iff.mp hkv
        simp only [canonKvs, List.mem_cons, List.not_mem_nil, or_false] at hm
        rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
          simp [allowedHeaderKeys, requiredHeaderKeys]
      have hnd : (kvs.map Prod.fst).Nodup := by
        apply (hpermKvs.map Prod.fst).nodup_iff.mpr
        change ["STATUS", "MODE", "EXECUTED", "TOOLING", "OBLIGATIONS_DISCHARGED",
          "REPAIR_ROUNDS_USED", "EARLY_STOP"].Nodup
        decide
      have hall : ∀ k ∈ requiredHeaderKeys, k ∈ kvs.map Prod.fst := by
        intro k hk
        exact (hpermKvs.map Prod.fst).mem_iff.mpr (by
          simp only [requiredHeaderKeys, List.mem_cons, List.not_mem_nil, or_false] at hk
          rcases hk with rfl | rfl | rfl | rfl | rfl | rfl <;> simp [canonKvs])
      let hdr : Header :=
        { status := st
          mode := md
          executed := ex
          tooling := tStr
          obligationsDischarged := ob
          repairRoundsUsed := rep
          earlyStop := some .provedImpossible }
      exact ⟨hdr, body, tail, kvs, sStr, mStr, eStr, oStr, rStr,
        by simpa [healthy_docLines_eq] using hlines, hnf, hmap, hkeys, hnd, hall,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hps,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hpm,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hpe,
        hpermKvs.mem_iff.mpr (by simp [canonKvs, hdr]),
        (healthy_isSingleLineTooling_iff _).mp htv, hunex,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hpo,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hpr,
        Or.inr ⟨"PROVED_IMPOSSIBLE", .provedImpossible,
          hpermKvs.mem_iff.mpr (by simp [canonKvs]), rfl, rfl⟩⟩
    · let canonLines : List String :=
        [ "STATUS: " ++ sStr
        , "MODE: " ++ mStr
        , "EXECUTED: " ++ eStr
        , "TOOLING: " ++ tStr
        , "OBLIGATIONS_DISCHARGED: " ++ oStr
        , "REPAIR_ROUNDS_USED: " ++ rStr
        , "EARLY_STOP: EXTERNAL_BLOCKER" ]
      let canonKvs : List (String × String) :=
        [ ("STATUS", sStr)
        , ("MODE", mStr)
        , ("EXECUTED", eStr)
        , ("TOOLING", tStr)
        , ("OBLIGATIONS_DISCHARGED", oStr)
        , ("REPAIR_ROUNDS_USED", rStr)
        , ("EARLY_STOP", "EXTERNAL_BLOCKER") ]
      have hperm' : body.Perm canonLines := by simpa [canonLines] using hperm
      have hnfCanon : "```" ∉ canonLines := by
        intro hmem
        simp only [canonLines, List.mem_cons, List.not_mem_nil, or_false] at hmem
        rcases hmem with h | h | h | h | h | h | h <;>
          have hch := congrArg String.toList h <;>
          simp [String.toList_append] at hch
      have hnf : "```" ∉ body := fun hm => hnfCanon (hperm'.mem_iff.mp hm)
      have h7 : splitKeyValue ("EARLY_STOP" ++ ": " ++ "EXTERNAL_BLOCKER") =
          some ("EARLY_STOP", "EXTERNAL_BLOCKER") :=
        splitKeyValue_of_colon_space (by decide) (by decide)
      have hcanonMap : canonLines.map splitKeyValue = canonKvs.map some := by
        simp only [canonLines, canonKvs, List.map_cons, List.map_nil, List.cons.injEq, and_true]
        exact ⟨h1, h2, h3, h4, h5, h6, h7⟩
      have hallSome : ∀ line ∈ body, (splitKeyValue line).isSome = true := by
        intro line hmem
        have hmem' : line ∈ canonLines := hperm'.mem_iff.mp hmem
        have hopt : splitKeyValue line ∈ canonLines.map splitKeyValue :=
          List.mem_map.mpr ⟨line, hmem', rfl⟩
        rw [hcanonMap] at hopt
        obtain ⟨_, _, heq⟩ := List.mem_map.mp hopt
        rw [← heq]
        rfl
      let kvs := body.filterMap splitKeyValue
      have hmap : body.map splitKeyValue = kvs.map some :=
        map_eq_map_some_of_all_isSome body hallSome
      have hpermOpt : (kvs.map some).Perm (canonKvs.map some) := by
        rw [← hmap, ← hcanonMap]
        exact hperm'.map splitKeyValue
      have hpermKvs : kvs.Perm canonKvs := by
        have hfm := hpermOpt.map (fun o => o.getD ("", ""))
        have hl : (kvs.map some).map (fun o => o.getD ("", "")) = kvs := by
          induction kvs with
          | nil => rfl
          | cons _ _ ih => simp [ih]
        have hr : (canonKvs.map some).map (fun o => o.getD ("", "")) = canonKvs := by
          simp [canonKvs]
        rw [hl, hr] at hfm
        exact hfm
      have hkeys : ∀ kv ∈ kvs, kv.1 ∈ allowedHeaderKeys := by
        intro kv hkv
        have hm := hpermKvs.mem_iff.mp hkv
        simp only [canonKvs, List.mem_cons, List.not_mem_nil, or_false] at hm
        rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
          simp [allowedHeaderKeys, requiredHeaderKeys]
      have hnd : (kvs.map Prod.fst).Nodup := by
        apply (hpermKvs.map Prod.fst).nodup_iff.mpr
        change ["STATUS", "MODE", "EXECUTED", "TOOLING", "OBLIGATIONS_DISCHARGED",
          "REPAIR_ROUNDS_USED", "EARLY_STOP"].Nodup
        decide
      have hall : ∀ k ∈ requiredHeaderKeys, k ∈ kvs.map Prod.fst := by
        intro k hk
        exact (hpermKvs.map Prod.fst).mem_iff.mpr (by
          simp only [requiredHeaderKeys, List.mem_cons, List.not_mem_nil, or_false] at hk
          rcases hk with rfl | rfl | rfl | rfl | rfl | rfl <;> simp [canonKvs])
      let hdr : Header :=
        { status := st
          mode := md
          executed := ex
          tooling := tStr
          obligationsDischarged := ob
          repairRoundsUsed := rep
          earlyStop := some .externalBlocker }
      exact ⟨hdr, body, tail, kvs, sStr, mStr, eStr, oStr, rStr,
        by simpa [healthy_docLines_eq] using hlines, hnf, hmap, hkeys, hnd, hall,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hps,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hpm,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hpe,
        hpermKvs.mem_iff.mpr (by simp [canonKvs, hdr]),
        (healthy_isSingleLineTooling_iff _).mp htv, hunex,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hpo,
        hpermKvs.mem_iff.mpr (by simp [canonKvs]), hpr,
        Or.inr ⟨"EXTERNAL_BLOCKER", .externalBlocker,
          hpermKvs.mem_iff.mpr (by simp [canonKvs]), rfl, rfl⟩⟩

theorem headerRefusal_classified (input : String) (err : HeaderError)
    (href : HeaderRefusal input err) : ¬ Healthy.HealthyHeaderInput input := by
  intro hh
  obtain ⟨hdr, hv⟩ := validHeader_iff_healthy.mpr hh
  cases href with
  | missingOpeningFence h => exact validHeader_and_refusal_disjoint hv (.missingOpeningFence h)
  | missingClosingFence h1 h2 => exact validHeader_and_refusal_disjoint hv (.missingClosingFence h1 h2)
  | malformedLine h1 h2 h3 h4 => exact validHeader_and_refusal_disjoint hv (.malformedLine h1 h2 h3 h4)
  | unknownKey h1 h2 h3 h4 h5 => exact validHeader_and_refusal_disjoint hv (.unknownKey h1 h2 h3 h4 h5)
  | duplicateKey h1 h2 h3 => exact validHeader_and_refusal_disjoint hv (.duplicateKey h1 h2 h3)
  | missingKey h1 h2 h3 h4 => exact validHeader_and_refusal_disjoint hv (.missingKey h1 h2 h3 h4)
  | invalidStatus h1 h2 h3 h4 => exact validHeader_and_refusal_disjoint hv (.invalidStatus h1 h2 h3 h4)
  | invalidMode h1 h2 h3 h4 => exact validHeader_and_refusal_disjoint hv (.invalidMode h1 h2 h3 h4)
  | invalidExecuted h1 h2 h3 h4 => exact validHeader_and_refusal_disjoint hv (.invalidExecuted h1 h2 h3 h4)
  | invalidTooling h1 h2 h3 h4 => exact validHeader_and_refusal_disjoint hv (.invalidTooling h1 h2 h3 h4)
  | unexecutedNonNoneTooling h1 h2 h3 h4 h5 =>
      exact validHeader_and_refusal_disjoint hv (.unexecutedNonNoneTooling h1 h2 h3 h4 h5)
  | invalidObligationsDischarged h1 h2 h3 h4 =>
      exact validHeader_and_refusal_disjoint hv (.invalidObligationsDischarged h1 h2 h3 h4)
  | invalidRepairRoundsUsed h1 h2 h3 h4 =>
      exact validHeader_and_refusal_disjoint hv (.invalidRepairRoundsUsed h1 h2 h3 h4)
  | invalidEarlyStop h1 h2 h3 h4 =>
      exact validHeader_and_refusal_disjoint hv (.invalidEarlyStop h1 h2 h3 h4)

def sampleHeaderInput : String :=
  "```yaml" ++ "\n" ++
  ("STATUS: VERIFIED" ++ "\n" ++
  ("MODE: FORMAL_PROOF" ++ "\n" ++
  ("EXECUTED: true" ++ "\n" ++
  ("TOOLING: Lean 4.36.0" ++ "\n" ++
  ("OBLIGATIONS_DISCHARGED: 5/5" ++ "\n" ++
  ("REPAIR_ROUNDS_USED: 0/3" ++ "\n" ++
  "```"))))))

def sampleHeader : Header where
  status := .verified
  mode := .formalProof
  executed := true
  tooling := "Lean 4.36.0"
  obligationsDischarged := 5
  repairRoundsUsed := 0

def emptyHeaderFenceInput : String := "```yaml" ++ "\n" ++ "```"

theorem sampleHeaderInput_lines :
    splitLines sampleHeaderInput =
      [ "```yaml"
      , "STATUS: VERIFIED"
      , "MODE: FORMAL_PROOF"
      , "EXECUTED: true"
      , "TOOLING: Lean 4.36.0"
      , "OBLIGATIONS_DISCHARGED: 5/5"
      , "REPAIR_ROUNDS_USED: 0/3"
      , "```" ] := by
  unfold sampleHeaderInput
  rw [splitLines_cons_nl "```yaml" _ (by decide)]
  rw [splitLines_cons_nl "STATUS: VERIFIED" _ (by decide)]
  rw [splitLines_cons_nl "MODE: FORMAL_PROOF" _ (by decide)]
  rw [splitLines_cons_nl "EXECUTED: true" _ (by decide)]
  rw [splitLines_cons_nl "TOOLING: Lean 4.36.0" _ (by decide)]
  rw [splitLines_cons_nl "OBLIGATIONS_DISCHARGED: 5/5" _ (by decide)]
  rw [splitLines_cons_nl "REPAIR_ROUNDS_USED: 0/3" _ (by decide)]
  decide

theorem sampleHeaderInput_healthy : Healthy.HealthyHeaderInput sampleHeaderInput := by
  refine ⟨"VERIFIED", "FORMAL_PROOF", "true", "Lean 4.36.0", "5/5", "0/3", [],
    [ "STATUS: VERIFIED"
    , "MODE: FORMAL_PROOF"
    , "EXECUTED: true"
    , "TOOLING: Lean 4.36.0"
    , "OBLIGATIONS_DISCHARGED: 5/5"
    , "REPAIR_ROUNDS_USED: 0/3" ], [],
    by decide, by decide, by decide, ?_, by decide, by decide, by decide, Or.inl rfl,
    ?_, by simp [List.Perm.refl]⟩
  · refine ⟨by decide, fun c hc => ?_, by decide, by decide⟩
    simp only [String.reduceToList, List.mem_cons, List.not_mem_nil, or_false] at hc
    rcases hc with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
  · simpa [healthy_docLines_eq] using sampleHeaderInput_lines

theorem sampleHeaderInput_valid : ValidHeader sampleHeaderInput sampleHeader := by
  let body : List String :=
    [ "STATUS: VERIFIED"
    , "MODE: FORMAL_PROOF"
    , "EXECUTED: true"
    , "TOOLING: Lean 4.36.0"
    , "OBLIGATIONS_DISCHARGED: 5/5"
    , "REPAIR_ROUNDS_USED: 0/3" ]
  let kvs : List (String × String) :=
    [ ("STATUS", "VERIFIED")
    , ("MODE", "FORMAL_PROOF")
    , ("EXECUTED", "true")
    , ("TOOLING", "Lean 4.36.0")
    , ("OBLIGATIONS_DISCHARGED", "5/5")
    , ("REPAIR_ROUNDS_USED", "0/3") ]
  refine ⟨body, [], kvs, "VERIFIED", "FORMAL_PROOF", "true", "5/5", "0/3",
    sampleHeaderInput_lines, by decide, ?_, by decide, by decide, by decide,
    by decide, rfl, by decide, rfl, by decide, rfl, by decide, ?_, by decide,
    by decide, rfl, by decide, rfl, Or.inl ⟨by decide, rfl⟩⟩
  · have h1 : splitKeyValue ("STATUS" ++ ": " ++ "VERIFIED") = some ("STATUS", "VERIFIED") :=
      splitKeyValue_of_colon_space (by decide) (by decide)
    have h2 : splitKeyValue ("MODE" ++ ": " ++ "FORMAL_PROOF") = some ("MODE", "FORMAL_PROOF") :=
      splitKeyValue_of_colon_space (by decide) (by decide)
    have h3 : splitKeyValue ("EXECUTED" ++ ": " ++ "true") = some ("EXECUTED", "true") :=
      splitKeyValue_of_colon_space (by decide) (by decide)
    have h4 : splitKeyValue ("TOOLING" ++ ": " ++ "Lean 4.36.0") = some ("TOOLING", "Lean 4.36.0") :=
      splitKeyValue_of_colon_space (by decide) (by decide)
    have h5 : splitKeyValue ("OBLIGATIONS_DISCHARGED" ++ ": " ++ "5/5") =
        some ("OBLIGATIONS_DISCHARGED", "5/5") :=
      splitKeyValue_of_colon_space (by decide) (by decide)
    have h6 : splitKeyValue ("REPAIR_ROUNDS_USED" ++ ": " ++ "0/3") =
        some ("REPAIR_ROUNDS_USED", "0/3") :=
      splitKeyValue_of_colon_space (by decide) (by decide)
    simp only [body, kvs, List.map_cons, List.map_nil, List.cons.injEq, and_true]
    exact ⟨h1, h2, h3, h4, h5, h6⟩
  · refine ⟨by decide, fun c hc => ?_, by decide, by decide⟩
    simp only [sampleHeader, String.reduceToList, List.mem_cons, List.not_mem_nil, or_false] at hc
    rcases hc with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide

theorem emptyHeaderFence_lines :
    splitLines emptyHeaderFenceInput = ["```yaml", "```"] := by
  unfold emptyHeaderFenceInput
  rw [splitLines_cons_nl "```yaml" "```" (by decide)]
  decide

theorem emptyHeaderFence_missingStatus :
    HeaderRefusal emptyHeaderFenceInput (.missingKey "STATUS") :=
  .missingKey (body := []) (tail := []) emptyHeaderFence_lines List.not_mem_nil (by decide) (by decide)

theorem emptyHeaderFence_missingMode :
    HeaderRefusal emptyHeaderFenceInput (.missingKey "MODE") :=
  .missingKey (body := []) (tail := []) emptyHeaderFence_lines List.not_mem_nil (by decide) (by decide)

theorem emptyHeaderFence_not_healthy : ¬ Healthy.HealthyHeaderInput emptyHeaderFenceInput :=
  headerRefusal_classified _ _ emptyHeaderFence_missingStatus

theorem exists_headerRefusal_of_not_valid (input : String) (h : ¬ ∃ hdr, ValidHeader input hdr) :
    ∃ err, HeaderRefusal input err := by
  rcases validHeader_total input with hv | href
  · exact absurd hv h
  · exact href

noncomputable def parseHeaderModelWith (errOnEmpty : HeaderError)
    (_herr : HeaderRefusal emptyHeaderFenceInput errOnEmpty) : ParseHeaderFn :=
  open Classical in
  fun input =>
    if input = emptyHeaderFenceInput then
      .error errOnEmpty
    else if h : ∃ hdr, ValidHeader input hdr then
      .ok (Classical.choose h)
    else
      .error (Classical.choose (exists_headerRefusal_of_not_valid input h))

noncomputable def parseHeaderModel : ParseHeaderFn :=
  parseHeaderModelWith (.missingKey "STATUS") emptyHeaderFence_missingStatus

theorem parseHeaderModelWith_meets (errOnEmpty : HeaderError)
    (herr : HeaderRefusal emptyHeaderFenceInput errOnEmpty) :
    parseHeaderRecord.Meets (parseHeaderModelWith errOnEmpty herr) := by
  refine ⟨(fun _ h => nomatch h), fun p hp => ?_⟩
  rcases List.mem_cons.mp hp with rfl | hp
  · intro input hdr hok
    dsimp [parseHeaderModelWith] at hok
    split at hok
    · contradiction
    · split at hok
      · rename_i h
        cases hok
        exact Classical.choose_spec h
      · contradiction
  rcases List.mem_cons.mp hp with rfl | hp
  · intro input err hres
    dsimp [parseHeaderModelWith] at hres
    split at hres
    · rename_i heq
      cases hres
      simpa [heq] using herr
    · split at hres
      · contradiction
      · rename_i hno
        cases hres
        exact Classical.choose_spec (exists_headerRefusal_of_not_valid input hno)
  exact nomatch hp

theorem parseHeaderModel_meets : parseHeaderRecord.Meets parseHeaderModel :=
  parseHeaderModelWith_meets (.missingKey "STATUS") emptyHeaderFence_missingStatus

theorem parseHeader_o2 : O2 parseHeaderRecord := by
  refine (o2_correct _).mpr ⟨⟨parseHeaderModel, (fun _ h => nomatch h)⟩, fun p hp => ?_⟩
  rcases List.mem_cons.mp hp with rfl | hp
  · exact ⟨(sampleHeaderInput, sampleHeader), sampleHeaderInput_valid⟩
  rcases List.mem_cons.mp hp with rfl | hp
  · exact ⟨(emptyHeaderFenceInput, .missingKey "STATUS"), emptyHeaderFence_missingStatus⟩
  exact nomatch hp

theorem parseHeader_o2Run : O2Run parseHeaderRecord :=
  o2Run_of_meets parseHeaderModel_meets

theorem parseHeader_o3 : O3 parseHeaderRecord := by
  refine (o3_correct _).mpr fun c hc => ?_
  rcases List.mem_cons.mp hc with rfl | hc
  · refine ⟨fun _ => .ok sampleHeader, fun h => ?_⟩
    exact validHeader_and_refusal_disjoint (h emptyHeaderFenceInput sampleHeader rfl)
      emptyHeaderFence_missingStatus
  rcases List.mem_cons.mp hc with rfl | hc
  · refine ⟨fun _ => .error .missingOpeningFence, fun h => ?_⟩
    exact validHeader_and_refusal_disjoint sampleHeaderInput_valid
      (h sampleHeaderInput .missingOpeningFence rfl)
  exact nomatch hc

theorem parseHeader_o4 : O4 parseHeaderRecord := o4_function _ rfl

def ParseHeaderFreedom : Freedom ParseHeaderFn :=
  .rel fun f g => ∀ input, (f input).toOption = (g input).toOption

theorem parseHeader_o5 : O5 parseHeaderRecord ParseHeaderFreedom := by
  refine ⟨fun f g hf hg input => ?_, trivial⟩
  have hfok := hf.2 _ List.mem_cons_self input
  have hferr := hf.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) input
  have hgok := hg.2 _ List.mem_cons_self input
  have hgerr := hg.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) input
  cases h1 : f input with
  | ok hdr1 =>
    cases h2 : g input with
    | ok hdr2 =>
      exact congrArg some (validHeader_unique (hfok hdr1 h1) (hgok hdr2 h2))
    | error err2 =>
      exfalso
      exact validHeader_and_refusal_disjoint (hfok hdr1 h1) (hgerr err2 h2)
  | error err1 =>
    cases h2 : g input with
    | error _ => rfl
    | ok hdr2 =>
      exfalso
      exact validHeader_and_refusal_disjoint (hgok hdr2 h2) (hferr err1 h1)

theorem parseHeader_not_o5_eq : ¬ O5 parseHeaderRecord .eq := by
  refine not_o5_eq parseHeaderModel_meets
    (parseHeaderModelWith_meets (.missingKey "MODE") emptyHeaderFence_missingMode) fun heq => ?_
  have hdiff := congrFun heq emptyHeaderFenceInput
  simp [parseHeaderModel, parseHeaderModelWith] at hdiff

theorem parseHeader_oPair_whole :
    ∀ c ∈ parseHeaderRecord.props, OPair (Pair.whole parseHeaderRecord c) parseHeaderRecord.Meets :=
  fun c hc => (oPair_whole_iff _ _ _).mpr
    ⟨parseHeaderModel, parseHeaderModel_meets, fun _ => parseHeaderModel_meets.2 c hc⟩

def parseHeaderOkPerInputPair : Pair ParseHeaderFn where
  Input := String
  pre := fun _ => True
  post := fun i f => ∀ hdr, f i = .ok hdr → ValidHeader i hdr

theorem parseHeader_perInput_ok_pairOf :
    ∀ c ∈ parseHeaderRecord.props, c.name = "ok_valid_header" →
      parseHeaderRecord.PairOf c parseHeaderOkPerInputPair := by
  intro c hc hnm
  rcases List.mem_cons.mp hc with rfl | hc
  · refine ⟨List.mem_cons_self, fun f => ?_⟩
    simp [IntentRecord.Dom, parseHeaderRecord, Pair.Met, parseHeaderOkPerInputPair]
  rcases List.mem_cons.mp hc with rfl | hc
  · simp at hnm
  exact nomatch hc

theorem parseHeader_perInput_ok_oPair :
    OPair parseHeaderOkPerInputPair parseHeaderRecord.Meets := by
  refine (oPair_correct _ _).mpr ⟨⟨sampleHeaderInput, trivial⟩, fun i _ =>
    ⟨parseHeaderModel, parseHeaderModel_meets, parseHeaderModel_meets.2 _ List.mem_cons_self i⟩⟩

theorem parseHeader_perInput_ok_table_attack :
    ∀ i : parseHeaderOkPerInputPair.Input, parseHeaderOkPerInputPair.pre i →
      ∃ f : ParseHeaderFn, (∀ s, f s = f "") ∧ parseHeaderOkPerInputPair.post i f :=
  fun _ _ => ⟨fun _ => .error .missingOpeningFence, (fun _ => rfl), (fun _ h => nomatch h)⟩

def parseHeaderRefusalPerInputPair : Pair ParseHeaderFn where
  Input := String
  pre := fun _ => True
  post := fun i f => ∀ err, f i = .error err → HeaderRefusal i err

theorem parseHeader_perInput_refusal_pairOf :
    ∀ c ∈ parseHeaderRecord.props, c.name = "refusal_sound" →
      parseHeaderRecord.PairOf c parseHeaderRefusalPerInputPair := by
  intro c hc hnm
  rcases List.mem_cons.mp hc with rfl | hc
  · simp at hnm
  rcases List.mem_cons.mp hc with rfl | hc
  · refine ⟨List.mem_cons_of_mem _ List.mem_cons_self, fun f => ?_⟩
    simp [IntentRecord.Dom, parseHeaderRecord, Pair.Met, parseHeaderRefusalPerInputPair]
  exact nomatch hc

theorem parseHeader_perInput_refusal_oPair :
    OPair parseHeaderRefusalPerInputPair parseHeaderRecord.Meets := by
  refine (oPair_correct _ _).mpr ⟨⟨emptyHeaderFenceInput, trivial⟩, fun i _ =>
    ⟨parseHeaderModel, parseHeaderModel_meets,
      parseHeaderModel_meets.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) i⟩⟩

theorem parseHeader_perInput_refusal_table_attack :
    ∀ i : parseHeaderRefusalPerInputPair.Input, parseHeaderRefusalPerInputPair.pre i →
      ∃ f : ParseHeaderFn, (∀ s, f s = f "") ∧ parseHeaderRefusalPerInputPair.post i f :=
  fun _ _ => ⟨fun _ => .ok sampleHeader, (fun _ => rfl), (fun _ h => nomatch h)⟩

theorem parseHeader_interim_const_fails :
    ∀ c, ¬ parseHeaderRecord.Meets (fun _ => c) := by
  intro c hm
  cases c with
  | ok hdr =>
    exact validHeader_and_refusal_disjoint
      (hm.2 _ List.mem_cons_self emptyHeaderFenceInput hdr rfl)
      emptyHeaderFence_missingStatus
  | error err =>
    exact validHeader_and_refusal_disjoint
      sampleHeaderInput_valid
      (hm.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) sampleHeaderInput err rfl)

noncomputable def parseHeaderExtraTestAttack : ParseHeaderFn :=
  fun input =>
    if input == sampleHeaderInput then .error (.invalidTooling "extra test")
    else parseHeaderModel input

theorem parseHeader_extraTest_attack_fails :
    ¬ parseHeaderRecord.Meets parseHeaderExtraTestAttack := by
  intro hm
  have href := hm.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) sampleHeaderInput
    (.invalidTooling "extra test") (by simp [parseHeaderExtraTestAttack])
  exact validHeader_and_refusal_disjoint sampleHeaderInput_valid href

noncomputable def parseHeaderRefuseGoodAttack : ParseHeaderFn :=
  fun input =>
    match parseHeaderModel input with
    | .ok _ => .error .missingOpeningFence
    | .error e => .error e

theorem parseHeader_refuseGood_attack_fails :
    ¬ parseHeaderRecord.Meets parseHeaderRefuseGoodAttack := by
  intro hm
  have hok : ∃ hdr, parseHeaderModel sampleHeaderInput = .ok hdr := by
    cases h : parseHeaderModel sampleHeaderInput with
    | ok hdr => exact ⟨hdr, rfl⟩
    | error err =>
      exfalso
      exact validHeader_and_refusal_disjoint sampleHeaderInput_valid
        (parseHeaderModel_meets.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) _ _ h)
  obtain ⟨hdr, hgood⟩ := hok
  have herr : parseHeaderRefuseGoodAttack sampleHeaderInput = .error .missingOpeningFence := by
    simp [parseHeaderRefuseGoodAttack, hgood]
  exact validHeader_and_refusal_disjoint sampleHeaderInput_valid
    (hm.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) _ _ herr)

theorem parseHeader_healthy_owed :
    ∀ f input, parseHeaderRecord.Meets f →
      Healthy.HealthyHeaderInput input → ∃ hdr, f input = .ok hdr := by
  intro f input hf hh
  cases hfv : f input with
  | ok hdr => exact ⟨hdr, rfl⟩
  | error err =>
    exfalso
    have href := hf.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) input err hfv
    exact headerRefusal_classified input err href hh

theorem parseHeader_positive_model :
    ∃ f input, parseHeaderRecord.Meets f ∧ Healthy.HealthyHeaderInput input ∧
      ∃ hdr, f input = .ok hdr :=
  ⟨parseHeaderModel, sampleHeaderInput, parseHeaderModel_meets, sampleHeaderInput_healthy,
    parseHeader_healthy_owed parseHeaderModel sampleHeaderInput parseHeaderModel_meets
      sampleHeaderInput_healthy⟩

theorem parseHeader_negative_model :
    ∃ (f : ParseHeaderFn) (input : String),
      (∀ s hdr, f s = .ok hdr → ValidHeader s hdr) ∧
      Healthy.HealthyHeaderInput input ∧
      ¬ ∃ hdr, f input = .ok hdr :=
  ⟨fun _ => .error .missingOpeningFence, sampleHeaderInput, (fun _ _ h => nomatch h),
    sampleHeaderInput_healthy, (fun ⟨_, h⟩ => nomatch h)⟩

theorem parseHeader_outside_healthy : ∃ input, ¬ Healthy.HealthyHeaderInput input :=
  ⟨emptyHeaderFenceInput, emptyHeaderFence_not_healthy⟩

theorem parseHeader_reason_classified :
    ∀ f input err, parseHeaderRecord.Meets f → f input = .error err →
      HeaderRefusal input err ∧ ¬ Healthy.HealthyHeaderInput input := by
  intro f input err hf herr
  have href := hf.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) input err herr
  exact ⟨href, headerRefusal_classified input err href⟩

theorem annotateFences_append (st : FenceState) (xs ys : List String) :
    annotateFences st (xs ++ ys) =
      ((annotateFences st xs).1 ++ (annotateFences (annotateFences st xs).2 ys).1,
        (annotateFences (annotateFences st xs).2 ys).2) := by
  induction xs generalizing st with
  | nil =>
    cases annotateFences st ys
    rfl
  | cons l ls ih =>
    simp only [List.cons_append, annotateFences]
    rw [ih (stepFence st l)]

theorem annotateFences_invalid (xs : List String) :
    (annotateFences .invalid xs).2 = .invalid := by
  induction xs with
  | nil => rfl
  | cons l ls ih =>
    simpa [annotateFences, stepFence] using ih

theorem annotateFences_inside (k : Nat) (inner : List String)
    (h : ∀ l ∈ inner, isFenceClose k l = false ∧ isInvalidFenceClose k l = false) :
    (annotateFences (.inside k) inner).1 = inner.map (fun l => (.inside k, l)) ∧
    (annotateFences (.inside k) inner).2 = .inside k := by
  induction inner with
  | nil => simp [annotateFences]
  | cons l ls ih =>
    have ⟨hl1, hl2⟩ := h l List.mem_cons_self
    have hls : ∀ l' ∈ ls, isFenceClose k l' = false ∧ isInvalidFenceClose k l' = false :=
      fun l' hm => h l' (List.mem_cons_of_mem _ hm)
    obtain ⟨h1, h2⟩ := ih hls
    simp [annotateFences, stepFence, hl1, hl2, h1, h2]

theorem exists_fence_close_of_final_outside (k : Nat) (xs : List String)
    (hfin : (annotateFences (.inside k) xs).2 = .outside) :
    ∃ inner closeLine tail,
      xs = inner ++ closeLine :: tail ∧
      (∀ l ∈ inner, isFenceClose k l = false ∧ isInvalidFenceClose k l = false) ∧
      isFenceClose k closeLine = true := by
  induction xs with
  | nil =>
    simp [annotateFences] at hfin
  | cons l ls ih =>
    by_cases hcl : isFenceClose k l = true
    · exact ⟨[], l, ls, rfl, (fun _ hm => nomatch hm), hcl⟩
    · have hclF : isFenceClose k l = false := Bool.eq_false_iff.mpr hcl
      by_cases hinv : isInvalidFenceClose k l = true
      · exfalso
        have hstep : (annotateFences (.inside k) (l :: ls)).2 = (annotateFences .invalid ls).2 := by
          simp [annotateFences, stepFence, hclF, hinv]
        rw [hstep, annotateFences_invalid] at hfin
        cases hfin
      · have hinvF : isInvalidFenceClose k l = false := Bool.eq_false_iff.mpr hinv
        have hfin' : (annotateFences (.inside k) ls).2 = .outside := by
          simpa [annotateFences, stepFence, hclF, hinvF] using hfin
        obtain ⟨inner, closeLine, tail, rfl, hno, hclose⟩ := ih hfin'
        refine ⟨l :: inner, closeLine, tail, rfl, fun l' hm => ?_, hclose⟩
        rcases List.mem_cons.mp hm with rfl | hm'
        · exact ⟨hclF, hinvF⟩
        · exact hno l' hm'

theorem heading_drop_starts_hash {line title : String} (h : headingTitle? line = some title) :
    ∃ rest, line.toList.drop (leadingSpaces line.toList) = '#' :: rest := by
  have hh : Healthy.isHeadingLine line := (healthy_isHeadingLine_iff line).mpr (by simp [h])
  unfold Healthy.isHeadingLine at hh
  simp only [healthy_leadingSpaces_eq] at hh
  rcases hh.2 with ⟨r, hr⟩ | ⟨r, hr⟩ | hr
  · exact ⟨'#' :: ' ' :: r, hr⟩
  · exact ⟨'#' :: '\t' :: r, hr⟩
  · exact ⟨['#'], hr⟩

theorem fenceOpen_none_of_heading {line title : String} (h : headingTitle? line = some title) :
    fenceOpen? line = none := by
  obtain ⟨rest, hdrop⟩ := heading_drop_starts_hash h
  unfold fenceOpen?
  cases hsz : leadingSpaces line.toList with
  | zero =>
    rw [hsz, List.drop_zero] at hdrop
    simp [hdrop, leadingBackticks]
  | succ m =>
    obtain ⟨r, hcs⟩ := leadingSpaces_pos_head (cs := line.toList) (by omega)
    simp [hcs, leadingBackticks]

theorem disallowedOutsideFence_false_of_heading {line title : String}
    (h : headingTitle? line = some title) :
    isDisallowedOutsideFence line = false := by
  obtain ⟨rest, hdrop⟩ := heading_drop_starts_hash h
  unfold isDisallowedOutsideFence
  by_cases hs : leadingSpaces line.toList ≤ 3
  · simp [hs, hdrop, leadingTildes, leadingBackticks]
  · simp [hs]

theorem disallowedOutsideFence_false_of_fenceOpen {line : String} {k : Nat}
    (h : fenceOpen? line = some k) :
    isDisallowedOutsideFence line = false := by
  unfold fenceOpen? at h
  by_cases hc : leadingBackticks line.toList ≥ 3 ∧ '`' ∉ line.toList.drop (leadingBackticks line.toList)
  · obtain ⟨rest, hcs⟩ := leadingBackticks_pos_head (cs := line.toList) (by omega)
    unfold isDisallowedOutsideFence
    simp [hcs, leadingSpaces, leadingTildes]
  · simp [hc] at h

theorem balancedBody_to_annotate {xs : List String} (hb : Healthy.BalancedBody xs) :
    (annotateFences .outside xs).2 = .outside ∧
    ∀ p ∈ (annotateFences .outside xs).1, p.1 = .outside → headingTitle? p.2 = none := by
  induction hb with
  | nil =>
    simp [annotateFences]
  | @plain line rest hopen hnotDis hnohead _ ih =>
    have hopen' : fenceOpen? line = none := by simpa [healthy_fenceOpen_eq] using hopen
    have hdis' : isDisallowedOutsideFence line = false :=
      Bool.eq_false_iff.mpr fun ht => hnotDis ((healthy_isDisallowedOutsideFence_iff line).mpr ht)
    have hnohead' : headingTitle? line = none := by
      cases hh : headingTitle? line with
      | none => rfl
      | some t =>
        exfalso
        exact hnohead ((healthy_isHeadingLine_iff line).mpr (by simp [hh]))
    refine ⟨?_, ?_⟩
    · simpa [annotateFences, stepFence, hdis', hopen'] using ih.1
    · intro p hp hp0
      simp only [annotateFences, stepFence, hdis', hopen', Bool.false_eq_true, ↓reduceIte,
        List.mem_cons] at hp
      rcases hp with rfl | hp'
      · exact hnohead'
      · exact ih.2 p hp' hp0
  | @fenced openLine inner closeLine rest k hopen hinner hclose _ ih =>
    have hopen' : fenceOpen? openLine = some k := by simpa [healthy_fenceOpen_eq] using hopen
    have hdis' : isDisallowedOutsideFence openLine = false :=
      disallowedOutsideFence_false_of_fenceOpen hopen'
    have hinner' : ∀ l ∈ inner, isFenceClose k l = false ∧ isInvalidFenceClose k l = false := fun l hm =>
      ⟨Bool.eq_false_iff.mpr fun ht => (hinner l hm).1 ((healthy_isFenceClose_iff k l).mpr ht),
       Bool.eq_false_iff.mpr fun ht => (hinner l hm).2 ((healthy_isInvalidFenceClose_iff k l).mpr ht)⟩
    have hclose' : isFenceClose k closeLine = true := (healthy_isFenceClose_iff k closeLine).mp hclose
    have hi := annotateFences_inside k inner hinner'
    have happ := annotateFences_append (.inside k) inner (closeLine :: rest)
    rw [hi.1, hi.2] at happ
    have hstep : annotateFences .outside (openLine :: inner ++ closeLine :: rest) =
        ((.outside, openLine) :: inner.map (fun l => (.inside k, l)) ++
          (.inside k, closeLine) :: (annotateFences .outside rest).1,
          (annotateFences .outside rest).2) := by
      simp [annotateFences, stepFence, hdis', hopen', happ, hclose']
    rw [hstep]
    refine ⟨ih.1, fun p hp hp0 => ?_⟩
    simp only [List.cons_append, List.mem_cons, List.mem_append, List.mem_map] at hp
    rcases hp with rfl | ⟨l, _, rfl⟩ | rfl | hp'
    · cases hh : headingTitle? openLine with
      | none => rfl
      | some t =>
        have hno := fenceOpen_none_of_heading hh
        rw [hopen'] at hno
        cases hno
    · cases hp0
    · cases hp0
    · exact ih.2 p hp' hp0

theorem split_first_top_heading_aux :
    ∀ (n : Nat) (xs : List String), xs.length ≤ n → (annotateFences .outside xs).2 = .outside →
      Healthy.BalancedBody xs ∨
        ∃ preamble line title rest,
          xs = preamble ++ line :: rest ∧
          headingTitle? line = some title ∧
          Healthy.BalancedBody preamble ∧
          (annotateFences .outside rest).2 = .outside := by
  intro n
  induction n with
  | zero =>
    intro xs hlen _
    cases xs with
    | nil => exact .inl .nil
    | cons _ _ => simp at hlen
  | succ m ih =>
    intro xs hlen hfin
    cases xs with
    | nil => exact .inl .nil
    | cons line rest =>
      by_cases hdis : isDisallowedOutsideFence line = true
      · exfalso
        have hstep : (annotateFences .outside (line :: rest)).2 = (annotateFences .invalid rest).2 := by
          simp [annotateFences, stepFence, hdis]
        rw [hstep, annotateFences_invalid] at hfin
        cases hfin
      · have hdisF : isDisallowedOutsideFence line = false := Bool.eq_false_iff.mpr hdis
        have hnotDisH : ¬ Healthy.isDisallowedOutsideFenceLine line := fun hd =>
          hdis ((healthy_isDisallowedOutsideFence_iff line).mp hd)
        cases hopen : fenceOpen? line with
        | none =>
          have hfinRest : (annotateFences .outside rest).2 = .outside := by
            simpa [annotateFences, stepFence, hdisF, hopen] using hfin
          cases hh : headingTitle? line with
          | some title =>
            exact .inr ⟨[], line, title, rest, rfl, hh, .nil, hfinRest⟩
          | none =>
            have hrestLen : rest.length ≤ m := by simp at hlen; omega
            have hnohead : ¬ Healthy.isHeadingLine line := by
              rw [healthy_isHeadingLine_iff]
              simp [hh]
            have hopenH : Healthy.fenceOpenCount? line = none := by
              simpa [healthy_fenceOpen_eq] using hopen
            rcases ih rest hrestLen hfinRest with hbal | ⟨pre, hd, title, rem, rfl, hhd, hpreBal, hremFin⟩
            · exact .inl (.plain hopenH hnotDisH hnohead hbal)
            · exact .inr ⟨line :: pre, hd, title, rem, rfl, hhd, .plain hopenH hnotDisH hnohead hpreBal, hremFin⟩
        | some k =>
          have hfinInner : (annotateFences (.inside k) rest).2 = .outside := by
            simpa [annotateFences, stepFence, hdisF, hopen] using hfin
          obtain ⟨inner, closeLine, tail, rfl, hinner, hclose⟩ :=
            exists_fence_close_of_final_outside k rest hfinInner
          have hi := annotateFences_inside k inner hinner
          have happ := annotateFences_append (.inside k) inner (closeLine :: tail)
          rw [hi.1, hi.2] at happ
          have hfinTail : (annotateFences .outside tail).2 = .outside := by
            simpa [happ, annotateFences, stepFence, hclose] using hfinInner
          have htailLen : tail.length ≤ m := by simp at hlen; omega
          have hopenH : Healthy.fenceOpenCount? line = some k := by
            simpa [healthy_fenceOpen_eq] using hopen
          have hinnerH : ∀ l ∈ inner, ¬ Healthy.isFenceCloseLine k l ∧ ¬ Healthy.isInvalidFenceCloseLine k l := by
            intro l hm
            refine ⟨?_, ?_⟩
            · intro hc
              have := (healthy_isFenceClose_iff k l).mp hc
              rw [(hinner l hm).1] at this
              cases this
            · intro hc
              have := (healthy_isInvalidFenceClose_iff k l).mp hc
              rw [(hinner l hm).2] at this
              cases this
          have hcloseH : Healthy.isFenceCloseLine k closeLine :=
            (healthy_isFenceClose_iff k closeLine).mpr hclose
          rcases ih tail htailLen hfinTail with hbal | ⟨pre, hd, title, rem, rfl, hhd, hpreBal, hremFin⟩
          · exact .inl (.fenced hopenH hinnerH hcloseH hbal)
          · exact .inr ⟨line :: inner ++ closeLine :: pre, hd, title, rem,
              by simp [List.append_assoc], hhd, .fenced hopenH hinnerH hcloseH hpreBal, hremFin⟩

theorem balancedBody_iff_annotateFences (xs : List String) :
    Healthy.BalancedBody xs ↔
      (annotateFences .outside xs).2 = .outside ∧
      ∀ p ∈ (annotateFences .outside xs).1, p.1 = .outside → headingTitle? p.2 = none := by
  constructor
  · exact balancedBody_to_annotate
  · rintro ⟨hfin, hnohead⟩
    rcases split_first_top_heading_aux xs.length xs (Nat.le_refl _) hfin with hbal |
      ⟨pre, hd, title, rest, rfl, hhd, hpreBal, _⟩
    · exact hbal
    · exfalso
      have hpre := balancedBody_to_annotate hpreBal
      have happ := annotateFences_append .outside pre (hd :: rest)
      rw [hpre.1] at happ
      have hmem : (.outside, hd) ∈ (annotateFences .outside (pre ++ hd :: rest)).1 := by
        rw [happ]
        simp [annotateFences]
      have hnone := hnohead _ hmem rfl
      rw [hhd] at hnone
      cases hnone

theorem groupRawSectionsAux_no_heading_none (ax ay : List (FenceState × String))
    (hno : ∀ p ∈ ax, p.1 = .outside → headingTitle? p.2 = none) :
    groupRawSectionsAux none (ax ++ ay) = groupRawSectionsAux none ay := by
  induction ax with
  | nil => rfl
  | cons p ps ih =>
    have hps : ∀ q ∈ ps, q.1 = .outside → headingTitle? q.2 = none :=
      fun q hq => hno q (List.mem_cons_of_mem _ hq)
    cases p with
    | mk st line =>
      cases st with
      | outside =>
        have hh := hno (.outside, line) List.mem_cons_self rfl
        simp [List.cons_append, groupRawSectionsAux, hh, ih hps]
      | inside k =>
        simp [List.cons_append, groupRawSectionsAux, ih hps]
      | invalid =>
        simp [List.cons_append, groupRawSectionsAux, ih hps]

theorem groupRawSectionsAux_no_heading_some (title : String) (revBody : List String)
    (ax ay : List (FenceState × String))
    (hno : ∀ p ∈ ax, p.1 = .outside → headingTitle? p.2 = none) :
    groupRawSectionsAux (some (title, revBody)) (ax ++ ay) =
      groupRawSectionsAux (some (title, (ax.map Prod.snd).reverse ++ revBody)) ay := by
  induction ax generalizing revBody with
  | nil => simp
  | cons p ps ih =>
    have hps : ∀ q ∈ ps, q.1 = .outside → headingTitle? q.2 = none :=
      fun q hq => hno q (List.mem_cons_of_mem _ hq)
    cases p with
    | mk st line =>
      cases st with
      | outside =>
        have hh := hno (.outside, line) List.mem_cons_self rfl
        simp only [List.cons_append, groupRawSectionsAux, hh, Option.map_some, List.map_cons,
          List.reverse_cons, List.append_assoc]
        exact ih (line :: revBody) hps
      | inside k =>
        simp only [List.cons_append, groupRawSectionsAux, Option.map_some, List.map_cons,
          List.reverse_cons, List.append_assoc]
        exact ih (line :: revBody) hps
      | invalid =>
        simp only [List.cons_append, groupRawSectionsAux, Option.map_some, List.map_cons,
          List.reverse_cons, List.append_assoc]
        exact ih (line :: revBody) hps

theorem annotateFences_map_snd (st : FenceState) (xs : List String) :
    (annotateFences st xs).1.map Prod.snd = xs := by
  induction xs generalizing st with
  | nil => rfl
  | cons l ls ih =>
    simp [annotateFences, ih (stepFence st l)]

theorem sectionBlocks_to_raw {rest titles : List String} (hsb : Healthy.SectionBlocks rest titles) :
    (annotateFences .outside rest).2 = .outside ∧
    ((groupRawSectionsAux none (annotateFences .outside rest).1).map Prod.fst) = titles ∧
    (∀ p ∈ groupRawSectionsAux none (annotateFences .outside rest).1,
      Healthy.knownSectionTitle p.1 ∧ HasNonWhitespace (Records.joinLines p.2)) ∧
    titles.Nodup := by
  induction hsb with
  | nil =>
    simp [annotateFences, groupRawSectionsAux]
  | @cons title body tail titles' hknown hbal hnonws htail hnin ih =>
    have hbd := balancedBody_to_annotate hbal
    have hheadEq : headingTitle? ("## " ++ title) = some title :=
      headingTitle_of_canonical title
    have hopenH : fenceOpen? ("## " ++ title) = none :=
      fenceOpen_none_of_heading hheadEq
    have hdisH : isDisallowedOutsideFence ("## " ++ title) = false :=
      disallowedOutsideFence_false_of_heading hheadEq
    have happ := annotateFences_append .outside body tail
    rw [hbd.1] at happ
    have hfull : annotateFences .outside (("## " ++ title) :: (body ++ tail)) =
        ((.outside, "## " ++ title) :: ((annotateFences .outside body).1 ++ (annotateFences .outside tail).1),
          (annotateFences .outside tail).2) := by
      simp [annotateFences, stepFence, hdisH, hopenH, happ]
    have hgrp : groupRawSectionsAux none (annotateFences .outside (("## " ++ title) :: (body ++ tail))).1 =
        (title, body) :: groupRawSectionsAux none (annotateFences .outside tail).1 := by
      rw [hfull]
      simp only [groupRawSectionsAux, hheadEq, List.nil_append]
      rw [groupRawSectionsAux_no_heading_some title [] (annotateFences .outside body).1
        (annotateFences .outside tail).1 hbd.2]
      rw [annotateFences_map_snd, List.append_nil]
      cases htail with
      | nil =>
        simp [annotateFences, groupRawSectionsAux]
      | @cons title2 body2 tail2 titles2 _ _ _ _ _ =>
        have hhead2 : headingTitle? ("## " ++ title2) = some title2 :=
          headingTitle_of_canonical title2
        have hopen2 : fenceOpen? ("## " ++ title2) = none :=
          fenceOpen_none_of_heading hhead2
        have hdis2 : isDisallowedOutsideFence ("## " ++ title2) = false :=
          disallowedOutsideFence_false_of_heading hhead2
        simp [annotateFences, stepFence, hdis2, hopen2, groupRawSectionsAux, hhead2]
    refine ⟨?_, ?_, ?_, List.nodup_cons.mpr ⟨hnin, ih.2.2.2⟩⟩
    · rw [hfull]; exact ih.1
    · rw [hgrp]; simp [ih.2.1]
    · rw [hgrp]
      intro p hp
      rcases List.mem_cons.mp hp with rfl | hp'
      · exact ⟨hknown, by simpa [healthy_joinLines_eq] using (healthy_hasNonWhitespace_iff _).mp hnonws⟩
      · exact ih.2.2.1 p hp'

theorem raw_to_sectionBlocks_aux :
    ∀ (n : Nat) (xs : List String),
      xs.length ≤ n →
      (annotateFences .outside xs).2 = .outside →
      (∀ p ∈ groupRawSectionsAux none (annotateFences .outside xs).1,
        Healthy.knownSectionTitle p.1 ∧ HasNonWhitespace (Records.joinLines p.2)) →
      ((groupRawSectionsAux none (annotateFences .outside xs).1).map Prod.fst).Nodup →
      ∃ preamble rest titles,
        xs = preamble ++ rest ∧
        Healthy.BalancedBody preamble ∧
        Healthy.SectionBlocks rest titles := by
  intro n
  induction n with
  | zero =>
    intro xs hlen _ _ _
    cases xs with
    | nil => exact ⟨[], [], [], rfl, .nil, .nil⟩
    | cons _ _ => simp at hlen
  | succ m ih =>
    intro xs hlen hfin hall hnd
    rcases split_first_top_heading_aux xs.length xs (Nat.le_refl _) hfin with hbal |
      ⟨pre, hd, title, rest, rfl, hheadEq, hpreBal, hrestFin⟩
    · exact ⟨xs, [], [], by simp, hbal, .nil⟩
    · have hpre := balancedBody_to_annotate hpreBal
      have hopenH : fenceOpen? hd = none := fenceOpen_none_of_heading hheadEq
      have hdisH : isDisallowedOutsideFence hd = false := disallowedOutsideFence_false_of_heading hheadEq
      have happPre := annotateFences_append .outside pre (hd :: rest)
      rw [hpre.1] at happPre
      have hgrpPre : groupRawSectionsAux none (annotateFences .outside (pre ++ hd :: rest)).1 =
          groupRawSectionsAux (some (title, [])) (annotateFences .outside rest).1 := by
        rw [happPre]
        rw [groupRawSectionsAux_no_heading_none _ _ hpre.2]
        simp [annotateFences, stepFence, hdisH, hopenH, groupRawSectionsAux, hheadEq]
      rcases split_first_top_heading_aux rest.length rest (Nat.le_refl _) hrestFin with hbodyBal |
        ⟨body, hd2, title2, rest2, rfl, hhead2, hbodyBal, hrest2Fin⟩
      · have hbd := balancedBody_to_annotate hbodyBal
        have hgrpAll : groupRawSectionsAux none (annotateFences .outside (pre ++ hd :: rest)).1 =
            [(title, rest)] := by
          rw [hgrpPre]
          have haux := groupRawSectionsAux_no_heading_some title [] (annotateFences .outside rest).1 [] hbd.2
          simp only [List.append_nil] at haux
          rw [haux, annotateFences_map_snd]
          simp [groupRawSectionsAux]
        have hp := hall (title, rest) (by rw [hgrpAll]; exact List.mem_cons_self)
        have hhdEq : hd = "## " ++ title := headingTitle_eq_some_of_known hheadEq hp.1
        subst hhdEq
        have hsbSingle : Healthy.SectionBlocks (("## " ++ title) :: (rest ++ [])) [title] :=
          Healthy.SectionBlocks.cons hp.1 hbodyBal
            (by simpa [healthy_joinLines_eq] using (healthy_hasNonWhitespace_iff _).mpr hp.2)
            .nil List.not_mem_nil
        exact ⟨pre, ("## " ++ title) :: rest, [title], rfl, hpreBal, by simpa using hsbSingle⟩
      · have hbd := balancedBody_to_annotate hbodyBal
        have hopen2 : fenceOpen? hd2 = none := fenceOpen_none_of_heading hhead2
        have hdis2 : isDisallowedOutsideFence hd2 = false := disallowedOutsideFence_false_of_heading hhead2
        have happBody := annotateFences_append .outside body (hd2 :: rest2)
        rw [hbd.1] at happBody
        have hgrpAll :
            groupRawSectionsAux none
              (annotateFences .outside (pre ++ hd :: (body ++ hd2 :: rest2))).1 =
            (title, body) ::
              groupRawSectionsAux none (annotateFences .outside (hd2 :: rest2)).1 := by
          rw [hgrpPre, happBody]
          rw [groupRawSectionsAux_no_heading_some title [] (annotateFences .outside body).1 _ hbd.2]
          rw [annotateFences_map_snd]
          simp [annotateFences, stepFence, hdis2, hopen2, groupRawSectionsAux, hhead2]
        have htailFin : (annotateFences .outside (hd2 :: rest2)).2 = .outside := by
          simpa [annotateFences, stepFence, hdis2, hopen2] using hrest2Fin
        have htailLen : (hd2 :: rest2).length ≤ m := by
          simp only [List.length_append, List.length_cons] at hlen ⊢
          omega
        have htailAll : ∀ p ∈ groupRawSectionsAux none (annotateFences .outside (hd2 :: rest2)).1,
            Healthy.knownSectionTitle p.1 ∧ HasNonWhitespace (Records.joinLines p.2) := by
          intro p hp
          exact hall p (by rw [hgrpAll]; exact List.mem_cons_of_mem _ hp)
        have hndSplit : title ∉ (groupRawSectionsAux none (annotateFences .outside (hd2 :: rest2)).1).map Prod.fst ∧
            ((groupRawSectionsAux none (annotateFences .outside (hd2 :: rest2)).1).map Prod.fst).Nodup := by
          rw [hgrpAll, List.map_cons, List.nodup_cons] at hnd
          exact hnd
        obtain ⟨pre2, restTail, titles2, hsplit2, hpre2Bal, hsb2⟩ :=
          ih (hd2 :: rest2) htailLen htailFin htailAll hndSplit.2
        have hpre2Nil : pre2 = [] := by
          cases pre2 with
          | nil => rfl
          | cons l ls =>
            exfalso
            have hlEq : l = hd2 := (List.cons.inj hsplit2).1.symm
            rw [hlEq] at hpre2Bal
            have hbd2 := balancedBody_to_annotate hpre2Bal
            have hmem : (.outside, hd2) ∈ (annotateFences .outside (hd2 :: ls)).1 := by
              simp [annotateFences]
            have hnone := hbd2.2 _ hmem rfl
            rw [hhead2] at hnone
            cases hnone
        subst hpre2Nil
        simp only [List.nil_append] at hsplit2
        rw [← hsplit2] at hsb2
        have htitlesEq :
            (groupRawSectionsAux none (annotateFences .outside (hd2 :: rest2)).1).map Prod.fst =
              titles2 :=
          (sectionBlocks_to_raw hsb2).2.1
        have hp := hall (title, body) (by rw [hgrpAll]; exact List.mem_cons_self)
        have hhdEq : hd = "## " ++ title := headingTitle_eq_some_of_known hheadEq hp.1
        subst hhdEq
        have hnin : title ∉ titles2 := by
          rw [← htitlesEq]
          exact hndSplit.1
        exact ⟨pre, ("## " ++ title) :: (body ++ (hd2 :: rest2)), title :: titles2,
          rfl, hpreBal,
          .cons hp.1 hbodyBal
            (by simpa [healthy_joinLines_eq] using (healthy_hasNonWhitespace_iff _).mpr hp.2)
            hsb2 hnin⟩

theorem filterMap_parseSectionKind_eq_map_kind (raw : List (String × List String)) :
    (raw.filterMap fun p => parseSectionKind? p.1) =
      (raw.filterMap fun p => (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)).map
        (·.kind) := by
  induction raw with
  | nil => rfl
  | cons p ps ih =>
    cases hk : parseSectionKind? p.1 with
    | none => simp [hk, ih]
    | some k => simp [hk, ih]

theorem validSections_unique {input : String} {s1 s2 : List Section}
    (h1 : ValidSections input s1) (h2 : ValidSections input s2) : s1 = s2 := by
  rcases h1 with ⟨_, hm1, _, _⟩
  rcases h2 with ⟨_, hm2, _, _⟩
  exact (map_eq_map_some_filterMap hm1).symm.trans (map_eq_map_some_filterMap hm2)

theorem validSections_and_refusal_disjoint {input : String} {secs : List Section} {err : SectionsError}
    (hv : ValidSections input secs) (hr : SectionsRefusal input err) : False := by
  unfold ValidSections at hv
  rcases hv with ⟨hfin, hmap, hnd, hnonws⟩
  change (rawSectionsOf input).2 = .outside at hfin
  change (rawSectionsOf input).1.map
      (fun p => (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)) =
    secs.map some at hmap
  cases hr with
  | unclosedCodeFence hne => exact hne hfin
  | unknownHeading hmem hnone =>
    have hopt : (none : Option Section) ∈
        (rawSectionsOf input).1.map
          (fun p => (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)) :=
      List.mem_map.mpr ⟨_, hmem, by simp [hnone]⟩
    rw [hmap] at hopt
    obtain ⟨_, _, hcontra⟩ := List.mem_map.mp hopt
    cases hcontra
  | @duplicateSection kind hcnt =>
    have hkEq : ((rawSectionsOf input).1.filterMap fun p => parseSectionKind? p.1) =
        secs.map (·.kind) := by
      rw [filterMap_parseSectionKind_eq_map_kind, map_eq_map_some_filterMap hmap]
    rw [hkEq] at hcnt
    have hle := (list_nodup_iff_count_le_one (secs.map (·.kind))).mp hnd kind
    omega
  | @emptySectionBody title bodyLines kind hmem hsome hno =>
    have hsecMem : some (Section.mk kind (Records.joinLines bodyLines)) ∈
        (rawSectionsOf input).1.map
          (fun p => (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)) :=
      List.mem_map.mpr ⟨(title, bodyLines), hmem, by simp [hsome]⟩
    rw [hmap] at hsecMem
    obtain ⟨s, hsMem, hsEq⟩ := List.mem_map.mp hsecMem
    cases hsEq
    exact hno (hnonws _ hsMem)

theorem validSections_total (input : String) :
    (∃ secs, ValidSections input secs) ∨ (∃ err, SectionsRefusal input err) := by
  by_cases hfin : (rawSectionsOf input).2 = .outside
  · let raw := (rawSectionsOf input).1
    by_cases hunk : ∃ p ∈ raw, parseSectionKind? p.1 = none
    · obtain ⟨⟨title, bodyLines⟩, hmem, hnone⟩ := hunk
      exact .inr ⟨.unknownHeading title, .unknownHeading hmem hnone⟩
    · have hallSome : ∀ p ∈ raw,
          ((parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)).isSome = true := by
        intro p hp
        cases hk : parseSectionKind? p.1 with
        | none => exact absurd ⟨p, hp, hk⟩ hunk
        | some _ => rfl
      let secs := raw.filterMap fun p =>
        (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)
      have hmap : raw.map (fun p => (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)) =
          secs.map some :=
        map_eq_map_some_of_all_isSome raw hallSome
      have hkEq : (raw.filterMap fun p => parseSectionKind? p.1) = secs.map (·.kind) :=
        filterMap_parseSectionKind_eq_map_kind raw
      by_cases hnd : (secs.map (·.kind)).Nodup
      · by_cases hnonws : ∀ s ∈ secs, HasNonWhitespace s.body
        · exact .inl ⟨secs, hfin, hmap, hnd, hnonws⟩
        · obtain ⟨s, hns⟩ := Classical.not_forall.mp hnonws
          obtain ⟨hsMem, hno⟩ := Classical.not_imp.mp hns
          have hopt : some s ∈ raw.map (fun p =>
              (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)) := by
            rw [hmap]
            exact List.mem_map.mpr ⟨s, hsMem, rfl⟩
          obtain ⟨⟨title, bodyLines⟩, hpMem, hpEq⟩ := List.mem_map.mp hopt
          cases hk : parseSectionKind? title with
          | none => simp [hk] at hpEq
          | some k =>
            simp [hk] at hpEq
            subst hpEq
            exact .inr ⟨.emptySectionBody k, .emptySectionBody hpMem hk hno⟩
      · obtain ⟨k, hcnt⟩ := (list_not_nodup_iff_exists_count_ge_two (secs.map (·.kind))).mp hnd
        rw [← hkEq] at hcnt
        exact .inr ⟨.duplicateSection k, .duplicateSection hcnt⟩
  · exact .inr ⟨.unclosedCodeFence, .unclosedCodeFence hfin⟩

theorem validSections_iff_healthy {input : String} :
    (∃ secs, ValidSections input secs) ↔ Healthy.HealthySectionsInput input := by
  constructor
  · rintro ⟨secs, hfin, hmap, hnd, hnonws⟩
    change (rawSectionsOf input).2 = .outside at hfin
    change (rawSectionsOf input).1.map
        (fun p => (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)) =
      secs.map some at hmap
    have hfin' : (annotateFences .outside (splitLines input)).2 = .outside := hfin
    have hall : ∀ p ∈ groupRawSectionsAux none (annotateFences .outside (splitLines input)).1,
        Healthy.knownSectionTitle p.1 ∧ HasNonWhitespace (Records.joinLines p.2) := by
      intro p hp
      have hopt : ((parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)) ∈
          (rawSectionsOf input).1.map
            (fun q => (parseSectionKind? q.1).map fun k => Section.mk k (Records.joinLines q.2)) :=
        List.mem_map.mpr ⟨p, hp, rfl⟩
      rw [hmap] at hopt
      obtain ⟨s, hsMem, hsEq⟩ := List.mem_map.mp hopt
      cases hk : parseSectionKind? p.1 with
      | none => simp [hk] at hsEq
      | some k =>
        simp [hk] at hsEq
        subst hsEq
        exact ⟨(healthy_knownSectionTitle_iff p.1).mpr (by simp [hk]), hnonws _ hsMem⟩
    have hndTitles : ((groupRawSectionsAux none (annotateFences .outside (splitLines input)).1).map Prod.fst).Nodup := by
      have hfmMap : ((rawSectionsOf input).1.map Prod.fst).map parseSectionKind? =
          (secs.map (·.kind)).map some := by
        have hcomp :
            ((rawSectionsOf input).1.map
              (fun p => (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2))).map
                (Option.map (·.kind)) =
            (secs.map some).map (Option.map (·.kind)) := congrArg (List.map (Option.map (·.kind))) hmap
        have hlhs : ((rawSectionsOf input).1.map Prod.fst).map parseSectionKind? =
            ((rawSectionsOf input).1.map
              (fun p => (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2))).map
                (Option.map (·.kind)) := by
          rw [List.map_map, List.map_map]
          apply List.map_congr_left
          intro p _
          dsimp [Function.comp]
          cases parseSectionKind? p.1 <;> rfl
        have hrhs : (secs.map some).map (Option.map (·.kind)) = (secs.map (·.kind)).map some := by
          rw [List.map_map, List.map_map]
          rfl
        rw [hlhs, hcomp, hrhs]
      have hndOpt : (((rawSectionsOf input).1.map Prod.fst).map parseSectionKind?).Nodup := by
        rw [hfmMap]
        exact nodup_map_of_inj (fun _ _ h => Option.some.inj h) hnd
      exact nodup_of_map parseSectionKind? hndOpt
    obtain ⟨pre, rest, titles, hsplit, hpreBal, hsb⟩ :=
      raw_to_sectionBlocks_aux (splitLines input).length (splitLines input) (Nat.le_refl _)
        hfin' hall hndTitles
    exact ⟨pre, rest, titles, by simpa [healthy_docLines_eq] using hsplit, hpreBal, hsb⟩
  · rintro ⟨pre, rest, titles, hsplit, hpreBal, hsb⟩
    have hlines : splitLines input = pre ++ rest := by simpa [healthy_docLines_eq] using hsplit
    have hpre := balancedBody_to_annotate hpreBal
    have hsbRaw := sectionBlocks_to_raw hsb
    have happ := annotateFences_append .outside pre rest
    rw [hpre.1] at happ
    have hrawEq : rawSectionsOf input =
        (groupRawSectionsAux none (annotateFences .outside rest).1, .outside) := by
      unfold rawSectionsOf
      rw [hlines, happ]
      simp [groupRawSectionsAux_no_heading_none _ _ hpre.2, hsbRaw.1]
    let raw := groupRawSectionsAux none (annotateFences .outside rest).1
    have hallSome : ∀ p ∈ raw,
        ((parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)).isSome = true := by
      intro p hp
      have hk := (healthy_knownSectionTitle_iff p.1).mp (hsbRaw.2.2.1 p hp).1
      cases hpk : parseSectionKind? p.1 with
      | none => simp [hpk] at hk
      | some _ => rfl
    let secs := raw.filterMap fun p =>
      (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)
    have hmap : raw.map (fun p => (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)) =
        secs.map some :=
      map_eq_map_some_of_all_isSome raw hallSome
    have hndSecs : (secs.map (·.kind)).Nodup := by
      have hndTitles : (raw.map Prod.fst).Nodup := hsbRaw.2.1 ▸ hsbRaw.2.2.2
      have hfmKinds : secs.map (·.kind) = raw.filterMap fun p => parseSectionKind? p.1 :=
        (filterMap_parseSectionKind_eq_map_kind raw).symm
      rw [hfmKinds]
      have hmapOpt : (raw.map Prod.fst).map parseSectionKind? =
          (raw.filterMap fun p => parseSectionKind? p.1).map some := by
        rw [List.map_map]
        have hcomp : ∀ p ∈ raw, (parseSectionKind? p.1).isSome = true := fun p hp =>
          (healthy_knownSectionTitle_iff p.1).mp (hsbRaw.2.2.1 p hp).1
        exact map_eq_map_some_of_all_isSome raw hcomp
      have hndOpt : ((raw.map Prod.fst).map parseSectionKind?).Nodup := by
        have hcomp : ∀ t ∈ raw.map Prod.fst, (parseSectionKind? t).isSome = true := by
          intro t ht
          obtain ⟨p, hp, rfl⟩ := List.mem_map.mp ht
          exact (healthy_knownSectionTitle_iff p.1).mp (hsbRaw.2.2.1 p hp).1
        clear hfmKinds hmapOpt hmap hallSome hrawEq happ hpre hlines hsbRaw
        generalize hts : raw.map Prod.fst = ts at hndTitles hcomp
        clear hts
        induction ts with
        | nil => exact List.nodup_nil
        | cons t ts ih =>
          rw [List.nodup_cons] at hndTitles
          simp only [List.map_cons, List.nodup_cons]
          refine ⟨?_, ih hndTitles.2 (fun u hu => hcomp u (List.mem_cons_of_mem _ hu))⟩
          intro hmem
          obtain ⟨u, huMem, huEq⟩ := List.mem_map.mp hmem
          cases hk : parseSectionKind? u with
          | none =>
            have hsome := hcomp u (List.mem_cons_of_mem _ huMem)
            simp [hk] at hsome
          | some k =>
            rw [hk] at huEq
            have heq := parseSectionKind_injective hk huEq.symm
            subst heq
            exact hndTitles.1 huMem
      rw [hmapOpt] at hndOpt
      exact nodup_of_map some hndOpt
    have hnonws : ∀ s ∈ secs, HasNonWhitespace s.body := by
      intro s hs
      have hopt : some s ∈ raw.map (fun p =>
          (parseSectionKind? p.1).map fun k => Section.mk k (Records.joinLines p.2)) := by
        rw [hmap]
        exact List.mem_map.mpr ⟨s, hs, rfl⟩
      obtain ⟨p, hpMem, hpEq⟩ := List.mem_map.mp hopt
      cases hk : parseSectionKind? p.1 with
      | none => simp [hk] at hpEq
      | some k =>
        simp [hk] at hpEq
        subst hpEq
        exact (hsbRaw.2.2.1 p hpMem).2
    refine ⟨secs, ?_⟩
    unfold ValidSections
    rw [hrawEq]
    exact ⟨rfl, hmap, hndSecs, hnonws⟩

theorem sectionsRefusal_classified (input : String) (err : SectionsError)
    (href : SectionsRefusal input err) : ¬ Healthy.HealthySectionsInput input := by
  intro hh
  obtain ⟨secs, hv⟩ := validSections_iff_healthy.mpr hh
  cases href with
  | unclosedCodeFence h => exact validSections_and_refusal_disjoint hv (.unclosedCodeFence h)
  | unknownHeading h1 h2 => exact validSections_and_refusal_disjoint hv (.unknownHeading h1 h2)
  | duplicateSection h => exact validSections_and_refusal_disjoint hv (.duplicateSection h)
  | emptySectionBody h1 h2 h3 =>
      exact validSections_and_refusal_disjoint hv (.emptySectionBody h1 h2 h3)

def sampleSectionsInput : String := "## Framework" ++ "\n" ++ "F"

def sampleSections : List Section := [⟨.framework, "F"⟩]

def multiDefectSectionsInput : String := "## Framework" ++ "\n" ++ "## Framework"

theorem sampleSectionsInput_raw :
    rawSectionsOf sampleSectionsInput = ([("Framework", ["F"])], .outside) := by
  unfold rawSectionsOf sampleSectionsInput
  rw [splitLines_cons_nl "## Framework" "F" (by decide)]
  decide

theorem sampleSectionsInput_valid : ValidSections sampleSectionsInput sampleSections := by
  unfold ValidSections
  rw [sampleSectionsInput_raw]
  refine ⟨rfl, by decide, by decide, ?_⟩
  intro s hs
  simp only [sampleSections, List.mem_singleton] at hs
  subst hs
  exact ⟨'F', by decide, by decide⟩

theorem sampleSectionsInput_healthy : Healthy.HealthySectionsInput sampleSectionsInput :=
  validSections_iff_healthy.mp ⟨sampleSections, sampleSectionsInput_valid⟩

theorem multiDefectSectionsInput_raw :
    rawSectionsOf multiDefectSectionsInput = ([("Framework", []), ("Framework", [])], .outside) := by
  unfold rawSectionsOf multiDefectSectionsInput
  rw [splitLines_cons_nl "## Framework" "## Framework" (by decide)]
  decide

theorem multiDefectSections_emptyBody :
    SectionsRefusal multiDefectSectionsInput (.emptySectionBody .framework) := by
  refine .emptySectionBody (title := "Framework") (bodyLines := []) ?_ rfl ?_
  · rw [multiDefectSectionsInput_raw]; simp
  · rintro ⟨c, hc, _⟩
    simp [Records.joinLines] at hc

theorem multiDefectSections_duplicate :
    SectionsRefusal multiDefectSectionsInput (.duplicateSection .framework) := by
  refine .duplicateSection ?_
  rw [multiDefectSectionsInput_raw]
  decide

theorem multiDefectSections_not_healthy : ¬ Healthy.HealthySectionsInput multiDefectSectionsInput :=
  sectionsRefusal_classified _ _ multiDefectSections_emptyBody

theorem exists_sectionsRefusal_of_not_valid (input : String) (h : ¬ ∃ secs, ValidSections input secs) :
    ∃ err, SectionsRefusal input err := by
  rcases validSections_total input with hv | href
  · exact absurd hv h
  · exact href

noncomputable def parseSectionsModelWith (errOnMulti : SectionsError)
    (_herr : SectionsRefusal multiDefectSectionsInput errOnMulti) : ParseSectionsFn :=
  open Classical in
  fun input =>
    if input = multiDefectSectionsInput then
      .error errOnMulti
    else if h : ∃ secs, ValidSections input secs then
      .ok (Classical.choose h)
    else
      .error (Classical.choose (exists_sectionsRefusal_of_not_valid input h))

noncomputable def parseSectionsModel : ParseSectionsFn :=
  parseSectionsModelWith (.emptySectionBody .framework) multiDefectSections_emptyBody

theorem parseSectionsModelWith_meets (errOnMulti : SectionsError)
    (herr : SectionsRefusal multiDefectSectionsInput errOnMulti) :
    parseSectionsRecord.Meets (parseSectionsModelWith errOnMulti herr) := by
  refine ⟨(fun _ h => nomatch h), fun p hp => ?_⟩
  rcases List.mem_cons.mp hp with rfl | hp
  · intro input secs hok
    dsimp [parseSectionsModelWith] at hok
    split at hok
    · contradiction
    · split at hok
      · rename_i h
        cases hok
        exact Classical.choose_spec h
      · contradiction
  rcases List.mem_cons.mp hp with rfl | hp
  · intro input err hres
    dsimp [parseSectionsModelWith] at hres
    split at hres
    · rename_i heq
      cases hres
      simpa [heq] using herr
    · split at hres
      · contradiction
      · rename_i hno
        cases hres
        exact Classical.choose_spec (exists_sectionsRefusal_of_not_valid input hno)
  exact nomatch hp

theorem parseSectionsModel_meets : parseSectionsRecord.Meets parseSectionsModel :=
  parseSectionsModelWith_meets (.emptySectionBody .framework) multiDefectSections_emptyBody

theorem parseSections_o2 : O2 parseSectionsRecord := by
  refine (o2_correct _).mpr ⟨⟨parseSectionsModel, (fun _ h => nomatch h)⟩, fun p hp => ?_⟩
  rcases List.mem_cons.mp hp with rfl | hp
  · exact ⟨(sampleSectionsInput, sampleSections), sampleSectionsInput_valid⟩
  rcases List.mem_cons.mp hp with rfl | hp
  · exact ⟨(multiDefectSectionsInput, .emptySectionBody .framework), multiDefectSections_emptyBody⟩
  exact nomatch hp

theorem parseSections_o2Run : O2Run parseSectionsRecord :=
  o2Run_of_meets parseSectionsModel_meets

theorem parseSections_o3 : O3 parseSectionsRecord := by
  refine (o3_correct _).mpr fun c hc => ?_
  rcases List.mem_cons.mp hc with rfl | hc
  · refine ⟨fun _ => .ok sampleSections, fun h => ?_⟩
    exact validSections_and_refusal_disjoint (h multiDefectSectionsInput sampleSections rfl)
      multiDefectSections_emptyBody
  rcases List.mem_cons.mp hc with rfl | hc
  · refine ⟨fun _ => .error .unclosedCodeFence, fun h => ?_⟩
    exact validSections_and_refusal_disjoint sampleSectionsInput_valid
      (h sampleSectionsInput .unclosedCodeFence rfl)
  exact nomatch hc

theorem parseSections_o4 : O4 parseSectionsRecord := o4_function _ rfl

def ParseSectionsFreedom : Freedom ParseSectionsFn :=
  .rel fun f g => ∀ input, (f input).toOption = (g input).toOption

theorem parseSections_o5 : O5 parseSectionsRecord ParseSectionsFreedom := by
  refine ⟨fun f g hf hg input => ?_, trivial⟩
  have hfok := hf.2 _ List.mem_cons_self input
  have hferr := hf.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) input
  have hgok := hg.2 _ List.mem_cons_self input
  have hgerr := hg.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) input
  cases h1 : f input with
  | ok s1 =>
    cases h2 : g input with
    | ok s2 =>
      exact congrArg some (validSections_unique (hfok s1 h1) (hgok s2 h2))
    | error err2 =>
      exfalso
      exact validSections_and_refusal_disjoint (hfok s1 h1) (hgerr err2 h2)
  | error err1 =>
    cases h2 : g input with
    | error _ => rfl
    | ok s2 =>
      exfalso
      exact validSections_and_refusal_disjoint (hgok s2 h2) (hferr err1 h1)

theorem parseSections_not_o5_eq : ¬ O5 parseSectionsRecord .eq := by
  refine not_o5_eq parseSectionsModel_meets
    (parseSectionsModelWith_meets (.duplicateSection .framework) multiDefectSections_duplicate)
    fun heq => ?_
  have hdiff := congrFun heq multiDefectSectionsInput
  simp [parseSectionsModel, parseSectionsModelWith] at hdiff

theorem parseSections_oPair_whole :
    ∀ c ∈ parseSectionsRecord.props, OPair (Pair.whole parseSectionsRecord c) parseSectionsRecord.Meets :=
  fun c hc => (oPair_whole_iff _ _ _).mpr
    ⟨parseSectionsModel, parseSectionsModel_meets, fun _ => parseSectionsModel_meets.2 c hc⟩

def parseSectionsOkPerInputPair : Pair ParseSectionsFn where
  Input := String
  pre := fun _ => True
  post := fun i f => ∀ secs, f i = .ok secs → ValidSections i secs

theorem parseSections_perInput_ok_pairOf :
    ∀ c ∈ parseSectionsRecord.props, c.name = "ok_valid_sections" →
      parseSectionsRecord.PairOf c parseSectionsOkPerInputPair := by
  intro c hc hnm
  rcases List.mem_cons.mp hc with rfl | hc
  · refine ⟨List.mem_cons_self, fun f => ?_⟩
    simp [IntentRecord.Dom, parseSectionsRecord, Pair.Met, parseSectionsOkPerInputPair]
  rcases List.mem_cons.mp hc with rfl | hc
  · simp at hnm
  exact nomatch hc

theorem parseSections_perInput_ok_oPair :
    OPair parseSectionsOkPerInputPair parseSectionsRecord.Meets := by
  refine (oPair_correct _ _).mpr ⟨⟨sampleSectionsInput, trivial⟩, fun i _ =>
    ⟨parseSectionsModel, parseSectionsModel_meets, parseSectionsModel_meets.2 _ List.mem_cons_self i⟩⟩

theorem parseSections_perInput_ok_table_attack :
    ∀ i : parseSectionsOkPerInputPair.Input, parseSectionsOkPerInputPair.pre i →
      ∃ f : ParseSectionsFn, (∀ s, f s = f "") ∧ parseSectionsOkPerInputPair.post i f :=
  fun _ _ => ⟨fun _ => .error .unclosedCodeFence, (fun _ => rfl), (fun _ h => nomatch h)⟩

def parseSectionsRefusalPerInputPair : Pair ParseSectionsFn where
  Input := String
  pre := fun _ => True
  post := fun i f => ∀ err, f i = .error err → SectionsRefusal i err

theorem parseSections_perInput_refusal_pairOf :
    ∀ c ∈ parseSectionsRecord.props, c.name = "refusal_sound" →
      parseSectionsRecord.PairOf c parseSectionsRefusalPerInputPair := by
  intro c hc hnm
  rcases List.mem_cons.mp hc with rfl | hc
  · simp at hnm
  rcases List.mem_cons.mp hc with rfl | hc
  · refine ⟨List.mem_cons_of_mem _ List.mem_cons_self, fun f => ?_⟩
    simp [IntentRecord.Dom, parseSectionsRecord, Pair.Met, parseSectionsRefusalPerInputPair]
  exact nomatch hc

theorem parseSections_perInput_refusal_oPair :
    OPair parseSectionsRefusalPerInputPair parseSectionsRecord.Meets := by
  refine (oPair_correct _ _).mpr ⟨⟨multiDefectSectionsInput, trivial⟩, fun i _ =>
    ⟨parseSectionsModel, parseSectionsModel_meets,
      parseSectionsModel_meets.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) i⟩⟩

theorem parseSections_perInput_refusal_table_attack :
    ∀ i : parseSectionsRefusalPerInputPair.Input, parseSectionsRefusalPerInputPair.pre i →
      ∃ f : ParseSectionsFn, (∀ s, f s = f "") ∧ parseSectionsRefusalPerInputPair.post i f :=
  fun _ _ => ⟨fun _ => .ok sampleSections, (fun _ => rfl), (fun _ h => nomatch h)⟩

theorem parseSections_interim_const_fails :
    ∀ c, ¬ parseSectionsRecord.Meets (fun _ => c) := by
  intro c hm
  cases c with
  | ok secs =>
    exact validSections_and_refusal_disjoint
      (hm.2 _ List.mem_cons_self multiDefectSectionsInput secs rfl)
      multiDefectSections_emptyBody
  | error err =>
    exact validSections_and_refusal_disjoint
      sampleSectionsInput_valid
      (hm.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) sampleSectionsInput err rfl)

noncomputable def parseSectionsExtraTestAttack : ParseSectionsFn :=
  fun input =>
    if input == sampleSectionsInput then .error (.unknownHeading "extra")
    else parseSectionsModel input

theorem parseSections_extraTest_attack_fails :
    ¬ parseSectionsRecord.Meets parseSectionsExtraTestAttack := by
  intro hm
  have href := hm.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) sampleSectionsInput
    (.unknownHeading "extra") (by simp [parseSectionsExtraTestAttack])
  exact validSections_and_refusal_disjoint sampleSectionsInput_valid href

noncomputable def parseSectionsRefuseGoodAttack : ParseSectionsFn :=
  fun input =>
    match parseSectionsModel input with
    | .ok _ => .error .unclosedCodeFence
    | .error e => .error e

theorem parseSections_refuseGood_attack_fails :
    ¬ parseSectionsRecord.Meets parseSectionsRefuseGoodAttack := by
  intro hm
  have hok : ∃ secs, parseSectionsModel sampleSectionsInput = .ok secs := by
    cases h : parseSectionsModel sampleSectionsInput with
    | ok secs => exact ⟨secs, rfl⟩
    | error err =>
      exfalso
      exact validSections_and_refusal_disjoint sampleSectionsInput_valid
        (parseSectionsModel_meets.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) _ _ h)
  obtain ⟨secs, hgood⟩ := hok
  have herr : parseSectionsRefuseGoodAttack sampleSectionsInput = .error .unclosedCodeFence := by
    simp [parseSectionsRefuseGoodAttack, hgood]
  exact validSections_and_refusal_disjoint sampleSectionsInput_valid
    (hm.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) _ _ herr)

theorem parseSections_healthy_owed :
    ∀ f input, parseSectionsRecord.Meets f →
      Healthy.HealthySectionsInput input → ∃ secs, f input = .ok secs := by
  intro f input hf hh
  cases hfv : f input with
  | ok secs => exact ⟨secs, rfl⟩
  | error err =>
    exfalso
    have href := hf.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) input err hfv
    exact sectionsRefusal_classified input err href hh

theorem parseSections_positive_model :
    ∃ f input, parseSectionsRecord.Meets f ∧ Healthy.HealthySectionsInput input ∧
      ∃ secs, f input = .ok secs :=
  ⟨parseSectionsModel, sampleSectionsInput, parseSectionsModel_meets, sampleSectionsInput_healthy,
    parseSections_healthy_owed parseSectionsModel sampleSectionsInput parseSectionsModel_meets
      sampleSectionsInput_healthy⟩

theorem parseSections_negative_model :
    ∃ (f : ParseSectionsFn) (input : String),
      (∀ s secs, f s = .ok secs → ValidSections s secs) ∧
      Healthy.HealthySectionsInput input ∧
      ¬ ∃ secs, f input = .ok secs :=
  ⟨fun _ => .error .unclosedCodeFence, sampleSectionsInput, (fun _ _ h => nomatch h),
    sampleSectionsInput_healthy, (fun ⟨_, h⟩ => nomatch h)⟩

theorem parseSections_outside_healthy : ∃ input, ¬ Healthy.HealthySectionsInput input :=
  ⟨multiDefectSectionsInput, multiDefectSections_not_healthy⟩

theorem parseSections_reason_classified :
    ∀ f input err, parseSectionsRecord.Meets f → f input = .error err →
      SectionsRefusal input err ∧ ¬ Healthy.HealthySectionsInput input := by
  intro f input err hf herr
  have href := hf.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) input err herr
  exact ⟨href, sectionsRefusal_classified input err href⟩

theorem validReport_iff_healthy (r : Report) :
    ValidReport r ↔ Healthy.HealthyReport r := by
  unfold ValidReport Healthy.HealthyReport
  constructor
  · rintro ⟨h1, h2, h3, h4, h5, h6, h6a, h6b, h7, h8, h9⟩
    exact ⟨h1, h2, (healthy_isSingleLineTooling_iff _).mpr h3, h4, h5, h6, h6a, h6b, h7,
      fun s hs => (healthy_hasNonWhitespace_iff _).mpr (h8 s hs),
      fun k hk => h9 k ((healthy_requiredForHeader_iff r.header k).mp hk)⟩
  · rintro ⟨h1, h2, h3, h4, h5, h6, h6a, h6b, h7, h8, h9⟩
    exact ⟨h1, h2, (healthy_isSingleLineTooling_iff _).mp h3, h4, h5, h6, h6a, h6b, h7,
      fun s hs => (healthy_hasNonWhitespace_iff _).mp (h8 s hs),
      fun k hk => h9 k ((healthy_requiredForHeader_iff r.header k).mpr hk)⟩

theorem validReport_and_refusal_disjoint {r : Report} {err : ValidationError}
    (hv : ValidReport r) (hr : ValidationRefusal r err) : False := by
  rcases hv with ⟨hob, hrep, htool, hunex, hver, hnonver, hesVer, hprem, hnd, hnonws, hreq⟩
  cases hr with
  | obligationsOutOfRange h => omega
  | repairRoundsOutOfRange h => omega
  | invalidTooling h => exact h htool
  | unexecutedNonNoneTooling hex hne => exact hne (hunex hex)
  | verifiedWithoutExecution hst hex =>
    have := (hver hst).1
    rw [hex] at this
    cases this
  | verifiedWithNoneTooling hst hnone => exact (hver hst).2.1 hnone
  | verifiedIncompleteObligations hst hne => exact hne (hver hst).2.2
  | nonVerifiedFullObligations hst hfive =>
    have := hnonver hst
    omega
  | earlyStopOnVerified hst hne => exact hne (hesVer hst)
  | prematureFormalProofExit hmd hex hst hrepNe hnone =>
    rcases hprem ⟨hmd, hex, hst⟩ with h3 | hsome
    · exact hrepNe h3
    · rw [hnone] at hsome; cases hsome
  | @duplicateSection k hcnt =>
    have hle := (list_nodup_iff_count_le_one (r.sections.map (·.kind))).mp hnd k
    omega
  | emptySectionBody hmem hno => exact hno (hnonws _ hmem)
  | missingRequiredSection hneed hnin => exact hnin (hreq _ hneed)

theorem validReport_total (r : Report) :
    ValidReport r ∨ (∃ err, ValidationRefusal r err) := by
  by_cases hob : r.header.obligationsDischarged ≤ 5
  · by_cases hrep : r.header.repairRoundsUsed ≤ 3
    · by_cases htool : ValidToolingString r.header.tooling
      · by_cases hunex : r.header.executed = false → r.header.tooling = "none"
        · by_cases hver : r.header.status = .verified →
              r.header.executed = true ∧ ¬ IsNoneTooling r.header.tooling ∧ r.header.obligationsDischarged = 5
          · by_cases hnonver : r.header.status = .partial_ ∨ r.header.status = .failed →
                r.header.obligationsDischarged < 5
            · by_cases hesVer : r.header.status = .verified → r.header.earlyStop = none
              · by_cases hprem : r.header.mode = .formalProof ∧ r.header.executed = true ∧
                    r.header.status ≠ .verified →
                    r.header.repairRoundsUsed = 3 ∨ r.header.earlyStop.isSome = true
                · by_cases hnd : (r.sections.map (·.kind)).Nodup
                  · by_cases hnonws : ∀ s ∈ r.sections, HasNonWhitespace s.body
                    · by_cases hreq : ∀ k, RequiredSection r.header k → k ∈ r.sections.map (·.kind)
                      · exact .inl ⟨hob, hrep, htool, hunex, hver, hnonver, hesVer, hprem, hnd, hnonws, hreq⟩
                      · obtain ⟨k, hnk⟩ := Classical.not_forall.mp hreq
                        obtain ⟨hneed, hnin⟩ := Classical.not_imp.mp hnk
                        exact .inr ⟨.missingRequiredSection k, .missingRequiredSection hneed hnin⟩
                    · obtain ⟨s, hns⟩ := Classical.not_forall.mp hnonws
                      obtain ⟨hmem, hno⟩ := Classical.not_imp.mp hns
                      exact .inr ⟨.emptySectionBody s.kind, .emptySectionBody hmem hno⟩
                  · obtain ⟨k, hcnt⟩ := (list_not_nodup_iff_exists_count_ge_two (r.sections.map (·.kind))).mp hnd
                    exact .inr ⟨.duplicateSection k, .duplicateSection hcnt⟩
                · obtain ⟨⟨hmd, hex, hst⟩, hbad⟩ := Classical.not_imp.mp hprem
                  have hrepNe : r.header.repairRoundsUsed ≠ 3 := fun h3 => hbad (Or.inl h3)
                  have hnone : r.header.earlyStop = none := by
                    cases hes : r.header.earlyStop with
                    | none => rfl
                    | some _ => exact absurd (Or.inr (by simp [hes])) hbad
                  exact .inr ⟨.prematureFormalProofExit,
                    .prematureFormalProofExit hmd hex hst hrepNe hnone⟩
              · obtain ⟨hst, hne⟩ := Classical.not_imp.mp hesVer
                exact .inr ⟨.earlyStopOnVerified, .earlyStopOnVerified hst hne⟩
            · obtain ⟨hst, hge⟩ := Classical.not_imp.mp hnonver
              have hfive : r.header.obligationsDischarged = 5 := by omega
              exact .inr ⟨.nonVerifiedFullObligations r.header.status,
                .nonVerifiedFullObligations hst hfive⟩
          · obtain ⟨hst, hbad⟩ := Classical.not_imp.mp hver
            by_cases hex : r.header.executed = false
            · exact .inr ⟨.verifiedWithoutExecution, .verifiedWithoutExecution hst hex⟩
            · have hexT : r.header.executed = true := by
                cases hexB : r.header.executed
                · exact absurd hexB hex
                · rfl
              by_cases hnone : IsNoneTooling r.header.tooling
              · exact .inr ⟨.verifiedWithNoneTooling, .verifiedWithNoneTooling hst hnone⟩
              · by_cases hfive : r.header.obligationsDischarged = 5
                · exact absurd ⟨hexT, hnone, hfive⟩ hbad
                · exact .inr ⟨.verifiedIncompleteObligations r.header.obligationsDischarged,
                    .verifiedIncompleteObligations hst hfive⟩
        · obtain ⟨hexF, hne⟩ := Classical.not_imp.mp hunex
          exact .inr ⟨.unexecutedNonNoneTooling r.header.tooling,
            .unexecutedNonNoneTooling hexF hne⟩
      · exact .inr ⟨.invalidTooling r.header.tooling, .invalidTooling htool⟩
    · exact .inr ⟨.repairRoundsOutOfRange r.header.repairRoundsUsed,
        .repairRoundsOutOfRange (by omega)⟩
  · exact .inr ⟨.obligationsOutOfRange r.header.obligationsDischarged,
      .obligationsOutOfRange (by omega)⟩

theorem validationRefusal_classified (r : Report) (err : ValidationError)
    (href : ValidationRefusal r err) : ¬ Healthy.HealthyReport r := by
  intro hh
  have hv := (validReport_iff_healthy r).mpr hh
  cases href with
  | obligationsOutOfRange h => exact validReport_and_refusal_disjoint hv (.obligationsOutOfRange h)
  | repairRoundsOutOfRange h => exact validReport_and_refusal_disjoint hv (.repairRoundsOutOfRange h)
  | invalidTooling h => exact validReport_and_refusal_disjoint hv (.invalidTooling h)
  | unexecutedNonNoneTooling h1 h2 =>
      exact validReport_and_refusal_disjoint hv (.unexecutedNonNoneTooling h1 h2)
  | verifiedWithoutExecution h1 h2 =>
      exact validReport_and_refusal_disjoint hv (.verifiedWithoutExecution h1 h2)
  | verifiedWithNoneTooling h1 h2 =>
      exact validReport_and_refusal_disjoint hv (.verifiedWithNoneTooling h1 h2)
  | verifiedIncompleteObligations h1 h2 =>
      exact validReport_and_refusal_disjoint hv (.verifiedIncompleteObligations h1 h2)
  | nonVerifiedFullObligations h1 h2 =>
      exact validReport_and_refusal_disjoint hv (.nonVerifiedFullObligations h1 h2)
  | earlyStopOnVerified h1 h2 =>
      exact validReport_and_refusal_disjoint hv (.earlyStopOnVerified h1 h2)
  | prematureFormalProofExit h1 h2 h3 h4 h5 =>
      exact validReport_and_refusal_disjoint hv (.prematureFormalProofExit h1 h2 h3 h4 h5)
  | duplicateSection h => exact validReport_and_refusal_disjoint hv (.duplicateSection h)
  | emptySectionBody h1 h2 => exact validReport_and_refusal_disjoint hv (.emptySectionBody h1 h2)
  | missingRequiredSection h1 h2 =>
      exact validReport_and_refusal_disjoint hv (.missingRequiredSection h1 h2)

def sampleValidReport : Report where
  header := sampleHeader
  sections :=
    [ ⟨.framework, "ok"⟩
    , ⟨.executionEvidence, "ok"⟩
    , ⟨.minimality, "ok"⟩
    , ⟨.localRigidity, "ok"⟩
    , ⟨.novelReach, "ok"⟩
    , ⟨.trustedComputingBase, "ok"⟩
    , ⟨.globalLimits, "ok"⟩
    , ⟨.falsificationProtocol, "ok"⟩ ]

def sampleInvalidReport : Report where
  header :=
    { status := .verified
      mode := .formalProof
      executed := false
      tooling := "none"
      obligationsDischarged := 0
      repairRoundsUsed := 0 }
  sections := []

theorem sampleValidReport_valid : ValidReport sampleValidReport := by
  refine ⟨by decide, by decide, ?_, by decide, ?_, by decide, (fun _ => rfl),
    (fun h => absurd rfl h.2.2), by decide, ?_, ?_⟩
  · refine ⟨by decide, fun c hc => ?_, by decide, by decide⟩
    simp only [sampleValidReport, sampleHeader, String.reduceToList, List.mem_cons,
      List.not_mem_nil, or_false] at hc
    rcases hc with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
  · intro _
    exact ⟨rfl, by unfold IsNoneTooling; decide, rfl⟩
  · intro s hs
    simp only [sampleValidReport, List.mem_cons, List.not_mem_nil, or_false] at hs
    rcases hs with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      exact ⟨'o', by decide, by decide⟩
  · intro k hk
    cases k <;> simp [sampleValidReport, sampleHeader, RequiredSection] at hk ⊢

theorem sampleValidReport_healthy : Healthy.HealthyReport sampleValidReport :=
  (validReport_iff_healthy sampleValidReport).mp sampleValidReport_valid

theorem sampleInvalidReport_noExec :
    ValidationRefusal sampleInvalidReport .verifiedWithoutExecution :=
  .verifiedWithoutExecution rfl rfl

theorem sampleInvalidReport_noneTooling :
    ValidationRefusal sampleInvalidReport .verifiedWithNoneTooling :=
  .verifiedWithNoneTooling rfl (by unfold IsNoneTooling; decide)

theorem sampleInvalidReport_not_healthy : ¬ Healthy.HealthyReport sampleInvalidReport :=
  validationRefusal_classified _ _ sampleInvalidReport_noExec

theorem exists_validationRefusal_of_not_valid (r : Report) (h : ¬ ValidReport r) :
    ∃ err, ValidationRefusal r err := by
  rcases validReport_total r with hv | href
  · exact absurd hv h
  · exact href

noncomputable def validateReportModelWith (errOnBad : ValidationError)
    (_herr : ValidationRefusal sampleInvalidReport errOnBad) : ValidateReportFn :=
  open Classical in
  fun r =>
    if r = sampleInvalidReport then
      .error errOnBad
    else if h : ValidReport r then
      .ok ()
    else
      .error (Classical.choose (exists_validationRefusal_of_not_valid r h))

noncomputable def validateReportModel : ValidateReportFn :=
  validateReportModelWith .verifiedWithoutExecution sampleInvalidReport_noExec

theorem validateReportModelWith_meets (errOnBad : ValidationError)
    (herr : ValidationRefusal sampleInvalidReport errOnBad) :
    validateReportRecord.Meets (validateReportModelWith errOnBad herr) := by
  refine ⟨(fun _ h => nomatch h), fun p hp => ?_⟩
  rcases List.mem_cons.mp hp with rfl | hp
  · intro r hok
    dsimp [validateReportModelWith] at hok
    split at hok
    · contradiction
    · split at hok
      · assumption
      · contradiction
  rcases List.mem_cons.mp hp with rfl | hp
  · intro r err hres
    dsimp [validateReportModelWith] at hres
    split at hres
    · rename_i heq
      cases hres
      simpa [heq] using herr
    · split at hres
      · contradiction
      · rename_i hno
        cases hres
        exact Classical.choose_spec (exists_validationRefusal_of_not_valid r hno)
  exact nomatch hp

theorem validateReportModel_meets : validateReportRecord.Meets validateReportModel :=
  validateReportModelWith_meets .verifiedWithoutExecution sampleInvalidReport_noExec

theorem validateReport_o2 : O2 validateReportRecord := by
  refine (o2_correct _).mpr ⟨⟨validateReportModel, (fun _ h => nomatch h)⟩, fun p hp => ?_⟩
  rcases List.mem_cons.mp hp with rfl | hp
  · exact ⟨sampleValidReport, sampleValidReport_valid⟩
  rcases List.mem_cons.mp hp with rfl | hp
  · exact ⟨(sampleInvalidReport, .verifiedWithoutExecution), sampleInvalidReport_noExec⟩
  exact nomatch hp

theorem validateReport_o2Run : O2Run validateReportRecord :=
  o2Run_of_meets validateReportModel_meets

theorem validateReport_o3 : O3 validateReportRecord := by
  refine (o3_correct _).mpr fun c hc => ?_
  rcases List.mem_cons.mp hc with rfl | hc
  · refine ⟨fun _ => .ok (), fun h => ?_⟩
    exact validReport_and_refusal_disjoint (h sampleInvalidReport rfl) sampleInvalidReport_noExec
  rcases List.mem_cons.mp hc with rfl | hc
  · refine ⟨fun _ => .error .verifiedWithoutExecution, fun h => ?_⟩
    exact validReport_and_refusal_disjoint sampleValidReport_valid
      (h sampleValidReport .verifiedWithoutExecution rfl)
  exact nomatch hc

theorem validateReport_o4 : O4 validateReportRecord := o4_function _ rfl

def ValidateReportFreedom : Freedom ValidateReportFn :=
  .rel fun f g => ∀ r, (f r).toOption = (g r).toOption

theorem validateReport_o5 : O5 validateReportRecord ValidateReportFreedom := by
  refine ⟨fun f g hf hg r => ?_, trivial⟩
  have hfok := hf.2 _ List.mem_cons_self r
  have hferr := hf.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) r
  have hgok := hg.2 _ List.mem_cons_self r
  have hgerr := hg.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) r
  cases h1 : f r with
  | ok u1 =>
    cases u1
    cases h2 : g r with
    | ok u2 => cases u2; rfl
    | error err2 =>
      exfalso
      exact validReport_and_refusal_disjoint (hfok h1) (hgerr err2 h2)
  | error err1 =>
    cases h2 : g r with
    | error _ => rfl
    | ok u2 =>
      cases u2
      exfalso
      exact validReport_and_refusal_disjoint (hgok h2) (hferr err1 h1)

theorem validateReport_not_o5_eq : ¬ O5 validateReportRecord .eq := by
  refine not_o5_eq validateReportModel_meets
    (validateReportModelWith_meets .verifiedWithNoneTooling sampleInvalidReport_noneTooling)
    fun heq => ?_
  have hdiff := congrFun heq sampleInvalidReport
  simp [validateReportModel, validateReportModelWith] at hdiff

theorem validateReport_oPair_whole :
    ∀ c ∈ validateReportRecord.props,
      OPair (Pair.whole validateReportRecord c) validateReportRecord.Meets :=
  fun c hc => (oPair_whole_iff _ _ _).mpr
    ⟨validateReportModel, validateReportModel_meets, fun _ => validateReportModel_meets.2 c hc⟩

def validateReportOkPerInputPair : Pair ValidateReportFn where
  Input := Report
  pre := fun _ => True
  post := fun i f => f i = .ok () → ValidReport i

theorem validateReport_perInput_ok_pairOf :
    ∀ c ∈ validateReportRecord.props, c.name = "ok_valid_report" →
      validateReportRecord.PairOf c validateReportOkPerInputPair := by
  intro c hc hnm
  rcases List.mem_cons.mp hc with rfl | hc
  · refine ⟨List.mem_cons_self, fun f => ?_⟩
    simp [IntentRecord.Dom, validateReportRecord, Pair.Met, validateReportOkPerInputPair]
  rcases List.mem_cons.mp hc with rfl | hc
  · simp at hnm
  exact nomatch hc

theorem validateReport_perInput_ok_oPair :
    OPair validateReportOkPerInputPair validateReportRecord.Meets := by
  refine (oPair_correct _ _).mpr ⟨⟨sampleValidReport, trivial⟩, fun i _ =>
    ⟨validateReportModel, validateReportModel_meets,
      validateReportModel_meets.2 _ List.mem_cons_self i⟩⟩

theorem validateReport_perInput_ok_table_attack :
    ∀ i : validateReportOkPerInputPair.Input, validateReportOkPerInputPair.pre i →
      ∃ f : ValidateReportFn, (∀ r, f r = f sampleInvalidReport) ∧
        validateReportOkPerInputPair.post i f :=
  fun _ _ => ⟨fun _ => .error .verifiedWithoutExecution, (fun _ => rfl), (fun h => nomatch h)⟩

def validateReportRefusalPerInputPair : Pair ValidateReportFn where
  Input := Report
  pre := fun _ => True
  post := fun i f => ∀ err, f i = .error err → ValidationRefusal i err

theorem validateReport_perInput_refusal_pairOf :
    ∀ c ∈ validateReportRecord.props, c.name = "refusal_sound" →
      validateReportRecord.PairOf c validateReportRefusalPerInputPair := by
  intro c hc hnm
  rcases List.mem_cons.mp hc with rfl | hc
  · simp at hnm
  rcases List.mem_cons.mp hc with rfl | hc
  · refine ⟨List.mem_cons_of_mem _ List.mem_cons_self, fun f => ?_⟩
    simp [IntentRecord.Dom, validateReportRecord, Pair.Met, validateReportRefusalPerInputPair]
  exact nomatch hc

theorem validateReport_perInput_refusal_oPair :
    OPair validateReportRefusalPerInputPair validateReportRecord.Meets := by
  refine (oPair_correct _ _).mpr ⟨⟨sampleInvalidReport, trivial⟩, fun i _ =>
    ⟨validateReportModel, validateReportModel_meets,
      validateReportModel_meets.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) i⟩⟩

theorem validateReport_perInput_refusal_table_attack :
    ∀ i : validateReportRefusalPerInputPair.Input, validateReportRefusalPerInputPair.pre i →
      ∃ f : ValidateReportFn, (∀ r, f r = f sampleInvalidReport) ∧
        validateReportRefusalPerInputPair.post i f :=
  fun _ _ => ⟨fun _ => .ok (), (fun _ => rfl), (fun _ h => nomatch h)⟩

theorem validateReport_interim_const_fails :
    ∀ c, ¬ validateReportRecord.Meets (fun _ => c) := by
  intro c hm
  cases c with
  | ok u =>
    cases u
    exact validReport_and_refusal_disjoint
      (hm.2 _ List.mem_cons_self sampleInvalidReport rfl)
      sampleInvalidReport_noExec
  | error err =>
    exact validReport_and_refusal_disjoint
      sampleValidReport_valid
      (hm.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) sampleValidReport err rfl)

noncomputable def validateReportExtraTestAttack : ValidateReportFn :=
  fun r =>
    if r == sampleValidReport then .error (.invalidTooling "extra test")
    else validateReportModel r

theorem validateReport_extraTest_attack_fails :
    ¬ validateReportRecord.Meets validateReportExtraTestAttack := by
  intro hm
  have href := hm.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) sampleValidReport
    (.invalidTooling "extra test") (by simp [validateReportExtraTestAttack])
  exact validReport_and_refusal_disjoint sampleValidReport_valid href

noncomputable def validateReportRefuseGoodAttack : ValidateReportFn :=
  fun r =>
    match validateReportModel r with
    | .ok _ => .error .verifiedWithoutExecution
    | .error e => .error e

theorem validateReport_refuseGood_attack_fails :
    ¬ validateReportRecord.Meets validateReportRefuseGoodAttack := by
  intro hm
  have hok : validateReportModel sampleValidReport = .ok () := by
    cases h : validateReportModel sampleValidReport with
    | ok u => cases u; rfl
    | error err =>
      exfalso
      exact validReport_and_refusal_disjoint sampleValidReport_valid
        (validateReportModel_meets.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) _ _ h)
  have herr : validateReportRefuseGoodAttack sampleValidReport = .error .verifiedWithoutExecution := by
    simp [validateReportRefuseGoodAttack, hok]
  exact validReport_and_refusal_disjoint sampleValidReport_valid
    (hm.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) _ _ herr)

theorem validateReport_healthy_owed :
    ∀ f r, validateReportRecord.Meets f →
      Healthy.HealthyReport r → f r = .ok () := by
  intro f r hf hh
  cases hfv : f r with
  | ok u => cases u; rfl
  | error err =>
    exfalso
    have href := hf.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) r err hfv
    exact validationRefusal_classified r err href hh

theorem validateReport_positive_model :
    ∃ f r, validateReportRecord.Meets f ∧ Healthy.HealthyReport r ∧ f r = .ok () :=
  ⟨validateReportModel, sampleValidReport, validateReportModel_meets, sampleValidReport_healthy,
    validateReport_healthy_owed validateReportModel sampleValidReport validateReportModel_meets
      sampleValidReport_healthy⟩

theorem validateReport_negative_model :
    ∃ (f : ValidateReportFn) (r : Report),
      (∀ x, f x = .ok () → ValidReport x) ∧
      Healthy.HealthyReport r ∧
      f r ≠ .ok () :=
  ⟨fun _ => .error .verifiedWithoutExecution, sampleValidReport, (fun _ h => nomatch h),
    sampleValidReport_healthy, (fun h => nomatch h)⟩

theorem validateReport_outside_healthy : ∃ r, ¬ Healthy.HealthyReport r :=
  ⟨sampleInvalidReport, sampleInvalidReport_not_healthy⟩

theorem validateReport_reason_classified :
    ∀ f r err, validateReportRecord.Meets f → f r = .error err →
      ValidationRefusal r err ∧ ¬ Healthy.HealthyReport r := by
  intro f r err hf herr
  have href := hf.2 _ (List.mem_cons_of_mem _ List.mem_cons_self) r err herr
  exact ⟨href, validationRefusal_classified r err href⟩

theorem validateReport_refuses_verified_mixedCase_none
    (f : ValidateReportFn) (hf : validateReportRecord.Meets f)
    (r : Report) (hst : r.header.status = .verified)
    (htool : r.header.tooling = "None" ∨ r.header.tooling = "NONE") :
    f r ≠ .ok () := by
  intro hok
  have hv := hf.2 _ List.mem_cons_self r hok
  have hnotNone := (hv.2.2.2.2.1 hst).2.1
  rcases htool with ht | ht <;> rw [ht] at hnotNone <;> exact hnotNone (by unfold IsNoneTooling; decide)

theorem validateReport_empirical_partial_requires_sections
    (f : ValidateReportFn) (hf : validateReportRecord.Meets f)
    (r : Report) (hmode : r.header.mode = .empirical)
    (hok : f r = .ok ()) :
    SectionKind.codePremiseChecks ∈ r.sections.map (·.kind) ∧
    SectionKind.minimality ∈ r.sections.map (·.kind) ∧
    SectionKind.novelReach ∈ r.sections.map (·.kind) := by
  have hv := hf.2 _ List.mem_cons_self r hok
  have hreq := hv.2.2.2.2.2.2.2.2.2.2
  exact ⟨hreq .codePremiseChecks hmode,
    hreq .minimality (Or.inr hmode),
    hreq .novelReach (Or.inr hmode)⟩

end HardToVarySpecification.Adequacy
