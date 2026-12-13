/-!
# Labor Code § 750.5

Status: **passed**

## The law

Stats. 1995, Ch. 903, Sec. 2 (AB 739, 1995-96 session). In force from 1996-01-01.

**P01** Notwithstanding Section 750, an employee may be employed for a period that exceeds eight hours within a 24-hour period, under the circumstances specified in subdivision (a), (b), or (c), as follows:

**P02** (a) If the employer and a labor organization representing employees of the employer have entered into a valid collective bargaining agreement that expressly provides for the wages, hours of work, and working conditions of the employees.

**P03** (b) If a two-thirds majority of the affected employees of that employer whose hours are regulated by this chapter have voted in an election to adopt a policy that specifies periods of work that may exceed eight hours in a 24-hour period, and the employer adopts that policy, subject to all of the following conditions:

**P04** (1) The agreement adopted with respect to that policy reflects the results of the election.

**P05** (2) The election is conducted, at the expense of the employer, with the use of secret ballots, during regular working hours.

**P06** Upon the written request of an employee to his or her employer, or to the Labor Commissioner, made no later than 10 days prior to the date set for the election, the employer shall cause the election to be conducted by a neutral third party with experience in conducting employee elections.

**P07** If such a written request is made to the commissioner pursuant to this paragraph, the commissioner shall not disclose the identity of the employee and shall notify the employer, no later than five days prior to the date set for the election, that the election is required to be conducted by a neutral third party.

**P08** Such an election may be conducted by utilizing mail ballots.

**P09** (3) All employees of that employer whose hours are regulated by this chapter and who have become employed by that employer within 24 hours of the time the election is commenced are eligible to vote in the election.

**P10** (4) The policy shall be effective for the period specified therein, not exceeding 12 months.

**P11** (5) No later than 14 days prior to the date set for an election, the employer shall do all of the following:

**P12** (A) Provide a written notice to the affected employees that describes the effects the proposed work schedule would have on the employees’ wages, hours, and benefits, and the employees’ rights under this chapter, including the right to request that the election be conducted by a neutral third party pursuant to this section, and to file a complaint against the employer pursuant to this chapter.

**P13** (B) Provide a written statement to the affected employees, prepared by a neutral source knowledgeable in health and safety matters and unaffiliated with the employer, that explains any health and safety considerations of extended work shifts.

**P14** (C) Hold informational meetings for the affected employees on each shift during the regular working hours of the affected employees.

**P15** At each of these meetings, the employer shall explain the effect of the proposed policy on the hours and compensation of the employees.

**P16** Written notice of the time, date, place, and purpose of these informational meetings shall be conspicuously posted in at least three locations throughout the mine site for at least seven consecutive days before the date of the meetings.

**P17** Written notice of the time, date, place, and purpose of the election shall be posted in the same manner and for the same period.

**P18** Failure to comply with the procedural requirements of this paragraph shall void the results of the election for purposes of this section.

**P19** (6) Any employer that establishes a regular scheduled workday pursuant to this subdivision shall make a reasonable attempt to place an employee, who was eligible to participate in the election that authorized an extended workday schedule and who is unable or unwilling to work the extended schedule, in an alternative work assignment that the employee is capable of performing.

**P20** An employer shall not be required to offer an alternative work assignment to an employee if an alternative work assignment that the employee is capable of performing is not available or if the employee commenced his or her employment after the election.

**P21** (c) On the day a scheduled change of shift takes effect.
-/

/-!
## Choices made where the text is open

- P03 "two-thirds majority of the affected employees ... have voted": I read it as two-thirds of ALL affected employees voting in favour, not two-thirds of those who cast votes. Which is meant?
- P11 requires the employer to act "no later than 14 days prior" for (A), (B) and (C). I apply 14 days to the meetings being held as well as to the written notice and the statement. The meeting notice posting (7 days before the meetings) fits within this.
- P17 "same manner and for the same period": I read it as at least 3 locations and at least 7 consecutive days before the election. The text could mean before the meetings.
- P16 says "mine site"; I apply the 3-location rule to whatever workplace is used.
- P06: if a neutral-party request was made in time I require a neutral third party; if none was made I do not require one.
- P07 (Labor Commissioner duties) is not modelled; breach by the Commissioner would not change the permission here.
- The header has no fact for whether the extended schedule is within the policy's "periods of work"; only the policy period flag is used.
- Whether a policy longer than 12 months is void entirely or only past 12 months is unclear; I treat it as failing.
- Subdivision (c) (change of shift day) is not tied to a CBA or election; I treat it as a standalone permission.
- Header gap: no field for whether the employee is in the group whose hours this chapter regulates; assumed yes.
- Election with zero affected employees (two-thirds of zero).
- Policy specifying 0 months.
- Neutral party conducting the election when no timely request was made (whether that alone matters) — not tested beyond the request cases.
-/

