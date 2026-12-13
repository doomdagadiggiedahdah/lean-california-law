/-!
# Labor Code § 230.4

Status: **passed**

## The law

Stats. 2014, Ch. 71, Sec. 108 (SB 1304, 2013-14 session). In force from 2015-01-01.

**P01** (a) An employee who performs duty as a volunteer firefighter, a reserve peace officer, or as emergency rescue personnel, as defined in Section 230.3, and who works for an employer employing 50 or more employees, shall be permitted to take temporary leaves of absence, not to exceed an aggregate of 14 days per calendar year, for the purpose of engaging in fire, law enforcement, or emergency rescue training.

**P02** (b) An employee who works for an employer employing 50 or more employees who is discharged, threatened with discharge, demoted, suspended, or in any other manner discriminated against in the terms and conditions of employment by his or her employer because the employee has taken time off to engage in fire, law enforcement,
or emergency rescue training as provided in subdivision (a), is entitled to reinstatement and reimbursement for lost wages and work benefits caused by the acts of the employer.

**P03** (c) An employee seeking reinstatement and reimbursement pursuant to this section may file a complaint with the Division of Labor Standards Enforcement in accordance with Section 98.7 and, upon receipt of this type of complaint, the Labor Commissioner shall proceed as provided in that section.
-/

/-!
## Choices made where the text is open

- "Not to exceed an aggregate of 14 days per calendar year": I counted all training leave already taken that year, whatever its type, against the 14. Confirm.
- "Employer employing 50 or more employees": the section does not say when or how employees are counted (for example, all locations, or at the time of the request). I used the single count given in the header.
- Whether a partial day counts as a day is not stated; days are whole numbers here.
-/

/-!
## Points a checker marked as unclear or missing

- leave is counted in whole days (Nat). Partial-day leaves cannot be expressed.
-/

namespace CaliforniaLaw.LAB.S230_4

/-- The facts about an employee's request for training leave. -/
structure Case where
  /-- The employee performs duty as a volunteer firefighter, reserve peace officer, or emergency rescue personnel as defined in Section 230.3 (P01). -/
  isCoveredVolunteer : Bool := false
  /-- Number of employees the employer employs (P01). -/
  employerEmployeeCount : Nat := 0
  /-- Days of leave already taken this calendar year for fire, law enforcement, or emergency rescue training (P01). -/
  daysAlreadyTaken : Nat := 0
  /-- Days of training leave now requested in the same calendar year (P01). -/
  daysRequested : Nat := 0
  /-- The leave is for fire, law enforcement, or emergency rescue training (P01). -/
  forTraining : Bool := false
  deriving DecidableEq, Repr

/-- Number of the requested days the employee must be permitted to take off, in days. The aggregate limit is 14 days per calendar year, and the employer must have 50 or more employees. Does NOT cover pay, reinstatement or the complaint process. -/
-- "An employee who performs duty as a volunteer firefighter, a reserve peace officer, or as
-- emergency rescue personnel ... and who works for an employer employing 50 or more employees,
-- shall be permitted to take temporary leaves of absence, not to exceed an aggregate of 14 days
-- per calendar year, for the purpose of engaging in fire, law enforcement, or emergency rescue training."
-- Natural-number subtraction gives 0 once 14 days are used up.
def daysPermitted (c : Case) : Nat :=
  if c.isCoveredVolunteer && c.forTraining && decide (c.employerEmployeeCount ≥ 50) then
    min c.daysRequested (14 - c.daysAlreadyTaken)
  else 0

#guard daysPermitted { isCoveredVolunteer := true, forTraining := true, employerEmployeeCount := 50, daysRequested := 14 } == 14
#guard daysPermitted { isCoveredVolunteer := true, forTraining := true, employerEmployeeCount := 50, daysRequested := 15 } == 14
#guard daysPermitted { isCoveredVolunteer := true, forTraining := true, employerEmployeeCount := 49, daysRequested := 5 } == 0
#guard daysPermitted { isCoveredVolunteer := true, forTraining := true, employerEmployeeCount := 100, daysAlreadyTaken := 10, daysRequested := 5 } == 4
#guard daysPermitted { isCoveredVolunteer := true, forTraining := true, employerEmployeeCount := 100, daysAlreadyTaken := 13, daysRequested := 1 } == 1
#guard daysPermitted { isCoveredVolunteer := true, forTraining := true, employerEmployeeCount := 100, daysAlreadyTaken := 14, daysRequested := 1 } == 0
#guard daysPermitted { isCoveredVolunteer := true, forTraining := true, employerEmployeeCount := 100, daysAlreadyTaken := 20, daysRequested := 1 } == 0
#guard daysPermitted { isCoveredVolunteer := false, forTraining := true, employerEmployeeCount := 100, daysRequested := 3 } == 0
#guard daysPermitted { isCoveredVolunteer := true, forTraining := false, employerEmployeeCount := 100, daysRequested := 3 } == 0
#guard daysPermitted { isCoveredVolunteer := true, forTraining := true, employerEmployeeCount := 100, daysRequested := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 50 employees, 14 requested (P01): 50 or more employees; up to 14 days
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 50, forTraining := true, daysRequested := 14} == 14)

-- 49 employees (P01): employer below 50 employees
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 49, forTraining := true, daysRequested := 14} == 0)

-- 51 employees (P01): over 50 employees, within limit
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 51, forTraining := true, daysRequested := 5} == 5)

-- 15 requested, none taken (P01): aggregate not to exceed 14 days
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 100, forTraining := true, daysRequested := 15} == 14)

-- 13 requested, none taken (P01): under the limit
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 100, forTraining := true, daysRequested := 13} == 13)

-- 10 taken, 5 requested (P01): 14 - 10 = 4 remaining
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 100, forTraining := true, daysAlreadyTaken := 10, daysRequested := 5} == 4)

-- 10 taken, 4 requested (P01): reaches exactly 14
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 100, forTraining := true, daysAlreadyTaken := 10, daysRequested := 4} == 4)

-- 10 taken, 3 requested (P01): total 13, under 14
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 100, forTraining := true, daysAlreadyTaken := 10, daysRequested := 3} == 3)

-- 14 taken, 1 requested (P01): aggregate already used up
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 100, forTraining := true, daysAlreadyTaken := 14, daysRequested := 1} == 0)

-- 15 taken, 2 requested (P01): already over the aggregate
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 100, forTraining := true, daysAlreadyTaken := 15, daysRequested := 2} == 0)

-- 13 taken, 1 requested (P01): total 14, at the limit
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 100, forTraining := true, daysAlreadyTaken := 13, daysRequested := 1} == 1)

-- not a covered volunteer (P01): only volunteer firefighters, reserve peace officers, emergency rescue personnel
#guard (daysPermitted {isCoveredVolunteer := false, employerEmployeeCount := 100, forTraining := true, daysRequested := 5} == 0)

-- not for training (P01): leave must be for training
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 100, forTraining := false, daysRequested := 5} == 0)

-- zero requested (P01): nothing requested
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 100, forTraining := true, daysRequested := 0} == 0)

-- 49 employees, 10 taken, 2 requested (P01): employer too small
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 49, forTraining := true, daysAlreadyTaken := 10, daysRequested := 2} == 0)

-- 50 employees, 12 taken, 5 requested (P01): 14 - 12 = 2
#guard (daysPermitted {isCoveredVolunteer := true, employerEmployeeCount := 50, forTraining := true, daysAlreadyTaken := 12, daysRequested := 5} == 2)

end CaliforniaLaw.LAB.S230_4
