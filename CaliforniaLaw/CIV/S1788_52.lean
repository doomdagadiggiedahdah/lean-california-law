/-!
# Civil Code § 1788.52

Status: **passed**

## The law

Stats. 2021, Ch. 473, Sec. 3 (AB 1020, 2021-22 session). In force from 2022-01-01.

**P01** (a) A debt buyer shall not make any written statement to a debtor in an attempt to collect a consumer debt unless the debt buyer possesses the following information:

**P02** (1) That the debt buyer is the sole owner of the debt at issue or has authority to assert the rights of all owners of the debt.

**P03** (2) The debt balance at charge off and an explanation of the amount, nature, and reason for all post-charge-off interest and fees, if any, imposed by the charge-off creditor or any subsequent purchasers of the debt.

**P04** This paragraph shall not be deemed to require a specific itemization, but the explanation shall identify separately the
charge-off balance, the total of any post-charge-off interest, and the total of any post-charge-off fees.

**P05** (3) The date of default or the date of the last payment.

**P06** (4) The name and an address of the charge-off creditor at the time of charge off, and the charge-off creditor’s account number associated with the debt.

**P07** The charge-off creditor’s name and address shall be in sufficient form so as to reasonably identify the charge-off creditor.

**P08** (5) The name and last known address of the debtor as they appeared in the charge-off creditor’s records prior to the sale of the debt.

**P09** If the debt was sold prior to January 1, 2014, the name and last known address of the debtor as they appeared in the debt owner’s records on December 31,
2013, shall be sufficient.

**P10** (6) The names and addresses of all persons or entities that purchased the debt after charge off, including the debt buyer making the written statement.

**P11** The names and addresses shall be in sufficient form so as to reasonably identify each such purchaser.

**P12** (7) The California license number of the debt buyer.

**P13** (b) A debt buyer shall not make any written statement to a debtor in an attempt to collect a consumer debt unless the debt buyer has access to a copy of a contract or other document evidencing the debtor’s agreement to the debt.

**P14** If the claim is based on debt for which no signed contract or agreement exists, the debt buyer shall have access to a copy of a document provided to the debtor while the
account was active, demonstrating that the debt was incurred by the debtor.

**P15** For a revolving credit account, the most recent monthly statement recording a purchase transaction, last payment, or balance transfer shall be deemed sufficient to satisfy this
requirement.

**P16** (c) A debt buyer shall provide the information or documents identified in subdivisions (a) and (b) to the debtor without charge within 15 calendar days of receipt of a debtor’s written request for information regarding the debt or proof of the debt.

**P17** If the debt buyer cannot provide the information or documents within 15 calendar days, the debt buyer shall cease all collection of the debt until the debt buyer provides the debtor the information or documents described in subdivisions (a) and (b).

**P18** Except as provided otherwise in this title, the request by the debtor shall be consistent with the validation requirements contained in Section 1692g of Title 15 of the United States Code.

**P19** A debt buyer shall provide all debtors with whom it has contact an active postal address to which these requests can be sent.

**P20** A debt buyer
may also provide an active email address to which these requests can be sent and through which information and documents can be delivered, if the parties agree.

**P21** (d) (1) A debt buyer shall include with its first written communication with the debtor in no smaller than 12-point type, a separate prominent notice that provides:
“You may request records showing the following: (1) that [insert name of debt buyer] has the right to seek collection of the debt; (2) the debt balance, including an explanation of any interest charges and additional fees; (3) the date of default or the date of the last payment; (4) the name of the charge-off creditor and the account number associated with the debt; (5) the name and last known address of the debtor as
it appeared in the charge-off creditor’s or debt buyer’s records prior to the sale of the debt, as appropriate; and (6) the names of all persons or entities that have purchased the debt.

**P22** You may also request from us a copy of the contract or other document evidencing your agreement to the debt.
“A request for these records may be addressed to: [insert debt buyer’s active mailing address and email address, if applicable].”

**P23** (2) When collecting on a time-barred debt where the debt is not past the date for obsolescence provided for in Section 605(a) of the federal Fair Credit Reporting Act (15 U.S.C.

**P24** Sec. 1681c):
“The law limits how long you can be sued on a debt.

**P25** Because of the age of your
debt, we will not sue you for it.

**P26** If you do not pay the debt, [insert name of debt buyer] may [continue to] report it to the credit reporting agencies as unpaid for as long as the law permits this reporting.”

**P27** (3) When collecting on a time-barred debt where the debt is past the date for obsolescence provided for in Section 605(a) of the federal Fair Credit Reporting Act (15 U.S.C.

**P28** Sec. 1681c):
“The law limits how long you can be sued on a debt.

**P29** Because of the age of your debt, we will not sue you for it, and we will not report it to any credit reporting agency.”

