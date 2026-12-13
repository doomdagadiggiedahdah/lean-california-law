/-!
# Code of Civil Procedure § 312

Status: **passed**

## The law

Stats. 1897, Ch. 21. In force from between 1897-01-01 and 1899-01-01 (exact day not in files).

**P01** Civil actions, without exception, can only be commenced within the periods prescribed in this title, after the cause of action shall have accrued, unless where, in special cases, a different limitation is prescribed by statute.
-/

/-!
## Choices made where the text is open

- Last day of the period: I read "a period of N years/months/days after accrual" as ending on the matching calendar date (accrual 2020-03-05 plus 1 year gives 2021-03-05, and filing that day is in time). A court could count the day of accrual differently and end the period one day earlier or later. Please confirm.
- When adding months or years gives a day that does not exist (31 January plus 1 month), I used the last day of that month. The section does not say. Please confirm.
- Order of adding a mixed period: years and months first, then days. The section does not say.
- "Without exception" and "unless ... a different limitation is prescribed by statute" seem to pull in opposite directions. I read the statute's period as replacing the title's period, whether it is shorter or longer, as the list of facts states. Please confirm.
- Header lacks facts for tolling, extensions and accrual rules; the header says it does not cover them, so I left them out. Say if they are needed.
- The exact start date of the section (between 1897-01-01 and 1899-01-01) is not in the files. I did not model dates of effect, so cases that accrued before the section took effect are treated like any other.
- Commencing exactly on the anniversary/end date (e.g. accrued 2020-03-10, 1 year, commenced 2021-03-10): the section does not say whether the accrual day is counted, so the last day may be 2021-03-10 or 2021-03-09.
- Commencing on the accrual day itself: "after the cause of action shall have accrued" may or may not exclude the same day.
- Commencing before the accrual date: the section says actions are commenced "after" accrual, but does not say whether a premature action is "timely" for the limitation period.
- Adding months to a month-end date (e.g. Jan 31 + 1 month): the last day may be Feb 28/29 or roll into March; the section gives no rule.
- One year from Feb 29: the end may be Feb 28 or Mar 1 of the next year.
- Order of adding years, months and days in a mixed Period when month lengths differ (e.g. Jan 30 + 1 month + 1 day): not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says actions can only be commenced 'after the cause of action shall have accrued'. That can be read as only marking where the period starts, which is what the code does, or as also making an action commenced before accrual improper. timely(...) returns true when commenced is before accrued, e.g. timely (mk ⟨2020,3,5⟩ ⟨2020,1,1⟩ {years := 1}) == true. The code's stated job is to decide lateness, so this is a fair reading, but under the second reading a premature action would fail P01.
- 'within the periods' gives no rule for counting. The code counts from the accrual date as day zero, treats the anniversary date as the last day (inclusive), and moves a non-existent day to the end of the month (31 Jan + 1 month = 29 Feb; 29 Feb 2020 + 1 year = 28 Feb 2021). These are reasonable choices, but the section's text does not fix them.
- a statute in a special case may prescribe 'a different limitation' that is not a fixed Period counted from accrual. Examples are no limitation at all, or a period running from discovery or some other event. Option Period counted from accrued cannot express this, and that could change the answer.
- Case requires a titlePeriod. P01 sets no period of its own, so a civil action for which neither the title nor a special statute prescribes any period cannot be represented.
- the Date fields are not validated (month 0 or 13, day 0 or 32). Invalid inputs give meaningless results. This does not affect valid facts.
-/

namespace CaliforniaLaw.CCP.S312

/-- A calendar date (Gregorian). -/
structure Date where
  /-- Four-digit year. -/
  year : Nat
  /-- Month of the year, 1 to 12. -/
  month : Nat
  /-- Day of the month, 1 to 31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- A length of time, counted as calendar years, months and days added together. -/
structure Period where
  /-- Whole calendar years. -/
  years : Nat := 0
  /-- Whole calendar months. -/
  months : Nat := 0
  /-- Days. -/
  days : Nat := 0
  deriving DecidableEq, Repr

