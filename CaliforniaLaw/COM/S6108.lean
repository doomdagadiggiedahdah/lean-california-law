/-!
# Commercial Code § 6108

Status: **passed**

## The law

Stats. 1990, Ch. 1191, Sec. 3 (AB 3653, 1989-90 session). In force from 1991-01-01.

**P01** (a) Sections 6104, 6105, and 6107 apply to a bulk sale by auction and a bulk sale conducted by a liquidator on the seller’s behalf with the following modifications:

**P02** (1) “Buyer” refers to auctioneer or liquidator, as the case may be.

**P03** (2) “Net contract price” refers to net proceeds of the auction or net proceeds of the sale, as the case may be.

**P04** (3) The written notice required under subdivision (a) of Section 6105 shall be accompanied by a statement that the sale is to be by auction or by liquidation, the name of the auctioneer or liquidator, and the time and place of the auction or the time and place on or after which the liquidator will begin to sell assets on the seller’s behalf.

**P05** (4) In a single bulk sale the cumulative liability of the auctioneer or liquidator for failure to comply with the requirements of this section may not exceed the amount of the net
proceeds of the sale allocable to inventory and equipment sold less the amount of the portion of any part of the net proceeds paid to or applied for the benefit of a creditor which is allocable to the inventory and equipment.

**P06** (b) A payment made by the auctioneer or liquidator to a person to whom the auctioneer or liquidator is, or believes it is, liable under this section reduces pro tanto the auctioneer’s or liquidator’s cumulative liability under paragraph (4) of subdivision (a).

**P07** (c) A person who buys at a bulk sale by auction or conducted by a liquidator need not comply with the requirements of Section 6104 and is not liable for the failure of an auctioneer or liquidator to comply with the requirements of this section.
-/

/-!
## Choices made where the text is open

- The cap sentence in P05 could be read as the allocable net proceeds less the creditor portion (my reading), or as the whole net proceeds less the creditor portion that is allocable to inventory and equipment. I used the first; `netProceeds` is not used.
- Do payments in P06 reduce the cap only for the single bulk sale (my reading), and may they push it below zero? I stopped at 0.
- Sections 6104, 6105 and 6107 are not in this section, so the notice modifications (P01-P04) and buyer relief (P07) are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- the buyer's exemption (P07) and the notice statement (P04) are not modeled.
-/

namespace CaliforniaLaw.COM.S6108

/-- One bulk sale by auction or by a liquidator (P01-P06). All money in cents. -/
structure Case where
  /-- Net proceeds of the sale (net auction proceeds or net sale proceeds), in cents (P03). -/
  netProceeds : Nat := 0
  /-- The part of the net proceeds allocable to inventory and equipment sold, in cents (P05). -/
  netProceedsAllocableToInventoryAndEquipment : Nat := 0
  /-- The part of the net proceeds paid to or applied for the benefit of a creditor that is allocable to the inventory and equipment, in cents (P05). -/
  creditorPortionAllocable : Nat := 0
  /-- Total payments already made by the auctioneer or liquidator to persons to whom it is, or believes it is, liable under this section, in cents (P06). -/
  paymentsToClaimants : Nat := 0
  deriving DecidableEq, Repr

/-- The most the auctioneer or liquidator can still be liable for in cents, in a single bulk sale, under P05 and P06 (cap, reduced by payments made; never below 0). Does not cover whether any liability exists or any buyer's liability. -/
-- (a)(4) "the cumulative liability of the auctioneer or liquidator ... may not exceed the amount
-- of the net proceeds of the sale allocable to inventory and equipment sold less the amount of
-- the portion of any part of the net proceeds paid to or applied for the benefit of a creditor
-- which is allocable to the inventory and equipment."
-- (b) "A payment made ... reduces pro tanto the auctioneer's or liquidator's cumulative
-- liability under paragraph (4) of subdivision (a)."
-- Natural-number subtraction stops at 0, so the result is never below 0.
def remainingLiabilityCap (c : Case) : Nat :=
  (c.netProceedsAllocableToInventoryAndEquipment - c.creditorPortionAllocable) - c.paymentsToClaimants

