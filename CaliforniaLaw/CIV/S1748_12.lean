/-!
# Civil Code § 1748.12

Status: **passed**

## The law

Stats. 2000, Ch. 977, Sec. 3 (AB 2869, 1999-00 session). In force from 2002-04-01.

**P01** (a) For purposes of this section:

**P02** (1) “Cardholder” means any consumer to whom a credit card is issued, provided that, when more than one credit card has been issued for the same account, all persons holding those credit cards may be treated as a single cardholder.

**P03** (2) “Credit card” means any card, plate, coupon book, or other single credit device existing for the purpose of being used
from time to time upon presentation to obtain money, property, labor, or services on credit. “Credit card” does not mean any of the following:

**P04** (A) Any single credit device used to obtain telephone property, labor, or services in any transaction under public utility tariffs.

**P05** (B) Any device that may be used to obtain credit pursuant to an electronic fund transfer but only if the credit is obtained under an agreement between a consumer and a financial institution to extend credit when the consumer’s asset account is overdrawn or to maintain a specified minimum balance in the consumer’s asset account.

**P06** (C) Any key or card key used at an automated dispensing outlet to obtain or purchase petroleum products, as defined in subdivision (c) of Section 13401 of the Business and Professions Code, which will be used primarily for
business rather than personal or family purposes.

**P07** (3) “Marketing information” means the categorization of cardholders compiled by a credit card issuer, based on a cardholder’s shopping patterns, spending history, or behavioral characteristics derived from account activity which is provided to a marketer of goods or services or a subsidiary or affiliate organization of the company that collects the information for consideration. “Marketing information” does not include aggregate data that does not identify a cardholder based on the cardholder’s shopping patterns, spending history, or behavioral characteristics derived from account activity or any communications to any person in connection with any transfer, processing, billing, collection, chargeback, fraud prevention, credit card recovery, or acquisition of or for credit card accounts.

**P08** (b) If the credit card issuer discloses
marketing information concerning a cardholder to any person, the credit card issuer shall provide a written notice to the cardholder that clearly and conspicuously describes the cardholder’s right to prohibit the disclosure of marketing information concerning the cardholder which discloses the cardholder’s identity.

**P09** The notice shall be in 10-point type and shall advise the cardholder of his or her ability to respond either by completing a preprinted form or a toll-free telephone number that the cardholder may call to exercise this right.

**P10** (c) The requirements of subdivision (b) shall be satisfied by furnishing the notice to the cardholder:

**P11** (1) At least 60 days prior to the initial disclosure of marketing information concerning the cardholder by the credit card issuer.

**P12** (2) For all new credit cards issued on or after
April 1, 2002, on the form containing the new credit card when the credit card is delivered to the cardholder.

**P13** (3) At least once per calendar year, to every cardholder entitled to receive an annual statement of billings rights pursuant to 12 C.F.R. 226.9 (Regulation Z).

**P14** The notice required by this paragraph may be included on or with any periodic statement or with the delivery of the renewal card.

**P15** (d) (1) The cardholder’s election to prohibit disclosure of marketing information shall be effective only with respect to marketing information that is disclosed to any party beginning 30 days after the credit card issuer has received, at the designated address on the form containing the new credit card or on the preprinted form, or by telephone, the cardholder’s election to prohibit disclosure.

**P16** This does not apply to the disclosure of marketing information prior to
the cardholder’s notification to the credit card issuer of the cardholder’s election.

**P17** (2) An election to prohibit disclosure of marketing information shall terminate upon receipt by the credit card issuer of notice from the cardholder that the cardholder’s election to prohibit disclosure is no longer effective.

**P18** (e) The requirements of this section do not apply to any of the following communications of marketing information by a credit card issuer:

**P19** (1) Communications to any party to, or merchant specified in, the credit card agreement, or to any person whose name appears on the credit card or on whose behalf the credit card is issued.

