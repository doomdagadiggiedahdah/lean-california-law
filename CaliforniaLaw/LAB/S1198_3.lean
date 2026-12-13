/-!
# Labor Code § 1198.3

Status: **passed**

## The law

Stats. 1985, Ch. 620, Sec. 1. In force from between 1985-01-01 and 1987-01-01 (exact day not in files).

**P01** (a) The Chief of the Division of Labor Standards Enforcement may, when in his or her judgment hardship will result, exempt any employer or employees from any mandatory day or days off requirement contained in any order of the commission.

**P02** Any exemption granted by the chief pursuant to this section shall be only of sufficient duration to permit the employer or employees to comply with the requirements contained in the order of the commission, but not more than one year.

**P03** The exemption may be renewed by the chief only after he or she has investigated and is satisfied that a good faith effort is being made to comply with the order of the commission.

**P04** (b) No employer shall discharge or in any other manner discriminate against any employee who refuses to work hours in excess of those permitted by the order of the commission.
-/

/-!
## Choices made where the text is open

- P02: "not more than one year" is taken as 365 days; a leap-year span could be 366.
- P02/P03: is the one-year cap per grant (each renewal up to a year) or total across renewals? I took it per grant.
- P01: "in his or her judgment" hardship is treated as the Chief's own finding (a yes/no fact), not reviewable.
- P04: "hours in excess of those permitted by the order" is a single yes/no fact; whether the refusal was reasonable or the employer's motive is not required.
- Whether the P04 protection applies when the excess hours were permitted by an exemption granted under (a).
-/

/-!
## Points a checker marked as unclear or missing

- P02 'not more than one year' is coded as 365 days. An exemption period that includes 29 February spans 366 days in a calendar year. The facts hold no start date, so the code cannot tell these cases apart.
- P02 says the exemption may last only as long as needed to comply. The code returns min(daysNeeded, 365) as the maximum. Exactly 0 days needed gives 0, which is a fair reading.
- P03 requires both an investigation and satisfaction about good faith. The code merges them into one flag, goodFaithSatisfied, which its documentation defines as 'has investigated and is satisfied'. That is acceptable.
- P01 and P03 are discretionary ('may'). The code returns the maximum allowed duration, not whether the Chief actually grants an exemption.
-/

namespace CaliforniaLaw.LAB.S1198_3

/-- Facts about a day-off exemption and about retaliation (P01 to P04). -/
structure Case where
  /-- The requirement is a mandatory day or days off requirement in a commission order (P01). -/
  isMandatoryDayOffRequirement : Bool := false
  /-- In the Chief's judgment hardship will result without an exemption (P01). -/
  hardshipJudged : Bool := false
  /-- Days the employer or employees need in order to comply with the order (P02). -/
  daysNeededToComply : Nat := 0
  /-- The exemption sought is a renewal of an earlier exemption (P03). -/
  isRenewal : Bool := false
  /-- The Chief has investigated and is satisfied a good faith effort is being made to comply (P03). -/
  goodFaithSatisfied : Bool := false
  /-- The employee refused to work hours in excess of those permitted by the order (P04). -/
  employeeRefusedExcessHours : Bool := false
  /-- The employer discharged or in any other manner discriminated against that employee (P04). -/
  employerDischargedOrDiscriminated : Bool := false
  deriving DecidableEq, Repr

/-- Maximum days the Chief may grant by exemption (initial or renewal): the days needed to comply but not more than 365 (one year); 0 if no exemption is available (not a day-off requirement, no hardship judgment, or a renewal without the good faith finding). -/
-- (a) "may, when in his or her judgment hardship will result, exempt any employer or employees
-- from any mandatory day or days off requirement contained in any order of the commission."
-- "shall be only of sufficient duration to permit the employer or employees to comply ...,
-- but not more than one year." "The exemption may be renewed by the chief only after he or she
-- has investigated and is satisfied that a good faith effort is being made to comply"
-- Reading: one year is taken as 365 days, and the cap applies to each grant, renewals included.
def maxExemptionDays (c : Case) : Nat :=
  if c.isMandatoryDayOffRequirement && c.hardshipJudged && (!c.isRenewal || c.goodFaithSatisfied)
  then min c.daysNeededToComply 365
  else 0

