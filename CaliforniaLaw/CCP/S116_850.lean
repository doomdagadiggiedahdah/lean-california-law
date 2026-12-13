/-!
# Code of Civil Procedure § 116.850

Status: **passed**

## The law

Stats. 1991, Ch. 915, Sec. 31 (SB 771, 1991-92 session). In force from 1992-01-01.

**P01** (a) If full payment of the judgment is made to the judgment creditor or to the judgment creditor’s assignee of record, then immediately upon receipt of payment, the judgment creditor or assignee shall file with the clerk of the court an acknowledgment of satisfaction of the judgment.

**P02** (b) Any judgment creditor or assignee of record who, after receiving full payment of the judgment and written demand by the judgment debtor, fails without good cause to execute and file an acknowledgment of satisfaction of the judgment with the clerk of the court in which the
judgment is entered within 14 days after receiving the request, is liable to the judgment debtor or the judgment debtor’s grantees or heirs for all damages sustained by reason of the failure and, in addition, the sum of fifty dollars ($50).

**P03** (c) The clerk of the court shall enter a satisfaction of judgment at the request of the judgment debtor if the judgment debtor either (1) establishes a rebuttable presumption of full payment under subdivision (d), or (2) establishes a rebuttable presumption of partial payment under subdivision (d) and complies with subdivision (c) of Section 116.860.

**P04** (d) A rebuttable presumption of full or partial payment of the judgment, whichever is applicable, is created if the judgment debtor files both of the following with the clerk of the court in which the judgment was entered:

**P05** (1) Either a canceled check or money order for the full or partial amount of the judgment written by the judgment debtor after judgment and made payable to and endorsed by the judgment creditor, or a cash receipt for the full or partial amount of the judgment written by the judgment debtor after judgment and signed by the judgment creditor.

**P06** (2) A declaration stating that (A) the judgment debtor has made full or partial payment of the judgment including accrued interest and costs; (B) the judgment creditor has been requested to file an acknowledgment of satisfaction of the judgment and refuses to do so, or refuses to accept subsequent payments, or the present address of the judgment creditor is unknown; and (C) the documents identified in and accompanying the declaration constitute evidence of the judgment creditor’s receipt of full or partial payment.
-/

/-!
## Choices made where the text is open

- P01 says the creditor must file "immediately upon receipt of payment", but P02 only imposes liability after a written demand and 14 days. I modelled liability only under P02 and did not model P01 as a separate duty. Is there a separate consequence for not filing immediately?
- P02: filing on day 14 is read as in time ("within 14 days"); day 15 or never is a failure. The day count is taken from the header (from the later of payment and demand).
- P02: the header has one claimant flag; I return 0 if the claimant is not the debtor, grantee or heir.
- P02: "all damages sustained" is taken as the header's damagesSustainedCents, with no check that they are caused by the failure.
- P04-P06: a proof document counts only if kind is not none and amount is not noDocument; the header allows inconsistent combinations and I treat either one missing as no document.
- P06: the declaration requirement (B) is read as satisfied if any one of the three alternatives is stated (one yes/no field in the header).
-/

/-!
## Points a checker marked as unclear or missing

- the 14 days are counted from the later of full payment and receipt of the written demand. The text says 'within 14 days after receiving the request', after both have occurred, so this is a fair reading.
- proofPayableAndEndorsedOrSigned merges 'payable to and endorsed by' into one flag. This is acceptable as long as callers set it only when both hold.
- the P01 duty to file immediately on full payment, with no demand, is not modeled. Only the P02 liability is.
-/

namespace CaliforniaLaw.CCP.S116_850

/-- What amount the debtor's proof document (check, money order or cash receipt) shows (P05). -/
inductive PaidAmount where
  /-- Debtor filed no such document. -/
  | noDocument
  /-- Document is for less than the full amount of the judgment. -/
  | lessThanFull
  /-- Document is for the full amount of the judgment. -/
  | full
  deriving DecidableEq, Repr

/-- Kind of proof document the judgment debtor filed (P05). -/
inductive ProofKind where
  /-- None filed. -/
  | none
  /-- A canceled check or money order. -/
  | checkOrMoneyOrder
  /-- A cash receipt. -/
  | cashReceipt
  deriving DecidableEq, Repr

