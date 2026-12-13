/-!
# Commercial Code § 7305

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) Instead of issuing a bill of lading to the consignor at the place of shipment, a carrier, at the request of the consignor, may procure the bill to be issued at destination or at any other place designated in the request.

**P02** (b) Upon request of any person entitled as against a carrier to control the goods while in transit and on surrender of possession or control of any outstanding bill of lading or other receipt covering the goods, the issuer, subject to Section 7105, may procure a substitute bill to be issued at any place designated in the request.
-/

/-!
## Choices made where the text is open

- P02 "subject to Section 7105": I treat the header field permittedUnderSection7105 as a plain extra condition. What Section 7105 requires is not decided here.
- P01 "may" is read as permission only; the section never makes it a duty for the carrier.
- P02 "any outstanding bill of lading or other receipt": I read the surrender as one required fact, not as surrender of every outstanding document.
- Whether a request that names no place (placeDesignated false) still lets the carrier act: P01 also allows issue "at destination", which arguably needs no separate designation, and P02's "at any place designated in the request" may or may not require a designated place.
-/

/-!
## Points a checker marked as unclear or missing

- when no bill or receipt is outstanding, 'surrender of ... any outstanding bill' is vacuously met. The model leaves it to the user to set surrenderedOutstandingBill true in that case.
-/

namespace CaliforniaLaw.COM.S7305

/-- Facts about a request to a carrier regarding a bill of lading (COM 7305). -/
structure Case where
  /-- The request is made by the consignor, asking that the bill be issued at destination or another designated place instead of at the place of shipment (P01). -/
  consignorRequestsOtherPlace : Bool := false
  /-- The requester is a person entitled as against the carrier to control the goods in transit (P02). -/
  requesterEntitledToControl : Bool := false
  /-- The requester has surrendered possession or control of any outstanding bill of lading or other receipt covering the goods (P02). -/
  surrenderedOutstandingBill : Bool := false
  /-- The substitute-bill request is permitted under Section 7105 (a question of that section; P02). -/
  permittedUnderSection7105 : Bool := true
  /-- The request designates a place where the bill is to be issued (P01, P02). -/
  placeDesignated : Bool := true
  deriving DecidableEq, Repr

-- P01: "Instead of issuing a bill of lading to the consignor at the place of shipment, a carrier,
-- at the request of the consignor, may procure the bill to be issued at destination or at any
-- other place designated in the request."
/-- Whether the carrier may procure the original bill of lading to be issued at the designated place instead of at the place of shipment (P01). Does NOT cover whether the carrier must. -/
def mayIssueBillElsewhere (c : Case) : Bool :=
  c.consignorRequestsOtherPlace && c.placeDesignated

-- P02: "Upon request of any person entitled as against a carrier to control the goods while in
-- transit and on surrender of possession or control of any outstanding bill of lading or other
-- receipt covering the goods, the issuer, subject to Section 7105, may procure a substitute bill
-- to be issued at any place designated in the request."
/-- Whether the issuer may procure a substitute bill of lading at the designated place (P02). Does NOT cover whether it must. -/
def maySubstituteBill (c : Case) : Bool :=
  c.requesterEntitledToControl && c.surrenderedOutstandingBill
    && c.permittedUnderSection7105 && c.placeDesignated

#guard mayIssueBillElsewhere { consignorRequestsOtherPlace := true } = true
#guard mayIssueBillElsewhere {} = false
#guard mayIssueBillElsewhere { consignorRequestsOtherPlace := true, placeDesignated := false } = false
#guard mayIssueBillElsewhere { requesterEntitledToControl := true, surrenderedOutstandingBill := true } = false
#guard maySubstituteBill { requesterEntitledToControl := true, surrenderedOutstandingBill := true } = true
#guard maySubstituteBill { requesterEntitledToControl := true } = false
#guard maySubstituteBill { surrenderedOutstandingBill := true } = false
#guard maySubstituteBill { requesterEntitledToControl := true, surrenderedOutstandingBill := true, permittedUnderSection7105 := false } = false
#guard maySubstituteBill { requesterEntitledToControl := true, surrenderedOutstandingBill := true, placeDesignated := false } = false
#guard maySubstituteBill { consignorRequestsOtherPlace := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- consignor requests other place (P01): carrier may procure bill at designated place at consignor's request
#guard (mayIssueBillElsewhere {consignorRequestsOtherPlace := true} == true)

-- no consignor request (P01): P01 power depends on the consignor's request
#guard (mayIssueBillElsewhere {} == false)

-- no request even with control and surrender (P01): P01 requires a consignor request; P02 facts do not trigger P01
#guard (mayIssueBillElsewhere {requesterEntitledToControl := true, surrenderedOutstandingBill := true} == false)

-- P01 not subject to 7105 (P01 P02): only (b) is subject to Section 7105
#guard (mayIssueBillElsewhere {consignorRequestsOtherPlace := true, permittedUnderSection7105 := false} == true)

-- substitute: all conditions met (P02): entitled requester, surrender, 7105 permits, place designated
#guard (maySubstituteBill {requesterEntitledToControl := true, surrenderedOutstandingBill := true} == true)

-- substitute: requester not entitled (P02): request must be from person entitled to control goods
#guard (maySubstituteBill {requesterEntitledToControl := false, surrenderedOutstandingBill := true} == false)

-- substitute: no surrender (P02): surrender of outstanding bill required
#guard (maySubstituteBill {requesterEntitledToControl := true, surrenderedOutstandingBill := false} == false)

-- substitute: 7105 does not permit (P02): subject to Section 7105
#guard (maySubstituteBill {requesterEntitledToControl := true, surrenderedOutstandingBill := true, permittedUnderSection7105 := false} == false)

-- substitute: defaults (P02): no entitled requester, no surrender
#guard (maySubstituteBill {} == false)

-- substitute: consignor request alone (P01 P02): P01 request does not satisfy P02 conditions
#guard (maySubstituteBill {consignorRequestsOtherPlace := true} == false)

-- substitute independent of consignor request (P02): P02 does not need a P01 consignor request
#guard (maySubstituteBill {consignorRequestsOtherPlace := false, requesterEntitledToControl := true, surrenderedOutstandingBill := true} == true)

-- substitute: neither entitled nor surrendered but 7105 ok (P02): both entitlement and surrender missing
#guard (maySubstituteBill {permittedUnderSection7105 := true, placeDesignated := true} == false)

-- P01 with all P02 facts too (P01): consignor request present
#guard (mayIssueBillElsewhere {consignorRequestsOtherPlace := true, requesterEntitledToControl := true, surrenderedOutstandingBill := true} == true)

end CaliforniaLaw.COM.S7305
