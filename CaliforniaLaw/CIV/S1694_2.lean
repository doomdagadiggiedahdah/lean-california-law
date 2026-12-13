/-!
# Civil Code § 1694.2

Status: **passed**

## The law

Stats. 2017, Ch. 578, Sec. 3 (AB 314, 2017-18 session). In force from 2018-01-01.

**P01** (a) A dating service contract shall be in writing, which, in the case of an online dating service contract, may be an electronic writing made available for viewing online.

**P02** A copy of the contract shall be provided to the buyer at the time he or she signs the contract, except that an online dating service shall not be required to provide a copy of the contract where (1) the contract is available through a direct link
that is provided in a clear and conspicuous manner on the Internet Web site page where the buyer provides consent to the agreement and, (2) upon request by the buyer, the online dating service provides a PDF format or retainable digital copy of the contract.

**P03** (b) (1) Every dating service contract shall contain on its face, and in close proximity to the space reserved for the signature of the buyer, a conspicuous statement in a size equal to at least 10-point boldface type, as follows:
“You, the buyer, may cancel this agreement, without any penalty or obligation, at any time prior to midnight of the original contract seller’s third business day following the date of this contract, excluding Sundays and holidays.

**P04** To cancel this agreement, mail or deliver a signed and dated notice, or send a telegram which states that you, the buyer, are canceling this agreement, or words of
similar effect.

**P05** This notice shall be sent to:
(Name of the business that sold you the contract)
|
(Address of the business that sold you the contract) .”
|

**P06** (2) Paragraph (1) shall not otherwise apply to an online dating service if the online dating service contract includes the statement in paragraph (1) in a clear and conspicuous manner in a stand-alone first paragraph of the contract.

**P07** (c) (1) The dating service contract shall contain on the first page, in a type size no smaller than that generally used in the body of the document, the name and address of the dating service operator to which the notice of cancellation is to be mailed, and the date the buyer signed the contract.

**P08** (2) In the case of an online dating service contract, if the name of the dating service operator and the email address that can be used for cancellation appears in the first paragraph of the contract, in a type size no smaller than that generally used in the body of the document, the other requirements of paragraph (1) shall not apply.

**P09** (d) (1) No dating service contract shall require payments or financing by the buyer over a period in excess of two years from the date the contract is entered into, nor shall the term of any such
contract be measured by the life of the buyer.

**P10** However, the services to be rendered to the buyer under the contract may extend over a period beginning within six months and ending within three years of the date the contract is entered into.

**P11** (2) In the case of an online dating service contract, if the initial term is one year or less, and subsequent terms are one year or less, paragraph (1) shall not apply.

**P12** (e) If a dating service contract is not in compliance with this chapter, the buyer may, at any time, cancel the contract.
-/

/-!
## Choices made where the text is open

- P10: "services ... may extend over a period beginning within six months and ending within three years" could be only a permission, not a limit. I read it as a limit (start at most 6 months, end at most 36 months from the contract date).
- P11: the online term exemption lifts all of paragraph (1) of subdivision (d), including the life-term bar and the service-period limit, not only the two-year payment limit. Is that intended?
- P06: "shall not otherwise apply" is read as removing the (b)(1) requirements (position, size, boldface) when the statement is in a stand-alone first paragraph of an online contract.
- P08: the exemption removes all other (c)(1) requirements when the online first paragraph has the operator name and email; the header does not say whether the signing date must also appear in that case.
- P02: "(1) ... and, (2) ..." are both required for the online copy exception.
- Header gap: no fields for whether the statement has the right wording or the business name and address filled in beyond one yes/no; no field for the delivery of the buyer's cancellation notice.
- Whether the stand-alone first paragraph statement for online contracts (P06) still must be in 10-point boldface type.
- Whether services beginning in exactly month 6 count as "beginning within six months" (fractional months not captured).
- Whether P12 cancellation reaches non-compliance with other sections of the chapter (excluded per header).
-/

/-!
## Points a checker marked as unclear or missing

