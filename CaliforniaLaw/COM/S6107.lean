/-!
# Commercial Code § 6107

Status: **passed**

## The law

Stats. 1990, Ch. 1191, Sec. 3 (AB 3653, 1989-90 session). In force from 1991-01-01.

**P01** (a) Except as provided in subdivision (c), and subject to the limitation in subdivision (d), a buyer who fails to comply with the requirements of Section 6104 with respect to a claimant is liable to the claimant for damages in the amount of the claim, reduced by any amount that the claimant would not have realized if the buyer had complied.

**P02** (b) In an action under subdivision (a), the claimant has the burden of establishing the validity and amount of the claim, and the buyer has the burden of establishing the amount that the claimant would not have realized if the buyer had complied.

**P03** (c) A buyer who made a good faith and commercially reasonable effort to comply with the requirements of Section 6104 or to exclude the sale from the application of this division under subdivision (c) of Section 6103 is not liable to creditors for failure to comply with the requirements of Section 6104.

**P04** The buyer has the burden of
establishing the good faith and commercial reasonableness of the effort.

**P05** (d) In a single bulk sale the cumulative liability of the buyer for failure to comply with the requirements of Section 6104 may not exceed an amount equal to any of the following:

**P06** (1) If the assets consist only of inventory and equipment, twice the net contract price, less the amount of any part of the net contract price paid to or applied for the benefit of the seller or a creditor except to the extent that the payment or application is applied to a debt which is secured by the assets and which has been taken into consideration in determining the net contract price.

**P07** (2) If the assets include property other than inventory and equipment, twice the net value of the inventory and equipment less the amount of the portion of any part of the net contract price paid to or applied for the benefit of the seller or a creditor which is allocable to the inventory
and equipment except to the extent that the payment or application is applied to a debt which is secured by the assets and which has been taken into consideration in determining the net contract price.

**P08** (e) For the purposes of paragraph (2) of subdivision (d), the “net value” of an asset is the value of the asset less each of the following:

**P09** (1) The amount of any proceeds of the sale of an asset, to the extent the proceeds are applied in partial or total satisfaction of a debt secured by the asset.

**P10** (2) The amount of any debt to the extent it is secured by a security interest or lien that is enforceable against the asset before and after it has been sold to a buyer.

**P11** If a debt is secured by an asset and other property of the seller, the amount of the debt secured by a security interest or lien that is enforceable against the asset is determined by multiplying the debt by a fraction, the numerator of which is the value of the
asset on the date of the bulk sale and the denominator of which is the value of all property securing the debt on the date of the bulk sale.

**P12** The portion of a part of the net contract price paid to or applied for the benefit of the seller or a creditor that is “allocable to the inventory and equipment” is the portion that bears the same ratio to that part of the net contract price as the net value of the inventory and equipment bears to the net value of all of the assets.

**P13** (f) A payment made by the buyer to a person to whom the buyer is, or believes it is, liable under subdivision (a) reduces pro tanto the buyer’s cumulative liability under subdivision (d).

**P14** (g) No action may be brought under subdivision (a) by or on behalf of a claimant whose claim is unliquidated or contingent.

**P15** (h) A buyer’s failure to comply with the requirements of Section 6104 does not do any of the following:

**P16** (1) Impair the
buyer’s rights in or title to the assets.

**P17** (2) Render the sale ineffective, void, or voidable.

**P18** (3) Entitle a creditor to more than a single satisfaction of its claim.

**P19** (4) Create liability other than as provided in this division.

**P20** (i) Payment of the buyer’s liability under subdivision (a) discharges pro tanto the seller’s debt to the creditor.

**P21** (j) Unless otherwise agreed, a buyer has an immediate right of reimbursement from the seller for any amount paid to a creditor in partial or total satisfaction of the buyer’s liability under subdivision (a).
-/

/-!
## Choices made where the text is open

