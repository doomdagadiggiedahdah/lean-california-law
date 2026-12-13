/-!
# Labor Code § 230.8

Status: **passed**

## The law

Stats. 2015, Ch. 802, Sec. 1 (SB 579, 2015-16 session). In force from 2016-01-01.

**P01** (a) (1) An employer who employs 25 or more employees working at the same location shall not discharge or in any way discriminate against an employee who is a parent of one or more children of the age to attend kindergarten or grades 1 to 12, inclusive, or a licensed child care provider, for taking off up to 40 hours each year, for the purpose of either of the following
child-related activities:

**P02** (A) To find, enroll, or reenroll his or her child in a school or with a licensed child care provider, or to participate in activities of the school or licensed child care provider of his or her child, if the employee, prior to taking the time off, gives reasonable notice to the employer of the planned absence of the employee.

**P03** Time off pursuant to this subparagraph shall not exceed eight hours in any calendar month of the year.

**P04** (B) To address a child care provider or school emergency, if the employee gives notice to the employer.

**P05** (2) If
more than one parent of a child is employed by the same employer at the same worksite, the entitlement under paragraph (1) of a planned absence as to that child applies, at any one time, only to the parent who first gives notice to the employer, such that another parent may take a planned absence simultaneously as to that same child under the conditions described in paragraph (1) only if he or she obtains the employer’s approval for the requested time off.

**P06** (b) (1) The employee shall utilize existing vacation, personal leave, or compensatory time off for purposes of the planned absence authorized by this section, unless otherwise provided by a collective bargaining agreement entered into before January 1, 1995, and in effect on that date.

**P07** An employee also may utilize time off without pay for this purpose, to the extent made available by his or her employer.

**P08** The entitlement of any employee under this section shall not be diminished by any collective bargaining agreement term or condition that is agreed to on or after January 1, 1995.

**P09** (2) Notwithstanding paragraph (1), in the event that all permanent, full-time employees of an employer are accorded vacation during the same period of time in the calendar year, an employee of that employer may not utilize that
accrued vacation benefit at any other time for purposes of the planned absence authorized by this section.

**P10** (c) The employee, if requested by the employer, shall provide documentation from the school or licensed child care provider as proof that he or she engaged in child-related activities permitted in subdivision (a) on a specific date and at a particular time.

**P11** For purposes of this subdivision, “documentation” means whatever written verification of parental participation the school or licensed child care provider deems appropriate and reasonable.

**P12** (d) Any employee who is discharged, threatened with discharge, demoted, suspended, or in any other manner discriminated against in terms and conditions of employment by his or her employer because the employee has taken time off to
engage in child-related activities permitted in subdivision (a) shall be entitled to reinstatement and reimbursement for lost wages and work benefits caused by the acts of the employer.

**P13** Any employer who willfully refuses to rehire, promote, or otherwise restore an employee or former employee who has been determined to be eligible for rehiring or promotion by a grievance procedure, arbitration, or hearing authorized by law shall be subject to a civil penalty in an amount equal to three times the amount of the employee’s lost wages and work benefits.

**P14** (e) For purposes of this section, the following terms have the following meanings:

**P15** (1) “Parent” means a parent, guardian, stepparent, foster parent, or grandparent of, or a person who stands in loco parentis to, a child.

**P16** (2) “Child care provider or school emergency” means that an employee’s child cannot remain in a school or with a child care provider due to one of the following:

**P17** (A) The school or child care provider has requested that the child be picked up,
or has an attendance policy, excluding planned holidays, that prohibits the child from attending or requires the child to be picked up from the school or child care provider.

**P18** (B) Behavioral or discipline problems.

**P19** (C) Closure or unexpected unavailability of the school or child care
provider, excluding planned holidays.

**P20** (D) A natural disaster, including, but not limited to, fire, earthquake, or flood.
-/

/-!
## Choices made where the text is open

