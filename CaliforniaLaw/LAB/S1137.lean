/-!
# Labor Code § 1137

Status: **passed**

## The law

Stats. 2024, Ch. 670, Sec. 1 (SB 399, 2023-24 session). In force from 2025-01-01.

**P01** (a) This chapter shall be known, and may be cited, as the “California Worker Freedom from Employer Intimidation Act.”

**P02** (b) As used in this section, the following definitions apply:

**P03** (1) “Employee” means any individual who performs services for and under the control and direction of an employer for wages or other remuneration.

**P04** (2) “Employer” means any individual, partnership, association, corporation, or any agent, representative, designee, or person or group of persons acting directly or indirectly on behalf of or in the interest of an employer with the
employer’s consent and shall include all branches of state government, or the several counties, cities and counties, and municipalities thereof, or any other political subdivision of the state, or a school district, or any special district, or any authority, commission, or board or any other agency or instrumentality thereof.

**P05** (3) “Political matters” means matters relating to elections for political office, political parties, legislation, regulation, and the decision to join or support any political party or political or labor organization.

**P06** (4) “Religious matters” means matters relating to religious affiliation and practice and the decision to join or support any religious organization or association.

**P07** (c) An
employer, except as provided in subdivisions (g) and (h), shall not subject, or threaten to subject, an employee to discharge, discrimination, retaliation, or any other adverse action because the employee declines to attend an employer-sponsored meeting or affirmatively declines to participate in, receive, or listen to any communications with the employer or its agents or representatives, the purpose of which is to communicate the employer’s opinion about religious or political matters.

**P08** An employee who is working at the time of the meeting and elects not to attend a meeting described in this subdivision shall continue to be paid while the meeting is held.

**P09** (d) In addition to any other remedy, an employer who violates this section shall be subject to a civil penalty of five hundred dollars ($500) per employee for each violation.

**P10** (e) The Labor Commissioner may enforce this section, including investigating an alleged violation, and ordering appropriate temporary relief to mitigate a violation or maintain the status quo pending the completion of a full investigation or hearing through the procedures set forth in Section 98.3, 98.7, 98.74, or 1197.1, including issuing a citation against an employer who violates this section and filing a civil action.

**P11** If a citation is issued, the procedures for issuing, contesting, and enforcing judgments for citations and civil penalties issued by the Labor Commissioner shall be the same as those set
out in Section 98.74 or 1197.1, as applicable.

**P12** (f) (1) Alternatively to subdivision (e), any employee who
has suffered a violation of subdivision (c) may bring a civil action in a court of competent jurisdiction for damages caused by that adverse action, including punitive
damages.

**P13** (2) In any civil action brought pursuant to paragraph (1), an employee or their exclusive representative may petition the superior court in any county wherein the violation in question is alleged to have occurred, or wherein the person resides or transacts business, for appropriate temporary or preliminary injunctive relief.

**P14** (g) This section does not prohibit any of the following:

**P15** (1) An employer from communicating to its employees any
information that the employer is required by law to communicate, but only to the extent of that legal requirement.

**P16** (2) An employer from communicating to its employees any information that is necessary for those employees to perform their job duties.

**P17** (3) An institution of higher education, or any agent, representative, or designee of that institution, from meeting with or participating in any communications with its employees that are part of coursework, any symposia, or an academic program at that institution.

**P18** (4) An employer that is a public entity from communicating to its employees any information related to a policy of the public entity or any law or
regulation that the public entity is responsible for administering.

**P19** (h) This section does not apply to any of the following:

**P20** (1) A religious corporation, entity, association, educational institution, or society that is exempt from the requirements of Title VII of the Civil Rights Act of 1964 (Public Law 88-352) pursuant to 42 U.S.C. 2000e-1(a) or is exempt from employment discrimination protections of state law, including, but not limited to, subdivision (d) of Section 12926 of the Government Code, except as
provided in Section 12926.2 of the Government Code, and subdivision (d) of Section 98.6 of the Labor Code, with respect to speech on religious matters to employees who perform work connected with the activities undertaken by that religious corporation, entity, association, educational institution, or society.

