/-!
# Vehicle Code § 21200.5

Status: **passed**

## The law

Stats. 1999, Ch. 22, Sec. 17 (SB 24, 1999-00 session). In force from 1999-05-26.

**P01** Notwithstanding Section 21200, it is unlawful for any person to ride a bicycle upon a highway while under the influence of an alcoholic beverage or any drug, or under the combined influence of an alcoholic beverage and any drug.

**P02** Any person arrested for a violation of this section may request to have a chemical test made of the person’s blood, breath, or urine for the purpose of determining the alcoholic or drug content of that person’s blood pursuant to Section 23612, and, if so requested, the arresting officer shall have the test performed.

**P03** A conviction of a violation of this section shall be punished by a fine of not more than two hundred fifty dollars ($250).

**P04** Violations of this section are subject to Section 13202.5.
-/

/-!
## Choices made where the text is open

- P02: Must the officer test only when the arrest was for a real violation, or whenever the arrest was "for a violation"? I used the plain reading: the `arrested` fact alone, plus the request.
- P03: "not more than $250" is modelled as a maximum of 25000 cents for any conviction on or after the in-force date. Whether Section 13202.5 consequences or penalty assessments are added is outside this model.
- P01: "Notwithstanding Section 21200" is not modelled. Whether it changes who counts as a bicycle rider is left to Section 21200.
- `maxFineCents` when `convicted` is true but the riding facts don't make the riding unlawful (e.g. not on a bicycle, or no influence): the section doesn't say whether the conviction alone controls or whether the facts have to support it.
- `officerMustTest` when the arrest and request happen but the riding date is before 1999-05-26: it's unclear whether someone can be "arrested for a violation of this section" for riding before the section was in force.
-/

/-!
## Points a checker marked as unclear or missing

- maxFineCents returns 0 for a conviction when the ride date is before 1999-05-26. A real conviction under this section for riding before it took effect should not happen, so this is a fair modelling choice. maxFineCents also does not re-check isUnlawful. It trusts the conviction fact, which is also fair.
- 'Notwithstanding Section 21200' is not modelled. It only settles conflict with another section and does not change any answer computed here.
- P04 says violations are subject to Section 13202.5, but that section's text is not given and the code does not model it. Any consequence it imposes (for example, effects on driving privileges) cannot be expressed or computed here.
- P02 says 'arrested for a violation of this section'. The code does not distinguish this from an arrest under some other section, and relies on the meaning of the `arrested` field instead.
-/

namespace CaliforniaLaw.VEH.S21200_5

/-- A calendar date. -/
structure Date where
  /-- Four-digit year. -/
  year : Nat := 2000
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one person's bicycle-riding incident, for California Vehicle Code 21200.5.
Every field is observable or can be looked up. -/
structure Case where
  /-- P01: the person was riding a bicycle (not driving a motor vehicle). -/
  ridingBicycle : Bool := false
  /-- P01: the riding took place upon a highway. -/
  onHighway : Bool := false
  /-- P01: the date of the riding. The section is in force from 1999-05-26; riding before that
  date is not covered. -/
  rideDate : Date := { year := 2000, month := 1, day := 1 }
  /-- P01: the person was, while riding, under the influence of an alcoholic beverage by itself. -/
  underInfluenceAlcohol : Bool := false
  /-- P01: the person was, while riding, under the influence of a drug (any drug) by itself. -/
  underInfluenceDrug : Bool := false
  /-- P01: the person was, while riding, under the combined influence of an alcoholic beverage
  and a drug, even if neither alone would amount to being under the influence. Independent of
  the two fields above: set it true for combined impairment only; do not set the other two
  true unless that substance alone impaired the person. -/
  underCombinedInfluence : Bool := false
  /-- P02: the person was arrested for a violation of this section. -/
  arrested : Bool := false
  /-- P02: after arrest, the person requested a chemical test of blood, breath, or urine
  (to determine alcohol or drug content of the blood, per Section 23612). -/
  requestedChemicalTest : Bool := false
  /-- P03: the person was convicted of a violation of this section. -/
  convicted : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the ride date is on or after 1999-05-26, when the section is in force. -/
def inForce (c : Case) : Bool :=
  decide (c.rideDate.year > 1999) ||
  (c.rideDate.year == 1999 &&
    (decide (c.rideDate.month > 5) || (c.rideDate.month == 5 && decide (c.rideDate.day ≥ 26))))

