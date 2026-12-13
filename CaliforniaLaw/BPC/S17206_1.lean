/-!
# Business and Professions Code § 17206.1

Status: **passed**

## The law

Stats. 2012, Ch. 457, Sec. 3 (SB 1381, 2011-12 session). In force from 2013-01-01.

**P01** (a) (1) In addition to any liability for a civil penalty pursuant to Section 17206, a person who violates this chapter, and the act or acts of unfair competition are perpetrated against one or more senior citizens or disabled persons, may be liable for a civil penalty not to exceed two thousand five hundred dollars ($2,500) for each violation, which may be assessed and recovered in a civil action as prescribed in Section 17206.

**P02** (2) Subject to subdivision (d), any civil penalty shall be paid as prescribed by subdivisions (b) and (c) of Section 17206.

**P03** (b) As used in this section, the following
terms have the following meanings:

**P04** (1) “Senior citizen” means a person who is 65 years of age or older.

**P05** (2) “Disabled person” means a person who has a physical or mental impairment that substantially limits one or more major life activities.

**P06** (A) As used in this subdivision, “physical or mental impairment” means any of the following:

**P07** (i) A physiological disorder or condition, cosmetic disfigurement, or anatomical loss substantially affecting one or more of the following body systems: neurological; musculoskeletal; special sense organs; respiratory, including speech organs; cardiovascular; reproductive; digestive; genitourinary; hemic and lymphatic; skin; or endocrine.

**P08** (ii) A mental or
psychological disorder, including intellectual disability, organic brain syndrome, emotional or mental illness, and specific learning disabilities.
“Physical or mental impairment” includes, but is not limited to, diseases and conditions including orthopedic, visual, speech, and hearing impairment, cerebral palsy, epilepsy, muscular dystrophy, multiple sclerosis, cancer, heart disease, diabetes, intellectual disability, and emotional illness.

**P09** (B) “Major life activities” means functions that include caring for one’s self, performing manual tasks, walking, seeing, hearing, speaking, breathing, learning, and working.

**P10** (c) In determining whether to impose a civil penalty pursuant to subdivision (a) and the amount thereof, the court shall consider, in addition to any other appropriate factors, the extent to which one or more of the following
factors are present:

**P11** (1) Whether the defendant knew or should have known that his or her conduct was directed to one or more senior citizens or disabled persons.

**P12** (2) Whether the defendant’s conduct caused one or more senior citizens or disabled persons to suffer any of the following: loss or encumbrance of a primary residence, principal employment, or source of income; substantial loss of property set aside for retirement, or for personal or family care and maintenance; or substantial loss of payments received under a pension or retirement plan or a government benefits program, or assets essential to the health or welfare of the senior citizen or disabled person.

**P13** (3) Whether one or more senior citizens or disabled persons are substantially more vulnerable than other members of the public to the defendant’s conduct
because of age, poor health or infirmity, impaired understanding, restricted mobility, or disability, and actually suffered substantial physical, emotional, or economic damage resulting from the defendant’s conduct.

**P14** (d) A court of competent jurisdiction hearing an action pursuant to this section may make orders and judgments as necessary to restore to a senior citizen or disabled person money or property, real or personal that may have been acquired by means of a violation of this chapter.

**P15** Restitution ordered pursuant to this subdivision shall be given priority over recovery of a civil penalty designated by the court as imposed pursuant to subdivision (a), but shall not be given priority over a civil penalty imposed pursuant to subdivision (a) of Section 17206.

**P16** If the court determines that full restitution cannot be made to those senior citizens or disabled persons, either at the time of judgment or by a future date determined by the court,
then restitution under this subdivision shall be made on a pro rata basis depending on the amount of loss.
-/

/-!
## Choices made where the text is open

- A violation against several senior or disabled victims is counted once for the $2,500 cap (penalty is "for each violation"). Is that right, or does each victim count?
- P01 says "may be liable", so the result is only a maximum. Whether to impose a penalty at all is left to the court.
- P02 says the penalty is "subject to subdivision (d)", but (d) is about restitution. Does it limit the amount of the penalty? I did not model it.
-/

