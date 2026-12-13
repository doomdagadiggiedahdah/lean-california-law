/-!
# Commercial Code § 7503

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A document of title confers no right in goods against a person that before issuance of the document had a legal interest or a perfected security interest in the goods and that did not:

**P02** (1) deliver or entrust the goods or any document of title covering the goods to the bailor or the bailor’s nominee with:

**P03** (A) actual or apparent authority to ship, store, or sell;

**P04** (B) power to obtain delivery under Section 7403; or

**P05** (C) power of disposition under Section 2403 or 9320 or subdivision (c) of Section 9321 or subdivision (b) of Section 10304 or subdivision (b) of Section 10305 or other statute or rule of law; or

**P06** (2) acquiesce in the procurement by the bailor or its nominee of any document.

**P07** (b) Title to goods based upon an unaccepted delivery order is subject to the rights of any person to which a negotiable warehouse receipt or bill of lading covering the goods has been duly negotiated.

**P08** That title may be defeated under Section 7504 to the same extent as the rights of the issuer or a transferee from the issuer.

**P09** (c) Title to goods based upon a bill of lading issued to a freight forwarder is subject to the rights of any person to which a bill issued by the freight forwarder is duly negotiated.

**P10** However, delivery by the carrier in accordance with Chapter 4 (commencing with Section 7401) pursuant to its own bill of lading discharges the carrier’s obligation to deliver.
-/

/-!
## Choices made where the text is open

- In (a), "did not: (1) ... or (2) ..." I read as "did none of these acts" (no right only if the person did neither (1) nor (2)). Please confirm.
- (a)(1) says "deliver or entrust ... with: (A) ...; (B) ...; or (C) ...". I treated any one of A, B, C as enough. Please confirm.
- P10 ("However, delivery by the carrier ... discharges the carrier's obligation to deliver") sits in (c) about freight forwarders. I modelled it as true whenever the carrier delivered under its own bill, with no forwarder condition, because the header has one field for it. Is it limited to the forwarder situation?
- The effect of Section 7504 defeat (P08) is not modelled; the header field defeatedUnder7504 is unused. Is that right?
- The header has no fact for whether the other person's receipt/bill was "duly negotiated" separately from holding it, or for who holds title in (b)/(c) beyond the given flags. I assumed the flags are enough.
- Title from an unaccepted delivery order that has been defeated under Section 7504, with another person holding a duly negotiated receipt: whether title that no longer exists is still "subject to" the other's rights.
- Title from an unaccepted delivery order where the other person holds only a duly negotiated freight-forwarder bill (which may also be a "bill of lading" under (b)), or title from a forwarder bill where the other holds a duly negotiated warehouse receipt or bill of lading.
-/

/-!
## Points a checker marked as unclear or missing

- P08 (title may be defeated under 7504) is captured as a field but no function uses it; the outcome of 7504 defeat is left to that section, so no answer within this section's outputs changes.
- a bare delivery/entrustment to the bailor without any of (A)-(C) is expressible only by leaving all entrust fields false, which correctly keeps the no-right rule.
-/

namespace CaliforniaLaw.COM.S7503

/-- Facts about one document of title and a person who claims an interest in the goods. -/
structure Case where
  /-- Before the document was issued, the person had a legal interest or a perfected security interest in the goods (P01). -/
  hadInterestBeforeIssuance : Bool := false
  /-- The person delivered or entrusted the goods or a document covering them to the bailor or its nominee, with actual or apparent authority to ship, store or sell (P03). -/
  entrustedWithAuthority : Bool := false
  /-- The person did that with power to obtain delivery under Section 7403 (P04). -/
  entrustedWithDeliveryPower : Bool := false
  /-- The person did that with power of disposition under Section 2403, 9320, 9321(c), 10304(b), 10305(b) or other statute or rule of law (P05). -/
  entrustedWithDispositionPower : Bool := false
  /-- The person acquiesced in the procurement by the bailor or its nominee of any document (P06). -/
  acquiescedInProcurement : Bool := false
  /-- A party holds title to goods based on an unaccepted delivery order (P07). -/
  titleFromUnacceptedDeliveryOrder : Bool := false
  /-- Another person holds a negotiable warehouse receipt or bill of lading covering the goods that was duly negotiated to them (P07). -/
  otherHoldsDulyNegotiatedReceipt : Bool := false
  /-- Title from the unaccepted delivery order has been defeated under Section 7504 (one yes/no, left to that section) (P08). -/
  defeatedUnder7504 : Bool := false
  /-- A party holds title to goods based on a bill of lading issued to a freight forwarder (P09). -/
  titleFromForwarderBill : Bool := false
  /-- Another person holds a bill issued by the freight forwarder that was duly negotiated to them (P09). -/
  otherHoldsDulyNegotiatedForwarderBill : Bool := false
  /-- The carrier delivered per Chapter 4 under its own bill of lading (P10). -/
  carrierDeliveredPerOwnBill : Bool := false
  deriving DecidableEq, Repr

