/-!
# Civil Code § 1725

Status: **passed**

## The law

Stats. 1995, Ch. 458, Sec. 1 (AB 1316, 1995-96 session). In force from 1996-01-01.

**P01** (a) Unless permitted under subdivision (c), no person accepting a negotiable instrument as payment in full or in part for goods or services sold or leased at retail shall do any of the following:

**P02** (1) Require the person paying with a negotiable instrument to provide a credit card as a condition of acceptance of the negotiable instrument, or record the number of the credit card.

**P03** (2) Require, as a condition of
acceptance of the negotiable instrument, or cause the person paying with a negotiable instrument to sign a statement agreeing to allow his or her credit card to be charged to cover the negotiable instrument if returned as no good.

**P04** (3) Record a credit card number in connection with any part of the transaction described in this subdivision.

**P05** (4) Contact a credit card issuer to determine if the amount of any credit available to the person paying with a negotiable instrument will cover the amount of the negotiable instrument.

**P06** (b) For the purposes of this section, the following terms have the following meanings:

**P07** (1) “Check guarantee card” means a card issued by a financial institution, evidencing an agreement under which the financial institution will not
dishonor a check drawn upon itself, under the terms and conditions of the agreement.

**P08** (2) “Credit card” has the meaning specified in Section 1747.02, and does not include a check guarantee card or a card that is both a credit card and a check guarantee card.

**P09** (3) “Negotiable instrument” has the meaning specified in Section 3104 of the Commercial Code.

**P10** (4) “Retail” means a transaction involving the sale or lease of goods or services or both, between an individual, corporation, or other entity regularly engaged in business and a consumer, for use by the consumer and not for resale.

**P11** (c) This section does not prohibit any person from doing any of the following:

**P12** (1) Requiring the production
of reasonable forms of positive identification, other than a credit card, which may include a driver’s license or a California state identification card, or where one of these is not available, another form of photo identification, as a condition of acceptance of a negotiable instrument.

**P13** (2) Requesting, but not requiring, a purchaser to voluntarily display a credit card as an indicia of creditworthiness or financial responsibility, or as an additional identification, provided the only information concerning the credit card which is recorded is the type of credit card displayed, the issuer of the card, and the expiration date of the card.

**P14** All retailers that request the display of a credit card pursuant to this paragraph shall inform the customer, by either of the following methods, that displaying the credit card is not a requirement for check writing:

**P15** (A) By posting the following
notice in a conspicuous location in the unobstructed view of the public within the premises where the check is being written, clearly and legibly: “Check writing ID: credit card may be requested but not required for purchases.”

**P16** (B) By training and requiring the sales clerks or retail employees requesting the credit card to inform all check writing customers that they are not required to display a credit card to write a check.

**P17** (3) Requesting production of, or recording, a credit card number as a condition for cashing a negotiable instrument that is being used solely to receive cash back from the person.

**P18** (4) Requesting, receiving, or recording a credit card number in lieu of requiring a deposit to secure payment in event of default, loss, damage, or other occurrence.

**P19** (5) Requiring, verifying, and recording the purchaser’s name, address, and telephone number.

**P20** (6) Requesting or recording a credit card number on a negotiable instrument used to make a payment on that credit card account.

**P21** (d) This section does not require acceptance of a negotiable instrument whether or not a credit card is presented.

**P22** (e) Any person who violates this section is subject to a civil penalty not to exceed two hundred fifty dollars ($250) for a first violation, and to a civil penalty not to exceed one thousand dollars ($1,000) for a second or subsequent violation, to be assessed and collected in a civil action brought by the person paying with a negotiable instrument, by the Attorney General, or by the district attorney or city attorney of the
county or city in which the violation occurred.

**P23** However, no civil penalty shall be assessed for a violation of this section if the defendant shows by a preponderance of the evidence that the violation was not intentional and resulted from a bona fide error made notwithstanding the defendant’s maintenance of procedures reasonably adopted to avoid such an error.

