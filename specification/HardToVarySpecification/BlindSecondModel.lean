module

public import LeanIntent.Record
public import HardToVary.Types

public section

namespace HardToVarySpecification.BlindSecondModel

namespace ParseHeaderIntent

@[expose] def charsToString (cs : List Char) : String :=
  cs.foldl String.push ""

@[expose] def isHorizSpace (c : Char) : Bool :=
  c == ' ' || c == '\t'

@[expose] def trimLeftChars : List Char → List Char
  | [] => []
  | c :: cs => if isHorizSpace c then trimLeftChars cs else c :: cs

@[expose] def trimChars (cs : List Char) : List Char :=
  (trimLeftChars (trimLeftChars cs).reverse).reverse

@[expose] def trimHoriz (s : String) : String :=
  charsToString (trimChars s.toList)

@[expose] def stripCRChars (cs : List Char) : List Char :=
  match cs.reverse with
  | '\r' :: rest => rest.reverse
  | _ => cs

@[expose] def splitLinesAux (acc : List Char) : List Char → List (List Char)
  | [] => [acc.reverse]
  | '\n' :: rest => acc.reverse :: splitLinesAux [] rest
  | c :: rest => splitLinesAux (c :: acc) rest

@[expose] def splitLines (s : String) : List String :=
  (splitLinesAux [] s.toList).map (fun cs => charsToString (stripCRChars cs))

@[expose] def isBlankLine (line : String) : Bool :=
  trimHoriz line == ""

@[expose] def linesAfterOpeningFence (s : String) : Option (List String) :=
  match (splitLines s).dropWhile isBlankLine with
  | first :: rest =>
    if trimHoriz first == "```yaml" then some rest else none
  | [] => none

@[expose] def splitAtClosingFence : List String → Option (List String × List String)
  | [] => none
  | line :: rest =>
    if trimHoriz line == "```" then
      some ([], rest)
    else
      match splitAtClosingFence rest with
      | none => none
      | some (body, trailing) => some (line :: body, trailing)

@[expose] def takeUntilClosingFence : List String → List String
  | [] => []
  | line :: rest =>
    if trimHoriz line == "```" then []
    else line :: takeUntilClosingFence rest

@[expose] def extractClosedHeaderBody (s : String) : Option (List String) :=
  match linesAfterOpeningFence s with
  | none => none
  | some rest =>
    match splitAtClosingFence rest with
    | none => none
    | some (body, _) => some body

@[expose] def extractHeaderBodyPrefix (s : String) : Option (List String) :=
  (linesAfterOpeningFence s).map takeUntilClosingFence

@[expose] def splitFirstColonAux (acc : List Char) : List Char → Option (List Char × List Char)
  | [] => none
  | ':' :: rest => some (acc.reverse, rest)
  | c :: rest => splitFirstColonAux (c :: acc) rest

@[expose] def splitKeyValue (line : String) : Option (String × String) :=
  match splitFirstColonAux [] line.toList with
  | none => none
  | some (keyChars, valChars) =>
    let key := charsToString (trimChars keyChars)
    let val := charsToString (trimChars valChars)
    if key == "" then none else some (key, val)

@[expose] def nonBlankLines (lines : List String) : List String :=
  lines.filter (fun line => !isBlankLine line)

@[expose] def parsedEntries (lines : List String) : List (String × String) :=
  (nonBlankLines lines).filterMap splitKeyValue

@[expose] def requiredKeys : List String :=
  ["STATUS", "EXECUTED", "TOOLING", "OBLIGATIONS_DISCHARGED", "REPAIR_ROUNDS_USED"]

@[expose] def knownKeys : List String :=
  ["STATUS", "MODE", "EXECUTED", "TOOLING", "OBLIGATIONS_DISCHARGED", "REPAIR_ROUNDS_USED"]

@[expose] def keyCount (entries : List (String × String)) (key : String) : Nat :=
  (entries.filter (fun kv => kv.1 == key)).length

@[expose] def hasEntry (entries : List (String × String)) (key val : String) : Prop :=
  (key, val) ∈ entries

@[expose] def hasKey (entries : List (String × String)) (key : String) : Prop :=
  ∃ val, (key, val) ∈ entries

@[expose] def allLinesWellFormed (lines : List String) : Prop :=
  ∀ line ∈ nonBlankLines lines, ∃ kv, splitKeyValue line = some kv

@[expose] def parseStatusValue : String → Option HardToVary.Status
  | "VERIFIED" => some .verified
  | "PARTIAL" => some .partial_
  | "FAILED" => some .failed
  | _ => none

@[expose] def parseExecutedValue : String → Option Bool
  | "true" => some true
  | "false" => some false
  | _ => none

@[expose] def validToolingValue (val : String) : Prop :=
  val ≠ ""

@[expose] def parseObligationsValue : String → Option Nat
  | "0/5" => some 0
  | "1/5" => some 1
  | "2/5" => some 2
  | "3/5" => some 3
  | "4/5" => some 4
  | "5/5" => some 5
  | _ => none

@[expose] def parseRepairRoundsValue : String → Option Nat
  | "0/3" => some 0
  | "1/3" => some 1
  | "2/3" => some 2
  | "3/3" => some 3
  | _ => none

@[expose] def parseModeWithTokens (tokDed tokHyb val : String) : Option HardToVary.Mode :=
  if val == tokDed then some .formalProof
  else if val == tokHyb then some .empirical
  else none

@[expose] def validModeToken (tok : String) : Prop :=
  tok ≠ "" ∧
  trimHoriz tok = tok ∧
  '\n' ∉ tok.toList ∧
  '\r' ∉ tok.toList

@[expose] def validBaseEntries (body : List String) (h : HardToVary.Header) : Prop :=
  let entries := parsedEntries body
  allLinesWellFormed body ∧
  (∀ kv ∈ entries, kv.1 ∈ knownKeys) ∧
  (∀ k ∈ knownKeys, keyCount entries k ≤ 1) ∧
  (∀ k ∈ requiredKeys, keyCount entries k = 1) ∧
  (∃ v, hasEntry entries "STATUS" v ∧ parseStatusValue v = some h.status) ∧
  (∃ v, hasEntry entries "EXECUTED" v ∧ parseExecutedValue v = some h.executed) ∧
  (hasEntry entries "TOOLING" h.tooling ∧ validToolingValue h.tooling ∧
    (h.executed = false → h.tooling = "none")) ∧
  (∃ v, hasEntry entries "OBLIGATIONS_DISCHARGED" v ∧
    parseObligationsValue v = some h.obligationsDischarged) ∧
  (∃ v, hasEntry entries "REPAIR_ROUNDS_USED" v ∧
    parseRepairRoundsValue v = some h.repairRoundsUsed) ∧
  h.earlyStop = none

