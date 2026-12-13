/-!
# Commercial Code § 2323

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 36 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (1) Where the contract contemplates overseas shipment and contains a term C.I.F. or C. & F. or F.O.B. vessel, the seller unless otherwise agreed must obtain a negotiable bill of lading stating that the goods have been loaded on board or, in the case of a term C.I.F. or C. & F., received for shipment.

**P02** (2) Where in a case within subdivision (1) a tangible bill of lading has been issued in a set of parts, unless otherwise agreed if the documents are not to be sent from abroad the buyer may demand tender of the full set; otherwise only one part of the bill of lading need be tendered.

**P03** Even if the agreement expressly requires a full set

**P04** (a) Due tender of a single part is acceptable within the provisions of this division on cure of improper delivery (subdivision (1) of Section 2508); and

**P05** (b) Even though the full set is demanded, if the documents are sent from abroad the person tendering an incomplete set may nevertheless require payment upon furnishing an indemnity which the buyer in good faith deems adequate.

**P06** (3) A shipment by water or by air or a contract contemplating such shipment is “overseas” insofar as by usage of trade or agreement it is subject to the commercial, financing or shipping practices characteristic of international deepwater commerce.
-/

/-!
## Choices made where the text is open

- Is a "case within subdivision (1)" still within it when the parties agreed otherwise about the seller's duty to get the bill? I said yes: only the contract term and overseas shipment decide it.
- Is the indemnity rule in P05 limited to cases where a set of parts was issued? I required a set (billIssuedInSet) because it follows subdivision (2).
- "Overseas" needs both water or air shipment and the usage or agreement test; I read "insofar as" as requiring both.
- The bill's content (loaded on board versus received for shipment) is not in the header, so it is not modelled.
- Overseas by usage or agreement but not shipped by water or air: subdivision (3) says when a water/air shipment is "overseas" but does not clearly say nothing else can be.
- Whether a contract where the parties agreed otherwise on the seller obtaining a bill (P01) is still "a case within subdivision (1)" for P02 and P05.
- Effect of the parties agreeing otherwise on the full set (P02): the agreement could either remove or confirm the buyer's right, and P03-P05 apply "even if the agreement expressly requires a full set".
-/

/-!
## Points a checker marked as unclear or missing

- agreedOtherwiseOnSet only ever removes the buyer's right to demand the full set. An agreement 'otherwise' could instead let the buyer demand the full set even when the documents come from abroad (compare P03, 'agreement expressly requires a full set'). The field does not say which direction the agreement goes, and the code picked one fair reading.
- the content of the bill (P01: 'loaded on board' for F.O.B. vessel, versus 'received for shipment' also allowed for C.I.F./C.&F.) is not modelled.
- the P04 rule that due tender of a single part is acceptable under the cure provisions is not modelled.
-/

namespace CaliforniaLaw.COM.S2323

/-- Shipping term of the contract. -/
inductive Term where
  /-- C.I.F. (P01). -/
  | cif
  /-- C. & F. (P01). -/
  | cAndF
  /-- F.O.B. vessel (P01). -/
  | fobVessel
  /-- Any other term. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an overseas shipment contract and bill of lading. -/
structure Case where
  /-- Shipping term in the contract (P01). -/
  term : Term := .other
  /-- Shipment is by water or air (P06). -/
  shippedByWaterOrAir : Bool := false
  /-- By usage of trade or agreement the shipment is subject to commercial, financing or shipping practices characteristic of international deepwater commerce, i.e. "overseas" (P06). -/
  overseasByUsageOrAgreement : Bool := false
  /-- Parties agreed otherwise about the seller obtaining a negotiable bill of lading (P01). -/
  agreedOtherwiseOnBill : Bool := false
  /-- A tangible bill of lading was issued in a set of parts (P02). -/
  billIssuedInSet : Bool := false
  /-- The documents are to be sent from abroad (P02). -/
  documentsSentFromAbroad : Bool := false
  /-- Parties agreed otherwise on tender of the full set (P02). -/
  agreedOtherwiseOnSet : Bool := false
  /-- The person tendering delivers an incomplete set (P05). -/
  incompleteSetTendered : Bool := false
  /-- The buyer in good faith deems the offered indemnity adequate (P05). -/
  buyerDeemsIndemnityAdequate : Bool := false
  deriving DecidableEq, Repr

