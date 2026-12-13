/-!
# Civil Code § 1748.22

Status: **passed**

## The law

Stats. 2000, Ch. 375, Sec. 4 (AB 1331, 1999-00 session). In force from 2001-01-01.

**P01** (a) On and after October 1, 1987, issuers of charge cards shall clearly and conspicuously disclose in any charge card application form or preapproved written solicitation for a charge card mailed to a consumer who resides in this state to apply for a charge card, whether or not the charge card issuer is located in this state, other than an application form or solicitation included in a magazine, newspaper, or other publication distributed by someone other than the charge card issuer, the following information:

**P02** (1) Any fee or charge assessed for or which may be assessed for the issuance or renewal of the charge card, expressed as an annualized amount.

**P03** The fee or charge required to be disclosed pursuant to this paragraph shall be denominated as an “annual fee.”

**P04** (2) The charge card does not permit the charge cardholder to defer payment of charges incurred by the use of the charge card upon receipt of a periodic statement of charges from the charge card issuer.

**P05** (3) Any fee that may be assessed for an extension of credit to a charge cardholder where the extension of credit is made by the charge card issuer, and is not a credit sale and where the charge cardholder receives the extension of credit in the form of cash or where the charge cardholder obtains the extension of credit through the use of a preprinted check, draft, or
similar credit device provided by the charge card issuer to obtain an extension of credit.

**P06** This fee shall be denominated as a “cash advance fee” in the disclosure required by this paragraph.

**P07** (b) A charge card issuer shall be conclusively presumed to have complied with the disclosure requirements of subdivision (a) if the table set out in subdivision (b) of Section 1748.11 is completed with the applicable terms offered by the charge card issuer in a clear and conspicuous manner and the completed table in subdivision (b) of Section 1748.11 is then provided to the person invited to apply for the charge card as a part of or in material which accompanies the charge card application or written advertisement which invites a person to apply for a charge card.

**P08** The charge card issuer shall include as part of table set out in subdivision (b) of Section 1748.11 the following sentences in the boxes or in a footnote
outside of the boxes that relate to the interest rate disclosure: “This is a charge card which does not permit the charge cardholder to pay for purchases made using this charge card in installments.

**P09** All charges made by a person to whom the charge card is issued are due and payable upon the receipt of a periodic statement of charges by the charge cardholder.”
The inclusion or exclusion of an expiration date with table set out in subdivision (b) of Section 1748.11 or the use of footnotes in the boxes of the table to set out the information required to be disclosed by this section outside of the boxes of the table set out in subdivision (b) of Section 1748.11 shall not affect the conclusive presumption of compliance pursuant to this subdivision.

**P10** If a charge card issuer does not offer or require one of the selected attributes of credit cards in the table set out in subdivision (b) of Section 1748.11 the charge card issuer shall employ the phrase in the appropriate box
or in the appropriate footnote “Not offered” or “Not required” or a substantially similar phrase without losing the conclusive presumption of compliance with the requirements of subdivision (a).

**P11** If one of the selected attributes of charge cards required to be disclosed pursuant to subdivision (a) is not applicable to the charge card issuer, the charge card issuer may employ in the appropriate box or in the appropriate footnote outside of the box in the table set out in subdivision (b) of Section 1748.11 the phrase “Not applicable” or a substantially similar phrase without losing the conclusive presumption of compliance with the requirements of subdivision (a).

**P12** (c) Nothing in this section shall be deemed or construed to prohibit a charge card issuer from disclosing additional terms, conditions, or information, whether or not relating to the disclosures required under this section by subdivision (a) or in connection with the disclosure provided
in subdivision (b), in conjunction with the disclosures required by this section.

**P13** (d) If the charge card issuer offers to the charge cardholder any program or service under which the charge cardholder may elect to access open-end credit, the charge card issuer shall provide to the charge cardholder, before the charge cardholder has the right to access that credit, the initial disclosure statement required by Regulation Z, as defined in subdivision (c) of Section 1748.10.

**P14** (e) All charge card application forms distributed in this state on or after October 1, 1987, other than by mail, shall contain a statement in substantially the following form:
“If you wish to receive disclosure of the terms of this credit card, pursuant to the Areias Charge Card Full Disclosure Act of 1986, check here and return to the address on this application.”
A box shall be printed in or next to this statement for placing such a checkmark.

**P15** However, this subdivision does not apply if the application contains the disclosures provided for in this title.
-/

