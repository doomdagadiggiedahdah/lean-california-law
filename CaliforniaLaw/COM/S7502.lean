/-!
# Commercial Code § 7502

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) Subject to Sections 7205 and 7503, a holder to which a negotiable document of title has been duly negotiated acquires thereby:

**P02** (1) title to the document;

**P03** (2) title to the goods;
(3) all rights accruing under the law of agency or estoppel, including rights to goods delivered to the bailee after the document was issued; and

**P04** (4) the direct obligation of the issuer to hold or deliver the goods according to the terms of the document free of any defense or claim by the issuer except those arising under the terms of the document or under this division, but in the case of a delivery order, the bailee’s obligation accrues only upon the bailee’s acceptance of the delivery order and the obligation acquired by the holder is
that the issuer and any indorser will procure the acceptance of the bailee.

**P05** (b) Subject to Section 7503, title and rights acquired by due negotiation are not defeated by any stoppage of the goods represented by the document of title or by surrender of the goods by the bailee and are not impaired even if:

**P06** (1) the due negotiation or any prior due negotiation constituted a breach of duty;

**P07** (2) any person has been deprived of possession of a negotiable tangible document or control of a negotiable electronic document by misrepresentation, fraud, accident, mistake, duress, loss, theft, or conversion; or

**P08** (3) a previous sale or other transfer of the goods or document has been made to a third person.
-/

/-!
## Choices made where the text is open

- "Subject to Sections 7205 and 7503" may only cut back some rights rather than remove all of them; the header gives one yes/no per section, so I treated either flag as removing the acquisition entirely.
- P03 (agency or estoppel rights, including rights to goods delivered later) has no field in the header and is folded into acquiresTitle.
- The header has no field for 7205 in (b): "Subject to Section 7503" in (b) names only 7503, but I treated a 7205 limit as meaning nothing was acquired, so titleSurvives is 0 then.
- Delivery order already accepted by the bailee: whether the holder then has the "direct obligation of the issuer" (1) or something else is not stated.
- `obligationAcquired` when limited by 7205 or 7503: "subject to" those sections may limit rather than remove the obligation; left out.
-/

/-!
## Points a checker marked as unclear or missing

- 'Subject to Sections 7205 and 7503' is modelled as a single yes/no that removes all acquisition. The extent of those sections is outside this text.
- titleSurvives also returns 0 when limitedBy7205 is true, although (b) is subject only to 7503. This is consistent, because if 7205 blocked acquisition under (a), nothing was 'acquired by due negotiation' for (b) to protect.
- rights under the law of agency or estoppel (P03 item 3) are not separately modelled; they are folded into acquiresTitle.
-/

namespace CaliforniaLaw.COM.S7502

/-- Facts about one negotiable document of title and one holder. -/
structure Case where
  /-- The document of title is negotiable (P01). -/
  isNegotiable : Bool := true
  /-- The person is a holder to whom the document has been duly negotiated (a term defined elsewhere; one yes/no) (P01). -/
  dulyNegotiated : Bool := true
  /-- Section 7205 limits the holder's acquisition (one yes/no, left to that section) (P01). -/
  limitedBy7205 : Bool := false
  /-- Section 7503 limits the holder's acquisition or rights (one yes/no, left to that section) (P01, P05). -/
  limitedBy7503 : Bool := false
  /-- The document is a delivery order (P04). -/
  isDeliveryOrder : Bool := false
  /-- The bailee has accepted the delivery order (P04). -/
  baileeAccepted : Bool := false
  /-- The goods were stopped in transit (P05). -/
  goodsStopped : Bool := false
  /-- The bailee surrendered the goods (P05). -/
  baileeSurrendered : Bool := false
  /-- The due negotiation or a prior one was a breach of duty (P06). -/
  breachOfDuty : Bool := false
  /-- Someone was deprived of possession or control of the document by misrepresentation, fraud, accident, mistake, duress, loss, theft or conversion (P07). -/
  deprivedOfDocument : Bool := false
  /-- A previous sale or transfer of the goods or document was made to a third person (P08). -/
  previousTransferToThirdPerson : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the holder acquires under (a): negotiable, duly negotiated, and not limited by 7205 or 7503. -/
def acquiresUnderA (c : Case) : Bool :=
  c.isNegotiable && c.dulyNegotiated && !c.limitedBy7205 && !c.limitedBy7503

/-- 1 if the holder acquires title to the document and title to the goods by the negotiation (P01-P03); 0 if not (not negotiable, not duly negotiated, or limited by 7205 or 7503). -/
-- "(a) Subject to Sections 7205 and 7503, a holder to which a negotiable document of title
-- has been duly negotiated acquires thereby: (1) title to the document; (2) title to the
-- goods; (3) all rights accruing under the law of agency or estoppel, including rights to
-- goods delivered to the bailee after the document was issued; ..."
-- "Subject to" is read as: if either section limits the acquisition, the result is 0.
def acquiresTitle (c : Case) : Nat :=
  if acquiresUnderA c then 1 else 0

