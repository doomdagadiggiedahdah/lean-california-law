/-!
# Vehicle Code § 21221.5

Status: **passed**

## The law

Stats. 2000, Ch. 287, Sec. 25 (SB 1955, 1999-00 session). In force from 2001-01-01.

**P01** Notwithstanding Section 21221, it is unlawful for any person to operate a motorized scooter upon a highway while under the influence of an alcoholic beverage or any drug, or under the combined influence of an alcoholic beverage and any drug.

**P02** Any person arrested for a violation of this section may request to have a chemical test made of the person’s blood or breath for the purpose of determining the alcoholic or drug content of that person’s blood pursuant to subdivision (d) of Section 23612, and, if so requested, the arresting officer shall have the test performed.

**P03** A conviction of a violation of this section shall be punished by a fine of not more than two hundred fifty dollars ($250).
-/

/-!
## Choices made where the text is open

- P01: "Notwithstanding Section 21221" refers to another section; I did not model any interaction with it.
- P03: "not more than $250" is a cap only; the rule returns the cap (25000 cents), not an actual fine.
- P02: the test right depends on a valid arrest and on the cited Section 23612(d); neither is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P01 covers the combined influence of alcohol and a drug even where neither alone would be 'under the influence'; there is no separate field, so a user must set both alcohol and drug true to express it (the field doc says so). Answer is right if set that way.
- P03 sets only a maximum; there is no minimum, so any fine 0..$250 is allowed. The code returns only the maximum, which is consistent.
-/

namespace CaliforniaLaw.VEH.S21221_5

/-- Facts about a person operating a motorized scooter (VEH 21221.5). -/
structure Case where
  /-- P01: the person operates a motorized scooter. -/
  operatingMotorizedScooter : Bool := false
  /-- P01: the operation is upon a highway. -/
  onHighway : Bool := false
  /-- P01: the person is under the influence of an alcoholic beverage. -/
  underInfluenceOfAlcohol : Bool := false
  /-- P01: the person is under the influence of a drug. Both this and the alcohol field true covers the combined influence. -/
  underInfluenceOfDrug : Bool := false
  /-- P02: the person was arrested for a violation of this section. -/
  arrested : Bool := false
  /-- P02: the arrested person requested a chemical test of blood or breath. -/
  requestedChemicalTest : Bool := false
  /-- P03: the person was convicted of a violation of this section. -/
  convicted : Bool := false
  deriving DecidableEq, Repr

/-- Whether the conduct is unlawful under the section (P01). Does NOT cover punishment or testing. -/
/- P01: "it is unlawful for any person to operate a motorized scooter upon a highway while
   under the influence of an alcoholic beverage or any drug, or under the combined
   influence of an alcoholic beverage and any drug." -/
def isUnlawful (c : Case) : Bool :=
  c.operatingMotorizedScooter && c.onHighway &&
  (c.underInfluenceOfAlcohol || c.underInfluenceOfDrug)

/-- Whether the arresting officer must have the chemical test performed (P02): arrested and requested. Does NOT cover whether the arrest was valid. -/
/- P02: "Any person arrested for a violation of this section may request to have a chemical
   test made ... and, if so requested, the arresting officer shall have the test performed." -/
def officerMustTest (c : Case) : Bool :=
  c.arrested && c.requestedChemicalTest

/-- Maximum fine in cents on conviction (P03): 25000 if convicted of a violation, otherwise 0. Does NOT cover other penalties. -/
/- P03: "A conviction of a violation of this section shall be punished by a fine of not more
   than two hundred fifty dollars ($250)." -/
def maxFineCents (c : Case) : Nat :=
  if c.convicted then 25000 else 0

#guard isUnlawful { operatingMotorizedScooter := true, onHighway := true, underInfluenceOfAlcohol := true } == true
#guard isUnlawful { operatingMotorizedScooter := true, onHighway := true, underInfluenceOfDrug := true } == true
#guard isUnlawful { operatingMotorizedScooter := true, onHighway := true, underInfluenceOfAlcohol := true, underInfluenceOfDrug := true } == true
#guard isUnlawful { operatingMotorizedScooter := true, onHighway := true } == false
#guard isUnlawful { operatingMotorizedScooter := true, underInfluenceOfAlcohol := true } == false
#guard isUnlawful { onHighway := true, underInfluenceOfAlcohol := true } == false
#guard officerMustTest { arrested := true, requestedChemicalTest := true } == true
#guard officerMustTest { arrested := true } == false
#guard officerMustTest { requestedChemicalTest := true } == false
#guard maxFineCents { convicted := true } == 25000
#guard maxFineCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- scooter on highway, alcohol (P01): under influence of alcoholic beverage
#guard (isUnlawful {operatingMotorizedScooter := true, onHighway := true, underInfluenceOfAlcohol := true} == true)

-- scooter on highway, drug (P01): under influence of any drug
#guard (isUnlawful {operatingMotorizedScooter := true, onHighway := true, underInfluenceOfDrug := true} == true)

-- scooter on highway, combined (P01): combined influence
#guard (isUnlawful {operatingMotorizedScooter := true, onHighway := true, underInfluenceOfAlcohol := true, underInfluenceOfDrug := true} == true)

-- scooter on highway, sober (P01): no influence
#guard (isUnlawful {operatingMotorizedScooter := true, onHighway := true} == false)

-- not on highway (P01): must be upon a highway
#guard (isUnlawful {operatingMotorizedScooter := true, underInfluenceOfAlcohol := true, underInfluenceOfDrug := true} == false)

-- not operating scooter (P01): must operate a motorized scooter
#guard (isUnlawful {onHighway := true, underInfluenceOfAlcohol := true} == false)

-- defaults not unlawful (P01): nothing met
#guard (isUnlawful {} == false)

-- arrested and requested test (P02): officer shall have the test performed if requested
#guard (officerMustTest {arrested := true, requestedChemicalTest := true} == true)

-- arrested, no request (P02): duty only if requested
#guard (officerMustTest {arrested := true} == false)

-- request without arrest (P02): only persons arrested
#guard (officerMustTest {requestedChemicalTest := true} == false)

-- test duty with full violation facts (P01 P02): arrested and requested
#guard (officerMustTest {operatingMotorizedScooter := true, onHighway := true, underInfluenceOfDrug := true, arrested := true, requestedChemicalTest := true} == true)

-- convicted fine max (P03): not more than $250
#guard (maxFineCents {convicted := true} == 25000)

-- not convicted fine (P03): no conviction
#guard (maxFineCents {} == 0)

-- unlawful conduct but not convicted (P01 P03): punishment follows conviction
#guard (maxFineCents {operatingMotorizedScooter := true, onHighway := true, underInfluenceOfAlcohol := true, arrested := true} == 0)

-- convicted with all facts (P01 P03): $250 cap
#guard (maxFineCents {operatingMotorizedScooter := true, onHighway := true, underInfluenceOfAlcohol := true, arrested := true, requestedChemicalTest := true, convicted := true} == 25000)

end CaliforniaLaw.VEH.S21221_5