**P20** (2) Communications to consumer credit reporting agencies, as defined in subdivision (d) of Section 1785.3.

**P21** (3) To the extent that the Fair Credit Reporting Act preempts the requirements of this section as to communication by a credit card issuer to a corporate subsidiary or affiliate, the credit card issuer may communicate information about a cardholder to a corporate subsidiary or affiliate to the extent and in the manner permitted under that act.

**P22** (4) Communications to a third party when the third party is responsible for conveying information from the card issuer to any of its cardholders.

**P23** (f) If the laws of the United States require disclosure to cardholders regarding the use of personal information, compliance with the federal requirements shall be deemed to be compliance with this section.

**P24** (g) This section shall become operative on April 1,
2002.
-/

/-!
## Choices made where the text is open

- "Beginning 30 days after" receipt of the election: I read it as 30 or more days (day 30 counts). Confirm.
- The affiliate exception (P21) applies only "to the extent" the Fair Credit Reporting Act preempts. I treat the affiliateUnderFCRA recipient as fully exempt. Confirm.
- The federal-compliance deeming rule (P23) is applied to the notice duty only, not to the election's effect. Confirm.
- The election rule (d) is applied only to credit cards and marketing information, but not conditioned on the issuer having given a notice. Confirm.
- Whether federal compliance under (f) also defeats a cardholder's election under (d) (electionBlocksDisclosure with compliesWithFederalLaw true).
- Whether an election blocks disclosure of information that is not "marketing information" or from a device that is not a credit card (the election only covers marketing information, but the function's result for such cases is a modeling choice).
-/

/-!
## Points a checker marked as unclear or missing

- electionBlocksDisclosure ignores compliesWithFederalLaw (P23). Whether federal compliance also displaces the cardholder's opt-out under (d) is a fair question either way.
- P21 exempts affiliate communications only 'to the extent' FCRA preempts. The code treats the affiliateUnderFCRA recipient as fully exempt, and its field description builds that limit in. That is a fair encoding.
- P10-P13 list three ways of satisfying (b). Whether they are alternatives or all required does not affect noticeRequired, which only decides whether a notice is owed.
- P24 makes the section operative from 2002-04-01. The Case has no date, so noticeRequired is true for a disclosure made before that date, when the section did not yet apply.
- P09-P14 (10-point type, response options, the 60-day / new-card / annual timing) and P16 are not modeled. The model says so for timing.
-/

namespace CaliforniaLaw.CIV.S1748_12

/-- Who receives the marketing information (P19-P22). -/
inductive Recipient where
  /-- A party to or merchant specified in the credit card agreement, or a person named on the card or for whom it is issued (P19). -/
  | agreementPartyOrMerchant
  /-- A consumer credit reporting agency (P20). -/
  | creditReportingAgency
  /-- A corporate subsidiary or affiliate, to the extent and manner the Fair Credit Reporting Act permits and preempts this section (P21). -/
  | affiliateUnderFCRA
  /-- A third party responsible for conveying information from the issuer to its cardholders (P22). -/
  | conveyingThirdParty
  /-- Any other person. -/
  | other
  deriving DecidableEq, Repr

/-- One disclosure (or planned disclosure) of cardholder information by a credit card issuer. -/
structure Case where
  /-- The device is a "credit card": a single credit device used from time to time to obtain money, property, labor, or services on credit, and not one of the exclusions (telephone utility tariff device, overdraft/minimum-balance electronic fund transfer device, business petroleum key) (P03-P06). -/
  isCreditCard : Bool := true
  /-- The information is "marketing information": categorization of cardholders from shopping patterns, spending history, or behavior from account activity, provided to a marketer or affiliate for consideration, and not aggregate non-identifying data or communications for transfer, processing, billing, collection, chargeback, fraud prevention, recovery, or acquisition of accounts (P07). -/
  isMarketingInformation : Bool := false
  /-- The issuer discloses it to someone (P08). -/
  issuerDiscloses : Bool := false
  /-- Who receives it (P19-P22). -/
  recipient : Recipient := Recipient.other
  /-- Federal law requires disclosure to cardholders about use of personal information and the issuer complies (P23). -/
  compliesWithFederalLaw : Bool := false
  /-- The cardholder has made an election to prohibit disclosure, received by the issuer at the designated address or by telephone (P15). -/
  electionReceived : Bool := false
  /-- Days from the issuer's receipt of the election until the disclosure begins (P15). -/
  daysFromElectionToDisclosure : Nat := 0
  /-- The cardholder later notified the issuer that the election is no longer effective (P17). -/
  electionTerminated : Bool := false
  deriving DecidableEq, Repr

-- (e) "The requirements of this section do not apply to any of the following communications of
-- marketing information by a credit card issuer: (1) Communications to any party to, or merchant
-- specified in, the credit card agreement ... (2) Communications to consumer credit reporting
-- agencies ... (3) ... a corporate subsidiary or affiliate ... (4) Communications to a third party
-- when the third party is responsible for conveying information from the card issuer to any of its cardholders."
-- Reading chosen: the affiliate recipient (P21) is exempt, since the Case value already means
-- "to the extent and manner the federal act permits".
def exemptRecipient (r : Recipient) : Bool :=
  match r with
  | Recipient.agreementPartyOrMerchant => true
  | Recipient.creditReportingAgency => true
  | Recipient.affiliateUnderFCRA => true
  | Recipient.conveyingThirdParty => true
  | Recipient.other => false

/-- Whether the issuer must give the cardholder the written opt-out notice of subdivision (b) for this disclosure,
considering the exceptions of (e) and federal compliance of (f). Does NOT cover the timing or format of the notice. -/
-- (b) "If the credit card issuer discloses marketing information concerning a cardholder to any person,
-- the credit card issuer shall provide a written notice to the cardholder ..."
-- (f) "If the laws of the United States require disclosure to cardholders regarding the use of personal
-- information, compliance with the federal requirements shall be deemed to be compliance with this section."
def noticeRequired (c : Case) : Bool :=
  c.isCreditCard && c.isMarketingInformation && c.issuerDiscloses
    && !exemptRecipient c.recipient && !c.compliesWithFederalLaw

/-- Whether the cardholder's election to prohibit disclosure is effective for this disclosure (election received, at least 30 days
before the disclosure, not terminated, and the disclosure is not exempt under (e)). Does NOT cover disclosures made before the election. -/
-- (d)(1) "The cardholder's election to prohibit disclosure of marketing information shall be effective only
-- with respect to marketing information that is disclosed to any party beginning 30 days after the credit card
-- issuer has received ... the cardholder's election"
-- (d)(2) "An election ... shall terminate upon receipt by the credit card issuer of notice from the cardholder
-- that the cardholder's election to prohibit disclosure is no longer effective."
-- Reading chosen: "beginning 30 days after" means 30 or more days.
def electionBlocksDisclosure (c : Case) : Bool :=
  c.isCreditCard && c.isMarketingInformation && c.electionReceived
    && decide (c.daysFromElectionToDisclosure ≥ 30)
    && !c.electionTerminated && !exemptRecipient c.recipient

