/-!
# Labor Code § 1182.6

Status: **passed**

## The law

Stats. 2006, Ch. 538, Sec. 482 (SB 1852, 2005-06 session). In force from 2007-01-01.

**P01** (a) No employer who continuously operates a manufacturing facility 24 hours a day for seven days a week, and who has had in operation an established preexisting workweek arrangement, as defined in subdivision (b), shall be in violation of this code or any applicable wage order of the commission by instituting, pursuant to an agreement voluntarily executed by the employer and at least two-thirds of the affected employees before the performance of the work, a regularly scheduled workweek that includes three working days of not more than 12 hours a day, or regularly scheduled workweeks that include three working days of not more than 12 hours a day one week and four working days of not more than 12 hours a day in the following week for an average workweek of 42 hours over a two-week period.

**P02** (b) For purposes of this section only, a “preexisting workweek arrangement” is defined as, and limited to, a workweek arrangement that existed before November 1980, and had to be modified or abandoned by an employer because the workweek arrangement did not qualify for any exemption provided by the Industrial Welfare Commission from its daily overtime requirements for collectively bargained arrangements, and did not otherwise comply with the daily overtime requirements of an applicable commission order.

**P03** (c) The agreement described in subdivision (a) shall be confirmed by an affirmative vote by secret ballot by at least two-thirds of the affected employees, and may be rescinded at any time by a two-thirds vote of the affected employees.

**P04** A new vote on whether the agreement described in subdivision (a) shall be continued shall be held every three years, and an affirmative vote by at least two-thirds of the affected employees shall be necessary to continue the agreement.

**P05** (d) The employer shall not be required to pay premium wage rates to employees working a schedule described in subdivision (a) unless the employee is required or permitted to work more than 12 hours in any workday, more than the scheduled three or four days in any workweek, or more than 40 hours in any workweek.

**P06** (e) This section shall not apply to any employer who is now, or in the future becomes, a party to a collective-bargaining agreement covering employees who would otherwise be covered by this section.

**P07** (f) No employee working a schedule described in subdivision (a) shall be required to work more than four consecutive days within seven consecutive days.
-/

/-!
## Choices made where the text is open

- P01: "for an average workweek of 42 hours over a two-week period" may attach only to the 3-day/4-day alternating pattern or to both patterns. I allowed a 3-day week every week as well, and applied the 42-hour average only to the alternating pattern. A three-day week at 12 hours averages 36 hours.
- P04: "every three years" read as a vote being due once 3 whole years have passed since the last vote. If one is due and not held, the schedule is not allowed. If one was held, it needs two-thirds yes.
- P05 "more than the scheduled three or four days": I compare the number of days worked with the scheduled days for the week.
- P01 and P03: "two-thirds of the affected employees" is tested as 3*yes >= 2*affected, with no rounding. A zero count of affected employees is treated as no valid agreement.
- P03: "rescinded at any time by a two-thirds vote" is read as: rescinded if at least two-thirds of affected employees voted to rescind.
- P02: the header splits the preexisting-arrangement test into three facts. All three must hold. "Limited to" is read as these three only.
- P01 says "before the performance of the work" for the agreement; the header has no timing fact, so I assume the executed count is only of agreements made before work. Header may be missing a fact about timing.
- P01: whether a "violation" would still exist under other law is outside this section.
- Exactly three years since the last vote with no continuation vote held: "every three years" does not say whether the vote must already have happened at the three-year mark.
- A 4-day week followed by a 3-day week, or weeks with fewer than three days: the text describes "three ... one week and four ... the following week" only.
- Zero affected employees: two-thirds of zero is undefined in practice.
-/

/-!
## Points a checker marked as unclear or missing

- The 'average workweek of 42 hours over a two-week period' in the 3/4-day pattern is not checked as a separate condition; it can be read as a description of the pattern (7 x 12 / 2 = 42) rather than a requirement.
- The P07 four-consecutive-days limit is folded into scheduleAllowed rather than treated as a separate prohibition; this gives the same answer for whether the schedule complies.
- The two-thirds rescission threshold is measured against all affected employees; P03 says 'a two-thirds vote of the affected employees', so this is a fair reading.
- Execution of the agreement by the employer (P01) has no field; it is assumed.
-/

namespace CaliforniaLaw.LAB.S1182_6

