/-!
# Commercial Code § 2506

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 40 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (1) A financing agency by paying or purchasing for value a draft which relates to a shipment of goods acquires to the extent of the payment or purchase and in addition to its own rights under the draft and any document of title securing it any rights of the shipper in the goods including the right to stop delivery and the shipper’s right to have the draft honored by the buyer.

**P02** (2) The right to reimbursement of a financing agency which has in good faith honored or purchased the
draft under commitment to or authority from the buyer is not impaired by subsequent discovery of defects with reference to any relevant document which was apparently regular.
-/

/-!
## Choices made where the text is open

- P02 speaks of "a financing agency", but the header describes reimbursementNotImpaired as good faith + buyer commitment/authority + apparently regular document only. I did not require `isFinancingAgency` there. Should it?
- P02 says the agency "honored or purchased" the draft. The header has no field for whether the agency actually honored or purchased, so I did not test it.
- P01 "to the extent of the payment or purchase" is modelled as the full amount paid, in cents. Confirm.
- "Apparently regular" and "good faith" are facts supplied by the caller. The section leaves their meaning to a court.
- Whether the reimbursement protection in (2) requires the party to be a financing agency when the header function's description does not list it (the text says "a financing agency"); the non-agency case is left out.
-/

/-!
## Points a checker marked as unclear or missing

- P01's 'to the extent of the payment or purchase' is measured in cents paid. That is a fair quantification.
- The documentApparentlyRegular field defaults to true. That is a modelling choice, not a legal error.
- P02's 'honored or purchased' is not a separate fact. That is harmless, because the function presupposes it.
-/

namespace CaliforniaLaw.COM.S2506

/-- Facts about a financing agency and a draft relating to a shipment of goods (P01-P02). -/
structure Case where
  /-- The party is a financing agency (P01). -/
  isFinancingAgency : Bool := false
  /-- The agency paid or purchased the draft for value (P01). -/
  paidOrPurchasedForValue : Bool := false
  /-- The draft relates to a shipment of goods (P01). -/
  draftRelatesToShipment : Bool := false
  /-- Amount of the payment or purchase price, in cents (P01). -/
  amountPaidCents : Nat := 0
  /-- The agency honored or purchased the draft in good faith (P02). -/
  inGoodFaith : Bool := false
  /-- The agency acted under commitment to or authority from the buyer (P02). -/
  underBuyerCommitmentOrAuthority : Bool := false
  /-- The relevant document was apparently regular (P02). -/
  documentApparentlyRegular : Bool := true
  /-- Defects with reference to the document were discovered after the agency honored or purchased the draft (P02). -/
  defectsDiscoveredLater : Bool := false
  deriving DecidableEq, Repr

/-- Cents of the shipper's rights in the goods (including right to stop delivery and to have the draft honored by the buyer) the agency acquires, measured by the extent of payment or purchase (P01). 0 if the section's conditions are not met. Does NOT cover the agency's own rights under the draft. -/
-- "A financing agency by paying or purchasing for value a draft which relates to a shipment of
-- goods acquires to the extent of the payment or purchase ... any rights of the shipper in the
-- goods". Extent = amount paid.
def shipperRightsAcquiredCents (c : Case) : Nat :=
  if c.isFinancingAgency && c.paidOrPurchasedForValue && c.draftRelatesToShipment
  then c.amountPaidCents else 0

/-- True if the agency's right to reimbursement is preserved (not impaired by later discovery of defects) under P02: good faith, under buyer commitment or authority, and document apparently regular. -/
-- "The right to reimbursement of a financing agency which has in good faith honored or purchased
-- the draft under commitment to or authority from the buyer is not impaired by subsequent
-- discovery of defects with reference to any relevant document which was apparently regular."
-- Reading: "apparently regular" attaches to the document. Later discovery of defects does not
-- change the result, so defectsDiscoveredLater is not consulted.
def reimbursementNotImpaired (c : Case) : Bool :=
  c.isFinancingAgency && c.inGoodFaith && c.underBuyerCommitmentOrAuthority
    && c.documentApparentlyRegular

