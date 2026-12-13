/-!
# Civil Code § 1945

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** If a lessee of real property remains in possession thereof after the expiration of the hiring, and the lessor accepts rent from him, the parties are presumed to have renewed the hiring on the same terms and for the same time, not exceeding one month when the rent is payable monthly, nor in any case one year.
-/

/-!
## Choices made where the text is open

- "for the same time, not exceeding one month when the rent is payable monthly, nor in any case one year": I take the renewal as the original term capped at 1 month if rent is monthly and at 12 months always. The text could be read as cutting only the monthly case.
- "Nor in any case one year": I read "not exceeding one year" so exactly 12 months is allowed.
- The text is a presumption; rebuttal is not modelled.
- Rent payable other than monthly (weekly, quarterly, yearly) all fall under "other" in the header; the text only names monthly.
- "Remains in possession after the expiration" and "accepts rent" are not ordered in time in the text; I need both facts.
- An original term of 0 months (term shorter than a month, e.g. weekly), where "same time" in months is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- 'For the same time' is read as the original lease term rather than the rent period. That is a fair reading.
- Terms are whole months, so original hirings shorter than a month or not a whole number of months (e.g. weekly tenancies) cannot be expressed.
-/

namespace CaliforniaLaw.CIV.S1945

/-- How often rent is payable (P01). -/
inductive RentPeriod where
  /-- Rent is payable monthly. -/
  | monthly
  /-- Rent is payable on some other schedule. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a lessee holding over after a lease ends (CIV 1945). -/
structure Case where
  /-- The leased property is real property (P01). -/
  realProperty : Bool := true
  /-- The lessee remains in possession after the expiration of the hiring (P01). -/
  remainsInPossession : Bool := false
  /-- The lessor accepts rent from the lessee after expiration (P01). -/
  lessorAcceptsRent : Bool := false
  /-- How often the rent is payable (P01). -/
  rentPeriod : RentPeriod := RentPeriod.other
  /-- Length of the original hiring (lease term), in months (P01). -/
  originalTermMonths : Nat := 0
  deriving DecidableEq, Repr

/--Length in months of the presumed renewal on the same terms: the original term, but at most 1 month if rent is payable monthly, and in any case at most 12 months. None if no renewal is presumed. A presumption only; does NOT cover rebuttal or other statutes. -/
-- "If a lessee of real property remains in possession thereof after the expiration of the hiring, and the lessor
-- accepts rent from him, the parties are presumed to have renewed the hiring on the same terms and for the same time,
-- not exceeding one month when the rent is payable monthly, nor in any case one year."
-- Reading: renewal term = original term, capped at 1 month if monthly, and at 12 months always.
def presumedRenewalMonths (c : Case) : Option Nat :=
  if c.realProperty && c.remainsInPossession && c.lessorAcceptsRent then
    let cap : Nat :=
      match c.rentPeriod with
      | RentPeriod.monthly => 1
      | RentPeriod.other => 12
    some (min c.originalTermMonths cap)
  else
    none

#guard presumedRenewalMonths {} == none
#guard presumedRenewalMonths { remainsInPossession := true, lessorAcceptsRent := true, originalTermMonths := 12 } == some 12
#guard presumedRenewalMonths { remainsInPossession := true, lessorAcceptsRent := true, originalTermMonths := 13 } == some 12
#guard presumedRenewalMonths { remainsInPossession := true, lessorAcceptsRent := true, originalTermMonths := 11 } == some 11
#guard presumedRenewalMonths { remainsInPossession := true, lessorAcceptsRent := true, originalTermMonths := 24 } == some 12
#guard presumedRenewalMonths { remainsInPossession := true, lessorAcceptsRent := true, rentPeriod := RentPeriod.monthly, originalTermMonths := 12 } == some 1
#guard presumedRenewalMonths { remainsInPossession := true, lessorAcceptsRent := true, rentPeriod := RentPeriod.monthly, originalTermMonths := 1 } == some 1
#guard presumedRenewalMonths { remainsInPossession := true, lessorAcceptsRent := true, rentPeriod := RentPeriod.monthly, originalTermMonths := 0 } == some 0
#guard presumedRenewalMonths { remainsInPossession := true, lessorAcceptsRent := false, originalTermMonths := 12 } == none
#guard presumedRenewalMonths { remainsInPossession := false, lessorAcceptsRent := true, originalTermMonths := 12 } == none
#guard presumedRenewalMonths { realProperty := false, remainsInPossession := true, lessorAcceptsRent := true, originalTermMonths := 12 } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- monthly 12-month lease (P01): not exceeding one month when rent monthly
#guard (presumedRenewalMonths {remainsInPossession := true, lessorAcceptsRent := true, rentPeriod := RentPeriod.monthly, originalTermMonths := 12} == some 1)

-- monthly 1-month lease (P01): same time, at limit
#guard (presumedRenewalMonths {remainsInPossession := true, lessorAcceptsRent := true, rentPeriod := RentPeriod.monthly, originalTermMonths := 1} == some 1)

-- monthly 2-month lease (P01): one over monthly limit
#guard (presumedRenewalMonths {remainsInPossession := true, lessorAcceptsRent := true, rentPeriod := RentPeriod.monthly, originalTermMonths := 2} == some 1)

-- monthly 24-month lease (P01): monthly limit
#guard (presumedRenewalMonths {remainsInPossession := true, lessorAcceptsRent := true, rentPeriod := RentPeriod.monthly, originalTermMonths := 24} == some 1)

-- other 11 months (P01): same time, under one year
#guard (presumedRenewalMonths {remainsInPossession := true, lessorAcceptsRent := true, rentPeriod := RentPeriod.other, originalTermMonths := 11} == some 11)

-- other 12 months (P01): exactly one year
#guard (presumedRenewalMonths {remainsInPossession := true, lessorAcceptsRent := true, rentPeriod := RentPeriod.other, originalTermMonths := 12} == some 12)

-- other 13 months (P01): not in any case one year
#guard (presumedRenewalMonths {remainsInPossession := true, lessorAcceptsRent := true, rentPeriod := RentPeriod.other, originalTermMonths := 13} == some 12)

-- other 36 months (P01): one-year cap
#guard (presumedRenewalMonths {remainsInPossession := true, lessorAcceptsRent := true, rentPeriod := RentPeriod.other, originalTermMonths := 36} == some 12)

-- other 6 months (P01): same time
#guard (presumedRenewalMonths {remainsInPossession := true, lessorAcceptsRent := true, originalTermMonths := 6} == some 6)

-- lessor does not accept rent (P01): acceptance of rent required
#guard (presumedRenewalMonths {remainsInPossession := true, lessorAcceptsRent := false, originalTermMonths := 12} == (none : Option Nat))

-- lessee left (P01): must remain in possession
#guard (presumedRenewalMonths {remainsInPossession := false, lessorAcceptsRent := true, originalTermMonths := 12} == (none : Option Nat))

-- not real property (P01): applies to real property
#guard (presumedRenewalMonths {realProperty := false, remainsInPossession := true, lessorAcceptsRent := true, originalTermMonths := 12} == (none : Option Nat))

end CaliforniaLaw.CIV.S1945
