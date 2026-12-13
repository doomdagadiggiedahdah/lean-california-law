/-!
# Commercial Code § 2326

Status: **passed**

## The law

Stats. 1999, Ch. 991, Sec. 28.2 (SB 45, 1999-00 session). In force from 2001-07-01.

**P01** (1) Unless otherwise agreed, if delivered goods may be returned by the buyer even though they conform to the contract, the transaction is

**P02** (a) A “sale on approval” if the goods are delivered primarily for use, and

**P03** (b) A “sale or return” if the goods are delivered primarily for resale.

**P04** (2) Goods held on approval are not subject to the claims of the buyer’s creditors until acceptance; goods held on sale or return are subject to such claims while in the buyer’s possession.

**P05** (3) Any “or return” term of a contract for sale is to be treated as a separate contract for sale within the statute of frauds section of this division (Section 2201) and as contradicting the sale aspect of the contract within the provisions of this division on parol or extrinsic evidence (Section 2202).

**P06** (4) If a person delivers or consigns for sale goods which
the person used or bought for use for personal, family, or household purposes, these goods do not become the property of the deliveree or consignee unless the deliveree or consignee purchases and fully pays for the goods.

**P07** Nothing in this subdivision shall prevent the deliveree or consignee from acting as the deliverer’s agent to transfer title to these goods to a buyer who pays the full purchase price.

**P08** Any payment received by the deliveree or consignee from a buyer of these goods, less any amount which the deliverer expressly agreed could be deducted from the payment for commissions, fees, or expenses, is the property of the deliverer and shall not be subject to the claims of the deliveree’s or consignee’s creditors.
-/

/-!
## Choices made where the text is open

- Goods delivered for both use and resale (mixed), or neither: I classify as neither. Confirm.
- After acceptance of goods held on approval, the section is silent; I treat them as subject to buyer's creditors. Confirm.
- Goods that are neither approval nor sale-or-return: I return not subject to creditors under this section.
- "Primarily" use vs resale: the header gives two flags; who decides which is primary is left to the facts.
- The personal-goods rule (P06) applies regardless of whether the transaction is classified under (1); I did not tie them together.
- Sale on approval after the buyer accepts: P04 says only "not subject ... until acceptance"; it does not say outright that the goods become subject afterward.
- Sale or return when the goods are not in the buyer's possession: P04 only covers the time "while in the buyer's possession".
- Returnable goods delivered neither primarily for use nor primarily for resale, or for both: P02–P03 do not settle how to classify them.
- Agreed deductions larger than the payment: the section does not say what the deliverer's share is then.
- Buyer's creditors when the transaction is "neither" or "otherwise agreed": P04 says nothing.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says goods on approval are not subject to the buyer's creditors 'until acceptance' and is silent afterwards. The code returns true after acceptance, which is a fair inference.
- When both primarilyForUse and primarilyForResale are true, the code says neither. 'Primarily' means only one purpose can be primary, so the combination is incoherent.
- delivererShareCents returns 0 when the deliveree purchased and fully paid. P08 literally says 'any payment', but in context it concerns goods the deliveree does not own (P06/P07), so this is a fair reading.
- P05 (statute of frauds and parol evidence treatment) and P07 (agency to transfer title to a full-paying buyer) are not modelled.
-/

namespace CaliforniaLaw.COM.S2326

/-- Classification of a delivery of returnable goods (P01 to P03). -/
inductive Kind where
  /-- Sale on approval (P02). -/
  | saleOnApproval
  /-- Sale or return (P03). -/
  | saleOrReturn
  /-- Neither applies. -/
  | neither
  deriving DecidableEq, Repr

