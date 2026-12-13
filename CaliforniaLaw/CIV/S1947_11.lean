/-!
# Civil Code § 1947.11

Status: **passed**

## The law

Stats. 1990, Ch. 216, Sec. 7 (SB 2510, 1989-90 session). In force from 1991-01-01.

**P01** (a) In any city, county, or city and county which administers a system of controls on the price at which residential rental units may be offered for rent or lease and which requires the registration of rents, upon the establishment of a certified rent level, any owner who charges rent to a tenant in excess of the certified lawful rent ceiling shall refund the excess rent to the tenant upon demand.

**P02** If the owner refuses to refund the excess rent and if a court determines that the owner willfully or intentionally charged the tenant rent in excess of the certified lawful rent ceiling, the
court shall award the tenant a judgment for the excess amount of rent and may treble that amount.

**P03** The prevailing party shall be awarded attorney’s fees and court costs.

**P04** (b) The remedy provided by this section shall not be construed to prohibit any other remedies available to any party affected by this section.

**P05** (c) This section shall not be construed to extend the time within which actions are required to be brought beyond the otherwise applicable limitation set forth in the Code of Civil Procedure.
-/

/-!
## Choices made where the text is open

- P01: excess is computed per period and summed; a period under its ceiling does not offset an overcharge in another period. Please confirm.
- P02: the judgment rules follow the header and do not require tenantDemandedRefund; a refusal is taken to imply a demand.
- P02: "may treble" - the maximum is 3 times the excess, the minimum is the excess; the court's choice between them is not modelled.
- The owner refused and the court found willfulness, but the tenant made no recorded demand: a "refusal" assumes a demand, so the judgment amounts are unclear.
- A judgment where there is no rent-control registration or no certified level but there was refusal and willfulness: P02 most likely takes the scope of P01, but this is not tested.
-/

/-!
## Points a checker marked as unclear or missing

- the code works out the excess period by period, with no offset for periods below the ceiling. P01 'charges rent ... in excess of the certified lawful rent ceiling shall refund the excess rent' supports this.
-/

namespace CaliforniaLaw.CIV.S1947_11

/-- One rent payment period charged to a tenant. Money in cents. -/
structure RentCharge where
  /-- Rent the owner charged for this period, in cents (P01). -/
  chargedCents : Nat := 0
  /-- The certified lawful rent ceiling for this period, in cents (P01). -/
  ceilingCents : Nat := 0
  deriving DecidableEq, Repr

/-- A tenant's rent dispute under a rent-control system. -/
structure Case where
  /-- The unit is in a city, county or city and county that controls residential rents and requires registration of rents (P01). -/
  rentControlWithRegistration : Bool := true
  /-- A certified rent level has been established (P01). -/
  certifiedLevelEstablished : Bool := true
  /-- Each period charged, with the ceiling (P01). -/
  charges : List RentCharge := []
  /-- The tenant has demanded a refund of the excess (P01). -/
  tenantDemandedRefund : Bool := false
  /-- The owner refused to refund the excess (P02). -/
  ownerRefused : Bool := false
  /-- A court determines the owner willfully or intentionally charged rent above the ceiling (P02). -/
  courtFindsWillful : Bool := false
  deriving DecidableEq, Repr

/-- Helper: total rent charged above the ceiling, summed over periods. A period at or under its ceiling adds 0 (it does not offset other periods). -/
def excessCents (c : Case) : Nat :=
  c.charges.foldl (fun acc r => acc + (r.chargedCents - r.ceilingCents)) 0

/-- Helper: the section applies (rent control with registration and a certified level). -/
def sectionApplies (c : Case) : Bool :=
  c.rentControlWithRegistration && c.certifiedLevelEstablished

/-- Cents of excess rent (charged above the ceiling, summed over periods) the owner must refund on demand; 0 if the section does not apply or no demand was made (P01). Does not cover attorney's fees or other remedies. -/
/- "In any city, county, or city and county which administers a system of controls on the price at which residential rental units may be offered for rent or lease and which requires the registration of rents, upon the establishment of a certified rent level, any owner who charges rent to a tenant in excess of the certified lawful rent ceiling shall refund the excess rent to the tenant upon demand." -/
def refundDueCents (c : Case) : Nat :=
  if sectionApplies c && c.tenantDemandedRefund then excessCents c else 0

/-- Least judgment in cents the court must award for the excess amount: the excess if the owner refused and the court finds willfulness, else 0 (P02). Excludes fees and costs. -/
/- "If the owner refuses to refund the excess rent and if a court determines that the owner willfully or intentionally charged the tenant rent in excess of the certified lawful rent ceiling, the court shall award the tenant a judgment for the excess amount of rent" -/
def judgmentMinCents (c : Case) : Nat :=
  if sectionApplies c && c.ownerRefused && c.courtFindsWillful then excessCents c else 0

/-- Most the court may award in cents: three times the excess if the owner refused and the court finds willfulness, else 0 (P02). Excludes fees and costs. -/
/- "and may treble that amount." -/
def judgmentMaxCents (c : Case) : Nat :=
  if sectionApplies c && c.ownerRefused && c.courtFindsWillful then 3 * excessCents c else 0

