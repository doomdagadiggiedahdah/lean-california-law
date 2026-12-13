/-!
# Labor Code § 510

Status: **passed**

## The law

Stats. 1999, Ch. 134, Sec. 4 (AB 60, 1999-00 session). In force from 2000-01-01.

**P01** (a) Eight hours of labor constitutes a day’s work.

**P02** Any work in excess of eight hours in one workday and any work in excess of 40 hours in any one workweek and the first eight hours worked on the seventh day of work in any one workweek shall be compensated at the rate of no less than one and one-half times the regular rate of pay for an employee.

**P03** Any work in excess of 12 hours in one day shall be compensated at the rate of no less than twice the regular rate of pay for an employee.

**P04** In addition, any work in excess of eight hours on any seventh day of a workweek shall be compensated at the rate of no less than twice the regular rate of pay of an employee.

**P05** Nothing in this section requires an employer to combine more than one rate of overtime compensation in order to calculate the amount to be paid to an employee for any hour of overtime work.

**P06** The requirements of this section do not apply to the payment of overtime compensation to an employee working pursuant to any of the following:

**P07** (1) An alternative workweek schedule adopted pursuant to Section 511.

**P08** (2) An alternative workweek schedule adopted pursuant to a collective bargaining agreement pursuant to Section 514.

**P09** (3) An alternative workweek schedule to which this chapter is inapplicable pursuant to Section 554.

**P10** (b) Time spent commuting to and from the first place at which an employee’s presence is required by the employer shall not be considered to be a part of a day’s work, when the employee commutes in a vehicle that is owned, leased, or subsidized by the employer and is used for the purpose of ridesharing, as defined in Section 522 of the Vehicle Code.

**P11** (c) This section does not affect, change, or limit an employer’s liability under the workers’ compensation law.
-/

/-!
## Choices made where the text is open

- P02: Do daily-overtime hours count toward the 40-hour weekly threshold? I read it as no: only straight-time minutes (first 8 hours of days 1-6) count, so no minute is counted twice. A chronological running total of all hours would give different results in some weeks.
- P02/P04: "seventh day of work in any one workweek" is read as the day with dayOfWorkweek = 7, as the header says. The text could also mean the seventh consecutive day worked. Is the header reading right?
- P10: I read "subsidized" and "ridesharing" as fully covered by the commuteInEmployerRideshare flag. The commute minutes are subtracted only when it is true.
- P05: I read "no combining of rates" to mean each minute is paid at its single highest rate (double time over 1.5). The text only says the employer is not required to combine rates; it doesn't forbid combining them.
- P06-P09: Any one of the three exemptions zeroes all overtime, including the seventh-day and weekly rules. Header facts only; no partial exemption is modelled.
- P01: I use only the 8-hour threshold. P01 does not give a separate rule, so no extra rate follows from it.
- Header: a day with commuteMinutes greater than minutesWorked is not allowed. Subtraction stops at 0 (natural-number subtraction).
- Work on `dayOfWorkweek := 7` when the employee did not work every one of days 1–6. P02 says "the seventh day of work in any one workweek", which may require seven days of work. P04 says "any seventh day of a workweek", which may mean only the calendar position. So it is unclear whether the seventh-day 1.5x and 2x rules apply.
- A week where some day goes over 8 hours and the week's total also goes over 40 hours. The section does not say whether daily overtime hours count toward the 40, or which minutes are the ones "in excess of 40 hours". Example: five 8-hour days plus a 9-hour sixth day could give 9 or 8 hours over 40, and so different 1.5x totals.
- A seventh day of work where days 1–6 alone already exceed 40 hours. The 1.5x weekly-excess minutes and the seventh-day minutes overlap, and how to count them once depends on the same unclear question.
-/

/-!
## Points a checker marked as unclear or missing

- Chronology inside the week (order of hours across days) is only shown by dayOfWorkweek. A different reading of P02's weekly rule would need that order.
- Days with dayOfWorkweek outside 1-7, or duplicate positions, are not rejected. workedAllSeven counts entries, so 7 entries with duplicate positions plus one at position 7 would wrongly create a 'seventh day of work'. The field docs forbid this input.
-/