/-!
## Choices made where the text is open

- The "On and after October 1, 1987" start date for (a) and (e) is not a header fact, so I did not model it; all cases are assumed to be on or after that date.
- Does (e) (non-mail applications) apply to forms in third-party publications? (e) has no publication exception, so I applied it whenever the form is not mailed to a California consumer; (a) excludes publications.
- (e) speaks of forms "distributed in this state", while the header fact is about a consumer who resides in California. I used toCaliforniaConsumer for both; if false, neither (a) nor (e) applies and I return 1 for them.
- Does (d) (Regulation Z disclosure) apply whatever the application's distribution or consumer? I applied it whenever the issuer offers the open-end credit program.
- The conclusive presumption (b): I required the table be provided, contain the two required sentences, and mark unused attributes. Whether failing to mark unused attributes defeats the presumption, or merely fails to preserve it, is not fully clear ("without losing the conclusive presumption" suggests it is lost).
- If the presumption is lost, I let direct disclosure under (a) still satisfy the section. Whether a table that is partly defective can still be a failure even with correct direct disclosure is unclear.
- "Clearly and conspicuously" and "annualized" are folded into the header facts; they are court questions.
- Header gap: no fact says whether the table was given to the person "invited to apply"; it is folded into tableProvided.
- P09 says an expiration date or footnotes do not affect the presumption; there is no fact for it, so it has no effect.
- Table provided but missing the P08/P09 sentences: whether the conclusive presumption is lost or only the P08 duty is breached.
- Table provided but unused attributes not marked "Not offered"/"Not applicable": P10 says "shall" for not offered/required while P11 says "may" for not applicable, and the fact field combines them.
- A card with no issuance or renewal fee: whether annualFeeDisclosed false still fails (a)(1).
- Non-mail forms in a third-party publication, or non-mail forms with toCaliforniaConsumer false: whether (e) applies.
- Mailed forms in a third-party publication: whether any duty applies.
-/

/-!
## Points a checker marked as unclear or missing

- P02 requires disclosing 'any fee' for issuance/renewal; there is no hasAnnualFee fact, so a card with no annual fee requires annualFeeDisclosed = true (read as vacuously satisfied) to comply. Asymmetric with hasCashAdvanceFee but expressible.
- P11 says the issuer 'may' use 'Not applicable'; the code folds not-offered/not-required (P10, 'shall') and not-applicable (P11, 'may') into one tableUnusedAttributesMarked flag that is required for the presumption.
- P08 sentences are treated as a condition of the conclusive presumption; fair reading of 'shall include as part of table'.
- (e) applies to forms 'distributed in this state'; the code uses toCaliforniaConsumer as a proxy. The Oct 1, 1987 start dates in P01 and P14 are not modeled (irrelevant after that date).
-/

namespace CaliforniaLaw.CIV.S1748_22

/-- How a charge card issuer made a disclosure (CIV 1748.22). -/
inductive Placement where
  /-- Disclosed in the application or solicitation itself. -/
  | inForm
  /-- Not disclosed. -/
  | notDisclosed
  deriving DecidableEq, Repr

/-- Facts about one charge card application or solicitation (CIV 1748.22). -/
structure Case where
  /-- True if the form or solicitation is sent to a consumer who resides in California to apply for a charge card (P01). -/
  toCaliforniaConsumer : Bool := true
  /-- True if the form or solicitation is included in a magazine, newspaper or other publication distributed by someone other than the issuer. Then (a) does not apply (P01). -/
  inThirdPartyPublication : Bool := false
  /-- True if it is distributed by mail (P01). False if distributed other than by mail, where subdivision (e) applies (P14). -/
  distributedByMail : Bool := true
  /-- True if the issuer clearly and conspicuously disclosed any fee for issuance or renewal as an annualized amount labelled "annual fee" (P02, P03). -/
  annualFeeDisclosed : Bool := false
  /-- True if the issuer clearly and conspicuously disclosed that the card does not permit deferring payment upon receipt of a periodic statement (P04). -/
  noDeferralDisclosed : Bool := false
  /-- True if the card has a fee for cash advances (extensions of credit by cash or preprinted check or similar device that are not credit sales) (P05). -/
  hasCashAdvanceFee : Bool := false
  /-- True if the cash advance fee was disclosed labelled "cash advance fee" (P05, P06). -/
  cashAdvanceFeeDisclosed : Bool := false
  /-- True if the completed table in Civil Code 1748.11(b) was clearly and conspicuously provided with or in the material accompanying the application or advertisement (P07). -/
  tableProvided : Bool := false
  /-- True if the table includes the two required sentences about no installment payments and charges due on receipt of statement (P08, P09). -/
  tableHasRequiredSentences : Bool := false
  /-- True if every table attribute not offered or not required or not applicable is marked "Not offered", "Not required", "Not applicable" or a substantially similar phrase (P10, P11). -/
  tableUnusedAttributesMarked : Bool := true
  /-- True if the issuer offers a program under which the cardholder may elect to access open-end credit (P13). -/
  offersOpenEndCreditProgram : Bool := false
  /-- True if the Regulation Z initial disclosure statement was given before the cardholder had the right to access that credit (P13). -/
  regZDisclosureGivenBeforeAccess : Bool := false
  /-- True if the non-mail application contains the statement offering disclosure of terms, with a checkbox (P14). -/
  nonMailStatementWithBox : Bool := false
  /-- True if the application itself contains the disclosures provided for in this title (P15). -/
  applicationContainsDisclosures : Bool := false
  deriving DecidableEq, Repr

