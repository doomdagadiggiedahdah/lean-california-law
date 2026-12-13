/-!
# Labor Code § 250

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** As used in this article “seasonal labor” means all labor performed by any person hired in this State to perform services outside of this State for a period greater than one month, where the wages are to be paid in this State, not at fixed intervals, but at the termination of such employment.
-/

/-!
## Choices made where the text is open

- P01: how many days is "a period greater than one month"? Assumed more than 30 days (31 qualifies, 30 does not). A calendar month may be 28 to 31 days.
- P01: "not at fixed intervals, but at the termination" is read as requiring both that wages are not paid at fixed intervals and that they are paid at termination.
- P01: "hired in this State" and "wages are to be paid in this State" are taken as given facts, as the header supplies them.
- Whether a period of 29, 30 or 31 days is "greater than one month" (depends on which month and how a month is counted).
-/

/-!
## Points a checker marked as unclear or missing

- 'greater than one month' is read as more than 30 days. With calendar months, a 30-day period spanning February would exceed one month, and a 31-day period equal to a 31-day month would not. periodDays alone cannot tell these apart, and 30 days is a fair reading.
- 'not at fixed intervals, but at the termination' is read as requiring both !paidAtFixedIntervals and paidAtTermination. That matches the text.
-/

namespace CaliforniaLaw.LAB.S250

/-- Facts about one piece of labor (LAB 250, P01). -/
structure Case where
  /-- The person was hired in California (P01). -/
  hiredInState : Bool := false
  /-- The services are performed outside California (P01). -/
  servicesOutsideState : Bool := false
  /-- Length of the period of the work, in days. "Greater than one month" (P01) is left to the rule writer to read in days. -/
  periodDays : Nat := 0
  /-- The wages are to be paid in California (P01). -/
  wagesPaidInState : Bool := false
  /-- The wages are to be paid at fixed intervals (P01). -/
  paidAtFixedIntervals : Bool := false
  /-- The wages are to be paid at the termination of the employment (P01). -/
  paidAtTermination : Bool := false
  deriving DecidableEq, Repr

/-- True when the labor is "seasonal labor" as defined in P01. It does not say what rights follow from that. -/
/- "'seasonal labor' means all labor performed by any person hired in this State to perform services outside of this State for a period greater than one month, where the wages are to be paid in this State, not at fixed intervals, but at the termination of such employment."
   Reading: "one month" is taken as 30 days, so more than 30 days is required. Wages must be both not at fixed intervals and at termination. -/
def isSeasonalLabor (c : Case) : Bool :=
  c.hiredInState && c.servicesOutsideState && decide (c.periodDays > 30) &&
    c.wagesPaidInState && !c.paidAtFixedIntervals && c.paidAtTermination

#guard isSeasonalLabor { hiredInState := true, servicesOutsideState := true, periodDays := 31, wagesPaidInState := true, paidAtTermination := true } = true
#guard isSeasonalLabor { hiredInState := true, servicesOutsideState := true, periodDays := 30, wagesPaidInState := true, paidAtTermination := true } = false
#guard isSeasonalLabor { hiredInState := true, servicesOutsideState := true, periodDays := 29, wagesPaidInState := true, paidAtTermination := true } = false
#guard isSeasonalLabor { hiredInState := true, servicesOutsideState := true, periodDays := 90, wagesPaidInState := true, paidAtTermination := true } = true
#guard isSeasonalLabor { hiredInState := false, servicesOutsideState := true, periodDays := 90, wagesPaidInState := true, paidAtTermination := true } = false
#guard isSeasonalLabor { hiredInState := true, servicesOutsideState := false, periodDays := 90, wagesPaidInState := true, paidAtTermination := true } = false
#guard isSeasonalLabor { hiredInState := true, servicesOutsideState := true, periodDays := 90, wagesPaidInState := false, paidAtTermination := true } = false
#guard isSeasonalLabor { hiredInState := true, servicesOutsideState := true, periodDays := 90, wagesPaidInState := true, paidAtFixedIntervals := true, paidAtTermination := true } = false
#guard isSeasonalLabor { hiredInState := true, servicesOutsideState := true, periodDays := 90, wagesPaidInState := true, paidAtTermination := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements, 60 days (P01): all elements met
#guard (isSeasonalLabor {hiredInState := true, servicesOutsideState := true, periodDays := 60, wagesPaidInState := true, paidAtTermination := true} == true)

-- hired outside state (P01): must be hired in this State
#guard (isSeasonalLabor {hiredInState := false, servicesOutsideState := true, periodDays := 60, wagesPaidInState := true, paidAtTermination := true} == false)

-- services inside state (P01): services outside this State
#guard (isSeasonalLabor {hiredInState := true, servicesOutsideState := false, periodDays := 60, wagesPaidInState := true, paidAtTermination := true} == false)

-- wages paid outside state (P01): wages paid in this State
#guard (isSeasonalLabor {hiredInState := true, servicesOutsideState := true, periodDays := 60, wagesPaidInState := false, paidAtTermination := true} == false)

-- paid at fixed intervals (P01): not at fixed intervals
#guard (isSeasonalLabor {hiredInState := true, servicesOutsideState := true, periodDays := 60, wagesPaidInState := true, paidAtFixedIntervals := true, paidAtTermination := true} == false)

-- not paid at termination (P01): paid at termination
#guard (isSeasonalLabor {hiredInState := true, servicesOutsideState := true, periodDays := 60, wagesPaidInState := true, paidAtTermination := false} == false)

-- fixed intervals and not at termination (P01): both payment elements fail
#guard (isSeasonalLabor {hiredInState := true, servicesOutsideState := true, periodDays := 60, wagesPaidInState := true, paidAtFixedIntervals := true} == false)

-- 28 days (P01): not greater than any month
#guard (isSeasonalLabor {hiredInState := true, servicesOutsideState := true, periodDays := 28, wagesPaidInState := true, paidAtTermination := true} == false)

-- 32 days (P01): greater than any month
#guard (isSeasonalLabor {hiredInState := true, servicesOutsideState := true, periodDays := 32, wagesPaidInState := true, paidAtTermination := true} == true)

-- 1 day (P01): not greater than one month
#guard (isSeasonalLabor {hiredInState := true, servicesOutsideState := true, periodDays := 1, wagesPaidInState := true, paidAtTermination := true} == false)

-- 365 days (P01): greater than one month
#guard (isSeasonalLabor {hiredInState := true, servicesOutsideState := true, periodDays := 365, wagesPaidInState := true, paidAtTermination := true} == true)

-- nothing (P01): no elements
#guard (isSeasonalLabor {} == false)

end CaliforniaLaw.LAB.S250