#guard refundDueCents ({} : Case) == 0
#guard refundDueCents ({ tenantDemandedRefund := true, charges := [{ chargedCents := 120000, ceilingCents := 100000 }] } : Case) == 20000
#guard refundDueCents ({ tenantDemandedRefund := true, charges := [{ chargedCents := 100000, ceilingCents := 100000 }] } : Case) == 0
#guard refundDueCents ({ tenantDemandedRefund := true, charges := [{ chargedCents := 100001, ceilingCents := 100000 }] } : Case) == 1
#guard refundDueCents ({ tenantDemandedRefund := true, charges := [{ chargedCents := 90000, ceilingCents := 100000 }] } : Case) == 0
#guard refundDueCents ({ tenantDemandedRefund := false, charges := [{ chargedCents := 120000, ceilingCents := 100000 }] } : Case) == 0
#guard refundDueCents ({ tenantDemandedRefund := true, rentControlWithRegistration := false, charges := [{ chargedCents := 120000, ceilingCents := 100000 }] } : Case) == 0
#guard refundDueCents ({ tenantDemandedRefund := true, certifiedLevelEstablished := false, charges := [{ chargedCents := 120000, ceilingCents := 100000 }] } : Case) == 0
#guard refundDueCents ({ tenantDemandedRefund := true, charges := [{ chargedCents := 120000, ceilingCents := 100000 }, { chargedCents := 90000, ceilingCents := 100000 }, { chargedCents := 105000, ceilingCents := 100000 }] } : Case) == 25000
#guard judgmentMinCents ({ ownerRefused := true, courtFindsWillful := true, charges := [{ chargedCents := 120000, ceilingCents := 100000 }] } : Case) == 20000
#guard judgmentMaxCents ({ ownerRefused := true, courtFindsWillful := true, charges := [{ chargedCents := 120000, ceilingCents := 100000 }] } : Case) == 60000
#guard judgmentMinCents ({ ownerRefused := true, courtFindsWillful := false, charges := [{ chargedCents := 120000, ceilingCents := 100000 }] } : Case) == 0
#guard judgmentMaxCents ({ ownerRefused := false, courtFindsWillful := true, charges := [{ chargedCents := 120000, ceilingCents := 100000 }] } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one period over, demanded (P01): excess 10000
#guard (refundDueCents {charges := [{chargedCents := 110000, ceilingCents := 100000}], tenantDemandedRefund := true} == 10000)

-- no demand (P01): refund upon demand
#guard (refundDueCents {charges := [{chargedCents := 110000, ceilingCents := 100000}]} == 0)

-- charged equals ceiling (P01): no excess
#guard (refundDueCents {charges := [{chargedCents := 100000, ceilingCents := 100000}], tenantDemandedRefund := true} == 0)

-- one cent over (P01): excess 1
#guard (refundDueCents {charges := [{chargedCents := 100001, ceilingCents := 100000}], tenantDemandedRefund := true} == 1)

-- two periods over (P01): 5000 + 3000
#guard (refundDueCents {charges := [{chargedCents := 105000, ceilingCents := 100000}, {chargedCents := 103000, ceilingCents := 100000}], tenantDemandedRefund := true} == 8000)

-- one over one under (P01): only excess counts
#guard (refundDueCents {charges := [{chargedCents := 105000, ceilingCents := 100000}, {chargedCents := 95000, ceilingCents := 100000}], tenantDemandedRefund := true} == 5000)

-- no certified level (P01): needs certified rent level
#guard (refundDueCents {certifiedLevelEstablished := false, charges := [{chargedCents := 110000, ceilingCents := 100000}], tenantDemandedRefund := true} == 0)

-- no rent control registration (P01): section scope
#guard (refundDueCents {rentControlWithRegistration := false, charges := [{chargedCents := 110000, ceilingCents := 100000}], tenantDemandedRefund := true} == 0)

-- no charges (P01): nothing charged
#guard (refundDueCents {tenantDemandedRefund := true} == 0)

-- refused and willful min (P02): must award excess
#guard (judgmentMinCents {charges := [{chargedCents := 110000, ceilingCents := 100000}], tenantDemandedRefund := true, ownerRefused := true, courtFindsWillful := true} == 10000)

-- refused and willful max (P02): may treble
#guard (judgmentMaxCents {charges := [{chargedCents := 110000, ceilingCents := 100000}], tenantDemandedRefund := true, ownerRefused := true, courtFindsWillful := true} == 30000)

-- two periods max (P02): 3 x 8000
#guard (judgmentMaxCents {charges := [{chargedCents := 105000, ceilingCents := 100000}, {chargedCents := 103000, ceilingCents := 100000}], tenantDemandedRefund := true, ownerRefused := true, courtFindsWillful := true} == 24000)

-- refused not willful min (P02): needs willfulness
#guard (judgmentMinCents {charges := [{chargedCents := 110000, ceilingCents := 100000}], tenantDemandedRefund := true, ownerRefused := true} == 0)

-- refused not willful max (P02): needs willfulness
#guard (judgmentMaxCents {charges := [{chargedCents := 110000, ceilingCents := 100000}], tenantDemandedRefund := true, ownerRefused := true} == 0)

-- willful not refused min (P02): needs refusal
#guard (judgmentMinCents {charges := [{chargedCents := 110000, ceilingCents := 100000}], tenantDemandedRefund := true, courtFindsWillful := true} == 0)

-- willful not refused max (P02): needs refusal
#guard (judgmentMaxCents {charges := [{chargedCents := 110000, ceilingCents := 100000}], tenantDemandedRefund := true, courtFindsWillful := true} == 0)

-- refused willful, at ceiling (P02): no excess
#guard (judgmentMaxCents {charges := [{chargedCents := 100000, ceilingCents := 100000}], tenantDemandedRefund := true, ownerRefused := true, courtFindsWillful := true} == 0)

end CaliforniaLaw.CIV.S1947_11
