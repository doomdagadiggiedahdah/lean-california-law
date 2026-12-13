/-!
# Civil Code § 1642

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Several contracts relating to the same matters, between the same parties, and made as parts of substantially one transaction, are to be taken together.
-/

/-!
## Choices made where the text is open

- "Several" is taken to mean two or more contracts, as the header says. The text does not give a number.
- "Substantially one transaction" and "same matters" are questions of degree that a court decides. I use the given booleans.
-/

/-!
## Points a checker marked as unclear or missing

- 'several' read as two or more; a fair reading since a single contract cannot be taken together with anything.
-/

namespace CaliforniaLaw.CIV.S1642

/-- Facts about a group of contracts (P01). -/
structure Case where
  /-- Number of contracts in the group being considered (P01: "several" means two or more). -/
  numContracts : Nat := 0
  /-- The contracts relate to the same matters (P01). -/
  sameMatters : Bool := false
  /-- The contracts are between the same parties (P01). -/
  sameParties : Bool := false
  /-- The contracts were made as parts of substantially one transaction (P01). -/
  partsOfOneTransaction : Bool := false
  deriving DecidableEq, Repr

/-- Whether the contracts are to be taken together (interpreted as one) under P01: 1 yes, 0 no.
It does NOT say what the contracts mean or whether they are valid. -/
-- "Several contracts relating to the same matters, between the same parties, and made as parts of
-- substantially one transaction, are to be taken together."
-- All three conditions are required, and "several" is read as two or more.
def takenTogether (c : Case) : Nat :=
  if decide (c.numContracts ≥ 2) && c.sameMatters && c.sameParties && c.partsOfOneTransaction then 1 else 0

#guard takenTogether { numContracts := 2, sameMatters := true, sameParties := true, partsOfOneTransaction := true } == 1
#guard takenTogether { numContracts := 3, sameMatters := true, sameParties := true, partsOfOneTransaction := true } == 1
#guard takenTogether { numContracts := 1, sameMatters := true, sameParties := true, partsOfOneTransaction := true } == 0
#guard takenTogether { numContracts := 0, sameMatters := true, sameParties := true, partsOfOneTransaction := true } == 0
#guard takenTogether { numContracts := 2, sameMatters := false, sameParties := true, partsOfOneTransaction := true } == 0
#guard takenTogether { numContracts := 2, sameMatters := true, sameParties := false, partsOfOneTransaction := true } == 0
#guard takenTogether { numContracts := 2, sameMatters := true, sameParties := true, partsOfOneTransaction := false } == 0
#guard takenTogether {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- two contracts, all met (P01): several = two or more, all conditions met
#guard (takenTogether {numContracts := 2, sameMatters := true, sameParties := true, partsOfOneTransaction := true} == 1)

-- one contract (P01): not several
#guard (takenTogether {numContracts := 1, sameMatters := true, sameParties := true, partsOfOneTransaction := true} == 0)

-- three contracts (P01): several
#guard (takenTogether {numContracts := 3, sameMatters := true, sameParties := true, partsOfOneTransaction := true} == 1)

-- zero contracts (P01): not several
#guard (takenTogether {numContracts := 0, sameMatters := true, sameParties := true, partsOfOneTransaction := true} == 0)

-- different matters (P01): must relate to same matters
#guard (takenTogether {numContracts := 2, sameMatters := false, sameParties := true, partsOfOneTransaction := true} == 0)

-- different parties (P01): must be between same parties
#guard (takenTogether {numContracts := 2, sameMatters := true, sameParties := false, partsOfOneTransaction := true} == 0)

-- separate transactions (P01): must be parts of substantially one transaction
#guard (takenTogether {numContracts := 2, sameMatters := true, sameParties := true, partsOfOneTransaction := false} == 0)

-- defaults (P01): nothing met
#guard (takenTogether {} == 0)

-- ten contracts all met (P01): several
#guard (takenTogether {numContracts := 10, sameMatters := true, sameParties := true, partsOfOneTransaction := true} == 1)

-- ten contracts, different parties and transactions (P01): conditions missing
#guard (takenTogether {numContracts := 10, sameMatters := true} == 0)

-- one contract, nothing else (P01): not several
#guard (takenTogether {numContracts := 1} == 0)

-- three contracts, separate transactions and parties (P01): conditions missing
#guard (takenTogether {numContracts := 3, sameMatters := true, sameParties := false, partsOfOneTransaction := false} == 0)

end CaliforniaLaw.CIV.S1642
