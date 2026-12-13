/-!
# Labor Code § 751.8

Status: **passed**

## The law

Stats. 1995, Ch. 903, Sec. 5 (AB 739, 1995-96 session). In force from 1996-01-01.

**P01** (a) Notwithstanding Section 750, the period of employment may exceed eight hours in any 24-hour period if the employee is paid at the overtime rate of pay for hours worked in excess of that employee’s regularly scheduled shift and for hours worked in excess of 40 hours in a seven-day period.

**P02** Unless regularly scheduled shifts are established pursuant to Section 750.5, overtime rates of pay shall be paid for all hours worked in excess of those hours prescribed by Section 750 as the maximum allowable hours of employment.

**P03** (b) All work performed in any workday in excess of the scheduled hours established by an agreement pursuant to subdivision (b) of Section 750.5 up to and including 12 hours, or in excess of 40 hours in a workweek, shall be compensated at one and one-half times the employee’s regular rate of compensation.

**P04** All work performed in any workday in excess of 12 hours shall be compensated at double the employee’s regular rate of compensation.

**P05** No hours that are compensated at either one and one-half times, or double, the regular rate of compensation shall be included in determining the number of hours an employee has worked in a workweek for purposes of computing premium compensation.
-/

/-!
## Choices made where the text is open

- P01 says "40 hours in a seven-day period" and "overtime rate of pay"; P03 says "40 hours in a workweek" at one and one-half times. Do "seven-day period" and "workweek" mean the same? I treat them as the same and use the header's seven-day workweek.
- P01 does not say how much the overtime rate is and has no 12-hour double-time tier; I use P03 and P04 for the rates and tiers.
- P02: with no agreement, I apply the same tiers as P03/P04 (1.5x from 8 to 12 hours, double after 12) since P04 says "any workday". The text of P02 only says "overtime rates".
- P05: I count straight-time minutes only toward the 40-hour weekly threshold and remove all daily premium minutes from the weekly count. Whether "hours worked" over 40 that fall on days already past the daily threshold are premium once or twice is a reading.
- If scheduled shift is longer than 12 hours (720), I give no time-and-a-half on that day (only double after 720).
- Header gap: no field for a day that has no regular schedule inside an agreement week; scheduledMinutes 0 then makes all minutes overtime.
- regularRateCents is not used; the functions return minutes only.
- Under an agreement, a day whose scheduledMinutes is 0 (no shift scheduled that day): whether all minutes are "in excess of the scheduled hours" or the 8-hour default applies.
- Under an agreement, a scheduled shift longer than 12 hours: how P03's "up to and including 12 hours" interacts with the schedule.
- Whether hours beyond 8 per day without an agreement count as P03 1.5x up to 12 and P04 double beyond 12 is taken from the header's description; P02 itself only says "overtime rates" without fixing the multiplier.
-/

/-!
## Points a checker marked as unclear or missing

- without a 750.5 schedule, P02 requires 'overtime rates' for hours beyond the Section 750 maximum. The code takes that maximum to be 8 hours a day, pays 1.5x up to 12 hours and 2x beyond 12. The section gives neither the Section 750 maximum nor the size of the overtime rate.
- hasScheduleAgreement merges P01's 'regularly scheduled shift' with a P03 schedule set by a 750.5(b) agreement.
-/

namespace CaliforniaLaw.LAB.S751_8

/-- One workday (P01, P03, P04). -/
structure Day where
  /-- Minutes actually worked that workday. -/
  minutesWorked : Nat := 0
  /-- Length of the employee's regularly scheduled shift that day, in minutes (P01, P03). Ignored when no regular schedule exists. -/
  scheduledMinutes : Nat := 0
  deriving DecidableEq, Repr

structure Case where
  /-- Workdays in one seven-day workweek, in order (P01, P03). -/
  days : List Day := []
  /-- Regularly scheduled shifts are established by an alternative workweek agreement under Section 750.5(b) (P02, P03). If false, Section 750's maximum of 8 hours per day (480 minutes) is the threshold (P02). -/
  hasScheduleAgreement : Bool := false
  /-- Employee's regular rate of compensation, in cents per hour (P03, P04). -/
  regularRateCents : Nat := 0
  deriving DecidableEq, Repr

