/-!
# Civil Code § 1747.02

Status: **passed**

## The law

Stats. 2011, Ch. 690, Sec. 1 (AB 1219, 2011-12 session). In force from 2011-10-09.

**P01** As used in this title:
(a) “Credit card” means any card, plate, coupon book, or other single credit device existing for the purpose of being used from time to time upon presentation to obtain money, property, labor, or services on credit. “Credit card” does not mean any of the following:

**P02** (1) Any
single credit device used to obtain telephone property, labor, or services in any transaction under public utility tariffs.

**P03** (2) Any device that may be used to obtain credit pursuant to an electronic fund transfer, but only if the credit is obtained under an agreement between a consumer and a financial institution to extend credit when the consumer’s asset account is overdrawn or to maintain a specified minimum balance in the consumer’s asset account.

**P04** (3) Any key or card key used at an automated dispensing outlet to obtain or purchase petroleum products, as defined in subdivision (c) of Section 13401 of the Business and Professions Code, that will be used primarily for business rather than personal or family purposes.

**P05** (b) “Accepted credit card” means any credit card that the cardholder has requested or applied for and
received or has signed, or has used, or has authorized another person to use, for the purpose of obtaining money, property, labor, or services on credit.

**P06** Any credit card issued in renewal of, or in substitution for, an accepted credit card becomes an accepted credit card when received by the cardholder, whether the credit card is issued by the same or a successor card issuer.

**P07** (c) “Card issuer” means any person who issues a credit card or the agent of that person for that purpose with respect to the credit card.

**P08** (d) “Cardholder” means a natural person to whom a credit card is issued for consumer credit purposes, or a natural person who has agreed with the card issuer to pay consumer credit obligations arising from the issuance of a credit card to another natural person.

**P09** For purposes of Sections 1747.05, 1747.10, and 1747.20, the term includes any person to whom a credit card is
issued for any purpose, including business, commercial, or agricultural use, or a person who has agreed with the card issuer to pay obligations arising from the issuance of that credit card to another person.

**P10** (e) “Retailer” means every person other than a card issuer who furnishes money, goods, services, or anything else of value upon presentation of a credit card by a cardholder. “Retailer” shall not mean the state, a county, city, city and county, or any other public agency.

**P11** (f) “Unauthorized use” means the use of a credit card by a person, other than the cardholder, (1) who does not have actual, implied, or apparent authority for that use and (2) from which the cardholder receives no benefit. “Unauthorized use” does not include the use of a credit card by a person who has been given authority by the cardholder to use the credit card.

**P12** Any attempted termination by the cardholder
of the person’s authority is ineffective as against the card issuer until the cardholder complies with the procedures required by the card issuer to terminate that authority.

**P13** Notwithstanding the above, following the card issuer’s receipt of oral or written notice from a cardholder indicating that it wishes to terminate the authority of a previously authorized user of a credit card, the card issuer shall follow its usual procedures for precluding any further use of a credit card by an unauthorized person.

**P14** (g) An “inquiry” is a writing that is posted by mail to the address of the card issuer to which payments are normally tendered, unless another address is specifically indicated on the statement for that purpose, then to that other address, and that is received by the card issuer no later than 60 days after the card issuer transmitted the first periodic statement that reflects the alleged billing error, and that does all of the following:

**P15** (1) Sets forth sufficient information to enable the card issuer to identify the cardholder and the account.

**P16** (2) Sufficiently identifies the billing error.

**P17** (3) Sets forth information providing the basis for the cardholder’s belief that the billing error exists.

**P18** (h) A “response” is a writing that is responsive to an inquiry and mailed to the cardholder’s address last known to the card issuer.

**P19** (i) A “timely response” is a response that is mailed within two complete billing cycles, but in no event later than 90 days, after the card issuer receives an inquiry.

**P20** (j) A “billing error” means an error by omission or commission in (1)
posting any debit or credit, or (2) in computation or similar error of an accounting nature contained in a statement given to the cardholder by the card issuer.

**P21** A “billing error” does not mean any dispute with respect to value, quality, or quantity of goods, services, or other benefit obtained through use of a credit card.

**P22** (k) “Adequate notice” means a printed notice to a cardholder that sets forth the pertinent facts clearly and conspicuously so that a person against whom it is to operate could reasonably be expected to have noticed it and understood its meaning.
( l ) “Secured credit card” means any credit card issued under an agreement or other instrument that pledges, hypothecates, or places a lien on real property or money or other personal property to secure the cardholder’s obligations to the card issuer.