- (d) caps cumulative liability "in a single bulk sale", but damagesOwed is per claimant and does not apply the cap; combining them (for example taking the smaller of damages and remaining cap) is left to the caller.
- In (d)(1) and (d)(2), "less the amount ..." is read as subtraction from the doubled figure, floored at zero.
- The "allocable" fraction in P12 uses integer division and treats a zero total net value as zero allocable payments. The text gives no rounding rule.
- If netValueAllAssets is 0 in the non-inventory case, the allocable part is taken as 0, so the cap is twice the net value of inventory and equipment. The text does not address this.
- (c) uses a good faith effort exception "to creditors"; I treated every claimant as a creditor.
- In (g), is a claim unliquidated or contingent judged when the action is brought or at the time of the sale? I take it as a given fact.
- Does "damages ... reduced by any amount that the claimant would not have realized" apply before or after the cap? I treat the cap separately.
- Mixed assets where the allocated portion is not a whole number of cents: the section gives no rounding rule; left out.
- Mixed assets where the net value of all assets is 0: the P12 ratio is undefined in the section; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P12's allocable portion is computed with integer division that rounds down, which can raise the P07 cap by under one cent. For example, net values 50 of 3 and a payment of 1 give a cap of 84 cents against an exact 83.33. The section names no rounding rule.
- Net value under P08-P11 (including the proportional split of debt secured by several properties) and the exclusion of payments toward secured debt in P06/P07 are taken as precomputed inputs (netValueInventoryEquipment, netValueAllAssets, paymentsCounted). They are not derived from the underlying values.
- 'good faith' and 'commercially reasonable' (P03) share one input, so a buyer with only one of the two cannot be represented apart from someone who has both. The input is documented as requiring both.
- P02 burdens of proof, P15-P19 effects, P20 discharge, and P21 reimbursement are not modelled.
-/

namespace CaliforniaLaw.COM.S6107

/-- Facts about a buyer's liability to one claimant in a bulk sale (COM 6107). All money in cents. -/
structure Case where
  /-- P01: the buyer failed to comply with Section 6104 as to this claimant. -/
  buyerFailedToComply : Bool := false
  /-- P01: amount of the claimant's claim. -/
  claimAmount : Nat := 0
  /-- P01: amount the claimant would not have realized had the buyer complied. -/
  amountNotRealizable : Nat := 0
  /-- P03: the buyer made a good faith and commercially reasonable effort to comply with Section 6104 or to exclude the sale under 6103(c). -/
  goodFaithEffort : Bool := false
  /-- P14: the claim is unliquidated or contingent. -/
  claimUnliquidatedOrContingent : Bool := false
  /-- P06: the assets consist only of inventory and equipment. -/
  onlyInventoryAndEquipment : Bool := true
  /-- P06: net contract price. -/
  netContractPrice : Nat := 0
  /-- P06/P07: total of parts of the net contract price paid to or applied for the benefit of the seller or a creditor, EXCLUDING any part applied to a secured debt already considered in fixing the net contract price. -/
  paymentsCounted : Nat := 0
  /-- P07/P08: net value of the inventory and equipment (value less proceeds applied to secured debt and less enforceable secured debt, P09-P11). -/
  netValueInventoryEquipment : Nat := 0
  /-- P12: net value of all of the assets. -/
  netValueAllAssets : Nat := 0
  /-- P13: payments the buyer already made to persons it is or believes it is liable to under subdivision (a). -/
  priorLiabilityPayments : Nat := 0
  deriving DecidableEq, Repr

/- (a) "Except as provided in subdivision (c), and subject to the limitation in subdivision (d), a
   buyer who fails to comply with the requirements of Section 6104 with respect to a claimant is
   liable to the claimant for damages in the amount of the claim, reduced by any amount that the
   claimant would not have realized if the buyer had complied."
   (c) "A buyer who made a good faith and commercially reasonable effort ... is not liable to
   creditors for failure to comply"
   (g) "No action may be brought under subdivision (a) by or on behalf of a claimant whose claim
   is unliquidated or contingent." -/
/-- Damages the buyer owes this claimant under subdivision (a), in cents, before the cumulative cap: claim minus the amount not realizable (P01); 0 if the buyer complied, made a good faith effort (P03), or the claim is unliquidated or contingent (P14). Does NOT apply the cap. -/
def damagesOwed (c : Case) : Nat :=
  if c.buyerFailedToComply && !c.goodFaithEffort && !c.claimUnliquidatedOrContingent then
    c.claimAmount - c.amountNotRealizable
  else 0

