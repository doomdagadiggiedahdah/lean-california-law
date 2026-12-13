/-!
# Civil Code § 1785.11

Status: **passed**

## The law

Stats. 2002, Ch. 664, Sec. 40 (AB 3034, 2001-02 session). In force from 2003-01-01.

**P01** (a) A consumer credit reporting agency shall furnish a consumer credit report only under the following circumstances:

**P02** (1) In response to the order of a court having jurisdiction to issue an order.

**P03** (2) In accordance with the written instructions of the consumer to whom it relates.

**P04** (3) To a person whom it has reason to believe:

**P05** (A) Intends to use the information in connection with a credit transaction, or entering or enforcing an order of a court of competent jurisdiction for support, involving the consumer as to whom the information is to be furnished and involving the extension of credit to, or review or collection of an account of, the consumer; or

**P06** (B) Intends to use the information for employment purposes; or

**P07** (C) Intends to use the information in connection with the underwriting of insurance involving the consumer, or for insurance claims settlements; or

**P08** (D) Intends to use the information in connection with a determination of the consumer’s eligibility for a license or other benefit granted by a governmental instrumentality required by law to consider the applicant’s
financial responsibility or status; or

**P09** (E) Intends to use the information in connection with the hiring of a dwelling unit, as defined in subdivision (c) of Section 1940; or

**P10** (F) Otherwise has a legitimate business need for the information in connection with a business transaction involving the consumer.

**P11** (b) A consumer credit reporting agency may furnish information for purposes of a credit transaction specified in subparagraph (A) of paragraph (3) of subdivision (a), where it is a credit transaction that is not initiated by the consumer, only under the circumstances specified in paragraph (1) or (2), as follows:

**P12** (1) The consumer authorizes the consumer credit reporting agency to furnish the consumer credit report to the person.

**P13** (2) The proposed transaction involves a firm offer of credit to the consumer, the consumer credit reporting agency has complied with subdivision (d), and the consumer has not elected pursuant to paragraph (1) of subdivision (d) to have the consumer’s name excluded from lists of names provided by the consumer credit reporting agency for purposes of reporting in connection with the potential issuance of firm offers of credit.

**P14** A consumer credit reporting agency may provide only the following information pursuant to this paragraph:

**P15** (A) The name and address of the consumer.

**P16** (B) Information pertaining to a consumer that is not identified or identifiable with a particular consumer.

**P17** (c) Except as provided in paragraph (3) of subdivision (a) of Section 1785.15, a
consumer credit reporting agency shall not furnish to any person a record of inquiries solely resulting from credit transactions that are not initiated by the consumer.

**P18** (d) (1) A consumer may elect to have his or her name and address excluded from any list provided by a consumer credit reporting agency pursuant to paragraph (2) of subdivision (b) by notifying the consumer credit reporting agency, by telephone or in writing, through the notification system maintained by the consumer credit reporting agency pursuant to subdivision (e), that the consumer does not consent to any use of consumer credit reports relating to the consumer in connection with any transaction that is not initiated by the consumer.

**P19** (2) An election of a consumer under paragraph (1) shall be effective with respect to a consumer credit reporting agency, and any affiliate of the consumer
credit reporting agency, on the date on which the consumer notifies the consumer credit reporting agency.

**P20** (3) An election of a consumer under paragraph (1) shall terminate and be of no force or effect following notice from the consumer to the consumer credit reporting agency, through the system established pursuant to subdivision (e), that the election is no longer effective.

**P21** (e) Each consumer credit reporting agency that furnishes a prequalifying report pursuant to subdivision (b) in connection with a credit transaction not initiated by the consumer shall establish and maintain a notification system, including a toll-free telephone number, that permits any consumer, with appropriate identification and for which the consumer credit reporting agency has a file, to notify the consumer credit reporting agency of the consumer’s election to have the consumer’s name removed from any
list of names and addresses provided by the consumer credit reporting agency, and by any affiliated consumer credit reporting agency, pursuant to paragraph (2) of subdivision (b).

