/-!
# Civil Code § 1954.212

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** (a) If a monthly submeter reading necessary to measure volumetric usage is unavailable, and the tenant has provided access to the submeter, the tenant may be charged 75 percent of the average amount billed for volumetric usage for the last three months for which complete billing information is available.

**P02** The adjustment shall be disclosed on the bill.

**P03** (b) If no complete billing information is
available for the prior three months, the volumetric usage charge shall be deemed to be fifty cents ($0.50) per day that the data is not available.

**P04** (c) If monthly submeter readings remain unavailable for more than six months, the volumetric usage charge shall be deemed to be zero for any subsequent month that the data is not available.
-/

/-!
## Choices made where the text is open

- "More than six months" is read as more than 6 prior months of unavailability (7 or more gives zero; 6 does not).
- The 75 percent of the three-month average is computed as sum times 75 divided by 300, rounded down once. The text gives no rounding rule.
- The six-month zero rule is applied only when the tenant provided access and the reading is unavailable, as the header says. The text of (c) does not mention access.
- The 50 cents per day rule in (b) applies whenever fewer than three billed months exist, with no cap.
- Tenant has not provided access and fewer than three months of complete billing exist: P03 does not repeat P01's access condition, so it is unclear whether the 50-cents-per-day charge applies or no charge is set.
- Tenant has not provided access and readings unavailable more than six months: unclear whether P04's zero charge applies or no amount is set.
- Whether "more than six months" counts the current month (i.e. whether 6 prior months plus this month already triggers zero) is debatable from the words alone; the header resolves it as prior count > 6, which the answers follow.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies the $0.50/day charge in (b) only when the tenant gave access, as (a) requires. (b) doesn't repeat that condition, but it reads as part of (a)'s scheme.
- The code treats 'no complete billing information ... for the prior three months' as having fewer than three complete months. A reader could instead limit (b) to having no complete month at all.
- The code applies (c) only once more than 6 earlier months were unavailable, so the 8th month is the first at zero. One could also read 'more than six months' as making the 7th month zero. The code's reading is defensible.
- The P02 requirement to disclose the adjustment on the bill is not modeled.
-/

namespace CaliforniaLaw.CIV.S1954_212

/-- Facts about one month in which a tenant's monthly submeter reading is unavailable (CIV 1954.212). -/
structure Case where
  /-- Whether the monthly submeter reading needed to measure volumetric usage is unavailable (P01). -/
  readingUnavailable : Bool := false
  /-- Whether the tenant has provided access to the submeter (P01). -/
  tenantProvidedAccess : Bool := false
  /-- Volumetric usage amounts billed, in cents, for the last months for which complete billing information is available, most recent first; at most three entries are used. Fewer than three entries means complete billing information is not available for the prior three months (P01, P03). -/
  lastBilledMonthsCents : List Nat := []
  /-- Number of days in this month for which the data is not available (P03). -/
  daysDataUnavailable : Nat := 0
  /-- Number of consecutive months before this month for which monthly readings have been unavailable (P04). More than 6 means this month's charge is zero. -/
  priorMonthsUnavailable : Nat := 0
  deriving DecidableEq, Repr

/-- The volumetric usage charge, in cents, that may be charged for this month, or none if the section sets no amount (reading available, or tenant did not provide access). Zero if readings unavailable for more than six prior months (P04); else 75 percent of the average of the last three billed months, rounded down (P01); else 50 cents per day unavailable when fewer than three months of complete billing exist (P03). -/
/- (a) "If a monthly submeter reading necessary to measure volumetric usage is unavailable, and the tenant has provided
   access to the submeter, the tenant may be charged 75 percent of the average amount billed for volumetric usage for the
   last three months for which complete billing information is available."
   (b) "If no complete billing information is available for the prior three months, the volumetric usage charge shall be
   deemed to be fifty cents ($0.50) per day that the data is not available."
   (c) "If monthly submeter readings remain unavailable for more than six months, the volumetric usage charge shall be
   deemed to be zero for any subsequent month that the data is not available."
   75 percent of (a+b+d)/3 = (a+b+d)*75/300, rounded down once. -/
