/-!
# Business and Professions Code § 17577.5

Status: **passed**

## The law

Stats. 2010, Ch. 697, Sec. 10 (SB 189, 2009-10 session). In force from 2012-07-01.

**P01** (a) No contract or offer for the sale, lease, or rental of a home water treatment device and no purchase money loan, as defined in subdivision (b), shall provide for a lien on real property.

**P02** Any lien taken in violation of this section is void and unenforceable.

**P03** (b) For the purpose of this section, “purchase money loan” means a loan or an advance under an open-end credit account if both of the following occur:

**P04** (1) The primary purpose of the loan or the primary purpose of establishing the open-end credit account is to finance all or a portion of the purchase price or any of the lease or rental payments for a water
treatment device.

**P05** (2) The creditor knows the primary purpose of the loan or the primary purpose of establishing the open-end credit account when the loan is initially made or the open-end credit account is established.

**P06** (c) The creditor shall be deemed to know that the primary purpose of the loan or the primary purpose of establishing the open-end credit account is the primary purpose described in paragraph (1) of subdivision (b) if any of the following occur:

**P07** (1) The consumer’s application for credit or any other document in the creditor’s possession before the loan is made or the open-end account is established indicates the primary purpose of the loan or the open-end credit account.

**P08** (2) The seller, lessor, or renter arranges or guarantees the loan or
open-end account, or participates in the preparation of the consumer’s application for credit or other loan documents, or receives from the creditor a loan commission, brokerage, or referral fee.

**P09** (d) For the purpose of this section, “open-end credit” has the same meaning as used in Section 226.2 of Title 12 of the Code of Federal Regulations.

**P10** (e) This section does not apply to mechanics liens established pursuant to Chapter 4 (commencing with Section 8400) of Title 2 of Part 6 of Division 4 of the Civil Code.
-/

/-!
## Choices made where the text is open

- The deemed-knowledge rule in (c) says the creditor is deemed to know the purpose; I applied it only when the purpose is in fact a device-financing one (the purchase money loan test still needs the primary purpose to be device financing). Please confirm.
- In (c)(2) the "or" list (arranges or guarantees, participates in paperwork, receives a fee) is read as any one suffices.
- A device sale/lease/rental contract providing for a lien is void under (a) whether or not any loan is involved; the mechanics lien exception in (e) removes both cases.
- Whether (c)(1) documents must exist "before the loan is made" is taken as already reflected in the header field.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says 'home' water treatment device but P04 says 'water treatment device'. The code uses one financing-purpose flag and does not separate home from non-home devices.
-/

namespace CaliforniaLaw.BPC.S17577_5

/-- Facts about one contract, offer, or loan and a lien on real property (BPC 17577.5). -/
structure Case where
  /-- P01: the instrument is a contract or offer for the sale, lease, or rental of a home water treatment device. -/
  isDeviceContractOrOffer : Bool := false
  /-- P03: the instrument is a loan, or an advance under an open-end credit account ("open-end credit" per 12 CFR 226.2, one yes/no, P09). -/
  isLoanOrOpenEndAdvance : Bool := false
  /-- P04: the primary purpose of the loan (or of establishing the open-end account) is to finance all or part of the purchase price or lease or rental payments of a water treatment device. -/
  primaryPurposeFinancesDevice : Bool := false
  /-- P05: the creditor actually knew that primary purpose when the loan was made or the account established. -/
  creditorActuallyKnew : Bool := false
  /-- P07: the consumer's application or another document in the creditor's possession before the loan or account indicates that primary purpose. -/
  documentIndicatesPurpose : Bool := false
  /-- P08: the seller, lessor, or renter arranged or guaranteed the loan or open-end account. -/
  sellerArrangedOrGuaranteed : Bool := false
  /-- P08: the seller, lessor, or renter participated in preparing the consumer's credit application or other loan documents. -/
  sellerParticipatedInPaperwork : Bool := false
  /-- P08: the seller, lessor, or renter received a loan commission, brokerage, or referral fee from the creditor. -/
  sellerReceivedFee : Bool := false
  /-- P01: the contract, offer, or loan provides for a lien on real property. -/
  providesLienOnRealProperty : Bool := false
  /-- P10: the lien is a mechanics lien established under Chapter 4 (commencing with Section 8400) of Title 2 of Part 6 of Division 4 of the Civil Code. -/
  lienIsMechanicsLien : Bool := false
  deriving DecidableEq, Repr

/-- True if the creditor is deemed to know the financing purpose under P06 (any of the P07 or P08 circumstances). -/
-- (c) "The creditor shall be deemed to know ... if any of the following occur: (1) The consumer's
-- application ... indicates the primary purpose ... (2) The seller, lessor, or renter arranges or
-- guarantees the loan or open-end account, or participates in the preparation of the consumer's
-- application ..., or receives from the creditor a loan commission, brokerage, or referral fee."
-- Any one of the listed circumstances suffices.
def creditorDeemedToKnow (c : Case) : Bool :=
  c.documentIndicatesPurpose || c.sellerArrangedOrGuaranteed ||
    c.sellerParticipatedInPaperwork || c.sellerReceivedFee

/-- True if the instrument is a "purchase money loan" under P03 to P05. Does not cover the lien. -/
-- (b) "'purchase money loan' means a loan or an advance under an open-end credit account if both of the
-- following occur: (1) The primary purpose ... is to finance all or a portion of the purchase price or
-- any of the lease or rental payments for a water treatment device. (2) The creditor knows the primary
-- purpose ..." Knowledge is actual or deemed under (c).
def isPurchaseMoneyLoan (c : Case) : Bool :=
  c.isLoanOrOpenEndAdvance && c.primaryPurposeFinancesDevice &&
    (c.creditorActuallyKnew || creditorDeemedToKnow c)

