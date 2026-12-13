/-!
# Code of Civil Procedure § 356

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** When the commencement of an action is stayed by injunction or statutory prohibition, the time of the continuance of the injunction or prohibition is not part of the time limited for the commencement of the action.
-/

/-!
## Choices made where the text is open

- If a stay lasted only part of the time after the claim accrued, or began before accrual, does all of stayDays still count? I assumed stayDays is already the part that falls within the limitation period.
- Several overlapping stays: I assume stayDays is the combined, non-overlapping total.
-/

/-!
## Points a checker marked as unclear or missing

- the starting point of the limitation period and overlapping stays are not modeled; stayDays must count only the time the injunction or prohibition continued.
-/

namespace CaliforniaLaw.CCP.S356

/-- Facts about a stay on commencing an action (CCP 356). Time in days. -/
structure Case where
  /-- The commencement of the action was stayed by injunction or statutory prohibition (P01). -/
  commencementStayed : Bool := false
  /-- Days the injunction or prohibition continued (P01). -/
  stayDays : Nat := 0
  /-- Days of the otherwise applicable limitation period for commencing the action (from another section) (P01). -/
  limitPeriodDays : Nat := 0
  deriving DecidableEq, Repr

/-- Days of the stay that are not counted toward the time limited for commencing the action (P01). 0 if not stayed. -/
/- P01: "When the commencement of an action is stayed by injunction or statutory prohibition, the time of the continuance of the injunction or prohibition is not part of the time limited for the commencement of the action." -/
def excludedDays (c : Case) : Nat :=
  if c.commencementStayed then c.stayDays else 0

/-- Total days after accrual, counting calendar days, within which the action must be commenced: limit period plus excluded days (P01). Does not cover when the period starts or other tolling rules. -/
/- P01: the excluded time is not part of the limit, so the limit is extended by that time. -/
def totalDaysAllowed (c : Case) : Nat :=
  c.limitPeriodDays + excludedDays c

#guard excludedDays ({} : Case) == 0
#guard excludedDays ({ stayDays := 30 } : Case) == 0
#guard excludedDays ({ commencementStayed := true, stayDays := 30 } : Case) == 30
#guard excludedDays ({ commencementStayed := true, stayDays := 0 } : Case) == 0
#guard excludedDays ({ commencementStayed := true, stayDays := 1 } : Case) == 1
#guard totalDaysAllowed ({ limitPeriodDays := 365 } : Case) == 365
#guard totalDaysAllowed ({ limitPeriodDays := 365, commencementStayed := true, stayDays := 30 } : Case) == 395
#guard totalDaysAllowed ({ limitPeriodDays := 365, stayDays := 30 } : Case) == 365
#guard totalDaysAllowed ({ limitPeriodDays := 0, commencementStayed := true, stayDays := 10 } : Case) == 10

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not stayed (P01): no stay, nothing excluded
#guard (excludedDays {stayDays := 30, limitPeriodDays := 365} == 0)

-- not stayed, default (P01): no stay
#guard (excludedDays {} == 0)

-- stayed 30 days (P01): continuance of stay not part of time
#guard (excludedDays {commencementStayed := true, stayDays := 30, limitPeriodDays := 365} == 30)

-- stayed zero days (P01): zero-day stay
#guard (excludedDays {commencementStayed := true, stayDays := 0, limitPeriodDays := 365} == 0)

-- stayed one day (P01): one day excluded
#guard (excludedDays {commencementStayed := true, stayDays := 1} == 1)

-- stay longer than limit period (P01): whole continuance excluded, not capped
#guard (excludedDays {commencementStayed := true, stayDays := 500, limitPeriodDays := 365} == 500)

-- total with stay (P01): 365 + 30
#guard (totalDaysAllowed {commencementStayed := true, stayDays := 30, limitPeriodDays := 365} == 395)

-- total without stay (P01): no stay
#guard (totalDaysAllowed {stayDays := 30, limitPeriodDays := 365} == 365)

-- total long stay (P01): 730 + 1000
#guard (totalDaysAllowed {commencementStayed := true, stayDays := 1000, limitPeriodDays := 730} == 1730)

-- total zero limit with stay (P01): 0 + 10
#guard (totalDaysAllowed {commencementStayed := true, stayDays := 10, limitPeriodDays := 0} == 10)

-- total stayed zero days (P01): 1095 + 0
#guard (totalDaysAllowed {commencementStayed := true, stayDays := 0, limitPeriodDays := 1095} == 1095)

-- total stayed one day (P01): 1095 + 1
#guard (totalDaysAllowed {commencementStayed := true, stayDays := 1, limitPeriodDays := 1095} == 1096)

-- total all zero (P01): 0 + 0
#guard (totalDaysAllowed {} == 0)

end CaliforniaLaw.CCP.S356
