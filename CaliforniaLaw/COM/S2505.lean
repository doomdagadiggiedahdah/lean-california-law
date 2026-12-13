/-!
# Commercial Code § 2505

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 39 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (1) Where the seller has identified goods to the contract by or before shipment:

**P02** (a) His procurement of a negotiable bill of lading to his own order or otherwise reserves in him a security interest in the goods.

**P03** His procurement of the bill to the order of a financing agency or of the buyer indicates in addition only the seller’s expectation of transferring that interest to the person named.

**P04** (b) A nonnegotiable bill
of lading to himself or his nominee reserves possession of the goods as security but except in a case of conditional delivery (subdivision (2) of Section 2507) a nonnegotiable bill of lading naming the buyer as consignee reserves no security interest even though the seller retains possession or control of the bill of lading.

**P05** (2) When shipment by the seller with reservation of a security interest is in violation of the contract for sale it constitutes an improper contract for transportation within the preceding section but impairs neither the rights given to the buyer by shipment and identification of the goods to the contract nor the seller’s powers as a holder of a negotiable document of title.
-/

/-!
## Choices made where the text is open

- Conditional delivery: the text says a nonnegotiable bill naming the buyer reserves no security interest "except in a case of conditional delivery". Does the exception mean such a bill then does reserve one? Read as yes.
- A nonnegotiable bill naming a financing agency or someone else: the text does not say. Read as reserving none.
- A negotiable bill naming "other" persons: P02 says "to his own order or otherwise", read as reserving in all cases.
- If goods are not identified by shipment, P01 does not apply; read as no reservation under this section.
- P05's effects (buyer's rights and the seller's powers as holder of a negotiable document are not impaired) are not modelled; the header has no fact for them.
- Nonnegotiable bill naming the buyer in a case of conditional delivery: the section only excepts it from the "reserves no security interest" rule; it does not say affirmatively that a security interest is reserved.
- Nonnegotiable bill naming a financing agency or some other person: the section does not address it.
-/

/-!
## Points a checker marked as unclear or missing

- A nonnegotiable bill naming a financing agency or another third party is treated as reserving nothing. P04 only covers bills to the seller or nominee and bills naming the buyer, so the text is silent here.
- In a conditional-delivery case, a nonnegotiable bill naming the buyer is treated as reserving. The text only says the 'reserves no security interest' rule does not apply then, which is a fair reading.
- improperTransportContract (P05) is tied to reservesSecurityInterest, which requires identification by shipment (P01). P05 itself is not textually limited to subdivision (1).
- The two P05 'impairs neither' consequences (the buyer's rights, and the seller's powers as holder of a negotiable document) are not modelled.
-/

namespace CaliforniaLaw.COM.S2505

/-- Kind of bill of lading the seller procured (P02, P04). -/
inductive BillKind where
  /-- No bill of lading procured. -/
  | none
  /-- Negotiable bill of lading (P02). -/
  | negotiable
  /-- Nonnegotiable bill of lading (P04). -/
  | nonnegotiable
  deriving DecidableEq, Repr

/-- Who the bill of lading names as consignee / to whose order (P02-P04). -/
inductive Consignee where
  /-- Seller himself or his nominee (P02, P04). -/
  | sellerOrNominee
  /-- A financing agency (P03). -/
  | financingAgency
  /-- The buyer (P03, P04). -/
  | buyer
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a shipment with a bill of lading (P01-P05). -/
structure Case where
  /-- The seller identified the goods to the contract by or before shipment (P01). -/
  identifiedByShipment : Bool := true
  /-- Kind of bill of lading (P02, P04). -/
  bill : BillKind := BillKind.none
  /-- Who the bill names (P02-P04). -/
  consignee : Consignee := Consignee.sellerOrNominee
  /-- The delivery is a conditional delivery under subdivision (2) of Section 2507 (P04). -/
  conditionalDelivery : Bool := false
  /-- Shipping with reservation of a security interest violates the contract for sale (P05). -/
  violatesContract : Bool := false
  deriving DecidableEq, Repr

/-- Answer 1 if the seller's procurement of the bill reserves in him a security interest in the goods under P01, else 0. Negotiable bill: reserves (even if made out to financing agency or buyer, which only shows expectation of transfer). Nonnegotiable bill to seller or nominee: reserves (possession as security); naming buyer: reserves none unless conditional delivery. Goods must be identified. Does NOT cover the effect on the buyer's rights. -/
-- "(a) His procurement of a negotiable bill of lading to his own order or otherwise reserves
-- in him a security interest in the goods. His procurement of the bill to the order of a
-- financing agency or of the buyer indicates in addition only the seller's expectation of
-- transferring that interest to the person named."
-- "(b) A nonnegotiable bill of lading to himself or his nominee reserves possession of the
-- goods as security but except in a case of conditional delivery ... a nonnegotiable bill of
-- lading naming the buyer as consignee reserves no security interest ..."
-- Reading: with conditional delivery, a nonnegotiable bill naming the buyer does reserve.
-- A nonnegotiable bill naming a financing agency or other: text silent; read as 0.
def reservesSecurityInterest (c : Case) : Nat :=
  if c.identifiedByShipment then
    match c.bill with
    | BillKind.none => 0
    | BillKind.negotiable => 1
    | BillKind.nonnegotiable =>
      match c.consignee with
      | Consignee.sellerOrNominee => 1
      | Consignee.buyer => if c.conditionalDelivery then 1 else 0
      | Consignee.financingAgency => 0
      | Consignee.other => 0
  else 0

