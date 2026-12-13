/-!
# Civil Code § 1748.11

Status: **passed**

## The law

Stats. 2001, Ch. 159, Sec. 33 (SB 662, 2001-02 session). In force from 2002-01-01.

**P01** (a) Any application form or preapproved written solicitation for an open-end credit card account to be used for personal, family, or household purposes that is mailed on or after October 1, 1987, to a consumer residing in this state by or on behalf of a creditor, whether or not the creditor is located in this state, other than an application form or solicitation included in a magazine, newspaper, or other publication distributed by someone other than the creditor, shall contain or be accompanied by either of the following
disclosures:

**P02** (1) A disclosure of each of the following, if applicable:

**P03** (A) Any periodic rate or rates that may be applied to the account, expressed as an annual percentage rate or rates.

**P04** If the account is subject to a variable rate, the creditor may instead either disclose the rate as of a specific date and indicate that the rate may vary, or identify the index and any amount or percentage added to, or subtracted from, that index and used to determine the rate.

**P05** For purposes of this section, that amount or percentage shall be referred to as the “spread.”

**P06** (B) Any membership or participation fee that may be imposed for availability of a credit card account, expressed as an annualized amount.

**P07** (C) Any per transaction fee that may be imposed on purchases,
expressed as an amount or as a percentage of the transaction, as applicable.

**P08** (D) If the creditor provides a period during which the consumer may repay the full balance reflected on a billing statement that is attributable to purchases of goods or services from the creditor or from merchants participating in the credit card plan, without the imposition of additional finance charges, the creditor shall either disclose the number of days of that period, calculated from the closing date of the prior billing cycle to the date designated in the billing statement sent to the consumer as the date by which that payment must be received to avoid additional finance charges, or describe the manner in which the period is calculated.

**P09** For purposes of this section, the period shall be referred to as the “free period” or “free-ride period.” If the creditor does not provide this period for purchases, the disclosure shall so indicate.

**P10** (2) A disclosure that satisfies the initial disclosure statement requirements of Regulation Z.

**P11** (b) A creditor need not present the disclosures required by paragraph (1) of subdivision (a) in chart form or use any specific terminology, except as expressly provided in this section.

**P12** The following chart shall not be construed in any way as a standard by which to determine whether a creditor who elects not to use such a chart has provided the required disclosures in a manner that satisfies paragraph (1) of subdivision (a).

**P13** However, disclosures shall be conclusively presumed to satisfy the requirements of paragraph (1) of subdivision (a) if a chart with captions substantially as follows is completed with the applicable terms offered by the creditor, or if the creditor presents the applicable terms in tabular, list, or narrative format using terminology substantially similar to the captions
included in the following chart:

**P14** THE FOLLOWING INFORMATION IS PROVIDED PURSUANT TO THE
AREIAS CREDIT CARD FULL DISCLOSURE ACT OF 1986:

**P15** INTEREST RATES, FEES, AND FREE-RIDE PERIOD FOR PURCHASES
UNDER THIS CREDIT CARD ACCOUNT
|
ANNUAL
PER-
CENTAGE
RATE (1)
|
VARIABLE
RATE
INDEX AND
SPREAD (2)
|
ANNUAL-
IZED
MEMBER-
SHIP
OR PARTICI-
PATION
FEE
|
TRANS-
ACTION
FEE
|
FREE–RIDE
PERIOD (3)
|
|

**P16** (1) For fixed interest rates.

**P17** If variable rate, creditor may elect to disclose a rate as of a specified date and indicate that the rate may vary.

**P18** (2) For variable interest rates.

**P19** If fixed rate, creditor may eliminate the column, leave the column blank, or indicate “No” or “None” or “Does not apply.”

**P20** (3) For example, “30 days” or “Yes, if full payment is received by next billing date” or “Yes, if full new balance is paid by due date.”

**P21** (c) For purposes of this section, “Regulation Z” has the meaning attributed to it under Section 1802.18, and all of the terms used in this section have the same meaning as attributed to them
in federal Regulation Z (12 C.F.R. 226.1 et seq.).

**P22** For the purposes of this section, “open-end credit card account” does not include an account accessed by a device described in paragraph (2) of subdivision (a) of Section 1747.02.

**P23** (d) Nothing in this section shall be deemed or construed to prohibit a creditor from disclosing additional terms, conditions, or information, whether or not relating to the disclosures required under this section, in conjunction with the disclosures required by this section.