**P22** Compliance with the requirements of this subdivision by a consumer credit reporting agency shall constitute compliance with those requirements by any affiliate of that consumer credit reporting agency.

**P23** (f) Each consumer credit reporting agency that compiles and maintains files on consumers on a nationwide basis shall establish and maintain a notification system under paragraph (1) of subdivision (e) jointly with its affiliated consumer credit reporting agencies.
-/

/-!
## Choices made where the text is open

- P05 covers "entering or enforcing an order of a court of competent jurisdiction for support" as part of the credit transaction purpose. Is a support-order request "initiated by the consumer"? I used the initiatedByConsumer fact as given.
- (b) says a non-consumer-initiated credit transaction report may be furnished "only under the circumstances specified in paragraph (1) or (2)". Does (b) also limit furnishing under a court order or the consumer's written instructions (a)(1)-(2)? I read (b) as limiting only the (a)(3)(A) route.
- The "only" information limit (name and address, or anonymous data) is read as applying to (b)(2) only, not to (b)(1) where the consumer authorizes the report.
- In (b)(2), the word "and" joins three conditions and all are required. I read the condition about the consumer opting out as no opt-out in effect.
- "Reason to believe" in (a)(3) is taken as a single given fact for any purpose; for (E) the dwelling-unit definition in Section 1940(c) is not modelled.
- Is reason to believe required when the consumer authorizes a non-initiated transaction report under (b)(1)? I required it (via (a)(3)), as the text of (b) builds on (a)(3)(A).
- Non-initiated credit transaction with consumer authorization under (b)(1) but a full report: P14's "pursuant to this paragraph" may limit only (b)(2) or all of (b); left out.
- Court order or written instructions combined with a non-initiated credit transaction failing (b): whether (b)'s "only under" also restricts (a)(1)/(a)(2) is unclear; left out.
-/

/-!
## Points a checker marked as unclear or missing

- The P14 'only the following information' limit is applied to (b)(2) and not to (b)(1). That follows 'pursuant to this paragraph'.
- P05 bundles credit transactions with support-order entry or enforcement in one purpose value (creditTransaction). P11's restriction covers only credit transactions not initiated by the consumer, so for a support-order use the user must leave initiatedByConsumer true to avoid applying (b).
- P17 (inquiry records), P18-P20 (how an election is made, when it takes effect and when it ends), and P21-P23 (notification system) are not modelled except through the consumerOptedOut and agencyComplied_d inputs.
-/

namespace CaliforniaLaw.CIV.S1785_11

/-- The purpose the requester intends to use the report for (P04-P10). -/
inductive Purpose where
  /-- A credit transaction or support-order entry or enforcement involving the consumer, with extension of credit, or review or collection of an account (P05). -/
  | creditTransaction
  /-- Employment purposes (P06). -/
  | employment
  /-- Underwriting insurance involving the consumer, or insurance claims settlement (P07). -/
  | insurance
  /-- Eligibility for a governmental license or benefit that requires considering financial responsibility (P08). -/
  | governmentLicenseOrBenefit
  /-- Hiring of a dwelling unit (P09). -/
  | rentalOfDwelling
  /-- Otherwise a legitimate business need in a business transaction involving the consumer (P10). -/
  | legitimateBusinessNeed
  /-- None of the above. -/
  | none
  deriving DecidableEq, Repr