- P10 ('However, the services ... may extend over a period beginning within six months and ending within three years') is permissive in form. The code treats it as a limit, so services starting after 6 months or ending after 36 months make the contract non-compliant. That is a fair reading of the implied ceiling.
- P12 covers non-compliance with the whole chapter; only this section's requirements are modeled.
- the content of the (b)(1) cancellation statement (3 business days, Sundays and holidays excluded, seller name and address) is one combined fact.
-/

namespace CaliforniaLaw.CIV.S1694_2

/-- Facts about one dating service contract. -/
structure Case where
  /-- The contract is an online dating service contract (P01, P02, P06, P08, P11). -/
  isOnline : Bool := false
  /-- The contract is in writing; for online, an electronic writing viewable online counts (P01). -/
  inWriting : Bool := true
  /-- A copy was given to the buyer when signing (P02). -/
  copyGivenAtSigning : Bool := true
  /-- Online only: the contract is available by a direct link, clear and conspicuous, on the page where the buyer consents (P02). -/
  onlineDirectLink : Bool := false
  /-- Online only: on request the service provides a PDF or retainable digital copy (P02). -/
  onlineProvidesCopyOnRequest : Bool := false
  /-- The contract has the cancellation statement of (b)(1) on its face, near the buyer's signature space, with the name and address of the seller's business filled in (P03, P04, P05). -/
  hasCancelStatementNearSignature : Bool := true
  /-- Type size of that statement in points (P03). -/
  cancelStatementPoints : Nat := 10
  /-- That statement is in boldface (P03). -/
  cancelStatementBold : Bool := true
  /-- Online only: the statement appears clear and conspicuous in a stand-alone first paragraph (P06). -/
  onlineStatementStandAloneFirstParagraph : Bool := false
  /-- The first page has the name and address of the operator for cancellation notice and the signing date, in type no smaller than the body (P07). -/
  firstPageHasOperatorAndDate : Bool := true
  /-- Online only: the first paragraph has the operator's name and a cancellation email address, in type no smaller than the body (P08). -/
  onlineFirstParagraphHasNameAndEmail : Bool := false
  /-- Months over which the buyer must pay or finance, from the contract date (P09). -/
  paymentMonths : Nat := 0
  /-- The term is measured by the buyer's life (P09). -/
  termMeasuredByLife : Bool := false
  /-- Months from the contract date until services begin (P10). -/
  serviceStartMonths : Nat := 0
  /-- Months from the contract date until services end (P10). -/
  serviceEndMonths : Nat := 0
  /-- Online only: the initial term in months (P11). -/
  onlineInitialTermMonths : Nat := 0
  /-- Online only: the longest subsequent term in months (P11). -/
  onlineSubsequentTermMonths : Nat := 0
  deriving DecidableEq, Repr

/- P02: "A copy of the contract shall be provided to the buyer at the time he or she signs the
   contract, except that an online dating service shall not be required to provide a copy ... where
   (1) the contract is available through a direct link ... and, (2) upon request by the buyer, the
   online dating service provides a PDF format or retainable digital copy". Both (1) and (2) needed. -/
def copyOk (c : Case) : Bool :=
  c.copyGivenAtSigning || (c.isOnline && c.onlineDirectLink && c.onlineProvidesCopyOnRequest)

/- P03, P06: the statement "on its face, and in close proximity to the space reserved for the
   signature of the buyer ... in a size equal to at least 10-point boldface type". "Paragraph (1)
   shall not otherwise apply to an online dating service if the online dating service contract
   includes the statement ... in a stand-alone first paragraph of the contract." -/
def statementOk (c : Case) : Bool :=
  (c.hasCancelStatementNearSignature && decide (c.cancelStatementPoints ≥ 10) && c.cancelStatementBold) ||
  (c.isOnline && c.onlineStatementStandAloneFirstParagraph)

/- P07-P08: first page has operator name, address and signing date; for online contracts, if the
   first paragraph has the operator name and cancellation email, "the other requirements of
   paragraph (1) shall not apply". -/
def firstPageOk (c : Case) : Bool :=
  c.firstPageHasOperatorAndDate || (c.isOnline && c.onlineFirstParagraphHasNameAndEmail)