/-- One judgment that has been paid, as seen by the creditor and by the clerk. -/
structure Case where
  /-- Full payment of the judgment was made to the creditor or the creditor's assignee of record (P01, P02). -/
  fullPaymentReceived : Bool := false
  /-- The judgment debtor made a written demand for an acknowledgment of satisfaction (P02). -/
  writtenDemandMade : Bool := false
  /-- Days, counted from the later of (receipt of full payment) and (receipt of the written demand),
      until the creditor or assignee executed and filed the acknowledgment of satisfaction with the
      clerk of the court that entered the judgment; none if never filed (P02). -/
  daysToFileAcknowledgment : Option Nat := none
  /-- The creditor or assignee had good cause for not filing within 14 days (P02). -/
  goodCauseForNotFiling : Bool := false
  /-- The person claiming damages is the judgment debtor or the debtor's grantee or heir (P02). -/
  claimantIsDebtorOrGranteeOrHeir : Bool := true
  /-- Damages actually sustained, in cents, by reason of the failure to file (P02). -/
  damagesSustainedCents : Nat := 0
  /-- Kind of proof document the debtor filed with the clerk (P05). -/
  proofKind : ProofKind := ProofKind.none
  /-- Amount shown by that document relative to the judgment (P05). -/
  proofAmount : PaidAmount := PaidAmount.noDocument
  /-- The check, money order or receipt was written by the debtor after judgment (P05). -/
  proofWrittenByDebtorAfterJudgment : Bool := false
  /-- A check or money order is payable to and endorsed by the creditor, or a cash receipt is signed
      by the creditor (P05). -/
  proofPayableAndEndorsedOrSigned : Bool := false
  /-- The debtor also filed a declaration stating payment of the judgment including accrued
      interest and costs (P06 (A)). -/
  declarationStatesPayment : Bool := false
  /-- The declaration states the creditor was asked to file an acknowledgment and refuses, or
      refuses later payments, or the creditor's address is unknown (P06 (B)). -/
  declarationStatesRequestRefusedOrAddressUnknown : Bool := false
  /-- The declaration states the accompanying documents are evidence of the creditor's receipt of
      payment (P06 (C)). -/
  declarationStatesDocumentsAreEvidence : Bool := false
  /-- For payment of less than the full amount only: the debtor complies with subdivision (c) of Section 116.860
      (decided by that section) (P03). -/
  complies116_860c : Bool := false
  deriving DecidableEq, Repr

/-- Amount in cents the creditor or assignee owes the debtor (or grantees or heirs) under the
    section for failing to file: damages sustained plus 5000 (the $50), or 0 if not liable (P02). A
    filing later than 14 days does not cure the failure. It does NOT cover attorney fees or other
    remedies. -/
-- "Any judgment creditor or assignee of record who, after receiving full payment of the judgment
-- and written demand by the judgment debtor, fails without good cause to execute and file an
-- acknowledgment of satisfaction ... within 14 days after receiving the request, is liable to the
-- judgment debtor or the judgment debtor's grantees or heirs for all damages sustained by reason of
-- the failure and, in addition, the sum of fifty dollars ($50)."
-- Reading: filing on day 14 or earlier is in time; filing on day 15 or later, or never, is a failure.
def creditorLiabilityCents (c : Case) : Nat :=
  let late : Bool :=
    match c.daysToFileAcknowledgment with
    | none => true
    | some d => decide (d > 14)
  if c.fullPaymentReceived && c.writtenDemandMade && late && !c.goodCauseForNotFiling
      && c.claimantIsDebtorOrGranteeOrHeir
  then c.damagesSustainedCents + 5000 else 0

/-- A presumption of payment arises: proof document and full declaration filed (P04-P06). -/
-- "A rebuttable presumption of full or partial payment ... is created if the judgment debtor files
-- both of the following ..." (1) check/money order/cash receipt written by the debtor after judgment,
-- endorsed or signed by the creditor; (2) declaration stating (A), (B) and (C).
def presumptionArises (c : Case) : Bool :=
  decide (c.proofKind ≠ ProofKind.none) && decide (c.proofAmount ≠ PaidAmount.noDocument)
    && c.proofWrittenByDebtorAfterJudgment && c.proofPayableAndEndorsedOrSigned
    && c.declarationStatesPayment && c.declarationStatesRequestRefusedOrAddressUnknown
    && c.declarationStatesDocumentsAreEvidence

/-- True if the clerk must enter satisfaction of judgment at the debtor's request: the debtor filed
    both the proof document and the declaration (a presumption of payment arises), and either the
    payment is full, or it is less than full and the debtor complies with Section 116.860(c) (P03-P06).
    Whether the creditor later rebuts the presumption is NOT covered. -/
