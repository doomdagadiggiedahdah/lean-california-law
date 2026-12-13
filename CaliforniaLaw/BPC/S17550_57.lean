/-!
# Business and Professions Code § 17550.57

Status: **passed**

## The law

Stats. 1998, Ch. 924, Sec. 28 (SB 2175, 1997-98 session). In force from 1999-01-01.

**P01** If the Travel Consumer Restitution Corporation is dissolved or ceases to exist, or if the Attorney General or his or her delegate makes a determination pursuant to Section 17550.52 that the corporation has failed or ceased to operate, all outstanding debts, obligations of the corporation, and amounts due for services rendered shall first be paid from the remaining assets, including the restitution fund.

**P02** The assets remaining after settling all those liabilities shall be distributed to the participants, less the costs of that distribution.

**P03** The distribution to
participants shall be pro rata based upon the ratio of the number of locations in the state from which the participant does business to the total number of locations for all registered participants at the time the corporation is dissolved or ceases to exist.
-/

/-!
## Choices made where the text is open

- P02: "less the costs of that distribution" could mean costs are taken from the pool before the pro rata split (as modelled) or from each participant's share. The results can differ by rounding.
- P03: the ratio is applied to the pool and rounded down to whole cents; the section does not say how to round or who gets the leftover cents.
- P01: the section does not say how to rank liabilities among themselves if assets fall short; only the total is modelled.
- P03: "registered participants" and the date the locations are counted ("at the time the corporation is dissolved or ceases to exist") are taken as already fixed in the header facts.
- Total locations of zero (no registered participants): the ratio is undefined.
- Participant locations greater than total locations: inconsistent facts.
-/

/-!
## Points a checker marked as unclear or missing

- shares are rounded down to the cent. The text does not set a rounding rule.
- P03 measures locations 'at the time the corporation is dissolved or ceases to exist'. For a trigger based on the AG's 17550.52 determination, the text gives no time. The code takes totalLocations as an input without saying when it is measured.
-/

namespace CaliforniaLaw.BPC.S17550_57

/-- Facts about winding up the Travel Consumer Restitution Corporation (P01-P03). -/
structure Case where
  /-- The corporation is dissolved or has ceased to exist, or the Attorney General or delegate made a determination under Section 17550.52 that it failed or ceased to operate (P01). -/
  windingUp : Bool := false
  /-- Total remaining assets in cents, including the restitution fund (P01). -/
  remainingAssetsCents : Nat := 0
  /-- Total outstanding debts, obligations, and amounts due for services rendered, in cents (P01). -/
  liabilitiesCents : Nat := 0
  /-- Costs of the distribution to participants, in cents (P02). -/
  distributionCostsCents : Nat := 0
  /-- Number of locations in the state from which this participant does business (P03). -/
  participantLocations : Nat := 0
  /-- Total number of locations of all registered participants when the corporation is dissolved or ceases to exist (P03). -/
  totalLocations : Nat := 0
  deriving DecidableEq, Repr

/-- The amount in cents distributed to this participant: assets after paying liabilities and distribution costs, times participant locations over total locations, rounded down; 0 if not winding up or nothing remains (P01-P03). -/
/- P01: "...all outstanding debts, obligations of the corporation, and amounts due for services rendered shall first be
   paid from the remaining assets, including the restitution fund."
   P02: "The assets remaining after settling all those liabilities shall be distributed to the participants, less the
   costs of that distribution."
   P03: "The distribution to participants shall be pro rata based upon the ratio of the number of locations in the state
   from which the participant does business to the total number of locations for all registered participants..."
   Nat subtraction stops at zero; division by zero locations gives 0. -/
def participantShareCents (c : Case) : Nat :=
  if c.windingUp then
    ((c.remainingAssetsCents - c.liabilitiesCents - c.distributionCostsCents) * c.participantLocations)
      / c.totalLocations
  else 0

