/-!
# Civil Code § 1669.7

Status: **passed**

## The law

Stats. 1994, Ch. 869, Sec. 1 (SB 1999, 1993-94 session). In force from 1995-01-01.

**P01** A contract for the payment of money or other consideration in violation of Section 132.5 of the Penal Code is void as contrary to public policy.

**P02** The Attorney General or the district attorney of the county in which a violation of Section 132.5 of the Penal Code occurs may bring a civil action, or intervene in any civil action, to enjoin the enforcement of a contract that violates that section.
-/

namespace CaliforniaLaw.CIV.S1669_7

/-- Who would bring the civil action (P02). -/
inductive Plaintiff where
  /-- The Attorney General. -/
  | attorneyGeneral
  /-- The district attorney of the county in which the Penal Code 132.5 violation occurs. -/
  | districtAttorneyOfViolationCounty
  /-- A district attorney of any other county. -/
  | otherDistrictAttorney
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a contract possibly tied to Penal Code 132.5 (CIV 1669.7). -/
structure Case where
  /-- P01: there is a contract for the payment of money or other consideration that is in violation of Penal Code Section 132.5 (a question decided under that section). -/
  contractViolatesPenalCode1325 : Bool := false
  /-- P02: who would bring or intervene in the civil action. -/
  plaintiff : Plaintiff := Plaintiff.other
  deriving DecidableEq, Repr

/-- True if the contract is void as contrary to public policy (P01).
"A contract for the payment of money or other consideration in violation of Section 132.5 of the Penal Code is void as contrary to public policy." -/
def contractIsVoid (c : Case) : Bool := c.contractViolatesPenalCode1325

/-- True if the plaintiff may bring a civil action, or intervene in one, to enjoin enforcement of the contract (P02): the contract violates Penal Code 132.5 and the plaintiff is the Attorney General or the district attorney of the county where the violation occurs. Does NOT cover private parties' other remedies.
"The Attorney General or the district attorney of the county in which a violation of Section 132.5 of the Penal Code occurs may bring a civil action, or intervene in any civil action, to enjoin the enforcement of a contract that violates that section." -/
def mayEnjoinEnforcement (c : Case) : Bool :=
  c.contractViolatesPenalCode1325 &&
    (match c.plaintiff with
     | Plaintiff.attorneyGeneral => true
     | Plaintiff.districtAttorneyOfViolationCounty => true
     | _ => false)

#guard contractIsVoid { contractViolatesPenalCode1325 := true } = true
#guard contractIsVoid {} = false
#guard mayEnjoinEnforcement { contractViolatesPenalCode1325 := true, plaintiff := Plaintiff.attorneyGeneral } = true
#guard mayEnjoinEnforcement { contractViolatesPenalCode1325 := true, plaintiff := Plaintiff.districtAttorneyOfViolationCounty } = true
#guard mayEnjoinEnforcement { contractViolatesPenalCode1325 := true, plaintiff := Plaintiff.otherDistrictAttorney } = false
#guard mayEnjoinEnforcement { contractViolatesPenalCode1325 := true, plaintiff := Plaintiff.other } = false
#guard mayEnjoinEnforcement { contractViolatesPenalCode1325 := false, plaintiff := Plaintiff.attorneyGeneral } = false
#guard mayEnjoinEnforcement {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violating contract void (P01): void as contrary to public policy
#guard (contractIsVoid {contractViolatesPenalCode1325 := true} == true)

-- non-violating contract (P01): not in violation
#guard (contractIsVoid {contractViolatesPenalCode1325 := false} == false)

-- violating contract void regardless of plaintiff (P01): voidness does not depend on plaintiff
#guard (contractIsVoid {contractViolatesPenalCode1325 := true, plaintiff := Plaintiff.other} == true)

-- AG may enjoin (P02): Attorney General
#guard (mayEnjoinEnforcement {contractViolatesPenalCode1325 := true, plaintiff := Plaintiff.attorneyGeneral} == true)

-- DA of county may enjoin (P02): DA of county of violation
#guard (mayEnjoinEnforcement {contractViolatesPenalCode1325 := true, plaintiff := Plaintiff.districtAttorneyOfViolationCounty} == true)

-- other DA may not (P02): wrong county
#guard (mayEnjoinEnforcement {contractViolatesPenalCode1325 := true, plaintiff := Plaintiff.otherDistrictAttorney} == false)

-- other person may not (P02): not named
#guard (mayEnjoinEnforcement {contractViolatesPenalCode1325 := true, plaintiff := Plaintiff.other} == false)

-- AG, no violation (P02): contract must violate 132.5
#guard (mayEnjoinEnforcement {contractViolatesPenalCode1325 := false, plaintiff := Plaintiff.attorneyGeneral} == false)

-- county DA, no violation (P02): contract must violate 132.5
#guard (mayEnjoinEnforcement {contractViolatesPenalCode1325 := false, plaintiff := Plaintiff.districtAttorneyOfViolationCounty} == false)

-- default case (P01 P02): no violation, other plaintiff
#guard (mayEnjoinEnforcement {} == false)

-- other DA, no violation (P02): neither
#guard (mayEnjoinEnforcement {plaintiff := Plaintiff.otherDistrictAttorney} == false)

-- default not void (P01): no violation
#guard (contractIsVoid {} == false)

end CaliforniaLaw.CIV.S1669_7