- "or a licensed child care provider" in (a)(1) is read as describing the employee (a licensed provider). Is it instead a second kind of child-care setting for a parent's child? I allowed both through the header's eligibility fields.
- maxProtectedMinutesRemaining does not check the emergency cause or the other-parent rule. It returns 0 only for an uncovered employer or employee, or for purpose "other". Should an emergency with no listed cause also give 0?
- The 40-hour and 8-hour limits are applied as inclusive caps, and a request that would go over the cap is not protected at all (not protected for the part that fits). Is a partly protected request intended?
- The 8-hour monthly cap is applied only to planned school activities under (a)(1)(A), not to emergencies under (B).
- Whether maxProtectedMinutesRemaining should be 0 for purpose "other", or for an emergency with no listed cause.
- Whether the "25 or more employees at the same location" count includes the requesting employee or must be met at the time of the request vs. at the time of discipline.
-/

/-!
## Points a checker marked as unclear or missing

- In P01, 'or a licensed child care provider' can describe the employee or can mean children of an age to attend a licensed child care provider. The code accepts either one (a union of both readings).
- When a request would go past the 40-hour yearly cap or the 8-hour monthly cap, the code treats the whole request as unprotected. The text ('up to 40 hours') could also be read to protect the part of the request that falls within the cap.
- The leave-type rules (P06-P09), documentation (P10-P11) and remedies/penalty (P12-P13) are not modelled.
-/

namespace CaliforniaLaw.LAB.S230_8

/-- Purpose of the time off (P01-P04, P16-P19). -/
inductive Purpose where
  /-- Find, enroll, or reenroll the child in school or with a licensed child care provider, or take part in their activities (P02). Planned absence. -/
  | schoolActivity
  /-- Address a child care provider or school emergency (P04). -/
  | emergency
  /-- Any other purpose. -/
  | other
  deriving DecidableEq, Repr

/-- Cause of a child care provider or school emergency (P16-P19). -/
inductive EmergencyCause where
  /-- Not an emergency. -/
  | none
  /-- Provider/school asked for pickup, or an attendance policy (excluding planned holidays) bars or requires pickup (P17). -/
  | pickupRequestOrPolicy
  /-- Behavioral or discipline problems (P18). -/
  | behavior
  /-- Closure or unexpected unavailability, excluding planned holidays (P19). -/
  | closure
  /-- Natural disaster such as fire, earthquake or flood (P20). -/
  | naturalDisaster
  /-- Some other cause. -/
  | otherCause
  deriving DecidableEq, Repr

/-- One employee's request for child-related time off in a year (Lab. Code 230.8). -/
structure Case where
  /-- Employees the employer has working at the same location (P01). -/
  employeesAtLocation : Nat := 0
  /-- The employee is a parent of the child concerned, with "parent" meaning parent, guardian, stepparent, foster parent, grandparent, or a person in loco parentis (P15). -/
  employeeIsParent : Bool := true
  /-- The employee is a parent of at least one child of the age to attend kindergarten or grades 1 to 12 (P01). -/
  parentOfK12Child : Bool := true
  /-- The employee is a parent of a child who is, or is being enrolled, with a licensed child care provider (P02, P16). -/
  parentOfChildWithLicensedProvider : Bool := false
  /-- The employee is himself or herself a licensed child care provider (P01). -/
  employeeIsLicensedChildCareProvider : Bool := false
  /-- Purpose of the time off (P01). -/
  purpose : Purpose := Purpose.schoolActivity
  /-- Cause, if the purpose is an emergency (P16-P20). -/
  emergencyCause : EmergencyCause := EmergencyCause.none
  /-- For a planned absence, the employee gave reasonable notice before the time off (P02). -/
  gaveReasonableNotice : Bool := false
  /-- For an emergency, the employee gave notice to the employer (P04). -/
  gaveEmergencyNotice : Bool := false
  /-- Minutes of this-section time off already taken this year (P01). -/
  minutesTakenThisYear : Nat := 0
  /-- Minutes of school-activity (planned) time off already taken in this calendar month (P03). -/
  minutesPlannedTakenThisMonth : Nat := 0
  /-- Minutes of time off now requested. -/
  minutesRequested : Nat := 0
  /-- Another parent of the same child, employed by the same employer at the same worksite, gave notice first for a planned absence for that child (P05). -/
  otherParentGaveNoticeFirst : Bool := false
  /-- That other parent's planned absence for the same child overlaps in time (is simultaneous) with this employee's requested absence (P05). -/
  otherParentAbsenceSimultaneous : Bool := false
  /-- The employer approved this employee's simultaneous planned absence (P05). -/
  employerApprovedSimultaneous : Bool := false
  deriving DecidableEq, Repr