/-- Total minutes in the week paid at one and one-half times the regular rate (P01-P03): in a scheduled-shift week, minutes beyond the day's schedule up to 12 hours (720) per day, plus minutes beyond 40 hours (2400) in the week, counting only hours not already paid at a premium (P05); without an agreement, minutes beyond 8 hours per day (up to 12) plus weekly hours over 40 as above. Does NOT include double-time minutes. -/
-- "(b) All work performed in any workday in excess of the scheduled hours established by an agreement pursuant to
-- subdivision (b) of Section 750.5 up to and including 12 hours, or in excess of 40 hours in a workweek, shall be
-- compensated at one and one-half times the employee's regular rate of compensation."
-- "No hours that are compensated at either one and one-half times, or double, the regular rate of compensation shall be
-- included in determining the number of hours an employee has worked in a workweek for purposes of computing premium compensation."
-- "Unless regularly scheduled shifts are established pursuant to Section 750.5, overtime rates of pay shall be paid for
-- all hours worked in excess of those hours prescribed by Section 750 as the maximum allowable hours" (8 per day).
-- Reading: the daily threshold is the schedule (or 480 without agreement); daily premium minutes are removed from the
-- weekly count; straight-time minutes above 2400 in the week are also time and a half.
def timeAndHalfMinutes (c : Case) : Nat :=
  let daily := (c.days.map (timeAndHalfMinutes.dayHalf c)).foldl (· + ·) 0
  let straight := (c.days.map (fun d => d.minutesWorked - timeAndHalfMinutes.dayHalf c d - (d.minutesWorked - 720))).foldl (· + ·) 0
  daily + (straight - 2400)
where
  threshold (c : Case) (d : Day) : Nat :=
    if c.hasScheduleAgreement then d.scheduledMinutes else 480
  dayHalf (c : Case) (d : Day) : Nat :=
    (min d.minutesWorked 720) - threshold c d

/-- Total minutes in the week paid at double the regular rate: minutes worked in a workday beyond 12 hours (720) (P04). -/
-- "All work performed in any workday in excess of 12 hours shall be compensated at double the employee's regular rate of compensation."
def doubleTimeMinutes (c : Case) : Nat :=
  (c.days.map doubleTimeMinutes.dayDouble).foldl (· + ·) 0
where
  dayDouble (d : Day) : Nat := d.minutesWorked - 720

def dayOf (m : Nat) : Day := { minutesWorked := m }

#guard timeAndHalfMinutes { days := [dayOf 480] } == 0
#guard timeAndHalfMinutes { days := [dayOf 481] } == 1
#guard timeAndHalfMinutes { days := [dayOf 720] } == 240
#guard timeAndHalfMinutes { days := [dayOf 721] } == 240
#guard doubleTimeMinutes { days := [dayOf 720] } == 0
#guard doubleTimeMinutes { days := [dayOf 721] } == 1
-- with schedule agreement
#guard timeAndHalfMinutes { hasScheduleAgreement := true, days := [{ minutesWorked := 600, scheduledMinutes := 600 }] } == 0
#guard timeAndHalfMinutes { hasScheduleAgreement := true, days := [{ minutesWorked := 601, scheduledMinutes := 600 }] } == 1
#guard timeAndHalfMinutes { hasScheduleAgreement := true, days := [{ minutesWorked := 721, scheduledMinutes := 600 }] } == 120
-- weekly: 5 x 8 hours is exactly 40 hours, no overtime
#guard timeAndHalfMinutes { days := List.replicate 5 (dayOf 480) } == 0
#guard timeAndHalfMinutes { days := List.replicate 5 (dayOf 480) ++ [dayOf 1] } == 1
#guard timeAndHalfMinutes { days := List.replicate 6 (dayOf 480) } == 480
-- premium hours do not count toward the 40: 4 days of 600 = 4 x 480 straight, plus one 480 day = 2400 straight
#guard timeAndHalfMinutes { days := List.replicate 4 (dayOf 600) ++ [dayOf 480] } == 480
#guard timeAndHalfMinutes { days := List.replicate 4 (dayOf 600) ++ [dayOf 481] } == 481

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no agreement, exactly 8 hours (P02): only hours beyond 8 are overtime
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 480 }] } : Case) == 0)

-- no agreement, 8 hours 1 minute (P02): one minute over 8 hours
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 481 }] } : Case) == 1)

-- no agreement, 7 hours 59 minutes (P02): under 8 hours
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 479 }] } : Case) == 0)

