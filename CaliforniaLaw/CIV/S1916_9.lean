/-!
# Civil Code § 1916.9

Status: **passed**

## The law

Stats. 1980, Ch. 1139, Sec. 3. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** (a) Every lender who offers a renegotiable rate mortgage loan pursuant to Section 1916.8 to a borrower who occupies or intends to occupy the property which is security for the loan shall also offer to such borrower a fixed rate mortgage loan in the same amount with a term of at least 29 years.

**P02** (b) Nothing in this section shall require that the terms of such alternative loans, including the rates of interest thereon, must be the same as those terms offered with regard to the fixed-payment adjustable-rate loan or the renegotiable rate mortgage loan also offered.

**P03** (c) This section does not apply to any lender who makes less than 10 loans per year.
-/

/-!
## Choices made where the text is open

- "Less than 10 loans per year": I treated exactly 10 loans as covered and 9 as exempt.
- "Same amount": I required the fixed loan amount to equal the RRM amount exactly. Is a larger or smaller amount ever acceptable?
- P02 mentions a "fixed-payment adjustable-rate loan", which is not defined in this section (Section 1916.8 is not in the text). I did not model it separately.
- Does the exemption in P03 count loans of all kinds, or only mortgage loans? The header gives one number, which I used.
-/

namespace CaliforniaLaw.CIV.S1916_9

/-- Facts about a lender offering a renegotiable rate mortgage (CIV 1916.9). -/
structure Case where
  /-- The lender offers a renegotiable rate mortgage loan under Section 1916.8 (P01). -/
  offersRRM : Bool := false
  /-- The borrower occupies or intends to occupy the property securing the loan (P01). -/
  borrowerOccupies : Bool := false
  /-- Number of loans the lender makes per year (P03). -/
  loansPerYear : Nat := 0
  /-- The lender also offered a fixed rate mortgage loan (P01). -/
  fixedRateOffered : Bool := false
  /-- Amount of the RRM, in cents (P01). -/
  rrmAmountCents : Nat := 0
  /-- Amount of the fixed rate loan offered, in cents (P01). -/
  fixedAmountCents : Nat := 0
  /-- Term of the fixed rate loan offered, in years (P01). -/
  fixedTermYears : Nat := 0
  deriving DecidableEq, Repr

/- P01 "Every lender who offers a renegotiable rate mortgage loan pursuant to Section 1916.8 to a
borrower who occupies or intends to occupy the property ... shall also offer to such borrower a fixed
rate mortgage loan". P03 "This section does not apply to any lender who makes less than 10 loans per
year." So 10 loans is covered; 9 is not. -/
/-- True when the lender must also offer the borrower a fixed rate mortgage in the same amount with a term of at least 29 years (not required for lenders making fewer than 10 loans per year) (P01, P03). -/
def fixedOfferRequired (c : Case) : Bool :=
  c.offersRRM && c.borrowerOccupies && decide (c.loansPerYear ≥ 10)

/- P01 "a fixed rate mortgage loan in the same amount with a term of at least 29 years."
P02 "Nothing in this section shall require that the terms of such alternative loans, including the rates
of interest thereon, must be the same" - so only amount and term are checked. -/
/-- True when a fixed rate offer was made that satisfies the amount and 29-year term requirement; rates and other terms may differ (P01, P02). Does not say whether an offer was required. -/
def fixedOfferSatisfies (c : Case) : Bool :=
  c.fixedRateOffered && decide (c.fixedAmountCents = c.rrmAmountCents) &&
    decide (c.fixedTermYears ≥ 29)

