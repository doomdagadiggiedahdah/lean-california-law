/-!
# Civil Code § 1954.205

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** (a) As part of the regular bill for water service, a landlord shall only bill a tenant for the following water service:

**P02** (1) A charge for volumetric usage, which may be calculated in any the following ways:

**P03** (A) The amount shall be calculated by first determining the proportion of the tenant’s usage, as shown by the submeter, to the
total usage as shown by the water purveyor’s billing.

**P04** The dollar amount billed to the tenant for usage shall be in that same proportion to the dollar amount for usage shown by the water purveyor’s billing.

**P05** (B) If the water purveyor charges for volumetric usage based on a tiered rate schedule, the landlord may calculate the charge for a tenant’s volumetric usage as described in subparagraph (A) or the landlord may instead divide each tier’s volume evenly among the number of dwelling units, and the rate applicable to each block shall be applied to the consumption recorded for each dwelling unit.

**P06** (C) If the water purveyor charges the property rates on a per-dwelling unit basis, the tenants may be charged at those exact per unit rates.

**P07** (2) Any recurring fixed charge for water service billed to the property by the water
purveyors that, at the landlord’s discretion, shall be calculated by either of the following:

**P08** (A) The tenant’s proportion of the total fixed charges charged to the property.

**P09** The tenant’s proportion shall be based on the percentage of the tenant’s volumetric water use in relation to the total volumetric water use of the entire property, as shown on the property’s water bill during that period.

**P10** (B) Dividing the total fixed charges charged to the property equally among the total number of residential units and nonresidential units at the property.

**P11** (3) A billing, administrative, or other fee for the landlord’s and billing agent’s costs, which shall be the lesser of an amount not to exceed four dollars and seventy-five cents ($4.75), as adjusted pursuant to this paragraph or 25 percent of the amount billed pursuant to
paragraph (1).

**P12** Beginning January 1, 2018, the maximum fee authorized by this paragraph may be adjusted each calendar year by the landlord, no higher than a commensurate increase in the Consumer Price Index based on a California fiscal year average for the previous fiscal year, for all urban consumers, as determined by the Department of Finance.

**P13** (4) A late charge as assessed pursuant to Section 1954.213.

**P14** (b) If a submeter reading for the beginning or end of a billing period is, in good faith, not available, the landlord shall bill the tenant according to Section 1954.212.

**P15** (c) This section does not prohibit a landlord or the landlord’s billing agent from including any other lawful charges, including, but not limited to, rent, on the same bill.
-/

/-!
## Choices made where the text is open

- P11 "the lesser of an amount not to exceed $4.75, as adjusted ... or 25 percent": I read it as min(adjusted cap, 25 percent of the P02 volumetric charge). Does "an amount not to exceed" allow the landlord to choose any lower amount? The rule returns the maximum only.
- P12 allows the landlord to adjust the cap "no higher than" the CPI increase. The header supplies the adjusted cap as a fact; computing it is not modelled.
- Rounding of the 25 percent and of the proportions is not stated in the text. I rounded down, as the header says.
- P09 says use is measured "as shown on the property's water bill during that period"; the header gives no field for the period, so this is not checked.
- P02 says "any the following ways" (probably "any of"). Reading it as any of the ways.
-/

/-!
## Points a checker marked as unclear or missing

- Rounding down to whole cents for the 25% fee cap and the fixed-charge shares is a reasonable choice; the section is silent on rounding.
- Returning 0 when property usage or unit count is 0 is a choice for an undefined case the text does not address.
- The volumetric charge itself (P02-P06: proportional method, tiered-block method, per-unit rates) is not computed; volumetricChargeCents is taken as given, so whether that input was lawfully computed is not checked.
- P12 CPI limit on adjustedFeeCapCents is not checked; any cap value supplied is accepted.
- P14 (missing submeter reading -> bill under 1954.212), P13 late charge, and P01's exclusive list of billable water items are not modeled.
-/

namespace CaliforniaLaw.CIV.S1954_205

