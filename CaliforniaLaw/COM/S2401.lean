/-!
# Commercial Code § 2401

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 37 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** Each provision of this division with regard to the rights, obligations and remedies of the seller, the buyer, purchasers or other third parties applies irrespective of title to the goods except where the provision refers to such title.

**P02** Insofar as situations are not covered by the other provisions of this division and matters concerning title become material the following rules apply:

**P03** (1) Title to goods cannot pass under a contract for sale prior to their identification to the contract (Section 2501), and unless otherwise explicitly agreed the buyer acquires by their identification a special property as limited by this code.

**P04** Any retention or reservation by the seller of the title (property) in goods shipped or delivered to the buyer is limited in effect to a reservation of a security interest.

**P05** Subject to these provisions and to the provisions of
the division on secured transactions (Division 9), title to goods passes from the seller to the buyer in any manner and on any conditions explicitly agreed on by the parties.

**P06** (2) Unless otherwise explicitly agreed title passes to the buyer at the time and place at which the seller completes his performance with reference to the physical delivery of the goods, despite any reservation of a security interest and even though a document of title is to be delivered at a different time or place; and in particular and despite any reservation of a security interest by the bill of lading

**P07** (a) If the contract requires or authorizes the seller to send the goods to the buyer but does not require him to deliver them at destination, title passes to the buyer at the time and place of shipment; but

**P08** (b) If the contract requires delivery at destination, title passes on tender there.

**P09** (3) Unless otherwise explicitly
agreed where delivery is to be made without moving the goods,

**P10** (a) If the seller is to deliver a tangible document of title, title passes at the time when and the place where he delivers such documents and if the seller is to deliver an electronic document of title, title passes when the seller delivers the document; or

**P11** (b) If the goods are at the time of contracting already identified and no documents of title are to be delivered, title passes at the time and place of contracting.

**P12** (4) A rejection or other refusal by the buyer to receive or retain the goods, whether or not justified, or a justified revocation of acceptance revests title to the goods in the seller.

**P13** Such revesting occurs by operation of law and is not a “sale.”
-/

/-!
## Choices made where the text is open

- "Whether or not justified" in P12 is read as attaching only to rejection or refusal; "justified" attaches only to revocation of acceptance.
- An explicit agreement on title (P05) is read as overriding the delivery-mode rules (P06 onward say "unless otherwise explicitly agreed"), but not the identification rule or revesting on rejection.
- P12 revesting is applied even if title was explicitly agreed to pass; the text does not say whether an agreement can displace revesting.
- Under P06 the "(a) ... but (b)" structure is read as: shipment contract gives shipment, destination contract gives tender; a contract that does neither falls to completion of physical delivery.
- Where goods are not moved, have no document of title, and were not identified at contracting, the section gives no rule (notAddressed).
- P03 says the buyer gets a "special property" on identification; this is not modelled as it is not title passing.
- A seller's retention of title in P04 is read as having no effect on when title passes; the header takes this as given. The security interest itself is not modelled.
- Goods never identified but the buyer rejects them: whether title "revests" when it never passed is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- delivery without moving the goods, no document of title, goods not identified at contracting — the code returns notAddressed; P09-P11 give no rule for this case, so that is a fair choice.
- P01/P02 (applies only when title is material and not covered elsewhere) and Division 9 limits in P05 are assumed rather than modelled.
-/

namespace CaliforniaLaw.COM.S2401

/-- How delivery is to be made under the contract (P06-P11). -/
inductive DeliveryMode where
  /-- Seller is authorized or required to send the goods to the buyer but not required to deliver at destination (P07). -/
  | sendWithoutDestination
  /-- Contract requires delivery at destination (P08). -/
  | atDestination
  /-- Delivery is to be made without moving the goods (P09). -/
  | withoutMoving
  /-- Any other physical delivery; seller completes performance at the time and place of delivery (P06). -/
  | otherPhysical
  deriving DecidableEq, Repr

/-- When title passes from seller to buyer, or what happens to it. -/
inductive TitleEvent where
  /-- Title has not passed (goods not yet identified, P03). -/
  | notYetPassed
  /-- At the time and in the manner explicitly agreed by the parties (P05). -/
  | agreedByParties
  /-- At the time and place of shipment (P07). -/
  | atShipment
  /-- On tender at destination (P08). -/
  | atTenderAtDestination
  /-- When the seller delivers the document of title, tangible or electronic (P10). -/
  | atDocumentDelivery
  /-- At the time and place of contracting (P11). -/
  | atContracting
  /-- When the seller completes performance as to physical delivery (P06). -/
  | atCompletionOfDelivery
  /-- Title revests in the seller by operation of law, not a sale (P12, P13). -/
  | revestedInSeller
  /-- The section gives no rule: goods not to be moved, no document of title to be delivered, and not identified at contracting. -/
  | notAddressed
  deriving DecidableEq, Repr

