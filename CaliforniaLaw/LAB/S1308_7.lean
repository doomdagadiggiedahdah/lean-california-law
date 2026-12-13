/-!
# Labor Code § 1308.7

Status: **passed**

## The law

Stats. 1993, Ch. 570, Sec. 1 (AB 1837, 1993-94 session). In force from 1993-09-28.

**P01** (a) No minor shall be employed in the entertainment industry more than eight hours in one day of 24 hours, or more than 48 hours in one week, or before 5 a.m., or after 10 p.m. on any day preceding a schoolday.

**P02** However, a minor may work the hours authorized by this section during any evening preceding a nonschoolday until 12:30 a.m. of the nonschoolday.

**P03** (b) For purposes of this section, “schoolday” means any day in which a minor is required to attend school for 240 minutes or more.

**P04** (c) Any person or the agent or officer thereof, or any parent or guardian, who directly or indirectly violates or causes or suffers the violation of this section, is guilty of a misdemeanor punishable by a fine of not less than five hundred dollars ($500) nor more than one thousand dollars ($1,000), or imprisonment in the county jail for not more than 60 days, or both.
-/

/-!
## Choices made where the text is open

- Does the 12:30 a.m. exception ("the hours authorized by this section") relax only the 10 p.m. limit? I assumed yes; the 8-hour, 48-hour and 5 a.m. limits still apply.
- "Before 5 a.m." is checked only against the start minute on the start date; the header has no fact for work that runs past midnight into the next morning before 5 a.m.
- Work is treated as happening only if end is after start; a case with no work period passes the time-of-day checks.
- The header gives no definition of "week", and the minors' hours per day are taken from the supplied minute counts.
- A day preceding a schoolday is judged by nextDaySchoolMinutes >= 240 (exactly 240 counts as a schoolday).
- Whether "one day of 24 hours" is a calendar day or any rolling 24-hour period, for work that crosses midnight.
- Whether, on an evening before a nonschoolday, the minutes after midnight count toward the next date's eight hours or the start date's.
- Whether work ending after midnight on an evening before a nonschoolday also breaks the "before 5 a.m." rule for the next date when it ends at or before 12:30 a.m. (P02 says it is allowed; left untested beyond 12:30).
-/

/-!
## Points a checker marked as unclear or missing

- P02 lets the evening run on to 12:30 a.m. The code handles this only when the record is keyed to the date the work started (end minute above 1440). If the after-midnight part is entered as its own record (start 0, end 30), it is refused under the 5 a.m. rule. The field docs choose the start-date encoding, which is a fair choice.
- The 5 a.m. limit is checked only against the start minute. With one continuous interval this is enough, because any end past 12:30 a.m. already fails the end-time check.
- A Case holds one continuous work interval per date. Split shifts (several intervals on one date) cannot be entered, so a later segment that breaks the 5 a.m. or 10 p.m. limit cannot be shown.
- minutesWorkedInDay and minutesWorkedInWeek are separate inputs. They are not checked against workStartMinute and workEndMinute, so the facts can contradict each other.
-/

namespace CaliforniaLaw.LAB.S1308_7

/-- One work day of one minor (LAB 1308.7). All times refer to the calendar date on which the work starts. -/
structure Case where
  /-- The worker is a minor (P01). -/
  isMinor : Bool := true
  /-- The employment is in the entertainment industry (P01). -/
  inEntertainmentIndustry : Bool := true
  /-- Minutes worked in the 24-hour day in question (P01). -/
  minutesWorkedInDay : Nat := 0
  /-- Minutes worked in the whole week containing that day, including that day (P01). -/
  minutesWorkedInWeek : Nat := 0
  /-- Minute after midnight at which work starts on that date, 0 to 1439 (P01). -/
  workStartMinute : Nat := 0
  /-- Minute after midnight of that date at which work ends; values above 1440 mean after midnight into the next date, e.g. 1470 = 12:30 a.m. next date (P01, P02). -/
  workEndMinute : Nat := 0
  /-- Minutes the minor is required to attend school on the NEXT calendar date (a schoolday is 240 or more; P03). -/
  nextDaySchoolMinutes : Nat := 0
  deriving DecidableEq, Repr

