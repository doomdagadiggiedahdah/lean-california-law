/-!
# Commercial Code § 5112

Status: **passed**

## The law

Stats. 1996, Ch. 176, Sec. 7 (SB 1599, 1995-96 session). In force from 1997-01-01.

**P01** (a) Except as otherwise provided in Section 5113, unless a letter of credit provides that it is transferable, the right of a beneficiary to draw or otherwise demand performance under a letter of credit may not be transferred.

**P02** (b) Even if a letter of credit provides that it is transferable, the issuer may refuse to recognize or carry out a transfer if:

**P03** (1) the transfer would violate applicable law; or

**P04** (2) the transferor or transferee has failed to comply with any requirement stated in the letter of credit or any other requirement relating to transfer imposed by the issuer which is within the standard practice referred to in subdivision (e) of Section 5108 or is otherwise reasonable under the circumstances.
-/

/-!
## Choices made where the text is open

- P04 "any requirement stated in the letter of credit or any other requirement ... imposed by the issuer which is within the standard practice ... or is otherwise reasonable": I read the "standard practice or reasonable" qualifier as attaching only to the issuer-imposed requirement. It could also be read as qualifying requirements stated in the credit. Please confirm.
- P01 says a credit that is not transferable cannot be transferred, but does not say outright that a transferable one always can be; I took "provides transferable OR Section 5113 allows" as the answer, subject to the issuer's right to refuse in P02.
- P04 whether a requirement is "standard practice" or "reasonable" is a judgment left to a court; the header supplies it as one yes/no.
- issuerMayRefuse when the letter of credit does not provide that it is transferable: (b) only speaks to transferable credits.
- issuerMayRefuse when the transfer rests on Section 5113: governed by another section.
-/

namespace CaliforniaLaw.COM.S5112

/-- Facts about a letter of credit and a proposed transfer of the beneficiary's right to draw (P01-P04). -/
structure Case where
  /-- The letter of credit provides that it is transferable (P01, P02). -/
  providesTransferable : Bool := false
  /-- Section 5113 (a different section, not in this text) allows the transfer anyway; one yes/no (P01). -/
  section5113Allows : Bool := false
  /-- The transfer would violate applicable law (P03). -/
  violatesApplicableLaw : Bool := false
  /-- The transferor or transferee failed to comply with a transfer requirement stated in the letter of credit (P04). -/
  failedRequirementInCredit : Bool := false
  /-- The transferor or transferee failed to comply with a transfer requirement imposed by the issuer
  that is within standard practice under Section 5108(e) or is otherwise reasonable under the circumstances (P04). -/
  failedIssuerRequirementStandardOrReasonable : Bool := false
  deriving DecidableEq, Repr

/-- True if the beneficiary's right to draw may be transferred at all (P01). Does NOT cover whether the
issuer may refuse. -/
-- "Except as otherwise provided in Section 5113, unless a letter of credit provides that it is
-- transferable, the right of a beneficiary to draw or otherwise demand performance under a letter of
-- credit may not be transferred."
-- Reading: transferable if the credit says so, or if Section 5113 allows it; otherwise not.
def rightTransferable (c : Case) : Bool := c.providesTransferable || c.section5113Allows

/-- True if the issuer may refuse to recognize or carry out the transfer (P02-P04), given the credit
provides it is transferable. Does NOT cover transfers under Section 5113. -/
-- "Even if a letter of credit provides that it is transferable, the issuer may refuse ... if:
-- (1) the transfer would violate applicable law; or (2) the transferor or transferee has failed to
-- comply with any requirement stated in the letter of credit or any other requirement relating to
-- transfer imposed by the issuer which is within the standard practice ... or is otherwise reasonable
-- under the circumstances."
-- Reading: (1) OR (2); in (2) the "standard practice / reasonable" qualifier attaches only to the
-- issuer-imposed requirement, not to one stated in the credit.
def issuerMayRefuse (c : Case) : Bool :=
  c.violatesApplicableLaw
    || c.failedRequirementInCredit
    || c.failedIssuerRequirementStandardOrReasonable

#guard rightTransferable {} == false
#guard rightTransferable { providesTransferable := true } == true
#guard rightTransferable { section5113Allows := true } == true
#guard rightTransferable { providesTransferable := true, section5113Allows := true } == true
#guard issuerMayRefuse { providesTransferable := true } == false
#guard issuerMayRefuse { providesTransferable := true, violatesApplicableLaw := true } == true
#guard issuerMayRefuse { providesTransferable := true, failedRequirementInCredit := true } == true
#guard issuerMayRefuse { providesTransferable := true, failedIssuerRequirementStandardOrReasonable := true } == true
#guard issuerMayRefuse { providesTransferable := true, violatesApplicableLaw := true, failedRequirementInCredit := true } == true
#guard issuerMayRefuse {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not transferable, no 5113 (P01): right may not be transferred unless the credit provides it is transferable
#guard (rightTransferable {} == false)

-- credit says transferable (P01): credit provides transferability
#guard (rightTransferable {providesTransferable := true} == true)

-- Section 5113 allows (P01): except as otherwise provided in 5113
#guard (rightTransferable {section5113Allows := true} == true)

-- both transferable and 5113 (P01): either suffices
#guard (rightTransferable {providesTransferable := true, section5113Allows := true} == true)

-- transferable but violates law: still transferable (P01 P03): issuer refusal is a separate question
#guard (rightTransferable {providesTransferable := true, violatesApplicableLaw := true} == true)

-- not transferable, violation flags irrelevant (P01): no transferability provision and no 5113
#guard (rightTransferable {violatesApplicableLaw := true, failedRequirementInCredit := true} == false)

-- transferable, no grounds to refuse (P02): none of the listed grounds
#guard (issuerMayRefuse {providesTransferable := true} == false)

-- transferable, violates law (P02 P03): would violate applicable law
#guard (issuerMayRefuse {providesTransferable := true, violatesApplicableLaw := true} == true)

-- transferable, failed credit requirement (P02 P04): failed requirement stated in the letter of credit
#guard (issuerMayRefuse {providesTransferable := true, failedRequirementInCredit := true} == true)

-- transferable, failed issuer requirement (P02 P04): failed reasonable / standard-practice issuer requirement
#guard (issuerMayRefuse {providesTransferable := true, failedIssuerRequirementStandardOrReasonable := true} == true)

-- transferable, all grounds (P02 P03 P04): any ground suffices
#guard (issuerMayRefuse {providesTransferable := true, violatesApplicableLaw := true, failedRequirementInCredit := true, failedIssuerRequirementStandardOrReasonable := true} == true)

-- transferable, two P04 grounds (P02 P04): P04 met
#guard (issuerMayRefuse {providesTransferable := true, failedRequirementInCredit := true, failedIssuerRequirementStandardOrReasonable := true} == true)

-- transferable, law and credit requirement (P02 P03 P04): either ground
#guard (issuerMayRefuse {providesTransferable := true, violatesApplicableLaw := true, failedRequirementInCredit := true} == true)

end CaliforniaLaw.COM.S5112
