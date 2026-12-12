module

public import HardToVary.Types

@[expose] public section

namespace HardToVary.Header

open HardToVary

def stripTrailingCR (cs : List Char) : List Char :=
  match cs.reverse with
  | '\r' :: rest => rest.reverse
  | _ => cs

def splitLinesAux (acc : List Char) : List Char → List String
  | [] => [String.ofList (stripTrailingCR acc.reverse)]
  | '\n' :: rest =>
      String.ofList (stripTrailingCR acc.reverse) :: splitLinesAux [] rest
  | c :: rest => splitLinesAux (c :: acc) rest

def splitLines (s : String) : List String :=
  splitLinesAux [] s.toList

def splitColonSpaceAux (keyRev : List Char) : List Char → Option (String × String)
  | [] => none
  | ':' :: ' ' :: val =>
      if keyRev.isEmpty then none else some (String.ofList keyRev.reverse, String.ofList val)
  | ':' :: _ => none
  | c :: rest => splitColonSpaceAux (c :: keyRev) rest

def splitKeyValue (line : String) : Option (String × String) :=
  splitColonSpaceAux [] line.toList

def splitAtClosingFenceAux (revBody : List String) :
    List String → Option (List String × List String)
  | [] => none
  | line :: rest =>
      if line == "```" then
        some (revBody.reverse, rest)
      else
        splitAtClosingFenceAux (line :: revBody) rest

def requiredKeys : List String :=
  [ "STATUS"
  , "MODE"
  , "EXECUTED"
  , "TOOLING"
  , "OBLIGATIONS_DISCHARGED"
  , "REPAIR_ROUNDS_USED" ]

def allowedKeys : List String :=
  requiredKeys ++ ["EARLY_STOP"]

def parseStatusValue : String → Option Status
  | "VERIFIED" => some .verified
  | "PARTIAL" => some .partial_
  | "FAILED" => some .failed
  | _ => none

def parseModeValue : String → Option Mode
  | "FORMAL_PROOF" => some .formalProof
  | "EMPIRICAL" => some .empirical
  | _ => none

def parseExecutedValue : String → Option Bool
  | "true" => some true
  | "false" => some false
  | _ => none

def parseObligationsValue : String → Option Nat
  | "0/5" => some 0
  | "1/5" => some 1
  | "2/5" => some 2
  | "3/5" => some 3
  | "4/5" => some 4
  | "5/5" => some 5
  | _ => none

def parseRepairRoundsValue : String → Option Nat
  | "0/3" => some 0
  | "1/3" => some 1
  | "2/3" => some 2
  | "3/3" => some 3
  | _ => none

def parseEarlyStopValue : String → Option EarlyStopReason
  | "PROVED_IMPOSSIBLE" => some .provedImpossible
  | "EXTERNAL_BLOCKER" => some .externalBlocker
  | _ => none

def isControlChar (c : Char) : Bool :=
  c.toNat < 32 || c.toNat == 127

def isValidToolingString (s : String) : Bool :=
  let cs := s.toList
  match cs with
  | [] => false
  | first :: _ =>
      let noForbidden := cs.all (fun c => !isControlChar c)
      let lastOk := match cs.reverse with
        | last :: _ => !last.isWhitespace
        | [] => false
      noForbidden && !first.isWhitespace && lastOk

def parseBodyPairs : List String → Except HeaderError (List (String × String))
  | [] => .ok []
  | line :: rest =>
      match splitKeyValue line with
      | none => .error (.malformedLine line)
      | some kv =>
          match parseBodyPairs rest with
          | .error err => .error err
          | .ok kvs => .ok (kv :: kvs)

def checkAllowedKeys : List (String × String) → Except HeaderError Unit
  | [] => .ok ()
  | (k, _) :: rest =>
      if allowedKeys.contains k then
        checkAllowedKeys rest
      else
        .error (.unknownKey k)

def checkNoDuplicateKeys (allKeys : List String) : List String → Except HeaderError Unit
  | [] => .ok ()
  | k :: rest =>
      if allKeys.count k ≥ 2 then
        .error (.duplicateKey k)
      else
        checkNoDuplicateKeys allKeys rest

def lookupKey (kvs : List (String × String)) (k : String) : Option String :=
  (kvs.find? (fun kv => kv.1 == k)).map Prod.snd

@[noinline] def parseHeader (input : String) : Except HeaderError Header :=
  match splitLines input with
  | "```yaml" :: rest =>
      match splitAtClosingFenceAux [] rest with
      | none => .error .missingClosingFence
      | some (body, _) =>
          match parseBodyPairs body with
          | .error err => .error err
          | .ok kvs =>
              match checkAllowedKeys kvs with
              | .error err => .error err
              | .ok () =>
                  let keys := kvs.map Prod.fst
                  match checkNoDuplicateKeys keys keys with
                  | .error err => .error err
                  | .ok () =>
                      match lookupKey kvs "STATUS" with
                      | none => .error (.missingKey "STATUS")
                      | some statusStr =>
                          match lookupKey kvs "MODE" with
                          | none => .error (.missingKey "MODE")
                          | some modeStr =>
                              match lookupKey kvs "EXECUTED" with
                              | none => .error (.missingKey "EXECUTED")
                              | some execStr =>
                                  match lookupKey kvs "TOOLING" with
                                  | none => .error (.missingKey "TOOLING")
                                  | some toolingStr =>
                                      match lookupKey kvs "OBLIGATIONS_DISCHARGED" with
                                      | none => .error (.missingKey "OBLIGATIONS_DISCHARGED")
                                      | some obStr =>
                                          match lookupKey kvs "REPAIR_ROUNDS_USED" with
                                          | none => .error (.missingKey "REPAIR_ROUNDS_USED")
                                          | some repStr =>
                                              match parseStatusValue statusStr with
                                              | none => .error (.invalidStatus statusStr)
                                              | some st =>
                                                  match parseModeValue modeStr with
                                                  | none => .error (.invalidMode modeStr)
                                                  | some md =>
                                                      match parseExecutedValue execStr with
                                                      | none => .error (.invalidExecuted execStr)
                                                      | some ex =>
                                                          if !isValidToolingString toolingStr then
                                                            .error (.invalidTooling toolingStr)
                                                          else if ex == false && toolingStr != "none" then
                                                            .error (.unexecutedNonNoneTooling toolingStr)
                                                          else
                                                            match parseObligationsValue obStr with
                                                            | none => .error (.invalidObligationsDischarged obStr)
                                                            | some ob =>
                                                                match parseRepairRoundsValue repStr with
                                                                | none => .error (.invalidRepairRoundsUsed repStr)
                                                                | some rep =>
                                                                    match lookupKey kvs "EARLY_STOP" with
                                                                    | none =>
                                                                        .ok
                                                                          { status := st
                                                                            mode := md
                                                                            executed := ex
                                                                            tooling := toolingStr
                                                                            obligationsDischarged := ob
                                                                            repairRoundsUsed := rep
                                                                            earlyStop := none }
                                                                    | some esStr =>
                                                                        match parseEarlyStopValue esStr with
                                                                        | none => .error (.invalidEarlyStop esStr)
                                                                        | some es =>
                                                                            .ok
                                                                              { status := st
                                                                                mode := md
                                                                                executed := ex
                                                                                tooling := toolingStr
                                                                                obligationsDischarged := ob
                                                                                repairRoundsUsed := rep
                                                                                earlyStop := some es }
  | _ => .error .missingOpeningFence

end HardToVary.Header