/- "(a) A document of title confers no right in goods against a person that before issuance of the document had a legal interest or a perfected security interest in the goods and that did not: (1) deliver or entrust the goods or any document of title covering the goods to the bailor or the bailor's nominee with: (A) actual or apparent authority to ship, store, or sell; (B) power to obtain delivery under Section 7403; or (C) power of disposition under Section 2403 or 9320 ...; or (2) acquiesce in the procurement by the bailor or its nominee of any document."
"did not: (1) ... or (2) ..." is read as: did not do (1) AND did not do (2). The "or" among (A), (B), (C) and between (1) and (2) lists acts, any one of which takes the person out of the no-right rule.
So no right exists only if prior interest AND none of the four acts. -/
/-- 1 if the document of title confers a right in the goods against this person under (a): 0 if it confers none (the person had a prior interest and did none of the entrusting or acquiescing acts); 1 otherwise. Does not cover (b) or (c). -/
def documentConfersRightAgainstPerson (c : Case) : Nat :=
  if c.hadInterestBeforeIssuance
      && !(c.entrustedWithAuthority || c.entrustedWithDeliveryPower
           || c.entrustedWithDispositionPower || c.acquiescedInProcurement)
  then 0 else 1

/- "(b) Title to goods based upon an unaccepted delivery order is subject to the rights of any person to which a negotiable warehouse receipt or bill of lading covering the goods has been duly negotiated. That title may be defeated under Section 7504 to the same extent as the rights of the issuer or a transferee from the issuer."
"(c) Title to goods based upon a bill of lading issued to a freight forwarder is subject to the rights of any person to which a bill issued by the freight forwarder is duly negotiated."
The 7504 sentence is a separate "may be defeated" and does not change whether title is subject to the other person's rights, so defeatedUnder7504 is not used. -/
/-- 1 if title based on the unaccepted delivery order or the forwarder's bill is subject to the other person's rights under (b) or (c) (the other person holds a duly negotiated receipt/bill; for (b), title also not yet defeated is irrelevant); else 0. -/
def titleSubjectToOtherRights (c : Case) : Nat :=
  if (c.titleFromUnacceptedDeliveryOrder && c.otherHoldsDulyNegotiatedReceipt)
      || (c.titleFromForwarderBill && c.otherHoldsDulyNegotiatedForwarderBill)
  then 1 else 0

/- "However, delivery by the carrier in accordance with Chapter 4 ... pursuant to its own bill of lading discharges the carrier's obligation to deliver."
Read on its own: the one fact carrierDeliveredPerOwnBill decides it. -/
/-- 1 if the carrier's delivery in accordance with Chapter 4 under its own bill discharges its obligation to deliver (P10); else 0. -/
def carrierDischarged (c : Case) : Nat :=
  if c.carrierDeliveredPerOwnBill then 1 else 0

