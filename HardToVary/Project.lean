module

@[expose] public section

namespace HardToVary.Project

def isProjectChar (c : Char) : Bool :=
  c.isAlphanum || c == '-' || c == '_' || c == '.'

def isValidProjectName (s : String) : Bool :=
  !s.isEmpty && s != "." && s != ".." && s.toList.length ≤ 128 &&
    s.toList.all isProjectChar

def sanitizeProjectName (raw : String) : String :=
  let cleaned := String.ofList <|
    (raw.toList.take 128).map fun c =>
      if isProjectChar c then c else '_'
  if cleaned.isEmpty || cleaned == "." || cleaned == ".." then "unknown" else cleaned

abbrev SafeJsonString (s : String) : Prop :=
  ∀ c ∈ s.toList, c ≠ '"' ∧ c ≠ '\\' ∧ 32 ≤ c.toNat

def isAsciiWs (c : Char) : Bool :=
  c == ' ' || c == '\t' || c == '\r' || c == '\n'

def isPathSep (c : Char) : Bool :=
  c == '/' || c == '\\'

def hasVisibleChar (s : String) : Bool :=
  s.toList.any fun c => !c.isWhitespace && 32 ≤ c.toNat && c.toNat ≠ 127

def sanitizeProjectCandidate (raw : String) : Option String :=
  if !hasVisibleChar raw then
    none
  else
    let cleaned := String.ofList <|
      (raw.toList.take 128).map fun c =>
        if isProjectChar c then c else '_'
    if cleaned.isEmpty || cleaned == "." || cleaned == ".." then
      none
    else
      some cleaned

def trimAsciiWsChars (cs : List Char) : List Char :=
  ((cs.dropWhile isAsciiWs).reverse.dropWhile isAsciiWs).reverse

def stripTrailingPathSeps (cs : List Char) : List Char :=
  (cs.reverse.dropWhile isPathSep).reverse

def isWindowsDriveLabel : List Char → Bool
  | [d, ':'] => d.isAlpha
  | _ => false

def stripWindowsDrive : List Char → Option (List Char)
  | d :: ':' :: sep :: rest =>
      if d.isAlpha && isPathSep sep then some (sep :: rest) else none
  | _ => none

def gitCommonDirEndsWithDotGit (raw : String) : Bool :=
  match (stripTrailingPathSeps (trimAsciiWsChars raw.toList)).reverse with
  | 't' :: 'i' :: 'g' :: '.' :: sep :: _ => isPathSep sep
  | _ => false

def extractRepoFromGitCommonDir (raw : String) : Option String :=
  match (stripTrailingPathSeps (trimAsciiWsChars raw.toList)).reverse with
  | 't' :: 'i' :: 'g' :: '.' :: sep :: restRev =>
      if isPathSep sep then
        let parentRev := restRev.dropWhile isPathSep
        let baseRev := parentRev.takeWhile (fun c => !isPathSep c)
        let afterBase := parentRev.dropWhile (fun c => !isPathSep c)
        let baseChars := baseRev.reverse
        if afterBase.isEmpty && isWindowsDriveLabel baseChars then
          none
        else
          sanitizeProjectCandidate (String.ofList baseChars)
      else
        none
  | _ => none

def stripQueryAndFragment (cs : List Char) : List Char :=
  cs.takeWhile fun c => c != '?' && c != '#'

def isSchemeStartChar (c : Char) : Bool :=
  c.isAlpha

def isSchemeChar (c : Char) : Bool :=
  c.isAlphanum || c == '+' || c == '-' || c == '.'

def splitSchemeAux (acc : List Char) : List Char → Option (String × List Char)
  | ':' :: '/' :: '/' :: rest =>
      if acc.isEmpty then none
      else some (String.ofList acc.reverse, rest)
  | c :: rest =>
      if (acc.isEmpty && isSchemeStartChar c) || (!acc.isEmpty && isSchemeChar c) then
        splitSchemeAux (c :: acc) rest
      else
        none
  | [] => none

def hasSchemeSepBeforeSep : List Char → Bool
  | ':' :: '/' :: '/' :: _ => true
  | c :: rest => if isPathSep c then false else hasSchemeSepBeforeSep rest
  | [] => false

def isFileScheme (scheme : String) : Bool :=
  scheme.toList.map Char.toLower == ['f', 'i', 'l', 'e']

def dropAuthority (cs : List Char) : Option (List Char) :=
  match cs.dropWhile (fun c => c != '/') with
  | '/' :: path => some path
  | _ => none

def endsWithDotGitChars (cs : List Char) : Bool :=
  match cs.reverse with
  | 't' :: 'i' :: 'g' :: '.' :: _ => true
  | _ => false

def endsWithDotGit (s : String) : Bool :=
  endsWithDotGitChars s.toList

def stripDotGitSuffixChars (cs : List Char) : List Char :=
  match cs.reverse with
  | 't' :: 'i' :: 'g' :: '.' :: restRev => restRev.reverse
  | _ => cs

def splitNonEmptyOn (pred : Char → Bool) (acc : List Char) : List Char → List (List Char)
  | [] => if acc.isEmpty then [] else [acc.reverse]
  | c :: rest =>
      if pred c then
        if acc.isEmpty then splitNonEmptyOn pred [] rest
        else acc.reverse :: splitNonEmptyOn pred [] rest
      else
        splitNonEmptyOn pred (c :: acc) rest

def extractRepoFromNetworkPath (path : List Char) : Option String :=
  match (splitNonEmptyOn (fun c => c == '/') [] path).reverse with
  | [] => none
  | lastSeg :: _ =>
      sanitizeProjectCandidate (String.ofList (stripDotGitSuffixChars lastSeg))

def extractRepoFromLocalPath (path : List Char) : Option String :=
  let path' := match stripWindowsDrive path with
    | some p => p
    | none => path
  match (splitNonEmptyOn isPathSep [] path').reverse with
  | [] => none
  | lastSeg :: prevSegs =>
      if lastSeg == ['.', 'g', 'i', 't'] then
        match prevSegs with
        | [] => none
        | parentSeg :: _ =>
            if prevSegs.tail.isEmpty && isWindowsDriveLabel parentSeg then
              none
            else
              sanitizeProjectCandidate (String.ofList parentSeg)
      else if prevSegs.isEmpty && isWindowsDriveLabel lastSeg then
        none
      else
        sanitizeProjectCandidate (String.ofList (stripDotGitSuffixChars lastSeg))

def afterLastAt (cs : List Char) : List Char :=
  ((cs.reverse).takeWhile (fun c => c != '@')).reverse

def splitHostPortColon (cs : List Char) : Option (List Char × List Char) :=
  match cs with
  | '[' :: rest =>
      let inside := rest.takeWhile (fun c => c != ']')
      match rest.dropWhile (fun c => c != ']') with
      | ']' :: ':' :: pathHead =>
          if inside.isEmpty then none else some ('[' :: inside ++ [']'], pathHead)
      | _ => none
  | _ =>
      let host := cs.takeWhile (fun c => c != ':')
      match cs.dropWhile (fun c => c != ':') with
      | ':' :: pathHead =>
          if host.isEmpty then none else some (host, pathHead)
      | _ => none

def extractRepoFromCleanedRemoteUrl (cleaned : List Char) : Option String :=
  match splitSchemeAux [] cleaned with
  | some (scheme, afterScheme) =>
      match dropAuthority afterScheme with
      | none => none
      | some path =>
          if isFileScheme scheme then
            extractRepoFromLocalPath path
          else
            extractRepoFromNetworkPath path
  | none =>
      if hasSchemeSepBeforeSep cleaned then
        none
      else
        match stripWindowsDrive cleaned with
        | some localPath => extractRepoFromLocalPath localPath
        | none =>
            let head := cleaned.takeWhile (fun c => !isPathSep c)
            let tail := cleaned.dropWhile (fun c => !isPathSep c)
            if !head.isEmpty && (head.contains '@' || head.contains ':') then
              match splitHostPortColon (afterLastAt head) with
              | some (_, pathHead) => extractRepoFromNetworkPath (pathHead ++ tail)
              | none => none
            else if cleaned.any isPathSep || endsWithDotGitChars cleaned then
              extractRepoFromLocalPath cleaned
            else
              none

def extractRepoFromRemoteUrl (raw : String) : Option String :=
  extractRepoFromCleanedRemoteUrl
    (trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars raw.toList)))

def deriveDefaultProjectName (gitCommonDir? remoteUrl? cwdBase? : Option String) : String :=
  match gitCommonDir? with
  | some commonDir =>
      if gitCommonDirEndsWithDotGit commonDir then
        match extractRepoFromGitCommonDir commonDir with
        | some name => name
        | none => sanitizeProjectName (cwdBase?.getD "unknown")
      else
        match remoteUrl?.bind extractRepoFromRemoteUrl with
        | some name => name
        | none => sanitizeProjectName (cwdBase?.getD "unknown")
  | none =>
      sanitizeProjectName (cwdBase?.getD "unknown")

theorem isProjectChar_bounds (c : Char) (h : isProjectChar c = true) :
    (65 ≤ c.toNat ∧ c.toNat ≤ 90) ∨
    (97 ≤ c.toNat ∧ c.toNat ≤ 122) ∨
    (48 ≤ c.toNat ∧ c.toNat ≤ 57) ∨
    c = '-' ∨ c = '_' ∨ c = '.' := by
  unfold isProjectChar at h
  simp only [Bool.or_eq_true, Char.isAlphanum, Char.isAlpha, Char.isUpper, Char.isLower,
    Char.isDigit, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at h
  rcases h with (((((hu | hl) | hd) | hdash) | hunder) | hdot)
  · left
    exact ⟨UInt32.le_iff_toNat_le.mp hu.1, UInt32.le_iff_toNat_le.mp hu.2⟩
  · right; left
    exact ⟨UInt32.le_iff_toNat_le.mp hl.1, UInt32.le_iff_toNat_le.mp hl.2⟩
  · right; right; left
    exact ⟨UInt32.le_iff_toNat_le.mp hd.1, UInt32.le_iff_toNat_le.mp hd.2⟩
  · exact Or.inr (Or.inr (Or.inr (Or.inl hdash)))
  · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl hunder))))
  · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr hdot))))

theorem isProjectChar_safe (c : Char)
    (h : (c.isAlphanum || c == '-' || c == '_' || c == '.') = true) :
    c ≠ '"' ∧ c ≠ '\\' ∧ 32 ≤ c.toNat := by
  have hdisj := isProjectChar_bounds c h
  have hq : '"'.toNat = 34 := rfl
  have hb : '\\'.toNat = 92 := rfl
  rcases hdisj with h1 | h2 | h3 | rfl | rfl | rfl
  · exact ⟨fun he => by rw [he, hq] at h1; omega, fun he => by rw [he, hb] at h1; omega, by omega⟩
  · exact ⟨fun he => by rw [he, hq] at h2; omega, fun he => by rw [he, hb] at h2; omega, by omega⟩
  · exact ⟨fun he => by rw [he, hq] at h3; omega, fun he => by rw [he, hb] at h3; omega, by omega⟩
  · decide
  · decide
  · decide

theorem isProjectChar_not_isAsciiWs (c : Char) (h : isProjectChar c = true) :
    isAsciiWs c = false := by
  have hdisj := isProjectChar_bounds c h
  have hsp : ' '.toNat = 32 := rfl
  have htb : '\t'.toNat = 9 := rfl
  have hcr : '\r'.toNat = 13 := rfl
  have hnl : '\n'.toNat = 10 := rfl
  rcases hdisj with h1 | h2 | h3 | rfl | rfl | rfl
  · unfold isAsciiWs
    have h1' : c ≠ ' ' := fun he => by rw [he, hsp] at h1; omega
    have h2' : c ≠ '\t' := fun he => by rw [he, htb] at h1; omega
    have h3' : c ≠ '\r' := fun he => by rw [he, hcr] at h1; omega
    have h4' : c ≠ '\n' := fun he => by rw [he, hnl] at h1; omega
    simp [h1', h2', h3', h4']
  · unfold isAsciiWs
    have h1' : c ≠ ' ' := fun he => by rw [he, hsp] at h2; omega
    have h2' : c ≠ '\t' := fun he => by rw [he, htb] at h2; omega
    have h3' : c ≠ '\r' := fun he => by rw [he, hcr] at h2; omega
    have h4' : c ≠ '\n' := fun he => by rw [he, hnl] at h2; omega
    simp [h1', h2', h3', h4']
  · unfold isAsciiWs
    have h1' : c ≠ ' ' := fun he => by rw [he, hsp] at h3; omega
    have h2' : c ≠ '\t' := fun he => by rw [he, htb] at h3; omega
    have h3' : c ≠ '\r' := fun he => by rw [he, hcr] at h3; omega
    have h4' : c ≠ '\n' := fun he => by rw [he, hnl] at h3; omega
    simp [h1', h2', h3', h4']
  · decide
  · decide
  · decide

theorem isProjectChar_not_isPathSep (c : Char) (h : isProjectChar c = true) :
    isPathSep c = false := by
  have hdisj := isProjectChar_bounds c h
  have hsl : '/'.toNat = 47 := rfl
  have hbs : '\\'.toNat = 92 := rfl
  rcases hdisj with h1 | h2 | h3 | rfl | rfl | rfl
  · unfold isPathSep
    have h1' : c ≠ '/' := fun he => by rw [he, hsl] at h1; omega
    have h2' : c ≠ '\\' := fun he => by rw [he, hbs] at h1; omega
    simp [h1', h2']
  · unfold isPathSep
    have h1' : c ≠ '/' := fun he => by rw [he, hsl] at h2; omega
    have h2' : c ≠ '\\' := fun he => by rw [he, hbs] at h2; omega
    simp [h1', h2']
  · unfold isPathSep
    have h1' : c ≠ '/' := fun he => by rw [he, hsl] at h3; omega
    have h2' : c ≠ '\\' := fun he => by rw [he, hbs] at h3; omega
    simp [h1', h2']
  · decide
  · decide
  · decide

theorem isProjectChar_not_qf (c : Char) (h : isProjectChar c = true) :
    c ≠ '?' ∧ c ≠ '#' := by
  have hdisj := isProjectChar_bounds c h
  have hq : '?'.toNat = 63 := rfl
  have hh : '#'.toNat = 35 := rfl
  rcases hdisj with h1 | h2 | h3 | rfl | rfl | rfl
  · exact ⟨fun he => by rw [he, hq] at h1; omega, fun he => by rw [he, hh] at h1; omega⟩
  · exact ⟨fun he => by rw [he, hq] at h2; omega, fun he => by rw [he, hh] at h2; omega⟩
  · exact ⟨fun he => by rw [he, hq] at h3; omega, fun he => by rw [he, hh] at h3; omega⟩
  · decide
  · decide
  · decide

theorem isProjectChar_not_colon_at (c : Char) (h : isProjectChar c = true) :
    c ≠ ':' ∧ c ≠ '@' := by
  have hdisj := isProjectChar_bounds c h
  have hc : ':'.toNat = 58 := rfl
  have ha : '@'.toNat = 64 := rfl
  rcases hdisj with h1 | h2 | h3 | rfl | rfl | rfl
  · exact ⟨fun he => by rw [he, hc] at h1; omega, fun he => by rw [he, ha] at h1; omega⟩
  · exact ⟨fun he => by rw [he, hc] at h2; omega, fun he => by rw [he, ha] at h2; omega⟩
  · exact ⟨fun he => by rw [he, hc] at h3; omega, fun he => by rw [he, ha] at h3; omega⟩
  · decide
  · decide
  · decide

theorem isProjectChar_visible (c : Char) (h : isProjectChar c = true) :
    (!c.isWhitespace && decide (32 ≤ c.toNat) && decide (c.toNat ≠ 127)) = true := by
  have hdisj := isProjectChar_bounds c h
  have hsp : ' '.toNat = 32 := rfl
  have htb : '\t'.toNat = 9 := rfl
  have hcr : '\r'.toNat = 13 := rfl
  have hnl : '\n'.toNat = 10 := rfl
  rcases hdisj with h1 | h2 | h3 | rfl | rfl | rfl
  · have hws : c.isWhitespace = false := by
      unfold Char.isWhitespace
      have h1' : c ≠ ' ' := fun he => by rw [he, hsp] at h1; omega
      have h2' : c ≠ '\t' := fun he => by rw [he, htb] at h1; omega
      have h3' : c ≠ '\r' := fun he => by rw [he, hcr] at h1; omega
      have h4' : c ≠ '\n' := fun he => by rw [he, hnl] at h1; omega
      simp [h1', h2', h3', h4']
    simp [hws]; omega
  · have hws : c.isWhitespace = false := by
      unfold Char.isWhitespace
      have h1' : c ≠ ' ' := fun he => by rw [he, hsp] at h2; omega
      have h2' : c ≠ '\t' := fun he => by rw [he, htb] at h2; omega
      have h3' : c ≠ '\r' := fun he => by rw [he, hcr] at h2; omega
      have h4' : c ≠ '\n' := fun he => by rw [he, hnl] at h2; omega
      simp [h1', h2', h3', h4']
    simp [hws]; omega
  · have hws : c.isWhitespace = false := by
      unfold Char.isWhitespace
      have h1' : c ≠ ' ' := fun he => by rw [he, hsp] at h3; omega
      have h2' : c ≠ '\t' := fun he => by rw [he, htb] at h3; omega
      have h3' : c ≠ '\r' := fun he => by rw [he, hcr] at h3; omega
      have h4' : c ≠ '\n' := fun he => by rw [he, hnl] at h3; omega
      simp [h1', h2', h3', h4']
    simp [hws]; omega
  · decide
  · decide
  · decide

theorem sanitizeProjectName_safe (raw : String) : SafeJsonString (sanitizeProjectName raw) := by
  unfold sanitizeProjectName
  dsimp only
  split
  · decide
  · intro c hc
    rw [String.toList_ofList, List.mem_map] at hc
    rcases hc with ⟨x, _, rfl⟩
    by_cases hx : isProjectChar x = true
    · simp only [hx, ↓reduceIte]
      exact isProjectChar_safe x hx
    · simp only [hx, Bool.false_eq_true, ↓reduceIte]
      decide