/-- P01: whether riding is unlawful under this section: true when the person rode a bicycle upon a
highway, on or after 1999-05-26 (`rideDate`), while under the influence of alcohol, of a drug, or
of both combined (any of the three influence fields). Does NOT cover
arrest, conviction, penalty, or any other section (such as Section 21200). -/
-- P01: "it is unlawful for any person to ride a bicycle upon a highway while under the
-- influence of an alcoholic beverage or any drug, or under the combined influence of an
-- alcoholic beverage and any drug."
-- "Notwithstanding Section 21200" only removes a conflict with that section; not modelled.
def isUnlawful (c : Case) : Bool :=
  c.ridingBicycle && c.onHighway && inForce c &&
    (c.underInfluenceAlcohol || c.underInfluenceDrug || c.underCombinedInfluence)

/-- P02: whether the arresting officer is required to have a chemical test (blood, breath, or urine)
performed: true when the person was arrested for a violation of this section and requested the
test. Does NOT cover which test type, how it is done (Section 23612), or the test result. -/
-- P02: "Any person arrested for a violation of this section may request to have a chemical
-- test made ... and, if so requested, the arresting officer shall have the test performed."
-- Plain reading: the `arrested` fact already means arrested for a violation of this section,
-- so it is not re-checked against isUnlawful (an arrest need not end in a real violation).
def officerMustTest (c : Case) : Bool :=
  c.arrested && c.requestedChemicalTest

/-- P03: the maximum fine in cents (US dollars times 100) that may be imposed on this conviction;
0 if the person was not convicted of a violation of this section. The rule applies only to riding
on or after 1999-05-26 (`rideDate`); conviction date is deliberately not a fact. Does NOT include penalty
assessments, fees, or consequences under Section 13202.5 (P04), and is not a minimum fine. -/
-- P03: "A conviction of a violation of this section shall be punished by a fine of not more
-- than two hundred fifty dollars ($250)."
-- $250 = 25000 cents. Result 0 when not convicted or the ride was before the section applied.
def maxFineCents (c : Case) : Nat :=
  if c.convicted && inForce c then 25000 else 0

-- Tests
#guard isUnlawful { ridingBicycle := true, onHighway := true, underInfluenceAlcohol := true, rideDate := { year := 2010, month := 6, day := 1 } } == true
#guard isUnlawful { ridingBicycle := true, onHighway := true, underInfluenceDrug := true } == true
#guard isUnlawful { ridingBicycle := true, onHighway := true, underCombinedInfluence := true } == true
#guard isUnlawful { ridingBicycle := true, onHighway := true } == false
#guard isUnlawful { ridingBicycle := true, onHighway := false, underInfluenceAlcohol := true } == false
#guard isUnlawful { ridingBicycle := false, onHighway := true, underInfluenceAlcohol := true } == false
-- boundary: exactly on 1999-05-26, one day before, one day after
#guard isUnlawful { ridingBicycle := true, onHighway := true, underInfluenceAlcohol := true, rideDate := { year := 1999, month := 5, day := 26 } } == true
#guard isUnlawful { ridingBicycle := true, onHighway := true, underInfluenceAlcohol := true, rideDate := { year := 1999, month := 5, day := 25 } } == false
#guard isUnlawful { ridingBicycle := true, onHighway := true, underInfluenceAlcohol := true, rideDate := { year := 1999, month := 6, day := 1 } } == true
#guard officerMustTest { arrested := true, requestedChemicalTest := true } == true
#guard officerMustTest { arrested := true, requestedChemicalTest := false } == false
#guard officerMustTest { arrested := false, requestedChemicalTest := true } == false
#guard maxFineCents { convicted := true } == 25000
#guard maxFineCents { convicted := false } == 0
#guard maxFineCents { convicted := true, rideDate := { year := 1999, month := 5, day := 25 } } == 0
#guard maxFineCents { convicted := true, rideDate := { year := 1999, month := 5, day := 26 } } == 25000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- alcohol, bicycle, highway (P01): riding a bicycle upon a highway under the influence of an alcoholic beverage
#guard (isUnlawful {ridingBicycle := true, onHighway := true, underInfluenceAlcohol := true} == true)