namespace CaliforniaLaw.LAB.S510

/-- One workday of one employee within a single workweek (LAB 510). -/
structure Day where
  /-- Position of this day within the workweek, 1 to 7 (1 = first day of the workweek,
      7 = seventh day of the workweek). A day with no work is simply omitted from the list
      or has `minutesWorked := 0`. Source: P02, P04. -/
  dayOfWorkweek : Nat := 1
  /-- Minutes of actual work (labor) on this workday (a workday is one day, P01–P03), as counted
      BEFORE applying the P10 commute exclusion. It does NOT include unpaid off-duty meal periods,
      off-duty breaks or other non-work time within the shift. It does NOT include a commute that
      is not work (e.g. driving one's own car to the job site): enter such a commute as 0 here.
      It DOES include `commuteMinutes`. Unit: minutes. Source: P01–P04. -/
  minutesWorked : Nat := 0
  /-- Of `minutesWorked`, the minutes of commuting to and from the first place at which the
      employer requires the employee's presence that were counted as work time. Use 0 if the
      commute was not counted as work. Unit: minutes. Must be at most `minutesWorked`.
      Source: P10. -/
  commuteMinutes : Nat := 0
  /-- True if that commute was in a vehicle owned, leased, or subsidized by the employer and used
      for ridesharing as defined in Vehicle Code Section 522 (the section leaves that definition to
      another section; this is one yes/no field). If true, the `commuteMinutes` are not part of the
      day's work and are subtracted from `minutesWorked`. If false, nothing is subtracted.
      Source: P10. -/
  commuteInEmployerRideshare : Bool := false
  deriving DecidableEq, Repr

/-- One employee's workweek (LAB 510). The section is in force from 2000-01-01, so every Case is
    a workweek falling entirely on or after 2000-01-01; earlier workweeks are not asked. -/
structure Case where
  /-- The days worked in the one workweek, each with its position 1–7 in the workweek.
      At most one entry per `dayOfWorkweek`. Source: P02, P04. -/
  days : List Day := []
  /-- Regular rate of pay, in cents per hour. Source: P02, P03, P04. -/
  regularRateCents : Nat := 0
  /-- True only if the employee works under an alternative workweek schedule that was actually and
      validly adopted pursuant to Section 511. False if the employer merely calls it a 511
      schedule but it was not properly adopted. (Validity is decided by Section 511, not here;
      this is one yes/no field.) Source: P07. -/
  altWorkweekSec511 : Bool := false
  /-- True only if the schedule was actually and validly adopted pursuant to a collective
      bargaining agreement under Section 514 (validity decided there). Source: P08. -/
  altWorkweekCBASec514 : Bool := false
  /-- True only if this chapter is in fact inapplicable to the employee's alternative workweek
      schedule under Section 554 (decided there). Source: P09. -/
  altWorkweekSec554 : Bool := false
  deriving DecidableEq, Repr

/-! Helper definitions (not part of the fixed header). -/

/-- Sum of a list of naturals. -/
def sumNat (l : List Nat) : Nat := l.foldl (· + ·) 0

/-- P10: "Time spent commuting to and from the first place at which an employee's presence is
    required by the employer shall not be considered to be a part of a day's work, when the
    employee commutes in a vehicle that is owned, leased, or subsidized by the employer and is
    used for the purpose of ridesharing". Work minutes of the day after the P10 exclusion. -/
def dayMinutes (d : Day) : Nat :=
  if d.commuteInEmployerRideshare then d.minutesWorked - d.commuteMinutes else d.minutesWorked

/-- True on the seventh day of the workweek (P02, P04). -/
def isSeventh (d : Day) : Bool := d.dayOfWorkweek == 7

/-- P02: "the first eight hours worked on the seventh day of work in any one workweek". The seventh
    day OF WORK is the seventh day actually worked, so it exists only when work (after P10) was
    done on all seven days of the workweek. -/
def workedAllSeven (c : Case) : Bool :=
  (c.days.filter fun d => dayMinutes d > 0).length == 7

/-- True if this day is the seventh day of work in the week (P02): position 7 and all seven
    days worked. -/
def seventhDayOfWork (all7 : Bool) (d : Day) : Bool := isSeventh d && all7

/-- P02: "any work in excess of eight hours in one workday ... and the first eight hours worked
    on the seventh day of work in any one workweek shall be compensated at ... one and one-half
    times". Minutes of daily time-and-a-half (P01: eight hours = 480 minutes).
    Days 1-6: minutes from 480 up to 720. Seventh day of work: the first 480 minutes.
    Position 7 when not the seventh day of work: none (minutes over 480 are double, P04). -/
def dailyOT15 (all7 : Bool) (d : Day) : Nat :=
  let m := dayMinutes d
  if seventhDayOfWork all7 d then Nat.min m 480
  else if isSeventh d then 0
  else Nat.min m 720 - Nat.min m 480

/-- P03: "Any work in excess of 12 hours in one day shall be compensated at ... twice".
    P04: "any work in excess of eight hours on any seventh day of a workweek ... twice".
    Minutes of daily double time. -/
def dailyOT2 (d : Day) : Nat :=
  let m := dayMinutes d
  if isSeventh d then m - 480 else m - 720

/-- Minutes of a day that are not daily overtime (straight-time minutes). The seventh day of work
    has none (its first eight hours are already time-and-a-half under P02). -/
def straightMinutes (all7 : Bool) (d : Day) : Nat :=
  if seventhDayOfWork all7 d then 0 else Nat.min (dayMinutes d) 480

/-- P02: "any work in excess of 40 hours in any one workweek ... one and one-half times".
    Reading chosen (flagged in the open points above): only straight-time minutes count toward the 40 hours,
    so a minute already paid as daily overtime is not counted twice (P05). -/
def weeklyOT15 (c : Case) : Nat :=
  sumNat (c.days.map (straightMinutes (workedAllSeven c))) - 2400

/-- P06-P09: "The requirements of this section do not apply to ... an alternative workweek schedule
    adopted pursuant to Section 511 ... Section 514 ... [or] to which this chapter is inapplicable
    pursuant to Section 554". Any one of the three exempts. -/
def exempt (c : Case) : Bool :=
  c.altWorkweekSec511 || c.altWorkweekCBASec514 || c.altWorkweekSec554

-- P05: "Nothing in this section requires an employer to combine more than one rate of overtime
-- compensation". Each minute is counted once at its highest rate.
/-- Overtime minutes in the workweek that must be paid at (at least) one and one-half times the
    regular rate and NOT at double time: counts each minute exactly once, at the highest single
    rate that applies (no combining of rates, P05). Unit: minutes. Commute minutes excluded per
    P10. Result is 0 if any of the three alternative-workweek exemptions applies (P06–P09).
    Does NOT cover double-time minutes, any pay amounts, or workers' compensation (P11). -/
def overtimeMinutesAt1_5 (c : Case) : Nat :=
  if exempt c then 0 else sumNat (c.days.map (dailyOT15 (workedAllSeven c))) + weeklyOT15 c

/-- Overtime minutes in the workweek that must be paid at (at least) twice the regular rate
    (P03, P04): each minute counted once, with no combining of rates (P05). Unit: minutes.
    Commute minutes excluded per P10. Result is 0 if any of the three exemptions applies
    (P06–P09). Does NOT cover time-and-a-half minutes or pay amounts. -/
def overtimeMinutesAt2 (c : Case) : Nat :=
  if exempt c then 0 else sumNat (c.days.map dailyOT2)

/-- Minimum total pay in cents for ALL overtime minutes in the workweek, that is, the full
    minimum compensation for those minutes (not just the premium), each minute paid at 1.5 or 2
    times `regularRateCents` per hour per the two functions above. Unit: cents, rounded down
    once on the total (minutes × rate × multiplier / 60). Does NOT include pay for non-overtime
    minutes, or workers' compensation liability (P11). 0 if an exemption applies. -/
def minimumOvertimePayCents (c : Case) : Nat :=
  (overtimeMinutesAt1_5 c * c.regularRateCents * 3 + overtimeMinutesAt2 c * c.regularRateCents * 4) / 120

-- Tests
-- exactly 40 hours over five 8-hour days: no overtime
#guard overtimeMinutesAt1_5 { days := [1,2,3,4,5].map fun i => { dayOfWorkweek := i, minutesWorked := 480 } } == 0
-- one minute over 8 hours on a weekday
#guard overtimeMinutesAt1_5 { days := [{ dayOfWorkweek := 1, minutesWorked := 481 }] } == 1
-- exactly 12 hours: 240 minutes at 1.5, none at double
#guard overtimeMinutesAt1_5 { days := [{ dayOfWorkweek := 1, minutesWorked := 720 }] } == 240
#guard overtimeMinutesAt2 { days := [{ dayOfWorkweek := 1, minutesWorked := 720 }] } == 0
-- one minute over 12 hours
#guard overtimeMinutesAt2 { days := [{ dayOfWorkweek := 1, minutesWorked := 721 }] } == 1
-- position 7 but only one day worked: not the seventh day of work, no 1.5 minutes
#guard overtimeMinutesAt1_5 { days := [{ dayOfWorkweek := 7, minutesWorked := 480 }] } == 0
#guard minimumOvertimePayCents { days := [{ dayOfWorkweek := 7, minutesWorked := 480 }], regularRateCents := 1000 } == 0
-- day 1 at 8h and day 7 at 9h: 60 double minutes, nothing at 1.5
#guard overtimeMinutesAt1_5 { days := [{ dayOfWorkweek := 1, minutesWorked := 480 }, { dayOfWorkweek := 7, minutesWorked := 540 }] } == 0
#guard overtimeMinutesAt2 { days := [{ dayOfWorkweek := 1, minutesWorked := 480 }, { dayOfWorkweek := 7, minutesWorked := 540 }] } == 60
-- all seven days worked, 8h each: day 7 is 480 at 1.5, plus 480 weekly from days 1-6
#guard overtimeMinutesAt1_5 { days := [1,2,3,4,5,6,7].map fun i => { dayOfWorkweek := i, minutesWorked := 480 } } == 960
-- all seven days worked, day 7 at 481: one double minute
#guard overtimeMinutesAt2 { days := ([1,2,3,4,5,6].map fun i => { dayOfWorkweek := i, minutesWorked := 480 }) ++ [{ dayOfWorkweek := 7, minutesWorked := 481 }] } == 1
-- seventh day: one more minute is double

#guard overtimeMinutesAt2 { days := [{ dayOfWorkweek := 7, minutesWorked := 480 }] } == 0
#guard overtimeMinutesAt2 { days := [{ dayOfWorkweek := 7, minutesWorked := 481 }] } == 1
-- weekly: six 8-hour days = 48 hours, 8 hours weekly overtime
#guard overtimeMinutesAt1_5 { days := [1,2,3,4,5,6].map fun i => { dayOfWorkweek := i, minutesWorked := 480 } } == 480
-- weekly: 40 hours plus one minute
#guard overtimeMinutesAt1_5 { days := ([1,2,3,4,5].map fun i => { dayOfWorkweek := i, minutesWorked := 480 }) ++ [{ dayOfWorkweek := 6, minutesWorked := 1 }] } == 1
-- rideshare commute excluded, 540 - 60 = 480; not excluded otherwise
#guard overtimeMinutesAt1_5 { days := [{ minutesWorked := 540, commuteMinutes := 60, commuteInEmployerRideshare := true }] } == 0
#guard overtimeMinutesAt1_5 { days := [{ minutesWorked := 540, commuteMinutes := 60 }] } == 60
-- exemption gives zero
#guard overtimeMinutesAt2 { days := [{ minutesWorked := 780 }], altWorkweekSec511 := true } == 0
-- pay: 2h at 1.5 x $20 = $60
#guard minimumOvertimePayCents { days := [{ minutesWorked := 600 }], regularRateCents := 2000 } == 6000
-- pay: 4h at 1.5 x $10 + 1h at 2 x $10 = $80
#guard minimumOvertimePayCents { days := [{ minutesWorked := 780 }], regularRateCents := 1000 } == 8000
-- pay rounds down: 1 minute x 1001 x 1.5 / 60 = 25.025
#guard minimumOvertimePayCents { days := [{ minutesWorked := 481 }], regularRateCents := 1001 } == 25

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day exactly 8 hours (P01 P02): 8 hours is not in excess of eight hours
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 480}]} : Case) == 0)

