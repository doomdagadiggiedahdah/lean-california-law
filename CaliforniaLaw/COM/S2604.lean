/-!
# Commercial Code § 2604

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Subject to the provisions of the immediately preceding section on perishables if the seller gives no instructions within a reasonable time after notification of rejection the buyer may store the rejected goods for the seller’s account or reship them to him or resell them for the seller’s account with reimbursement as provided in the preceding section.

**P02** Such action is not acceptance or conversion.
-/

/-!
## Choices made where the text is open

- "Subject to the provisions of the preceding section on perishables": I read it as the perishables section governing instead (header field), so this section gives no permission then. Please confirm.
- What is a "reasonable time" for seller instructions is left to the caller (header field sellerGaveInstructionsInTime); a seller who instructs late is treated as having given no timely instructions only if the caller sets the field false.
- P02 (not acceptance or conversion) is not modelled, as the header has no field for it.
-/

/-!
## Points a checker marked as unclear or missing

- 'Subject to the ... preceding section on perishables' is modelled as switching this section off whenever that section governs; a fair reading.
- P02 (such action is not acceptance or conversion) and the reimbursement terms are not modelled as outputs.
-/

namespace CaliforniaLaw.COM.S2604

/-- Facts about rejected goods (COM 2604). -/
structure Case where
  /-- The buyer has rejected the goods (P01). -/
  goodsRejected : Bool := false
  /-- The buyer notified the seller of the rejection (P01). -/
  sellerNotifiedOfRejection : Bool := false
  /-- The seller gave instructions within a reasonable time after notification (P01). -/
  sellerGaveInstructionsInTime : Bool := false
  /-- The goods are perishable or threaten to decline in value speedily, so the preceding section on perishables governs instead (P01). -/
  perishableSectionGoverns : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the buyer may store the rejected goods for the seller's account, reship them to the seller,
or resell them for the seller's account under this section, else 0. Such action is not acceptance or
conversion (P02). Does NOT cover reimbursement amounts or perishable goods rules. -/
-- "Subject to the provisions of the immediately preceding section on perishables if the seller
-- gives no instructions within a reasonable time after notification of rejection the buyer may
-- store the rejected goods for the seller's account or reship them to him or resell them..."
-- Plainest reading: all of rejected, notified, no timely instructions, and the perishables
-- section not governing.
def buyerMayStoreReshipOrResell (c : Case) : Nat :=
  if c.goodsRejected && c.sellerNotifiedOfRejection && !c.sellerGaveInstructionsInTime
      && !c.perishableSectionGoverns then 1 else 0

#guard buyerMayStoreReshipOrResell { goodsRejected := true, sellerNotifiedOfRejection := true } == 1
#guard buyerMayStoreReshipOrResell { goodsRejected := true, sellerNotifiedOfRejection := true, sellerGaveInstructionsInTime := true } == 0
#guard buyerMayStoreReshipOrResell { goodsRejected := true, sellerNotifiedOfRejection := true, perishableSectionGoverns := true } == 0
#guard buyerMayStoreReshipOrResell { goodsRejected := true } == 0
#guard buyerMayStoreReshipOrResell { sellerNotifiedOfRejection := true } == 0
#guard buyerMayStoreReshipOrResell {} == 0
#guard buyerMayStoreReshipOrResell { goodsRejected := true, sellerNotifiedOfRejection := true, sellerGaveInstructionsInTime := true, perishableSectionGoverns := true } == 0
#guard buyerMayStoreReshipOrResell { goodsRejected := true, sellerNotifiedOfRejection := true, sellerGaveInstructionsInTime := false, perishableSectionGoverns := false } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- rejected, notified, no instructions (P01 P02): seller gave no instructions in reasonable time
#guard (buyerMayStoreReshipOrResell {goodsRejected := true, sellerNotifiedOfRejection := true} == 1)

-- seller gave instructions (P01): only if no instructions given
#guard (buyerMayStoreReshipOrResell {goodsRejected := true, sellerNotifiedOfRejection := true, sellerGaveInstructionsInTime := true} == 0)

-- perishable section governs (P01): subject to the section on perishables
#guard (buyerMayStoreReshipOrResell {goodsRejected := true, sellerNotifiedOfRejection := true, perishableSectionGoverns := true} == 0)

-- not notified (P01): time runs after notification of rejection
#guard (buyerMayStoreReshipOrResell {goodsRejected := true, sellerNotifiedOfRejection := false} == 0)

-- not rejected (P01): applies to rejected goods
#guard (buyerMayStoreReshipOrResell {goodsRejected := false, sellerNotifiedOfRejection := true} == 0)

-- nothing (P01): no rejection
#guard (buyerMayStoreReshipOrResell {} == 0)

-- instructions and perishable (P01): both bars
#guard (buyerMayStoreReshipOrResell {goodsRejected := true, sellerNotifiedOfRejection := true, sellerGaveInstructionsInTime := true, perishableSectionGoverns := true} == 0)

-- not notified and perishable (P01): no notification
#guard (buyerMayStoreReshipOrResell {goodsRejected := true, sellerNotifiedOfRejection := false, perishableSectionGoverns := true} == 0)

-- not rejected, instructions (P01): no rejection
#guard (buyerMayStoreReshipOrResell {goodsRejected := false, sellerNotifiedOfRejection := true, sellerGaveInstructionsInTime := true} == 0)

-- not rejected, not notified, nothing else (P01): no rejection
#guard (buyerMayStoreReshipOrResell {goodsRejected := false, sellerNotifiedOfRejection := false, sellerGaveInstructionsInTime := false, perishableSectionGoverns := false} == 0)

-- explicit falses, rejected and notified (P01 P02): all conditions met
#guard (buyerMayStoreReshipOrResell {goodsRejected := true, sellerNotifiedOfRejection := true, sellerGaveInstructionsInTime := false, perishableSectionGoverns := false} == 1)

-- not notified, instructions (P01): no notification and instructions
#guard (buyerMayStoreReshipOrResell {goodsRejected := true, sellerNotifiedOfRejection := false, sellerGaveInstructionsInTime := true} == 0)

end CaliforniaLaw.COM.S2604
