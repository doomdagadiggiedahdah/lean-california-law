/-!
# Code of Civil Procedure § 403.060

Status: **passed**

## The law

Stats. 2005, Ch. 75, Sec. 29 (AB 145, 2005-06 session). In force from 2006-01-01.

**P01** (a) For reclassification of a case from a limited civil case to an unlimited civil case, a fee shall be charged as provided in Section 70619 of the Government Code.

**P02** This reclassification fee shall be in addition to any other fee due for that appearance or filing in a limited civil case.

**P03** No additional amounts shall be charged for appearance or filing fees paid prior to reclassification.

**P04** After reclassification, the fees ordinarily charged in an unlimited case shall be charged.

**P05** (b) If a reclassification fee is required and is not paid at the time an amended complaint or other initial pleading, a cross-complaint, or a stipulation for reclassification is filed under Section 403.020, 403.030, or 403.050, the clerk shall not reclassify the case and the case shall remain and proceed as a limited civil case.

**P06** (c) No fee shall be charged for reclassification of a case from an unlimited civil case to a limited civil case.

**P07** The fees ordinarily required for filing or appearing in a limited civil case shall be charged at the time of filing a pleading that reclassifies the case.

**P08** Parties are not entitled to a refund of the difference between any fees previously paid for appearance or filing in an unlimited civil case and the fees due in a limited civil case.

**P09** After reclassification, the fees ordinarily charged in a limited civil case shall be charged.
-/

/-!
## Choices made where the text is open

- "A reclassification fee is required" (P05) is read as a fee amount greater than zero; a zero fee never blocks reclassification. Please confirm.
- P05 is applied only when the filing is one of the Section 403 filings; for other filings (isSection403Filing false) the section is silent and the rule lets the case be reclassified.
- When the fee is unpaid and the case is not reclassified, feeDueAtFilingCents still reports the full amount due (the fee is "due" even though unpaid); the text does not say whether the limited-case filing fee remains due.
- P08 is read to mean no refund is ever owed under this section, so refundOwedCents is always 0.
- Fees for the new classification after reclassification (P04, P09) are not modelled.
- Limited to unlimited where the reclassification fee is NOT paid at filing: whether `feeDueAtFilingCents` still includes the reclassification fee (it is "required" but the case stays limited under P05) or only the limited filing fee.
- Limited to unlimited, fee unpaid, but the filing is not one of the P05 listed filings (`isSection403Filing := false`): P05 does not literally apply, so whether the clerk reclassifies is not stated.
- Limited to unlimited where the Government Code fee is 0: whether a fee is "required" under P05, so whether non-payment blocks reclassification.
- Limited to unlimited: whether any refund could ever be owed; the section only denies refunds expressly for unlimited to limited (P08), and P03 speaks of not charging more, not of refunds.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats 'a reclassification fee is required' as a fee greater than 0. The amount comes from Gov Code 70619, which is outside this section.
- For a limited-to-unlimited filing that is not one of the listed 403.020/403.030/403.050 filings, the code reclassifies even without payment. P05 is silent for other filings.
- P04 and P09 (fees after reclassification) are not modelled, and nor is the amount of the Gov Code 70619 fee.
-/

namespace CaliforniaLaw.CCP.S403_060

/-- Direction of a reclassification (P01, P06). -/
inductive Direction where
  /-- No reclassification. -/
  | none
  /-- Limited civil case to unlimited civil case (P01). -/
  | limitedToUnlimited
  /-- Unlimited civil case to limited civil case (P06). -/
  | unlimitedToLimited
  deriving DecidableEq, Repr

/-- Facts about one reclassifying filing (P01-P09). -/
structure Case where
  /-- Direction of reclassification sought (P01, P06). -/
  direction : Direction := Direction.none
  /-- Reclassification fee in cents provided by Government Code Section 70619 (P01); looked up, not in this section. -/
  reclassificationFeeCents : Nat := 0
  /-- Fees in cents ordinarily required for the filing or appearance at issue in a limited civil case (P02, P07). -/
  limitedFilingFeeCents : Nat := 0
  /-- Fees in cents already paid earlier for appearance or filing in the case in its former classification (P03, P08). -/
  feesPaidBeforeCents : Nat := 0
  /-- The filing is an amended complaint or other initial pleading, a cross-complaint, or a stipulation for reclassification under Section 403.020, 403.030 or 403.050 (P05). -/
  isSection403Filing : Bool := true
  /-- The reclassification fee was paid when that filing was made (P05). -/
  reclassificationFeePaidWhenFiled : Bool := false
  deriving DecidableEq, Repr