#guard remainingLiabilityCap { netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 200 } == 800
#guard remainingLiabilityCap { netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 200, paymentsToClaimants := 300 } == 500
#guard remainingLiabilityCap { netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 200, paymentsToClaimants := 800 } == 0
#guard remainingLiabilityCap { netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 200, paymentsToClaimants := 799 } == 1
#guard remainingLiabilityCap { netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 200, paymentsToClaimants := 801 } == 0
#guard remainingLiabilityCap { netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 1000 } == 0
#guard remainingLiabilityCap { netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 1001 } == 0
#guard remainingLiabilityCap {} == 0
#guard remainingLiabilityCap { netProceeds := 5000, netProceedsAllocableToInventoryAndEquipment := 1000 } == 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic cap after creditor and payments (P05 P06): 1000 - 300 = 700; less 200 paid = 500
#guard (remainingLiabilityCap { netProceeds := 2000, netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 300, paymentsToClaimants := 200 } == 500)

-- payments exactly use up cap (P05 P06): 700 - 700 = 0
#guard (remainingLiabilityCap { netProceeds := 2000, netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 300, paymentsToClaimants := 700 } == 0)

-- payments one under cap (P05 P06): 700 - 699 = 1
#guard (remainingLiabilityCap { netProceeds := 2000, netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 300, paymentsToClaimants := 699 } == 1)

-- payments one over cap (P05 P06): never below 0
#guard (remainingLiabilityCap { netProceeds := 2000, netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 300, paymentsToClaimants := 701 } == 0)

-- no creditor, no payments (P05): cap is net proceeds allocable to inventory and equipment
#guard (remainingLiabilityCap { netProceeds := 1000, netProceedsAllocableToInventoryAndEquipment := 1000 } == 1000)

-- net proceeds larger than allocable part (P05): only the part allocable to inventory and equipment counts
#guard (remainingLiabilityCap { netProceeds := 5000, netProceedsAllocableToInventoryAndEquipment := 1000 } == 1000)

-- net proceeds but nothing allocable (P05): nothing allocable to inventory and equipment
#guard (remainingLiabilityCap { netProceeds := 100, netProceedsAllocableToInventoryAndEquipment := 0 } == 0)

-- creditor took all allocable (P05): 1000 - 1000 = 0
#guard (remainingLiabilityCap { netProceeds := 1000, netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 1000 } == 0)

-- creditor one under allocable (P05): 1000 - 999 = 1
#guard (remainingLiabilityCap { netProceeds := 1000, netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 999 } == 1)

-- creditor one under, one cent paid (P05 P06): 1 - 1 = 0
#guard (remainingLiabilityCap { netProceeds := 1000, netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 999, paymentsToClaimants := 1 } == 0)

-- creditor portion over allocable (P05): never below 0
#guard (remainingLiabilityCap { netProceeds := 2000, netProceedsAllocableToInventoryAndEquipment := 1000, creditorPortionAllocable := 1001 } == 0)

-- only payments reduce (P05 P06): 1000 - 250 = 750 (pro tanto reduction)
#guard (remainingLiabilityCap { netProceeds := 1000, netProceedsAllocableToInventoryAndEquipment := 1000, paymentsToClaimants := 250 } == 750)

-- all zero (P05): no proceeds
#guard (remainingLiabilityCap {} == 0)

-- larger numbers (P05 P06): 6000000 - 2500000 = 3500000; - 1250000 = 2250000
#guard (decide (remainingLiabilityCap { netProceeds := 10000000, netProceedsAllocableToInventoryAndEquipment := 6000000, creditorPortionAllocable := 2500000, paymentsToClaimants := 1250000 } = 2250000))

end CaliforniaLaw.COM.S6108
