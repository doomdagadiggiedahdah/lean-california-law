/-!
# Civil Code § 1788.18

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 12 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** (a) Upon receipt from a debtor of all of the following, a debt collector shall cease collection activities until completion of the review provided in subdivision (d):

**P02** (1) A copy of a Federal Trade Commission (FTC) identity theft report, completed and signed by the debtor.

**P03** The debtor may choose, instead, to send a copy of a police report filed by the debtor alleging that the debtor is the victim of an identity theft crime, including, but not limited to, a violation of Section 530.5 of the Penal Code, for the specific debt being collected by the debt collector; however, the debt collector shall not also require a police report if the debtor submits an FTC identity theft report.

**P04** (2) The debtor’s written statement that the debtor claims to be the victim of identity theft with respect to the specific debt being collected by the debt collector.

**P05** (b) The written statement described in paragraph (2) of subdivision (a) shall consist of either of the following:

**P06** (1) A written statement that contains the content of the Identity Theft Victim’s Fraudulent Account Information Request offered to the public by the California Office of Privacy Protection.

**P07** (2) A written statement that certifies that the representations are true, correct, and contain no material omissions of fact to the best knowledge and belief of the person submitting the certification.

**P08** A person submitting the certification who declares as true any material matter pursuant to this subdivision that they know to be false is guilty of a misdemeanor.

**P09** The statement shall contain or be accompanied by the following, to the extent that an item listed below is relevant to the debtor’s allegation of identity theft with respect to the debt in question:

**P10** (A) A statement that the debtor is a victim of identity theft.

**P11** (B) A copy of the debtor’s driver’s license or identification card, as issued by the state.

**P12** (C) Any other identification document that supports the statement of identity theft.

**P13** (D) Specific facts supporting the claim of identity theft, if available.

**P14** (E) Any explanation showing that the debtor did not incur the debt.

**P15** (F) Any available correspondence disputing the debt after transaction information has been provided to the debtor.

**P16** (G) Documentation of the residence of the debtor at the time of the alleged debt.

**P17** This may include copies of bills and statements, such as utility bills, tax statements, or other statements from businesses sent to the debtor, showing that the debtor lived at another residence at the time the debt was incurred.

**P18** (H) A telephone number for contacting the debtor concerning any additional information or questions, or direction that further communications to the debtor be in writing only,
with the mailing address specified in the statement.

**P19** (I) To the extent the debtor has information concerning who may have incurred the debt, the identification of any person whom the debtor believes is responsible.

**P20** (J) An express statement that the debtor did not authorize the use of the debtor’s name or personal information for incurring the debt.

**P21** (K) The certification required pursuant to this paragraph shall be sufficient if it is in substantially the following form:
“I certify the representations made are true, correct, and
contain no material omissions of fact.
|
(Date and Place) (Signature) ”
|

**P22** (c) If a debtor notifies a debt collector orally that they are a victim of identity theft, the debt collector shall notify the debtor, orally or in writing, that the debtor’s claim must be in writing.

**P23** If a debtor notifies a debt collector in writing that they are a victim of identity theft,
but omits information required pursuant to subdivision (a) or, if applicable, the certification required pursuant to paragraph (2) of subdivision (b), if the debt collector does not cease collection activities, the debt collector shall provide written notice to the debtor of the additional information that is required, or the certification required pursuant to paragraph (2) of subdivision (b), as applicable, or send the debtor a copy of the Federal Trade Commission’s identity theft form.

**P24** (d) Within 10 business days of receiving the complete statement and information described in subdivision (a), the debt collector shall, if it furnished adverse information about the debtor to a consumer credit reporting agency, notify the consumer credit reporting agency that the account is disputed, and initiate a review considering all of the information
provided by the debtor and other information available to the debt collector in its file or from the creditor.

**P25** The debt collector shall send notice of its determination to the debtor no later than 10 business days after concluding the review.

**P26** The debt collector may recommence debt collection activities only upon making a good faith determination that the information does not establish that the debtor is not responsible for the specific debt in question.

**P27** The debt collector’s determination shall be made in a manner consistent with the provisions of subsection (1) of Section 1692f of Title 15 of the United States Code, as incorporated by Section 1788.17 of this code.