-- Helpers (not part of the header).
/- P01: (a) applies to a form or solicitation mailed to a California consumer, other than one in a
   third-party publication. -/
def subdivisionAApplies (c : Case) : Bool :=
  c.toCaliforniaConsumer && c.distributedByMail && !c.inThirdPartyPublication

/- P02-P06: direct disclosure of the annual fee, the no-deferral statement, and (if the card has one) the
   cash advance fee. -/
def directDisclosureMade (c : Case) : Bool :=
  c.annualFeeDisclosed && c.noDeferralDisclosed && (!c.hasCashAdvanceFee || c.cashAdvanceFeeDisclosed)

/- P07-P11: "conclusively presumed to have complied ... if the table ... is completed ... in a clear and
   conspicuous manner and ... provided", with the two sentences (P08, P09) and the "Not offered" style
   phrases (P10, P11). An expiration date or footnote placement does not matter (P09). -/
def conclusivePresumption (c : Case) : Bool :=
  c.tableProvided && c.tableHasRequiredSentences && c.tableUnusedAttributesMarked

/- P01 / P07: (a) is met by direct disclosure or by the conclusive presumption. -/
def subdivisionAMet (c : Case) : Bool :=
  !subdivisionAApplies c || directDisclosureMade c || conclusivePresumption c

/- P13: "(d) ... shall provide ... before the charge cardholder has the right to access that credit, the
   initial disclosure statement required by Regulation Z". -/
def subdivisionDMet (c : Case) : Bool :=
  !c.offersOpenEndCreditProgram || c.regZDisclosureGivenBeforeAccess

/- P14, P15: "(e) All charge card application forms distributed in this state ... other than by mail,
   shall contain a statement ... However, this subdivision does not apply if the application contains the
   disclosures provided for in this title." -/
def subdivisionEMet (c : Case) : Bool :=
  !(c.toCaliforniaConsumer && !c.distributedByMail)
    || c.nonMailStatementWithBox || c.applicationContainsDisclosures

/-- Whether the issuer meets the disclosure duties of this section for this application: 1 if it complies, 0 if it does not. It covers subdivisions (a), (b) (conclusive presumption), (d) and (e). Extra disclosures allowed by (c) never change the answer. It does NOT cover other sections or penalties. -/
/- The duties of (a), (d) and (e) must all be met, each only where it applies; (b) is an alternative way
   to meet (a); (c) (extra disclosures permitted, P12) has no effect on the answer. -/
def complies (c : Case) : Nat :=
  if subdivisionAMet c && subdivisionDMet c && subdivisionEMet c then 1 else 0

def full : Case :=
  { annualFeeDisclosed := true, noDeferralDisclosed := true }