**P24** When collected, the civil penalty shall be payable, as appropriate, to the person paying with a negotiable instrument who brought the action or to the general fund of whichever governmental entity brought the action to assess the civil penalty.

**P25** (f) The Attorney General, or any district attorney or city attorney within his or her respective jurisdiction, may bring an action in the superior court in the name of the people of the State of California to enjoin violation of subdivision (a) and, upon notice to the defendant of not less than five days, to temporarily restrain and enjoin the
violation.

**P26** If it appears to the satisfaction of the court that the defendant has, in fact, violated subdivision (a), the court may issue an injunction restraining further violations, without requiring proof that any person has been damaged by the violation.

**P27** In these proceedings, if the court finds that the defendant has violated subdivision (a), the court may direct the defendant to pay any or all costs incurred by the Attorney General, district attorney, or city attorney in seeking or obtaining injunctive relief pursuant to this subdivision.

**P28** (g) Actions for collection of civil penalties under subdivision (e) and for injunctive relief under subdivision (f) may be consolidated.
-/

/-!
## Choices made where the text is open

- Scope of the (c) exceptions: read as excusing requiring a card and recording a card number only (P02/P04 acts), not a charge-authorization statement (P03) or contacting the issuer (P05). The text could be read more widely.
- P13: the voluntary-display exception is read as excusing only recording of limited information, and only when the retailer informed customers (P14-P16); a retailer that requires a card is not excused by it.
- P01/P07/P08: every prohibited act is read as concerning a "credit card" (not a check guarantee card), including contacting an issuer and the charge-authorization statement.
- P22: "second or subsequent violation" is read as priorViolations >= 1, with no rule on whether the earlier violations need to have been adjudicated.
- P22/P23: the bona fide error defense is applied to the whole penalty; the result is a maximum, not an assessed amount.
- Header: no fact for the permitted identification checks (P12) or name/address/phone recording (P19); they are never violations so nothing is needed.
- Header: the exceptions P17/P18/P20 are single flags; whether the act recorded went beyond what the exception permits is not captured.
- Whether an exception in (c) (e.g. cash back, P17) excuses other acts it does not mention, such as contacting the issuer or requiring a charge authorization.
- Whether the voluntary-display exception (P13) requires the P14 notice/training as a condition, and how it interacts with recordedCardNumber.
- Whether there is a violation when the instrument was not accepted (accepted = false) but a credit card was required as a condition of acceptance.
- Whether contacting the issuer is a violation when the card is not a credit card (check guarantee card).
-/

/-!
## Points a checker marked as unclear or missing

- In isViolation, the P13 voluntary-display exception excuses recordedCardNumber when voluntaryDisplayOnlyLimitedRecording && informedDisplayNotRequired. P13 protects only recording of card type, issuer and expiration, never the number. The flag's own definition says nothing beyond those was recorded, so recordedCardNumber=true together with that flag is a contradictory input, and with consistent facts the exception never changes an answer. If a caller sets both, the code wrongly excuses recording a number.
- The P18 exception (in lieu of a deposit: 'requesting, receiving, or recording') and the P20 exception (payment on that card account: 'requesting or recording') are coded as also excusing *requiring* a credit card (P02). P17 expressly covers requesting production 'as a condition', but P18 and P20 do not say 'require'. The code's broader reading is arguable.
- The (c) exceptions are coded as not excusing P03 (charge-authorization statement) or P05 (contacting the issuer). This is consistent with their wording, which concerns requesting, producing or recording card numbers.
- The Case has no fact for a request (as opposed to a requirement) to display a card without the P14-P16 notice. Under (a) a mere request is not a listed prohibited act, so this does not change the penalty answer here.
- P12 (identification) and P19 (name, address, phone) permissions have no facts, but they cannot cause a violation under the modelled prohibited acts, so they do not affect answers.
-/

namespace CaliforniaLaw.CIV.S1725

