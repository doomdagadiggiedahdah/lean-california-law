/-!
# Commercial Code § 3112

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) Unless otherwise provided in the instrument, (1) an instrument is not payable with interest, and (2) interest on an interest-bearing instrument is payable from the date of the instrument.

**P02** (b) Interest may be stated in an instrument as a fixed or variable amount of money or it may be expressed as a fixed or variable rate or rates.

**P03** The amount or rate of interest may be stated or described in the instrument in any manner and may require reference to information not contained in
the instrument.

**P04** If an instrument provides for interest, but the amount of interest payable cannot be ascertained from the description, interest is payable at the judgment rate in effect at the place of payment of the instrument and at the time interest first accrues.
-/

/-!
## Choices made where the text is open

- P01: "unless otherwise provided in the instrument" is read as: an instrument bears interest only if it provides for it, and an interest-bearing instrument runs from its date unless it states another start day (any day, even before the instrument date).
- P04: for judgment-rate interest, the start day is taken as for any interest-bearing instrument (the instrument date or stated start). The text does not say whether the "time interest first accrues" is that day.
- The judgment rate itself is not computed; it is taken from the header field.
- An instrument that states a start date for interest but is marked as not providing for interest: whether stating a start date is itself a provision for interest.
-/

namespace CaliforniaLaw.COM.S3112

/-- How interest on an instrument is determined. -/
inductive InterestBasis where
  /-- No interest is payable (P01). -/
  | NoInterest
  /-- Interest is payable as the instrument states or describes it (P02, P03). -/
  | AsStated
  /-- Interest is payable at the judgment rate (P04); the rate is `judgmentRateBasisPoints` of the case. -/
  | JudgmentRate
  deriving DecidableEq, Repr

/-- Facts about one instrument. -/
structure Case where
  /-- The instrument provides for interest, as a fixed or variable amount or rate (P01, P02). -/
  providesInterest : Bool := false
  /-- The amount of interest payable can be ascertained from the instrument's description, including any outside information it refers to (P03, P04). -/
  amountAscertainable : Bool := true
  /-- The judgment rate at the place of payment at the time interest first accrues, in basis points per year (P04). -/
  judgmentRateBasisPoints : Nat := 0
  /-- The date of the instrument, as a day count (P01). -/
  instrumentDay : Nat := 0
  /-- A date, as a day count, from which the instrument itself says interest runs; `none` if it says nothing (P01). -/
  statedStartDay : Option Nat := none
  deriving DecidableEq, Repr

/-- How interest is determined (P01, P04): NoInterest if the instrument does not provide for interest; AsStated if it does and the amount can be ascertained; JudgmentRate if it does but cannot be ascertained. -/
/- P01: "an instrument is not payable with interest" unless otherwise provided.
   P02-P03: interest "may be stated ... as a fixed or variable amount of money or ... rate".
   P04: "If an instrument provides for interest, but the amount of interest payable cannot be
   ascertained from the description, interest is payable at the judgment rate". -/
def interestBasis (c : Case) : InterestBasis :=
  if !c.providesInterest then InterestBasis.NoInterest
  else if c.amountAscertainable then InterestBasis.AsStated
  else InterestBasis.JudgmentRate

/-- The day count from which interest is payable (P01): the instrument's stated start if any, else the instrument date; `none` if no interest is payable. For judgment-rate interest, the rate is fixed at the time interest first accrues, not covered here. -/
/- P01: "interest on an interest-bearing instrument is payable from the date of the instrument"
   unless otherwise provided in the instrument. -/
def interestStartDay (c : Case) : Option Nat :=
  if c.providesInterest then some (c.statedStartDay.getD c.instrumentDay) else none

#guard interestBasis { } = InterestBasis.NoInterest
#guard interestBasis { providesInterest := true } = InterestBasis.AsStated
#guard interestBasis { providesInterest := true, amountAscertainable := false } = InterestBasis.JudgmentRate
#guard interestBasis { providesInterest := false, amountAscertainable := false } = InterestBasis.NoInterest
#guard interestStartDay { } = none
#guard interestStartDay { providesInterest := true, instrumentDay := 100 } = some 100
#guard interestStartDay { providesInterest := true, instrumentDay := 100, statedStartDay := some 120 } = some 120
#guard interestStartDay { providesInterest := true, instrumentDay := 100, statedStartDay := some 100 } = some 100
#guard interestStartDay { providesInterest := false, instrumentDay := 100, statedStartDay := some 120 } = none
#guard interestStartDay { providesInterest := true, amountAscertainable := false, instrumentDay := 7 } = some 7
#guard interestStartDay { providesInterest := true, instrumentDay := 100, statedStartDay := some 90 } = some 90

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- silent instrument (P01): not payable with interest unless provided
#guard (interestBasis {} == .NoInterest)

-- no interest even if unascertainable flag (P01): instrument does not provide for interest
#guard (interestBasis {providesInterest := false, amountAscertainable := false} == .NoInterest)

-- stated ascertainable interest (P02 P03): interest as stated
#guard (interestBasis {providesInterest := true, amountAscertainable := true} == .AsStated)

-- interest provided but unascertainable (P04): judgment rate applies
#guard (interestBasis {providesInterest := true, amountAscertainable := false, judgmentRateBasisPoints := 1000} == .JudgmentRate)

-- judgment rate regardless of rate value (P04): basis does not depend on the rate
#guard (interestBasis {providesInterest := true, amountAscertainable := false, judgmentRateBasisPoints := 0} == .JudgmentRate)

-- start: no interest (P01): no interest payable
#guard (interestStartDay {providesInterest := false, instrumentDay := 100} == (none : Option Nat))

-- start: instrument date by default (P01): payable from the date of the instrument
#guard (interestStartDay {providesInterest := true, instrumentDay := 100} == some 100)

-- start: stated later date (P01): unless otherwise provided in the instrument
#guard (interestStartDay {providesInterest := true, instrumentDay := 100, statedStartDay := some 150} == some 150)

-- start: stated earlier date (P01): instrument's own provision governs
#guard (interestStartDay {providesInterest := true, instrumentDay := 100, statedStartDay := some 50} == some 50)

-- start: stated same as instrument date (P01): same day
#guard (interestStartDay {providesInterest := true, instrumentDay := 100, statedStartDay := some 100} == some 100)

-- start: judgment-rate instrument default date (P01 P04): interest-bearing, runs from instrument date
#guard (interestStartDay {providesInterest := true, amountAscertainable := false, instrumentDay := 200} == some 200)

-- start: judgment-rate instrument stated date (P01 P04): stated start governs
#guard (interestStartDay {providesInterest := true, amountAscertainable := false, instrumentDay := 200, statedStartDay := some 230} == some 230)

-- start: no interest, day 0 (P01): no interest payable
#guard (interestStartDay {} == (none : Option Nat))

end CaliforniaLaw.COM.S3112