-- day 7h59m (P01 P02): under eight hours
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 479}]} : Case) == 0)

-- day 8h01m (P02): one minute in excess of eight hours in one workday
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 481}]} : Case) == 1)

-- day exactly 12 hours (P02 P03): hours 9-12 at 1.5x; 12 hours is not in excess of 12
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 720}]} : Case) == 240 && overtimeMinutesAt2 ({days := [{dayOfWorkweek := 1, minutesWorked := 720}]} : Case) == 0)

-- day 12h01m, 1.5x (P02 P03 P05): minute 721 is paid double, not also 1.5x
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 721}]} : Case) == 240)

-- day 12h01m, 2x (P03): one minute in excess of 12 hours
#guard (overtimeMinutesAt2 ({days := [{dayOfWorkweek := 1, minutesWorked := 721}]} : Case) == 1)

-- day 12h01m pay (P02 P03): (240*1.5 + 1*2) * 2000 / 60 = 724000/60 = 12066.67, rounded down
#guard (minimumOvertimePayCents ({days := [{dayOfWorkweek := 1, minutesWorked := 721}], regularRateCents := 2000} : Case) == 12066)

-- two long days summed (P02): 120 + 60 minutes over eight hours; week total 19 hours
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 600}, {dayOfWorkweek := 2, minutesWorked := 540}]} : Case) == 180)