/-- Facts about one retail transaction in which a person paid (in whole or part) with a negotiable instrument, and what the acceptor did. Source: CIV 1725. -/
structure Case where
  /-- The instrument is a negotiable instrument (Commercial Code 3104). P09 -/
  isNegotiableInstrument : Bool := true
  /-- The transaction is retail: sale or lease of goods or services by a business regularly engaged in business to a consumer for the consumer's use, not for resale. P10 -/
  isRetail : Bool := true
  /-- The acceptor accepted the instrument as payment in full or in part. P01 -/
  accepted : Bool := true
  /-- The card involved is a credit card (Section 1747.02) and is not a check guarantee card or a combined credit/check guarantee card. P07, P08 -/
  cardIsCreditCard : Bool := true
  /-- Acceptor required the payer to provide a credit card as a condition of acceptance. P02 -/
  requiredCreditCard : Bool := false
  /-- Acceptor required, or caused the payer to sign, a statement agreeing the card may be charged if the instrument is returned unpaid. P03 -/
  requiredChargeAuthorization : Bool := false
  /-- Acceptor recorded a credit card number in connection with the transaction. P02, P04 -/
  recordedCardNumber : Bool := false
  /-- Acceptor contacted a card issuer to check available credit against the instrument amount. P05 -/
  contactedIssuer : Bool := false
  /-- Exception P17: the instrument was used solely to receive cash back, and the card number was requested or recorded for cashing it. -/
  cashBackOnly : Bool := false
  /-- Exception P18: the card number was requested, received or recorded in lieu of a deposit securing payment on default, loss, damage or other occurrence. -/
  cardNumberInLieuOfDeposit : Bool := false
  /-- Exception P20: the card number was requested or recorded on an instrument used to pay that same credit card account. -/
  paymentOnThatCardAccount : Bool := false
  /-- Exception P13: acceptor only requested (did not require) voluntary display of the card, and recorded nothing beyond card type, issuer and expiration date. -/
  voluntaryDisplayOnlyLimitedRecording : Bool := false
  /-- For the voluntary display exception: the retailer informed customers display is not required, by posted notice or by trained clerks. P14-P16 -/
  informedDisplayNotRequired : Bool := false
  /-- Number of earlier violations of this section by the same person before this one. P22 -/
  priorViolations : Nat := 0
  /-- Defendant shows by a preponderance that the violation was unintentional and a bona fide error despite reasonably adopted procedures. P23 -/
  bonaFideErrorShown : Bool := false
  deriving DecidableEq, Repr

/- (a)(1)-(4) prohibited acts; (c)(2)-(4),(6) exceptions. Reading: the exceptions in (c) only excuse requiring a card and
   recording a card number (P02, P04); they do not excuse a charge-authorization statement (P03) or contacting the issuer (P05).
   The voluntary-display exception (c)(2) allows only recording of limited information, so it does not excuse requiring a card.
   All acts must concern a "credit card" (not a check guarantee card). -/
def isViolation (c : Case) : Bool :=
  let excusedAll := c.cashBackOnly || c.cardNumberInLieuOfDeposit || c.paymentOnThatCardAccount
  let requireViolation := c.requiredCreditCard && !excusedAll
  let recordViolation :=
    c.recordedCardNumber && !excusedAll
      && !(c.voluntaryDisplayOnlyLimitedRecording && c.informedDisplayNotRequired)
  c.isNegotiableInstrument && c.isRetail && c.accepted && c.cardIsCreditCard
    && (requireViolation || c.requiredChargeAuthorization || recordViolation || c.contactedIssuer)

/-- Maximum civil penalty in cents for this transaction's violation: 25000 for a first violation, 100000 for a second or later; 0 if there is no violation under (a), an exception in (c) applies, or the bona fide error defense applies. Does NOT cover injunctions or costs (P25-P27), who receives the money, or the amount actually assessed. -/
/- (e) "a civil penalty not to exceed two hundred fifty dollars ($250) for a first violation, and ... one thousand dollars ($1,000) for a second or subsequent violation"
   "no civil penalty shall be assessed ... if the defendant shows by a preponderance of the evidence that the violation was not intentional and resulted from a bona fide error" -/
