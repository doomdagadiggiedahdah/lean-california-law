/-!
# Labor Code § 247

Status: **passed**

## The law

Stats. 2014, Ch. 317, Sec. 3 (AB 1522, 2013-14 session). In force from 2015-01-01.

**P01** (a) In each workplace of the employer, the employer shall display a poster in a conspicuous place containing all the information specified in subdivision (b).

**P02** The Labor Commissioner shall create a poster containing this information and make it available to employers.

**P03** (b) The poster shall state all of the following:

**P04** (1) An employee is entitled to accrue, request, and use paid
sick days.

**P05** (2) The amount of sick days provided for by this article.

**P06** (3) The terms of use of paid sick days.

**P07** (4) That retaliation or discrimination against an employee who requests paid sick days or uses paid sick days, or both, is prohibited and that an employee has the right under this article to file a complaint with the Labor Commissioner against an employer who retaliates or discriminates against the employee.

**P08** (c) An employer who
willfully violates the posting requirements of this section is subject to a civil penalty of not more than one hundred dollars ($100) per each offense.
-/

/-!
## Choices made where the text is open

- P08: "per each offense" is read as one offense per non-compliant workplace (as the header says), not one per missing statement or per day.
- P08: "willfully" is taken from the single willful flag for the whole employer, not per workplace.
- P03: the poster must state "all" four items; a workplace with any one missing is non-compliant.
- Several workplaces failing at once, willful: "per each offense" does not say whether each failing workplace is a separate offense (or each day, or each missing item), so a total like $200 for two failing workplaces is not forced by the words.
- One poster missing several required statements: whether that is one offense or several offenses is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P08 caps the penalty at $100 'per each offense' without defining an offense. The code counts one offense per non-compliant workplace; counting per missing item or per day would also be possible readings.
- willfulness is a single flag for the whole employer; per-workplace willfulness can't be expressed.
-/

namespace CaliforniaLaw.LAB.S247

/-- One workplace of the employer (P01). -/
structure Workplace where
  /-- A poster is displayed in a conspicuous place in this workplace (P01). -/
  posterDisplayedConspicuously : Bool := true
  /-- The poster states that employees may accrue, request and use paid sick days (P04). -/
  statesEntitlement : Bool := true
  /-- The poster states the amount of sick days provided (P05). -/
  statesAmount : Bool := true
  /-- The poster states the terms of use of paid sick days (P06). -/
  statesTerms : Bool := true
  /-- The poster states that retaliation/discrimination is prohibited and the right to complain to the Labor Commissioner (P07). -/
  statesRetaliationAndComplaintRight : Bool := true
  deriving DecidableEq, Repr

/-- Facts about an employer's sick-leave poster duty (LAB 247). -/
structure Case where
  /-- All of the employer's workplaces (P01). -/
  workplaces : List Workplace := []
  /-- The employer's failure to comply, where any, was willful (P08). -/
  willful : Bool := false
  deriving DecidableEq, Repr

-- (a) "In each workplace of the employer, the employer shall display a poster in a conspicuous place containing all the information specified in subdivision (b)."
-- (b) "The poster shall state all of the following:" (1)-(4).
def failsPosting (w : Workplace) : Bool :=
  !(w.posterDisplayedConspicuously && w.statesEntitlement && w.statesAmount &&
    w.statesTerms && w.statesRetaliationAndComplaintRight)

/-- Maximum total civil penalty in cents: 10,000 cents (100 dollars) for each workplace that fails the posting requirement (no conspicuous poster, or poster missing any of the four required statements), only if the violation is willful; otherwise 0. Does NOT cover other remedies, and a lower penalty may be imposed. -/
-- (c) "An employer who willfully violates the posting requirements of this section is subject to a civil penalty of not more than one hundred dollars ($100) per each offense."
-- Reading: one offense per non-compliant workplace.
def maxCivilPenaltyCents (c : Case) : Nat :=
  if c.willful then 10000 * (c.workplaces.filter failsPosting).length else 0