**P24** (e) If a creditor is required under federal law to make any disclosure of the terms applicable to a credit card account in connection with application forms or solicitations, the creditor shall be deemed to have complied with the requirements of paragraph (1) of subdivision (a) with respect to those application forms or solicitations if the creditor complies with the federal
disclosure requirement.

**P25** For example, in lieu of complying with the requirements of paragraph (1) of subdivision (a), a creditor has the option of disclosing the specific terms required to be disclosed in an advertisement under Regulation Z, if the application forms or solicitations constitute advertisements in which specific terms must be disclosed under Regulation Z.

**P26** (f) If for any reason the requirements of this section do not apply equally to creditors located in this state and creditors not located in this state, then the requirements applicable to creditors located in this state shall automatically be reduced to the extent necessary to establish equal requirements for both categories of creditors, until it is otherwise determined by a court of law in a proceeding to which the creditor located in this state is a party.

**P27** (g) All application forms for an open-end credit card
account distributed in this state on or after October 1, 1987, other than by mail, shall contain a statement in substantially the following form:
“If you wish to receive disclosure of the terms of this credit card, pursuant to the Areias Credit Card Full Disclosure Act of 1986, check here and return to the address on this application.”
A box shall be printed in or next to this statement for placement of such a checkmark.

**P28** However, this subdivision does not apply if the application contains the disclosures provided for in this title.

**P29** (h) This title does not apply to any application form or written advertisement or an open-end credit card account where the credit to be extended will be secured by a lien on real or personal property or both real and personal property.

**P30** (i) This title does not apply to any person who is subject to Article 10.5 (commencing with Section 1810.20) of Chapter 1 of Title 2.
-/

/-!
## Choices made where the text is open

- The free-period disclosure is treated as always required: either the days or method, or a statement that there is no such period.
- Subdivision (g) is not limited by the personal, family or household purpose test or by the third-party publication exception, which the text states only for (a).
- Subdivision (f) (equal treatment of in-state and out-of-state creditors) turns on a court determination and is not modelled.
- Whether a partly complete chart or narrative gives the conclusive presumption in (b) is not modelled; only the content of the disclosures is checked.
- Whether (g) applies to a non-mail application form contained in a third-party publication, or to one taken by a consumer not residing in California.
-/

/-!
## Points a checker marked as unclear or missing

- The equal-treatment reduction in (f) (P26) is not modelled. It could lower the duties of in-state creditors.
- The chart and format presumption (P11-P20) is folded into the rateDisclosed / ...Disclosed Bools, so it cannot be tested separately.
-/

namespace CaliforniaLaw.CIV.S1748_11

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 1987. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- How an application form or solicitation was distributed (P01, P27). -/
inductive Distribution where
  /-- Mailed to a consumer by or on behalf of a creditor (P01). -/
  | mailed
  /-- Distributed in this state other than by mail (P27). -/
  | otherThanMail
  deriving DecidableEq, Repr

/-- What kind of document it is (P01, P27). -/
inductive DocKind where
  /-- An application form (P01, P27). -/
  | applicationForm
  /-- A preapproved written solicitation that is not an application form (P01). Subdivision (g) does not reach it. -/
  | preapprovedSolicitation
  deriving DecidableEq, Repr