/-- One employer's 3/12 (or 3-4/12) workweek arrangement for affected employees in one workweek. Time in hours and days; people counted as whole employees. -/
structure Case where
  /-- The employer continuously operates a manufacturing facility 24 hours a day, seven days a week (P01). -/
  operates24x7Manufacturing : Bool := false
  /-- A workweek arrangement of the employer existed before November 1980 (P02). -/
  arrangementExistedBeforeNov1980 : Bool := false
  /-- That arrangement had to be modified or abandoned because it did not qualify for any Industrial Welfare Commission exemption from daily overtime for collectively bargained arrangements (P02). -/
  abandonedForLackOfIWCExemption : Bool := false
  /-- That arrangement also did not otherwise comply with the daily overtime requirements of an applicable commission order (P02). -/
  didNotOtherwiseComply : Bool := false
  /-- Number of affected employees (P01, P03). -/
  affectedEmployees : Nat := 0
  /-- Number of affected employees who voluntarily executed the agreement before the work was performed (P01). -/
  employeesExecutedAgreement : Nat := 0
  /-- Number of affected employees voting yes in the secret ballot confirming the agreement (P03). 0 if no secret ballot was held. -/
  employeesVotedYesInSecretBallot : Nat := 0
  /-- Number of affected employees who voted to rescind the agreement (P03). -/
  employeesVotedToRescind : Nat := 0
  /-- Whole years since the agreement was confirmed or last continued by vote (P04). -/
  yearsSinceLastVote : Nat := 0
  /-- Number of affected employees voting yes at the most recent continuation vote; ignored if none has been required yet (P04). -/
  employeesVotedYesToContinue : Nat := 0
  /-- A continuation vote has been held since the last confirmation, as P04 requires every three years (P04). -/
  continuationVoteHeld : Bool := false
  /-- The employer is party to a collective-bargaining agreement covering employees who would otherwise be covered (P06). -/
  partyToCollectiveBargaining : Bool := false
  /-- Scheduled working days in the first week of the two-week cycle (P01). -/
  scheduledDaysWeek1 : Nat := 3
  /-- Scheduled working days in the second week of the two-week cycle (P01). -/
  scheduledDaysWeek2 : Nat := 3
  /-- Longest scheduled working day, in hours (P01). -/
  longestScheduledDayHours : Nat := 12
  /-- Most consecutive days within any seven consecutive days an employee is required to work (P07). -/
  maxRequiredConsecutiveDays : Nat := 0
  /-- Scheduled working days in the workweek being checked for premium pay (P05). -/
  scheduledDaysThisWeek : Nat := 3
  /-- Hours actually worked by the employee on each day worked in the workweek being checked (P05). -/
  hoursWorkedEachDay : List Nat := []
  deriving DecidableEq, Repr

/-- Helper: `part` is at least two-thirds of `whole`. -/
def atLeastTwoThirds (part whole : Nat) : Bool := decide (2 * whole ≤ 3 * part)

/-- True if the employer is not in violation of the code or wage orders by instituting the schedule: P01 conditions (24/7 manufacturing, preexisting arrangement per P02, agreement by at least two-thirds, secret-ballot confirmation, not rescinded, continuation vote every three years, a 3-day week with at most 12-hour days or 3-day and 4-day alternating weeks, no collective-bargaining agreement, and no one required to work more than four consecutive days within seven). Does NOT cover premium wages. -/
/- Law (P01): "No employer who continuously operates a manufacturing facility 24 hours a day for seven days a week, and who has had in operation an established preexisting workweek arrangement ... shall be in violation ... by instituting, pursuant to an agreement voluntarily executed by the employer and at least two-thirds of the affected employees before the performance of the work, a regularly scheduled workweek that includes three working days of not more than 12 hours a day, or ... three working days ... one week and four working days ... in the following week for an average workweek of 42 hours over a two-week period."
   Law (P02): preexisting arrangement "existed before November 1980, and had to be modified or abandoned ... and did not otherwise comply with the daily overtime requirements".
   Law (P03): "confirmed by an affirmative vote by secret ballot by at least two-thirds ... and may be rescinded at any time by a two-thirds vote".
   Law (P04): "A new vote ... shall be held every three years, and an affirmative vote by at least two-thirds ... shall be necessary to continue".
   Law (P06): "shall not apply to any employer who is ... a party to a collective-bargaining agreement".
   Law (P07): "No employee ... shall be required to work more than four consecutive days within seven consecutive days."
   Readings: the 42-hour average is read as attaching only to the 3-day/4-day alternating pattern; the 3-day-every-week pattern is also allowed. A vote is due when 3 whole years have passed. Two-thirds is tested without rounding (3*part >= 2*whole). Zero affected employees means no valid agreement. -/