/-- A delivery of goods that may be returned (COM 2326). -/
structure Case where
  /-- True if the delivered goods may be returned by the buyer even though they conform to the contract (P01). -/
  returnableEvenIfConforming : Bool := false
  /-- True if the parties otherwise agreed on the character of the transaction (P01). -/
  otherwiseAgreed : Bool := false
  /-- True if the goods were delivered primarily for use (P02). -/
  primarilyForUse : Bool := false
  /-- True if the goods were delivered primarily for resale (P03). -/
  primarilyForResale : Bool := false
  /-- True if the buyer has accepted the goods (P04). -/
  buyerAccepted : Bool := false
  /-- True if the goods are in the buyer's possession (P04). -/
  inBuyerPossession : Bool := false
  /-- True if the deliverer used or bought the goods for personal, family, or household purposes and delivered or consigned them for sale (P06). -/
  personalGoodsConsigned : Bool := false
  /-- True if the deliveree or consignee purchased and fully paid for the goods (P06). -/
  delivereePurchasedAndPaid : Bool := false
  /-- Payment in cents received by the deliveree or consignee from a buyer of these goods (P08). -/
  paymentReceivedCents : Nat := 0
  /-- Cents of that payment the deliverer expressly agreed could be deducted for commissions, fees, or expenses (P08). -/
  agreedDeductionsCents : Nat := 0
  deriving DecidableEq, Repr

/-- Classification of the transaction (P01 to P03). Neither if not returnable, or if otherwise agreed. Does not cover mixed purposes. -/
-- "(1) Unless otherwise agreed, if delivered goods may be returned by the buyer even though they
-- conform to the contract, the transaction is (a) A 'sale on approval' if the goods are delivered
-- primarily for use, and (b) A 'sale or return' if the goods are delivered primarily for resale."
-- Reading: both flags true (mixed) or both false gives neither.
def classify (c : Case) : Kind :=
  if !c.returnableEvenIfConforming || c.otherwiseAgreed then Kind.neither
  else if c.primarilyForUse && !c.primarilyForResale then Kind.saleOnApproval
  else if c.primarilyForResale && !c.primarilyForUse then Kind.saleOrReturn
  else Kind.neither

/-- True if the goods are subject to the claims of the buyer's creditors (P04). Does not cover the personal-goods consignment rule. -/
-- "(2) Goods held on approval are not subject to the claims of the buyer's creditors until
-- acceptance; goods held on sale or return are subject to such claims while in the buyer's possession."
-- Reading: on approval, subject once accepted (section silent after acceptance; plainest reading).
-- Sale or return: subject exactly while in buyer's possession.
def subjectToBuyerCreditors (c : Case) : Bool :=
  match classify c with
  | Kind.saleOnApproval => c.buyerAccepted
  | Kind.saleOrReturn => c.inBuyerPossession
  | Kind.neither => false

/-- Cents of a buyer's payment that belong to the deliverer and are beyond the claims of the consignee's creditors (P08); 0 if the personal-goods rule does not apply (P06) or the consignee purchased and paid. Does not cover ownership of the goods. -/
-- "Any payment received by the deliveree or consignee from a buyer of these goods, less any amount
-- which the deliverer expressly agreed could be deducted ... is the property of the deliverer"
-- Subtraction is truncated at 0.
def delivererShareCents (c : Case) : Nat :=
  if c.personalGoodsConsigned && !c.delivereePurchasedAndPaid then
    c.paymentReceivedCents - c.agreedDeductionsCents
  else 0

#guard classify { returnableEvenIfConforming := true, primarilyForUse := true } == Kind.saleOnApproval
#guard classify { returnableEvenIfConforming := true, primarilyForResale := true } == Kind.saleOrReturn
#guard classify { primarilyForUse := true } == Kind.neither
#guard classify { returnableEvenIfConforming := true, otherwiseAgreed := true, primarilyForUse := true } == Kind.neither
#guard classify { returnableEvenIfConforming := true, primarilyForUse := true, primarilyForResale := true } == Kind.neither
#guard subjectToBuyerCreditors { returnableEvenIfConforming := true, primarilyForUse := true } == false
#guard subjectToBuyerCreditors { returnableEvenIfConforming := true, primarilyForUse := true, buyerAccepted := true } == true
#guard subjectToBuyerCreditors { returnableEvenIfConforming := true, primarilyForResale := true, inBuyerPossession := true } == true
#guard subjectToBuyerCreditors { returnableEvenIfConforming := true, primarilyForResale := true } == false
#guard delivererShareCents { personalGoodsConsigned := true, paymentReceivedCents := 1000, agreedDeductionsCents := 200 } == 800
#guard delivererShareCents { personalGoodsConsigned := true, paymentReceivedCents := 1000, agreedDeductionsCents := 1000 } == 0
#guard delivererShareCents { personalGoodsConsigned := true, paymentReceivedCents := 1000, agreedDeductionsCents := 1001 } == 0
#guard delivererShareCents { personalGoodsConsigned := true, delivereePurchasedAndPaid := true, paymentReceivedCents := 1000 } == 0
#guard delivererShareCents { paymentReceivedCents := 1000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- returnable, for use (P01 P02): delivered primarily for use
#guard (classify {returnableEvenIfConforming := true, primarilyForUse := true} == Kind.saleOnApproval)