**P28** The debt collector shall notify the debtor in writing of that determination and the basis for that determination before proceeding with any further collection activities.

**P29** The debt collector’s determination shall be based on all of
the information provided by the debtor and other information available to the debt collector in its file or from the creditor.

**P30** (e) No inference or presumption that the debt is valid or invalid, or that the debtor is liable or not liable for the debt, shall arise if the debt collector decides after the review described in subdivision (d) to cease or recommence the debt collection activities.

**P31** The exercise or nonexercise of rights under this section is not a waiver of any other right or defense of the debtor or debt collector.

**P32** (f) The statement and supporting documents that comply with subdivision (a) may also satisfy, to the extent those documents meet the requirements of, the notice requirement of paragraph (5) of subdivision (c) of Section 1798.93.

**P33** (g) A debt collector who ceases collection activities under this section and does not recommence those collection activities shall do both of the following:

**P34** (1) If the debt collector has furnished adverse information to a consumer credit reporting agency, notify the agency to delete that
information no later than 10 business days after making its determination.

**P35** (2) Notify the creditor no later than 10 business days after making its determination that debt collection activities have been terminated based upon the debtor’s claim of identity theft.

**P36** (h) A debt collector who has possession of documents that the debtor is entitled to request from a creditor pursuant to Section 530.8 of the Penal Code is authorized to provide those documents to the debtor.

**P37** (i) Notwithstanding subdivision (h) of Section 1788.2, for the purposes of this section, “debtor” means a natural person, firm, association, organization, partnership, business trust, company, corporation, or limited liability company from
which a debt collector seeks to collect a debt that is due and owing or alleged to be due and owing from the person or entity.

**P38** The remedies provided by this title shall apply equally to violations of this section.
-/

/-!
## Choices made where the text is open

- P09 "The statement shall contain or be accompanied by the following items": it sits under (b)(2) (certification) but is phrased as "the statement". I applied it to both statement types (OPP form and certification), as the header does. Does it apply to the OPP-form statement too?
- Subdivision (a) needs a report (FTC or police) AND a statement. I read the "instead" in P03 as only swapping the report type. A police report is accepted only if no FTC report is sent; I treat either as enough.
- mustCeaseCollection is false for an oral-only notice (P22), since nothing is in writing. The collector's duty to tell the debtor the claim must be in writing is not modelled.
- mayRecommenceCollection is about the post-review step only; it does not say whether a collector who never received a qualifying claim may collect.
- businessDaysToNotifyAfterDetermination gives 10 whenever the collector ceased and did not recommence. The creditor notice (P35) is owed even if no adverse information was furnished; the credit-agency notice (P34) only if it was.
- Header gap: no field for whether the police report is for the specific debt, or whether the FTC report was signed by the debtor; they are folded into the received flags.
- Header gap: "completion of the review" and the 10 business day deadlines in P24 and P25 have no date fields.
-/

/-!
## Points a checker marked as unclear or missing

- P09 ('The statement shall contain or be accompanied by...') appears after paragraph (b)(2). It could be read as applying only to the certified statement. The code applies the relevant-items requirement to both kinds of statement, which is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1788_18