-- "The clerk of the court shall enter a satisfaction of judgment at the request of the judgment
-- debtor if the judgment debtor either (1) establishes a rebuttable presumption of full payment
-- under subdivision (d), or (2) establishes a rebuttable presumption of partial payment under
-- subdivision (d) and complies with subdivision (c) of Section 116.860."
def clerkMustEnterSatisfaction (c : Case) : Bool :=
  presumptionArises c
    && (match c.proofAmount with
        | PaidAmount.full => true
        | PaidAmount.lessThanFull => c.complies116_860c
        | PaidAmount.noDocument => false)

def fullProof : Case :=
  { proofKind := ProofKind.checkOrMoneyOrder, proofAmount := PaidAmount.full,
    proofWrittenByDebtorAfterJudgment := true, proofPayableAndEndorsedOrSigned := true,
    declarationStatesPayment := true, declarationStatesRequestRefusedOrAddressUnknown := true,
    declarationStatesDocumentsAreEvidence := true }

def owed : Case :=
  { fullPaymentReceived := true, writtenDemandMade := true, damagesSustainedCents := 1000 }

#guard creditorLiabilityCents owed == 6000
#guard creditorLiabilityCents { owed with daysToFileAcknowledgment := some 15 } == 6000
#guard creditorLiabilityCents { owed with daysToFileAcknowledgment := some 14 } == 0
#guard creditorLiabilityCents { owed with daysToFileAcknowledgment := some 13 } == 0
#guard creditorLiabilityCents { owed with goodCauseForNotFiling := true } == 0
#guard creditorLiabilityCents { owed with writtenDemandMade := false } == 0
#guard creditorLiabilityCents { owed with fullPaymentReceived := false } == 0
#guard creditorLiabilityCents { owed with claimantIsDebtorOrGranteeOrHeir := false } == 0
#guard creditorLiabilityCents { owed with damagesSustainedCents := 0 } == 5000
#guard clerkMustEnterSatisfaction fullProof
#guard clerkMustEnterSatisfaction { fullProof with proofKind := ProofKind.cashReceipt }
#guard !(clerkMustEnterSatisfaction {})
#guard !(clerkMustEnterSatisfaction { fullProof with proofKind := ProofKind.none })
#guard !(clerkMustEnterSatisfaction { fullProof with proofWrittenByDebtorAfterJudgment := false })
#guard !(clerkMustEnterSatisfaction { fullProof with proofPayableAndEndorsedOrSigned := false })
#guard !(clerkMustEnterSatisfaction { fullProof with declarationStatesPayment := false })
#guard !(clerkMustEnterSatisfaction { fullProof with declarationStatesRequestRefusedOrAddressUnknown := false })
#guard !(clerkMustEnterSatisfaction { fullProof with declarationStatesDocumentsAreEvidence := false })
#guard !(clerkMustEnterSatisfaction { fullProof with proofAmount := PaidAmount.lessThanFull })
#guard clerkMustEnterSatisfaction { fullProof with proofAmount := PaidAmount.lessThanFull, complies116_860c := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- never filed (P02): damages plus $50
#guard (creditorLiabilityCents { fullPaymentReceived := true, writtenDemandMade := true, daysToFileAcknowledgment := (none : Option Nat), damagesSustainedCents := 20000 } == 25000)

-- filed day 14 (P02): within 14 days
#guard (creditorLiabilityCents { fullPaymentReceived := true, writtenDemandMade := true, daysToFileAcknowledgment := some 14, damagesSustainedCents := 20000 } == 0)

-- filed day 13 (P02): within 14 days
#guard (creditorLiabilityCents { fullPaymentReceived := true, writtenDemandMade := true, daysToFileAcknowledgment := some 13, damagesSustainedCents := 20000 } == 0)

-- filed day 15 (P02): late filing does not cure
#guard (creditorLiabilityCents { fullPaymentReceived := true, writtenDemandMade := true, daysToFileAcknowledgment := some 15, damagesSustainedCents := 20000 } == 25000)

-- no damages (P02): $50 in addition
#guard (creditorLiabilityCents { fullPaymentReceived := true, writtenDemandMade := true, daysToFileAcknowledgment := (none : Option Nat) } == 5000)

-- good cause (P02): without good cause only
#guard (creditorLiabilityCents { fullPaymentReceived := true, writtenDemandMade := true, daysToFileAcknowledgment := (none : Option Nat), goodCauseForNotFiling := true, damagesSustainedCents := 20000 } == 0)

-- no written demand (P02): written demand needed
#guard (creditorLiabilityCents { fullPaymentReceived := true, writtenDemandMade := false, daysToFileAcknowledgment := (none : Option Nat), damagesSustainedCents := 20000 } == 0)