/-!
## Points a checker marked as unclear or missing

- two-thirds is measured against all affected employees, not votes cast; P03's wording ('two-thirds majority of the affected employees ... have voted') supports this.
- a mail-ballot election is treated as satisfying 'during regular working hours' (P08 vs P05); secret ballots are still required. A fair reconciliation.
- P07 (commissioner must notify the employer at least 5 days before the election) is not modeled. If an employee asks only the commissioner and the commissioner never notifies the employer, the code still voids route (b) when no neutral party ran the election; the text does not clearly say what happens then.
- P19/P20 (alternative work assignment duty) is not modeled; it does not affect whether more than 8 hours is allowed.
- the election notice period in P17 ('same period') is modeled as 7 days before the election; the text could also mean the same calendar window as the meeting notice.
-/

namespace CaliforniaLaw.LAB.S750_5

/-- Facts about an employer's extended (over 8 hours in 24) work schedule (LAB 750.5). -/
structure Case where
  /-- (a) Employer and a labor organization representing its employees have a valid collective bargaining agreement that expressly provides wages, hours and working conditions (P02). -/
  validCBA : Bool := false
  /-- (c) The work in question is on the day a scheduled change of shift takes effect (P21). -/
  changeOfShiftDay : Bool := false
  /-- Number of affected employees of the employer whose hours are regulated by this chapter (P03). -/
  affectedEmployees : Nat := 0
  /-- Number of those affected employees who voted in the election to adopt the policy (P03). -/
  votesInFavor : Nat := 0
  /-- Employer adopted the policy specifying periods of work over eight hours (P03). -/
  policyAdopted : Bool := false
  /-- The adopted agreement reflects the results of the election (P04). -/
  agreementReflectsResults : Bool := false
  /-- Election used secret ballots (P05). -/
  secretBallots : Bool := false
  /-- The election was conducted by mail ballot (P08). -/
  electionByMail : Bool := false
  /-- Voting took place during regular working hours (P05). For a mail-ballot election this requirement is treated as satisfied. -/
  duringWorkingHours : Bool := false
  /-- Election conducted at the employer's expense (P05). -/
  employerExpense : Bool := false
  /-- An employee made a written request, to the employer or Labor Commissioner, for a neutral third party at least 10 days before the election date (P06). -/
  neutralPartyRequestedInTime : Bool := false
  /-- Election was conducted by a neutral third party with experience in employee elections (P06). -/
  conductedByNeutralParty : Bool := false
  /-- All employees whose hours are regulated by this chapter, including those employed within 24 hours of the start of the election, were eligible to vote (P09). -/
  allRegulatedEmployeesEligible : Bool := true
  /-- Months for which the policy says it is effective (P10). -/
  policyMonths : Nat := 0
  /-- The workday in question falls inside the policy's specified effective period (P10). -/
  workdayWithinPolicyPeriod : Bool := false
  /-- Days before the election date that the employer gave the written notice (P11, P12). -/
  noticeDaysBeforeElection : Nat := 0
  /-- The written notice describes effects on wages, hours, benefits and employee rights as required (P12). -/
  writtenNoticeContentOk : Bool := false
  /-- Days before the election date that the employer gave the health and safety statement (P11, P13). -/
  statementDaysBeforeElection : Nat := 0
  /-- The statement was prepared by a neutral source knowledgeable in health and safety and unaffiliated with the employer (P13). -/
  healthSafetyStatementProvided : Bool := false
  /-- Days before the election date that the informational meetings were held (P11, P14). -/
  meetingDaysBeforeElection : Nat := 0
  /-- Informational meetings were held on each shift during regular working hours, explaining the effect on hours and compensation (P14, P15). -/
  meetingsHeldOk : Bool := false
  /-- Number of locations at the mine site where the meeting notice was conspicuously posted (P16). -/
  meetingNoticeLocations : Nat := 0
  /-- Consecutive days before the meetings that the meeting notice was posted (P16). -/
  meetingNoticeDays : Nat := 0
  /-- Number of locations at the mine site where the election notice was conspicuously posted (P17). -/
  electionNoticeLocations : Nat := 0
  /-- Consecutive days before the election that the election notice was posted (P17). -/
  electionNoticeDays : Nat := 0
  deriving DecidableEq, Repr

