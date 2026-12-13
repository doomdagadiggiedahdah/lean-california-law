/-!
# Code of Civil Procedure § 405.20

Status: **passed**

## The law

Stats. 2004, Ch. 227, Sec. 10 (SB 1102, 2003-04 session). In force from 2004-08-16.

**P01** A party to an action who asserts a real property claim may record a notice of pendency of action in which that real property claim is alleged.

**P02** The notice may be recorded in the office of the recorder of each county in which all or part of the real property is situated.

**P03** The notice shall contain the names of all parties to the action and a description of the property affected by the action.
-/

/-!
## Points a checker marked as unclear or missing

- Being a party to the action (P01) is not a separate fact; the structure assumes the person recording is a party. A non-party who asserts a real property claim would still get a nonzero count.
-/

namespace CaliforniaLaw.CCP.S405_20

/-- Facts about a party wishing to record a notice of pendency of action. -/
structure Case where
  /-- The party asserts a real property claim in the action (P01). -/
  assertsRealPropertyClaim : Bool := false
  /-- Number of counties in which all or part of the real property is situated (P02). -/
  countiesWithProperty : Nat := 0
  /-- The notice names all parties to the action (P03). -/
  namesAllParties : Bool := false
  /-- The notice describes the property affected by the action (P03). -/
  describesProperty : Bool := false
  deriving DecidableEq, Repr

/-- Number of county recorders' offices in which the notice may be recorded (P01-P03). 0 if the party has no real property claim or the notice lacks required contents (all party names and property description). Does NOT cover signature or approval requirements of other sections. -/
-- "A party to an action who asserts a real property claim may record a notice of pendency of action"
-- "The notice may be recorded in the office of the recorder of each county in which all or part of the real property is situated."
-- "The notice shall contain the names of all parties to the action and a description of the property affected by the action."
def countiesWhereRecordable (c : Case) : Nat :=
  if c.assertsRealPropertyClaim && c.namesAllParties && c.describesProperty
  then c.countiesWithProperty else 0

#guard countiesWhereRecordable {} = 0
#guard countiesWhereRecordable { assertsRealPropertyClaim := true, countiesWithProperty := 2, namesAllParties := true, describesProperty := true } = 2
#guard countiesWhereRecordable { assertsRealPropertyClaim := true, countiesWithProperty := 1, namesAllParties := true, describesProperty := true } = 1
#guard countiesWhereRecordable { assertsRealPropertyClaim := true, countiesWithProperty := 0, namesAllParties := true, describesProperty := true } = 0
#guard countiesWhereRecordable { assertsRealPropertyClaim := false, countiesWithProperty := 2, namesAllParties := true, describesProperty := true } = 0
#guard countiesWhereRecordable { assertsRealPropertyClaim := true, countiesWithProperty := 2, namesAllParties := false, describesProperty := true } = 0
#guard countiesWhereRecordable { assertsRealPropertyClaim := true, countiesWithProperty := 2, namesAllParties := true, describesProperty := false } = 0
#guard countiesWhereRecordable { assertsRealPropertyClaim := true, countiesWithProperty := 3, namesAllParties := true, describesProperty := true } = 3

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, one county (P01 P02 P03): may record in each county where property is situated
#guard (countiesWhereRecordable {assertsRealPropertyClaim := true, countiesWithProperty := 1, namesAllParties := true, describesProperty := true} == 1)

-- all met, three counties (P01 P02 P03): each county in which all or part of property is situated
#guard (countiesWhereRecordable {assertsRealPropertyClaim := true, countiesWithProperty := 3, namesAllParties := true, describesProperty := true} == 3)

-- all met, two counties (P02): part of property in each of two counties
#guard (countiesWhereRecordable {assertsRealPropertyClaim := true, countiesWithProperty := 2, namesAllParties := true, describesProperty := true} == 2)

-- all met, 58 counties (P02): each county
#guard (countiesWhereRecordable {assertsRealPropertyClaim := true, countiesWithProperty := 58, namesAllParties := true, describesProperty := true} == 58)

-- all met, zero counties (P02): no county holds the property
#guard (countiesWhereRecordable {assertsRealPropertyClaim := true, countiesWithProperty := 0, namesAllParties := true, describesProperty := true} == 0)

-- no real property claim (P01): only a party asserting a real property claim may record
#guard (countiesWhereRecordable {assertsRealPropertyClaim := false, countiesWithProperty := 2, namesAllParties := true, describesProperty := true} == 0)

-- missing party names (P03): notice shall contain names of all parties
#guard (countiesWhereRecordable {assertsRealPropertyClaim := true, countiesWithProperty := 2, namesAllParties := false, describesProperty := true} == 0)

-- missing description (P03): notice shall contain description of property
#guard (countiesWhereRecordable {assertsRealPropertyClaim := true, countiesWithProperty := 2, namesAllParties := true, describesProperty := false} == 0)

-- missing both contents (P03): both contents required
#guard (countiesWhereRecordable {assertsRealPropertyClaim := true, countiesWithProperty := 4, namesAllParties := false, describesProperty := false} == 0)

-- no claim, contents missing (P01 P03): nothing met
#guard (countiesWhereRecordable {assertsRealPropertyClaim := false, countiesWithProperty := 1, namesAllParties := false, describesProperty := false} == 0)

-- defaults (P01): no claim
#guard (countiesWhereRecordable ({} : Case) == 0)

-- no claim, five counties, names only (P01 P03): no claim and no description
#guard (countiesWhereRecordable {assertsRealPropertyClaim := false, countiesWithProperty := 5, namesAllParties := true, describesProperty := false} == 0)

end CaliforniaLaw.CCP.S405_20
