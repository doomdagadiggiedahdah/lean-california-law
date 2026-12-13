/-!
# Commercial Code § 3107

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** Unless the instrument otherwise provides, an instrument that states the amount payable in foreign money may be paid in the foreign money or in an equivalent amount in dollars calculated by using the current bank-offered spot rate at the place of payment for the purchase of dollars on the day on which the instrument is paid.
-/

/-!
## Choices made where the text is open

- "Unless the instrument otherwise provides": read as displacing the whole default (both foreign-money and dollar payment); the function returns none then.
- Rounding down of the dollar equivalent is set by the header; the section does not say how to round.
-/

/-!
## Points a checker marked as unclear or missing

- the dollar equivalent is rounded down. The section gives no rounding rule.
- when the instrument 'otherwise provides', the code returns none. The instrument's own terms decide, which is a fair reading of 'unless'.
- the place and day of the rate are taken in as the input rate, so a rate from the wrong day or the wrong place cannot be expressed.
-/

namespace CaliforniaLaw.COM.S3107

/-- An instrument stating an amount payable in foreign money (P01). -/
structure Case where
  /-- The instrument states the amount payable in foreign money (P01). -/
  statedInForeignMoney : Bool := true
  /-- The instrument otherwise provides how it is to be paid, displacing the default rule (P01). -/
  instrumentOtherwiseProvides : Bool := false
  /-- Amount payable, in minor units of the foreign money (e.g. cents of that currency) (P01). -/
  foreignAmountMinor : Nat := 0
  /-- Current bank-offered spot rate at the place of payment, on the day of payment, for purchase of dollars: millionths of a US dollar per one foreign minor unit (P01). -/
  spotRateMicroDollarsPerMinor : Nat := 0
  deriving DecidableEq, Repr

/-- The equivalent dollar amount, in cents (rounded down), at which the instrument may be paid in dollars: foreignAmountMinor * rate / 10000. `none` if the default rule does not apply (instrument not in foreign money, or it otherwise provides). Payment in the foreign money itself is always also allowed under the default rule and is not covered. -/
-- P01: "Unless the instrument otherwise provides, an instrument that states the amount payable in
-- foreign money may be paid in the foreign money or in an equivalent amount in dollars calculated
-- by using the current bank-offered spot rate at the place of payment for the purchase of dollars
-- on the day on which the instrument is paid."
-- "Unless" attaches to the whole permission, so an otherwise-providing instrument gives none.
def dollarEquivalentCents (c : Case) : Option Nat :=
  if c.statedInForeignMoney && !c.instrumentOtherwiseProvides then
    some (c.foreignAmountMinor * c.spotRateMicroDollarsPerMinor / 10000)
  else none

#guard dollarEquivalentCents { foreignAmountMinor := 10000, spotRateMicroDollarsPerMinor := 1100000 } == some 1100000
#guard dollarEquivalentCents { foreignAmountMinor := 100, spotRateMicroDollarsPerMinor := 10000 } == some 100
#guard dollarEquivalentCents { foreignAmountMinor := 1, spotRateMicroDollarsPerMinor := 9999 } == some 0
#guard dollarEquivalentCents { foreignAmountMinor := 1, spotRateMicroDollarsPerMinor := 10000 } == some 1
#guard dollarEquivalentCents { foreignAmountMinor := 3, spotRateMicroDollarsPerMinor := 3333 } == some 0
#guard dollarEquivalentCents { foreignAmountMinor := 0, spotRateMicroDollarsPerMinor := 5000 } == some 0
#guard dollarEquivalentCents { instrumentOtherwiseProvides := true, foreignAmountMinor := 100, spotRateMicroDollarsPerMinor := 10000 } == none
#guard dollarEquivalentCents { statedInForeignMoney := false, foreignAmountMinor := 100, spotRateMicroDollarsPerMinor := 10000 } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 100 euros at 1.10 (P01): 10000*11000/10000 = 11000 cents
#guard (dollarEquivalentCents {foreignAmountMinor := 10000, spotRateMicroDollarsPerMinor := 11000} == some 11000)

-- rate 1:1 (P01): 2500*10000/10000
#guard (dollarEquivalentCents {foreignAmountMinor := 2500, spotRateMicroDollarsPerMinor := 10000} == some 2500)

-- rounded down (P01): 9999/10000 rounds down to 0
#guard (dollarEquivalentCents {foreignAmountMinor := 3, spotRateMicroDollarsPerMinor := 3333} == some 0)

-- exactly one cent (P01): 10002/10000 = 1
#guard (dollarEquivalentCents {foreignAmountMinor := 3, spotRateMicroDollarsPerMinor := 3334} == some 1)

-- zero amount (P01): nothing payable
#guard (dollarEquivalentCents {foreignAmountMinor := 0, spotRateMicroDollarsPerMinor := 11000} == some 0)

-- yen-like rate (P01): 100000*6700/10000 = 67000
#guard (dollarEquivalentCents {foreignAmountMinor := 100000, spotRateMicroDollarsPerMinor := 6700} == some 67000)

-- instrument otherwise provides (P01): unless the instrument otherwise provides
#guard (dollarEquivalentCents {instrumentOtherwiseProvides := true, foreignAmountMinor := 10000, spotRateMicroDollarsPerMinor := 11000} == (none : Option Nat))

-- not stated in foreign money (P01): rule covers foreign money instruments only
#guard (dollarEquivalentCents {statedInForeignMoney := false, foreignAmountMinor := 10000, spotRateMicroDollarsPerMinor := 11000} == (none : Option Nat))

-- both exclusions (P01): neither condition met
#guard (dollarEquivalentCents {statedInForeignMoney := false, instrumentOtherwiseProvides := true, foreignAmountMinor := 10000, spotRateMicroDollarsPerMinor := 11000} == (none : Option Nat))

-- large amount (P01): 123456*12345 = 1524064320; /10000 = 152406
#guard (dollarEquivalentCents {foreignAmountMinor := 123456, spotRateMicroDollarsPerMinor := 12345} == some 152406)

-- rate below one cent per unit (P01): 19999/10000 = 1
#guard (dollarEquivalentCents {foreignAmountMinor := 19999, spotRateMicroDollarsPerMinor := 1} == some 1)

-- rate zero (P01): formula gives 0
#guard (dollarEquivalentCents {foreignAmountMinor := 10000, spotRateMicroDollarsPerMinor := 0} == some 0)

end CaliforniaLaw.COM.S3107