theorem sanitizeProjectName_idempotent (raw : String) :
    sanitizeProjectName (sanitizeProjectName raw) = sanitizeProjectName raw := by
  let cleaned := String.ofList ((raw.toList.take 128).map fun c =>
    if isProjectChar c = true then c else '_')
  have hdef : sanitizeProjectName raw =
      if (cleaned.isEmpty || cleaned == "." || cleaned == "..") = true then "unknown" else cleaned := rfl
  rw [hdef]
  by_cases hbad : (cleaned.isEmpty || cleaned == "." || cleaned == "..") = true
  · simp only [hbad, ↓reduceIte]
    decide
  · have hfalse : (cleaned.isEmpty || cleaned == "." || cleaned == "..") = false :=
      Bool.eq_false_iff.mpr hbad
    simp only [hfalse, Bool.false_eq_true, ↓reduceIte]
    have hlen : cleaned.toList.length ≤ 128 := by
      simp [cleaned]
      omega
    have htake : cleaned.toList.take 128 = cleaned.toList := List.take_of_length_le hlen
    have hall : ∀ c ∈ cleaned.toList, isProjectChar c = true := by
      intro c hc
      simp only [cleaned, String.toList_ofList, List.mem_map] at hc
      rcases hc with ⟨x, _, rfl⟩
      by_cases hx : isProjectChar x = true
      · simp [hx]
      · simp only [hx, Bool.false_eq_true, ↓reduceIte]; decide
    have hmap : (cleaned.toList.map fun c =>
        if isProjectChar c = true then c else '_') =
        cleaned.toList := by
      rw [List.map_congr_left (g := id) (fun c hc => by simp [hall c hc])]
      exact List.map_id cleaned.toList
    unfold sanitizeProjectName
    dsimp only
    rw [htake, hmap, String.ofList_toList]
    simp only [hfalse, Bool.false_eq_true, ↓reduceIte]

theorem isValidProjectName_sanitizeProjectName (raw : String) :
    isValidProjectName (sanitizeProjectName raw) = true := by
  let cleaned := String.ofList ((raw.toList.take 128).map fun c =>
    if isProjectChar c = true then c else '_')
  have hdef : sanitizeProjectName raw =
      if (cleaned.isEmpty || cleaned == "." || cleaned == "..") = true then "unknown" else cleaned := rfl
  rw [hdef]
  by_cases hbad : (cleaned.isEmpty || cleaned == "." || cleaned == "..") = true
  · simp only [hbad, ↓reduceIte]
    decide
  · have hfalse : (cleaned.isEmpty || cleaned == "." || cleaned == "..") = false :=
      Bool.eq_false_iff.mpr hbad
    simp only [hfalse, Bool.false_eq_true, ↓reduceIte]
    simp only [Bool.or_eq_false_iff] at hfalse
    obtain ⟨⟨hne, hnd1⟩, hnd2⟩ := hfalse
    have hlen : cleaned.toList.length ≤ 128 := by
      simp [cleaned]
      omega
    have hall : cleaned.toList.all isProjectChar = true := by
      rw [List.all_eq_true]
      intro c hc
      simp only [cleaned, String.toList_ofList, List.mem_map] at hc
      rcases hc with ⟨x, _, rfl⟩
      by_cases hx : isProjectChar x = true
      · simp [hx]
      · simp only [hx, Bool.false_eq_true, ↓reduceIte]; decide
    unfold isValidProjectName
    simp [hne, bne, hnd1, hnd2, hlen, hall]

theorem isValidProjectName_safe {s : String} (h : isValidProjectName s = true) :
    SafeJsonString s ∧ sanitizeProjectName s = s := by
  unfold isValidProjectName at h
  simp only [Bool.and_eq_true, Bool.not_eq_true', bne_iff_ne, decide_eq_true_eq,
    List.all_eq_true] at h
  obtain ⟨⟨⟨⟨hne, hnd1⟩, hnd2⟩, hlen⟩, hall⟩ := h
  refine ⟨?_, ?_⟩
  · intro c hc
    exact isProjectChar_safe c (hall c hc)
  · have htake : s.toList.take 128 = s.toList := List.take_of_length_le hlen
    have hmap : (s.toList.map fun c =>
        if isProjectChar c = true then c else '_') =
        s.toList := by
      rw [List.map_congr_left (g := id) (fun c hc => by simp [hall c hc])]
      exact List.map_id s.toList
    have hbad : (s.isEmpty || s == "." || s == "..") = false := by
      have h1 : (s == ".") = false := beq_false_of_ne hnd1
      have h2 : (s == "..") = false := beq_false_of_ne hnd2
      simp [hne, h1, h2]
    unfold sanitizeProjectName
    dsimp only
    rw [htake, hmap, String.ofList_toList]
    simp [hbad]

theorem isValidProjectName_ne_nil {s : String} (h : isValidProjectName s = true) :
    s.toList ≠ [] := by
  intro hnil
  unfold isValidProjectName at h
  have hempty : s.isEmpty = true := by
    have hs : s = "" := String.ext_iff.mpr hnil
    rw [hs]
    rfl
  simp [hempty] at h

theorem isValidProjectName_all_projectChar {s : String} (h : isValidProjectName s = true) :
    ∀ c ∈ s.toList, isProjectChar c = true := by
  unfold isValidProjectName at h
  simp only [Bool.and_eq_true, List.all_eq_true] at h
  exact h.2

theorem sanitizeProjectCandidate_eq_sanitizeProjectName {raw name : String}
    (h : sanitizeProjectCandidate raw = some name) :
    name = sanitizeProjectName raw := by
  unfold sanitizeProjectCandidate at h
  split at h
  · cases h
  · dsimp only at h
    split at h
    · cases h
    · rename_i hbad
      cases h
      have hfalse := Bool.eq_false_iff.mpr hbad
      unfold sanitizeProjectName
      dsimp only
      simp only [hfalse, Bool.false_eq_true, ↓reduceIte]

theorem sanitizeProjectCandidate_valid {raw name : String}
    (h : sanitizeProjectCandidate raw = some name) :
    isValidProjectName name = true ∧ SafeJsonString name ∧ sanitizeProjectName name = name := by
  have heq := sanitizeProjectCandidate_eq_sanitizeProjectName h
  subst heq
  exact ⟨isValidProjectName_sanitizeProjectName raw,
    sanitizeProjectName_safe raw,
    sanitizeProjectName_idempotent raw⟩

theorem sanitizeProjectCandidate_of_valid {s : String} (h : isValidProjectName s = true) :
    sanitizeProjectCandidate s = some s := by
  have hne := isValidProjectName_ne_nil h
  have hall := isValidProjectName_all_projectChar h
  have hvis : hasVisibleChar s = true := by
    unfold hasVisibleChar
    rw [List.any_eq_true]
    cases hl : s.toList with
    | nil => exact absurd hl hne
    | cons c cs =>
      have hcMem : c ∈ s.toList := by rw [hl]; exact List.mem_cons_self
      exact ⟨c, List.mem_cons_self, isProjectChar_visible c (hall c hcMem)⟩
  unfold isValidProjectName at h
  simp only [Bool.and_eq_true, Bool.not_eq_true', bne_iff_ne, decide_eq_true_eq,
    List.all_eq_true] at h
  obtain ⟨⟨⟨⟨hempty, hnd1⟩, hnd2⟩, hlen⟩, _⟩ := h
  have htake : s.toList.take 128 = s.toList := List.take_of_length_le hlen
  have hmap : (s.toList.map fun c => if isProjectChar c = true then c else '_') = s.toList := by
    rw [List.map_congr_left (g := id) (fun c hc => by simp [hall c hc])]
    exact List.map_id s.toList
  have hbad : (s.isEmpty || s == "." || s == "..") = false := by
    have h1 : (s == ".") = false := beq_false_of_ne hnd1
    have h2 : (s == "..") = false := beq_false_of_ne hnd2
    simp [hempty, h1, h2]
  unfold sanitizeProjectCandidate
  simp only [hvis, Bool.not_true, Bool.false_eq_true, ↓reduceIte]
  rw [htake, hmap, String.ofList_toList]
  simp [hbad]

theorem extractRepoFromGitCommonDir_valid {raw name : String}
    (h : extractRepoFromGitCommonDir raw = some name) :
    isValidProjectName name = true ∧ SafeJsonString name ∧ sanitizeProjectName name = name := by
  unfold extractRepoFromGitCommonDir at h
  split at h
  · split at h
    · dsimp only at h
      split at h
      · cases h
      · exact sanitizeProjectCandidate_valid h
    · cases h
  · cases h

theorem extractRepoFromNetworkPath_valid {path : List Char} {name : String}
    (h : extractRepoFromNetworkPath path = some name) :
    isValidProjectName name = true ∧ SafeJsonString name ∧ sanitizeProjectName name = name := by
  unfold extractRepoFromNetworkPath at h
  split at h
  · cases h
  · exact sanitizeProjectCandidate_valid h

theorem extractRepoFromLocalPath_valid {path : List Char} {name : String}
    (h : extractRepoFromLocalPath path = some name) :
    isValidProjectName name = true ∧ SafeJsonString name ∧ sanitizeProjectName name = name := by
  unfold extractRepoFromLocalPath at h
  dsimp only at h
  split at h
  · cases h
  · split at h
    · split at h
      · cases h
      · split at h
        · cases h
        · exact sanitizeProjectCandidate_valid h
    · split at h
      · cases h
      · exact sanitizeProjectCandidate_valid h

theorem extractRepoFromCleanedRemoteUrl_valid {cleaned : List Char} {name : String}
    (h : extractRepoFromCleanedRemoteUrl cleaned = some name) :
    isValidProjectName name = true ∧ SafeJsonString name ∧ sanitizeProjectName name = name := by
  unfold extractRepoFromCleanedRemoteUrl at h
  split at h
  · split at h
    · cases h
    · split at h
      · exact extractRepoFromLocalPath_valid h
      · exact extractRepoFromNetworkPath_valid h
  · split at h
    · cases h
    · split at h
      · exact extractRepoFromLocalPath_valid h
      · dsimp only at h
        split at h
        · split at h
          · exact extractRepoFromNetworkPath_valid h
          · cases h
        · split at h
          · exact extractRepoFromLocalPath_valid h
          · cases h

theorem extractRepoFromRemoteUrl_valid {raw name : String}
    (h : extractRepoFromRemoteUrl raw = some name) :
    isValidProjectName name = true ∧ SafeJsonString name ∧ sanitizeProjectName name = name :=
  extractRepoFromCleanedRemoteUrl_valid h

theorem deriveDefaultProjectName_valid (gitCommonDir? remoteUrl? cwdBase? : Option String) :
    isValidProjectName (deriveDefaultProjectName gitCommonDir? remoteUrl? cwdBase?) = true := by
  unfold deriveDefaultProjectName
  cases gitCommonDir? with
  | none => exact isValidProjectName_sanitizeProjectName _
  | some commonDir =>
    dsimp only
    split
    · cases h : extractRepoFromGitCommonDir commonDir with
      | none => exact isValidProjectName_sanitizeProjectName _
      | some name => exact (extractRepoFromGitCommonDir_valid h).1
    · cases remoteUrl? with
      | none => exact isValidProjectName_sanitizeProjectName _
      | some url =>
        simp only [Option.bind_some]
        cases h : extractRepoFromRemoteUrl url with
        | none => exact isValidProjectName_sanitizeProjectName _
        | some name => exact (extractRepoFromRemoteUrl_valid h).1

theorem deriveDefaultProjectName_safe (gitCommonDir? remoteUrl? cwdBase? : Option String) :
    SafeJsonString (deriveDefaultProjectName gitCommonDir? remoteUrl? cwdBase?) :=
  (isValidProjectName_safe (deriveDefaultProjectName_valid gitCommonDir? remoteUrl? cwdBase?)).1

theorem deriveDefaultProjectName_idempotent (gitCommonDir? remoteUrl? cwdBase? : Option String) :
    sanitizeProjectName (deriveDefaultProjectName gitCommonDir? remoteUrl? cwdBase?) =
      deriveDefaultProjectName gitCommonDir? remoteUrl? cwdBase? :=
  (isValidProjectName_safe (deriveDefaultProjectName_valid gitCommonDir? remoteUrl? cwdBase?)).2

theorem dropWhile_append_of_all {α : Type} (p : α → Bool) (xs ys : List α)
    (h : ∀ x ∈ xs, p x = true) :
    (xs ++ ys).dropWhile p = ys.dropWhile p := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    simp only [List.cons_append, List.dropWhile_cons, h x List.mem_cons_self, ↓reduceIte]
    exact ih (fun y hy => h y (List.mem_cons_of_mem _ hy))

theorem dropWhile_append_of_head_false {α : Type} (p : α → Bool) (xs : List α) (c : α) (ys : List α)
    (hc : p c = false) :
    (xs ++ c :: ys).dropWhile p = xs.dropWhile p ++ c :: ys := by
  induction xs with
  | nil => simp [hc]
  | cons x rest ih =>
    simp only [List.cons_append, List.dropWhile_cons]
    cases hx : p x
    · simp
    · simp [ih]

theorem takeWhile_append_of_all {α : Type} (p : α → Bool) (xs ys : List α)
    (h : ∀ x ∈ xs, p x = true) :
    (xs ++ ys).takeWhile p = xs ++ ys.takeWhile p := by
  induction xs with
  | nil => rfl
  | cons x rest ih =>
    simp only [List.cons_append, List.takeWhile_cons, h x List.mem_cons_self, ↓reduceIte]
    exact congrArg (x :: ·) (ih (fun y hy => h y (List.mem_cons_of_mem _ hy)))

theorem dropWhile_eq_nil_imp {α : Type} (p : α → Bool) (xs : List α)
    (h : xs.dropWhile p = []) :
    ∀ x ∈ xs, p x = true := by
  induction xs with
  | nil => intro x hx; cases hx
  | cons a as ih =>
    simp only [List.dropWhile_cons] at h
    cases ha : p a with
    | true =>
      simp only [ha, ↓reduceIte] at h
      intro x hx
      rcases List.mem_cons.mp hx with rfl | hx'
      · exact ha
      · exact ih h x hx'
    | false =>
      simp [ha] at h

theorem dropWhile_append_of_nonempty {α : Type} (p : α → Bool) (xs ys : List α)
    (hne : xs.dropWhile p ≠ []) :
    (xs ++ ys).dropWhile p = xs.dropWhile p ++ ys := by
  induction xs with
  | nil => simp at hne
  | cons a as ih =>
    simp only [List.cons_append, List.dropWhile_cons] at hne ⊢
    cases ha : p a with
    | true =>
      simp only [ha, ↓reduceIte] at hne ⊢
      exact ih hne
    | false =>
      simp

theorem trimAsciiWsChars_wrap_ws (leadWs cs trailWs : List Char)
    (hlead : ∀ c ∈ leadWs, isAsciiWs c = true)
    (htrail : ∀ c ∈ trailWs, isAsciiWs c = true) :
    trimAsciiWsChars (leadWs ++ cs ++ trailWs) = trimAsciiWsChars cs := by
  unfold trimAsciiWsChars
  rw [List.append_assoc, dropWhile_append_of_all isAsciiWs leadWs (cs ++ trailWs) hlead]
  cases hcs : cs.dropWhile isAsciiWs with
  | nil =>
    have hallCs := dropWhile_eq_nil_imp isAsciiWs cs hcs
    have hdropCs : (cs ++ trailWs).dropWhile isAsciiWs = [] := by
      rw [dropWhile_append_of_all isAsciiWs cs trailWs hallCs]
      simpa using dropWhile_append_of_all isAsciiWs trailWs [] htrail
    rw [hdropCs]
  | cons x rest =>
    have hne : cs.dropWhile isAsciiWs ≠ [] := by rw [hcs]; exact List.cons_ne_nil _ _
    rw [dropWhile_append_of_nonempty isAsciiWs cs trailWs hne, hcs, List.reverse_append,
      dropWhile_append_of_all isAsciiWs trailWs.reverse (x :: rest).reverse
        (fun c hc => htrail c (List.mem_reverse.mp hc))]

theorem gitCommonDirEndsWithDotGit_wrap_ws (leadWs raw trailWs : String)
    (hlead : ∀ c ∈ leadWs.toList, isAsciiWs c = true)
    (htrail : ∀ c ∈ trailWs.toList, isAsciiWs c = true) :
    gitCommonDirEndsWithDotGit (leadWs ++ raw ++ trailWs) = gitCommonDirEndsWithDotGit raw := by
  unfold gitCommonDirEndsWithDotGit
  have hto : (leadWs ++ raw ++ trailWs).toList = leadWs.toList ++ raw.toList ++ trailWs.toList := by
    simp [String.toList_append]
  rw [hto, trimAsciiWsChars_wrap_ws leadWs.toList raw.toList trailWs.toList hlead htrail]

theorem extractRepoFromGitCommonDir_wrap_ws (leadWs raw trailWs : String)
    (hlead : ∀ c ∈ leadWs.toList, isAsciiWs c = true)
    (htrail : ∀ c ∈ trailWs.toList, isAsciiWs c = true) :
    extractRepoFromGitCommonDir (leadWs ++ raw ++ trailWs) = extractRepoFromGitCommonDir raw := by
  unfold extractRepoFromGitCommonDir
  have hto : (leadWs ++ raw ++ trailWs).toList = leadWs.toList ++ raw.toList ++ trailWs.toList := by
    simp [String.toList_append]
  rw [hto, trimAsciiWsChars_wrap_ws leadWs.toList raw.toList trailWs.toList hlead htrail]

theorem extractRepoFromRemoteUrl_wrap_ws (leadWs raw trailWs : String)
    (hlead : ∀ c ∈ leadWs.toList, isAsciiWs c = true)
    (htrail : ∀ c ∈ trailWs.toList, isAsciiWs c = true) :
    extractRepoFromRemoteUrl (leadWs ++ raw ++ trailWs) = extractRepoFromRemoteUrl raw := by
  unfold extractRepoFromRemoteUrl
  have hto : (leadWs ++ raw ++ trailWs).toList = leadWs.toList ++ raw.toList ++ trailWs.toList := by
    simp [String.toList_append]
  rw [hto, trimAsciiWsChars_wrap_ws leadWs.toList raw.toList trailWs.toList hlead htrail]

theorem isPathSep_not_isAsciiWs (c : Char) (h : isPathSep c = true) :
    isAsciiWs c = false := by
  unfold isPathSep at h
  simp only [Bool.or_eq_true, beq_iff_eq] at h
  rcases h with rfl | rfl <;> decide

