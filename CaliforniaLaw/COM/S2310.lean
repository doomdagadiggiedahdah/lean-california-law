/-!
# Commercial Code § 2310

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 35 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** Unless otherwise agreed:
(a) Payment is due at the time and place at which the buyer is to receive the goods even though the place of shipment is the place of delivery; and

**P02** (b) If the seller is authorized to send the goods he may ship them under reservation, and may tender the documents of title, but the buyer may inspect the goods after their arrival before payment is due unless such inspection is inconsistent with the terms of the contract (Section 2513); and

**P03** (c) If delivery is authorized and made by way of documents of title otherwise than by subdivision (b) then payment is due regardless of where the goods are to be received (i) at the time and place at which the buyer is to receive delivery of the tangible documents or (ii) at the time the buyer is to receive delivery of the electronic
documents and at the seller’s place of business or if none, the seller’s residence; and

**P04** (d) Where the seller is required or authorized to ship the goods on credit the credit period runs from the time of shipment but postdating the invoice or delaying its dispatch will correspondingly delay the starting of the credit period.
-/

/-!
## Choices made where the text is open

- Does the buyer's inspection right in (b) delay payment under (c) (delivery by documents)? (c) says payment is due "regardless of where the goods are to be received", so I apply inspection only to goods modes (`goodsReceived`, `shippedUnderReservation`), not to document modes.
- Under (b), shipment under reservation does not itself state the payment time. I use the goods receipt day, as in (a).
- (d) credit period: the text says postdating or delayed dispatch delays the start "correspondingly". I follow the header and start from the latest of shipment, invoice date and dispatch day.
- A credit sale (d) ignores any inspection delay; it uses only the credit start plus the credit period.
- "Unless otherwise agreed" is split by the header into time and place. For the credit period in (d), I treat an agreement on time as removing the rule.
- The header has no field for goods "authorized" to ship on credit separate from "required"; both are the single flag `shippedOnCredit`.
- Credit sale where the invoice is both postdated and its dispatch delayed: the section does not say how the two delays combine (latest, sum, etc.). Left out.
- Whether the buyer's inspection right in (b) delays payment when delivery is by documents of title under (c). Left out.
- Exact due day when inspection ends after receipt (the section says payment is not due before inspection, but does not say whether it is the day the inspection ends or later); only one test follows the header's stated convention.
- Inspection ending before the goods arrive or no inspection day given while the right exists. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says postdating the invoice or delaying its dispatch 'correspondingly' delays the start of the credit period. The code takes the latest of shipment day, invoice date and dispatch day. When the invoice is both postdated and dispatched late, the delays could instead be added together. The text does not say which.
- mayInspectBeforePayment is cut off whenever the parties agreed otherwise about the time of payment. 'Unless otherwise agreed' could also be read to remove the inspection right only when the agreement actually deals with inspection. Treating an agreement on payment time as displacing the right to inspect before payment is a defensible reading.
- Inspection after arrival is not applied to document deliveries under P03(c). This matches P03's rule that payment is due on receipt of the documents 'regardless of where the goods are to be received'.
- Payment place for credit sales is not separately modelled. P04 deals only with the credit period.
-/

namespace CaliforniaLaw.COM.S2310

/-- How the goods are delivered to the buyer (P01-P03). -/
inductive DeliveryMode where
  /-- P01(a): the buyer receives the goods themselves, at a time and place (including where the place of shipment is the place of delivery). -/
  | goodsReceived
  /-- P02(b): the seller ships the goods under reservation and tenders documents of title. -/
  | shippedUnderReservation
  /-- P03(c)(i): delivery by tangible documents of title, other than under (b). -/
  | tangibleDocuments
  /-- P03(c)(ii): delivery by electronic documents of title, other than under (b). -/
  | electronicDocuments
  deriving DecidableEq, Repr

/-- Where payment is due (P01, P03). -/
inductive PaymentPlace where
  /-- Where the buyer is to receive the goods (P01(a)); also used for (b) shipment under reservation. -/
  | whereBuyerReceivesGoods
  /-- Where the buyer is to receive the tangible documents (P03(c)(i)). -/
  | whereBuyerReceivesTangibleDocuments
  /-- The seller's place of business (P03(c)(ii)). -/
  | sellerPlaceOfBusiness
  /-- The seller's residence, because the seller has no place of business (P03(c)(ii)). -/
  | sellerResidence
  deriving DecidableEq, Repr

