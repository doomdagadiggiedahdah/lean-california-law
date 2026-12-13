/-!
# Vehicle Code § 23554

Status: **passed**

## The law

Stats. 2002, Ch. 545, Sec. 28 (SB 1852, 2001-02 session). In force from 2003-01-01.

**P01** If any person is convicted of a first violation of Section 23153, that person shall be punished by imprisonment in the state prison, or in a county jail for not less than 90 days nor more than one year, and by a fine of not less than three hundred ninety dollars ($390) nor more than one thousand dollars ($1,000).

**P02** The person’s privilege to operate a motor vehicle shall be suspended by the Department of Motor Vehicles pursuant to paragraph (2) of subdivision (a) of Section 13352.

**P03** The court shall require the person to surrender the driver’s license to the court
in accordance with Section 13550.
-/

/-!
## Points a checker marked as unclear or missing

- 'one year' is counted as 365 days. In a leap year it could be 366 days. Counting it as 365 is a fair reading.
- The section allows state prison as an alternative to county jail. The facts cannot record which one was chosen. minJailDays and maxJailDays give the county-jail limits only, and their doc says so. They say nothing about a state-prison sentence, which this section leaves unbounded.
- Two duties are not modelled: DMV suspension under 13352(a)(2) (P02) and surrender of the license to the court under 13550 (P03). There are no facts or outputs for them.
-/

namespace CaliforniaLaw.VEH.S23554

/-- Facts about one conviction (VEH 23554). -/
structure Case where
  /-- The person is convicted of a violation of Section 23153 (P01). -/
  convictedOf23153 : Bool := true
  /-- It is the person's first violation of Section 23153 (P01). -/
  firstViolation : Bool := true
  deriving DecidableEq, Repr

/-- Helper: the section applies only to a conviction of a first violation of 23153. -/
def applies (c : Case) : Bool := c.convictedOf23153 && c.firstViolation

/-- Minimum days in county jail if the sentence is county jail (P01: not less than 90 days). 0 if the section does not apply (not a first-violation conviction). Does not cover the state prison alternative. -/
-- "county jail for not less than 90 days nor more than one year"
def minJailDays (c : Case) : Nat := if applies c then 90 else 0

/-- Maximum days in county jail if the sentence is county jail (P01: one year, counted as 365 days). 0 if the section does not apply. -/
-- "nor more than one year"
def maxJailDays (c : Case) : Nat := if applies c then 365 else 0

/-- Minimum fine in cents (P01: $390 = 39000). 0 if the section does not apply. Does not cover penalty assessments or fees. -/
-- "a fine of not less than three hundred ninety dollars ($390)"
def minFineCents (c : Case) : Nat := if applies c then 39000 else 0

/-- Maximum fine in cents (P01: $1,000 = 100000). 0 if the section does not apply. Does not cover penalty assessments or fees. -/
-- "nor more than one thousand dollars ($1,000)"
def maxFineCents (c : Case) : Nat := if applies c then 100000 else 0

#guard minJailDays {} == 90
#guard maxJailDays {} == 365
#guard minFineCents {} == 39000
#guard maxFineCents {} == 100000
#guard minJailDays { firstViolation := false } == 0
#guard maxJailDays { convictedOf23153 := false } == 0
#guard minFineCents { firstViolation := false } == 0
#guard maxFineCents { convictedOf23153 := false, firstViolation := false } == 0
#guard minJailDays {} + 1 == 91

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- first violation min jail (P01): not less than 90 days
#guard (minJailDays {} == 90)

-- first violation max jail (P01): one year
#guard (maxJailDays {} == 365)

-- first violation min fine (P01): $390
#guard (minFineCents {} == 39000)

-- first violation max fine (P01): $1,000
#guard (maxFineCents {} == 100000)

-- second violation min jail (P01): section covers first violations only
#guard (minJailDays {firstViolation := false} == 0)

-- second violation max jail (P01): section covers first violations only
#guard (maxJailDays {firstViolation := false} == 0)

-- second violation min fine (P01): section covers first violations only
#guard (minFineCents {firstViolation := false} == 0)

-- second violation max fine (P01): section covers first violations only
#guard (maxFineCents {firstViolation := false} == 0)

-- not convicted min jail (P01): requires conviction
#guard (minJailDays {convictedOf23153 := false} == 0)

-- not convicted max jail (P01): requires conviction
#guard (maxJailDays {convictedOf23153 := false} == 0)

-- not convicted min fine (P01): requires conviction
#guard (minFineCents {convictedOf23153 := false} == 0)

-- not convicted max fine (P01): requires conviction
#guard (maxFineCents {convictedOf23153 := false} == 0)

-- neither condition (P01): neither condition
#guard (minJailDays {convictedOf23153 := false, firstViolation := false} == 0 && maxFineCents {convictedOf23153 := false, firstViolation := false} == 0)

-- jail range ordered (P01): 90 < 365 and 39000 < 100000
#guard (decide (minJailDays {} < maxJailDays {}) && decide (minFineCents {} < maxFineCents {}))

end CaliforniaLaw.VEH.S23554
