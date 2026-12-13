/-!
# Labor Code § 513

Status: **passed**

## The law

Stats. 1999, Ch. 134, Sec. 7 (AB 60, 1999-00 session). In force from 2000-01-01.

**P01** If an employer approves a written request of an employee to make up work time that is or would be lost as a result of a personal obligation of the employee, the hours of that makeup work time, if performed in the same workweek in which the work time was lost, may not be counted towards computing the total number of hours worked in a day for purposes of the overtime requirements specified in Section 510 or 511, except for hours in excess of 11 hours of work in one day or 40 hours in one workweek.

**P02** An employee shall provide a signed written request for each occasion that the employee makes a request to make up work time pursuant to this section.

**P03** An employer is prohibited from encouraging or otherwise soliciting an employee to request the employer’s approval to take personal time off and make up the work hours within the same week pursuant to this section.
-/

/-!
## Choices made where the text is open

- If the employer solicited the request (P03), is the makeup time still excluded from overtime counting? The section only prohibits solicitation and states no consequence; rules do not make non-solicitation a condition.
- Can excluded makeup time exceed the lost time? Rules cap excluded minutes at the lost minutes.
- Which minutes count as "in excess of 11 hours" or "40 hours": rules treat them as the last minutes worked and take the larger of the daily and weekly excess. The weekly excess may come from other days; a person should confirm.
- "Hours of makeup work time" and the hour thresholds are converted to minutes (660 and 2400); partial hours are counted by the minute.
- Whether an approved request that was written but not signed (P02 violated) still yields the exclusion under P01.
- Whether employer solicitation (P03) removes the exclusion or only makes the employer's conduct prohibited.
- When both the day exceeds 660 minutes and the week exceeds 2400 minutes, whether the counted minutes are the larger of the two excesses, their sum, or something else.
- Whether makeup minutes in excess of the lost minutes are still "makeup work time" eligible for exclusion.
- Which minutes of the day are "in excess of 11 hours" when makeup work was performed before regular work in the day.
-/

/-!
## Points a checker marked as unclear or missing

- P01 does not say which minutes are 'in excess' of 11 hours a day or 40 hours a week. The code treats the excess as coming off the makeup minutes first, and uses the larger of the daily and weekly excess instead of adding them. That is a fair reading but not the only one.
- The weekly excess (totalMinutesWeek) can include work done on later days, and the code still deducts it from today's makeup minutes. The text does not settle this.
- The code makes the P02 signed request a condition for excluding the minutes. P01 itself requires only an approved written request.
- The excluded minutes are capped at the lost minutes, based on 'that makeup work time'. This is a fair reading.
- The P03 ban on soliciting requests (the employerSolicited field) does not affect any output.
-/

namespace CaliforniaLaw.LAB.S513

/-- One employee's makeup work time in one day and workweek (LAB 513). All times in minutes. -/
structure Case where
  /-- The employee made a signed written request for this occasion (P02). -/
  signedWrittenRequest : Bool := false
  /-- The employer approved the written request (P01). -/
  employerApproved : Bool := false
  /-- The lost work time was or would be lost because of a personal obligation of the employee (P01). -/
  lostDueToPersonalObligation : Bool := false
  /-- The employer encouraged or solicited the employee to request personal time off and makeup (P03). -/
  employerSolicited : Bool := false
  /-- The makeup work was performed in the same workweek as the lost work time (P01). -/
  sameWorkweek : Bool := false
  /-- Minutes of work time lost (P01). -/
  lostMinutes : Nat := 0
  /-- Minutes of makeup work performed on the day in question (P01). -/
  makeupMinutesToday : Nat := 0
  /-- Total minutes worked on that day, including the makeup minutes (P01). -/
  totalMinutesToday : Nat := 0
  /-- Total minutes worked in the workweek, including makeup minutes (P01). -/
  totalMinutesWeek : Nat := 0
  deriving DecidableEq, Repr