/- Helper: portion of the counted payments allocable to inventory and equipment (P07, P12):
   payments * netValue(inventory and equipment) / netValue(all assets); 0 if no asset value. -/
def allocablePayments (c : Case) : Nat :=
  if c.netValueAllAssets = 0 then 0
  else c.paymentsCounted * c.netValueInventoryEquipment / c.netValueAllAssets

/- (d) "In a single bulk sale the cumulative liability of the buyer ... may not exceed ...
   (1) If the assets consist only of inventory and equipment, twice the net contract price, less
   the amount of any part of the net contract price paid to or applied for the benefit of the
   seller or a creditor except to the extent ... applied to a debt which is secured by the assets
   and ... taken into consideration in determining the net contract price.
   (2) If the assets include property other than inventory and equipment, twice the net value of
   the inventory and equipment less the amount of the portion of any part of the net contract
   price paid ... which is allocable to the inventory and equipment"
   (f) "A payment made by the buyer to a person to whom the buyer is, or believes it is, liable
   under subdivision (a) reduces pro tanto the buyer's cumulative liability under subdivision (d)."
   Reading: "less" subtracts from the doubled figure, floored at 0; prior payments then reduce it. -/
/-- Remaining cumulative cap in cents on the buyer's liability for the single bulk sale (P05-P07, P12), reduced by prior payments (P13), floored at 0. If only inventory and equipment: 2 x net contract price minus counted payments. Otherwise: 2 x net value of inventory and equipment minus counted payments x netValueInventoryEquipment / netValueAllAssets (integer division; 0 if netValueAllAssets is 0). -/
def remainingCap (c : Case) : Nat :=
  let base :=
    if c.onlyInventoryAndEquipment then 2 * c.netContractPrice - c.paymentsCounted
    else 2 * c.netValueInventoryEquipment - allocablePayments c
  base - c.priorLiabilityPayments

-- Tests
#guard damagesOwed {} = 0
#guard damagesOwed { buyerFailedToComply := true, claimAmount := 1000, amountNotRealizable := 300 } = 700
#guard damagesOwed { buyerFailedToComply := true, claimAmount := 1000, amountNotRealizable := 1000 } = 0
#guard damagesOwed { buyerFailedToComply := true, claimAmount := 1000, amountNotRealizable := 1001 } = 0
#guard damagesOwed { buyerFailedToComply := true, claimAmount := 1000, goodFaithEffort := true } = 0
#guard damagesOwed { buyerFailedToComply := true, claimAmount := 1000, claimUnliquidatedOrContingent := true } = 0
#guard damagesOwed { buyerFailedToComply := false, claimAmount := 1000 } = 0
#guard remainingCap { netContractPrice := 100000, paymentsCounted := 30000 } = 170000
#guard remainingCap { netContractPrice := 100000, paymentsCounted := 200000 } = 0
#guard remainingCap { netContractPrice := 100000, paymentsCounted := 200000 + 1 } = 0
#guard remainingCap { netContractPrice := 100000, paymentsCounted := 30000, priorLiabilityPayments := 20000 } = 150000
#guard remainingCap { netContractPrice := 100, priorLiabilityPayments := 200 } = 0
#guard remainingCap { onlyInventoryAndEquipment := false, netValueInventoryEquipment := 50,netValueAllAssets := 100, paymentsCounted := 40 } = 80
#guard remainingCap { onlyInventoryAndEquipment := false, netValueInventoryEquipment := 50,netValueAllAssets := 0, paymentsCounted := 40 } = 100
#guard remainingCap { onlyInventoryAndEquipment := false, netValueInventoryEquipment := 50,netValueAllAssets := 3, paymentsCounted := 1 } = 84

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- failed, claim 1000 minus 300 not realizable (P01): 100000 - 30000 = 70000
#guard (damagesOwed {buyerFailedToComply := true, claimAmount := 100000, amountNotRealizable := 30000} == 70000)