theorem trimAsciiWsChars_nonBare_shape (prefixCs repoCs trailingSeps trailingWs : List Char)
    (hseps : ∀ c ∈ trailingSeps, isPathSep c = true)
    (hws : ∀ c ∈ trailingWs, isAsciiWs c = true) :
    (stripTrailingPathSeps
      (trimAsciiWsChars
        (prefixCs ++ '/' :: repoCs ++ ['/', '.', 'g', 'i', 't'] ++ trailingSeps ++ trailingWs))).reverse =
      't' :: 'i' :: 'g' :: '.' :: '/' :: (repoCs.reverse ++ '/' :: (prefixCs.dropWhile isAsciiWs).reverse) := by
  have hdropLead :
      (prefixCs ++ '/' :: repoCs ++ ['/', '.', 'g', 'i', 't'] ++ trailingSeps ++ trailingWs).dropWhile isAsciiWs =
        prefixCs.dropWhile isAsciiWs ++ '/' :: (repoCs ++ ['/', '.', 'g', 'i', 't'] ++ trailingSeps ++ trailingWs) := by
    have hassoc :
        prefixCs ++ '/' :: repoCs ++ ['/', '.', 'g', 'i', 't'] ++ trailingSeps ++ trailingWs =
          prefixCs ++ '/' :: (repoCs ++ ['/', '.', 'g', 'i', 't'] ++ trailingSeps ++ trailingWs) := by
      simp [List.append_assoc]
    rw [hassoc]
    exact dropWhile_append_of_head_false isAsciiWs prefixCs '/' _ rfl
  have hrevWs : ∀ c ∈ trailingWs.reverse, isAsciiWs c = true :=
    fun c hc => hws c (List.mem_reverse.mp hc)
  have hrevSeps : ∀ c ∈ trailingSeps.reverse, isPathSep c = true :=
    fun c hc => hseps c (List.mem_reverse.mp hc)
  have htrim :
      (trimAsciiWsChars
        (prefixCs ++ '/' :: repoCs ++ ['/', '.', 'g', 'i', 't'] ++ trailingSeps ++ trailingWs)).reverse =
        trailingSeps.reverse ++ 't' :: 'i' :: 'g' :: '.' :: '/' :: (repoCs.reverse ++ '/' :: (prefixCs.dropWhile isAsciiWs).reverse) := by
    unfold trimAsciiWsChars
    rw [hdropLead, List.reverse_reverse]
    have hrev :
        (prefixCs.dropWhile isAsciiWs ++ '/' :: (repoCs ++ ['/', '.', 'g', 'i', 't'] ++ trailingSeps ++ trailingWs)).reverse =
          trailingWs.reverse ++ (trailingSeps.reverse ++ 't' :: 'i' :: 'g' :: '.' :: '/' :: (repoCs.reverse ++ '/' :: (prefixCs.dropWhile isAsciiWs).reverse)) := by
      simp [List.reverse_append, List.append_assoc]
    rw [hrev, dropWhile_append_of_all isAsciiWs trailingWs.reverse _ hrevWs]
    cases hts : trailingSeps.reverse with
    | nil => rfl
    | cons s ss =>
      have hs : isAsciiWs s = false :=
        isPathSep_not_isAsciiWs s (hrevSeps s (by rw [hts]; exact List.mem_cons_self))
      simp [hs]
  unfold stripTrailingPathSeps
  rw [List.reverse_reverse, htrim, dropWhile_append_of_all isPathSep trailingSeps.reverse _ hrevSeps]
  rfl

theorem gitCommonDirEndsWithDotGit_nonBare_with_trailing
    (prefixPath repo trailingSeps trailingWs : String)
    (hseps : ∀ c ∈ trailingSeps.toList, isPathSep c = true)
    (hws : ∀ c ∈ trailingWs.toList, isAsciiWs c = true) :
    gitCommonDirEndsWithDotGit
      (prefixPath ++ "/" ++ repo ++ "/.git" ++ trailingSeps ++ trailingWs) = true := by
  unfold gitCommonDirEndsWithDotGit
  have hto :
      (prefixPath ++ "/" ++ repo ++ "/.git" ++ trailingSeps ++ trailingWs).toList =
        prefixPath.toList ++ '/' :: repo.toList ++ ['/', '.', 'g', 'i', 't'] ++ trailingSeps.toList ++ trailingWs.toList := by
    simp [String.toList_append, List.append_assoc]
  rw [hto, trimAsciiWsChars_nonBare_shape _ _ _ _ hseps hws]
  rfl

theorem extractRepoFromGitCommonDir_nonBare_with_trailing
    (prefixPath repo trailingSeps trailingWs : String)
    (hvalid : isValidProjectName repo = true)
    (hseps : ∀ c ∈ trailingSeps.toList, isPathSep c = true)
    (hws : ∀ c ∈ trailingWs.toList, isAsciiWs c = true) :
    extractRepoFromGitCommonDir
      (prefixPath ++ "/" ++ repo ++ "/.git" ++ trailingSeps ++ trailingWs) = some repo := by
  have hne := isValidProjectName_ne_nil hvalid
  have hall := isValidProjectName_all_projectChar hvalid
  have hnoSep : ∀ c ∈ repo.toList.reverse, isPathSep c = false :=
    fun c hc => isProjectChar_not_isPathSep c (hall c (List.mem_reverse.mp hc))
  have hnotSepTrue : ∀ c ∈ repo.toList.reverse, (!isPathSep c) = true :=
    fun c hc => by simp [hnoSep c hc]
  have hrevNe : repo.toList.reverse ≠ [] := by
    intro h
    exact hne (by simpa using congrArg List.reverse h)
  unfold extractRepoFromGitCommonDir
  have hto :
      (prefixPath ++ "/" ++ repo ++ "/.git" ++ trailingSeps ++ trailingWs).toList =
        prefixPath.toList ++ '/' :: repo.toList ++ ['/', '.', 'g', 'i', 't'] ++ trailingSeps.toList ++ trailingWs.toList := by
    simp [String.toList_append, List.append_assoc]
  rw [hto, trimAsciiWsChars_nonBare_shape _ _ _ _ hseps hws]
  dsimp only
  have hsepSlash : isPathSep '/' = true := rfl
  simp only [hsepSlash, ↓reduceIte]
  have hdropParent :
      (repo.toList.reverse ++ '/' :: (prefixPath.toList.dropWhile isAsciiWs).reverse).dropWhile isPathSep =
        repo.toList.reverse ++ '/' :: (prefixPath.toList.dropWhile isAsciiWs).reverse := by
    cases hr : repo.toList.reverse with
    | nil => exact absurd hr hrevNe
    | cons c cs =>
      have hc : isPathSep c = false := hnoSep c (by rw [hr]; exact List.mem_cons_self)
      simp [hc]
  have htakeBase :
      (repo.toList.reverse ++ '/' :: (prefixPath.toList.dropWhile isAsciiWs).reverse).takeWhile (fun c => !isPathSep c) =
        repo.toList.reverse := by
    rw [takeWhile_append_of_all (fun c => !isPathSep c) repo.toList.reverse _ hnotSepTrue]
    have hstop : ('/' :: (prefixPath.toList.dropWhile isAsciiWs).reverse).takeWhile (fun c => !isPathSep c) = [] := rfl
    rw [hstop, List.append_nil]
  have hafterBase :
      (repo.toList.reverse ++ '/' :: (prefixPath.toList.dropWhile isAsciiWs).reverse).dropWhile (fun c => !isPathSep c) =
        '/' :: (prefixPath.toList.dropWhile isAsciiWs).reverse := by
    rw [dropWhile_append_of_all (fun c => !isPathSep c) repo.toList.reverse _ hnotSepTrue]
    rfl
  rw [hdropParent, htakeBase, hafterBase, List.reverse_reverse, String.ofList_toList]
  simp only [List.isEmpty_cons, Bool.false_and, Bool.false_eq_true, ↓reduceIte]
  exact sanitizeProjectCandidate_of_valid hvalid

theorem extractRepoFromGitCommonDir_nonBare (prefixPath repo : String)
    (hvalid : isValidProjectName repo = true) :
    extractRepoFromGitCommonDir (prefixPath ++ "/" ++ repo ++ "/.git") = some repo := by
  simpa using extractRepoFromGitCommonDir_nonBare_with_trailing prefixPath repo "" "" hvalid
    (fun _ h => by cases h) (fun _ h => by cases h)

theorem extractRepoFromGitCommonDir_of_not_endsWithDotGit (raw : String)
    (h : gitCommonDirEndsWithDotGit raw = false) :
    extractRepoFromGitCommonDir raw = none := by
  unfold gitCommonDirEndsWithDotGit at h
  unfold extractRepoFromGitCommonDir
  split
  · rename_i sep _ heq
    rw [heq] at h
    have hsep : isPathSep sep = false := h
    simp [hsep]
  · rfl

theorem gitCommonDirEndsWithDotGit_of_extractRepoFromGitCommonDir {raw repo : String}
    (h : extractRepoFromGitCommonDir raw = some repo) :
    gitCommonDirEndsWithDotGit raw = true := by
  cases hb : gitCommonDirEndsWithDotGit raw with
  | true => rfl
  | false =>
    rw [extractRepoFromGitCommonDir_of_not_endsWithDotGit raw hb] at h
    cases h

theorem deriveDefaultProjectName_of_extractRepoFromGitCommonDir
    {commonDir repo : String} (remoteUrl? cwdBase? : Option String)
    (h : extractRepoFromGitCommonDir commonDir = some repo) :
    deriveDefaultProjectName (some commonDir) remoteUrl? cwdBase? = repo := by
  unfold deriveDefaultProjectName
  simp [gitCommonDirEndsWithDotGit_of_extractRepoFromGitCommonDir h, h]

theorem deriveDefaultProjectName_nonBare_with_trailing
    (prefixPath repo trailingSeps trailingWs : String)
    (remoteUrl? cwdBase? : Option String)
    (hvalid : isValidProjectName repo = true)
    (hseps : ∀ c ∈ trailingSeps.toList, isPathSep c = true)
    (hws : ∀ c ∈ trailingWs.toList, isAsciiWs c = true) :
    deriveDefaultProjectName
      (some (prefixPath ++ "/" ++ repo ++ "/.git" ++ trailingSeps ++ trailingWs))
      remoteUrl? cwdBase? = repo :=
  deriveDefaultProjectName_of_extractRepoFromGitCommonDir remoteUrl? cwdBase?
    (extractRepoFromGitCommonDir_nonBare_with_trailing prefixPath repo trailingSeps trailingWs
      hvalid hseps hws)

theorem deriveDefaultProjectName_nonBare (prefixPath repo : String)
    (remoteUrl? cwdBase? : Option String)
    (hvalid : isValidProjectName repo = true) :
    deriveDefaultProjectName (some (prefixPath ++ "/" ++ repo ++ "/.git")) remoteUrl? cwdBase? = repo :=
  deriveDefaultProjectName_of_extractRepoFromGitCommonDir remoteUrl? cwdBase?
    (extractRepoFromGitCommonDir_nonBare prefixPath repo hvalid)

theorem gitCommonDirEndsWithDotGit_nonDotGit_segment
    (prefixPath lastSeg trailingSeps trailingWs : String)
    (hne : lastSeg.toList ≠ [])
    (hnotDotGit : lastSeg ≠ ".git")
    (hnoSep : ∀ c ∈ lastSeg.toList, isPathSep c = false)
    (hlastNotWs : ∀ c ∈ lastSeg.toList.reverse.head?, isAsciiWs c = false)
    (hseps : ∀ c ∈ trailingSeps.toList, isPathSep c = true)
    (hws : ∀ c ∈ trailingWs.toList, isAsciiWs c = true) :
    gitCommonDirEndsWithDotGit
      (prefixPath ++ "/" ++ lastSeg ++ trailingSeps ++ trailingWs) = false := by
  have hwrap :
      gitCommonDirEndsWithDotGit (prefixPath ++ "/" ++ lastSeg ++ trailingSeps ++ trailingWs) =
        gitCommonDirEndsWithDotGit (prefixPath ++ "/" ++ lastSeg ++ trailingSeps) := by
    simpa using gitCommonDirEndsWithDotGit_wrap_ws ""
      (prefixPath ++ "/" ++ lastSeg ++ trailingSeps) trailingWs (fun _ h => by cases h) hws
  rw [hwrap]
  have hrevNe : lastSeg.toList.reverse ≠ [] := by
    intro h
    exact hne (by simpa using congrArg List.reverse h)
  have hdropLead :
      (prefixPath.toList ++ '/' :: (lastSeg.toList ++ trailingSeps.toList)).dropWhile isAsciiWs =
        prefixPath.toList.dropWhile isAsciiWs ++ '/' :: (lastSeg.toList ++ trailingSeps.toList) :=
    dropWhile_append_of_head_false isAsciiWs prefixPath.toList '/' _ rfl
  have hrevSeps : ∀ c ∈ trailingSeps.toList.reverse, isPathSep c = true :=
    fun c hc => hseps c (List.mem_reverse.mp hc)
  have hshape :
      (stripTrailingPathSeps
        (trimAsciiWsChars (prefixPath ++ "/" ++ lastSeg ++ trailingSeps).toList)).reverse =
        lastSeg.toList.reverse ++ '/' :: (prefixPath.toList.dropWhile isAsciiWs).reverse := by
    have hto :
        (prefixPath ++ "/" ++ lastSeg ++ trailingSeps).toList =
          prefixPath.toList ++ '/' :: (lastSeg.toList ++ trailingSeps.toList) := by
      simp [String.toList_append, List.append_assoc]
    rw [hto]
    unfold stripTrailingPathSeps trimAsciiWsChars
    rw [hdropLead, List.reverse_reverse, List.reverse_reverse]
    have hrevAll :
        (prefixPath.toList.dropWhile isAsciiWs ++ '/' :: (lastSeg.toList ++ trailingSeps.toList)).reverse =
          trailingSeps.toList.reverse ++ (lastSeg.toList.reverse ++ '/' :: (prefixPath.toList.dropWhile isAsciiWs).reverse) := by
      simp [List.reverse_append, List.append_assoc]
    rw [hrevAll]
    have hdropTrailWs :
        (trailingSeps.toList.reverse ++ (lastSeg.toList.reverse ++ '/' :: (prefixPath.toList.dropWhile isAsciiWs).reverse)).dropWhile isAsciiWs =
          trailingSeps.toList.reverse ++ (lastSeg.toList.reverse ++ '/' :: (prefixPath.toList.dropWhile isAsciiWs).reverse) := by
      cases hts : trailingSeps.toList.reverse with
      | nil =>
        cases hls : lastSeg.toList.reverse with
        | nil => exact absurd hls hrevNe
        | cons lastChar restRev =>
          have hlws : isAsciiWs lastChar = false := hlastNotWs lastChar (by rw [hls]; rfl)
          simp [hlws]
      | cons s ss =>
        have hs : isAsciiWs s = false :=
          isPathSep_not_isAsciiWs s (hrevSeps s (by rw [hts]; exact List.mem_cons_self))
        simp [hs]
    rw [hdropTrailWs, dropWhile_append_of_all isPathSep trailingSeps.toList.reverse _ hrevSeps]
    cases hls : lastSeg.toList.reverse with
    | nil => exact absurd hls hrevNe
    | cons lastChar restRev =>
      have hlsep : isPathSep lastChar = false :=
        hnoSep lastChar (List.mem_reverse.mp (by rw [hls]; exact List.mem_cons_self))
      simp [hlsep]
  unfold gitCommonDirEndsWithDotGit
  rw [hshape]
  split
  · rename_i sep tail heq
    cases hls : lastSeg.toList.reverse with
    | nil => exact absurd hls hrevNe
    | cons c1 r1 =>
      rw [hls, List.cons_append] at heq
      cases r1 with
      | nil =>
        simp only [List.nil_append] at heq
        have h2 := (List.cons.inj (List.cons.inj heq).2).1
        cases h2
      | cons c2 r2 =>
        rw [List.cons_append] at heq
        cases r2 with
        | nil =>
          simp only [List.nil_append] at heq
          have h3 := (List.cons.inj (List.cons.inj (List.cons.inj heq).2).2).1
          cases h3
        | cons c3 r3 =>
          rw [List.cons_append] at heq
          cases r3 with
          | nil =>
            simp only [List.nil_append] at heq
            have h4 := (List.cons.inj (List.cons.inj (List.cons.inj (List.cons.inj heq).2).2).2).1
            cases h4
          | cons c4 r4 =>
            rw [List.cons_append] at heq
            cases r4 with
            | nil =>
              exfalso
              have h1 : c1 = 't' := (List.cons.inj heq).1
              have h2 : c2 = 'i' := (List.cons.inj (List.cons.inj heq).2).1
              have h3 : c3 = 'g' := (List.cons.inj (List.cons.inj (List.cons.inj heq).2).2).1
              have h4 : c4 = '.' := (List.cons.inj (List.cons.inj (List.cons.inj (List.cons.inj heq).2).2).2).1
              subst h1 h2 h3 h4
              have hlist : lastSeg.toList = ['.', 'g', 'i', 't'] := by
                have hrevEq := congrArg List.reverse hls
                simpa using hrevEq
              exact hnotDotGit (String.ext_iff.mpr hlist)
            | cons c5 r5 =>
              rw [List.cons_append] at heq
              have h5 : c5 = sep := (List.cons.inj (List.cons.inj (List.cons.inj (List.cons.inj (List.cons.inj heq).2).2).2).2).1
              subst h5
              exact hnoSep c5 (List.mem_reverse.mp (by rw [hls]; simp))
  · rfl

theorem extractRepoFromGitCommonDir_nonDotGit_segment
    (prefixPath lastSeg trailingSeps trailingWs : String)
    (hne : lastSeg.toList ≠ [])
    (hnotDotGit : lastSeg ≠ ".git")
    (hnoSep : ∀ c ∈ lastSeg.toList, isPathSep c = false)
    (hlastNotWs : ∀ c ∈ lastSeg.toList.reverse.head?, isAsciiWs c = false)
    (hseps : ∀ c ∈ trailingSeps.toList, isPathSep c = true)
    (hws : ∀ c ∈ trailingWs.toList, isAsciiWs c = true) :
    extractRepoFromGitCommonDir
      (prefixPath ++ "/" ++ lastSeg ++ trailingSeps ++ trailingWs) = none :=
  extractRepoFromGitCommonDir_of_not_endsWithDotGit _
    (gitCommonDirEndsWithDotGit_nonDotGit_segment prefixPath lastSeg trailingSeps trailingWs
      hne hnotDotGit hnoSep hlastNotWs hseps hws)

theorem gitCommonDirEndsWithDotGit_bare (prefixPath bareName : String)
    (hne : bareName.toList ≠ [])
    (hnoSep : ∀ c ∈ bareName.toList, isPathSep c = false) :
    gitCommonDirEndsWithDotGit (prefixPath ++ "/" ++ bareName ++ ".git") = false := by
  have hassoc : prefixPath ++ "/" ++ bareName ++ ".git" =
      prefixPath ++ "/" ++ (bareName ++ ".git") ++ "" ++ "" := by
    simp [String.append_assoc]
  rw [hassoc]
  refine gitCommonDirEndsWithDotGit_nonDotGit_segment prefixPath (bareName ++ ".git") "" "" ?_ ?_ ?_ ?_
    (fun _ h => by cases h) (fun _ h => by cases h)
  · intro hnil
    rw [String.toList_append, List.append_eq_nil_iff] at hnil
    exact hne hnil.1
  · intro heq
    have hlen := congrArg (fun s => s.toList.length) heq
    cases hl : bareName.toList with
    | nil => exact absurd hl hne
    | cons _ _ =>
      have hdg : ".git".toList.length = 4 := rfl
      simp only [String.toList_append, hl, List.length_append, List.length_cons, hdg] at hlen
      omega
  · intro c hc
    rw [String.toList_append, List.mem_append] at hc
    rcases hc with h1 | h2
    · exact hnoSep c h1
    · have hd : ∀ x ∈ ".git".toList, isPathSep x = false := by decide
      exact hd c h2
  · intro c hc
    have hrev : (bareName ++ ".git").toList.reverse = 't' :: 'i' :: 'g' :: '.' :: bareName.toList.reverse := by
      simp [String.toList_append, List.reverse_append]
    rw [hrev] at hc
    simp only [List.head?_cons, Option.mem_def, Option.some.injEq] at hc
    subst hc
    rfl