/-- Facts about one identity-theft claim made by a debtor to a debt collector about one specific debt (CIV 1788.18). "Debtor" here includes any person or entity from whom the collector seeks to collect (P37). -/
structure Case where
  /-- The debtor sent a copy of an FTC identity theft report, completed and signed by the debtor (P02). -/
  ftcReportReceived : Bool := false
  /-- The debtor sent a copy of a police report they filed alleging identity theft for the specific debt being collected (P03). It is an alternative to the FTC report. -/
  policeReportReceived : Bool := false
  /-- The debtor sent a written statement claiming to be a victim of identity theft for the specific debt being collected (P04). -/
  writtenStatementReceived : Bool := false
  /-- The written statement contains the content of the Identity Theft Victim's Fraudulent Account Information Request of the California Office of Privacy Protection (P06). -/
  statementIsOfficeOfPrivacyProtectionForm : Bool := false
  /-- The written statement certifies that the representations are true, correct and contain no material omissions of fact, to the best of the submitter's knowledge and belief (P07, P21). -/
  statementIsCertified : Bool := false
  /-- The statement contains or is accompanied by every item in P10-P20 that is relevant to the debtor's allegation (P09). -/
  relevantItemsIncluded : Bool := false
  /-- The debtor notified the collector ONLY orally, with nothing in writing (P22). -/
  notifiedOnlyOrally : Bool := false
  /-- The collector's review (P24) has been completed. -/
  reviewCompleted : Bool := false
  /-- The collector made a good faith determination that the information does not establish that the debtor is not responsible for the specific debt (P26). Only meaningful if `reviewCompleted`. -/
  goodFaithDeterminationDebtorResponsible : Bool := false
  /-- The collector notified the debtor in writing of its determination and the basis for it (P28). -/
  determinationSentInWriting : Bool := false
  /-- The collector furnished adverse information about the debtor to a consumer credit reporting agency (P24, P34). -/
  furnishedAdverseInfo : Bool := false
  /-- The collector ceased collection activities and has not recommenced them (P33). -/
  ceasedAndNotRecommenced : Bool := false
  deriving DecidableEq, Repr

/-- True if the collector must cease collection activities until the review is complete (P01): the debtor sent either the FTC report or a police report, plus a qualifying written statement (OPP form content or certification) with the relevant items, and the review is not yet completed. Does NOT cover the oral-only case (P22). -/
-- "(a) Upon receipt from a debtor of all of the following, a debt collector shall cease
-- collection activities until completion of the review: (1) A copy of a [FTC] identity theft
-- report ... The debtor may choose, instead, to send a copy of a police report ... (2) The
-- debtor's written statement ..." "(b) The written statement ... shall consist of either of the
-- following: (1) ... [OPP form content] (2) A written statement that certifies ..." "The
-- statement shall contain or be accompanied by the following, to the extent ... relevant".
-- Reading: both (1) a report (FTC or police) AND (2) a qualifying statement are needed; the
-- items requirement applies to either kind of statement (see the open points above).
def mustCeaseCollection (c : Case) : Bool :=
  (c.ftcReportReceived || c.policeReportReceived) &&
  c.writtenStatementReceived &&
  (c.statementIsOfficeOfPrivacyProtectionForm || c.statementIsCertified) &&
  c.relevantItemsIncluded &&
  !c.notifiedOnlyOrally &&
  !c.reviewCompleted

/-- True if the collector may recommence collection activities: only after a completed review with a good faith determination that the information does not establish the debtor is not responsible, and written notice of the determination and its basis to the debtor (P26, P28). -/
-- "The debt collector may recommence debt collection activities only upon making a good faith
-- determination that the information does not establish that the debtor is not responsible for
-- the specific debt in question." "The debt collector shall notify the debtor in writing of that
-- determination and the basis for that determination before proceeding with any further
-- collection activities."
def mayRecommenceCollection (c : Case) : Bool :=
  c.reviewCompleted && c.goodFaithDeterminationDebtorResponsible && c.determinationSentInWriting

/-- Number of business days the collector has to notify the credit reporting agency to delete adverse information and to notify the creditor, after making its determination, when it ceased and does not recommence (P33-P35). Returns 0 if that duty does not arise (no cessation without recommencement). Does NOT cover the 10-day review deadlines in P24-P25. -/
-- "(g) A debt collector who ceases collection activities under this section and does not
-- recommence those collection activities shall do both of the following: (1) ... notify the
-- agency to delete that information no later than 10 business days after making its
-- determination. (2) Notify the creditor no later than 10 business days after making its
-- determination ..."
-- Both deadlines are 10, so one number serves; the creditor duty arises even without adverse info.
def businessDaysToNotifyAfterDetermination (c : Case) : Nat :=
  if c.ceasedAndNotRecommenced then 10 else 0

-- Tests
def fullClaim : Case :=
  { ftcReportReceived := true, writtenStatementReceived := true, statementIsCertified := true,
    relevantItemsIncluded := true }