-- drug, bicycle, highway (P01): under the influence of any drug
#guard (isUnlawful {ridingBicycle := true, onHighway := true, underInfluenceDrug := true} == true)

-- combined influence only (P01): combined influence of an alcoholic beverage and any drug
#guard (isUnlawful {ridingBicycle := true, onHighway := true, underCombinedInfluence := true} == true)

-- alcohol and drug each alone (P01): either suffices
#guard (isUnlawful {ridingBicycle := true, onHighway := true, underInfluenceAlcohol := true, underInfluenceDrug := true} == true)

-- sober rider (P01): no influence of any kind
#guard (isUnlawful {ridingBicycle := true, onHighway := true} == false)

-- not on a bicycle (P01): section covers riding a bicycle only
#guard (isUnlawful {ridingBicycle := false, onHighway := true, underInfluenceAlcohol := true} == false)

-- not on a highway (P01): must be upon a highway
#guard (isUnlawful {ridingBicycle := true, onHighway := false, underInfluenceAlcohol := true} == false)

-- day before in force (P01): in force from 1999-05-26; one day under
#guard (isUnlawful {ridingBicycle := true, onHighway := true, underInfluenceAlcohol := true, rideDate := {year := 1999, month := 5, day := 25}} == false)

-- day in force (P01): exactly at the start date
#guard (isUnlawful {ridingBicycle := true, onHighway := true, underInfluenceAlcohol := true, rideDate := {year := 1999, month := 5, day := 26}} == true)

-- day after in force (P01): one day over the start date
#guard (isUnlawful {ridingBicycle := true, onHighway := true, underInfluenceAlcohol := true, rideDate := {year := 1999, month := 5, day := 27}} == true)

-- earlier year, later month/day (P01): 1998-12-31 is before 1999-05-26
#guard (isUnlawful {ridingBicycle := true, onHighway := true, underCombinedInfluence := true, rideDate := {year := 1998, month := 12, day := 31}} == false)

-- same year, later month, earlier day (P01): 1999-06-01 is after 1999-05-26
#guard (isUnlawful {ridingBicycle := true, onHighway := true, underInfluenceDrug := true, rideDate := {year := 1999, month := 6, day := 1}} == true)

-- arrested and requested test (P02): if so requested, the arresting officer shall have the test performed
#guard (officerMustTest {arrested := true, requestedChemicalTest := true} == true)

-- arrested, no request (P02): duty arises only if requested
#guard (officerMustTest {arrested := true, requestedChemicalTest := false} == false)

-- request without arrest (P02): applies to a person arrested for a violation
#guard (officerMustTest {arrested := false, requestedChemicalTest := true} == false)

-- neither arrested nor requested (P02): no arrest, no request
#guard (officerMustTest {} == false)

-- arrested, requested, impaired rider (P01 P02): arrest plus request
#guard (officerMustTest {ridingBicycle := true, onHighway := true, underInfluenceAlcohol := true, arrested := true, requestedChemicalTest := true} == true)

-- convicted, max fine (P01 P03): fine of not more than $250 = 25000 cents
#guard (maxFineCents {ridingBicycle := true, onHighway := true, underInfluenceAlcohol := true, arrested := true, convicted := true} == 25000)

-- not convicted (P03): 0 if not convicted
#guard (maxFineCents {ridingBicycle := true, onHighway := true, underInfluenceAlcohol := true, arrested := true, convicted := false} == 0)

-- convicted, ride on start date (P01 P03): riding exactly on the in-force date
#guard (maxFineCents {ridingBicycle := true, onHighway := true, underInfluenceDrug := true, convicted := true, rideDate := {year := 1999, month := 5, day := 26}} == 25000)

-- convicted, ride day before start (P01 P03): section not in force for riding before 1999-05-26
#guard (maxFineCents {ridingBicycle := true, onHighway := true, underInfluenceDrug := true, convicted := true, rideDate := {year := 1999, month := 5, day := 25}} == 0)

-- convicted, combined influence, day after start (P01 P03): one day over start date, $250 max
#guard (maxFineCents {ridingBicycle := true, onHighway := true, underCombinedInfluence := true, convicted := true, rideDate := {year := 1999, month := 5, day := 27}} == 25000)

end CaliforniaLaw.VEH.S21200_5