-- failed, nothing unrealizable (P01): full claim
#guard (damagesOwed {buyerFailedToComply := true, claimAmount := 100000} == 100000)

-- buyer complied (P01): liability only on failure
#guard (damagesOwed {buyerFailedToComply := false, claimAmount := 100000} == 0)

-- good faith effort (P03): good faith effort excuses
#guard (damagesOwed {buyerFailedToComply := true, claimAmount := 100000, goodFaithEffort := true} == 0)

-- unliquidated claim (P14): no action on unliquidated or contingent claim
#guard (damagesOwed {buyerFailedToComply := true, claimAmount := 100000, claimUnliquidatedOrContingent := true} == 0)

-- unrealizable equals claim (P01): reduced to zero
#guard (damagesOwed {buyerFailedToComply := true, claimAmount := 50000, amountNotRealizable := 50000} == 0)

-- unrealizable exceeds claim (P01): damages cannot go below zero
#guard (damagesOwed {buyerFailedToComply := true, claimAmount := 50000, amountNotRealizable := 60000} == 0)

-- cap, inventory only, payments 200 (P05 P06): 2*50000 - 20000 = 80000
#guard (remainingCap {onlyInventoryAndEquipment := true, netContractPrice := 50000, paymentsCounted := 20000} == 80000)

-- cap, inventory only, with prior payments (P06 P13): 80000 - 10000
#guard (remainingCap {onlyInventoryAndEquipment := true, netContractPrice := 50000, paymentsCounted := 20000, priorLiabilityPayments := 10000} == 70000)

-- cap, payments equal twice price (P06): 100000 - 100000
#guard (remainingCap {onlyInventoryAndEquipment := true, netContractPrice := 50000, paymentsCounted := 100000} == 0)

-- cap, payments exceed twice price (P06): floored at 0
#guard (remainingCap {onlyInventoryAndEquipment := true, netContractPrice := 50000, paymentsCounted := 120000} == 0)

-- prior payments exhaust cap exactly (P06 P13): 80000 - 80000
#guard (remainingCap {onlyInventoryAndEquipment := true, netContractPrice := 50000, paymentsCounted := 20000, priorLiabilityPayments := 80000} == 0)

-- prior payments one under cap (P06 P13): 80000 - 79999
#guard (remainingCap {onlyInventoryAndEquipment := true, netContractPrice := 50000, paymentsCounted := 20000, priorLiabilityPayments := 79999} == 1)

-- inventory only ignores net values (P06): 2*50000
#guard (remainingCap {onlyInventoryAndEquipment := true, netContractPrice := 50000, netValueInventoryEquipment := 999999, netValueAllAssets := 1000000} == 100000)

-- mixed assets, allocated payments (P07 P12): 60000 - 40000*30000/60000 = 60000 - 20000
#guard (remainingCap {onlyInventoryAndEquipment := false, netValueInventoryEquipment := 30000, netValueAllAssets := 60000, paymentsCounted := 40000} == 40000)

-- mixed assets with prior payments (P07 P12 P13): 40000 - 5000
#guard (remainingCap {onlyInventoryAndEquipment := false, netValueInventoryEquipment := 30000, netValueAllAssets := 60000, paymentsCounted := 40000, priorLiabilityPayments := 5000} == 35000)

-- mixed assets ignores contract price (P07): cap uses net value, not contract price
#guard (remainingCap {onlyInventoryAndEquipment := false, netContractPrice := 999999, netValueInventoryEquipment := 30000, netValueAllAssets := 60000, paymentsCounted := 40000} == 40000)

-- mixed assets, no payments (P07): 2*25000
#guard (remainingCap {onlyInventoryAndEquipment := false, netValueInventoryEquipment := 25000, netValueAllAssets := 100000} == 50000)

-- mixed assets, allocation exceeds (P07 P12): 20000 - 30000 floored at 0
#guard (remainingCap {onlyInventoryAndEquipment := false, netValueInventoryEquipment := 10000, netValueAllAssets := 10000, paymentsCounted := 30000} == 0)

end CaliforniaLaw.COM.S6107