/-- One request to a consumer credit reporting agency to furnish a report (P01-P22). -/
structure Case where
  /-- True if a court having jurisdiction ordered the report be furnished (P02). -/
  courtOrder : Bool := false
  /-- True if the consumer gave written instructions to furnish it (P03). -/
  consumerWrittenInstructions : Bool := false
  /-- True if the agency has reason to believe the requester intends the stated purpose (P04). -/
  reasonToBelievePurpose : Bool := false
  /-- The purpose (P05-P10). -/
  purpose : Purpose := Purpose.none
  /-- True if the credit transaction was initiated by the consumer (P11). Relevant to purpose creditTransaction. -/
  initiatedByConsumer : Bool := true
  /-- True if the consumer authorized the agency to furnish the report to the requester (P12). -/
  consumerAuthorizedFurnishing : Bool := false
  /-- True if the transaction involves a firm offer of credit (P13). -/
  firmOfferOfCredit : Bool := false
  /-- True if the agency has complied with subdivision (d) (P13). -/
  agencyComplied_d : Bool := false
  /-- True if the consumer elected under (d)(1) to be excluded and the election is still in effect (P13, P18, P20). -/
  consumerOptedOut : Bool := false
  /-- True if the information to be furnished is only the consumer's name and address, or information not identified or identifiable with a particular consumer (P14-P16). -/
  onlyNameAddressOrAnonymousInfo : Bool := false
  deriving DecidableEq, Repr

/- (b) "A consumer credit reporting agency may furnish information for purposes of a credit
   transaction specified in subparagraph (A) ..., where it is a credit transaction that is not
   initiated by the consumer, only under the circumstances specified in paragraph (1) or (2):
   (1) The consumer authorizes the ... agency to furnish the consumer credit report to the person.
   (2) The proposed transaction involves a firm offer of credit to the consumer, the agency has
   complied with subdivision (d), and the consumer has not elected ... to have the consumer's name
   excluded ... [the agency] may provide only the following information pursuant to this
   paragraph: (A) The name and address of the consumer. (B) Information ... not identified or
   identifiable with a particular consumer."
   Reading: the "and"s in (b)(2) are all required; the "only" information limit applies to (2)
   but not to (1). The other purposes (B)-(F) are not restricted by (b). -/
def purposeAllowed (c : Case) : Bool :=
  match c.purpose with
  | Purpose.creditTransaction =>
      c.initiatedByConsumer || c.consumerAuthorizedFurnishing ||
        (c.firmOfferOfCredit && c.agencyComplied_d && !c.consumerOptedOut && c.onlyNameAddressOrAnonymousInfo)
  | Purpose.none => false
  | _ => true

/- (a) "A consumer credit reporting agency shall furnish a consumer credit report only under the
   following circumstances: (1) In response to the order of a court having jurisdiction ...
   (2) In accordance with the written instructions of the consumer ... (3) To a person whom it
   has reason to believe: (A) ... (B) ... (C) ... (D) ... (E) ... or (F) ..."
   The "or"s between (A) to (F) are alternatives. -/
/-- True if the agency may furnish the consumer credit report under P01-P16. Does not cover inquiry records (P17) or the notification system (P21-P23). -/
def mayFurnish (c : Case) : Bool :=
  c.courtOrder || c.consumerWrittenInstructions || (c.reasonToBelievePurpose && purposeAllowed c)

-- Tests
#guard mayFurnish {} = false
#guard mayFurnish { courtOrder := true } = true
#guard mayFurnish { consumerWrittenInstructions := true } = true
#guard mayFurnish { reasonToBelievePurpose := true } = false
#guard mayFurnish { reasonToBelievePurpose := true, purpose := Purpose.employment } = true
#guard mayFurnish { purpose := Purpose.employment } = false
#guard mayFurnish { reasonToBelievePurpose := true, purpose := Purpose.insurance } = true
#guard mayFurnish { reasonToBelievePurpose := true, purpose := Purpose.governmentLicenseOrBenefit } = true
#guard mayFurnish { reasonToBelievePurpose := true, purpose := Purpose.rentalOfDwelling } = true
#guard mayFurnish { reasonToBelievePurpose := true, purpose := Purpose.legitimateBusinessNeed } = true
#guard mayFurnish { reasonToBelievePurpose := true, purpose := Purpose.creditTransaction } = true
#guard mayFurnish { reasonToBelievePurpose := true, purpose := Purpose.creditTransaction,initiatedByConsumer := false } = false
#guard mayFurnish { reasonToBelievePurpose := true, purpose := Purpose.creditTransaction,initiatedByConsumer := false, consumerAuthorizedFurnishing := true } = true
#guard mayFurnish { reasonToBelievePurpose := true, purpose := Purpose.creditTransaction,initiatedByConsumer := false, firmOfferOfCredit := true, agencyComplied_d := true,onlyNameAddressOrAnonymousInfo := true } = true
#guard mayFurnish { reasonToBelievePurpose := true, purpose := Purpose.creditTransaction,initiatedByConsumer := false, firmOfferOfCredit := true, agencyComplied_d := true,onlyNameAddressOrAnonymousInfo := true, consumerOptedOut := true } = false
#guard mayFurnish { reasonToBelievePurpose := true, purpose := Purpose.creditTransaction,initiatedByConsumer := false, firmOfferOfCredit := true, agencyComplied_d := false,onlyNameAddressOrAnonymousInfo := true } = false
#guard mayFurnish { reasonToBelievePurpose := true, purpose := Purpose.creditTransaction,initiatedByConsumer := false, firmOfferOfCredit := true, agencyComplied_d := true,onlyNameAddressOrAnonymousInfo := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no basis at all (P01): none of the listed circumstances
#guard (mayFurnish {} == false)