/-- Total in cents due at the time of the reclassifying filing for the reclassification and that filing: for limited to unlimited, the reclassification fee plus the limited-case filing fee (P01, P02); for unlimited to limited, only the limited-case filing fee, with no reclassification fee (P06, P07); 0 if no reclassification. Earlier fees are not charged again (P03). Does not cover later fees. -/
-- "a fee shall be charged as provided in Section 70619 of the Government Code. This
-- reclassification fee shall be in addition to any other fee due for that appearance or filing in
-- a limited civil case. No additional amounts shall be charged for appearance or filing fees paid
-- prior to reclassification." (P01-P03)
-- "No fee shall be charged for reclassification of a case from an unlimited civil case to a
-- limited civil case. The fees ordinarily required for filing or appearing in a limited civil case
-- shall be charged at the time of filing a pleading that reclassifies the case." (P06-P07)
def feeDueAtFilingCents (c : Case) : Nat :=
  match c.direction with
  | Direction.none => 0
  | Direction.limitedToUnlimited => c.reclassificationFeeCents + c.limitedFilingFeeCents
  | Direction.unlimitedToLimited => c.limitedFilingFeeCents

/-- 1 if the clerk may reclassify the case, 0 if it remains as it was (P05, P06). -/
-- "If a reclassification fee is required and is not paid at the time an amended complaint or
-- other initial pleading, a cross-complaint, or a stipulation for reclassification is filed under
-- Section 403.020, 403.030, or 403.050, the clerk shall not reclassify the case and the case
-- shall remain and proceed as a limited civil case." Applies to limited-to-unlimited only;
-- "required" read as a reclassification fee greater than zero. No fee for unlimited to limited (P06).
def caseIsReclassified (c : Case) : Nat :=
  match c.direction with
  | Direction.none => 0
  | Direction.unlimitedToLimited => 1
  | Direction.limitedToUnlimited =>
    if c.reclassificationFeeCents > 0 && c.isSection403Filing && !c.reclassificationFeePaidWhenFiled
    then 0 else 1

/-- Refund in cents owed to the parties of fees previously paid on reclassification (P08). Does not cover errors or overpayment. -/
-- "Parties are not entitled to a refund of the difference between any fees previously paid for
-- appearance or filing in an unlimited civil case and the fees due in a limited civil case."
def refundOwedCents (c : Case) : Nat := 0

#guard feeDueAtFilingCents { direction := Direction.limitedToUnlimited, reclassificationFeeCents := 1000, limitedFilingFeeCents := 435 } = 1435
#guard feeDueAtFilingCents { direction := Direction.limitedToUnlimited, reclassificationFeeCents := 1000, limitedFilingFeeCents := 435, feesPaidBeforeCents := 9999 } = 1435
#guard feeDueAtFilingCents { direction := Direction.unlimitedToLimited, reclassificationFeeCents := 1000, limitedFilingFeeCents := 435 } = 435
#guard feeDueAtFilingCents { direction := Direction.none, reclassificationFeeCents := 1000, limitedFilingFeeCents := 435 } = 0
#guard feeDueAtFilingCents { direction := Direction.limitedToUnlimited } = 0
#guard caseIsReclassified { direction := Direction.limitedToUnlimited, reclassificationFeeCents := 1000, reclassificationFeePaidWhenFiled := true } = 1
#guard caseIsReclassified { direction := Direction.limitedToUnlimited, reclassificationFeeCents := 1000, reclassificationFeePaidWhenFiled := false } = 0
#guard caseIsReclassified { direction := Direction.limitedToUnlimited, reclassificationFeeCents := 1, reclassificationFeePaidWhenFiled := false } = 0
#guard caseIsReclassified { direction := Direction.limitedToUnlimited, reclassificationFeeCents := 0, reclassificationFeePaidWhenFiled := false } = 1
#guard caseIsReclassified { direction := Direction.unlimitedToLimited, reclassificationFeePaidWhenFiled := false } = 1
#guard caseIsReclassified { direction := Direction.none } = 0
#guard refundOwedCents { direction := Direction.unlimitedToLimited, feesPaidBeforeCents := 5000, limitedFilingFeeCents := 435 } = 0
#guard refundOwedCents {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- L to U, fee paid: reclass fee plus limited filing fee (P01 P02): reclassification fee is in addition to the fee due for that filing in a limited case: 15000 + 22500 = 37500
#guard (feeDueAtFilingCents {direction := Direction.limitedToUnlimited, reclassificationFeeCents := 15000, limitedFilingFeeCents := 22500, reclassificationFeePaidWhenFiled := true} == 37500)

