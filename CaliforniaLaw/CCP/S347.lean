/-!
# Code of Civil Procedure § 347

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** If there is more than one such mortgagor, or more than one person claiming under a mortgagor, some of whom are not entitled to maintain such an action under the provisions of this Chapter, any one of them who is entitled to maintain such an action may redeem therein a divided or undivided part of the mortgaged premises, according as his interest may appear and have an accounting, for a part of the rents and profits proportionate to his interest in the mortgaged premises, on payment of a part of the mortgage money, bearing the same proportion to the whole of such money as the value of his divided or undivided interest in the premises bears to the whole of such premises.
-/

/-!
## Choices made where the text is open

- "such mortgagor" and "such action ... under the provisions of this Chapter" refer to text outside this section; entitlement is taken from the header facts.
- Rounding down to the cent is the header's rule; the text names no rounding.
- "Value of his interest" and of the premises: the text does not say when or by whom they are valued; taken as given facts.
- The text does not say what happens when the whole premises value is zero; I return none as the header says.
- Interest value greater than whole premises value (impossible facts; result not stated).
-/

/-!
## Points a checker marked as unclear or missing

- P01 makes the rents share proportionate to 'his interest in the mortgaged premises'. The code uses the value ratio; a fractional-title ratio would be another possible reading.
- Rounding down to the cent and returning none when the whole value is zero are representation choices.
-/

namespace CaliforniaLaw.CCP.S347

/-- Facts about one co-mortgagor or claimant who wants to redeem part of the mortgaged premises (CCP 347). -/
structure Case where
  /-- There is more than one mortgagor or person claiming under a mortgagor (P01). -/
  moreThanOneClaimant : Bool := true
  /-- Some of those persons are not entitled to maintain an action to redeem under this Chapter (P01). -/
  someNotEntitled : Bool := true
  /-- This person is entitled to maintain such an action (P01). -/
  thisPersonEntitled : Bool := true
  /-- Total mortgage money owed on the whole mortgage, in cents (P01). -/
  totalMortgageMoneyCents : Nat := 0
  /-- Value of this person's divided or undivided interest in the premises, in cents (P01). -/
  valueOfInterestCents : Nat := 0
  /-- Value of the whole of the mortgaged premises, in cents (P01). -/
  valueOfWholePremisesCents : Nat := 0
  /-- Total rents and profits of the mortgaged premises, in cents (P01). -/
  totalRentsAndProfitsCents : Nat := 0
  deriving DecidableEq, Repr

/--Part of the mortgage money, in cents (rounded down), that this person must pay to redeem their part: total mortgage money times value of their interest divided by value of the whole premises. None if the person may not redeem under this section (not entitled, no other claimants, or none of the others lacks entitlement) or the whole value is zero. Does NOT cover the share of rents. -/
-- "If there is more than one such mortgagor, or more than one person claiming under a mortgagor, some of whom
-- are not entitled to maintain such an action ..., any one of them who is entitled ... may redeem therein a divided
-- or undivided part of the mortgaged premises ... on payment of a part of the mortgage money, bearing the same proportion
-- to the whole of such money as the value of his divided or undivided interest in the premises bears to the whole of such premises."
def redemptionPaymentCents (c : Case) : Option Nat :=
  if c.moreThanOneClaimant && c.someNotEntitled && c.thisPersonEntitled &&
      decide (c.valueOfWholePremisesCents > 0) then
    some (c.totalMortgageMoneyCents * c.valueOfInterestCents / c.valueOfWholePremisesCents)
  else
    none

/--Part of the rents and profits, in cents (rounded down), for which this person may have an accounting: total rents and profits times value of their interest divided by value of the whole premises. None under the same conditions as redemptionPaymentCents. -/
-- "...and have an accounting, for a part of the rents and profits proportionate to his interest in the mortgaged premises"
def rentsShareCents (c : Case) : Option Nat :=
  if c.moreThanOneClaimant && c.someNotEntitled && c.thisPersonEntitled &&
      decide (c.valueOfWholePremisesCents > 0) then
    some (c.totalRentsAndProfitsCents * c.valueOfInterestCents / c.valueOfWholePremisesCents)
  else
    none