**P21** (2) A political organization or party requiring its employees to attend an employer-sponsored meeting or to participate in any communications with the employer or its agents or representatives, the purpose of which is to communicate the employer’s political tenets or purposes.

**P22** (3) An educational institution requiring a student or instructor to attend lectures on political or religious matters that are part of the regular coursework at the institution.

**P23** (4) A nonprofit, tax-exempt training program requiring a student or instructor to attend classroom instruction, complete fieldwork, or perform community service hours on political or religious matters as it relates to the mission of the training program or sponsor.

**P24** (5) An employer requiring employees to undergo training to comply with the employer’s legal obligations, including obligations under civil rights laws and occupational safety and health laws.

**P25** (6) A public employer holding a new employee orientation, as defined in Section 3555.5 of the Government Code, or a provider holding an orientation as described in Section 12301.24 of the Welfare and Institutions Code.

**P26** (i) The provisions of this section are severable.

**P27** If any provision of this section or its application is held invalid, that invalidity shall not affect other provisions or applications that can be given effect without the invalid provision or application.
-/

/-!
## Choices made where the text is open

- P07 "except as provided in subdivisions (g) and (h)": read as any one exception from either subdivision is enough. Plainest reading.
- P20: the religious exemption turns on other laws (Title VII, Gov. Code 12926 and 12926.2, Lab. Code 98.6) and has an "except as provided in Section 12926.2" clause. It is taken as given facts (religiousEntityExempt). A person should decide whether that clause needs its own fact.
- P20: the exemption covers only speech on religious matters to connected employees; political speech by such an employer stays covered. Modelled that way.
- P08: pay applies when the employee is working, declined, and the meeting is of the (c) kind, even with no adverse action. The date gate and the (g)/(h) exceptions are applied to P08 too, because they say "this section".
- P08: the "Does NOT depend on adverse action" reading follows the header; "working at the time" is a yes/no fact.
- P09: "per employee for each violation" is counted by the caller as the number of (employee, violation) pairs.
- P15: "only to the extent of that legal requirement" is a yes/no fact in the header; a communication partly required and partly not is not modelled.
- P07: the date gate uses the conduct date (adverse action or threat), not the date of the meeting.
- Whether the (g) "does not prohibit ... communicating" exceptions also remove the P08 duty to keep paying a working employee who skips the meeting (the (h) exceptions clearly do, since the section "does not apply").
- Educational institution (P22) and nonprofit training program (P23) exceptions apply to students or instructors; whether an employee who is not an instructor is covered is not settled.
- Penalty when a violation occurs but employeeViolationCount is 0.
-/

/-!
## Points a checker marked as unclear or missing

- mustContinuePay (P08) is switched off by the (g) exceptions. (g) says only that the section 'does not prohibit' those communications, and P08 is a pay duty rather than a prohibition. In practice, though, a meeting conveying legally required or job-necessary information is unlikely to be a 'meeting described in this subdivision', so this is a fair reading.
- the in-force check uses year >= 2025, and conduct before 2025-01-01 is outside the section. The section gives no retroactivity rule.
- P20's carve-back 'except as provided in Section 12926.2 of the Government Code' cannot be expressed; the caller must account for it in religiousEntityExempt.
- the remedies in P10-P13 (Labor Commissioner enforcement, a private action with punitive damages, and injunctive relief) are not modelled.
-/