def maxPenaltyCents (c : Case) : Nat :=
  if isViolation c && !c.bonaFideErrorShown then
    (if c.priorViolations = 0 then 25000 else 100000)
  else 0

#guard maxPenaltyCents {} == 0
#guard maxPenaltyCents { requiredCreditCard := true } == 25000
#guard maxPenaltyCents { requiredCreditCard := true, priorViolations := 1 } == 100000
#guard maxPenaltyCents { requiredCreditCard := true, priorViolations := 5 } == 100000
#guard maxPenaltyCents { requiredCreditCard := true, bonaFideErrorShown := true } == 0
#guard maxPenaltyCents { requiredCreditCard := true, cashBackOnly := true } == 0
#guard maxPenaltyCents { contactedIssuer := true, cashBackOnly := true } == 25000
#guard maxPenaltyCents { requiredCreditCard := true, cardIsCreditCard := false } == 0
#guard maxPenaltyCents { requiredCreditCard := true, isRetail := false } == 0
#guard maxPenaltyCents { requiredCreditCard := true, accepted := false } == 0
#guard maxPenaltyCents { recordedCardNumber := true, voluntaryDisplayOnlyLimitedRecording := true, informedDisplayNotRequired := true } == 0
#guard maxPenaltyCents { recordedCardNumber := true, voluntaryDisplayOnlyLimitedRecording := true } == 25000
#guard maxPenaltyCents { requiredChargeAuthorization := true } == 25000
#guard maxPenaltyCents { recordedCardNumber := true, cardNumberInLieuOfDeposit := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no act (P01): nothing prohibited done
#guard (maxPenaltyCents {} == 0)

-- required credit card first (P02 P22): first violation up to $250
#guard (maxPenaltyCents {requiredCreditCard := true} == 25000)

-- recorded number first (P02 P04 P22): recording card number
#guard (maxPenaltyCents {recordedCardNumber := true} == 25000)

-- charge authorization (P03 P22): statement allowing charge
#guard (maxPenaltyCents {requiredChargeAuthorization := true} == 25000)

-- contacted issuer (P05 P22): checking available credit
#guard (maxPenaltyCents {contactedIssuer := true} == 25000)

-- second violation (P22): second violation up to $1,000
#guard (maxPenaltyCents {recordedCardNumber := true, priorViolations := 1} == 100000)

-- sixth violation (P22): subsequent violation
#guard (maxPenaltyCents {requiredCreditCard := true, priorViolations := 5} == 100000)

-- bona fide error (P23): no penalty when bona fide error shown
#guard (maxPenaltyCents {recordedCardNumber := true, bonaFideErrorShown := true} == 0)

-- bona fide error repeat (P22 P23): defense applies to any violation
#guard (maxPenaltyCents {recordedCardNumber := true, priorViolations := 3, bonaFideErrorShown := true} == 0)

-- not retail (P01 P10): only retail
#guard (maxPenaltyCents {recordedCardNumber := true, isRetail := false} == 0)

-- not negotiable instrument (P01 P09): only negotiable instruments
#guard (maxPenaltyCents {recordedCardNumber := true, isNegotiableInstrument := false} == 0)

-- check guarantee card recorded (P04 P08): check guarantee card is not a credit card
#guard (maxPenaltyCents {recordedCardNumber := true, cardIsCreditCard := false} == 0)

-- cash back recorded (P17): exception for cash back
#guard (maxPenaltyCents {recordedCardNumber := true, cashBackOnly := true} == 0)

-- in lieu of deposit (P18): exception for deposit
#guard (maxPenaltyCents {recordedCardNumber := true, cardNumberInLieuOfDeposit := true} == 0)

-- payment on card account (P20): exception for paying that card account
#guard (maxPenaltyCents {recordedCardNumber := true, paymentOnThatCardAccount := true} == 0)

-- two acts first (P02 P05 P22): still a first violation cap
#guard (maxPenaltyCents {requiredCreditCard := true, contactedIssuer := true} == 25000)

end CaliforniaLaw.CIV.S1725