#guard noticeRequired { isMarketingInformation := true, issuerDiscloses := true } = true
#guard noticeRequired { isMarketingInformation := true, issuerDiscloses := false } = false
#guard noticeRequired { isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.creditReportingAgency } = false
#guard noticeRequired { isMarketingInformation := true, issuerDiscloses := true, compliesWithFederalLaw := true } = false
#guard noticeRequired { isCreditCard := false, isMarketingInformation := true, issuerDiscloses := true } = false
#guard noticeRequired { isMarketingInformation := false, issuerDiscloses := true } = false
#guard electionBlocksDisclosure { isMarketingInformation := true, electionReceived := true, daysFromElectionToDisclosure := 30 } = true
#guard electionBlocksDisclosure { isMarketingInformation := true, electionReceived := true, daysFromElectionToDisclosure := 29 } = false
#guard electionBlocksDisclosure { isMarketingInformation := true, electionReceived := true, daysFromElectionToDisclosure := 31 } = true
#guard electionBlocksDisclosure { isMarketingInformation := true, electionReceived := true, daysFromElectionToDisclosure := 40, electionTerminated := true } = false
#guard electionBlocksDisclosure { isMarketingInformation := true, electionReceived := true, daysFromElectionToDisclosure := 40, recipient := Recipient.conveyingThirdParty } = false
#guard electionBlocksDisclosure { isMarketingInformation := true, electionReceived := false, daysFromElectionToDisclosure := 40 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain marketing disclosure to other person (P08): issuer discloses marketing information to a person, no exception applies
#guard (noticeRequired { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.other } == true)