#guard participantShareCents {} == 0
#guard participantShareCents { remainingAssetsCents := 10000 } == 0
#guard participantShareCents { windingUp := true, remainingAssetsCents := 10000, liabilitiesCents := 2000, distributionCostsCents := 1000, participantLocations := 1, totalLocations := 4 } == 1750
-- rounded down
#guard participantShareCents { windingUp := true, remainingAssetsCents := 10000, liabilitiesCents := 2000, distributionCostsCents := 1000, participantLocations := 1, totalLocations := 3 } == 2333
-- liabilities exactly use up the assets
#guard participantShareCents { windingUp := true, remainingAssetsCents := 5000, liabilitiesCents := 5000, participantLocations := 1, totalLocations := 2 } == 0
-- liabilities exceed assets
#guard participantShareCents { windingUp := true, remainingAssetsCents := 5000, liabilitiesCents := 6000, participantLocations := 1, totalLocations := 2 } == 0
-- one over the assets after liabilities with costs
#guard participantShareCents { windingUp := true, remainingAssetsCents := 5001, liabilitiesCents := 5000, distributionCostsCents := 1, participantLocations := 1, totalLocations := 1 } == 0
#guard participantShareCents { windingUp := true, remainingAssetsCents := 5002, liabilitiesCents := 5000, distributionCostsCents := 1, participantLocations := 1, totalLocations := 1 } == 1
#guard participantShareCents { windingUp := true, remainingAssetsCents := 100, participantLocations := 1, totalLocations := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not winding up (P01): no distribution
#guard (participantShareCents {remainingAssetsCents := 100000, participantLocations := 1, totalLocations := 1} == 0)

-- basic quarter share (P01 P02 P03): 70000 / 4
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 100000, liabilitiesCents := 20000, distributionCostsCents := 10000, participantLocations := 1, totalLocations := 4} == 17500)

-- three of seven (P03): 70000*3/7
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 100000, liabilitiesCents := 20000, distributionCostsCents := 10000, participantLocations := 3, totalLocations := 7} == 30000)

-- round down a third (P03): 33.33 down
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 100, participantLocations := 1, totalLocations := 3} == 33)

-- round down after multiply (P03): 10/3 = 3.33 down
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 5, participantLocations := 2, totalLocations := 3} == 3)

-- two thirds of 1000 (P03): 666.67 down
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 1000, participantLocations := 2, totalLocations := 3} == 666)

-- liabilities equal assets (P01 P02): nothing remains
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 50000, liabilitiesCents := 50000, participantLocations := 1, totalLocations := 1} == 0)

-- liabilities exceed assets (P01 P02): nothing remains
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 50000, liabilitiesCents := 60000, participantLocations := 1, totalLocations := 1} == 0)

-- liabilities plus costs equal assets (P02): nothing remains
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 50000, liabilitiesCents := 40000, distributionCostsCents := 10000, participantLocations := 1, totalLocations := 1} == 0)

-- one cent left (P02): 50000-40000-9999 = 1
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 50000, liabilitiesCents := 40000, distributionCostsCents := 9999, participantLocations := 1, totalLocations := 1} == 1)

-- costs exceed remainder (P02): nothing remains
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 50000, liabilitiesCents := 45000, distributionCostsCents := 6000, participantLocations := 1, totalLocations := 2} == 0)

-- sole participant (P03): whole remainder
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 80000, liabilitiesCents := 1000, distributionCostsCents := 1000, participantLocations := 5, totalLocations := 5} == 78000)

-- participant with zero locations (P03): zero ratio
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 80000, participantLocations := 0, totalLocations := 5} == 0)

-- half share after liabilities (P01 P03): 1000/2
#guard (participantShareCents {windingUp := true, remainingAssetsCents := 1001, liabilitiesCents := 1, participantLocations := 1, totalLocations := 2} == 500)

end CaliforniaLaw.BPC.S17550_57