/-- Answer 1 if the shipment is an improper contract for transportation under P05 (the shipment reserves a security interest, per reservesSecurityInterest, and that violates the contract for sale), else 0. -/
-- "When shipment by the seller with reservation of a security interest is in violation of the
-- contract for sale it constitutes an improper contract for transportation within the
-- preceding section ..."
def improperTransportContract (c : Case) : Nat :=
  if reservesSecurityInterest c == 1 && c.violatesContract then 1 else 0

#guard reservesSecurityInterest { bill := BillKind.negotiable } == 1
#guard reservesSecurityInterest { bill := BillKind.negotiable, consignee := Consignee.buyer } == 1
#guard reservesSecurityInterest { bill := BillKind.negotiable, consignee := Consignee.financingAgency } == 1
#guard reservesSecurityInterest { bill := BillKind.nonnegotiable } == 1
#guard reservesSecurityInterest { bill := BillKind.nonnegotiable, consignee := Consignee.buyer } == 0
#guard reservesSecurityInterest { bill := BillKind.nonnegotiable, consignee := Consignee.buyer, conditionalDelivery := true } == 1
#guard reservesSecurityInterest { bill := BillKind.negotiable, identifiedByShipment := false } == 0
#guard reservesSecurityInterest {} == 0
#guard improperTransportContract { bill := BillKind.negotiable, violatesContract := true } == 1
#guard improperTransportContract { bill := BillKind.negotiable } == 0
#guard improperTransportContract { bill := BillKind.nonnegotiable, consignee := Consignee.buyer, violatesContract := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- negotiable to seller's order (P01 P02): negotiable bill to own order reserves security interest
#guard (reservesSecurityInterest {bill := BillKind.negotiable, consignee := Consignee.sellerOrNominee} == 1)

-- negotiable to financing agency (P02 P03): negotiable bill to his own order or otherwise reserves; naming agency only shows expectation of transfer
#guard (reservesSecurityInterest {bill := BillKind.negotiable, consignee := Consignee.financingAgency} == 1)

-- negotiable to buyer (P02 P03): or otherwise
#guard (reservesSecurityInterest {bill := BillKind.negotiable, consignee := Consignee.buyer} == 1)

-- negotiable to other (P02): or otherwise
#guard (reservesSecurityInterest {bill := BillKind.negotiable, consignee := Consignee.other} == 1)

-- negotiable but goods not identified (P01 P02): rule applies only where goods identified by or before shipment
#guard (reservesSecurityInterest {identifiedByShipment := false, bill := BillKind.negotiable, consignee := Consignee.sellerOrNominee} == 0)

-- nonnegotiable to seller (P04): reserves possession as security
#guard (reservesSecurityInterest {bill := BillKind.nonnegotiable, consignee := Consignee.sellerOrNominee} == 1)

-- nonnegotiable to seller, not identified (P01 P04): goods not identified
#guard (reservesSecurityInterest {identifiedByShipment := false, bill := BillKind.nonnegotiable, consignee := Consignee.sellerOrNominee} == 0)

-- nonnegotiable naming buyer (P04): reserves no security interest even if seller retains bill
#guard (reservesSecurityInterest {bill := BillKind.nonnegotiable, consignee := Consignee.buyer} == 0)

-- no bill (P01): no procurement of a bill
#guard (reservesSecurityInterest {bill := BillKind.none} == 0)

-- negotiable conditional delivery irrelevant (P02): negotiable bill reserves regardless
#guard (reservesSecurityInterest {bill := BillKind.negotiable, consignee := Consignee.buyer, conditionalDelivery := true} == 1)

-- improper: negotiable, violates contract (P05): reservation in violation of contract is improper contract for transportation
#guard (improperTransportContract {bill := BillKind.negotiable, consignee := Consignee.sellerOrNominee, violatesContract := true} == 1)

-- not improper: no violation (P05): no violation of the contract
#guard (improperTransportContract {bill := BillKind.negotiable, consignee := Consignee.sellerOrNominee, violatesContract := false} == 0)

-- improper: nonnegotiable to seller, violates (P04 P05): security reserved and violates contract
#guard (improperTransportContract {bill := BillKind.nonnegotiable, consignee := Consignee.sellerOrNominee, violatesContract := true} == 1)

-- not improper: nonnegotiable to buyer (P04 P05): no security interest reserved
#guard (improperTransportContract {bill := BillKind.nonnegotiable, consignee := Consignee.buyer, violatesContract := true} == 0)

-- not improper: not identified (P01 P05): no reservation under this section
#guard (improperTransportContract {identifiedByShipment := false, bill := BillKind.negotiable, consignee := Consignee.sellerOrNominee, violatesContract := true} == 0)

-- not improper: no bill (P05): no reservation
#guard (improperTransportContract {bill := BillKind.none, violatesContract := true} == 0)

end CaliforniaLaw.COM.S2505
