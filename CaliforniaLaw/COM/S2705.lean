/-!
# Commercial Code § 2705

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 43 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (1) The seller may stop delivery of goods in the possession of a carrier or other bailee when he discovers the buyer to be insolvent (Section 2702) and may stop delivery of carload, truckload, planeload or larger shipments of express or freight when the buyer repudiates or fails to make a payment due before delivery or if for any other reason the seller has a right to withhold or reclaim the goods.

**P02** (2) As against such buyer the seller may stop delivery until

**P03** (a) Receipt of the goods by the buyer; or

**P04** (b) Acknowledgment to the buyer by any bailee of the goods except a carrier that the bailee holds the goods for the buyer; or

**P05** (c) Such acknowledgment to the buyer by a carrier by reshipment or as a warehouse; or

**P06** (d) Negotiation to the buyer of any negotiable document of title covering the goods.

**P07** (3) (a) To stop delivery the seller must so notify as to enable the bailee by reasonable diligence to prevent delivery of the goods.

**P08** (b) After such notification the bailee must hold and deliver the goods according to the directions of the seller but the seller is liable to the bailee for any ensuing charges or damages.

**P09** (c) If a negotiable document of title has been issued for goods the bailee is not obliged to obey a notification to stop until surrender of possession or control of the document.

**P10** (d) A carrier who has issued a nonnegotiable bill of lading is not obliged to obey a notification to stop received from a person other than the consignor.
-/

/-!
## Choices made where the text is open

- P01: Does "carload ... shipments" limit only the repudiation/failed-payment/other-right grounds (my reading), or must every ground involve a large shipment? Insolvency is read as covering any goods with a bailee.
- P04/P05: I applied non-carrier acknowledgment only when the bailee is not a carrier, and carrier acknowledgment only when it is a carrier. Confirm.
- P08: The seller's liability for charges and damages is not modelled (header excludes it).
- P09: The text says "until surrender of possession or control of the document" without saying who surrenders; I used the header's documentSurrendered flag.
- "if for any other reason the seller has a right to withhold or reclaim" with a shipment smaller than a carload: the clause may belong only to the large-shipment branch or stand on its own.
- Mismatched bailee kind and acknowledgment flags (e.g. bailee is a carrier but nonCarrierBaileeAcknowledged is true, or bailee is otherBailee with nonnegotiableBillOfLading).
- Seller's notice from a non-consignor where the bailee is not a carrier but a nonnegotiable bill was issued.
-/

/-!
## Points a checker marked as unclear or missing

- stopEnded ignores nonCarrierBaileeAcknowledged when bailee=carrier, and carrier acknowledgment when bailee=otherBailee. With a single bailee field those fact combinations are inconsistent, so the code's choice is a fair reading. GAP: goods that pass from a carrier to a warehouse cannot be described with one bailee field.
- the seller's liability to the bailee for charges (P08) is not modeled.
-/

namespace CaliforniaLaw.COM.S2705

/-- Kind of bailee holding the goods (P01, P04, P05, P10). -/
inductive BaileeKind where
  /-- A carrier. -/
  | carrier
  /-- Any other bailee (e.g. warehouse). -/
  | otherBailee
  deriving DecidableEq, Repr

/-- One stoppage situation. -/
structure Case where
  /-- The goods are in the possession of a carrier or other bailee (P01). -/
  goodsWithBailee : Bool := true
  /-- Kind of bailee (P01). -/
  bailee : BaileeKind := BaileeKind.carrier
  /-- The seller has discovered the buyer to be insolvent (P01). -/
  buyerInsolvent : Bool := false
  /-- The shipment is a carload, truckload, planeload or larger shipment of express or freight (P01). -/
  largeShipment : Bool := false
  /-- The buyer has repudiated (P01). -/
  buyerRepudiates : Bool := false
  /-- The buyer failed to make a payment due before delivery (P01). -/
  buyerFailedPaymentDueBeforeDelivery : Bool := false
  /-- For any other reason the seller has a right to withhold or reclaim the goods (P01). -/
  otherRightToWithholdOrReclaim : Bool := false
  /-- The buyer has received the goods (P03). -/
  buyerReceived : Bool := false
  /-- A bailee other than a carrier has acknowledged to the buyer that it holds the goods for the buyer (P04). -/
  nonCarrierBaileeAcknowledged : Bool := false
  /-- A carrier has acknowledged to the buyer by reshipment or as a warehouse (P05). -/
  carrierAcknowledgedByReshipmentOrWarehouse : Bool := false
  /-- A negotiable document of title covering the goods has been negotiated to the buyer (P06). -/
  negotiableDocNegotiatedToBuyer : Bool := false
  /-- The seller's notice was such as to enable the bailee, by reasonable diligence, to prevent delivery (P07). -/
  noticeTimelyEnough : Bool := false
  /-- A negotiable document of title has been issued for the goods (P09). -/
  negotiableDocIssued : Bool := false
  /-- Possession or control of that negotiable document has been surrendered to the bailee (P09). -/
  documentSurrendered : Bool := false
  /-- A carrier issued a nonnegotiable bill of lading (P10). -/
  nonnegotiableBillOfLading : Bool := false
  /-- The notification came from the consignor (P10). -/
  notifierIsConsignor : Bool := true
  deriving DecidableEq, Repr