/-- How the recurring fixed charge is allocated (P07-P10), at landlord's discretion. -/
inductive FixedMethod where
  /-- By the tenant's share of volumetric use of the whole property (P08-P09). -/
  | byUsageProportion
  /-- Equally among all residential and nonresidential units (P10). -/
  | equalSplit
  deriving DecidableEq, Repr

/-- A tenant's water bill (CIV 1954.205). All money in cents. -/
structure Case where
  /-- Volumetric usage charge billed to the tenant under paragraph (1), in cents (P02). -/
  volumetricChargeCents : Nat := 0
  /-- Current maximum administrative fee in cents: 475 as adjusted yearly for CPI from 2018 (P11-P12). -/
  adjustedFeeCapCents : Nat := 475
  /-- Method used for the fixed charge (P07). -/
  fixedMethod : FixedMethod := FixedMethod.equalSplit
  /-- Total recurring fixed charges billed to the property, in cents (P07). -/
  totalFixedChargesCents : Nat := 0
  /-- Tenant's volumetric usage, in the same unit as property usage (P09). -/
  tenantUsage : Nat := 0
  /-- Total volumetric usage of the whole property in that period (P09). -/
  propertyUsage : Nat := 0
  /-- Total number of residential and nonresidential units at the property (P10). -/
  totalUnits : Nat := 1
  deriving DecidableEq, Repr

/-- Maximum billing/administrative fee in cents the landlord may charge (P11): the lesser of the adjusted cap and 25 percent of the volumetric charge, rounded down. Does NOT cover late charges. -/
-- P11: "A billing, administrative, or other fee for the landlord's and billing agent's costs, which shall be
-- the lesser of an amount not to exceed four dollars and seventy-five cents ($4.75), as adjusted pursuant to
-- this paragraph or 25 percent of the amount billed pursuant to paragraph (1)."
-- P12: the cap may be adjusted yearly; the adjusted cap is supplied as adjustedFeeCapCents.
def maxAdminFeeCents (c : Case) : Nat :=
  min c.adjustedFeeCapCents (c.volumetricChargeCents * 25 / 100)

/-- The tenant's share of the fixed charge in cents under the chosen method (P07-P10), rounded down; 0 if the divisor is 0. -/
-- P08-P09: "The tenant's proportion shall be based on the percentage of the tenant's volumetric water use in
-- relation to the total volumetric water use of the entire property"
-- P10: "Dividing the total fixed charges charged to the property equally among the total number of residential
-- units and nonresidential units at the property."
def tenantFixedChargeCents (c : Case) : Nat :=
  match c.fixedMethod with
  | FixedMethod.byUsageProportion =>
    if c.propertyUsage = 0 then 0
    else c.totalFixedChargesCents * c.tenantUsage / c.propertyUsage
  | FixedMethod.equalSplit =>
    if c.totalUnits = 0 then 0
    else c.totalFixedChargesCents / c.totalUnits

#guard maxAdminFeeCents { volumetricChargeCents := 1000 } = 250
#guard maxAdminFeeCents { volumetricChargeCents := 1896 } = 474
#guard maxAdminFeeCents { volumetricChargeCents := 1900 } = 475
#guard maxAdminFeeCents { volumetricChargeCents := 1904 } = 475
#guard maxAdminFeeCents { volumetricChargeCents := 2000 } = 475
#guard maxAdminFeeCents { volumetricChargeCents := 0 } = 0
#guard maxAdminFeeCents { volumetricChargeCents := 4000, adjustedFeeCapCents := 500 } = 500
#guard maxAdminFeeCents { volumetricChargeCents := 1999, adjustedFeeCapCents := 500 } = 499
#guard tenantFixedChargeCents { fixedMethod := FixedMethod.byUsageProportion, totalFixedChargesCents := 1000, tenantUsage := 1, propertyUsage := 3 } = 333
#guard tenantFixedChargeCents { fixedMethod := FixedMethod.byUsageProportion, totalFixedChargesCents := 1000, tenantUsage := 1, propertyUsage := 0 } = 0
#guard tenantFixedChargeCents { fixedMethod := FixedMethod.equalSplit, totalFixedChargesCents := 1000, totalUnits := 3 } = 333
#guard tenantFixedChargeCents { fixedMethod := FixedMethod.equalSplit, totalFixedChargesCents := 1000, totalUnits := 0 } = 0
#guard tenantFixedChargeCents { totalFixedChargesCents := 1000 } = 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- volumetric 2000c, cap 475 (P11): 25% is 500, lesser is 475
#guard (maxAdminFeeCents {volumetricChargeCents := 2000} == 475)