-- Helper for P03: "a two-thirds majority of the affected employees of that employer whose hours are
-- regulated by this chapter have voted in an election to adopt a policy".
-- Reading chosen: two-thirds of ALL affected employees (not of votes cast); at least one affected employee.
def twoThirdsVoted (c : Case) : Bool :=
  decide (c.affectedEmployees > 0) && decide (c.votesInFavor * 3 ≥ c.affectedEmployees * 2)

-- Helper for P04-P06, P08-P18: the election route (b) with all its conditions.
-- P05: "The election is conducted, at the expense of the employer, with the use of secret ballots, during regular working hours."
-- P06: "Upon the written request of an employee ... made no later than 10 days prior to the date set for
-- the election, the employer shall cause the election to be conducted by a neutral third party"
-- P08: "Such an election may be conducted by utilizing mail ballots." (mail: working-hours test treated as met)
-- P09: all employees employed within 24 hours of the election start are eligible.
-- P10: "The policy shall be effective for the period specified therein, not exceeding 12 months."
-- P11: "No later than 14 days prior to the date set for an election, the employer shall do all of the following:"
-- P12-P15: written notice, health and safety statement, informational meetings.
-- P16-P17: notice posted in at least three locations for at least seven consecutive days.
-- P18: "Failure to comply with the procedural requirements of this paragraph shall void the results of the election"
def electionRouteOk (c : Case) : Bool :=
  twoThirdsVoted c
  && c.policyAdopted
  && c.agreementReflectsResults
  && c.secretBallots
  && (c.duringWorkingHours || c.electionByMail)
  && c.employerExpense
  && (!c.neutralPartyRequestedInTime || c.conductedByNeutralParty)
  && c.allRegulatedEmployeesEligible
  && decide (c.policyMonths ≤ 12)
  && c.workdayWithinPolicyPeriod
  && c.writtenNoticeContentOk && decide (c.noticeDaysBeforeElection ≥ 14)
  && c.healthSafetyStatementProvided && decide (c.statementDaysBeforeElection ≥ 14)
  && c.meetingsHeldOk && decide (c.meetingDaysBeforeElection ≥ 14)
  && decide (c.meetingNoticeLocations ≥ 3) && decide (c.meetingNoticeDays ≥ 7)
  && decide (c.electionNoticeLocations ≥ 3) && decide (c.electionNoticeDays ≥ 7)

/-- Whether an employee may be employed over eight hours in a 24-hour period on the day in question under this section: 1 yes, 0 no. It does NOT cover Section 750 alone, overtime pay, or the alternative work assignment duty (P19, P20). -/
-- P01: "an employee may be employed for a period that exceeds eight hours within a 24-hour period,
-- under the circumstances specified in subdivision (a), (b), or (c)"
-- P02: "(a) If the employer and a labor organization ... have entered into a valid collective bargaining agreement ..."
-- P21: "(c) On the day a scheduled change of shift takes effect."
def mayExceedEightHours (c : Case) : Nat :=
  if c.validCBA || electionRouteOk c || c.changeOfShiftDay then 1 else 0

/-- Test fixture: a fully compliant election. -/
def validElection : Case :=
  { affectedEmployees := 30, votesInFavor := 20, policyAdopted := true,
    agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true,
    employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true,
    noticeDaysBeforeElection := 14, writtenNoticeContentOk := true,
    statementDaysBeforeElection := 14, healthSafetyStatementProvided := true,
    meetingDaysBeforeElection := 14, meetingsHeldOk := true,
    meetingNoticeLocations := 3, meetingNoticeDays := 7,
    electionNoticeLocations := 3, electionNoticeDays := 7 }

#guard mayExceedEightHours {} == 0
#guard mayExceedEightHours validElection == 1
#guard mayExceedEightHours { validCBA := true } == 1
#guard mayExceedEightHours { changeOfShiftDay := true } == 1
-- exactly two-thirds (20 of 30) passes; 19 of 30 fails
#guard mayExceedEightHours { validElection with votesInFavor := 19 } == 0
#guard mayExceedEightHours { validElection with votesInFavor := 30 } == 1
-- policy length 12 ok, 13 not
#guard mayExceedEightHours { validElection with policyMonths := 13 } == 0
-- notice 14 days ok, 13 not
#guard mayExceedEightHours { validElection with noticeDaysBeforeElection := 13 } == 0
#guard mayExceedEightHours { validElection with meetingDaysBeforeElection := 13 } == 0
-- posting: 3 locations / 7 days ok; 2 / 6 not
#guard mayExceedEightHours { validElection with meetingNoticeLocations := 2 } == 0
#guard mayExceedEightHours { validElection with electionNoticeDays := 6 } == 0
-- mail ballot satisfies working-hours requirement
#guard mayExceedEightHours { validElection with duringWorkingHours := false, electionByMail := true } == 1
#guard mayExceedEightHours { validElection with duringWorkingHours := false } == 0
-- neutral party requested in time but not used
#guard mayExceedEightHours { validElection with neutralPartyRequestedInTime := true } == 0
#guard mayExceedEightHours { validElection with neutralPartyRequestedInTime := true, conductedByNeutralParty := true } == 1
#guard mayExceedEightHours { validElection with secretBallots := false } == 0
-- a failed election does not defeat a valid CBA
#guard mayExceedEightHours { validElection with secretBallots := false, validCBA := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing: no exception (P01): none of (a), (b), (c)
#guard (mayExceedEightHours {} == 0)