/-
(a)(1) "An employer who employs 25 or more employees working at the same location ..."
-/
def employerCovered (c : Case) : Bool :=
  decide (25 ≤ c.employeesAtLocation)

/-
(a)(1) "an employee who is a parent of one or more children of the age to attend kindergarten or
grades 1 to 12, inclusive, or a licensed child care provider" and (a)(1)(A) "his or her child in a
school or with a licensed child care provider". The phrase "or a licensed child care provider" is
read as describing the employee.
-/
def employeeEligible (c : Case) : Bool :=
  (c.employeeIsParent && c.parentOfK12Child) || c.employeeIsLicensedChildCareProvider ||
  (c.employeeIsParent && c.parentOfChildWithLicensedProvider)

/-
(e)(2) "'Child care provider or school emergency' means that an employee's child cannot remain in a
school or with a child care provider due to one of the following: (A) pickup request or attendance
policy; (B) Behavioral or discipline problems; (C) Closure or unexpected unavailability ...;
(D) A natural disaster ..."
-/
def validEmergencyCause (c : Case) : Bool :=
  match c.emergencyCause with
  | EmergencyCause.pickupRequestOrPolicy => true
  | EmergencyCause.behavior => true
  | EmergencyCause.closure => true
  | EmergencyCause.naturalDisaster => true
  | EmergencyCause.none => false
  | EmergencyCause.otherCause => false

/-
(a)(2) the entitlement for a planned absence "applies, at any one time, only to the parent who first
gives notice ..., such that another parent may take a planned absence simultaneously ... only if he
or she obtains the employer's approval".
-/
def otherParentBlocks (c : Case) : Bool :=
  c.otherParentGaveNoticeFirst && c.otherParentAbsenceSimultaneous && !c.employerApprovedSimultaneous

/-- True if the employer may not discharge or discriminate against the employee for taking the requested time off under (a). Requires: employer has 25 or more employees at the location; the employee is eligible (employeeIsParent and parentOfK12Child, or employeeIsLicensedChildCareProvider, or employeeIsParent and parentOfChildWithLicensedProvider); purpose and notice conditions met (planned: reasonable notice; emergency: notice and a listed cause); total within 40 hours (2400 minutes) per year; planned time within 8 hours (480 minutes) per calendar month; and the other-parent rule (P05) does not block it (it blocks only a planned absence when the other parent gave notice first, the absences are simultaneous, and the employer did not approve). Does not cover pay, documentation, or remedies. -/
/-
"shall not discharge or in any way discriminate against an employee ... for taking off up to 40
hours each year, for the purpose of either of the following child-related activities: (A) ... if the
employee, prior to taking the time off, gives reasonable notice ... Time off pursuant to this
subparagraph shall not exceed eight hours in any calendar month of the year. (B) To address a child
care provider or school emergency, if the employee gives notice to the employer."
Totals are inclusive: exactly 2400 or 480 minutes is still protected.
-/
def protectedTimeOff (c : Case) : Bool :=
  employerCovered c && employeeEligible c &&
  decide (c.minutesTakenThisYear + c.minutesRequested ≤ 2400) &&
  (match c.purpose with
   | Purpose.schoolActivity =>
       c.gaveReasonableNotice &&
       decide (c.minutesPlannedTakenThisMonth + c.minutesRequested ≤ 480) &&
       !otherParentBlocks c
   | Purpose.emergency => c.gaveEmergencyNotice && validEmergencyCause c
   | Purpose.other => false)

/-- Most minutes of protected time off still available this year for the requested purpose: 2400 minus time taken, and for a planned absence also limited by 480 minutes per month minus planned time taken this month. Unit: minutes. 0 if the employee or employer is not covered. Does not apply conditions on notice. -/
/-
"up to 40 hours each year" and "shall not exceed eight hours in any calendar month of the year" (for
planned absences only). The emergency cause is not checked here (see the open points above).
-/
def maxProtectedMinutesRemaining (c : Case) : Nat :=
  if employerCovered c && employeeEligible c then
    (match c.purpose with
     | Purpose.schoolActivity =>
         Nat.min (2400 - c.minutesTakenThisYear) (480 - c.minutesPlannedTakenThisMonth)
     | Purpose.emergency => 2400 - c.minutesTakenThisYear
     | Purpose.other => 0)
  else 0