-- volumetric 1900c: both equal (P11): 25% of 1900 is 475
#guard (maxAdminFeeCents {volumetricChargeCents := 1900} == 475)

-- volumetric 1896c (P11): 25% of 1896 is 474, under the cap
#guard (maxAdminFeeCents {volumetricChargeCents := 1896} == 474)

-- volumetric 1904c (P11): 25% is 476, cap 475 is lesser
#guard (maxAdminFeeCents {volumetricChargeCents := 1904} == 475)

-- volumetric 1000c (P11): 25% of 1000
#guard (maxAdminFeeCents {volumetricChargeCents := 1000} == 250)

-- volumetric 0 (P11): 25% of zero
#guard (maxAdminFeeCents {volumetricChargeCents := 0} == 0)

-- volumetric 3c rounds down (P11): 0.75 rounded down
#guard (maxAdminFeeCents {volumetricChargeCents := 3} == 0)

-- CPI-adjusted cap 500, volumetric 2400 (P11 P12): 25% is 600, adjusted cap 500 is lesser
#guard (maxAdminFeeCents {volumetricChargeCents := 2400, adjustedFeeCapCents := 500} == 500)

-- adjusted cap 500, volumetric 1999 (P11 P12): 25% is 499.75, rounded down
#guard (maxAdminFeeCents {volumetricChargeCents := 1999, adjustedFeeCapCents := 500} == 499)

-- equal split 10000 over 4 units (P07 P10): divided equally
#guard (tenantFixedChargeCents {fixedMethod := FixedMethod.equalSplit, totalFixedChargesCents := 10000, totalUnits := 4} == 2500)

-- equal split 10000 over 3 units (P10): 3333.33 rounded down
#guard (tenantFixedChargeCents {fixedMethod := FixedMethod.equalSplit, totalFixedChargesCents := 10000, totalUnits := 3} == 3333)

-- equal split, zero units (P10): divisor zero gives 0
#guard (tenantFixedChargeCents {fixedMethod := FixedMethod.equalSplit, totalFixedChargesCents := 10000, totalUnits := 0} == 0)

-- equal split ignores usage (P10): equal division, not by usage
#guard (tenantFixedChargeCents {fixedMethod := FixedMethod.equalSplit, totalFixedChargesCents := 9000, totalUnits := 3, tenantUsage := 50, propertyUsage := 100} == 3000)

-- usage proportion 30 of 100 (P08 P09): 30% of 10000, units ignored
#guard (tenantFixedChargeCents {fixedMethod := FixedMethod.byUsageProportion, totalFixedChargesCents := 10000, tenantUsage := 30, propertyUsage := 100, totalUnits := 5} == 3000)

-- usage proportion 1 of 3 (P08 P09): 3333.33 rounded down
#guard (tenantFixedChargeCents {fixedMethod := FixedMethod.byUsageProportion, totalFixedChargesCents := 10000, tenantUsage := 1, propertyUsage := 3} == 3333)

-- usage proportion 7 of 9 of 1000 (P08 P09): 7000/9 = 777.78 rounded down
#guard (tenantFixedChargeCents {fixedMethod := FixedMethod.byUsageProportion, totalFixedChargesCents := 1000, tenantUsage := 7, propertyUsage := 9} == 777)

-- usage proportion, zero property usage (P09): divisor zero gives 0
#guard (tenantFixedChargeCents {fixedMethod := FixedMethod.byUsageProportion, totalFixedChargesCents := 10000, tenantUsage := 0, propertyUsage := 0} == 0)

-- usage proportion, tenant is all usage (P09): 100 percent
#guard (tenantFixedChargeCents {fixedMethod := FixedMethod.byUsageProportion, totalFixedChargesCents := 4321, tenantUsage := 50, propertyUsage := 50} == 4321)

end CaliforniaLaw.CIV.S1954_205