/-- True if the employer's action violates the ban on discharging or discriminating against an employee who refuses to work excess hours. Does NOT cover remedies. -/
-- (b) "No employer shall discharge or in any other manner discriminate against any employee who
-- refuses to work hours in excess of those permitted by the order of the commission."
def retaliationProhibited (c : Case) : Bool :=
  c.employeeRefusedExcessHours && c.employerDischargedOrDiscriminated

-- Tests
#guard maxExemptionDays ({ isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 100 } : Case) = 100
#guard maxExemptionDays ({ isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 365 } : Case) = 365
#guard maxExemptionDays ({ isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 366 } : Case) = 365
#guard maxExemptionDays ({ isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 364 } : Case) = 364
#guard maxExemptionDays ({ isMandatoryDayOffRequirement := true, hardshipJudged := false, daysNeededToComply := 100 } : Case) = 0
#guard maxExemptionDays ({ isMandatoryDayOffRequirement := false, hardshipJudged := true, daysNeededToComply := 100 } : Case) = 0
#guard maxExemptionDays ({ isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 100, isRenewal := true } : Case) = 0
#guard maxExemptionDays ({ isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 100, isRenewal := true, goodFaithSatisfied := true } : Case) = 100
#guard retaliationProhibited ({ employeeRefusedExcessHours := true, employerDischargedOrDiscriminated := true } : Case) = true
#guard retaliationProhibited ({ employeeRefusedExcessHours := false, employerDischargedOrDiscriminated := true } : Case) = false
#guard retaliationProhibited ({ employeeRefusedExcessHours := true, employerDischargedOrDiscriminated := false } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- initial exemption, 100 days needed (P01 P02): only of sufficient duration to permit compliance
#guard (maxExemptionDays {isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 100} == 100)

-- exactly one year needed (P02): at the one-year limit
#guard (maxExemptionDays {isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 365} == 365)

-- one day under one year (P02): under the cap, duration needed
#guard (maxExemptionDays {isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 364} == 364)

-- one day over one year (P02): not more than one year (header: 365 days)
#guard (maxExemptionDays {isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 366} == 365)

-- far over one year (P02): capped at one year
#guard (maxExemptionDays {isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 1000} == 365)

-- not a day-off requirement (P01): exemption only from mandatory day off requirements
#guard (maxExemptionDays {hardshipJudged := true, daysNeededToComply := 100} == 0)

-- no hardship judgment (P01): requires the chief's judgment that hardship will result
#guard (maxExemptionDays {isMandatoryDayOffRequirement := true, daysNeededToComply := 100} == 0)

-- renewal without good faith finding (P03): renewal only after investigation and satisfaction of good faith
#guard (maxExemptionDays {isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 100, isRenewal := true} == 0)

-- renewal with good faith finding (P02 P03): renewal permitted
#guard (maxExemptionDays {isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 100, isRenewal := true, goodFaithSatisfied := true} == 100)

-- renewal with good faith, over a year (P02 P03): any exemption is capped at one year
#guard (maxExemptionDays {isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 500, isRenewal := true, goodFaithSatisfied := true} == 365)

-- initial exemption needs no good faith finding (P01 P03): good faith finding only required for renewal
#guard (maxExemptionDays {isMandatoryDayOffRequirement := true, hardshipJudged := true, daysNeededToComply := 30, goodFaithSatisfied := false} == 30)

-- discharged for refusing excess hours (P04): no employer shall discharge or discriminate
#guard (retaliationProhibited {employeeRefusedExcessHours := true, employerDischargedOrDiscriminated := true} == true)

-- refused but no adverse action (P04): no discharge or discrimination
#guard (retaliationProhibited {employeeRefusedExcessHours := true} == false)

-- discharged but no refusal (P04): protection is for employees who refuse excess hours
#guard (retaliationProhibited {employerDischargedOrDiscriminated := true} == false)

end CaliforniaLaw.LAB.S1198_3