/-- Helper: a ground for stopping exists (P01).
Plainest reading: the large-shipment limit attaches to the repudiation / failed payment / other-right grounds, not to insolvency. -/
def groundOk (c : Case) : Bool :=
  c.buyerInsolvent ||
    (c.largeShipment &&
      (c.buyerRepudiates || c.buyerFailedPaymentDueBeforeDelivery || c.otherRightToWithholdOrReclaim))

/-- Helper: the right to stop has ended (P03-P06). Acknowledgment by a non-carrier bailee
counts only for a non-carrier bailee; carrier acknowledgment only for a carrier. -/
def stopEnded (c : Case) : Bool :=
  c.buyerReceived ||
  (c.bailee == BaileeKind.otherBailee && c.nonCarrierBaileeAcknowledged) ||
  (c.bailee == BaileeKind.carrier && c.carrierAcknowledgedByReshipmentOrWarehouse) ||
  c.negotiableDocNegotiatedToBuyer

/- "(1) The seller may stop delivery of goods in the possession of a carrier or other bailee when he
discovers the buyer to be insolvent ... and may stop delivery of carload, truckload, planeload or larger
shipments of express or freight when the buyer repudiates or fails to make a payment due before delivery
or if for any other reason the seller has a right to withhold or reclaim the goods.
(2) As against such buyer the seller may stop delivery until (a) Receipt of the goods by the buyer; or
(b) Acknowledgment to the buyer by any bailee of the goods except a carrier ...; or (c) Such acknowledgment
to the buyer by a carrier by reshipment or as a warehouse; or (d) Negotiation to the buyer of any
negotiable document of title covering the goods." -/
/-- True if the seller has the right to stop delivery (P01-P06), ignoring whether notice was given. Does NOT cover the bailee's duty or liability for charges. -/
def sellerMayStop (c : Case) : Bool :=
  c.goodsWithBailee && groundOk c && !stopEnded c

/- "(3)(a) To stop delivery the seller must so notify as to enable the bailee by reasonable diligence to
prevent delivery of the goods. (b) After such notification the bailee must hold and deliver the goods
according to the directions of the seller ... (c) If a negotiable document of title has been issued for
goods the bailee is not obliged to obey a notification to stop until surrender of possession or control
of the document. (d) A carrier who has issued a nonnegotiable bill of lading is not obliged to obey a
notification to stop received from a person other than the consignor." -/
/-- True if the bailee is obliged to obey the seller's stop notification (P07-P10); false if no right to stop exists. Does NOT cover the seller's liability for charges. -/
def baileeMustObey (c : Case) : Bool :=
  sellerMayStop c && c.noticeTimelyEnough &&
  !(c.negotiableDocIssued && !c.documentSurrendered) &&
  !(c.bailee == BaileeKind.carrier && c.nonnegotiableBillOfLading && !c.notifierIsConsignor)

#guard sellerMayStop { buyerInsolvent := true } = true
#guard sellerMayStop {} = false
#guard sellerMayStop { largeShipment := true, buyerRepudiates := true } = true
#guard sellerMayStop { buyerRepudiates := true } = false
#guard sellerMayStop { buyerInsolvent := true, buyerReceived := true } = false
#guard sellerMayStop { buyerInsolvent := true, bailee := BaileeKind.otherBailee, nonCarrierBaileeAcknowledged := true } = false
#guard sellerMayStop { buyerInsolvent := true, nonCarrierBaileeAcknowledged := true } = true
#guard sellerMayStop { buyerInsolvent := true, negotiableDocNegotiatedToBuyer := true } = false
#guard baileeMustObey { buyerInsolvent := true, noticeTimelyEnough := true } = true
#guard baileeMustObey { buyerInsolvent := true } = false
#guard baileeMustObey { buyerInsolvent := true, noticeTimelyEnough := true, negotiableDocIssued := true } = false
#guard baileeMustObey { buyerInsolvent := true, noticeTimelyEnough := true, negotiableDocIssued := true, documentSurrendered := true } = true
#guard baileeMustObey { buyerInsolvent := true, noticeTimelyEnough := true, nonnegotiableBillOfLading := true, notifierIsConsignor := false } = false
#guard baileeMustObey { buyerInsolvent := true, noticeTimelyEnough := true, nonnegotiableBillOfLading := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- insolvent buyer, goods with carrier (P01): insolvency allows stoppage of any goods with a bailee
#guard (sellerMayStop {buyerInsolvent := true} == true)

