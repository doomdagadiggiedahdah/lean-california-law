/-!
# Labor Code § 1454

Status: **passed**

## The law

Stats. 2013, Ch. 374, Sec. 1 (AB 241, 2013-14 session). In force from 2014-01-01.

**P01** A domestic work employee who is a personal attendant shall not be employed more than nine hours in any workday or more than 45 hours in any workweek unless the employee receives one and one-half times the employee’s regular rate of pay for all hours worked over nine hours in any workday and for all hours worked more than 45 hours in the workweek.
-/

/-!
## Choices made where the text is open

- Overlap of daily and weekly overtime: the section says both "all hours over nine in any workday" and "all hours more than 45 in the workweek" get 1.5x but does not say whether an hour that is both is paid once or twice. Modelled as counted once, as the header describes.
- The text sets the premium rate only as a condition ("unless"); modelled as the minutes that must be paid at 1.5x, not as a prohibition on the hours themselves.
- Whether the workweek is the employer's fixed week, and what counts as a workday (e.g. work across midnight), is not defined here; the header's per-day list is taken as given.
- Weeks with both daily hours over nine and a weekly total over 45 (e.g. five 10-hour days, or five 10-hour days plus 1 hour): the section does not say whether minutes already paid as daily overtime also count toward the weekly overtime (pyramiding), so the total can be read two ways; not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P01 requires premium pay both for hours over 9 in a workday and for hours over 45 in the workweek. The model never counts the same minute twice: its result equals max(daily excess, weekly excess over 2700 minutes). The text does not say whether to stack the two counts, so the non-pyramiding reading is fair.
- The model returns premium minutes and not pay. regularRateCentsPerHour is not used. The 1.5x factor appears only in the description, which is fine for a count of premium hours.
-/

namespace CaliforniaLaw.LAB.S1454

/-- One workweek of a domestic work employee, under LAB 1454. -/
structure Case where
  /-- P01: the employee is a domestic work employee. -/
  isDomesticWorkEmployee : Bool := false
  /-- P01: the employee is a personal attendant. -/
  isPersonalAttendant : Bool := false
  /-- P01: minutes worked in each workday of the workweek, one entry per workday. -/
  minutesPerWorkday : List Nat := []
  /-- P01: the employee's regular rate of pay, in cents per hour. -/
  regularRateCentsPerHour : Nat := 0
  deriving DecidableEq, Repr

/-
"shall not be employed more than nine hours in any workday" -- minutes beyond 540 in each workday.
-/
def dailyOvertime (c : Case) : Nat :=
  c.minutesPerWorkday.foldl (fun a m => a + (m - 540)) 0

-- Total minutes worked in the workweek.
def totalMinutes (c : Case) : Nat :=
  c.minutesPerWorkday.foldl (fun a m => a + m) 0

-- Minutes of the workweek that must be paid at one and one-half times the regular rate:
-- minutes beyond 540 (9 hours) in each workday, plus minutes beyond 2700 (45 hours) in the
-- workweek that are not already counted as daily overtime (total minutes minus daily-overtime minutes minus 2700, floor 0).
-- 0 if the employee is not both a domestic work employee and a personal attendant.
-- Does NOT cover other overtime rules or the pay amount itself.
/-
"A domestic work employee who is a personal attendant shall not be employed more than nine hours in
any workday or more than 45 hours in any workweek unless the employee receives one and one-half
times the employee’s regular rate of pay for all hours worked over nine hours in any workday and
for all hours worked more than 45 hours in the workweek."
Hours over 45 already counted as daily overtime are not counted twice (per the header).
-/
def overtimeMinutes (c : Case) : Nat :=
  if c.isDomesticWorkEmployee && c.isPersonalAttendant then
    dailyOvertime c + (totalMinutes c - dailyOvertime c - 2700)
  else 0

#guard overtimeMinutes ({} : Case) == 0
#guard overtimeMinutes ({ isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [540] } : Case) == 0
#guard overtimeMinutes ({ isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [541] } : Case) == 1
#guard overtimeMinutes ({ isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [539] } : Case) == 0
#guard overtimeMinutes ({ isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [600] } : Case) == 60
#guard overtimeMinutes ({ isDomesticWorkEmployee := true, isPersonalAttendant := false, minutesPerWorkday := [600] } : Case) == 0
#guard overtimeMinutes ({ isDomesticWorkEmployee := false, isPersonalAttendant := true, minutesPerWorkday := [600] } : Case) == 0
-- exactly 45 hours over five days: none
#guard overtimeMinutes ({ isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [540, 540, 540, 540, 540] } : Case) == 0
-- 45 hours and one minute, no day over nine hours: 1
#guard overtimeMinutes ({ isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [500, 500, 500, 500, 500, 201] } : Case) == 1
-- weekly overtime only: seven 400-minute days = 2800
#guard overtimeMinutes ({ isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [400, 400, 400, 400, 400, 400, 400] } : Case) == 100
-- daily overtime not double counted: 600 x5 = 3000, daily 300, weekly 3000-300-2700 = 0
#guard overtimeMinutes ({ isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [600, 600, 600, 600, 600] } : Case) == 300

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 9 hours (P01): not over nine hours
#guard (overtimeMinutes {isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [540]} == 0)

-- 9 hours 1 minute (P01): 1 minute over nine
#guard (overtimeMinutes {isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [541]} == 1)

-- 8h59m (P01): under nine
#guard (overtimeMinutes {isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [539]} == 0)

-- exactly 45 hours week (P01): 2700 minutes, not over 45h
#guard (overtimeMinutes {isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [540, 540, 540, 540, 540]} == 0)

-- 45h 1m week (P01): 2701 total, 1 over
#guard (overtimeMinutes {isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [540, 540, 540, 540, 540, 1]} == 1)

-- 44h59m week (P01): 2699 total
#guard (overtimeMinutes {isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [540, 540, 540, 540, 539]} == 0)

-- six 8-hour days (P01): 2880-2700=180, no daily
#guard (overtimeMinutes {isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [480, 480, 480, 480, 480, 480]} == 180)

-- not personal attendant (P01): rule covers personal attendants only
#guard (overtimeMinutes {isDomesticWorkEmployee := true, isPersonalAttendant := false, minutesPerWorkday := [600]} == 0)

-- not domestic work employee (P01): rule covers domestic work employees only
#guard (overtimeMinutes {isDomesticWorkEmployee := false, isPersonalAttendant := true, minutesPerWorkday := [600]} == 0)

-- no workdays (P01): no hours
#guard (overtimeMinutes {isDomesticWorkEmployee := true, isPersonalAttendant := true} == 0)

-- single 12-hour day (P01): 720-540
#guard (overtimeMinutes {isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [720]} == 180)

-- rate does not matter (P01): minutes only
#guard (overtimeMinutes {isDomesticWorkEmployee := true, isPersonalAttendant := true, minutesPerWorkday := [720], regularRateCentsPerHour := 2000} == 180)

end CaliforniaLaw.LAB.S1454