-- no agreement, exactly 12 hours (P02 P04): 720-480=240 at 1.5; none beyond 12 hours
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 720 }] } : Case) == 240 && doubleTimeMinutes ({ days := [{ minutesWorked := 720 }] } : Case) == 0)

-- no agreement, schedule field ignored (P02): without an agreement the 8-hour maximum is the threshold
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 480, scheduledMinutes := 300 }] } : Case) == 0)

-- no agreement, five 8-hour days (P02 P03): 2400 minutes is exactly 40 hours, not in excess
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 480 }, { minutesWorked := 480 }, { minutesWorked := 480 }, { minutesWorked := 480 }, { minutesWorked := 480 }] } : Case) == 0)

-- no agreement, 40 hours 1 minute (P03): 2401 straight-time minutes, 1 beyond 40 hours
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 480 }, { minutesWorked := 480 }, { minutesWorked := 480 }, { minutesWorked := 480 }, { minutesWorked := 480 }, { minutesWorked := 1 }] } : Case) == 1)

-- no agreement, six 8-hour days (P03): 2880-2400=480 weekly overtime
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 480 }, { minutesWorked := 480 }, { minutesWorked := 480 }, { minutesWorked := 480 }, { minutesWorked := 480 }, { minutesWorked := 480 }] } : Case) == 480)

-- no agreement, five 9-hour days, no double counting (P02 P03 P05): 5x60 daily overtime; premium hours excluded so only 2400 counted toward 40
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 540 }, { minutesWorked := 540 }, { minutesWorked := 540 }, { minutesWorked := 540 }, { minutesWorked := 540 }] } : Case) == 300)

-- no agreement, six 9-hour days (P02 P03 P05): daily 6x60=360; straight 6x480=2880, weekly 480; total 840
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 540 }, { minutesWorked := 540 }, { minutesWorked := 540 }, { minutesWorked := 540 }, { minutesWorked := 540 }, { minutesWorked := 540 }] } : Case) == 840)

-- agreement, exactly scheduled 10 hours (P01 P03): not in excess of scheduled hours
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 600, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 0)

-- agreement, one minute beyond schedule (P03): one minute beyond scheduled 600
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 601, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 1)

-- agreement, exactly 12 hours (P03 P04): up to and including 12 hours is 1.5x
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 720, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 120 && doubleTimeMinutes ({ days := [{ minutesWorked := 720, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 0)

-- agreement, 12 hours 1 minute (P03 P04): minute 721 is double time
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 721, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 120 && doubleTimeMinutes ({ days := [{ minutesWorked := 721, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 1)

-- agreement, 800 minute day (P03 P04): 800-720=80 double
#guard (doubleTimeMinutes ({ days := [{ minutesWorked := 800, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 80)

-- no agreement, 800 minute day double time (P04): any workday over 12 hours is double; 480-720 is 1.5x
#guard (doubleTimeMinutes ({ days := [{ minutesWorked := 800 }] } : Case) == 80 && timeAndHalfMinutes ({ days := [{ minutesWorked := 800 }] } : Case) == 240)

-- agreement, short day (P03): under schedule and under 40 hours
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 480, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 0)

-- agreement, four 10-hour days (P03): 2400 minutes, exactly 40 hours
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 600, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 0)

-- agreement, 40 hours plus one hour (P03): 2460 straight minutes, 60 beyond 40 hours
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 60, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 60)

-- agreement, four 11-hour days (P03 P05): 4x60 daily; straight 2400 so no weekly overtime
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 660, scheduledMinutes := 600 }, { minutesWorked := 660, scheduledMinutes := 600 }, { minutesWorked := 660, scheduledMinutes := 600 }, { minutesWorked := 660, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 240)

-- agreement, mixed week with double time (P03 P04 P05): daily 120 at 1.5 and 80 double; straight 2400+120=2520 gives 120 weekly; 1.5x total 240
#guard (timeAndHalfMinutes ({ days := [{ minutesWorked := 800, scheduledMinutes := 600 }, { minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 120, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 240 && doubleTimeMinutes ({ days := [{ minutesWorked := 800, scheduledMinutes := 600 }, { minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 600, scheduledMinutes := 600 }, { minutesWorked := 120, scheduledMinutes := 600 }], hasScheduleAgreement := true } : Case) == 80)

-- empty week (P03 P04): no work
#guard (timeAndHalfMinutes ({} : Case) == 0 && doubleTimeMinutes ({} : Case) == 0)

end CaliforniaLaw.LAB.S751_8
