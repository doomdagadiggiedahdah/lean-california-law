/-!
# Commercial Code § 2503

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 38 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (1) Tender of delivery requires that the seller put and hold conforming goods at the buyer’s disposition and give the buyer any notification reasonably necessary to enable him to take delivery.

**P02** The manner, time and place for tender are determined by the agreement and this division, and in particular

**P03** (a) Tender must be at a reasonable hour, and if it is of goods they must be kept available for the period reasonably necessary to enable the buyer to take possession; but

**P04** (b) Unless otherwise agreed, the buyer must furnish facilities reasonably suited to the receipt of the goods.

**P05** (2) Where the case is within the next section respecting shipment tender requires that the seller comply with its provisions.

**P06** (3) Where the seller is required to deliver at a particular destination tender requires that he comply with subdivision (1) and also in any appropriate case tender documents as described in subdivisions (4) and (5) of this section.

**P07** (4) Where goods are in the possession of a bailee and are to be delivered without being moved

**P08** (a) Tender requires that the seller either tender a negotiable document of title covering such goods or procure acknowledgment by the
bailee of the buyer’s right to possession of the goods; but

**P09** (b) Tender to the buyer of a nonnegotiable document of title or of a record directing the bailee to deliver is sufficient tender unless the buyer seasonably objects, and except as otherwise provided in Division 9 (commencing with Section 9101), receipt by the bailee of notification of the buyer’s rights fixes those rights as against the bailee and all third persons; but risk of loss of the goods and of any failure by the bailee to honor the nonnegotiable document of title or to obey the direction remains on the seller until the buyer has had a reasonable time to present the document or direction, and a refusal by the bailee to honor the document or to obey the direction defeats the tender.

**P10** (5) Where the contract requires the seller to deliver documents

**P11** (a) He must tender all such documents in correct form, except as provided in this division with respect to bills of lading in a set (subdivision (2) of Section 2323); and

**P12** (b) Tender through customary banking channels is sufficient and dishonor of a draft accompanying or associated with the documents constitutes nonacceptance or rejection.
-/

/-!
## Choices made where the text is open

- Do the subdivision (1) conditions (goods put and held, notification, reasonable hour, facilities) also apply to shipment and bailee tenders? I applied them only to ordinary and destination tenders, because (2) and (4) set their own requirements and (3) alone says "comply with subdivision (1)".
- Do the agreed time/place/manner (P02) matter for shipment and bailee tenders? I only checked them for ordinary and destination tenders.
- If a bailee has acknowledged the buyer's right, does the bailee's later refusal to honor a nonnegotiable document still defeat tender? I let the acknowledgment carry the tender, and applied refusal only to the nonnegotiable-document path.
- P12 (tender through banking channels; dishonor of an accompanying draft) has no fact in the header. Is a field needed for it?
- The "bills of lading in a set" exception in (5)(a) is folded into the header's documentsInCorrectForm.
- Whether the buyer's failure to furnish facilities (P04) makes the seller's tender insufficient, or is only a buyer duty that does not affect tender.
- Whether in a shipment case (P05) the P01/P03 requirements also apply, or compliance with the shipment section alone suffices.
- Whether in a bailee case (P07-P09) the P01 "put and hold at buyer's disposition" requirement applies in addition to the document/acknowledgment.
- Whether a bailee's refusal to honor defeats a tender made by negotiable document or acknowledgment (P09 speaks only of the nonnegotiable document or direction).
-/

/-!
## Points a checker marked as unclear or missing

- For bailee cases (P07–P09) and shipment cases (P05), the code does not also require the P01/P03 base conditions. P05 and P08 state their own requirements, and for goods held by a bailee the document or acknowledgment is how they are placed at the buyer's disposition. P06 expressly adds (1) only for destination cases. Fair reading.
- tenderedAppropriateDocuments defaults to false, so a destination tender where no documents are 'appropriate' fails unless the user sets the flag to true. P06 says documents are required only 'in any appropriate case'. The field doc ('tendered any documents appropriate') can be read as vacuously true, so this is treated as an input convention.
- For shipment (P05) and bailee (P07-P09) cases the code does not apply the P01/P03 requirements (reasonable hour, kept available, notification). It treats those subdivisions as self-contained. That is a defensible reading of 'tender requires that the seller comply with its provisions' and of the specific bailee rules.
- For destination cases, tenderedAppropriateDocuments must be true. That is only right if the flag is read as vacuously true when no documents are appropriate ('in any appropriate case'). The field doc supports that reading.
- The P11 exception for bills of lading in a set (Section 2323(2)) is folded into documentsInCorrectForm.
- P09 risk of loss, the effect of Division 9, and P12 banking-channel tender and draft dishonor (nonacceptance or rejection) are not modelled. The code says so for risk of loss.
-/