-- returnable, for resale (P01 P03): delivered primarily for resale
#guard (classify {returnableEvenIfConforming := true, primarilyForResale := true} == Kind.saleOrReturn)

-- not returnable, for use (P01): requires goods returnable even though conforming
#guard (classify {returnableEvenIfConforming := false, primarilyForUse := true} == Kind.neither)

-- not returnable, for resale (P01): requires returnability
#guard (classify {returnableEvenIfConforming := false, primarilyForResale := true} == Kind.neither)

-- otherwise agreed, for use (P01): unless otherwise agreed
#guard (classify {returnableEvenIfConforming := true, otherwiseAgreed := true, primarilyForUse := true} == Kind.neither)

-- otherwise agreed, for resale (P01): unless otherwise agreed
#guard (classify {returnableEvenIfConforming := true, otherwiseAgreed := true, primarilyForResale := true} == Kind.neither)

-- approval, not accepted, in possession (P02 P04): not subject until acceptance
#guard (subjectToBuyerCreditors {returnableEvenIfConforming := true, primarilyForUse := true, buyerAccepted := false, inBuyerPossession := true} == false)

-- approval, not accepted, not in possession (P02 P04): not subject until acceptance
#guard (subjectToBuyerCreditors {returnableEvenIfConforming := true, primarilyForUse := true, buyerAccepted := false, inBuyerPossession := false} == false)

-- sale or return, in possession (P03 P04): subject while in buyer's possession
#guard (subjectToBuyerCreditors {returnableEvenIfConforming := true, primarilyForResale := true, inBuyerPossession := true} == true)

-- sale or return, in possession, accepted (P03 P04): subject while in buyer's possession
#guard (subjectToBuyerCreditors {returnableEvenIfConforming := true, primarilyForResale := true, inBuyerPossession := true, buyerAccepted := true} == true)

-- share after deductions (P06 P08): 100000 - 15000 = 85000
#guard (delivererShareCents {personalGoodsConsigned := true, paymentReceivedCents := 100000, agreedDeductionsCents := 15000} == 85000)

-- share with no deductions (P06 P08): whole payment belongs to deliverer
#guard (delivererShareCents {personalGoodsConsigned := true, paymentReceivedCents := 50000} == 50000)

-- deductions equal payment (P06 P08): 20000 - 20000 = 0
#guard (delivererShareCents {personalGoodsConsigned := true, paymentReceivedCents := 20000, agreedDeductionsCents := 20000} == 0)

-- deductions one under payment (P06 P08): 20000 - 19999 = 1
#guard (delivererShareCents {personalGoodsConsigned := true, paymentReceivedCents := 20000, agreedDeductionsCents := 19999} == 1)

-- not personal goods (P06): rule applies only to personal goods
#guard (delivererShareCents {personalGoodsConsigned := false, paymentReceivedCents := 100000, agreedDeductionsCents := 15000} == 0)

-- consignee purchased and paid (P06): header: 0 if consignee purchased and paid
#guard (delivererShareCents {personalGoodsConsigned := true, delivereePurchasedAndPaid := true, paymentReceivedCents := 100000, agreedDeductionsCents := 15000} == 0)

-- no payment received (P08): no payment
#guard (delivererShareCents {personalGoodsConsigned := true} == 0)

end CaliforniaLaw.COM.S2326
