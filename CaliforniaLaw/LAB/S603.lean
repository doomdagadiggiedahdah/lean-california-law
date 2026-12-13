/-!
# Labor Code § 603

Status: **passed with doubts**

## The law

Stats. 1982, Ch. 896, Sec. 3. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** No trainman who has been on duty 12 hours in the aggregate in any 24-hour period shall be required or permitted to continue or again go on duty without having had at least 8 consecutive hours off duty.
-/

/-!
## Doubts

- The section counts 12 hours in the aggregate in ANY 24-hour period, which is a rolling window. minutesOnDutyIn24Hours refers to 'the 24-hour period' without saying which one: a calendar day, the 24 hours before the moment in question, or the worst window. Careful readers would fill it differently, and the calendar-day reading gives wrong answers in exactly the split-shift cases the aggregate rule targets. The field also says nothing about whether on-duty time before an 8-hour consecutive rest still counts toward the window. For example: A trainman works 18:00–24:00 on day 1, is off 4 hours, then works 04:00–10:00 on day 2. Each calendar day has 6 hours, so a reader entering calendar-day minutes gets 360 and a 0-minute rest requirement. But the 24 hours from 18:00 day 1 contain 12 hours of duty, so under the section the trainman may not continue or go back on duty without 8 consecutive hours off.
-/

/-!
## Choices made where the text is open

- "Has been on duty 12 hours": read as 720 minutes or more (at least, not strictly more).
- "In any 24-hour period": which window applies (rolling, or since last rest) is left to whoever fills in onDutyMinutesIn24Hours.
- "Trainman" is not defined in this section; it is a yes/no input.
-/

/-!
## Points a checker marked as unclear or missing

- the code does not model whether the required 8 consecutive hours have already been taken, or the difference between 'required' and 'permitted'. It returns only the rest requirement, and the user of the code applies it.
- 'any 24-hour period' is a rolling window. The code takes one pre-computed aggregate, so picking the worst window is left to whoever enters the facts.
-/

namespace CaliforniaLaw.LAB.S603

/-- Facts about one trainman (LAB 603). -/
structure Case where
  /-- The person is a trainman (P01). -/
  isTrainman : Bool := true
  /-- Total minutes on duty, in the aggregate, within the relevant 24-hour period (P01). -/
  onDutyMinutesIn24Hours : Nat := 0
  deriving DecidableEq, Repr

/- "No trainman who has been on duty 12 hours in the aggregate in any 24-hour period shall be required
or permitted to continue or again go on duty without having had at least 8 consecutive hours off duty."
12 hours = 720 minutes, reached at exactly 720; 8 hours = 480 minutes. -/
/-- Minimum number of consecutive minutes off duty required before the trainman may be required or
permitted to continue or again go on duty (P01); 0 if no rest is required. Does NOT cover penalties. -/
def requiredConsecutiveOffDutyMinutes (c : Case) : Nat :=
  if c.isTrainman && decide (720 ≤ c.onDutyMinutesIn24Hours) then 480 else 0

#guard requiredConsecutiveOffDutyMinutes { onDutyMinutesIn24Hours := 720 } = 480
#guard requiredConsecutiveOffDutyMinutes { onDutyMinutesIn24Hours := 719 } = 0
#guard requiredConsecutiveOffDutyMinutes { onDutyMinutesIn24Hours := 721 } = 480
#guard requiredConsecutiveOffDutyMinutes { onDutyMinutesIn24Hours := 0 } = 0
#guard requiredConsecutiveOffDutyMinutes { onDutyMinutesIn24Hours := 1440 } = 480
#guard requiredConsecutiveOffDutyMinutes { isTrainman := false, onDutyMinutesIn24Hours := 900 } = 0
#guard requiredConsecutiveOffDutyMinutes { isTrainman := false, onDutyMinutesIn24Hours := 720 } = 0
#guard requiredConsecutiveOffDutyMinutes { onDutyMinutesIn24Hours := 600 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 12 hours (P01): 12 hours on duty -> 8 hours off
#guard (requiredConsecutiveOffDutyMinutes {onDutyMinutesIn24Hours := 720} == 480)

-- 11h59m (P01): under 12 hours
#guard (requiredConsecutiveOffDutyMinutes {onDutyMinutesIn24Hours := 719} == 0)

-- 12h01m (P01): over 12 hours
#guard (requiredConsecutiveOffDutyMinutes {onDutyMinutesIn24Hours := 721} == 480)

-- zero duty (P01): no duty
#guard (requiredConsecutiveOffDutyMinutes {onDutyMinutesIn24Hours := 0} == 0)

-- 16 hours (P01): at least 8 hours, not more
#guard (requiredConsecutiveOffDutyMinutes {onDutyMinutesIn24Hours := 960} == 480)

-- 8 hours (P01): under 12
#guard (requiredConsecutiveOffDutyMinutes {onDutyMinutesIn24Hours := 480} == 0)

-- not trainman 12h (P01): only trainmen
#guard (requiredConsecutiveOffDutyMinutes {isTrainman := false, onDutyMinutesIn24Hours := 720} == 0)

-- not trainman 15h (P01): only trainmen
#guard (requiredConsecutiveOffDutyMinutes {isTrainman := false, onDutyMinutesIn24Hours := 900} == 0)

-- 24 hours (P01): over 12
#guard (requiredConsecutiveOffDutyMinutes {onDutyMinutesIn24Hours := 1440} == 480)

-- not trainman 0 (P01): no rule
#guard (requiredConsecutiveOffDutyMinutes {isTrainman := false} == 0)

-- 12h exactly, explicit trainman (P01): threshold
#guard (requiredConsecutiveOffDutyMinutes {isTrainman := true, onDutyMinutesIn24Hours := 720} == 480)

-- 1 minute (P01): far under
#guard (requiredConsecutiveOffDutyMinutes {onDutyMinutesIn24Hours := 1} == 0)

end CaliforniaLaw.LAB.S603