-- L to U, earlier fees not charged again (P01 P02 P03): no additional amounts for fees paid prior to reclassification; earlier payments neither add nor subtract
#guard (feeDueAtFilingCents {direction := Direction.limitedToUnlimited, reclassificationFeeCents := 15000, limitedFilingFeeCents := 22500, feesPaidBeforeCents := 37000, reclassificationFeePaidWhenFiled := true} == 37500)

-- L to U, zero limited filing fee (P01 P02): only the reclassification fee: 15000 + 0
#guard (feeDueAtFilingCents {direction := Direction.limitedToUnlimited, reclassificationFeeCents := 15000, limitedFilingFeeCents := 0, reclassificationFeePaidWhenFiled := true} == 15000)

-- U to L: only limited filing fee (P06 P07): no fee for reclassification to limited; ordinary limited filing fee is charged at filing
#guard (feeDueAtFilingCents {direction := Direction.unlimitedToLimited, reclassificationFeeCents := 15000, limitedFilingFeeCents := 22500} == 22500)

-- U to L with earlier unlimited fees paid (P06 P07 P08): limited filing fee still charged; earlier payments don't offset it
#guard (feeDueAtFilingCents {direction := Direction.unlimitedToLimited, reclassificationFeeCents := 15000, limitedFilingFeeCents := 22500, feesPaidBeforeCents := 43500} == 22500)

-- No reclassification: nothing due (P01 P06): defined as 0 when no reclassification
#guard (feeDueAtFilingCents {direction := Direction.none, reclassificationFeeCents := 15000, limitedFilingFeeCents := 22500} == 0)

-- L to U, fee paid: reclassified (P01 P05): fee paid at filing, so P05 bar does not apply
#guard (caseIsReclassified {direction := Direction.limitedToUnlimited, reclassificationFeeCents := 15000, isSection403Filing := true, reclassificationFeePaidWhenFiled := true} == 1)

-- L to U, fee not paid with 403 filing: stays limited (P05): fee required and unpaid when filing made; clerk shall not reclassify
#guard (caseIsReclassified {direction := Direction.limitedToUnlimited, reclassificationFeeCents := 15000, isSection403Filing := true, reclassificationFeePaidWhenFiled := false} == 0)

-- L to U, fee 1 cent unpaid: stays limited (P05): any required fee unpaid bars reclassification
#guard (caseIsReclassified {direction := Direction.limitedToUnlimited, reclassificationFeeCents := 1, isSection403Filing := true, reclassificationFeePaidWhenFiled := false} == 0)

-- U to L, fee flag unpaid: still reclassified (P05 P06): no reclassification fee is required for unlimited to limited, so P05 condition 'if a fee is required' fails
#guard (caseIsReclassified {direction := Direction.unlimitedToLimited, reclassificationFeeCents := 15000, isSection403Filing := true, reclassificationFeePaidWhenFiled := false} == 1)

-- U to L, fee flag paid: reclassified (P06): no fee needed; reclassification proceeds
#guard (caseIsReclassified {direction := Direction.unlimitedToLimited, reclassificationFeeCents := 15000, reclassificationFeePaidWhenFiled := true} == 1)

-- No reclassification sought: 0 (P05 P06): nothing to reclassify; case remains as it was
#guard (caseIsReclassified {direction := Direction.none, reclassificationFeeCents := 15000, reclassificationFeePaidWhenFiled := true} == 0)

-- U to L, no refund of difference (P08): parties not entitled to refund of difference between unlimited fees paid and limited fees
#guard (refundOwedCents {direction := Direction.unlimitedToLimited, limitedFilingFeeCents := 22500, feesPaidBeforeCents := 43500} == 0)

-- U to L, paid before exactly equals limited fee: no refund (P08): no difference and no refund right anyway
#guard (refundOwedCents {direction := Direction.unlimitedToLimited, limitedFilingFeeCents := 22500, feesPaidBeforeCents := 22500} == 0)

-- U to L, paid before one over limited fee: no refund (P08): difference of 1 cent still not refunded
#guard (refundOwedCents {direction := Direction.unlimitedToLimited, limitedFilingFeeCents := 22500, feesPaidBeforeCents := 22501} == 0)

-- No reclassification: no refund (P08): no reclassification, nothing in the section gives a refund
#guard (refundOwedCents {direction := Direction.none, feesPaidBeforeCents := 43500} == 0)

end CaliforniaLaw.CCP.S403_060