namespace CaliforniaLaw.COM.S2503

/-- Kind of delivery arrangement (P05-P07). -/
inductive Arrangement where
  /-- Ordinary delivery (P01). -/
  | ordinary
  /-- Case within the next section on shipment (P05). -/
  | shipment
  /-- Seller must deliver at a particular destination (P06). -/
  | destination
  /-- Goods are with a bailee and are to be delivered without being moved (P07). -/
  | bailee
  deriving DecidableEq, Repr

/-- Kind of document used to tender goods held by a bailee (P08-P09). -/
inductive BaileeDoc where
  | none
  | negotiableDocumentOfTitle
  | nonnegotiableDocumentOrDirection
  deriving DecidableEq, Repr

/-- Facts about a seller's attempted tender of delivery. -/
structure Case where
  /-- Which arrangement applies. -/
  arrangement : Arrangement := Arrangement.ordinary
  /-- P01: seller put conforming goods at the buyer's disposition and holds them there. -/
  putAndHeldConformingGoods : Bool := false
  /-- P01: seller gave any notification reasonably necessary for the buyer to take delivery (true also if none was needed). -/
  gaveNecessaryNotification : Bool := false
  /-- P02: the tender was made at the time and place (and in the manner) the agreement sets, or the agreement sets none (true in that case). A tender on the wrong day or at the wrong place makes this false. -/
  matchesAgreedTimePlaceManner : Bool := true
  /-- P03: tender was at a reasonable hour. -/
  atReasonableHour : Bool := false
  /-- P03: goods were kept available for the period reasonably necessary for the buyer to take possession. -/
  keptAvailableReasonableTime : Bool := false
  /-- P04: buyer furnished facilities reasonably suited to receiving the goods (true also if the agreement otherwise provides). -/
  buyerFurnishedFacilities : Bool := true
  /-- P05: seller complied with the shipment section's provisions (one yes/no, determined under that section). -/
  compliedWithShipmentSection : Bool := false
  /-- P06: where destination delivery is required, seller tendered any documents appropriate in the case. -/
  tenderedAppropriateDocuments : Bool := false
  /-- P08-P09: the document or acknowledgment used for goods with a bailee. -/
  baileeDoc : BaileeDoc := BaileeDoc.none
  /-- P08: seller procured the bailee's acknowledgment of the buyer's right to possession. -/
  baileeAcknowledgedBuyerRight : Bool := false
  /-- P09: buyer seasonably objected to a nonnegotiable document or direction. -/
  buyerSeasonablyObjected : Bool := false
  /-- P09: bailee refused to honor the document or obey the direction. -/
  baileeRefused : Bool := false
  /-- P10: the contract requires the seller to deliver documents. -/
  contractRequiresDocuments : Bool := false
  /-- P11: seller tendered all required documents in correct form (excluding bill-of-lading sets as provided in Section 2323(2)). -/
  documentsInCorrectForm : Bool := false
  deriving DecidableEq, Repr

/- "(1) Tender of delivery requires that the seller put and hold conforming goods at the
   buyer's disposition and give the buyer any notification reasonably necessary to enable him
   to take delivery. ... (a) Tender must be at a reasonable hour, and if it is of goods they
   must be kept available for the period reasonably necessary to enable the buyer to take
   possession". The buyer's duty to furnish facilities (P04) is the buyer's, not a seller
   requirement, so it is not tested. -/
def ordinaryOk (c : Case) : Bool :=
  c.putAndHeldConformingGoods && c.gaveNecessaryNotification &&
  c.atReasonableHour && c.keptAvailableReasonableTime

/- "(4) Where goods are in the possession of a bailee and are to be delivered without being
   moved (a) Tender requires that the seller either tender a negotiable document of title ...
   or procure acknowledgment by the bailee of the buyer's right to possession of the goods;
   but (b) Tender to the buyer of a nonnegotiable document of title or of a record directing the
   bailee to deliver is sufficient tender unless the buyer seasonably objects ... and a refusal
   by the bailee to honor the document or to obey the direction defeats the tender." -/