/-- One application form or preapproved written solicitation for a credit card account. -/
structure Case where
  /-- Application form or preapproved solicitation (P01, P27). -/
  kind : DocKind := DocKind.applicationForm
  /-- How it was distributed (P01, P27). -/
  distribution : Distribution := Distribution.mailed
  /-- Date it was mailed or distributed (P01, P27). The section applies on or after 1987-10-01. -/
  date : Date := ⟨2000, 1, 1⟩
  /-- The recipient is a consumer residing in California (P01). -/
  consumerResidesInCA : Bool := true
  /-- The account is an open-end credit card account (per P01 and Regulation Z terms), apart from the exclusion in accessedByExcludedDevice (P01, P21). -/
  isOpenEndAccount : Bool := true
  /-- The account is to be used for personal, family, or household purposes (P01). Needed for subdivision (a) only, not (g). -/
  personalFamilyHousehold : Bool := true
  /-- The account is accessed by a device described in Civil Code 1747.02(a)(2); such accounts are not "open-end credit card accounts" (P22). -/
  accessedByExcludedDevice : Bool := false
  /-- The form or solicitation is included in a magazine, newspaper, or other publication distributed by someone other than the creditor (P01). -/
  inThirdPartyPublication : Bool := false
  /-- The credit extended will be secured by a lien on real and/or personal property (P29). -/
  securedByLien : Bool := false
  /-- The creditor is subject to Article 10.5 (commencing Section 1810.20) of Chapter 1 of Title 2 (P30). -/
  subjectToArticle10_5 : Bool := false
  /-- A periodic rate may be applied to the account, so an annual percentage rate disclosure applies (P03). -/
  periodicRateApplies : Bool := true
  /-- The mailing discloses the periodic rate(s) as annual percentage rate(s); for a variable rate, either the rate as of a specific date with a statement that it may vary, or the index and spread (P03, P04). -/
  rateDisclosed : Bool := false
  /-- A membership or participation fee may be imposed for availability of the account (P06). -/
  membershipFeeApplies : Bool := false
  /-- That fee is disclosed as an annualized amount (P06). -/
  membershipFeeDisclosed : Bool := false
  /-- A per transaction fee may be imposed on purchases (P07). -/
  transactionFeeApplies : Bool := false
  /-- That fee is disclosed as an amount or a percentage of the transaction (P07). -/
  transactionFeeDisclosed : Bool := false
  /-- The creditor provides a free (free-ride) period for purchases (P08). If false, the creditor must say there is none. -/
  freePeriodProvided : Bool := false
  /-- If a free period is provided: the number of days (closing date of prior cycle to payment due date) or the manner of calculation is disclosed. If none is provided: the disclosure says so (P08, P09). -/
  freePeriodDisclosed : Bool := false
  /-- The mailing contains or is accompanied by a disclosure satisfying the Regulation Z initial disclosure statement (P10). -/
  hasRegZInitialDisclosure : Bool := false
  /-- Federal law requires the creditor to disclose terms with this form or solicitation, and the creditor complies with that federal requirement (P24, P25). -/
  compliesWithFederalDisclosure : Bool := false
  /-- A non-mail application contains the disclosures provided for in this title (P28). -/
  nonMailHasTitleDisclosures : Bool := false
  /-- A non-mail application contains the substantially-worded "check here" statement with a box (P27). -/
  hasCheckHereStatement : Bool := false
  deriving DecidableEq, Repr

/-
"mailed on or after October 1, 1987" / "distributed in this state on or after October 1, 1987":
the date is on or after 1987-10-01.
-/
def onOrAfterOct1987 (d : Date) : Bool :=
  decide (1987 < d.year ∨ (d.year = 1987 ∧ (10 < d.month ∨ (d.month = 10 ∧ 1 ≤ d.day))))

/-
(c) "'open-end credit card account' does not include an account accessed by a device described in
paragraph (2) of subdivision (a) of Section 1747.02." (h) "This title does not apply to any
application form or written advertisement or an open-end credit card account where the credit to be
extended will be secured by a lien ..." (i) "This title does not apply to any person who is subject
to Article 10.5 ..."
-/
def accountCovered (c : Case) : Bool :=
  c.isOpenEndAccount && !c.accessedByExcludedDevice && !c.securedByLien &&
  !c.subjectToArticle10_5

/-
(a)(1) "A disclosure of each of the following, if applicable": (A) periodic rate(s) as APR;
(B) membership or participation fee; (C) per transaction fee; (D) free period: either disclose it,
or "If the creditor does not provide this period for purchases, the disclosure shall so indicate."
So the free period disclosure is always needed (freePeriodDisclosed), the others only if applicable.
-/
def paragraph1Complete (c : Case) : Bool :=
  (!c.periodicRateApplies || c.rateDisclosed) &&
  (!c.membershipFeeApplies || c.membershipFeeDisclosed) &&
  (!c.transactionFeeApplies || c.transactionFeeDisclosed) &&
  c.freePeriodDisclosed

/-
(a) "Any application form or preapproved written solicitation for an open-end credit card account to
be used for personal, family, or household purposes that is mailed on or after October 1, 1987, to a
consumer residing in this state ..., other than an application form or solicitation included in a
magazine, newspaper, or other publication distributed by someone other than the creditor".
-/
def mailedCovered (c : Case) : Bool :=
  decide (c.distribution = Distribution.mailed) && onOrAfterOct1987 c.date &&
  c.consumerResidesInCA && c.personalFamilyHousehold && !c.inThirdPartyPublication &&
  accountCovered c

