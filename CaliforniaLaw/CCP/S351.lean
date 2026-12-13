/-!
# Code of Civil Procedure § 351

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** If, when the cause of action accrues against a person, he is out of the State, the action may be commenced within the term herein limited, after his return to the State, and if, after the cause of action accrues, he departs from the State, the time of his absence is not part of the time limited for the commencement of the action.
-/

/-!
## Choices made where the text is open

- Whether the absence after departure is counted even if the defendant was out of the State at accrual and the absence overlaps the period before the first return: read as the two periods being added, as the header says.
- The text says "the term herein limited" without giving it; periodDays comes from another section.
- The section says nothing about a defendant who is out of the State but still reachable by service; this other tolling question is left out (the header says it does not cover other tolling rules).
-/

/-!
## Points a checker marked as unclear or missing

- the result is a day count from accrual. Whether the last day is inclusive is not addressed by the section.
- a defendant who was out of the State at accrual and never returns cannot be expressed. Under P01 the term never starts running, but the model always produces a finite last day.
-/

namespace CaliforniaLaw.CCP.S351

/-- Facts about a defendant's absence from California (CCP 351). -/
structure Case where
  /-- The term, in days, that the law otherwise gives to commence the action (set by another section). -/
  periodDays : Nat := 0
  /-- P01: when the cause of action accrued, the defendant was out of the State. -/
  outOfStateAtAccrual : Bool := false
  /-- P01: if outOfStateAtAccrual, the days from accrual until the defendant returned to the State; otherwise 0. -/
  daysFromAccrualToReturn : Nat := 0
  /-- P01: total days the defendant was absent from the State after departing following accrual (departures after the cause accrued; not counting the time before the first return in daysFromAccrualToReturn). -/
  daysAbsentAfterDeparture : Nat := 0
  deriving DecidableEq, Repr

/-- The last day to commence the action, counted in days after the day the cause of action accrued: periodDays, plus daysFromAccrualToReturn if outOfStateAtAccrual (term runs from return), plus daysAbsentAfterDeparture (absence does not count). Does NOT cover other tolling rules. -/
/- "If, when the cause of action accrues against a person, he is out of the State, the action
may be commenced within the term herein limited, after his return to the State, and if, after
the cause of action accrues, he departs from the State, the time of his absence is not part of
the time limited for the commencement of the action." -/
def lastDayAfterAccrualDays (c : Case) : Nat :=
  c.periodDays + (if c.outOfStateAtAccrual then c.daysFromAccrualToReturn else 0)
    + c.daysAbsentAfterDeparture

#guard lastDayAfterAccrualDays { periodDays := 365 } == 365
#guard lastDayAfterAccrualDays { periodDays := 365, outOfStateAtAccrual := true, daysFromAccrualToReturn := 10 } == 375
#guard lastDayAfterAccrualDays { periodDays := 365, outOfStateAtAccrual := true, daysFromAccrualToReturn := 0 } == 365
#guard lastDayAfterAccrualDays { periodDays := 365, daysAbsentAfterDeparture := 20 } == 385
#guard lastDayAfterAccrualDays { periodDays := 365, outOfStateAtAccrual := true, daysFromAccrualToReturn := 10, daysAbsentAfterDeparture := 20 } == 395
#guard lastDayAfterAccrualDays { periodDays := 365, outOfStateAtAccrual := false, daysFromAccrualToReturn := 10 } == 365
#guard lastDayAfterAccrualDays { periodDays := 0 } == 0
#guard lastDayAfterAccrualDays { periodDays := 1, daysAbsentAfterDeparture := 1 } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no absence (P01): ordinary term
#guard (lastDayAfterAccrualDays {periodDays := 365} == 365)

-- out at accrual, returns after 30 (P01): term runs after return: 30+365
#guard (lastDayAfterAccrualDays {periodDays := 365, outOfStateAtAccrual := true, daysFromAccrualToReturn := 30} == 395)

-- out at accrual, returns same day (P01): 0 days to return
#guard (lastDayAfterAccrualDays {periodDays := 365, outOfStateAtAccrual := true} == 365)

-- out at accrual, returns after 1 day (P01): 1+365
#guard (lastDayAfterAccrualDays {periodDays := 365, outOfStateAtAccrual := true, daysFromAccrualToReturn := 1} == 366)

-- return days ignored if not out at accrual (P01): first clause only applies when out of state at accrual
#guard (lastDayAfterAccrualDays {periodDays := 365, daysFromAccrualToReturn := 30} == 365)

-- departs later for 10 days (P01): absence not counted
#guard (lastDayAfterAccrualDays {periodDays := 365, daysAbsentAfterDeparture := 10} == 375)

-- departs later for 1 day (P01): absence not counted
#guard (lastDayAfterAccrualDays {periodDays := 365, daysAbsentAfterDeparture := 1} == 366)

-- both (P01): 365+30+10
#guard (lastDayAfterAccrualDays {periodDays := 365, outOfStateAtAccrual := true, daysFromAccrualToReturn := 30, daysAbsentAfterDeparture := 10} == 405)

-- two years, both (P01): 730+100+50
#guard (lastDayAfterAccrualDays {periodDays := 730, outOfStateAtAccrual := true, daysFromAccrualToReturn := 100, daysAbsentAfterDeparture := 50} == 880)

-- zero term (P01): nothing to add
#guard (lastDayAfterAccrualDays {} == 0)

-- one day term, out one day (P01): 1+1
#guard (lastDayAfterAccrualDays {periodDays := 1, outOfStateAtAccrual := true, daysFromAccrualToReturn := 1} == 2)

-- four-year term, absence only (P01): 1460+200
#guard (lastDayAfterAccrualDays {periodDays := 1460, daysAbsentAfterDeparture := 200} == 1660)

end CaliforniaLaw.CCP.S351