theorem extractRepoFromGitCommonDir_bare (prefixPath bareName : String)
    (hne : bareName.toList ≠ [])
    (hnoSep : ∀ c ∈ bareName.toList, isPathSep c = false) :
    extractRepoFromGitCommonDir (prefixPath ++ "/" ++ bareName ++ ".git") = none :=
  extractRepoFromGitCommonDir_of_not_endsWithDotGit _
    (gitCommonDirEndsWithDotGit_bare prefixPath bareName hne hnoSep)

theorem splitNonEmptyOn_append_sep (pred : Char → Bool) (acc xs ys : List Char) (sep : Char)
    (hsep : pred sep = true) :
    splitNonEmptyOn pred acc (xs ++ sep :: ys) =
      splitNonEmptyOn pred acc xs ++ splitNonEmptyOn pred [] ys := by
  induction xs generalizing acc with
  | nil =>
    simp only [List.nil_append, splitNonEmptyOn, hsep, ↓reduceIte]
    cases acc <;> rfl
  | cons c rest ih =>
    simp only [List.cons_append, splitNonEmptyOn]
    cases hc : pred c with
    | true =>
      cases acc with
      | nil => simp [ih []]
      | cons a as => simp [ih []]
    | false =>
      exact ih (c :: acc)

theorem splitNonEmptyOn_of_no_pred (pred : Char → Bool) (acc xs : List Char)
    (h : ∀ c ∈ xs, pred c = false) :
    splitNonEmptyOn pred acc xs =
      if (acc.reverse ++ xs).isEmpty then [] else [acc.reverse ++ xs] := by
  induction xs generalizing acc with
  | nil =>
    simp only [splitNonEmptyOn, List.append_nil]
    cases acc with
    | nil => rfl
    | cons a as =>
      simp
  | cons c rest ih =>
    have hc := h c List.mem_cons_self
    simp only [splitNonEmptyOn, hc, Bool.false_eq_true, ↓reduceIte]
    have hrest := ih (c :: acc) (fun x hx => h x (List.mem_cons_of_mem _ hx))
    simpa [List.reverse_cons, List.append_assoc] using hrest

theorem splitNonEmptyOn_of_all_pred (pred : Char → Bool) (xs : List Char)
    (h : ∀ c ∈ xs, pred c = true) :
    splitNonEmptyOn pred [] xs = [] := by
  induction xs with
  | nil => rfl
  | cons c rest ih =>
    have hc := h c List.mem_cons_self
    simp only [splitNonEmptyOn, hc, ↓reduceIte, List.isEmpty_nil]
    exact ih (fun x hx => h x (List.mem_cons_of_mem _ hx))

theorem stripDotGitSuffixChars_append_dotGit (cs : List Char) :
    stripDotGitSuffixChars (cs ++ ['.', 'g', 'i', 't']) = cs := by
  unfold stripDotGitSuffixChars
  simp [List.reverse_append]

theorem stripDotGitSuffixChars_of_not_endsWithDotGit (cs : List Char)
    (h : endsWithDotGitChars cs = false) :
    stripDotGitSuffixChars cs = cs := by
  unfold endsWithDotGitChars at h
  unfold stripDotGitSuffixChars
  split
  · rename_i restRev heq
    rw [heq] at h
    cases h
  · rfl

theorem trimAsciiWsChars_of_no_ws (cs : List Char)
    (h : ∀ c ∈ cs, isAsciiWs c = false) :
    trimAsciiWsChars cs = cs := by
  unfold trimAsciiWsChars
  have h1 : cs.dropWhile isAsciiWs = cs := by
    cases cs with
    | nil => rfl
    | cons c rest =>
      simp [h c List.mem_cons_self]
  rw [h1]
  have h2 : cs.reverse.dropWhile isAsciiWs = cs.reverse := by
    cases hr : cs.reverse with
    | nil => rfl
    | cons c rest =>
      have hc : c ∈ cs := List.mem_reverse.mp (by rw [hr]; exact List.mem_cons_self)
      simp [h c hc]
  rw [h2, List.reverse_reverse]

theorem stripQueryAndFragment_append (base qf : List Char)
    (hbase : ∀ c ∈ base, c ≠ '?' ∧ c ≠ '#')
    (hqf : qf = [] ∨ qf.head? = some '?' ∨ qf.head? = some '#') :
    stripQueryAndFragment (base ++ qf) = base := by
  unfold stripQueryAndFragment
  have hall : ∀ c ∈ base, (c != '?' && c != '#') = true := by
    intro c hc
    obtain ⟨h1, h2⟩ := hbase c hc
    simp [h1, h2]
  rw [takeWhile_append_of_all _ base qf hall]
  rcases hqf with rfl | hq | hh
  · simp
  · cases qf with
    | nil => cases hq
    | cons c cs =>
      cases hq
      simp
  · cases qf with
    | nil => cases hh
    | cons c cs =>
      cases hh
      simp

theorem cleanRemoteUrl_append_qf (baseStr queryFrag : String)
    (hbaseNe : baseStr.toList ≠ [])
    (hbaseNoWs : ∀ c ∈ baseStr.toList, isAsciiWs c = false)
    (hbaseNoQf : ∀ c ∈ baseStr.toList, c ≠ '?' ∧ c ≠ '#')
    (hqf : queryFrag.toList = [] ∨ queryFrag.toList.head? = some '?' ∨ queryFrag.toList.head? = some '#') :
    trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars (baseStr ++ queryFrag).toList)) =
      baseStr.toList := by
  rw [String.toList_append]
  have hlead : (baseStr.toList ++ queryFrag.toList).dropWhile isAsciiWs = baseStr.toList ++ queryFrag.toList := by
    cases hb : baseStr.toList with
    | nil => exact absurd hb hbaseNe
    | cons c cs =>
      have hc := hbaseNoWs c (by rw [hb]; exact List.mem_cons_self)
      simp [hc]
  have htrimOuter :
      stripQueryAndFragment (trimAsciiWsChars (baseStr.toList ++ queryFrag.toList)) = baseStr.toList := by
    unfold trimAsciiWsChars
    rw [hlead]
    have hqfTrim :
        ((baseStr.toList ++ queryFrag.toList).reverse.dropWhile isAsciiWs).reverse =
          baseStr.toList ++ (queryFrag.toList.reverse.dropWhile isAsciiWs).reverse := by
      cases hrevB : baseStr.toList.reverse with
      | nil =>
        exact absurd (by simpa using congrArg List.reverse hrevB) hbaseNe
      | cons lastB restB =>
        have hlast : isAsciiWs lastB = false :=
          hbaseNoWs lastB (List.mem_reverse.mp (by rw [hrevB]; exact List.mem_cons_self))
        rw [List.reverse_append, hrevB,
          dropWhile_append_of_head_false isAsciiWs queryFrag.toList.reverse lastB restB hlast,
          List.reverse_append, ← hrevB, List.reverse_reverse]
    rw [hqfTrim]
    have hqf' :
        (queryFrag.toList.reverse.dropWhile isAsciiWs).reverse = [] ∨
        (queryFrag.toList.reverse.dropWhile isAsciiWs).reverse.head? = some '?' ∨
        (queryFrag.toList.reverse.dropWhile isAsciiWs).reverse.head? = some '#' := by
      rcases hqf with hnil | hq | hh
      · left; simp [hnil]
      · right; left
        cases hql : queryFrag.toList with
        | nil => rw [hql] at hq; cases hq
        | cons c cs =>
          rw [hql] at hq; cases hq
          have hdrop :
              (cs.reverse ++ ['?']).dropWhile isAsciiWs =
                cs.reverse.dropWhile isAsciiWs ++ ['?'] :=
            dropWhile_append_of_head_false isAsciiWs cs.reverse '?' [] rfl
          simp [hdrop]
      · right; right
        cases hql : queryFrag.toList with
        | nil => rw [hql] at hh; cases hh
        | cons c cs =>
          rw [hql] at hh; cases hh
          have hdrop :
              (cs.reverse ++ ['#']).dropWhile isAsciiWs =
                cs.reverse.dropWhile isAsciiWs ++ ['#'] :=
            dropWhile_append_of_head_false isAsciiWs cs.reverse '#' [] rfl
          simp [hdrop]
    exact stripQueryAndFragment_append baseStr.toList _ hbaseNoQf hqf'
  rw [htrimOuter]
  exact trimAsciiWsChars_of_no_ws baseStr.toList hbaseNoWs

theorem cleanRemoteUrl_exact (s : String)
    (hnoWs : ∀ c ∈ s.toList, isAsciiWs c = false)
    (hnoQf : ∀ c ∈ s.toList, c ≠ '?' ∧ c ≠ '#') :
    trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars s.toList)) = s.toList := by
  rw [trimAsciiWsChars_of_no_ws s.toList hnoWs]
  have hsq : stripQueryAndFragment s.toList = s.toList := by
    simpa using stripQueryAndFragment_append s.toList [] hnoQf (Or.inl rfl)
  rw [hsq, trimAsciiWsChars_of_no_ws s.toList hnoWs]

theorem scheme_no_ws (scheme : String)
    (hne : scheme.toList ≠ [])
    (hstart : ∀ c ∈ scheme.toList.head?, isSchemeStartChar c = true)
    (htail : ∀ c ∈ scheme.toList.tail, isSchemeChar c = true) :
    ∀ c ∈ scheme.toList, isAsciiWs c = false := by
  cases hs : scheme.toList with
  | nil => exact absurd hs hne
  | cons c cs =>
    intro x hx
    rcases List.mem_cons.mp hx with rfl | hxTail
    · exact isProjectChar_not_isAsciiWs x (by
        have hst := hstart x (by rw [hs]; rfl)
        unfold isSchemeStartChar at hst; unfold isProjectChar Char.isAlphanum; simp [hst])
    · have hch := htail x (by rw [hs]; exact hxTail)
      unfold isSchemeChar at hch
      simp only [Bool.or_eq_true, beq_iff_eq] at hch
      rcases hch with (((hal | hplus) | hdash) | hdot)
      · exact isProjectChar_not_isAsciiWs x (by unfold isProjectChar; simp [hal])
      · subst hplus; decide
      · subst hdash; decide
      · subst hdot; decide

theorem scheme_no_qf (scheme : String)
    (hne : scheme.toList ≠ [])
    (hstart : ∀ c ∈ scheme.toList.head?, isSchemeStartChar c = true)
    (htail : ∀ c ∈ scheme.toList.tail, isSchemeChar c = true) :
    ∀ c ∈ scheme.toList, c ≠ '?' ∧ c ≠ '#' := by
  cases hs : scheme.toList with
  | nil => exact absurd hs hne
  | cons c cs =>
    intro x hx
    rcases List.mem_cons.mp hx with rfl | hxTail
    · exact isProjectChar_not_qf x (by
        have hst := hstart x (by rw [hs]; rfl)
        unfold isSchemeStartChar at hst; unfold isProjectChar Char.isAlphanum; simp [hst])
    · have hch := htail x (by rw [hs]; exact hxTail)
      unfold isSchemeChar at hch
      simp only [Bool.or_eq_true, beq_iff_eq] at hch
      rcases hch with (((hal | hplus) | hdash) | hdot)
      · exact isProjectChar_not_qf x (by unfold isProjectChar; simp [hal])
      · subst hplus; decide
      · subst hdash; decide
      · subst hdot; decide