def pBase : Case :=
  { employeesAtLocation := 25, gaveReasonableNotice := true, minutesRequested := 60 }

#guard protectedTimeOff pBase = true
#guard protectedTimeOff { pBase with employeesAtLocation := 24 } = false
#guard protectedTimeOff { pBase with gaveReasonableNotice := false } = false
#guard protectedTimeOff { pBase with minutesTakenThisYear := 2340 } = true
#guard protectedTimeOff { pBase with minutesTakenThisYear := 2341 } = false
#guard protectedTimeOff { pBase with minutesPlannedTakenThisMonth := 420 } = true
#guard protectedTimeOff { pBase with minutesPlannedTakenThisMonth := 421 } = false
#guard protectedTimeOff { pBase with employeeIsParent := false } = false
#guard protectedTimeOff { pBase with employeeIsParent := false, employeeIsLicensedChildCareProvider := true } = true
#guard protectedTimeOff { pBase with parentOfK12Child := false } = false
#guard protectedTimeOff { pBase with parentOfK12Child := false, parentOfChildWithLicensedProvider := true } = true
#guard protectedTimeOff { pBase with otherParentGaveNoticeFirst := true, otherParentAbsenceSimultaneous := true } = false
#guard protectedTimeOff { pBase with otherParentGaveNoticeFirst := true, otherParentAbsenceSimultaneous := true, employerApprovedSimultaneous := true } = true
#guard protectedTimeOff { pBase with otherParentGaveNoticeFirst := true } = true
#guard protectedTimeOff { pBase with purpose := Purpose.emergency, gaveEmergencyNotice := true, emergencyCause := EmergencyCause.closure, minutesPlannedTakenThisMonth := 480 } = true
#guard protectedTimeOff { pBase with purpose := Purpose.emergency, gaveEmergencyNotice := true, emergencyCause := EmergencyCause.otherCause } = false
#guard protectedTimeOff { pBase with purpose := Purpose.emergency, emergencyCause := EmergencyCause.behavior } = false
#guard protectedTimeOff { pBase with purpose := Purpose.other } = false
#guard maxProtectedMinutesRemaining pBase = 480
#guard maxProtectedMinutesRemaining { pBase with minutesTakenThisYear := 2300 } = 100
#guard maxProtectedMinutesRemaining { pBase with minutesPlannedTakenThisMonth := 400 } = 80
#guard maxProtectedMinutesRemaining { pBase with purpose := Purpose.emergency } = 2400
#guard maxProtectedMinutesRemaining { pBase with employeesAtLocation := 24 } = 0
#guard maxProtectedMinutesRemaining { pBase with minutesTakenThisYear := 3000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 25 employees, 8 hours planned (P01 P02 P03): at both limits
#guard (protectedTimeOff {employeesAtLocation := 25, gaveReasonableNotice := true, minutesRequested := 480} == true)

-- 24 employees (P01): under 25
#guard (protectedTimeOff {employeesAtLocation := 24, gaveReasonableNotice := true, minutesRequested := 60} == false)

-- 26 employees (P01): over 25
#guard (protectedTimeOff {employeesAtLocation := 26, gaveReasonableNotice := true, minutesRequested := 60} == true)

-- planned 481 minutes (P03): over 8 hours/month
#guard (protectedTimeOff {employeesAtLocation := 25, gaveReasonableNotice := true, minutesRequested := 481} == false)

-- month 240 + 241 (P03): 481 > 480
#guard (protectedTimeOff {employeesAtLocation := 25, gaveReasonableNotice := true, minutesPlannedTakenThisMonth := 240, minutesRequested := 241} == false)

-- month 240 + 240 (P03): 480 exactly
#guard (protectedTimeOff {employeesAtLocation := 25, gaveReasonableNotice := true, minutesPlannedTakenThisMonth := 240, minutesRequested := 240} == true)

-- year 2000 + 400 (P01): 2400 exactly
#guard (protectedTimeOff {employeesAtLocation := 25, gaveReasonableNotice := true, minutesTakenThisYear := 2000, minutesRequested := 400} == true)

-- year 2000 + 401 (P01): 2401 > 2400
#guard (protectedTimeOff {employeesAtLocation := 25, gaveReasonableNotice := true, minutesTakenThisYear := 2000, minutesRequested := 401} == false)

