/-!
# Labor Code § 1391.1

Status: **passed**

## The law

Stats. 1982, Ch. 231, Sec. 1. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** Minors 16 years of age or older and under the age of 18 years enrolled in work experience or cooperative vocational education programs approved by the State Department of Education or in work experience education programs conducted by private schools may work after 10 p.m. but not later than 12:30 a.m., providing such employment is not detrimental to the health, education, or welfare of the minor and the approval of the parent and the work experience coordinator has been obtained.

**P02** However, if any such minor works any time during the hours from 10 p.m. to 12:30 a.m., he or she shall be paid for work during that time at a rate which is not less than the minimum wage paid to adults.
-/

/-!
## Choices made where the text is open

- Is the work experience coordinator's approval required for private-school programs too? Plainest reading used: yes, both approvals always.
- Does the P02 wage rule apply only to minors who qualify under P01 (approvals, not detrimental), or to any such minor in the age/program group working in the window? Modelled without testing approvals.
- "not later than 12:30 a.m." taken as: any work after 12:30 a.m. defeats permission (flag worksAfter1230am); whether an exact 12:30 a.m. end counts as in time is not distinguishable with the header.
- "under the age of 18" tested with whole years (age 17 ok, 18 not).
- A minor who also works after 12:30 a.m.: unclear whether that removes the permission for the 10 p.m.–12:30 a.m. window or only makes the later work unpermitted.
- Wage rule for a minor who is not "such minor" (not in a program or wrong age) but works in the window.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies P02 whether or not the parent and coordinator approvals or the not-detrimental condition were met. 'Such minor' can fairly be read as age and program only.
- P02 'any such minor' is read as a 16-17-year-old enrolled in a qualifying program, without the not-detrimental and approval conditions. Requiring all P01 conditions would be another reading; the code's broader reading is defensible (the pay duty covers anyone of that class who works in the window).
- P02 pay duty for the 10 p.m.-12:30 a.m. window; time worked after 12:30 a.m. falls outside P02's stated window, and the code covers only the window, consistent with the text.
- age is in whole years and late work is one worksAfter1230am Bool; an exact clock boundary (e.g. finishing at exactly 12:30 a.m.) is left to the caller.
-/

namespace CaliforniaLaw.LAB.S1391_1

/-- Kind of program the minor is enrolled in (P01). -/
inductive Program where
  /-- Work experience or cooperative vocational education program approved by the State Department of Education. -/
  | stateApproved
  /-- Work experience education program conducted by a private school. -/
  | privateSchoolWorkExperience
  /-- Not enrolled in any such program. -/
  | none
  deriving DecidableEq, Repr

/-- Facts about a minor's late-night work. -/
structure Case where
  /-- Age of the minor in whole years (P01). -/
  ageYears : Nat := 16
  /-- Program the minor is enrolled in (P01). -/
  program : Program := Program.none
  /-- The employment is not detrimental to the minor's health, education or welfare (P01). -/
  notDetrimental : Bool := false
  /-- The parent has approved the work (P01). -/
  parentApproved : Bool := false
  /-- The work experience coordinator has approved the work (P01). -/
  coordinatorApproved : Bool := false
  /-- The minor works at any time after 12:30 a.m. (P01). -/
  worksAfter1230am : Bool := false
  /-- Minutes the minor works between 10 p.m. and 12:30 a.m. (P02). -/
  minutesWorkedInWindow : Nat := 0
  /-- The minimum hourly wage paid to adults, in cents (P02). -/
  adultMinimumWageCentsPerHour : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the minor may work in the 10 p.m. to 12:30 a.m. window under P01 (true = permitted). Does not cover other hours limits. -/
-- "Minors 16 years of age or older and under the age of 18 years enrolled in work experience or
-- cooperative vocational education programs approved by the State Department of Education or in work
-- experience education programs conducted by private schools may work after 10 p.m. but not later than
-- 12:30 a.m., providing such employment is not detrimental to the health, education, or welfare of the
-- minor and the approval of the parent and the work experience coordinator has been obtained."
-- "and": both the parent and the coordinator must approve. Working after 12:30 a.m. is outside the permission.
def mayWorkLate (c : Case) : Bool :=
  decide (16 ≤ c.ageYears) && decide (c.ageYears < 18) &&
  (c.program != Program.none) &&
  c.notDetrimental && c.parentApproved && c.coordinatorApproved &&
  !c.worksAfter1230am

/-- Lowest hourly rate in cents that must be paid for the minutes worked in the 10 p.m. to 12:30 a.m. window (P02): the adult minimum wage, or 0 if no minutes were worked in the window. Does not cover pay for other hours. -/
-- "However, if any such minor works any time during the hours from 10 p.m. to 12:30 a.m., he or she shall
-- be paid for work during that time at a rate which is not less than the minimum wage paid to adults."
-- Read: "such minor" means a minor aged 16 or 17 enrolled in a P01 program; for such a minor any minute in
-- the window triggers the adult minimum rate. Other minors: this section requires no rate (0).
def minHourlyRateInWindowCents (c : Case) : Nat :=
  if decide (16 ≤ c.ageYears) && decide (c.ageYears < 18) && (c.program != Program.none) &&
      decide (c.minutesWorkedInWindow > 0)
  then c.adultMinimumWageCentsPerHour else 0