/-- Minutes of that day's makeup work that may NOT be counted toward the daily hours for overtime under
Section 510 or 511, i.e. are excluded. Hours beyond 11 in the day (660 minutes) or beyond 40 in the
week (2400 minutes) are not excluded. 0 if the section does not apply. Does NOT compute overtime pay. -/
-- "If an employer approves a written request of an employee to make up work time that is or would
-- be lost as a result of a personal obligation of the employee, the hours of that makeup work
-- time, if performed in the same workweek in which the work time was lost, may not be counted
-- towards computing the total number of hours worked in a day for purposes of the overtime
-- requirements ..., except for hours in excess of 11 hours of work in one day or 40 hours in one workweek."
-- "An employee shall provide a signed written request for each occasion ..."
-- Readings: (1) excluded minutes cannot exceed the lost minutes; (2) the minutes over the 11-hour
-- day or 40-hour week are taken to be the last minutes worked, so they come off the makeup time first;
-- (3) the larger of the daily and weekly excess is used; (4) the solicitation ban (P03) is not made
-- a condition of exclusion.
def dayExcess (c : Case) : Nat := c.totalMinutesToday - 660
def weekExcess (c : Case) : Nat := c.totalMinutesWeek - 2400

def excludedMakeupMinutes (c : Case) : Nat :=
  if c.signedWrittenRequest && c.employerApproved && c.lostDueToPersonalObligation && c.sameWorkweek then
    let excess := Nat.max (dayExcess c) (weekExcess c)
    let withinLimits := c.makeupMinutesToday - Nat.min c.makeupMinutesToday excess
    Nat.min withinLimits c.lostMinutes
  else 0

#guard excludedMakeupMinutes { signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 480, totalMinutesWeek := 2000 } = 120
#guard excludedMakeupMinutes { signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 660, totalMinutesWeek := 2000 } = 120
#guard excludedMakeupMinutes { signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 661, totalMinutesWeek := 2000 } = 119
#guard excludedMakeupMinutes { signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 700, totalMinutesWeek := 2000 } = 80
#guard excludedMakeupMinutes { signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 480, totalMinutesWeek := 2400 } = 120
#guard excludedMakeupMinutes { signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 480, totalMinutesWeek := 2410 } = 110
#guard excludedMakeupMinutes { signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 60, makeupMinutesToday := 120, totalMinutesToday := 480, totalMinutesWeek := 2000 } = 60
#guard excludedMakeupMinutes { signedWrittenRequest := true, employerApproved := false, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 480, totalMinutesWeek := 2000 } = 0
#guard excludedMakeupMinutes { signedWrittenRequest := false, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 480, totalMinutesWeek := 2000 } = 0
#guard excludedMakeupMinutes { signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := false, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 480, totalMinutesWeek := 2000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- approved makeup, under limits (P01): all makeup excluded
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 600, totalMinutesWeek := 2000} == 120)

-- day exactly 11 hours, week exactly 40 (P01): not in excess of 11 or 40
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 660, totalMinutesWeek := 2400} == 120)

-- day 659 minutes (P01): under 11 hours
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 659, totalMinutesWeek := 2000} == 120)

-- day 661 minutes (P01): 1 minute over 11 hours is counted
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 661, totalMinutesWeek := 2000} == 119)

-- day 720 minutes (P01): 60 minutes over 11 hours counted
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 720, totalMinutesWeek := 2000} == 60)

-- day 780, excess equals makeup (P01): all makeup beyond 11 hours
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 780, totalMinutesWeek := 2000} == 0)

-- day 800, small makeup (P01): excess 140 exceeds makeup 60
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 60, makeupMinutesToday := 60, totalMinutesToday := 800, totalMinutesWeek := 2000} == 0)

-- week 2399 (P01): under 40 hours
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 600, totalMinutesWeek := 2399} == 120)

-- week 2401 (P01): 1 minute over 40 hours counted
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 600, totalMinutesWeek := 2401} == 119)

-- week 2460 (P01): 60 minutes over 40 hours counted
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 600, totalMinutesWeek := 2460} == 60)

-- not approved (P01): employer must approve
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := false, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 600, totalMinutesWeek := 2000} == 0)

-- not personal obligation (P01): loss must be due to personal obligation
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := false, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 600, totalMinutesWeek := 2000} == 0)

-- different workweek (P01): must be same workweek
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := false, lostMinutes := 120, makeupMinutesToday := 120, totalMinutesToday := 600, totalMinutesWeek := 2000} == 0)

-- no makeup minutes (P01): nothing to exclude
#guard (excludedMakeupMinutes {signedWrittenRequest := true, employerApproved := true, lostDueToPersonalObligation := true, sameWorkweek := true, lostMinutes := 120, makeupMinutesToday := 0, totalMinutesToday := 480, totalMinutesWeek := 2000} == 0)

-- defaults (P01): no approval
#guard (excludedMakeupMinutes {} == 0)

end CaliforniaLaw.LAB.S513
