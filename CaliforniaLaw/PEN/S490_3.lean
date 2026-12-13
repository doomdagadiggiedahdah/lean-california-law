/-!
# Penal Code § 490.3

Status: **passed**

## The law

Added November 5, 2024, by initiative Proposition 36, Sec. 8. Effective December 18, 2024. Approved in Proposition 36 at the November 5, 2024, election.. In force from 2024-12-18.

**P01** Notwithstanding any other law, in any case involving one or more acts of theft or shoplifting, including, but not limited to, violations of Sections 459.5, 484, 488, and 490.2, the value of property or merchandise stolen may be aggregated into a single count or charge, with the sum of the value of all property or merchandise being the values considered in determining the degree of theft.
-/

/-!
## Choices made where the text is open

- "may be aggregated" is permissive: the prosecutor can choose to aggregate. I modelled only the sum that would be used if aggregated; whether to aggregate is not modelled.
- Acts that are not theft or shoplifting are left out of the sum. The text says "stolen" and only addresses theft acts, so this is the plainest reading.
- Section 490.3 does not say whether acts must be related (same victim, same scheme, same time period) to be aggregated. I put no such limit on it.
-/

/-!
## Points a checker marked as unclear or missing

- aggregation is permissive ('may'). The function returns the aggregate value that would be used if the prosecution chooses to aggregate. It does not model the choice itself, which is a fair simplification.
-/

namespace CaliforniaLaw.PEN.S490_3

/-- One alleged act of theft or shoplifting (PEN 490.3). -/
structure Act where
  /-- True if the act is a theft or shoplifting act, including violations of Sections 459.5, 484, 488, 490.2 (P01). -/
  isTheftOrShoplifting : Bool := true
  /-- Value of the property or merchandise stolen in this act, in cents (P01). -/
  valueCents : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about one case involving one or more acts (P01). -/
structure Case where
  /-- All acts in the case. -/
  acts : List Act := []
  deriving DecidableEq, Repr

/-- Total value in cents of all theft or shoplifting acts, which may be aggregated into a single count and is the value used to determine the degree of theft. Does not decide the degree itself. -/
-- "in any case involving one or more acts of theft or shoplifting, ... the value of property or
-- merchandise stolen may be aggregated into a single count or charge, with the sum of the value of
-- all property or merchandise being the values considered in determining the degree of theft."
-- Plainest reading: sum the values of the acts that are theft or shoplifting acts; other acts are ignored.
def aggregatedValueCents (c : Case) : Nat :=
  (c.acts.filter (fun a => a.isTheftOrShoplifting)).foldl (fun s a => s + a.valueCents) 0

#guard aggregatedValueCents { } = 0
#guard aggregatedValueCents { acts := [{ valueCents := 500 }, { valueCents := 450 }] } = 950
#guard aggregatedValueCents { acts := [{ isTheftOrShoplifting := false, valueCents := 100 }, { valueCents := 200 }] } = 200
#guard aggregatedValueCents { acts := [{ isTheftOrShoplifting := false, valueCents := 100 }] } = 0
#guard aggregatedValueCents { acts := [{ valueCents := 95000 }] } = 95000
#guard aggregatedValueCents { acts := [{ valueCents := 95000 }, { valueCents := 1 }] } = 95001
#guard aggregatedValueCents { acts := [{ valueCents := 1 }, { valueCents := 2 }, { valueCents := 3 }] } = 6
#guard aggregatedValueCents { acts := [{ valueCents := 0 }, { valueCents := 0 }] } = 0
#guard aggregatedValueCents { acts := [{ valueCents := 25000 }, { valueCents := 25000 }, { valueCents := 25000 }, { valueCents := 25000 }] } = 100000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no acts (P01): nothing to sum
#guard (aggregatedValueCents {acts := []} == 0)

-- single act (P01): one act: its own value
#guard (aggregatedValueCents {acts := [{valueCents := 95000}]} == 95000)

-- two acts summed (P01): sum of value of all property is the value considered
#guard (aggregatedValueCents {acts := [{valueCents := 50000}, {valueCents := 45001}]} == 95001)

-- three acts summed (P01): 100+200+300
#guard (aggregatedValueCents {acts := [{valueCents := 100}, {valueCents := 200}, {valueCents := 300}]} == 600)

-- sum reaching exactly 50000 (P01): aggregation adds every act
#guard (aggregatedValueCents {acts := [{valueCents := 49999}, {valueCents := 1}]} == 50000)

-- zero-value act adds nothing (P01): 7000+0
#guard (aggregatedValueCents {acts := [{valueCents := 0}, {valueCents := 7000}]} == 7000)

-- non-theft act excluded (P01): only property stolen in theft/shoplifting acts is aggregated
#guard (aggregatedValueCents {acts := [{valueCents := 1000}, {isTheftOrShoplifting := false, valueCents := 5000}]} == 1000)

-- only non-theft acts (P01): no theft acts
#guard (aggregatedValueCents {acts := [{isTheftOrShoplifting := false, valueCents := 5000}]} == 0)

-- many theft acts with one non-theft (P01): 25000+25000+1, non-theft excluded
#guard (aggregatedValueCents {acts := [{valueCents := 25000}, {isTheftOrShoplifting := false, valueCents := 100000}, {valueCents := 25000}, {valueCents := 1}]} == 50001)

-- large value (P01): 9,500,000+500,000
#guard (aggregatedValueCents {acts := [{valueCents := 9500000}, {valueCents := 500000}]} == 10000000)

-- same value twice (P01): duplicate acts both counted
#guard (aggregatedValueCents {acts := [{valueCents := 30000}, {valueCents := 30000}]} == 60000)

-- order does not matter (P01): 300+100
#guard (aggregatedValueCents {acts := [{valueCents := 300}, {isTheftOrShoplifting := false, valueCents := 7}, {valueCents := 100}]} == 400)

end CaliforniaLaw.PEN.S490_3
