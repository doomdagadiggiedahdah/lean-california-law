/-!
# Civil Code § 1670.7

Status: **passed**

## The law

Stats. 2009, Ch. 35, Sec. 2 (SB 174, 2009-10 session). In force from 2010-01-01.

**P01** Any provision of a contract that purports to allow a deduction from a person’s wages for the cost of emigrating and transporting that person to the United States is void as against public policy.
-/

/-!
## Points a checker marked as unclear or missing

- 'cost of emigrating and transporting' is folded into one flag; whether a deduction for only one part (e.g. transport alone) qualifies is left to whoever sets that flag.
- the facts can't say that the costs are for someone other than the wage earner; the field description assumes the 'same person'.
-/

namespace CaliforniaLaw.CIV.S1670_7

/-- Facts about a contract provision (CIV 1670.7). -/
structure Case where
  /-- The provision purports to allow a deduction from a person's wages (P01). -/
  allowsWageDeduction : Bool := false
  /-- The deduction is for the cost of emigrating and transporting that same person to the United States (P01). -/
  forEmigrationAndTransportCostToUS : Bool := false
  deriving DecidableEq, Repr

/-- Whether the provision is void as against public policy: 1 yes, 0 no. 0 means this section does not void it, not that it is valid. Does NOT cover other grounds of invalidity or wage recovery. -/
-- "Any provision of a contract that purports to allow a deduction from a person's wages for the cost of emigrating and transporting that person to the United States is void as against public policy."
def provisionVoid (c : Case) : Nat :=
  if c.allowsWageDeduction && c.forEmigrationAndTransportCostToUS then 1 else 0

#guard provisionVoid {} = 0
#guard provisionVoid { allowsWageDeduction := true } = 0
#guard provisionVoid { forEmigrationAndTransportCostToUS := true } = 0
#guard provisionVoid { allowsWageDeduction := true, forEmigrationAndTransportCostToUS := true } = 1
#guard provisionVoid { allowsWageDeduction := false, forEmigrationAndTransportCostToUS := true } = 0
#guard provisionVoid { allowsWageDeduction := true, forEmigrationAndTransportCostToUS := false } = 0
#guard provisionVoid { allowsWageDeduction := true, forEmigrationAndTransportCostToUS := true } ≠ 0
#guard provisionVoid {} ≠ 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deduction for emigration and transport (P01): void as against public policy
#guard (provisionVoid {allowsWageDeduction := true, forEmigrationAndTransportCostToUS := true} == 1)

-- deduction for something else (P01): only emigration/transport cost
#guard (provisionVoid {allowsWageDeduction := true, forEmigrationAndTransportCostToUS := false} == 0)

-- no deduction at all (P01): no wage deduction
#guard (provisionVoid {} == 0)

-- emigration cost but not a wage deduction (P01): must purport to allow a deduction from wages
#guard (provisionVoid {allowsWageDeduction := false, forEmigrationAndTransportCostToUS := true} == 0)

-- void case via decide (P01): same as first
#guard (decide (provisionVoid {allowsWageDeduction := true, forEmigrationAndTransportCostToUS := true} = 1))

-- other deduction via decide (P01): purpose not emigration
#guard (decide (provisionVoid {allowsWageDeduction := true} = 0))

-- no deduction via decide (P01): not a wage deduction
#guard (decide (provisionVoid {forEmigrationAndTransportCostToUS := true} = 0))

-- both elements needed: sum of the two one-element cases (P01): neither element alone voids
#guard (provisionVoid {allowsWageDeduction := true} + provisionVoid {forEmigrationAndTransportCostToUS := true} == 0)

-- void case differs from non-void (P01): purpose decides
#guard (provisionVoid {allowsWageDeduction := true, forEmigrationAndTransportCostToUS := true} != provisionVoid {allowsWageDeduction := true})

-- result at most 1 (P01): 1 + 0
#guard (provisionVoid {allowsWageDeduction := true, forEmigrationAndTransportCostToUS := true} + provisionVoid {} == 1)

-- explicit false fields (P01): nothing
#guard (provisionVoid {allowsWageDeduction := false, forEmigrationAndTransportCostToUS := false} == 0)

-- total over all four cases (P01): only the both-true case is void
#guard (provisionVoid {} + provisionVoid {allowsWageDeduction := true} + provisionVoid {forEmigrationAndTransportCostToUS := true} + provisionVoid {allowsWageDeduction := true, forEmigrationAndTransportCostToUS := true} == 1)

end CaliforniaLaw.CIV.S1670_7
