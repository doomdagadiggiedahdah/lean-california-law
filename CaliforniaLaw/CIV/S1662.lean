/-!
# Civil Code § 1662

Status: **passed**

## The law

Stats. 1947, Ch. 497. In force from between 1947-01-01 and 1949-01-01 (exact day not in files).

**P01** Any contract hereafter made in this State for the purchase and sale of real property shall be interpreted as including an agreement that the parties shall have the following rights and duties, unless the contract expressly provides otherwise:

**P02** (a) If, when neither the legal title nor the possession of the subject matter of the contract has been transferred, all or a material part thereof is destroyed without fault of the purchaser or is taken by eminent domain, the vendor cannot enforce the contract, and the purchaser is entitled to recover any portion of the price that he has paid;

**P03** (b) If, when either the legal title or the possession of the subject matter of the contract has been transferred, all or any part thereof is destroyed without fault of the vendor or is taken by eminent domain, the purchaser is not thereby relieved from a duty to pay the price, nor is he entitled to recover any portion thereof that he has paid.

**P04** This section shall be so interpreted and construed as to effectuate its general purpose to make uniform the law of those states which enact it.

**P05** This section may be cited as the Uniform Vendor and Purchaser Risk Act.
-/

/-!
## Choices made where the text is open

- If the contract expressly provides otherwise, the text does not say what the result is. The rule falls back to recovery 0 and vendor can enforce (1), i.e. the default rules are switched off. Please confirm.
- "Without fault of the purchaser" (P02) could attach to both destruction and taking, but a taking by eminent domain cannot be the purchaser's fault; the rule applies purchaser fault to destruction only (as the header says).
- A minor (not material) part lost before any transfer is not covered by P02 and P03 only covers "any part" after transfer. The rule gives recovery 0 and enforce 1 for that case.
- P03 says "without fault of the vendor", but the outcome (purchaser still pays, no refund) does not change with vendor fault in the rule; vendor fault is ignored. Please confirm.
- "Material part" is taken from the header (Loss.allOrMaterial); no test of materiality is modelled.
- Contract expressly provides otherwise: the functions describe "the default rules", and the section does not say what results then.
- Nothing transferred, only a minor (non-material) part destroyed or taken: P02 covers only all or a material part, and the section does not give the result.
- Nothing transferred, destruction caused by the purchaser's fault: P02 does not apply, and the section is silent.
- Title or possession transferred, destruction caused by the vendor's fault: P03 does not apply, and the section is silent.
-/

/-!
## Points a checker marked as unclear or missing

- some situations fall under neither P02 nor P03, for example destruction caused by the vendor's fault after title or possession has transferred, or a minor-part loss before any transfer. The section is silent on these. The code defaults to vendor can enforce and no recovery, and documents that other defenses are not covered.
- when the contract expressly provides otherwise, the defaults switch off and the code returns enforce=1 and recovery=0. The real answer then depends on the contract's terms, which the facts do not capture.
- whether the contract was 'made in this State hereafter' is assumed by the Case doc, not checked as a fact.
-/

namespace CaliforniaLaw.CIV.S1662

/-- Size of the loss to the subject matter (P02, P03). -/
inductive Loss where
  /-- Nothing destroyed or taken. -/
  | none
  /-- Some part destroyed or taken, but not a material part and not all. Only matters under P03 ("any part"). -/
  | minorPart
  /-- All or a material part destroyed or taken (P02, P03). -/
  | allOrMaterial
  deriving DecidableEq, Repr

/-- Facts about one contract for purchase and sale of real property made in California after the section took effect (P01). -/
structure Case where
  /-- The contract expressly provides otherwise than these rules (P01). -/
  contractExpresslyProvidesOtherwise : Bool := false
  /-- Legal title has been transferred to the purchaser (P02, P03). -/
  titleTransferred : Bool := false
  /-- Possession has been transferred to the purchaser (P02, P03). -/
  possessionTransferred : Bool := false
  /-- How much of the subject matter was destroyed or taken (P02, P03). -/
  loss : Loss := Loss.none
  /-- The loss was a taking by eminent domain (true) rather than destruction (false) (P02, P03). -/
  byEminentDomain : Bool := false
  /-- For destruction: it was the purchaser's fault (P02). Irrelevant for eminent domain. -/
  purchaserAtFault : Bool := false
  /-- For destruction: it was the vendor's fault (P03). Irrelevant for eminent domain. -/
  vendorAtFault : Bool := false
  /-- Part of the price the purchaser has already paid, in cents (P02, P03). -/
  pricePaidCents : Nat := 0
  deriving DecidableEq, Repr

-- Helper: the P02 rule applies (risk stays with the vendor).
-- "(a) If, when neither the legal title nor the possession of the subject matter of the contract
-- has been transferred, all or a material part thereof is destroyed without fault of the
-- purchaser or is taken by eminent domain, the vendor cannot enforce the contract..."
-- Reading: "without fault of the purchaser" attaches to destruction only; eminent domain
-- taking qualifies regardless of fault. "Unless the contract expressly provides otherwise"
-- switches the default rule off entirely.
def vendorBearsLoss (c : Case) : Bool :=
  !c.contractExpresslyProvidesOtherwise
    && !c.titleTransferred && !c.possessionTransferred
    && c.loss == Loss.allOrMaterial
    && (c.byEminentDomain || !c.purchaserAtFault)