/-- Whether the mailed form or solicitation violates subdivision (a): true if the section requires a disclosure and it is lacking (neither paragraph (a)(1) disclosures complete for every applicable element, nor the Regulation Z disclosure (a)(2), nor federal compliance (e)); false otherwise, including when the section does not apply. Does NOT cover the format/chart rules or the equal-treatment reduction of subdivision (f). -/
/-
(a) "shall contain or be accompanied by either of the following disclosures: (1) ... (2) A disclosure
that satisfies the initial disclosure statement requirements of Regulation Z."
(e) "the creditor shall be deemed to have complied with the requirements of paragraph (1) of
subdivision (a) ... if the creditor complies with the federal disclosure requirement."
-/
def mailedDisclosureViolation (c : Case) : Bool :=
  mailedCovered c &&
  !(paragraph1Complete c || c.hasRegZInitialDisclosure || c.compliesWithFederalDisclosure)

/-- Whether the non-mail application form violates subdivision (g): true if it is an application form for an open-end credit card account distributed in this state other than by mail on or after 1987-10-01, not excluded by (h), (i) or the 1747.02 device exclusion, lacks the title's disclosures, and does not carry the "check here" statement. False for preapproved solicitations that are not application forms. Does NOT cover mailed forms. -/
/-
(g) "All application forms for an open-end credit card account distributed in this state on or after
October 1, 1987, other than by mail, shall contain a statement in substantially the following form:
'If you wish to receive disclosure of the terms of this credit card ... check here ...' A box shall
be printed ... However, this subdivision does not apply if the application contains the disclosures
provided for in this title."
-/
def nonMailStatementViolation (c : Case) : Bool :=
  decide (c.kind = DocKind.applicationForm) &&
  decide (c.distribution = Distribution.otherThanMail) &&
  onOrAfterOct1987 c.date && accountCovered c &&
  !c.nonMailHasTitleDisclosures && !c.hasCheckHereStatement

#guard mailedDisclosureViolation {} = true
#guard mailedDisclosureViolation { rateDisclosed := true, freePeriodDisclosed := true } = false
#guard mailedDisclosureViolation { rateDisclosed := true } = true
#guard mailedDisclosureViolation { rateDisclosed := true, freePeriodDisclosed := true, membershipFeeApplies := true } = true
#guard mailedDisclosureViolation { rateDisclosed := true, freePeriodDisclosed := true, membershipFeeApplies := true, membershipFeeDisclosed := true } = false
#guard mailedDisclosureViolation { rateDisclosed := true, freePeriodDisclosed := true, transactionFeeApplies := true } = true
#guard mailedDisclosureViolation { periodicRateApplies := false, freePeriodDisclosed := true } = false
#guard mailedDisclosureViolation { hasRegZInitialDisclosure := true } = false
#guard mailedDisclosureViolation { compliesWithFederalDisclosure := true } = false
#guard mailedDisclosureViolation { date := ⟨1987, 10, 1⟩ } = true
#guard mailedDisclosureViolation { date := ⟨1987, 9, 30⟩ } = false
#guard mailedDisclosureViolation { securedByLien := true } = false
#guard mailedDisclosureViolation { subjectToArticle10_5 := true } = false
#guard mailedDisclosureViolation { inThirdPartyPublication := true } = false
#guard mailedDisclosureViolation { accessedByExcludedDevice := true } = false
#guard mailedDisclosureViolation { personalFamilyHousehold := false } = false
#guard mailedDisclosureViolation { consumerResidesInCA := false } = false
#guard mailedDisclosureViolation { kind := DocKind.preapprovedSolicitation } = true
#guard mailedDisclosureViolation { distribution := Distribution.otherThanMail } = false
#guard nonMailStatementViolation { distribution := Distribution.otherThanMail } = true
#guard nonMailStatementViolation { distribution := Distribution.otherThanMail, hasCheckHereStatement := true } = false
#guard nonMailStatementViolation { distribution := Distribution.otherThanMail, nonMailHasTitleDisclosures := true } = false
#guard nonMailStatementViolation { distribution := Distribution.otherThanMail, kind := DocKind.preapprovedSolicitation } = false
#guard nonMailStatementViolation { distribution := Distribution.otherThanMail, date := ⟨1987, 9, 30⟩ } = false
#guard nonMailStatementViolation { distribution := Distribution.otherThanMail, date := ⟨1987, 10, 1⟩ } = true
#guard nonMailStatementViolation { distribution := Distribution.otherThanMail, securedByLien := true } = false
#guard nonMailStatementViolation { distribution := Distribution.otherThanMail, personalFamilyHousehold := false } = true
#guard nonMailStatementViolation {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- mailed, nothing disclosed (P01 P02 P03): rate applies and not disclosed
#guard (mailedDisclosureViolation {} == true)