@[expose] def hasOpeningYamlFence (s : String) : Prop :=
  ∃ rest, linesAfterOpeningFence s = some rest

@[expose] def hasClosingFence (s : String) : Prop :=
  ∃ body, extractClosedHeaderBody s = some body

@[expose] def sameClosedHeaderBlock (s1 s2 : String) : Prop :=
  ∃ body, extractClosedHeaderBody s1 = some body ∧ extractClosedHeaderBody s2 = some body

@[expose] def distinctModeTokens (tokDed tokHyb : String) : Prop :=
  validModeToken tokDed ∧ validModeToken tokHyb ∧ tokDed ≠ tokHyb

@[expose] def validHeaderWithoutMode (s : String) (h : HardToVary.Header) : Prop :=
  ∃ body,
    extractClosedHeaderBody s = some body ∧
    validBaseEntries body h ∧
    ¬ hasKey (parsedEntries body) "MODE" ∧
    h.mode = .formalProof

@[expose] def validHeaderWithMode (tokDed tokHyb : String) (s : String) (h : HardToVary.Header) : Prop :=
  ∃ body val,
    extractClosedHeaderBody s = some body ∧
    validBaseEntries body h ∧
    hasEntry (parsedEntries body) "MODE" val ∧
    parseModeWithTokens tokDed tokHyb val = some h.mode

@[expose] def validExceptInvalidMode (tokDed tokHyb : String) (s : String) (val : String) : Prop :=
  ∃ body h,
    extractClosedHeaderBody s = some body ∧
    validBaseEntries body h ∧
    hasEntry (parsedEntries body) "MODE" val ∧
    val ≠ tokDed ∧ val ≠ tokHyb

@[expose] def headerMatchesClosedBlock (s : String) (h : HardToVary.Header) : Prop :=
  ∃ body,
    extractClosedHeaderBody s = some body ∧
    validBaseEntries body h ∧
    (¬ hasKey (parsedEntries body) "MODE" → h.mode = .formalProof)

@[expose] def malformedLineWitness (s : String) (badLine : String) : Prop :=
  ∃ body raw,
    extractHeaderBodyPrefix s = some body ∧
    raw ∈ nonBlankLines body ∧
    splitKeyValue raw = none ∧
    (badLine = raw ∨ badLine = trimHoriz raw)

@[expose] def unknownKeyWitness (s : String) (key : String) : Prop :=
  ∃ body val,
    extractHeaderBodyPrefix s = some body ∧
    hasEntry (parsedEntries body) key val ∧
    key ∉ knownKeys

@[expose] def duplicateKeyWitness (s : String) (key : String) : Prop :=
  ∃ body,
    extractHeaderBodyPrefix s = some body ∧
    keyCount (parsedEntries body) key ≥ 2

@[expose] def missingKeyWitness (s : String) (key : String) : Prop :=
  ∃ body,
    extractClosedHeaderBody s = some body ∧
    key ∈ requiredKeys ∧
    ¬ hasKey (parsedEntries body) key

@[expose] def invalidStatusWitness (s : String) (val : String) : Prop :=
  ∃ body,
    extractHeaderBodyPrefix s = some body ∧
    hasEntry (parsedEntries body) "STATUS" val ∧
    parseStatusValue val = none

@[expose] def invalidModeWitness (tokDed tokHyb : String) (s : String) (val : String) : Prop :=
  ∃ body,
    extractHeaderBodyPrefix s = some body ∧
    hasEntry (parsedEntries body) "MODE" val ∧
    val ≠ tokDed ∧ val ≠ tokHyb

@[expose] def invalidExecutedWitness (s : String) (val : String) : Prop :=
  ∃ body,
    extractHeaderBodyPrefix s = some body ∧
    hasEntry (parsedEntries body) "EXECUTED" val ∧
    parseExecutedValue val = none

@[expose] def invalidToolingWitness (s : String) (val : String) : Prop :=
  ∃ body,
    extractHeaderBodyPrefix s = some body ∧
    hasEntry (parsedEntries body) "TOOLING" val ∧
    ¬ validToolingValue val

@[expose] def unexecutedNonNoneToolingWitness (s : String) (val : String) : Prop :=
  ∃ body,
    extractHeaderBodyPrefix s = some body ∧
    hasEntry (parsedEntries body) "EXECUTED" "false" ∧
    hasEntry (parsedEntries body) "TOOLING" val ∧
    validToolingValue val ∧
    val ≠ "none"

@[expose] def invalidObligationsWitness (s : String) (val : String) : Prop :=
  ∃ body,
    extractHeaderBodyPrefix s = some body ∧
    hasEntry (parsedEntries body) "OBLIGATIONS_DISCHARGED" val ∧
    parseObligationsValue val = none

@[expose] def invalidRepairRoundsWitness (s : String) (val : String) : Prop :=
  ∃ body,
    extractHeaderBodyPrefix s = some body ∧
    hasEntry (parsedEntries body) "REPAIR_ROUNDS_USED" val ∧
    parseRepairRoundsValue val = none