theorem splitSchemeAux_prefix (acc schemeCs rest : List Char)
    (hfirst : acc.isEmpty → ∀ c ∈ schemeCs.head?, isSchemeStartChar c = true)
    (hrest : ∀ c ∈ (if acc.isEmpty then schemeCs.tail else schemeCs), isSchemeChar c = true)
    (hne : acc.reverse ++ schemeCs ≠ []) :
    splitSchemeAux acc (schemeCs ++ ':' :: '/' :: '/' :: rest) =
      some (String.ofList (acc.reverse ++ schemeCs), rest) := by
  induction schemeCs generalizing acc with
  | nil =>
    have haccNe : acc.isEmpty = false := by
      cases acc with
      | nil => simp at hne
      | cons _ _ => rfl
    simp [splitSchemeAux, haccNe]
  | cons c cs ih =>
    have hcond : ((acc.isEmpty && isSchemeStartChar c) || (!acc.isEmpty && isSchemeChar c)) = true := by
      cases acc with
      | nil =>
        have hstart := hfirst rfl c rfl
        simp [hstart]
      | cons a as =>
        have hch := hrest c List.mem_cons_self
        simp [hch]
    have hstep :
        splitSchemeAux acc (c :: (cs ++ ':' :: '/' :: '/' :: rest)) =
          splitSchemeAux (c :: acc) (cs ++ ':' :: '/' :: '/' :: rest) := by
      conv => lhs; unfold splitSchemeAux
      split <;> rename_i heq
      · have hc : c = ':' := (List.cons.inj heq).1
        subst hc
        cases acc with
        | nil =>
          have hstart := hfirst rfl ':' rfl
          exact absurd hstart (by decide)
        | cons a as =>
          have hch := hrest ':' List.mem_cons_self
          exact absurd hch (by decide)
      · cases heq
        simp [hcond]
      · cases heq
    rw [List.cons_append, hstep]
    have hne' : (c :: acc).reverse ++ cs ≠ [] := by
      simp [List.reverse_cons, List.append_assoc]
    have hrest' : ∀ x ∈ cs, isSchemeChar x = true := by
      intro x hx
      cases acc with
      | nil => exact hrest x hx
      | cons a as => exact hrest x (List.mem_cons_of_mem _ hx)
    simpa [List.reverse_cons, List.append_assoc] using
      ih (c :: acc) (fun h => by cases h) (by simpa using hrest') hne'

theorem splitSchemeAux_valid_scheme (scheme : String) (rest : List Char)
    (hne : scheme.toList ≠ [])
    (hstart : ∀ c ∈ scheme.toList.head?, isSchemeStartChar c = true)
    (htail : ∀ c ∈ scheme.toList.tail, isSchemeChar c = true) :
    splitSchemeAux [] (scheme.toList ++ ':' :: '/' :: '/' :: rest) = some (scheme, rest) := by
  have h := splitSchemeAux_prefix [] scheme.toList rest (fun _ => hstart) (by simpa using htail) (by simpa using hne)
  simpa using h

theorem splitSchemeAux_of_no_pathSep (xs acc : List Char)
    (hns : ∀ c ∈ xs, isPathSep c = false) :
    splitSchemeAux acc xs = none := by
  induction xs generalizing acc with
  | nil => rfl
  | cons c cs ih =>
    conv => lhs; unfold splitSchemeAux
    split <;> rename_i heq
    · exfalso
      have h2 := hns '/' (by rw [heq]; exact List.mem_cons_of_mem _ List.mem_cons_self)
      exact absurd h2 (by decide)
    · cases heq
      split
      · exact ih (c :: acc) (fun x hx => hns x (List.mem_cons_of_mem _ hx))
      · rfl
    · cases heq

theorem hasSchemeSepBeforeSep_of_no_pathSep (xs : List Char)
    (hns : ∀ c ∈ xs, isPathSep c = false) :
    hasSchemeSepBeforeSep xs = false := by
  induction xs with
  | nil => rfl
  | cons c cs ih =>
    have hc : isPathSep c = false := hns c List.mem_cons_self
    conv => lhs; unfold hasSchemeSepBeforeSep
    split <;> rename_i heq
    · exfalso
      have h2 := hns '/' (by rw [heq]; exact List.mem_cons_of_mem _ List.mem_cons_self)
      exact absurd h2 (by decide)
    · cases heq
      simp [hc, ih (fun x hx => hns x (List.mem_cons_of_mem _ hx))]
    · cases heq

theorem splitSchemeAux_before_at (u acc rest : List Char)
    (hns : ∀ c ∈ u, isPathSep c = false) :
    splitSchemeAux acc (u ++ '@' :: rest) = none := by
  induction u generalizing acc with
  | nil => simp [splitSchemeAux, isSchemeStartChar, isSchemeChar]
  | cons c cs ih =>
    have hcs : ∀ x ∈ cs, isPathSep x = false := fun x hx => hns x (List.mem_cons_of_mem _ hx)
    conv => lhs; unfold splitSchemeAux
    split <;> rename_i heq
    · exfalso
      cases cs with
      | nil =>
        have h2 := (List.cons.inj (List.cons.inj heq).2).1
        exact absurd h2 (by decide)
      | cons c2 cs2 =>
        have h2 := (List.cons.inj (List.cons.inj heq).2).1
        have hc2 := hcs c2 List.mem_cons_self
        rw [h2] at hc2
        exact absurd hc2 (by decide)
    · cases heq
      split
      · exact ih (c :: acc) hcs
      · rfl
    · cases heq

theorem hasSchemeSepBeforeSep_before_slash_nonSep (xs : List Char) (c0 : Char) (rest : List Char)
    (hns : ∀ c ∈ xs, isPathSep c = false)
    (hc0 : isPathSep c0 = false) :
    hasSchemeSepBeforeSep (xs ++ '/' :: c0 :: rest) = false := by
  induction xs with
  | nil => rfl
  | cons c cs ih =>
    have hc := hns c List.mem_cons_self
    have hcs : ∀ x ∈ cs, isPathSep x = false := fun x hx => hns x (List.mem_cons_of_mem _ hx)
    conv => lhs; unfold hasSchemeSepBeforeSep
    split <;> rename_i heq
    · exfalso
      cases cs with
      | nil =>
        have h3 := (List.cons.inj (List.cons.inj (List.cons.inj heq).2).2).1
        rw [h3] at hc0
        exact absurd hc0 (by decide)
      | cons c2 cs2 =>
        have h2 := (List.cons.inj (List.cons.inj heq).2).1
        have hc2 := hcs c2 List.mem_cons_self
        rw [h2] at hc2
        exact absurd hc2 (by decide)
    · cases heq
      simp [hc, ih hcs]
    · cases heq

theorem extractRepoFromRemoteUrl_network_scheme
    (scheme authority ownerPath repo suffix trailingSlashes queryFrag : String)
    (hschemeNe : scheme.toList ≠ [])
    (hschemeStart : ∀ c ∈ scheme.toList.head?, isSchemeStartChar c = true)
    (hschemeTail : ∀ c ∈ scheme.toList.tail, isSchemeChar c = true)
    (hnotFile : isFileScheme scheme = false)
    (hauthClean : ∀ c ∈ authority.toList, c ≠ '/' ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hownerClean : ∀ c ∈ ownerPath.toList, c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hrepoValid : isValidProjectName repo = true)
    (hrepoNoDotGit : endsWithDotGit repo = false)
    (hsuffix : suffix = "" ∨ suffix = ".git")
    (hslashes : ∀ c ∈ trailingSlashes.toList, c = '/')
    (hqf : queryFrag.toList = [] ∨ queryFrag.toList.head? = some '?' ∨ queryFrag.toList.head? = some '#') :
    extractRepoFromRemoteUrl
      (scheme ++ "://" ++ authority ++ "/" ++ ownerPath ++ "/" ++ repo ++ suffix ++ trailingSlashes ++ queryFrag) =
      some repo := by
  have hschemeNoWs := scheme_no_ws scheme hschemeNe hschemeStart hschemeTail
  have hschemeNoQf := scheme_no_qf scheme hschemeNe hschemeStart hschemeTail
  have hrepoAll := isValidProjectName_all_projectChar hrepoValid
  have hrepoNe := isValidProjectName_ne_nil hrepoValid
  let baseStr := scheme ++ "://" ++ authority ++ "/" ++ ownerPath ++ "/" ++ repo ++ suffix ++ trailingSlashes
  have hbaseNe : baseStr.toList ≠ [] := by
    intro hnil
    simp only [baseStr, String.toList_append, List.append_eq_nil_iff] at hnil
    exact hschemeNe hnil.1.1.1.1.1.1.1.1
  have hbaseNoWs : ∀ c ∈ baseStr.toList, isAsciiWs c = false := by
    intro c hc
    simp only [baseStr, String.toList_append, List.mem_append] at hc
    rcases hc with (((((((h1 | h2) | h3) | h4) | h5) | h6) | h7) | h8) | h9
    · exact hschemeNoWs c h1
    · have hsep : ∀ x ∈ "://".toList, isAsciiWs x = false := by decide
      exact hsep c h2
    · exact (hauthClean c h3).2.2.2
    · have hsep : ∀ x ∈ "/".toList, isAsciiWs x = false := by decide
      exact hsep c h4
    · exact (hownerClean c h5).2.2
    · have hsep : ∀ x ∈ "/".toList, isAsciiWs x = false := by decide
      exact hsep c h6
    · exact isProjectChar_not_isAsciiWs c (hrepoAll c h7)
    · rcases hsuffix with rfl | rfl
      · cases h8
      · have hd : ∀ x ∈ ".git".toList, isAsciiWs x = false := by decide
        exact hd c h8
    · rw [hslashes c h9]; rfl
  have hbaseNoQf : ∀ c ∈ baseStr.toList, c ≠ '?' ∧ c ≠ '#' := by
    intro c hc
    simp only [baseStr, String.toList_append, List.mem_append] at hc
    rcases hc with (((((((h1 | h2) | h3) | h4) | h5) | h6) | h7) | h8) | h9
    · exact hschemeNoQf c h1
    · have hsep : ∀ x ∈ "://".toList, x ≠ '?' ∧ x ≠ '#' := by decide
      exact hsep c h2
    · exact ⟨(hauthClean c h3).2.1, (hauthClean c h3).2.2.1⟩
    · have hsep : ∀ x ∈ "/".toList, x ≠ '?' ∧ x ≠ '#' := by decide
      exact hsep c h4
    · exact ⟨(hownerClean c h5).1, (hownerClean c h5).2.1⟩
    · have hsep : ∀ x ∈ "/".toList, x ≠ '?' ∧ x ≠ '#' := by decide
      exact hsep c h6
    · exact isProjectChar_not_qf c (hrepoAll c h7)
    · rcases hsuffix with rfl | rfl
      · cases h8
      · have hd : ∀ x ∈ ".git".toList, x ≠ '?' ∧ x ≠ '#' := by decide
        exact hd c h8
    · rw [hslashes c h9]; decide
  unfold extractRepoFromRemoteUrl
  change extractRepoFromCleanedRemoteUrl
    (trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars (baseStr ++ queryFrag).toList))) = some repo
  rw [cleanRemoteUrl_append_qf baseStr queryFrag hbaseNe hbaseNoWs hbaseNoQf hqf]
  unfold extractRepoFromCleanedRemoteUrl
  have hsplitShape :
      baseStr.toList =
        scheme.toList ++ ':' :: '/' :: '/' ::
          (authority.toList ++ '/' :: (ownerPath.toList ++ '/' :: ((repo ++ suffix).toList ++ trailingSlashes.toList))) := by
    simp [baseStr, String.toList_append, List.append_assoc]
  rw [hsplitShape, splitSchemeAux_valid_scheme scheme _ hschemeNe hschemeStart hschemeTail]
  dsimp only
  have hdropAuth :
      dropAuthority (authority.toList ++ '/' :: (ownerPath.toList ++ '/' :: ((repo ++ suffix).toList ++ trailingSlashes.toList))) =
        some (ownerPath.toList ++ '/' :: ((repo ++ suffix).toList ++ trailingSlashes.toList)) := by
    unfold dropAuthority
    have hallAuth : ∀ c ∈ authority.toList, (c != '/') = true :=
      fun c hc => by simp [(hauthClean c hc).1]
    rw [dropWhile_append_of_all _ authority.toList _ hallAuth]
    rfl
  rw [hdropAuth]
  simp only [hnotFile, Bool.false_eq_true, ↓reduceIte]
  unfold extractRepoFromNetworkPath
  have hsegNoSlash : ∀ c ∈ (repo ++ suffix).toList, (c == '/') = false := by
    intro c hc
    rw [String.toList_append, List.mem_append] at hc
    rcases hc with h1 | h2
    · have hns := isProjectChar_not_isPathSep c (hrepoAll c h1)
      unfold isPathSep at hns
      simp only [Bool.or_eq_false_iff] at hns
      exact hns.1
    · rcases hsuffix with rfl | rfl
      · cases h2
      · have hd : ∀ x ∈ ".git".toList, (x == '/') = false := by decide
        exact hd c h2
  have hsegNe : (repo ++ suffix).toList ≠ [] := by
    intro hnil
    rw [String.toList_append, List.append_eq_nil_iff] at hnil
    exact hrepoNe hnil.1
  have hsplit1 :
      splitNonEmptyOn (fun c => c == '/') []
        (ownerPath.toList ++ '/' :: ((repo ++ suffix).toList ++ trailingSlashes.toList)) =
        splitNonEmptyOn (fun c => c == '/') [] ownerPath.toList ++
          splitNonEmptyOn (fun c => c == '/') [] ((repo ++ suffix).toList ++ trailingSlashes.toList) :=
    splitNonEmptyOn_append_sep (fun c => c == '/') [] ownerPath.toList _ '/' rfl
  have hsplit2 :
      splitNonEmptyOn (fun c => c == '/') [] ((repo ++ suffix).toList ++ trailingSlashes.toList) =
        [(repo ++ suffix).toList] := by
    cases hts : trailingSlashes.toList with
    | nil =>
      rw [List.append_nil, splitNonEmptyOn_of_no_pred _ [] _ hsegNoSlash]
      cases hs : (repo ++ suffix).toList with
      | nil => exact absurd hs hsegNe
      | cons _ _ => rfl
    | cons s ss =>
      have hs : s = '/' := hslashes s (by rw [hts]; exact List.mem_cons_self)
      subst hs
      rw [splitNonEmptyOn_append_sep (fun c => c == '/') [] (repo ++ suffix).toList ss '/' rfl]
      have hss : ∀ c ∈ ss, (c == '/') = true :=
        fun c hc => by rw [hslashes c (by rw [hts]; exact List.mem_cons_of_mem _ hc)]; rfl
      rw [splitNonEmptyOn_of_all_pred _ ss hss, List.append_nil,
        splitNonEmptyOn_of_no_pred _ [] _ hsegNoSlash]
      cases hrl : (repo ++ suffix).toList with
      | nil => exact absurd hrl hsegNe
      | cons _ _ => rfl
  rw [hsplit1, hsplit2, List.reverse_append]
  simp only [List.reverse_cons, List.reverse_nil, List.nil_append, List.singleton_append]
  have hstrip : stripDotGitSuffixChars (repo ++ suffix).toList = repo.toList := by
    rcases hsuffix with rfl | rfl
    · simpa using stripDotGitSuffixChars_of_not_endsWithDotGit repo.toList hrepoNoDotGit
    · rw [String.toList_append]
      exact stripDotGitSuffixChars_append_dotGit repo.toList
  rw [hstrip, String.ofList_toList]
  exact sanitizeProjectCandidate_of_valid hrepoValid

theorem extractRepoFromRemoteUrl_scheme_noPath
    (scheme authority queryFrag : String)
    (hschemeNe : scheme.toList ≠ [])
    (hschemeStart : ∀ c ∈ scheme.toList.head?, isSchemeStartChar c = true)
    (hschemeTail : ∀ c ∈ scheme.toList.tail, isSchemeChar c = true)
    (hauthClean : ∀ c ∈ authority.toList, c ≠ '/' ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hqf : queryFrag.toList = [] ∨ queryFrag.toList.head? = some '?' ∨ queryFrag.toList.head? = some '#') :
    extractRepoFromRemoteUrl (scheme ++ "://" ++ authority ++ queryFrag) = none := by
  have hschemeNoWs := scheme_no_ws scheme hschemeNe hschemeStart hschemeTail
  have hschemeNoQf := scheme_no_qf scheme hschemeNe hschemeStart hschemeTail
  let baseStr := scheme ++ "://" ++ authority
  have hbaseNe : baseStr.toList ≠ [] := by
    intro hnil
    simp only [baseStr, String.toList_append, List.append_eq_nil_iff] at hnil
    exact hschemeNe hnil.1.1
  have hbaseNoWs : ∀ c ∈ baseStr.toList, isAsciiWs c = false := by
    intro c hc
    simp only [baseStr, String.toList_append, List.mem_append] at hc
    rcases hc with (h1 | h2) | h3
    · exact hschemeNoWs c h1
    · have hsep : ∀ x ∈ "://".toList, isAsciiWs x = false := by decide
      exact hsep c h2
    · exact (hauthClean c h3).2.2.2
  have hbaseNoQf : ∀ c ∈ baseStr.toList, c ≠ '?' ∧ c ≠ '#' := by
    intro c hc
    simp only [baseStr, String.toList_append, List.mem_append] at hc
    rcases hc with (h1 | h2) | h3
    · exact hschemeNoQf c h1
    · have hsep : ∀ x ∈ "://".toList, x ≠ '?' ∧ x ≠ '#' := by decide
      exact hsep c h2
    · exact ⟨(hauthClean c h3).2.1, (hauthClean c h3).2.2.1⟩
  unfold extractRepoFromRemoteUrl
  change extractRepoFromCleanedRemoteUrl
    (trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars (baseStr ++ queryFrag).toList))) = none
  rw [cleanRemoteUrl_append_qf baseStr queryFrag hbaseNe hbaseNoWs hbaseNoQf hqf]
  unfold extractRepoFromCleanedRemoteUrl
  have hshape : baseStr.toList = scheme.toList ++ ':' :: '/' :: '/' :: authority.toList := by
    simp [baseStr, String.toList_append, List.append_assoc]
  rw [hshape, splitSchemeAux_valid_scheme scheme authority.toList hschemeNe hschemeStart hschemeTail]
  dsimp only
  have hnoSlash : dropAuthority authority.toList = none := by
    unfold dropAuthority
    have hall : ∀ c ∈ authority.toList, (c != '/') = true := fun c hc => by simp [(hauthClean c hc).1]
    have hdrop : authority.toList.dropWhile (fun c => c != '/') = [] := by
      simpa using dropWhile_append_of_all (fun c => c != '/') authority.toList [] hall
    rw [hdrop]
  rw [hnoSlash]

theorem extractRepoFromRemoteUrl_scheme_emptyPath
    (scheme authority slashes queryFrag : String)
    (hschemeNe : scheme.toList ≠ [])
    (hschemeStart : ∀ c ∈ scheme.toList.head?, isSchemeStartChar c = true)
    (hschemeTail : ∀ c ∈ scheme.toList.tail, isSchemeChar c = true)
    (hauthClean : ∀ c ∈ authority.toList, c ≠ '/' ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hslashes : ∀ c ∈ slashes.toList, c = '/')
    (hqf : queryFrag.toList = [] ∨ queryFrag.toList.head? = some '?' ∨ queryFrag.toList.head? = some '#') :
    extractRepoFromRemoteUrl (scheme ++ "://" ++ authority ++ "/" ++ slashes ++ queryFrag) = none := by
  have hschemeNoWs := scheme_no_ws scheme hschemeNe hschemeStart hschemeTail
  have hschemeNoQf := scheme_no_qf scheme hschemeNe hschemeStart hschemeTail
  let baseStr := scheme ++ "://" ++ authority ++ "/" ++ slashes
  have hbaseNe : baseStr.toList ≠ [] := by
    intro hnil
    simp only [baseStr, String.toList_append, List.append_eq_nil_iff] at hnil
    exact hschemeNe hnil.1.1.1.1
  have hbaseNoWs : ∀ c ∈ baseStr.toList, isAsciiWs c = false := by
    intro c hc
    simp only [baseStr, String.toList_append, List.mem_append] at hc
    rcases hc with (((h1 | h2) | h3) | h4) | h5
    · exact hschemeNoWs c h1
    · have hsep : ∀ x ∈ "://".toList, isAsciiWs x = false := by decide
      exact hsep c h2
    · exact (hauthClean c h3).2.2.2
    · have hsep : ∀ x ∈ "/".toList, isAsciiWs x = false := by decide
      exact hsep c h4
    · rw [hslashes c h5]; rfl
  have hbaseNoQf : ∀ c ∈ baseStr.toList, c ≠ '?' ∧ c ≠ '#' := by
    intro c hc
    simp only [baseStr, String.toList_append, List.mem_append] at hc
    rcases hc with (((h1 | h2) | h3) | h4) | h5
    · exact hschemeNoQf c h1
    · have hsep : ∀ x ∈ "://".toList, x ≠ '?' ∧ x ≠ '#' := by decide
      exact hsep c h2
    · exact ⟨(hauthClean c h3).2.1, (hauthClean c h3).2.2.1⟩
    · have hsep : ∀ x ∈ "/".toList, x ≠ '?' ∧ x ≠ '#' := by decide
      exact hsep c h4
    · rw [hslashes c h5]; decide
  unfold extractRepoFromRemoteUrl
  change extractRepoFromCleanedRemoteUrl
    (trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars (baseStr ++ queryFrag).toList))) = none
  rw [cleanRemoteUrl_append_qf baseStr queryFrag hbaseNe hbaseNoWs hbaseNoQf hqf]
  unfold extractRepoFromCleanedRemoteUrl
  have hshape : baseStr.toList =
      scheme.toList ++ ':' :: '/' :: '/' :: (authority.toList ++ '/' :: slashes.toList) := by
    simp [baseStr, String.toList_append, List.append_assoc]
  rw [hshape, splitSchemeAux_valid_scheme scheme _ hschemeNe hschemeStart hschemeTail]
  dsimp only
  have hdropAuth : dropAuthority (authority.toList ++ '/' :: slashes.toList) = some slashes.toList := by
    unfold dropAuthority
    have hall : ∀ c ∈ authority.toList, (c != '/') = true := fun c hc => by simp [(hauthClean c hc).1]
    rw [dropWhile_append_of_all _ authority.toList _ hall]
    rfl
  rw [hdropAuth]
  dsimp only
  split
  · unfold extractRepoFromLocalPath
    have hnoWin : stripWindowsDrive slashes.toList = none := by
      unfold stripWindowsDrive
      split <;> rename_i heq
      · rename_i d sep rest
        have hd := hslashes d (by rw [heq]; exact List.mem_cons_self)
        subst hd
        rfl
      · rfl
    rw [hnoWin]
    dsimp only
    have hallSep : ∀ c ∈ slashes.toList, isPathSep c = true :=
      fun c hc => by rw [hslashes c hc]; rfl
    rw [splitNonEmptyOn_of_all_pred isPathSep slashes.toList hallSep]
    rfl
  · unfold extractRepoFromNetworkPath
    have hallSlash : ∀ c ∈ slashes.toList, (c == '/') = true :=
      fun c hc => by rw [hslashes c hc]; rfl
    rw [splitNonEmptyOn_of_all_pred (fun c => c == '/') slashes.toList hallSlash]
    rfl

theorem extractRepoFromRemoteUrl_network_dotGit_noOwnerLeak
    (scheme authority ownerPath : String)
    (hschemeNe : scheme.toList ≠ [])
    (hschemeStart : ∀ c ∈ scheme.toList.head?, isSchemeStartChar c = true)
    (hschemeTail : ∀ c ∈ scheme.toList.tail, isSchemeChar c = true)
    (hnotFile : isFileScheme scheme = false)
    (hauthClean : ∀ c ∈ authority.toList, c ≠ '/' ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hownerClean : ∀ c ∈ ownerPath.toList, c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false) :
    extractRepoFromRemoteUrl (scheme ++ "://" ++ authority ++ "/" ++ ownerPath ++ "/.git") = none := by
  have hschemeNoWs := scheme_no_ws scheme hschemeNe hschemeStart hschemeTail
  have hschemeNoQf := scheme_no_qf scheme hschemeNe hschemeStart hschemeTail
  let fullStr := scheme ++ "://" ++ authority ++ "/" ++ ownerPath ++ "/.git"
  have hnoWs : ∀ c ∈ fullStr.toList, isAsciiWs c = false := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with ((((h1 | h2) | h3) | h4) | h5) | h6
    · exact hschemeNoWs c h1
    · have hsep : ∀ x ∈ "://".toList, isAsciiWs x = false := by decide
      exact hsep c h2
    · exact (hauthClean c h3).2.2.2
    · have hsep : ∀ x ∈ "/".toList, isAsciiWs x = false := by decide
      exact hsep c h4
    · exact (hownerClean c h5).2.2
    · have hsep : ∀ x ∈ "/.git".toList, isAsciiWs x = false := by decide
      exact hsep c h6
  have hnoQf : ∀ c ∈ fullStr.toList, c ≠ '?' ∧ c ≠ '#' := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with ((((h1 | h2) | h3) | h4) | h5) | h6
    · exact hschemeNoQf c h1
    · have hsep : ∀ x ∈ "://".toList, x ≠ '?' ∧ x ≠ '#' := by decide
      exact hsep c h2
    · exact ⟨(hauthClean c h3).2.1, (hauthClean c h3).2.2.1⟩
    · have hsep : ∀ x ∈ "/".toList, x ≠ '?' ∧ x ≠ '#' := by decide
      exact hsep c h4
    · exact ⟨(hownerClean c h5).1, (hownerClean c h5).2.1⟩
    · have hsep : ∀ x ∈ "/.git".toList, x ≠ '?' ∧ x ≠ '#' := by decide
      exact hsep c h6
  unfold extractRepoFromRemoteUrl
  change extractRepoFromCleanedRemoteUrl
    (trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars fullStr.toList))) = none
  rw [cleanRemoteUrl_exact fullStr hnoWs hnoQf]
  unfold extractRepoFromCleanedRemoteUrl
  have hshape :
      fullStr.toList =
        scheme.toList ++ ':' :: '/' :: '/' :: (authority.toList ++ '/' :: (ownerPath.toList ++ '/' :: ['.', 'g', 'i', 't'])) := by
    simp [fullStr, String.toList_append, List.append_assoc]
  rw [hshape, splitSchemeAux_valid_scheme scheme _ hschemeNe hschemeStart hschemeTail]
  dsimp only
  have hdropAuth :
      dropAuthority (authority.toList ++ '/' :: (ownerPath.toList ++ '/' :: ['.', 'g', 'i', 't'])) =
        some (ownerPath.toList ++ '/' :: ['.', 'g', 'i', 't']) := by
    unfold dropAuthority
    have hall : ∀ c ∈ authority.toList, (c != '/') = true := fun c hc => by simp [(hauthClean c hc).1]
    rw [dropWhile_append_of_all _ authority.toList _ hall]
    rfl
  rw [hdropAuth]
  simp only [hnotFile, Bool.false_eq_true, ↓reduceIte]
  unfold extractRepoFromNetworkPath
  rw [splitNonEmptyOn_append_sep (fun c => c == '/') [] ownerPath.toList ['.', 'g', 'i', 't'] '/' rfl]
  have hdg : splitNonEmptyOn (fun c => c == '/') [] ['.', 'g', 'i', 't'] = [['.', 'g', 'i', 't']] := rfl
  rw [hdg, List.reverse_append]
  rfl