-- insolvent, goods with warehouse (P01): carrier or other bailee
#guard (sellerMayStop {buyerInsolvent := true, bailee := BaileeKind.otherBailee} == true)

-- insolvent, goods not with bailee (P01): only goods in possession of a carrier or other bailee
#guard (sellerMayStop {buyerInsolvent := true, goodsWithBailee := false} == false)

-- repudiation, small shipment (P01): repudiation ground only for carload or larger shipments
#guard (sellerMayStop {buyerRepudiates := true} == false)

-- repudiation, large shipment (P01): carload or larger and buyer repudiates
#guard (sellerMayStop {buyerRepudiates := true, largeShipment := true} == true)

-- missed payment, large shipment (P01): fails to make payment due before delivery
#guard (sellerMayStop {buyerFailedPaymentDueBeforeDelivery := true, largeShipment := true} == true)

-- missed payment, small shipment (P01): not a carload or larger shipment, buyer not insolvent
#guard (sellerMayStop {buyerFailedPaymentDueBeforeDelivery := true} == false)

-- other right, large shipment (P01): any other reason seller may withhold or reclaim
#guard (sellerMayStop {otherRightToWithholdOrReclaim := true, largeShipment := true} == true)

-- large shipment, no ground (P01): no insolvency, default or other right
#guard (sellerMayStop {largeShipment := true} == false)

-- insolvent, buyer received goods (P01 P02 P03): right ends at receipt by buyer
#guard (sellerMayStop {buyerInsolvent := true, buyerReceived := true} == false)

-- insolvent, warehouse acknowledged (P01 P02 P04): acknowledgment by non-carrier bailee ends right
#guard (sellerMayStop {buyerInsolvent := true, bailee := BaileeKind.otherBailee, nonCarrierBaileeAcknowledged := true} == false)

-- insolvent, carrier reshipment acknowledgment (P01 P02 P05): carrier acknowledgment by reshipment or as warehouse ends right
#guard (sellerMayStop {buyerInsolvent := true, carrierAcknowledgedByReshipmentOrWarehouse := true} == false)

-- insolvent, document negotiated (P01 P02 P06): negotiation of negotiable document to buyer ends right
#guard (sellerMayStop {buyerInsolvent := true, negotiableDocNegotiatedToBuyer := true} == false)

-- obey: timely notice (P01 P07 P08): after such notification bailee must hold goods per seller
#guard (baileeMustObey {buyerInsolvent := true, noticeTimelyEnough := true} == true)

-- obey: notice too late (P07): notice must enable bailee to prevent delivery
#guard (baileeMustObey {buyerInsolvent := true, noticeTimelyEnough := false} == false)

-- obey: no right to stop (P01 P07): no right to stop exists
#guard (baileeMustObey {noticeTimelyEnough := true} == false)

-- obey: buyer received (P03 P07): right ended
#guard (baileeMustObey {buyerInsolvent := true, buyerReceived := true, noticeTimelyEnough := true} == false)

-- obey: negotiable doc not surrendered (P09): not obliged until surrender of document
#guard (baileeMustObey {buyerInsolvent := true, noticeTimelyEnough := true, negotiableDocIssued := true, documentSurrendered := false} == false)

-- obey: negotiable doc surrendered (P09): document surrendered
#guard (baileeMustObey {buyerInsolvent := true, noticeTimelyEnough := true, negotiableDocIssued := true, documentSurrendered := true} == true)

-- obey: nonnegotiable bill, notice from non-consignor (P10): carrier not obliged to obey non-consignor
#guard (baileeMustObey {buyerInsolvent := true, noticeTimelyEnough := true, nonnegotiableBillOfLading := true, notifierIsConsignor := false} == false)

-- obey: nonnegotiable bill, notice from consignor (P10): consignor's notice must be obeyed
#guard (baileeMustObey {buyerInsolvent := true, noticeTimelyEnough := true, nonnegotiableBillOfLading := true, notifierIsConsignor := true} == true)

-- obey: large shipment repudiation, timely (P01 P07): right exists and notice timely
#guard (baileeMustObey {buyerRepudiates := true, largeShipment := true, noticeTimelyEnough := true} == true)

end CaliforniaLaw.COM.S2705