/- "A shipment by water or by air or a contract contemplating such shipment is "overseas" insofar as by usage of trade or agreement it is subject to the commercial, financing or shipping practices characteristic of international deepwater commerce." -/
def isOverseas (c : Case) : Bool :=
  c.shippedByWaterOrAir && c.overseasByUsageOrAgreement

/- "Where the contract contemplates overseas shipment and contains a term C.I.F. or C. & F. or F.O.B. vessel" -- the case "within subdivision (1)". The "unless otherwise agreed" is NOT part of this test (plainest reading; see the open points above). -/
def withinSubdivision1 (c : Case) : Bool :=
  isOverseas c && (c.term == Term.cif || c.term == Term.cAndF || c.term == Term.fobVessel)

/-- Whether the seller must obtain a negotiable bill of lading (P01). -/
/- "the seller unless otherwise agreed must obtain a negotiable bill of lading" -/
def sellerMustObtainBill (c : Case) : Bool :=
  withinSubdivision1 c && !c.agreedOtherwiseOnBill

/-- Whether the buyer may demand tender of the full set of the bill of lading (P02). Does NOT cover cure. -/
/- "Where in a case within subdivision (1) a tangible bill of lading has been issued in a set of parts, unless otherwise agreed if the documents are not to be sent from abroad the buyer may demand tender of the full set" -/
def buyerMayDemandFullSet (c : Case) : Bool :=
  withinSubdivision1 c && c.billIssuedInSet && !c.agreedOtherwiseOnSet && !c.documentsSentFromAbroad

/-- Whether the person tendering an incomplete set may require payment upon furnishing indemnity (P05). -/
/- "Even if the agreement expressly requires a full set ... (b) Even though the full set is demanded, if the documents are sent from abroad the person tendering an incomplete set may nevertheless require payment upon furnishing an indemnity which the buyer in good faith deems adequate."
   Not affected by agreedOtherwiseOnSet ("even if the agreement expressly requires"). -/
def mayRequirePaymentOnIndemnity (c : Case) : Bool :=
  withinSubdivision1 c && c.billIssuedInSet && c.documentsSentFromAbroad
    && c.incompleteSetTendered && c.buyerDeemsIndemnityAdequate

def ov : Case :=
  { term := Term.cif, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true }

#guard sellerMustObtainBill ov == true
#guard sellerMustObtainBill { ov with term := Term.cAndF } == true
#guard sellerMustObtainBill { ov with term := Term.fobVessel } == true
#guard sellerMustObtainBill { ov with term := Term.other } == false
#guard sellerMustObtainBill { ov with agreedOtherwiseOnBill := true } == false
#guard sellerMustObtainBill { ov with overseasByUsageOrAgreement := false } == false
#guard sellerMustObtainBill { ov with shippedByWaterOrAir := false } == false
#guard buyerMayDemandFullSet { ov with billIssuedInSet := true } == true
#guard buyerMayDemandFullSet ov == false
#guard buyerMayDemandFullSet { ov with billIssuedInSet := true, documentsSentFromAbroad := true } == false
#guard buyerMayDemandFullSet { ov with billIssuedInSet := true, agreedOtherwiseOnSet := true } == false
#guard mayRequirePaymentOnIndemnity { ov with billIssuedInSet := true, documentsSentFromAbroad := true, incompleteSetTendered := true, buyerDeemsIndemnityAdequate := true } == true
#guard mayRequirePaymentOnIndemnity { ov with billIssuedInSet := true, documentsSentFromAbroad := true, incompleteSetTendered := true, buyerDeemsIndemnityAdequate := false } == false
#guard mayRequirePaymentOnIndemnity { ov with billIssuedInSet := true, documentsSentFromAbroad := false, incompleteSetTendered := true, buyerDeemsIndemnityAdequate := true } == false
#guard mayRequirePaymentOnIndemnity { ov with billIssuedInSet := true, documentsSentFromAbroad := true, incompleteSetTendered := true, buyerDeemsIndemnityAdequate := true, agreedOtherwiseOnSet := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bill: CIF overseas (P01 P06): overseas CIF contract
#guard (sellerMustObtainBill {term := .cif, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true} == true)