theorem extractRepoFromRemoteUrl_scp
    (user host owner repo suffix : String)
    (huserClean : ∀ c ∈ user.toList, isPathSep c = false ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hhostNe : host.toList ≠ [])
    (hhostClean : ∀ c ∈ host.toList, isPathSep c = false ∧ c ≠ '@' ∧ c ≠ ':' ∧ c ≠ '[' ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hownerNe : owner.toList ≠ [])
    (hownerClean : ∀ c ∈ owner.toList, isPathSep c = false ∧ c ≠ '@' ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hrepoValid : isValidProjectName repo = true)
    (hrepoNoDotGit : endsWithDotGit repo = false)
    (hsuffix : suffix = "" ∨ suffix = ".git") :
    extractRepoFromRemoteUrl (user ++ "@" ++ host ++ ":" ++ owner ++ "/" ++ repo ++ suffix) = some repo := by
  have hrepoAll := isValidProjectName_all_projectChar hrepoValid
  have hrepoNe := isValidProjectName_ne_nil hrepoValid
  let fullStr := user ++ "@" ++ host ++ ":" ++ owner ++ "/" ++ repo ++ suffix
  have hnoWs : ∀ c ∈ fullStr.toList, isAsciiWs c = false := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with ((((((h1 | h2) | h3) | h4) | h5) | h6) | h7) | h8
    · exact (huserClean c h1).2.2.2
    · have h : ∀ x ∈ "@".toList, isAsciiWs x = false := (by decide); exact h c h2
    · exact (hhostClean c h3).2.2.2.2.2.2
    · have h : ∀ x ∈ ":".toList, isAsciiWs x = false := (by decide); exact h c h4
    · exact (hownerClean c h5).2.2.2.2
    · have h : ∀ x ∈ "/".toList, isAsciiWs x = false := (by decide); exact h c h6
    · exact isProjectChar_not_isAsciiWs c (hrepoAll c h7)
    · rcases hsuffix with rfl | rfl
      · cases h8
      · have h : ∀ x ∈ ".git".toList, isAsciiWs x = false := (by decide); exact h c h8
  have hnoQf : ∀ c ∈ fullStr.toList, c ≠ '?' ∧ c ≠ '#' := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with ((((((h1 | h2) | h3) | h4) | h5) | h6) | h7) | h8
    · exact ⟨(huserClean c h1).2.1, (huserClean c h1).2.2.1⟩
    · have h : ∀ x ∈ "@".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h2
    · exact ⟨(hhostClean c h3).2.2.2.2.1, (hhostClean c h3).2.2.2.2.2.1⟩
    · have h : ∀ x ∈ ":".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h4
    · exact ⟨(hownerClean c h5).2.2.1, (hownerClean c h5).2.2.2.1⟩
    · have h : ∀ x ∈ "/".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h6
    · exact isProjectChar_not_qf c (hrepoAll c h7)
    · rcases hsuffix with rfl | rfl
      · cases h8
      · have h : ∀ x ∈ ".git".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h8
  have hheadCs :
      fullStr.toList =
        (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)) ++ '/' :: (repo ++ suffix).toList := by
    simp [fullStr, String.toList_append, List.append_assoc]
  have hheadNoSep :
      ∀ c ∈ (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)), isPathSep c = false := by
    intro c hc
    simp only [List.mem_append, List.mem_cons] at hc
    rcases hc with h1 | rfl | h2 | rfl | h3
    · exact (huserClean c h1).1
    · decide
    · exact (hhostClean c h2).1
    · decide
    · exact (hownerClean c h3).1
  have hheadNotSep :
      ∀ c ∈ (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)), (!isPathSep c) = true :=
    fun c hc => by simp [hheadNoSep c hc]
  have hnoScheme : splitSchemeAux [] fullStr.toList = none := by
    rw [hheadCs]
    have hreassoc :
        (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)) ++ '/' :: (repo ++ suffix).toList =
          user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList ++ '/' :: (repo ++ suffix).toList) := by
      simp [List.append_assoc]
    rw [hreassoc]
    exact splitSchemeAux_before_at user.toList [] _ (fun c hc => (huserClean c hc).1)
  have hnoSchemeBefore : hasSchemeSepBeforeSep fullStr.toList = false := by
    cases hrs : (repo ++ suffix).toList with
    | nil =>
      rw [String.toList_append, List.append_eq_nil_iff] at hrs
      exact absurd hrs.1 hrepoNe
    | cons r0 rs0 =>
      have hr0 : isPathSep r0 = false := by
        cases hrl : repo.toList with
        | nil => exact absurd hrl hrepoNe
        | cons rc rcs =>
          rw [String.toList_append, hrl, List.cons_append] at hrs
          have heq := (List.cons.inj hrs).1
          rw [← heq]
          exact isProjectChar_not_isPathSep rc (hrepoAll rc (by rw [hrl]; exact List.mem_cons_self))
      rw [hheadCs, hrs]
      exact hasSchemeSepBeforeSep_before_slash_nonSep _ r0 rs0 hheadNoSep hr0
  have hnoWinDrive : stripWindowsDrive fullStr.toList = none := by
    rw [hheadCs]
    unfold stripWindowsDrive
    split <;> rename_i heq
    · rename_i d sep rest
      have hmem : sep ∈ (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)) := by
        have hlen3 : 3 ≤ (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)).length := by
          have hh : 1 ≤ host.toList.length := by
            cases hl : host.toList with
            | nil => exact absurd hl hhostNe
            | cons _ _ => simp
          have ho : 1 ≤ owner.toList.length := by
            cases hl : owner.toList with
            | nil => exact absurd hl hownerNe
            | cons _ _ => simp
          simp only [List.length_append, List.length_cons]
          omega
        cases hx : user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList) with
        | nil => simp [hx] at hlen3
        | cons a l1 =>
          cases l1 with
          | nil => simp [hx] at hlen3
          | cons b l2 =>
            cases l2 with
            | nil => simp [hx] at hlen3
            | cons c l3 =>
              rw [hx, List.cons_append, List.cons_append, List.cons_append] at heq
              have hsc : c = sep := (List.cons.inj (List.cons.inj (List.cons.inj heq).2).2).1
              subst hsc
              exact List.mem_cons_of_mem _ (List.mem_cons_of_mem _ List.mem_cons_self)
      simp [hheadNoSep sep hmem]
    · rfl
  have htakeHead :
      fullStr.toList.takeWhile (fun c => !isPathSep c) =
        user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList) := by
    rw [hheadCs, takeWhile_append_of_all _ _ _ hheadNotSep]
    have hstop : ('/' :: (repo ++ suffix).toList).takeWhile (fun c => !isPathSep c) = [] := rfl
    rw [hstop, List.append_nil]
  have hdropTail :
      fullStr.toList.dropWhile (fun c => !isPathSep c) =
        '/' :: (repo ++ suffix).toList := by
    rw [hheadCs, dropWhile_append_of_all _ _ _ hheadNotSep]
    rfl
  have hafterAt :
      afterLastAt (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)) =
        host.toList ++ ':' :: owner.toList := by
    unfold afterLastAt
    have hrev :
        (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)).reverse =
          (host.toList ++ ':' :: owner.toList).reverse ++ '@' :: user.toList.reverse := by
      simp [List.reverse_append, List.append_assoc]
    rw [hrev]
    have hnoAt : ∀ c ∈ (host.toList ++ ':' :: owner.toList).reverse, (c != '@') = true := by
      intro c hc
      rw [List.mem_reverse, List.mem_append, List.mem_cons] at hc
      rcases hc with h1 | rfl | h2
      · simp [(hhostClean c h1).2.1]
      · decide
      · simp [(hownerClean c h2).2.1]
    rw [takeWhile_append_of_all _ _ _ hnoAt]
    have hstop : ('@' :: user.toList.reverse).takeWhile (fun c => c != '@') = [] := rfl
    rw [hstop, List.append_nil, List.reverse_reverse]
  have hsplitHost :
      splitHostPortColon (host.toList ++ ':' :: owner.toList) = some (host.toList, owner.toList) := by
    unfold splitHostPortColon
    have hnotBracket : ∀ rest, host.toList ++ ':' :: owner.toList ≠ '[' :: rest := by
      intro rest heq
      cases hl : host.toList with
      | nil => exact absurd hl hhostNe
      | cons h0 hs0 =>
        rw [hl, List.cons_append] at heq
        exact (hhostClean h0 (by rw [hl]; exact List.mem_cons_self)).2.2.2.1 (List.cons.inj heq).1
    split
    · rename_i rest heq
      exact absurd heq (hnotBracket rest)
    · have hnoColon : ∀ c ∈ host.toList, (c != ':') = true :=
        fun c hc => by simp [(hhostClean c hc).2.2.1]
      have htakeH : (host.toList ++ ':' :: owner.toList).takeWhile (fun c => c != ':') = host.toList := by
        rw [takeWhile_append_of_all _ _ _ hnoColon]
        have hstop : (':' :: owner.toList).takeWhile (fun c => c != ':') = [] := rfl
        rw [hstop, List.append_nil]
      have hdropH : (host.toList ++ ':' :: owner.toList).dropWhile (fun c => c != ':') = ':' :: owner.toList := by
        rw [dropWhile_append_of_all _ _ _ hnoColon]
        rfl
      have hhostNotEmpty : host.toList.isEmpty = false := by
        cases hl : host.toList with
        | nil => exact absurd hl hhostNe
        | cons _ _ => rfl
      simp [htakeH, hdropH, hhostNotEmpty]
  have hheadHasAt : (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)).contains '@' = true := by
    rw [List.contains_iff_mem]
    exact List.mem_append_right _ List.mem_cons_self
  have hheadNonEmpty : (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)).isEmpty = false := by
    cases user.toList <;> rfl
  unfold extractRepoFromRemoteUrl
  change extractRepoFromCleanedRemoteUrl
    (trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars fullStr.toList))) = some repo
  rw [cleanRemoteUrl_exact fullStr hnoWs hnoQf]
  unfold extractRepoFromCleanedRemoteUrl
  rw [hnoScheme, hnoSchemeBefore, hnoWinDrive]
  dsimp only
  rw [htakeHead, hdropTail, hheadNonEmpty, hheadHasAt]
  simp only [Bool.not_false, Bool.true_or, Bool.and_self, ↓reduceIte, hafterAt, hsplitHost]
  unfold extractRepoFromNetworkPath
  rw [splitNonEmptyOn_append_sep (fun c => c == '/') [] owner.toList (repo ++ suffix).toList '/' rfl]
  have hsegNoSlash : ∀ c ∈ (repo ++ suffix).toList, (c == '/') = false := by
    intro c hc
    rw [String.toList_append, List.mem_append] at hc
    rcases hc with h1 | h2
    · have hns := isProjectChar_not_isPathSep c (hrepoAll c h1)
      unfold isPathSep at hns
      simp only [Bool.or_eq_false_iff] at hns
      exact hns.1
    · rcases hsuffix with rfl | rfl
      · cases h2
      · have hd : ∀ x ∈ ".git".toList, (x == '/') = false := by decide
        exact hd c h2
  have hsegNe : (repo ++ suffix).toList ≠ [] := by
    intro hnil
    rw [String.toList_append, List.append_eq_nil_iff] at hnil
    exact hrepoNe hnil.1
  rw [splitNonEmptyOn_of_no_pred _ [] _ hsegNoSlash]
  have hsegNotEmpty : ((repo ++ suffix).toList).isEmpty = false := by
    cases hl : (repo ++ suffix).toList with
    | nil => exact absurd hl hsegNe
    | cons _ _ => rfl
  rw [List.reverse_nil, List.nil_append, hsegNotEmpty]
  simp only [Bool.false_eq_true, ↓reduceIte, List.reverse_append, List.reverse_cons,
    List.reverse_nil, List.nil_append, List.cons_append]
  have hstrip : stripDotGitSuffixChars (repo ++ suffix).toList = repo.toList := by
    rcases hsuffix with rfl | rfl
    · simpa using stripDotGitSuffixChars_of_not_endsWithDotGit repo.toList hrepoNoDotGit
    · rw [String.toList_append]
      exact stripDotGitSuffixChars_append_dotGit repo.toList
  rw [hstrip, String.ofList_toList]
  exact sanitizeProjectCandidate_of_valid hrepoValid

theorem extractRepoFromRemoteUrl_scp_dotGit_noOwnerLeak
    (user host owner : String)
    (huserClean : ∀ c ∈ user.toList, isPathSep c = false ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hhostNe : host.toList ≠ [])
    (hhostClean : ∀ c ∈ host.toList, isPathSep c = false ∧ c ≠ '@' ∧ c ≠ ':' ∧ c ≠ '[' ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hownerNe : owner.toList ≠ [])
    (hownerClean : ∀ c ∈ owner.toList, isPathSep c = false ∧ c ≠ '@' ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false) :
    extractRepoFromRemoteUrl (user ++ "@" ++ host ++ ":" ++ owner ++ "/.git") = none := by
  let fullStr := user ++ "@" ++ host ++ ":" ++ owner ++ "/.git"
  have hnoWs : ∀ c ∈ fullStr.toList, isAsciiWs c = false := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with ((((h1 | h2) | h3) | h4) | h5) | h6
    · exact (huserClean c h1).2.2.2
    · have h : ∀ x ∈ "@".toList, isAsciiWs x = false := (by decide); exact h c h2
    · exact (hhostClean c h3).2.2.2.2.2.2
    · have h : ∀ x ∈ ":".toList, isAsciiWs x = false := (by decide); exact h c h4
    · exact (hownerClean c h5).2.2.2.2
    · have h : ∀ x ∈ "/.git".toList, isAsciiWs x = false := (by decide); exact h c h6
  have hnoQf : ∀ c ∈ fullStr.toList, c ≠ '?' ∧ c ≠ '#' := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with ((((h1 | h2) | h3) | h4) | h5) | h6
    · exact ⟨(huserClean c h1).2.1, (huserClean c h1).2.2.1⟩
    · have h : ∀ x ∈ "@".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h2
    · exact ⟨(hhostClean c h3).2.2.2.2.1, (hhostClean c h3).2.2.2.2.2.1⟩
    · have h : ∀ x ∈ ":".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h4
    · exact ⟨(hownerClean c h5).2.2.1, (hownerClean c h5).2.2.2.1⟩
    · have h : ∀ x ∈ "/.git".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h6
  have hheadCs :
      fullStr.toList =
        (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)) ++ '/' :: ['.', 'g', 'i', 't'] := by
    simp [fullStr, String.toList_append, List.append_assoc]
  have hheadNoSep :
      ∀ c ∈ (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)), isPathSep c = false := by
    intro c hc
    simp only [List.mem_append, List.mem_cons] at hc
    rcases hc with h1 | rfl | h2 | rfl | h3
    · exact (huserClean c h1).1
    · decide
    · exact (hhostClean c h2).1
    · decide
    · exact (hownerClean c h3).1
  have hheadNotSep :
      ∀ c ∈ (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)), (!isPathSep c) = true :=
    fun c hc => by simp [hheadNoSep c hc]
  have hnoScheme : splitSchemeAux [] fullStr.toList = none := by
    rw [hheadCs]
    have hreassoc :
        (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)) ++ '/' :: ['.', 'g', 'i', 't'] =
          user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList ++ '/' :: ['.', 'g', 'i', 't']) := by
      simp [List.append_assoc]
    rw [hreassoc]
    exact splitSchemeAux_before_at user.toList [] _ (fun c hc => (huserClean c hc).1)
  have hnoSchemeBefore : hasSchemeSepBeforeSep fullStr.toList = false := by
    rw [hheadCs]
    exact hasSchemeSepBeforeSep_before_slash_nonSep _ '.' ['g', 'i', 't'] hheadNoSep rfl
  have hnoWinDrive : stripWindowsDrive fullStr.toList = none := by
    rw [hheadCs]
    unfold stripWindowsDrive
    split <;> rename_i heq
    · rename_i d sep rest
      have hmem : sep ∈ (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)) := by
        have hlen3 : 3 ≤ (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)).length := by
          have hh : 1 ≤ host.toList.length := by
            cases hl : host.toList with
            | nil => exact absurd hl hhostNe
            | cons _ _ => simp
          have ho : 1 ≤ owner.toList.length := by
            cases hl : owner.toList with
            | nil => exact absurd hl hownerNe
            | cons _ _ => simp
          simp only [List.length_append, List.length_cons]
          omega
        cases hx : user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList) with
        | nil => simp [hx] at hlen3
        | cons a l1 =>
          cases l1 with
          | nil => simp [hx] at hlen3
          | cons b l2 =>
            cases l2 with
            | nil => simp [hx] at hlen3
            | cons c l3 =>
              rw [hx, List.cons_append, List.cons_append, List.cons_append] at heq
              have hsc : c = sep := (List.cons.inj (List.cons.inj (List.cons.inj heq).2).2).1
              subst hsc
              exact List.mem_cons_of_mem _ (List.mem_cons_of_mem _ List.mem_cons_self)
      simp [hheadNoSep sep hmem]
    · rfl
  have htakeHead :
      fullStr.toList.takeWhile (fun c => !isPathSep c) =
        user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList) := by
    rw [hheadCs, takeWhile_append_of_all _ _ _ hheadNotSep]
    have hstop : ('/' :: ['.', 'g', 'i', 't']).takeWhile (fun c => !isPathSep c) = [] := rfl
    rw [hstop, List.append_nil]
  have hdropTail :
      fullStr.toList.dropWhile (fun c => !isPathSep c) = '/' :: ['.', 'g', 'i', 't'] := by
    rw [hheadCs, dropWhile_append_of_all _ _ _ hheadNotSep]
    rfl
  have hafterAt :
      afterLastAt (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)) =
        host.toList ++ ':' :: owner.toList := by
    unfold afterLastAt
    have hrev :
        (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)).reverse =
          (host.toList ++ ':' :: owner.toList).reverse ++ '@' :: user.toList.reverse := by
      simp [List.reverse_append, List.append_assoc]
    rw [hrev]
    have hnoAt : ∀ c ∈ (host.toList ++ ':' :: owner.toList).reverse, (c != '@') = true := by
      intro c hc
      rw [List.mem_reverse, List.mem_append, List.mem_cons] at hc
      rcases hc with h1 | rfl | h2
      · simp [(hhostClean c h1).2.1]
      · decide
      · simp [(hownerClean c h2).2.1]
    rw [takeWhile_append_of_all _ _ _ hnoAt]
    have hstop : ('@' :: user.toList.reverse).takeWhile (fun c => c != '@') = [] := rfl
    rw [hstop, List.append_nil, List.reverse_reverse]
  have hsplitHost :
      splitHostPortColon (host.toList ++ ':' :: owner.toList) = some (host.toList, owner.toList) := by
    unfold splitHostPortColon
    have hnotBracket : ∀ rest, host.toList ++ ':' :: owner.toList ≠ '[' :: rest := by
      intro rest heq
      cases hl : host.toList with
      | nil => exact absurd hl hhostNe
      | cons h0 hs0 =>
        rw [hl, List.cons_append] at heq
        exact (hhostClean h0 (by rw [hl]; exact List.mem_cons_self)).2.2.2.1 (List.cons.inj heq).1
    split
    · rename_i rest heq
      exact absurd heq (hnotBracket rest)
    · have hnoColon : ∀ c ∈ host.toList, (c != ':') = true :=
        fun c hc => by simp [(hhostClean c hc).2.2.1]
      have htakeH : (host.toList ++ ':' :: owner.toList).takeWhile (fun c => c != ':') = host.toList := by
        rw [takeWhile_append_of_all _ _ _ hnoColon]
        have hstop : (':' :: owner.toList).takeWhile (fun c => c != ':') = [] := rfl
        rw [hstop, List.append_nil]
      have hdropH : (host.toList ++ ':' :: owner.toList).dropWhile (fun c => c != ':') = ':' :: owner.toList := by
        rw [dropWhile_append_of_all _ _ _ hnoColon]
        rfl
      have hhostNotEmpty : host.toList.isEmpty = false := by
        cases hl : host.toList with
        | nil => exact absurd hl hhostNe
        | cons _ _ => rfl
      simp [htakeH, hdropH, hhostNotEmpty]
  have hheadHasAt : (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)).contains '@' = true := by
    rw [List.contains_iff_mem]
    exact List.mem_append_right _ List.mem_cons_self
  have hheadNonEmpty : (user.toList ++ '@' :: (host.toList ++ ':' :: owner.toList)).isEmpty = false := by
    cases user.toList <;> rfl
  unfold extractRepoFromRemoteUrl
  change extractRepoFromCleanedRemoteUrl
    (trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars fullStr.toList))) = none
  rw [cleanRemoteUrl_exact fullStr hnoWs hnoQf]
  unfold extractRepoFromCleanedRemoteUrl
  rw [hnoScheme, hnoSchemeBefore, hnoWinDrive]
  dsimp only
  rw [htakeHead, hdropTail, hheadNonEmpty, hheadHasAt]
  simp only [Bool.not_false, Bool.true_or, Bool.and_self, ↓reduceIte, hafterAt, hsplitHost]
  unfold extractRepoFromNetworkPath
  rw [splitNonEmptyOn_append_sep (fun c => c == '/') [] owner.toList ['.', 'g', 'i', 't'] '/' rfl]
  have hdg : splitNonEmptyOn (fun c => c == '/') [] ['.', 'g', 'i', 't'] = [['.', 'g', 'i', 't']] := rfl
  rw [hdg, List.reverse_append]
  rfl