#guard maxCivilPenaltyCents {} = 0
#guard maxCivilPenaltyCents { willful := true } = 0
#guard maxCivilPenaltyCents { workplaces := [{}], willful := true } = 0
#guard maxCivilPenaltyCents { workplaces := [{ statesAmount := false }], willful := true } = 10000
#guard maxCivilPenaltyCents { workplaces := [{ statesAmount := false }], willful := false } = 0
#guard maxCivilPenaltyCents { workplaces := [{ posterDisplayedConspicuously := false }, {}], willful := true } = 10000
#guard maxCivilPenaltyCents { workplaces := [{ statesEntitlement := false }, { statesTerms := false }], willful := true } = 20000
#guard maxCivilPenaltyCents { workplaces := [{ statesRetaliationAndComplaintRight := false, statesTerms := false }], willful := true } = 10000
#guard maxCivilPenaltyCents { workplaces := [{ statesEntitlement := false }, { statesTerms := false }, {}], willful := true } = 20000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one compliant workplace, willful (P01 P03 P04 P05 P06 P07 P08): no violation of posting requirements, no penalty
#guard (maxCivilPenaltyCents { workplaces := [{}], willful := true } == 0)

-- poster not displayed, willful (P01 P08): willful violation, up to $100 for the offense
#guard (maxCivilPenaltyCents { workplaces := [{ posterDisplayedConspicuously := false }], willful := true } == 10000)

-- poster not displayed, not willful (P01 P08): penalty applies only to willful violations
#guard (maxCivilPenaltyCents { workplaces := [{ posterDisplayedConspicuously := false }], willful := false } == 0)

-- missing entitlement statement, willful (P03 P04 P08): poster must state all items in (b)
#guard (maxCivilPenaltyCents { workplaces := [{ statesEntitlement := false }], willful := true } == 10000)

-- missing amount statement, willful (P03 P05 P08): poster must state the amount of sick days
#guard (maxCivilPenaltyCents { workplaces := [{ statesAmount := false }], willful := true } == 10000)

-- missing terms statement, willful (P03 P06 P08): poster must state terms of use
#guard (maxCivilPenaltyCents { workplaces := [{ statesTerms := false }], willful := true } == 10000)

-- missing retaliation statement, willful (P03 P07 P08): poster must state retaliation prohibition and complaint right
#guard (maxCivilPenaltyCents { workplaces := [{ statesRetaliationAndComplaintRight := false }], willful := true } == 10000)

-- missing retaliation statement, not willful (P07 P08): not willful, no civil penalty under this section
#guard (maxCivilPenaltyCents { workplaces := [{ statesRetaliationAndComplaintRight := false }], willful := false } == 0)

-- no workplaces, willful flag (P01 P08): no workplace, nothing violated
#guard (maxCivilPenaltyCents { workplaces := [], willful := true } == 0)

-- two workplaces, one failing, willful (P01 P08): the compliant workplace is no offense; one failing workplace, $100
#guard (maxCivilPenaltyCents { workplaces := [{}, { posterDisplayedConspicuously := false }], willful := true } == 10000)

-- two workplaces, one failing, not willful (P01 P08): not willful
#guard (maxCivilPenaltyCents { workplaces := [{}, { statesAmount := false }], willful := false } == 0)

-- two compliant workplaces, willful (P01 P08): all workplaces comply
#guard (maxCivilPenaltyCents { workplaces := [{}, {}], willful := true } == 0)

-- everything missing, not willful (P01 P03 P08): not willful, no penalty however bad the failure
#guard (maxCivilPenaltyCents { workplaces := [{ posterDisplayedConspicuously := false, statesEntitlement := false, statesAmount := false, statesTerms := false, statesRetaliationAndComplaintRight := false }], willful := false } == 0)

end CaliforniaLaw.LAB.S247