/-!
## Points a checker marked as unclear or missing

- impairment definitions (P06-P08) are folded into one Bool; the list is non-exhaustive so a Bool input is a fair representation.
- the P10-P13 factors, P02 payment routing, and P14-P16 restitution (priority over the 17206.1 penalty but not over a 17206(a) penalty; pro rata distribution when full restitution is impossible) are not modelled.
-/

namespace CaliforniaLaw.BPC.S17206_1

/-- A person harmed by a violation (BPC 17206.1). -/
structure Victim where
  /-- P04: age in years. -/
  ageYears : Nat := 0
  /-- P05-P08: has a physical or mental impairment as listed in P06-P08. -/
  hasPhysicalOrMentalImpairment : Bool := false
  /-- P05, P09: the impairment substantially limits one or more major life activities (P09). -/
  substantiallyLimitsMajorLifeActivity : Bool := false
  deriving DecidableEq, Repr

/-- One violation of the chapter. -/
structure Violation where
  /-- P01: the persons against whom the unfair competition was perpetrated. -/
  victims : List Victim := []
  deriving DecidableEq, Repr

/-- Facts about an action under BPC 17206.1. -/
structure Case where
  /-- P01: the violations of the chapter found (each penalized separately). -/
  violations : List Violation := []
  deriving DecidableEq, Repr

-- "'Senior citizen' means a person who is 65 years of age or older."
def isSenior (v : Victim) : Bool := decide (65 ≤ v.ageYears)

-- "'Disabled person' means a person who has a physical or mental impairment that
-- substantially limits one or more major life activities."
def isDisabled (v : Victim) : Bool :=
  v.hasPhysicalOrMentalImpairment && v.substantiallyLimitsMajorLifeActivity

-- A violation qualifies if perpetrated against one or more senior citizens or disabled persons.
def violationQualifies (vi : Violation) : Bool :=
  vi.victims.any (fun v => isSenior v || isDisabled v)

/-- Maximum additional civil penalty, in cents (P01: $2,500 per violation perpetrated against at least one senior citizen (65 or older) or disabled person (P04-P09)). This is in addition to the BPC 17206 penalty. Does NOT cover the amount chosen (P10-P13), distribution, or restitution (P14-P16). -/
-- "a person who violates this chapter, and the act or acts of unfair competition are
-- perpetrated against one or more senior citizens or disabled persons, may be liable for a
-- civil penalty not to exceed two thousand five hundred dollars ($2,500) for each violation"
-- A violation with several qualifying victims still counts once.
def maxAdditionalPenaltyCents (c : Case) : Nat :=
  250000 * (c.violations.filter violationQualifies).length

#guard maxAdditionalPenaltyCents {} == 0
#guard maxAdditionalPenaltyCents { violations := [{ victims := [{ ageYears := 65 }] }] } == 250000
#guard maxAdditionalPenaltyCents { violations := [{ victims := [{ ageYears := 64 }] }] } == 0
#guard maxAdditionalPenaltyCents { violations := [{ victims := [{ ageYears := 66 }] }] } == 250000
#guard maxAdditionalPenaltyCents { violations := [{ victims := [{ hasPhysicalOrMentalImpairment := true, substantiallyLimitsMajorLifeActivity := true }] }] } == 250000
#guard maxAdditionalPenaltyCents { violations := [{ victims := [{ hasPhysicalOrMentalImpairment := true }] }] } == 0
#guard maxAdditionalPenaltyCents { violations := [{ victims := [{ substantiallyLimitsMajorLifeActivity := true }] }] } == 0
#guard maxAdditionalPenaltyCents { violations := [{ victims := [{ ageYears := 70 }, { ageYears := 80 }] }] } == 250000
#guard maxAdditionalPenaltyCents { violations := [{ victims := [{ ageYears := 70 }] }, { victims := [{ ageYears := 30 }] }, { victims := [{ ageYears := 65 }] }] } == 500000
#guard maxAdditionalPenaltyCents { violations := [{ victims := [] }] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no violations (P01): nothing to penalize
#guard (maxAdditionalPenaltyCents {} == 0)