theorem extractRepoFromRemoteUrl_scp_emptyPath
    (user host : String)
    (huserClean : ∀ c ∈ user.toList, isPathSep c = false ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hhostNe : host.toList ≠ [])
    (hhostClean : ∀ c ∈ host.toList, isPathSep c = false ∧ c ≠ '@' ∧ c ≠ ':' ∧ c ≠ '[' ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false) :
    extractRepoFromRemoteUrl (user ++ "@" ++ host ++ ":") = none := by
  let fullStr := user ++ "@" ++ host ++ ":"
  have hnoWs : ∀ c ∈ fullStr.toList, isAsciiWs c = false := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with ((h1 | h2) | h3) | h4
    · exact (huserClean c h1).2.2.2
    · have h : ∀ x ∈ "@".toList, isAsciiWs x = false := (by decide); exact h c h2
    · exact (hhostClean c h3).2.2.2.2.2.2
    · have h : ∀ x ∈ ":".toList, isAsciiWs x = false := (by decide); exact h c h4
  have hnoQf : ∀ c ∈ fullStr.toList, c ≠ '?' ∧ c ≠ '#' := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with ((h1 | h2) | h3) | h4
    · exact ⟨(huserClean c h1).2.1, (huserClean c h1).2.2.1⟩
    · have h : ∀ x ∈ "@".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h2
    · exact ⟨(hhostClean c h3).2.2.2.2.1, (hhostClean c h3).2.2.2.2.2.1⟩
    · have h : ∀ x ∈ ":".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h4
  have hnoSep : ∀ c ∈ fullStr.toList, isPathSep c = false := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with ((h1 | h2) | h3) | h4
    · exact (huserClean c h1).1
    · have h : ∀ x ∈ "@".toList, isPathSep x = false := (by decide); exact h c h2
    · exact (hhostClean c h3).1
    · have h : ∀ x ∈ ":".toList, isPathSep x = false := (by decide); exact h c h4
  have hnotSep : ∀ c ∈ fullStr.toList, (!isPathSep c) = true :=
    fun c hc => by simp [hnoSep c hc]
  have hnoWin : stripWindowsDrive fullStr.toList = none := by
    unfold stripWindowsDrive
    split <;> rename_i heq
    · rename_i d sep rest
      have hsep := hnoSep sep (by rw [heq]; exact List.mem_cons_of_mem _ (List.mem_cons_of_mem _ List.mem_cons_self))
      simp [hsep]
    · rfl
  have htakeAll : fullStr.toList.takeWhile (fun c => !isPathSep c) = fullStr.toList := by
    simpa using takeWhile_append_of_all (fun c => !isPathSep c) fullStr.toList [] hnotSep
  have hdropAll : fullStr.toList.dropWhile (fun c => !isPathSep c) = [] := by
    simpa using dropWhile_append_of_all (fun c => !isPathSep c) fullStr.toList [] hnotSep
  have hafter : afterLastAt fullStr.toList = host.toList ++ [':'] := by
    unfold afterLastAt
    have hshape : fullStr.toList = user.toList ++ '@' :: (host.toList ++ [':']) := by
      simp [fullStr, String.toList_append, List.append_assoc]
    rw [hshape]
    have hrev : (user.toList ++ '@' :: (host.toList ++ [':'])).reverse =
        (host.toList ++ [':']).reverse ++ '@' :: user.toList.reverse := by
      simp [List.reverse_append, List.append_assoc]
    rw [hrev]
    have hnoAt : ∀ c ∈ (host.toList ++ [':']).reverse, (c != '@') = true := by
      intro c hc
      rw [List.mem_reverse, List.mem_append, List.mem_singleton] at hc
      rcases hc with h1 | rfl
      · simp [(hhostClean c h1).2.1]
      · decide
    rw [takeWhile_append_of_all _ _ _ hnoAt]
    have hstop : ('@' :: user.toList.reverse).takeWhile (fun c => c != '@') = [] := rfl
    rw [hstop, List.append_nil, List.reverse_reverse]
  have hsplitH : splitHostPortColon (host.toList ++ [':']) = some (host.toList, []) := by
    unfold splitHostPortColon
    have hnotBracket : ∀ rest, host.toList ++ [':'] ≠ '[' :: rest := by
      intro rest heq
      cases hl : host.toList with
      | nil => exact absurd hl hhostNe
      | cons h0 hs0 =>
        rw [hl, List.cons_append] at heq
        exact (hhostClean h0 (by rw [hl]; exact List.mem_cons_self)).2.2.2.1 (List.cons.inj heq).1
    split
    · rename_i rest heq; exact absurd heq (hnotBracket rest)
    · have hnoColon : ∀ c ∈ host.toList, (c != ':') = true :=
        fun c hc => by simp [(hhostClean c hc).2.2.1]
      have htakeH : (host.toList ++ [':']).takeWhile (fun c => c != ':') = host.toList := by
        rw [takeWhile_append_of_all _ _ _ hnoColon]
        have hstop : [':'].takeWhile (fun c => c != ':') = [] := rfl
        rw [hstop, List.append_nil]
      have hdropH : (host.toList ++ [':']).dropWhile (fun c => c != ':') = [':'] := by
        rw [dropWhile_append_of_all _ _ _ hnoColon]
        rfl
      have hhostNotEmpty : host.toList.isEmpty = false := by
        cases hl : host.toList with
        | nil => exact absurd hl hhostNe
        | cons _ _ => rfl
      simp [htakeH, hdropH, hhostNotEmpty]
  have hhasAt : fullStr.toList.contains '@' = true := by
    rw [List.contains_iff_mem]
    simp [fullStr, String.toList_append]
  have hneFull : fullStr.toList.isEmpty = false := by
    have hshape : fullStr.toList = user.toList ++ '@' :: (host.toList ++ [':']) := by
      simp [fullStr, String.toList_append, List.append_assoc]
    rw [hshape]
    cases user.toList <;> rfl
  unfold extractRepoFromRemoteUrl
  change extractRepoFromCleanedRemoteUrl
    (trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars fullStr.toList))) = none
  rw [cleanRemoteUrl_exact fullStr hnoWs hnoQf]
  unfold extractRepoFromCleanedRemoteUrl
  rw [splitSchemeAux_of_no_pathSep fullStr.toList [] hnoSep,
    hasSchemeSepBeforeSep_of_no_pathSep fullStr.toList hnoSep, hnoWin]
  dsimp only
  rw [htakeAll, hdropAll, hneFull, hhasAt]
  simp only [Bool.not_false, Bool.true_or, Bool.and_self, ↓reduceIte, hafter, hsplitH]
  rfl

theorem extractRepoFromRemoteUrl_credentials_noColon
    (user host : String)
    (huserClean : ∀ c ∈ user.toList, isPathSep c = false ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hhostClean : ∀ c ∈ host.toList, isPathSep c = false ∧ c ≠ '@' ∧ c ≠ ':' ∧ c ≠ '[' ∧ c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false) :
    extractRepoFromRemoteUrl (user ++ "@" ++ host) = none := by
  let fullStr := user ++ "@" ++ host
  have hnoWs : ∀ c ∈ fullStr.toList, isAsciiWs c = false := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with (h1 | h2) | h3
    · exact (huserClean c h1).2.2.2
    · have h : ∀ x ∈ "@".toList, isAsciiWs x = false := (by decide); exact h c h2
    · exact (hhostClean c h3).2.2.2.2.2.2
  have hnoQf : ∀ c ∈ fullStr.toList, c ≠ '?' ∧ c ≠ '#' := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with (h1 | h2) | h3
    · exact ⟨(huserClean c h1).2.1, (huserClean c h1).2.2.1⟩
    · have h : ∀ x ∈ "@".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h2
    · exact ⟨(hhostClean c h3).2.2.2.2.1, (hhostClean c h3).2.2.2.2.2.1⟩
  have hnoSep : ∀ c ∈ fullStr.toList, isPathSep c = false := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with (h1 | h2) | h3
    · exact (huserClean c h1).1
    · have h : ∀ x ∈ "@".toList, isPathSep x = false := (by decide); exact h c h2
    · exact (hhostClean c h3).1
  have hnotSep : ∀ c ∈ fullStr.toList, (!isPathSep c) = true :=
    fun c hc => by simp [hnoSep c hc]
  have hnoWin : stripWindowsDrive fullStr.toList = none := by
    unfold stripWindowsDrive
    split <;> rename_i heq
    · rename_i d sep rest
      have hsep := hnoSep sep (by rw [heq]; exact List.mem_cons_of_mem _ (List.mem_cons_of_mem _ List.mem_cons_self))
      simp [hsep]
    · rfl
  have htakeAll : fullStr.toList.takeWhile (fun c => !isPathSep c) = fullStr.toList := by
    simpa using takeWhile_append_of_all (fun c => !isPathSep c) fullStr.toList [] hnotSep
  have hafter : afterLastAt fullStr.toList = host.toList := by
    unfold afterLastAt
    have hshape : fullStr.toList = user.toList ++ '@' :: host.toList := by
      simp [fullStr, String.toList_append, List.append_assoc]
    rw [hshape]
    have hrev : (user.toList ++ '@' :: host.toList).reverse =
        host.toList.reverse ++ '@' :: user.toList.reverse := by
      simp [List.reverse_append, List.append_assoc]
    rw [hrev]
    have hnoAt : ∀ c ∈ host.toList.reverse, (c != '@') = true :=
      fun c hc => by simp [(hhostClean c (List.mem_reverse.mp hc)).2.1]
    rw [takeWhile_append_of_all _ _ _ hnoAt]
    have hstop : ('@' :: user.toList.reverse).takeWhile (fun c => c != '@') = [] := rfl
    rw [hstop, List.append_nil, List.reverse_reverse]
  have hsplitNone : splitHostPortColon host.toList = none := by
    unfold splitHostPortColon
    have hnotBracket : ∀ rest, host.toList ≠ '[' :: rest := by
      intro rest heq
      exact (hhostClean '[' (by rw [heq]; exact List.mem_cons_self)).2.2.2.1 rfl
    split
    · rename_i rest heq; exact absurd heq (hnotBracket rest)
    · have hnoColon : ∀ c ∈ host.toList, (c != ':') = true :=
        fun c hc => by simp [(hhostClean c hc).2.2.1]
      have hdropH : host.toList.dropWhile (fun c => c != ':') = [] := by
        simpa using dropWhile_append_of_all (fun c => c != ':') host.toList [] hnoColon
      rw [hdropH]
  have hhasAt : fullStr.toList.contains '@' = true := by
    rw [List.contains_iff_mem]
    simp [fullStr, String.toList_append]
  have hneFull : fullStr.toList.isEmpty = false := by
    have hshape : fullStr.toList = user.toList ++ '@' :: host.toList := by
      simp [fullStr, String.toList_append, List.append_assoc]
    rw [hshape]
    cases user.toList <;> rfl
  unfold extractRepoFromRemoteUrl
  change extractRepoFromCleanedRemoteUrl
    (trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars fullStr.toList))) = none
  rw [cleanRemoteUrl_exact fullStr hnoWs hnoQf]
  unfold extractRepoFromCleanedRemoteUrl
  rw [splitSchemeAux_of_no_pathSep fullStr.toList [] hnoSep,
    hasSchemeSepBeforeSep_of_no_pathSep fullStr.toList hnoSep, hnoWin]
  dsimp only
  rw [htakeAll, hneFull, hhasAt]
  simp only [Bool.not_false, Bool.true_or, Bool.and_self, ↓reduceIte, hafter, hsplitNone]
  rfl

theorem stripWindowsDrive_append_slash (dirPath tail : List Char) :
    ∃ p : List Char,
      (match stripWindowsDrive (dirPath ++ '/' :: tail) with
        | some q => q
        | none => dirPath ++ '/' :: tail) =
        p ++ '/' :: tail := by
  cases hsw : stripWindowsDrive (dirPath ++ '/' :: tail) with
  | none => exact ⟨dirPath, rfl⟩
  | some q =>
    unfold stripWindowsDrive at hsw
    split at hsw
    · rename_i d sep rest heq
      split at hsw
      · rename_i hand
        cases hsw
        cases hdp : dirPath with
        | nil =>
          rw [hdp, List.nil_append] at heq
          have hd : '/' = d := (List.cons.inj heq).1
          rw [← hd] at hand
          cases hand
        | cons d0 ds0 =>
          cases ds0 with
          | nil =>
            rw [hdp] at heq
            simp only [List.cons_append, List.nil_append] at heq
            have hcol : '/' = ':' := (List.cons.inj (List.cons.inj heq).2).1
            cases hcol
          | cons d1 ds1 =>
            rw [hdp] at heq
            simp only [List.cons_append] at heq
            cases ds1 with
            | nil =>
              simp only [List.nil_append] at heq
              have hsep : sep = '/' := (List.cons.inj (List.cons.inj (List.cons.inj heq).2).2).1.symm
              have hrest : rest = tail := (List.cons.inj (List.cons.inj (List.cons.inj heq).2).2).2.symm
              exact ⟨[], by simp [hsep, hrest]⟩
            | cons d2 ds2 =>
              simp only [List.cons_append] at heq
              have hsep : sep = d2 := (List.cons.inj (List.cons.inj (List.cons.inj heq).2).2).1.symm
              have hrest : rest = ds2 ++ '/' :: tail :=
                (List.cons.inj (List.cons.inj (List.cons.inj heq).2).2).2.symm
              exact ⟨d2 :: ds2, by simp [hsep, hrest]⟩
      · cases hsw
    · cases hsw