namespace CaliforniaLaw.LAB.S1137

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an employer-sponsored meeting or communication on religious or political matters (LAB 1137, in force from 2025-01-01). -/
structure Case where
  /-- Date of the employer's adverse action or threat (P07). The section is in force only from 2025-01-01; conduct before that date is not covered. -/
  conductDate : Date := { year := 2025, month := 1, day := 1 }
  /-- The person is an employee: performs services for and under the control and direction of an employer for wages or other remuneration (P03). -/
  isEmployee : Bool := true
  /-- The actor is an "employer" as defined, including agents and government bodies (P04). -/
  isEmployer : Bool := true
  /-- The thing the employee declined is an employer-sponsored meeting (P07, P08). False if it was only some other communication (for example an email or video) the employee declined to receive or listen to. -/
  declinedThingIsMeeting : Bool := true
  /-- The meeting or communication is employer-sponsored or with the employer or its agents or representatives (P07). -/
  employerSponsoredOrCommunication : Bool := true
  /-- Its purpose is to communicate the employer's opinion about religious or political matters (P05, P06, P07). -/
  purposeIsEmployerOpinionOnReligiousOrPolitical : Bool := false
  /-- The employee declined to attend, or affirmatively declined to participate in, receive or listen to it (P07). -/
  employeeDeclined : Bool := false
  /-- The employer subjected or threatened to subject the employee to discharge, discrimination, retaliation or other adverse action (P07). -/
  adverseActionOrThreat : Bool := false
  /-- The adverse action or threat was because of the employee's declining (P07). -/
  becauseOfDeclining : Bool := false
  /-- The employee was working at the time of the meeting (P08). -/
  employeeWorkingAtMeetingTime : Bool := false
  /-- The communication was information the employer is required by law to communicate, and only to the extent of that requirement (P15). -/
  communicationLegallyRequired : Bool := false
  /-- The communication was information necessary for employees to perform their job duties (P16). -/
  necessaryForJobDuties : Bool := false
  /-- An institution of higher education (or its agent) meeting with employees as part of coursework, a symposium or an academic program (P17). -/
  higherEdCoursework : Bool := false
  /-- A public-entity employer communicating information about its policy or a law or regulation it administers (P18). -/
  publicEntityPolicyInformation : Bool := false
  /-- The employer is a religious corporation, entity, association, educational institution or society exempt from Title VII or state employment discrimination protections as described in P20 (P20). -/
  religiousEntityExempt : Bool := false
  /-- The speech is on religious matters to employees who perform work connected with that religious entity's activities (P20). Only matters together with religiousEntityExempt. -/
  religiousSpeechToConnectedEmployees : Bool := false
  /-- The employer is a political organization or party requiring employees to attend or participate in communications on its political tenets or purposes (P21). -/
  politicalOrganizationRequiringAttendance : Bool := false
  /-- An educational institution requiring a student or instructor to attend lectures on political or religious matters that are part of regular coursework (P22). -/
  educationalRegularCoursework : Bool := false
  /-- A nonprofit, tax-exempt training program requiring a student or instructor to attend instruction, fieldwork or service hours on political or religious matters related to its mission (P23). -/
  nonprofitTrainingProgram : Bool := false
  /-- The employer requires training to comply with its legal obligations, such as civil rights or occupational safety and health laws (P24). -/
  legalComplianceTraining : Bool := false
  /-- A public employer's new employee orientation (Gov. Code 3555.5) or a provider's orientation under Welf. & Inst. Code 12301.24 (P25). -/
  qualifyingOrientation : Bool := false
  /-- Total number of (employee, violation) pairs, for the civil penalty (P09). Count each employee once for each violation against them: one violation against each of 10 employees is 10; two violations against one employee is 2. Do NOT enter just the number of incidents. -/
  employeeViolationCount : Nat := 0
  deriving DecidableEq, Repr

/-- True if the employer violates subdivision (c) (P07): on or after 2025-01-01, employer subjects or threatens an employee to adverse action because the employee declined a meeting or communication whose purpose is the employer's opinion on religious or political matters, and none of the exceptions in (g) or (h) (P14-P25) applies. -/
-- P07: "An employer, except as provided in subdivisions (g) and (h), shall not subject, or
-- threaten to subject, an employee to discharge, discrimination, retaliation, or any other
-- adverse action because the employee declines to attend an employer-sponsored meeting or
-- affirmatively declines to participate in, receive, or listen to any communications with the
-- employer or its agents or representatives, the purpose of which is to communicate the
-- employer's opinion about religious or political matters."
-- (g) "This section does not prohibit": legally required information (only to that extent),
-- information needed for job duties, higher-education coursework, public-entity policy info.
-- (h) "This section does not apply to": the religious exemption (only for speech on religious
-- matters to connected employees), political organizations, educational regular coursework,
-- nonprofit training programs, legal-compliance training, and listed orientations.
-- "and" in "(g) and (h)" is read as: any one exception in either is enough.
-- Date: the section is in force from 2025-01-01, the first day of the year, so year >= 2025.
def violationOccurs (c : Case) : Bool :=
  let inForce : Bool := decide (c.conductDate.year ≥ 2025)
  let exempt : Bool :=
    c.communicationLegallyRequired || c.necessaryForJobDuties || c.higherEdCoursework
      || c.publicEntityPolicyInformation
      || (c.religiousEntityExempt && c.religiousSpeechToConnectedEmployees)
      || c.politicalOrganizationRequiringAttendance || c.educationalRegularCoursework
      || c.nonprofitTrainingProgram || c.legalComplianceTraining || c.qualifyingOrientation
  inForce && c.isEmployee && c.isEmployer && c.employerSponsoredOrCommunication
    && c.purposeIsEmployerOpinionOnReligiousOrPolitical && c.employeeDeclined
    && c.adverseActionOrThreat && c.becauseOfDeclining && !exempt