**P23** (m) “Student credit card” means any credit card that is provided to a student at a public or private college or university and is provided to that student solely based on his or her enrollment in a public or private university, or is provided to a student who would not otherwise qualify for that credit card on the basis of his or her income.

**P24** A “student credit card” does not include a credit card issued to a student who has a cocardholder or cosigner who would otherwise qualify for a credit card other than a student credit card.

**P25** (n) “Retail motor fuel dispenser” means a device that dispenses fuel that is used to power internal combustion engines, including motor vehicle engines, that processes the sale of fuel through a remote electronic payment system, and that is in a location where an employee or other agent of the seller is not present.

**P26** (o) “Retail motor fuel
payment island automated cashier” means a remote electronic payment processing station that processes the retail sale of fuel that is used to power internal combustion engines, including motor vehicle engines, that is in a location where an employee or other agent of the seller is not present, and that is located in close proximity to a retail motor fuel dispenser.
-/

/-!
## Choices made where the text is open

- P12 and P13: an attempted revocation is "ineffective as against the card issuer until the cardholder complies with the procedures", but "notwithstanding the above" the issuer must follow its usual procedures to stop further use after notice. I followed the header: notice alone does not make later use unauthorized, and only following the issuer's procedure ends the authority. A person should decide whether notice alone should end the authority.
- P11: "(1) who does not have actual, implied, or apparent authority ... and (2) from which the cardholder receives no benefit" is joined by "and", so both must hold. I treat use by a person other than the cardholder with no benefit and no authority as unauthorized.
- P14: "no later than 60 days" is read as day 60 being in time.
- P19: "two complete billing cycles, but in no event later than 90 days": the response must be within both limits; day 90 and the last day of the second cycle are in time.
- P14 and P20: whether a complaint is a billing error is taken from the header's allegedErrorIsPostingOrComputation flag, not from whether an error really exists.
- The "first periodic statement" timing in P14 is taken from the single day count in the header.
- Whether "no later than 90 days" counts day 90 as the last permitted day (answers assume it does, per the words "no later than").
-/

/-!
## Points a checker marked as unclear or missing

- after the issuer receives notice of termination (P13) but before the cardholder follows the issuer's procedures (P12), the code keeps the use authorized; P12 makes the termination ineffective against the issuer, so this is a fair reading.
- definitions of accepted credit card, card issuer, cardholder, retailer, adequate notice, secured/student credit card, and fuel dispenser/cashier (P05-P10, P22-P26) are not modeled.
- apparent authority may arise without the cardholder 'giving' it; the authorityWasGiven input must be set accordingly.
-/

namespace CaliforniaLaw.CIV.S1747_02

/-- Facts for the definitions in Civil Code 1747.02. -/
structure Case where
  /-- The device is a card, plate, coupon book or other single credit device existing to be used from time to time on presentation to obtain money, property, labor or services on credit (P01). -/
  isSingleCreditDevice : Bool := false
  /-- The device is used to obtain telephone property, labor or services under public utility tariffs (P02). -/
  telephoneTariffDevice : Bool := false
  /-- The device obtains credit via electronic fund transfer only under an agreement to cover an overdrawn asset account or maintain a minimum balance (P03). -/
  overdraftEftDevice : Bool := false
  /-- The device is a key or card key at an automated outlet for petroleum products, used primarily for business rather than personal or family purposes (P04). -/
  businessPetroleumKey : Bool := false
  /-- The user of the card is a person other than the cardholder (P11). -/
  userIsNotCardholder : Bool := false
  /-- The cardholder gave this user actual, implied or apparent authority at some time, ignoring any later attempt to revoke it (P11). -/
  authorityWasGiven : Bool := false
  /-- The cardholder tried to end the user's authority (P12). -/
  cardholderTriedToRevoke : Bool := false
  /-- The cardholder complied with the card issuer's required procedures to terminate that authority (P12). If false, the attempted revocation has no effect against the issuer; notice to the issuer alone (P13) does not itself make later use unauthorized. -/
  followedIssuerRevocationProcedure : Bool := false
  /-- The cardholder received a benefit from the use (P11). -/
  cardholderBenefited : Bool := false
  /-- The writing was mailed to the address for payments (or the address specified on the statement for inquiries) (P14). -/
  inquiryMailedToProperAddress : Bool := false
  /-- Days from the issuer sending the first periodic statement reflecting the alleged error until the issuer received the writing (P14). -/
  inquiryDaysAfterStatement : Nat := 0
  /-- The writing gives enough information to identify cardholder and account (P15). -/
  inquiryIdentifiesAccount : Bool := false
  /-- The writing sufficiently identifies the alleged billing error (P16). -/
  inquiryIdentifiesError : Bool := false
  /-- The writing states the basis for the cardholder's belief that the error exists (P17). -/
  inquiryStatesBasis : Bool := false
  /-- By its kind, the complaint alleges an error in posting a debit or credit, or an accounting computation error in a statement; false if it is a dispute about value, quality or quantity of goods or services. Whether the error really exists does not matter (P14, P20-P21). -/
  allegedErrorIsPostingOrComputation : Bool := false
  /-- The issuer's reply is a writing responsive to the inquiry and mailed to the cardholder's last known address (P18). -/
  responseIsWritingToLastAddress : Bool := false
  /-- Days from the issuer's receipt of the inquiry until the response was mailed (P19). -/
  responseMailedDays : Nat := 0
  /-- Days from receipt of the inquiry to the end of the second COMPLETE billing cycle after receipt (the partial cycle in which it arrived is not counted); a response mailed on that last day is within it (P19). -/
  daysUntilTwoBillingCycles : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the device is a "credit card": a single credit device and not within the three exclusions (P01-P04). -/