-- week exactly 40 hours (P02): 40 hours is not in excess of 40; no day over 8
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 480}, {dayOfWorkweek := 2, minutesWorked := 480}, {dayOfWorkweek := 3, minutesWorked := 480}, {dayOfWorkweek := 4, minutesWorked := 480}, {dayOfWorkweek := 5, minutesWorked := 480}]} : Case) == 0)

-- week 40h01m (P02): one minute in excess of 40 hours in the workweek
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 480}, {dayOfWorkweek := 2, minutesWorked := 480}, {dayOfWorkweek := 3, minutesWorked := 480}, {dayOfWorkweek := 4, minutesWorked := 480}, {dayOfWorkweek := 5, minutesWorked := 480}, {dayOfWorkweek := 6, minutesWorked := 1}]} : Case) == 1)

-- six 8-hour days (P02): 48 hours, 8 over 40; no day over 8, no seventh day
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 480}, {dayOfWorkweek := 2, minutesWorked := 480}, {dayOfWorkweek := 3, minutesWorked := 480}, {dayOfWorkweek := 4, minutesWorked := 480}, {dayOfWorkweek := 5, minutesWorked := 480}, {dayOfWorkweek := 6, minutesWorked := 480}]} : Case) == 480)

-- seventh day exactly 8 hours, 1.5x (P02 P04): first eight hours on the seventh day of work at 1.5x; week total 38 hours
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 300}, {dayOfWorkweek := 2, minutesWorked := 300}, {dayOfWorkweek := 3, minutesWorked := 300}, {dayOfWorkweek := 4, minutesWorked := 300}, {dayOfWorkweek := 5, minutesWorked := 300}, {dayOfWorkweek := 6, minutesWorked := 300}, {dayOfWorkweek := 7, minutesWorked := 480}]} : Case) == 480)