@[expose] def parseHeaderIntent :
    LeanIntent.IntentRecord (String → Except HardToVary.HeaderError HardToVary.Header) where
  shape := LeanIntent.Shape.function String (fun _ => Except HardToVary.HeaderError HardToVary.Header)
  dom := []
  props := [
    { name := "requires_opening_yaml_fence"
      holds := fun parseHeader =>
        ∀ s, parseHeader s = .error .missingOpeningFence ↔ ¬ hasOpeningYamlFence s },
    { name := "requires_closing_fence"
      holds := fun parseHeader =>
        ∀ s,
          (parseHeader s = .error .missingClosingFence →
            hasOpeningYamlFence s ∧ ¬ hasClosingFence s) ∧
          (hasOpeningYamlFence s ∧ ¬ hasClosingFence s →
            ∀ h : HardToVary.Header, parseHeader s ≠ .ok h) },
    { name := "ignores_content_after_closing_fence"
      holds := fun parseHeader =>
        ∀ s1 s2, sameClosedHeaderBlock s1 s2 → parseHeader s1 = parseHeader s2 },
    { name := "accepts_valid_default_deductive_header"
      holds := fun parseHeader =>
        ∀ s h, validHeaderWithoutMode s h → parseHeader s = .ok h },
    { name := "accepts_and_validates_explicit_mode"
      holds := fun parseHeader =>
        ∃ tokDed tokHyb : String,
          distinctModeTokens tokDed tokHyb ∧
          (∀ s h, validHeaderWithMode tokDed tokHyb s h → parseHeader s = .ok h) ∧
          (∀ s val, validExceptInvalidMode tokDed tokHyb s val →
            parseHeader s = .error (.invalidMode val)) ∧
          (∀ s val, parseHeader s = .error (.invalidMode val) →
            invalidModeWitness tokDed tokHyb s val) },
    { name := "parsed_header_matches_valid_block"
      holds := fun parseHeader =>
        ∀ s h, parseHeader s = .ok h → headerMatchesClosedBlock s h },
    { name := "malformed_line_error_witnessed"
      holds := fun parseHeader =>
        ∀ s line, parseHeader s = .error (.malformedLine line) → malformedLineWitness s line },
    { name := "unknown_key_error_witnessed"
      holds := fun parseHeader =>
        ∀ s key, parseHeader s = .error (.unknownKey key) → unknownKeyWitness s key },
    { name := "duplicate_key_error_witnessed"
      holds := fun parseHeader =>
        ∀ s key, parseHeader s = .error (.duplicateKey key) → duplicateKeyWitness s key },
    { name := "missing_key_error_witnessed"
      holds := fun parseHeader =>
        ∀ s key, parseHeader s = .error (.missingKey key) → missingKeyWitness s key },
    { name := "invalid_status_error_witnessed"
      holds := fun parseHeader =>
        ∀ s val, parseHeader s = .error (.invalidStatus val) → invalidStatusWitness s val },
    { name := "invalid_executed_error_witnessed"
      holds := fun parseHeader =>
        ∀ s val, parseHeader s = .error (.invalidExecuted val) → invalidExecutedWitness s val },
    { name := "invalid_tooling_error_witnessed"
      holds := fun parseHeader =>
        ∀ s val, parseHeader s = .error (.invalidTooling val) → invalidToolingWitness s val },
    { name := "unexecuted_non_none_tooling_error_witnessed"
      holds := fun parseHeader =>
        ∀ s val, parseHeader s = .error (.unexecutedNonNoneTooling val) →
          unexecutedNonNoneToolingWitness s val },
    { name := "invalid_obligations_error_witnessed"
      holds := fun parseHeader =>
        ∀ s val, parseHeader s = .error (.invalidObligationsDischarged val) →
          invalidObligationsWitness s val },
    { name := "invalid_repair_rounds_error_witnessed"
      holds := fun parseHeader =>
        ∀ s val, parseHeader s = .error (.invalidRepairRoundsUsed val) →
          invalidRepairRoundsWitness s val }
  ]
  vocab := [
    { name := "hasOpeningYamlFence"
      Arg := String
      holds := hasOpeningYamlFence },
    { name := "hasClosingFence"
      Arg := String
      holds := hasClosingFence },
    { name := "sameClosedHeaderBlock"
      Arg := String × String
      holds := fun (s1, s2) => sameClosedHeaderBlock s1 s2 },
    { name := "validHeaderWithoutMode"
      Arg := String × HardToVary.Header
      holds := fun (s, h) => validHeaderWithoutMode s h },
    { name := "distinctModeTokens"
      Arg := String × String
      holds := fun (tokDed, tokHyb) => distinctModeTokens tokDed tokHyb },
    { name := "validHeaderWithMode"
      Arg := String × String × String × HardToVary.Header
      holds := fun (tokDed, tokHyb, s, h) => validHeaderWithMode tokDed tokHyb s h },
    { name := "validExceptInvalidMode"
      Arg := String × String × String × String
      holds := fun (tokDed, tokHyb, s, val) => validExceptInvalidMode tokDed tokHyb s val },
    { name := "invalidModeWitness"
      Arg := String × String × String × String
      holds := fun (tokDed, tokHyb, s, val) => invalidModeWitness tokDed tokHyb s val },
    { name := "headerMatchesClosedBlock"
      Arg := String × HardToVary.Header
      holds := fun (s, h) => headerMatchesClosedBlock s h },
    { name := "malformedLineWitness"
      Arg := String × String
      holds := fun (s, line) => malformedLineWitness s line },
    { name := "unknownKeyWitness"
      Arg := String × String
      holds := fun (s, key) => unknownKeyWitness s key },
    { name := "duplicateKeyWitness"
      Arg := String × String
      holds := fun (s, key) => duplicateKeyWitness s key },
    { name := "missingKeyWitness"
      Arg := String × String
      holds := fun (s, key) => missingKeyWitness s key },
    { name := "invalidStatusWitness"
      Arg := String × String
      holds := fun (s, val) => invalidStatusWitness s val },
    { name := "invalidExecutedWitness"
      Arg := String × String
      holds := fun (s, val) => invalidExecutedWitness s val },
    { name := "invalidToolingWitness"
      Arg := String × String
      holds := fun (s, val) => invalidToolingWitness s val },
    { name := "unexecutedNonNoneToolingWitness"
      Arg := String × String
      holds := fun (s, val) => unexecutedNonNoneToolingWitness s val },
    { name := "invalidObligationsWitness"
      Arg := String × String
      holds := fun (s, val) => invalidObligationsWitness s val },
    { name := "invalidRepairRoundsWitness"
      Arg := String × String
      holds := fun (s, val) => invalidRepairRoundsWitness s val }
  ]

end ParseHeaderIntent

namespace ParseSectionsIntent

@[expose] def ParseSections : Type :=
  String → Except HardToVary.SectionsError (List HardToVary.Section)

@[expose] def isWhitespaceChar (c : Char) : Bool :=
  c == ' ' || c == '\t' || c == '\n' || c == '\r'

@[expose] def isHorizontalSpace (c : Char) : Bool :=
  c == ' ' || c == '\t'

@[expose] def trimChars (cs : List Char) : List Char :=
  ((cs.dropWhile isWhitespaceChar).reverse.dropWhile isWhitespaceChar).reverse

