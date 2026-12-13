/-!
# Labor Code § 602

Status: **passed**

## The law

Stats. 1982, Ch. 896, Sec. 2. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** Whenever any trainman has been continuously on duty for 12 hours he shall be relieved and not required or permitted again to go on duty or perform any work for the railroad corporation until he has had at least 10 consecutive hours off duty.
-/

/-!
## Choices made where the text is open

- Is the trigger reached at exactly 12 hours on duty, or only after more than 12 hours? I used exactly 12 hours (720 minutes) as the trigger.
- Does a short break in duty reset "continuously on duty"? The input already gives continuous minutes, so I did not model breaks.
-/

/-!
## Points a checker marked as unclear or missing

- the code does not model whether the rest taken was consecutive, or the ban on voluntary ('permitted') work. It only returns the minimum required rest.
-/

namespace CaliforniaLaw.LAB.S602

/-- Facts about a railroad trainman's duty. -/
structure Case where
  /-- The worker is a trainman employed by a railroad corporation (P01). -/
  isTrainmanOfRailroad : Bool := true
  /-- Minutes the trainman has been continuously on duty (P01). -/
  continuousDutyMinutes : Nat := 0
  deriving DecidableEq, Repr

/-- Minimum consecutive minutes off duty the trainman must be given before going on duty or working again; 0 if the 12-hour trigger has not been reached or section does not apply. Does NOT cover pay or other limits. -/
/- "Whenever any trainman has been continuously on duty for 12 hours he shall be relieved and not required or permitted again to go on duty or perform any work for the railroad corporation until he has had at least 10 consecutive hours off duty."
   Reading: reaching 12 hours (720 minutes) triggers the duty; the rest required is 10 hours (600 minutes). -/
def requiredOffDutyMinutes (c : Case) : Nat :=
  if c.isTrainmanOfRailroad && decide (c.continuousDutyMinutes ≥ 720) then 600 else 0

#guard requiredOffDutyMinutes {} == 0
#guard requiredOffDutyMinutes { continuousDutyMinutes := 719 } == 0
#guard requiredOffDutyMinutes { continuousDutyMinutes := 720 } == 600
#guard requiredOffDutyMinutes { continuousDutyMinutes := 721 } == 600
#guard requiredOffDutyMinutes { continuousDutyMinutes := 1000 } == 600
#guard requiredOffDutyMinutes { continuousDutyMinutes := 720, isTrainmanOfRailroad := false } == 0
#guard requiredOffDutyMinutes { continuousDutyMinutes := 0 } == 0
#guard requiredOffDutyMinutes { continuousDutyMinutes := 60 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no duty (P01): 12 hours not reached
#guard (requiredOffDutyMinutes {continuousDutyMinutes := 0} == 0)

-- 1 minute (P01): 12 hours not reached
#guard (requiredOffDutyMinutes {continuousDutyMinutes := 1} == 0)

-- 10 hours (P01): under 12 hours
#guard (requiredOffDutyMinutes {continuousDutyMinutes := 600} == 0)

-- 11h59m (P01): one minute under 12 hours
#guard (requiredOffDutyMinutes {continuousDutyMinutes := 719} == 0)

-- exactly 12 hours (P01): on duty for 12 hours, at least 10 consecutive hours off
#guard (requiredOffDutyMinutes {continuousDutyMinutes := 720} == 600)

-- 12h01m (P01): over 12 hours
#guard (requiredOffDutyMinutes {continuousDutyMinutes := 721} == 600)

-- 15 hours (P01): minimum stays 10 hours
#guard (requiredOffDutyMinutes {continuousDutyMinutes := 900} == 600)

-- 24 hours (P01): minimum stays 10 hours
#guard (requiredOffDutyMinutes {continuousDutyMinutes := 1440} == 600)

-- very long (P01): minimum stays 10 hours
#guard (requiredOffDutyMinutes {continuousDutyMinutes := 10000} == 600)

-- not trainman, 12 hours (P01): applies only to trainmen
#guard (requiredOffDutyMinutes {isTrainmanOfRailroad := false, continuousDutyMinutes := 720} == 0)

-- not trainman, 800 min (P01): applies only to trainmen
#guard (requiredOffDutyMinutes {isTrainmanOfRailroad := false, continuousDutyMinutes := 800} == 0)

-- not trainman, short (P01): neither condition
#guard (requiredOffDutyMinutes {isTrainmanOfRailroad := false, continuousDutyMinutes := 719} == 0)

end CaliforniaLaw.LAB.S602
