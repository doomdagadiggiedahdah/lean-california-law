/-!
# Civil Code § 1947.10

Status: **passed**

## The law

Stats. 1989, Ch. 987, Sec. 3 (SB 912, 1989-90 session). In force from 1990-01-01.

**P01** (a) After July 1, 1990, in any city, county, or city and county which administers a system of controls on the price at which residential rental units may be offered for rent or lease and which requires the registration of rents, any owner who evicts a tenant based upon the owner’s or the owner’s immediate relative’s intention to occupy the tenant’s unit, shall be required to maintain residence in the unit for at least six continuous months.

**P02** If a court determines that the eviction was based upon fraud by the owner or the owner’s immediate relative to not fulfill this six-month
requirement, a court may order the owner to pay treble the cost of relocating the tenant from his or her existing unit back into the previous unit and may order the owner to pay treble the amount of any increase in rent which the tenant has paid.

**P03** If the tenant decides not to relocate back into the previous unit, the court may order the owner to pay treble the amount of one month’s rent paid by the tenant for the unit from which he or she was evicted and treble the amount of any costs incurred in relocating to a different unit.

**P04** The prevailing party shall be awarded attorney’s fees and court costs.

**P05** (b) The remedy provided by this section shall not be construed to prohibit any other remedies available to a any party affected by this section.
-/

/-!
## Choices made where the text is open

- "After July 1, 1990" is read as strictly after: an eviction on 1990-07-01 is not covered.
- The court "may" order treble amounts, so maxTrebleAwardCents is the most a court may order, not an amount it must order.
- "Immediate relative" is not defined in the section; it only matters for the fact evictedForOwnOccupancy.
- The "after July 1, 1990" date is applied to the eviction date; the section does not say whether it means the eviction, the notice or the filing.
- monthsResided is not used in the amount: the header makes the court's fraud finding the trigger. A person should decide whether fraud can be found when the owner did live there six months.
- The trebling in the relocate-back case covers the relocation cost and the rent increase paid; when the tenant does not relocate back it covers one month's rent and the costs of relocating elsewhere. If the tenant relocates back, I do not add the other-unit items.
- Whether the rent-increase treble in P02 may also be awarded when the tenant does not relocate back.
- Whether a fraud finding is possible when the owner in fact resided six months.
-/

/-!
## Points a checker marked as unclear or missing

- P02's treble 'increase in rent which the tenant has paid' is not textually conditioned on the tenant relocating back; the code awards it only when tenantRelocatesBack is true and treats P03 as the full alternative package. Reading P02 as the relocate-back package is a fair reading.
- monthsResided is unused; the treble remedies hinge on the court's fraud finding (P02), which is what the text requires.
- attorney's fees and costs to the prevailing party (P04) and non-exclusivity (P05) are not modeled.
-/