/- "“Credit card” means any card, plate, coupon book, or other single credit device existing for the purpose of being used from time to time upon presentation to obtain money, property, labor, or services on credit. “Credit card” does not mean any of the following: (1) ... telephone ... under public utility tariffs. (2) Any device that may be used to obtain credit pursuant to an electronic fund transfer, but only if the credit is obtained under an agreement ... to extend credit when the consumer's asset account is overdrawn or to maintain a specified minimum balance ... (3) Any key or card key used at an automated dispensing outlet to obtain or purchase petroleum products ... used primarily for business" -/
def isCreditCard (c : Case) : Bool :=
  c.isSingleCreditDevice && !c.telephoneTariffDevice && !c.overdraftEftDevice && !c.businessPetroleumKey

/-- Whether the use is "unauthorized use": by a person other than the cardholder, without authority (authority was never given, or was validly revoked by following the issuer's procedures), and with no benefit to the cardholder (P11-P12). It does not decide liability. -/
/- "“Unauthorized use” means the use of a credit card by a person, other than the cardholder, (1) who does not have actual, implied, or apparent authority for that use and (2) from which the cardholder receives no benefit. ... Any attempted termination by the cardholder of the person's authority is ineffective as against the card issuer until the cardholder complies with the procedures required by the card issuer to terminate that authority." -/
def isUnauthorizedUse (c : Case) : Bool :=
  c.userIsNotCardholder
  && (!c.authorityWasGiven || (c.cardholderTriedToRevoke && c.followedIssuerRevocationProcedure))
  && !c.cardholderBenefited

/-- Whether the writing is an "inquiry": mailed to the proper address, received within 60 days of the first statement, with the three content requirements, and alleging a billing error by kind (P14-P17, P20-P21). -/
/- "An “inquiry” is a writing that is posted by mail to the address of the card issuer to which payments are normally tendered, unless another address is specifically indicated on the statement for that purpose, then to that other address, and that is received by the card issuer no later than 60 days after the card issuer transmitted the first periodic statement that reflects the alleged billing error, and that does all of the following: (1) ... identify the cardholder and the account. (2) Sufficiently identifies the billing error. (3) Sets forth information providing the basis for the cardholder's belief ..." "A “billing error” does not mean any dispute with respect to value, quality, or quantity of goods" -/
def isValidInquiry (c : Case) : Bool :=
  c.inquiryMailedToProperAddress && decide (c.inquiryDaysAfterStatement ≤ 60)
  && c.inquiryIdentifiesAccount && c.inquiryIdentifiesError && c.inquiryStatesBasis
  && c.allegedErrorIsPostingOrComputation

/-- Whether the issuer's reply is a "timely response": a response (P18) mailed within two complete billing cycles and no later than 90 days after receipt of the inquiry (P19). -/
/- "A “response” is a writing that is responsive to an inquiry and mailed to the cardholder's address last known to the card issuer." "A “timely response” is a response that is mailed within two complete billing cycles, but in no event later than 90 days, after the card issuer receives an inquiry." -/
def isTimelyResponse (c : Case) : Bool :=
  c.responseIsWritingToLastAddress
  && decide (c.responseMailedDays ≤ c.daysUntilTwoBillingCycles)
  && decide (c.responseMailedDays ≤ 90)

#guard isCreditCard { isSingleCreditDevice := true } == true
#guard isCreditCard { isSingleCreditDevice := false } == false
#guard isCreditCard { isSingleCreditDevice := true, telephoneTariffDevice := true } == false
#guard isCreditCard { isSingleCreditDevice := true, overdraftEftDevice := true } == false
#guard isCreditCard { isSingleCreditDevice := true, businessPetroleumKey := true } == false
#guard isUnauthorizedUse { userIsNotCardholder := true } == true
#guard isUnauthorizedUse { userIsNotCardholder := false } == false
#guard isUnauthorizedUse { userIsNotCardholder := true, cardholderBenefited := true } == false
#guard isUnauthorizedUse { userIsNotCardholder := true, authorityWasGiven := true } == false
#guard isUnauthorizedUse { userIsNotCardholder := true, authorityWasGiven := true, cardholderTriedToRevoke := true } == false
#guard isUnauthorizedUse { userIsNotCardholder := true, authorityWasGiven := true, cardholderTriedToRevoke := true, followedIssuerRevocationProcedure := true } == true
#guard isValidInquiry { inquiryMailedToProperAddress := true, inquiryDaysAfterStatement := 60, inquiryIdentifiesAccount := true, inquiryIdentifiesError := true, inquiryStatesBasis := true, allegedErrorIsPostingOrComputation := true } == true
#guard isValidInquiry { inquiryMailedToProperAddress := true, inquiryDaysAfterStatement := 61, inquiryIdentifiesAccount := true, inquiryIdentifiesError := true, inquiryStatesBasis := true, allegedErrorIsPostingOrComputation := true } == false
#guard isValidInquiry { inquiryMailedToProperAddress := true, inquiryDaysAfterStatement := 0, inquiryIdentifiesAccount := true, inquiryIdentifiesError := true, inquiryStatesBasis := true, allegedErrorIsPostingOrComputation := true } == true
#guard isValidInquiry { inquiryMailedToProperAddress := false, inquiryDaysAfterStatement := 10, inquiryIdentifiesAccount := true, inquiryIdentifiesError := true, inquiryStatesBasis := true, allegedErrorIsPostingOrComputation := true } == false
#guard isValidInquiry { inquiryMailedToProperAddress := true, inquiryDaysAfterStatement := 10, inquiryIdentifiesAccount := true, inquiryIdentifiesError := true, inquiryStatesBasis := false, allegedErrorIsPostingOrComputation := true } == false
#guard isValidInquiry { inquiryMailedToProperAddress := true, inquiryDaysAfterStatement := 10, inquiryIdentifiesAccount := true, inquiryIdentifiesError := true, inquiryStatesBasis := true, allegedErrorIsPostingOrComputation := false } == false
#guard isTimelyResponse { responseIsWritingToLastAddress := true, responseMailedDays := 60, daysUntilTwoBillingCycles := 60 } == true
#guard isTimelyResponse { responseIsWritingToLastAddress := true, responseMailedDays := 61, daysUntilTwoBillingCycles := 60 } == false
#guard isTimelyResponse { responseIsWritingToLastAddress := true, responseMailedDays := 90, daysUntilTwoBillingCycles := 120 } == true
#guard isTimelyResponse { responseIsWritingToLastAddress := true, responseMailedDays := 91, daysUntilTwoBillingCycles := 120 } == false
#guard isTimelyResponse { responseIsWritingToLastAddress := false, responseMailedDays := 10, daysUntilTwoBillingCycles := 60 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain credit device (P01): meets definition
#guard (isCreditCard {isSingleCreditDevice := true} == true)

-- telephone tariff device (P02): exclusion (1)
#guard (isCreditCard {isSingleCreditDevice := true, telephoneTariffDevice := true} == false)

-- overdraft EFT device (P03): exclusion (2)
#guard (isCreditCard {isSingleCreditDevice := true, overdraftEftDevice := true} == false)

-- business petroleum key (P04): exclusion (3)
#guard (isCreditCard {isSingleCreditDevice := true, businessPetroleumKey := true} == false)

-- not a credit device (P01): not within definition
#guard (isCreditCard {isSingleCreditDevice := false} == false)

-- stranger, no benefit (P11): no authority, no benefit
#guard (isUnauthorizedUse {userIsNotCardholder := true, authorityWasGiven := false, cardholderBenefited := false} == true)

-- stranger, cardholder benefited (P11): cardholder received benefit
#guard (isUnauthorizedUse {userIsNotCardholder := true, authorityWasGiven := false, cardholderBenefited := true} == false)

-- cardholder uses own card (P11): must be someone other than cardholder
#guard (isUnauthorizedUse {userIsNotCardholder := false, authorityWasGiven := false, cardholderBenefited := false} == false)

-- authorized user (P11): person given authority
#guard (isUnauthorizedUse {userIsNotCardholder := true, authorityWasGiven := true, cardholderBenefited := false} == false)

-- revocation without issuer procedure (P12): attempted termination ineffective
#guard (isUnauthorizedUse {userIsNotCardholder := true, authorityWasGiven := true, cardholderTriedToRevoke := true, followedIssuerRevocationProcedure := false, cardholderBenefited := false} == false)

-- revocation following issuer procedure (P12): authority validly terminated
#guard (isUnauthorizedUse {userIsNotCardholder := true, authorityWasGiven := true, cardholderTriedToRevoke := true, followedIssuerRevocationProcedure := true, cardholderBenefited := false} == true)

-- inquiry received day 60 (P14 P15 P16 P17): no later than 60 days
#guard (isValidInquiry {inquiryMailedToProperAddress := true, inquiryDaysAfterStatement := 60, inquiryIdentifiesAccount := true, inquiryIdentifiesError := true, inquiryStatesBasis := true, allegedErrorIsPostingOrComputation := true} == true)

-- inquiry received day 61 (P14): too late
#guard (isValidInquiry {inquiryMailedToProperAddress := true, inquiryDaysAfterStatement := 61, inquiryIdentifiesAccount := true, inquiryIdentifiesError := true, inquiryStatesBasis := true, allegedErrorIsPostingOrComputation := true} == false)

-- wrong address (P14): must go to payment or specified address
#guard (isValidInquiry {inquiryMailedToProperAddress := false, inquiryDaysAfterStatement := 10, inquiryIdentifiesAccount := true, inquiryIdentifiesError := true, inquiryStatesBasis := true, allegedErrorIsPostingOrComputation := true} == false)

-- no basis stated (P17): requirement (3)
#guard (isValidInquiry {inquiryMailedToProperAddress := true, inquiryDaysAfterStatement := 10, inquiryIdentifiesAccount := true, inquiryIdentifiesError := true, inquiryStatesBasis := false, allegedErrorIsPostingOrComputation := true} == false)

-- quality dispute (P21): not a billing error
#guard (isValidInquiry {inquiryMailedToProperAddress := true, inquiryDaysAfterStatement := 10, inquiryIdentifiesAccount := true, inquiryIdentifiesError := true, inquiryStatesBasis := true, allegedErrorIsPostingOrComputation := false} == false)

-- response on last day of two cycles (P19): within two complete cycles
#guard (isTimelyResponse {responseIsWritingToLastAddress := true, responseMailedDays := 60, daysUntilTwoBillingCycles := 60} == true)

-- response one day after two cycles (P19): beyond two cycles
#guard (isTimelyResponse {responseIsWritingToLastAddress := true, responseMailedDays := 61, daysUntilTwoBillingCycles := 60} == false)

-- response day 90, long cycles (P19): not later than 90 days
#guard (isTimelyResponse {responseIsWritingToLastAddress := true, responseMailedDays := 90, daysUntilTwoBillingCycles := 100} == true)

-- response day 91, long cycles (P19): later than 90 days
#guard (isTimelyResponse {responseIsWritingToLastAddress := true, responseMailedDays := 91, daysUntilTwoBillingCycles := 100} == false)

-- not a proper response (P18): must be a response
#guard (isTimelyResponse {responseIsWritingToLastAddress := false, responseMailedDays := 10, daysUntilTwoBillingCycles := 60} == false)

end CaliforniaLaw.CIV.S1747_02
