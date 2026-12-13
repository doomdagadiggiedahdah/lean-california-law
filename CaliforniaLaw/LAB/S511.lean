/-!
# Labor Code § 511

Status: **passed**

## The law

Stats. 2012, Ch. 46, Sec. 88 (SB 1038, 2011-12 session). In force from 2012-06-27.

**P01** (a) Upon the proposal of an employer, the employees of an employer may adopt a regularly scheduled alternative workweek that authorizes work by the affected employees for no longer than 10 hours per day within a 40-hour workweek without the payment to the affected employees of an overtime rate of compensation pursuant to this section.

**P02** A proposal to adopt an alternative workweek schedule shall be deemed adopted only if it receives approval in a secret ballot election by at least two-thirds of affected employees in a readily identifiable work unit.

**P03** The regularly scheduled alternative workweek proposed by an employer for adoption by employees may be a single work schedule that would become the standard schedule for workers in the work unit, or a menu
of work schedule options, from which each employee in the unit would be entitled to choose.

**P04** Notwithstanding subdivision (c) of Section 500, the menu of work schedule options may include a regular schedule of eight-hour days that are compensated in accordance with subdivision (a) of Section 510.

**P05** Employees who adopt a menu of work schedule options may, with employer consent, move from one schedule option to another on a weekly basis.

**P06** (b) An affected employee working longer than eight hours but not more than 12 hours in a day pursuant to an alternative workweek schedule adopted pursuant to this section shall be paid an overtime rate of compensation of no less than one and one-half times the regular rate of pay of the employee for any work in excess of the regularly scheduled hours established by the alternative workweek agreement and for any work in excess of 40 hours per week.

**P07** An overtime rate of compensation of no less than double the regular
rate of pay of the employee shall be paid for any work in excess of 12 hours per day and for any work in excess of eight hours on those days worked beyond the regularly scheduled workdays established by the alternative workweek agreement.

**P08** Nothing in this section requires an employer to combine more than one rate of overtime compensation in order to calculate the amount to be paid to an employee for any hour of overtime work.

**P09** (c) An employer shall not reduce an employee’s regular rate of hourly pay as a result of the adoption, repeal, or nullification of an alternative workweek schedule.

**P10** (d) An employer shall make a reasonable effort to find a work schedule not to exceed eight hours in a workday, in order to accommodate any affected employee who was eligible to vote in an election authorized by this section and who is unable to work the alternative schedule hours established as the
result of that election.

**P11** An employer shall be permitted to provide a work schedule not to exceed eight hours in a workday to accommodate any employee who was hired after the date of the election and who is unable to work the alternative schedule established as the result of that election.

**P12** An employer shall explore any available reasonable alternative means of accommodating the religious belief or observance of an affected employee that conflicts with an adopted alternative workweek schedule, in the manner provided by subdivision (j) of Section 12940 of the Government Code.

**P13** (e) The results of any election conducted pursuant to this section shall be reported by an employer to the Division of Labor Standards Enforcement within 30 days after the results are final.

**P14** (f) Any type of alternative workweek schedule that is authorized by this code and that was in effect on January 1, 2000,
may be repealed by the affected employees pursuant to this section.

**P15** Any alternative workweek schedule that was adopted pursuant to Wage Order Number 1, 4, 5, 7, or 9 of the Industrial Welfare Commission is null and void, except for an alternative workweek providing for a regular schedule of no more than 10 hours’ work in a workday that was adopted by a two-thirds vote of affected employees in a secret ballot election pursuant to wage orders of the Industrial Welfare Commission in effect prior to 1998.

**P16** This subdivision does not apply to exemptions authorized pursuant to Section 515.

**P17** (g) Notwithstanding subdivision (f), an alternative workweek schedule in the health care industry adopted by a two-thirds vote of affected employees in a secret ballot election pursuant to Wage Order Numbers 4 and 5 in effect prior to 1998 that provided for workdays exceeding 10 hours but not exceeding 12 hours in a day without the payment of overtime compensation
shall be valid until July 1, 2000.

**P18** An employer in the health care industry shall make a reasonable effort to accommodate any employee in the health care industry who is unable to work the alternative schedule established as the result of a valid election held in accordance with provisions of Wage Order Number 4 or 5 that were in effect prior to 1998.