-- seventh day exactly 8 hours, 2x (P04): nothing in excess of eight hours on the seventh day
#guard (overtimeMinutesAt2 ({days := [{dayOfWorkweek := 1, minutesWorked := 300}, {dayOfWorkweek := 2, minutesWorked := 300}, {dayOfWorkweek := 3, minutesWorked := 300}, {dayOfWorkweek := 4, minutesWorked := 300}, {dayOfWorkweek := 5, minutesWorked := 300}, {dayOfWorkweek := 6, minutesWorked := 300}, {dayOfWorkweek := 7, minutesWorked := 480}]} : Case) == 0)

-- seventh day 8h01m, 1.5x (P02 P04 P05): first eight hours at 1.5x; minute 481 is double, counted once
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 300}, {dayOfWorkweek := 2, minutesWorked := 300}, {dayOfWorkweek := 3, minutesWorked := 300}, {dayOfWorkweek := 4, minutesWorked := 300}, {dayOfWorkweek := 5, minutesWorked := 300}, {dayOfWorkweek := 6, minutesWorked := 300}, {dayOfWorkweek := 7, minutesWorked := 481}]} : Case) == 480)

-- seventh day 8h01m, 2x (P04): one minute in excess of eight hours on the seventh day; week 38h01m
#guard (overtimeMinutesAt2 ({days := [{dayOfWorkweek := 1, minutesWorked := 300}, {dayOfWorkweek := 2, minutesWorked := 300}, {dayOfWorkweek := 3, minutesWorked := 300}, {dayOfWorkweek := 4, minutesWorked := 300}, {dayOfWorkweek := 5, minutesWorked := 300}, {dayOfWorkweek := 6, minutesWorked := 300}, {dayOfWorkweek := 7, minutesWorked := 481}]} : Case) == 1)