@[expose] def stripLeadingHorizontalSpace (cs : List Char) : List Char :=
  cs.dropWhile isHorizontalSpace

@[expose] def splitLinesCharsAux : List Char → List Char → List (List Char)
  | [], acc => [acc.reverse]
  | '\n' :: rest, acc => acc.reverse :: splitLinesCharsAux rest []
  | '\r' :: '\n' :: rest, acc => acc.reverse :: splitLinesCharsAux rest []
  | c :: rest, acc => splitLinesCharsAux rest (c :: acc)

@[expose] def linesChars (s : String) : List (List Char) :=
  splitLinesCharsAux s.toList []

@[expose] def isBlank (s : String) : Prop :=
  trimChars s.toList = []

@[expose] def isBlankLf (s : String) : Prop :=
  isBlank s ∧ ¬ ('\r' ∈ s.toList)

@[expose] def hasContent (s : String) : Prop :=
  trimChars s.toList ≠ []

@[expose] def sameTrimmedContent (a b : String) : Prop :=
  trimChars a.toList = trimChars b.toList

@[expose] def noDuplicates {α : Type} : List α → Prop
  | [] => True
  | x :: xs => (∀ y ∈ xs, y ≠ x) ∧ noDuplicates xs

@[expose] def hasUniqueSectionKinds (sections : List HardToVary.Section) : Prop :=
  noDuplicates (sections.map HardToVary.Section.kind)

@[expose] def allSectionsHaveContent (sections : List HardToVary.Section) : Prop :=
  ∀ s ∈ sections, hasContent s.body

inductive FenceScanState where
  | outside
  | inside
  | ambiguous
  deriving @[expose] DecidableEq, @[expose] Repr

@[expose] def isTildeFenceLine (cs : List Char) : Bool :=
  match stripLeadingHorizontalSpace cs with
  | '~' :: '~' :: '~' :: _ => true
  | _ => false

@[expose] def isBacktickFencePrefix (cs : List Char) : Bool :=
  match stripLeadingHorizontalSpace cs with
  | '`' :: '`' :: '`' :: _ => true
  | _ => false

@[expose] def isAnyFenceMarkerLine (cs : List Char) : Bool :=
  isBacktickFencePrefix cs || isTildeFenceLine cs

@[expose] def isExactThreeBacktickOpen (cs : List Char) : Bool :=
  match cs with
  | '`' :: '`' :: '`' :: rest =>
      match rest with
      | '`' :: _ => false
      | _ => !rest.any (fun c => c == '`')
  | _ => false

@[expose] def isExactThreeBacktickClose (cs : List Char) : Bool :=
  match cs with
  | '`' :: '`' :: '`' :: rest =>
      rest.all (fun c => c == ' ' || c == '\t' || c == '\r')
  | _ => false

@[expose] def stepFenceState (st : FenceScanState) (cs : List Char) : FenceScanState :=
  match st with
  | .ambiguous => .ambiguous
  | .outside =>
      if isTildeFenceLine cs then
        .ambiguous
      else if isExactThreeBacktickOpen cs then
        .inside
      else if isBacktickFencePrefix cs then
        .ambiguous
      else
        .outside
  | .inside =>
      if isTildeFenceLine cs then
        .ambiguous
      else if isExactThreeBacktickClose cs then
        .outside
      else if isBacktickFencePrefix cs then
        .ambiguous
      else
        .inside

@[expose] def scanFenceLines : FenceScanState → List (List Char) → FenceScanState
  | st, [] => st
  | st, line :: rest => scanFenceLines (stepFenceState st line) rest

@[expose] def annotateFenceLines :
    FenceScanState → List (List Char) → List (FenceScanState × List Char)
  | _, [] => []
  | st, line :: rest => (st, line) :: annotateFenceLines (stepFenceState st line) rest

@[expose] def fenceStateOf (s : String) : FenceScanState :=
  scanFenceLines .outside (linesChars s)

@[expose] def hasUnclosedBacktickFence (s : String) : Prop :=
  fenceStateOf s = .inside

@[expose] def hasBalancedBacktickFences (s : String) : Prop :=
  fenceStateOf s = .outside

@[expose] def startsWithHashAfterSpaces (cs : List Char) : Bool :=
  match stripLeadingHorizontalSpace cs with
  | '#' :: _ => true
  | _ => false

@[expose] def isAtxHeadingAtLevel (lvl : Nat) (line : String) : Prop :=
  1 ≤ lvl ∧ lvl ≤ 6 ∧
  let cs := line.toList
  ¬ ('\n' ∈ cs) ∧ ¬ ('\r' ∈ cs) ∧
  cs.take lvl = List.replicate lvl '#' ∧
  match cs.drop lvl with
  | ' ' :: rest => trimChars rest ≠ []
  | _ => False

@[expose] def isAtxHeadingLine (line : String) : Prop :=
  ∃ lvl, isAtxHeadingAtLevel lvl line

@[expose] def isCanonicalAtxHeadingAtLevel (lvl : Nat) (line : String) : Prop :=
  1 ≤ lvl ∧ lvl ≤ 6 ∧
  let cs := line.toList
  ¬ ('\n' ∈ cs) ∧ ¬ ('\r' ∈ cs) ∧
  cs.take lvl = List.replicate lvl '#' ∧
  match cs.drop lvl with
  | ' ' :: c :: rest =>
      isWhitespaceChar c = false ∧
      trimChars (c :: rest) = c :: rest ∧
      ¬ ('#' ∈ c :: rest)
  | _ => False

@[expose] def isPlainBodyLine (line : String) : Prop :=
  let cs := line.toList
  ¬ ('\n' ∈ cs) ∧ ¬ ('\r' ∈ cs) ∧
  trimChars cs ≠ [] ∧
  startsWithHashAfterSpaces cs = false ∧
  isAnyFenceMarkerLine cs = false

@[expose] def isSafeSectionBody (body : String) : Prop :=
  hasContent body ∧
  ¬ ('\r' ∈ body.toList) ∧
  hasBalancedBacktickFences body ∧
  ∀ pair ∈ annotateFenceLines .outside (linesChars body),
    pair.1 = .outside → startsWithHashAfterSpaces pair.2 = false

@[expose] def recognizesHeading
    (f : ParseSections) (h : String) (k : HardToVary.SectionKind) : Prop :=
  isAtxHeadingLine h ∧
  ∀ body : String, isPlainBodyLine body →
    ∃ outBody, f (h ++ "\n" ++ body) = .ok [{ kind := k, body := outBody }] ∧
      sameTrimmedContent body outBody

