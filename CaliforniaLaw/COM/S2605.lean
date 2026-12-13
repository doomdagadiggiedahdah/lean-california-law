/-!
# Commercial Code § 2605

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 42 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (1) The buyer’s failure to state in connection with rejection a particular defect which is ascertainable by reasonable inspection precludes him from relying on the unstated defect to justify rejection or to establish breach

**P02** (a) Where the seller could have cured it if stated seasonably; or

**P03** (b) Between merchants when the seller has after rejection made a request in writing for a full and final written statement of all defects on which the buyer proposes to
rely.

**P04** (2) Payment against documents made without reservation of rights precludes recovery of the payment for defects apparent in the documents.
-/

/-!
## Choices made where the text is open

- P02 and P03 are read as alternatives (either suffices) and both are conditions on top of P01 (defect unstated and ascertainable).
- P03 ("between merchants") is modelled with bothMerchants plus the written request; the header has no timing field for "after rejection" or "seasonably", so those come from the Booleans.
- Whether a defect was stated "in connection with rejection" and whether it is "ascertainable by reasonable inspection" are taken from the header Booleans.
- The text of P04 does not say which party can be precluded or whether the payment preclusion bars other remedies; only recovery of the payment is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- the requirement that the seller's written request came 'after rejection' is folded into sellerRequestedFullFinalStatementInWriting.
-/

namespace CaliforniaLaw.COM.S2605

/-- Facts about a buyer's rejection and about payment against documents (P01-P04). -/
structure Case where
  /-- The buyer stated the particular defect in connection with the rejection (P01). -/
  defectStatedAtRejection : Bool := false
  /-- The defect is ascertainable by reasonable inspection (P01). -/
  defectAscertainableByReasonableInspection : Bool := false
  /-- The seller could have cured the defect had it been stated seasonably (P02). -/
  sellerCouldHaveCured : Bool := false
  /-- Both buyer and seller are merchants (P03). -/
  bothMerchants : Bool := false
  /-- After rejection the seller requested in writing a full and final written statement of all defects the buyer proposes to rely on (P03). -/
  sellerRequestedFullFinalStatementInWriting : Bool := false
  /-- Payment was made against documents (P04). -/
  paidAgainstDocuments : Bool := false
  /-- The payment was made with a reservation of rights (P04). -/
  rightsReserved : Bool := false
  /-- The defect is apparent in the documents (P04). -/
  defectApparentInDocuments : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the buyer is precluded from relying on the unstated defect to justify rejection or establish breach (P01-P03), else 0. -/
-- "The buyer's failure to state in connection with rejection a particular defect which is
-- ascertainable by reasonable inspection precludes him from relying on the unstated defect ...
-- (a) Where the seller could have cured it if stated seasonably; or (b) Between merchants when
-- the seller has after rejection made a request in writing for a full and final written
-- statement of all defects on which the buyer proposes to rely."
-- Reading: failure + ascertainable, AND either (a) or (b).
def buyerPrecludedFromUnstatedDefect (c : Case) : Nat :=
  if !c.defectStatedAtRejection && c.defectAscertainableByReasonableInspection
      && (c.sellerCouldHaveCured
          || (c.bothMerchants && c.sellerRequestedFullFinalStatementInWriting))
  then 1 else 0

/-- 1 if payment against documents precludes recovery of the payment for the defect (P04), else 0. -/
-- "Payment against documents made without reservation of rights precludes recovery of the
-- payment for defects apparent in the documents."
def paymentRecoveryPrecluded (c : Case) : Nat :=
  if c.paidAgainstDocuments && !c.rightsReserved && c.defectApparentInDocuments then 1 else 0