/-- Civil penalty in cents payable by the employer: 50000 (five hundred dollars) times employeeViolationCount (P09), if a violation occurred; 0 otherwise. Does NOT cover damages or other remedies. -/
-- P09: "an employer who violates this section shall be subject to a civil penalty of five
-- hundred dollars ($500) per employee for each violation."
def civilPenaltyCents (c : Case) : Nat :=
  if violationOccurs c then 50000 * c.employeeViolationCount else 0

/-- True if an employee who is working at the time and elects not to attend a covered employer-sponsored meeting must continue to be paid while it is held (P08); false when the declined thing is not a meeting, the meeting is not of the (c) kind, the employee was not working or did not decline, the conduct predates 2025-01-01, or an exception in (g) or (h) applies. Does NOT depend on whether an adverse action was taken. -/
-- P08: "An employee who is working at the time of the meeting and elects not to attend a
-- meeting described in this subdivision shall continue to be paid while the meeting is held."
-- "Meeting described in this subdivision" = employer-sponsored meeting whose purpose is the
-- employer's opinion on religious or political matters. No adverse action needed.
def mustContinuePay (c : Case) : Bool :=
  let inForce : Bool := decide (c.conductDate.year ≥ 2025)
  let exempt : Bool :=
    c.communicationLegallyRequired || c.necessaryForJobDuties || c.higherEdCoursework
      || c.publicEntityPolicyInformation
      || (c.religiousEntityExempt && c.religiousSpeechToConnectedEmployees)
      || c.politicalOrganizationRequiringAttendance || c.educationalRegularCoursework
      || c.nonprofitTrainingProgram || c.legalComplianceTraining || c.qualifyingOrientation
  inForce && c.isEmployee && c.isEmployer && c.declinedThingIsMeeting
    && c.employerSponsoredOrCommunication && c.purposeIsEmployerOpinionOnReligiousOrPolitical
    && c.employeeDeclined && c.employeeWorkingAtMeetingTime && !exempt

-- violation: all (c) elements present
#guard violationOccurs { purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true }
-- date boundary: 2024-12-31 not covered, 2025-01-01 covered
#guard !violationOccurs { conductDate := { year := 2024, month := 12, day := 31 }, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true }
#guard violationOccurs { conductDate := { year := 2025, month := 1, day := 1 }, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true }
-- missing causation
#guard !violationOccurs { purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := false }
-- exceptions
#guard !violationOccurs { purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true, communicationLegallyRequired := true }
#guard violationOccurs { purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true, religiousEntityExempt := true }
#guard !violationOccurs { purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true, religiousEntityExempt := true, religiousSpeechToConnectedEmployees := true }
#guard !violationOccurs { purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true, legalComplianceTraining := true }
-- penalty
#guard civilPenaltyCents { purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true, employeeViolationCount := 3 } = 150000
#guard civilPenaltyCents { employeeViolationCount := 3 } = 0
-- pay during meeting
#guard mustContinuePay { purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, employeeWorkingAtMeetingTime := true }
#guard !mustContinuePay { purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, employeeWorkingAtMeetingTime := false }
#guard !mustContinuePay { purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, employeeWorkingAtMeetingTime := true, declinedThingIsMeeting := false }
#guard !mustContinuePay { conductDate := { year := 2024, month := 12, day := 31 }, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, employeeWorkingAtMeetingTime := true }
#guard !mustContinuePay { purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, employeeWorkingAtMeetingTime := true, nonprofitTrainingProgram := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic violation on effective date (P07): adverse action for declining a political/religious opinion meeting, 2025-01-01
#guard (violationOccurs {purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == true)