@[expose] def lineRecognizedAs
    (f : ParseSections) (cs : List Char) (k : HardToVary.SectionKind) : Prop :=
  startsWithHashAfterSpaces cs = true ∧
  ∃ h : String, h.toList = cs ∧
    ∀ body : String, isPlainBodyLine body →
      ∃ outBody, f (h ++ "\n" ++ body) = .ok [{ kind := k, body := outBody }] ∧
        sameTrimmedContent body outBody

@[expose] def renderEntry (h body : String) : String :=
  if body = "" then h else h ++ "\n" ++ body

@[expose] def renderSections : List (String × HardToVary.SectionKind × String) → String
  | [] => ""
  | [(h, _, body)] => renderEntry h body
  | (h, _, body) :: rest => renderEntry h body ++ "\n" ++ renderSections rest

@[expose] def validSectionEntries
    (f : ParseSections) (entries : List (String × HardToVary.SectionKind × String)) : Prop :=
  noDuplicates (entries.map (fun e => e.2.1)) ∧
  ∀ entry ∈ entries,
    recognizesHeading f entry.1 entry.2.1 ∧ isSafeSectionBody entry.2.2

@[expose] def matchesEntries :
    List (String × HardToVary.SectionKind × String) → List HardToVary.Section → Prop
  | [], [] => True
  | (_, k, body) :: es, s :: ss =>
      s.kind = k ∧ sameTrimmedContent body s.body ∧ matchesEntries es ss
  | _, _ => False

@[expose] def hasTwoMatches {α : Type} (P : α → Prop) : List α → Prop
  | [] => False
  | x :: xs => (P x ∧ ∃ y ∈ xs, P y) ∨ hasTwoMatches P xs

@[expose] def hasRecognizedHeadingInInput
    (f : ParseSections) (input : String) (k : HardToVary.SectionKind) : Prop :=
  ∃ pair ∈ annotateFenceLines .outside (linesChars input),
    pair.1 ≠ .inside ∧ lineRecognizedAs f pair.2 k

@[expose] def bodyLinesAppearInInput (input body : String) : Prop :=
  ∀ line ∈ linesChars body,
    trimChars line ≠ [] →
    ∃ srcLine ∈ linesChars input, trimChars srcLine = trimChars line

@[expose] def hasDuplicateRecognizedHeading
    (f : ParseSections) (input : String) (k : HardToVary.SectionKind) : Prop :=
  hasTwoMatches
    (fun pair => pair.1 ≠ .inside ∧ lineRecognizedAs f pair.2 k)
    (annotateFenceLines .outside (linesChars input))

@[expose] def hasUnambiguousDuplicateHeading
    (f : ParseSections) (input : String) (k : HardToVary.SectionKind) : Prop :=
  hasTwoMatches
    (fun pair => pair.1 = .outside ∧ lineRecognizedAs f pair.2 k)
    (annotateFenceLines .outside (linesChars input))

@[expose] def usesHeadingLevel (f : ParseSections) (lvl : Nat) : Prop :=
  ∃ h k, isAtxHeadingAtLevel lvl h ∧ recognizesHeading f h k

@[expose] def isUnambiguousUnknownHeadingLine (f : ParseSections) (cs : List Char) : Prop :=
  ∃ lvl u, u.toList = cs ∧
    usesHeadingLevel f lvl ∧
    isCanonicalAtxHeadingAtLevel lvl u ∧
    ∀ k : HardToVary.SectionKind, ¬ recognizesHeading f u k

@[expose] def hasUnambiguousUnknownHeading (f : ParseSections) (input : String) : Prop :=
  ∃ pair ∈ annotateFenceLines .outside (linesChars input),
    pair.1 = .outside ∧ isUnambiguousUnknownHeadingLine f pair.2

@[expose] def matchesUnknownHeadingLine (cs : List Char) (msg : String) : Prop :=
  let rawTrimLower := (trimChars cs).map Char.toLower
  let afterHashes := trimChars ((stripLeadingHorizontalSpace cs).dropWhile (fun c => c == '#'))
  let afterHashesLower := afterHashes.map Char.toLower
  let noClosingHashes := trimChars (afterHashes.reverse.dropWhile (fun c => c == '#')).reverse
  let noClosingHashesLower := noClosingHashes.map Char.toLower
  let msgLower := (trimChars msg.toList).map Char.toLower
  msgLower = rawTrimLower ∨ msgLower = afterHashesLower ∨ msgLower = noClosingHashesLower

@[expose] def hasMatchingUnrecognizedHeading
    (f : ParseSections) (input msg : String) : Prop :=
  ∃ pair ∈ annotateFenceLines .outside (linesChars input),
    pair.1 ≠ .inside ∧
    startsWithHashAfterSpaces pair.2 = true ∧
    (∀ k : HardToVary.SectionKind, ¬ lineRecognizedAs f pair.2 k) ∧
    matchesUnknownHeadingLine pair.2 msg

@[expose] def isHeadingOutsideFence (pair : FenceScanState × List Char) : Bool :=
  match pair.1 with
  | .inside => false
  | _ => startsWithHashAfterSpaces pair.2

@[expose] def blankUntilNextHeadingOrEnd : List (FenceScanState × List Char) → Prop
  | [] => True
  | pair :: rest =>
      isHeadingOutsideFence pair = true ∨
        (trimChars pair.2 = [] ∧ blankUntilNextHeadingOrEnd rest)

@[expose] def hasEmptySectionInAnnotated
    (f : ParseSections) (k : HardToVary.SectionKind) :
    List (FenceScanState × List Char) → Prop
  | [] => False
  | pair :: rest =>
      (pair.1 ≠ .inside ∧ lineRecognizedAs f pair.2 k ∧ blankUntilNextHeadingOrEnd rest) ∨
      hasEmptySectionInAnnotated f k rest

@[expose] def hasEmptySectionForKind
    (f : ParseSections) (input : String) (k : HardToVary.SectionKind) : Prop :=
  hasEmptySectionInAnnotated f k (annotateFenceLines .outside (linesChars input))

@[expose] def isUnambiguousSectionBoundary
    (f : ParseSections) (pair : FenceScanState × List Char) : Prop :=
  pair.1 = .outside ∧
  ((∃ k, lineRecognizedAs f pair.2 k) ∨ isUnambiguousUnknownHeadingLine f pair.2)