/-- Facts about when and where payment for goods is due. Days are a running day count. -/
structure Case where
  /-- P01: the parties agreed otherwise about the TIME of payment (only the time; place is separate). -/
  agreedOtherTime : Bool := false
  /-- P01: the parties agreed otherwise about the PLACE of payment (only the place; time is separate). -/
  agreedOtherPlace : Bool := false
  /-- P01-P03: how delivery is made. -/
  mode : DeliveryMode := DeliveryMode.goodsReceived
  /-- P01(a): day on which the buyer is to receive (or, for shipped goods, receives on arrival) the goods. -/
  goodsReceiptDay : Nat := 0
  /-- P03(c)(i): day on which the buyer is to receive the tangible documents of title. -/
  tangibleDocsReceiptDay : Nat := 0
  /-- P03(c)(ii): day on which the buyer is to receive the electronic documents of title. -/
  electronicDocsReceiptDay : Nat := 0
  /-- P03(c)(ii): the seller has a place of business (false means use the seller's residence). -/
  sellerHasPlaceOfBusiness : Bool := true
  /-- P02(b): the seller is authorized to send the goods (the buyer's right to inspect after arrival rests on this, whether or not the goods were shipped under reservation). -/
  sellerAuthorizedToSend : Bool := false
  /-- P02(b): the buyer's inspection of the goods before payment is inconsistent with the contract terms (Section 2513). -/
  inspectionInconsistentWithContract : Bool := false
  /-- P02(b): day on which the buyer's inspection after arrival is completed, if the buyer inspects; none if no inspection. -/
  inspectionEndDay : Option Nat := none
  /-- P04(d): the seller is required or authorized to ship the goods on credit. -/
  shippedOnCredit : Bool := false
  /-- P04(d): day of shipment. -/
  shipmentDay : Nat := 0
  /-- P04(d): length of the credit period in days. -/
  creditPeriodDays : Nat := 0
  /-- P04(d): day printed on the invoice (equals shipmentDay unless postdated). -/
  invoiceDateDay : Nat := 0
  /-- P04(d): day on which the invoice was dispatched (equals the shipment day unless dispatch was delayed). -/
  invoiceDispatchDay : Nat := 0
  deriving DecidableEq, Repr

-- Helper. P04(d): "the credit period runs from the time of shipment but postdating the
-- invoice or delaying its dispatch will correspondingly delay the starting of the credit
-- period." Following the header, the period starts at the latest of the three days.
def creditStartDay (c : Case) : Nat :=
  max c.shipmentDay (max c.invoiceDateDay c.invoiceDispatchDay)

-- Helper. The day the buyer is to receive the goods or documents, by delivery mode:
-- P01(a) "Payment is due at the time ... at which the buyer is to receive the goods";
-- P03(c) "(i) at the time ... the buyer is to receive delivery of the tangible documents or
-- (ii) at the time the buyer is to receive delivery of the electronic documents".
-- Under (b) (shipped under reservation) I use the goods receipt day.
def receiptDay (c : Case) : Nat :=
  match c.mode with
  | DeliveryMode.goodsReceived => c.goodsReceiptDay
  | DeliveryMode.shippedUnderReservation => c.goodsReceiptDay
  | DeliveryMode.tangibleDocuments => c.tangibleDocsReceiptDay
  | DeliveryMode.electronicDocuments => c.electronicDocsReceiptDay

-- Helper. Inspection after arrival (P02(b)) is applied only to the goods modes, because (c)
-- says payment is due on receipt of the documents "regardless of where the goods are to be
-- received". This is a reading; see the open points above.
def inspectionModeApplies (c : Case) : Bool :=
  match c.mode with
  | DeliveryMode.goodsReceived => true
  | DeliveryMode.shippedUnderReservation => true
  | DeliveryMode.tangibleDocuments => false
  | DeliveryMode.electronicDocuments => false

-- Helper for the inspection right. P02(b): "the buyer may inspect the goods after their
-- arrival before payment is due unless such inspection is inconsistent with the terms of
-- the contract (Section 2513)". The whole section opens "Unless otherwise agreed", so an
-- agreement on time removes it (as the header says).

/-- Whether the buyer may inspect the goods after arrival before payment is due (P02(b)): true if the seller is authorized to send the goods and inspection is not inconsistent with the contract. Not available when the parties agreed otherwise on time. -/
def mayInspectBeforePayment (c : Case) : Bool :=
  !c.agreedOtherTime && c.sellerAuthorizedToSend && !c.inspectionInconsistentWithContract

-- P01(a) "Unless otherwise agreed: Payment is due at the time ... at which the buyer is to
-- receive the goods"; P02(b) inspection before payment is due; P03(c) documents;
-- P04(d) "Where the seller is required or authorized to ship the goods on credit the credit
-- period runs from the time of shipment ..."
-- Order: agreement on time -> none; credit -> credit start + period; otherwise receipt day,
-- pushed to the end of inspection if inspection is allowed and happens.
/-- Day on which payment is due (P01-P04). Credit sale: the credit period runs from the LATEST of shipment day, invoice date day and invoice dispatch day (our convention for how postdating and delayed dispatch combine), so due day = that start + creditPeriodDays. Otherwise, the day the buyer is to receive the goods or the documents (for goods shipped under reservation or where inspection is allowed, not before inspectionEndDay if any). `none` if the parties agreed otherwise on time (the section then does not decide). Does NOT cover place. -/
def paymentDueDay (c : Case) : Option Nat :=
  if c.agreedOtherTime then none
  else if c.shippedOnCredit then some (creditStartDay c + c.creditPeriodDays)
  else if mayInspectBeforePayment c && inspectionModeApplies c then
    match c.inspectionEndDay with
    | some e => some (max (receiptDay c) e)
    | none => some (receiptDay c)
  else some (receiptDay c)

-- P01(a) "Payment is due at the time and place at which the buyer is to receive the goods";
-- P03(c)(i) "at the time and place at which the buyer is to receive delivery of the tangible
-- documents or (ii) ... at the seller's place of business or if none, the seller's residence".
/-- Place at which payment is due (P01, P03). `none` if the parties agreed otherwise on place. Does NOT cover time. -/
def paymentPlace (c : Case) : Option PaymentPlace :=
  if c.agreedOtherPlace then none
  else
    match c.mode with
    | DeliveryMode.goodsReceived => some PaymentPlace.whereBuyerReceivesGoods
    | DeliveryMode.shippedUnderReservation => some PaymentPlace.whereBuyerReceivesGoods
    | DeliveryMode.tangibleDocuments => some PaymentPlace.whereBuyerReceivesTangibleDocuments
    | DeliveryMode.electronicDocuments =>
        if c.sellerHasPlaceOfBusiness then some PaymentPlace.sellerPlaceOfBusiness
        else some PaymentPlace.sellerResidence

#guard paymentDueDay ({ goodsReceiptDay := 5 } : Case) == some 5
#guard paymentDueDay ({ goodsReceiptDay := 5, agreedOtherTime := true } : Case) == none
#guard paymentDueDay ({ mode := DeliveryMode.tangibleDocuments, tangibleDocsReceiptDay := 7, goodsReceiptDay := 2 } : Case) == some 7
#guard paymentDueDay ({ mode := DeliveryMode.electronicDocuments, electronicDocsReceiptDay := 9, goodsReceiptDay := 2 } : Case) == some 9
#guard paymentDueDay ({ goodsReceiptDay := 5, sellerAuthorizedToSend := true, inspectionEndDay := some 8 } : Case) == some 8
#guard paymentDueDay ({ goodsReceiptDay := 5, sellerAuthorizedToSend := true, inspectionEndDay := some 5 } : Case) == some 5
#guard paymentDueDay ({ goodsReceiptDay := 5, sellerAuthorizedToSend := true, inspectionEndDay := some 3 } : Case) == some 5
#guard paymentDueDay ({ goodsReceiptDay := 5, sellerAuthorizedToSend := true, inspectionInconsistentWithContract := true, inspectionEndDay := some 8 } : Case) == some 5
#guard paymentDueDay ({ goodsReceiptDay := 5, sellerAuthorizedToSend := false, inspectionEndDay := some 8 } : Case) == some 5
#guard paymentDueDay ({ shippedOnCredit := true, shipmentDay := 10, invoiceDateDay := 10, invoiceDispatchDay := 10, creditPeriodDays := 30 } : Case) == some 40
#guard paymentDueDay ({ shippedOnCredit := true, shipmentDay := 10, invoiceDateDay := 12, invoiceDispatchDay := 11, creditPeriodDays := 30 } : Case) == some 42
#guard paymentDueDay ({ shippedOnCredit := true, shipmentDay := 10, invoiceDateDay := 10, invoiceDispatchDay := 15, creditPeriodDays := 0 } : Case) == some 15
#guard mayInspectBeforePayment ({ sellerAuthorizedToSend := true } : Case) == true
#guard mayInspectBeforePayment ({ sellerAuthorizedToSend := true, inspectionInconsistentWithContract := true } : Case) == false
#guard mayInspectBeforePayment ({ sellerAuthorizedToSend := true, agreedOtherTime := true } : Case) == false
#guard mayInspectBeforePayment ({} : Case) == false
#guard paymentPlace ({} : Case) == some PaymentPlace.whereBuyerReceivesGoods
#guard paymentPlace ({ agreedOtherPlace := true } : Case) == none
#guard paymentPlace ({ mode := DeliveryMode.tangibleDocuments } : Case) == some PaymentPlace.whereBuyerReceivesTangibleDocuments
#guard paymentPlace ({ mode := DeliveryMode.electronicDocuments } : Case) == some PaymentPlace.sellerPlaceOfBusiness
#guard paymentPlace ({ mode := DeliveryMode.electronicDocuments, sellerHasPlaceOfBusiness := false } : Case) == some PaymentPlace.sellerResidence
#guard paymentPlace ({ mode := DeliveryMode.shippedUnderReservation } : Case) == some PaymentPlace.whereBuyerReceivesGoods
#guard paymentPlace ({ agreedOtherTime := true } : Case) == some PaymentPlace.whereBuyerReceivesGoods

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- goods received day 10 (P01): payment due at the time the buyer is to receive the goods
#guard (paymentDueDay {goodsReceiptDay := 10} == some 10)

-- goods received place (P01): payment due at the place the buyer is to receive the goods
#guard (decide (paymentPlace {goodsReceiptDay := 10} = some PaymentPlace.whereBuyerReceivesGoods))

-- agreed otherwise on time (P01): unless otherwise agreed
#guard (paymentDueDay {agreedOtherTime := true, goodsReceiptDay := 10} == (none : Option Nat))

-- agreed on time only, place still default (P01): agreement covered only time
#guard (decide (paymentPlace {agreedOtherTime := true, goodsReceiptDay := 10} = some PaymentPlace.whereBuyerReceivesGoods))

-- agreed otherwise on place (P01): unless otherwise agreed
#guard (decide (paymentPlace {agreedOtherPlace := true} = (none : Option PaymentPlace)))

-- agreed on place only, time still default (P01): agreement covered only place
#guard (paymentDueDay {agreedOtherPlace := true, goodsReceiptDay := 10} == some 10)

-- tangible documents day (P03): due at time buyer is to receive the tangible documents, regardless of where goods are received
#guard (paymentDueDay {mode := DeliveryMode.tangibleDocuments, tangibleDocsReceiptDay := 15, goodsReceiptDay := 20} == some 15)

-- tangible documents place (P03): (c)(i) place where buyer receives tangible documents
#guard (decide (paymentPlace {mode := DeliveryMode.tangibleDocuments, tangibleDocsReceiptDay := 15} = some PaymentPlace.whereBuyerReceivesTangibleDocuments))

-- tangible documents, seller has no place of business (P03): seller's residence rule is only for electronic documents
#guard (decide (paymentPlace {mode := DeliveryMode.tangibleDocuments, sellerHasPlaceOfBusiness := false} = some PaymentPlace.whereBuyerReceivesTangibleDocuments))

-- electronic documents day (P03): due at time buyer is to receive electronic documents
#guard (paymentDueDay {mode := DeliveryMode.electronicDocuments, electronicDocsReceiptDay := 7, goodsReceiptDay := 20} == some 7)

-- electronic documents place of business (P03): (c)(ii) seller's place of business
#guard (decide (paymentPlace {mode := DeliveryMode.electronicDocuments, electronicDocsReceiptDay := 7} = some PaymentPlace.sellerPlaceOfBusiness))

-- electronic documents, no place of business (P03): if none, the seller's residence
#guard (decide (paymentPlace {mode := DeliveryMode.electronicDocuments, sellerHasPlaceOfBusiness := false} = some PaymentPlace.sellerResidence))

-- credit sale from shipment (P04): credit period runs from shipment: 5 + 30
#guard (paymentDueDay {shippedOnCredit := true, shipmentDay := 5, invoiceDateDay := 5, invoiceDispatchDay := 5, creditPeriodDays := 30} == some 35)

-- credit sale postdated invoice (P04): postdating by 3 days correspondingly delays the start: 8 + 30
#guard (paymentDueDay {shippedOnCredit := true, shipmentDay := 5, invoiceDateDay := 8, invoiceDispatchDay := 5, creditPeriodDays := 30} == some 38)

-- credit sale delayed dispatch (P04): delayed dispatch by 4 days delays start: 9 + 30
#guard (paymentDueDay {shippedOnCredit := true, shipmentDay := 5, invoiceDateDay := 5, invoiceDispatchDay := 9, creditPeriodDays := 30} == some 39)

-- credit sale, documents mode ignored for time (P03 P04): on credit, period runs from shipment: 5 + 10
#guard (paymentDueDay {shippedOnCredit := true, mode := DeliveryMode.tangibleDocuments, tangibleDocsReceiptDay := 50, shipmentDay := 5, invoiceDateDay := 5, invoiceDispatchDay := 5, creditPeriodDays := 10} == some 15)

-- credit sale but agreed otherwise on time (P01 P04): unless otherwise agreed governs all subdivisions
#guard (paymentDueDay {agreedOtherTime := true, shippedOnCredit := true, shipmentDay := 5, invoiceDateDay := 5, invoiceDispatchDay := 5, creditPeriodDays := 30} == (none : Option Nat))

-- inspection after arrival delays payment (P02): buyer may inspect after arrival before payment is due
#guard (paymentDueDay {mode := DeliveryMode.shippedUnderReservation, sellerAuthorizedToSend := true, goodsReceiptDay := 10, inspectionEndDay := some 13} == some 13)

-- inspection inconsistent with contract (P02): no inspection right when inconsistent with contract terms
#guard (paymentDueDay {mode := DeliveryMode.shippedUnderReservation, sellerAuthorizedToSend := true, inspectionInconsistentWithContract := true, goodsReceiptDay := 10, inspectionEndDay := some 13} == some 10)

-- may inspect (P02): seller authorized to send, inspection consistent
#guard (mayInspectBeforePayment {mode := DeliveryMode.shippedUnderReservation, sellerAuthorizedToSend := true} == true)

-- may not inspect: not authorized to send (P02): right arises only when seller is authorized to send
#guard (mayInspectBeforePayment {sellerAuthorizedToSend := false} == false)

-- may not inspect: inconsistent (P02): unless inspection is inconsistent with the contract
#guard (mayInspectBeforePayment {sellerAuthorizedToSend := true, inspectionInconsistentWithContract := true} == false)

-- may not inspect: agreed otherwise on time (P01 P02): unless otherwise agreed
#guard (mayInspectBeforePayment {agreedOtherTime := true, sellerAuthorizedToSend := true} == false)

-- shipped under reservation place (P01 P02): (a) place buyer receives goods even though place of shipment is place of delivery
#guard (decide (paymentPlace {mode := DeliveryMode.shippedUnderReservation, sellerAuthorizedToSend := true} = some PaymentPlace.whereBuyerReceivesGoods))

end CaliforniaLaw.COM.S2310