/-- Facts about when title to goods passes (COM 2401). -/
structure Case where
  /-- P03: the goods have been identified to the contract. -/
  goodsIdentified : Bool := false
  /-- P05: the parties explicitly agreed on when or how title passes, other than only a seller's retention of title. -/
  titleExplicitlyAgreed : Bool := false
  /-- P04: the seller retained or reserved title in goods shipped or delivered to the buyer. Such a retention only reserves a security interest and does not delay title passing; it is not an agreement under P05. -/
  sellerRetainedTitle : Bool := false
  /-- P06-P11: how delivery is to be made. -/
  deliveryMode : DeliveryMode := DeliveryMode.otherPhysical
  /-- P10: for delivery without moving the goods, the seller is to deliver a document of title (tangible or electronic). -/
  sellerDeliversDocumentOfTitle : Bool := false
  /-- P11: the goods were already identified to the contract at the time of contracting. -/
  identifiedAtContracting : Bool := false
  /-- P12: the buyer rejected or refused to receive or retain the goods (justified or not). -/
  buyerRejectedOrRefused : Bool := false
  /-- P12: the buyer revoked acceptance. -/
  buyerRevokedAcceptance : Bool := false
  /-- P12: the revocation of acceptance was justified. -/
  revocationJustified : Bool := false
  deriving DecidableEq, Repr