-- bill: C&F overseas (P01 P06): overseas C&F contract
#guard (sellerMustObtainBill {term := .cAndF, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true} == true)

-- bill: FOB vessel overseas (P01 P06): overseas FOB vessel contract
#guard (sellerMustObtainBill {term := .fobVessel, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true} == true)

-- bill: other term (P01): term not listed
#guard (sellerMustObtainBill {term := .other, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true} == false)

-- bill: agreed otherwise (P01): unless otherwise agreed
#guard (sellerMustObtainBill {term := .cif, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true, agreedOtherwiseOnBill := true} == false)

-- bill: not overseas by usage (P01 P06): not overseas shipment
#guard (sellerMustObtainBill {term := .cif, shippedByWaterOrAir := true, overseasByUsageOrAgreement := false} == false)

-- full set: CIF set, not from abroad (P02): documents not sent from abroad, buyer may demand full set
#guard (buyerMayDemandFullSet {term := .cif, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true, billIssuedInSet := true} == true)

-- full set: C&F set, not from abroad (P02): within subdivision (1), not from abroad
#guard (buyerMayDemandFullSet {term := .cAndF, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true, billIssuedInSet := true} == true)

-- full set: documents from abroad (P02): otherwise only one part need be tendered
#guard (buyerMayDemandFullSet {term := .cif, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true, billIssuedInSet := true, documentsSentFromAbroad := true} == false)

-- full set: no set issued (P02): bill not issued in a set of parts
#guard (buyerMayDemandFullSet {term := .cif, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true, billIssuedInSet := false} == false)

-- full set: other term (P02): not a case within subdivision (1)
#guard (buyerMayDemandFullSet {term := .other, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true, billIssuedInSet := true} == false)

-- full set: not overseas (P02 P06): not a case within subdivision (1)
#guard (buyerMayDemandFullSet {term := .cif, shippedByWaterOrAir := true, overseasByUsageOrAgreement := false, billIssuedInSet := true} == false)

-- indemnity: all met (P05): documents from abroad, incomplete set, adequate indemnity
#guard (mayRequirePaymentOnIndemnity {term := .cif, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true, billIssuedInSet := true, documentsSentFromAbroad := true, incompleteSetTendered := true, buyerDeemsIndemnityAdequate := true} == true)

-- indemnity: FOB vessel all met (P05): FOB vessel is within subdivision (1)
#guard (mayRequirePaymentOnIndemnity {term := .fobVessel, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true, billIssuedInSet := true, documentsSentFromAbroad := true, incompleteSetTendered := true, buyerDeemsIndemnityAdequate := true} == true)

-- indemnity: buyer does not deem adequate (P05): indemnity must be one buyer in good faith deems adequate
#guard (mayRequirePaymentOnIndemnity {term := .cif, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true, billIssuedInSet := true, documentsSentFromAbroad := true, incompleteSetTendered := true, buyerDeemsIndemnityAdequate := false} == false)

-- indemnity: not from abroad (P05): only if documents sent from abroad
#guard (mayRequirePaymentOnIndemnity {term := .cif, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true, billIssuedInSet := true, documentsSentFromAbroad := false, incompleteSetTendered := true, buyerDeemsIndemnityAdequate := true} == false)

-- indemnity: no incomplete set tendered (P05): right belongs to person tendering an incomplete set
#guard (mayRequirePaymentOnIndemnity {term := .cif, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true, billIssuedInSet := true, documentsSentFromAbroad := true, incompleteSetTendered := false, buyerDeemsIndemnityAdequate := true} == false)

-- indemnity: other term (P02 P05): not a case within subdivision (1)
#guard (mayRequirePaymentOnIndemnity {term := .other, shippedByWaterOrAir := true, overseasByUsageOrAgreement := true, billIssuedInSet := true, documentsSentFromAbroad := true, incompleteSetTendered := true, buyerDeemsIndemnityAdequate := true} == false)

end CaliforniaLaw.COM.S2323