-- seventh day 13 hours (P02 P03 P04 P05): hours 9-13 double (P04, P03 overlap counted once), first 8 at 1.5x; week 37 hours
#guard (overtimeMinutesAt2 ({days := [{dayOfWorkweek := 1, minutesWorked := 240}, {dayOfWorkweek := 2, minutesWorked := 240}, {dayOfWorkweek := 3, minutesWorked := 240}, {dayOfWorkweek := 4, minutesWorked := 240}, {dayOfWorkweek := 5, minutesWorked := 240}, {dayOfWorkweek := 6, minutesWorked := 240}, {dayOfWorkweek := 7, minutesWorked := 780}]} : Case) == 300 && overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 240}, {dayOfWorkweek := 2, minutesWorked := 240}, {dayOfWorkweek := 3, minutesWorked := 240}, {dayOfWorkweek := 4, minutesWorked := 240}, {dayOfWorkweek := 5, minutesWorked := 240}, {dayOfWorkweek := 6, minutesWorked := 240}, {dayOfWorkweek := 7, minutesWorked := 780}]} : Case) == 480)

-- rideshare commute removes daily OT (P02 P10): 60 commute minutes not part of the day's work, leaving 8 hours
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 540, commuteMinutes := 60, commuteInEmployerRideshare := true}]} : Case) == 0)

-- non-rideshare commute counts (P02 P10): P10 exclusion needs the employer rideshare vehicle; 9 hours of work
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 540, commuteMinutes := 60, commuteInEmployerRideshare := false}]} : Case) == 60)

-- rideshare commute on 13-hour day (P02 P03 P10): 12 hours after excluding commute: none over 12, 240 over 8
#guard (overtimeMinutesAt2 ({days := [{dayOfWorkweek := 1, minutesWorked := 780, commuteMinutes := 60, commuteInEmployerRideshare := true}]} : Case) == 0 && overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 780, commuteMinutes := 60, commuteInEmployerRideshare := true}]} : Case) == 240)

-- pay 1 minute rounding (P02): 1 * 1001 * 1.5 / 60 = 25.025, rounded down
#guard (minimumOvertimePayCents ({days := [{dayOfWorkweek := 1, minutesWorked := 481}], regularRateCents := 1001} : Case) == 25)

