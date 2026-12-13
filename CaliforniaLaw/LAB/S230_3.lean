/-!
# Labor Code § 230.3

Status: **passed**

## The law

Stats. 2014, Ch. 343, Sec. 1 (AB 2536, 2013-14 session). In force from 2015-01-01.

**P01** (a) An employer shall not discharge or in any manner discriminate against an employee for taking time off to perform emergency duty as a volunteer firefighter, a reserve peace officer, or emergency rescue personnel.

**P02** (b) An employee who is discharged, threatened with discharge, demoted, suspended, or in any other manner discriminated against in the terms and conditions of employment by his or her employer because the employee has taken time off to perform emergency duty as a volunteer firefighter, a reserve peace officer, or emergency rescue personnel shall be entitled to reinstatement and reimbursement for lost wages and work benefits caused by the
acts of the employer.

**P03** Any employer who willfully refuses to rehire, promote, or otherwise restore an employee or former employee who has been determined to be eligible for rehiring or promotion by a grievance procedure, arbitration, or hearing authorized by law, is guilty of a misdemeanor.

**P04** (c) (1) Subdivisions (a) and (b) of this section shall not apply to
any public safety agency or provider of emergency medical services if, as determined by the employer, the employee’s absence would hinder the availability of public safety or emergency medical services.

**P05** (2) An employee who is a health care provider shall notify his or her employer at the time the employee becomes designated as emergency rescue personnel and when the employee is notified that he or she will be deployed as a result of that designation.

**P06** (d) (1) For purposes of this section, “volunteer firefighter” shall have the same meaning as the term “volunteer” in Section 50952 of the Government Code.

**P07** (2) For
purposes of this section, “emergency rescue personnel” means any person who is an officer, employee, or member of a fire department or fire protection or firefighting agency of the federal government, the State of California, a city, county, city and county, district, or other public or municipal corporation or political subdivision of this state, or of a sheriff’s department, police department, or a private fire department, or of a disaster medical response entity sponsored or requested by this state, whether that person is a volunteer or partly paid or fully paid, while he or she is actually engaged in providing emergency services as defined by Section 1799.107 of the Health and Safety Code.

**P08** (3) For purposes of this section, “health care provider” means any person licensed or
certified pursuant to Division 2 (commencing with Section 500) of the Business and Professions Code, or licensed pursuant to the Osteopathic Initiative Act, or the Chiropractic Initiative Act.
-/

/-!
## Choices made where the text is open

- (c)(1) "if, as determined by the employer": I require both that the employer is a public safety agency or EMS provider and that it determined the absence would hinder availability. The text does not say whether a court may review that determination, or whether it must be reasonable or made at the time. I took the employer's own determination as given.
- (c)(1) exempts such employers from both (a) and (b). I applied it to the whole result, so the reinstatement remedy also falls away. Confirm.
- Reserve peace officers: the text has no "actually engaged" limit for them, but "emergency duty" is used in (a). I require tookTimeOffForDuty for every kind of duty.
- "Volunteer firefighter" meaning comes from Gov. Code 50952, and "emergency services" from Health and Safety Code 1799.107. Both are other sections and are taken as already decided in the duty field.
- Subdivision (b) also covers "threatened with discharge" and similar acts; the header folds these into one field with (a). Also "because" is read as the cause of the action.
-/

/-!
## Points a checker marked as unclear or missing

- the P07 'actually engaged in providing emergency services' condition and the P06 Gov Code 50952 definition are folded into input booleans.
-/

namespace CaliforniaLaw.LAB.S230_3

/-- The kind of emergency duty the employee took time off for (P01, P06, P07). -/
inductive DutyKind where
  /-- Volunteer firefighter, as "volunteer" in Gov. Code 50952 (P01, P06). -/
  | volunteerFirefighter
  /-- Reserve peace officer (P01). -/
  | reservePeaceOfficer
  /-- Emergency rescue personnel actually engaged in providing emergency services (P07). -/
  | emergencyRescuePersonnel
  /-- Any other kind of time off; not covered. -/
  | other
  deriving DecidableEq, Repr

/-- The facts of one employee's time off and the employer's response. -/
structure Case where
  /-- What kind of emergency duty the employee took time off to perform (P01). -/
  duty : DutyKind := DutyKind.other
  /-- The employee was actually performing emergency duty during the time off (P01, P07). -/
  tookTimeOffForDuty : Bool := false
  /-- The employer discharged, threatened to discharge, demoted, suspended, or otherwise discriminated against the employee in terms and conditions because of that time off (P01, P02). -/
  adverseActionBecauseOfTimeOff : Bool := false
  /-- The employer is a public safety agency or provider of emergency medical services (P04). -/
  employerIsPublicSafetyOrEMS : Bool := false
  /-- The employer determined that the employee's absence would hinder availability of public safety or emergency medical services (P04). -/
  employerDeterminedAbsenceHinders : Bool := false
  deriving DecidableEq, Repr