#guard shipperRightsAcquiredCents { isFinancingAgency := true, paidOrPurchasedForValue := true, draftRelatesToShipment := true, amountPaidCents := 500 } = 500
#guard shipperRightsAcquiredCents { isFinancingAgency := true, paidOrPurchasedForValue := true, draftRelatesToShipment := true, amountPaidCents := 0 } = 0
#guard shipperRightsAcquiredCents { isFinancingAgency := true, paidOrPurchasedForValue := true, draftRelatesToShipment := true, amountPaidCents := 1 } = 1
#guard shipperRightsAcquiredCents { isFinancingAgency := false, paidOrPurchasedForValue := true, draftRelatesToShipment := true, amountPaidCents := 500 } = 0
#guard shipperRightsAcquiredCents { isFinancingAgency := true, paidOrPurchasedForValue := false, draftRelatesToShipment := true, amountPaidCents := 500 } = 0
#guard shipperRightsAcquiredCents { isFinancingAgency := true, paidOrPurchasedForValue := true, draftRelatesToShipment := false, amountPaidCents := 500 } = 0
#guard reimbursementNotImpaired { isFinancingAgency := true, inGoodFaith := true, underBuyerCommitmentOrAuthority := true } = true
#guard reimbursementNotImpaired { isFinancingAgency := true, inGoodFaith := true, underBuyerCommitmentOrAuthority := true, defectsDiscoveredLater := true } = true
#guard reimbursementNotImpaired { isFinancingAgency := true, inGoodFaith := false, underBuyerCommitmentOrAuthority := true } = false
#guard reimbursementNotImpaired { isFinancingAgency := true, inGoodFaith := true, underBuyerCommitmentOrAuthority := false } = false
#guard reimbursementNotImpaired { isFinancingAgency := true, inGoodFaith := true, underBuyerCommitmentOrAuthority := true, documentApparentlyRegular := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agency paid 500.00 on shipment draft (P01): acquires shipper's rights to the extent of the payment
#guard (shipperRightsAcquiredCents {isFinancingAgency := true, paidOrPurchasedForValue := true, draftRelatesToShipment := true, amountPaidCents := 50000} == 50000)

-- one cent paid (P01): to the extent of the payment
#guard (shipperRightsAcquiredCents {isFinancingAgency := true, paidOrPurchasedForValue := true, draftRelatesToShipment := true, amountPaidCents := 1} == 1)

-- zero paid (P01): extent of a zero payment is zero
#guard (shipperRightsAcquiredCents {isFinancingAgency := true, paidOrPurchasedForValue := true, draftRelatesToShipment := true, amountPaidCents := 0} == 0)

-- not a financing agency (P01): rule applies to a financing agency
#guard (shipperRightsAcquiredCents {isFinancingAgency := false, paidOrPurchasedForValue := true, draftRelatesToShipment := true, amountPaidCents := 50000} == 0)

-- not for value (P01): must pay or purchase for value
#guard (shipperRightsAcquiredCents {isFinancingAgency := true, paidOrPurchasedForValue := false, draftRelatesToShipment := true, amountPaidCents := 50000} == 0)

-- draft unrelated to shipment (P01): draft must relate to a shipment of goods
#guard (shipperRightsAcquiredCents {isFinancingAgency := true, paidOrPurchasedForValue := true, draftRelatesToShipment := false, amountPaidCents := 50000} == 0)

-- reimbursement preserved after defects found (P02): not impaired by subsequent discovery of defects
#guard (reimbursementNotImpaired {isFinancingAgency := true, inGoodFaith := true, underBuyerCommitmentOrAuthority := true, documentApparentlyRegular := true, defectsDiscoveredLater := true} == true)

-- reimbursement preserved, no defects found (P02): nothing impairs it
#guard (reimbursementNotImpaired {isFinancingAgency := true, inGoodFaith := true, underBuyerCommitmentOrAuthority := true, documentApparentlyRegular := true, defectsDiscoveredLater := false} == true)

-- no good faith (P02): protection requires good faith
#guard (reimbursementNotImpaired {isFinancingAgency := true, inGoodFaith := false, underBuyerCommitmentOrAuthority := true, documentApparentlyRegular := true, defectsDiscoveredLater := true} == false)

-- no buyer commitment or authority (P02): protection requires commitment to or authority from buyer
#guard (reimbursementNotImpaired {isFinancingAgency := true, inGoodFaith := true, underBuyerCommitmentOrAuthority := false, documentApparentlyRegular := true, defectsDiscoveredLater := true} == false)

-- document not apparently regular (P02): protection only for documents apparently regular
#guard (reimbursementNotImpaired {isFinancingAgency := true, inGoodFaith := true, underBuyerCommitmentOrAuthority := true, documentApparentlyRegular := false, defectsDiscoveredLater := true} == false)

-- both rules together (P01 P02): P01 and P02 apply independently
#guard (shipperRightsAcquiredCents {isFinancingAgency := true, paidOrPurchasedForValue := true, draftRelatesToShipment := true, amountPaidCents := 12345, inGoodFaith := true, underBuyerCommitmentOrAuthority := true, defectsDiscoveredLater := true} == 12345 && reimbursementNotImpaired {isFinancingAgency := true, paidOrPurchasedForValue := true, draftRelatesToShipment := true, amountPaidCents := 12345, inGoodFaith := true, underBuyerCommitmentOrAuthority := true, defectsDiscoveredLater := true} == true)

-- audit 1 case 0 (whole section): P02 protects only the reimbursement right of a financing agency. This party is not a financing agency, so the protection does not apply and the result is false, as the claim says. The opposing view counts only good faith, buyer authority and apparent regularity, but that leaves out the words 'of a financing agency'.
#guard (reimbursementNotImpaired ({ isFinancingAgency := false, inGoodFaith := true, underBuyerCommitmentOrAuthority := true } : Case) == false)

end CaliforniaLaw.COM.S2506