-- exemption 511 (P06 P07): section does not apply to a valid 511 alternative workweek
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 780}], regularRateCents := 2000, altWorkweekSec511 := true} : Case) == 0 && overtimeMinutesAt2 ({days := [{dayOfWorkweek := 1, minutesWorked := 780}], regularRateCents := 2000, altWorkweekSec511 := true} : Case) == 0 && minimumOvertimePayCents ({days := [{dayOfWorkweek := 1, minutesWorked := 780}], regularRateCents := 2000, altWorkweekSec511 := true} : Case) == 0)

-- exemption 514 CBA (P06 P08): section does not apply to a 514 CBA alternative workweek
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 780}], regularRateCents := 2000, altWorkweekCBASec514 := true} : Case) == 0 && overtimeMinutesAt2 ({days := [{dayOfWorkweek := 1, minutesWorked := 780}], regularRateCents := 2000, altWorkweekCBASec514 := true} : Case) == 0 && minimumOvertimePayCents ({days := [{dayOfWorkweek := 1, minutesWorked := 780}], regularRateCents := 2000, altWorkweekCBASec514 := true} : Case) == 0)

-- exemption 554 (P06 P09): chapter inapplicable under 554
#guard (overtimeMinutesAt1_5 ({days := [{dayOfWorkweek := 1, minutesWorked := 780}], regularRateCents := 2000, altWorkweekSec554 := true} : Case) == 0 && overtimeMinutesAt2 ({days := [{dayOfWorkweek := 1, minutesWorked := 780}], regularRateCents := 2000, altWorkweekSec554 := true} : Case) == 0 && minimumOvertimePayCents ({days := [{dayOfWorkweek := 1, minutesWorked := 780}], regularRateCents := 2000, altWorkweekSec554 := true} : Case) == 0)

-- no exemption 13-hour day pay (P02 P03): (240*1.5 + 60*2) * 2000 / 60 = 480 * 2000 / 60 = 16000
#guard (minimumOvertimePayCents ({days := [{dayOfWorkweek := 1, minutesWorked := 780}], regularRateCents := 2000} : Case) == 16000)

-- audit 1 case 0 (whole section): P02 premiums the seventh day *of work*, which means the seventh day the employee actually worked in the week. Here only one day was worked, so it is the first day of work, not the seventh. The 480 minutes are also not over 8 hours in a day or 40 in the week, so there are no time-and-a-half minutes.
#guard (overtimeMinutesAt1_5 { days := [{ dayOfWorkweek := 7, minutesWorked := 480 }] } == 0)

-- audit 1 case 1 (whole section): P04 is worded differently from P02: it says the seventh day *of a workweek*, which is a position in the week, not a count of days worked. So the 60 minutes beyond 8 hours on day 7 are double time, and P05 means each minute is paid at one rate only. Nothing is left at 1.5x (1020 total minutes is under 40 hours, and day 1 has no excess). That gives 0.
#guard (overtimeMinutesAt1_5 { days := [{ dayOfWorkweek := 1, minutesWorked := 480 }, { dayOfWorkweek := 7, minutesWorked := 540 }] } == 0)

-- audit 1 case 2 (whole section): The single 480-minute day is the employee's only day of work, so it is not the 'seventh day of work' under P02. It has no hours over 8 (so P03 and P04 don't apply) and the week is under 40 hours. No minute is overtime, so the minimum overtime pay is 0.
#guard (minimumOvertimePayCents { days := [{ dayOfWorkweek := 7, minutesWorked := 480 }], regularRateCents := 1000 } == 0)

-- audit 2 case 0 (whole section): 481 minutes on day 1 gives exactly 1 overtime minute at 1.5x (no double time, no seventh day), so the exact amount is 1 x 1001 x 1.5 / 60 = 25.025 cents, which the defined result rounds down once to 25. 25 x 120 = 3000 < 3003, so the claim (which needs at least 25.025, i.e. no rounding down) is false.
#guard !(Nat.ble (1 * 1001 * 3) (minimumOvertimePayCents { days := [{ dayOfWorkweek := 1, minutesWorked := 481 }], regularRateCents := 1001 } * 120))

end CaliforniaLaw.LAB.S510