namespace CaliforniaLaw.CIV.S1947_10

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an owner-occupancy eviction under Civil Code 1947.10. -/
structure Case where
  /-- The locality administers price controls on residential rents and requires registration of rents (P01). -/
  rentControlWithRegistration : Bool := false
  /-- Date of the eviction (P01, "after July 1, 1990"). -/
  evictionDate : Date := {}
  /-- The eviction was based on the owner's or the owner's immediate relative's intention to occupy the unit (P01). -/
  evictedForOwnOccupancy : Bool := false
  /-- Continuous months the owner (or the owner's immediate relative) has lived in the unit after the eviction (P01). -/
  monthsResided : Nat := 0
  /-- A court determined the eviction was based on fraud by the owner or relative not to fulfil the six-month requirement (P02). -/
  courtFoundFraud : Bool := false
  /-- The tenant relocates back into the previous unit (P02-P03). -/
  tenantRelocatesBack : Bool := false
  /-- Cost of relocating the tenant from the existing unit back to the previous unit, in cents (P02). -/
  relocateBackCostCents : Nat := 0
  /-- TOTAL extra rent, in cents, the tenant actually paid over the previous rent, summed over all months paid (not the monthly difference) (P02). -/
  rentIncreasePaidCents : Nat := 0
  /-- One month's rent the tenant paid for the unit evicted from, in cents (P03). -/
  oneMonthRentCents : Nat := 0
  /-- Costs the tenant incurred relocating to a different unit, in cents (P03). -/
  relocationElsewhereCostsCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the owner must maintain residence in the unit for at least six continuous months (the section applies by place, eviction reason and date) (P01). It does NOT say whether the owner has complied. -/
/- "After July 1, 1990, in any city, county, or city and county which administers a system of controls on the price at which residential rental units may be offered for rent or lease and which requires the registration of rents, any owner who evicts a tenant based upon the owner's or the owner's immediate relative's intention to occupy the tenant's unit, shall be required to maintain residence in the unit for at least six continuous months." -/
def sixMonthResidenceRequired (c : Case) : Bool :=
  c.rentControlWithRegistration && c.evictedForOwnOccupancy
  && (decide (1990 < c.evictionDate.year)
      || (c.evictionDate.year == 1990
          && (decide (7 < c.evictionDate.month)
              || (c.evictionDate.month == 7 && decide (1 < c.evictionDate.day)))))

/-- The maximum treble amount in cents a court may order the owner to pay when it finds fraud: relocating back means three times the relocation-back cost plus three times the rent increase paid; otherwise three times one month's rent plus three times the costs of relocating elsewhere (P02-P03). 0 if no fraud finding or the section does not apply. It does NOT cover attorney's fees and costs (P04) or other remedies (P05). -/
/- "a court may order the owner to pay treble the cost of relocating the tenant from his or her existing unit back into the previous unit and may order the owner to pay treble the amount of any increase in rent which the tenant has paid. If the tenant decides not to relocate back into the previous unit, the court may order the owner to pay treble the amount of one month's rent paid by the tenant for the unit from which he or she was evicted and treble the amount of any costs incurred in relocating to a different unit." -/
def maxTrebleAwardCents (c : Case) : Nat :=
  if sixMonthResidenceRequired c && c.courtFoundFraud then
    if c.tenantRelocatesBack then 3 * c.relocateBackCostCents + 3 * c.rentIncreasePaidCents
    else 3 * c.oneMonthRentCents + 3 * c.relocationElsewhereCostsCents
  else 0

#guard sixMonthResidenceRequired { rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := { year := 1990, month := 7, day := 2 } } == true
#guard sixMonthResidenceRequired { rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := { year := 1990, month := 7, day := 1 } } == false
#guard sixMonthResidenceRequired { rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := { year := 1990, month := 6, day := 30 } } == false
#guard sixMonthResidenceRequired { rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := { year := 1990, month := 8, day := 1 } } == true
#guard sixMonthResidenceRequired { rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := { year := 1991, month := 1, day := 1 } } == true
#guard sixMonthResidenceRequired { rentControlWithRegistration := false, evictedForOwnOccupancy := true, evictionDate := { year := 1991, month := 1, day := 1 } } == false
#guard sixMonthResidenceRequired { rentControlWithRegistration := true, evictedForOwnOccupancy := false, evictionDate := { year := 1991, month := 1, day := 1 } } == false
#guard maxTrebleAwardCents { rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := { year := 1991, month := 1, day := 1 }, courtFoundFraud := true, tenantRelocatesBack := true, relocateBackCostCents := 100, rentIncreasePaidCents := 50, oneMonthRentCents := 1000, relocationElsewhereCostsCents := 500 } == 450
#guard maxTrebleAwardCents { rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := { year := 1991, month := 1, day := 1 }, courtFoundFraud := true, tenantRelocatesBack := false, relocateBackCostCents := 100, rentIncreasePaidCents := 50, oneMonthRentCents := 1000, relocationElsewhereCostsCents := 500 } == 4500
#guard maxTrebleAwardCents { rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := { year := 1991, month := 1, day := 1 }, courtFoundFraud := false, oneMonthRentCents := 1000 } == 0
#guard maxTrebleAwardCents { rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := { year := 1990, month := 7, day := 1 }, courtFoundFraud := true, oneMonthRentCents := 1000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- eviction 1990-07-02 (P01): after July 1, 1990
#guard (sixMonthResidenceRequired {rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := {year := 1990, month := 7, day := 2}} == true)

-- eviction 1990-07-01 (P01): not after July 1, 1990
#guard (sixMonthResidenceRequired {rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := {year := 1990, month := 7, day := 1}} == false)

-- eviction 1990-06-30 (P01): before the date
#guard (sixMonthResidenceRequired {rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := {year := 1990, month := 6, day := 30}} == false)

-- eviction 2005 (P01): after the date
#guard (sixMonthResidenceRequired {rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := {year := 2005, month := 3, day := 15}} == true)

-- no rent control (P01): only in rent control jurisdictions with registration
#guard (sixMonthResidenceRequired {rentControlWithRegistration := false, evictedForOwnOccupancy := true, evictionDate := {year := 2005, month := 3, day := 15}} == false)

-- not for owner occupancy (P01): only owner-occupancy evictions
#guard (sixMonthResidenceRequired {rentControlWithRegistration := true, evictedForOwnOccupancy := false, evictionDate := {year := 2005, month := 3, day := 15}} == false)

-- fraud, tenant moves back (P02): 3 x 1000 + 3 x 500 dollars
#guard (maxTrebleAwardCents {rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := {year := 2005, month := 3, day := 15}, courtFoundFraud := true, tenantRelocatesBack := true, relocateBackCostCents := 100000, rentIncreasePaidCents := 50000} == 450000)

-- fraud, tenant does not move back (P03): 3 x 2000 + 3 x 300 dollars
#guard (maxTrebleAwardCents {rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := {year := 2005, month := 3, day := 15}, courtFoundFraud := true, tenantRelocatesBack := false, oneMonthRentCents := 200000, relocationElsewhereCostsCents := 30000} == 690000)

-- moves back, other fields ignored (P02): only the move-back measure
#guard (maxTrebleAwardCents {rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := {year := 2005, month := 3, day := 15}, courtFoundFraud := true, tenantRelocatesBack := true, relocateBackCostCents := 100000, rentIncreasePaidCents := 50000, oneMonthRentCents := 200000, relocationElsewhereCostsCents := 30000} == 450000)

-- stays away, move-back fields ignored (P03): only the not-return measure
#guard (maxTrebleAwardCents {rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := {year := 2005, month := 3, day := 15}, courtFoundFraud := true, tenantRelocatesBack := false, relocateBackCostCents := 100000, rentIncreasePaidCents := 50000, oneMonthRentCents := 200000, relocationElsewhereCostsCents := 30000} == 690000)

-- no fraud finding (P02): treble only on fraud finding
#guard (maxTrebleAwardCents {rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := {year := 2005, month := 3, day := 15}, courtFoundFraud := false, tenantRelocatesBack := true, relocateBackCostCents := 100000, rentIncreasePaidCents := 50000} == 0)

-- fraud but eviction on 1990-07-01 (P01 P02): section does not apply
#guard (maxTrebleAwardCents {rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := {year := 1990, month := 7, day := 1}, courtFoundFraud := true, tenantRelocatesBack := true, relocateBackCostCents := 100000, rentIncreasePaidCents := 50000} == 0)

-- fraud, no rent control (P01 P02): section does not apply
#guard (maxTrebleAwardCents {rentControlWithRegistration := false, evictedForOwnOccupancy := true, evictionDate := {year := 2005, month := 3, day := 15}, courtFoundFraud := true, tenantRelocatesBack := true, relocateBackCostCents := 100000, rentIncreasePaidCents := 50000} == 0)

-- fraud, eviction 1990-07-02 (P01 P02): 3 x $1,000 month rent
#guard (maxTrebleAwardCents {rentControlWithRegistration := true, evictedForOwnOccupancy := true, evictionDate := {year := 1990, month := 7, day := 2}, courtFoundFraud := true, tenantRelocatesBack := false, oneMonthRentCents := 100000} == 300000)

end CaliforniaLaw.CIV.S1947_10