-- "No minor shall be employed in the entertainment industry more than eight hours in one day of 24 hours, or more than 48 hours in one week,
-- or before 5 a.m., or after 10 p.m. on any day preceding a schoolday."
-- "However, a minor may work the hours authorized by this section during any evening preceding a nonschoolday until 12:30 a.m. of the nonschoolday."
-- "'schoolday' means any day in which a minor is required to attend school for 240 minutes or more."
-- Plain reading: the 12:30 a.m. exception relaxes only the 10 p.m. limit; the 8-hour, 48-hour and 5 a.m. limits stay.
-- Work is treated as occurring only if the end is after the start (so the default empty case is allowed).
-- The 5 a.m. limit is checked against the start minute only.
/-- Whether the work described is allowed under subdivision (a) and its evening exception: at most 8 hours in the day, at most 48 hours in the week, not before 5 a.m., and, on a day preceding a schoolday, not after 10 p.m.; if the next day is a nonschoolday, work may run until 12:30 a.m. Returns true if allowed (also true when not a minor or not entertainment industry, as the section does not apply). Does NOT cover penalties (P04). -/
def workAllowed (c : Case) : Bool :=
  if !c.isMinor || !c.inEntertainmentIndustry then true
  else
    let dayOk := decide (c.minutesWorkedInDay ≤ 480)
    let weekOk := decide (c.minutesWorkedInWeek ≤ 2880)
    let working := decide (c.workStartMinute < c.workEndMinute)
    let startOk := !working || decide (300 ≤ c.workStartMinute)
    let isSchoolday := decide (240 ≤ c.nextDaySchoolMinutes)
    let latest := if isSchoolday then 1320 else 1470
    let endOk := !working || decide (c.workEndMinute ≤ latest)
    dayOk && weekOk && startOk && endOk

#guard workAllowed { workStartMinute := 480, workEndMinute := 960, minutesWorkedInDay := 480 } == true
#guard workAllowed { workStartMinute := 480, workEndMinute := 960, minutesWorkedInDay := 481 } == false
#guard workAllowed { minutesWorkedInWeek := 2880 } == true
#guard workAllowed { minutesWorkedInWeek := 2881 } == false
#guard workAllowed { workStartMinute := 300, workEndMinute := 600, minutesWorkedInDay := 300 } == true
#guard workAllowed { workStartMinute := 299, workEndMinute := 600, minutesWorkedInDay := 300 } == false
#guard workAllowed { workStartMinute := 900, workEndMinute := 1320, minutesWorkedInDay := 420, nextDaySchoolMinutes := 300 } == true
#guard workAllowed { workStartMinute := 900, workEndMinute := 1321, minutesWorkedInDay := 420, nextDaySchoolMinutes := 300 } == false
#guard workAllowed { workStartMinute := 1000, workEndMinute := 1470, minutesWorkedInDay := 470, nextDaySchoolMinutes := 0 } == true
#guard workAllowed { workStartMinute := 1000, workEndMinute := 1471, minutesWorkedInDay := 470, nextDaySchoolMinutes := 0 } == false
#guard workAllowed { workStartMinute := 1000, workEndMinute := 1400, nextDaySchoolMinutes := 240 } == false
#guard workAllowed { workStartMinute := 1000, workEndMinute := 1400, nextDaySchoolMinutes := 239, minutesWorkedInDay := 400 } == true
#guard workAllowed { isMinor := false, minutesWorkedInDay := 900, workStartMinute := 0, workEndMinute := 1300 } == true
#guard workAllowed { inEntertainmentIndustry := false, minutesWorkedInDay := 900 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 8 hours daytime before schoolday (P01): exactly 8 hours and exactly 48 hours are not more than the limits
#guard (workAllowed {minutesWorkedInDay := 480, minutesWorkedInWeek := 2880, workStartMinute := 540, workEndMinute := 1020, nextDaySchoolMinutes := 360} == true)

-- 8 hours 1 minute in day (P01): more than eight hours in one day
#guard (workAllowed {minutesWorkedInDay := 481, minutesWorkedInWeek := 481, workStartMinute := 540, workEndMinute := 1021, nextDaySchoolMinutes := 360} == false)

-- 7 hours 59 minutes in day (P01): under eight hours
#guard (workAllowed {minutesWorkedInDay := 479, minutesWorkedInWeek := 479, workStartMinute := 540, workEndMinute := 1019, nextDaySchoolMinutes := 360} == true)