def scheduleAllowed (c : Case) : Bool :=
  let preexisting :=
    c.arrangementExistedBeforeNov1980 && c.abandonedForLackOfIWCExemption && c.didNotOtherwiseComply
  let agreed := decide (0 < c.affectedEmployees) &&
    atLeastTwoThirds c.employeesExecutedAgreement c.affectedEmployees
  let confirmed := atLeastTwoThirds c.employeesVotedYesInSecretBallot c.affectedEmployees
  let rescinded := atLeastTwoThirds c.employeesVotedToRescind c.affectedEmployees
  let voteDue := decide (3 ≤ c.yearsSinceLastVote)
  let continued := (!voteDue || c.continuationVoteHeld) &&
    (!c.continuationVoteHeld || atLeastTwoThirds c.employeesVotedYesToContinue c.affectedEmployees)
  let shape :=
    (c.scheduledDaysWeek1 == 3 && c.scheduledDaysWeek2 == 3) ||
    (c.scheduledDaysWeek1 == 3 && c.scheduledDaysWeek2 == 4) ||
    (c.scheduledDaysWeek1 == 4 && c.scheduledDaysWeek2 == 3)
  c.operates24x7Manufacturing && preexisting && agreed && confirmed && !rescinded && continued &&
  shape && decide (c.longestScheduledDayHours ≤ 12) &&
  !c.partyToCollectiveBargaining && decide (c.maxRequiredConsecutiveDays ≤ 4)

/-- True if the employer must pay premium wage rates for the workweek checked: the employee worked more than 12 hours in any day, more than the scheduled days in the week, or more than 40 hours in the week (P05). Does NOT cover how much premium or whether the schedule is allowed. -/
/- Law (P05): "The employer shall not be required to pay premium wage rates ... unless the employee is required or permitted to work more than 12 hours in any workday, more than the scheduled three or four days in any workweek, or more than 40 hours in any workweek."
   The three alternatives are joined by "or", so any one triggers premium pay. -/
def premiumPayRequired (c : Case) : Bool :=
  c.hoursWorkedEachDay.any (fun h => decide (12 < h)) ||
  decide (c.scheduledDaysThisWeek < c.hoursWorkedEachDay.length) ||
  decide (40 < c.hoursWorkedEachDay.foldl (· + ·) 0)

def goodCase : Case :=
  { operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true,
    abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true,
    affectedEmployees := 30, employeesExecutedAgreement := 20,
    employeesVotedYesInSecretBallot := 20 }

#guard scheduleAllowed goodCase
#guard !(scheduleAllowed { goodCase with employeesExecutedAgreement := 19 })
#guard !(scheduleAllowed { goodCase with employeesVotedYesInSecretBallot := 19 })
#guard !(scheduleAllowed { goodCase with employeesVotedToRescind := 20 })
#guard scheduleAllowed { goodCase with employeesVotedToRescind := 19 }
#guard scheduleAllowed { goodCase with yearsSinceLastVote := 2 }
#guard !(scheduleAllowed { goodCase with yearsSinceLastVote := 3 })
#guard scheduleAllowed { goodCase with yearsSinceLastVote := 3, continuationVoteHeld := true, employeesVotedYesToContinue := 20 }
#guard !(scheduleAllowed { goodCase with yearsSinceLastVote := 3, continuationVoteHeld := true, employeesVotedYesToContinue := 19 })
#guard !(scheduleAllowed { goodCase with longestScheduledDayHours := 13 })
#guard scheduleAllowed { goodCase with scheduledDaysWeek1 := 3, scheduledDaysWeek2 := 4 }
#guard !(scheduleAllowed { goodCase with scheduledDaysWeek1 := 4, scheduledDaysWeek2 := 4 })
#guard !(scheduleAllowed { goodCase with partyToCollectiveBargaining := true })
#guard scheduleAllowed { goodCase with maxRequiredConsecutiveDays := 4 }
#guard !(scheduleAllowed { goodCase with maxRequiredConsecutiveDays := 5 })
#guard !(scheduleAllowed { goodCase with arrangementExistedBeforeNov1980 := false })
#guard !(premiumPayRequired { hoursWorkedEachDay := [12, 12, 12] })
#guard premiumPayRequired { hoursWorkedEachDay := [13] }
#guard premiumPayRequired { hoursWorkedEachDay := [10, 10, 10, 10] }
#guard !(premiumPayRequired { scheduledDaysThisWeek := 4, hoursWorkedEachDay := [10, 10, 10, 10] })
#guard premiumPayRequired { scheduledDaysThisWeek := 4, hoursWorkedEachDay := [11, 11, 11, 8] }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met, 6 of 9 agree (P01 P02 P03 P06 P07): 6/9 is exactly two-thirds; 3 days of 12 hours; 4 consecutive days is not more than four
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4} == true)