/- P11: "In the case of an online dating service contract, if the initial term is one year or less,
   and subsequent terms are one year or less, paragraph (1) shall not apply." -/
def onlineTermExempt (c : Case) : Bool :=
  c.isOnline && decide (c.onlineInitialTermMonths ≤ 12) && decide (c.onlineSubsequentTermMonths ≤ 12)

/- P09-P10: "No dating service contract shall require payments or financing by the buyer over a
   period in excess of two years ... nor shall the term ... be measured by the life of the buyer.
   However, the services ... may extend over a period beginning within six months and ending within
   three years". The "However" sentence is read as a limit (see questions). -/
def termOk (c : Case) : Bool :=
  onlineTermExempt c ||
  (decide (c.paymentMonths ≤ 24) && !c.termMeasuredByLife &&
   decide (c.serviceStartMonths ≤ 6) && decide (c.serviceEndMonths ≤ 36))

/-- True if the buyer may cancel the contract at any time because it does not comply with the requirements of this section (P12): writing, copy, cancellation statement, first-page information, and the two-year payment, life-term, and six-month/three-year service limits, with the online exceptions. False if the contract complies. Does NOT cover the separate three-business-day cancellation right or other sections of the chapter. -/
/- P12: "If a dating service contract is not in compliance with this chapter, the buyer may, at any
   time, cancel the contract." P01: "A dating service contract shall be in writing". -/
def buyerMayCancelAnytime (c : Case) : Bool :=
  !(c.inWriting && copyOk c && statementOk c && firstPageOk c && termOk c)

#guard !buyerMayCancelAnytime { }
#guard buyerMayCancelAnytime { inWriting := false }
#guard buyerMayCancelAnytime { copyGivenAtSigning := false }
#guard !buyerMayCancelAnytime { copyGivenAtSigning := false, isOnline := true, onlineDirectLink := true, onlineProvidesCopyOnRequest := true }
#guard buyerMayCancelAnytime { copyGivenAtSigning := false, isOnline := true, onlineDirectLink := true }
#guard buyerMayCancelAnytime { cancelStatementPoints := 9 }
#guard !buyerMayCancelAnytime { cancelStatementPoints := 10 }
#guard buyerMayCancelAnytime { cancelStatementBold := false }
#guard !buyerMayCancelAnytime { hasCancelStatementNearSignature := false, isOnline := true, onlineStatementStandAloneFirstParagraph := true }
#guard buyerMayCancelAnytime { hasCancelStatementNearSignature := false, onlineStatementStandAloneFirstParagraph := true }
#guard buyerMayCancelAnytime { firstPageHasOperatorAndDate := false }
#guard !buyerMayCancelAnytime { firstPageHasOperatorAndDate := false, isOnline := true, onlineFirstParagraphHasNameAndEmail := true }
#guard !buyerMayCancelAnytime { paymentMonths := 24 }
#guard buyerMayCancelAnytime { paymentMonths := 25 }
#guard buyerMayCancelAnytime { termMeasuredByLife := true }
#guard !buyerMayCancelAnytime { serviceStartMonths := 6, serviceEndMonths := 36 }
#guard buyerMayCancelAnytime { serviceStartMonths := 7 }
#guard buyerMayCancelAnytime { serviceEndMonths := 37 }
#guard !buyerMayCancelAnytime { isOnline := true, paymentMonths := 30, onlineInitialTermMonths := 12, onlineSubsequentTermMonths := 12 }
#guard buyerMayCancelAnytime { isOnline := true, paymentMonths := 30, onlineInitialTermMonths := 13, onlineSubsequentTermMonths := 12 }
#guard buyerMayCancelAnytime { isOnline := true, paymentMonths := 30, onlineInitialTermMonths := 12, onlineSubsequentTermMonths := 13 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- compliant offline contract (P01-P10): all defaults comply
#guard (buyerMayCancelAnytime {} == false)

-- not in writing (P01 P12): must be in writing
#guard (buyerMayCancelAnytime {inWriting := false} == true)