-- 48 hours 1 minute in week (P01): more than 48 hours in one week
#guard (workAllowed {minutesWorkedInDay := 480, minutesWorkedInWeek := 2881, workStartMinute := 540, workEndMinute := 1020, nextDaySchoolMinutes := 360} == false)

-- 47 hours 59 minutes in week (P01): under 48 hours
#guard (workAllowed {minutesWorkedInDay := 480, minutesWorkedInWeek := 2879, workStartMinute := 540, workEndMinute := 1020, nextDaySchoolMinutes := 360} == true)

-- start exactly 5 a.m. (P01): 5 a.m. is not before 5 a.m.
#guard (workAllowed {minutesWorkedInDay := 480, minutesWorkedInWeek := 480, workStartMinute := 300, workEndMinute := 780, nextDaySchoolMinutes := 360} == true)

-- start 4:59 a.m. (P01): work before 5 a.m.
#guard (workAllowed {minutesWorkedInDay := 480, minutesWorkedInWeek := 480, workStartMinute := 299, workEndMinute := 779, nextDaySchoolMinutes := 360} == false)

-- end exactly 10 p.m. before schoolday (P01 P03): no work after 10 p.m.; 240 minutes makes a schoolday
#guard (workAllowed {minutesWorkedInDay := 480, minutesWorkedInWeek := 480, workStartMinute := 840, workEndMinute := 1320, nextDaySchoolMinutes := 240} == true)

-- end 10:01 p.m. before schoolday (P01 P03): work after 10 p.m. on a day preceding a schoolday
#guard (workAllowed {minutesWorkedInDay := 480, minutesWorkedInWeek := 480, workStartMinute := 841, workEndMinute := 1321, nextDaySchoolMinutes := 240} == false)

-- end 12:30 a.m., next day 239 school minutes (P02 P03): 239 minutes is not a schoolday; may work until 12:30 a.m. of the nonschoolday
#guard (workAllowed {minutesWorkedInDay := 480, minutesWorkedInWeek := 480, workStartMinute := 990, workEndMinute := 1470, nextDaySchoolMinutes := 239} == true)

-- end 12:30 a.m., next day 240 school minutes (P01 P03): next day is a schoolday, so no work after 10 p.m.
#guard (workAllowed {minutesWorkedInDay := 480, minutesWorkedInWeek := 480, workStartMinute := 990, workEndMinute := 1470, nextDaySchoolMinutes := 240} == false)

-- end 12:31 a.m. before nonschoolday (P01 P02): past the 12:30 a.m. allowance, which is also before 5 a.m.
#guard (workAllowed {minutesWorkedInDay := 480, minutesWorkedInWeek := 480, workStartMinute := 991, workEndMinute := 1471, nextDaySchoolMinutes := 0} == false)

-- end 11 p.m. before nonschoolday (P02): within the 12:30 a.m. allowance
#guard (workAllowed {minutesWorkedInDay := 480, minutesWorkedInWeek := 480, workStartMinute := 900, workEndMinute := 1380, nextDaySchoolMinutes := 0} == true)

-- end 10:10 p.m., next day 239 school minutes (P01 P02 P03): next day not a schoolday, so 10 p.m. limit does not apply
#guard (workAllowed {minutesWorkedInDay := 480, minutesWorkedInWeek := 480, workStartMinute := 850, workEndMinute := 1330, nextDaySchoolMinutes := 239} == true)

-- nonschoolday eve but over 8 hours (P01 P02): the evening allowance does not lift the eight-hour limit
#guard (workAllowed {minutesWorkedInDay := 481, minutesWorkedInWeek := 481, workStartMinute := 989, workEndMinute := 1470, nextDaySchoolMinutes := 0} == false)

-- not a minor (P01): section applies only to minors
#guard (workAllowed {isMinor := false, minutesWorkedInDay := 600, minutesWorkedInWeek := 3000, workStartMinute := 200, workEndMinute := 1400, nextDaySchoolMinutes := 360} == true)

-- not entertainment industry (P01): section applies only to the entertainment industry
#guard (workAllowed {inEntertainmentIndustry := false, minutesWorkedInDay := 600, minutesWorkedInWeek := 600, workStartMinute := 0, workEndMinute := 600, nextDaySchoolMinutes := 360} == true)

end CaliforniaLaw.LAB.S1308_7