**P19** (h) Notwithstanding subdivision (f), if an employee is voluntarily working an alternative workweek schedule providing for a regular work schedule of not more than 10 hours’ work in a workday as of July 1, 1999, an employee may continue to work that alternative workweek schedule without the entitlement of the payment of daily overtime compensation for the hours provided in that schedule if the employer approves a written request of the employee to work that schedule.

**P20** (i) For purposes of this section, “work unit” includes a division, a
department, a job classification, a shift, a separate physical location, or a recognized subdivision thereof.

**P21** A work unit may consist of an individual employee as long as the criteria for an identifiable work unit in this section is met.
-/

/-!
## Choices made where the text is open

- P06 says the 1.5 rate applies to an employee "working longer than eight hours but not more than 12 hours". I read it so that on a day over 12 hours, the minutes up to 12 hours still get 1.5 and only the minutes after that get double. The literal text could instead mean no 1.5 pay at all on such days. Please confirm.
- P06/P07 on a day worked beyond the regularly scheduled workdays: scheduled minutes are 0, so P06 read literally makes every minute up to the double-time point (8 hours) an overtime minute at 1.5 when the day exceeds 8 hours. That looks odd. I followed the literal reading. Please confirm.
- P02: if there are zero affected employees, I treat the AWS as not adopted. The text does not say.
- P01: I treated `scheduleWithinTenHoursAndFortyWeek = false` as meaning the schedule is not adopted under this section.
- P06: "in excess of 40 hours per week" and "in excess of the regularly scheduled hours" are combined as a union (the larger count of minutes), not added together.
- The list of facts has no field for the regular rate of pay, so P09 (no cut in the regular rate) cannot be modelled. No field covers P10-P13 either; I treated these as out of scope per the header.
- none of the "seventh day" wording appears in this section, so that ambiguity does not arise here.
- A schedule with workdays over 10 hours or over 40 hours a week (`scheduleWithinTenHoursAndFortyWeek := false`): P01 limits what employees "may adopt", but P02 sets the conditions for "deemed adopted" without that limit. So it is unclear whether `awsAdopted` should return 0.
- Zero affected employees, or more approving votes than affected employees: whether an election can meet "at least two-thirds" in those cases is not settled.
- Days over 12 hours worked: P06 covers only an employee "working longer than eight hours but not more than 12 hours in a day". So it is unclear whether the minutes between the scheduled hours and 12 hours are still owed at 1.5 on a 13-hour day.
- A day of 8 hours or less that takes the week over 40 hours: P06 is limited to days over 8 hours, but its "in excess of 40 hours per week" clause could be read to apply on its own.
- A 9-to-12-hour day worked beyond the regularly scheduled workdays (0 scheduled hours): it is unclear whether the first 8 hours are "in excess of the regularly scheduled hours" and owed at 1.5 under P06, or whether that work is "pursuant to" the AWS at all.
-/

/-!
## Points a checker marked as unclear or missing

- P06 applies to an employee 'working longer than eight hours but not more than 12 hours in a day'. On a day over 12 hours the code still pays 1.5x for the minutes above the schedule (or above 40 weekly hours) up to 12 hours, and double time only after that. Read strictly, P06 would not apply on such a day at all. The code's reading avoids a day over 12 hours getting less premium pay than a 12-hour day, so it is a fair choice.
- The P06 weekly rule ('in excess of 40 hours per week') is limited by the code to days of more than 8 hours worked, because of how the opening condition of P06 is worded. So weekly-overtime minutes on a day of 8 hours or less count as 0. That follows the literal sentence, but someone could read the weekly rule as standing apart from the daily condition.
- P02 'at least two-thirds of affected employees' is coded as 3*approving >= 2*affected over all affected employees, not over votes cast, and an election with zero affected employees cannot adopt. Both are fair readings.
- On a day beyond the regularly scheduled workdays (scheduledMinutesToday = 0) with more than 8 hours worked, the code pays the first 480 minutes at 1.5x, since all of that work is beyond the scheduled hours (P06), and the rest at double (P07). P08 means the rates are not stacked. This matches the words.
- P03-P05 (menu of options, an 8-hour option paid under 510(a), weekly switching with employer consent) are not modeled. An employee who picks the P04 eight-hour option is owed overtime under 510(a), not under P06/P07, and the facts cannot express that.
- P09 (no cutting the regular rate), P10-P12 and P18 (accommodation duties) and P13 (reporting to DLSE within 30 days) are not modeled.
- P14-P17 and P19 (repeal of older schedules; IWC wage-order schedules being void except pre-1998 two-thirds secret-ballot schedules of 10 hours or less; health-care 10-12 hour schedules valid until 2000-07-01; the 1999 voluntary 10-hour schedule kept by approved written request) are not modeled. Under P15/P19 an employee can have a valid schedule with no daily overtime even when awsAdopted = 0. The facts have no field for wage-order origin, adoption date, industry, or a written request, so those results cannot be expressed.
- P16 (subdivision (f) does not apply to Section 515 exemptions) is not modeled.
-/