#guard buyerPrecludedFromUnstatedDefect { defectAscertainableByReasonableInspection := true, sellerCouldHaveCured := true } = 1
#guard buyerPrecludedFromUnstatedDefect { defectAscertainableByReasonableInspection := true, sellerCouldHaveCured := true, defectStatedAtRejection := true } = 0
#guard buyerPrecludedFromUnstatedDefect { defectAscertainableByReasonableInspection := false, sellerCouldHaveCured := true } = 0
#guard buyerPrecludedFromUnstatedDefect { defectAscertainableByReasonableInspection := true } = 0
#guard buyerPrecludedFromUnstatedDefect { defectAscertainableByReasonableInspection := true, bothMerchants := true, sellerRequestedFullFinalStatementInWriting := true } = 1
#guard buyerPrecludedFromUnstatedDefect { defectAscertainableByReasonableInspection := true, bothMerchants := true } = 0
#guard buyerPrecludedFromUnstatedDefect { defectAscertainableByReasonableInspection := true, sellerRequestedFullFinalStatementInWriting := true } = 0
#guard paymentRecoveryPrecluded { paidAgainstDocuments := true, defectApparentInDocuments := true } = 1
#guard paymentRecoveryPrecluded { paidAgainstDocuments := true, defectApparentInDocuments := true, rightsReserved := true } = 0
#guard paymentRecoveryPrecluded { paidAgainstDocuments := true, defectApparentInDocuments := false } = 0
#guard paymentRecoveryPrecluded { paidAgainstDocuments := false, defectApparentInDocuments := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unstated, ascertainable, curable (P01 P02): (a) applies
#guard (buyerPrecludedFromUnstatedDefect {defectAscertainableByReasonableInspection := true, sellerCouldHaveCured := true} == 1)

-- defect stated (P01): only unstated defects are barred
#guard (buyerPrecludedFromUnstatedDefect {defectStatedAtRejection := true, defectAscertainableByReasonableInspection := true, sellerCouldHaveCured := true} == 0)

-- not ascertainable (P01): defect must be ascertainable by reasonable inspection
#guard (buyerPrecludedFromUnstatedDefect {defectAscertainableByReasonableInspection := false, sellerCouldHaveCured := true, bothMerchants := true, sellerRequestedFullFinalStatementInWriting := true} == 0)

-- merchants with written request (P01 P03): (b) applies
#guard (buyerPrecludedFromUnstatedDefect {defectAscertainableByReasonableInspection := true, bothMerchants := true, sellerRequestedFullFinalStatementInWriting := true} == 1)

-- merchants, no request, not curable (P03): neither (a) nor (b)
#guard (buyerPrecludedFromUnstatedDefect {defectAscertainableByReasonableInspection := true, bothMerchants := true} == 0)

-- request but not both merchants (P03): (b) only between merchants
#guard (buyerPrecludedFromUnstatedDefect {defectAscertainableByReasonableInspection := true, sellerRequestedFullFinalStatementInWriting := true} == 0)

-- ascertainable, neither condition (P01): neither (a) nor (b)
#guard (buyerPrecludedFromUnstatedDefect {defectAscertainableByReasonableInspection := true} == 0)

-- stated, merchants request and curable (P01): defect was stated
#guard (buyerPrecludedFromUnstatedDefect {defectStatedAtRejection := true, defectAscertainableByReasonableInspection := true, sellerCouldHaveCured := true, bothMerchants := true, sellerRequestedFullFinalStatementInWriting := true} == 0)

-- both (a) and (b) (P02 P03): either suffices
#guard (buyerPrecludedFromUnstatedDefect {defectAscertainableByReasonableInspection := true, sellerCouldHaveCured := true, bothMerchants := true, sellerRequestedFullFinalStatementInWriting := true} == 1)

-- defaults, preclusion (P01): not ascertainable
#guard (buyerPrecludedFromUnstatedDefect {} == 0)

-- payment without reservation, apparent defect (P04): P04 applies
#guard (paymentRecoveryPrecluded {paidAgainstDocuments := true, rightsReserved := false, defectApparentInDocuments := true} == 1)

-- payment with reservation (P04): rights reserved
#guard (paymentRecoveryPrecluded {paidAgainstDocuments := true, rightsReserved := true, defectApparentInDocuments := true} == 0)

-- defect not apparent (P04): only defects apparent in the documents
#guard (paymentRecoveryPrecluded {paidAgainstDocuments := true, defectApparentInDocuments := false} == 0)

-- not paid against documents (P04): only payment against documents
#guard (paymentRecoveryPrecluded {paidAgainstDocuments := false, defectApparentInDocuments := true} == 0)

-- defaults, payment (P04): no payment against documents
#guard (paymentRecoveryPrecluded {} == 0)

end CaliforniaLaw.COM.S2605