def baileeOk (c : Case) : Bool :=
  c.baileeDoc == BaileeDoc.negotiableDocumentOfTitle ||
  c.baileeAcknowledgedBuyerRight ||
  (c.baileeDoc == BaileeDoc.nonnegotiableDocumentOrDirection &&
   !c.buyerSeasonablyObjected && !c.baileeRefused)

/-- Whether the seller's tender of delivery is sufficient under P01-P12. Does NOT cover risk of loss, remedies, or breach. -/
/- "(2) Where the case is within the next section respecting shipment tender requires that the
   seller comply with its provisions. (3) Where the seller is required to deliver at a
   particular destination tender requires that he comply with subdivision (1) and also in any
   appropriate case tender documents ... (5) Where the contract requires the seller to deliver
   documents (a) He must tender all such documents in correct form ..."
   "The manner, time and place for tender are determined by the agreement and this division."
   Reading: shipment and bailee cases are decided by their own subdivisions, not by (1). -/
def tenderSufficient (c : Case) : Bool :=
  let arrangementOk :=
    match c.arrangement with
    | Arrangement.ordinary => ordinaryOk c
    | Arrangement.shipment => c.compliedWithShipmentSection
    | Arrangement.destination => ordinaryOk c && c.tenderedAppropriateDocuments
    | Arrangement.bailee => baileeOk c
  let documentsOk := !c.contractRequiresDocuments || c.documentsInCorrectForm
  c.matchesAgreedTimePlaceManner && arrangementOk && documentsOk

/-- Test helper: a good ordinary tender. -/
def okOrdinary : Case :=
  { putAndHeldConformingGoods := true, gaveNecessaryNotification := true,
    atReasonableHour := true, keptAvailableReasonableTime := true }

#guard tenderSufficient okOrdinary == true
#guard tenderSufficient { okOrdinary with buyerFurnishedFacilities := false } == true
#guard tenderSufficient { okOrdinary with putAndHeldConformingGoods := false } == false
#guard tenderSufficient { okOrdinary with gaveNecessaryNotification := false } == false
#guard tenderSufficient { okOrdinary with atReasonableHour := false } == false
#guard tenderSufficient { okOrdinary with keptAvailableReasonableTime := false } == false
#guard tenderSufficient { okOrdinary with matchesAgreedTimePlaceManner := false } == false
#guard tenderSufficient { arrangement := Arrangement.shipment, compliedWithShipmentSection := true } == true
#guard tenderSufficient { arrangement := Arrangement.shipment, compliedWithShipmentSection := false } == false
#guard tenderSufficient { okOrdinary with arrangement := Arrangement.destination, tenderedAppropriateDocuments := true } == true
#guard tenderSufficient { okOrdinary with arrangement := Arrangement.destination, tenderedAppropriateDocuments := false } == false
#guard tenderSufficient { arrangement := Arrangement.bailee, baileeDoc := BaileeDoc.negotiableDocumentOfTitle } == true
#guard tenderSufficient { arrangement := Arrangement.bailee, baileeDoc := BaileeDoc.none, baileeAcknowledgedBuyerRight := true } == true
#guard tenderSufficient { arrangement := Arrangement.bailee, baileeDoc := BaileeDoc.nonnegotiableDocumentOrDirection } == true
#guard tenderSufficient { arrangement := Arrangement.bailee, baileeDoc := BaileeDoc.nonnegotiableDocumentOrDirection, buyerSeasonablyObjected := true } == false
#guard tenderSufficient { arrangement := Arrangement.bailee, baileeDoc := BaileeDoc.nonnegotiableDocumentOrDirection, baileeRefused := true } == false
#guard tenderSufficient { arrangement := Arrangement.bailee, baileeDoc := BaileeDoc.none } == false
#guard tenderSufficient { okOrdinary with contractRequiresDocuments := true, documentsInCorrectForm := true } == true
#guard tenderSufficient { okOrdinary with contractRequiresDocuments := true, documentsInCorrectForm := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary tender, all P01 and P03 met (P01 P02 P03): goods put and held, notice given, reasonable hour, kept available
#guard (tenderSufficient {putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true} == true)

-- goods not put at buyer's disposition (P01): P01 requires seller to put and hold conforming goods
#guard (tenderSufficient {putAndHeldConformingGoods := false, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true} == false)