-- one violation, victim exactly 65 (P01 P04): 65 or older is senior; $2,500 = 250,000 cents
#guard (maxAdditionalPenaltyCents {violations := [({victims := [({ageYears := 65} : Victim)]} : Violation)]} == 250000)

-- one violation, victim 64 (P01 P04): one under 65, not disabled
#guard (maxAdditionalPenaltyCents {violations := [({victims := [({ageYears := 64} : Victim)]} : Violation)]} == 0)

-- one violation, victim 66 (P01 P04): over 65
#guard (maxAdditionalPenaltyCents {violations := [({victims := [({ageYears := 66} : Victim)]} : Violation)]} == 250000)

-- disabled 30-year-old (P01 P05): impairment substantially limiting a major life activity
#guard (maxAdditionalPenaltyCents {violations := [({victims := [({ageYears := 30, hasPhysicalOrMentalImpairment := true, substantiallyLimitsMajorLifeActivity := true} : Victim)]} : Violation)]} == 250000)

-- impairment without substantial limit (P05): must substantially limit a major life activity
#guard (maxAdditionalPenaltyCents {violations := [({victims := [({ageYears := 30, hasPhysicalOrMentalImpairment := true, substantiallyLimitsMajorLifeActivity := false} : Victim)]} : Violation)]} == 0)

-- limit without listed impairment (P05): must have a physical or mental impairment
#guard (maxAdditionalPenaltyCents {violations := [({victims := [({ageYears := 30, hasPhysicalOrMentalImpairment := false, substantiallyLimitsMajorLifeActivity := true} : Victim)]} : Violation)]} == 0)

-- 64-year-old disabled (P04 P05): disabled person even though not senior
#guard (maxAdditionalPenaltyCents {violations := [({victims := [({ageYears := 64, hasPhysicalOrMentalImpairment := true, substantiallyLimitsMajorLifeActivity := true} : Victim)]} : Violation)]} == 250000)

-- violation with no victims (P01): not perpetrated against a senior or disabled person
#guard (maxAdditionalPenaltyCents {violations := [({victims := []} : Violation)]} == 0)

-- two violations, both senior (P01): $2,500 for each violation: 2 x 250,000
#guard (maxAdditionalPenaltyCents {violations := [({victims := [({ageYears := 70} : Victim)]} : Violation), ({victims := [({ageYears := 80} : Victim)]} : Violation)]} == 500000)

-- two violations, one qualifying (P01): only the qualifying violation counts
#guard (maxAdditionalPenaltyCents {violations := [({victims := [({ageYears := 70} : Victim)]} : Violation), ({victims := [({ageYears := 40} : Victim)]} : Violation)]} == 250000)

-- one violation, senior and non-senior victims (P01): one or more senior victims; penalty per violation
#guard (maxAdditionalPenaltyCents {violations := [({victims := [({ageYears := 40} : Victim), ({ageYears := 65} : Victim)]} : Violation)]} == 250000)

-- one violation, two senior victims (P01): per violation, not per victim
#guard (maxAdditionalPenaltyCents {violations := [({victims := [({ageYears := 65} : Victim), ({ageYears := 90} : Victim)]} : Violation)]} == 250000)

-- three violations: disabled, senior, neither (P01 P04 P05): two qualifying violations x 250,000
#guard (maxAdditionalPenaltyCents {violations := [({victims := [({ageYears := 20, hasPhysicalOrMentalImpairment := true, substantiallyLimitsMajorLifeActivity := true} : Victim)]} : Violation), ({victims := [({ageYears := 65} : Victim)]} : Violation), ({victims := [({ageYears := 64} : Victim)]} : Violation)]} == 500000)

end CaliforniaLaw.BPC.S17206_1