#guard complies full == 1
#guard complies {} == 0
#guard complies { full with annualFeeDisclosed := false } == 0
#guard complies { full with noDeferralDisclosed := false } == 0
#guard complies { full with hasCashAdvanceFee := true } == 0
#guard complies { full with hasCashAdvanceFee := true, cashAdvanceFeeDisclosed := true } == 1
#guard complies { tableProvided := true, tableHasRequiredSentences := true } == 1
#guard complies { tableProvided := true, tableHasRequiredSentences := false } == 0
#guard complies { tableProvided := true, tableHasRequiredSentences := true, tableUnusedAttributesMarked := false } == 0
#guard complies { tableProvided := true, tableHasRequiredSentences := true, tableUnusedAttributesMarked := false, annualFeeDisclosed := true, noDeferralDisclosed := true } == 1
#guard complies { inThirdPartyPublication := true } == 1
#guard complies { toCaliforniaConsumer := false } == 1
#guard complies { full with offersOpenEndCreditProgram := true } == 0
#guard complies { full with offersOpenEndCreditProgram := true, regZDisclosureGivenBeforeAccess := true } == 1
#guard complies { distributedByMail := false } == 0
#guard complies { distributedByMail := false, nonMailStatementWithBox := true } == 1
#guard complies { distributedByMail := false, applicationContainsDisclosures := true } == 1
#guard complies { distributedByMail := false, nonMailStatementWithBox := true, offersOpenEndCreditProgram := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- mailed full disclosures (P01 P02 P04): required (a) disclosures made, no cash advance fee
#guard (complies {annualFeeDisclosed := true, noDeferralDisclosed := true} == 1)

-- annual fee missing (P01 P02): (a)(1) disclosure missing
#guard (complies {annualFeeDisclosed := false, noDeferralDisclosed := true} == 0)

-- no-deferral missing (P01 P04): (a)(2) disclosure missing
#guard (complies {annualFeeDisclosed := true, noDeferralDisclosed := false} == 0)

-- cash advance fee undisclosed (P05 P06): (a)(3) disclosure missing
#guard (complies {annualFeeDisclosed := true, noDeferralDisclosed := true, hasCashAdvanceFee := true, cashAdvanceFeeDisclosed := false} == 0)

-- cash advance fee disclosed (P05 P06): all disclosures made
#guard (complies {annualFeeDisclosed := true, noDeferralDisclosed := true, hasCashAdvanceFee := true, cashAdvanceFeeDisclosed := true} == 1)

-- table presumption (P07 P08 P09): conclusive presumption of compliance with (a)
#guard (complies {tableProvided := true, tableHasRequiredSentences := true} == 1)

-- table presumption covers cash fee (P07): presumption is conclusive
#guard (complies {hasCashAdvanceFee := true, tableProvided := true, tableHasRequiredSentences := true} == 1)

-- non-resident mailing (P01): (a) covers consumers residing in this state
#guard (complies {toCaliforniaConsumer := false} == 1)

-- third-party publication (P01): (a) excludes forms in publications distributed by others
#guard (complies {inThirdPartyPublication := true} == 1)

-- open-end without Reg Z (P13): (d) requires Reg Z disclosure before access
#guard (complies {annualFeeDisclosed := true, noDeferralDisclosed := true, offersOpenEndCreditProgram := true, regZDisclosureGivenBeforeAccess := false} == 0)

-- open-end with Reg Z (P13): (d) satisfied
#guard (complies {annualFeeDisclosed := true, noDeferralDisclosed := true, offersOpenEndCreditProgram := true, regZDisclosureGivenBeforeAccess := true} == 1)

-- table but open-end without Reg Z (P07 P13): presumption covers (a) only, not (d)
#guard (complies {tableProvided := true, tableHasRequiredSentences := true, offersOpenEndCreditProgram := true} == 0)

-- non-mail with statement (P14): (e) statement and box present
#guard (complies {distributedByMail := false, nonMailStatementWithBox := true} == 1)

-- non-mail without statement (P14): (e) statement required
#guard (complies {distributedByMail := false} == 0)

-- non-mail with disclosures instead (P14 P15): (e) does not apply if application contains disclosures
#guard (complies {distributedByMail := false, applicationContainsDisclosures := true} == 1)

-- non-mail statement, open-end no Reg Z (P13 P14): (d) still applies
#guard (complies {distributedByMail := false, nonMailStatementWithBox := true, offersOpenEndCreditProgram := true} == 0)

-- non-mail statement, open-end with Reg Z (P13 P14): (d) and (e) satisfied
#guard (complies {distributedByMail := false, nonMailStatementWithBox := true, offersOpenEndCreditProgram := true, regZDisclosureGivenBeforeAccess := true} == 1)

-- mailed nothing disclosed (P01): mailed to California consumer with no disclosures
#guard (complies {} == 0)

end CaliforniaLaw.CIV.S1748_22