-- not marketing information (P07 P08): notice duty only covers disclosure of marketing information
#guard (noticeRequired { isCreditCard := true, isMarketingInformation := false, issuerDiscloses := true, recipient := Recipient.other } == false)

-- not a credit card (P03 P08): excluded device is not a credit card, so no cardholder/issuer under the section
#guard (noticeRequired { isCreditCard := false, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.other } == false)

-- no disclosure (P08): duty arises only if the issuer discloses
#guard (noticeRequired { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := false } == false)

-- to agreement party or merchant (P18 P19): exempt communication under (e)(1)
#guard (noticeRequired { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.agreementPartyOrMerchant } == false)

-- to credit reporting agency (P18 P20): exempt communication under (e)(2)
#guard (noticeRequired { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.creditReportingAgency } == false)

-- to affiliate under FCRA (P18 P21): exempt under (e)(3)
#guard (noticeRequired { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.affiliateUnderFCRA } == false)

-- to conveying third party (P18 P22): exempt under (e)(4)
#guard (noticeRequired { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.conveyingThirdParty } == false)

-- federal compliance (P23): federal compliance deemed compliance with this section
#guard (noticeRequired { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.other, compliesWithFederalLaw := true } == false)

-- election, disclosure exactly 30 days later (P15): effective for disclosures beginning 30 days after receipt
#guard (electionBlocksDisclosure { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.other, electionReceived := true, daysFromElectionToDisclosure := 30 } == true)

-- election, disclosure 29 days later (P15): before the 30 days have run
#guard (electionBlocksDisclosure { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.other, electionReceived := true, daysFromElectionToDisclosure := 29 } == false)

-- election, disclosure 31 days later (P15): after 30 days
#guard (electionBlocksDisclosure { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.other, electionReceived := true, daysFromElectionToDisclosure := 31 } == true)

-- election same day (P15 P16): not yet 30 days after receipt
#guard (electionBlocksDisclosure { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.other, electionReceived := true, daysFromElectionToDisclosure := 0 } == false)

-- no election received (P15): no election received by issuer
#guard (electionBlocksDisclosure { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.other, electionReceived := false, daysFromElectionToDisclosure := 100 } == false)

-- election terminated (P17): election terminates on receipt of cardholder's notice
#guard (electionBlocksDisclosure { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.other, electionReceived := true, daysFromElectionToDisclosure := 100, electionTerminated := true } == false)

-- election but recipient is credit agency (P15 P18 P20): section does not apply to exempt communications
#guard (electionBlocksDisclosure { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.creditReportingAgency, electionReceived := true, daysFromElectionToDisclosure := 100 } == false)

-- election but recipient is merchant (P15 P18 P19): exempt communication
#guard (electionBlocksDisclosure { isCreditCard := true, isMarketingInformation := true, issuerDiscloses := true, recipient := Recipient.agreementPartyOrMerchant, electionReceived := true, daysFromElectionToDisclosure := 45 } == false)

end CaliforniaLaw.CIV.S1748_12