-- Tests
#guard fixedOfferRequired { offersRRM := true, borrowerOccupies := true, loansPerYear := 10 } == true
#guard fixedOfferRequired { offersRRM := true, borrowerOccupies := true, loansPerYear := 9 } == false
#guard fixedOfferRequired { offersRRM := true, borrowerOccupies := true, loansPerYear := 11 } == true
#guard fixedOfferRequired { offersRRM := false, borrowerOccupies := true, loansPerYear := 50 } == false
#guard fixedOfferRequired { offersRRM := true, borrowerOccupies := false, loansPerYear := 50 } == false
#guard fixedOfferSatisfies { fixedRateOffered := true, rrmAmountCents := 100, fixedAmountCents := 100, fixedTermYears := 29 } == true
#guard fixedOfferSatisfies { fixedRateOffered := true, rrmAmountCents := 100, fixedAmountCents := 100, fixedTermYears := 28 } == false
#guard fixedOfferSatisfies { fixedRateOffered := true, rrmAmountCents := 100, fixedAmountCents := 100, fixedTermYears := 30 } == true
#guard fixedOfferSatisfies { fixedRateOffered := true, rrmAmountCents := 100, fixedAmountCents := 99, fixedTermYears := 30 } == false
#guard fixedOfferSatisfies { fixedRateOffered := true, rrmAmountCents := 100, fixedAmountCents := 101, fixedTermYears := 30 } == false
#guard fixedOfferSatisfies { fixedRateOffered := false, rrmAmountCents := 100, fixedAmountCents := 100, fixedTermYears := 30 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 10 loans/year, occupant (P01 P03): 10 is not less than 10
#guard (fixedOfferRequired {offersRRM := true, borrowerOccupies := true, loansPerYear := 10} == true)

-- 9 loans/year (P01 P03): fewer than 10 loans: section does not apply
#guard (fixedOfferRequired {offersRRM := true, borrowerOccupies := true, loansPerYear := 9} == false)

-- 11 loans/year (P01 P03): over the threshold
#guard (fixedOfferRequired {offersRRM := true, borrowerOccupies := true, loansPerYear := 11} == true)

-- no RRM offered (P01): duty triggered by RRM offer
#guard (fixedOfferRequired {offersRRM := false, borrowerOccupies := true, loansPerYear := 100} == false)

-- borrower not occupant (P01): only owner-occupant borrowers
#guard (fixedOfferRequired {offersRRM := true, borrowerOccupies := false, loansPerYear := 100} == false)

-- 0 loans (P03): fewer than 10
#guard (fixedOfferRequired {offersRRM := true, borrowerOccupies := true, loansPerYear := 0} == false)

-- same amount, 29 years (P01): exactly at minimum term
#guard (fixedOfferSatisfies {fixedRateOffered := true, rrmAmountCents := 20000000, fixedAmountCents := 20000000, fixedTermYears := 29} == true)

-- same amount, 28 years (P01): below 29 years
#guard (fixedOfferSatisfies {fixedRateOffered := true, rrmAmountCents := 20000000, fixedAmountCents := 20000000, fixedTermYears := 28} == false)

-- same amount, 30 years (P01): at least 29
#guard (fixedOfferSatisfies {fixedRateOffered := true, rrmAmountCents := 20000000, fixedAmountCents := 20000000, fixedTermYears := 30} == true)

-- amount one cent less (P01): must be same amount
#guard (fixedOfferSatisfies {fixedRateOffered := true, rrmAmountCents := 20000000, fixedAmountCents := 19999999, fixedTermYears := 30} == false)

-- amount one cent more (P01): must be same amount
#guard (fixedOfferSatisfies {fixedRateOffered := true, rrmAmountCents := 20000000, fixedAmountCents := 20000001, fixedTermYears := 30} == false)

-- no fixed offer (P01): no offer made
#guard (fixedOfferSatisfies {fixedRateOffered := false, rrmAmountCents := 20000000, fixedAmountCents := 20000000, fixedTermYears := 30} == false)

-- satisfies regardless of lender size (P01 P02): satisfaction does not depend on whether required
#guard (fixedOfferSatisfies {offersRRM := true, borrowerOccupies := true, loansPerYear := 5, fixedRateOffered := true, rrmAmountCents := 15000000, fixedAmountCents := 15000000, fixedTermYears := 29} == true)

-- required and wrong amount and short term (P01): required but offer fails both terms
#guard (fixedOfferRequired {offersRRM := true, borrowerOccupies := true, loansPerYear := 10, fixedRateOffered := true, rrmAmountCents := 100, fixedAmountCents := 50, fixedTermYears := 15} == true && fixedOfferSatisfies {offersRRM := true, borrowerOccupies := true, loansPerYear := 10, fixedRateOffered := true, rrmAmountCents := 100, fixedAmountCents := 50, fixedTermYears := 15} == false)

-- required with offer made, wrong amount (P01 P03): small lender exempt
#guard (fixedOfferRequired {offersRRM := true, borrowerOccupies := true, loansPerYear := 9, fixedRateOffered := true} == false)

end CaliforniaLaw.CIV.S1916_9