/-- The issuer obligation acquired by the holder (P04): 0 = none; 1 = direct obligation of the issuer to hold or deliver the goods per the document, free of defenses except those in the document or this division; 2 = delivery order not yet accepted by the bailee: only the obligation that the issuer and any indorser will procure acceptance. Not decided: whether the bailee is liable beyond this. -/
-- "(4) the direct obligation of the issuer to hold or deliver the goods according to the terms
-- of the document free of any defense or claim by the issuer except those arising under the
-- terms of the document or under this division, but in the case of a delivery order, the
-- bailee's obligation accrues only upon the bailee's acceptance of the delivery order and the
-- obligation acquired by the holder is that the issuer and any indorser will procure the
-- acceptance of the bailee."
def obligationAcquired (c : Case) : Nat :=
  if !acquiresUnderA c then 0
  else if c.isDeliveryOrder && !c.baileeAccepted then 2
  else 1

/-- 1 if the title and rights acquired by due negotiation survive the stoppage, surrender, breach, deprivation or prior transfer facts in the Case (P05-P08); 0 if they were not acquired, or are limited by 7503. -/
-- "(b) Subject to Section 7503, title and rights acquired by due negotiation are not defeated
-- by any stoppage of the goods represented by the document of title or by surrender of the
-- goods by the bailee and are not impaired even if: (1) the due negotiation or any prior due
-- negotiation constituted a breach of duty; (2) any person has been deprived of possession
-- ... by misrepresentation, fraud, accident, mistake, duress, loss, theft, or conversion; or
-- (3) a previous sale or other transfer of the goods or document has been made to a third
-- person."
-- The listed facts never defeat the title, so they are not consulted.
def titleSurvives (c : Case) : Nat :=
  if acquiresUnderA c then 1 else 0

#guard acquiresTitle {} == 1
#guard acquiresTitle { isNegotiable := false } == 0
#guard acquiresTitle { dulyNegotiated := false } == 0
#guard acquiresTitle { limitedBy7205 := true } == 0
#guard acquiresTitle { limitedBy7503 := true } == 0
#guard obligationAcquired {} == 1
#guard obligationAcquired { isDeliveryOrder := true } == 2
#guard obligationAcquired { isDeliveryOrder := true, baileeAccepted := true } == 1
#guard obligationAcquired { isNegotiable := false } == 0
#guard obligationAcquired { isDeliveryOrder := true, limitedBy7503 := true } == 0
#guard titleSurvives { goodsStopped := true, baileeSurrendered := true } == 1
#guard titleSurvives { breachOfDuty := true, deprivedOfDocument := true, previousTransferToThirdPerson := true } == 1
#guard titleSurvives { limitedBy7503 := true, goodsStopped := true } == 0
#guard titleSurvives { dulyNegotiated := false, breachOfDuty := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- duly negotiated (P01 P02 P03): title to document and goods
#guard (acquiresTitle {} == 1)

-- not negotiable (P01): must be negotiable
#guard (acquiresTitle {isNegotiable := false} == 0)

-- not duly negotiated (P01): must be duly negotiated
#guard (acquiresTitle {dulyNegotiated := false} == 0)

-- limited by 7205 (P01): subject to 7205
#guard (acquiresTitle {limitedBy7205 := true} == 0)

-- limited by 7503 (P01): subject to 7503
#guard (acquiresTitle {limitedBy7503 := true} == 0)

-- ordinary obligation (P04): direct obligation of issuer
#guard (obligationAcquired {} == 1)

-- unaccepted delivery order (P04): only obligation to procure acceptance
#guard (obligationAcquired {isDeliveryOrder := true, baileeAccepted := false} == 2)

-- delivery order not duly negotiated (P01 P04): nothing acquired
#guard (obligationAcquired {dulyNegotiated := false, isDeliveryOrder := true} == 0)

-- not negotiable obligation (P01 P04): nothing acquired
#guard (obligationAcquired {isNegotiable := false} == 0)

-- goods stopped (P05): not defeated by stoppage
#guard (titleSurvives {goodsStopped := true} == 1)

-- surrender and breach (P05 P06): not defeated or impaired
#guard (titleSurvives {baileeSurrendered := true, breachOfDuty := true} == 1)

-- theft and prior transfer (P07 P08): not impaired
#guard (titleSurvives {deprivedOfDocument := true, previousTransferToThirdPerson := true} == 1)

-- 7503 with stoppage (P05): subject to 7503
#guard (titleSurvives {limitedBy7503 := true, goodsStopped := true} == 0)

-- not duly negotiated, stoppage (P05): not acquired
#guard (titleSurvives {dulyNegotiated := false, goodsStopped := true} == 0)

-- 7205 limited (P01 P05): not acquired
#guard (titleSurvives {limitedBy7205 := true} == 0)

-- no adverse facts (P05): acquired and survives
#guard (titleSurvives {} == 1)

-- all adverse facts, title (P01 P05 P06 P07 P08): still acquires title
#guard (acquiresTitle {goodsStopped := true, baileeSurrendered := true, breachOfDuty := true, deprivedOfDocument := true, previousTransferToThirdPerson := true} == 1)

-- all adverse facts survive (P05 P06 P07 P08): none defeat title
#guard (titleSurvives {goodsStopped := true, baileeSurrendered := true, breachOfDuty := true, deprivedOfDocument := true, previousTransferToThirdPerson := true} == 1)

-- unaccepted delivery order title (P01 P04): delivery order status doesn't affect title
#guard (acquiresTitle {isDeliveryOrder := true, goodsStopped := true} == 1)

end CaliforniaLaw.COM.S7502
