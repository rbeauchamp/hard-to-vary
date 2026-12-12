module

@[expose] public section

namespace HardToVarySpecification.OwnersLogEntries

def ownersStmt : String :=
r###"lean-intent statement 1
kind owners
project hard-to-vary
id owners
date 2026-12-08
words 1
| Yes — that contract matches what I want hard-to-vary to enforce and leave out (owner confirmation 2026-12-08 09:12 PST)
principals 1
principal rbeauchamp
keys 0
no threshold
"###

def originStmt : String :=
r###"lean-intent statement 1
kind origin
project hard-to-vary
id origin-v010-contract
date 2026-12-08
words 1
| Yes — that contract matches what I want hard-to-vary to enforce and leave out (owner confirmation 2026-12-08 09:12 PST)
by rbeauchamp
as owner
record HardToVarySpecification
written by antigravity
had read 1
| SPEC.md, owner-words.md, and independent blind second model
adopted 1
| Owner-confirmed v0.1.0 specification restatement, Fork 1/2 decisions, FORMAL_PROOF/EMPIRICAL terminology, and bounded-iteration anti-quitting amendment
"###

def toolSpecVerifyStmt : String :=
r###"lean-intent statement 1
kind tool
project hard-to-vary
id tool-spec-check
date 2026-12-08
words 1
| Owner approved folding bounded-iteration anti-quitting (EARLY_STOP, Iteration Log, earlyStopOnVerified, prematureFormalProofExit) into v0.1.0 (2026-12-08 09:35 PST)
by rbeauchamp
as owner
record HardToVarySpecification
consequence specification build, regula lint, and spec-check
tool regula/lint + spec-check
measured
version v0.17.4 / v4.36.0
configuration 1
| standard-logical + spec-check
result 1
| zero findings across Cone, CodeAudit, Confirmation, Implementation, Required, Execution, and axioms
cost seconds
"###

def restatement_parseHeader : String :=
r###"lean-intent statement 1
kind answer
project hard-to-vary
id restatement-parseHeader
date 2026-12-12
words 1
| Owner-confirmed contract (2026-12-08) hardened for #21 (fail-closed fence closer latch), #22 (fail-closed CommonMark tilde/indented fences and indented/tab ## headings), and #24 (C0/DEL control character rejection)
by rbeauchamp
as owner
record HardToVarySpecification.Records.parseHeaderRecord
revision 1160
| # The intent record HardToVarySpecification.Records.parseHeaderRecord
| 
| Each statement is printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened. The plain words after it are written by a model and are trusted, not proved.
| 
| ## Shape
| 
| ### The subject
| 
| ```lean
| LeanIntent.Shape.function.{0} String (fun (a : String) => Except.{0, 0} HardToVary.HeaderError HardToVary.Header)
| ```
| 
| - **Requires:** parseHeader is a total pure function from String to Except HeaderError Header.
| - **Rules out:** Subjects with side effects, partiality, or another signature.
| - **Still allows:** Any total pure function of type String -> Except HeaderError Header.
| - **Freedom O5 leaves:** Fixes only the pure function signature.
| 
| ## Domain hypotheses
| 
| None.
| 
| ## Properties
| 
| ### ok_valid_header
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (input : String), ∀ (hdr : HardToVary.Header), @Eq.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f input) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header hdr) → HardToVarySpecification.Records.ValidHeader input hdr
| ```
| 
| - **Requires:** For every input and returned header, ok_valid_header requires ValidHeader input hdr: the input begins with a closed ```yaml ... ``` block whose lines are key-value pairs for the six required keys STATUS, MODE (FORMAL_PROOF or EMPIRICAL), EXECUTED, TOOLING, OBLIGATIONS_DISCHARGED, REPAIR_ROUNDS_USED plus optional EARLY_STOP (PROVED_IMPOSSIBLE or EXTERNAL_BLOCKER), with no duplicates, unknown keys, or malformed values, and with EXECUTED: false forcing TOOLING: none.
| - **Rules out:** Accepting unclosed or missing fences, missing MODE or other required keys, duplicate or unknown keys, invalid EARLY_STOP tokens, malformed field values (including C0/DEL control characters in TOOLING), or EXECUTED: false with non-none TOOLING.
| - **Still allows:** Any total parser that accepts valid six-key (or seven-key with optional EARLY_STOP) fenced YAML headers and returns the exact parsed Header.
| - **Freedom O5 leaves:** Fixes the returned Header uniquely whenever an input is accepted.
| 
| ### refusal_sound
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (input : String), ∀ (err : HardToVary.HeaderError), @Eq.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f input) (@Except.error.{0, 0} HardToVary.HeaderError HardToVary.Header err) → HardToVarySpecification.Records.HeaderRefusal input err
| ```
| 
| - **Requires:** For every input and returned HeaderError, refusal_sound requires HeaderRefusal input err to witness an actual header defect matching the error constructor.
| - **Rules out:** Refusing a valid header or returning a HeaderError whose defect does not hold of the input.
| - **Still allows:** Any deterministic error choice when an invalid input has multiple simultaneous header defects.
| - **Freedom O5 leaves:** When multiple HeaderRefusal causes hold on the same invalid input, any matching HeaderError constructor is permitted (HeaderFreedom).
| 
| ## Vocabulary
| 
| ### ValidHeader, a predicate over `Prod.{0, 0} String HardToVary.Header`
| 
| ```lean
| fun (p : Prod.{0, 0} String HardToVary.Header) => HardToVarySpecification.Records.ValidHeader (@Prod.fst.{0, 0} String HardToVary.Header p) (@Prod.snd.{0, 0} String HardToVary.Header p)
| ```
| 
| - **Requires:** ValidHeader holds of (input, hdr) iff input starts with a closed ```yaml block with no inner ``` fence, every body line parses as a valid key-value pair among the six required keys plus optional EARLY_STOP without duplicates, every field parses to the corresponding field of hdr (with omitted EARLY_STOP giving none), and executed = false implies tooling = "none".
| - **Rules out:** Headers omitting MODE or any other required key, headers with duplicate or unknown keys, invalid values including invalid EARLY_STOP, or unexecuted non-none tooling.
| - **Still allows:** Any well-formed six-key or seven-key fenced YAML header block with arbitrary trailing report lines after the closing fence.
| - **Freedom O5 leaves:** Predicate defining exact header acceptance and decoded Header value.
| 
| ### HeaderRefusal, a predicate over `Prod.{0, 0} String HardToVary.HeaderError`
| 
| ```lean
| fun (p : Prod.{0, 0} String HardToVary.HeaderError) => HardToVarySpecification.Records.HeaderRefusal (@Prod.fst.{0, 0} String HardToVary.HeaderError p) (@Prod.snd.{0, 0} String HardToVary.HeaderError p)
| ```
| 
| - **Requires:** HeaderRefusal holds of (input, err) iff err is one of the fourteen closed HeaderError constructors and its corresponding structural or value defect holds of input.
| - **Rules out:** Inventing errors not grounded in the input lines.
| - **Still allows:** Any matching error constructor among defects present in input.
| - **Freedom O5 leaves:** Predicate defining grounded error diagnostics.
| 
| ## Consequences
| 
| ### refuses five-key header omitting MODE, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (hdr : HardToVary.Header), @Ne.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f HardToVarySpecification.Comparison.fiveKeyHeaderInput) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header hdr)
| ```
| 
| - **Requires:** Any subject meeting parseHeaderRecord refuses a five-key header that omits MODE.
| - **Rules out:** Defaulting a missing MODE key to FORMAL_PROOF.
| - **Still allows:** Refusing with missingKey "MODE" or another holding HeaderRefusal.
| - **Freedom O5 leaves:** Owner-confirmed Fork 1 answer (2026-12-08): MODE is explicitly required in every header.
| 
| ### refuses invalid EARLY_STOP header value, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (hdr : HardToVary.Header), @Ne.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f HardToVarySpecification.Explanations.invalidEarlyStopHeaderInput) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header hdr)
| ```
| 
| - **Requires:** Any subject meeting parseHeaderRecord refuses a header whose optional EARLY_STOP value is not PROVED_IMPOSSIBLE or EXTERNAL_BLOCKER.
| - **Rules out:** Accepting unrecognized or free-text EARLY_STOP tokens.
| - **Still allows:** Refusing with invalidEarlyStop or another holding HeaderRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### accepts healthy six-key FORMAL_PROOF header, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => @Eq.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f HardToVarySpecification.Adequacy.sampleHeaderInput) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header HardToVarySpecification.Adequacy.sampleHeader)
| ```
| 
| - **Requires:** Any subject meeting parseHeaderRecord accepts sampleHeaderInput (with EARLY_STOP omitted) and returns sampleHeader.
| - **Rules out:** Refusing valid six-key FORMAL_PROOF headers.
| - **Still allows:** Exact decoding of valid six-key headers with earlyStop = none.
| - **Freedom O5 leaves:** Fixed uniquely to .ok sampleHeader.
| 
| ## Definitions the record's meaning reaches
| 
| These are not statements of the record: each is a declaration that a statement above depends on, or that says what it is for a subject to meet the record and for a consequence to hold of it as shown, with everything those depend on in turn. Each is printed in full: its type, a definition's value, or for a definition by structural or well-founded recursion the equation that determines it, and an inductive type's constructors, which for a structure are its fields; a theorem's proof and an opaque constant's value are not, since no term that uses them depends on more than their types. Their plain words are those of the statements that use them.
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### HardToVary.HeaderError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.HeaderError.missingOpeningFence
| 
| ```lean
| HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.missingClosingFence
| 
| ```lean
| HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.malformedLine
| 
| ```lean
| ∀ (line : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.unknownKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.duplicateKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.missingKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidStatus
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidMode
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidExecuted
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidObligationsDischarged
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidRepairRoundsUsed
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidEarlyStop
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVarySpecification.Records.ParseHeaderFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| String → Except.{0, 0} HardToVary.HeaderError HardToVary.Header
| ```
| 
| ### HardToVarySpecification.Records.ValidHeader
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (input : String), ∀ (hdr : HardToVary.Header), Prop
| ```
| 
| Its value:
| 
| ````lean
| fun (input : String) => fun (hdr : HardToVary.Header) => @Exists.{1} (List.{0} String) (fun (body : List.{0} String) => @Exists.{1} (List.{0} String) (fun (tail : List.{0} String) => @Exists.{1} (List.{0} (Prod.{0, 0} String String)) (fun (kvs : List.{0} (Prod.{0, 0} String String)) => @Exists.{1} String (fun (statusStr : String) => @Exists.{1} String (fun (modeStr : String) => @Exists.{1} String (fun (execStr : String) => @Exists.{1} String (fun (obStr : String) => @Exists.{1} String (fun (repStr : String) => And (@Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail))) (And (Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```")) (And (@Eq.{1} (List.{0} (Option.{0} (Prod.{0, 0} String String))) (@List.map.{0, 0} String (Option.{0} (Prod.{0, 0} String String)) HardToVarySpecification.Records.splitKeyValue body) (@List.map.{0, 0} (Prod.{0, 0} String String) (Option.{0} (Prod.{0, 0} String String)) (@Option.some.{0} (Prod.{0, 0} String String)) kvs)) (And (∀ (kv : Prod.{0, 0} String String), @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs kv → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) HardToVarySpecification.Records.allowedHeaderKeys (@Prod.fst.{0, 0} String String kv)) (And (@List.Nodup.{0} String (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) kvs)) (And (∀ (k : String), @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) HardToVarySpecification.Records.requiredHeaderKeys k → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) kvs) k) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "STATUS" statusStr)) (And (@Eq.{1} (Option.{0} HardToVary.Status) (HardToVarySpecification.Records.parseStatusValue statusStr) (@Option.some.{0} HardToVary.Status (HardToVary.Header.status hdr))) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "MODE" modeStr)) (And (@Eq.{1} (Option.{0} HardToVary.Mode) (HardToVarySpecification.Records.parseModeValue modeStr) (@Option.some.{0} HardToVary.Mode (HardToVary.Header.mode hdr))) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "EXECUTED" execStr)) (And (@Eq.{1} (Option.{0} Bool) (HardToVarySpecification.Records.parseExecutedValue execStr) (@Option.some.{0} Bool (HardToVary.Header.executed hdr))) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "TOOLING" (HardToVary.Header.tooling hdr))) (And (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling hdr)) (And (@Eq.{1} Bool (HardToVary.Header.executed hdr) Bool.false → @Eq.{1} String (HardToVary.Header.tooling hdr) "none") (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "OBLIGATIONS_DISCHARGED" obStr)) (And (@Eq.{1} (Option.{0} Nat) (HardToVarySpecification.Records.parseObligationsValue obStr) (@Option.some.{0} Nat (HardToVary.Header.obligationsDischarged hdr))) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "REPAIR_ROUNDS_USED" repStr)) (And (@Eq.{1} (Option.{0} Nat) (HardToVarySpecification.Records.parseRepairRoundsValue repStr) (@Option.some.{0} Nat (HardToVary.Header.repairRoundsUsed hdr))) (Or (And (Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) kvs) "EARLY_STOP")) (@Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop hdr) (@Option.none.{0} HardToVary.EarlyStopReason))) (@Exists.{1} String (fun (esStr : String) => @Exists.{1} HardToVary.EarlyStopReason (fun (es : HardToVary.EarlyStopReason) => And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "EARLY_STOP" esStr)) (And (@Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVarySpecification.Records.parseEarlyStopValue esStr) (@Option.some.{0} HardToVary.EarlyStopReason es)) (@Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop hdr) (@Option.some.{0} HardToVary.EarlyStopReason es)))))))))))))))))))))))))))))))))
| ````
| 
| ### HardToVarySpecification.Records.splitLines
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), List.{0} String
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @List.map.{0, 0} String String HardToVarySpecification.Records.stripTrailingCR (HardToVarySpecification.Records.splitLinesChars (@List.nil.{0} Char) (String.toList s))
| ```
| 
| ### HardToVarySpecification.Records.stripTrailingCR
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), String
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => HardToVarySpecification.Records.stripTrailingCR.match_1.{1} (fun (x : List.{0} Char) => String) (@List.reverse.{0} Char (String.toList s)) (fun (rest : List.{0} Char) => String.ofList (@List.reverse.{0} Char rest)) (fun (x : List.{0} Char) => s)
| ```
| 
| ### HardToVarySpecification.Records.stripTrailingCR.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 13)) rest)), ∀ (h_2 : ∀ (x_1 : List.{0} Char), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 13)) rest)) => fun (h_2 : ∀ (x_1 : List.{0} Char), motive x_1) => @HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 13))) (instDecidableEqChar head (Char.ofNat (nat_lit 13))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 13)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (h_1 tail) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 13)))) => h_2 (@List.cons.{0} Char head tail))) (fun (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{0} Char x)) => h_2 x)
| ```
| 
| ### HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1
| 
| A definition. It has the universe parameters u_1, u, in that order. Its type:
| 
| ```lean
| ∀ {α : Type u}, ∀ {motive : ∀ (t : List.{u} α), Sort u_1}, ∀ (t : List.{u} α), ∀ (cons : ∀ (head : α), ∀ (tail : List.{u} α), motive (@List.cons.{u} α head tail)), (∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α t)), motive t) → motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Type u} => fun {motive : ∀ (t : List.{u} α), Sort u_1} => fun (t : List.{u} α) => fun (cons : ∀ (head : α), ∀ (tail : List.{u} α), motive (@List.cons.{u} α head tail)) => @List.rec.{u_1, u} α (fun (x : List.{u} α) => (∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α x)), motive x) → motive x) (fun («else» : ∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α (@List.nil.{u} α))), motive (@List.nil.{u} α)) => «else» (@Nat.ne_of_beq_eq_false (Nat.land (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1))) (Nat.shiftRight (nat_lit 2) (nat_lit 0))) (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1))) (@Eq.refl.{1} Bool Bool.false))) (fun (head : α) => fun (tail : List.{u} α) => fun (tail_ih : (∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α tail)), motive tail) → motive tail) => fun («else» : ∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α (@List.cons.{u} α head tail))), motive (@List.cons.{u} α head tail)) => cons head tail) t
| ```
| 
| ### HardToVarySpecification.Records.splitLinesChars
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (acc : List.{0} Char), List.{0} Char → List.{0} String
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.splitLinesChars.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (acc : List.{0} Char), ∀ (x : List.{0} Char), @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLinesChars acc x) (HardToVarySpecification.Records.splitLinesChars.match_1.{1} (fun (x_1 : List.{0} Char) => List.{0} String) x (fun («_» : Unit) => @List.cons.{0} String (String.ofList (@List.reverse.{0} Char acc)) (@List.nil.{0} String)) (fun (rest : List.{0} Char) => @List.cons.{0} String (String.ofList (@List.reverse.{0} Char acc)) (HardToVarySpecification.Records.splitLinesChars (@List.nil.{0} Char) rest)) (fun (c : Char) => fun (rest : List.{0} Char) => HardToVarySpecification.Records.splitLinesChars (@List.cons.{0} Char c acc) rest))
| ```
| 
| The equation determines HardToVarySpecification.Records.splitLinesChars: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.splitLinesChars, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.splitLinesChars and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.splitLinesChars.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)), ∀ (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 10)) rest)), ∀ (h_3 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)) => fun (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 10)) rest)) => fun (h_3 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)) => @List.casesOn.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (h_1 Unit.unit) (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 10))) (instDecidableEqChar head (Char.ofNat (nat_lit 10))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 10)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (h_2 tail) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 10)))) => h_3 head tail))
| ```
| 
| ### HardToVarySpecification.Records.splitKeyValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (line : String), Option.{0} (Prod.{0, 0} String String)
| ```
| 
| Its value:
| 
| ```lean
| fun (line : String) => HardToVarySpecification.Records.splitKeyValueChars (@List.nil.{0} Char) (String.toList line)
| ```
| 
| ### HardToVarySpecification.Records.splitKeyValueChars
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (acc : List.{0} Char), List.{0} Char → Option.{0} (Prod.{0, 0} String String)
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.splitKeyValueChars.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (acc : List.{0} Char), ∀ (x : List.{0} Char), @Eq.{1} (Option.{0} (Prod.{0, 0} String String)) (HardToVarySpecification.Records.splitKeyValueChars acc x) (HardToVarySpecification.Records.splitKeyValueChars.match_1.{1} (fun (x_1 : List.{0} Char) => Option.{0} (Prod.{0, 0} String String)) x (fun («_» : Unit) => @Option.none.{0} (Prod.{0, 0} String String)) (fun (rest : List.{0} Char) => @ite.{1} (Option.{0} (Prod.{0, 0} String String)) (@Eq.{1} Bool (@List.isEmpty.{0} Char acc) Bool.true) (instDecidableEqBool (@List.isEmpty.{0} Char acc) Bool.true) (@Option.none.{0} (Prod.{0, 0} String String)) (@Option.some.{0} (Prod.{0, 0} String String) (@Prod.mk.{0, 0} String String (String.ofList (@List.reverse.{0} Char acc)) (String.ofList rest)))) (fun (tail : List.{0} Char) => @Option.none.{0} (Prod.{0, 0} String String)) (fun (c : Char) => fun (rest : List.{0} Char) => HardToVarySpecification.Records.splitKeyValueChars (@List.cons.{0} Char c acc) rest))
| ```
| 
| The equation determines HardToVarySpecification.Records.splitKeyValueChars: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.splitKeyValueChars, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.splitKeyValueChars and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.splitKeyValueChars.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)), ∀ (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) (@List.cons.{0} Char (Char.ofNat (nat_lit 32)) rest))), ∀ (h_3 : ∀ (tail : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) tail)), ∀ (h_4 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)) => fun (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) (@List.cons.{0} Char (Char.ofNat (nat_lit 32)) rest))) => fun (h_3 : ∀ (tail : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) tail)) => fun (h_4 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)) => @List.casesOn.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (h_1 Unit.unit) (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 58))) (instDecidableEqChar head (Char.ofNat (nat_lit 58))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 58)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (@HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) x_1)) tail (fun (x_1 : Char) => fun (x_2 : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) (@List.cons.{0} Char x_1 x_2))) (@Eq.{1} Char x_1 (Char.ofNat (nat_lit 32))) (instDecidableEqChar x_1 (Char.ofNat (nat_lit 32))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 32)) (fun (x_3 : Char) => motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) (@List.cons.{0} Char x_3 x_2))) (h_2 x_2) x_1) (fun (x_3 : Not (@Eq.{1} Char x_1 (Char.ofNat (nat_lit 32)))) => h_3 (@List.cons.{0} Char x_1 x_2))) (fun (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{0} Char tail)) => h_3 tail)) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 58)))) => h_4 head tail))
| ```
| 
| ### HardToVarySpecification.Records.allowedHeaderKeys
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| List.{0} String
| ```
| 
| Its value:
| 
| ```lean
| @HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) HardToVarySpecification.Records.requiredHeaderKeys (@List.cons.{0} String "EARLY_STOP" (@List.nil.{0} String))
| ```
| 
| ### HardToVarySpecification.Records.requiredHeaderKeys
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| List.{0} String
| ```
| 
| Its value:
| 
| ```lean
| @List.cons.{0} String "STATUS" (@List.cons.{0} String "MODE" (@List.cons.{0} String "EXECUTED" (@List.cons.{0} String "TOOLING" (@List.cons.{0} String "OBLIGATIONS_DISCHARGED" (@List.cons.{0} String "REPAIR_ROUNDS_USED" (@List.nil.{0} String))))))
| ```
| 
| ### HardToVarySpecification.Records.parseStatusValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} HardToVary.Status
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseStatusValue.match_1.{1} (fun (x_1 : String) => Option.{0} HardToVary.Status) x (fun («_» : Unit) => @Option.some.{0} HardToVary.Status HardToVary.Status.verified) (fun («_» : Unit) => @Option.some.{0} HardToVary.Status HardToVary.Status.partial_) (fun («_» : Unit) => @Option.some.{0} HardToVary.Status HardToVary.Status.failed) (fun (x_1 : String) => @Option.none.{0} HardToVary.Status)
| ```
| 
| ### HardToVarySpecification.Records.parseStatusValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "VERIFIED"), ∀ (h_2 : ∀ («_» : Unit), motive "PARTIAL"), ∀ (h_3 : ∀ («_» : Unit), motive "FAILED"), ∀ (h_4 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "VERIFIED") => fun (h_2 : ∀ («_» : Unit), motive "PARTIAL") => fun (h_3 : ∀ («_» : Unit), motive "FAILED") => fun (h_4 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "VERIFIED") (instDecidableEqString x "VERIFIED") (@Eq.ndrec_symm.{u_1, 1} String "VERIFIED" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "VERIFIED")) => @dite.{u_1} (motive x) (@Eq.{1} String x "PARTIAL") (instDecidableEqString x "PARTIAL") (@Eq.ndrec_symm.{u_1, 1} String "PARTIAL" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "PARTIAL")) => @dite.{u_1} (motive x) (@Eq.{1} String x "FAILED") (instDecidableEqString x "FAILED") (@Eq.ndrec_symm.{u_1, 1} String "FAILED" (fun (x_3 : String) => motive x_3) (h_3 Unit.unit) x) (fun (x_3 : Not (@Eq.{1} String x "FAILED")) => h_4 x)))
| ```
| 
| ### HardToVary.Header.status
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Status
| ```
| 
| ### HardToVarySpecification.Records.parseModeValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} HardToVary.Mode
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseModeValue.match_1.{1} (fun (x_1 : String) => Option.{0} HardToVary.Mode) x (fun («_» : Unit) => @Option.some.{0} HardToVary.Mode HardToVary.Mode.formalProof) (fun («_» : Unit) => @Option.some.{0} HardToVary.Mode HardToVary.Mode.empirical) (fun (x_1 : String) => @Option.none.{0} HardToVary.Mode)
| ```
| 
| ### HardToVarySpecification.Records.parseModeValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "FORMAL_PROOF"), ∀ (h_2 : ∀ («_» : Unit), motive "EMPIRICAL"), ∀ (h_3 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "FORMAL_PROOF") => fun (h_2 : ∀ («_» : Unit), motive "EMPIRICAL") => fun (h_3 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "FORMAL_PROOF") (instDecidableEqString x "FORMAL_PROOF") (@Eq.ndrec_symm.{u_1, 1} String "FORMAL_PROOF" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "FORMAL_PROOF")) => @dite.{u_1} (motive x) (@Eq.{1} String x "EMPIRICAL") (instDecidableEqString x "EMPIRICAL") (@Eq.ndrec_symm.{u_1, 1} String "EMPIRICAL" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "EMPIRICAL")) => h_3 x))
| ```
| 
| ### HardToVary.Header.mode
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Mode
| ```
| 
| ### HardToVarySpecification.Records.parseExecutedValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} Bool
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseExecutedValue.match_1.{1} (fun (x_1 : String) => Option.{0} Bool) x (fun («_» : Unit) => @Option.some.{0} Bool Bool.true) (fun («_» : Unit) => @Option.some.{0} Bool Bool.false) (fun (x_1 : String) => @Option.none.{0} Bool)
| ```
| 
| ### HardToVarySpecification.Records.parseExecutedValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "true"), ∀ (h_2 : ∀ («_» : Unit), motive "false"), ∀ (h_3 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "true") => fun (h_2 : ∀ («_» : Unit), motive "false") => fun (h_3 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "true") (instDecidableEqString x "true") (@Eq.ndrec_symm.{u_1, 1} String "true" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "true")) => @dite.{u_1} (motive x) (@Eq.{1} String x "false") (instDecidableEqString x "false") (@Eq.ndrec_symm.{u_1, 1} String "false" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "false")) => h_3 x))
| ```
| 
| ### HardToVary.Header.executed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 3, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Bool
| ```
| 
| ### HardToVary.Header.tooling
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 4, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), String
| ```
| 
| ### HardToVarySpecification.Records.ValidToolingString
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => And (@Ne.{1} String s "") (And (∀ (c : Char), @Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c → And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127))))) (And (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.head?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true)) (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.getLast?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true))))
| ```
| 
| ### HardToVarySpecification.Records.parseObligationsValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseObligationsValue.match_1.{1} (fun (x_1 : String) => Option.{0} Nat) x (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 4) (instOfNatNat (nat_lit 4)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (fun (x_1 : String) => @Option.none.{0} Nat)
| ```
| 
| ### HardToVarySpecification.Records.parseObligationsValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "0/5"), ∀ (h_2 : ∀ («_» : Unit), motive "1/5"), ∀ (h_3 : ∀ («_» : Unit), motive "2/5"), ∀ (h_4 : ∀ («_» : Unit), motive "3/5"), ∀ (h_5 : ∀ («_» : Unit), motive "4/5"), ∀ (h_6 : ∀ («_» : Unit), motive "5/5"), ∀ (h_7 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "0/5") => fun (h_2 : ∀ («_» : Unit), motive "1/5") => fun (h_3 : ∀ («_» : Unit), motive "2/5") => fun (h_4 : ∀ («_» : Unit), motive "3/5") => fun (h_5 : ∀ («_» : Unit), motive "4/5") => fun (h_6 : ∀ («_» : Unit), motive "5/5") => fun (h_7 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "0/5") (instDecidableEqString x "0/5") (@Eq.ndrec_symm.{u_1, 1} String "0/5" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "0/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "1/5") (instDecidableEqString x "1/5") (@Eq.ndrec_symm.{u_1, 1} String "1/5" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "1/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "2/5") (instDecidableEqString x "2/5") (@Eq.ndrec_symm.{u_1, 1} String "2/5" (fun (x_3 : String) => motive x_3) (h_3 Unit.unit) x) (fun (x_3 : Not (@Eq.{1} String x "2/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "3/5") (instDecidableEqString x "3/5") (@Eq.ndrec_symm.{u_1, 1} String "3/5" (fun (x_4 : String) => motive x_4) (h_4 Unit.unit) x) (fun (x_4 : Not (@Eq.{1} String x "3/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "4/5") (instDecidableEqString x "4/5") (@Eq.ndrec_symm.{u_1, 1} String "4/5" (fun (x_5 : String) => motive x_5) (h_5 Unit.unit) x) (fun (x_5 : Not (@Eq.{1} String x "4/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "5/5") (instDecidableEqString x "5/5") (@Eq.ndrec_symm.{u_1, 1} String "5/5" (fun (x_6 : String) => motive x_6) (h_6 Unit.unit) x) (fun (x_6 : Not (@Eq.{1} String x "5/5")) => h_7 x))))))
| ```
| 
| ### HardToVary.Header.obligationsDischarged
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 5, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVarySpecification.Records.parseRepairRoundsValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseRepairRoundsValue.match_1.{1} (fun (x_1 : String) => Option.{0} Nat) x (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (fun (x_1 : String) => @Option.none.{0} Nat)
| ```
| 
| ### HardToVarySpecification.Records.parseRepairRoundsValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "0/3"), ∀ (h_2 : ∀ («_» : Unit), motive "1/3"), ∀ (h_3 : ∀ («_» : Unit), motive "2/3"), ∀ (h_4 : ∀ («_» : Unit), motive "3/3"), ∀ (h_5 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "0/3") => fun (h_2 : ∀ («_» : Unit), motive "1/3") => fun (h_3 : ∀ («_» : Unit), motive "2/3") => fun (h_4 : ∀ («_» : Unit), motive "3/3") => fun (h_5 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "0/3") (instDecidableEqString x "0/3") (@Eq.ndrec_symm.{u_1, 1} String "0/3" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "0/3")) => @dite.{u_1} (motive x) (@Eq.{1} String x "1/3") (instDecidableEqString x "1/3") (@Eq.ndrec_symm.{u_1, 1} String "1/3" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "1/3")) => @dite.{u_1} (motive x) (@Eq.{1} String x "2/3") (instDecidableEqString x "2/3") (@Eq.ndrec_symm.{u_1, 1} String "2/3" (fun (x_3 : String) => motive x_3) (h_3 Unit.unit) x) (fun (x_3 : Not (@Eq.{1} String x "2/3")) => @dite.{u_1} (motive x) (@Eq.{1} String x "3/3") (instDecidableEqString x "3/3") (@Eq.ndrec_symm.{u_1, 1} String "3/3" (fun (x_4 : String) => motive x_4) (h_4 Unit.unit) x) (fun (x_4 : Not (@Eq.{1} String x "3/3")) => h_5 x))))
| ```
| 
| ### HardToVary.Header.repairRoundsUsed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 6, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVary.Header.earlyStop
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 7, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Option.{0} HardToVary.EarlyStopReason
| ```
| 
| ### HardToVarySpecification.Records.parseEarlyStopValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} HardToVary.EarlyStopReason
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseEarlyStopValue.match_1.{1} (fun (x_1 : String) => Option.{0} HardToVary.EarlyStopReason) x (fun («_» : Unit) => @Option.some.{0} HardToVary.EarlyStopReason HardToVary.EarlyStopReason.provedImpossible) (fun («_» : Unit) => @Option.some.{0} HardToVary.EarlyStopReason HardToVary.EarlyStopReason.externalBlocker) (fun (x_1 : String) => @Option.none.{0} HardToVary.EarlyStopReason)
| ```
| 
| ### HardToVarySpecification.Records.parseEarlyStopValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "PROVED_IMPOSSIBLE"), ∀ (h_2 : ∀ («_» : Unit), motive "EXTERNAL_BLOCKER"), ∀ (h_3 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "PROVED_IMPOSSIBLE") => fun (h_2 : ∀ («_» : Unit), motive "EXTERNAL_BLOCKER") => fun (h_3 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "PROVED_IMPOSSIBLE") (instDecidableEqString x "PROVED_IMPOSSIBLE") (@Eq.ndrec_symm.{u_1, 1} String "PROVED_IMPOSSIBLE" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "PROVED_IMPOSSIBLE")) => @dite.{u_1} (motive x) (@Eq.{1} String x "EXTERNAL_BLOCKER") (instDecidableEqString x "EXTERNAL_BLOCKER") (@Eq.ndrec_symm.{u_1, 1} String "EXTERNAL_BLOCKER" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "EXTERNAL_BLOCKER")) => h_3 x))
| ```
| 
| ### HardToVarySpecification.Records.HeaderRefusal
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (input : String), HardToVary.HeaderError → Prop
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVarySpecification.Records.HeaderRefusal.missingOpeningFence
| 
| ````lean
| ∀ {input : String}, @Ne.{1} (Option.{0} String) (@List.head?.{0} String (HardToVarySpecification.Records.splitLines input)) (@Option.some.{0} String "```yaml") → HardToVarySpecification.Records.HeaderRefusal input HardToVary.HeaderError.missingOpeningFence
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.missingClosingFence
| 
| ````lean
| ∀ {input : String}, ∀ {rest : List.{0} String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@List.cons.{0} String "```yaml" rest) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) rest "```") → HardToVarySpecification.Records.HeaderRefusal input HardToVary.HeaderError.missingClosingFence
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.malformedLine
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {line : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body line → @Eq.{1} (Option.{0} (Prod.{0, 0} String String)) (HardToVarySpecification.Records.splitKeyValue line) (@Option.none.{0} (Prod.{0, 0} String String)) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.malformedLine line)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.unknownKey
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {line : String}, ∀ {k : String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body line → @Eq.{1} (Option.{0} (Prod.{0, 0} String String)) (HardToVarySpecification.Records.splitKeyValue line) (@Option.some.{0} (Prod.{0, 0} String String) (@Prod.mk.{0, 0} String String k v)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) HardToVarySpecification.Records.allowedHeaderKeys k) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.unknownKey k)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.duplicateKey
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {k : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @GE.ge.{0} Nat instLENat (@List.count.{0} String (@Std.PreorderPackage.toBEq.{0} String (@Std.LinearPreorderPackage.toPreorderPackage.{0} String (@Std.LinearOrderPackage.toLinearPreorderPackage.{0} String String.instLinearOrderPackage))) k (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body))) (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.duplicateKey k)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.missingKey
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {k : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) HardToVarySpecification.Records.requiredHeaderKeys k → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body)) k) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.missingKey k)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidStatus
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "STATUS" v) → @Eq.{1} (Option.{0} HardToVary.Status) (HardToVarySpecification.Records.parseStatusValue v) (@Option.none.{0} HardToVary.Status) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidStatus v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidMode
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "MODE" v) → @Eq.{1} (Option.{0} HardToVary.Mode) (HardToVarySpecification.Records.parseModeValue v) (@Option.none.{0} HardToVary.Mode) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidMode v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidExecuted
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "EXECUTED" v) → @Eq.{1} (Option.{0} Bool) (HardToVarySpecification.Records.parseExecutedValue v) (@Option.none.{0} Bool) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidExecuted v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidTooling
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "TOOLING" v) → Not (HardToVarySpecification.Records.ValidToolingString v) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidTooling v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.unexecutedNonNoneTooling
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "EXECUTED" "false") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "TOOLING" v) → @Ne.{1} String v "none" → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.unexecutedNonNoneTooling v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidObligationsDischarged
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "OBLIGATIONS_DISCHARGED" v) → @Eq.{1} (Option.{0} Nat) (HardToVarySpecification.Records.parseObligationsValue v) (@Option.none.{0} Nat) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidObligationsDischarged v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidRepairRoundsUsed
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "REPAIR_ROUNDS_USED" v) → @Eq.{1} (Option.{0} Nat) (HardToVarySpecification.Records.parseRepairRoundsValue v) (@Option.none.{0} Nat) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidRepairRoundsUsed v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidEarlyStop
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "EARLY_STOP" v) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVarySpecification.Records.parseEarlyStopValue v) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidEarlyStop v)
| ````
| 
| ### HardToVarySpecification.Comparison.fiveKeyHeaderInput
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String
| ```
| 
| Its value:
| 
| ````lean
| @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "```yaml" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "STATUS: VERIFIED" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EXECUTED: true" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "TOOLING: Lean" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "OBLIGATIONS_DISCHARGED: 5/5" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "REPAIR_ROUNDS_USED: 0/3" "\\n") "```")))))
| ````
| 
| ### HardToVarySpecification.Explanations.invalidEarlyStopHeaderInput
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String
| ```
| 
| Its value:
| 
| ````lean
| @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "```yaml" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "STATUS: PARTIAL" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "MODE: FORMAL_PROOF" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EXECUTED: true" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "TOOLING: Lean 4.36.0" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "OBLIGATIONS_DISCHARGED: 2/5" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "REPAIR_ROUNDS_USED: 1/3" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EARLY_STOP: LAZY" "\\n") "```")))))))
| ````
| 
| ### HardToVarySpecification.Adequacy.sampleHeaderInput
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String
| ```
| 
| Its value:
| 
| ````lean
| @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "```yaml" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "STATUS: VERIFIED" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "MODE: FORMAL_PROOF" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EXECUTED: true" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "TOOLING: Lean 4.36.0" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "OBLIGATIONS_DISCHARGED: 5/5" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "REPAIR_ROUNDS_USED: 0/3" "\\n") "```"))))))
| ````
| 
| ### HardToVarySpecification.Adequacy.sampleHeader
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.Header
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Header.mk HardToVary.Status.verified HardToVary.Mode.formalProof Bool.true "Lean 4.36.0" (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0))) (@Option.none.{0} HardToVary.EarlyStopReason)
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.HoldsOf
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (c : LeanIntent.Consequence.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (c : LeanIntent.Consequence.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Consequence.HoldsOf.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => Prop) (@LeanIntent.Consequence.kind.{u} W c) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W c w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W c w)))
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.HoldsOf.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_1 : LeanIntent.Consequence.Kind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit)
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
consequence the record's plain restatement
shown as entailment
predicate 1
| the record, as its revision prints it
verdict confirmed
"###

def answer_fork1_requireMode : String :=
r###"lean-intent statement 1
kind answer
project hard-to-vary
id answer-fork1-requireMode
date 2026-12-08
words 1
| Require MODE explicitly in every header; unify terminology to FORMAL_PROOF and EMPIRICAL (owner confirmation 2026-12-08 09:18-09:19 PST)
by rbeauchamp
as owner
record HardToVarySpecification.Records.parseHeaderRecord
revision 1160
| # The intent record HardToVarySpecification.Records.parseHeaderRecord
| 
| Each statement is printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened. The plain words after it are written by a model and are trusted, not proved.
| 
| ## Shape
| 
| ### The subject
| 
| ```lean
| LeanIntent.Shape.function.{0} String (fun (a : String) => Except.{0, 0} HardToVary.HeaderError HardToVary.Header)
| ```
| 
| - **Requires:** parseHeader is a total pure function from String to Except HeaderError Header.
| - **Rules out:** Subjects with side effects, partiality, or another signature.
| - **Still allows:** Any total pure function of type String -> Except HeaderError Header.
| - **Freedom O5 leaves:** Fixes only the pure function signature.
| 
| ## Domain hypotheses
| 
| None.
| 
| ## Properties
| 
| ### ok_valid_header
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (input : String), ∀ (hdr : HardToVary.Header), @Eq.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f input) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header hdr) → HardToVarySpecification.Records.ValidHeader input hdr
| ```
| 
| - **Requires:** For every input and returned header, ok_valid_header requires ValidHeader input hdr: the input begins with a closed ```yaml ... ``` block whose lines are key-value pairs for the six required keys STATUS, MODE (FORMAL_PROOF or EMPIRICAL), EXECUTED, TOOLING, OBLIGATIONS_DISCHARGED, REPAIR_ROUNDS_USED plus optional EARLY_STOP (PROVED_IMPOSSIBLE or EXTERNAL_BLOCKER), with no duplicates, unknown keys, or malformed values, and with EXECUTED: false forcing TOOLING: none.
| - **Rules out:** Accepting unclosed or missing fences, missing MODE or other required keys, duplicate or unknown keys, invalid EARLY_STOP tokens, malformed field values (including C0/DEL control characters in TOOLING), or EXECUTED: false with non-none TOOLING.
| - **Still allows:** Any total parser that accepts valid six-key (or seven-key with optional EARLY_STOP) fenced YAML headers and returns the exact parsed Header.
| - **Freedom O5 leaves:** Fixes the returned Header uniquely whenever an input is accepted.
| 
| ### refusal_sound
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (input : String), ∀ (err : HardToVary.HeaderError), @Eq.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f input) (@Except.error.{0, 0} HardToVary.HeaderError HardToVary.Header err) → HardToVarySpecification.Records.HeaderRefusal input err
| ```
| 
| - **Requires:** For every input and returned HeaderError, refusal_sound requires HeaderRefusal input err to witness an actual header defect matching the error constructor.
| - **Rules out:** Refusing a valid header or returning a HeaderError whose defect does not hold of the input.
| - **Still allows:** Any deterministic error choice when an invalid input has multiple simultaneous header defects.
| - **Freedom O5 leaves:** When multiple HeaderRefusal causes hold on the same invalid input, any matching HeaderError constructor is permitted (HeaderFreedom).
| 
| ## Vocabulary
| 
| ### ValidHeader, a predicate over `Prod.{0, 0} String HardToVary.Header`
| 
| ```lean
| fun (p : Prod.{0, 0} String HardToVary.Header) => HardToVarySpecification.Records.ValidHeader (@Prod.fst.{0, 0} String HardToVary.Header p) (@Prod.snd.{0, 0} String HardToVary.Header p)
| ```
| 
| - **Requires:** ValidHeader holds of (input, hdr) iff input starts with a closed ```yaml block with no inner ``` fence, every body line parses as a valid key-value pair among the six required keys plus optional EARLY_STOP without duplicates, every field parses to the corresponding field of hdr (with omitted EARLY_STOP giving none), and executed = false implies tooling = "none".
| - **Rules out:** Headers omitting MODE or any other required key, headers with duplicate or unknown keys, invalid values including invalid EARLY_STOP, or unexecuted non-none tooling.
| - **Still allows:** Any well-formed six-key or seven-key fenced YAML header block with arbitrary trailing report lines after the closing fence.
| - **Freedom O5 leaves:** Predicate defining exact header acceptance and decoded Header value.
| 
| ### HeaderRefusal, a predicate over `Prod.{0, 0} String HardToVary.HeaderError`
| 
| ```lean
| fun (p : Prod.{0, 0} String HardToVary.HeaderError) => HardToVarySpecification.Records.HeaderRefusal (@Prod.fst.{0, 0} String HardToVary.HeaderError p) (@Prod.snd.{0, 0} String HardToVary.HeaderError p)
| ```
| 
| - **Requires:** HeaderRefusal holds of (input, err) iff err is one of the fourteen closed HeaderError constructors and its corresponding structural or value defect holds of input.
| - **Rules out:** Inventing errors not grounded in the input lines.
| - **Still allows:** Any matching error constructor among defects present in input.
| - **Freedom O5 leaves:** Predicate defining grounded error diagnostics.
| 
| ## Consequences
| 
| ### refuses five-key header omitting MODE, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (hdr : HardToVary.Header), @Ne.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f HardToVarySpecification.Comparison.fiveKeyHeaderInput) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header hdr)
| ```
| 
| - **Requires:** Any subject meeting parseHeaderRecord refuses a five-key header that omits MODE.
| - **Rules out:** Defaulting a missing MODE key to FORMAL_PROOF.
| - **Still allows:** Refusing with missingKey "MODE" or another holding HeaderRefusal.
| - **Freedom O5 leaves:** Owner-confirmed Fork 1 answer (2026-12-08): MODE is explicitly required in every header.
| 
| ### refuses invalid EARLY_STOP header value, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (hdr : HardToVary.Header), @Ne.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f HardToVarySpecification.Explanations.invalidEarlyStopHeaderInput) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header hdr)
| ```
| 
| - **Requires:** Any subject meeting parseHeaderRecord refuses a header whose optional EARLY_STOP value is not PROVED_IMPOSSIBLE or EXTERNAL_BLOCKER.
| - **Rules out:** Accepting unrecognized or free-text EARLY_STOP tokens.
| - **Still allows:** Refusing with invalidEarlyStop or another holding HeaderRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### accepts healthy six-key FORMAL_PROOF header, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => @Eq.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f HardToVarySpecification.Adequacy.sampleHeaderInput) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header HardToVarySpecification.Adequacy.sampleHeader)
| ```
| 
| - **Requires:** Any subject meeting parseHeaderRecord accepts sampleHeaderInput (with EARLY_STOP omitted) and returns sampleHeader.
| - **Rules out:** Refusing valid six-key FORMAL_PROOF headers.
| - **Still allows:** Exact decoding of valid six-key headers with earlyStop = none.
| - **Freedom O5 leaves:** Fixed uniquely to .ok sampleHeader.
| 
| ## Definitions the record's meaning reaches
| 
| These are not statements of the record: each is a declaration that a statement above depends on, or that says what it is for a subject to meet the record and for a consequence to hold of it as shown, with everything those depend on in turn. Each is printed in full: its type, a definition's value, or for a definition by structural or well-founded recursion the equation that determines it, and an inductive type's constructors, which for a structure are its fields; a theorem's proof and an opaque constant's value are not, since no term that uses them depends on more than their types. Their plain words are those of the statements that use them.
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### HardToVary.HeaderError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.HeaderError.missingOpeningFence
| 
| ```lean
| HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.missingClosingFence
| 
| ```lean
| HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.malformedLine
| 
| ```lean
| ∀ (line : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.unknownKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.duplicateKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.missingKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidStatus
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidMode
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidExecuted
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidObligationsDischarged
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidRepairRoundsUsed
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidEarlyStop
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVarySpecification.Records.ParseHeaderFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| String → Except.{0, 0} HardToVary.HeaderError HardToVary.Header
| ```
| 
| ### HardToVarySpecification.Records.ValidHeader
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (input : String), ∀ (hdr : HardToVary.Header), Prop
| ```
| 
| Its value:
| 
| ````lean
| fun (input : String) => fun (hdr : HardToVary.Header) => @Exists.{1} (List.{0} String) (fun (body : List.{0} String) => @Exists.{1} (List.{0} String) (fun (tail : List.{0} String) => @Exists.{1} (List.{0} (Prod.{0, 0} String String)) (fun (kvs : List.{0} (Prod.{0, 0} String String)) => @Exists.{1} String (fun (statusStr : String) => @Exists.{1} String (fun (modeStr : String) => @Exists.{1} String (fun (execStr : String) => @Exists.{1} String (fun (obStr : String) => @Exists.{1} String (fun (repStr : String) => And (@Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail))) (And (Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```")) (And (@Eq.{1} (List.{0} (Option.{0} (Prod.{0, 0} String String))) (@List.map.{0, 0} String (Option.{0} (Prod.{0, 0} String String)) HardToVarySpecification.Records.splitKeyValue body) (@List.map.{0, 0} (Prod.{0, 0} String String) (Option.{0} (Prod.{0, 0} String String)) (@Option.some.{0} (Prod.{0, 0} String String)) kvs)) (And (∀ (kv : Prod.{0, 0} String String), @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs kv → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) HardToVarySpecification.Records.allowedHeaderKeys (@Prod.fst.{0, 0} String String kv)) (And (@List.Nodup.{0} String (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) kvs)) (And (∀ (k : String), @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) HardToVarySpecification.Records.requiredHeaderKeys k → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) kvs) k) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "STATUS" statusStr)) (And (@Eq.{1} (Option.{0} HardToVary.Status) (HardToVarySpecification.Records.parseStatusValue statusStr) (@Option.some.{0} HardToVary.Status (HardToVary.Header.status hdr))) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "MODE" modeStr)) (And (@Eq.{1} (Option.{0} HardToVary.Mode) (HardToVarySpecification.Records.parseModeValue modeStr) (@Option.some.{0} HardToVary.Mode (HardToVary.Header.mode hdr))) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "EXECUTED" execStr)) (And (@Eq.{1} (Option.{0} Bool) (HardToVarySpecification.Records.parseExecutedValue execStr) (@Option.some.{0} Bool (HardToVary.Header.executed hdr))) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "TOOLING" (HardToVary.Header.tooling hdr))) (And (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling hdr)) (And (@Eq.{1} Bool (HardToVary.Header.executed hdr) Bool.false → @Eq.{1} String (HardToVary.Header.tooling hdr) "none") (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "OBLIGATIONS_DISCHARGED" obStr)) (And (@Eq.{1} (Option.{0} Nat) (HardToVarySpecification.Records.parseObligationsValue obStr) (@Option.some.{0} Nat (HardToVary.Header.obligationsDischarged hdr))) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "REPAIR_ROUNDS_USED" repStr)) (And (@Eq.{1} (Option.{0} Nat) (HardToVarySpecification.Records.parseRepairRoundsValue repStr) (@Option.some.{0} Nat (HardToVary.Header.repairRoundsUsed hdr))) (Or (And (Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) kvs) "EARLY_STOP")) (@Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop hdr) (@Option.none.{0} HardToVary.EarlyStopReason))) (@Exists.{1} String (fun (esStr : String) => @Exists.{1} HardToVary.EarlyStopReason (fun (es : HardToVary.EarlyStopReason) => And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "EARLY_STOP" esStr)) (And (@Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVarySpecification.Records.parseEarlyStopValue esStr) (@Option.some.{0} HardToVary.EarlyStopReason es)) (@Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop hdr) (@Option.some.{0} HardToVary.EarlyStopReason es)))))))))))))))))))))))))))))))))
| ````
| 
| ### HardToVarySpecification.Records.splitLines
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), List.{0} String
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @List.map.{0, 0} String String HardToVarySpecification.Records.stripTrailingCR (HardToVarySpecification.Records.splitLinesChars (@List.nil.{0} Char) (String.toList s))
| ```
| 
| ### HardToVarySpecification.Records.stripTrailingCR
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), String
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => HardToVarySpecification.Records.stripTrailingCR.match_1.{1} (fun (x : List.{0} Char) => String) (@List.reverse.{0} Char (String.toList s)) (fun (rest : List.{0} Char) => String.ofList (@List.reverse.{0} Char rest)) (fun (x : List.{0} Char) => s)
| ```
| 
| ### HardToVarySpecification.Records.stripTrailingCR.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 13)) rest)), ∀ (h_2 : ∀ (x_1 : List.{0} Char), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 13)) rest)) => fun (h_2 : ∀ (x_1 : List.{0} Char), motive x_1) => @HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 13))) (instDecidableEqChar head (Char.ofNat (nat_lit 13))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 13)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (h_1 tail) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 13)))) => h_2 (@List.cons.{0} Char head tail))) (fun (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{0} Char x)) => h_2 x)
| ```
| 
| ### HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1
| 
| A definition. It has the universe parameters u_1, u, in that order. Its type:
| 
| ```lean
| ∀ {α : Type u}, ∀ {motive : ∀ (t : List.{u} α), Sort u_1}, ∀ (t : List.{u} α), ∀ (cons : ∀ (head : α), ∀ (tail : List.{u} α), motive (@List.cons.{u} α head tail)), (∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α t)), motive t) → motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Type u} => fun {motive : ∀ (t : List.{u} α), Sort u_1} => fun (t : List.{u} α) => fun (cons : ∀ (head : α), ∀ (tail : List.{u} α), motive (@List.cons.{u} α head tail)) => @List.rec.{u_1, u} α (fun (x : List.{u} α) => (∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α x)), motive x) → motive x) (fun («else» : ∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α (@List.nil.{u} α))), motive (@List.nil.{u} α)) => «else» (@Nat.ne_of_beq_eq_false (Nat.land (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1))) (Nat.shiftRight (nat_lit 2) (nat_lit 0))) (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1))) (@Eq.refl.{1} Bool Bool.false))) (fun (head : α) => fun (tail : List.{u} α) => fun (tail_ih : (∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α tail)), motive tail) → motive tail) => fun («else» : ∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α (@List.cons.{u} α head tail))), motive (@List.cons.{u} α head tail)) => cons head tail) t
| ```
| 
| ### HardToVarySpecification.Records.splitLinesChars
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (acc : List.{0} Char), List.{0} Char → List.{0} String
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.splitLinesChars.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (acc : List.{0} Char), ∀ (x : List.{0} Char), @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLinesChars acc x) (HardToVarySpecification.Records.splitLinesChars.match_1.{1} (fun (x_1 : List.{0} Char) => List.{0} String) x (fun («_» : Unit) => @List.cons.{0} String (String.ofList (@List.reverse.{0} Char acc)) (@List.nil.{0} String)) (fun (rest : List.{0} Char) => @List.cons.{0} String (String.ofList (@List.reverse.{0} Char acc)) (HardToVarySpecification.Records.splitLinesChars (@List.nil.{0} Char) rest)) (fun (c : Char) => fun (rest : List.{0} Char) => HardToVarySpecification.Records.splitLinesChars (@List.cons.{0} Char c acc) rest))
| ```
| 
| The equation determines HardToVarySpecification.Records.splitLinesChars: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.splitLinesChars, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.splitLinesChars and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.splitLinesChars.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)), ∀ (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 10)) rest)), ∀ (h_3 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)) => fun (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 10)) rest)) => fun (h_3 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)) => @List.casesOn.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (h_1 Unit.unit) (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 10))) (instDecidableEqChar head (Char.ofNat (nat_lit 10))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 10)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (h_2 tail) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 10)))) => h_3 head tail))
| ```
| 
| ### HardToVarySpecification.Records.splitKeyValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (line : String), Option.{0} (Prod.{0, 0} String String)
| ```
| 
| Its value:
| 
| ```lean
| fun (line : String) => HardToVarySpecification.Records.splitKeyValueChars (@List.nil.{0} Char) (String.toList line)
| ```
| 
| ### HardToVarySpecification.Records.splitKeyValueChars
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (acc : List.{0} Char), List.{0} Char → Option.{0} (Prod.{0, 0} String String)
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.splitKeyValueChars.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (acc : List.{0} Char), ∀ (x : List.{0} Char), @Eq.{1} (Option.{0} (Prod.{0, 0} String String)) (HardToVarySpecification.Records.splitKeyValueChars acc x) (HardToVarySpecification.Records.splitKeyValueChars.match_1.{1} (fun (x_1 : List.{0} Char) => Option.{0} (Prod.{0, 0} String String)) x (fun («_» : Unit) => @Option.none.{0} (Prod.{0, 0} String String)) (fun (rest : List.{0} Char) => @ite.{1} (Option.{0} (Prod.{0, 0} String String)) (@Eq.{1} Bool (@List.isEmpty.{0} Char acc) Bool.true) (instDecidableEqBool (@List.isEmpty.{0} Char acc) Bool.true) (@Option.none.{0} (Prod.{0, 0} String String)) (@Option.some.{0} (Prod.{0, 0} String String) (@Prod.mk.{0, 0} String String (String.ofList (@List.reverse.{0} Char acc)) (String.ofList rest)))) (fun (tail : List.{0} Char) => @Option.none.{0} (Prod.{0, 0} String String)) (fun (c : Char) => fun (rest : List.{0} Char) => HardToVarySpecification.Records.splitKeyValueChars (@List.cons.{0} Char c acc) rest))
| ```
| 
| The equation determines HardToVarySpecification.Records.splitKeyValueChars: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.splitKeyValueChars, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.splitKeyValueChars and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.splitKeyValueChars.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)), ∀ (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) (@List.cons.{0} Char (Char.ofNat (nat_lit 32)) rest))), ∀ (h_3 : ∀ (tail : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) tail)), ∀ (h_4 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)) => fun (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) (@List.cons.{0} Char (Char.ofNat (nat_lit 32)) rest))) => fun (h_3 : ∀ (tail : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) tail)) => fun (h_4 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)) => @List.casesOn.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (h_1 Unit.unit) (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 58))) (instDecidableEqChar head (Char.ofNat (nat_lit 58))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 58)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (@HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) x_1)) tail (fun (x_1 : Char) => fun (x_2 : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) (@List.cons.{0} Char x_1 x_2))) (@Eq.{1} Char x_1 (Char.ofNat (nat_lit 32))) (instDecidableEqChar x_1 (Char.ofNat (nat_lit 32))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 32)) (fun (x_3 : Char) => motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) (@List.cons.{0} Char x_3 x_2))) (h_2 x_2) x_1) (fun (x_3 : Not (@Eq.{1} Char x_1 (Char.ofNat (nat_lit 32)))) => h_3 (@List.cons.{0} Char x_1 x_2))) (fun (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{0} Char tail)) => h_3 tail)) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 58)))) => h_4 head tail))
| ```
| 
| ### HardToVarySpecification.Records.allowedHeaderKeys
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| List.{0} String
| ```
| 
| Its value:
| 
| ```lean
| @HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) HardToVarySpecification.Records.requiredHeaderKeys (@List.cons.{0} String "EARLY_STOP" (@List.nil.{0} String))
| ```
| 
| ### HardToVarySpecification.Records.requiredHeaderKeys
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| List.{0} String
| ```
| 
| Its value:
| 
| ```lean
| @List.cons.{0} String "STATUS" (@List.cons.{0} String "MODE" (@List.cons.{0} String "EXECUTED" (@List.cons.{0} String "TOOLING" (@List.cons.{0} String "OBLIGATIONS_DISCHARGED" (@List.cons.{0} String "REPAIR_ROUNDS_USED" (@List.nil.{0} String))))))
| ```
| 
| ### HardToVarySpecification.Records.parseStatusValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} HardToVary.Status
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseStatusValue.match_1.{1} (fun (x_1 : String) => Option.{0} HardToVary.Status) x (fun («_» : Unit) => @Option.some.{0} HardToVary.Status HardToVary.Status.verified) (fun («_» : Unit) => @Option.some.{0} HardToVary.Status HardToVary.Status.partial_) (fun («_» : Unit) => @Option.some.{0} HardToVary.Status HardToVary.Status.failed) (fun (x_1 : String) => @Option.none.{0} HardToVary.Status)
| ```
| 
| ### HardToVarySpecification.Records.parseStatusValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "VERIFIED"), ∀ (h_2 : ∀ («_» : Unit), motive "PARTIAL"), ∀ (h_3 : ∀ («_» : Unit), motive "FAILED"), ∀ (h_4 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "VERIFIED") => fun (h_2 : ∀ («_» : Unit), motive "PARTIAL") => fun (h_3 : ∀ («_» : Unit), motive "FAILED") => fun (h_4 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "VERIFIED") (instDecidableEqString x "VERIFIED") (@Eq.ndrec_symm.{u_1, 1} String "VERIFIED" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "VERIFIED")) => @dite.{u_1} (motive x) (@Eq.{1} String x "PARTIAL") (instDecidableEqString x "PARTIAL") (@Eq.ndrec_symm.{u_1, 1} String "PARTIAL" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "PARTIAL")) => @dite.{u_1} (motive x) (@Eq.{1} String x "FAILED") (instDecidableEqString x "FAILED") (@Eq.ndrec_symm.{u_1, 1} String "FAILED" (fun (x_3 : String) => motive x_3) (h_3 Unit.unit) x) (fun (x_3 : Not (@Eq.{1} String x "FAILED")) => h_4 x)))
| ```
| 
| ### HardToVary.Header.status
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Status
| ```
| 
| ### HardToVarySpecification.Records.parseModeValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} HardToVary.Mode
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseModeValue.match_1.{1} (fun (x_1 : String) => Option.{0} HardToVary.Mode) x (fun («_» : Unit) => @Option.some.{0} HardToVary.Mode HardToVary.Mode.formalProof) (fun («_» : Unit) => @Option.some.{0} HardToVary.Mode HardToVary.Mode.empirical) (fun (x_1 : String) => @Option.none.{0} HardToVary.Mode)
| ```
| 
| ### HardToVarySpecification.Records.parseModeValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "FORMAL_PROOF"), ∀ (h_2 : ∀ («_» : Unit), motive "EMPIRICAL"), ∀ (h_3 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "FORMAL_PROOF") => fun (h_2 : ∀ («_» : Unit), motive "EMPIRICAL") => fun (h_3 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "FORMAL_PROOF") (instDecidableEqString x "FORMAL_PROOF") (@Eq.ndrec_symm.{u_1, 1} String "FORMAL_PROOF" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "FORMAL_PROOF")) => @dite.{u_1} (motive x) (@Eq.{1} String x "EMPIRICAL") (instDecidableEqString x "EMPIRICAL") (@Eq.ndrec_symm.{u_1, 1} String "EMPIRICAL" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "EMPIRICAL")) => h_3 x))
| ```
| 
| ### HardToVary.Header.mode
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Mode
| ```
| 
| ### HardToVarySpecification.Records.parseExecutedValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} Bool
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseExecutedValue.match_1.{1} (fun (x_1 : String) => Option.{0} Bool) x (fun («_» : Unit) => @Option.some.{0} Bool Bool.true) (fun («_» : Unit) => @Option.some.{0} Bool Bool.false) (fun (x_1 : String) => @Option.none.{0} Bool)
| ```
| 
| ### HardToVarySpecification.Records.parseExecutedValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "true"), ∀ (h_2 : ∀ («_» : Unit), motive "false"), ∀ (h_3 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "true") => fun (h_2 : ∀ («_» : Unit), motive "false") => fun (h_3 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "true") (instDecidableEqString x "true") (@Eq.ndrec_symm.{u_1, 1} String "true" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "true")) => @dite.{u_1} (motive x) (@Eq.{1} String x "false") (instDecidableEqString x "false") (@Eq.ndrec_symm.{u_1, 1} String "false" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "false")) => h_3 x))
| ```
| 
| ### HardToVary.Header.executed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 3, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Bool
| ```
| 
| ### HardToVary.Header.tooling
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 4, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), String
| ```
| 
| ### HardToVarySpecification.Records.ValidToolingString
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => And (@Ne.{1} String s "") (And (∀ (c : Char), @Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c → And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127))))) (And (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.head?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true)) (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.getLast?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true))))
| ```
| 
| ### HardToVarySpecification.Records.parseObligationsValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseObligationsValue.match_1.{1} (fun (x_1 : String) => Option.{0} Nat) x (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 4) (instOfNatNat (nat_lit 4)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (fun (x_1 : String) => @Option.none.{0} Nat)
| ```
| 
| ### HardToVarySpecification.Records.parseObligationsValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "0/5"), ∀ (h_2 : ∀ («_» : Unit), motive "1/5"), ∀ (h_3 : ∀ («_» : Unit), motive "2/5"), ∀ (h_4 : ∀ («_» : Unit), motive "3/5"), ∀ (h_5 : ∀ («_» : Unit), motive "4/5"), ∀ (h_6 : ∀ («_» : Unit), motive "5/5"), ∀ (h_7 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "0/5") => fun (h_2 : ∀ («_» : Unit), motive "1/5") => fun (h_3 : ∀ («_» : Unit), motive "2/5") => fun (h_4 : ∀ («_» : Unit), motive "3/5") => fun (h_5 : ∀ («_» : Unit), motive "4/5") => fun (h_6 : ∀ («_» : Unit), motive "5/5") => fun (h_7 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "0/5") (instDecidableEqString x "0/5") (@Eq.ndrec_symm.{u_1, 1} String "0/5" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "0/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "1/5") (instDecidableEqString x "1/5") (@Eq.ndrec_symm.{u_1, 1} String "1/5" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "1/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "2/5") (instDecidableEqString x "2/5") (@Eq.ndrec_symm.{u_1, 1} String "2/5" (fun (x_3 : String) => motive x_3) (h_3 Unit.unit) x) (fun (x_3 : Not (@Eq.{1} String x "2/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "3/5") (instDecidableEqString x "3/5") (@Eq.ndrec_symm.{u_1, 1} String "3/5" (fun (x_4 : String) => motive x_4) (h_4 Unit.unit) x) (fun (x_4 : Not (@Eq.{1} String x "3/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "4/5") (instDecidableEqString x "4/5") (@Eq.ndrec_symm.{u_1, 1} String "4/5" (fun (x_5 : String) => motive x_5) (h_5 Unit.unit) x) (fun (x_5 : Not (@Eq.{1} String x "4/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "5/5") (instDecidableEqString x "5/5") (@Eq.ndrec_symm.{u_1, 1} String "5/5" (fun (x_6 : String) => motive x_6) (h_6 Unit.unit) x) (fun (x_6 : Not (@Eq.{1} String x "5/5")) => h_7 x))))))
| ```
| 
| ### HardToVary.Header.obligationsDischarged
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 5, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVarySpecification.Records.parseRepairRoundsValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseRepairRoundsValue.match_1.{1} (fun (x_1 : String) => Option.{0} Nat) x (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (fun (x_1 : String) => @Option.none.{0} Nat)
| ```
| 
| ### HardToVarySpecification.Records.parseRepairRoundsValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "0/3"), ∀ (h_2 : ∀ («_» : Unit), motive "1/3"), ∀ (h_3 : ∀ («_» : Unit), motive "2/3"), ∀ (h_4 : ∀ («_» : Unit), motive "3/3"), ∀ (h_5 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "0/3") => fun (h_2 : ∀ («_» : Unit), motive "1/3") => fun (h_3 : ∀ («_» : Unit), motive "2/3") => fun (h_4 : ∀ («_» : Unit), motive "3/3") => fun (h_5 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "0/3") (instDecidableEqString x "0/3") (@Eq.ndrec_symm.{u_1, 1} String "0/3" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "0/3")) => @dite.{u_1} (motive x) (@Eq.{1} String x "1/3") (instDecidableEqString x "1/3") (@Eq.ndrec_symm.{u_1, 1} String "1/3" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "1/3")) => @dite.{u_1} (motive x) (@Eq.{1} String x "2/3") (instDecidableEqString x "2/3") (@Eq.ndrec_symm.{u_1, 1} String "2/3" (fun (x_3 : String) => motive x_3) (h_3 Unit.unit) x) (fun (x_3 : Not (@Eq.{1} String x "2/3")) => @dite.{u_1} (motive x) (@Eq.{1} String x "3/3") (instDecidableEqString x "3/3") (@Eq.ndrec_symm.{u_1, 1} String "3/3" (fun (x_4 : String) => motive x_4) (h_4 Unit.unit) x) (fun (x_4 : Not (@Eq.{1} String x "3/3")) => h_5 x))))
| ```
| 
| ### HardToVary.Header.repairRoundsUsed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 6, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVary.Header.earlyStop
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 7, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Option.{0} HardToVary.EarlyStopReason
| ```
| 
| ### HardToVarySpecification.Records.parseEarlyStopValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} HardToVary.EarlyStopReason
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseEarlyStopValue.match_1.{1} (fun (x_1 : String) => Option.{0} HardToVary.EarlyStopReason) x (fun («_» : Unit) => @Option.some.{0} HardToVary.EarlyStopReason HardToVary.EarlyStopReason.provedImpossible) (fun («_» : Unit) => @Option.some.{0} HardToVary.EarlyStopReason HardToVary.EarlyStopReason.externalBlocker) (fun (x_1 : String) => @Option.none.{0} HardToVary.EarlyStopReason)
| ```
| 
| ### HardToVarySpecification.Records.parseEarlyStopValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "PROVED_IMPOSSIBLE"), ∀ (h_2 : ∀ («_» : Unit), motive "EXTERNAL_BLOCKER"), ∀ (h_3 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "PROVED_IMPOSSIBLE") => fun (h_2 : ∀ («_» : Unit), motive "EXTERNAL_BLOCKER") => fun (h_3 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "PROVED_IMPOSSIBLE") (instDecidableEqString x "PROVED_IMPOSSIBLE") (@Eq.ndrec_symm.{u_1, 1} String "PROVED_IMPOSSIBLE" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "PROVED_IMPOSSIBLE")) => @dite.{u_1} (motive x) (@Eq.{1} String x "EXTERNAL_BLOCKER") (instDecidableEqString x "EXTERNAL_BLOCKER") (@Eq.ndrec_symm.{u_1, 1} String "EXTERNAL_BLOCKER" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "EXTERNAL_BLOCKER")) => h_3 x))
| ```
| 
| ### HardToVarySpecification.Records.HeaderRefusal
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (input : String), HardToVary.HeaderError → Prop
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVarySpecification.Records.HeaderRefusal.missingOpeningFence
| 
| ````lean
| ∀ {input : String}, @Ne.{1} (Option.{0} String) (@List.head?.{0} String (HardToVarySpecification.Records.splitLines input)) (@Option.some.{0} String "```yaml") → HardToVarySpecification.Records.HeaderRefusal input HardToVary.HeaderError.missingOpeningFence
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.missingClosingFence
| 
| ````lean
| ∀ {input : String}, ∀ {rest : List.{0} String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@List.cons.{0} String "```yaml" rest) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) rest "```") → HardToVarySpecification.Records.HeaderRefusal input HardToVary.HeaderError.missingClosingFence
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.malformedLine
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {line : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body line → @Eq.{1} (Option.{0} (Prod.{0, 0} String String)) (HardToVarySpecification.Records.splitKeyValue line) (@Option.none.{0} (Prod.{0, 0} String String)) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.malformedLine line)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.unknownKey
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {line : String}, ∀ {k : String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body line → @Eq.{1} (Option.{0} (Prod.{0, 0} String String)) (HardToVarySpecification.Records.splitKeyValue line) (@Option.some.{0} (Prod.{0, 0} String String) (@Prod.mk.{0, 0} String String k v)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) HardToVarySpecification.Records.allowedHeaderKeys k) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.unknownKey k)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.duplicateKey
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {k : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @GE.ge.{0} Nat instLENat (@List.count.{0} String (@Std.PreorderPackage.toBEq.{0} String (@Std.LinearPreorderPackage.toPreorderPackage.{0} String (@Std.LinearOrderPackage.toLinearPreorderPackage.{0} String String.instLinearOrderPackage))) k (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body))) (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.duplicateKey k)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.missingKey
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {k : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) HardToVarySpecification.Records.requiredHeaderKeys k → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body)) k) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.missingKey k)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidStatus
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "STATUS" v) → @Eq.{1} (Option.{0} HardToVary.Status) (HardToVarySpecification.Records.parseStatusValue v) (@Option.none.{0} HardToVary.Status) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidStatus v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidMode
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "MODE" v) → @Eq.{1} (Option.{0} HardToVary.Mode) (HardToVarySpecification.Records.parseModeValue v) (@Option.none.{0} HardToVary.Mode) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidMode v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidExecuted
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "EXECUTED" v) → @Eq.{1} (Option.{0} Bool) (HardToVarySpecification.Records.parseExecutedValue v) (@Option.none.{0} Bool) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidExecuted v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidTooling
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "TOOLING" v) → Not (HardToVarySpecification.Records.ValidToolingString v) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidTooling v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.unexecutedNonNoneTooling
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "EXECUTED" "false") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "TOOLING" v) → @Ne.{1} String v "none" → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.unexecutedNonNoneTooling v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidObligationsDischarged
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "OBLIGATIONS_DISCHARGED" v) → @Eq.{1} (Option.{0} Nat) (HardToVarySpecification.Records.parseObligationsValue v) (@Option.none.{0} Nat) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidObligationsDischarged v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidRepairRoundsUsed
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "REPAIR_ROUNDS_USED" v) → @Eq.{1} (Option.{0} Nat) (HardToVarySpecification.Records.parseRepairRoundsValue v) (@Option.none.{0} Nat) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidRepairRoundsUsed v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidEarlyStop
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "EARLY_STOP" v) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVarySpecification.Records.parseEarlyStopValue v) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidEarlyStop v)
| ````
| 
| ### HardToVarySpecification.Comparison.fiveKeyHeaderInput
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String
| ```
| 
| Its value:
| 
| ````lean
| @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "```yaml" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "STATUS: VERIFIED" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EXECUTED: true" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "TOOLING: Lean" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "OBLIGATIONS_DISCHARGED: 5/5" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "REPAIR_ROUNDS_USED: 0/3" "\\n") "```")))))
| ````
| 
| ### HardToVarySpecification.Explanations.invalidEarlyStopHeaderInput
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String
| ```
| 
| Its value:
| 
| ````lean
| @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "```yaml" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "STATUS: PARTIAL" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "MODE: FORMAL_PROOF" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EXECUTED: true" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "TOOLING: Lean 4.36.0" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "OBLIGATIONS_DISCHARGED: 2/5" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "REPAIR_ROUNDS_USED: 1/3" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EARLY_STOP: LAZY" "\\n") "```")))))))
| ````
| 
| ### HardToVarySpecification.Adequacy.sampleHeaderInput
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String
| ```
| 
| Its value:
| 
| ````lean
| @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "```yaml" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "STATUS: VERIFIED" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "MODE: FORMAL_PROOF" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EXECUTED: true" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "TOOLING: Lean 4.36.0" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "OBLIGATIONS_DISCHARGED: 5/5" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "REPAIR_ROUNDS_USED: 0/3" "\\n") "```"))))))
| ````
| 
| ### HardToVarySpecification.Adequacy.sampleHeader
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.Header
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Header.mk HardToVary.Status.verified HardToVary.Mode.formalProof Bool.true "Lean 4.36.0" (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0))) (@Option.none.{0} HardToVary.EarlyStopReason)
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.HoldsOf
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (c : LeanIntent.Consequence.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (c : LeanIntent.Consequence.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Consequence.HoldsOf.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => Prop) (@LeanIntent.Consequence.kind.{u} W c) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W c w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W c w)))
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.HoldsOf.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_1 : LeanIntent.Consequence.Kind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit)
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
consequence refuses five-key header omitting MODE
shown as entailment
predicate 586
| # A consequence's predicate
| 
| Printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened.
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (hdr : HardToVary.Header), @Ne.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f HardToVarySpecification.Comparison.fiveKeyHeaderInput) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header hdr)
| ```
| 
| ## Definitions the predicate reaches
| 
| Each is printed in full, as in the rendering of a record, with what an answer to it asks of every later revision (`LeanIntent.Answer.KeptBy`).
| 
| ### HardToVarySpecification.Records.ParseHeaderFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| String → Except.{0, 0} HardToVary.HeaderError HardToVary.Header
| ```
| 
| ### HardToVary.HeaderError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.HeaderError.missingOpeningFence
| 
| ```lean
| HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.missingClosingFence
| 
| ```lean
| HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.malformedLine
| 
| ```lean
| ∀ (line : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.unknownKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.duplicateKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.missingKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidStatus
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidMode
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidExecuted
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidObligationsDischarged
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidRepairRoundsUsed
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidEarlyStop
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVarySpecification.Comparison.fiveKeyHeaderInput
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String
| ```
| 
| Its value:
| 
| ````lean
| @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "```yaml" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "STATUS: VERIFIED" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EXECUTED: true" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "TOOLING: Lean" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "OBLIGATIONS_DISCHARGED: 5/5" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "REPAIR_ROUNDS_USED: 0/3" "\\n") "```")))))
| ````
| 
| ### LeanIntent.Answer.KeptBy
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (a : LeanIntent.Answer.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (a : LeanIntent.Answer.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Answer.KeptBy.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => fun (x_1 : LeanIntent.Verdict) => Prop) (@LeanIntent.Consequence.kind.{u} W (@LeanIntent.Answer.consequence.{u} W a)) (@LeanIntent.Answer.verdict.{u} W a) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (Not (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w)))) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w))) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → Not (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w))
| ```
| 
| ### LeanIntent.Answer
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Answer.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (consequence : LeanIntent.Consequence.{u} W), ∀ (verdict : LeanIntent.Verdict), LeanIntent.Answer.{u} W
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Verdict
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Verdict.confirmed
| 
| ```lean
| LeanIntent.Verdict
| ```
| 
| #### LeanIntent.Verdict.declined
| 
| ```lean
| LeanIntent.Verdict
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.Answer.KeptBy.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → LeanIntent.Verdict → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (x_1 : LeanIntent.Verdict), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.confirmed), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.declined), ∀ (h_3 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.confirmed), ∀ (h_4 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.declined), motive x x_1
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → LeanIntent.Verdict → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (x_1 : LeanIntent.Verdict) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.confirmed) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.declined) => fun (h_3 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.confirmed) => fun (h_4 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.declined) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_2 : LeanIntent.Consequence.Kind) => motive x_2 x_1) x (@LeanIntent.Verdict.casesOn.{u_1} (fun (x_2 : LeanIntent.Verdict) => motive LeanIntent.Consequence.Kind.entailment x_2) x_1 (h_1 Unit.unit) (h_2 Unit.unit)) (@LeanIntent.Verdict.casesOn.{u_1} (fun (x_2 : LeanIntent.Verdict) => motive LeanIntent.Consequence.Kind.possibility x_2) x_1 (h_3 Unit.unit) (h_4 Unit.unit))
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Verdict.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Verdict), Sort u}, ∀ (t : LeanIntent.Verdict), ∀ (confirmed : motive LeanIntent.Verdict.confirmed), ∀ (declined : motive LeanIntent.Verdict.declined), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Verdict), Sort u} => fun (t : LeanIntent.Verdict) => fun (confirmed : motive LeanIntent.Verdict.confirmed) => fun (declined : motive LeanIntent.Verdict.declined) => @LeanIntent.Verdict.rec.{u} motive confirmed declined t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Answer.consequence
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 1, counted after the parameters in the type of LeanIntent.Answer's constructor, of its argument number 2, a value of LeanIntent.Answer. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Answer.{u} W), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Answer.verdict
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Answer's constructor, of its argument number 2, a value of LeanIntent.Answer. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Answer.{u} W), LeanIntent.Verdict
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
verdict confirmed
"###

def answer_amend_invalidEarlyStop : String :=
r###"lean-intent statement 1
kind answer
project hard-to-vary
id answer-amend-invalidEarlyStop
date 2026-12-08
words 1
| Owner approved folding bounded-iteration anti-quitting (EARLY_STOP, Iteration Log, earlyStopOnVerified, prematureFormalProofExit) into v0.1.0 (2026-12-08 09:35 PST)
by rbeauchamp
as owner
record HardToVarySpecification.Records.parseHeaderRecord
revision 1160
| # The intent record HardToVarySpecification.Records.parseHeaderRecord
| 
| Each statement is printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened. The plain words after it are written by a model and are trusted, not proved.
| 
| ## Shape
| 
| ### The subject
| 
| ```lean
| LeanIntent.Shape.function.{0} String (fun (a : String) => Except.{0, 0} HardToVary.HeaderError HardToVary.Header)
| ```
| 
| - **Requires:** parseHeader is a total pure function from String to Except HeaderError Header.
| - **Rules out:** Subjects with side effects, partiality, or another signature.
| - **Still allows:** Any total pure function of type String -> Except HeaderError Header.
| - **Freedom O5 leaves:** Fixes only the pure function signature.
| 
| ## Domain hypotheses
| 
| None.
| 
| ## Properties
| 
| ### ok_valid_header
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (input : String), ∀ (hdr : HardToVary.Header), @Eq.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f input) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header hdr) → HardToVarySpecification.Records.ValidHeader input hdr
| ```
| 
| - **Requires:** For every input and returned header, ok_valid_header requires ValidHeader input hdr: the input begins with a closed ```yaml ... ``` block whose lines are key-value pairs for the six required keys STATUS, MODE (FORMAL_PROOF or EMPIRICAL), EXECUTED, TOOLING, OBLIGATIONS_DISCHARGED, REPAIR_ROUNDS_USED plus optional EARLY_STOP (PROVED_IMPOSSIBLE or EXTERNAL_BLOCKER), with no duplicates, unknown keys, or malformed values, and with EXECUTED: false forcing TOOLING: none.
| - **Rules out:** Accepting unclosed or missing fences, missing MODE or other required keys, duplicate or unknown keys, invalid EARLY_STOP tokens, malformed field values (including C0/DEL control characters in TOOLING), or EXECUTED: false with non-none TOOLING.
| - **Still allows:** Any total parser that accepts valid six-key (or seven-key with optional EARLY_STOP) fenced YAML headers and returns the exact parsed Header.
| - **Freedom O5 leaves:** Fixes the returned Header uniquely whenever an input is accepted.
| 
| ### refusal_sound
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (input : String), ∀ (err : HardToVary.HeaderError), @Eq.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f input) (@Except.error.{0, 0} HardToVary.HeaderError HardToVary.Header err) → HardToVarySpecification.Records.HeaderRefusal input err
| ```
| 
| - **Requires:** For every input and returned HeaderError, refusal_sound requires HeaderRefusal input err to witness an actual header defect matching the error constructor.
| - **Rules out:** Refusing a valid header or returning a HeaderError whose defect does not hold of the input.
| - **Still allows:** Any deterministic error choice when an invalid input has multiple simultaneous header defects.
| - **Freedom O5 leaves:** When multiple HeaderRefusal causes hold on the same invalid input, any matching HeaderError constructor is permitted (HeaderFreedom).
| 
| ## Vocabulary
| 
| ### ValidHeader, a predicate over `Prod.{0, 0} String HardToVary.Header`
| 
| ```lean
| fun (p : Prod.{0, 0} String HardToVary.Header) => HardToVarySpecification.Records.ValidHeader (@Prod.fst.{0, 0} String HardToVary.Header p) (@Prod.snd.{0, 0} String HardToVary.Header p)
| ```
| 
| - **Requires:** ValidHeader holds of (input, hdr) iff input starts with a closed ```yaml block with no inner ``` fence, every body line parses as a valid key-value pair among the six required keys plus optional EARLY_STOP without duplicates, every field parses to the corresponding field of hdr (with omitted EARLY_STOP giving none), and executed = false implies tooling = "none".
| - **Rules out:** Headers omitting MODE or any other required key, headers with duplicate or unknown keys, invalid values including invalid EARLY_STOP, or unexecuted non-none tooling.
| - **Still allows:** Any well-formed six-key or seven-key fenced YAML header block with arbitrary trailing report lines after the closing fence.
| - **Freedom O5 leaves:** Predicate defining exact header acceptance and decoded Header value.
| 
| ### HeaderRefusal, a predicate over `Prod.{0, 0} String HardToVary.HeaderError`
| 
| ```lean
| fun (p : Prod.{0, 0} String HardToVary.HeaderError) => HardToVarySpecification.Records.HeaderRefusal (@Prod.fst.{0, 0} String HardToVary.HeaderError p) (@Prod.snd.{0, 0} String HardToVary.HeaderError p)
| ```
| 
| - **Requires:** HeaderRefusal holds of (input, err) iff err is one of the fourteen closed HeaderError constructors and its corresponding structural or value defect holds of input.
| - **Rules out:** Inventing errors not grounded in the input lines.
| - **Still allows:** Any matching error constructor among defects present in input.
| - **Freedom O5 leaves:** Predicate defining grounded error diagnostics.
| 
| ## Consequences
| 
| ### refuses five-key header omitting MODE, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (hdr : HardToVary.Header), @Ne.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f HardToVarySpecification.Comparison.fiveKeyHeaderInput) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header hdr)
| ```
| 
| - **Requires:** Any subject meeting parseHeaderRecord refuses a five-key header that omits MODE.
| - **Rules out:** Defaulting a missing MODE key to FORMAL_PROOF.
| - **Still allows:** Refusing with missingKey "MODE" or another holding HeaderRefusal.
| - **Freedom O5 leaves:** Owner-confirmed Fork 1 answer (2026-12-08): MODE is explicitly required in every header.
| 
| ### refuses invalid EARLY_STOP header value, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (hdr : HardToVary.Header), @Ne.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f HardToVarySpecification.Explanations.invalidEarlyStopHeaderInput) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header hdr)
| ```
| 
| - **Requires:** Any subject meeting parseHeaderRecord refuses a header whose optional EARLY_STOP value is not PROVED_IMPOSSIBLE or EXTERNAL_BLOCKER.
| - **Rules out:** Accepting unrecognized or free-text EARLY_STOP tokens.
| - **Still allows:** Refusing with invalidEarlyStop or another holding HeaderRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### accepts healthy six-key FORMAL_PROOF header, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => @Eq.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f HardToVarySpecification.Adequacy.sampleHeaderInput) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header HardToVarySpecification.Adequacy.sampleHeader)
| ```
| 
| - **Requires:** Any subject meeting parseHeaderRecord accepts sampleHeaderInput (with EARLY_STOP omitted) and returns sampleHeader.
| - **Rules out:** Refusing valid six-key FORMAL_PROOF headers.
| - **Still allows:** Exact decoding of valid six-key headers with earlyStop = none.
| - **Freedom O5 leaves:** Fixed uniquely to .ok sampleHeader.
| 
| ## Definitions the record's meaning reaches
| 
| These are not statements of the record: each is a declaration that a statement above depends on, or that says what it is for a subject to meet the record and for a consequence to hold of it as shown, with everything those depend on in turn. Each is printed in full: its type, a definition's value, or for a definition by structural or well-founded recursion the equation that determines it, and an inductive type's constructors, which for a structure are its fields; a theorem's proof and an opaque constant's value are not, since no term that uses them depends on more than their types. Their plain words are those of the statements that use them.
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### HardToVary.HeaderError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.HeaderError.missingOpeningFence
| 
| ```lean
| HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.missingClosingFence
| 
| ```lean
| HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.malformedLine
| 
| ```lean
| ∀ (line : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.unknownKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.duplicateKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.missingKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidStatus
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidMode
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidExecuted
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidObligationsDischarged
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidRepairRoundsUsed
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidEarlyStop
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVarySpecification.Records.ParseHeaderFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| String → Except.{0, 0} HardToVary.HeaderError HardToVary.Header
| ```
| 
| ### HardToVarySpecification.Records.ValidHeader
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (input : String), ∀ (hdr : HardToVary.Header), Prop
| ```
| 
| Its value:
| 
| ````lean
| fun (input : String) => fun (hdr : HardToVary.Header) => @Exists.{1} (List.{0} String) (fun (body : List.{0} String) => @Exists.{1} (List.{0} String) (fun (tail : List.{0} String) => @Exists.{1} (List.{0} (Prod.{0, 0} String String)) (fun (kvs : List.{0} (Prod.{0, 0} String String)) => @Exists.{1} String (fun (statusStr : String) => @Exists.{1} String (fun (modeStr : String) => @Exists.{1} String (fun (execStr : String) => @Exists.{1} String (fun (obStr : String) => @Exists.{1} String (fun (repStr : String) => And (@Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail))) (And (Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```")) (And (@Eq.{1} (List.{0} (Option.{0} (Prod.{0, 0} String String))) (@List.map.{0, 0} String (Option.{0} (Prod.{0, 0} String String)) HardToVarySpecification.Records.splitKeyValue body) (@List.map.{0, 0} (Prod.{0, 0} String String) (Option.{0} (Prod.{0, 0} String String)) (@Option.some.{0} (Prod.{0, 0} String String)) kvs)) (And (∀ (kv : Prod.{0, 0} String String), @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs kv → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) HardToVarySpecification.Records.allowedHeaderKeys (@Prod.fst.{0, 0} String String kv)) (And (@List.Nodup.{0} String (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) kvs)) (And (∀ (k : String), @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) HardToVarySpecification.Records.requiredHeaderKeys k → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) kvs) k) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "STATUS" statusStr)) (And (@Eq.{1} (Option.{0} HardToVary.Status) (HardToVarySpecification.Records.parseStatusValue statusStr) (@Option.some.{0} HardToVary.Status (HardToVary.Header.status hdr))) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "MODE" modeStr)) (And (@Eq.{1} (Option.{0} HardToVary.Mode) (HardToVarySpecification.Records.parseModeValue modeStr) (@Option.some.{0} HardToVary.Mode (HardToVary.Header.mode hdr))) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "EXECUTED" execStr)) (And (@Eq.{1} (Option.{0} Bool) (HardToVarySpecification.Records.parseExecutedValue execStr) (@Option.some.{0} Bool (HardToVary.Header.executed hdr))) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "TOOLING" (HardToVary.Header.tooling hdr))) (And (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling hdr)) (And (@Eq.{1} Bool (HardToVary.Header.executed hdr) Bool.false → @Eq.{1} String (HardToVary.Header.tooling hdr) "none") (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "OBLIGATIONS_DISCHARGED" obStr)) (And (@Eq.{1} (Option.{0} Nat) (HardToVarySpecification.Records.parseObligationsValue obStr) (@Option.some.{0} Nat (HardToVary.Header.obligationsDischarged hdr))) (And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "REPAIR_ROUNDS_USED" repStr)) (And (@Eq.{1} (Option.{0} Nat) (HardToVarySpecification.Records.parseRepairRoundsValue repStr) (@Option.some.{0} Nat (HardToVary.Header.repairRoundsUsed hdr))) (Or (And (Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) kvs) "EARLY_STOP")) (@Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop hdr) (@Option.none.{0} HardToVary.EarlyStopReason))) (@Exists.{1} String (fun (esStr : String) => @Exists.{1} HardToVary.EarlyStopReason (fun (es : HardToVary.EarlyStopReason) => And (@Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) kvs (@Prod.mk.{0, 0} String String "EARLY_STOP" esStr)) (And (@Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVarySpecification.Records.parseEarlyStopValue esStr) (@Option.some.{0} HardToVary.EarlyStopReason es)) (@Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop hdr) (@Option.some.{0} HardToVary.EarlyStopReason es)))))))))))))))))))))))))))))))))
| ````
| 
| ### HardToVarySpecification.Records.splitLines
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), List.{0} String
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @List.map.{0, 0} String String HardToVarySpecification.Records.stripTrailingCR (HardToVarySpecification.Records.splitLinesChars (@List.nil.{0} Char) (String.toList s))
| ```
| 
| ### HardToVarySpecification.Records.stripTrailingCR
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), String
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => HardToVarySpecification.Records.stripTrailingCR.match_1.{1} (fun (x : List.{0} Char) => String) (@List.reverse.{0} Char (String.toList s)) (fun (rest : List.{0} Char) => String.ofList (@List.reverse.{0} Char rest)) (fun (x : List.{0} Char) => s)
| ```
| 
| ### HardToVarySpecification.Records.stripTrailingCR.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 13)) rest)), ∀ (h_2 : ∀ (x_1 : List.{0} Char), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 13)) rest)) => fun (h_2 : ∀ (x_1 : List.{0} Char), motive x_1) => @HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 13))) (instDecidableEqChar head (Char.ofNat (nat_lit 13))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 13)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (h_1 tail) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 13)))) => h_2 (@List.cons.{0} Char head tail))) (fun (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{0} Char x)) => h_2 x)
| ```
| 
| ### HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1
| 
| A definition. It has the universe parameters u_1, u, in that order. Its type:
| 
| ```lean
| ∀ {α : Type u}, ∀ {motive : ∀ (t : List.{u} α), Sort u_1}, ∀ (t : List.{u} α), ∀ (cons : ∀ (head : α), ∀ (tail : List.{u} α), motive (@List.cons.{u} α head tail)), (∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α t)), motive t) → motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Type u} => fun {motive : ∀ (t : List.{u} α), Sort u_1} => fun (t : List.{u} α) => fun (cons : ∀ (head : α), ∀ (tail : List.{u} α), motive (@List.cons.{u} α head tail)) => @List.rec.{u_1, u} α (fun (x : List.{u} α) => (∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α x)), motive x) → motive x) (fun («else» : ∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α (@List.nil.{u} α))), motive (@List.nil.{u} α)) => «else» (@Nat.ne_of_beq_eq_false (Nat.land (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1))) (Nat.shiftRight (nat_lit 2) (nat_lit 0))) (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1))) (@Eq.refl.{1} Bool Bool.false))) (fun (head : α) => fun (tail : List.{u} α) => fun (tail_ih : (∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α tail)), motive tail) → motive tail) => fun («else» : ∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α (@List.cons.{u} α head tail))), motive (@List.cons.{u} α head tail)) => cons head tail) t
| ```
| 
| ### HardToVarySpecification.Records.splitLinesChars
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (acc : List.{0} Char), List.{0} Char → List.{0} String
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.splitLinesChars.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (acc : List.{0} Char), ∀ (x : List.{0} Char), @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLinesChars acc x) (HardToVarySpecification.Records.splitLinesChars.match_1.{1} (fun (x_1 : List.{0} Char) => List.{0} String) x (fun («_» : Unit) => @List.cons.{0} String (String.ofList (@List.reverse.{0} Char acc)) (@List.nil.{0} String)) (fun (rest : List.{0} Char) => @List.cons.{0} String (String.ofList (@List.reverse.{0} Char acc)) (HardToVarySpecification.Records.splitLinesChars (@List.nil.{0} Char) rest)) (fun (c : Char) => fun (rest : List.{0} Char) => HardToVarySpecification.Records.splitLinesChars (@List.cons.{0} Char c acc) rest))
| ```
| 
| The equation determines HardToVarySpecification.Records.splitLinesChars: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.splitLinesChars, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.splitLinesChars and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.splitLinesChars.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)), ∀ (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 10)) rest)), ∀ (h_3 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)) => fun (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 10)) rest)) => fun (h_3 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)) => @List.casesOn.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (h_1 Unit.unit) (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 10))) (instDecidableEqChar head (Char.ofNat (nat_lit 10))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 10)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (h_2 tail) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 10)))) => h_3 head tail))
| ```
| 
| ### HardToVarySpecification.Records.splitKeyValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (line : String), Option.{0} (Prod.{0, 0} String String)
| ```
| 
| Its value:
| 
| ```lean
| fun (line : String) => HardToVarySpecification.Records.splitKeyValueChars (@List.nil.{0} Char) (String.toList line)
| ```
| 
| ### HardToVarySpecification.Records.splitKeyValueChars
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (acc : List.{0} Char), List.{0} Char → Option.{0} (Prod.{0, 0} String String)
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.splitKeyValueChars.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (acc : List.{0} Char), ∀ (x : List.{0} Char), @Eq.{1} (Option.{0} (Prod.{0, 0} String String)) (HardToVarySpecification.Records.splitKeyValueChars acc x) (HardToVarySpecification.Records.splitKeyValueChars.match_1.{1} (fun (x_1 : List.{0} Char) => Option.{0} (Prod.{0, 0} String String)) x (fun («_» : Unit) => @Option.none.{0} (Prod.{0, 0} String String)) (fun (rest : List.{0} Char) => @ite.{1} (Option.{0} (Prod.{0, 0} String String)) (@Eq.{1} Bool (@List.isEmpty.{0} Char acc) Bool.true) (instDecidableEqBool (@List.isEmpty.{0} Char acc) Bool.true) (@Option.none.{0} (Prod.{0, 0} String String)) (@Option.some.{0} (Prod.{0, 0} String String) (@Prod.mk.{0, 0} String String (String.ofList (@List.reverse.{0} Char acc)) (String.ofList rest)))) (fun (tail : List.{0} Char) => @Option.none.{0} (Prod.{0, 0} String String)) (fun (c : Char) => fun (rest : List.{0} Char) => HardToVarySpecification.Records.splitKeyValueChars (@List.cons.{0} Char c acc) rest))
| ```
| 
| The equation determines HardToVarySpecification.Records.splitKeyValueChars: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.splitKeyValueChars, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.splitKeyValueChars and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.splitKeyValueChars.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)), ∀ (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) (@List.cons.{0} Char (Char.ofNat (nat_lit 32)) rest))), ∀ (h_3 : ∀ (tail : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) tail)), ∀ (h_4 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)) => fun (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) (@List.cons.{0} Char (Char.ofNat (nat_lit 32)) rest))) => fun (h_3 : ∀ (tail : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) tail)) => fun (h_4 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)) => @List.casesOn.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (h_1 Unit.unit) (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 58))) (instDecidableEqChar head (Char.ofNat (nat_lit 58))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 58)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (@HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) x_1)) tail (fun (x_1 : Char) => fun (x_2 : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) (@List.cons.{0} Char x_1 x_2))) (@Eq.{1} Char x_1 (Char.ofNat (nat_lit 32))) (instDecidableEqChar x_1 (Char.ofNat (nat_lit 32))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 32)) (fun (x_3 : Char) => motive (@List.cons.{0} Char (Char.ofNat (nat_lit 58)) (@List.cons.{0} Char x_3 x_2))) (h_2 x_2) x_1) (fun (x_3 : Not (@Eq.{1} Char x_1 (Char.ofNat (nat_lit 32)))) => h_3 (@List.cons.{0} Char x_1 x_2))) (fun (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{0} Char tail)) => h_3 tail)) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 58)))) => h_4 head tail))
| ```
| 
| ### HardToVarySpecification.Records.allowedHeaderKeys
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| List.{0} String
| ```
| 
| Its value:
| 
| ```lean
| @HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) HardToVarySpecification.Records.requiredHeaderKeys (@List.cons.{0} String "EARLY_STOP" (@List.nil.{0} String))
| ```
| 
| ### HardToVarySpecification.Records.requiredHeaderKeys
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| List.{0} String
| ```
| 
| Its value:
| 
| ```lean
| @List.cons.{0} String "STATUS" (@List.cons.{0} String "MODE" (@List.cons.{0} String "EXECUTED" (@List.cons.{0} String "TOOLING" (@List.cons.{0} String "OBLIGATIONS_DISCHARGED" (@List.cons.{0} String "REPAIR_ROUNDS_USED" (@List.nil.{0} String))))))
| ```
| 
| ### HardToVarySpecification.Records.parseStatusValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} HardToVary.Status
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseStatusValue.match_1.{1} (fun (x_1 : String) => Option.{0} HardToVary.Status) x (fun («_» : Unit) => @Option.some.{0} HardToVary.Status HardToVary.Status.verified) (fun («_» : Unit) => @Option.some.{0} HardToVary.Status HardToVary.Status.partial_) (fun («_» : Unit) => @Option.some.{0} HardToVary.Status HardToVary.Status.failed) (fun (x_1 : String) => @Option.none.{0} HardToVary.Status)
| ```
| 
| ### HardToVarySpecification.Records.parseStatusValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "VERIFIED"), ∀ (h_2 : ∀ («_» : Unit), motive "PARTIAL"), ∀ (h_3 : ∀ («_» : Unit), motive "FAILED"), ∀ (h_4 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "VERIFIED") => fun (h_2 : ∀ («_» : Unit), motive "PARTIAL") => fun (h_3 : ∀ («_» : Unit), motive "FAILED") => fun (h_4 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "VERIFIED") (instDecidableEqString x "VERIFIED") (@Eq.ndrec_symm.{u_1, 1} String "VERIFIED" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "VERIFIED")) => @dite.{u_1} (motive x) (@Eq.{1} String x "PARTIAL") (instDecidableEqString x "PARTIAL") (@Eq.ndrec_symm.{u_1, 1} String "PARTIAL" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "PARTIAL")) => @dite.{u_1} (motive x) (@Eq.{1} String x "FAILED") (instDecidableEqString x "FAILED") (@Eq.ndrec_symm.{u_1, 1} String "FAILED" (fun (x_3 : String) => motive x_3) (h_3 Unit.unit) x) (fun (x_3 : Not (@Eq.{1} String x "FAILED")) => h_4 x)))
| ```
| 
| ### HardToVary.Header.status
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Status
| ```
| 
| ### HardToVarySpecification.Records.parseModeValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} HardToVary.Mode
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseModeValue.match_1.{1} (fun (x_1 : String) => Option.{0} HardToVary.Mode) x (fun («_» : Unit) => @Option.some.{0} HardToVary.Mode HardToVary.Mode.formalProof) (fun («_» : Unit) => @Option.some.{0} HardToVary.Mode HardToVary.Mode.empirical) (fun (x_1 : String) => @Option.none.{0} HardToVary.Mode)
| ```
| 
| ### HardToVarySpecification.Records.parseModeValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "FORMAL_PROOF"), ∀ (h_2 : ∀ («_» : Unit), motive "EMPIRICAL"), ∀ (h_3 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "FORMAL_PROOF") => fun (h_2 : ∀ («_» : Unit), motive "EMPIRICAL") => fun (h_3 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "FORMAL_PROOF") (instDecidableEqString x "FORMAL_PROOF") (@Eq.ndrec_symm.{u_1, 1} String "FORMAL_PROOF" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "FORMAL_PROOF")) => @dite.{u_1} (motive x) (@Eq.{1} String x "EMPIRICAL") (instDecidableEqString x "EMPIRICAL") (@Eq.ndrec_symm.{u_1, 1} String "EMPIRICAL" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "EMPIRICAL")) => h_3 x))
| ```
| 
| ### HardToVary.Header.mode
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Mode
| ```
| 
| ### HardToVarySpecification.Records.parseExecutedValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} Bool
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseExecutedValue.match_1.{1} (fun (x_1 : String) => Option.{0} Bool) x (fun («_» : Unit) => @Option.some.{0} Bool Bool.true) (fun («_» : Unit) => @Option.some.{0} Bool Bool.false) (fun (x_1 : String) => @Option.none.{0} Bool)
| ```
| 
| ### HardToVarySpecification.Records.parseExecutedValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "true"), ∀ (h_2 : ∀ («_» : Unit), motive "false"), ∀ (h_3 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "true") => fun (h_2 : ∀ («_» : Unit), motive "false") => fun (h_3 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "true") (instDecidableEqString x "true") (@Eq.ndrec_symm.{u_1, 1} String "true" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "true")) => @dite.{u_1} (motive x) (@Eq.{1} String x "false") (instDecidableEqString x "false") (@Eq.ndrec_symm.{u_1, 1} String "false" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "false")) => h_3 x))
| ```
| 
| ### HardToVary.Header.executed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 3, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Bool
| ```
| 
| ### HardToVary.Header.tooling
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 4, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), String
| ```
| 
| ### HardToVarySpecification.Records.ValidToolingString
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => And (@Ne.{1} String s "") (And (∀ (c : Char), @Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c → And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127))))) (And (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.head?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true)) (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.getLast?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true))))
| ```
| 
| ### HardToVarySpecification.Records.parseObligationsValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseObligationsValue.match_1.{1} (fun (x_1 : String) => Option.{0} Nat) x (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 4) (instOfNatNat (nat_lit 4)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (fun (x_1 : String) => @Option.none.{0} Nat)
| ```
| 
| ### HardToVarySpecification.Records.parseObligationsValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "0/5"), ∀ (h_2 : ∀ («_» : Unit), motive "1/5"), ∀ (h_3 : ∀ («_» : Unit), motive "2/5"), ∀ (h_4 : ∀ («_» : Unit), motive "3/5"), ∀ (h_5 : ∀ («_» : Unit), motive "4/5"), ∀ (h_6 : ∀ («_» : Unit), motive "5/5"), ∀ (h_7 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "0/5") => fun (h_2 : ∀ («_» : Unit), motive "1/5") => fun (h_3 : ∀ («_» : Unit), motive "2/5") => fun (h_4 : ∀ («_» : Unit), motive "3/5") => fun (h_5 : ∀ («_» : Unit), motive "4/5") => fun (h_6 : ∀ («_» : Unit), motive "5/5") => fun (h_7 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "0/5") (instDecidableEqString x "0/5") (@Eq.ndrec_symm.{u_1, 1} String "0/5" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "0/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "1/5") (instDecidableEqString x "1/5") (@Eq.ndrec_symm.{u_1, 1} String "1/5" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "1/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "2/5") (instDecidableEqString x "2/5") (@Eq.ndrec_symm.{u_1, 1} String "2/5" (fun (x_3 : String) => motive x_3) (h_3 Unit.unit) x) (fun (x_3 : Not (@Eq.{1} String x "2/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "3/5") (instDecidableEqString x "3/5") (@Eq.ndrec_symm.{u_1, 1} String "3/5" (fun (x_4 : String) => motive x_4) (h_4 Unit.unit) x) (fun (x_4 : Not (@Eq.{1} String x "3/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "4/5") (instDecidableEqString x "4/5") (@Eq.ndrec_symm.{u_1, 1} String "4/5" (fun (x_5 : String) => motive x_5) (h_5 Unit.unit) x) (fun (x_5 : Not (@Eq.{1} String x "4/5")) => @dite.{u_1} (motive x) (@Eq.{1} String x "5/5") (instDecidableEqString x "5/5") (@Eq.ndrec_symm.{u_1, 1} String "5/5" (fun (x_6 : String) => motive x_6) (h_6 Unit.unit) x) (fun (x_6 : Not (@Eq.{1} String x "5/5")) => h_7 x))))))
| ```
| 
| ### HardToVary.Header.obligationsDischarged
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 5, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVarySpecification.Records.parseRepairRoundsValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseRepairRoundsValue.match_1.{1} (fun (x_1 : String) => Option.{0} Nat) x (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2)))) (fun («_» : Unit) => @Option.some.{0} Nat (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (fun (x_1 : String) => @Option.none.{0} Nat)
| ```
| 
| ### HardToVarySpecification.Records.parseRepairRoundsValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "0/3"), ∀ (h_2 : ∀ («_» : Unit), motive "1/3"), ∀ (h_3 : ∀ («_» : Unit), motive "2/3"), ∀ (h_4 : ∀ («_» : Unit), motive "3/3"), ∀ (h_5 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "0/3") => fun (h_2 : ∀ («_» : Unit), motive "1/3") => fun (h_3 : ∀ («_» : Unit), motive "2/3") => fun (h_4 : ∀ («_» : Unit), motive "3/3") => fun (h_5 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "0/3") (instDecidableEqString x "0/3") (@Eq.ndrec_symm.{u_1, 1} String "0/3" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "0/3")) => @dite.{u_1} (motive x) (@Eq.{1} String x "1/3") (instDecidableEqString x "1/3") (@Eq.ndrec_symm.{u_1, 1} String "1/3" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "1/3")) => @dite.{u_1} (motive x) (@Eq.{1} String x "2/3") (instDecidableEqString x "2/3") (@Eq.ndrec_symm.{u_1, 1} String "2/3" (fun (x_3 : String) => motive x_3) (h_3 Unit.unit) x) (fun (x_3 : Not (@Eq.{1} String x "2/3")) => @dite.{u_1} (motive x) (@Eq.{1} String x "3/3") (instDecidableEqString x "3/3") (@Eq.ndrec_symm.{u_1, 1} String "3/3" (fun (x_4 : String) => motive x_4) (h_4 Unit.unit) x) (fun (x_4 : Not (@Eq.{1} String x "3/3")) => h_5 x))))
| ```
| 
| ### HardToVary.Header.repairRoundsUsed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 6, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVary.Header.earlyStop
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 7, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Option.{0} HardToVary.EarlyStopReason
| ```
| 
| ### HardToVarySpecification.Records.parseEarlyStopValue
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} HardToVary.EarlyStopReason
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseEarlyStopValue.match_1.{1} (fun (x_1 : String) => Option.{0} HardToVary.EarlyStopReason) x (fun («_» : Unit) => @Option.some.{0} HardToVary.EarlyStopReason HardToVary.EarlyStopReason.provedImpossible) (fun («_» : Unit) => @Option.some.{0} HardToVary.EarlyStopReason HardToVary.EarlyStopReason.externalBlocker) (fun (x_1 : String) => @Option.none.{0} HardToVary.EarlyStopReason)
| ```
| 
| ### HardToVarySpecification.Records.parseEarlyStopValue.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "PROVED_IMPOSSIBLE"), ∀ (h_2 : ∀ («_» : Unit), motive "EXTERNAL_BLOCKER"), ∀ (h_3 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "PROVED_IMPOSSIBLE") => fun (h_2 : ∀ («_» : Unit), motive "EXTERNAL_BLOCKER") => fun (h_3 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "PROVED_IMPOSSIBLE") (instDecidableEqString x "PROVED_IMPOSSIBLE") (@Eq.ndrec_symm.{u_1, 1} String "PROVED_IMPOSSIBLE" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "PROVED_IMPOSSIBLE")) => @dite.{u_1} (motive x) (@Eq.{1} String x "EXTERNAL_BLOCKER") (instDecidableEqString x "EXTERNAL_BLOCKER") (@Eq.ndrec_symm.{u_1, 1} String "EXTERNAL_BLOCKER" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "EXTERNAL_BLOCKER")) => h_3 x))
| ```
| 
| ### HardToVarySpecification.Records.HeaderRefusal
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (input : String), HardToVary.HeaderError → Prop
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVarySpecification.Records.HeaderRefusal.missingOpeningFence
| 
| ````lean
| ∀ {input : String}, @Ne.{1} (Option.{0} String) (@List.head?.{0} String (HardToVarySpecification.Records.splitLines input)) (@Option.some.{0} String "```yaml") → HardToVarySpecification.Records.HeaderRefusal input HardToVary.HeaderError.missingOpeningFence
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.missingClosingFence
| 
| ````lean
| ∀ {input : String}, ∀ {rest : List.{0} String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@List.cons.{0} String "```yaml" rest) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) rest "```") → HardToVarySpecification.Records.HeaderRefusal input HardToVary.HeaderError.missingClosingFence
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.malformedLine
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {line : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body line → @Eq.{1} (Option.{0} (Prod.{0, 0} String String)) (HardToVarySpecification.Records.splitKeyValue line) (@Option.none.{0} (Prod.{0, 0} String String)) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.malformedLine line)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.unknownKey
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {line : String}, ∀ {k : String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body line → @Eq.{1} (Option.{0} (Prod.{0, 0} String String)) (HardToVarySpecification.Records.splitKeyValue line) (@Option.some.{0} (Prod.{0, 0} String String) (@Prod.mk.{0, 0} String String k v)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) HardToVarySpecification.Records.allowedHeaderKeys k) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.unknownKey k)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.duplicateKey
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {k : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @GE.ge.{0} Nat instLENat (@List.count.{0} String (@Std.PreorderPackage.toBEq.{0} String (@Std.LinearPreorderPackage.toPreorderPackage.{0} String (@Std.LinearOrderPackage.toLinearPreorderPackage.{0} String String.instLinearOrderPackage))) k (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body))) (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.duplicateKey k)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.missingKey
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {k : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) HardToVarySpecification.Records.requiredHeaderKeys k → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) (@List.map.{0, 0} (Prod.{0, 0} String String) String (@Prod.fst.{0, 0} String String) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body)) k) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.missingKey k)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidStatus
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "STATUS" v) → @Eq.{1} (Option.{0} HardToVary.Status) (HardToVarySpecification.Records.parseStatusValue v) (@Option.none.{0} HardToVary.Status) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidStatus v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidMode
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "MODE" v) → @Eq.{1} (Option.{0} HardToVary.Mode) (HardToVarySpecification.Records.parseModeValue v) (@Option.none.{0} HardToVary.Mode) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidMode v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidExecuted
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "EXECUTED" v) → @Eq.{1} (Option.{0} Bool) (HardToVarySpecification.Records.parseExecutedValue v) (@Option.none.{0} Bool) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidExecuted v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidTooling
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "TOOLING" v) → Not (HardToVarySpecification.Records.ValidToolingString v) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidTooling v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.unexecutedNonNoneTooling
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "EXECUTED" "false") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "TOOLING" v) → @Ne.{1} String v "none" → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.unexecutedNonNoneTooling v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidObligationsDischarged
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "OBLIGATIONS_DISCHARGED" v) → @Eq.{1} (Option.{0} Nat) (HardToVarySpecification.Records.parseObligationsValue v) (@Option.none.{0} Nat) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidObligationsDischarged v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidRepairRoundsUsed
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "REPAIR_ROUNDS_USED" v) → @Eq.{1} (Option.{0} Nat) (HardToVarySpecification.Records.parseRepairRoundsValue v) (@Option.none.{0} Nat) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidRepairRoundsUsed v)
| ````
| 
| #### HardToVarySpecification.Records.HeaderRefusal.invalidEarlyStop
| 
| ````lean
| ∀ {input : String}, ∀ {body : List.{0} String}, ∀ {tail : List.{0} String}, ∀ {v : String}, @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLines input) (@HAppend.hAppend.{0, 0, 0} (List.{0} String) (List.{0} String) (List.{0} String) (@instHAppendOfAppend.{0} (List.{0} String) (@List.instAppend.{0} String)) (@List.cons.{0} String "```yaml" body) (@List.cons.{0} String "```" tail)) → Not (@Membership.mem.{0, 0} String (List.{0} String) (@List.instMembership.{0} String) body "```") → @Membership.mem.{0, 0} (Prod.{0, 0} String String) (List.{0} (Prod.{0, 0} String String)) (@List.instMembership.{0} (Prod.{0, 0} String String)) (@List.filterMap.{0, 0} String (Prod.{0, 0} String String) HardToVarySpecification.Records.splitKeyValue body) (@Prod.mk.{0, 0} String String "EARLY_STOP" v) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVarySpecification.Records.parseEarlyStopValue v) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.HeaderRefusal input (HardToVary.HeaderError.invalidEarlyStop v)
| ````
| 
| ### HardToVarySpecification.Comparison.fiveKeyHeaderInput
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String
| ```
| 
| Its value:
| 
| ````lean
| @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "```yaml" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "STATUS: VERIFIED" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EXECUTED: true" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "TOOLING: Lean" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "OBLIGATIONS_DISCHARGED: 5/5" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "REPAIR_ROUNDS_USED: 0/3" "\\n") "```")))))
| ````
| 
| ### HardToVarySpecification.Explanations.invalidEarlyStopHeaderInput
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String
| ```
| 
| Its value:
| 
| ````lean
| @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "```yaml" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "STATUS: PARTIAL" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "MODE: FORMAL_PROOF" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EXECUTED: true" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "TOOLING: Lean 4.36.0" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "OBLIGATIONS_DISCHARGED: 2/5" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "REPAIR_ROUNDS_USED: 1/3" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EARLY_STOP: LAZY" "\\n") "```")))))))
| ````
| 
| ### HardToVarySpecification.Adequacy.sampleHeaderInput
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String
| ```
| 
| Its value:
| 
| ````lean
| @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "```yaml" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "STATUS: VERIFIED" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "MODE: FORMAL_PROOF" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EXECUTED: true" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "TOOLING: Lean 4.36.0" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "OBLIGATIONS_DISCHARGED: 5/5" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "REPAIR_ROUNDS_USED: 0/3" "\\n") "```"))))))
| ````
| 
| ### HardToVarySpecification.Adequacy.sampleHeader
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.Header
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Header.mk HardToVary.Status.verified HardToVary.Mode.formalProof Bool.true "Lean 4.36.0" (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0))) (@Option.none.{0} HardToVary.EarlyStopReason)
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.HoldsOf
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (c : LeanIntent.Consequence.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (c : LeanIntent.Consequence.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Consequence.HoldsOf.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => Prop) (@LeanIntent.Consequence.kind.{u} W c) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W c w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W c w)))
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.HoldsOf.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_1 : LeanIntent.Consequence.Kind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit)
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
consequence refuses invalid EARLY_STOP header value
shown as entailment
predicate 586
| # A consequence's predicate
| 
| Printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened.
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseHeaderFn) => ∀ (hdr : HardToVary.Header), @Ne.{1} (Except.{0, 0} HardToVary.HeaderError HardToVary.Header) (f HardToVarySpecification.Explanations.invalidEarlyStopHeaderInput) (@Except.ok.{0, 0} HardToVary.HeaderError HardToVary.Header hdr)
| ```
| 
| ## Definitions the predicate reaches
| 
| Each is printed in full, as in the rendering of a record, with what an answer to it asks of every later revision (`LeanIntent.Answer.KeptBy`).
| 
| ### HardToVarySpecification.Records.ParseHeaderFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| String → Except.{0, 0} HardToVary.HeaderError HardToVary.Header
| ```
| 
| ### HardToVary.HeaderError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.HeaderError.missingOpeningFence
| 
| ```lean
| HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.missingClosingFence
| 
| ```lean
| HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.malformedLine
| 
| ```lean
| ∀ (line : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.unknownKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.duplicateKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.missingKey
| 
| ```lean
| ∀ (key : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidStatus
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidMode
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidExecuted
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidObligationsDischarged
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidRepairRoundsUsed
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| #### HardToVary.HeaderError.invalidEarlyStop
| 
| ```lean
| ∀ (value : String), HardToVary.HeaderError
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVarySpecification.Explanations.invalidEarlyStopHeaderInput
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String
| ```
| 
| Its value:
| 
| ````lean
| @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "```yaml" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "STATUS: PARTIAL" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "MODE: FORMAL_PROOF" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EXECUTED: true" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "TOOLING: Lean 4.36.0" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "OBLIGATIONS_DISCHARGED: 2/5" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "REPAIR_ROUNDS_USED: 1/3" "\\n") (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "EARLY_STOP: LAZY" "\\n") "```")))))))
| ````
| 
| ### LeanIntent.Answer.KeptBy
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (a : LeanIntent.Answer.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (a : LeanIntent.Answer.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Answer.KeptBy.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => fun (x_1 : LeanIntent.Verdict) => Prop) (@LeanIntent.Consequence.kind.{u} W (@LeanIntent.Answer.consequence.{u} W a)) (@LeanIntent.Answer.verdict.{u} W a) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (Not (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w)))) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w))) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → Not (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w))
| ```
| 
| ### LeanIntent.Answer
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Answer.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (consequence : LeanIntent.Consequence.{u} W), ∀ (verdict : LeanIntent.Verdict), LeanIntent.Answer.{u} W
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Verdict
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Verdict.confirmed
| 
| ```lean
| LeanIntent.Verdict
| ```
| 
| #### LeanIntent.Verdict.declined
| 
| ```lean
| LeanIntent.Verdict
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.Answer.KeptBy.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → LeanIntent.Verdict → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (x_1 : LeanIntent.Verdict), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.confirmed), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.declined), ∀ (h_3 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.confirmed), ∀ (h_4 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.declined), motive x x_1
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → LeanIntent.Verdict → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (x_1 : LeanIntent.Verdict) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.confirmed) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.declined) => fun (h_3 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.confirmed) => fun (h_4 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.declined) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_2 : LeanIntent.Consequence.Kind) => motive x_2 x_1) x (@LeanIntent.Verdict.casesOn.{u_1} (fun (x_2 : LeanIntent.Verdict) => motive LeanIntent.Consequence.Kind.entailment x_2) x_1 (h_1 Unit.unit) (h_2 Unit.unit)) (@LeanIntent.Verdict.casesOn.{u_1} (fun (x_2 : LeanIntent.Verdict) => motive LeanIntent.Consequence.Kind.possibility x_2) x_1 (h_3 Unit.unit) (h_4 Unit.unit))
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Verdict.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Verdict), Sort u}, ∀ (t : LeanIntent.Verdict), ∀ (confirmed : motive LeanIntent.Verdict.confirmed), ∀ (declined : motive LeanIntent.Verdict.declined), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Verdict), Sort u} => fun (t : LeanIntent.Verdict) => fun (confirmed : motive LeanIntent.Verdict.confirmed) => fun (declined : motive LeanIntent.Verdict.declined) => @LeanIntent.Verdict.rec.{u} motive confirmed declined t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Answer.consequence
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 1, counted after the parameters in the type of LeanIntent.Answer's constructor, of its argument number 2, a value of LeanIntent.Answer. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Answer.{u} W), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Answer.verdict
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Answer's constructor, of its argument number 2, a value of LeanIntent.Answer. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Answer.{u} W), LeanIntent.Verdict
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
verdict confirmed
"###

def restatement_parseSections : String :=
r###"lean-intent statement 1
kind answer
project hard-to-vary
id restatement-parseSections
date 2026-12-12
words 1
| Owner-confirmed contract (2026-12-08) hardened for #21 (fail-closed fence closer latch), #22 (fail-closed CommonMark tilde/indented fences and indented/tab ## headings), and #24 (C0/DEL control character rejection)
by rbeauchamp
as owner
record HardToVarySpecification.Records.parseSectionsRecord
revision 1257
| # The intent record HardToVarySpecification.Records.parseSectionsRecord
| 
| Each statement is printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened. The plain words after it are written by a model and are trusted, not proved.
| 
| ## Shape
| 
| ### The subject
| 
| ```lean
| LeanIntent.Shape.function.{0} String (fun (a : String) => Except.{0, 0} HardToVary.SectionsError (List.{0} HardToVary.Section))
| ```
| 
| - **Requires:** parseSections is a total pure function from String to Except SectionsError (List Section).
| - **Rules out:** Subjects with side effects, partiality, or another signature.
| - **Still allows:** Any total pure function of type String -> Except SectionsError (List Section).
| - **Freedom O5 leaves:** Fixes only the pure function signature.
| 
| ## Domain hypotheses
| 
| None.
| 
| ## Properties
| 
| ### ok_valid_sections
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseSectionsFn) => ∀ (input : String), ∀ (secs : List.{0} HardToVary.Section), @Eq.{1} (Except.{0, 0} HardToVary.SectionsError (List.{0} HardToVary.Section)) (f input) (@Except.ok.{0, 0} HardToVary.SectionsError (List.{0} HardToVary.Section) secs) → HardToVarySpecification.Records.ValidSections input secs
| ```
| 
| - **Requires:** For every input and returned section list, ok_valid_sections requires ValidSections input secs: all backtick code fences close cleanly without trailing characters or leading indentation (refusing tilde and indented fences), every level-2 heading ## <Title> outside fences (including indented or tab-separated ## lines) matches one of the eleven closed SectionKind titles (including Iteration Log) without duplicates, and every section body contains at least one printable non-whitespace character (excluding C0/DEL control characters).
| - **Rules out:** Accepting unclosed code fences, unrecognized ## headings outside fences, duplicate section kinds, or empty/whitespace-only section bodies.
| - **Still allows:** Any total parser that tracks backtick fences, ignores headings inside fences, and returns the exact ordered list of parsed sections.
| - **Freedom O5 leaves:** Fixes the returned List Section uniquely whenever an input is accepted.
| 
| ### refusal_sound
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseSectionsFn) => ∀ (input : String), ∀ (err : HardToVary.SectionsError), @Eq.{1} (Except.{0, 0} HardToVary.SectionsError (List.{0} HardToVary.Section)) (f input) (@Except.error.{0, 0} HardToVary.SectionsError (List.{0} HardToVary.Section) err) → HardToVarySpecification.Records.SectionsRefusal input err
| ```
| 
| - **Requires:** For every input and returned SectionsError, refusal_sound requires SectionsRefusal input err to witness an actual section-parsing defect matching the error constructor.
| - **Rules out:** Refusing valid sections or returning a SectionsError whose defect does not hold of the input.
| - **Still allows:** Any deterministic error choice when an invalid input has multiple simultaneous section defects.
| - **Freedom O5 leaves:** When multiple SectionsRefusal causes hold on the same invalid input, any matching SectionsError constructor is permitted (SectionsFreedom).
| 
| ## Vocabulary
| 
| ### ValidSections, a predicate over `Prod.{0, 0} String (List.{0} HardToVary.Section)`
| 
| ```lean
| fun (p : Prod.{0, 0} String (List.{0} HardToVary.Section)) => HardToVarySpecification.Records.ValidSections (@Prod.fst.{0, 0} String (List.{0} HardToVary.Section) p) (@Prod.snd.{0, 0} String (List.{0} HardToVary.Section) p)
| ```
| 
| - **Requires:** ValidSections holds of (input, secs) iff rawSectionsOf input ends with finalFence = FenceState.outside, every raw section header maps via parseSectionKind? to the corresponding Section in secs with body equal to joinLines of its raw body lines, the section kinds are duplicate-free, and every section body has non-whitespace content (excluding C0/DEL control characters).
| - **Rules out:** Unclosed fences (including fences with trailing spaces on closing fence lines), unrecognized headings, duplicate section kinds, or blank section bodies.
| - **Still allows:** Any input with balanced backtick fences and zero or more distinct, non-blank recognized ## sections.
| - **Freedom O5 leaves:** Predicate defining exact section extraction and validity.
| 
| ### SectionsRefusal, a predicate over `Prod.{0, 0} String HardToVary.SectionsError`
| 
| ```lean
| fun (p : Prod.{0, 0} String HardToVary.SectionsError) => HardToVarySpecification.Records.SectionsRefusal (@Prod.fst.{0, 0} String HardToVary.SectionsError p) (@Prod.snd.{0, 0} String HardToVary.SectionsError p)
| ```
| 
| - **Requires:** SectionsRefusal holds of (input, err) iff err is one of the four closed SectionsError constructors and its corresponding fence, unknown-heading, duplicate-section, or empty-body defect holds of rawSectionsOf input.
| - **Rules out:** Fabricated or mismatched section errors.
| - **Still allows:** Any matching error constructor among defects present in input.
| - **Freedom O5 leaves:** Predicate defining grounded section diagnostics.
| 
| ## Consequences
| 
| ### accepts healthy sections input, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ParseSectionsFn) => @Eq.{1} (Except.{0, 0} HardToVary.SectionsError (List.{0} HardToVary.Section)) (f HardToVarySpecification.Adequacy.sampleSectionsInput) (@Except.ok.{0, 0} HardToVary.SectionsError (List.{0} HardToVary.Section) HardToVarySpecification.Adequacy.sampleSections)
| ```
| 
| - **Requires:** Any subject meeting parseSectionsRecord accepts sampleSectionsInput and returns sampleSections.
| - **Rules out:** Refusing valid fenced Markdown section inputs.
| - **Still allows:** Exact extraction of recognized sections outside code fences.
| - **Freedom O5 leaves:** Fixed uniquely to .ok sampleSections.
| 
| ### refuses unclosed backtick code fence, an entailment: every subject that meets the record satisfies it
| 
| ````lean
| fun (f : HardToVarySpecification.Records.ParseSectionsFn) => ∀ (secs : List.{0} HardToVary.Section), @Ne.{1} (Except.{0, 0} HardToVary.SectionsError (List.{0} HardToVary.Section)) (f "```yaml\\nSTATUS: VERIFIED") (@Except.ok.{0, 0} HardToVary.SectionsError (List.{0} HardToVary.Section) secs)
| ````
| 
| - **Requires:** Any subject meeting parseSectionsRecord refuses an input with an unclosed backtick fence.
| - **Rules out:** Accepting inputs whose code fence never closes.
| - **Still allows:** Refusing with unclosedCodeFence or another holding SectionsRefusal.
| - **Freedom O5 leaves:** Fixes refusal on unclosed fences.
| 
| ## Definitions the record's meaning reaches
| 
| These are not statements of the record: each is a declaration that a statement above depends on, or that says what it is for a subject to meet the record and for a consequence to hold of it as shown, with everything those depend on in turn. Each is printed in full: its type, a definition's value, or for a definition by structural or well-founded recursion the equation that determines it, and an inductive type's constructors, which for a structure are its fields; a theorem's proof and an opaque constant's value are not, since no term that uses them depends on more than their types. Their plain words are those of the statements that use them.
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### HardToVary.SectionsError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.SectionsError.unclosedCodeFence
| 
| ```lean
| HardToVary.SectionsError
| ```
| 
| #### HardToVary.SectionsError.unknownHeading
| 
| ```lean
| ∀ (heading : String), HardToVary.SectionsError
| ```
| 
| #### HardToVary.SectionsError.duplicateSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.SectionsError
| ```
| 
| #### HardToVary.SectionsError.emptySectionBody
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.SectionsError
| ```
| 
| ### HardToVary.SectionKind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.SectionKind.framework
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.executionEvidence
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.codePremiseChecks
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.minimality
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.localRigidity
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.novelReach
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.trustedComputingBase
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.globalLimits
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.falsificationProtocol
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.failClosedDiagnosis
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.iterationLog
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| ### HardToVary.Section
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Section.mk
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), ∀ (body : String), HardToVary.Section
| ```
| 
| ### HardToVarySpecification.Records.ParseSectionsFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| String → Except.{0, 0} HardToVary.SectionsError (List.{0} HardToVary.Section)
| ```
| 
| ### HardToVarySpecification.Records.ValidSections
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (input : String), ∀ (secs : List.{0} HardToVary.Section), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (input : String) => fun (secs : List.{0} HardToVary.Section) => HardToVarySpecification.Records.ValidSections.match_1.{1} (fun (x : Prod.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState) => Prop) (HardToVarySpecification.Records.rawSectionsOf input) (fun (raw : List.{0} (Prod.{0, 0} String (List.{0} String))) => fun (finalFence : HardToVarySpecification.Records.FenceState) => And (@Eq.{1} HardToVarySpecification.Records.FenceState finalFence HardToVarySpecification.Records.FenceState.outside) (And (@Eq.{1} (List.{0} (Option.{0} HardToVary.Section)) (@List.map.{0, 0} (Prod.{0, 0} String (List.{0} String)) (Option.{0} HardToVary.Section) (fun (p : Prod.{0, 0} String (List.{0} String)) => @Option.map.{0, 0} HardToVary.SectionKind HardToVary.Section (fun (k : HardToVary.SectionKind) => HardToVary.Section.mk k (HardToVarySpecification.Records.joinLines (@Prod.snd.{0, 0} String (List.{0} String) p))) (HardToVarySpecification.Records.parseSectionKind? (@Prod.fst.{0, 0} String (List.{0} String) p))) raw) (@List.map.{0, 0} HardToVary.Section (Option.{0} HardToVary.Section) (@Option.some.{0} HardToVary.Section) secs)) (And (@List.Nodup.{0} HardToVary.SectionKind (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) secs)) (∀ (s : HardToVary.Section), @Membership.mem.{0, 0} HardToVary.Section (List.{0} HardToVary.Section) (@List.instMembership.{0} HardToVary.Section) secs s → HardToVarySpecification.Records.HasNonWhitespace (HardToVary.Section.body s)))))
| ```
| 
| ### HardToVarySpecification.Records.ValidSections.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : Prod.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState → Sort u_1), ∀ (x : Prod.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState), ∀ (h_1 : ∀ (raw : List.{0} (Prod.{0, 0} String (List.{0} String))), ∀ (finalFence : HardToVarySpecification.Records.FenceState), motive (@Prod.mk.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState raw finalFence)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : Prod.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState → Sort u_1) => fun (x : Prod.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState) => fun (h_1 : ∀ (raw : List.{0} (Prod.{0, 0} String (List.{0} String))), ∀ (finalFence : HardToVarySpecification.Records.FenceState), motive (@Prod.mk.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState raw finalFence)) => @Prod.casesOn.{u_1, 0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState (fun (x_1 : Prod.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState) => motive x_1) x (fun (fst : List.{0} (Prod.{0, 0} String (List.{0} String))) => fun (snd : HardToVarySpecification.Records.FenceState) => h_1 fst snd)
| ```
| 
| ### HardToVarySpecification.Records.FenceState
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVarySpecification.Records.FenceState.outside
| 
| ```lean
| HardToVarySpecification.Records.FenceState
| ```
| 
| #### HardToVarySpecification.Records.FenceState.inside
| 
| ```lean
| ∀ (ticks : Nat), HardToVarySpecification.Records.FenceState
| ```
| 
| #### HardToVarySpecification.Records.FenceState.invalid
| 
| ```lean
| HardToVarySpecification.Records.FenceState
| ```
| 
| ### HardToVarySpecification.Records.rawSectionsOf
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (input : String), Prod.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState
| ```
| 
| Its value:
| 
| ```lean
| fun (input : String) => HardToVarySpecification.Records.annotateFences.match_1.{1} (fun (x : Prod.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState) => Prod.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState) (HardToVarySpecification.Records.annotateFences HardToVarySpecification.Records.FenceState.outside (HardToVarySpecification.Records.splitLines input)) (fun (annotated : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) => fun (finalFence : HardToVarySpecification.Records.FenceState) => @Prod.mk.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState (HardToVarySpecification.Records.groupRawSectionsAux (@Option.none.{0} (Prod.{0, 0} String (List.{0} String))) annotated) finalFence)
| ```
| 
| ### HardToVarySpecification.Records.annotateFences.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : Prod.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState → Sort u_1), ∀ (x : Prod.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState), ∀ (h_1 : ∀ (tail : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)), ∀ (finalFence : HardToVarySpecification.Records.FenceState), motive (@Prod.mk.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState tail finalFence)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : Prod.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState → Sort u_1) => fun (x : Prod.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState) => fun (h_1 : ∀ (tail : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)), ∀ (finalFence : HardToVarySpecification.Records.FenceState), motive (@Prod.mk.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState tail finalFence)) => @Prod.casesOn.{u_1, 0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState (fun (x_1 : Prod.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState) => motive x_1) x (fun (fst : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) => fun (snd : HardToVarySpecification.Records.FenceState) => h_1 fst snd)
| ```
| 
| ### HardToVarySpecification.Records.annotateFences
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| HardToVarySpecification.Records.FenceState → List.{0} String → Prod.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.annotateFences.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (x : HardToVarySpecification.Records.FenceState), ∀ (x_1 : List.{0} String), @Eq.{1} (Prod.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState) (HardToVarySpecification.Records.annotateFences x x_1) (HardToVarySpecification.Records.annotateFences.match_3.{1} (fun (x_2 : HardToVarySpecification.Records.FenceState) => fun (x_3 : List.{0} String) => Prod.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState) x x_1 (fun (state : HardToVarySpecification.Records.FenceState) => @Prod.mk.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState (@List.nil.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) state) (fun (state : HardToVarySpecification.Records.FenceState) => fun (line : String) => fun (rest : List.{0} String) => HardToVarySpecification.Records.annotateFences.match_1.{1} (fun (x_2 : Prod.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState) => Prod.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState) (HardToVarySpecification.Records.annotateFences (HardToVarySpecification.Records.stepFence state line) rest) (fun (tail : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) => fun (finalFence : HardToVarySpecification.Records.FenceState) => @Prod.mk.{0, 0} (List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) HardToVarySpecification.Records.FenceState (@List.cons.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) (@Prod.mk.{0, 0} HardToVarySpecification.Records.FenceState String state line) tail) finalFence)))
| ```
| 
| The equation determines HardToVarySpecification.Records.annotateFences: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.annotateFences, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.annotateFences and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.annotateFences.match_3
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : HardToVarySpecification.Records.FenceState → List.{0} String → Sort u_1), ∀ (x : HardToVarySpecification.Records.FenceState), ∀ (x_1 : List.{0} String), ∀ (h_1 : ∀ (state : HardToVarySpecification.Records.FenceState), motive state (@List.nil.{0} String)), ∀ (h_2 : ∀ (state : HardToVarySpecification.Records.FenceState), ∀ (line : String), ∀ (rest : List.{0} String), motive state (@List.cons.{0} String line rest)), motive x x_1
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : HardToVarySpecification.Records.FenceState → List.{0} String → Sort u_1) => fun (x : HardToVarySpecification.Records.FenceState) => fun (x_1 : List.{0} String) => fun (h_1 : ∀ (state : HardToVarySpecification.Records.FenceState), motive state (@List.nil.{0} String)) => fun (h_2 : ∀ (state : HardToVarySpecification.Records.FenceState), ∀ (line : String), ∀ (rest : List.{0} String), motive state (@List.cons.{0} String line rest)) => @List.casesOn.{u_1, 0} String (fun (x_2 : List.{0} String) => motive x x_2) x_1 (h_1 x) (fun (head : String) => fun (tail : List.{0} String) => h_2 x head tail)
| ```
| 
| ### HardToVarySpecification.Records.stepFence
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (state : HardToVarySpecification.Records.FenceState), ∀ (line : String), HardToVarySpecification.Records.FenceState
| ```
| 
| Its value:
| 
| ```lean
| fun (state : HardToVarySpecification.Records.FenceState) => fun (line : String) => HardToVarySpecification.Records.stepFence.match_3.{1} (fun (x : HardToVarySpecification.Records.FenceState) => HardToVarySpecification.Records.FenceState) state (fun («_» : Unit) => @ite.{1} HardToVarySpecification.Records.FenceState (@Eq.{1} Bool (HardToVarySpecification.Records.isDisallowedOutsideFence line) Bool.true) (instDecidableEqBool (HardToVarySpecification.Records.isDisallowedOutsideFence line) Bool.true) HardToVarySpecification.Records.FenceState.invalid (HardToVarySpecification.Records.stepFence.match_1.{1} (fun (x : Option.{0} Nat) => HardToVarySpecification.Records.FenceState) (HardToVarySpecification.Records.fenceOpen? line) (fun (k : Nat) => HardToVarySpecification.Records.FenceState.inside k) (fun (x : Unit) => HardToVarySpecification.Records.FenceState.outside))) (fun (k : Nat) => @ite.{1} HardToVarySpecification.Records.FenceState (@Eq.{1} Bool (HardToVarySpecification.Records.isFenceClose k line) Bool.true) (instDecidableEqBool (HardToVarySpecification.Records.isFenceClose k line) Bool.true) HardToVarySpecification.Records.FenceState.outside (@ite.{1} HardToVarySpecification.Records.FenceState (@Eq.{1} Bool (HardToVarySpecification.Records.isInvalidFenceClose k line) Bool.true) (instDecidableEqBool (HardToVarySpecification.Records.isInvalidFenceClose k line) Bool.true) HardToVarySpecification.Records.FenceState.invalid (HardToVarySpecification.Records.FenceState.inside k))) (fun («_» : Unit) => HardToVarySpecification.Records.FenceState.invalid)
| ```
| 
| ### HardToVarySpecification.Records.stepFence.match_3
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : HardToVarySpecification.Records.FenceState → Sort u_1), ∀ (state : HardToVarySpecification.Records.FenceState), ∀ (h_1 : ∀ («_» : Unit), motive HardToVarySpecification.Records.FenceState.outside), ∀ (h_2 : ∀ (k : Nat), motive (HardToVarySpecification.Records.FenceState.inside k)), ∀ (h_3 : ∀ («_» : Unit), motive HardToVarySpecification.Records.FenceState.invalid), motive state
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : HardToVarySpecification.Records.FenceState → Sort u_1) => fun (state : HardToVarySpecification.Records.FenceState) => fun (h_1 : ∀ («_» : Unit), motive HardToVarySpecification.Records.FenceState.outside) => fun (h_2 : ∀ (k : Nat), motive (HardToVarySpecification.Records.FenceState.inside k)) => fun (h_3 : ∀ («_» : Unit), motive HardToVarySpecification.Records.FenceState.invalid) => @HardToVarySpecification.Records.FenceState.casesOn.{u_1} (fun (x : HardToVarySpecification.Records.FenceState) => motive x) state (h_1 Unit.unit) (fun (ticks : Nat) => h_2 ticks) (h_3 Unit.unit)
| ```
| 
| ### HardToVarySpecification.Records.FenceState.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : HardToVarySpecification.Records.FenceState), Sort u}, ∀ (t : HardToVarySpecification.Records.FenceState), ∀ (outside : motive HardToVarySpecification.Records.FenceState.outside), ∀ (inside : ∀ (ticks : Nat), motive (HardToVarySpecification.Records.FenceState.inside ticks)), ∀ (invalid : motive HardToVarySpecification.Records.FenceState.invalid), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : HardToVarySpecification.Records.FenceState), Sort u} => fun (t : HardToVarySpecification.Records.FenceState) => fun (outside : motive HardToVarySpecification.Records.FenceState.outside) => fun (inside : ∀ (ticks : Nat), motive (HardToVarySpecification.Records.FenceState.inside ticks)) => fun (invalid : motive HardToVarySpecification.Records.FenceState.invalid) => @HardToVarySpecification.Records.FenceState.rec.{u} motive outside (fun (ticks : Nat) => inside ticks) invalid t
| ```
| 
| ### HardToVarySpecification.Records.isDisallowedOutsideFence
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (line : String), Bool
| ```
| 
| Its value:
| 
| ```lean
| fun (line : String) => have cs : List.{0} Char := String.toList line; have s : Nat := HardToVarySpecification.Records.leadingSpaces cs; have afterSpaces : List.{0} Char := @List.drop.{0} Char s cs; @ite.{1} Bool (@LE.le.{0} Nat instLENat s (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (Nat.decLe s (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (have t : Nat := HardToVarySpecification.Records.leadingTildes afterSpaces; have b : Nat := HardToVarySpecification.Records.leadingBackticks afterSpaces; have afterTicks : List.{0} Char := @List.drop.{0} Char b afterSpaces; Bool.or (@Decidable.decide (@GE.ge.{0} Nat instLENat t (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (Nat.decLe (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) t)) (Bool.and (Bool.and (@Decidable.decide (@GE.ge.{0} Nat instLENat s (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))) (Nat.decLe (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1))) s)) (@Decidable.decide (@GE.ge.{0} Nat instLENat b (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (Nat.decLe (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) b))) (Bool.not (@List.contains.{0} Char (@instBEqOfDecidableEq.{0} Char instDecidableEqChar) afterTicks (Char.ofNat (nat_lit 96)))))) Bool.false
| ```
| 
| ### HardToVarySpecification.Records.leadingSpaces
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| List.{0} Char → Nat
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.leadingSpaces.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (x : List.{0} Char), @Eq.{1} Nat (HardToVarySpecification.Records.leadingSpaces x) (HardToVarySpecification.Records.leadingSpaces.match_1.{1} (fun (x_1 : List.{0} Char) => Nat) x (fun (rest : List.{0} Char) => @HAdd.hAdd.{0, 0, 0} Nat Nat Nat (@instHAdd.{0} Nat instAddNat) (HardToVarySpecification.Records.leadingSpaces rest) (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))) (fun (x_1 : List.{0} Char) => @OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0))))
| ```
| 
| The equation determines HardToVarySpecification.Records.leadingSpaces: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.leadingSpaces, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.leadingSpaces and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.leadingSpaces.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 32)) rest)), ∀ (h_2 : ∀ (x_1 : List.{0} Char), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 32)) rest)) => fun (h_2 : ∀ (x_1 : List.{0} Char), motive x_1) => @HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 32))) (instDecidableEqChar head (Char.ofNat (nat_lit 32))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 32)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (h_1 tail) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 32)))) => h_2 (@List.cons.{0} Char head tail))) (fun (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{0} Char x)) => h_2 x)
| ```
| 
| ### HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1
| 
| A definition. It has the universe parameters u_1, u, in that order. Its type:
| 
| ```lean
| ∀ {α : Type u}, ∀ {motive : ∀ (t : List.{u} α), Sort u_1}, ∀ (t : List.{u} α), ∀ (cons : ∀ (head : α), ∀ (tail : List.{u} α), motive (@List.cons.{u} α head tail)), (∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α t)), motive t) → motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Type u} => fun {motive : ∀ (t : List.{u} α), Sort u_1} => fun (t : List.{u} α) => fun (cons : ∀ (head : α), ∀ (tail : List.{u} α), motive (@List.cons.{u} α head tail)) => @List.rec.{u_1, u} α (fun (x : List.{u} α) => (∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α x)), motive x) → motive x) (fun («else» : ∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α (@List.nil.{u} α))), motive (@List.nil.{u} α)) => «else» (@Nat.ne_of_beq_eq_false (Nat.land (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1))) (Nat.shiftRight (nat_lit 2) (nat_lit 0))) (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1))) (@Eq.refl.{1} Bool Bool.false))) (fun (head : α) => fun (tail : List.{u} α) => fun (tail_ih : (∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α tail)), motive tail) → motive tail) => fun («else» : ∀ (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{u} α (@List.cons.{u} α head tail))), motive (@List.cons.{u} α head tail)) => cons head tail) t
| ```
| 
| ### HardToVarySpecification.Records.leadingTildes
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| List.{0} Char → Nat
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.leadingTildes.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (x : List.{0} Char), @Eq.{1} Nat (HardToVarySpecification.Records.leadingTildes x) (HardToVarySpecification.Records.leadingTildes.match_1.{1} (fun (x_1 : List.{0} Char) => Nat) x (fun (rest : List.{0} Char) => @HAdd.hAdd.{0, 0, 0} Nat Nat Nat (@instHAdd.{0} Nat instAddNat) (HardToVarySpecification.Records.leadingTildes rest) (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))) (fun (x_1 : List.{0} Char) => @OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0))))
| ```
| 
| The equation determines HardToVarySpecification.Records.leadingTildes: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.leadingTildes, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.leadingTildes and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.leadingTildes.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 126)) rest)), ∀ (h_2 : ∀ (x_1 : List.{0} Char), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 126)) rest)) => fun (h_2 : ∀ (x_1 : List.{0} Char), motive x_1) => @HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 126))) (instDecidableEqChar head (Char.ofNat (nat_lit 126))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 126)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (h_1 tail) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 126)))) => h_2 (@List.cons.{0} Char head tail))) (fun (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{0} Char x)) => h_2 x)
| ```
| 
| ### HardToVarySpecification.Records.leadingBackticks
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| List.{0} Char → Nat
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.leadingBackticks.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (x : List.{0} Char), @Eq.{1} Nat (HardToVarySpecification.Records.leadingBackticks x) (HardToVarySpecification.Records.leadingBackticks.match_1.{1} (fun (x_1 : List.{0} Char) => Nat) x (fun (rest : List.{0} Char) => @HAdd.hAdd.{0, 0, 0} Nat Nat Nat (@instHAdd.{0} Nat instAddNat) (HardToVarySpecification.Records.leadingBackticks rest) (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))) (fun (x_1 : List.{0} Char) => @OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0))))
| ```
| 
| The equation determines HardToVarySpecification.Records.leadingBackticks: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.leadingBackticks, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.leadingBackticks and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.leadingBackticks.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 96)) rest)), ∀ (h_2 : ∀ (x_1 : List.{0} Char), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 96)) rest)) => fun (h_2 : ∀ (x_1 : List.{0} Char), motive x_1) => @HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 96))) (instDecidableEqChar head (Char.ofNat (nat_lit 96))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 96)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (h_1 tail) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 96)))) => h_2 (@List.cons.{0} Char head tail))) (fun (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{0} Char x)) => h_2 x)
| ```
| 
| ### HardToVarySpecification.Records.stepFence.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : Option.{0} Nat → Sort u_1), ∀ (x : Option.{0} Nat), ∀ (h_1 : ∀ (k : Nat), motive (@Option.some.{0} Nat k)), ∀ (h_2 : ∀ («_» : Unit), motive (@Option.none.{0} Nat)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : Option.{0} Nat → Sort u_1) => fun (x : Option.{0} Nat) => fun (h_1 : ∀ (k : Nat), motive (@Option.some.{0} Nat k)) => fun (h_2 : ∀ («_» : Unit), motive (@Option.none.{0} Nat)) => @Option.casesOn.{u_1, 0} Nat (fun (x_1 : Option.{0} Nat) => motive x_1) x (h_2 Unit.unit) (fun (val : Nat) => h_1 val)
| ```
| 
| ### HardToVarySpecification.Records.fenceOpen?
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (line : String), Option.{0} Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (line : String) => have n : Nat := HardToVarySpecification.Records.leadingBackticks (String.toList line); have rest : List.{0} Char := @List.drop.{0} Char n (String.toList line); @ite.{1} (Option.{0} Nat) (And (@GE.ge.{0} Nat instLENat n (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (Not (@Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) rest (Char.ofNat (nat_lit 96))))) (@instDecidableAnd (@GE.ge.{0} Nat instLENat n (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (Not (@Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) rest (Char.ofNat (nat_lit 96)))) (Nat.decLe (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) n) (@instDecidableNot (@Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) rest (Char.ofNat (nat_lit 96))) (@List.instDecidableMemOfLawfulBEq.{0} Char (@instBEqOfDecidableEq.{0} Char instDecidableEqChar) (@instLawfulBEq.{0} Char instDecidableEqChar) (Char.ofNat (nat_lit 96)) rest))) (@Option.some.{0} Nat n) (@Option.none.{0} Nat)
| ```
| 
| ### HardToVarySpecification.Records.isFenceClose
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (k : Nat), ∀ (line : String), Bool
| ```
| 
| Its value:
| 
| ```lean
| fun (k : Nat) => fun (line : String) => have n : Nat := HardToVarySpecification.Records.leadingBackticks (String.toList line); have rest : List.{0} Char := @List.drop.{0} Char n (String.toList line); Bool.and (@Decidable.decide (@GE.ge.{0} Nat instLENat n k) (Nat.decLe k n)) (@List.isEmpty.{0} Char rest)
| ```
| 
| ### HardToVarySpecification.Records.isInvalidFenceClose
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (k : Nat), ∀ (line : String), Bool
| ```
| 
| Its value:
| 
| ```lean
| fun (k : Nat) => fun (line : String) => have cs : List.{0} Char := String.toList line; have s : Nat := HardToVarySpecification.Records.leadingSpaces cs; have afterSpaces : List.{0} Char := @List.drop.{0} Char s cs; have n : Nat := HardToVarySpecification.Records.leadingBackticks afterSpaces; have rest : List.{0} Char := @List.drop.{0} Char n afterSpaces; Bool.and (Bool.and (@Decidable.decide (@LE.le.{0} Nat instLENat s (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (Nat.decLe s (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))))) (@Decidable.decide (@GE.ge.{0} Nat instLENat n k) (Nat.decLe k n))) (Bool.or (@Decidable.decide (@GE.ge.{0} Nat instLENat s (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1)))) (Nat.decLe (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1))) s)) (Bool.not (@List.isEmpty.{0} Char rest)))
| ```
| 
| ### HardToVarySpecification.Records.splitLines
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), List.{0} String
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @List.map.{0, 0} String String HardToVarySpecification.Records.stripTrailingCR (HardToVarySpecification.Records.splitLinesChars (@List.nil.{0} Char) (String.toList s))
| ```
| 
| ### HardToVarySpecification.Records.stripTrailingCR
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), String
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => HardToVarySpecification.Records.stripTrailingCR.match_1.{1} (fun (x : List.{0} Char) => String) (@List.reverse.{0} Char (String.toList s)) (fun (rest : List.{0} Char) => String.ofList (@List.reverse.{0} Char rest)) (fun (x : List.{0} Char) => s)
| ```
| 
| ### HardToVarySpecification.Records.stripTrailingCR.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 13)) rest)), ∀ (h_2 : ∀ (x_1 : List.{0} Char), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 13)) rest)) => fun (h_2 : ∀ (x_1 : List.{0} Char), motive x_1) => @HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 13))) (instDecidableEqChar head (Char.ofNat (nat_lit 13))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 13)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (h_1 tail) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 13)))) => h_2 (@List.cons.{0} Char head tail))) (fun (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{0} Char x)) => h_2 x)
| ```
| 
| ### HardToVarySpecification.Records.splitLinesChars
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (acc : List.{0} Char), List.{0} Char → List.{0} String
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.splitLinesChars.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (acc : List.{0} Char), ∀ (x : List.{0} Char), @Eq.{1} (List.{0} String) (HardToVarySpecification.Records.splitLinesChars acc x) (HardToVarySpecification.Records.splitLinesChars.match_1.{1} (fun (x_1 : List.{0} Char) => List.{0} String) x (fun («_» : Unit) => @List.cons.{0} String (String.ofList (@List.reverse.{0} Char acc)) (@List.nil.{0} String)) (fun (rest : List.{0} Char) => @List.cons.{0} String (String.ofList (@List.reverse.{0} Char acc)) (HardToVarySpecification.Records.splitLinesChars (@List.nil.{0} Char) rest)) (fun (c : Char) => fun (rest : List.{0} Char) => HardToVarySpecification.Records.splitLinesChars (@List.cons.{0} Char c acc) rest))
| ```
| 
| The equation determines HardToVarySpecification.Records.splitLinesChars: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.splitLinesChars, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.splitLinesChars and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.splitLinesChars.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)), ∀ (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 10)) rest)), ∀ (h_3 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} Char)) => fun (h_2 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 10)) rest)) => fun (h_3 : ∀ (c : Char), ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char c rest)) => @List.casesOn.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (h_1 Unit.unit) (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 10))) (instDecidableEqChar head (Char.ofNat (nat_lit 10))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 10)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (h_2 tail) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 10)))) => h_3 head tail))
| ```
| 
| ### HardToVarySpecification.Records.groupRawSectionsAux
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (current : Option.{0} (Prod.{0, 0} String (List.{0} String))), List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) → List.{0} (Prod.{0, 0} String (List.{0} String))
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.groupRawSectionsAux.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (current : Option.{0} (Prod.{0, 0} String (List.{0} String))), ∀ (x : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)), @Eq.{1} (List.{0} (Prod.{0, 0} String (List.{0} String))) (HardToVarySpecification.Records.groupRawSectionsAux current x) (HardToVarySpecification.Records.groupRawSectionsAux.match_7.{1} (fun (x_1 : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) => List.{0} (Prod.{0, 0} String (List.{0} String))) x (fun («_» : Unit) => HardToVarySpecification.Records.groupRawSectionsAux.match_1.{1} (fun (x_1 : Option.{0} (Prod.{0, 0} String (List.{0} String))) => List.{0} (Prod.{0, 0} String (List.{0} String))) current (fun (x_1 : Unit) => @List.nil.{0} (Prod.{0, 0} String (List.{0} String))) (fun (title : String) => fun (revBody : List.{0} String) => @List.cons.{0} (Prod.{0, 0} String (List.{0} String)) (@Prod.mk.{0, 0} String (List.{0} String) title (@List.reverse.{0} String revBody)) (@List.nil.{0} (Prod.{0, 0} String (List.{0} String))))) (fun (line : String) => fun (rest : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) => HardToVarySpecification.Records.groupRawSectionsAux.match_5.{1} (fun (x_1 : Option.{0} String) => List.{0} (Prod.{0, 0} String (List.{0} String))) (HardToVarySpecification.Records.headingTitle? line) (fun (title : String) => have done : List.{0} (Prod.{0, 0} String (List.{0} String)) := HardToVarySpecification.Records.groupRawSectionsAux.match_1.{1} (fun (x_1 : Option.{0} (Prod.{0, 0} String (List.{0} String))) => List.{0} (Prod.{0, 0} String (List.{0} String))) current (fun («_» : Unit) => @List.nil.{0} (Prod.{0, 0} String (List.{0} String))) (fun (prevTitle : String) => fun (revBody : List.{0} String) => @List.cons.{0} (Prod.{0, 0} String (List.{0} String)) (@Prod.mk.{0, 0} String (List.{0} String) prevTitle (@List.reverse.{0} String revBody)) (@List.nil.{0} (Prod.{0, 0} String (List.{0} String)))); @HAppend.hAppend.{0, 0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) (List.{0} (Prod.{0, 0} String (List.{0} String))) (List.{0} (Prod.{0, 0} String (List.{0} String))) (@instHAppendOfAppend.{0} (List.{0} (Prod.{0, 0} String (List.{0} String))) (@List.instAppend.{0} (Prod.{0, 0} String (List.{0} String)))) done (HardToVarySpecification.Records.groupRawSectionsAux (@Option.some.{0} (Prod.{0, 0} String (List.{0} String)) (@Prod.mk.{0, 0} String (List.{0} String) title (@List.nil.{0} String))) rest)) (fun («_» : Unit) => have nextCur : Option.{0} (Prod.{0, 0} String (List.{0} String)) := @Option.map.{0, 0} (Prod.{0, 0} String (List.{0} String)) (Prod.{0, 0} String (List.{0} String)) (fun (x_1 : Prod.{0, 0} String (List.{0} String)) => HardToVarySpecification.Records.groupRawSectionsAux.match_3.{1} (fun (x_2 : Prod.{0, 0} String (List.{0} String)) => Prod.{0, 0} String (List.{0} String)) x_1 (fun (t : String) => fun (rb : List.{0} String) => @Prod.mk.{0, 0} String (List.{0} String) t (@List.cons.{0} String line rb))) current; HardToVarySpecification.Records.groupRawSectionsAux nextCur rest)) (fun (ticks : Nat) => fun (line : String) => fun (rest : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) => have nextCur : Option.{0} (Prod.{0, 0} String (List.{0} String)) := @Option.map.{0, 0} (Prod.{0, 0} String (List.{0} String)) (Prod.{0, 0} String (List.{0} String)) (fun (x_1 : Prod.{0, 0} String (List.{0} String)) => HardToVarySpecification.Records.groupRawSectionsAux.match_3.{1} (fun (x_2 : Prod.{0, 0} String (List.{0} String)) => Prod.{0, 0} String (List.{0} String)) x_1 (fun (t : String) => fun (rb : List.{0} String) => @Prod.mk.{0, 0} String (List.{0} String) t (@List.cons.{0} String line rb))) current; HardToVarySpecification.Records.groupRawSectionsAux nextCur rest) (fun (line : String) => fun (rest : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) => have nextCur : Option.{0} (Prod.{0, 0} String (List.{0} String)) := @Option.map.{0, 0} (Prod.{0, 0} String (List.{0} String)) (Prod.{0, 0} String (List.{0} String)) (fun (x_1 : Prod.{0, 0} String (List.{0} String)) => HardToVarySpecification.Records.groupRawSectionsAux.match_3.{1} (fun (x_2 : Prod.{0, 0} String (List.{0} String)) => Prod.{0, 0} String (List.{0} String)) x_1 (fun (t : String) => fun (rb : List.{0} String) => @Prod.mk.{0, 0} String (List.{0} String) t (@List.cons.{0} String line rb))) current; HardToVarySpecification.Records.groupRawSectionsAux nextCur rest))
| ```
| 
| The equation determines HardToVarySpecification.Records.groupRawSectionsAux: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.groupRawSectionsAux, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.groupRawSectionsAux and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.groupRawSectionsAux.match_7
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) → Sort u_1), ∀ (x : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)), ∀ (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String))), ∀ (h_2 : ∀ (line : String), ∀ (rest : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)), motive (@List.cons.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) (@Prod.mk.{0, 0} HardToVarySpecification.Records.FenceState String HardToVarySpecification.Records.FenceState.outside line) rest)), ∀ (h_3 : ∀ (ticks : Nat), ∀ (line : String), ∀ (rest : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)), motive (@List.cons.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) (@Prod.mk.{0, 0} HardToVarySpecification.Records.FenceState String (HardToVarySpecification.Records.FenceState.inside ticks) line) rest)), ∀ (h_4 : ∀ (line : String), ∀ (rest : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)), motive (@List.cons.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) (@Prod.mk.{0, 0} HardToVarySpecification.Records.FenceState String HardToVarySpecification.Records.FenceState.invalid line) rest)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) → Sort u_1) => fun (x : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) => fun (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String))) => fun (h_2 : ∀ (line : String), ∀ (rest : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)), motive (@List.cons.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) (@Prod.mk.{0, 0} HardToVarySpecification.Records.FenceState String HardToVarySpecification.Records.FenceState.outside line) rest)) => fun (h_3 : ∀ (ticks : Nat), ∀ (line : String), ∀ (rest : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)), motive (@List.cons.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) (@Prod.mk.{0, 0} HardToVarySpecification.Records.FenceState String (HardToVarySpecification.Records.FenceState.inside ticks) line) rest)) => fun (h_4 : ∀ (line : String), ∀ (rest : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)), motive (@List.cons.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) (@Prod.mk.{0, 0} HardToVarySpecification.Records.FenceState String HardToVarySpecification.Records.FenceState.invalid line) rest)) => @List.casesOn.{u_1, 0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) (fun (x_1 : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) => motive x_1) x (h_1 Unit.unit) (fun (head : Prod.{0, 0} HardToVarySpecification.Records.FenceState String) => fun (tail : List.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String)) => @Prod.casesOn.{u_1, 0, 0} HardToVarySpecification.Records.FenceState String (fun (x_1 : Prod.{0, 0} HardToVarySpecification.Records.FenceState String) => motive (@List.cons.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) x_1 tail)) head (fun (fst : HardToVarySpecification.Records.FenceState) => fun (snd : String) => @HardToVarySpecification.Records.FenceState.casesOn.{u_1} (fun (x_1 : HardToVarySpecification.Records.FenceState) => motive (@List.cons.{0} (Prod.{0, 0} HardToVarySpecification.Records.FenceState String) (@Prod.mk.{0, 0} HardToVarySpecification.Records.FenceState String x_1 snd) tail)) fst (h_2 snd tail) (fun (ticks : Nat) => h_3 ticks snd tail) (h_4 snd tail)))
| ```
| 
| ### HardToVarySpecification.Records.groupRawSectionsAux.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : Option.{0} (Prod.{0, 0} String (List.{0} String)) → Sort u_1), ∀ (current : Option.{0} (Prod.{0, 0} String (List.{0} String))), ∀ (h_1 : ∀ («_» : Unit), motive (@Option.none.{0} (Prod.{0, 0} String (List.{0} String)))), ∀ (h_2 : ∀ (title : String), ∀ (revBody : List.{0} String), motive (@Option.some.{0} (Prod.{0, 0} String (List.{0} String)) (@Prod.mk.{0, 0} String (List.{0} String) title revBody))), motive current
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : Option.{0} (Prod.{0, 0} String (List.{0} String)) → Sort u_1) => fun (current : Option.{0} (Prod.{0, 0} String (List.{0} String))) => fun (h_1 : ∀ («_» : Unit), motive (@Option.none.{0} (Prod.{0, 0} String (List.{0} String)))) => fun (h_2 : ∀ (title : String), ∀ (revBody : List.{0} String), motive (@Option.some.{0} (Prod.{0, 0} String (List.{0} String)) (@Prod.mk.{0, 0} String (List.{0} String) title revBody))) => @Option.casesOn.{u_1, 0} (Prod.{0, 0} String (List.{0} String)) (fun (x : Option.{0} (Prod.{0, 0} String (List.{0} String))) => motive x) current (h_1 Unit.unit) (fun (val : Prod.{0, 0} String (List.{0} String)) => @Prod.casesOn.{u_1, 0, 0} String (List.{0} String) (fun (x : Prod.{0, 0} String (List.{0} String)) => motive (@Option.some.{0} (Prod.{0, 0} String (List.{0} String)) x)) val (fun (fst : String) => fun (snd : List.{0} String) => h_2 fst snd))
| ```
| 
| ### HardToVarySpecification.Records.groupRawSectionsAux.match_5
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : Option.{0} String → Sort u_1), ∀ (x : Option.{0} String), ∀ (h_1 : ∀ (title : String), motive (@Option.some.{0} String title)), ∀ (h_2 : ∀ («_» : Unit), motive (@Option.none.{0} String)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : Option.{0} String → Sort u_1) => fun (x : Option.{0} String) => fun (h_1 : ∀ (title : String), motive (@Option.some.{0} String title)) => fun (h_2 : ∀ («_» : Unit), motive (@Option.none.{0} String)) => @Option.casesOn.{u_1, 0} String (fun (x_1 : Option.{0} String) => motive x_1) x (h_2 Unit.unit) (fun (val : String) => h_1 val)
| ```
| 
| ### HardToVarySpecification.Records.headingTitle?
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (line : String), Option.{0} String
| ```
| 
| Its value:
| 
| ```lean
| fun (line : String) => have cs : List.{0} Char := String.toList line; have s : Nat := HardToVarySpecification.Records.leadingSpaces cs; @ite.{1} (Option.{0} String) (@LE.le.{0} Nat instLENat s (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (Nat.decLe s (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (HardToVarySpecification.Records.headingTitle?.match_1.{1} (fun (x : List.{0} Char) => Option.{0} String) (@List.drop.{0} Char s cs) (fun (rest : List.{0} Char) => @ite.{1} (Option.{0} String) (@Eq.{1} Bool (@BEq.beq.{0} Nat (@instBEqOfDecidableEq.{0} Nat instDecidableEqNat) s (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) Bool.true) (instDecidableEqBool (@BEq.beq.{0} Nat (@instBEqOfDecidableEq.{0} Nat instDecidableEqNat) s (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) Bool.true) (@Option.some.{0} String (String.ofList rest)) (@Option.some.{0} String line)) (fun (tail : List.{0} Char) => @Option.some.{0} String line) (fun («_» : Unit) => @Option.some.{0} String line) (fun (x : List.{0} Char) => @Option.none.{0} String)) (@Option.none.{0} String)
| ```
| 
| ### HardToVarySpecification.Records.headingTitle?.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} Char → Sort u_1), ∀ (x : List.{0} Char), ∀ (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 32)) rest)))), ∀ (h_2 : ∀ (tail : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 9)) tail)))), ∀ (h_3 : ∀ («_» : Unit), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.nil.{0} Char)))), ∀ (h_4 : ∀ (x_1 : List.{0} Char), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} Char → Sort u_1) => fun (x : List.{0} Char) => fun (h_1 : ∀ (rest : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 32)) rest)))) => fun (h_2 : ∀ (tail : List.{0} Char), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 9)) tail)))) => fun (h_3 : ∀ («_» : Unit), motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.nil.{0} Char)))) => fun (h_4 : ∀ (x_1 : List.{0} Char), motive x_1) => @HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive x_1) x (fun (head : Char) => fun (tail : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char head tail)) (@Eq.{1} Char head (Char.ofNat (nat_lit 35))) (instDecidableEqChar head (Char.ofNat (nat_lit 35))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 35)) (fun (x_1 : Char) => motive (@List.cons.{0} Char x_1 tail)) (@HardToVarySpecification.Records.stripTrailingCR._sparseCasesOn_1.{u_1, 0} Char (fun (x_1 : List.{0} Char) => motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) x_1)) tail (fun (x_1 : Char) => fun (x_2 : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char x_1 x_2))) (@Eq.{1} Char x_1 (Char.ofNat (nat_lit 35))) (instDecidableEqChar x_1 (Char.ofNat (nat_lit 35))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 35)) (fun (x_3 : Char) => motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char x_3 x_2))) (@List.casesOn.{u_1, 0} Char (fun (x_3 : List.{0} Char) => motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) x_3))) x_2 (h_3 Unit.unit) (fun (x_3 : Char) => fun (x_4 : List.{0} Char) => @dite.{u_1} (motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char x_3 x_4)))) (@Eq.{1} Char x_3 (Char.ofNat (nat_lit 32))) (instDecidableEqChar x_3 (Char.ofNat (nat_lit 32))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 32)) (fun (x_5 : Char) => motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char x_5 x_4)))) (h_1 x_4) x_3) (fun (x_5 : Not (@Eq.{1} Char x_3 (Char.ofNat (nat_lit 32)))) => @dite.{u_1} (motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char x_3 x_4)))) (@Eq.{1} Char x_3 (Char.ofNat (nat_lit 9))) (instDecidableEqChar x_3 (Char.ofNat (nat_lit 9))) (@Eq.ndrec_symm.{u_1, 1} Char (Char.ofNat (nat_lit 9)) (fun (x_6 : Char) => motive (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char x_6 x_4)))) (h_2 x_4) x_3) (fun (x_6 : Not (@Eq.{1} Char x_3 (Char.ofNat (nat_lit 9)))) => h_4 (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char x_3 x_4))))))) x_1) (fun (x_3 : Not (@Eq.{1} Char x_1 (Char.ofNat (nat_lit 35)))) => h_4 (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) (@List.cons.{0} Char x_1 x_2)))) (fun (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{0} Char tail)) => h_4 (@List.cons.{0} Char (Char.ofNat (nat_lit 35)) tail))) head) (fun (x_1 : Not (@Eq.{1} Char head (Char.ofNat (nat_lit 35)))) => h_4 (@List.cons.{0} Char head tail))) (fun (h : Nat.hasNotBit (nat_lit 2) (@List.ctorIdx.{0} Char x)) => h_4 x)
| ```
| 
| ### HardToVarySpecification.Records.groupRawSectionsAux.match_3
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : Prod.{0, 0} String (List.{0} String) → Sort u_1), ∀ (x : Prod.{0, 0} String (List.{0} String)), ∀ (h_1 : ∀ (t : String), ∀ (rb : List.{0} String), motive (@Prod.mk.{0, 0} String (List.{0} String) t rb)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : Prod.{0, 0} String (List.{0} String) → Sort u_1) => fun (x : Prod.{0, 0} String (List.{0} String)) => fun (h_1 : ∀ (t : String), ∀ (rb : List.{0} String), motive (@Prod.mk.{0, 0} String (List.{0} String) t rb)) => @Prod.casesOn.{u_1, 0, 0} String (List.{0} String) (fun (x_1 : Prod.{0, 0} String (List.{0} String)) => motive x_1) x (fun (fst : String) => fun (snd : List.{0} String) => h_1 fst snd)
| ```
| 
| ### HardToVarySpecification.Records.joinLines
| 
| A definition by structural recursion. It has no universe parameter. Its type:
| 
| ```lean
| List.{0} String → String
| ```
| 
| Its value is not printed: Lean compiles a definition by recursion into a term its syntax cannot write. In its place is the equation Lean proves for it, `HardToVarySpecification.Records.joinLines.eq_def`, which Lean's kernel checked, stating its value at every argument:
| 
| ```lean
| ∀ (x : List.{0} String), @Eq.{1} String (HardToVarySpecification.Records.joinLines x) (HardToVarySpecification.Records.joinLines.match_1.{1} (fun (x_1 : List.{0} String) => String) x (fun («_» : Unit) => "") (fun (x_1 : String) => x_1) (fun (x_1 : String) => fun (rest : List.{0} String) => @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) x_1 "\\n") (HardToVarySpecification.Records.joinLines rest)))
| ```
| 
| The equation determines HardToVarySpecification.Records.joinLines: Lean accepts a definition by structural recursion only when the right of the equation uses the values of HardToVarySpecification.Records.joinLines, and of any function defined together with it, only at structural subterms of the arguments it recurses on, so only one function, or family of functions defined together, satisfies their equations. HardToVarySpecification.Records.joinLines and its equation rest on no axiom but Lean's own.
| 
| ### HardToVarySpecification.Records.joinLines.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : List.{0} String → Sort u_1), ∀ (x : List.{0} String), ∀ (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} String)), ∀ (h_2 : ∀ (x_1 : String), motive (@List.cons.{0} String x_1 (@List.nil.{0} String))), ∀ (h_3 : ∀ (x_1 : String), ∀ (rest : List.{0} String), motive (@List.cons.{0} String x_1 rest)), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : List.{0} String → Sort u_1) => fun (x : List.{0} String) => fun (h_1 : ∀ («_» : Unit), motive (@List.nil.{0} String)) => fun (h_2 : ∀ (x_1 : String), motive (@List.cons.{0} String x_1 (@List.nil.{0} String))) => fun (h_3 : ∀ (x_1 : String), ∀ (rest : List.{0} String), motive (@List.cons.{0} String x_1 rest)) => @List.casesOn.{u_1, 0} String (fun (x_1 : List.{0} String) => motive x_1) x (h_1 Unit.unit) (fun (head : String) => fun (tail : List.{0} String) => @HardToVarySpecification.Records.joinLines._sparseCasesOn_1.{u_1, 0} String (fun (x_1 : List.{0} String) => motive (@List.cons.{0} String head x_1)) tail (h_2 head) (fun (h : Nat.hasNotBit (nat_lit 1) (@List.ctorIdx.{0} String tail)) => h_3 head tail))
| ```
| 
| ### HardToVarySpecification.Records.joinLines._sparseCasesOn_1
| 
| A definition. It has the universe parameters u_1, u, in that order. Its type:
| 
| ```lean
| ∀ {α : Type u}, ∀ {motive : ∀ (t : List.{u} α), Sort u_1}, ∀ (t : List.{u} α), ∀ (nil : motive (@List.nil.{u} α)), (∀ (h : Nat.hasNotBit (nat_lit 1) (@List.ctorIdx.{u} α t)), motive t) → motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Type u} => fun {motive : ∀ (t : List.{u} α), Sort u_1} => fun (t : List.{u} α) => fun (nil : motive (@List.nil.{u} α)) => @List.rec.{u_1, u} α (fun (x : List.{u} α) => (∀ (h : Nat.hasNotBit (nat_lit 1) (@List.ctorIdx.{u} α x)), motive x) → motive x) (fun («else» : ∀ (h : Nat.hasNotBit (nat_lit 1) (@List.ctorIdx.{u} α (@List.nil.{u} α))), motive (@List.nil.{u} α)) => nil) (fun (head : α) => fun (tail : List.{u} α) => fun (tail_ih : (∀ (h : Nat.hasNotBit (nat_lit 1) (@List.ctorIdx.{u} α tail)), motive tail) → motive tail) => fun («else» : ∀ (h : Nat.hasNotBit (nat_lit 1) (@List.ctorIdx.{u} α (@List.cons.{u} α head tail))), motive (@List.cons.{u} α head tail)) => «else» (@Nat.ne_of_beq_eq_false (Nat.land (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1))) (Nat.shiftRight (nat_lit 1) (nat_lit 1))) (@OfNat.ofNat.{0} Nat (nat_lit 1) (instOfNatNat (nat_lit 1))) (@Eq.refl.{1} Bool Bool.false))) t
| ```
| 
| ### HardToVarySpecification.Records.parseSectionKind?
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String → Option.{0} HardToVary.SectionKind
| ```
| 
| Its value:
| 
| ```lean
| fun (x : String) => HardToVarySpecification.Records.parseSectionKind?.match_1.{1} (fun (x_1 : String) => Option.{0} HardToVary.SectionKind) x (fun («_» : Unit) => @Option.some.{0} HardToVary.SectionKind HardToVary.SectionKind.framework) (fun («_» : Unit) => @Option.some.{0} HardToVary.SectionKind HardToVary.SectionKind.executionEvidence) (fun («_» : Unit) => @Option.some.{0} HardToVary.SectionKind HardToVary.SectionKind.codePremiseChecks) (fun («_» : Unit) => @Option.some.{0} HardToVary.SectionKind HardToVary.SectionKind.minimality) (fun («_» : Unit) => @Option.some.{0} HardToVary.SectionKind HardToVary.SectionKind.localRigidity) (fun («_» : Unit) => @Option.some.{0} HardToVary.SectionKind HardToVary.SectionKind.novelReach) (fun («_» : Unit) => @Option.some.{0} HardToVary.SectionKind HardToVary.SectionKind.trustedComputingBase) (fun («_» : Unit) => @Option.some.{0} HardToVary.SectionKind HardToVary.SectionKind.globalLimits) (fun («_» : Unit) => @Option.some.{0} HardToVary.SectionKind HardToVary.SectionKind.falsificationProtocol) (fun («_» : Unit) => @Option.some.{0} HardToVary.SectionKind HardToVary.SectionKind.failClosedDiagnosis) (fun («_» : Unit) => @Option.some.{0} HardToVary.SectionKind HardToVary.SectionKind.iterationLog) (fun (x_1 : String) => @Option.none.{0} HardToVary.SectionKind)
| ```
| 
| ### HardToVarySpecification.Records.parseSectionKind?.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : String → Sort u_1), ∀ (x : String), ∀ (h_1 : ∀ («_» : Unit), motive "Framework"), ∀ (h_2 : ∀ («_» : Unit), motive "Execution Evidence"), ∀ (h_3 : ∀ («_» : Unit), motive "Code Premise Checks"), ∀ (h_4 : ∀ («_» : Unit), motive "Minimality"), ∀ (h_5 : ∀ («_» : Unit), motive "Local Rigidity"), ∀ (h_6 : ∀ («_» : Unit), motive "Novel Reach"), ∀ (h_7 : ∀ («_» : Unit), motive "Trusted Computing Base"), ∀ (h_8 : ∀ («_» : Unit), motive "Global Limits"), ∀ (h_9 : ∀ («_» : Unit), motive "Falsification Protocol"), ∀ (h_10 : ∀ («_» : Unit), motive "Fail-Closed Diagnosis"), ∀ (h_11 : ∀ («_» : Unit), motive "Iteration Log"), ∀ (h_12 : ∀ (x_1 : String), motive x_1), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : String → Sort u_1) => fun (x : String) => fun (h_1 : ∀ («_» : Unit), motive "Framework") => fun (h_2 : ∀ («_» : Unit), motive "Execution Evidence") => fun (h_3 : ∀ («_» : Unit), motive "Code Premise Checks") => fun (h_4 : ∀ («_» : Unit), motive "Minimality") => fun (h_5 : ∀ («_» : Unit), motive "Local Rigidity") => fun (h_6 : ∀ («_» : Unit), motive "Novel Reach") => fun (h_7 : ∀ («_» : Unit), motive "Trusted Computing Base") => fun (h_8 : ∀ («_» : Unit), motive "Global Limits") => fun (h_9 : ∀ («_» : Unit), motive "Falsification Protocol") => fun (h_10 : ∀ («_» : Unit), motive "Fail-Closed Diagnosis") => fun (h_11 : ∀ («_» : Unit), motive "Iteration Log") => fun (h_12 : ∀ (x_1 : String), motive x_1) => @dite.{u_1} (motive x) (@Eq.{1} String x "Framework") (instDecidableEqString x "Framework") (@Eq.ndrec_symm.{u_1, 1} String "Framework" (fun (x_1 : String) => motive x_1) (h_1 Unit.unit) x) (fun (x_1 : Not (@Eq.{1} String x "Framework")) => @dite.{u_1} (motive x) (@Eq.{1} String x "Execution Evidence") (instDecidableEqString x "Execution Evidence") (@Eq.ndrec_symm.{u_1, 1} String "Execution Evidence" (fun (x_2 : String) => motive x_2) (h_2 Unit.unit) x) (fun (x_2 : Not (@Eq.{1} String x "Execution Evidence")) => @dite.{u_1} (motive x) (@Eq.{1} String x "Code Premise Checks") (instDecidableEqString x "Code Premise Checks") (@Eq.ndrec_symm.{u_1, 1} String "Code Premise Checks" (fun (x_3 : String) => motive x_3) (h_3 Unit.unit) x) (fun (x_3 : Not (@Eq.{1} String x "Code Premise Checks")) => @dite.{u_1} (motive x) (@Eq.{1} String x "Minimality") (instDecidableEqString x "Minimality") (@Eq.ndrec_symm.{u_1, 1} String "Minimality" (fun (x_4 : String) => motive x_4) (h_4 Unit.unit) x) (fun (x_4 : Not (@Eq.{1} String x "Minimality")) => @dite.{u_1} (motive x) (@Eq.{1} String x "Local Rigidity") (instDecidableEqString x "Local Rigidity") (@Eq.ndrec_symm.{u_1, 1} String "Local Rigidity" (fun (x_5 : String) => motive x_5) (h_5 Unit.unit) x) (fun (x_5 : Not (@Eq.{1} String x "Local Rigidity")) => @dite.{u_1} (motive x) (@Eq.{1} String x "Novel Reach") (instDecidableEqString x "Novel Reach") (@Eq.ndrec_symm.{u_1, 1} String "Novel Reach" (fun (x_6 : String) => motive x_6) (h_6 Unit.unit) x) (fun (x_6 : Not (@Eq.{1} String x "Novel Reach")) => @dite.{u_1} (motive x) (@Eq.{1} String x "Trusted Computing Base") (instDecidableEqString x "Trusted Computing Base") (@Eq.ndrec_symm.{u_1, 1} String "Trusted Computing Base" (fun (x_7 : String) => motive x_7) (h_7 Unit.unit) x) (fun (x_7 : Not (@Eq.{1} String x "Trusted Computing Base")) => @dite.{u_1} (motive x) (@Eq.{1} String x "Global Limits") (instDecidableEqString x "Global Limits") (@Eq.ndrec_symm.{u_1, 1} String "Global Limits" (fun (x_8 : String) => motive x_8) (h_8 Unit.unit) x) (fun (x_8 : Not (@Eq.{1} String x "Global Limits")) => @dite.{u_1} (motive x) (@Eq.{1} String x "Falsification Protocol") (instDecidableEqString x "Falsification Protocol") (@Eq.ndrec_symm.{u_1, 1} String "Falsification Protocol" (fun (x_9 : String) => motive x_9) (h_9 Unit.unit) x) (fun (x_9 : Not (@Eq.{1} String x "Falsification Protocol")) => @dite.{u_1} (motive x) (@Eq.{1} String x "Fail-Closed Diagnosis") (instDecidableEqString x "Fail-Closed Diagnosis") (@Eq.ndrec_symm.{u_1, 1} String "Fail-Closed Diagnosis" (fun (x_10 : String) => motive x_10) (h_10 Unit.unit) x) (fun (x_10 : Not (@Eq.{1} String x "Fail-Closed Diagnosis")) => @dite.{u_1} (motive x) (@Eq.{1} String x "Iteration Log") (instDecidableEqString x "Iteration Log") (@Eq.ndrec_symm.{u_1, 1} String "Iteration Log" (fun (x_11 : String) => motive x_11) (h_11 Unit.unit) x) (fun (x_11 : Not (@Eq.{1} String x "Iteration Log")) => h_12 x)))))))))))
| ```
| 
| ### HardToVary.Section.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), HardToVary.SectionKind
| ```
| 
| ### HardToVarySpecification.Records.HasNonWhitespace
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @Exists.{1} Char (fun (c : Char) => And (@Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c) (And (@Eq.{1} Bool (Char.isWhitespace c) Bool.false) (And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127)))))))
| ```
| 
| ### HardToVary.Section.body
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), String
| ```
| 
| ### HardToVarySpecification.Records.SectionsRefusal
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (input : String), HardToVary.SectionsError → Prop
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVarySpecification.Records.SectionsRefusal.unclosedCodeFence
| 
| ```lean
| ∀ {input : String}, @Ne.{1} HardToVarySpecification.Records.FenceState (@Prod.snd.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState (HardToVarySpecification.Records.rawSectionsOf input)) HardToVarySpecification.Records.FenceState.outside → HardToVarySpecification.Records.SectionsRefusal input HardToVary.SectionsError.unclosedCodeFence
| ```
| 
| #### HardToVarySpecification.Records.SectionsRefusal.unknownHeading
| 
| ```lean
| ∀ {input : String}, ∀ {title : String}, ∀ {bodyLines : List.{0} String}, @Membership.mem.{0, 0} (Prod.{0, 0} String (List.{0} String)) (List.{0} (Prod.{0, 0} String (List.{0} String))) (@List.instMembership.{0} (Prod.{0, 0} String (List.{0} String))) (@Prod.fst.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState (HardToVarySpecification.Records.rawSectionsOf input)) (@Prod.mk.{0, 0} String (List.{0} String) title bodyLines) → @Eq.{1} (Option.{0} HardToVary.SectionKind) (HardToVarySpecification.Records.parseSectionKind? title) (@Option.none.{0} HardToVary.SectionKind) → HardToVarySpecification.Records.SectionsRefusal input (HardToVary.SectionsError.unknownHeading title)
| ```
| 
| #### HardToVarySpecification.Records.SectionsRefusal.duplicateSection
| 
| ```lean
| ∀ {input : String}, ∀ {kind : HardToVary.SectionKind}, @GE.ge.{0} Nat instLENat (@List.count.{0} HardToVary.SectionKind (@instBEqOfDecidableEq.{0} HardToVary.SectionKind HardToVary.instDecidableEqSectionKind) kind (@List.filterMap.{0, 0} (Prod.{0, 0} String (List.{0} String)) HardToVary.SectionKind (fun (p : Prod.{0, 0} String (List.{0} String)) => HardToVarySpecification.Records.parseSectionKind? (@Prod.fst.{0, 0} String (List.{0} String) p)) (@Prod.fst.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState (HardToVarySpecification.Records.rawSectionsOf input)))) (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) → HardToVarySpecification.Records.SectionsRefusal input (HardToVary.SectionsError.duplicateSection kind)
| ```
| 
| #### HardToVarySpecification.Records.SectionsRefusal.emptySectionBody
| 
| ```lean
| ∀ {input : String}, ∀ {title : String}, ∀ {bodyLines : List.{0} String}, ∀ {kind : HardToVary.SectionKind}, @Membership.mem.{0, 0} (Prod.{0, 0} String (List.{0} String)) (List.{0} (Prod.{0, 0} String (List.{0} String))) (@List.instMembership.{0} (Prod.{0, 0} String (List.{0} String))) (@Prod.fst.{0, 0} (List.{0} (Prod.{0, 0} String (List.{0} String))) HardToVarySpecification.Records.FenceState (HardToVarySpecification.Records.rawSectionsOf input)) (@Prod.mk.{0, 0} String (List.{0} String) title bodyLines) → @Eq.{1} (Option.{0} HardToVary.SectionKind) (HardToVarySpecification.Records.parseSectionKind? title) (@Option.some.{0} HardToVary.SectionKind kind) → Not (HardToVarySpecification.Records.HasNonWhitespace (HardToVarySpecification.Records.joinLines bodyLines)) → HardToVarySpecification.Records.SectionsRefusal input (HardToVary.SectionsError.emptySectionBody kind)
| ```
| 
| ### HardToVary.instDecidableEqSectionKind
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| DecidableEq.{1} HardToVary.SectionKind
| ```
| 
| Its value:
| 
| ```lean
| fun (x : HardToVary.SectionKind) => fun (y : HardToVary.SectionKind) => @dite.{1} (Decidable (@Eq.{1} HardToVary.SectionKind x y)) (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) (instDecidableEqNat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) (fun (h : @Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) => @Decidable.isTrue (@Eq.{1} HardToVary.SectionKind x y) (HardToVary.instDecidableEqSectionKind._proof_1 x y h)) (fun (h : Not (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y))) => @Decidable.isFalse (@Eq.{1} HardToVary.SectionKind x y) (fun (x_1 : @Eq.{1} HardToVary.SectionKind x y) => HardToVary.instDecidableEqSectionKind._proof_2 x y h x_1))
| ```
| 
| ### HardToVary.SectionKind.ctorIdx
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.SectionKind → Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (x : HardToVary.SectionKind) => @HardToVary.SectionKind.casesOn.{1} (fun (x_1 : HardToVary.SectionKind) => Nat) x (nat_lit 0) (nat_lit 1) (nat_lit 2) (nat_lit 3) (nat_lit 4) (nat_lit 5) (nat_lit 6) (nat_lit 7) (nat_lit 8) (nat_lit 9) (nat_lit 10)
| ```
| 
| ### HardToVary.SectionKind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : HardToVary.SectionKind), Sort u}, ∀ (t : HardToVary.SectionKind), ∀ (framework : motive HardToVary.SectionKind.framework), ∀ (executionEvidence : motive HardToVary.SectionKind.executionEvidence), ∀ (codePremiseChecks : motive HardToVary.SectionKind.codePremiseChecks), ∀ (minimality : motive HardToVary.SectionKind.minimality), ∀ (localRigidity : motive HardToVary.SectionKind.localRigidity), ∀ (novelReach : motive HardToVary.SectionKind.novelReach), ∀ (trustedComputingBase : motive HardToVary.SectionKind.trustedComputingBase), ∀ (globalLimits : motive HardToVary.SectionKind.globalLimits), ∀ (falsificationProtocol : motive HardToVary.SectionKind.falsificationProtocol), ∀ (failClosedDiagnosis : motive HardToVary.SectionKind.failClosedDiagnosis), ∀ (iterationLog : motive HardToVary.SectionKind.iterationLog), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : HardToVary.SectionKind), Sort u} => fun (t : HardToVary.SectionKind) => fun (framework : motive HardToVary.SectionKind.framework) => fun (executionEvidence : motive HardToVary.SectionKind.executionEvidence) => fun (codePremiseChecks : motive HardToVary.SectionKind.codePremiseChecks) => fun (minimality : motive HardToVary.SectionKind.minimality) => fun (localRigidity : motive HardToVary.SectionKind.localRigidity) => fun (novelReach : motive HardToVary.SectionKind.novelReach) => fun (trustedComputingBase : motive HardToVary.SectionKind.trustedComputingBase) => fun (globalLimits : motive HardToVary.SectionKind.globalLimits) => fun (falsificationProtocol : motive HardToVary.SectionKind.falsificationProtocol) => fun (failClosedDiagnosis : motive HardToVary.SectionKind.failClosedDiagnosis) => fun (iterationLog : motive HardToVary.SectionKind.iterationLog) => @HardToVary.SectionKind.rec.{u} motive framework executionEvidence codePremiseChecks minimality localRigidity novelReach trustedComputingBase globalLimits falsificationProtocol failClosedDiagnosis iterationLog t
| ```
| 
| ### HardToVary.instDecidableEqSectionKind._proof_1
| 
| A theorem, whose proof is not printed: any two proofs of a proposition are equal by definitional proof irrelevance, so a term that uses it depends on nothing but its statement. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (x : HardToVary.SectionKind), ∀ (y : HardToVary.SectionKind), @Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y) → @Eq.{1} HardToVary.SectionKind x y
| ```
| 
| ### HardToVary.instDecidableEqSectionKind._proof_2
| 
| A theorem, whose proof is not printed: any two proofs of a proposition are equal by definitional proof irrelevance, so a term that uses it depends on nothing but its statement. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (x : HardToVary.SectionKind), ∀ (y : HardToVary.SectionKind), Not (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) → @Eq.{1} HardToVary.SectionKind x y → False
| ```
| 
| ### HardToVarySpecification.Adequacy.sampleSectionsInput
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| String
| ```
| 
| Its value:
| 
| ```lean
| @HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) (@HAppend.hAppend.{0, 0, 0} String String String (@instHAppendOfAppend.{0} String instAppendString) "## Framework" "\\n") "F"
| ```
| 
| ### HardToVarySpecification.Adequacy.sampleSections
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| List.{0} HardToVary.Section
| ```
| 
| Its value:
| 
| ```lean
| @List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.framework "F") (@List.nil.{0} HardToVary.Section)
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.HoldsOf
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (c : LeanIntent.Consequence.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (c : LeanIntent.Consequence.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Consequence.HoldsOf.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => Prop) (@LeanIntent.Consequence.kind.{u} W c) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W c w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W c w)))
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.HoldsOf.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_1 : LeanIntent.Consequence.Kind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit)
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
consequence the record's plain restatement
shown as entailment
predicate 1
| the record, as its revision prints it
verdict confirmed
"###

def restatement_validateReport : String :=
r###"lean-intent statement 1
kind answer
project hard-to-vary
id restatement-validateReport
date 2026-12-12
words 1
| Owner-confirmed contract (2026-12-08) hardened for #21 (fail-closed fence closer latch), #22 (fail-closed CommonMark tilde/indented fences and indented/tab ## headings), and #24 (C0/DEL control character rejection)
by rbeauchamp
as owner
record HardToVarySpecification.Records.validateReportRecord
revision 1067
| # The intent record HardToVarySpecification.Records.validateReportRecord
| 
| Each statement is printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened. The plain words after it are written by a model and are trusted, not proved.
| 
| ## Shape
| 
| ### The subject
| 
| ```lean
| LeanIntent.Shape.function.{0} HardToVary.Report (fun (a : HardToVary.Report) => Except.{0, 0} HardToVary.ValidationError Unit)
| ```
| 
| - **Requires:** validateReport is a total pure function from Report to Except ValidationError Unit.
| - **Rules out:** Subjects with side effects, partiality, or another signature.
| - **Still allows:** Any total pure function of type Report -> Except ValidationError Unit.
| - **Freedom O5 leaves:** Fixes only the pure function signature.
| 
| ## Domain hypotheses
| 
| None.
| 
| ## Properties
| 
| ### ok_valid_report
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit) → HardToVarySpecification.Records.ValidReport r
| ```
| 
| - **Requires:** For every report accepted with Except.ok (), ok_valid_report requires ValidReport r: obligationsDischarged <= 5, repairRoundsUsed <= 3, ValidToolingString tooling, executed = false -> tooling = "none", status = verified -> executed = true ∧ ¬ IsNoneTooling tooling ∧ obligationsDischarged = 5 ∧ earlyStop = none, status = partial_ ∨ failed -> obligationsDischarged < 5, FORMAL_PROOF ∧ executed = true ∧ status ≠ verified -> repairRoundsUsed = 3 ∨ earlyStop.isSome, section kinds are duplicate-free, every section body has non-whitespace content, and every RequiredSection r.header k (including Iteration Log when repairRoundsUsed > 0 ∨ status ≠ verified) appears in r.sections.
| - **Rules out:** Accepting out-of-range counts, malformed tooling (including C0/DEL control characters), unexecuted non-none tooling, VERIFIED with executed=false or any case variant of "none" tooling or <5 obligations or EARLY_STOP, PARTIAL/FAILED with 5 obligations, premature FORMAL_PROOF exits with <3 repair rounds and no EARLY_STOP, duplicate or blank/control-only sections, or missing required sections.
| - **Still allows:** Accepting every report satisfying ValidReport r, including FORMAL_PROOF PARTIAL/FAILED reports without Minimality, Local Rigidity, or Novel Reach sections once repair rounds are exhausted or EARLY_STOP is declared.
| - **Freedom O5 leaves:** Fixes acceptance uniquely on every report.
| 
| ### refusal_sound
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), ∀ (err : HardToVary.ValidationError), @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.error.{0, 0} HardToVary.ValidationError Unit err) → HardToVarySpecification.Records.ValidationRefusal r err
| ```
| 
| - **Requires:** For every report and returned ValidationError, refusal_sound requires ValidationRefusal r err to witness an actual validation violation matching the error constructor.
| - **Rules out:** Refusing a valid report or returning a ValidationError whose violation does not hold of r.
| - **Still allows:** Any deterministic error choice when an invalid report violates multiple rules simultaneously.
| - **Freedom O5 leaves:** When multiple ValidationRefusal causes hold on the same invalid report, any matching ValidationError constructor is permitted (ValidationFreedom).
| 
| ## Vocabulary
| 
| ### ValidReport, a predicate over `HardToVary.Report`
| 
| ```lean
| HardToVarySpecification.Records.ValidReport
| ```
| 
| - **Requires:** ValidReport holds of r iff all header bounds, tooling and status/execution/obligation/anti-quitting invariants, section uniqueness and non-blankness, and RequiredSection coverage (including Iteration Log) hold of r.
| - **Rules out:** Reports violating any header, anti-quitting, or section invariant.
| - **Still allows:** Every compliant FORMAL_PROOF or EMPIRICAL report.
| - **Freedom O5 leaves:** Predicate defining exact report compliance.
| 
| ### ValidationRefusal, a predicate over `Prod.{0, 0} HardToVary.Report HardToVary.ValidationError`
| 
| ```lean
| fun (p : Prod.{0, 0} HardToVary.Report HardToVary.ValidationError) => HardToVarySpecification.Records.ValidationRefusal (@Prod.fst.{0, 0} HardToVary.Report HardToVary.ValidationError p) (@Prod.snd.{0, 0} HardToVary.Report HardToVary.ValidationError p)
| ```
| 
| - **Requires:** ValidationRefusal holds of (r, err) iff err is one of the thirteen closed ValidationError constructors and its corresponding invariant violation holds of r.
| - **Rules out:** Fabricated or mismatched validation errors.
| - **Still allows:** Any matching error constructor among violations present in r.
| - **Freedom O5 leaves:** Predicate defining grounded validation diagnostics.
| 
| ## Consequences
| 
| ### accepts FORMAL_PROOF PARTIAL report without Minimality, Local Rigidity, or Novel Reach, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f HardToVarySpecification.Comparison.formalProofPartialNoObligSectionsReport) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord accepts a FORMAL_PROOF PARTIAL report (with 3/3 repair rounds and Iteration Log) omitting Minimality, Local Rigidity, and Novel Reach while providing Framework, Execution Evidence, Trusted Computing Base, Global Limits, Falsification Protocol, Fail-Closed Diagnosis, and Iteration Log.
| - **Rules out:** Requiring Minimality, Local Rigidity, or Novel Reach on FORMAL_PROOF PARTIAL or FAILED reports.
| - **Still allows:** Accepting fail-closed partial or failed formal-proof diagnoses without those three sections.
| - **Freedom O5 leaves:** Owner-confirmed Fork 2 answer (2026-12-08).
| 
| ### refuses EARLY_STOP on VERIFIED report, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses a VERIFIED report that declares EARLY_STOP.
| - **Rules out:** Combining STATUS: VERIFIED with EARLY_STOP.
| - **Still allows:** Refusing with earlyStopOnVerified or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### refuses premature FORMAL_PROOF exit without 3 repair rounds or EARLY_STOP, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true → @Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses an executed non-VERIFIED FORMAL_PROOF report with fewer than 3 repair rounds and no EARLY_STOP.
| - **Rules out:** Quitting a formal-proof verification early without exhausting 3 repair rounds or declaring PROVED_IMPOSSIBLE/EXTERNAL_BLOCKER.
| - **Still allows:** Refusing with prematureFormalProofExit or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### requires Iteration Log whenever repair rounds > 0 or status != VERIFIED, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), Or (@GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (@Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified) → Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.iterationLog) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses any report with repairRoundsUsed > 0 or status != VERIFIED that omits ## Iteration Log.
| - **Rules out:** Omitting the repair trajectory log after repairs or on PARTIAL/FAILED outcomes.
| - **Still allows:** Refusing with missingRequiredSection .iterationLog or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### refuses VERIFIED report with case-variant none tooling, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses a VERIFIED report whose tooling equals "none" under case-folding.
| - **Rules out:** Bypassing the VERIFIED non-none tooling check via "None" or "NONE".
| - **Still allows:** Refusing with verifiedWithNoneTooling or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Fixes refusal on every case variant of none tooling when status is verified.
| 
| ### requires Code Premise Checks, Minimality, and Novel Reach on EMPIRICAL reports, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.empirical → Or (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.codePremiseChecks)) (Or (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.minimality)) (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.novelReach))) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses any EMPIRICAL report missing Code Premise Checks, Minimality, or Novel Reach.
| - **Rules out:** Accepting EMPIRICAL reports (including PARTIAL or FAILED) that omit Code Premise Checks, Minimality, or Novel Reach.
| - **Still allows:** Refusing with missingRequiredSection or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Fixes refusal on EMPIRICAL reports missing any of those three sections.
| 
| ## Definitions the record's meaning reaches
| 
| These are not statements of the record: each is a declaration that a statement above depends on, or that says what it is for a subject to meet the record and for a consequence to hold of it as shown, with everything those depend on in turn. Each is printed in full: its type, a definition's value, or for a definition by structural or well-founded recursion the equation that determines it, and an inductive type's constructors, which for a structure are its fields; a theorem's proof and an opaque constant's value are not, since no term that uses them depends on more than their types. Their plain words are those of the statements that use them.
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### HardToVary.Report
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Report.mk
| 
| ```lean
| ∀ (header : HardToVary.Header), ∀ (sections : List.{0} HardToVary.Section), HardToVary.Report
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Section
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Section.mk
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), ∀ (body : String), HardToVary.Section
| ```
| 
| ### HardToVary.SectionKind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.SectionKind.framework
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.executionEvidence
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.codePremiseChecks
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.minimality
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.localRigidity
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.novelReach
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.trustedComputingBase
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.globalLimits
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.falsificationProtocol
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.failClosedDiagnosis
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.iterationLog
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| ### HardToVary.ValidationError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.ValidationError.obligationsOutOfRange
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.repairRoundsOutOfRange
| 
| ```lean
| ∀ (rounds : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithoutExecution
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithNoneTooling
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedIncompleteObligations
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.nonVerifiedFullObligations
| 
| ```lean
| ∀ (status : HardToVary.Status), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.earlyStopOnVerified
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.prematureFormalProofExit
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.duplicateSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.emptySectionBody
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.missingRequiredSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| ### HardToVarySpecification.Records.ValidateReportFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report → Except.{0, 0} HardToVary.ValidationError Unit
| ```
| 
| ### HardToVarySpecification.Records.ValidReport
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (r : HardToVary.Report), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (r : HardToVary.Report) => And (@LE.le.{0} Nat instLENat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (And (@LE.le.{0} Nat instLENat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (And (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling (HardToVary.Report.header r))) (And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → @Eq.{1} String (HardToVary.Header.tooling (HardToVary.Report.header r)) "none") (And (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true) (And (Not (HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))) (@Eq.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))))) (And (Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.failed) → @LT.lt.{0} Nat instLTNat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (And (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason)) (And (And (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof) (And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true) (@Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified)) → Or (@Eq.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (@Eq.{1} Bool (@Option.isSome.{0} HardToVary.EarlyStopReason (HardToVary.Header.earlyStop (HardToVary.Report.header r))) Bool.true)) (And (@List.Nodup.{0} HardToVary.SectionKind (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r))) (And (∀ (s : HardToVary.Section), @Membership.mem.{0, 0} HardToVary.Section (List.{0} HardToVary.Section) (@List.instMembership.{0} HardToVary.Section) (HardToVary.Report.sections r) s → HardToVarySpecification.Records.HasNonWhitespace (HardToVary.Section.body s)) (∀ (k : HardToVary.SectionKind), HardToVarySpecification.Records.RequiredSection (HardToVary.Report.header r) k → @Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r)) k))))))))))
| ```
| 
| ### HardToVary.Header.obligationsDischarged
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 5, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVary.Report.header
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), HardToVary.Header
| ```
| 
| ### HardToVary.Header.repairRoundsUsed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 6, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVarySpecification.Records.ValidToolingString
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => And (@Ne.{1} String s "") (And (∀ (c : Char), @Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c → And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127))))) (And (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.head?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true)) (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.getLast?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true))))
| ```
| 
| ### HardToVary.Header.tooling
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 4, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), String
| ```
| 
| ### HardToVary.Header.executed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 3, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Bool
| ```
| 
| ### HardToVary.Header.status
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Status
| ```
| 
| ### HardToVarySpecification.Records.IsNoneTooling
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @Eq.{1} (List.{0} Char) (@List.map.{0, 0} Char Char Char.toLower (String.toList s)) (@List.cons.{0} Char (Char.ofNat (nat_lit 110)) (@List.cons.{0} Char (Char.ofNat (nat_lit 111)) (@List.cons.{0} Char (Char.ofNat (nat_lit 110)) (@List.cons.{0} Char (Char.ofNat (nat_lit 101)) (@List.nil.{0} Char)))))
| ```
| 
| ### HardToVary.Header.earlyStop
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 7, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Option.{0} HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Header.mode
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Mode
| ```
| 
| ### HardToVary.Section.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), HardToVary.SectionKind
| ```
| 
| ### HardToVary.Report.sections
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), List.{0} HardToVary.Section
| ```
| 
| ### HardToVarySpecification.Records.HasNonWhitespace
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @Exists.{1} Char (fun (c : Char) => And (@Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c) (And (@Eq.{1} Bool (Char.isWhitespace c) Bool.false) (And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127)))))))
| ```
| 
| ### HardToVary.Section.body
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), String
| ```
| 
| ### HardToVarySpecification.Records.RequiredSection
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (h : HardToVary.Header), HardToVary.SectionKind → Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (h : HardToVary.Header) => fun (x : HardToVary.SectionKind) => HardToVarySpecification.Records.RequiredSection.match_1.{1} (fun (x_1 : HardToVary.SectionKind) => Prop) x (fun («_» : Unit) => True) (fun («_» : Unit) => Or (@Eq.{1} Bool (HardToVary.Header.executed h) Bool.true) (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified)) (fun («_» : Unit) => @Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical)) (fun («_» : Unit) => @Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical)) (fun («_» : Unit) => True) (fun («_» : Unit) => True) (fun («_» : Unit) => True) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.failed)) (fun («_» : Unit) => Or (@GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed h) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (@Ne.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified))
| ```
| 
| ### HardToVarySpecification.Records.RequiredSection.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : HardToVary.SectionKind → Sort u_1), ∀ (x : HardToVary.SectionKind), ∀ (h_1 : ∀ («_» : Unit), motive HardToVary.SectionKind.framework), ∀ (h_2 : ∀ («_» : Unit), motive HardToVary.SectionKind.executionEvidence), ∀ (h_3 : ∀ («_» : Unit), motive HardToVary.SectionKind.codePremiseChecks), ∀ (h_4 : ∀ («_» : Unit), motive HardToVary.SectionKind.minimality), ∀ (h_5 : ∀ («_» : Unit), motive HardToVary.SectionKind.localRigidity), ∀ (h_6 : ∀ («_» : Unit), motive HardToVary.SectionKind.novelReach), ∀ (h_7 : ∀ («_» : Unit), motive HardToVary.SectionKind.trustedComputingBase), ∀ (h_8 : ∀ («_» : Unit), motive HardToVary.SectionKind.globalLimits), ∀ (h_9 : ∀ («_» : Unit), motive HardToVary.SectionKind.falsificationProtocol), ∀ (h_10 : ∀ («_» : Unit), motive HardToVary.SectionKind.failClosedDiagnosis), ∀ (h_11 : ∀ («_» : Unit), motive HardToVary.SectionKind.iterationLog), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : HardToVary.SectionKind → Sort u_1) => fun (x : HardToVary.SectionKind) => fun (h_1 : ∀ («_» : Unit), motive HardToVary.SectionKind.framework) => fun (h_2 : ∀ («_» : Unit), motive HardToVary.SectionKind.executionEvidence) => fun (h_3 : ∀ («_» : Unit), motive HardToVary.SectionKind.codePremiseChecks) => fun (h_4 : ∀ («_» : Unit), motive HardToVary.SectionKind.minimality) => fun (h_5 : ∀ («_» : Unit), motive HardToVary.SectionKind.localRigidity) => fun (h_6 : ∀ («_» : Unit), motive HardToVary.SectionKind.novelReach) => fun (h_7 : ∀ («_» : Unit), motive HardToVary.SectionKind.trustedComputingBase) => fun (h_8 : ∀ («_» : Unit), motive HardToVary.SectionKind.globalLimits) => fun (h_9 : ∀ («_» : Unit), motive HardToVary.SectionKind.falsificationProtocol) => fun (h_10 : ∀ («_» : Unit), motive HardToVary.SectionKind.failClosedDiagnosis) => fun (h_11 : ∀ («_» : Unit), motive HardToVary.SectionKind.iterationLog) => @HardToVary.SectionKind.casesOn.{u_1} (fun (x_1 : HardToVary.SectionKind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit) (h_3 Unit.unit) (h_4 Unit.unit) (h_5 Unit.unit) (h_6 Unit.unit) (h_7 Unit.unit) (h_8 Unit.unit) (h_9 Unit.unit) (h_10 Unit.unit) (h_11 Unit.unit)
| ```
| 
| ### HardToVary.SectionKind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : HardToVary.SectionKind), Sort u}, ∀ (t : HardToVary.SectionKind), ∀ (framework : motive HardToVary.SectionKind.framework), ∀ (executionEvidence : motive HardToVary.SectionKind.executionEvidence), ∀ (codePremiseChecks : motive HardToVary.SectionKind.codePremiseChecks), ∀ (minimality : motive HardToVary.SectionKind.minimality), ∀ (localRigidity : motive HardToVary.SectionKind.localRigidity), ∀ (novelReach : motive HardToVary.SectionKind.novelReach), ∀ (trustedComputingBase : motive HardToVary.SectionKind.trustedComputingBase), ∀ (globalLimits : motive HardToVary.SectionKind.globalLimits), ∀ (falsificationProtocol : motive HardToVary.SectionKind.falsificationProtocol), ∀ (failClosedDiagnosis : motive HardToVary.SectionKind.failClosedDiagnosis), ∀ (iterationLog : motive HardToVary.SectionKind.iterationLog), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : HardToVary.SectionKind), Sort u} => fun (t : HardToVary.SectionKind) => fun (framework : motive HardToVary.SectionKind.framework) => fun (executionEvidence : motive HardToVary.SectionKind.executionEvidence) => fun (codePremiseChecks : motive HardToVary.SectionKind.codePremiseChecks) => fun (minimality : motive HardToVary.SectionKind.minimality) => fun (localRigidity : motive HardToVary.SectionKind.localRigidity) => fun (novelReach : motive HardToVary.SectionKind.novelReach) => fun (trustedComputingBase : motive HardToVary.SectionKind.trustedComputingBase) => fun (globalLimits : motive HardToVary.SectionKind.globalLimits) => fun (falsificationProtocol : motive HardToVary.SectionKind.falsificationProtocol) => fun (failClosedDiagnosis : motive HardToVary.SectionKind.failClosedDiagnosis) => fun (iterationLog : motive HardToVary.SectionKind.iterationLog) => @HardToVary.SectionKind.rec.{u} motive framework executionEvidence codePremiseChecks minimality localRigidity novelReach trustedComputingBase globalLimits falsificationProtocol failClosedDiagnosis iterationLog t
| ```
| 
| ### HardToVarySpecification.Records.ValidationRefusal
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (r : HardToVary.Report), HardToVary.ValidationError → Prop
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVarySpecification.Records.ValidationRefusal.obligationsOutOfRange
| 
| ```lean
| ∀ {r : HardToVary.Report}, @GT.gt.{0} Nat instLTNat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.obligationsOutOfRange (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.repairRoundsOutOfRange
| 
| ```lean
| ∀ {r : HardToVary.Report}, @GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.repairRoundsOutOfRange (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.invalidTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, Not (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling (HardToVary.Report.header r))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.invalidTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.unexecutedNonNoneTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → @Ne.{1} String (HardToVary.Header.tooling (HardToVary.Report.header r)) "none" → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.unexecutedNonNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedWithoutExecution
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.verifiedWithoutExecution
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedWithNoneTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.verifiedWithNoneTooling
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedIncompleteObligations
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.verifiedIncompleteObligations (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.nonVerifiedFullObligations
| 
| ```lean
| ∀ {r : HardToVary.Report}, Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.failed) → @Eq.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.nonVerifiedFullObligations (HardToVary.Header.status (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.earlyStopOnVerified
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.earlyStopOnVerified
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.prematureFormalProofExit
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true → @Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.prematureFormalProofExit
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.duplicateSection
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {k : HardToVary.SectionKind}, @GE.ge.{0} Nat instLENat (@List.count.{0} HardToVary.SectionKind (@instBEqOfDecidableEq.{0} HardToVary.SectionKind HardToVary.instDecidableEqSectionKind) k (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r))) (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.duplicateSection k)
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.emptySectionBody
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {s : HardToVary.Section}, @Membership.mem.{0, 0} HardToVary.Section (List.{0} HardToVary.Section) (@List.instMembership.{0} HardToVary.Section) (HardToVary.Report.sections r) s → Not (HardToVarySpecification.Records.HasNonWhitespace (HardToVary.Section.body s)) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.emptySectionBody (HardToVary.Section.kind s))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.missingRequiredSection
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {k : HardToVary.SectionKind}, HardToVarySpecification.Records.RequiredSection (HardToVary.Report.header r) k → Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r)) k) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.missingRequiredSection k)
| ```
| 
| ### HardToVary.instDecidableEqSectionKind
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| DecidableEq.{1} HardToVary.SectionKind
| ```
| 
| Its value:
| 
| ```lean
| fun (x : HardToVary.SectionKind) => fun (y : HardToVary.SectionKind) => @dite.{1} (Decidable (@Eq.{1} HardToVary.SectionKind x y)) (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) (instDecidableEqNat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) (fun (h : @Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) => @Decidable.isTrue (@Eq.{1} HardToVary.SectionKind x y) (HardToVary.instDecidableEqSectionKind._proof_1 x y h)) (fun (h : Not (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y))) => @Decidable.isFalse (@Eq.{1} HardToVary.SectionKind x y) (fun (x_1 : @Eq.{1} HardToVary.SectionKind x y) => HardToVary.instDecidableEqSectionKind._proof_2 x y h x_1))
| ```
| 
| ### HardToVary.SectionKind.ctorIdx
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.SectionKind → Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (x : HardToVary.SectionKind) => @HardToVary.SectionKind.casesOn.{1} (fun (x_1 : HardToVary.SectionKind) => Nat) x (nat_lit 0) (nat_lit 1) (nat_lit 2) (nat_lit 3) (nat_lit 4) (nat_lit 5) (nat_lit 6) (nat_lit 7) (nat_lit 8) (nat_lit 9) (nat_lit 10)
| ```
| 
| ### HardToVary.instDecidableEqSectionKind._proof_1
| 
| A theorem, whose proof is not printed: any two proofs of a proposition are equal by definitional proof irrelevance, so a term that uses it depends on nothing but its statement. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (x : HardToVary.SectionKind), ∀ (y : HardToVary.SectionKind), @Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y) → @Eq.{1} HardToVary.SectionKind x y
| ```
| 
| ### HardToVary.instDecidableEqSectionKind._proof_2
| 
| A theorem, whose proof is not printed: any two proofs of a proposition are equal by definitional proof irrelevance, so a term that uses it depends on nothing but its statement. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (x : HardToVary.SectionKind), ∀ (y : HardToVary.SectionKind), Not (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) → @Eq.{1} HardToVary.SectionKind x y → False
| ```
| 
| ### HardToVarySpecification.Comparison.formalProofPartialNoObligSectionsReport
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.Report
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report.mk (HardToVary.Header.mk HardToVary.Status.partial_ HardToVary.Mode.formalProof Bool.true "Lean 4.36.0" (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) (@Option.none.{0} HardToVary.EarlyStopReason)) (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.framework "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.executionEvidence "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.trustedComputingBase "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.globalLimits "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.falsificationProtocol "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.failClosedDiagnosis "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.iterationLog "ok") (@List.nil.{0} HardToVary.Section))))))))
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.HoldsOf
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (c : LeanIntent.Consequence.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (c : LeanIntent.Consequence.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Consequence.HoldsOf.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => Prop) (@LeanIntent.Consequence.kind.{u} W c) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W c w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W c w)))
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.HoldsOf.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_1 : LeanIntent.Consequence.Kind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit)
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
consequence the record's plain restatement
shown as entailment
predicate 1
| the record, as its revision prints it
verdict confirmed
"###

def answer_fork2_formalProofPartial : String :=
r###"lean-intent statement 1
kind answer
project hard-to-vary
id answer-fork2-formalProofPartial
date 2026-12-08
words 1
| Keep Minimality, Local Rigidity, and Novel Reach optional on FORMAL_PROOF PARTIAL/FAILED reports; EMPIRICAL always requires Code Premise Checks, Minimality, and Novel Reach (owner confirmation 2026-12-08 09:19 PST)
by rbeauchamp
as owner
record HardToVarySpecification.Records.validateReportRecord
revision 1067
| # The intent record HardToVarySpecification.Records.validateReportRecord
| 
| Each statement is printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened. The plain words after it are written by a model and are trusted, not proved.
| 
| ## Shape
| 
| ### The subject
| 
| ```lean
| LeanIntent.Shape.function.{0} HardToVary.Report (fun (a : HardToVary.Report) => Except.{0, 0} HardToVary.ValidationError Unit)
| ```
| 
| - **Requires:** validateReport is a total pure function from Report to Except ValidationError Unit.
| - **Rules out:** Subjects with side effects, partiality, or another signature.
| - **Still allows:** Any total pure function of type Report -> Except ValidationError Unit.
| - **Freedom O5 leaves:** Fixes only the pure function signature.
| 
| ## Domain hypotheses
| 
| None.
| 
| ## Properties
| 
| ### ok_valid_report
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit) → HardToVarySpecification.Records.ValidReport r
| ```
| 
| - **Requires:** For every report accepted with Except.ok (), ok_valid_report requires ValidReport r: obligationsDischarged <= 5, repairRoundsUsed <= 3, ValidToolingString tooling, executed = false -> tooling = "none", status = verified -> executed = true ∧ ¬ IsNoneTooling tooling ∧ obligationsDischarged = 5 ∧ earlyStop = none, status = partial_ ∨ failed -> obligationsDischarged < 5, FORMAL_PROOF ∧ executed = true ∧ status ≠ verified -> repairRoundsUsed = 3 ∨ earlyStop.isSome, section kinds are duplicate-free, every section body has non-whitespace content, and every RequiredSection r.header k (including Iteration Log when repairRoundsUsed > 0 ∨ status ≠ verified) appears in r.sections.
| - **Rules out:** Accepting out-of-range counts, malformed tooling (including C0/DEL control characters), unexecuted non-none tooling, VERIFIED with executed=false or any case variant of "none" tooling or <5 obligations or EARLY_STOP, PARTIAL/FAILED with 5 obligations, premature FORMAL_PROOF exits with <3 repair rounds and no EARLY_STOP, duplicate or blank/control-only sections, or missing required sections.
| - **Still allows:** Accepting every report satisfying ValidReport r, including FORMAL_PROOF PARTIAL/FAILED reports without Minimality, Local Rigidity, or Novel Reach sections once repair rounds are exhausted or EARLY_STOP is declared.
| - **Freedom O5 leaves:** Fixes acceptance uniquely on every report.
| 
| ### refusal_sound
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), ∀ (err : HardToVary.ValidationError), @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.error.{0, 0} HardToVary.ValidationError Unit err) → HardToVarySpecification.Records.ValidationRefusal r err
| ```
| 
| - **Requires:** For every report and returned ValidationError, refusal_sound requires ValidationRefusal r err to witness an actual validation violation matching the error constructor.
| - **Rules out:** Refusing a valid report or returning a ValidationError whose violation does not hold of r.
| - **Still allows:** Any deterministic error choice when an invalid report violates multiple rules simultaneously.
| - **Freedom O5 leaves:** When multiple ValidationRefusal causes hold on the same invalid report, any matching ValidationError constructor is permitted (ValidationFreedom).
| 
| ## Vocabulary
| 
| ### ValidReport, a predicate over `HardToVary.Report`
| 
| ```lean
| HardToVarySpecification.Records.ValidReport
| ```
| 
| - **Requires:** ValidReport holds of r iff all header bounds, tooling and status/execution/obligation/anti-quitting invariants, section uniqueness and non-blankness, and RequiredSection coverage (including Iteration Log) hold of r.
| - **Rules out:** Reports violating any header, anti-quitting, or section invariant.
| - **Still allows:** Every compliant FORMAL_PROOF or EMPIRICAL report.
| - **Freedom O5 leaves:** Predicate defining exact report compliance.
| 
| ### ValidationRefusal, a predicate over `Prod.{0, 0} HardToVary.Report HardToVary.ValidationError`
| 
| ```lean
| fun (p : Prod.{0, 0} HardToVary.Report HardToVary.ValidationError) => HardToVarySpecification.Records.ValidationRefusal (@Prod.fst.{0, 0} HardToVary.Report HardToVary.ValidationError p) (@Prod.snd.{0, 0} HardToVary.Report HardToVary.ValidationError p)
| ```
| 
| - **Requires:** ValidationRefusal holds of (r, err) iff err is one of the thirteen closed ValidationError constructors and its corresponding invariant violation holds of r.
| - **Rules out:** Fabricated or mismatched validation errors.
| - **Still allows:** Any matching error constructor among violations present in r.
| - **Freedom O5 leaves:** Predicate defining grounded validation diagnostics.
| 
| ## Consequences
| 
| ### accepts FORMAL_PROOF PARTIAL report without Minimality, Local Rigidity, or Novel Reach, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f HardToVarySpecification.Comparison.formalProofPartialNoObligSectionsReport) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord accepts a FORMAL_PROOF PARTIAL report (with 3/3 repair rounds and Iteration Log) omitting Minimality, Local Rigidity, and Novel Reach while providing Framework, Execution Evidence, Trusted Computing Base, Global Limits, Falsification Protocol, Fail-Closed Diagnosis, and Iteration Log.
| - **Rules out:** Requiring Minimality, Local Rigidity, or Novel Reach on FORMAL_PROOF PARTIAL or FAILED reports.
| - **Still allows:** Accepting fail-closed partial or failed formal-proof diagnoses without those three sections.
| - **Freedom O5 leaves:** Owner-confirmed Fork 2 answer (2026-12-08).
| 
| ### refuses EARLY_STOP on VERIFIED report, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses a VERIFIED report that declares EARLY_STOP.
| - **Rules out:** Combining STATUS: VERIFIED with EARLY_STOP.
| - **Still allows:** Refusing with earlyStopOnVerified or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### refuses premature FORMAL_PROOF exit without 3 repair rounds or EARLY_STOP, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true → @Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses an executed non-VERIFIED FORMAL_PROOF report with fewer than 3 repair rounds and no EARLY_STOP.
| - **Rules out:** Quitting a formal-proof verification early without exhausting 3 repair rounds or declaring PROVED_IMPOSSIBLE/EXTERNAL_BLOCKER.
| - **Still allows:** Refusing with prematureFormalProofExit or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### requires Iteration Log whenever repair rounds > 0 or status != VERIFIED, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), Or (@GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (@Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified) → Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.iterationLog) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses any report with repairRoundsUsed > 0 or status != VERIFIED that omits ## Iteration Log.
| - **Rules out:** Omitting the repair trajectory log after repairs or on PARTIAL/FAILED outcomes.
| - **Still allows:** Refusing with missingRequiredSection .iterationLog or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### refuses VERIFIED report with case-variant none tooling, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses a VERIFIED report whose tooling equals "none" under case-folding.
| - **Rules out:** Bypassing the VERIFIED non-none tooling check via "None" or "NONE".
| - **Still allows:** Refusing with verifiedWithNoneTooling or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Fixes refusal on every case variant of none tooling when status is verified.
| 
| ### requires Code Premise Checks, Minimality, and Novel Reach on EMPIRICAL reports, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.empirical → Or (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.codePremiseChecks)) (Or (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.minimality)) (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.novelReach))) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses any EMPIRICAL report missing Code Premise Checks, Minimality, or Novel Reach.
| - **Rules out:** Accepting EMPIRICAL reports (including PARTIAL or FAILED) that omit Code Premise Checks, Minimality, or Novel Reach.
| - **Still allows:** Refusing with missingRequiredSection or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Fixes refusal on EMPIRICAL reports missing any of those three sections.
| 
| ## Definitions the record's meaning reaches
| 
| These are not statements of the record: each is a declaration that a statement above depends on, or that says what it is for a subject to meet the record and for a consequence to hold of it as shown, with everything those depend on in turn. Each is printed in full: its type, a definition's value, or for a definition by structural or well-founded recursion the equation that determines it, and an inductive type's constructors, which for a structure are its fields; a theorem's proof and an opaque constant's value are not, since no term that uses them depends on more than their types. Their plain words are those of the statements that use them.
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### HardToVary.Report
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Report.mk
| 
| ```lean
| ∀ (header : HardToVary.Header), ∀ (sections : List.{0} HardToVary.Section), HardToVary.Report
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Section
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Section.mk
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), ∀ (body : String), HardToVary.Section
| ```
| 
| ### HardToVary.SectionKind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.SectionKind.framework
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.executionEvidence
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.codePremiseChecks
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.minimality
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.localRigidity
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.novelReach
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.trustedComputingBase
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.globalLimits
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.falsificationProtocol
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.failClosedDiagnosis
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.iterationLog
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| ### HardToVary.ValidationError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.ValidationError.obligationsOutOfRange
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.repairRoundsOutOfRange
| 
| ```lean
| ∀ (rounds : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithoutExecution
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithNoneTooling
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedIncompleteObligations
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.nonVerifiedFullObligations
| 
| ```lean
| ∀ (status : HardToVary.Status), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.earlyStopOnVerified
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.prematureFormalProofExit
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.duplicateSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.emptySectionBody
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.missingRequiredSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| ### HardToVarySpecification.Records.ValidateReportFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report → Except.{0, 0} HardToVary.ValidationError Unit
| ```
| 
| ### HardToVarySpecification.Records.ValidReport
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (r : HardToVary.Report), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (r : HardToVary.Report) => And (@LE.le.{0} Nat instLENat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (And (@LE.le.{0} Nat instLENat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (And (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling (HardToVary.Report.header r))) (And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → @Eq.{1} String (HardToVary.Header.tooling (HardToVary.Report.header r)) "none") (And (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true) (And (Not (HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))) (@Eq.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))))) (And (Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.failed) → @LT.lt.{0} Nat instLTNat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (And (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason)) (And (And (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof) (And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true) (@Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified)) → Or (@Eq.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (@Eq.{1} Bool (@Option.isSome.{0} HardToVary.EarlyStopReason (HardToVary.Header.earlyStop (HardToVary.Report.header r))) Bool.true)) (And (@List.Nodup.{0} HardToVary.SectionKind (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r))) (And (∀ (s : HardToVary.Section), @Membership.mem.{0, 0} HardToVary.Section (List.{0} HardToVary.Section) (@List.instMembership.{0} HardToVary.Section) (HardToVary.Report.sections r) s → HardToVarySpecification.Records.HasNonWhitespace (HardToVary.Section.body s)) (∀ (k : HardToVary.SectionKind), HardToVarySpecification.Records.RequiredSection (HardToVary.Report.header r) k → @Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r)) k))))))))))
| ```
| 
| ### HardToVary.Header.obligationsDischarged
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 5, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVary.Report.header
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), HardToVary.Header
| ```
| 
| ### HardToVary.Header.repairRoundsUsed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 6, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVarySpecification.Records.ValidToolingString
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => And (@Ne.{1} String s "") (And (∀ (c : Char), @Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c → And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127))))) (And (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.head?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true)) (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.getLast?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true))))
| ```
| 
| ### HardToVary.Header.tooling
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 4, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), String
| ```
| 
| ### HardToVary.Header.executed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 3, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Bool
| ```
| 
| ### HardToVary.Header.status
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Status
| ```
| 
| ### HardToVarySpecification.Records.IsNoneTooling
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @Eq.{1} (List.{0} Char) (@List.map.{0, 0} Char Char Char.toLower (String.toList s)) (@List.cons.{0} Char (Char.ofNat (nat_lit 110)) (@List.cons.{0} Char (Char.ofNat (nat_lit 111)) (@List.cons.{0} Char (Char.ofNat (nat_lit 110)) (@List.cons.{0} Char (Char.ofNat (nat_lit 101)) (@List.nil.{0} Char)))))
| ```
| 
| ### HardToVary.Header.earlyStop
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 7, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Option.{0} HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Header.mode
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Mode
| ```
| 
| ### HardToVary.Section.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), HardToVary.SectionKind
| ```
| 
| ### HardToVary.Report.sections
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), List.{0} HardToVary.Section
| ```
| 
| ### HardToVarySpecification.Records.HasNonWhitespace
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @Exists.{1} Char (fun (c : Char) => And (@Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c) (And (@Eq.{1} Bool (Char.isWhitespace c) Bool.false) (And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127)))))))
| ```
| 
| ### HardToVary.Section.body
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), String
| ```
| 
| ### HardToVarySpecification.Records.RequiredSection
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (h : HardToVary.Header), HardToVary.SectionKind → Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (h : HardToVary.Header) => fun (x : HardToVary.SectionKind) => HardToVarySpecification.Records.RequiredSection.match_1.{1} (fun (x_1 : HardToVary.SectionKind) => Prop) x (fun («_» : Unit) => True) (fun («_» : Unit) => Or (@Eq.{1} Bool (HardToVary.Header.executed h) Bool.true) (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified)) (fun («_» : Unit) => @Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical)) (fun («_» : Unit) => @Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical)) (fun («_» : Unit) => True) (fun («_» : Unit) => True) (fun («_» : Unit) => True) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.failed)) (fun («_» : Unit) => Or (@GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed h) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (@Ne.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified))
| ```
| 
| ### HardToVarySpecification.Records.RequiredSection.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : HardToVary.SectionKind → Sort u_1), ∀ (x : HardToVary.SectionKind), ∀ (h_1 : ∀ («_» : Unit), motive HardToVary.SectionKind.framework), ∀ (h_2 : ∀ («_» : Unit), motive HardToVary.SectionKind.executionEvidence), ∀ (h_3 : ∀ («_» : Unit), motive HardToVary.SectionKind.codePremiseChecks), ∀ (h_4 : ∀ («_» : Unit), motive HardToVary.SectionKind.minimality), ∀ (h_5 : ∀ («_» : Unit), motive HardToVary.SectionKind.localRigidity), ∀ (h_6 : ∀ («_» : Unit), motive HardToVary.SectionKind.novelReach), ∀ (h_7 : ∀ («_» : Unit), motive HardToVary.SectionKind.trustedComputingBase), ∀ (h_8 : ∀ («_» : Unit), motive HardToVary.SectionKind.globalLimits), ∀ (h_9 : ∀ («_» : Unit), motive HardToVary.SectionKind.falsificationProtocol), ∀ (h_10 : ∀ («_» : Unit), motive HardToVary.SectionKind.failClosedDiagnosis), ∀ (h_11 : ∀ («_» : Unit), motive HardToVary.SectionKind.iterationLog), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : HardToVary.SectionKind → Sort u_1) => fun (x : HardToVary.SectionKind) => fun (h_1 : ∀ («_» : Unit), motive HardToVary.SectionKind.framework) => fun (h_2 : ∀ («_» : Unit), motive HardToVary.SectionKind.executionEvidence) => fun (h_3 : ∀ («_» : Unit), motive HardToVary.SectionKind.codePremiseChecks) => fun (h_4 : ∀ («_» : Unit), motive HardToVary.SectionKind.minimality) => fun (h_5 : ∀ («_» : Unit), motive HardToVary.SectionKind.localRigidity) => fun (h_6 : ∀ («_» : Unit), motive HardToVary.SectionKind.novelReach) => fun (h_7 : ∀ («_» : Unit), motive HardToVary.SectionKind.trustedComputingBase) => fun (h_8 : ∀ («_» : Unit), motive HardToVary.SectionKind.globalLimits) => fun (h_9 : ∀ («_» : Unit), motive HardToVary.SectionKind.falsificationProtocol) => fun (h_10 : ∀ («_» : Unit), motive HardToVary.SectionKind.failClosedDiagnosis) => fun (h_11 : ∀ («_» : Unit), motive HardToVary.SectionKind.iterationLog) => @HardToVary.SectionKind.casesOn.{u_1} (fun (x_1 : HardToVary.SectionKind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit) (h_3 Unit.unit) (h_4 Unit.unit) (h_5 Unit.unit) (h_6 Unit.unit) (h_7 Unit.unit) (h_8 Unit.unit) (h_9 Unit.unit) (h_10 Unit.unit) (h_11 Unit.unit)
| ```
| 
| ### HardToVary.SectionKind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : HardToVary.SectionKind), Sort u}, ∀ (t : HardToVary.SectionKind), ∀ (framework : motive HardToVary.SectionKind.framework), ∀ (executionEvidence : motive HardToVary.SectionKind.executionEvidence), ∀ (codePremiseChecks : motive HardToVary.SectionKind.codePremiseChecks), ∀ (minimality : motive HardToVary.SectionKind.minimality), ∀ (localRigidity : motive HardToVary.SectionKind.localRigidity), ∀ (novelReach : motive HardToVary.SectionKind.novelReach), ∀ (trustedComputingBase : motive HardToVary.SectionKind.trustedComputingBase), ∀ (globalLimits : motive HardToVary.SectionKind.globalLimits), ∀ (falsificationProtocol : motive HardToVary.SectionKind.falsificationProtocol), ∀ (failClosedDiagnosis : motive HardToVary.SectionKind.failClosedDiagnosis), ∀ (iterationLog : motive HardToVary.SectionKind.iterationLog), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : HardToVary.SectionKind), Sort u} => fun (t : HardToVary.SectionKind) => fun (framework : motive HardToVary.SectionKind.framework) => fun (executionEvidence : motive HardToVary.SectionKind.executionEvidence) => fun (codePremiseChecks : motive HardToVary.SectionKind.codePremiseChecks) => fun (minimality : motive HardToVary.SectionKind.minimality) => fun (localRigidity : motive HardToVary.SectionKind.localRigidity) => fun (novelReach : motive HardToVary.SectionKind.novelReach) => fun (trustedComputingBase : motive HardToVary.SectionKind.trustedComputingBase) => fun (globalLimits : motive HardToVary.SectionKind.globalLimits) => fun (falsificationProtocol : motive HardToVary.SectionKind.falsificationProtocol) => fun (failClosedDiagnosis : motive HardToVary.SectionKind.failClosedDiagnosis) => fun (iterationLog : motive HardToVary.SectionKind.iterationLog) => @HardToVary.SectionKind.rec.{u} motive framework executionEvidence codePremiseChecks minimality localRigidity novelReach trustedComputingBase globalLimits falsificationProtocol failClosedDiagnosis iterationLog t
| ```
| 
| ### HardToVarySpecification.Records.ValidationRefusal
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (r : HardToVary.Report), HardToVary.ValidationError → Prop
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVarySpecification.Records.ValidationRefusal.obligationsOutOfRange
| 
| ```lean
| ∀ {r : HardToVary.Report}, @GT.gt.{0} Nat instLTNat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.obligationsOutOfRange (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.repairRoundsOutOfRange
| 
| ```lean
| ∀ {r : HardToVary.Report}, @GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.repairRoundsOutOfRange (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.invalidTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, Not (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling (HardToVary.Report.header r))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.invalidTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.unexecutedNonNoneTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → @Ne.{1} String (HardToVary.Header.tooling (HardToVary.Report.header r)) "none" → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.unexecutedNonNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedWithoutExecution
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.verifiedWithoutExecution
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedWithNoneTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.verifiedWithNoneTooling
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedIncompleteObligations
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.verifiedIncompleteObligations (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.nonVerifiedFullObligations
| 
| ```lean
| ∀ {r : HardToVary.Report}, Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.failed) → @Eq.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.nonVerifiedFullObligations (HardToVary.Header.status (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.earlyStopOnVerified
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.earlyStopOnVerified
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.prematureFormalProofExit
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true → @Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.prematureFormalProofExit
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.duplicateSection
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {k : HardToVary.SectionKind}, @GE.ge.{0} Nat instLENat (@List.count.{0} HardToVary.SectionKind (@instBEqOfDecidableEq.{0} HardToVary.SectionKind HardToVary.instDecidableEqSectionKind) k (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r))) (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.duplicateSection k)
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.emptySectionBody
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {s : HardToVary.Section}, @Membership.mem.{0, 0} HardToVary.Section (List.{0} HardToVary.Section) (@List.instMembership.{0} HardToVary.Section) (HardToVary.Report.sections r) s → Not (HardToVarySpecification.Records.HasNonWhitespace (HardToVary.Section.body s)) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.emptySectionBody (HardToVary.Section.kind s))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.missingRequiredSection
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {k : HardToVary.SectionKind}, HardToVarySpecification.Records.RequiredSection (HardToVary.Report.header r) k → Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r)) k) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.missingRequiredSection k)
| ```
| 
| ### HardToVary.instDecidableEqSectionKind
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| DecidableEq.{1} HardToVary.SectionKind
| ```
| 
| Its value:
| 
| ```lean
| fun (x : HardToVary.SectionKind) => fun (y : HardToVary.SectionKind) => @dite.{1} (Decidable (@Eq.{1} HardToVary.SectionKind x y)) (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) (instDecidableEqNat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) (fun (h : @Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) => @Decidable.isTrue (@Eq.{1} HardToVary.SectionKind x y) (HardToVary.instDecidableEqSectionKind._proof_1 x y h)) (fun (h : Not (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y))) => @Decidable.isFalse (@Eq.{1} HardToVary.SectionKind x y) (fun (x_1 : @Eq.{1} HardToVary.SectionKind x y) => HardToVary.instDecidableEqSectionKind._proof_2 x y h x_1))
| ```
| 
| ### HardToVary.SectionKind.ctorIdx
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.SectionKind → Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (x : HardToVary.SectionKind) => @HardToVary.SectionKind.casesOn.{1} (fun (x_1 : HardToVary.SectionKind) => Nat) x (nat_lit 0) (nat_lit 1) (nat_lit 2) (nat_lit 3) (nat_lit 4) (nat_lit 5) (nat_lit 6) (nat_lit 7) (nat_lit 8) (nat_lit 9) (nat_lit 10)
| ```
| 
| ### HardToVary.instDecidableEqSectionKind._proof_1
| 
| A theorem, whose proof is not printed: any two proofs of a proposition are equal by definitional proof irrelevance, so a term that uses it depends on nothing but its statement. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (x : HardToVary.SectionKind), ∀ (y : HardToVary.SectionKind), @Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y) → @Eq.{1} HardToVary.SectionKind x y
| ```
| 
| ### HardToVary.instDecidableEqSectionKind._proof_2
| 
| A theorem, whose proof is not printed: any two proofs of a proposition are equal by definitional proof irrelevance, so a term that uses it depends on nothing but its statement. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (x : HardToVary.SectionKind), ∀ (y : HardToVary.SectionKind), Not (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) → @Eq.{1} HardToVary.SectionKind x y → False
| ```
| 
| ### HardToVarySpecification.Comparison.formalProofPartialNoObligSectionsReport
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.Report
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report.mk (HardToVary.Header.mk HardToVary.Status.partial_ HardToVary.Mode.formalProof Bool.true "Lean 4.36.0" (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) (@Option.none.{0} HardToVary.EarlyStopReason)) (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.framework "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.executionEvidence "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.trustedComputingBase "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.globalLimits "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.falsificationProtocol "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.failClosedDiagnosis "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.iterationLog "ok") (@List.nil.{0} HardToVary.Section))))))))
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.HoldsOf
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (c : LeanIntent.Consequence.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (c : LeanIntent.Consequence.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Consequence.HoldsOf.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => Prop) (@LeanIntent.Consequence.kind.{u} W c) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W c w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W c w)))
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.HoldsOf.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_1 : LeanIntent.Consequence.Kind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit)
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
consequence accepts FORMAL_PROOF PARTIAL report without Minimality, Local Rigidity, or Novel Reach
shown as entailment
predicate 688
| # A consequence's predicate
| 
| Printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened.
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f HardToVarySpecification.Comparison.formalProofPartialNoObligSectionsReport) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| ## Definitions the predicate reaches
| 
| Each is printed in full, as in the rendering of a record, with what an answer to it asks of every later revision (`LeanIntent.Answer.KeptBy`).
| 
| ### HardToVarySpecification.Records.ValidateReportFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report → Except.{0, 0} HardToVary.ValidationError Unit
| ```
| 
| ### HardToVary.Report
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Report.mk
| 
| ```lean
| ∀ (header : HardToVary.Header), ∀ (sections : List.{0} HardToVary.Section), HardToVary.Report
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Section
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Section.mk
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), ∀ (body : String), HardToVary.Section
| ```
| 
| ### HardToVary.SectionKind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.SectionKind.framework
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.executionEvidence
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.codePremiseChecks
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.minimality
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.localRigidity
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.novelReach
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.trustedComputingBase
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.globalLimits
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.falsificationProtocol
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.failClosedDiagnosis
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.iterationLog
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| ### HardToVary.ValidationError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.ValidationError.obligationsOutOfRange
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.repairRoundsOutOfRange
| 
| ```lean
| ∀ (rounds : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithoutExecution
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithNoneTooling
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedIncompleteObligations
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.nonVerifiedFullObligations
| 
| ```lean
| ∀ (status : HardToVary.Status), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.earlyStopOnVerified
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.prematureFormalProofExit
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.duplicateSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.emptySectionBody
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.missingRequiredSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| ### HardToVarySpecification.Comparison.formalProofPartialNoObligSectionsReport
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.Report
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report.mk (HardToVary.Header.mk HardToVary.Status.partial_ HardToVary.Mode.formalProof Bool.true "Lean 4.36.0" (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) (@Option.none.{0} HardToVary.EarlyStopReason)) (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.framework "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.executionEvidence "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.trustedComputingBase "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.globalLimits "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.falsificationProtocol "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.failClosedDiagnosis "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.iterationLog "ok") (@List.nil.{0} HardToVary.Section))))))))
| ```
| 
| ### LeanIntent.Answer.KeptBy
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (a : LeanIntent.Answer.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (a : LeanIntent.Answer.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Answer.KeptBy.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => fun (x_1 : LeanIntent.Verdict) => Prop) (@LeanIntent.Consequence.kind.{u} W (@LeanIntent.Answer.consequence.{u} W a)) (@LeanIntent.Answer.verdict.{u} W a) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (Not (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w)))) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w))) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → Not (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w))
| ```
| 
| ### LeanIntent.Answer
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Answer.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (consequence : LeanIntent.Consequence.{u} W), ∀ (verdict : LeanIntent.Verdict), LeanIntent.Answer.{u} W
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Verdict
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Verdict.confirmed
| 
| ```lean
| LeanIntent.Verdict
| ```
| 
| #### LeanIntent.Verdict.declined
| 
| ```lean
| LeanIntent.Verdict
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.Answer.KeptBy.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → LeanIntent.Verdict → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (x_1 : LeanIntent.Verdict), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.confirmed), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.declined), ∀ (h_3 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.confirmed), ∀ (h_4 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.declined), motive x x_1
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → LeanIntent.Verdict → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (x_1 : LeanIntent.Verdict) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.confirmed) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.declined) => fun (h_3 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.confirmed) => fun (h_4 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.declined) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_2 : LeanIntent.Consequence.Kind) => motive x_2 x_1) x (@LeanIntent.Verdict.casesOn.{u_1} (fun (x_2 : LeanIntent.Verdict) => motive LeanIntent.Consequence.Kind.entailment x_2) x_1 (h_1 Unit.unit) (h_2 Unit.unit)) (@LeanIntent.Verdict.casesOn.{u_1} (fun (x_2 : LeanIntent.Verdict) => motive LeanIntent.Consequence.Kind.possibility x_2) x_1 (h_3 Unit.unit) (h_4 Unit.unit))
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Verdict.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Verdict), Sort u}, ∀ (t : LeanIntent.Verdict), ∀ (confirmed : motive LeanIntent.Verdict.confirmed), ∀ (declined : motive LeanIntent.Verdict.declined), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Verdict), Sort u} => fun (t : LeanIntent.Verdict) => fun (confirmed : motive LeanIntent.Verdict.confirmed) => fun (declined : motive LeanIntent.Verdict.declined) => @LeanIntent.Verdict.rec.{u} motive confirmed declined t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Answer.consequence
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 1, counted after the parameters in the type of LeanIntent.Answer's constructor, of its argument number 2, a value of LeanIntent.Answer. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Answer.{u} W), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Answer.verdict
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Answer's constructor, of its argument number 2, a value of LeanIntent.Answer. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Answer.{u} W), LeanIntent.Verdict
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
verdict confirmed
"###

def answer_amend_earlyStopOnVerified : String :=
r###"lean-intent statement 1
kind answer
project hard-to-vary
id answer-amend-earlyStopOnVerified
date 2026-12-08
words 1
| Owner approved folding bounded-iteration anti-quitting (EARLY_STOP, Iteration Log, earlyStopOnVerified, prematureFormalProofExit) into v0.1.0 (2026-12-08 09:35 PST)
by rbeauchamp
as owner
record HardToVarySpecification.Records.validateReportRecord
revision 1067
| # The intent record HardToVarySpecification.Records.validateReportRecord
| 
| Each statement is printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened. The plain words after it are written by a model and are trusted, not proved.
| 
| ## Shape
| 
| ### The subject
| 
| ```lean
| LeanIntent.Shape.function.{0} HardToVary.Report (fun (a : HardToVary.Report) => Except.{0, 0} HardToVary.ValidationError Unit)
| ```
| 
| - **Requires:** validateReport is a total pure function from Report to Except ValidationError Unit.
| - **Rules out:** Subjects with side effects, partiality, or another signature.
| - **Still allows:** Any total pure function of type Report -> Except ValidationError Unit.
| - **Freedom O5 leaves:** Fixes only the pure function signature.
| 
| ## Domain hypotheses
| 
| None.
| 
| ## Properties
| 
| ### ok_valid_report
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit) → HardToVarySpecification.Records.ValidReport r
| ```
| 
| - **Requires:** For every report accepted with Except.ok (), ok_valid_report requires ValidReport r: obligationsDischarged <= 5, repairRoundsUsed <= 3, ValidToolingString tooling, executed = false -> tooling = "none", status = verified -> executed = true ∧ ¬ IsNoneTooling tooling ∧ obligationsDischarged = 5 ∧ earlyStop = none, status = partial_ ∨ failed -> obligationsDischarged < 5, FORMAL_PROOF ∧ executed = true ∧ status ≠ verified -> repairRoundsUsed = 3 ∨ earlyStop.isSome, section kinds are duplicate-free, every section body has non-whitespace content, and every RequiredSection r.header k (including Iteration Log when repairRoundsUsed > 0 ∨ status ≠ verified) appears in r.sections.
| - **Rules out:** Accepting out-of-range counts, malformed tooling (including C0/DEL control characters), unexecuted non-none tooling, VERIFIED with executed=false or any case variant of "none" tooling or <5 obligations or EARLY_STOP, PARTIAL/FAILED with 5 obligations, premature FORMAL_PROOF exits with <3 repair rounds and no EARLY_STOP, duplicate or blank/control-only sections, or missing required sections.
| - **Still allows:** Accepting every report satisfying ValidReport r, including FORMAL_PROOF PARTIAL/FAILED reports without Minimality, Local Rigidity, or Novel Reach sections once repair rounds are exhausted or EARLY_STOP is declared.
| - **Freedom O5 leaves:** Fixes acceptance uniquely on every report.
| 
| ### refusal_sound
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), ∀ (err : HardToVary.ValidationError), @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.error.{0, 0} HardToVary.ValidationError Unit err) → HardToVarySpecification.Records.ValidationRefusal r err
| ```
| 
| - **Requires:** For every report and returned ValidationError, refusal_sound requires ValidationRefusal r err to witness an actual validation violation matching the error constructor.
| - **Rules out:** Refusing a valid report or returning a ValidationError whose violation does not hold of r.
| - **Still allows:** Any deterministic error choice when an invalid report violates multiple rules simultaneously.
| - **Freedom O5 leaves:** When multiple ValidationRefusal causes hold on the same invalid report, any matching ValidationError constructor is permitted (ValidationFreedom).
| 
| ## Vocabulary
| 
| ### ValidReport, a predicate over `HardToVary.Report`
| 
| ```lean
| HardToVarySpecification.Records.ValidReport
| ```
| 
| - **Requires:** ValidReport holds of r iff all header bounds, tooling and status/execution/obligation/anti-quitting invariants, section uniqueness and non-blankness, and RequiredSection coverage (including Iteration Log) hold of r.
| - **Rules out:** Reports violating any header, anti-quitting, or section invariant.
| - **Still allows:** Every compliant FORMAL_PROOF or EMPIRICAL report.
| - **Freedom O5 leaves:** Predicate defining exact report compliance.
| 
| ### ValidationRefusal, a predicate over `Prod.{0, 0} HardToVary.Report HardToVary.ValidationError`
| 
| ```lean
| fun (p : Prod.{0, 0} HardToVary.Report HardToVary.ValidationError) => HardToVarySpecification.Records.ValidationRefusal (@Prod.fst.{0, 0} HardToVary.Report HardToVary.ValidationError p) (@Prod.snd.{0, 0} HardToVary.Report HardToVary.ValidationError p)
| ```
| 
| - **Requires:** ValidationRefusal holds of (r, err) iff err is one of the thirteen closed ValidationError constructors and its corresponding invariant violation holds of r.
| - **Rules out:** Fabricated or mismatched validation errors.
| - **Still allows:** Any matching error constructor among violations present in r.
| - **Freedom O5 leaves:** Predicate defining grounded validation diagnostics.
| 
| ## Consequences
| 
| ### accepts FORMAL_PROOF PARTIAL report without Minimality, Local Rigidity, or Novel Reach, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f HardToVarySpecification.Comparison.formalProofPartialNoObligSectionsReport) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord accepts a FORMAL_PROOF PARTIAL report (with 3/3 repair rounds and Iteration Log) omitting Minimality, Local Rigidity, and Novel Reach while providing Framework, Execution Evidence, Trusted Computing Base, Global Limits, Falsification Protocol, Fail-Closed Diagnosis, and Iteration Log.
| - **Rules out:** Requiring Minimality, Local Rigidity, or Novel Reach on FORMAL_PROOF PARTIAL or FAILED reports.
| - **Still allows:** Accepting fail-closed partial or failed formal-proof diagnoses without those three sections.
| - **Freedom O5 leaves:** Owner-confirmed Fork 2 answer (2026-12-08).
| 
| ### refuses EARLY_STOP on VERIFIED report, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses a VERIFIED report that declares EARLY_STOP.
| - **Rules out:** Combining STATUS: VERIFIED with EARLY_STOP.
| - **Still allows:** Refusing with earlyStopOnVerified or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### refuses premature FORMAL_PROOF exit without 3 repair rounds or EARLY_STOP, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true → @Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses an executed non-VERIFIED FORMAL_PROOF report with fewer than 3 repair rounds and no EARLY_STOP.
| - **Rules out:** Quitting a formal-proof verification early without exhausting 3 repair rounds or declaring PROVED_IMPOSSIBLE/EXTERNAL_BLOCKER.
| - **Still allows:** Refusing with prematureFormalProofExit or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### requires Iteration Log whenever repair rounds > 0 or status != VERIFIED, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), Or (@GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (@Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified) → Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.iterationLog) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses any report with repairRoundsUsed > 0 or status != VERIFIED that omits ## Iteration Log.
| - **Rules out:** Omitting the repair trajectory log after repairs or on PARTIAL/FAILED outcomes.
| - **Still allows:** Refusing with missingRequiredSection .iterationLog or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### refuses VERIFIED report with case-variant none tooling, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses a VERIFIED report whose tooling equals "none" under case-folding.
| - **Rules out:** Bypassing the VERIFIED non-none tooling check via "None" or "NONE".
| - **Still allows:** Refusing with verifiedWithNoneTooling or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Fixes refusal on every case variant of none tooling when status is verified.
| 
| ### requires Code Premise Checks, Minimality, and Novel Reach on EMPIRICAL reports, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.empirical → Or (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.codePremiseChecks)) (Or (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.minimality)) (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.novelReach))) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses any EMPIRICAL report missing Code Premise Checks, Minimality, or Novel Reach.
| - **Rules out:** Accepting EMPIRICAL reports (including PARTIAL or FAILED) that omit Code Premise Checks, Minimality, or Novel Reach.
| - **Still allows:** Refusing with missingRequiredSection or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Fixes refusal on EMPIRICAL reports missing any of those three sections.
| 
| ## Definitions the record's meaning reaches
| 
| These are not statements of the record: each is a declaration that a statement above depends on, or that says what it is for a subject to meet the record and for a consequence to hold of it as shown, with everything those depend on in turn. Each is printed in full: its type, a definition's value, or for a definition by structural or well-founded recursion the equation that determines it, and an inductive type's constructors, which for a structure are its fields; a theorem's proof and an opaque constant's value are not, since no term that uses them depends on more than their types. Their plain words are those of the statements that use them.
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### HardToVary.Report
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Report.mk
| 
| ```lean
| ∀ (header : HardToVary.Header), ∀ (sections : List.{0} HardToVary.Section), HardToVary.Report
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Section
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Section.mk
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), ∀ (body : String), HardToVary.Section
| ```
| 
| ### HardToVary.SectionKind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.SectionKind.framework
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.executionEvidence
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.codePremiseChecks
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.minimality
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.localRigidity
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.novelReach
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.trustedComputingBase
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.globalLimits
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.falsificationProtocol
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.failClosedDiagnosis
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.iterationLog
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| ### HardToVary.ValidationError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.ValidationError.obligationsOutOfRange
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.repairRoundsOutOfRange
| 
| ```lean
| ∀ (rounds : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithoutExecution
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithNoneTooling
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedIncompleteObligations
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.nonVerifiedFullObligations
| 
| ```lean
| ∀ (status : HardToVary.Status), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.earlyStopOnVerified
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.prematureFormalProofExit
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.duplicateSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.emptySectionBody
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.missingRequiredSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| ### HardToVarySpecification.Records.ValidateReportFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report → Except.{0, 0} HardToVary.ValidationError Unit
| ```
| 
| ### HardToVarySpecification.Records.ValidReport
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (r : HardToVary.Report), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (r : HardToVary.Report) => And (@LE.le.{0} Nat instLENat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (And (@LE.le.{0} Nat instLENat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (And (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling (HardToVary.Report.header r))) (And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → @Eq.{1} String (HardToVary.Header.tooling (HardToVary.Report.header r)) "none") (And (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true) (And (Not (HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))) (@Eq.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))))) (And (Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.failed) → @LT.lt.{0} Nat instLTNat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (And (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason)) (And (And (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof) (And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true) (@Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified)) → Or (@Eq.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (@Eq.{1} Bool (@Option.isSome.{0} HardToVary.EarlyStopReason (HardToVary.Header.earlyStop (HardToVary.Report.header r))) Bool.true)) (And (@List.Nodup.{0} HardToVary.SectionKind (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r))) (And (∀ (s : HardToVary.Section), @Membership.mem.{0, 0} HardToVary.Section (List.{0} HardToVary.Section) (@List.instMembership.{0} HardToVary.Section) (HardToVary.Report.sections r) s → HardToVarySpecification.Records.HasNonWhitespace (HardToVary.Section.body s)) (∀ (k : HardToVary.SectionKind), HardToVarySpecification.Records.RequiredSection (HardToVary.Report.header r) k → @Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r)) k))))))))))
| ```
| 
| ### HardToVary.Header.obligationsDischarged
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 5, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVary.Report.header
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), HardToVary.Header
| ```
| 
| ### HardToVary.Header.repairRoundsUsed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 6, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVarySpecification.Records.ValidToolingString
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => And (@Ne.{1} String s "") (And (∀ (c : Char), @Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c → And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127))))) (And (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.head?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true)) (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.getLast?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true))))
| ```
| 
| ### HardToVary.Header.tooling
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 4, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), String
| ```
| 
| ### HardToVary.Header.executed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 3, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Bool
| ```
| 
| ### HardToVary.Header.status
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Status
| ```
| 
| ### HardToVarySpecification.Records.IsNoneTooling
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @Eq.{1} (List.{0} Char) (@List.map.{0, 0} Char Char Char.toLower (String.toList s)) (@List.cons.{0} Char (Char.ofNat (nat_lit 110)) (@List.cons.{0} Char (Char.ofNat (nat_lit 111)) (@List.cons.{0} Char (Char.ofNat (nat_lit 110)) (@List.cons.{0} Char (Char.ofNat (nat_lit 101)) (@List.nil.{0} Char)))))
| ```
| 
| ### HardToVary.Header.earlyStop
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 7, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Option.{0} HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Header.mode
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Mode
| ```
| 
| ### HardToVary.Section.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), HardToVary.SectionKind
| ```
| 
| ### HardToVary.Report.sections
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), List.{0} HardToVary.Section
| ```
| 
| ### HardToVarySpecification.Records.HasNonWhitespace
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @Exists.{1} Char (fun (c : Char) => And (@Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c) (And (@Eq.{1} Bool (Char.isWhitespace c) Bool.false) (And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127)))))))
| ```
| 
| ### HardToVary.Section.body
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), String
| ```
| 
| ### HardToVarySpecification.Records.RequiredSection
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (h : HardToVary.Header), HardToVary.SectionKind → Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (h : HardToVary.Header) => fun (x : HardToVary.SectionKind) => HardToVarySpecification.Records.RequiredSection.match_1.{1} (fun (x_1 : HardToVary.SectionKind) => Prop) x (fun («_» : Unit) => True) (fun («_» : Unit) => Or (@Eq.{1} Bool (HardToVary.Header.executed h) Bool.true) (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified)) (fun («_» : Unit) => @Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical)) (fun («_» : Unit) => @Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical)) (fun («_» : Unit) => True) (fun («_» : Unit) => True) (fun («_» : Unit) => True) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.failed)) (fun («_» : Unit) => Or (@GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed h) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (@Ne.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified))
| ```
| 
| ### HardToVarySpecification.Records.RequiredSection.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : HardToVary.SectionKind → Sort u_1), ∀ (x : HardToVary.SectionKind), ∀ (h_1 : ∀ («_» : Unit), motive HardToVary.SectionKind.framework), ∀ (h_2 : ∀ («_» : Unit), motive HardToVary.SectionKind.executionEvidence), ∀ (h_3 : ∀ («_» : Unit), motive HardToVary.SectionKind.codePremiseChecks), ∀ (h_4 : ∀ («_» : Unit), motive HardToVary.SectionKind.minimality), ∀ (h_5 : ∀ («_» : Unit), motive HardToVary.SectionKind.localRigidity), ∀ (h_6 : ∀ («_» : Unit), motive HardToVary.SectionKind.novelReach), ∀ (h_7 : ∀ («_» : Unit), motive HardToVary.SectionKind.trustedComputingBase), ∀ (h_8 : ∀ («_» : Unit), motive HardToVary.SectionKind.globalLimits), ∀ (h_9 : ∀ («_» : Unit), motive HardToVary.SectionKind.falsificationProtocol), ∀ (h_10 : ∀ («_» : Unit), motive HardToVary.SectionKind.failClosedDiagnosis), ∀ (h_11 : ∀ («_» : Unit), motive HardToVary.SectionKind.iterationLog), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : HardToVary.SectionKind → Sort u_1) => fun (x : HardToVary.SectionKind) => fun (h_1 : ∀ («_» : Unit), motive HardToVary.SectionKind.framework) => fun (h_2 : ∀ («_» : Unit), motive HardToVary.SectionKind.executionEvidence) => fun (h_3 : ∀ («_» : Unit), motive HardToVary.SectionKind.codePremiseChecks) => fun (h_4 : ∀ («_» : Unit), motive HardToVary.SectionKind.minimality) => fun (h_5 : ∀ («_» : Unit), motive HardToVary.SectionKind.localRigidity) => fun (h_6 : ∀ («_» : Unit), motive HardToVary.SectionKind.novelReach) => fun (h_7 : ∀ («_» : Unit), motive HardToVary.SectionKind.trustedComputingBase) => fun (h_8 : ∀ («_» : Unit), motive HardToVary.SectionKind.globalLimits) => fun (h_9 : ∀ («_» : Unit), motive HardToVary.SectionKind.falsificationProtocol) => fun (h_10 : ∀ («_» : Unit), motive HardToVary.SectionKind.failClosedDiagnosis) => fun (h_11 : ∀ («_» : Unit), motive HardToVary.SectionKind.iterationLog) => @HardToVary.SectionKind.casesOn.{u_1} (fun (x_1 : HardToVary.SectionKind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit) (h_3 Unit.unit) (h_4 Unit.unit) (h_5 Unit.unit) (h_6 Unit.unit) (h_7 Unit.unit) (h_8 Unit.unit) (h_9 Unit.unit) (h_10 Unit.unit) (h_11 Unit.unit)
| ```
| 
| ### HardToVary.SectionKind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : HardToVary.SectionKind), Sort u}, ∀ (t : HardToVary.SectionKind), ∀ (framework : motive HardToVary.SectionKind.framework), ∀ (executionEvidence : motive HardToVary.SectionKind.executionEvidence), ∀ (codePremiseChecks : motive HardToVary.SectionKind.codePremiseChecks), ∀ (minimality : motive HardToVary.SectionKind.minimality), ∀ (localRigidity : motive HardToVary.SectionKind.localRigidity), ∀ (novelReach : motive HardToVary.SectionKind.novelReach), ∀ (trustedComputingBase : motive HardToVary.SectionKind.trustedComputingBase), ∀ (globalLimits : motive HardToVary.SectionKind.globalLimits), ∀ (falsificationProtocol : motive HardToVary.SectionKind.falsificationProtocol), ∀ (failClosedDiagnosis : motive HardToVary.SectionKind.failClosedDiagnosis), ∀ (iterationLog : motive HardToVary.SectionKind.iterationLog), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : HardToVary.SectionKind), Sort u} => fun (t : HardToVary.SectionKind) => fun (framework : motive HardToVary.SectionKind.framework) => fun (executionEvidence : motive HardToVary.SectionKind.executionEvidence) => fun (codePremiseChecks : motive HardToVary.SectionKind.codePremiseChecks) => fun (minimality : motive HardToVary.SectionKind.minimality) => fun (localRigidity : motive HardToVary.SectionKind.localRigidity) => fun (novelReach : motive HardToVary.SectionKind.novelReach) => fun (trustedComputingBase : motive HardToVary.SectionKind.trustedComputingBase) => fun (globalLimits : motive HardToVary.SectionKind.globalLimits) => fun (falsificationProtocol : motive HardToVary.SectionKind.falsificationProtocol) => fun (failClosedDiagnosis : motive HardToVary.SectionKind.failClosedDiagnosis) => fun (iterationLog : motive HardToVary.SectionKind.iterationLog) => @HardToVary.SectionKind.rec.{u} motive framework executionEvidence codePremiseChecks minimality localRigidity novelReach trustedComputingBase globalLimits falsificationProtocol failClosedDiagnosis iterationLog t
| ```
| 
| ### HardToVarySpecification.Records.ValidationRefusal
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (r : HardToVary.Report), HardToVary.ValidationError → Prop
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVarySpecification.Records.ValidationRefusal.obligationsOutOfRange
| 
| ```lean
| ∀ {r : HardToVary.Report}, @GT.gt.{0} Nat instLTNat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.obligationsOutOfRange (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.repairRoundsOutOfRange
| 
| ```lean
| ∀ {r : HardToVary.Report}, @GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.repairRoundsOutOfRange (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.invalidTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, Not (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling (HardToVary.Report.header r))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.invalidTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.unexecutedNonNoneTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → @Ne.{1} String (HardToVary.Header.tooling (HardToVary.Report.header r)) "none" → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.unexecutedNonNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedWithoutExecution
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.verifiedWithoutExecution
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedWithNoneTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.verifiedWithNoneTooling
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedIncompleteObligations
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.verifiedIncompleteObligations (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.nonVerifiedFullObligations
| 
| ```lean
| ∀ {r : HardToVary.Report}, Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.failed) → @Eq.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.nonVerifiedFullObligations (HardToVary.Header.status (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.earlyStopOnVerified
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.earlyStopOnVerified
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.prematureFormalProofExit
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true → @Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.prematureFormalProofExit
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.duplicateSection
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {k : HardToVary.SectionKind}, @GE.ge.{0} Nat instLENat (@List.count.{0} HardToVary.SectionKind (@instBEqOfDecidableEq.{0} HardToVary.SectionKind HardToVary.instDecidableEqSectionKind) k (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r))) (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.duplicateSection k)
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.emptySectionBody
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {s : HardToVary.Section}, @Membership.mem.{0, 0} HardToVary.Section (List.{0} HardToVary.Section) (@List.instMembership.{0} HardToVary.Section) (HardToVary.Report.sections r) s → Not (HardToVarySpecification.Records.HasNonWhitespace (HardToVary.Section.body s)) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.emptySectionBody (HardToVary.Section.kind s))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.missingRequiredSection
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {k : HardToVary.SectionKind}, HardToVarySpecification.Records.RequiredSection (HardToVary.Report.header r) k → Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r)) k) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.missingRequiredSection k)
| ```
| 
| ### HardToVary.instDecidableEqSectionKind
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| DecidableEq.{1} HardToVary.SectionKind
| ```
| 
| Its value:
| 
| ```lean
| fun (x : HardToVary.SectionKind) => fun (y : HardToVary.SectionKind) => @dite.{1} (Decidable (@Eq.{1} HardToVary.SectionKind x y)) (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) (instDecidableEqNat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) (fun (h : @Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) => @Decidable.isTrue (@Eq.{1} HardToVary.SectionKind x y) (HardToVary.instDecidableEqSectionKind._proof_1 x y h)) (fun (h : Not (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y))) => @Decidable.isFalse (@Eq.{1} HardToVary.SectionKind x y) (fun (x_1 : @Eq.{1} HardToVary.SectionKind x y) => HardToVary.instDecidableEqSectionKind._proof_2 x y h x_1))
| ```
| 
| ### HardToVary.SectionKind.ctorIdx
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.SectionKind → Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (x : HardToVary.SectionKind) => @HardToVary.SectionKind.casesOn.{1} (fun (x_1 : HardToVary.SectionKind) => Nat) x (nat_lit 0) (nat_lit 1) (nat_lit 2) (nat_lit 3) (nat_lit 4) (nat_lit 5) (nat_lit 6) (nat_lit 7) (nat_lit 8) (nat_lit 9) (nat_lit 10)
| ```
| 
| ### HardToVary.instDecidableEqSectionKind._proof_1
| 
| A theorem, whose proof is not printed: any two proofs of a proposition are equal by definitional proof irrelevance, so a term that uses it depends on nothing but its statement. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (x : HardToVary.SectionKind), ∀ (y : HardToVary.SectionKind), @Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y) → @Eq.{1} HardToVary.SectionKind x y
| ```
| 
| ### HardToVary.instDecidableEqSectionKind._proof_2
| 
| A theorem, whose proof is not printed: any two proofs of a proposition are equal by definitional proof irrelevance, so a term that uses it depends on nothing but its statement. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (x : HardToVary.SectionKind), ∀ (y : HardToVary.SectionKind), Not (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) → @Eq.{1} HardToVary.SectionKind x y → False
| ```
| 
| ### HardToVarySpecification.Comparison.formalProofPartialNoObligSectionsReport
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.Report
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report.mk (HardToVary.Header.mk HardToVary.Status.partial_ HardToVary.Mode.formalProof Bool.true "Lean 4.36.0" (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) (@Option.none.{0} HardToVary.EarlyStopReason)) (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.framework "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.executionEvidence "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.trustedComputingBase "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.globalLimits "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.falsificationProtocol "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.failClosedDiagnosis "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.iterationLog "ok") (@List.nil.{0} HardToVary.Section))))))))
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.HoldsOf
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (c : LeanIntent.Consequence.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (c : LeanIntent.Consequence.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Consequence.HoldsOf.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => Prop) (@LeanIntent.Consequence.kind.{u} W c) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W c w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W c w)))
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.HoldsOf.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_1 : LeanIntent.Consequence.Kind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit)
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
consequence refuses EARLY_STOP on VERIFIED report
shown as entailment
predicate 698
| # A consequence's predicate
| 
| Printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened.
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| ## Definitions the predicate reaches
| 
| Each is printed in full, as in the rendering of a record, with what an answer to it asks of every later revision (`LeanIntent.Answer.KeptBy`).
| 
| ### HardToVarySpecification.Records.ValidateReportFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report → Except.{0, 0} HardToVary.ValidationError Unit
| ```
| 
| ### HardToVary.Report
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Report.mk
| 
| ```lean
| ∀ (header : HardToVary.Header), ∀ (sections : List.{0} HardToVary.Section), HardToVary.Report
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Section
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Section.mk
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), ∀ (body : String), HardToVary.Section
| ```
| 
| ### HardToVary.SectionKind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.SectionKind.framework
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.executionEvidence
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.codePremiseChecks
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.minimality
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.localRigidity
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.novelReach
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.trustedComputingBase
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.globalLimits
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.falsificationProtocol
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.failClosedDiagnosis
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.iterationLog
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| ### HardToVary.ValidationError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.ValidationError.obligationsOutOfRange
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.repairRoundsOutOfRange
| 
| ```lean
| ∀ (rounds : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithoutExecution
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithNoneTooling
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedIncompleteObligations
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.nonVerifiedFullObligations
| 
| ```lean
| ∀ (status : HardToVary.Status), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.earlyStopOnVerified
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.prematureFormalProofExit
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.duplicateSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.emptySectionBody
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.missingRequiredSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| ### HardToVary.Header.status
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Status
| ```
| 
| ### HardToVary.Report.header
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), HardToVary.Header
| ```
| 
| ### HardToVary.Header.earlyStop
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 7, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Option.{0} HardToVary.EarlyStopReason
| ```
| 
| ### LeanIntent.Answer.KeptBy
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (a : LeanIntent.Answer.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (a : LeanIntent.Answer.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Answer.KeptBy.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => fun (x_1 : LeanIntent.Verdict) => Prop) (@LeanIntent.Consequence.kind.{u} W (@LeanIntent.Answer.consequence.{u} W a)) (@LeanIntent.Answer.verdict.{u} W a) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (Not (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w)))) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w))) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → Not (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w))
| ```
| 
| ### LeanIntent.Answer
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Answer.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (consequence : LeanIntent.Consequence.{u} W), ∀ (verdict : LeanIntent.Verdict), LeanIntent.Answer.{u} W
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Verdict
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Verdict.confirmed
| 
| ```lean
| LeanIntent.Verdict
| ```
| 
| #### LeanIntent.Verdict.declined
| 
| ```lean
| LeanIntent.Verdict
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.Answer.KeptBy.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → LeanIntent.Verdict → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (x_1 : LeanIntent.Verdict), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.confirmed), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.declined), ∀ (h_3 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.confirmed), ∀ (h_4 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.declined), motive x x_1
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → LeanIntent.Verdict → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (x_1 : LeanIntent.Verdict) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.confirmed) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.declined) => fun (h_3 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.confirmed) => fun (h_4 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.declined) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_2 : LeanIntent.Consequence.Kind) => motive x_2 x_1) x (@LeanIntent.Verdict.casesOn.{u_1} (fun (x_2 : LeanIntent.Verdict) => motive LeanIntent.Consequence.Kind.entailment x_2) x_1 (h_1 Unit.unit) (h_2 Unit.unit)) (@LeanIntent.Verdict.casesOn.{u_1} (fun (x_2 : LeanIntent.Verdict) => motive LeanIntent.Consequence.Kind.possibility x_2) x_1 (h_3 Unit.unit) (h_4 Unit.unit))
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Verdict.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Verdict), Sort u}, ∀ (t : LeanIntent.Verdict), ∀ (confirmed : motive LeanIntent.Verdict.confirmed), ∀ (declined : motive LeanIntent.Verdict.declined), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Verdict), Sort u} => fun (t : LeanIntent.Verdict) => fun (confirmed : motive LeanIntent.Verdict.confirmed) => fun (declined : motive LeanIntent.Verdict.declined) => @LeanIntent.Verdict.rec.{u} motive confirmed declined t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Answer.consequence
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 1, counted after the parameters in the type of LeanIntent.Answer's constructor, of its argument number 2, a value of LeanIntent.Answer. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Answer.{u} W), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Answer.verdict
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Answer's constructor, of its argument number 2, a value of LeanIntent.Answer. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Answer.{u} W), LeanIntent.Verdict
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
verdict confirmed
"###

def answer_amend_prematureFormalProofExit : String :=
r###"lean-intent statement 1
kind answer
project hard-to-vary
id answer-amend-prematureFormalProofExit
date 2026-12-08
words 1
| Owner approved folding bounded-iteration anti-quitting (EARLY_STOP, Iteration Log, earlyStopOnVerified, prematureFormalProofExit) into v0.1.0 (2026-12-08 09:35 PST)
by rbeauchamp
as owner
record HardToVarySpecification.Records.validateReportRecord
revision 1067
| # The intent record HardToVarySpecification.Records.validateReportRecord
| 
| Each statement is printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened. The plain words after it are written by a model and are trusted, not proved.
| 
| ## Shape
| 
| ### The subject
| 
| ```lean
| LeanIntent.Shape.function.{0} HardToVary.Report (fun (a : HardToVary.Report) => Except.{0, 0} HardToVary.ValidationError Unit)
| ```
| 
| - **Requires:** validateReport is a total pure function from Report to Except ValidationError Unit.
| - **Rules out:** Subjects with side effects, partiality, or another signature.
| - **Still allows:** Any total pure function of type Report -> Except ValidationError Unit.
| - **Freedom O5 leaves:** Fixes only the pure function signature.
| 
| ## Domain hypotheses
| 
| None.
| 
| ## Properties
| 
| ### ok_valid_report
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit) → HardToVarySpecification.Records.ValidReport r
| ```
| 
| - **Requires:** For every report accepted with Except.ok (), ok_valid_report requires ValidReport r: obligationsDischarged <= 5, repairRoundsUsed <= 3, ValidToolingString tooling, executed = false -> tooling = "none", status = verified -> executed = true ∧ ¬ IsNoneTooling tooling ∧ obligationsDischarged = 5 ∧ earlyStop = none, status = partial_ ∨ failed -> obligationsDischarged < 5, FORMAL_PROOF ∧ executed = true ∧ status ≠ verified -> repairRoundsUsed = 3 ∨ earlyStop.isSome, section kinds are duplicate-free, every section body has non-whitespace content, and every RequiredSection r.header k (including Iteration Log when repairRoundsUsed > 0 ∨ status ≠ verified) appears in r.sections.
| - **Rules out:** Accepting out-of-range counts, malformed tooling (including C0/DEL control characters), unexecuted non-none tooling, VERIFIED with executed=false or any case variant of "none" tooling or <5 obligations or EARLY_STOP, PARTIAL/FAILED with 5 obligations, premature FORMAL_PROOF exits with <3 repair rounds and no EARLY_STOP, duplicate or blank/control-only sections, or missing required sections.
| - **Still allows:** Accepting every report satisfying ValidReport r, including FORMAL_PROOF PARTIAL/FAILED reports without Minimality, Local Rigidity, or Novel Reach sections once repair rounds are exhausted or EARLY_STOP is declared.
| - **Freedom O5 leaves:** Fixes acceptance uniquely on every report.
| 
| ### refusal_sound
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), ∀ (err : HardToVary.ValidationError), @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.error.{0, 0} HardToVary.ValidationError Unit err) → HardToVarySpecification.Records.ValidationRefusal r err
| ```
| 
| - **Requires:** For every report and returned ValidationError, refusal_sound requires ValidationRefusal r err to witness an actual validation violation matching the error constructor.
| - **Rules out:** Refusing a valid report or returning a ValidationError whose violation does not hold of r.
| - **Still allows:** Any deterministic error choice when an invalid report violates multiple rules simultaneously.
| - **Freedom O5 leaves:** When multiple ValidationRefusal causes hold on the same invalid report, any matching ValidationError constructor is permitted (ValidationFreedom).
| 
| ## Vocabulary
| 
| ### ValidReport, a predicate over `HardToVary.Report`
| 
| ```lean
| HardToVarySpecification.Records.ValidReport
| ```
| 
| - **Requires:** ValidReport holds of r iff all header bounds, tooling and status/execution/obligation/anti-quitting invariants, section uniqueness and non-blankness, and RequiredSection coverage (including Iteration Log) hold of r.
| - **Rules out:** Reports violating any header, anti-quitting, or section invariant.
| - **Still allows:** Every compliant FORMAL_PROOF or EMPIRICAL report.
| - **Freedom O5 leaves:** Predicate defining exact report compliance.
| 
| ### ValidationRefusal, a predicate over `Prod.{0, 0} HardToVary.Report HardToVary.ValidationError`
| 
| ```lean
| fun (p : Prod.{0, 0} HardToVary.Report HardToVary.ValidationError) => HardToVarySpecification.Records.ValidationRefusal (@Prod.fst.{0, 0} HardToVary.Report HardToVary.ValidationError p) (@Prod.snd.{0, 0} HardToVary.Report HardToVary.ValidationError p)
| ```
| 
| - **Requires:** ValidationRefusal holds of (r, err) iff err is one of the thirteen closed ValidationError constructors and its corresponding invariant violation holds of r.
| - **Rules out:** Fabricated or mismatched validation errors.
| - **Still allows:** Any matching error constructor among violations present in r.
| - **Freedom O5 leaves:** Predicate defining grounded validation diagnostics.
| 
| ## Consequences
| 
| ### accepts FORMAL_PROOF PARTIAL report without Minimality, Local Rigidity, or Novel Reach, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f HardToVarySpecification.Comparison.formalProofPartialNoObligSectionsReport) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord accepts a FORMAL_PROOF PARTIAL report (with 3/3 repair rounds and Iteration Log) omitting Minimality, Local Rigidity, and Novel Reach while providing Framework, Execution Evidence, Trusted Computing Base, Global Limits, Falsification Protocol, Fail-Closed Diagnosis, and Iteration Log.
| - **Rules out:** Requiring Minimality, Local Rigidity, or Novel Reach on FORMAL_PROOF PARTIAL or FAILED reports.
| - **Still allows:** Accepting fail-closed partial or failed formal-proof diagnoses without those three sections.
| - **Freedom O5 leaves:** Owner-confirmed Fork 2 answer (2026-12-08).
| 
| ### refuses EARLY_STOP on VERIFIED report, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses a VERIFIED report that declares EARLY_STOP.
| - **Rules out:** Combining STATUS: VERIFIED with EARLY_STOP.
| - **Still allows:** Refusing with earlyStopOnVerified or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### refuses premature FORMAL_PROOF exit without 3 repair rounds or EARLY_STOP, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true → @Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses an executed non-VERIFIED FORMAL_PROOF report with fewer than 3 repair rounds and no EARLY_STOP.
| - **Rules out:** Quitting a formal-proof verification early without exhausting 3 repair rounds or declaring PROVED_IMPOSSIBLE/EXTERNAL_BLOCKER.
| - **Still allows:** Refusing with prematureFormalProofExit or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### requires Iteration Log whenever repair rounds > 0 or status != VERIFIED, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), Or (@GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (@Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified) → Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.iterationLog) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses any report with repairRoundsUsed > 0 or status != VERIFIED that omits ## Iteration Log.
| - **Rules out:** Omitting the repair trajectory log after repairs or on PARTIAL/FAILED outcomes.
| - **Still allows:** Refusing with missingRequiredSection .iterationLog or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### refuses VERIFIED report with case-variant none tooling, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses a VERIFIED report whose tooling equals "none" under case-folding.
| - **Rules out:** Bypassing the VERIFIED non-none tooling check via "None" or "NONE".
| - **Still allows:** Refusing with verifiedWithNoneTooling or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Fixes refusal on every case variant of none tooling when status is verified.
| 
| ### requires Code Premise Checks, Minimality, and Novel Reach on EMPIRICAL reports, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.empirical → Or (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.codePremiseChecks)) (Or (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.minimality)) (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.novelReach))) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses any EMPIRICAL report missing Code Premise Checks, Minimality, or Novel Reach.
| - **Rules out:** Accepting EMPIRICAL reports (including PARTIAL or FAILED) that omit Code Premise Checks, Minimality, or Novel Reach.
| - **Still allows:** Refusing with missingRequiredSection or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Fixes refusal on EMPIRICAL reports missing any of those three sections.
| 
| ## Definitions the record's meaning reaches
| 
| These are not statements of the record: each is a declaration that a statement above depends on, or that says what it is for a subject to meet the record and for a consequence to hold of it as shown, with everything those depend on in turn. Each is printed in full: its type, a definition's value, or for a definition by structural or well-founded recursion the equation that determines it, and an inductive type's constructors, which for a structure are its fields; a theorem's proof and an opaque constant's value are not, since no term that uses them depends on more than their types. Their plain words are those of the statements that use them.
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### HardToVary.Report
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Report.mk
| 
| ```lean
| ∀ (header : HardToVary.Header), ∀ (sections : List.{0} HardToVary.Section), HardToVary.Report
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Section
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Section.mk
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), ∀ (body : String), HardToVary.Section
| ```
| 
| ### HardToVary.SectionKind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.SectionKind.framework
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.executionEvidence
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.codePremiseChecks
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.minimality
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.localRigidity
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.novelReach
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.trustedComputingBase
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.globalLimits
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.falsificationProtocol
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.failClosedDiagnosis
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.iterationLog
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| ### HardToVary.ValidationError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.ValidationError.obligationsOutOfRange
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.repairRoundsOutOfRange
| 
| ```lean
| ∀ (rounds : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithoutExecution
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithNoneTooling
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedIncompleteObligations
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.nonVerifiedFullObligations
| 
| ```lean
| ∀ (status : HardToVary.Status), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.earlyStopOnVerified
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.prematureFormalProofExit
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.duplicateSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.emptySectionBody
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.missingRequiredSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| ### HardToVarySpecification.Records.ValidateReportFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report → Except.{0, 0} HardToVary.ValidationError Unit
| ```
| 
| ### HardToVarySpecification.Records.ValidReport
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (r : HardToVary.Report), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (r : HardToVary.Report) => And (@LE.le.{0} Nat instLENat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (And (@LE.le.{0} Nat instLENat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (And (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling (HardToVary.Report.header r))) (And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → @Eq.{1} String (HardToVary.Header.tooling (HardToVary.Report.header r)) "none") (And (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true) (And (Not (HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))) (@Eq.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))))) (And (Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.failed) → @LT.lt.{0} Nat instLTNat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (And (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason)) (And (And (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof) (And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true) (@Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified)) → Or (@Eq.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (@Eq.{1} Bool (@Option.isSome.{0} HardToVary.EarlyStopReason (HardToVary.Header.earlyStop (HardToVary.Report.header r))) Bool.true)) (And (@List.Nodup.{0} HardToVary.SectionKind (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r))) (And (∀ (s : HardToVary.Section), @Membership.mem.{0, 0} HardToVary.Section (List.{0} HardToVary.Section) (@List.instMembership.{0} HardToVary.Section) (HardToVary.Report.sections r) s → HardToVarySpecification.Records.HasNonWhitespace (HardToVary.Section.body s)) (∀ (k : HardToVary.SectionKind), HardToVarySpecification.Records.RequiredSection (HardToVary.Report.header r) k → @Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r)) k))))))))))
| ```
| 
| ### HardToVary.Header.obligationsDischarged
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 5, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVary.Report.header
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), HardToVary.Header
| ```
| 
| ### HardToVary.Header.repairRoundsUsed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 6, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVarySpecification.Records.ValidToolingString
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => And (@Ne.{1} String s "") (And (∀ (c : Char), @Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c → And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127))))) (And (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.head?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true)) (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.getLast?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true))))
| ```
| 
| ### HardToVary.Header.tooling
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 4, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), String
| ```
| 
| ### HardToVary.Header.executed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 3, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Bool
| ```
| 
| ### HardToVary.Header.status
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Status
| ```
| 
| ### HardToVarySpecification.Records.IsNoneTooling
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @Eq.{1} (List.{0} Char) (@List.map.{0, 0} Char Char Char.toLower (String.toList s)) (@List.cons.{0} Char (Char.ofNat (nat_lit 110)) (@List.cons.{0} Char (Char.ofNat (nat_lit 111)) (@List.cons.{0} Char (Char.ofNat (nat_lit 110)) (@List.cons.{0} Char (Char.ofNat (nat_lit 101)) (@List.nil.{0} Char)))))
| ```
| 
| ### HardToVary.Header.earlyStop
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 7, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Option.{0} HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Header.mode
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Mode
| ```
| 
| ### HardToVary.Section.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), HardToVary.SectionKind
| ```
| 
| ### HardToVary.Report.sections
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), List.{0} HardToVary.Section
| ```
| 
| ### HardToVarySpecification.Records.HasNonWhitespace
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @Exists.{1} Char (fun (c : Char) => And (@Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c) (And (@Eq.{1} Bool (Char.isWhitespace c) Bool.false) (And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127)))))))
| ```
| 
| ### HardToVary.Section.body
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), String
| ```
| 
| ### HardToVarySpecification.Records.RequiredSection
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (h : HardToVary.Header), HardToVary.SectionKind → Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (h : HardToVary.Header) => fun (x : HardToVary.SectionKind) => HardToVarySpecification.Records.RequiredSection.match_1.{1} (fun (x_1 : HardToVary.SectionKind) => Prop) x (fun («_» : Unit) => True) (fun («_» : Unit) => Or (@Eq.{1} Bool (HardToVary.Header.executed h) Bool.true) (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified)) (fun («_» : Unit) => @Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical)) (fun («_» : Unit) => @Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical)) (fun («_» : Unit) => True) (fun («_» : Unit) => True) (fun («_» : Unit) => True) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.failed)) (fun («_» : Unit) => Or (@GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed h) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (@Ne.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified))
| ```
| 
| ### HardToVarySpecification.Records.RequiredSection.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : HardToVary.SectionKind → Sort u_1), ∀ (x : HardToVary.SectionKind), ∀ (h_1 : ∀ («_» : Unit), motive HardToVary.SectionKind.framework), ∀ (h_2 : ∀ («_» : Unit), motive HardToVary.SectionKind.executionEvidence), ∀ (h_3 : ∀ («_» : Unit), motive HardToVary.SectionKind.codePremiseChecks), ∀ (h_4 : ∀ («_» : Unit), motive HardToVary.SectionKind.minimality), ∀ (h_5 : ∀ («_» : Unit), motive HardToVary.SectionKind.localRigidity), ∀ (h_6 : ∀ («_» : Unit), motive HardToVary.SectionKind.novelReach), ∀ (h_7 : ∀ («_» : Unit), motive HardToVary.SectionKind.trustedComputingBase), ∀ (h_8 : ∀ («_» : Unit), motive HardToVary.SectionKind.globalLimits), ∀ (h_9 : ∀ («_» : Unit), motive HardToVary.SectionKind.falsificationProtocol), ∀ (h_10 : ∀ («_» : Unit), motive HardToVary.SectionKind.failClosedDiagnosis), ∀ (h_11 : ∀ («_» : Unit), motive HardToVary.SectionKind.iterationLog), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : HardToVary.SectionKind → Sort u_1) => fun (x : HardToVary.SectionKind) => fun (h_1 : ∀ («_» : Unit), motive HardToVary.SectionKind.framework) => fun (h_2 : ∀ («_» : Unit), motive HardToVary.SectionKind.executionEvidence) => fun (h_3 : ∀ («_» : Unit), motive HardToVary.SectionKind.codePremiseChecks) => fun (h_4 : ∀ («_» : Unit), motive HardToVary.SectionKind.minimality) => fun (h_5 : ∀ («_» : Unit), motive HardToVary.SectionKind.localRigidity) => fun (h_6 : ∀ («_» : Unit), motive HardToVary.SectionKind.novelReach) => fun (h_7 : ∀ («_» : Unit), motive HardToVary.SectionKind.trustedComputingBase) => fun (h_8 : ∀ («_» : Unit), motive HardToVary.SectionKind.globalLimits) => fun (h_9 : ∀ («_» : Unit), motive HardToVary.SectionKind.falsificationProtocol) => fun (h_10 : ∀ («_» : Unit), motive HardToVary.SectionKind.failClosedDiagnosis) => fun (h_11 : ∀ («_» : Unit), motive HardToVary.SectionKind.iterationLog) => @HardToVary.SectionKind.casesOn.{u_1} (fun (x_1 : HardToVary.SectionKind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit) (h_3 Unit.unit) (h_4 Unit.unit) (h_5 Unit.unit) (h_6 Unit.unit) (h_7 Unit.unit) (h_8 Unit.unit) (h_9 Unit.unit) (h_10 Unit.unit) (h_11 Unit.unit)
| ```
| 
| ### HardToVary.SectionKind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : HardToVary.SectionKind), Sort u}, ∀ (t : HardToVary.SectionKind), ∀ (framework : motive HardToVary.SectionKind.framework), ∀ (executionEvidence : motive HardToVary.SectionKind.executionEvidence), ∀ (codePremiseChecks : motive HardToVary.SectionKind.codePremiseChecks), ∀ (minimality : motive HardToVary.SectionKind.minimality), ∀ (localRigidity : motive HardToVary.SectionKind.localRigidity), ∀ (novelReach : motive HardToVary.SectionKind.novelReach), ∀ (trustedComputingBase : motive HardToVary.SectionKind.trustedComputingBase), ∀ (globalLimits : motive HardToVary.SectionKind.globalLimits), ∀ (falsificationProtocol : motive HardToVary.SectionKind.falsificationProtocol), ∀ (failClosedDiagnosis : motive HardToVary.SectionKind.failClosedDiagnosis), ∀ (iterationLog : motive HardToVary.SectionKind.iterationLog), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : HardToVary.SectionKind), Sort u} => fun (t : HardToVary.SectionKind) => fun (framework : motive HardToVary.SectionKind.framework) => fun (executionEvidence : motive HardToVary.SectionKind.executionEvidence) => fun (codePremiseChecks : motive HardToVary.SectionKind.codePremiseChecks) => fun (minimality : motive HardToVary.SectionKind.minimality) => fun (localRigidity : motive HardToVary.SectionKind.localRigidity) => fun (novelReach : motive HardToVary.SectionKind.novelReach) => fun (trustedComputingBase : motive HardToVary.SectionKind.trustedComputingBase) => fun (globalLimits : motive HardToVary.SectionKind.globalLimits) => fun (falsificationProtocol : motive HardToVary.SectionKind.falsificationProtocol) => fun (failClosedDiagnosis : motive HardToVary.SectionKind.failClosedDiagnosis) => fun (iterationLog : motive HardToVary.SectionKind.iterationLog) => @HardToVary.SectionKind.rec.{u} motive framework executionEvidence codePremiseChecks minimality localRigidity novelReach trustedComputingBase globalLimits falsificationProtocol failClosedDiagnosis iterationLog t
| ```
| 
| ### HardToVarySpecification.Records.ValidationRefusal
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (r : HardToVary.Report), HardToVary.ValidationError → Prop
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVarySpecification.Records.ValidationRefusal.obligationsOutOfRange
| 
| ```lean
| ∀ {r : HardToVary.Report}, @GT.gt.{0} Nat instLTNat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.obligationsOutOfRange (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.repairRoundsOutOfRange
| 
| ```lean
| ∀ {r : HardToVary.Report}, @GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.repairRoundsOutOfRange (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.invalidTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, Not (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling (HardToVary.Report.header r))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.invalidTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.unexecutedNonNoneTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → @Ne.{1} String (HardToVary.Header.tooling (HardToVary.Report.header r)) "none" → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.unexecutedNonNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedWithoutExecution
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.verifiedWithoutExecution
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedWithNoneTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.verifiedWithNoneTooling
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedIncompleteObligations
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.verifiedIncompleteObligations (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.nonVerifiedFullObligations
| 
| ```lean
| ∀ {r : HardToVary.Report}, Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.failed) → @Eq.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.nonVerifiedFullObligations (HardToVary.Header.status (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.earlyStopOnVerified
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.earlyStopOnVerified
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.prematureFormalProofExit
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true → @Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.prematureFormalProofExit
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.duplicateSection
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {k : HardToVary.SectionKind}, @GE.ge.{0} Nat instLENat (@List.count.{0} HardToVary.SectionKind (@instBEqOfDecidableEq.{0} HardToVary.SectionKind HardToVary.instDecidableEqSectionKind) k (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r))) (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.duplicateSection k)
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.emptySectionBody
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {s : HardToVary.Section}, @Membership.mem.{0, 0} HardToVary.Section (List.{0} HardToVary.Section) (@List.instMembership.{0} HardToVary.Section) (HardToVary.Report.sections r) s → Not (HardToVarySpecification.Records.HasNonWhitespace (HardToVary.Section.body s)) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.emptySectionBody (HardToVary.Section.kind s))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.missingRequiredSection
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {k : HardToVary.SectionKind}, HardToVarySpecification.Records.RequiredSection (HardToVary.Report.header r) k → Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r)) k) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.missingRequiredSection k)
| ```
| 
| ### HardToVary.instDecidableEqSectionKind
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| DecidableEq.{1} HardToVary.SectionKind
| ```
| 
| Its value:
| 
| ```lean
| fun (x : HardToVary.SectionKind) => fun (y : HardToVary.SectionKind) => @dite.{1} (Decidable (@Eq.{1} HardToVary.SectionKind x y)) (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) (instDecidableEqNat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) (fun (h : @Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) => @Decidable.isTrue (@Eq.{1} HardToVary.SectionKind x y) (HardToVary.instDecidableEqSectionKind._proof_1 x y h)) (fun (h : Not (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y))) => @Decidable.isFalse (@Eq.{1} HardToVary.SectionKind x y) (fun (x_1 : @Eq.{1} HardToVary.SectionKind x y) => HardToVary.instDecidableEqSectionKind._proof_2 x y h x_1))
| ```
| 
| ### HardToVary.SectionKind.ctorIdx
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.SectionKind → Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (x : HardToVary.SectionKind) => @HardToVary.SectionKind.casesOn.{1} (fun (x_1 : HardToVary.SectionKind) => Nat) x (nat_lit 0) (nat_lit 1) (nat_lit 2) (nat_lit 3) (nat_lit 4) (nat_lit 5) (nat_lit 6) (nat_lit 7) (nat_lit 8) (nat_lit 9) (nat_lit 10)
| ```
| 
| ### HardToVary.instDecidableEqSectionKind._proof_1
| 
| A theorem, whose proof is not printed: any two proofs of a proposition are equal by definitional proof irrelevance, so a term that uses it depends on nothing but its statement. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (x : HardToVary.SectionKind), ∀ (y : HardToVary.SectionKind), @Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y) → @Eq.{1} HardToVary.SectionKind x y
| ```
| 
| ### HardToVary.instDecidableEqSectionKind._proof_2
| 
| A theorem, whose proof is not printed: any two proofs of a proposition are equal by definitional proof irrelevance, so a term that uses it depends on nothing but its statement. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (x : HardToVary.SectionKind), ∀ (y : HardToVary.SectionKind), Not (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) → @Eq.{1} HardToVary.SectionKind x y → False
| ```
| 
| ### HardToVarySpecification.Comparison.formalProofPartialNoObligSectionsReport
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.Report
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report.mk (HardToVary.Header.mk HardToVary.Status.partial_ HardToVary.Mode.formalProof Bool.true "Lean 4.36.0" (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) (@Option.none.{0} HardToVary.EarlyStopReason)) (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.framework "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.executionEvidence "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.trustedComputingBase "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.globalLimits "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.falsificationProtocol "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.failClosedDiagnosis "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.iterationLog "ok") (@List.nil.{0} HardToVary.Section))))))))
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.HoldsOf
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (c : LeanIntent.Consequence.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (c : LeanIntent.Consequence.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Consequence.HoldsOf.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => Prop) (@LeanIntent.Consequence.kind.{u} W c) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W c w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W c w)))
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.HoldsOf.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_1 : LeanIntent.Consequence.Kind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit)
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
consequence refuses premature FORMAL_PROOF exit without 3 repair rounds or EARLY_STOP
shown as entailment
predicate 722
| # A consequence's predicate
| 
| Printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened.
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true → @Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| ## Definitions the predicate reaches
| 
| Each is printed in full, as in the rendering of a record, with what an answer to it asks of every later revision (`LeanIntent.Answer.KeptBy`).
| 
| ### HardToVarySpecification.Records.ValidateReportFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report → Except.{0, 0} HardToVary.ValidationError Unit
| ```
| 
| ### HardToVary.Report
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Report.mk
| 
| ```lean
| ∀ (header : HardToVary.Header), ∀ (sections : List.{0} HardToVary.Section), HardToVary.Report
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Section
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Section.mk
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), ∀ (body : String), HardToVary.Section
| ```
| 
| ### HardToVary.SectionKind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.SectionKind.framework
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.executionEvidence
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.codePremiseChecks
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.minimality
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.localRigidity
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.novelReach
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.trustedComputingBase
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.globalLimits
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.falsificationProtocol
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.failClosedDiagnosis
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.iterationLog
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| ### HardToVary.ValidationError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.ValidationError.obligationsOutOfRange
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.repairRoundsOutOfRange
| 
| ```lean
| ∀ (rounds : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithoutExecution
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithNoneTooling
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedIncompleteObligations
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.nonVerifiedFullObligations
| 
| ```lean
| ∀ (status : HardToVary.Status), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.earlyStopOnVerified
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.prematureFormalProofExit
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.duplicateSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.emptySectionBody
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.missingRequiredSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| ### HardToVary.Header.mode
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Mode
| ```
| 
| ### HardToVary.Report.header
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), HardToVary.Header
| ```
| 
| ### HardToVary.Header.executed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 3, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Bool
| ```
| 
| ### HardToVary.Header.status
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Status
| ```
| 
| ### HardToVary.Header.repairRoundsUsed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 6, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVary.Header.earlyStop
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 7, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Option.{0} HardToVary.EarlyStopReason
| ```
| 
| ### LeanIntent.Answer.KeptBy
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (a : LeanIntent.Answer.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (a : LeanIntent.Answer.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Answer.KeptBy.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => fun (x_1 : LeanIntent.Verdict) => Prop) (@LeanIntent.Consequence.kind.{u} W (@LeanIntent.Answer.consequence.{u} W a)) (@LeanIntent.Answer.verdict.{u} W a) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (Not (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w)))) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w))) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → Not (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w))
| ```
| 
| ### LeanIntent.Answer
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Answer.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (consequence : LeanIntent.Consequence.{u} W), ∀ (verdict : LeanIntent.Verdict), LeanIntent.Answer.{u} W
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Verdict
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Verdict.confirmed
| 
| ```lean
| LeanIntent.Verdict
| ```
| 
| #### LeanIntent.Verdict.declined
| 
| ```lean
| LeanIntent.Verdict
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.Answer.KeptBy.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → LeanIntent.Verdict → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (x_1 : LeanIntent.Verdict), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.confirmed), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.declined), ∀ (h_3 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.confirmed), ∀ (h_4 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.declined), motive x x_1
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → LeanIntent.Verdict → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (x_1 : LeanIntent.Verdict) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.confirmed) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.declined) => fun (h_3 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.confirmed) => fun (h_4 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.declined) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_2 : LeanIntent.Consequence.Kind) => motive x_2 x_1) x (@LeanIntent.Verdict.casesOn.{u_1} (fun (x_2 : LeanIntent.Verdict) => motive LeanIntent.Consequence.Kind.entailment x_2) x_1 (h_1 Unit.unit) (h_2 Unit.unit)) (@LeanIntent.Verdict.casesOn.{u_1} (fun (x_2 : LeanIntent.Verdict) => motive LeanIntent.Consequence.Kind.possibility x_2) x_1 (h_3 Unit.unit) (h_4 Unit.unit))
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Verdict.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Verdict), Sort u}, ∀ (t : LeanIntent.Verdict), ∀ (confirmed : motive LeanIntent.Verdict.confirmed), ∀ (declined : motive LeanIntent.Verdict.declined), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Verdict), Sort u} => fun (t : LeanIntent.Verdict) => fun (confirmed : motive LeanIntent.Verdict.confirmed) => fun (declined : motive LeanIntent.Verdict.declined) => @LeanIntent.Verdict.rec.{u} motive confirmed declined t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Answer.consequence
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 1, counted after the parameters in the type of LeanIntent.Answer's constructor, of its argument number 2, a value of LeanIntent.Answer. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Answer.{u} W), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Answer.verdict
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Answer's constructor, of its argument number 2, a value of LeanIntent.Answer. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Answer.{u} W), LeanIntent.Verdict
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
verdict confirmed
"###

def answer_amend_iterationLog : String :=
r###"lean-intent statement 1
kind answer
project hard-to-vary
id answer-amend-iterationLog
date 2026-12-08
words 1
| Owner approved folding bounded-iteration anti-quitting (EARLY_STOP, Iteration Log, earlyStopOnVerified, prematureFormalProofExit) into v0.1.0 (2026-12-08 09:35 PST)
by rbeauchamp
as owner
record HardToVarySpecification.Records.validateReportRecord
revision 1067
| # The intent record HardToVarySpecification.Records.validateReportRecord
| 
| Each statement is printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened. The plain words after it are written by a model and are trusted, not proved.
| 
| ## Shape
| 
| ### The subject
| 
| ```lean
| LeanIntent.Shape.function.{0} HardToVary.Report (fun (a : HardToVary.Report) => Except.{0, 0} HardToVary.ValidationError Unit)
| ```
| 
| - **Requires:** validateReport is a total pure function from Report to Except ValidationError Unit.
| - **Rules out:** Subjects with side effects, partiality, or another signature.
| - **Still allows:** Any total pure function of type Report -> Except ValidationError Unit.
| - **Freedom O5 leaves:** Fixes only the pure function signature.
| 
| ## Domain hypotheses
| 
| None.
| 
| ## Properties
| 
| ### ok_valid_report
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit) → HardToVarySpecification.Records.ValidReport r
| ```
| 
| - **Requires:** For every report accepted with Except.ok (), ok_valid_report requires ValidReport r: obligationsDischarged <= 5, repairRoundsUsed <= 3, ValidToolingString tooling, executed = false -> tooling = "none", status = verified -> executed = true ∧ ¬ IsNoneTooling tooling ∧ obligationsDischarged = 5 ∧ earlyStop = none, status = partial_ ∨ failed -> obligationsDischarged < 5, FORMAL_PROOF ∧ executed = true ∧ status ≠ verified -> repairRoundsUsed = 3 ∨ earlyStop.isSome, section kinds are duplicate-free, every section body has non-whitespace content, and every RequiredSection r.header k (including Iteration Log when repairRoundsUsed > 0 ∨ status ≠ verified) appears in r.sections.
| - **Rules out:** Accepting out-of-range counts, malformed tooling (including C0/DEL control characters), unexecuted non-none tooling, VERIFIED with executed=false or any case variant of "none" tooling or <5 obligations or EARLY_STOP, PARTIAL/FAILED with 5 obligations, premature FORMAL_PROOF exits with <3 repair rounds and no EARLY_STOP, duplicate or blank/control-only sections, or missing required sections.
| - **Still allows:** Accepting every report satisfying ValidReport r, including FORMAL_PROOF PARTIAL/FAILED reports without Minimality, Local Rigidity, or Novel Reach sections once repair rounds are exhausted or EARLY_STOP is declared.
| - **Freedom O5 leaves:** Fixes acceptance uniquely on every report.
| 
| ### refusal_sound
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), ∀ (err : HardToVary.ValidationError), @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.error.{0, 0} HardToVary.ValidationError Unit err) → HardToVarySpecification.Records.ValidationRefusal r err
| ```
| 
| - **Requires:** For every report and returned ValidationError, refusal_sound requires ValidationRefusal r err to witness an actual validation violation matching the error constructor.
| - **Rules out:** Refusing a valid report or returning a ValidationError whose violation does not hold of r.
| - **Still allows:** Any deterministic error choice when an invalid report violates multiple rules simultaneously.
| - **Freedom O5 leaves:** When multiple ValidationRefusal causes hold on the same invalid report, any matching ValidationError constructor is permitted (ValidationFreedom).
| 
| ## Vocabulary
| 
| ### ValidReport, a predicate over `HardToVary.Report`
| 
| ```lean
| HardToVarySpecification.Records.ValidReport
| ```
| 
| - **Requires:** ValidReport holds of r iff all header bounds, tooling and status/execution/obligation/anti-quitting invariants, section uniqueness and non-blankness, and RequiredSection coverage (including Iteration Log) hold of r.
| - **Rules out:** Reports violating any header, anti-quitting, or section invariant.
| - **Still allows:** Every compliant FORMAL_PROOF or EMPIRICAL report.
| - **Freedom O5 leaves:** Predicate defining exact report compliance.
| 
| ### ValidationRefusal, a predicate over `Prod.{0, 0} HardToVary.Report HardToVary.ValidationError`
| 
| ```lean
| fun (p : Prod.{0, 0} HardToVary.Report HardToVary.ValidationError) => HardToVarySpecification.Records.ValidationRefusal (@Prod.fst.{0, 0} HardToVary.Report HardToVary.ValidationError p) (@Prod.snd.{0, 0} HardToVary.Report HardToVary.ValidationError p)
| ```
| 
| - **Requires:** ValidationRefusal holds of (r, err) iff err is one of the thirteen closed ValidationError constructors and its corresponding invariant violation holds of r.
| - **Rules out:** Fabricated or mismatched validation errors.
| - **Still allows:** Any matching error constructor among violations present in r.
| - **Freedom O5 leaves:** Predicate defining grounded validation diagnostics.
| 
| ## Consequences
| 
| ### accepts FORMAL_PROOF PARTIAL report without Minimality, Local Rigidity, or Novel Reach, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => @Eq.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f HardToVarySpecification.Comparison.formalProofPartialNoObligSectionsReport) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord accepts a FORMAL_PROOF PARTIAL report (with 3/3 repair rounds and Iteration Log) omitting Minimality, Local Rigidity, and Novel Reach while providing Framework, Execution Evidence, Trusted Computing Base, Global Limits, Falsification Protocol, Fail-Closed Diagnosis, and Iteration Log.
| - **Rules out:** Requiring Minimality, Local Rigidity, or Novel Reach on FORMAL_PROOF PARTIAL or FAILED reports.
| - **Still allows:** Accepting fail-closed partial or failed formal-proof diagnoses without those three sections.
| - **Freedom O5 leaves:** Owner-confirmed Fork 2 answer (2026-12-08).
| 
| ### refuses EARLY_STOP on VERIFIED report, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses a VERIFIED report that declares EARLY_STOP.
| - **Rules out:** Combining STATUS: VERIFIED with EARLY_STOP.
| - **Still allows:** Refusing with earlyStopOnVerified or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### refuses premature FORMAL_PROOF exit without 3 repair rounds or EARLY_STOP, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true → @Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses an executed non-VERIFIED FORMAL_PROOF report with fewer than 3 repair rounds and no EARLY_STOP.
| - **Rules out:** Quitting a formal-proof verification early without exhausting 3 repair rounds or declaring PROVED_IMPOSSIBLE/EXTERNAL_BLOCKER.
| - **Still allows:** Refusing with prematureFormalProofExit or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### requires Iteration Log whenever repair rounds > 0 or status != VERIFIED, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), Or (@GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (@Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified) → Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.iterationLog) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses any report with repairRoundsUsed > 0 or status != VERIFIED that omits ## Iteration Log.
| - **Rules out:** Omitting the repair trajectory log after repairs or on PARTIAL/FAILED outcomes.
| - **Still allows:** Refusing with missingRequiredSection .iterationLog or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Owner-confirmed v0.1.0 bounded-iteration amendment (2026-12-08).
| 
| ### refuses VERIFIED report with case-variant none tooling, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses a VERIFIED report whose tooling equals "none" under case-folding.
| - **Rules out:** Bypassing the VERIFIED non-none tooling check via "None" or "NONE".
| - **Still allows:** Refusing with verifiedWithNoneTooling or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Fixes refusal on every case variant of none tooling when status is verified.
| 
| ### requires Code Premise Checks, Minimality, and Novel Reach on EMPIRICAL reports, an entailment: every subject that meets the record satisfies it
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.empirical → Or (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.codePremiseChecks)) (Or (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.minimality)) (Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.novelReach))) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| - **Requires:** Any subject meeting validateReportRecord refuses any EMPIRICAL report missing Code Premise Checks, Minimality, or Novel Reach.
| - **Rules out:** Accepting EMPIRICAL reports (including PARTIAL or FAILED) that omit Code Premise Checks, Minimality, or Novel Reach.
| - **Still allows:** Refusing with missingRequiredSection or another holding ValidationRefusal.
| - **Freedom O5 leaves:** Fixes refusal on EMPIRICAL reports missing any of those three sections.
| 
| ## Definitions the record's meaning reaches
| 
| These are not statements of the record: each is a declaration that a statement above depends on, or that says what it is for a subject to meet the record and for a consequence to hold of it as shown, with everything those depend on in turn. Each is printed in full: its type, a definition's value, or for a definition by structural or well-founded recursion the equation that determines it, and an inductive type's constructors, which for a structure are its fields; a theorem's proof and an opaque constant's value are not, since no term that uses them depends on more than their types. Their plain words are those of the statements that use them.
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### HardToVary.Report
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Report.mk
| 
| ```lean
| ∀ (header : HardToVary.Header), ∀ (sections : List.{0} HardToVary.Section), HardToVary.Report
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Section
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Section.mk
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), ∀ (body : String), HardToVary.Section
| ```
| 
| ### HardToVary.SectionKind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.SectionKind.framework
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.executionEvidence
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.codePremiseChecks
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.minimality
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.localRigidity
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.novelReach
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.trustedComputingBase
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.globalLimits
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.falsificationProtocol
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.failClosedDiagnosis
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.iterationLog
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| ### HardToVary.ValidationError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.ValidationError.obligationsOutOfRange
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.repairRoundsOutOfRange
| 
| ```lean
| ∀ (rounds : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithoutExecution
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithNoneTooling
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedIncompleteObligations
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.nonVerifiedFullObligations
| 
| ```lean
| ∀ (status : HardToVary.Status), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.earlyStopOnVerified
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.prematureFormalProofExit
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.duplicateSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.emptySectionBody
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.missingRequiredSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| ### HardToVarySpecification.Records.ValidateReportFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report → Except.{0, 0} HardToVary.ValidationError Unit
| ```
| 
| ### HardToVarySpecification.Records.ValidReport
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (r : HardToVary.Report), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (r : HardToVary.Report) => And (@LE.le.{0} Nat instLENat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (And (@LE.le.{0} Nat instLENat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (And (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling (HardToVary.Report.header r))) (And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → @Eq.{1} String (HardToVary.Header.tooling (HardToVary.Report.header r)) "none") (And (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true) (And (Not (HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))) (@Eq.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))))) (And (Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.failed) → @LT.lt.{0} Nat instLTNat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5)))) (And (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason)) (And (And (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof) (And (@Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true) (@Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified)) → Or (@Eq.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3)))) (@Eq.{1} Bool (@Option.isSome.{0} HardToVary.EarlyStopReason (HardToVary.Header.earlyStop (HardToVary.Report.header r))) Bool.true)) (And (@List.Nodup.{0} HardToVary.SectionKind (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r))) (And (∀ (s : HardToVary.Section), @Membership.mem.{0, 0} HardToVary.Section (List.{0} HardToVary.Section) (@List.instMembership.{0} HardToVary.Section) (HardToVary.Report.sections r) s → HardToVarySpecification.Records.HasNonWhitespace (HardToVary.Section.body s)) (∀ (k : HardToVary.SectionKind), HardToVarySpecification.Records.RequiredSection (HardToVary.Report.header r) k → @Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r)) k))))))))))
| ```
| 
| ### HardToVary.Header.obligationsDischarged
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 5, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVary.Report.header
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), HardToVary.Header
| ```
| 
| ### HardToVary.Header.repairRoundsUsed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 6, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVarySpecification.Records.ValidToolingString
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => And (@Ne.{1} String s "") (And (∀ (c : Char), @Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c → And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127))))) (And (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.head?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true)) (@Ne.{1} (Option.{0} Bool) (@Option.map.{0, 0} Char Bool Char.isWhitespace (@List.getLast?.{0} Char (String.toList s))) (@Option.some.{0} Bool Bool.true))))
| ```
| 
| ### HardToVary.Header.tooling
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 4, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), String
| ```
| 
| ### HardToVary.Header.executed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 3, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Bool
| ```
| 
| ### HardToVary.Header.status
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Status
| ```
| 
| ### HardToVarySpecification.Records.IsNoneTooling
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @Eq.{1} (List.{0} Char) (@List.map.{0, 0} Char Char Char.toLower (String.toList s)) (@List.cons.{0} Char (Char.ofNat (nat_lit 110)) (@List.cons.{0} Char (Char.ofNat (nat_lit 111)) (@List.cons.{0} Char (Char.ofNat (nat_lit 110)) (@List.cons.{0} Char (Char.ofNat (nat_lit 101)) (@List.nil.{0} Char)))))
| ```
| 
| ### HardToVary.Header.earlyStop
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 7, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Option.{0} HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Header.mode
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Mode
| ```
| 
| ### HardToVary.Section.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), HardToVary.SectionKind
| ```
| 
| ### HardToVary.Report.sections
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), List.{0} HardToVary.Section
| ```
| 
| ### HardToVarySpecification.Records.HasNonWhitespace
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (s : String), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (s : String) => @Exists.{1} Char (fun (c : Char) => And (@Membership.mem.{0, 0} Char (List.{0} Char) (@List.instMembership.{0} Char) (String.toList s) c) (And (@Eq.{1} Bool (Char.isWhitespace c) Bool.false) (And (@LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 32) (instOfNatNat (nat_lit 32))) (Char.toNat c)) (@Ne.{1} Nat (Char.toNat c) (@OfNat.ofNat.{0} Nat (nat_lit 127) (instOfNatNat (nat_lit 127)))))))
| ```
| 
| ### HardToVary.Section.body
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), String
| ```
| 
| ### HardToVarySpecification.Records.RequiredSection
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (h : HardToVary.Header), HardToVary.SectionKind → Prop
| ```
| 
| Its value:
| 
| ```lean
| fun (h : HardToVary.Header) => fun (x : HardToVary.SectionKind) => HardToVarySpecification.Records.RequiredSection.match_1.{1} (fun (x_1 : HardToVary.SectionKind) => Prop) x (fun («_» : Unit) => True) (fun («_» : Unit) => Or (@Eq.{1} Bool (HardToVary.Header.executed h) Bool.true) (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified)) (fun («_» : Unit) => @Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical)) (fun («_» : Unit) => @Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified) (@Eq.{1} HardToVary.Mode (HardToVary.Header.mode h) HardToVary.Mode.empirical)) (fun («_» : Unit) => True) (fun («_» : Unit) => True) (fun («_» : Unit) => True) (fun («_» : Unit) => Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.failed)) (fun («_» : Unit) => Or (@GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed h) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (@Ne.{1} HardToVary.Status (HardToVary.Header.status h) HardToVary.Status.verified))
| ```
| 
| ### HardToVarySpecification.Records.RequiredSection.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : HardToVary.SectionKind → Sort u_1), ∀ (x : HardToVary.SectionKind), ∀ (h_1 : ∀ («_» : Unit), motive HardToVary.SectionKind.framework), ∀ (h_2 : ∀ («_» : Unit), motive HardToVary.SectionKind.executionEvidence), ∀ (h_3 : ∀ («_» : Unit), motive HardToVary.SectionKind.codePremiseChecks), ∀ (h_4 : ∀ («_» : Unit), motive HardToVary.SectionKind.minimality), ∀ (h_5 : ∀ («_» : Unit), motive HardToVary.SectionKind.localRigidity), ∀ (h_6 : ∀ («_» : Unit), motive HardToVary.SectionKind.novelReach), ∀ (h_7 : ∀ («_» : Unit), motive HardToVary.SectionKind.trustedComputingBase), ∀ (h_8 : ∀ («_» : Unit), motive HardToVary.SectionKind.globalLimits), ∀ (h_9 : ∀ («_» : Unit), motive HardToVary.SectionKind.falsificationProtocol), ∀ (h_10 : ∀ («_» : Unit), motive HardToVary.SectionKind.failClosedDiagnosis), ∀ (h_11 : ∀ («_» : Unit), motive HardToVary.SectionKind.iterationLog), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : HardToVary.SectionKind → Sort u_1) => fun (x : HardToVary.SectionKind) => fun (h_1 : ∀ («_» : Unit), motive HardToVary.SectionKind.framework) => fun (h_2 : ∀ («_» : Unit), motive HardToVary.SectionKind.executionEvidence) => fun (h_3 : ∀ («_» : Unit), motive HardToVary.SectionKind.codePremiseChecks) => fun (h_4 : ∀ («_» : Unit), motive HardToVary.SectionKind.minimality) => fun (h_5 : ∀ («_» : Unit), motive HardToVary.SectionKind.localRigidity) => fun (h_6 : ∀ («_» : Unit), motive HardToVary.SectionKind.novelReach) => fun (h_7 : ∀ («_» : Unit), motive HardToVary.SectionKind.trustedComputingBase) => fun (h_8 : ∀ («_» : Unit), motive HardToVary.SectionKind.globalLimits) => fun (h_9 : ∀ («_» : Unit), motive HardToVary.SectionKind.falsificationProtocol) => fun (h_10 : ∀ («_» : Unit), motive HardToVary.SectionKind.failClosedDiagnosis) => fun (h_11 : ∀ («_» : Unit), motive HardToVary.SectionKind.iterationLog) => @HardToVary.SectionKind.casesOn.{u_1} (fun (x_1 : HardToVary.SectionKind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit) (h_3 Unit.unit) (h_4 Unit.unit) (h_5 Unit.unit) (h_6 Unit.unit) (h_7 Unit.unit) (h_8 Unit.unit) (h_9 Unit.unit) (h_10 Unit.unit) (h_11 Unit.unit)
| ```
| 
| ### HardToVary.SectionKind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : HardToVary.SectionKind), Sort u}, ∀ (t : HardToVary.SectionKind), ∀ (framework : motive HardToVary.SectionKind.framework), ∀ (executionEvidence : motive HardToVary.SectionKind.executionEvidence), ∀ (codePremiseChecks : motive HardToVary.SectionKind.codePremiseChecks), ∀ (minimality : motive HardToVary.SectionKind.minimality), ∀ (localRigidity : motive HardToVary.SectionKind.localRigidity), ∀ (novelReach : motive HardToVary.SectionKind.novelReach), ∀ (trustedComputingBase : motive HardToVary.SectionKind.trustedComputingBase), ∀ (globalLimits : motive HardToVary.SectionKind.globalLimits), ∀ (falsificationProtocol : motive HardToVary.SectionKind.falsificationProtocol), ∀ (failClosedDiagnosis : motive HardToVary.SectionKind.failClosedDiagnosis), ∀ (iterationLog : motive HardToVary.SectionKind.iterationLog), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : HardToVary.SectionKind), Sort u} => fun (t : HardToVary.SectionKind) => fun (framework : motive HardToVary.SectionKind.framework) => fun (executionEvidence : motive HardToVary.SectionKind.executionEvidence) => fun (codePremiseChecks : motive HardToVary.SectionKind.codePremiseChecks) => fun (minimality : motive HardToVary.SectionKind.minimality) => fun (localRigidity : motive HardToVary.SectionKind.localRigidity) => fun (novelReach : motive HardToVary.SectionKind.novelReach) => fun (trustedComputingBase : motive HardToVary.SectionKind.trustedComputingBase) => fun (globalLimits : motive HardToVary.SectionKind.globalLimits) => fun (falsificationProtocol : motive HardToVary.SectionKind.falsificationProtocol) => fun (failClosedDiagnosis : motive HardToVary.SectionKind.failClosedDiagnosis) => fun (iterationLog : motive HardToVary.SectionKind.iterationLog) => @HardToVary.SectionKind.rec.{u} motive framework executionEvidence codePremiseChecks minimality localRigidity novelReach trustedComputingBase globalLimits falsificationProtocol failClosedDiagnosis iterationLog t
| ```
| 
| ### HardToVarySpecification.Records.ValidationRefusal
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (r : HardToVary.Report), HardToVary.ValidationError → Prop
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVarySpecification.Records.ValidationRefusal.obligationsOutOfRange
| 
| ```lean
| ∀ {r : HardToVary.Report}, @GT.gt.{0} Nat instLTNat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.obligationsOutOfRange (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.repairRoundsOutOfRange
| 
| ```lean
| ∀ {r : HardToVary.Report}, @GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.repairRoundsOutOfRange (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.invalidTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, Not (HardToVarySpecification.Records.ValidToolingString (HardToVary.Header.tooling (HardToVary.Report.header r))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.invalidTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.unexecutedNonNoneTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → @Ne.{1} String (HardToVary.Header.tooling (HardToVary.Report.header r)) "none" → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.unexecutedNonNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedWithoutExecution
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.false → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.verifiedWithoutExecution
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedWithNoneTooling
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → HardToVarySpecification.Records.IsNoneTooling (HardToVary.Header.tooling (HardToVary.Report.header r)) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.verifiedWithNoneTooling
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.verifiedIncompleteObligations
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.verifiedIncompleteObligations (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.nonVerifiedFullObligations
| 
| ```lean
| ∀ {r : HardToVary.Report}, Or (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.partial_) (@Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.failed) → @Eq.{1} Nat (HardToVary.Header.obligationsDischarged (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 5) (instOfNatNat (nat_lit 5))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.nonVerifiedFullObligations (HardToVary.Header.status (HardToVary.Report.header r)))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.earlyStopOnVerified
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.earlyStopOnVerified
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.prematureFormalProofExit
| 
| ```lean
| ∀ {r : HardToVary.Report}, @Eq.{1} HardToVary.Mode (HardToVary.Header.mode (HardToVary.Report.header r)) HardToVary.Mode.formalProof → @Eq.{1} Bool (HardToVary.Header.executed (HardToVary.Report.header r)) Bool.true → @Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified → @Ne.{1} Nat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) → @Eq.{1} (Option.{0} HardToVary.EarlyStopReason) (HardToVary.Header.earlyStop (HardToVary.Report.header r)) (@Option.none.{0} HardToVary.EarlyStopReason) → HardToVarySpecification.Records.ValidationRefusal r HardToVary.ValidationError.prematureFormalProofExit
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.duplicateSection
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {k : HardToVary.SectionKind}, @GE.ge.{0} Nat instLENat (@List.count.{0} HardToVary.SectionKind (@instBEqOfDecidableEq.{0} HardToVary.SectionKind HardToVary.instDecidableEqSectionKind) k (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r))) (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.duplicateSection k)
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.emptySectionBody
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {s : HardToVary.Section}, @Membership.mem.{0, 0} HardToVary.Section (List.{0} HardToVary.Section) (@List.instMembership.{0} HardToVary.Section) (HardToVary.Report.sections r) s → Not (HardToVarySpecification.Records.HasNonWhitespace (HardToVary.Section.body s)) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.emptySectionBody (HardToVary.Section.kind s))
| ```
| 
| #### HardToVarySpecification.Records.ValidationRefusal.missingRequiredSection
| 
| ```lean
| ∀ {r : HardToVary.Report}, ∀ {k : HardToVary.SectionKind}, HardToVarySpecification.Records.RequiredSection (HardToVary.Report.header r) k → Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind (fun (x : HardToVary.Section) => HardToVary.Section.kind x) (HardToVary.Report.sections r)) k) → HardToVarySpecification.Records.ValidationRefusal r (HardToVary.ValidationError.missingRequiredSection k)
| ```
| 
| ### HardToVary.instDecidableEqSectionKind
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| DecidableEq.{1} HardToVary.SectionKind
| ```
| 
| Its value:
| 
| ```lean
| fun (x : HardToVary.SectionKind) => fun (y : HardToVary.SectionKind) => @dite.{1} (Decidable (@Eq.{1} HardToVary.SectionKind x y)) (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) (instDecidableEqNat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) (fun (h : @Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) => @Decidable.isTrue (@Eq.{1} HardToVary.SectionKind x y) (HardToVary.instDecidableEqSectionKind._proof_1 x y h)) (fun (h : Not (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y))) => @Decidable.isFalse (@Eq.{1} HardToVary.SectionKind x y) (fun (x_1 : @Eq.{1} HardToVary.SectionKind x y) => HardToVary.instDecidableEqSectionKind._proof_2 x y h x_1))
| ```
| 
| ### HardToVary.SectionKind.ctorIdx
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.SectionKind → Nat
| ```
| 
| Its value:
| 
| ```lean
| fun (x : HardToVary.SectionKind) => @HardToVary.SectionKind.casesOn.{1} (fun (x_1 : HardToVary.SectionKind) => Nat) x (nat_lit 0) (nat_lit 1) (nat_lit 2) (nat_lit 3) (nat_lit 4) (nat_lit 5) (nat_lit 6) (nat_lit 7) (nat_lit 8) (nat_lit 9) (nat_lit 10)
| ```
| 
| ### HardToVary.instDecidableEqSectionKind._proof_1
| 
| A theorem, whose proof is not printed: any two proofs of a proposition are equal by definitional proof irrelevance, so a term that uses it depends on nothing but its statement. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (x : HardToVary.SectionKind), ∀ (y : HardToVary.SectionKind), @Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y) → @Eq.{1} HardToVary.SectionKind x y
| ```
| 
| ### HardToVary.instDecidableEqSectionKind._proof_2
| 
| A theorem, whose proof is not printed: any two proofs of a proposition are equal by definitional proof irrelevance, so a term that uses it depends on nothing but its statement. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (x : HardToVary.SectionKind), ∀ (y : HardToVary.SectionKind), Not (@Eq.{1} Nat (HardToVary.SectionKind.ctorIdx x) (HardToVary.SectionKind.ctorIdx y)) → @Eq.{1} HardToVary.SectionKind x y → False
| ```
| 
| ### HardToVarySpecification.Comparison.formalProofPartialNoObligSectionsReport
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| HardToVary.Report
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report.mk (HardToVary.Header.mk HardToVary.Status.partial_ HardToVary.Mode.formalProof Bool.true "Lean 4.36.0" (@OfNat.ofNat.{0} Nat (nat_lit 2) (instOfNatNat (nat_lit 2))) (@OfNat.ofNat.{0} Nat (nat_lit 3) (instOfNatNat (nat_lit 3))) (@Option.none.{0} HardToVary.EarlyStopReason)) (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.framework "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.executionEvidence "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.trustedComputingBase "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.globalLimits "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.falsificationProtocol "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.failClosedDiagnosis "ok") (@List.cons.{0} HardToVary.Section (HardToVary.Section.mk HardToVary.SectionKind.iterationLog "ok") (@List.nil.{0} HardToVary.Section))))))))
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.HoldsOf
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (c : LeanIntent.Consequence.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (c : LeanIntent.Consequence.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Consequence.HoldsOf.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => Prop) (@LeanIntent.Consequence.kind.{u} W c) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W c w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W c w)))
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.HoldsOf.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility), motive x
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_1 : LeanIntent.Consequence.Kind) => motive x_1) x (h_1 Unit.unit) (h_2 Unit.unit)
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
consequence requires Iteration Log whenever repair rounds > 0 or status != VERIFIED
shown as entailment
predicate 714
| # A consequence's predicate
| 
| Printed exactly: as Lean syntax that Lean elaborates back to the term its kernel checks, binder names and metadata aside, from the root namespace with nothing opened.
| 
| ```lean
| fun (f : HardToVarySpecification.Records.ValidateReportFn) => ∀ (r : HardToVary.Report), Or (@GT.gt.{0} Nat instLTNat (HardToVary.Header.repairRoundsUsed (HardToVary.Report.header r)) (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))) (@Ne.{1} HardToVary.Status (HardToVary.Header.status (HardToVary.Report.header r)) HardToVary.Status.verified) → Not (@Membership.mem.{0, 0} HardToVary.SectionKind (List.{0} HardToVary.SectionKind) (@List.instMembership.{0} HardToVary.SectionKind) (@List.map.{0, 0} HardToVary.Section HardToVary.SectionKind HardToVary.Section.kind (HardToVary.Report.sections r)) HardToVary.SectionKind.iterationLog) → @Ne.{1} (Except.{0, 0} HardToVary.ValidationError Unit) (f r) (@Except.ok.{0, 0} HardToVary.ValidationError Unit Unit.unit)
| ```
| 
| ## Definitions the predicate reaches
| 
| Each is printed in full, as in the rendering of a record, with what an answer to it asks of every later revision (`LeanIntent.Answer.KeptBy`).
| 
| ### HardToVarySpecification.Records.ValidateReportFn
| 
| A definition. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Its value:
| 
| ```lean
| HardToVary.Report → Except.{0, 0} HardToVary.ValidationError Unit
| ```
| 
| ### HardToVary.Report
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Report.mk
| 
| ```lean
| ∀ (header : HardToVary.Header), ∀ (sections : List.{0} HardToVary.Section), HardToVary.Report
| ```
| 
| ### HardToVary.Header
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Header.mk
| 
| ```lean
| ∀ (status : HardToVary.Status), ∀ (mode : HardToVary.Mode), ∀ (executed : Bool), ∀ (tooling : String), ∀ (obligationsDischarged : Nat), ∀ (repairRoundsUsed : Nat), ∀ (earlyStop : Option.{0} HardToVary.EarlyStopReason), HardToVary.Header
| ```
| 
| ### HardToVary.Status
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Status.verified
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.partial_
| 
| ```lean
| HardToVary.Status
| ```
| 
| #### HardToVary.Status.failed
| 
| ```lean
| HardToVary.Status
| ```
| 
| ### HardToVary.Mode
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Mode.formalProof
| 
| ```lean
| HardToVary.Mode
| ```
| 
| #### HardToVary.Mode.empirical
| 
| ```lean
| HardToVary.Mode
| ```
| 
| ### HardToVary.EarlyStopReason
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.EarlyStopReason.provedImpossible
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| #### HardToVary.EarlyStopReason.externalBlocker
| 
| ```lean
| HardToVary.EarlyStopReason
| ```
| 
| ### HardToVary.Section
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.Section.mk
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), ∀ (body : String), HardToVary.Section
| ```
| 
| ### HardToVary.SectionKind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.SectionKind.framework
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.executionEvidence
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.codePremiseChecks
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.minimality
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.localRigidity
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.novelReach
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.trustedComputingBase
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.globalLimits
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.falsificationProtocol
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.failClosedDiagnosis
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| #### HardToVary.SectionKind.iterationLog
| 
| ```lean
| HardToVary.SectionKind
| ```
| 
| ### HardToVary.ValidationError
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### HardToVary.ValidationError.obligationsOutOfRange
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.repairRoundsOutOfRange
| 
| ```lean
| ∀ (rounds : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.invalidTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.unexecutedNonNoneTooling
| 
| ```lean
| ∀ (value : String), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithoutExecution
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedWithNoneTooling
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.verifiedIncompleteObligations
| 
| ```lean
| ∀ (count : Nat), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.nonVerifiedFullObligations
| 
| ```lean
| ∀ (status : HardToVary.Status), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.earlyStopOnVerified
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.prematureFormalProofExit
| 
| ```lean
| HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.duplicateSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.emptySectionBody
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| #### HardToVary.ValidationError.missingRequiredSection
| 
| ```lean
| ∀ (kind : HardToVary.SectionKind), HardToVary.ValidationError
| ```
| 
| ### HardToVary.Header.repairRoundsUsed
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 6, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), Nat
| ```
| 
| ### HardToVary.Report.header
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), HardToVary.Header
| ```
| 
| ### HardToVary.Header.status
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Header's constructor, of its argument number 1, a value of HardToVary.Header. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Header), HardToVary.Status
| ```
| 
| ### HardToVary.Section.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 1, counted after the parameters in the type of HardToVary.Section's constructor, of its argument number 1, a value of HardToVary.Section. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Section), HardToVary.SectionKind
| ```
| 
| ### HardToVary.Report.sections
| 
| A function that reads a field of a structure: its value is `fun` over its first 1 arguments and returns field number 2, counted after the parameters in the type of HardToVary.Report's constructor, of its argument number 1, a value of HardToVary.Report. It has no universe parameter. Its type:
| 
| ```lean
| ∀ (self : HardToVary.Report), List.{0} HardToVary.Section
| ```
| 
| ### LeanIntent.Answer.KeptBy
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (a : LeanIntent.Answer.{u} W), ∀ (r : LeanIntent.IntentRecord.{u} W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (a : LeanIntent.Answer.{u} W) => fun (r : LeanIntent.IntentRecord.{u} W) => LeanIntent.Answer.KeptBy.match_1.{1} (fun (x : LeanIntent.Consequence.Kind) => fun (x_1 : LeanIntent.Verdict) => Prop) (@LeanIntent.Consequence.kind.{u} W (@LeanIntent.Answer.consequence.{u} W a)) (@LeanIntent.Answer.verdict.{u} W a) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → @LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (Not (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w)))) (fun («_» : Unit) => @LeanIntent.HasInstance.{u + 1} W (fun (w : W) => And (@LeanIntent.IntentRecord.Meets.{u} W r w) (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w))) (fun («_» : Unit) => ∀ (w : W), @LeanIntent.IntentRecord.Meets.{u} W r w → Not (@LeanIntent.Consequence.holds.{u} W (@LeanIntent.Answer.consequence.{u} W a) w))
| ```
| 
| ### LeanIntent.Answer
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Answer.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (consequence : LeanIntent.Consequence.{u} W), ∀ (verdict : LeanIntent.Verdict), LeanIntent.Answer.{u} W
| ```
| 
| ### LeanIntent.Consequence
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (kind : LeanIntent.Consequence.Kind), ∀ (holds : W → Prop), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Consequence.Kind
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Consequence.Kind.entailment
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| #### LeanIntent.Consequence.Kind.possibility
| 
| ```lean
| LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Verdict
| 
| An inductive type. It has no universe parameter. Its type:
| 
| ```lean
| Type
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Verdict.confirmed
| 
| ```lean
| LeanIntent.Verdict
| ```
| 
| #### LeanIntent.Verdict.declined
| 
| ```lean
| LeanIntent.Verdict
| ```
| 
| ### LeanIntent.IntentRecord
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.IntentRecord.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (shape : LeanIntent.Shape.{u} W), ∀ (dom : List.{u} (LeanIntent.Clause.{u} W)), ∀ (props : List.{u} (LeanIntent.Clause.{u} W)), ∀ (vocab : List.{u + 1} LeanIntent.Pred.{u}), LeanIntent.IntentRecord.{u} W
| ```
| 
| ### LeanIntent.Shape
| 
| An inductive type. It has the universe parameter u. Its type:
| 
| ```lean
| Type u → Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 1 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Shape.value
| 
| ```lean
| ∀ (W : Type u), LeanIntent.Shape.{u} W
| ```
| 
| #### LeanIntent.Shape.function
| 
| ```lean
| ∀ (A : Type u), ∀ (B : A → Type u), LeanIntent.Shape.{u} (∀ (x : A), B x)
| ```
| 
| #### LeanIntent.Shape.step
| 
| ```lean
| ∀ (S : Type u), LeanIntent.Shape.{u} (S → S)
| ```
| 
| #### LeanIntent.Shape.stepOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), LeanIntent.Shape.{u} (S → I → S)
| ```
| 
| #### LeanIntent.Shape.action
| 
| ```lean
| ∀ (S : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.actionOn
| 
| ```lean
| ∀ (S : Type u), ∀ (I : Type u), ∀ (O : Type u), LeanIntent.Shape.{u} (S → I → Prod.{u, u} O S)
| ```
| 
| #### LeanIntent.Shape.bundle
| 
| ```lean
| ∀ {W : Type u}, ∀ {D : Type u}, ∀ (data : W → D), ∀ (first : LeanIntent.Member.{u} W), ∀ (rest : List.{u + 1} (LeanIntent.Member.{u} W)), LeanIntent.Shape.{u} W
| ```
| 
| ### LeanIntent.Member
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Member.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (In : Type u), ∀ (Out : Type u), ∀ (get : W → In → Out), LeanIntent.Member.{u} W
| ```
| 
| ### LeanIntent.Clause
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ (W : Type u), Type u
| ```
| 
| Of the arguments its type takes, the first 1 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Clause.mk
| 
| ```lean
| ∀ {W : Type u}, ∀ (name : String), ∀ (holds : W → Prop), LeanIntent.Clause.{u} W
| ```
| 
| ### LeanIntent.Pred
| 
| A structure: an inductive type with one constructor, whose arguments after its parameters are the structure's fields, in order. It has the universe parameter u. Its type:
| 
| ```lean
| Type (u + 1)
| ```
| 
| Of the arguments its type takes, the first 0 are parameters and the other 0 indices. Its recursor is the one Lean's kernel derives from this declaration. Its constructors, in order, each with its type:
| 
| #### LeanIntent.Pred.mk
| 
| ```lean
| ∀ (name : String), ∀ (Arg : Type u), ∀ (holds : Arg → Prop), LeanIntent.Pred.{u}
| ```
| 
| ### LeanIntent.Answer.KeptBy.match_1
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ (motive : LeanIntent.Consequence.Kind → LeanIntent.Verdict → Sort u_1), ∀ (x : LeanIntent.Consequence.Kind), ∀ (x_1 : LeanIntent.Verdict), ∀ (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.confirmed), ∀ (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.declined), ∀ (h_3 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.confirmed), ∀ (h_4 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.declined), motive x x_1
| ```
| 
| Its value:
| 
| ```lean
| fun (motive : LeanIntent.Consequence.Kind → LeanIntent.Verdict → Sort u_1) => fun (x : LeanIntent.Consequence.Kind) => fun (x_1 : LeanIntent.Verdict) => fun (h_1 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.confirmed) => fun (h_2 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.entailment LeanIntent.Verdict.declined) => fun (h_3 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.confirmed) => fun (h_4 : ∀ («_» : Unit), motive LeanIntent.Consequence.Kind.possibility LeanIntent.Verdict.declined) => @LeanIntent.Consequence.Kind.casesOn.{u_1} (fun (x_2 : LeanIntent.Consequence.Kind) => motive x_2 x_1) x (@LeanIntent.Verdict.casesOn.{u_1} (fun (x_2 : LeanIntent.Verdict) => motive LeanIntent.Consequence.Kind.entailment x_2) x_1 (h_1 Unit.unit) (h_2 Unit.unit)) (@LeanIntent.Verdict.casesOn.{u_1} (fun (x_2 : LeanIntent.Verdict) => motive LeanIntent.Consequence.Kind.possibility x_2) x_1 (h_3 Unit.unit) (h_4 Unit.unit))
| ```
| 
| ### LeanIntent.Consequence.Kind.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u}, ∀ (t : LeanIntent.Consequence.Kind), ∀ (entailment : motive LeanIntent.Consequence.Kind.entailment), ∀ (possibility : motive LeanIntent.Consequence.Kind.possibility), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Consequence.Kind), Sort u} => fun (t : LeanIntent.Consequence.Kind) => fun (entailment : motive LeanIntent.Consequence.Kind.entailment) => fun (possibility : motive LeanIntent.Consequence.Kind.possibility) => @LeanIntent.Consequence.Kind.rec.{u} motive entailment possibility t
| ```
| 
| ### LeanIntent.Verdict.casesOn
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {motive : ∀ (t : LeanIntent.Verdict), Sort u}, ∀ (t : LeanIntent.Verdict), ∀ (confirmed : motive LeanIntent.Verdict.confirmed), ∀ (declined : motive LeanIntent.Verdict.declined), motive t
| ```
| 
| Its value:
| 
| ```lean
| fun {motive : ∀ (t : LeanIntent.Verdict), Sort u} => fun (t : LeanIntent.Verdict) => fun (confirmed : motive LeanIntent.Verdict.confirmed) => fun (declined : motive LeanIntent.Verdict.declined) => @LeanIntent.Verdict.rec.{u} motive confirmed declined t
| ```
| 
| ### LeanIntent.Consequence.kind
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), LeanIntent.Consequence.Kind
| ```
| 
| ### LeanIntent.Answer.consequence
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 1, counted after the parameters in the type of LeanIntent.Answer's constructor, of its argument number 2, a value of LeanIntent.Answer. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Answer.{u} W), LeanIntent.Consequence.{u} W
| ```
| 
| ### LeanIntent.Answer.verdict
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Answer's constructor, of its argument number 2, a value of LeanIntent.Answer. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Answer.{u} W), LeanIntent.Verdict
| ```
| 
| ### LeanIntent.IntentRecord.Meets
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => And (@LeanIntent.IntentRecord.Dom.{u} W r w) (@LeanIntent.IntentRecord.Props.{u} W r w)
| ```
| 
| ### LeanIntent.IntentRecord.Dom
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (d : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.dom.{u} W r) d → @LeanIntent.Clause.holds.{u} W d w
| ```
| 
| ### LeanIntent.IntentRecord.dom
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Clause.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 2, counted after the parameters in the type of LeanIntent.Clause's constructor, of its argument number 2, a value of LeanIntent.Clause. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Clause.{u} W), W → Prop
| ```
| 
| ### LeanIntent.IntentRecord.Props
| 
| A definition. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (r : LeanIntent.IntentRecord.{u} W), ∀ (w : W), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {W : Type u} => fun (r : LeanIntent.IntentRecord.{u} W) => fun (w : W) => ∀ (p : LeanIntent.Clause.{u} W), @Membership.mem.{u, u} (LeanIntent.Clause.{u} W) (List.{u} (LeanIntent.Clause.{u} W)) (@List.instMembership.{u} (LeanIntent.Clause.{u} W)) (@LeanIntent.IntentRecord.props.{u} W r) p → @LeanIntent.Clause.holds.{u} W p w
| ```
| 
| ### LeanIntent.IntentRecord.props
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.IntentRecord's constructor, of its argument number 2, a value of LeanIntent.IntentRecord. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.IntentRecord.{u} W), List.{u} (LeanIntent.Clause.{u} W)
| ```
| 
| ### LeanIntent.Consequence.holds
| 
| A function that reads a field of a structure: its value is `fun` over its first 2 arguments and returns field number 3, counted after the parameters in the type of LeanIntent.Consequence's constructor, of its argument number 2, a value of LeanIntent.Consequence. It has the universe parameter u. Its type:
| 
| ```lean
| ∀ {W : Type u}, ∀ (self : LeanIntent.Consequence.{u} W), W → Prop
| ```
| 
| ### LeanIntent.HasInstance
| 
| A definition. It has the universe parameter u_1. Its type:
| 
| ```lean
| ∀ {α : Sort u_1}, ∀ (P : α → Prop), Prop
| ```
| 
| Its value:
| 
| ```lean
| fun {α : Sort u_1} => fun (P : α → Prop) => @Exists.{u_1} α (fun (a : α) => P a)
| ```
| 
| ## Lean's own libraries
| 
| The declarations of Lean's own libraries (Init, Std, Lean and Lake) are not printed: they are those of Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, which made this text. A declaration is counted as Lean's own when Lean found the module that declares it in that release's library directory.
| 
verdict confirmed
"###

end HardToVarySpecification.OwnersLogEntries