/-- True if a lien taken under this instrument violates the section and so is void and unenforceable (P01, P02, P10). Does not cover other grounds of invalidity. -/
-- (a) "No contract or offer for the sale, lease, or rental of a home water treatment device and no
-- purchase money loan ... shall provide for a lien on real property. Any lien taken in violation of
-- this section is void and unenforceable."
-- (e) "This section does not apply to mechanics liens ..."
def lienVoid (c : Case) : Bool :=
  c.providesLienOnRealProperty && !c.lienIsMechanicsLien &&
    (c.isDeviceContractOrOffer || isPurchaseMoneyLoan c)

#guard lienVoid { isDeviceContractOrOffer := true, providesLienOnRealProperty := true } = true
#guard lienVoid { isDeviceContractOrOffer := true } = false
#guard lienVoid { isDeviceContractOrOffer := true, providesLienOnRealProperty := true, lienIsMechanicsLien := true } = false
#guard lienVoid { isLoanOrOpenEndAdvance := true, primaryPurposeFinancesDevice := true, creditorActuallyKnew := true, providesLienOnRealProperty := true } = true
#guard lienVoid { isLoanOrOpenEndAdvance := true, primaryPurposeFinancesDevice := true, providesLienOnRealProperty := true } = false
#guard lienVoid { isLoanOrOpenEndAdvance := true, primaryPurposeFinancesDevice := true, sellerReceivedFee := true, providesLienOnRealProperty := true } = true
#guard lienVoid { isLoanOrOpenEndAdvance := true, creditorActuallyKnew := true, providesLienOnRealProperty := true } = false
#guard lienVoid { primaryPurposeFinancesDevice := true, creditorActuallyKnew := true, providesLienOnRealProperty := true } = false
#guard creditorDeemedToKnow {} = false
#guard creditorDeemedToKnow { documentIndicatesPurpose := true } = true
#guard creditorDeemedToKnow { sellerArrangedOrGuaranteed := true } = true
#guard creditorDeemedToKnow { sellerParticipatedInPaperwork := true } = true
#guard isPurchaseMoneyLoan { isLoanOrOpenEndAdvance := true, primaryPurposeFinancesDevice := true, documentIndicatesPurpose := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deemed: document (P06 P07): application indicates purpose
#guard (creditorDeemedToKnow { documentIndicatesPurpose := true } == true)

-- deemed: seller arranged (P06 P08): seller arranges or guarantees
#guard (creditorDeemedToKnow { sellerArrangedOrGuaranteed := true } == true)

-- deemed: seller paperwork (P06 P08): participates in preparing application
#guard (creditorDeemedToKnow { sellerParticipatedInPaperwork := true } == true)

-- deemed: seller fee (P06 P08): referral fee
#guard (creditorDeemedToKnow { sellerReceivedFee := true } == true)

-- not deemed (P06): none of P07/P08 occur
#guard (creditorDeemedToKnow { creditorActuallyKnew := true } == false)

-- PML actual knowledge (P03 P04 P05): both conditions
#guard (isPurchaseMoneyLoan { isLoanOrOpenEndAdvance := true, primaryPurposeFinancesDevice := true, creditorActuallyKnew := true } == true)

-- PML deemed knowledge (P03 P05 P06 P08): deemed to know
#guard (isPurchaseMoneyLoan { isLoanOrOpenEndAdvance := true, primaryPurposeFinancesDevice := true, sellerReceivedFee := true } == true)

-- PML no knowledge (P03 P05): creditor did not know
#guard (isPurchaseMoneyLoan { isLoanOrOpenEndAdvance := true, primaryPurposeFinancesDevice := true } == false)

-- PML wrong purpose (P03 P04): primary purpose not device financing
#guard (isPurchaseMoneyLoan { isLoanOrOpenEndAdvance := true, creditorActuallyKnew := true, documentIndicatesPurpose := true } == false)

-- PML not a loan (P03): not loan or advance
#guard (isPurchaseMoneyLoan { primaryPurposeFinancesDevice := true, creditorActuallyKnew := true } == false)

-- device contract lien void (P01 P02): contract may not provide lien
#guard (lienVoid { isDeviceContractOrOffer := true, providesLienOnRealProperty := true } == true)

-- PML lien void (P01 P02 P07): purchase money loan with lien
#guard (lienVoid { isLoanOrOpenEndAdvance := true, primaryPurposeFinancesDevice := true, documentIndicatesPurpose := true, providesLienOnRealProperty := true } == true)

-- mechanics lien exempt (P10): section does not apply to mechanics liens
#guard (lienVoid { isDeviceContractOrOffer := true, providesLienOnRealProperty := true, lienIsMechanicsLien := true } == false)

-- no lien provided (P01): no lien
#guard (lienVoid { isDeviceContractOrOffer := true } == false)

-- non-PML loan lien (P01 P05): creditor did not know, not a PML
#guard (lienVoid { isLoanOrOpenEndAdvance := true, primaryPurposeFinancesDevice := true, providesLienOnRealProperty := true } == false)

-- PML lien mechanics (P10): mechanics lien exception
#guard (lienVoid { isLoanOrOpenEndAdvance := true, primaryPurposeFinancesDevice := true, creditorActuallyKnew := true, providesLienOnRealProperty := true, lienIsMechanicsLien := true } == false)

end CaliforniaLaw.BPC.S17577_5