-- valid CBA (P01 P02): subdivision (a)
#guard (mayExceedEightHours {validCBA := true} == 1)

-- change of shift day (P01 P21): subdivision (c)
#guard (mayExceedEightHours {changeOfShiftDay := true} == 1)

-- fully compliant election 21 of 30 (P03 P04 P05 P09 P10 P11 P12 P13 P14 P16 P17): 21/30 above two-thirds; all limits exactly met
#guard (mayExceedEightHours ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) == 1)

-- exactly two-thirds 20 of 30 (P03): 20*3 = 60 = 2*30: a two-thirds majority
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with votesInFavor := 20 } == 1)

-- under two-thirds 19 of 30 (P03): 19*3 = 57 < 60
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with votesInFavor := 19 } == 0)

-- policy not adopted (P03): employer must adopt the policy
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with policyAdopted := false } == 0)

-- no secret ballots (P05): secret ballots required
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with secretBallots := false } == 0)

-- not at employer expense (P05): at the expense of the employer
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with employerExpense := false } == 0)

-- mail ballot outside working hours (P05 P08): mail ballots allowed
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with electionByMail := true, duringWorkingHours := false } == 1)

-- neutral party requested, not used (P06): employer shall cause a neutral third party to conduct
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with neutralPartyRequestedInTime := true, conductedByNeutralParty := false } == 0)

-- neutral party requested and used (P06): request honored
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with neutralPartyRequestedInTime := true, conductedByNeutralParty := true } == 1)

-- policy 13 months (P10): not exceeding 12 months
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with policyMonths := 13 } == 0)

-- policy 11 months (P10): under 12
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with policyMonths := 11 } == 1)

-- workday outside policy period (P10): effective only for specified period
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with workdayWithinPolicyPeriod := false } == 0)

-- notice 13 days (P11 P12 P18): no later than 14 days prior; failure voids election
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with noticeDaysBeforeElection := 13 } == 0)

-- all three items 15 days (P11): earlier than 14 days is fine
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with noticeDaysBeforeElection := 15, statementDaysBeforeElection := 15, meetingDaysBeforeElection := 15 } == 1)

-- statement 13 days (P11 P13 P18): too late
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with statementDaysBeforeElection := 13 } == 0)

-- meetings 13 days (P11 P14 P18): too late
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with meetingDaysBeforeElection := 13 } == 0)

-- meeting notice 2 locations (P16 P18): at least three locations
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with meetingNoticeLocations := 2 } == 0)

-- meeting notice 6 days (P16 P18): at least seven consecutive days
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with meetingNoticeDays := 6 } == 0)

-- election notice 2 locations (P17 P18): same manner: three locations
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with electionNoticeLocations := 2 } == 0)

-- election notice 6 days (P17 P18): same period: seven days
#guard (mayExceedEightHours { ({affectedEmployees := 30, votesInFavor := 21, policyAdopted := true, agreementReflectsResults := true, secretBallots := true, duringWorkingHours := true, employerExpense := true, policyMonths := 12, workdayWithinPolicyPeriod := true, noticeDaysBeforeElection := 14, writtenNoticeContentOk := true, statementDaysBeforeElection := 14, healthSafetyStatementProvided := true, meetingDaysBeforeElection := 14, meetingsHeldOk := true, meetingNoticeLocations := 3, meetingNoticeDays := 7, electionNoticeLocations := 3, electionNoticeDays := 7} : Case) with electionNoticeDays := 6 } == 0)

-- CBA overrides failed election (P02 P03): (a) independent of (b)
#guard (mayExceedEightHours {validCBA := true, affectedEmployees := 30, votesInFavor := 5} == 1)

end CaliforniaLaw.LAB.S750_5