-- offline, no copy (P02 P12): copy must be provided at signing
#guard (buyerMayCancelAnytime {copyGivenAtSigning := false} == true)

-- statement 9 point (P03): at least 10-point
#guard (buyerMayCancelAnytime {cancelStatementPoints := 9} == true)

-- statement 11 point (P03): above 10-point
#guard (buyerMayCancelAnytime {cancelStatementPoints := 11} == false)

-- statement not bold (P03): boldface required
#guard (buyerMayCancelAnytime {cancelStatementBold := false} == true)

-- no statement near signature, offline (P03): statement required near signature
#guard (buyerMayCancelAnytime {hasCancelStatementNearSignature := false} == true)

-- no first-page info, offline (P07): first page must have operator name, address and date
#guard (buyerMayCancelAnytime {firstPageHasOperatorAndDate := false} == true)

-- payments over 24 months (P09): two years is not in excess of two years
#guard (buyerMayCancelAnytime {paymentMonths := 24} == false)

-- payments over 25 months (P09): in excess of two years
#guard (buyerMayCancelAnytime {paymentMonths := 25} == true)

-- term measured by life (P09): forbidden
#guard (buyerMayCancelAnytime {termMeasuredByLife := true} == true)

-- services start month 7 (P10): must begin within six months
#guard (buyerMayCancelAnytime {serviceStartMonths := 7, serviceEndMonths := 12} == true)

-- services end month 36 (P10): ending within three years
#guard (buyerMayCancelAnytime {serviceStartMonths := 1, serviceEndMonths := 36} == false)

-- services end month 37 (P10): beyond three years
#guard (buyerMayCancelAnytime {serviceStartMonths := 1, serviceEndMonths := 37} == true)

-- online, link and PDF on request (P02): online copy exception met
#guard (buyerMayCancelAnytime {isOnline := true, copyGivenAtSigning := false, onlineDirectLink := true, onlineProvidesCopyOnRequest := true} == false)

-- online, link but no PDF (P02): both conditions needed
#guard (buyerMayCancelAnytime {isOnline := true, copyGivenAtSigning := false, onlineDirectLink := true, onlineProvidesCopyOnRequest := false} == true)

-- offline cannot use link exception (P02): exception only for online services
#guard (buyerMayCancelAnytime {isOnline := false, copyGivenAtSigning := false, onlineDirectLink := true, onlineProvidesCopyOnRequest := true} == true)

-- online, statement in stand-alone first paragraph (P06): (b)(1) placement does not otherwise apply
#guard (buyerMayCancelAnytime {isOnline := true, hasCancelStatementNearSignature := false, onlineStatementStandAloneFirstParagraph := true} == false)

-- online, statement nowhere (P03 P06): neither placement
#guard (buyerMayCancelAnytime {isOnline := true, hasCancelStatementNearSignature := false, onlineStatementStandAloneFirstParagraph := false} == true)

-- online, name and email in first paragraph (P08): (c)(1) other requirements do not apply
#guard (buyerMayCancelAnytime {isOnline := true, firstPageHasOperatorAndDate := false, onlineFirstParagraphHasNameAndEmail := true} == false)

-- online, 1-year terms, services end month 48 (P11): (d)(1) does not apply to one-year online terms
#guard (buyerMayCancelAnytime {isOnline := true, serviceEndMonths := 48, onlineInitialTermMonths := 12, onlineSubsequentTermMonths := 12} == false)

-- online, initial term 13 months, services end month 48 (P10 P11): initial term over one year, so (d)(1) applies; 48 > 36
#guard (buyerMayCancelAnytime {isOnline := true, serviceEndMonths := 48, onlineInitialTermMonths := 13, onlineSubsequentTermMonths := 12} == true)

-- offline with one-year terms, end month 48 (P10 P11): (d)(2) only for online contracts
#guard (buyerMayCancelAnytime {isOnline := false, serviceEndMonths := 48, onlineInitialTermMonths := 12, onlineSubsequentTermMonths := 12} == true)

end CaliforniaLaw.CIV.S1694_2