-- mailed, all (a)(1) disclosed (P02 P03 P08 P09): complete
#guard (mailedDisclosureViolation {rateDisclosed := true, freePeriodDisclosed := true} == false)

-- no free-period statement (P09): must say none provided
#guard (mailedDisclosureViolation {rateDisclosed := true, freePeriodDisclosed := false} == true)

-- membership fee not disclosed (P06): applicable element missing
#guard (mailedDisclosureViolation {rateDisclosed := true, freePeriodDisclosed := true, membershipFeeApplies := true} == true)

-- transaction fee not disclosed (P07): applicable element missing
#guard (mailedDisclosureViolation {rateDisclosed := true, freePeriodDisclosed := true, transactionFeeApplies := true} == true)

-- no periodic rate (P02 P03): if applicable
#guard (mailedDisclosureViolation {periodicRateApplies := false, freePeriodDisclosed := true} == false)

-- Reg Z disclosure (P10): (a)(2)
#guard (mailedDisclosureViolation {hasRegZInitialDisclosure := true} == false)

-- federal compliance (P24): (e)
#guard (mailedDisclosureViolation {compliesWithFederalDisclosure := true} == false)

-- mailed 1987-09-30 (P01): before Oct 1 1987
#guard (mailedDisclosureViolation {date := ⟨1987, 9, 30⟩} == false)

-- mailed 1987-10-01 (P01): on the date
#guard (mailedDisclosureViolation {date := ⟨1987, 10, 1⟩} == true)

-- consumer outside CA (P01): residing in this state
#guard (mailedDisclosureViolation {consumerResidesInCA := false} == false)

-- in third-party publication (P01): excluded
#guard (mailedDisclosureViolation {inThirdPartyPublication := true} == false)

-- business purpose (P01): personal use only
#guard (mailedDisclosureViolation {personalFamilyHousehold := false} == false)

-- secured by lien mailed (P29): (h)
#guard (mailedDisclosureViolation {securedByLien := true} == false)

-- Article 10.5 mailed (P30): (i)
#guard (mailedDisclosureViolation {subjectToArticle10_5 := true} == false)

-- excluded device mailed (P22): not open-end credit card account
#guard (mailedDisclosureViolation {accessedByExcludedDevice := true} == false)

-- preapproved solicitation mailed (P01): solicitation covered
#guard (mailedDisclosureViolation {kind := DocKind.preapprovedSolicitation} == true)

-- non-mail form not (a) (P01): (a) is mailed only
#guard (mailedDisclosureViolation {distribution := Distribution.otherThanMail} == false)

-- non-mail form lacking statement (P27): (g)
#guard (nonMailStatementViolation {distribution := Distribution.otherThanMail} == true)

-- non-mail with check-here (P27): complies
#guard (nonMailStatementViolation {distribution := Distribution.otherThanMail, hasCheckHereStatement := true} == false)

-- non-mail with title disclosures (P28): P28
#guard (nonMailStatementViolation {distribution := Distribution.otherThanMail, nonMailHasTitleDisclosures := true} == false)

-- non-mail 1987-09-30 and business (P27): date limit; (g) has no purpose limit
#guard (nonMailStatementViolation {distribution := Distribution.otherThanMail, date := ⟨1987, 9, 30⟩} == false && nonMailStatementViolation {distribution := Distribution.otherThanMail, date := ⟨1987, 10, 1⟩, personalFamilyHousehold := false} == true)

-- non-mail preapproved or mailed (P27): (g) only non-mail application forms
#guard (nonMailStatementViolation {distribution := Distribution.otherThanMail, kind := DocKind.preapprovedSolicitation} == false && nonMailStatementViolation {} == false)

-- non-mail secured or 10.5 (P29 P30): (h), (i)
#guard (nonMailStatementViolation {distribution := Distribution.otherThanMail, securedByLien := true} == false && nonMailStatementViolation {distribution := Distribution.otherThanMail, subjectToArticle10_5 := true} == false)

end CaliforniaLaw.CIV.S1748_11