-- 5 of 9 executed agreement (P01): 5/9 is under two-thirds
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 5, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4} == false)

-- secret ballot 5 of 9 (P03): confirmation needs at least two-thirds by secret ballot
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 5, maxRequiredConsecutiveDays := 4} == false)

-- rescinded by 6 of 9 (P03): two-thirds vote rescinds
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, employeesVotedToRescind := 6, maxRequiredConsecutiveDays := 4} == false)

-- 5 of 9 vote to rescind (P03): under two-thirds does not rescind
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, employeesVotedToRescind := 5, maxRequiredConsecutiveDays := 4} == true)

-- not 24/7 manufacturing (P01): must continuously operate 24/7
#guard (scheduleAllowed {operates24x7Manufacturing := false, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4} == false)

-- arrangement not before Nov 1980 (P02): no preexisting arrangement
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := false, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4} == false)

-- not abandoned for lack of exemption (P02): definition limited to arrangements that had to be modified or abandoned
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := false, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4} == false)

-- otherwise complied (P02): definition also requires that it did not otherwise comply
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := false, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4} == false)

-- collective bargaining (P06): section does not apply
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4, partyToCollectiveBargaining := true} == false)

-- 13-hour days (P01): not more than 12 hours a day
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4, longestScheduledDayHours := 13} == false)

-- 3 then 4 days (P01): alternating 3 and 4 day weeks allowed
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4, scheduledDaysWeek1 := 3, scheduledDaysWeek2 := 4} == true)

-- 4 and 4 days (P01): not one of the described schedules
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4, scheduledDaysWeek1 := 4, scheduledDaysWeek2 := 4} == false)

-- 5 consecutive days required (P07): more than four consecutive days
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 5} == false)

-- 4 years, continuation 6 of 9 (P04): continuation vote held with two-thirds
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4, yearsSinceLastVote := 4, continuationVoteHeld := true, employeesVotedYesToContinue := 6} == true)

-- 4 years, no continuation vote (P04): vote required every three years
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4, yearsSinceLastVote := 4} == false)

-- 4 years, continuation 5 of 9 (P04): under two-thirds to continue
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4, yearsSinceLastVote := 4, continuationVoteHeld := true, employeesVotedYesToContinue := 5} == false)

-- 2 years, no continuation vote (P04): not yet due
#guard (scheduleAllowed {operates24x7Manufacturing := true, arrangementExistedBeforeNov1980 := true, abandonedForLackOfIWCExemption := true, didNotOtherwiseComply := true, affectedEmployees := 9, employeesExecutedAgreement := 6, employeesVotedYesInSecretBallot := 6, maxRequiredConsecutiveDays := 4, yearsSinceLastVote := 2} == true)

-- 3 days of 12 hours (P05): 36 hours, no day over 12, scheduled days
#guard (premiumPayRequired {scheduledDaysThisWeek := 3, hoursWorkedEachDay := [12, 12, 12]} == false)

-- one 13-hour day (P05): more than 12 hours in a workday
#guard (premiumPayRequired {scheduledDaysThisWeek := 3, hoursWorkedEachDay := [13, 12, 12]} == true)

-- fourth day in a 3-day week (P05): more than scheduled three days
#guard (premiumPayRequired {scheduledDaysThisWeek := 3, hoursWorkedEachDay := [12, 12, 12, 4]} == true)

-- 4-day week, 40 hours (P05): exactly 40 hours, four scheduled days
#guard (premiumPayRequired {scheduledDaysThisWeek := 4, hoursWorkedEachDay := [12, 12, 12, 4]} == false)

-- 4-day week, 41 hours (P05): more than 40 hours
#guard (premiumPayRequired {scheduledDaysThisWeek := 4, hoursWorkedEachDay := [12, 12, 12, 5]} == true)

-- 4 days of 12 hours (P05): 48 hours is more than 40
#guard (premiumPayRequired {scheduledDaysThisWeek := 4, hoursWorkedEachDay := [12, 12, 12, 12]} == true)

end CaliforniaLaw.LAB.S1182_6
