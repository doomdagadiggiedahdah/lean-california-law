/-!
# Civil Code § 1947

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** When there is no usage or contract to the contrary, rents are payable at the termination of the holding, when it does not exceed one year.

**P02** If the holding is by the day, week, month, quarter, or year, rent is payable at the termination of the respective periods, as it successively becomes due.
-/

/-!
## Choices made where the text is open

- Does the "no usage or contract to the contrary" condition in P01 also limit P02 (periodic holdings)? I assumed yes.
- For a periodic holding that is also longer than one year, I used the P02 rule (first installment at end of first period); the one-year limit is applied only to non-periodic holdings.
- Header gap: no field says whether a contrary usage or contract exists only for part of the terms; it is a single Bool.
- A periodic holding (P02) with a contrary usage or contract: P02 does not itself repeat the "no usage or contract to the contrary" condition of P01, so whether it governs P02 is not stated outright.
-/

/-!
## Points a checker marked as unclear or missing

- P02: the code applies the 'no usage or contract to the contrary' condition to periodic holdings too. That is a fair reading, since P02 continues the default rule.
- P01: 'does not exceed one year' rests on a separate exceedsOneYear flag rather than termDays. Inputs that contradict each other (for example termDays 400 with exceedsOneYear false) are not cross-checked.
-/

namespace CaliforniaLaw.CIV.S1947

/-- Unit of the periods by which rent is reckoned (P02). -/
inductive Period where
  /-- Holding by the day. -/
  | day
  /-- Holding by the week. -/
  | week
  /-- Holding by the month. -/
  | month
  /-- Holding by the quarter. -/
  | quarter
  /-- Holding by the year. -/
  | year
  deriving DecidableEq, Repr

/-- A rental holding (P01, P02). Time in days counted from the start of the holding. -/
structure Case where
  /-- A usage or a contract provides otherwise about when rent is payable (P01). -/
  contraryUsageOrContract : Bool := false
  /-- If the holding is by the day, week, month, quarter or year, which; none for a fixed term not reckoned by periods (P02). -/
  periodic : Option Period := none
  /-- Length in days of one period of a periodic holding (P02). Ignored if not periodic. -/
  periodDays : Nat := 0
  /-- Total length in days of the holding (P01). Meaningful for a non-periodic holding. -/
  termDays : Nat := 0
  /-- The holding exceeds one year (P01). -/
  exceedsOneYear : Bool := false
  deriving DecidableEq, Repr

/-- Day, counted in days from the start of the holding, on which the first rent installment is payable under this section: periodDays for a periodic holding (P02, each later installment falls due at the end of each successive period); termDays for a non-periodic holding not exceeding one year (P01). none if a contrary usage or contract exists, or the holding is non-periodic and exceeds one year (the section gives no answer). Does NOT cover amounts of rent. -/
-- "When there is no usage or contract to the contrary, rents are payable at the termination of the holding, when it does not exceed one year."
-- "If the holding is by the day, week, month, quarter, or year, rent is payable at the termination of the respective periods, as it successively becomes due."
-- Reading: the "no usage or contract to the contrary" condition is taken to govern P02 as well (plainest reading).
def firstRentDueDay (c : Case) : Option Nat :=
  if c.contraryUsageOrContract then none
  else match c.periodic with
    | some _ => some c.periodDays
    | none => if c.exceedsOneYear then none else some c.termDays

#guard firstRentDueDay {} == some 0
#guard firstRentDueDay { termDays := 365 } == some 365
#guard firstRentDueDay { termDays := 366, exceedsOneYear := true } == none
#guard firstRentDueDay { termDays := 364 } == some 364
#guard firstRentDueDay { periodic := some Period.week, periodDays := 7 } == some 7
#guard firstRentDueDay { periodic := some Period.month, periodDays := 30 } == some 30
#guard firstRentDueDay { periodic := some Period.day, periodDays := 1 } == some 1
#guard firstRentDueDay { contraryUsageOrContract := true, termDays := 30 } == none
#guard firstRentDueDay { contraryUsageOrContract := true, periodic := some Period.year, periodDays := 365 } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fixed term 180 days (P01): rent payable at termination of a holding not exceeding one year
#guard (firstRentDueDay {termDays := 180} == some 180)

-- fixed term 365 days, not over one year (P01): does not exceed one year
#guard (firstRentDueDay {termDays := 365, exceedsOneYear := false} == some 365)

-- fixed term over one year (P01): P01 covers only holdings not exceeding one year
#guard (firstRentDueDay {termDays := 400, exceedsOneYear := true} == (none : Option Nat))

-- fixed term with contrary contract (P01): rule applies only when no usage or contract to the contrary
#guard (firstRentDueDay {contraryUsageOrContract := true, termDays := 180} == (none : Option Nat))

-- by the day (P02): payable at end of each day
#guard (firstRentDueDay {periodic := some Period.day, periodDays := 1} == some 1)

-- by the week (P02): payable at end of each week
#guard (firstRentDueDay {periodic := some Period.week, periodDays := 7} == some 7)

-- by the month (P02): payable at end of each month
#guard (firstRentDueDay {periodic := some Period.month, periodDays := 30} == some 30)

-- by the quarter (P02): payable at end of each quarter
#guard (firstRentDueDay {periodic := some Period.quarter, periodDays := 91} == some 91)

-- by the year (P02): payable at end of each year
#guard (firstRentDueDay {periodic := some Period.year, periodDays := 365} == some 365)

-- monthly holding ignores term length (P02): periodic holding pays at end of first period, not end of the term
#guard (firstRentDueDay {periodic := some Period.month, periodDays := 31, termDays := 365} == some 31)

-- yearly holding longer than one year (P02): P02 applies to periodic holdings without a one-year limit
#guard (firstRentDueDay {periodic := some Period.year, periodDays := 365, termDays := 730, exceedsOneYear := true} == some 365)

-- fixed term 1 day (P01): short holding, payable at termination
#guard (firstRentDueDay {termDays := 1} == some 1)

end CaliforniaLaw.CIV.S1947