-- court order (P02): (a)(1)
#guard (mayFurnish {courtOrder := true} == true)

-- consumer written instructions (P03): (a)(2)
#guard (mayFurnish {consumerWrittenInstructions := true} == true)

-- employment, reason to believe (P04 P06): (a)(3)(B)
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.employment} == true)

-- employment, no reason to believe (P04 P06): needs reason to believe
#guard (mayFurnish {reasonToBelievePurpose := false, purpose := Purpose.employment} == false)

-- reason to believe, no listed purpose (P04): no listed purpose
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.none} == false)

-- insurance (P07): (a)(3)(C)
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.insurance} == true)

-- government license (P08): (a)(3)(D)
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.governmentLicenseOrBenefit} == true)

-- dwelling rental (P09): (a)(3)(E)
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.rentalOfDwelling} == true)

-- legitimate business need (P10): (a)(3)(F)
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.legitimateBusinessNeed} == true)

-- consumer-initiated credit (P05): (a)(3)(A); (b) not triggered
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.creditTransaction, initiatedByConsumer := true} == true)

-- non-initiated credit, nothing else (P05 P11): (b) requires (1) or (2)
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.creditTransaction, initiatedByConsumer := false} == false)

-- non-initiated credit, consumer authorized (P11 P12): (b)(1)
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.creditTransaction, initiatedByConsumer := false, consumerAuthorizedFurnishing := true, onlyNameAddressOrAnonymousInfo := true} == true)

-- firm offer, all conditions, limited info (P11 P13 P14 P15): (b)(2) met
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.creditTransaction, initiatedByConsumer := false, firmOfferOfCredit := true, agencyComplied_d := true, onlyNameAddressOrAnonymousInfo := true} == true)

-- firm offer, consumer opted out (P13 P18): consumer elected exclusion
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.creditTransaction, initiatedByConsumer := false, firmOfferOfCredit := true, agencyComplied_d := true, consumerOptedOut := true, onlyNameAddressOrAnonymousInfo := true} == false)

-- firm offer, agency not complied with (d) (P13): (d) compliance required
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.creditTransaction, initiatedByConsumer := false, firmOfferOfCredit := true, agencyComplied_d := false, onlyNameAddressOrAnonymousInfo := true} == false)

-- no firm offer (P13): firm offer required
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.creditTransaction, initiatedByConsumer := false, firmOfferOfCredit := false, agencyComplied_d := true, onlyNameAddressOrAnonymousInfo := true} == false)

-- firm offer, full report (P13 P14): only name/address or anonymous info under (b)(2)
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.creditTransaction, initiatedByConsumer := false, firmOfferOfCredit := true, agencyComplied_d := true, onlyNameAddressOrAnonymousInfo := false} == false)

-- employment, not consumer-initiated (P06 P11): (b) limits only credit transactions
#guard (mayFurnish {reasonToBelievePurpose := true, purpose := Purpose.employment, initiatedByConsumer := false} == true)

end CaliforniaLaw.CIV.S1785_11