theorem extractRepoFromLocalPath_append_repo (dirPath : List Char) (repo suffix : String)
    (hrepoValid : isValidProjectName repo = true)
    (hrepoNoDotGit : endsWithDotGit repo = false)
    (hsuffix : suffix = "" ∨ suffix = ".git") :
    extractRepoFromLocalPath (dirPath ++ '/' :: (repo ++ suffix).toList) = some repo := by
  have hrepoAll := isValidProjectName_all_projectChar hrepoValid
  have hrepoNe := isValidProjectName_ne_nil hrepoValid
  have hsegNoSep : ∀ c ∈ (repo ++ suffix).toList, isPathSep c = false := by
    intro c hc
    rw [String.toList_append, List.mem_append] at hc
    rcases hc with h1 | h2
    · exact isProjectChar_not_isPathSep c (hrepoAll c h1)
    · rcases hsuffix with rfl | rfl
      · cases h2
      · have hd : ∀ x ∈ ".git".toList, isPathSep x = false := (by decide); exact hd c h2
  have hsegNe : (repo ++ suffix).toList ≠ [] := by
    intro hnil
    rw [String.toList_append, List.append_eq_nil_iff] at hnil
    exact hrepoNe hnil.1
  have hsegNotDotGit : ((repo ++ suffix).toList == ['.', 'g', 'i', 't']) = false := by
    rw [beq_eq_false_iff_ne]
    rcases hsuffix with rfl | rfl
    · simp only [String.append_empty]
      intro heq
      unfold endsWithDotGit endsWithDotGitChars at hrepoNoDotGit
      rw [heq] at hrepoNoDotGit
      cases hrepoNoDotGit
    · rw [String.toList_append]
      intro heq
      have hlen := congrArg List.length heq
      have hdgLen : ".git".toList.length = 4 := rfl
      cases hrl : repo.toList with
      | nil => exact absurd hrl hrepoNe
      | cons _ _ =>
        rw [hrl] at hlen
        simp only [List.length_append, List.length_cons, List.length_nil, hdgLen] at hlen
        omega
  have hsegNotDrive : isWindowsDriveLabel (repo ++ suffix).toList = false := by
    unfold isWindowsDriveLabel
    split
    · rename_i d heq
      exfalso
      have hcolMem : ':' ∈ (repo ++ suffix).toList := by
        rw [heq]; exact List.mem_cons_of_mem _ List.mem_cons_self
      rw [String.toList_append, List.mem_append] at hcolMem
      rcases hcolMem with h1 | h2
      · exact (isProjectChar_not_colon_at ':' (hrepoAll ':' h1)).1 rfl
      · rcases hsuffix with rfl | rfl
        · cases h2
        · exact absurd h2 (by decide)
    · rfl
  have hstrip : stripDotGitSuffixChars (repo ++ suffix).toList = repo.toList := by
    rcases hsuffix with rfl | rfl
    · simpa using stripDotGitSuffixChars_of_not_endsWithDotGit repo.toList hrepoNoDotGit
    · rw [String.toList_append]
      exact stripDotGitSuffixChars_append_dotGit repo.toList
  unfold extractRepoFromLocalPath
  obtain ⟨p, hp⟩ := stripWindowsDrive_append_slash dirPath (repo ++ suffix).toList
  dsimp only
  rw [hp, splitNonEmptyOn_append_sep isPathSep [] p (repo ++ suffix).toList '/' rfl,
    splitNonEmptyOn_of_no_pred isPathSep [] _ hsegNoSep]
  have hne : ((repo ++ suffix).toList).isEmpty = false := by
    cases hl : (repo ++ suffix).toList with
    | nil => exact absurd hl hsegNe
    | cons _ _ => rfl
  rw [List.reverse_nil, List.nil_append, hne]
  simp only [Bool.false_eq_true, ↓reduceIte, List.reverse_append, List.reverse_cons,
    List.reverse_nil, List.nil_append, List.singleton_append,
    hsegNotDotGit, hsegNotDrive, Bool.and_false, hstrip, String.ofList_toList]
  exact sanitizeProjectCandidate_of_valid hrepoValid

theorem extractRepoFromRemoteUrl_file_url
    (dirPath repo suffix : String)
    (hdirClean : ∀ c ∈ dirPath.toList, c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hrepoValid : isValidProjectName repo = true)
    (hrepoNoDotGit : endsWithDotGit repo = false)
    (hsuffix : suffix = "" ∨ suffix = ".git") :
    extractRepoFromRemoteUrl ("file:///" ++ dirPath ++ "/" ++ repo ++ suffix) = some repo := by
  have hrepoAll := isValidProjectName_all_projectChar hrepoValid
  let fullStr := "file:///" ++ dirPath ++ "/" ++ repo ++ suffix
  have hnoWs : ∀ c ∈ fullStr.toList, isAsciiWs c = false := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with (((h1 | h2) | h3) | h4) | h5
    · have h : ∀ x ∈ "file:///".toList, isAsciiWs x = false := (by decide); exact h c h1
    · exact (hdirClean c h2).2.2
    · have h : ∀ x ∈ "/".toList, isAsciiWs x = false := (by decide); exact h c h3
    · exact isProjectChar_not_isAsciiWs c (hrepoAll c h4)
    · rcases hsuffix with rfl | rfl
      · cases h5
      · have h : ∀ x ∈ ".git".toList, isAsciiWs x = false := (by decide); exact h c h5
  have hnoQf : ∀ c ∈ fullStr.toList, c ≠ '?' ∧ c ≠ '#' := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with (((h1 | h2) | h3) | h4) | h5
    · have h : ∀ x ∈ "file:///".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h1
    · exact ⟨(hdirClean c h2).1, (hdirClean c h2).2.1⟩
    · have h : ∀ x ∈ "/".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h3
    · exact isProjectChar_not_qf c (hrepoAll c h4)
    · rcases hsuffix with rfl | rfl
      · cases h5
      · have h : ∀ x ∈ ".git".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h5
  unfold extractRepoFromRemoteUrl
  change extractRepoFromCleanedRemoteUrl
    (trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars fullStr.toList))) = some repo
  rw [cleanRemoteUrl_exact fullStr hnoWs hnoQf]
  unfold extractRepoFromCleanedRemoteUrl
  have hshape :
      fullStr.toList =
        "file".toList ++ ':' :: '/' :: '/' :: ('/' :: (dirPath.toList ++ '/' :: (repo ++ suffix).toList)) := by
    simp [fullStr, String.toList_append, List.append_assoc]
  rw [hshape, splitSchemeAux_valid_scheme "file" _ (by decide) (by decide) (by decide)]
  dsimp only
  have hdrop : dropAuthority ('/' :: (dirPath.toList ++ '/' :: (repo ++ suffix).toList)) =
      some (dirPath.toList ++ '/' :: (repo ++ suffix).toList) := rfl
  rw [hdrop]
  have hfile : isFileScheme "file" = true := rfl
  simp only [hfile, ↓reduceIte]
  exact extractRepoFromLocalPath_append_repo dirPath.toList repo suffix hrepoValid hrepoNoDotGit hsuffix

theorem extractRepoFromRemoteUrl_local_abs_path
    (dirPath repo suffix : String)
    (hdirClean : ∀ c ∈ dirPath.toList, c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hrepoValid : isValidProjectName repo = true)
    (hrepoNoDotGit : endsWithDotGit repo = false)
    (hsuffix : suffix = "" ∨ suffix = ".git") :
    extractRepoFromRemoteUrl ("/" ++ dirPath ++ "/" ++ repo ++ suffix) = some repo := by
  have hrepoAll := isValidProjectName_all_projectChar hrepoValid
  let fullStr := "/" ++ dirPath ++ "/" ++ repo ++ suffix
  have hnoWs : ∀ c ∈ fullStr.toList, isAsciiWs c = false := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with (((h1 | h2) | h3) | h4) | h5
    · have h : ∀ x ∈ "/".toList, isAsciiWs x = false := (by decide); exact h c h1
    · exact (hdirClean c h2).2.2
    · have h : ∀ x ∈ "/".toList, isAsciiWs x = false := (by decide); exact h c h3
    · exact isProjectChar_not_isAsciiWs c (hrepoAll c h4)
    · rcases hsuffix with rfl | rfl
      · cases h5
      · have h : ∀ x ∈ ".git".toList, isAsciiWs x = false := (by decide); exact h c h5
  have hnoQf : ∀ c ∈ fullStr.toList, c ≠ '?' ∧ c ≠ '#' := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with (((h1 | h2) | h3) | h4) | h5
    · have h : ∀ x ∈ "/".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h1
    · exact ⟨(hdirClean c h2).1, (hdirClean c h2).2.1⟩
    · have h : ∀ x ∈ "/".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h3
    · exact isProjectChar_not_qf c (hrepoAll c h4)
    · rcases hsuffix with rfl | rfl
      · cases h5
      · have h : ∀ x ∈ ".git".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h5
  unfold extractRepoFromRemoteUrl
  change extractRepoFromCleanedRemoteUrl
    (trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars fullStr.toList))) = some repo
  rw [cleanRemoteUrl_exact fullStr hnoWs hnoQf]
  have hshape : fullStr.toList = '/' :: (dirPath.toList ++ '/' :: (repo ++ suffix).toList) := by
    simp [fullStr, String.toList_append, List.append_assoc]
  unfold extractRepoFromCleanedRemoteUrl
  rw [hshape]
  have hnoScheme : splitSchemeAux [] ('/' :: (dirPath.toList ++ '/' :: (repo ++ suffix).toList)) = none := rfl
  have hnoBefore : hasSchemeSepBeforeSep ('/' :: (dirPath.toList ++ '/' :: (repo ++ suffix).toList)) = false := rfl
  have hnoWin : stripWindowsDrive ('/' :: (dirPath.toList ++ '/' :: (repo ++ suffix).toList)) = none := by
    unfold stripWindowsDrive
    split <;> rename_i heq
    · have hd : '/' = _ := (List.cons.inj heq).1
      rw [← hd]
      rfl
    · rfl
  have hheadEmpty : (('/' :: (dirPath.toList ++ '/' :: (repo ++ suffix).toList)).takeWhile (fun c => !isPathSep c)) = [] := rfl
  have hanySep : ('/' :: (dirPath.toList ++ '/' :: (repo ++ suffix).toList)).any isPathSep = true := rfl
  rw [hnoScheme, hnoBefore, hnoWin]
  dsimp only
  rw [hheadEmpty, hanySep]
  simp only [List.isEmpty_nil, Bool.not_true, Bool.false_and, Bool.false_eq_true, ↓reduceIte,
    Bool.true_or]
  have hcons : ('/' :: (dirPath.toList ++ '/' :: (repo ++ suffix).toList)) =
      ('/' :: dirPath.toList) ++ '/' :: (repo ++ suffix).toList := rfl
  rw [hcons]
  exact extractRepoFromLocalPath_append_repo ('/' :: dirPath.toList) repo suffix hrepoValid hrepoNoDotGit hsuffix

theorem extractRepoFromRemoteUrl_file_dotGit
    (dirPath repo : String)
    (hdirClean : ∀ c ∈ dirPath.toList, c ≠ '?' ∧ c ≠ '#' ∧ isAsciiWs c = false)
    (hrepoValid : isValidProjectName repo = true) :
    extractRepoFromRemoteUrl ("file:///" ++ dirPath ++ "/" ++ repo ++ "/.git") = some repo := by
  have hrepoAll := isValidProjectName_all_projectChar hrepoValid
  have hrepoNe := isValidProjectName_ne_nil hrepoValid
  let fullStr := "file:///" ++ dirPath ++ "/" ++ repo ++ "/.git"
  have hnoWs : ∀ c ∈ fullStr.toList, isAsciiWs c = false := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with (((h1 | h2) | h3) | h4) | h5
    · have h : ∀ x ∈ "file:///".toList, isAsciiWs x = false := (by decide); exact h c h1
    · exact (hdirClean c h2).2.2
    · have h : ∀ x ∈ "/".toList, isAsciiWs x = false := (by decide); exact h c h3
    · exact isProjectChar_not_isAsciiWs c (hrepoAll c h4)
    · have h : ∀ x ∈ "/.git".toList, isAsciiWs x = false := (by decide); exact h c h5
  have hnoQf : ∀ c ∈ fullStr.toList, c ≠ '?' ∧ c ≠ '#' := by
    intro c hc
    simp only [fullStr, String.toList_append, List.mem_append] at hc
    rcases hc with (((h1 | h2) | h3) | h4) | h5
    · have h : ∀ x ∈ "file:///".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h1
    · exact ⟨(hdirClean c h2).1, (hdirClean c h2).2.1⟩
    · have h : ∀ x ∈ "/".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h3
    · exact isProjectChar_not_qf c (hrepoAll c h4)
    · have h : ∀ x ∈ "/.git".toList, x ≠ '?' ∧ x ≠ '#' := (by decide); exact h c h5
  unfold extractRepoFromRemoteUrl
  change extractRepoFromCleanedRemoteUrl
    (trimAsciiWsChars (stripQueryAndFragment (trimAsciiWsChars fullStr.toList))) = some repo
  rw [cleanRemoteUrl_exact fullStr hnoWs hnoQf]
  unfold extractRepoFromCleanedRemoteUrl
  have hshape :
      fullStr.toList =
        "file".toList ++ ':' :: '/' :: '/' :: ('/' :: (dirPath.toList ++ '/' :: (repo.toList ++ '/' :: ['.', 'g', 'i', 't']))) := by
    simp [fullStr, String.toList_append, List.append_assoc]
  rw [hshape, splitSchemeAux_valid_scheme "file" _ (by decide) (by decide) (by decide)]
  dsimp only
  have hdrop : dropAuthority ('/' :: (dirPath.toList ++ '/' :: (repo.toList ++ '/' :: ['.', 'g', 'i', 't']))) =
      some (dirPath.toList ++ '/' :: (repo.toList ++ '/' :: ['.', 'g', 'i', 't'])) := rfl
  rw [hdrop]
  have hfile : isFileScheme "file" = true := rfl
  simp only [hfile, ↓reduceIte]
  unfold extractRepoFromLocalPath
  obtain ⟨p, hp⟩ := stripWindowsDrive_append_slash dirPath.toList (repo.toList ++ '/' :: ['.', 'g', 'i', 't'])
  dsimp only
  rw [hp, splitNonEmptyOn_append_sep isPathSep [] p (repo.toList ++ '/' :: ['.', 'g', 'i', 't']) '/' rfl,
    splitNonEmptyOn_append_sep isPathSep [] repo.toList ['.', 'g', 'i', 't'] '/' rfl]
  have hrepoNoSep : ∀ c ∈ repo.toList, isPathSep c = false :=
    fun c hc => isProjectChar_not_isPathSep c (hrepoAll c hc)
  have hrepoNotEmpty : repo.toList.isEmpty = false := by
    cases hl : repo.toList with
    | nil => exact absurd hl hrepoNe
    | cons _ _ => rfl
  have hdg : splitNonEmptyOn isPathSep [] ['.', 'g', 'i', 't'] = [['.', 'g', 'i', 't']] := rfl
  rw [splitNonEmptyOn_of_no_pred isPathSep [] repo.toList hrepoNoSep, List.reverse_nil, List.nil_append,
    hrepoNotEmpty, hdg]
  simp only [Bool.false_eq_true, ↓reduceIte, List.reverse_append, List.reverse_cons,
    List.reverse_nil, List.nil_append, List.cons_append]
  have hdgEq : (['.', 'g', 'i', 't'] == ['.', 'g', 'i', 't']) = true := rfl
  simp only [hdgEq, ↓reduceIte]
  have hrepoNotDrive : isWindowsDriveLabel repo.toList = false := by
    unfold isWindowsDriveLabel
    split
    · rename_i d heq
      exfalso
      have hcolMem : ':' ∈ repo.toList := by rw [heq]; exact List.mem_cons_of_mem _ List.mem_cons_self
      exact (isProjectChar_not_colon_at ':' (hrepoAll ':' hcolMem)).1 rfl
    · rfl
  simp only [hrepoNotDrive, Bool.and_false, Bool.false_eq_true, ↓reduceIte, String.ofList_toList]
  exact sanitizeProjectCandidate_of_valid hrepoValid

theorem deriveDefaultProjectName_of_not_endsWithDotGit_with_remote
    (commonDir remoteUrl repo : String) (cwdBase? : Option String)
    (hbare : gitCommonDirEndsWithDotGit commonDir = false)
    (hremote : extractRepoFromRemoteUrl remoteUrl = some repo) :
    deriveDefaultProjectName (some commonDir) (some remoteUrl) cwdBase? = repo := by
  unfold deriveDefaultProjectName
  simp [hbare, hremote]

theorem deriveDefaultProjectName_bare_with_remote
    (prefixPath bareName remoteUrl repo : String)
    (cwdBase? : Option String)
    (hne : bareName.toList ≠ [])
    (hnoSep : ∀ c ∈ bareName.toList, isPathSep c = false)
    (hremote : extractRepoFromRemoteUrl remoteUrl = some repo) :
    deriveDefaultProjectName
      (some (prefixPath ++ "/" ++ bareName ++ ".git")) (some remoteUrl) cwdBase? = repo :=
  deriveDefaultProjectName_of_not_endsWithDotGit_with_remote
    (prefixPath ++ "/" ++ bareName ++ ".git") remoteUrl repo cwdBase?
    (gitCommonDirEndsWithDotGit_bare prefixPath bareName hne hnoSep) hremote

theorem deriveDefaultProjectName_wrap_ws_commonDir
    (leadWs commonDir trailWs : String) (remoteUrl? cwdBase? : Option String)
    (hlead : ∀ c ∈ leadWs.toList, isAsciiWs c = true)
    (htrail : ∀ c ∈ trailWs.toList, isAsciiWs c = true) :
    deriveDefaultProjectName (some (leadWs ++ commonDir ++ trailWs)) remoteUrl? cwdBase? =
      deriveDefaultProjectName (some commonDir) remoteUrl? cwdBase? := by
  unfold deriveDefaultProjectName
  dsimp only
  rw [gitCommonDirEndsWithDotGit_wrap_ws leadWs commonDir trailWs hlead htrail,
    extractRepoFromGitCommonDir_wrap_ws leadWs commonDir trailWs hlead htrail]

theorem deriveDefaultProjectName_wrap_ws_remoteUrl
    (gitCommonDir? : Option String) (leadWs remoteUrl trailWs : String) (cwdBase? : Option String)
    (hlead : ∀ c ∈ leadWs.toList, isAsciiWs c = true)
    (htrail : ∀ c ∈ trailWs.toList, isAsciiWs c = true) :
    deriveDefaultProjectName gitCommonDir? (some (leadWs ++ remoteUrl ++ trailWs)) cwdBase? =
      deriveDefaultProjectName gitCommonDir? (some remoteUrl) cwdBase? := by
  unfold deriveDefaultProjectName
  cases gitCommonDir? with
  | none => rfl
  | some commonDir =>
    dsimp only
    split
    · rfl
    · simp only [Option.bind_some,
        extractRepoFromRemoteUrl_wrap_ws leadWs remoteUrl trailWs hlead htrail]

theorem deriveDefaultProjectName_outside_git
    (remoteUrl? cwdBase? : Option String) :
    deriveDefaultProjectName none remoteUrl? cwdBase? =
      sanitizeProjectName (cwdBase?.getD "unknown") := rfl

theorem deriveDefaultProjectName_bare_no_remote
    (commonDir : String) (cwdBase? : Option String)
    (hbare : gitCommonDirEndsWithDotGit commonDir = false) :
    deriveDefaultProjectName (some commonDir) none cwdBase? =
      sanitizeProjectName (cwdBase?.getD "unknown") := by
  unfold deriveDefaultProjectName
  simp [hbare]

theorem deriveDefaultProjectName_bare_invalid_remote
    (commonDir remoteUrl : String) (cwdBase? : Option String)
    (hbare : gitCommonDirEndsWithDotGit commonDir = false)
    (hnone : extractRepoFromRemoteUrl remoteUrl = none) :
    deriveDefaultProjectName (some commonDir) (some remoteUrl) cwdBase? =
      sanitizeProjectName (cwdBase?.getD "unknown") := by
  unfold deriveDefaultProjectName
  simp [hbare, hnone]

theorem deriveDefaultProjectName_nonBare_invalid_commonDir
    (commonDir : String) (remoteUrl? cwdBase? : Option String)
    (hnonBare : gitCommonDirEndsWithDotGit commonDir = true)
    (hnone : extractRepoFromGitCommonDir commonDir = none) :
    deriveDefaultProjectName (some commonDir) remoteUrl? cwdBase? =
      sanitizeProjectName (cwdBase?.getD "unknown") := by
  unfold deriveDefaultProjectName
  simp [hnonBare, hnone]

end HardToVary.Project