/-- The facts of one civil action (P01). -/
structure Case where
  /-- Date on which the cause of action accrued (P01: "after the cause of action shall have accrued"). -/
  accrued : Date
  /-- Date on which the civil action was commenced (P01). -/
  commenced : Date
  /-- The limitation period that the other sections of this title prescribe for this kind of action,
      counted from accrual (P01: "the periods prescribed in this title"). The period itself is not
      stated in this section; it is supplied as a fact. -/
  titlePeriod : Period
  /-- A different limitation period prescribed by some statute for this special case, counted from
      accrual (P01: "unless where, in special cases, a different limitation is prescribed by statute").
      `none` if no statute outside the title's ordinary periods prescribes a different one. -/
  otherStatutePeriod : Option Period := none
  deriving DecidableEq, Repr

/-- Whether the civil action was commenced within the time allowed by P01: the different statutory
    period if `otherStatutePeriod` is `some`, otherwise `titlePeriod`, both counted from `accrued`.
    `true` means commenced in time (on or before the last day of the period); `false` means it was
    commenced too late. It does NOT cover tolling, extension, accrual rules, or any defense other
    than the limitation period. -/
-- Helpers (not part of the law's text).

def isLeap (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then (if isLeap y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30
  else 31

def nextDay (d : Date) : Date :=
  if d.day < daysInMonth d.year d.month then { d with day := d.day + 1 }
  else if d.month < 12 then ⟨d.year, d.month + 1, 1⟩
  else ⟨d.year + 1, 1, 1⟩

def addDays (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => addDays (nextDay d) n

/-- Date `p` after `d`. Years and months are added first; a day that does not exist in the
    resulting month is moved to that month's last day (assumption, see the open points above); then days. -/
def addPeriod (d : Date) (p : Period) : Date :=
  let t := d.year * 12 + (d.month - 1) + p.years * 12 + p.months
  let y := t / 12
  let m := t % 12 + 1
  let dd := if d.day < daysInMonth y m then d.day else daysInMonth y m
  addDays ⟨y, m, dd⟩ p.days

/-- `a` is on or before `b`. -/
def dateLe (a b : Date) : Bool :=
  a.year < b.year ||
  (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

/-- Last day on which the action may be commenced: accrual date plus the period
    (assumption: the matching calendar date is still in time, see the open points above). -/
def lastDay (c : Case) : Date :=
  addPeriod c.accrued (match c.otherStatutePeriod with
    | some p => p
    | none => c.titlePeriod)

-- P01: "Civil actions, without exception, can only be commenced within the periods prescribed in
-- this title, after the cause of action shall have accrued, unless where, in special cases, a
-- different limitation is prescribed by statute."
-- The "unless" attaches to the title's periods: if a statute prescribes a different period, that
-- period applies instead (shorter or longer); otherwise the title's period applies.
def timely (c : Case) : Bool :=
  dateLe c.commenced (lastDay c)

-- Test helper.
def mk (a c : Date) (t : Period) (o : Option Period := none) : Case :=
  { accrued := a, commenced := c, titlePeriod := t, otherStatutePeriod := o }

-- Exactly at the limit, one over, one under (1 year title period).
#guard timely (mk ⟨2020,3,5⟩ ⟨2021,3,5⟩ {years := 1}) == true
#guard timely (mk ⟨2020,3,5⟩ ⟨2021,3,6⟩ {years := 1}) == false
#guard timely (mk ⟨2020,3,5⟩ ⟨2021,3,4⟩ {years := 1}) == true
-- Different statute period (2 years) replaces the title's 1 year.
#guard timely (mk ⟨2020,3,5⟩ ⟨2022,3,5⟩ {years := 1} (some {years := 2})) == true
#guard timely (mk ⟨2020,3,5⟩ ⟨2022,3,6⟩ {years := 1} (some {years := 2})) == false
-- Shorter statute period (6 months) also replaces the title's period.
#guard timely (mk ⟨2020,3,5⟩ ⟨2020,9,5⟩ {years := 1} (some {months := 6})) == true
#guard timely (mk ⟨2020,3,5⟩ ⟨2020,9,6⟩ {years := 1} (some {months := 6})) == false
-- Month-end clamp: 31 Jan 2020 plus 1 month is 29 Feb 2020.
#guard timely (mk ⟨2020,1,31⟩ ⟨2020,2,29⟩ {months := 1}) == true
#guard timely (mk ⟨2020,1,31⟩ ⟨2020,3,1⟩ {months := 1}) == false
-- Leap day plus 1 year is 28 Feb 2021.
#guard timely (mk ⟨2020,2,29⟩ ⟨2021,2,28⟩ {years := 1}) == true
#guard timely (mk ⟨2020,2,29⟩ ⟨2021,3,1⟩ {years := 1}) == false
-- Days across a year end: 30 Dec 2020 plus 5 days is 4 Jan 2021.
#guard timely (mk ⟨2020,12,30⟩ ⟨2021,1,4⟩ {days := 5}) == true
#guard timely (mk ⟨2020,12,30⟩ ⟨2021,1,5⟩ {days := 5}) == false
-- Commenced before accrual date is not late.
#guard timely (mk ⟨2020,3,5⟩ ⟨2020,3,5⟩ {}) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1 year, one day before anniversary (P01): within the title period under any reading of the last day (2021-03-09 or 2021-03-10)
#guard (timely { accrued := ⟨2020, 3, 10⟩, commenced := ⟨2021, 3, 9⟩, titlePeriod := ({ years := 1 } : Period) } == true)

-- 1 year, one day after anniversary (P01): past the last day of the one-year title period under any reading
#guard (timely { accrued := ⟨2020, 3, 10⟩, commenced := ⟨2021, 3, 11⟩, titlePeriod := ({ years := 1 } : Period) } == false)

-- 1 year, well within (P01): about six months after accrual, inside one year
#guard (timely { accrued := ⟨2020, 3, 10⟩, commenced := ⟨2020, 9, 1⟩, titlePeriod := ({ years := 1 } : Period) } == true)

-- 1 year, ten years late (P01): can only be commenced within the period; far outside it
#guard (timely { accrued := ⟨2020, 3, 10⟩, commenced := ⟨2030, 1, 1⟩, titlePeriod := ({ years := 1 } : Period) } == false)

-- 30 days, day 29 after accrual (P01): Jan 1 + 30 days = Jan 31; Jan 30 is in time under any reading
#guard (timely { accrued := ⟨2021, 1, 1⟩, commenced := ⟨2021, 1, 30⟩, titlePeriod := ({ days := 30 } : Period) } == true)

-- 30 days, day 31 after accrual (P01): Feb 1 is past Jan 31, the latest possible last day
#guard (timely { accrued := ⟨2021, 1, 1⟩, commenced := ⟨2021, 2, 1⟩, titlePeriod := ({ days := 30 } : Period) } == false)

-- 1 month across year end, one day under (P01): Dec 20 + 1 month = Jan 20; Jan 19 is in time
#guard (timely { accrued := ⟨2020, 12, 20⟩, commenced := ⟨2021, 1, 19⟩, titlePeriod := ({ months := 1 } : Period) } == true)

-- 1 month across year end, one day over (P01): Jan 21 is past Jan 20
#guard (timely { accrued := ⟨2020, 12, 20⟩, commenced := ⟨2021, 1, 21⟩, titlePeriod := ({ months := 1 } : Period) } == false)

-- 1y 2m 3d, one day under (P01): 2020-01-10 + 1y 2m 3d = 2021-03-13 in any order of adding; 03-12 is in time
#guard (timely { accrued := ⟨2020, 1, 10⟩, commenced := ⟨2021, 3, 12⟩, titlePeriod := ({ years := 1, months := 2, days := 3 } : Period) } == true)

-- 1y 2m 3d, one day over (P01): 03-14 is past 2021-03-13
#guard (timely { accrued := ⟨2020, 1, 10⟩, commenced := ⟨2021, 3, 14⟩, titlePeriod := ({ years := 1, months := 2, days := 3 } : Period) } == false)

-- 10 days across month end, under (P01): Mar 25 + 10 days = Apr 4 (March has 31 days); Apr 3 in time
#guard (timely { accrued := ⟨2021, 3, 25⟩, commenced := ⟨2021, 4, 3⟩, titlePeriod := ({ days := 10 } : Period) } == true)

-- 10 days across month end, over (P01): Apr 5 is past Apr 4
#guard (timely { accrued := ⟨2021, 3, 25⟩, commenced := ⟨2021, 4, 5⟩, titlePeriod := ({ days := 10 } : Period) } == false)

-- Shorter special statute: after it but within title period (P01): the different statutory limitation governs instead of the title period; one year is past six months
#guard (timely { accrued := ⟨2020, 1, 15⟩, commenced := ⟨2021, 1, 15⟩, titlePeriod := ({ years := 4 } : Period), otherStatutePeriod := some ({ months := 6 } : Period) } == false)

-- Shorter special statute, one day under (P01): Jan 15 + 6 months = Jul 15; Jul 14 in time
#guard (timely { accrued := ⟨2020, 1, 15⟩, commenced := ⟨2020, 7, 14⟩, titlePeriod := ({ years := 4 } : Period), otherStatutePeriod := some ({ months := 6 } : Period) } == true)

-- Shorter special statute, one day over (P01): Jul 16 past Jul 15 under the special statute
#guard (timely { accrued := ⟨2020, 1, 15⟩, commenced := ⟨2020, 7, 16⟩, titlePeriod := ({ years := 4 } : Period), otherStatutePeriod := some ({ months := 6 } : Period) } == false)

-- Longer special statute: after title period but within it (P01): the different limitation (3 years) replaces the 1-year title period
#guard (timely { accrued := ⟨2020, 5, 5⟩, commenced := ⟨2022, 5, 5⟩, titlePeriod := ({ years := 1 } : Period), otherStatutePeriod := some ({ years := 3 } : Period) } == true)

-- Longer special statute, one day under (P01): 2020-05-05 + 3 years = 2023-05-05; May 4 in time
#guard (timely { accrued := ⟨2020, 5, 5⟩, commenced := ⟨2023, 5, 4⟩, titlePeriod := ({ years := 1 } : Period), otherStatutePeriod := some ({ years := 3 } : Period) } == true)

-- Longer special statute, one day over (P01): May 6 past 2023-05-05
#guard (timely { accrued := ⟨2020, 5, 5⟩, commenced := ⟨2023, 5, 6⟩, titlePeriod := ({ years := 1 } : Period), otherStatutePeriod := some ({ years := 3 } : Period) } == false)

-- Leap day accrual, 1 year, under (P01): last day is Feb 28 or Mar 1 2021 (or a day earlier); Feb 27 in time under all
#guard (timely { accrued := ⟨2020, 2, 29⟩, commenced := ⟨2021, 2, 27⟩, titlePeriod := ({ years := 1 } : Period) } == true)

-- Leap day accrual, 1 year, over (P01): Mar 2 2021 is past any reading of one year from Feb 29 2020
#guard (timely { accrued := ⟨2020, 2, 29⟩, commenced := ⟨2021, 3, 2⟩, titlePeriod := ({ years := 1 } : Period) } == false)

-- 1 year ending in leap February, over (P01): 2019-02-28 + 1 year = 2020-02-28; Feb 29 2020 is one day after
#guard (timely { accrued := ⟨2019, 2, 28⟩, commenced := ⟨2020, 2, 29⟩, titlePeriod := ({ years := 1 } : Period) } == false)

-- 1 year ending in leap February, under (P01): Feb 27 2020 is before 2020-02-28
#guard (timely { accrued := ⟨2019, 2, 28⟩, commenced := ⟨2020, 2, 27⟩, titlePeriod := ({ years := 1 } : Period) } == true)

-- Special statute of zero length, title period long (P01): the special statute governs; a zero period has ended by a month later
#guard (timely { accrued := ⟨2020, 6, 1⟩, commenced := ⟨2020, 7, 1⟩, titlePeriod := ({ years := 10 } : Period), otherStatutePeriod := some ({} : Period) } == false)

end CaliforniaLaw.CCP.S312