-- no necessary notification (P01): P01 requires notification reasonably necessary
#guard (tenderSufficient {putAndHeldConformingGoods := true, gaveNecessaryNotification := false, atReasonableHour := true, keptAvailableReasonableTime := true} == false)

-- wrong agreed time or place (P02): manner, time and place determined by the agreement
#guard (tenderSufficient {putAndHeldConformingGoods := true, gaveNecessaryNotification := true, matchesAgreedTimePlaceManner := false, atReasonableHour := true, keptAvailableReasonableTime := true} == false)

-- unreasonable hour (P03): tender must be at a reasonable hour
#guard (tenderSufficient {putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := false, keptAvailableReasonableTime := true} == false)

-- goods not kept available long enough (P03): goods must be kept available for the period reasonably necessary
#guard (tenderSufficient {putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := false} == false)

-- shipment case, complied with shipment section (P01 P03 P05): everything met including shipment section
#guard (tenderSufficient {arrangement := Arrangement.shipment, putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, compliedWithShipmentSection := true} == true)

-- shipment case, did not comply with shipment section (P05): tender requires compliance with next section
#guard (tenderSufficient {arrangement := Arrangement.shipment, putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, compliedWithShipmentSection := false} == false)

-- destination, P01 met and documents tendered (P06): complies with subdivision (1) and tenders appropriate documents
#guard (tenderSufficient {arrangement := Arrangement.destination, putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, tenderedAppropriateDocuments := true} == true)

-- destination, appropriate documents not tendered (P06): must also tender documents in appropriate case
#guard (tenderSufficient {arrangement := Arrangement.destination, putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, tenderedAppropriateDocuments := false} == false)

-- destination, documents tendered but P01 not met (P06 P01): destination tender requires compliance with subdivision (1)
#guard (tenderSufficient {arrangement := Arrangement.destination, putAndHeldConformingGoods := false, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, tenderedAppropriateDocuments := true} == false)

-- bailee, negotiable document tendered (P07 P08): negotiable document of title satisfies P08
#guard (tenderSufficient {arrangement := Arrangement.bailee, putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, baileeDoc := BaileeDoc.negotiableDocumentOfTitle} == true)

-- bailee, bailee acknowledgment procured (P08): acknowledgment by bailee satisfies P08
#guard (tenderSufficient {arrangement := Arrangement.bailee, putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, baileeAcknowledgedBuyerRight := true} == true)

-- bailee, no document and no acknowledgment (P08): neither alternative of P08 or P09
#guard (tenderSufficient {arrangement := Arrangement.bailee, putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true} == false)

-- bailee, nonnegotiable doc, no objection, honored (P09): sufficient unless buyer seasonably objects
#guard (tenderSufficient {arrangement := Arrangement.bailee, putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, baileeDoc := BaileeDoc.nonnegotiableDocumentOrDirection} == true)

-- bailee, nonnegotiable doc, buyer objects (P09): seasonable objection makes it insufficient
#guard (tenderSufficient {arrangement := Arrangement.bailee, putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, baileeDoc := BaileeDoc.nonnegotiableDocumentOrDirection, buyerSeasonablyObjected := true} == false)

-- bailee, nonnegotiable doc, bailee refuses (P09): refusal by bailee defeats the tender
#guard (tenderSufficient {arrangement := Arrangement.bailee, putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, baileeDoc := BaileeDoc.nonnegotiableDocumentOrDirection, baileeRefused := true} == false)

-- documents required, in correct form (P10 P11): all documents tendered in correct form
#guard (tenderSufficient {putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, contractRequiresDocuments := true, documentsInCorrectForm := true} == true)

-- documents required, not in correct form (P10 P11): must tender all documents in correct form
#guard (tenderSufficient {putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, contractRequiresDocuments := true, documentsInCorrectForm := false} == false)

-- documents not required, form flag false irrelevant (P10): P11 applies only where contract requires documents
#guard (tenderSufficient {putAndHeldConformingGoods := true, gaveNecessaryNotification := true, atReasonableHour := true, keptAvailableReasonableTime := true, contractRequiresDocuments := false, documentsInCorrectForm := false} == true)

-- audit 1 case 0 (whole section): P04 puts a duty on the buyer. It is not one of the things tender requires of the seller under P01 and P03. So the buyer's failure to furnish facilities does not make an otherwise good tender by the seller insufficient.
#guard (tenderSufficient { okOrdinary with buyerFurnishedFacilities := false } == true)

end CaliforniaLaw.COM.S2503