#guard mustCeaseCollection fullClaim
#guard mustCeaseCollection { fullClaim with ftcReportReceived := false, policeReportReceived := true }
#guard mustCeaseCollection { fullClaim with statementIsCertified := false,
                                            statementIsOfficeOfPrivacyProtectionForm := true }
#guard !mustCeaseCollection { fullClaim with ftcReportReceived := false }
#guard !mustCeaseCollection { fullClaim with writtenStatementReceived := false }
#guard !mustCeaseCollection { fullClaim with statementIsCertified := false }
#guard !mustCeaseCollection { fullClaim with relevantItemsIncluded := false }
#guard !mustCeaseCollection { fullClaim with notifiedOnlyOrally := true }
#guard !mustCeaseCollection { fullClaim with reviewCompleted := true }
#guard mayRecommenceCollection { reviewCompleted := true, goodFaithDeterminationDebtorResponsible := true,
                                 determinationSentInWriting := true }
#guard !mayRecommenceCollection { reviewCompleted := true, goodFaithDeterminationDebtorResponsible := true }
#guard !mayRecommenceCollection { goodFaithDeterminationDebtorResponsible := true,
                                  determinationSentInWriting := true }
#guard !mayRecommenceCollection { reviewCompleted := true, determinationSentInWriting := true }
#guard businessDaysToNotifyAfterDetermination { ceasedAndNotRecommenced := true } == 10
#guard businessDaysToNotifyAfterDetermination {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- FTC report + certified statement (P01 P02 P04 P07 P09): all items received
#guard (mustCeaseCollection {ftcReportReceived := true, writtenStatementReceived := true, statementIsCertified := true, relevantItemsIncluded := true} == true)

-- police report + OPP form (P03 P04 P06): police report alternative
#guard (mustCeaseCollection {policeReportReceived := true, writtenStatementReceived := true, statementIsOfficeOfPrivacyProtectionForm := true, relevantItemsIncluded := true} == true)

-- no report (P02 P03): FTC or police report needed
#guard (mustCeaseCollection {writtenStatementReceived := true, statementIsCertified := true, relevantItemsIncluded := true} == false)

-- no written statement (P04): statement needed
#guard (mustCeaseCollection {ftcReportReceived := true} == false)

-- statement neither form nor certified (P05): statement must be one of two kinds
#guard (mustCeaseCollection {ftcReportReceived := true, writtenStatementReceived := true, relevantItemsIncluded := true} == false)

-- missing relevant items (P09): relevant items required
#guard (mustCeaseCollection {ftcReportReceived := true, writtenStatementReceived := true, statementIsCertified := true} == false)

-- review completed (P01): cessation only until review completes
#guard (mustCeaseCollection {ftcReportReceived := true, writtenStatementReceived := true, statementIsCertified := true, relevantItemsIncluded := true, reviewCompleted := true} == false)

-- recommence: all steps (P26 P28): determination and written notice
#guard (mayRecommenceCollection {reviewCompleted := true, goodFaithDeterminationDebtorResponsible := true, determinationSentInWriting := true} == true)

-- recommence: no written notice (P28): written notice before further collection
#guard (mayRecommenceCollection {reviewCompleted := true, goodFaithDeterminationDebtorResponsible := true} == false)

-- recommence: no good faith determination (P26): determination required
#guard (mayRecommenceCollection {reviewCompleted := true, determinationSentInWriting := true} == false)

-- recommence: review not done (P26): review must be complete
#guard (mayRecommenceCollection {goodFaithDeterminationDebtorResponsible := true, determinationSentInWriting := true} == false)

-- notify days when ceased with adverse info (P33 P34 P35): 10 business days
#guard (businessDaysToNotifyAfterDetermination {ceasedAndNotRecommenced := true, furnishedAdverseInfo := true} == 10)

-- notify days when ceased without adverse info (P33 P35): creditor notice still due in 10 business days
#guard (businessDaysToNotifyAfterDetermination {ceasedAndNotRecommenced := true} == 10)

-- notify days not ceased (P33): duty does not arise
#guard (businessDaysToNotifyAfterDetermination {furnishedAdverseInfo := true} == 0)

end CaliforniaLaw.CIV.S1788_18