-- planned without notice (P02): reasonable notice required
#guard (protectedTimeOff {employeesAtLocation := 25, gaveReasonableNotice := false, minutesRequested := 60} == false)

-- emergency 600 min, no monthly cap (P04 P18): 8-hour cap only for (A)
#guard (protectedTimeOff {employeesAtLocation := 25, purpose := Purpose.emergency, emergencyCause := EmergencyCause.behavior, gaveEmergencyNotice := true, minutesPlannedTakenThisMonth := 480, minutesRequested := 600} == true)

-- emergency 2000 + 401 (P01 P04): yearly cap applies
#guard (protectedTimeOff {employeesAtLocation := 25, purpose := Purpose.emergency, emergencyCause := EmergencyCause.naturalDisaster, gaveEmergencyNotice := true, minutesTakenThisYear := 2000, minutesRequested := 401} == false)

-- emergency without notice (P04): notice required
#guard (protectedTimeOff {employeesAtLocation := 25, purpose := Purpose.emergency, emergencyCause := EmergencyCause.closure, gaveEmergencyNotice := false, minutesRequested := 60} == false)

-- emergency other cause (P16): not a listed cause
#guard (protectedTimeOff {employeesAtLocation := 25, purpose := Purpose.emergency, emergencyCause := EmergencyCause.otherCause, gaveEmergencyNotice := true, minutesRequested := 60} == false)

-- emergency pickup request (P17): listed cause
#guard (protectedTimeOff {employeesAtLocation := 25, purpose := Purpose.emergency, emergencyCause := EmergencyCause.pickupRequestOrPolicy, gaveEmergencyNotice := true, minutesRequested := 60} == true)

-- other purpose (P01): not a listed purpose
#guard (protectedTimeOff {employeesAtLocation := 25, purpose := Purpose.other, gaveReasonableNotice := true, gaveEmergencyNotice := true, minutesRequested := 60} == false)

-- other parent first, simultaneous, unapproved (P05): needs approval
#guard (protectedTimeOff {employeesAtLocation := 25, gaveReasonableNotice := true, minutesRequested := 60, otherParentGaveNoticeFirst := true, otherParentAbsenceSimultaneous := true} == false)

-- other parent first, simultaneous, approved (P05): approved
#guard (protectedTimeOff {employeesAtLocation := 25, gaveReasonableNotice := true, minutesRequested := 60, otherParentGaveNoticeFirst := true, otherParentAbsenceSimultaneous := true, employerApprovedSimultaneous := true} == true)

-- other parent first, not simultaneous (P05): no conflict
#guard (protectedTimeOff {employeesAtLocation := 25, gaveReasonableNotice := true, minutesRequested := 60, otherParentGaveNoticeFirst := true, otherParentAbsenceSimultaneous := false} == true)

-- licensed provider employee, not parent (P01): licensed provider covered
#guard (protectedTimeOff {employeesAtLocation := 25, employeeIsParent := false, parentOfK12Child := false, employeeIsLicensedChildCareProvider := true, gaveReasonableNotice := true, minutesRequested := 60} == true)

-- not eligible (P01 P15): no K-12 child, no provider
#guard (protectedTimeOff {employeesAtLocation := 25, employeeIsParent := true, parentOfK12Child := false, gaveReasonableNotice := true, minutesRequested := 60} == false)

-- max planned limited by year (P01 P03): min(2400-2200, 480-100)=200
#guard (maxProtectedMinutesRemaining {employeesAtLocation := 25, minutesTakenThisYear := 2200, minutesPlannedTakenThisMonth := 100} == 200)

-- max planned limited by month (P03): min(2400, 380)
#guard (maxProtectedMinutesRemaining {employeesAtLocation := 25, minutesPlannedTakenThisMonth := 100} == 380)

-- max emergency (P01 P04): only yearly cap
#guard (maxProtectedMinutesRemaining {employeesAtLocation := 25, purpose := Purpose.emergency, emergencyCause := EmergencyCause.behavior, minutesTakenThisYear := 2000, minutesPlannedTakenThisMonth := 480} == 400)

-- max small employer (P01): not covered
#guard (maxProtectedMinutesRemaining {employeesAtLocation := 24} == 0)

end CaliforniaLaw.LAB.S230_8