def unavailableReadingCharge (c : Case) : Option Nat :=
  if !(c.readingUnavailable && c.tenantProvidedAccess) then
    none
  else if c.priorMonthsUnavailable > 6 then
    some 0
  else
    match c.lastBilledMonthsCents with
    | a :: b :: d :: _ => some ((a + b + d) * 75 / 300)
    | _ => some (50 * c.daysDataUnavailable)

/- Tests -/
#guard unavailableReadingCharge { readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [100, 200, 300] } == some 150
#guard unavailableReadingCharge { readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [100, 100, 101] } == some 75
#guard unavailableReadingCharge { readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [100, 200, 300, 9999] } == some 150
#guard unavailableReadingCharge { readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [100, 200], daysDataUnavailable := 10 } == some 500
#guard unavailableReadingCharge { readingUnavailable := true, tenantProvidedAccess := true, daysDataUnavailable := 0 } == some 0
#guard unavailableReadingCharge { readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [100, 200, 300], priorMonthsUnavailable := 7 } == some 0
#guard unavailableReadingCharge { readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [100, 200, 300], priorMonthsUnavailable := 6 } == some 150
#guard unavailableReadingCharge { readingUnavailable := true, tenantProvidedAccess := true, priorMonthsUnavailable := 7, daysDataUnavailable := 30 } == some 0
#guard unavailableReadingCharge { readingUnavailable := true, tenantProvidedAccess := false, lastBilledMonthsCents := [100, 200, 300] } == none
#guard unavailableReadingCharge { readingUnavailable := false, tenantProvidedAccess := true, lastBilledMonthsCents := [100, 200, 300] } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- reading available (P01): section only sets a charge when the reading is unavailable
#guard (unavailableReadingCharge {readingUnavailable := false, tenantProvidedAccess := true, lastBilledMonthsCents := [400, 400, 400]} == (none : Option Nat))

-- no access, full history (P01): P01 charge requires tenant to have provided access; P03 not triggered since three months exist
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := false, lastBilledMonthsCents := [400, 400, 400]} == (none : Option Nat))

-- three equal months (P01): average 400, 75% = 300
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [400, 400, 400]} == some 300)

-- three different months (P01): average 2000, 75% = 1500
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [1000, 2000, 3000]} == some 1500)

-- rounding down (P01): average 100.33, 75% = 75.25, rounded down 75
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [100, 100, 101]} == some 75)

-- only last three of four used (P01): last three months only: average 400, 75% = 300
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [400, 400, 400, 4000]} == some 300)

-- tiny amounts (P01): 75% of 1 = 0.75, rounded down 0
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [1, 1, 1]} == some 0)

-- two months history, 30 days (P03): fewer than three complete months: 50 cents x 30 days
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [500, 500], daysDataUnavailable := 30} == some 1500)

-- no history, 10 days (P03): 50 cents x 10 days
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [], daysDataUnavailable := 10} == some 500)

-- no history, 0 days (P03): 50 cents x 0 days
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [], daysDataUnavailable := 0} == some 0)

-- three months history ignores days (P01 P03): three complete months exist, so P01 average applies, not per-day
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [400, 400, 400], daysDataUnavailable := 30} == some 300)

-- 5 prior months unavailable (P01 P04): not more than six months
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [400, 400, 400], priorMonthsUnavailable := 5} == some 300)

-- 6 prior months unavailable (P01 P04): exactly six is not more than six
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [400, 400, 400], priorMonthsUnavailable := 6} == some 300)

-- 7 prior months unavailable (P04): more than six months: deemed zero
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [400, 400, 400], priorMonthsUnavailable := 7} == some 0)

-- 7 prior months, per-day case (P03 P04): P04 zero overrides the 50 cents per day
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [], daysDataUnavailable := 30, priorMonthsUnavailable := 7} == some 0)

-- 6 prior months, per-day case (P03 P04): not more than six; 50 x 31 = 1550
#guard (unavailableReadingCharge {readingUnavailable := true, tenantProvidedAccess := true, lastBilledMonthsCents := [500], daysDataUnavailable := 31, priorMonthsUnavailable := 6} == some 1550)

end CaliforniaLaw.CIV.S1954_212