@[expose] def blankUntilUnambiguousHeadingOrEnd (f : ParseSections) :
    List (FenceScanState × List Char) → Prop
  | [] => True
  | pair :: rest =>
      isUnambiguousSectionBoundary f pair ∨
        (trimChars pair.2 = [] ∧ blankUntilUnambiguousHeadingOrEnd f rest)

@[expose] def hasUnambiguousEmptySectionInAnnotated
    (f : ParseSections) (k : HardToVary.SectionKind) :
    List (FenceScanState × List Char) → Prop
  | [] => False
  | pair :: rest =>
      (pair.1 = .outside ∧
        lineRecognizedAs f pair.2 k ∧
        blankUntilUnambiguousHeadingOrEnd f rest) ∨
      hasUnambiguousEmptySectionInAnnotated f k rest

@[expose] def hasUnambiguousEmptySection
    (f : ParseSections) (input : String) (k : HardToVary.SectionKind) : Prop :=
  hasUnambiguousEmptySectionInAnnotated f k (annotateFenceLines .outside (linesChars input))

@[expose] def parseSectionsIntent : LeanIntent.IntentRecord ParseSections :=
  { shape := LeanIntent.Shape.function String
      (fun _ => Except HardToVary.SectionsError (List HardToVary.Section))
    dom := []
    props :=
      [ { name := "parsed sections have unique kinds"
          holds := fun f =>
            ∀ input sections, f input = .ok sections → hasUniqueSectionKinds sections },
        { name := "parsed sections have non-blank bodies"
          holds := fun f =>
            ∀ input sections, f input = .ok sections → allSectionsHaveContent sections },
        { name := "parsed sections come from the input without fabrication"
          holds := fun f =>
            ∀ input sections, f input = .ok sections →
              ∀ s ∈ sections,
                hasRecognizedHeadingInInput f input s.kind ∧
                bodyLinesAppearInInput input s.body },
        { name := "blank input parses to no sections"
          holds := fun f =>
            ∀ input, isBlank input → f input = .ok [] },
        { name := "every protocol section kind has a recognized heading"
          holds := fun f =>
            ∀ k : HardToVary.SectionKind, ∃ h : String, recognizesHeading f h k },
        { name := "well-formed sections parse in order preserving bodies and closed code fences"
          holds := fun f =>
            ∀ entries, validSectionEntries f entries →
              (∃ sections,
                f (renderSections entries) = .ok sections ∧
                matchesEntries entries sections) ∧
              (∀ lead, isBlankLf lead →
                ∃ sections,
                  f (lead ++ "\n" ++ renderSections entries) = .ok sections ∧
                  matchesEntries entries sections) },
        { name := "unclosed code fences fail closed"
          holds := fun f =>
            ∀ input sections, hasUnclosedBacktickFence input → f input ≠ .ok sections },
        { name := "duplicate section headings fail closed"
          holds := fun f =>
            ∀ input sections,
              (∃ k, hasUnambiguousDuplicateHeading f input k) →
              f input ≠ .ok sections },
        { name := "empty or blank section bodies fail closed"
          holds := fun f =>
            ∀ input sections,
              (∃ k, hasUnambiguousEmptySection f input k) →
              f input ≠ .ok sections },
        { name := "unrecognized section headings fail closed"
          holds := fun f =>
            ∀ input sections,
              hasUnambiguousUnknownHeading f input →
              f input ≠ .ok sections },
        { name := "unclosedCodeFence error only when code fences are not cleanly balanced"
          holds := fun f =>
            ∀ input,
              f input = .error .unclosedCodeFence →
              ¬ hasBalancedBacktickFences input },
        { name := "unknownHeading error truthfully names an unrecognized heading in the input"
          holds := fun f =>
            ∀ input msg,
              f input = .error (.unknownHeading msg) →
              hasMatchingUnrecognizedHeading f input msg },
        { name := "duplicateSection error truthfully names a duplicated section kind in the input"
          holds := fun f =>
            ∀ input k,
              f input = .error (.duplicateSection k) →
              hasDuplicateRecognizedHeading f input k },
        { name := "emptySectionBody error truthfully names a blank section in the input"
          holds := fun f =>
            ∀ input k,
              f input = .error (.emptySectionBody k) →
              hasEmptySectionForKind f input k } ]
    vocab :=
      [ { name := "hasUniqueSectionKinds"
          Arg := List HardToVary.Section
          holds := hasUniqueSectionKinds },
        { name := "allSectionsHaveContent"
          Arg := List HardToVary.Section
          holds := allSectionsHaveContent },
        { name := "hasContent"
          Arg := String
          holds := hasContent },
        { name := "isBlank"
          Arg := String
          holds := isBlank },
        { name := "isBlankLf"
          Arg := String
          holds := isBlankLf },
        { name := "sameTrimmedContent"
          Arg := String × String
          holds := fun p => sameTrimmedContent p.1 p.2 },
        { name := "hasRecognizedHeadingInInput"
          Arg := ParseSections × String × HardToVary.SectionKind
          holds := fun p => hasRecognizedHeadingInInput p.1 p.2.1 p.2.2 },
        { name := "bodyLinesAppearInInput"
          Arg := String × String
          holds := fun p => bodyLinesAppearInInput p.1 p.2 },
        { name := "recognizesHeading"
          Arg := ParseSections × String × HardToVary.SectionKind
          holds := fun p => recognizesHeading p.1 p.2.1 p.2.2 },
        { name := "isSafeSectionBody"
          Arg := String
          holds := isSafeSectionBody },
        { name := "validSectionEntries"
          Arg := ParseSections × List (String × HardToVary.SectionKind × String)
          holds := fun p => validSectionEntries p.1 p.2 },
        { name := "matchesEntries"
          Arg := List (String × HardToVary.SectionKind × String) × List HardToVary.Section
          holds := fun p => matchesEntries p.1 p.2 },
        { name := "hasUnclosedBacktickFence"
          Arg := String
          holds := hasUnclosedBacktickFence },
        { name := "hasBalancedBacktickFences"
          Arg := String
          holds := hasBalancedBacktickFences },
        { name := "hasUnambiguousDuplicateHeading"
          Arg := ParseSections × String × HardToVary.SectionKind
          holds := fun p => hasUnambiguousDuplicateHeading p.1 p.2.1 p.2.2 },
        { name := "hasUnambiguousEmptySection"
          Arg := ParseSections × String × HardToVary.SectionKind
          holds := fun p => hasUnambiguousEmptySection p.1 p.2.1 p.2.2 },
        { name := "hasUnambiguousUnknownHeading"
          Arg := ParseSections × String
          holds := fun p => hasUnambiguousUnknownHeading p.1 p.2 },
        { name := "hasMatchingUnrecognizedHeading"
          Arg := ParseSections × String × String
          holds := fun p => hasMatchingUnrecognizedHeading p.1 p.2.1 p.2.2 },
        { name := "hasDuplicateRecognizedHeading"
          Arg := ParseSections × String × HardToVary.SectionKind
          holds := fun p => hasDuplicateRecognizedHeading p.1 p.2.1 p.2.2 },
        { name := "hasEmptySectionForKind"
          Arg := ParseSections × String × HardToVary.SectionKind
          holds := fun p => hasEmptySectionForKind p.1 p.2.1 p.2.2 } ] }