namespace CaliforniaLaw.LAB.S511

/-- One affected employee, one workday, under a proposed or adopted alternative workweek
schedule (AWS) of Labor Code section 511, together with the election on it. -/
structure Case where
  /-- P02: number of affected employees in the work unit (all who were eligible to vote). -/
  affectedEmployees : Nat := 0
  /-- P02: number of those affected employees who approved the proposal in the election. -/
  approvingVotes : Nat := 0
  /-- P02: true if the election was held by secret ballot. -/
  secretBallot : Bool := true
  /-- P02, P20, P21: true if the voters were a readily identifiable work unit (a division,
  department, job classification, shift, separate physical location, recognized subdivision
  of these, or a single employee meeting that test). -/
  readilyIdentifiableWorkUnit : Bool := true
  /-- P01: true if the employer made the proposal. -/
  proposedByEmployer : Bool := true
  /-- P01: true if the regularly scheduled AWS has no workday longer than 10 hours and
  no more than 40 hours of regularly scheduled work in the workweek. -/
  scheduleWithinTenHoursAndFortyWeek : Bool := true
  /-- P06, P07: minutes the employee worked on this day. -/
  minutesWorkedToday : Nat := 0
  /-- P06: minutes of regularly scheduled hours for this day under the AWS agreement
  (0 if this day is not a regularly scheduled workday). -/
  scheduledMinutesToday : Nat := 0
  /-- P07: true if this day is one of the regularly scheduled workdays of the AWS agreement;
  false if it is a day worked beyond the regularly scheduled workdays. -/
  isRegularlyScheduledWorkday : Bool := true
  /-- P06: minutes worked in this workweek before this day started. -/
  weekMinutesBeforeToday : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the proposed AWS counts as adopted under P01 and P02: 1 if adopted, 0 if not.
It covers only the proposal, secret ballot, work unit and two-thirds approval of affected
employees. It does NOT cover reporting the result (P13), accommodation (P10-P12), or
older schedules (P14-P19). -/
-- P01: "Upon the proposal of an employer, the employees of an employer may adopt a regularly
-- scheduled alternative workweek that authorizes work ... for no longer than 10 hours per day
-- within a 40-hour workweek"
-- P02: "deemed adopted only if it receives approval in a secret ballot election by at least
-- two-thirds of affected employees in a readily identifiable work unit."
-- P20/P21: work unit definition, folded into `readilyIdentifiableWorkUnit`.
-- Two-thirds test: 3 * approving >= 2 * affected (exactly two-thirds passes).
-- Plainest reading: zero affected employees cannot adopt (no election possible).
def awsAdopted (c : Case) : Nat :=
  if c.proposedByEmployer && c.secretBallot && c.readilyIdentifiableWorkUnit
      && c.scheduleWithinTenHoursAndFortyWeek
      && decide (0 < c.affectedEmployees)
      && decide (2 * c.affectedEmployees ≤ 3 * c.approvingVotes) then 1 else 0

/-- Helper: minutes beyond which double time applies on this day (P07). -/
def doubleThreshold (c : Case) : Nat :=
  if c.isRegularlyScheduledWorkday then 720 else 480

/-- Minutes of this day's work that must be paid at no less than 1.5 times the regular rate
(P06), assuming the AWS is adopted (0 if `awsAdopted c = 0`). Counts only minutes in excess of
the scheduled hours or of 40 hours in the week, on a day of more than 8 and at most 12 hours
worked; minutes owed at double time (P07) are NOT counted here, because rates are not
combined (P08). It does NOT cover amounts of pay. -/
-- P06: "An affected employee working longer than eight hours but not more than 12 hours in a
-- day ... shall be paid an overtime rate of compensation of no less than one and one-half times
-- the regular rate ... for any work in excess of the regularly scheduled hours established by
-- the alternative workweek agreement and for any work in excess of 40 hours per week."
-- P08: "Nothing in this section requires an employer to combine more than one rate"
-- Reading: the minutes beyond schedule and beyond 40 hours are the last minutes of the day, so
-- their union is the larger of the two. Double-time minutes are removed (P08).
-- Assumption: on a day over 12 hours, the minutes up to 12 hours still get 1.5 (see questions).
def overtimeMinutesAtOneAndHalf (c : Case) : Nat :=
  if awsAdopted c = 1 && decide (480 < c.minutesWorkedToday) then
    let w := c.minutesWorkedToday
    let overSched := w - c.scheduledMinutesToday
    let overWeek := min w (c.weekMinutesBeforeToday + w - 2400)
    let dbl := w - doubleThreshold c
    max overSched overWeek - dbl
  else 0