/-- Amount in cents the purchaser is entitled to recover of the price already paid under the default rules (P02, P03). 0 if no recovery right. Does not cover damages or other remedies. -/
-- "the purchaser is entitled to recover any portion of the price that he has paid" (P02);
-- P03: "nor is he entitled to recover any portion thereof that he has paid" (title or
-- possession transferred: no recovery). Outside both, the section gives no right: 0.
def purchaserRecoveryCents (c : Case) : Nat :=
  if vendorBearsLoss c then c.pricePaidCents else 0

/-- 1 if the vendor can enforce the contract (purchaser still owes the price) under the default rules, 0 if the vendor cannot (P02, P03). If no loss at all, answer 1. Does not cover other defenses. -/
-- "the vendor cannot enforce the contract" (P02); "the purchaser is not thereby relieved from a
-- duty to pay the price" (P03, either title or possession transferred).
def vendorCanEnforce (c : Case) : Nat :=
  if vendorBearsLoss c then 0 else 1

#guard vendorCanEnforce { loss := Loss.allOrMaterial, pricePaidCents := 100 } = 0
#guard purchaserRecoveryCents { loss := Loss.allOrMaterial, pricePaidCents := 100 } = 100
#guard purchaserRecoveryCents { loss := Loss.allOrMaterial, pricePaidCents := 0 } = 0
#guard vendorCanEnforce { loss := Loss.minorPart } = 1
#guard purchaserRecoveryCents { loss := Loss.minorPart, pricePaidCents := 100 } = 0
#guard vendorCanEnforce { loss := Loss.allOrMaterial, purchaserAtFault := true } = 1
#guard purchaserRecoveryCents { loss := Loss.allOrMaterial, purchaserAtFault := true, pricePaidCents := 50 } = 0
#guard vendorCanEnforce { loss := Loss.allOrMaterial, purchaserAtFault := true, byEminentDomain := true } = 0
#guard vendorCanEnforce { loss := Loss.allOrMaterial, titleTransferred := true } = 1
#guard purchaserRecoveryCents { loss := Loss.allOrMaterial, possessionTransferred := true, pricePaidCents := 70 } = 0
#guard vendorCanEnforce { loss := Loss.minorPart, titleTransferred := true, byEminentDomain := true } = 1
#guard vendorCanEnforce { loss := Loss.allOrMaterial, contractExpresslyProvidesOtherwise := true } = 1
#guard vendorCanEnforce {} = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing transferred, all destroyed, recovery (P02): purchaser recovers price paid
#guard (purchaserRecoveryCents {loss := Loss.allOrMaterial, pricePaidCents := 500000} == 500000)

-- nothing transferred, all destroyed, enforce (P02): vendor cannot enforce
#guard (vendorCanEnforce {loss := Loss.allOrMaterial, pricePaidCents := 500000} == 0)

-- nothing transferred, eminent domain, recovery (P02): taken by eminent domain
#guard (purchaserRecoveryCents {loss := Loss.allOrMaterial, byEminentDomain := true, pricePaidCents := 100000} == 100000)

-- nothing transferred, eminent domain, enforce (P02): vendor cannot enforce
#guard (vendorCanEnforce {loss := Loss.allOrMaterial, byEminentDomain := true} == 0)

-- eminent domain, purchaser fault flag irrelevant (P02): fault condition attaches only to destruction
#guard (purchaserRecoveryCents {loss := Loss.allOrMaterial, byEminentDomain := true, purchaserAtFault := true, pricePaidCents := 100000} == 100000)

-- title transferred, destroyed, recovery (P03): not entitled to recover
#guard (purchaserRecoveryCents {titleTransferred := true, loss := Loss.allOrMaterial, pricePaidCents := 300000} == 0)

-- title transferred, destroyed, enforce (P03): not relieved from duty to pay
#guard (vendorCanEnforce {titleTransferred := true, loss := Loss.allOrMaterial, pricePaidCents := 300000} == 1)

-- possession only, destroyed, recovery (P03): either title or possession triggers (b)
#guard (purchaserRecoveryCents {possessionTransferred := true, loss := Loss.allOrMaterial, pricePaidCents := 200000} == 0)

-- possession only, destroyed, enforce (P03): still owes price
#guard (vendorCanEnforce {possessionTransferred := true, loss := Loss.allOrMaterial} == 1)

-- title transferred, minor part destroyed (P03): any part
#guard (vendorCanEnforce {titleTransferred := true, loss := Loss.minorPart} == 1)

-- title transferred, minor part, recovery (P03): no recovery
#guard (purchaserRecoveryCents {titleTransferred := true, loss := Loss.minorPart, pricePaidCents := 50000} == 0)

-- transferred, eminent domain, vendor fault flag irrelevant (P03): fault condition attaches only to destruction
#guard (vendorCanEnforce {titleTransferred := true, loss := Loss.allOrMaterial, byEminentDomain := true, vendorAtFault := true} == 1)

-- no loss, enforce (P02 P03): no loss; header says 1
#guard (vendorCanEnforce {pricePaidCents := 100000} == 1)

-- no loss, recovery (P02 P03): no event giving recovery right
#guard (purchaserRecoveryCents {pricePaidCents := 100000} == 0)

-- nothing paid, all destroyed (P02): recovers price paid, which is 0
#guard (purchaserRecoveryCents {loss := Loss.allOrMaterial} == 0)

-- both transferred, eminent domain, recovery (P03): no recovery once transferred
#guard (purchaserRecoveryCents {titleTransferred := true, possessionTransferred := true, loss := Loss.allOrMaterial, byEminentDomain := true, pricePaidCents := 400000} == 0)

end CaliforniaLaw.CIV.S1662