/-- True if the employer's adverse action is prohibited by subdivision (a) and the employee is entitled to reinstatement and reimbursement of lost wages and benefits (P01, P02, P04). False otherwise. Does NOT cover the misdemeanor for refusing to rehire (P03), the health care provider notice duty (P05), or amounts of wages. -/
-- (a) "An employer shall not discharge or in any manner discriminate against an employee for taking
-- time off to perform emergency duty as a volunteer firefighter, a reserve peace officer, or
-- emergency rescue personnel."
-- (c)(1) "Subdivisions (a) and (b) of this section shall not apply to any public safety agency or
-- provider of emergency medical services if, as determined by the employer, the employee's absence
-- would hinder the availability of public safety or emergency medical services."
-- The exception needs both: the employer is such an agency or provider AND it determined that the
-- absence would hinder availability.
def protectedFromAdverseAction (c : Case) : Bool :=
  let coveredDuty := match c.duty with
    | DutyKind.other => false
    | _ => true
  coveredDuty && c.tookTimeOffForDuty && c.adverseActionBecauseOfTimeOff &&
    !(c.employerIsPublicSafetyOrEMS && c.employerDeterminedAbsenceHinders)

#guard protectedFromAdverseAction { duty := DutyKind.volunteerFirefighter, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true } == true
#guard protectedFromAdverseAction { duty := DutyKind.reservePeaceOfficer, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true } == true
#guard protectedFromAdverseAction { duty := DutyKind.emergencyRescuePersonnel, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true } == true
#guard protectedFromAdverseAction { duty := DutyKind.other, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true } == false
#guard protectedFromAdverseAction { duty := DutyKind.volunteerFirefighter, tookTimeOffForDuty := false, adverseActionBecauseOfTimeOff := true } == false
#guard protectedFromAdverseAction { duty := DutyKind.volunteerFirefighter, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := false } == false
#guard protectedFromAdverseAction { duty := DutyKind.volunteerFirefighter, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true, employerIsPublicSafetyOrEMS := true, employerDeterminedAbsenceHinders := true } == false
#guard protectedFromAdverseAction { duty := DutyKind.volunteerFirefighter, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true, employerIsPublicSafetyOrEMS := true, employerDeterminedAbsenceHinders := false } == true
#guard protectedFromAdverseAction { duty := DutyKind.volunteerFirefighter, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true, employerIsPublicSafetyOrEMS := false, employerDeterminedAbsenceHinders := true } == true
#guard protectedFromAdverseAction {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- volunteer firefighter discharged (P01 P02): protected; reinstatement and reimbursement
#guard (protectedFromAdverseAction {duty := DutyKind.volunteerFirefighter, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true} == true)

-- reserve peace officer (P01 P02): listed duty
#guard (protectedFromAdverseAction {duty := DutyKind.reservePeaceOfficer, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true} == true)

-- emergency rescue personnel (P01 P02 P07): listed duty
#guard (protectedFromAdverseAction {duty := DutyKind.emergencyRescuePersonnel, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true} == true)

-- other kind of time off (P01): not emergency duty of listed kind
#guard (protectedFromAdverseAction {duty := DutyKind.other, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true} == false)

-- no adverse action (P01 P02): nothing to remedy
#guard (protectedFromAdverseAction {duty := DutyKind.volunteerFirefighter, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := false} == false)

-- not time off for duty (P01): protection is for time off to perform emergency duty
#guard (protectedFromAdverseAction {duty := DutyKind.volunteerFirefighter, tookTimeOffForDuty := false, adverseActionBecauseOfTimeOff := true} == false)

-- public safety employer, absence hinders (P04): (a) and (b) do not apply
#guard (protectedFromAdverseAction {duty := DutyKind.volunteerFirefighter, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true, employerIsPublicSafetyOrEMS := true, employerDeterminedAbsenceHinders := true} == false)

-- public safety employer, no determination (P04): exception needs the employer's determination
#guard (protectedFromAdverseAction {duty := DutyKind.volunteerFirefighter, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true, employerIsPublicSafetyOrEMS := true, employerDeterminedAbsenceHinders := false} == true)

-- private employer claims absence hinders (P04): exception only for public safety agencies or EMS providers
#guard (protectedFromAdverseAction {duty := DutyKind.reservePeaceOfficer, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true, employerIsPublicSafetyOrEMS := false, employerDeterminedAbsenceHinders := true} == true)

-- EMS employer, rescue personnel, hinders (P04): exception applies
#guard (protectedFromAdverseAction {duty := DutyKind.emergencyRescuePersonnel, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true, employerIsPublicSafetyOrEMS := true, employerDeterminedAbsenceHinders := true} == false)

-- public safety employer, reserve officer, hinders (P04): exception applies
#guard (protectedFromAdverseAction {duty := DutyKind.reservePeaceOfficer, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true, employerIsPublicSafetyOrEMS := true, employerDeterminedAbsenceHinders := true} == false)

-- empty case (P01): no covered duty, no action
#guard (protectedFromAdverseAction {} == false)

-- other duty, public safety employer, no determination (P01): not covered duty
#guard (protectedFromAdverseAction {duty := DutyKind.other, tookTimeOffForDuty := true, adverseActionBecauseOfTimeOff := true, employerIsPublicSafetyOrEMS := true} == false)

end CaliforniaLaw.LAB.S230_3