end ParseSectionsIntent

namespace ValidateReportIntent

@[expose] def dropLeadingWhitespace : List Char → List Char
  | [] => []
  | c :: rest =>
      match c.isWhitespace with
      | true => dropLeadingWhitespace rest
      | false => c :: rest

@[expose] def trimChars (cs : List Char) : List Char :=
  (dropLeadingWhitespace (dropLeadingWhitespace cs).reverse).reverse

@[expose] def countSectionKind : List HardToVary.Section → HardToVary.SectionKind → Nat
  | [], _ => 0
  | s :: rest, kind => (if s.kind = kind then 1 else 0) + countSectionKind rest kind

@[expose] def isRejected (res : Except HardToVary.ValidationError Unit) : Prop :=
  ∃ err, res = .error err

@[expose] def isAccepted (res : Except HardToVary.ValidationError Unit) : Prop :=
  res = .ok ()

@[expose] def obligationsInRange (count : Nat) : Prop :=
  count ≤ 5

@[expose] def repairRoundsInRange (rounds : Nat) : Prop :=
  rounds ≤ 3

@[expose] def isBlank (s : String) : Prop :=
  trimChars s.toList = []

@[expose] def isWellFormedTooling (s : String) : Prop :=
  ¬ isBlank s ∧ trimChars s.toList = s.toList ∧ (∀ c ∈ s.toList, c ≠ '\n' ∧ c ≠ '\r')

@[expose] def isNoneTooling (s : String) : Prop :=
  (trimChars s.toList).map Char.toLower = ['n', 'o', 'n', 'e']

@[expose] def hasSection (sections : List HardToVary.Section) (kind : HardToVary.SectionKind) : Prop :=
  ∃ s ∈ sections, s.kind = kind

@[expose] def hasDuplicateSection (sections : List HardToVary.Section) (kind : HardToVary.SectionKind) : Prop :=
  countSectionKind sections kind ≥ 2

@[expose] def hasEmptySectionBody (sections : List HardToVary.Section) (kind : HardToVary.SectionKind) : Prop :=
  ∃ s ∈ sections, s.kind = kind ∧ isBlank s.body

@[expose] def requiresSection (header : HardToVary.Header) : HardToVary.SectionKind → Prop
  | .framework => True
  | .executionEvidence => header.executed = true
  | .codePremiseChecks => header.mode = .empirical
  | .minimality => True
  | .localRigidity => header.mode = .formalProof
  | .novelReach => True
  | .trustedComputingBase => True
  | .globalLimits => True
  | .falsificationProtocol => True
  | .failClosedDiagnosis => header.status ≠ .verified
  | .iterationLog => False

@[expose] def errorWitnessesFault (r : HardToVary.Report) : HardToVary.ValidationError → Prop
  | .obligationsOutOfRange count =>
      r.header.obligationsDischarged = count ∧ ¬ obligationsInRange count
  | .repairRoundsOutOfRange rounds =>
      r.header.repairRoundsUsed = rounds ∧ ¬ repairRoundsInRange rounds
  | .invalidTooling value =>
      r.header.tooling = value ∧ ¬ isWellFormedTooling value
  | .unexecutedNonNoneTooling value =>
      r.header.tooling = value ∧ r.header.executed = false ∧ ¬ isNoneTooling value
  | .verifiedWithoutExecution =>
      r.header.status = .verified ∧ r.header.executed = false
  | .verifiedWithNoneTooling =>
      r.header.status = .verified ∧ isNoneTooling r.header.tooling
  | .verifiedIncompleteObligations count =>
      r.header.status = .verified ∧ r.header.obligationsDischarged = count ∧ count < 5
  | .nonVerifiedFullObligations status =>
      r.header.status = status ∧ status ≠ .verified ∧ r.header.obligationsDischarged = 5
  | .earlyStopOnVerified => False
  | .prematureFormalProofExit => False
  | .duplicateSection kind =>
      hasDuplicateSection r.sections kind
  | .emptySectionBody kind =>
      hasEmptySectionBody r.sections kind
  | .missingRequiredSection kind =>
      requiresSection r.header kind ∧ ¬ hasSection r.sections kind

@[expose] def isCompliantReport (r : HardToVary.Report) : Prop :=
  obligationsInRange r.header.obligationsDischarged ∧
  repairRoundsInRange r.header.repairRoundsUsed ∧
  isWellFormedTooling r.header.tooling ∧
  (r.header.executed = false → r.header.tooling = "none") ∧
  (r.header.executed = true → ¬ isNoneTooling r.header.tooling) ∧
  (r.header.status = .verified → r.header.executed = true) ∧
  (r.header.status = .verified ↔ r.header.obligationsDischarged = 5) ∧
  (∀ kind, ¬ hasDuplicateSection r.sections kind) ∧
  (∀ kind, ¬ hasEmptySectionBody r.sections kind) ∧
  (∀ kind, requiresSection r.header kind → hasSection r.sections kind)

