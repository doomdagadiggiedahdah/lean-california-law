/-!
# Business and Professions Code § 17076

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** In any action brought under this chapter, where persons are employed or performing services for any person or in the conduct of the business wherein such person is charged with a violation of this chapter, and are so employed or performing such services without compensation or at a wage lower than that prevailing at the time and place of the service for the particular services performed, such services shall be charged as an expense of the business in which rendered and at the rate of the wage for the services rendered prevailing at the time of the service at the place where rendered.
-/

/-!
## Choices made where the text is open

- "At a wage lower than that prevailing" is read as comparing the hourly pay rate to the prevailing hourly rate for each worker separately.
- The full prevailing-rate value is charged even when the worker was partly paid (as the header says); the text could also be read as charging only the shortfall.
- Whether pay already given is credited against, or in addition to, the charged expense is not stated.
- Whether owner-operators or family members count as persons "performing services" is left to a court.
-/

/-!
## Points a checker marked as unclear or missing

- the full prevailing-wage amount is charged as the expense, not only the shortfall; matches 'charged as an expense ... at the rate of the wage ... prevailing'.
- pay is only an hourly rate; non-hourly or in-kind compensation cannot be compared to the prevailing wage.
-/

namespace CaliforniaLaw.BPC.S17076

/-- One person employed or performing services for the person charged, or in the conduct of the charged business (P01). -/
structure Worker where
  /-- True if the person is employed or performing services for the person charged, or in the conduct of the business in which the person is charged with a violation (P01). -/
  inChargedBusiness : Bool := true
  /-- Total time of service, in minutes (P01). -/
  minutesWorked : Nat := 0
  /-- Pay actually given, in cents per hour; 0 if the services were without compensation (P01). -/
  paidCentsPerHour : Nat := 0
  /-- The wage prevailing at the time and place of the service for the particular services performed, in cents per hour (P01). -/
  prevailingCentsPerHour : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about an action under this chapter. -/
structure Case where
  /-- True if this is an action brought under this chapter (P01). -/
  actionUnderChapter : Bool := true
  /-- All people who performed services in the business (P01). -/
  workers : List Worker := []
  deriving DecidableEq, Repr

-- "...are so employed or performing such services without compensation or at a wage lower than that
-- prevailing ..., such services shall be charged as an expense of the business ... at the rate of
-- the wage for the services rendered prevailing at the time of the service".
-- Helper: the full prevailing-rate amount (not the shortfall) for one worker, rounded down to a cent.
-- Unpaid is paid = 0; underpaid is paid < prevailing.
def workerExpenseCents (w : Worker) : Nat :=
  if w.inChargedBusiness && w.paidCentsPerHour < w.prevailingCentsPerHour then
    w.minutesWorked * w.prevailingCentsPerHour / 60
  else 0