def okCase : Case :=
  { ageYears := 16, program := Program.stateApproved, notDetrimental := true,
    parentApproved := true, coordinatorApproved := true }

#guard mayWorkLate okCase = true
#guard mayWorkLate { okCase with ageYears := 15 } = false
#guard mayWorkLate { okCase with ageYears := 17 } = true
#guard mayWorkLate { okCase with ageYears := 18 } = false
#guard mayWorkLate { okCase with program := Program.privateSchoolWorkExperience } = true
#guard mayWorkLate { okCase with program := Program.none } = false
#guard mayWorkLate { okCase with notDetrimental := false } = false
#guard mayWorkLate { okCase with parentApproved := false } = false
#guard mayWorkLate { okCase with coordinatorApproved := false } = false
#guard mayWorkLate { okCase with worksAfter1230am := true } = false
#guard minHourlyRateInWindowCents { program := Program.stateApproved, minutesWorkedInWindow := 1, adultMinimumWageCentsPerHour := 1600 } = 1600
#guard minHourlyRateInWindowCents { minutesWorkedInWindow := 0, adultMinimumWageCentsPerHour := 1600 } = 0
#guard minHourlyRateInWindowCents { program := Program.stateApproved, minutesWorkedInWindow := 150, adultMinimumWageCentsPerHour := 1600 } = 1600
#guard minHourlyRateInWindowCents { ageYears := 15, program := Program.none, minutesWorkedInWindow := 60, adultMinimumWageCentsPerHour := 1600 } = 0
#guard minHourlyRateInWindowCents { ageYears := 17, program := Program.privateSchoolWorkExperience, minutesWorkedInWindow := 1, adultMinimumWageCentsPerHour := 1600 } = 1600
#guard minHourlyRateInWindowCents { ageYears := 18, program := Program.stateApproved, minutesWorkedInWindow := 60, adultMinimumWageCentsPerHour := 1600 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 16 state program all approvals (P01): 16 or older, approved program, approvals
#guard (mayWorkLate {ageYears := 16, program := Program.stateApproved, notDetrimental := true, parentApproved := true, coordinatorApproved := true} == true)

-- age 15 (P01): under 16
#guard (mayWorkLate {ageYears := 15, program := Program.stateApproved, notDetrimental := true, parentApproved := true, coordinatorApproved := true} == false)

-- age 17 (P01): under 18
#guard (mayWorkLate {ageYears := 17, program := Program.stateApproved, notDetrimental := true, parentApproved := true, coordinatorApproved := true} == true)

-- age 18 (P01): must be under 18
#guard (mayWorkLate {ageYears := 18, program := Program.stateApproved, notDetrimental := true, parentApproved := true, coordinatorApproved := true} == false)

-- private school program (P01): private school work experience programs qualify
#guard (mayWorkLate {ageYears := 17, program := Program.privateSchoolWorkExperience, notDetrimental := true, parentApproved := true, coordinatorApproved := true} == true)

-- no program (P01): must be enrolled
#guard (mayWorkLate {ageYears := 16, program := Program.none, notDetrimental := true, parentApproved := true, coordinatorApproved := true} == false)

-- no parent approval (P01): parent approval required
#guard (mayWorkLate {ageYears := 16, program := Program.stateApproved, notDetrimental := true, parentApproved := false, coordinatorApproved := true} == false)

-- no coordinator approval (P01): coordinator approval required
#guard (mayWorkLate {ageYears := 16, program := Program.stateApproved, notDetrimental := true, parentApproved := true, coordinatorApproved := false} == false)

-- detrimental (P01): must not be detrimental
#guard (mayWorkLate {ageYears := 16, program := Program.stateApproved, notDetrimental := false, parentApproved := true, coordinatorApproved := true} == false)

-- no minutes in window (P02): no work in window
#guard (minHourlyRateInWindowCents {ageYears := 16, program := Program.stateApproved, notDetrimental := true, parentApproved := true, coordinatorApproved := true, minutesWorkedInWindow := 0, adultMinimumWageCentsPerHour := 1650} == 0)

-- one minute in window (P02): works any time in window: adult minimum wage
#guard (minHourlyRateInWindowCents {ageYears := 16, program := Program.stateApproved, notDetrimental := true, parentApproved := true, coordinatorApproved := true, minutesWorkedInWindow := 1, adultMinimumWageCentsPerHour := 1650} == 1650)

-- full window (P02): adult minimum wage
#guard (minHourlyRateInWindowCents {ageYears := 17, program := Program.privateSchoolWorkExperience, notDetrimental := true, parentApproved := true, coordinatorApproved := true, minutesWorkedInWindow := 150, adultMinimumWageCentsPerHour := 1600} == 1600)

-- audit 1 case 0 (whole section): "Such minor" points back to P01's minors aged 16 or 17 who are enrolled in an approved program. A 15-year-old who is not enrolled in any program is not such a minor, so this section requires no adult-minimum-wage rate for that minor.
#guard (minHourlyRateInWindowCents { ageYears := 15, program := Program.none, minutesWorkedInWindow := 60, adultMinimumWageCentsPerHour := 1600 } == 0)

end CaliforniaLaw.LAB.S1391_1