**P30** (e) If a language other than English is principally used by the debt
buyer in the initial oral contact with the debtor, the notice required by subdivision (d) shall be provided to the debtor in that language within five working days.

**P31** (f) A debt buyer shall not collect, or make any attempt to collect consumer debt that originated with a hospital licensed pursuant to subdivision (a) of Section 1250 of the Health and Safety Code without including in the first written communication to the debtor a copy of the notice required pursuant to subdivision (e) of Section 127425 of the Health and Safety Code.

**P32** (g) In the event of a conflict between the requirements of subdivision (d) and federal law, so that it is impracticable to comply with both, the requirements of federal law shall prevail.
-/

/-!
## Choices made where the text is open

- (a) says "possesses" and (b) says "has access to"; I kept that difference (both are yes/no header fields).
- (c): "within 15 calendar days" is read so that day 15 is still in time and the cease duty starts on day 16 (as the header says). The section does not say how the days are counted.
- (c) P17: the cease duty ends once the buyer provides the information; a partial provision is treated as not provided.
- (d)(2)/(d)(3) apply "when collecting on a time-barred debt"; the header and my rule place them with the first written communication (as the header's doc says). The section text itself does not say which communication.
- (d)(1) general notice (P21-P22), the language rule (P30), P19-P20 address duties and the federal conflict rule (P32) are not modelled; the header has no fields or signatures for them.
- (f) P31: "first written communication" and which notice H&S 127425(e) requires are outside this section.
- P09: for debts sold before 2014-01-01 the Dec 31, 2013 records suffice; the header field already folds that in.
-/

/-!
## Points a checker marked as unclear or missing

- P16/P17 - 'within 15 calendar days' read as day 15 still in time, cease duty from day 16; fair reading.
- P21-P22, P30, P32 - the (d)(1) general notice, 12-point type, the (e) non-English notice within five working days, and the (g) federal-conflict rule are not modeled at all.
- P19-P20 - the duty to provide an active postal address (and optional email) is not modeled.
- P09 - the pre-2014 alternative for debtor name/address and the P07/P11 'reasonably identify' standards are folded into Boolean fields rather than tested.
-/

namespace CaliforniaLaw.CIV.S1788_52

/-- Facts about a debt buyer collecting a consumer debt (CIV 1788.52). -/
structure Case where
  /-- (a)(1) P02: the debt buyer possesses information that it is sole owner of the debt or has authority to assert the rights of all owners. -/
  hasOwnershipOrAuthority : Bool := false
  /-- (a)(2) P03-P04: possesses the debt balance at charge off and an explanation of amount, nature and reason of all post-charge-off interest and fees, separately identifying charge-off balance, total post-charge-off interest and total fees (if any). -/
  hasBalanceAndFeeExplanation : Bool := false
  /-- (a)(3) P05: possesses the date of default or the date of last payment. -/
  hasDefaultOrLastPaymentDate : Bool := false
  /-- (a)(4) P06-P07: possesses name and an address of the charge-off creditor (sufficient to reasonably identify) and its account number. -/
  hasChargeOffCreditorInfo : Bool := false
  /-- (a)(5) P08-P09: possesses the debtor's name and last known address from the charge-off creditor's records before sale (for debts sold before 2014-01-01, the debt owner's records on 2013-12-31 suffice). -/
  hasDebtorNameAddress : Bool := false
  /-- (a)(6) P10-P11: possesses names and addresses of all post-charge-off purchasers, including this debt buyer. -/
  hasAllPurchasersInfo : Bool := false
  /-- (a)(7) P12: possesses the debt buyer's California license number. -/
  hasLicenseNumber : Bool := false
  /-- (b) P13-P15: has access to a copy of the contract or other document evidencing the debtor's agreement (if no signed contract, a document given to the debtor while the account was active; for revolving credit the most recent monthly statement showing a purchase, last payment or balance transfer suffices). -/
  hasAccessToAgreementDocument : Bool := false
  /-- (c) P16-P18: the debtor made a written request for information or proof of the debt, consistent with 15 U.S.C. 1692g validation requirements. -/
  validWrittenRequestReceived : Bool := false
  /-- (c) P16: calendar days since the debt buyer received that request. -/
  daysSinceRequest : Nat := 0
  /-- (c) P16-P17: the debt buyer has provided the debtor, without charge, all (a) and (b) information and documents. -/
  providedAllInfoAndDocs : Bool := false
  /-- (d)(2)-(3) P23-P29: the debt is time-barred (cannot be sued on). -/
  debtIsTimeBarred : Bool := false
  /-- (d)(2)-(3) P23, P27: the debt is past the obsolescence date under FCRA 605(a) (15 U.S.C. 1681c). -/
  pastFcraObsolescenceDate : Bool := false
  /-- (f) P31: the consumer debt originated with a hospital licensed under H&S 1250(a). -/
  originatedWithLicensedHospital : Bool := false
  /-- (f) P31: the first written communication to the debtor includes a copy of the notice required by H&S 127425(e). -/
  firstCommunicationIncludesHospitalNotice : Bool := false
  deriving DecidableEq, Repr

/-- Which time-barred-debt statement (d) requires in the first written communication. -/
inductive TimeBarredNotice where
  /-- Debt not time-barred: no (d)(2)/(3) statement. -/
  | none
  /-- (d)(2): time-barred, not past obsolescence (may report as unpaid). -/
  | notYetObsolete
  /-- (d)(3): time-barred and past obsolescence (will not report). -/
  | pastObsolescence
  deriving DecidableEq, Repr

/-- Whether the debt buyer may make a written statement to the debtor in an attempt to collect, considering (a) and (b) only (true = permitted). Does not cover notice content or the (c) cease duty. -/
/- P01: "A debt buyer shall not make any written statement ... unless the debt buyer possesses the following information:" (1) to (7), all required.
   P02-P12: the seven items (sufficiency rules for names, addresses and the pre-2014 debtor records are folded into the fields).
   P13: "(b) ... unless the debt buyer has access to a copy of a contract or other document evidencing the debtor's agreement to the debt."
   P14-P15: substitute documents count; the field already includes them. Possession in (a), access in (b). -/
def maySendWrittenStatement (c : Case) : Bool :=
  c.hasOwnershipOrAuthority
  && c.hasBalanceAndFeeExplanation
  && c.hasDefaultOrLastPaymentDate
  && c.hasChargeOffCreditorInfo
  && c.hasDebtorNameAddress
  && c.hasAllPurchasersInfo
  && c.hasLicenseNumber
  && c.hasAccessToAgreementDocument

/-- Whether the debt buyer must cease all collection under (c): a valid written request was received, more than 15 calendar days have passed, and the information and documents were not yet provided. -/
/- P16: "shall provide the information or documents ... without charge within 15 calendar days of receipt of a debtor's written request"
   P17: "If the debt buyer cannot provide the information or documents within 15 calendar days, the debt buyer shall cease all collection of the debt until the debt buyer provides"
   Day 15 is still within time; the duty to cease starts after day 15. -/
def mustCeaseCollection (c : Case) : Bool :=
  c.validWrittenRequestReceived
  && decide (c.daysSinceRequest > 15)
  && !c.providedAllInfoAndDocs

/-- Which time-barred-debt notice (d)(2)/(3) must be given. Does not cover the general (d)(1) notice or federal-law conflicts. -/
/- P23-P26: (d)(2) "When collecting on a time-barred debt where the debt is not past the date for obsolescence ..." (may report as unpaid).
   P27-P29: (d)(3) "... where the debt is past the date for obsolescence" (will not report). -/
def timeBarredNoticeRequired (c : Case) : TimeBarredNotice :=
  if !c.debtIsTimeBarred then TimeBarredNotice.none
  else if c.pastFcraObsolescenceDate then TimeBarredNotice.pastObsolescence
  else TimeBarredNotice.notYetObsolete

/-- Whether the debt buyer satisfies (f): true if the debt did not originate with a licensed hospital, or the first written communication includes the hospital notice; false means collecting violates (f). -/
/- P31: "A debt buyer shall not collect ... consumer debt that originated with a hospital licensed pursuant to subdivision (a) of Section 1250 ...
   without including in the first written communication to the debtor a copy of the notice required pursuant to subdivision (e) of Section 127425". -/
def hospitalNoticeRequirementMet (c : Case) : Bool :=
  !c.originatedWithLicensedHospital || c.firstCommunicationIncludesHospitalNotice

/-- Test helper: all (a) and (b) items held. -/
def allHeld : Case :=
  { hasOwnershipOrAuthority := true
    hasBalanceAndFeeExplanation := true
    hasDefaultOrLastPaymentDate := true
    hasChargeOffCreditorInfo := true
    hasDebtorNameAddress := true
    hasAllPurchasersInfo := true
    hasLicenseNumber := true
    hasAccessToAgreementDocument := true }

#guard maySendWrittenStatement allHeld == true
#guard maySendWrittenStatement ({} : Case) == false
#guard maySendWrittenStatement { allHeld with hasLicenseNumber := false } == false
#guard maySendWrittenStatement { allHeld with hasAccessToAgreementDocument := false } == false
#guard maySendWrittenStatement { allHeld with hasOwnershipOrAuthority := false } == false
#guard mustCeaseCollection { validWrittenRequestReceived := true, daysSinceRequest := 15 } == false
#guard mustCeaseCollection { validWrittenRequestReceived := true, daysSinceRequest := 16 } == true
#guard mustCeaseCollection { validWrittenRequestReceived := true, daysSinceRequest := 16, providedAllInfoAndDocs := true } == false
#guard mustCeaseCollection { validWrittenRequestReceived := false, daysSinceRequest := 40 } == false
#guard timeBarredNoticeRequired ({} : Case) == TimeBarredNotice.none
#guard timeBarredNoticeRequired { debtIsTimeBarred := true } == TimeBarredNotice.notYetObsolete
#guard timeBarredNoticeRequired { debtIsTimeBarred := true, pastFcraObsolescenceDate := true } == TimeBarredNotice.pastObsolescence
#guard timeBarredNoticeRequired { debtIsTimeBarred := false, pastFcraObsolescenceDate := true } == TimeBarredNotice.none
#guard hospitalNoticeRequirementMet ({} : Case) == true
#guard hospitalNoticeRequirementMet { originatedWithLicensedHospital := true } == false
#guard hospitalNoticeRequirementMet { originatedWithLicensedHospital := true, firstCommunicationIncludesHospitalNotice := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all info and document (P01-P13): all (a) and (b) met
#guard (maySendWrittenStatement {hasOwnershipOrAuthority := true, hasBalanceAndFeeExplanation := true, hasDefaultOrLastPaymentDate := true, hasChargeOffCreditorInfo := true, hasDebtorNameAddress := true, hasAllPurchasersInfo := true, hasLicenseNumber := true, hasAccessToAgreementDocument := true} == true)

-- missing license number (P12): (a)(7)
#guard (maySendWrittenStatement {hasOwnershipOrAuthority := true, hasBalanceAndFeeExplanation := true, hasDefaultOrLastPaymentDate := true, hasChargeOffCreditorInfo := true, hasDebtorNameAddress := true, hasAllPurchasersInfo := true, hasAccessToAgreementDocument := true} == false)

-- missing agreement document (P13): (b)
#guard (maySendWrittenStatement {hasOwnershipOrAuthority := true, hasBalanceAndFeeExplanation := true, hasDefaultOrLastPaymentDate := true, hasChargeOffCreditorInfo := true, hasDebtorNameAddress := true, hasAllPurchasersInfo := true, hasLicenseNumber := true} == false)

-- missing ownership (P02): (a)(1)
#guard (maySendWrittenStatement {hasBalanceAndFeeExplanation := true, hasDefaultOrLastPaymentDate := true, hasChargeOffCreditorInfo := true, hasDebtorNameAddress := true, hasAllPurchasersInfo := true, hasLicenseNumber := true, hasAccessToAgreementDocument := true} == false)

-- missing purchasers info (P10): (a)(6)
#guard (maySendWrittenStatement {hasOwnershipOrAuthority := true, hasBalanceAndFeeExplanation := true, hasDefaultOrLastPaymentDate := true, hasChargeOffCreditorInfo := true, hasDebtorNameAddress := true, hasLicenseNumber := true, hasAccessToAgreementDocument := true} == false)

-- day 15 not provided (P16 P17): still within 15 days
#guard (mustCeaseCollection {validWrittenRequestReceived := true, daysSinceRequest := 15} == false)

-- day 16 not provided (P17): more than 15 days
#guard (mustCeaseCollection {validWrittenRequestReceived := true, daysSinceRequest := 16} == true)

-- day 14 not provided (P16): within 15 days
#guard (mustCeaseCollection {validWrittenRequestReceived := true, daysSinceRequest := 14} == false)

-- day 30, provided (P17): cease only until provided
#guard (mustCeaseCollection {validWrittenRequestReceived := true, daysSinceRequest := 30, providedAllInfoAndDocs := true} == false)

-- no request (P16): needs written request
#guard (mustCeaseCollection {daysSinceRequest := 30} == false)

-- not time-barred (P23): (d)(2)/(3) only for time-barred debt
#guard (timeBarredNoticeRequired {pastFcraObsolescenceDate := true} == TimeBarredNotice.none)

-- time-barred, not obsolete (P23 P24 P25 P26): (d)(2)
#guard (timeBarredNoticeRequired {debtIsTimeBarred := true} == TimeBarredNotice.notYetObsolete)

-- time-barred, past obsolescence (P27 P28 P29): (d)(3)
#guard (timeBarredNoticeRequired {debtIsTimeBarred := true, pastFcraObsolescenceDate := true} == TimeBarredNotice.pastObsolescence)

-- non-hospital debt (P31): (f) only hospital debt
#guard (hospitalNoticeRequirementMet {} == true)

-- hospital debt with notice (P31): notice included
#guard (hospitalNoticeRequirementMet {originatedWithLicensedHospital := true, firstCommunicationIncludesHospitalNotice := true} == true)

-- hospital debt without notice (P31): (f) violated
#guard (hospitalNoticeRequirementMet {originatedWithLicensedHospital := true} == false)

end CaliforniaLaw.CIV.S1788_52