#guard documentConfersRightAgainstPerson {} = 1
#guard documentConfersRightAgainstPerson { hadInterestBeforeIssuance := true } = 0
#guard documentConfersRightAgainstPerson { hadInterestBeforeIssuance := true, entrustedWithAuthority := true } = 1
#guard documentConfersRightAgainstPerson { hadInterestBeforeIssuance := true, entrustedWithDeliveryPower := true } = 1
#guard documentConfersRightAgainstPerson { hadInterestBeforeIssuance := true, entrustedWithDispositionPower := true } = 1
#guard documentConfersRightAgainstPerson { hadInterestBeforeIssuance := true, acquiescedInProcurement := true } = 1
#guard documentConfersRightAgainstPerson { acquiescedInProcurement := true } = 1
#guard titleSubjectToOtherRights { titleFromUnacceptedDeliveryOrder := true, otherHoldsDulyNegotiatedReceipt := true } = 1
#guard titleSubjectToOtherRights { titleFromUnacceptedDeliveryOrder := true, otherHoldsDulyNegotiatedReceipt := true, defeatedUnder7504 := true } = 1
#guard titleSubjectToOtherRights { otherHoldsDulyNegotiatedReceipt := true } = 0
#guard titleSubjectToOtherRights { titleFromUnacceptedDeliveryOrder := true } = 0
#guard titleSubjectToOtherRights { titleFromForwarderBill := true, otherHoldsDulyNegotiatedForwarderBill := true } = 1
#guard titleSubjectToOtherRights { titleFromForwarderBill := true } = 0
#guard titleSubjectToOtherRights { titleFromForwarderBill := true, otherHoldsDulyNegotiatedReceipt := true } = 0
#guard carrierDischarged { carrierDeliveredPerOwnBill := true } = 1
#guard carrierDischarged {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no prior interest (P01): (a) protects only prior interest holders
#guard (documentConfersRightAgainstPerson {} == 1)

-- prior interest, did nothing (P01 P02 P06): confers no right against such a person
#guard (documentConfersRightAgainstPerson {hadInterestBeforeIssuance := true} == 0)

-- prior interest, entrusted with authority (P01 P02 P03): did (1)(A)
#guard (documentConfersRightAgainstPerson {hadInterestBeforeIssuance := true, entrustedWithAuthority := true} == 1)

-- prior interest, delivery power (P01 P02 P04): did (1)(B)
#guard (documentConfersRightAgainstPerson {hadInterestBeforeIssuance := true, entrustedWithDeliveryPower := true} == 1)

-- prior interest, disposition power (P01 P02 P05): did (1)(C)
#guard (documentConfersRightAgainstPerson {hadInterestBeforeIssuance := true, entrustedWithDispositionPower := true} == 1)

-- prior interest, acquiesced (P01 P06): did (2)
#guard (documentConfersRightAgainstPerson {hadInterestBeforeIssuance := true, acquiescedInProcurement := true} == 1)

-- prior interest, entrusted and acquiesced (P01 P03 P06): did both
#guard (documentConfersRightAgainstPerson {hadInterestBeforeIssuance := true, entrustedWithAuthority := true, acquiescedInProcurement := true} == 1)

-- unaccepted delivery order vs negotiated receipt (P07): (b)
#guard (titleSubjectToOtherRights {titleFromUnacceptedDeliveryOrder := true, otherHoldsDulyNegotiatedReceipt := true} == 1)

-- unaccepted delivery order, nobody holds receipt (P07): no duly negotiated receipt
#guard (titleSubjectToOtherRights {titleFromUnacceptedDeliveryOrder := true} == 0)

-- receipt holder, no delivery-order title (P07): (b) concerns title from unaccepted delivery order
#guard (titleSubjectToOtherRights {otherHoldsDulyNegotiatedReceipt := true} == 0)

-- forwarder bill vs negotiated forwarder bill (P09): (c)
#guard (titleSubjectToOtherRights {titleFromForwarderBill := true, otherHoldsDulyNegotiatedForwarderBill := true} == 1)

-- forwarder title, no forwarder bill holder (P09): no duly negotiated forwarder bill
#guard (titleSubjectToOtherRights {titleFromForwarderBill := true} == 0)

-- forwarder bill holder, no forwarder title (P09): (c) concerns title from forwarder bill
#guard (titleSubjectToOtherRights {otherHoldsDulyNegotiatedForwarderBill := true} == 0)

-- nothing (P07 P09): neither subdivision
#guard (titleSubjectToOtherRights {} == 0)

-- carrier delivered (P10): delivery discharges obligation
#guard (carrierDischarged {carrierDeliveredPerOwnBill := true} == 1)

-- carrier did not deliver (P10): no delivery
#guard (carrierDischarged {} == 0)

-- carrier delivered despite negotiated forwarder bill (P09 P10): However ... discharges
#guard (carrierDischarged {carrierDeliveredPerOwnBill := true, titleFromForwarderBill := true, otherHoldsDulyNegotiatedForwarderBill := true} == 1)

end CaliforniaLaw.COM.S7503