/-- Total amount, in cents, charged as an expense of the business: for each worker in the charged business who was unpaid or paid below the prevailing wage, minutes worked at the prevailing hourly rate (each worker's amount rounded down to a whole cent). The full prevailing-rate amount is charged, not only the shortfall. Does NOT cover other penalties or damages. -/
def chargedExpenseCents (c : Case) : Nat :=
  if c.actionUnderChapter then
    c.workers.foldl (fun acc w => acc + workerExpenseCents w) 0
  else 0

#guard chargedExpenseCents {} = 0
#guard chargedExpenseCents { workers := [{ minutesWorked := 90, prevailingCentsPerHour := 1000 }] } = 1500
#guard chargedExpenseCents { workers := [{ minutesWorked := 90, paidCentsPerHour := 999, prevailingCentsPerHour := 1000 }] } = 1500
#guard chargedExpenseCents { workers := [{ minutesWorked := 90, paidCentsPerHour := 1000, prevailingCentsPerHour := 1000 }] } = 0
#guard chargedExpenseCents { workers := [{ minutesWorked := 90, paidCentsPerHour := 1001, prevailingCentsPerHour := 1000 }] } = 0
#guard chargedExpenseCents { workers := [{ minutesWorked := 1, prevailingCentsPerHour := 1000 }] } = 16
#guard chargedExpenseCents { workers := [{ inChargedBusiness := false, minutesWorked := 60, prevailingCentsPerHour := 1000 }] } = 0
#guard chargedExpenseCents { actionUnderChapter := false, workers := [{ minutesWorked := 60, prevailingCentsPerHour := 1000 }] } = 0
#guard chargedExpenseCents { workers := [{ minutesWorked := 60, prevailingCentsPerHour := 1000 }, { minutesWorked := 30, paidCentsPerHour := 100, prevailingCentsPerHour := 1200 }] } = 1600

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unpaid worker 60 min at $20 (P01): without compensation, charged at prevailing rate
#guard (chargedExpenseCents { workers := [{ minutesWorked := 60, paidCentsPerHour := 0, prevailingCentsPerHour := 2000 }] } == 2000)

-- underpaid charged in full (P01): full prevailing rate, not shortfall
#guard (chargedExpenseCents { workers := [{ minutesWorked := 60, paidCentsPerHour := 1500, prevailingCentsPerHour := 2000 }] } == 2000)

-- paid exactly prevailing (P01): not lower than prevailing
#guard (chargedExpenseCents { workers := [{ minutesWorked := 60, paidCentsPerHour := 2000, prevailingCentsPerHour := 2000 }] } == 0)

-- paid one cent under prevailing (P01): lower than prevailing
#guard (chargedExpenseCents { workers := [{ minutesWorked := 60, paidCentsPerHour := 1999, prevailingCentsPerHour := 2000 }] } == 2000)

-- paid one cent over prevailing (P01): not lower
#guard (chargedExpenseCents { workers := [{ minutesWorked := 60, paidCentsPerHour := 2001, prevailingCentsPerHour := 2000 }] } == 0)

-- worker outside charged business (P01): only persons in charged business
#guard (chargedExpenseCents { workers := [{ inChargedBusiness := false, minutesWorked := 60, paidCentsPerHour := 0, prevailingCentsPerHour := 2000 }] } == 0)

-- not an action under chapter (P01): in any action brought under this chapter
#guard (chargedExpenseCents { actionUnderChapter := false, workers := [{ minutesWorked := 60, paidCentsPerHour := 0, prevailingCentsPerHour := 2000 }] } == 0)

-- 90 minutes at $10 (P01): 1.5 h x 1000
#guard (chargedExpenseCents { workers := [{ minutesWorked := 90, paidCentsPerHour := 0, prevailingCentsPerHour := 1000 }] } == 1500)

-- rounding down per worker (P01): 1001/60 = 16.68, floor 16
#guard (chargedExpenseCents { workers := [{ minutesWorked := 1, paidCentsPerHour := 0, prevailingCentsPerHour := 1001 }] } == 16)

-- two workers rounded separately (P01): 16 + 16 per-worker rounding
#guard (chargedExpenseCents { workers := [{ minutesWorked := 1, paidCentsPerHour := 0, prevailingCentsPerHour := 1001 }, { minutesWorked := 1, paidCentsPerHour := 0, prevailingCentsPerHour := 1001 }] } == 32)

-- mixed workers (P01): 2000 + 750; third paid above, fourth outside
#guard (chargedExpenseCents { workers := [{ minutesWorked := 60, paidCentsPerHour := 0, prevailingCentsPerHour := 2000 }, { minutesWorked := 30, paidCentsPerHour := 1000, prevailingCentsPerHour := 1500 }, { minutesWorked := 120, paidCentsPerHour := 3000, prevailingCentsPerHour := 2500 }, { inChargedBusiness := false, minutesWorked := 60, paidCentsPerHour := 0, prevailingCentsPerHour := 2000 }] } == 2750)

-- no workers (P01): nothing to charge
#guard (chargedExpenseCents { workers := [] } == 0)

-- zero minutes (P01): no time worked
#guard (chargedExpenseCents { workers := [{ minutesWorked := 0, paidCentsPerHour := 0, prevailingCentsPerHour := 2000 }] } == 0)

end CaliforniaLaw.BPC.S17076