@[expose] def validateReportIntent :
    LeanIntent.IntentRecord (HardToVary.Report → Except HardToVary.ValidationError Unit) :=
  { shape := LeanIntent.Shape.function HardToVary.Report (fun _ => Except HardToVary.ValidationError Unit)
    dom := []
    props :=
      [ { name := "rejects obligations discharged above 5"
          holds := fun validateReport =>
            ∀ r, ¬ obligationsInRange r.header.obligationsDischarged → isRejected (validateReport r) },
        { name := "rejects repair rounds above 3"
          holds := fun validateReport =>
            ∀ r, ¬ repairRoundsInRange r.header.repairRoundsUsed → isRejected (validateReport r) },
        { name := "rejects blank tooling"
          holds := fun validateReport =>
            ∀ r, isBlank r.header.tooling → isRejected (validateReport r) },
        { name := "rejects unexecuted reports claiming tooling other than none"
          holds := fun validateReport =>
            ∀ r, r.header.executed = false → ¬ isNoneTooling r.header.tooling → isRejected (validateReport r) },
        { name := "rejects verified reports without execution"
          holds := fun validateReport =>
            ∀ r, r.header.status = .verified → r.header.executed = false → isRejected (validateReport r) },
        { name := "rejects verified reports with none tooling"
          holds := fun validateReport =>
            ∀ r, r.header.status = .verified → isNoneTooling r.header.tooling → isRejected (validateReport r) },
        { name := "rejects verified reports with fewer than 5 obligations discharged"
          holds := fun validateReport =>
            ∀ r, r.header.status = .verified → r.header.obligationsDischarged < 5 → isRejected (validateReport r) },
        { name := "rejects non-verified reports claiming all 5 obligations discharged"
          holds := fun validateReport =>
            ∀ r, r.header.status ≠ .verified → r.header.obligationsDischarged = 5 → isRejected (validateReport r) },
        { name := "rejects reports with duplicate sections"
          holds := fun validateReport =>
            ∀ r kind, hasDuplicateSection r.sections kind → isRejected (validateReport r) },
        { name := "rejects reports with empty section bodies"
          holds := fun validateReport =>
            ∀ r kind, hasEmptySectionBody r.sections kind → isRejected (validateReport r) },
        { name := "requires locked explanatory framework section"
          holds := fun validateReport =>
            ∀ r, ¬ hasSection r.sections .framework → isRejected (validateReport r) },
        { name := "requires execution evidence section when tooling was executed"
          holds := fun validateReport =>
            ∀ r, r.header.executed = true → ¬ hasSection r.sections .executionEvidence → isRejected (validateReport r) },
        { name := "requires code premise checks section in hybrid pathology mode"
          holds := fun validateReport =>
            ∀ r, r.header.mode = .empirical → ¬ hasSection r.sections .codePremiseChecks → isRejected (validateReport r) },
        { name := "requires minimality section"
          holds := fun validateReport =>
            ∀ r, ¬ hasSection r.sections .minimality → isRejected (validateReport r) },
        { name := "requires local rigidity section in deductive mode"
          holds := fun validateReport =>
            ∀ r, r.header.mode = .formalProof → ¬ hasSection r.sections .localRigidity → isRejected (validateReport r) },
        { name := "requires novel reach section"
          holds := fun validateReport =>
            ∀ r, ¬ hasSection r.sections .novelReach → isRejected (validateReport r) },
        { name := "requires trusted computing base section"
          holds := fun validateReport =>
            ∀ r, ¬ hasSection r.sections .trustedComputingBase → isRejected (validateReport r) },
        { name := "requires global limits section"
          holds := fun validateReport =>
            ∀ r, ¬ hasSection r.sections .globalLimits → isRejected (validateReport r) },
        { name := "requires falsification protocol section"
          holds := fun validateReport =>
            ∀ r, ¬ hasSection r.sections .falsificationProtocol → isRejected (validateReport r) },
        { name := "requires fail-closed diagnosis section when status is partial or failed"
          holds := fun validateReport =>
            ∀ r, r.header.status ≠ .verified → ¬ hasSection r.sections .failClosedDiagnosis → isRejected (validateReport r) },
        { name := "reports only validation errors that witness an actual fault"
          holds := fun validateReport =>
            ∀ r err, validateReport r = .error err → errorWitnessesFault r err },
        { name := "accepts every compliant report"
          holds := fun validateReport =>
            ∀ r, isCompliantReport r → isAccepted (validateReport r) }
      ]
    vocab :=
      [ { name := "isRejected"
          Arg := Except HardToVary.ValidationError Unit
          holds := isRejected },
        { name := "isAccepted"
          Arg := Except HardToVary.ValidationError Unit
          holds := isAccepted },
        { name := "obligationsInRange"
          Arg := Nat
          holds := obligationsInRange },
        { name := "repairRoundsInRange"
          Arg := Nat
          holds := repairRoundsInRange },
        { name := "isBlank"
          Arg := String
          holds := isBlank },
        { name := "isWellFormedTooling"
          Arg := String
          holds := isWellFormedTooling },
        { name := "isNoneTooling"
          Arg := String
          holds := isNoneTooling },
        { name := "hasSection"
          Arg := List HardToVary.Section × HardToVary.SectionKind
          holds := fun p => hasSection p.1 p.2 },
        { name := "hasDuplicateSection"
          Arg := List HardToVary.Section × HardToVary.SectionKind
          holds := fun p => hasDuplicateSection p.1 p.2 },
        { name := "hasEmptySectionBody"
          Arg := List HardToVary.Section × HardToVary.SectionKind
          holds := fun p => hasEmptySectionBody p.1 p.2 },
        { name := "requiresSection"
          Arg := HardToVary.Header × HardToVary.SectionKind
          holds := fun p => requiresSection p.1 p.2 },
        { name := "errorWitnessesFault"
          Arg := HardToVary.Report × HardToVary.ValidationError
          holds := fun p => errorWitnessesFault p.1 p.2 },
        { name := "isCompliantReport"
          Arg := HardToVary.Report
          holds := isCompliantReport }
      ] }

end ValidateReportIntent

@[expose] def blindParseHeaderRecord :
    LeanIntent.IntentRecord (String → Except HardToVary.HeaderError HardToVary.Header) :=
  ParseHeaderIntent.parseHeaderIntent

@[expose] def blindParseSectionsRecord :
    LeanIntent.IntentRecord (String → Except HardToVary.SectionsError (List HardToVary.Section)) :=
  ParseSectionsIntent.parseSectionsIntent

@[expose] def blindValidateReportRecord :
    LeanIntent.IntentRecord (HardToVary.Report → Except HardToVary.ValidationError Unit) :=
  ValidateReportIntent.validateReportIntent

end HardToVarySpecification.BlindSecondModel