#guard redemptionPaymentCents { totalMortgageMoneyCents := 1000, valueOfInterestCents := 1, valueOfWholePremisesCents := 3 } == some 333
#guard redemptionPaymentCents { totalMortgageMoneyCents := 1000, valueOfInterestCents := 3, valueOfWholePremisesCents := 3 } == some 1000
#guard redemptionPaymentCents { totalMortgageMoneyCents := 1000, valueOfInterestCents := 1, valueOfWholePremisesCents := 0 } == none
#guard redemptionPaymentCents { totalMortgageMoneyCents := 1000, valueOfInterestCents := 1, valueOfWholePremisesCents := 2, thisPersonEntitled := false } == none
#guard redemptionPaymentCents { totalMortgageMoneyCents := 1000, valueOfInterestCents := 1, valueOfWholePremisesCents := 2, someNotEntitled := false } == none
#guard redemptionPaymentCents { totalMortgageMoneyCents := 1000, valueOfInterestCents := 1, valueOfWholePremisesCents := 2, moreThanOneClaimant := false } == none
#guard redemptionPaymentCents { totalMortgageMoneyCents := 1000, valueOfInterestCents := 0, valueOfWholePremisesCents := 2 } == some 0
#guard rentsShareCents { totalRentsAndProfitsCents := 100, valueOfInterestCents := 1, valueOfWholePremisesCents := 3 } == some 33
#guard rentsShareCents { totalRentsAndProfitsCents := 100, valueOfInterestCents := 1, valueOfWholePremisesCents := 0 } == none
#guard rentsShareCents { totalRentsAndProfitsCents := 100, valueOfInterestCents := 1, valueOfWholePremisesCents := 2, thisPersonEntitled := false } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- quarter interest payment (P01): 100000 * 30000/120000
#guard (redemptionPaymentCents {totalMortgageMoneyCents := 100000, valueOfInterestCents := 30000, valueOfWholePremisesCents := 120000} == some 25000)

-- quarter interest rents (P01): 9000 * 1/4
#guard (rentsShareCents {totalRentsAndProfitsCents := 9000, valueOfInterestCents := 30000, valueOfWholePremisesCents := 120000} == some 2250)

-- third rounded down (P01): 100000/3 rounded down
#guard (redemptionPaymentCents {totalMortgageMoneyCents := 100000, valueOfInterestCents := 1, valueOfWholePremisesCents := 3} == some 33333)

-- rents third rounded down (P01): 2000/3 = 666.67 down
#guard (rentsShareCents {totalRentsAndProfitsCents := 1000, valueOfInterestCents := 2, valueOfWholePremisesCents := 3} == some 666)

-- whole interest (P01): proportion 1
#guard (redemptionPaymentCents {totalMortgageMoneyCents := 500000, valueOfInterestCents := 200000, valueOfWholePremisesCents := 200000} == some 500000)

-- person not entitled (P01): only one entitled may redeem
#guard (redemptionPaymentCents {thisPersonEntitled := false, totalMortgageMoneyCents := 100000, valueOfInterestCents := 30000, valueOfWholePremisesCents := 120000} == (none : Option Nat))

-- only one claimant (P01): requires more than one
#guard (redemptionPaymentCents {moreThanOneClaimant := false, totalMortgageMoneyCents := 100000, valueOfInterestCents := 30000, valueOfWholePremisesCents := 120000} == (none : Option Nat))

-- all others entitled (P01): requires some not entitled
#guard (redemptionPaymentCents {someNotEntitled := false, totalMortgageMoneyCents := 100000, valueOfInterestCents := 30000, valueOfWholePremisesCents := 120000} == (none : Option Nat))

-- whole value zero (P01): per header
#guard (redemptionPaymentCents {totalMortgageMoneyCents := 100000, valueOfInterestCents := 0, valueOfWholePremisesCents := 0} == (none : Option Nat))

-- rents person not entitled (P01): same conditions
#guard (rentsShareCents {thisPersonEntitled := false, totalRentsAndProfitsCents := 9000, valueOfInterestCents := 30000, valueOfWholePremisesCents := 120000} == (none : Option Nat))

-- rents only one claimant (P01): same conditions
#guard (rentsShareCents {moreThanOneClaimant := false, totalRentsAndProfitsCents := 9000, valueOfInterestCents := 30000, valueOfWholePremisesCents := 120000} == (none : Option Nat))

-- rents all entitled (P01): same conditions
#guard (rentsShareCents {someNotEntitled := false, totalRentsAndProfitsCents := 9000, valueOfInterestCents := 30000, valueOfWholePremisesCents := 120000} == (none : Option Nat))

-- rents whole value zero (P01): per header
#guard (rentsShareCents {totalRentsAndProfitsCents := 9000, valueOfWholePremisesCents := 0} == (none : Option Nat))

end CaliforniaLaw.CCP.S347