/-- When title passes under the rules of P03-P13, assuming title is material and not covered by other provisions. Order: notYetPassed if goods are unidentified; revestedInSeller if the buyer rejected or refused, or justifiably revoked acceptance; agreedByParties if explicitly agreed (a seller's mere retention of title is ignored, P04); otherwise the rule for the delivery mode (withoutMoving: atDocumentDelivery if a document of title is to be delivered, else atContracting if identified at contracting, else notAddressed). Does NOT cover secured-transactions rules. -/
/- P03: "Title to goods cannot pass under a contract for sale prior to their identification";
   P04: retention of title "is limited in effect to a reservation of a security interest"
   (so sellerRetainedTitle changes nothing); P05: title passes "in any manner and on any
   conditions explicitly agreed on by the parties"; P06: "Unless otherwise explicitly agreed
   title passes to the buyer at the time and place at which the seller completes his performance
   with reference to the physical delivery"; P07: shipment contract, "title passes ... at the
   time and place of shipment"; P08: "If the contract requires delivery at destination, title
   passes on tender there"; P09-P11: delivery without moving the goods, by document of title or
   at contracting if already identified; P12: "A rejection or other refusal by the buyer to
   receive or retain the goods, whether or not justified, or a justified revocation of
   acceptance revests title to the goods in the seller." "Whether or not justified" attaches to
   rejection only; "justified" attaches to revocation only. -/
def titleEvent (c : Case) : TitleEvent :=
  if !c.goodsIdentified then TitleEvent.notYetPassed
  else if c.buyerRejectedOrRefused || (c.buyerRevokedAcceptance && c.revocationJustified) then
    TitleEvent.revestedInSeller
  else if c.titleExplicitlyAgreed then TitleEvent.agreedByParties
  else
    match c.deliveryMode with
    | DeliveryMode.sendWithoutDestination => TitleEvent.atShipment
    | DeliveryMode.atDestination => TitleEvent.atTenderAtDestination
    | DeliveryMode.otherPhysical => TitleEvent.atCompletionOfDelivery
    | DeliveryMode.withoutMoving =>
      if c.sellerDeliversDocumentOfTitle then TitleEvent.atDocumentDelivery
      else if c.identifiedAtContracting then TitleEvent.atContracting
      else TitleEvent.notAddressed

#guard titleEvent {} = TitleEvent.notYetPassed
#guard titleEvent { goodsIdentified := true } = TitleEvent.atCompletionOfDelivery
#guard titleEvent { goodsIdentified := true, titleExplicitlyAgreed := true } = TitleEvent.agreedByParties
#guard titleEvent { goodsIdentified := true, sellerRetainedTitle := true } = TitleEvent.atCompletionOfDelivery
#guard titleEvent { goodsIdentified := true, deliveryMode := DeliveryMode.sendWithoutDestination } = TitleEvent.atShipment
#guard titleEvent { goodsIdentified := true, deliveryMode := DeliveryMode.atDestination } = TitleEvent.atTenderAtDestination
#guard titleEvent { goodsIdentified := true, deliveryMode := DeliveryMode.withoutMoving, sellerDeliversDocumentOfTitle := true } = TitleEvent.atDocumentDelivery
#guard titleEvent { goodsIdentified := true, deliveryMode := DeliveryMode.withoutMoving, identifiedAtContracting := true } = TitleEvent.atContracting
#guard titleEvent { goodsIdentified := true, deliveryMode := DeliveryMode.withoutMoving } = TitleEvent.notAddressed
#guard titleEvent { goodsIdentified := true, buyerRejectedOrRefused := true } = TitleEvent.revestedInSeller
#guard titleEvent { goodsIdentified := true, buyerRevokedAcceptance := true, revocationJustified := true } = TitleEvent.revestedInSeller
#guard titleEvent { goodsIdentified := true, buyerRevokedAcceptance := true, revocationJustified := false } = TitleEvent.atCompletionOfDelivery
#guard titleEvent { goodsIdentified := true, revocationJustified := true } = TitleEvent.atCompletionOfDelivery
#guard titleEvent { goodsIdentified := false, buyerRejectedOrRefused := true } = TitleEvent.notYetPassed

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- goods not identified (P03): no title before identification
#guard (titleEvent {goodsIdentified := false, deliveryMode := DeliveryMode.sendWithoutDestination} == TitleEvent.notYetPassed)

-- not identified despite agreement (P03 P05): P05 is subject to P03
#guard (titleEvent {goodsIdentified := false, titleExplicitlyAgreed := true} == TitleEvent.notYetPassed)

-- explicit agreement (P05): title passes as agreed
#guard (titleEvent {goodsIdentified := true, titleExplicitlyAgreed := true, deliveryMode := DeliveryMode.atDestination} == TitleEvent.agreedByParties)

-- shipment contract (P07): time and place of shipment
#guard (titleEvent {goodsIdentified := true, deliveryMode := DeliveryMode.sendWithoutDestination} == TitleEvent.atShipment)

-- shipment contract with seller retaining title (P04 P07): retention is only a security interest
#guard (titleEvent {goodsIdentified := true, sellerRetainedTitle := true, deliveryMode := DeliveryMode.sendWithoutDestination} == TitleEvent.atShipment)

-- destination contract (P08): on tender there
#guard (titleEvent {goodsIdentified := true, deliveryMode := DeliveryMode.atDestination} == TitleEvent.atTenderAtDestination)

-- other physical delivery (P06): when seller completes physical delivery
#guard (titleEvent {goodsIdentified := true, deliveryMode := DeliveryMode.otherPhysical} == TitleEvent.atCompletionOfDelivery)

-- other physical delivery with retained title (P04 P06): despite reservation of security interest
#guard (titleEvent {goodsIdentified := true, sellerRetainedTitle := true, deliveryMode := DeliveryMode.otherPhysical} == TitleEvent.atCompletionOfDelivery)

-- without moving, document to deliver (P10): when documents delivered
#guard (titleEvent {goodsIdentified := true, deliveryMode := DeliveryMode.withoutMoving, sellerDeliversDocumentOfTitle := true} == TitleEvent.atDocumentDelivery)

-- without moving, document and identified at contracting (P10 P11): P11 needs no documents
#guard (titleEvent {goodsIdentified := true, deliveryMode := DeliveryMode.withoutMoving, sellerDeliversDocumentOfTitle := true, identifiedAtContracting := true} == TitleEvent.atDocumentDelivery)

-- without moving, no document, identified at contracting (P11): time and place of contracting
#guard (titleEvent {goodsIdentified := true, deliveryMode := DeliveryMode.withoutMoving, identifiedAtContracting := true} == TitleEvent.atContracting)

-- without moving, no document, not identified at contracting (P09 P10 P11): neither (a) nor (b)
#guard (titleEvent {goodsIdentified := true, deliveryMode := DeliveryMode.withoutMoving} == TitleEvent.notAddressed)

-- buyer rejects (P12): rejection revests title
#guard (titleEvent {goodsIdentified := true, deliveryMode := DeliveryMode.sendWithoutDestination, buyerRejectedOrRefused := true} == TitleEvent.revestedInSeller)

-- justified revocation (P12): justified revocation revests
#guard (titleEvent {goodsIdentified := true, buyerRevokedAcceptance := true, revocationJustified := true} == TitleEvent.revestedInSeller)

-- unjustified revocation (P12): only justified revocation revests
#guard (titleEvent {goodsIdentified := true, deliveryMode := DeliveryMode.otherPhysical, buyerRevokedAcceptance := true, revocationJustified := false} == TitleEvent.atCompletionOfDelivery)

-- rejection after agreed title (P05 P12): rejection revests regardless
#guard (titleEvent {goodsIdentified := true, titleExplicitlyAgreed := true, buyerRejectedOrRefused := true} == TitleEvent.revestedInSeller)

-- agreement for without-moving goods (P05 P09): unless otherwise explicitly agreed
#guard (titleEvent {goodsIdentified := true, titleExplicitlyAgreed := true, deliveryMode := DeliveryMode.withoutMoving, identifiedAtContracting := true} == TitleEvent.agreedByParties)

end CaliforniaLaw.COM.S2401