/-- Minutes of this day's work that must be paid at no less than double the regular rate (P07),
assuming the AWS is adopted (0 if `awsAdopted c = 0`): minutes beyond 12 hours in the day, and
on a day beyond the regularly scheduled workdays, minutes beyond 8 hours. It does NOT cover
amounts of pay or minutes owed at 1.5 times. -/
-- P07: "no less than double the regular rate ... for any work in excess of 12 hours per day and
-- for any work in excess of eight hours on those days worked beyond the regularly scheduled
-- workdays established by the alternative workweek agreement."
def overtimeMinutesAtDouble (c : Case) : Nat :=
  if awsAdopted c = 1 then c.minutesWorkedToday - doubleThreshold c else 0

-- Tests
#guard awsAdopted { affectedEmployees := 3, approvingVotes := 2 } = 1
#guard awsAdopted { affectedEmployees := 100, approvingVotes := 67 } = 1
#guard awsAdopted { affectedEmployees := 100, approvingVotes := 66 } = 0
#guard awsAdopted { affectedEmployees := 3, approvingVotes := 3, secretBallot := false } = 0
#guard overtimeMinutesAtOneAndHalf { affectedEmployees := 3, approvingVotes := 3, minutesWorkedToday := 480, scheduledMinutesToday := 480 } = 0
#guard overtimeMinutesAtOneAndHalf { affectedEmployees := 3, approvingVotes := 3, minutesWorkedToday := 541, scheduledMinutesToday := 480 } = 61
#guard overtimeMinutesAtOneAndHalf { affectedEmployees := 3, approvingVotes := 3, minutesWorkedToday := 720, scheduledMinutesToday := 600 } = 120
#guard overtimeMinutesAtDouble { affectedEmployees := 3, approvingVotes := 3, minutesWorkedToday := 720, scheduledMinutesToday := 600 } = 0
#guard overtimeMinutesAtDouble { affectedEmployees := 3, approvingVotes := 3, minutesWorkedToday := 721, scheduledMinutesToday := 600 } = 1
#guard overtimeMinutesAtOneAndHalf { affectedEmployees := 3, approvingVotes := 3, minutesWorkedToday := 780, scheduledMinutesToday := 600 } = 120
#guard overtimeMinutesAtDouble { affectedEmployees := 3, approvingVotes := 3, minutesWorkedToday := 540, isRegularlyScheduledWorkday := false } = 60
#guard overtimeMinutesAtOneAndHalf { affectedEmployees := 3, approvingVotes := 3, minutesWorkedToday := 540, scheduledMinutesToday := 540, weekMinutesBeforeToday := 2000 } = 140
#guard overtimeMinutesAtOneAndHalf { affectedEmployees := 3, approvingVotes := 1, minutesWorkedToday := 600, scheduledMinutesToday := 480 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 6 affected, 4 approve (exactly two-thirds) (P01 P02): 4/6 = 2/3, at least two-thirds
#guard (awsAdopted ({ affectedEmployees := 6, approvingVotes := 4 } : Case) == 1)

-- 6 affected, 3 approve (P02): 3/6 is under two-thirds
#guard (awsAdopted ({ affectedEmployees := 6, approvingVotes := 3 } : Case) == 0)

-- 9 affected, 6 approve (P02): 6/9 = 2/3 exactly
#guard (awsAdopted ({ affectedEmployees := 9, approvingVotes := 6 } : Case) == 1)

-- 9 affected, 5 approve (P02): one vote under two-thirds
#guard (awsAdopted ({ affectedEmployees := 9, approvingVotes := 5 } : Case) == 0)

-- no secret ballot (P02): approval must be in a secret ballot election
#guard (awsAdopted ({ affectedEmployees := 6, approvingVotes := 6, secretBallot := false } : Case) == 0)