-- conduct day before effective date (P07): section in force from 2025-01-01
#guard (violationOccurs {conductDate := {year := 2024, month := 12, day := 31}, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == false)

-- conduct day after effective date (P07): in force
#guard (violationOccurs {conductDate := {year := 2025, month := 1, day := 2}, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == true)

-- declined an email, not a meeting (P07): declining to receive or listen to communications is also protected
#guard (violationOccurs {declinedThingIsMeeting := false, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == true)

-- no adverse action (P07): no adverse action or threat
#guard (violationOccurs {purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := false, becauseOfDeclining := true} == false)

-- adverse action not because of declining (P07): must be because the employee declined
#guard (violationOccurs {purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := false} == false)

-- purpose not political or religious opinion (P07): only opinion meetings on religious/political matters
#guard (violationOccurs {purposeIsEmployerOpinionOnReligiousOrPolitical := false, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == false)

-- not an employee (P03 P07): protects employees only
#guard (violationOccurs {isEmployee := false, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == false)

-- legally required communication (P07 P15): exception (g)(1)
#guard (violationOccurs {communicationLegallyRequired := true, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == false)

-- necessary for job duties (P07 P16): exception (g)(2)
#guard (violationOccurs {necessaryForJobDuties := true, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == false)

-- higher ed coursework (P07 P17): exception (g)(3)
#guard (violationOccurs {higherEdCoursework := true, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == false)

-- public entity policy information (P07 P18): exception (g)(4)
#guard (violationOccurs {publicEntityPolicyInformation := true, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == false)

-- exempt religious entity, religious speech to connected employees (P07 P20): exception (h)(1)
#guard (violationOccurs {religiousEntityExempt := true, religiousSpeechToConnectedEmployees := true, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == false)

-- exempt religious entity, other speech (P07 P20): (h)(1) only covers religious speech to connected employees
#guard (violationOccurs {religiousEntityExempt := true, religiousSpeechToConnectedEmployees := false, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == true)

-- political organization (P07 P21): exception (h)(2)
#guard (violationOccurs {politicalOrganizationRequiringAttendance := true, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == false)

-- legal compliance training (P07 P24): exception (h)(5)
#guard (violationOccurs {legalComplianceTraining := true, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == false)

-- qualifying orientation (P07 P25): exception (h)(6)
#guard (violationOccurs {qualifyingOrientation := true, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true} == false)

-- penalty 3 employee-violations (P09): 3 x $500
#guard (civilPenaltyCents {purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true, employeeViolationCount := 3} == 150000)

-- penalty 1 employee-violation (P09): $500
#guard (civilPenaltyCents {purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := true, becauseOfDeclining := true, employeeViolationCount := 1} == 50000)

-- no violation, no penalty (P09): no violation
#guard (civilPenaltyCents {purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, adverseActionOrThreat := false, becauseOfDeclining := true, employeeViolationCount := 3} == 0)

-- working employee skips covered meeting (P08): continue to be paid even without adverse action
#guard (mustContinuePay {purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, employeeWorkingAtMeetingTime := true} == true)

-- not working at meeting time (P08): only employees working at the time
#guard (mustContinuePay {purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, employeeWorkingAtMeetingTime := false} == false)

-- pay: declined thing not a meeting (P08): P08 is about meetings
#guard (mustContinuePay {declinedThingIsMeeting := false, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, employeeWorkingAtMeetingTime := true} == false)

-- pay: (h) exception applies (P08 P19 P25): section does not apply
#guard (mustContinuePay {qualifyingOrientation := true, purposeIsEmployerOpinionOnReligiousOrPolitical := true, employeeDeclined := true, employeeWorkingAtMeetingTime := true} == false)

end CaliforniaLaw.LAB.S1137
