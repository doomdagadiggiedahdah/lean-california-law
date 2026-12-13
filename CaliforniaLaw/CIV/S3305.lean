/-!
# Civil Code § 3305

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The detriment caused by the breach of a covenant against incumbrances in a grant of an estate in real property is deemed to be the amount which has been actually expended by the covenantee in extinguishing either the principal or interest thereof, not exceeding in the former case a proportion of the price paid to the grantor equivalent to the relative value at the time of the grant of the property affected by the breach, as compared with the whole, or, in the latter case, interest on a like amount.
-/

/-!
## Choices made where the text is open

- "extinguishing either the principal or interest": I added the two capped parts together, as the header says. Is it instead either one or the other?
- Rounding of the principal cap (price times affected value over whole value): I round down to a whole cent. Should it round another way?
- If the whole value is 0, the proportion is undefined. I set the cap to 0. Is that right?
- The header gives the interest cap as a single input (interest on a like amount); the section does not say how to compute it. Taken as given.
- Rounding when price x affected value / whole value is not a whole number of cents.
- Whole value of zero (proportion undefined).
-/

/-!
## Points a checker marked as unclear or missing

- 'either the principal or interest thereof' with 'former/latter case' could describe alternative measures; the code adds both capped parts when both were paid. That is a fair reading.
- 'interest on a like amount' is taken as interest on the principal cap, supplied as an input (interestOnCapAmountCents); it could also mean interest on the principal actually allowed.
- whole value 0 gives cap 0, and cents are rounded down; both are edge-case choices the text does not settle.
-/

namespace CaliforniaLaw.CIV.S3305

/-- Facts for damages on breach of a covenant against incumbrances (CIV 3305). -/
structure Case where
  /-- Amount the covenantee actually spent extinguishing the principal of the incumbrance, in cents (P01). -/
  principalExpendedCents : Nat := 0
  /-- Amount the covenantee actually spent extinguishing interest on the incumbrance, in cents (P01). -/
  interestExpendedCents : Nat := 0
  /-- Price paid to the grantor, in cents (P01). -/
  pricePaidCents : Nat := 0
  /-- Value at the time of the grant of the property affected by the breach, in cents (P01). -/
  affectedValueCents : Nat := 0
  /-- Value at the time of the grant of the whole property, in cents (P01). -/
  wholeValueCents : Nat := 0
  /-- Interest, in cents, on an amount equal to the principal cap (price times affected value over whole value) for the relevant period (P01). -/
  interestOnCapAmountCents : Nat := 0
  deriving DecidableEq, Repr

/- "not exceeding in the former case a proportion of the price paid to the grantor equivalent to the
relative value at the time of the grant of the property affected by the breach, as compared with the
whole". Cap = price * affected / whole. Natural-number division rounds down; if the whole value is 0
the cap is taken as 0 (plainest reading; flagged in the open points above). -/
def principalCapCents (c : Case) : Nat :=
  if c.wholeValueCents = 0 then 0
  else c.pricePaidCents * c.affectedValueCents / c.wholeValueCents

/- "The detriment ... is deemed to be the amount which has been actually expended by the covenantee in
extinguishing either the principal or interest thereof, not exceeding in the former case [the cap] ...,
or, in the latter case, interest on a like amount." Reading: each part is capped separately and the
two capped parts are added (as the header describes). -/
/-- The detriment in cents: principal expended, capped at price paid times affectedValue/wholeValue, plus interest expended, capped at the interest on a like amount (P01). It does NOT include other damages. -/
def detrimentCents (c : Case) : Nat :=
  Nat.min c.principalExpendedCents (principalCapCents c) +
    Nat.min c.interestExpendedCents c.interestOnCapAmountCents

-- Tests
#guard detrimentCents { pricePaidCents := 100000, affectedValueCents := 1, wholeValueCents := 4, principalExpendedCents := 25000 } == 25000
#guard detrimentCents { pricePaidCents := 100000, affectedValueCents := 1, wholeValueCents := 4, principalExpendedCents := 25001 } == 25000
#guard detrimentCents { pricePaidCents := 100000, affectedValueCents := 1, wholeValueCents := 4, principalExpendedCents := 24999 } == 24999
#guard detrimentCents { pricePaidCents := 100000, affectedValueCents := 1, wholeValueCents := 4, principalExpendedCents := 30000 } == 25000
#guard detrimentCents { interestExpendedCents := 600, interestOnCapAmountCents := 500 } == 500
#guard detrimentCents { interestExpendedCents := 500, interestOnCapAmountCents := 500 } == 500
#guard detrimentCents { interestExpendedCents := 499, interestOnCapAmountCents := 500 } == 499
#guard detrimentCents { pricePaidCents := 100000, affectedValueCents := 1, wholeValueCents := 4, principalExpendedCents := 10000, interestExpendedCents := 100, interestOnCapAmountCents := 500 } == 10100
#guard detrimentCents { pricePaidCents := 10, affectedValueCents := 1, wholeValueCents := 3, principalExpendedCents := 4 } == 3
#guard detrimentCents { pricePaidCents := 10, affectedValueCents := 1, wholeValueCents := 0, principalExpendedCents := 4 } == 0
#guard detrimentCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- principal under cap (P01): cap = 10,000,000 x 2,000,000 / 8,000,000 = 2,500,000; spent less
#guard (detrimentCents {principalExpendedCents := 2000000, pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 2000000)

-- principal exactly at cap (P01): equal to cap
#guard (detrimentCents {principalExpendedCents := 2500000, pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 2500000)

-- principal one under cap (P01): amount actually expended
#guard (detrimentCents {principalExpendedCents := 2499999, pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 2499999)

-- principal one over cap (P01): not exceeding proportion of price
#guard (detrimentCents {principalExpendedCents := 2500001, pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 2500000)

-- principal well over cap (P01): capped at 2,500,000
#guard (detrimentCents {principalExpendedCents := 3000000, pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 2500000)

-- whole property affected, over price (P01): proportion is 1, cap is full price
#guard (detrimentCents {principalExpendedCents := 12000000, pricePaidCents := 10000000, affectedValueCents := 8000000, wholeValueCents := 8000000} == 10000000)

-- whole property affected, under price (P01): amount actually expended
#guard (detrimentCents {principalExpendedCents := 9000000, pricePaidCents := 10000000, affectedValueCents := 8000000, wholeValueCents := 8000000} == 9000000)

-- interest under cap (P01): interest actually expended
#guard (detrimentCents {interestExpendedCents := 50000, pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 50000)

-- interest exactly at cap (P01): equal to interest on a like amount
#guard (detrimentCents {interestExpendedCents := 100000, pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 100000)

-- interest one under cap (P01): under cap
#guard (detrimentCents {interestExpendedCents := 99999, pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 99999)

-- interest one over cap (P01): capped at interest on like amount
#guard (detrimentCents {interestExpendedCents := 100001, pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 100000)

-- interest well over cap (P01): capped
#guard (detrimentCents {interestExpendedCents := 150000, pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 100000)

-- nothing expended (P01): detriment is amount actually expended
#guard (detrimentCents {pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 0)

-- both principal and interest over caps (P01): 2,500,000 + 100,000
#guard (detrimentCents {principalExpendedCents := 3000000, interestExpendedCents := 150000, pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 2600000)

-- both principal and interest under caps (P01): 1,000,000 + 50,000
#guard (detrimentCents {principalExpendedCents := 1000000, interestExpendedCents := 50000, pricePaidCents := 10000000, affectedValueCents := 2000000, wholeValueCents := 8000000, interestOnCapAmountCents := 100000} == 1050000)

end CaliforniaLaw.CIV.S3305