-- not a readily identifiable work unit (P02 P20): must be a readily identifiable work unit
#guard (awsAdopted ({ affectedEmployees := 6, approvingVotes := 6, readilyIdentifiableWorkUnit := false } : Case) == 0)

-- not proposed by employer (P01): adoption is upon the proposal of an employer
#guard (awsAdopted ({ affectedEmployees := 6, approvingVotes := 6, proposedByEmployer := false } : Case) == 0)

-- 10h scheduled, 10h01 worked (P06): 1 minute over scheduled hours, day over 8 and not over 12
#guard (overtimeMinutesAtOneAndHalf ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 601 } : Case) == 1)

-- 10h scheduled, 10h worked (P06): not in excess of scheduled hours or 40 in week
#guard (overtimeMinutesAtOneAndHalf ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 600 } : Case) == 0)

-- 7h scheduled, exactly 8h worked (P06): P06 applies only when working longer than eight hours
#guard (overtimeMinutesAtOneAndHalf ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 420, minutesWorkedToday := 480 } : Case) == 0)

-- 7h scheduled, 8h01 worked (P06): day over 8h; 481-420 = 61 minutes over schedule
#guard (overtimeMinutesAtOneAndHalf ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 420, minutesWorkedToday := 481 } : Case) == 61)

-- 10h scheduled, exactly 12h worked (P06 P07): 720-600 = 120 at 1.5; not over 12 so no double
#guard (overtimeMinutesAtOneAndHalf ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 720 } : Case) == 120 && overtimeMinutesAtDouble ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 720 } : Case) == 0)

-- week crosses 40h, under schedule (P06): 1980+540 = 2520, 120 over 2400; 9h day
#guard (overtimeMinutesAtOneAndHalf ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 540, weekMinutesBeforeToday := 1980 } : Case) == 120)

-- week reaches exactly 40h (P06): 1800+600 = 2400, not in excess of 40h; not over schedule
#guard (overtimeMinutesAtOneAndHalf ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 600, weekMinutesBeforeToday := 1800 } : Case) == 0)

-- one minute over both schedule and 40h (P06): same minute is over both limits; counted once
#guard (overtimeMinutesAtOneAndHalf ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 601, weekMinutesBeforeToday := 1800 } : Case) == 1)

-- week excess larger than daily excess (P06): 60 over schedule, 1900+660-2400 = 160 over week; the 60 are inside the 160
#guard (overtimeMinutesAtOneAndHalf ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 660, weekMinutesBeforeToday := 1900 } : Case) == 160)

-- not adopted, overtime day (P02 P06 P07): functions return 0 when AWS not adopted
#guard (overtimeMinutesAtOneAndHalf ({ affectedEmployees := 6, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 780 } : Case) == 0 && overtimeMinutesAtDouble ({ affectedEmployees := 6, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 780 } : Case) == 0)

-- scheduled day, 12h01 worked (P07): 1 minute over 12 hours
#guard (overtimeMinutesAtDouble ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 721 } : Case) == 1)

-- scheduled day, 13h worked (P07): 780-720 = 60
#guard (overtimeMinutesAtDouble ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 780 } : Case) == 60)

-- extra day, exactly 8h (P07): not in excess of eight hours
#guard (overtimeMinutesAtDouble ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 0, isRegularlyScheduledWorkday := false, minutesWorkedToday := 480 } : Case) == 0)

-- extra day, 8h01 (P07): 1 minute over 8 on a day beyond scheduled workdays
#guard (overtimeMinutesAtDouble ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 0, isRegularlyScheduledWorkday := false, minutesWorkedToday := 481 } : Case) == 1)

-- extra day, 13h (P07 P08): 780-480 = 300 over 8 (includes the 60 over 12, counted once)
#guard (overtimeMinutesAtDouble ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 0, isRegularlyScheduledWorkday := false, minutesWorkedToday := 780 } : Case) == 300)

-- scheduled day, 12h, big week (P07): weekly excess is 1.5 only, never double; not over 12
#guard (overtimeMinutesAtDouble ({ affectedEmployees := 3, approvingVotes := 3, scheduledMinutesToday := 600, minutesWorkedToday := 720, weekMinutesBeforeToday := 2400 } : Case) == 0)

-- exactly two-thirds of 3 (P02): 2/3 is at least two-thirds
#guard (awsAdopted ({ affectedEmployees := 3, approvingVotes := 2 } : Case) == 1)

end CaliforniaLaw.LAB.S511