-- not full payment (P02): full payment needed
#guard (creditorLiabilityCents { fullPaymentReceived := false, writtenDemandMade := true, daysToFileAcknowledgment := (none : Option Nat), damagesSustainedCents := 20000 } == 0)

-- wrong claimant (P02): liable only to debtor, grantees or heirs
#guard (creditorLiabilityCents { fullPaymentReceived := true, writtenDemandMade := true, daysToFileAcknowledgment := (none : Option Nat), claimantIsDebtorOrGranteeOrHeir := false, damagesSustainedCents := 20000 } == 0)

-- clerk full check (P03 P04 P05 P06): full payment presumption
#guard (clerkMustEnterSatisfaction { proofKind := ProofKind.checkOrMoneyOrder, proofAmount := PaidAmount.full, proofWrittenByDebtorAfterJudgment := true, proofPayableAndEndorsedOrSigned := true, declarationStatesPayment := true, declarationStatesRequestRefusedOrAddressUnknown := true, declarationStatesDocumentsAreEvidence := true } == true)

-- clerk full cash receipt (P03 P05): cash receipt allowed
#guard (clerkMustEnterSatisfaction { proofKind := ProofKind.cashReceipt, proofAmount := PaidAmount.full, proofWrittenByDebtorAfterJudgment := true, proofPayableAndEndorsedOrSigned := true, declarationStatesPayment := true, declarationStatesRequestRefusedOrAddressUnknown := true, declarationStatesDocumentsAreEvidence := true } == true)

-- partial with 116.860(c) (P03): partial plus compliance
#guard (clerkMustEnterSatisfaction { proofKind := ProofKind.checkOrMoneyOrder, proofAmount := PaidAmount.lessThanFull, proofWrittenByDebtorAfterJudgment := true, proofPayableAndEndorsedOrSigned := true, declarationStatesPayment := true, declarationStatesRequestRefusedOrAddressUnknown := true, declarationStatesDocumentsAreEvidence := true, complies116_860c := true } == true)

-- partial without 116.860(c) (P03): partial needs compliance
#guard (clerkMustEnterSatisfaction { proofKind := ProofKind.checkOrMoneyOrder, proofAmount := PaidAmount.lessThanFull, proofWrittenByDebtorAfterJudgment := true, proofPayableAndEndorsedOrSigned := true, declarationStatesPayment := true, declarationStatesRequestRefusedOrAddressUnknown := true, declarationStatesDocumentsAreEvidence := true, complies116_860c := false } == false)

-- missing declaration C (P06): declaration incomplete
#guard (clerkMustEnterSatisfaction { proofKind := ProofKind.checkOrMoneyOrder, proofAmount := PaidAmount.full, proofWrittenByDebtorAfterJudgment := true, proofPayableAndEndorsedOrSigned := true, declarationStatesPayment := true, declarationStatesRequestRefusedOrAddressUnknown := true, declarationStatesDocumentsAreEvidence := false } == false)

-- missing declaration B (P06): declaration incomplete
#guard (clerkMustEnterSatisfaction { proofKind := ProofKind.checkOrMoneyOrder, proofAmount := PaidAmount.full, proofWrittenByDebtorAfterJudgment := true, proofPayableAndEndorsedOrSigned := true, declarationStatesPayment := true, declarationStatesRequestRefusedOrAddressUnknown := false, declarationStatesDocumentsAreEvidence := true } == false)

-- written before judgment (P05): must be after judgment
#guard (clerkMustEnterSatisfaction { proofKind := ProofKind.checkOrMoneyOrder, proofAmount := PaidAmount.full, proofWrittenByDebtorAfterJudgment := false, proofPayableAndEndorsedOrSigned := true, declarationStatesPayment := true, declarationStatesRequestRefusedOrAddressUnknown := true, declarationStatesDocumentsAreEvidence := true } == false)

-- not endorsed (P05): must be endorsed/signed by creditor
#guard (clerkMustEnterSatisfaction { proofKind := ProofKind.checkOrMoneyOrder, proofAmount := PaidAmount.full, proofWrittenByDebtorAfterJudgment := true, proofPayableAndEndorsedOrSigned := false, declarationStatesPayment := true, declarationStatesRequestRefusedOrAddressUnknown := true, declarationStatesDocumentsAreEvidence := true } == false)

-- no document (P04 P05): both documents needed
#guard (clerkMustEnterSatisfaction { proofKind := ProofKind.none, proofAmount := PaidAmount.noDocument, declarationStatesPayment := true, declarationStatesRequestRefusedOrAddressUnknown := true, declarationStatesDocumentsAreEvidence := true, complies116_860c := true } == false)

end CaliforniaLaw.CCP.S116_850
