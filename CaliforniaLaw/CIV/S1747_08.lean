/-!
# Civil Code § 1747.08

Status: **passed**

## The law

Stats. 2011, Ch. 690, Sec. 2 (AB 1219, 2011-12 session). In force from 2011-10-09.

**P01** (a) Except as provided in subdivision (c), no person, firm, partnership, association, or corporation that accepts credit cards for the transaction of business shall do any of the following:

**P02** (1) Request, or require as a condition to accepting the credit card as payment in full or in part for goods or services, the cardholder to write any
personal identification information upon the credit card transaction form or otherwise.

**P03** (2) Request, or require as a condition to accepting the credit card as payment in full or in part for goods or services, the cardholder to provide personal identification information, which the person, firm, partnership, association, or corporation accepting the credit card writes, causes to be written, or otherwise records upon the credit card transaction form or otherwise.

**P04** (3) Utilize, in any credit card transaction, a credit card form which contains preprinted spaces specifically designated for filling in any personal identification information of the cardholder.

**P05** (b) For purposes of this section “personal identification information,” means information concerning the cardholder, other than information set forth on the credit
card, and including, but not limited to, the cardholder’s address and telephone number.

**P06** (c) Subdivision (a) does not apply in the following instances:

**P07** (1) If the credit card is being used as a deposit to secure payment in the event of default, loss, damage, or other similar occurrence.

**P08** (2) Cash advance transactions.

**P09** (3) If any of the following applies:

**P10** (A) The person, firm, partnership, association, or corporation accepting the credit card is contractually obligated to provide personal identification information in order to complete the credit card transaction.

**P11** (B) The person, firm, partnership, association, or corporation
accepting the credit card in a sales transaction at a retail motor fuel dispenser or retail motor fuel payment island automated cashier uses the Zip Code information solely for prevention of fraud, theft, or identity theft.

**P12** (C) The person, firm, partnership, association, or corporation accepting the credit card is obligated to collect and record the personal identification information by federal or state law or regulation.

**P13** (4) If personal identification information is required for a special purpose incidental but related to the individual credit card transaction, including, but not limited to, information relating to shipping, delivery, servicing, or installation of the purchased merchandise, or for special orders.

**P14** (d) This section does not prohibit any person, firm, partnership, association, or corporation from
requiring the cardholder, as a condition to accepting the credit card as payment in full or in part for goods or services, to provide reasonable forms of positive identification, which may include a driver’s license or a California state identification card, or where one of these is not available, another form of photo identification, provided that none of the information contained thereon is written or recorded on the credit card transaction form or otherwise.

**P15** If the cardholder pays for the transaction with a credit card number and does not make the credit card available upon request to verify the number, the cardholder’s driver’s license number or identification card number may be recorded on the credit card transaction form or otherwise.

**P16** (e) Any person who violates this section shall be subject to a civil penalty not to exceed two hundred fifty dollars ($250) for the first violation and one thousand dollars ($1,000) for each subsequent
violation, to be assessed and collected in a civil action brought by the person paying with a credit card, by the Attorney General, or by the district attorney or city attorney of the county or city in which the violation occurred.

**P17** However, no civil penalty shall be assessed for a violation of this section if the defendant shows by a preponderance of the evidence that the violation was not intentional and resulted from a bona fide error made notwithstanding the defendant’s maintenance of procedures reasonably adopted to avoid that error.

**P18** When collected, the civil penalty shall be payable, as appropriate, to the person paying with a credit card who brought the action, or to the general fund of whichever governmental entity brought the action to assess the civil penalty.

**P19** (f) The Attorney General, or any district attorney or city attorney within his or her respective jurisdiction, may bring an action in the superior court in the name of the people
of the State of California to enjoin violation of subdivision (a) and, upon notice to the defendant of not less than five days, to temporarily restrain and enjoin the violation.

**P20** If it appears to the satisfaction of the court that the defendant has, in fact, violated subdivision (a), the court may issue an injunction restraining further violations, without requiring proof that any person has been damaged by the violation.

**P21** In these proceedings, if the court finds that the defendant has violated subdivision (a), the court may direct the defendant to pay any or all costs incurred by the Attorney General, district attorney, or city attorney in seeking or obtaining injunctive relief pursuant to this subdivision.

**P22** (g) Actions for collection of civil penalties under subdivision (e) and for injunctive relief under subdivision (f) may be consolidated.

**P23** (h) The changes made to this section by
Chapter 458 of the Statutes of 1995 apply only to credit card transactions entered into on and after January 1, 1996.

**P24** Nothing in those changes shall be construed to affect any civil action which was filed before January 1, 1996.
-/

/-!
## Choices made where the text is open

- P16 "not to exceed" gives a maximum; maxCivilPenaltyCents returns the cap (25000 first, 100000 later), not an amount a court must award.
- P16 "first violation" and "subsequent violation" are counted per merchant over all its transactions, as the list of facts says. The text does not say whether a violation excused under P17 still counts as a first violation; I followed the header, where it still counts.
- P17 says "no civil penalty shall be assessed", and I read that as applying per violation. A bona fide error shown for one transaction does not excuse the others (bonaFideErrorShown is a per-transaction field).
- P11 (fuel Zip Code) excuses only the Zip Code item, as the header's flag is per item. The text of P11 could be read as excusing the whole transaction.
- P13 "incidental but related" is a judgment left to a court; I used the header's yes/no flag per item.
- P04 reading: a form with preprinted spaces is a violation unless every space is only for excused information (header field preprintedSpacesOnlyForExcusedInfo). The text does not say expressly that the exceptions in (c) apply to the form; I followed the header.
- P15 is placed after (d) and before (e) without its own subdivision letter. I read it as an allowance that applies only to the driver's license or ID number item, as the header says.
- The header has no field for whether the transaction happened in California or for who sued, so neither is modelled. I think neither is needed.
- An item where the merchant asked for information but neither the cardholder wrote it nor the merchant recorded it: the section says nothing on its own (P03 needs recording, P02 needs writing). Left out of the check.
- P16 "first violation": the section does not say whether this means the first per merchant, per plaintiff, or per action. The header fixes it as per merchant over the whole list, so cases follow the header.
- P17 with several violations: the section does not say whether a violation excused by bona fide error still counts toward "subsequent". The header says it counts, so cases follow the header.
-/

/-!
## Points a checker marked as unclear or missing

- Case models a single merchant. Whether a 'subsequent' violation in P16 is counted within one plaintiff's action or across actions cannot be expressed. It is fixed by the Case docstring, and it changes the maximum penalty.
-/

namespace CaliforniaLaw.CIV.S1747_08

/-- One piece of "personal identification information" (P05: information about the cardholder
other than what is set out on the credit card itself, including but not limited to address and
telephone number) that the merchant asked the cardholder for in one transaction. List one item
per separate piece of information (for example the delivery address, the phone number and the
email are three items). Do not list information that appears on the card itself, and do not
list identification the merchant only looked at (P14) without writing or recording any of it.
Each exception flag below applies to THIS item only; an exception for one item never excuses
another item. -/
structure PIIItem where
  /-- P02: the merchant requested, or required as a condition of accepting the card, that the
  cardholder write this item on the transaction form or anywhere else. This includes the case
  where the cardholder writes it on a form handed over by the merchant. -/
  requestedCardholderWrite : Bool := false
  /-- P03: the merchant requested, or required as a condition of accepting the card, that the
  cardholder provide this item, and the merchant wrote, caused to be written, or otherwise
  recorded it on the transaction form or elsewhere. -/
  requestedAndMerchantRecorded : Bool := false
  /-- P10: the merchant was contractually obligated to provide this item in order to complete
  the credit card transaction. -/
  contractuallyRequired : Bool := false
  /-- P12: federal or state law or regulation obligated the merchant to collect and record this
  item. -/
  legallyRequired : Bool := false
  /-- P11: this item is the Zip Code, the sale was at a retail motor fuel dispenser or retail
  motor fuel payment island automated cashier, AND the merchant used the Zip Code solely to
  prevent fraud, theft or identity theft. All three parts must hold. -/
  fuelZipUsedOnlyForFraudPrevention : Bool := false
  /-- P13: this item was required for a special purpose incidental but related to this
  individual transaction (for example shipping, delivery, servicing or installation of the
  purchased merchandise, or special orders). Information collected beyond what that purpose
  needs, such as a phone number or email for a marketing list, is false. The section leaves
  this to judgment; treat as one yes/no fact per item. -/
  requiredForIncidentalSpecialPurpose : Bool := false
  /-- P15: this item is the cardholder's driver's license number or identification card
  number. -/
  isDriverLicenseOrIdNumber : Bool := false
  deriving DecidableEq, Repr

/-- One credit card transaction handled by the merchant. All yes/no fields are about this one
transaction. -/
structure Transaction where
  /-- P01: the transaction was paid, in full or in part, by credit card. -/
  creditCardPayment : Bool := true
  /-- The personal identification items (see PIIItem) the merchant requested in this
  transaction, whether the cardholder wrote them (P02) or the merchant recorded them (P03). -/
  items : List PIIItem := []
  /-- P04: the merchant used, in this transaction, a credit card form containing preprinted
  spaces specifically designated for filling in cardholder personal identification
  information. -/
  usedFormWithPreprintedSpaces : Bool := false
  /-- P04 with P10, P11, P12, P13: every preprinted space on that form is designated only for
  information that would be excused for this transaction under P10, P11, P12 or P13 (or the
  transaction is excused by P07 or P08). False if any space is for other information. Only
  matters when usedFormWithPreprintedSpaces is true. -/
  preprintedSpacesOnlyForExcusedInfo : Bool := false
  /-- P07: the card was used as a deposit to secure payment in the event of default, loss,
  damage or other similar occurrence. Excuses the whole transaction. -/
  cardUsedAsDeposit : Bool := false
  /-- P08: the transaction was a cash advance transaction. Excuses the whole transaction. -/
  cashAdvance : Bool := false
  /-- P15: the cardholder paid with a card number and did not make the card available on
  request to verify the number. Together with PIIItem.isDriverLicenseOrIdNumber, this excuses
  the driver's license or ID number item whether the merchant recorded it or had the
  cardholder write it; it excuses no other item. -/
  paidByNumberCardNotMadeAvailable : Bool := false
  /-- P17: the defendant shows by a preponderance of the evidence that the violation was not
  intentional and resulted from a bona fide error made despite procedures reasonably adopted
  to avoid that error. True only if that showing succeeds; it has no effect if the
  transaction has no violation. -/
  bonaFideErrorShown : Bool := false
  deriving DecidableEq, Repr

/-- All of one merchant's credit card transactions, from every cardholder (not only the
plaintiff's), listed earliest first. "First violation" and "subsequent violation" (P16) are
counted per merchant over this whole list. Every transaction is on or after 2011-10-09, when
this text took effect, so the 1996 transition rule (P23, P24) never matters. -/
structure Case where
  /-- P01: the merchant accepts credit cards for the transaction of business. -/
  acceptsCreditCards : Bool := true
  /-- The merchant's transactions, earliest first. -/
  transactions : List Transaction := []
  deriving DecidableEq, Repr

/-- P02 "Request, or require ... the cardholder to write any personal identification
information upon the credit card transaction form or otherwise."
P03 "Request, or require ... the cardholder to provide personal identification information,
which the [merchant] writes, causes to be written, or otherwise records". Either one makes the
item "requested". -/
def itemRequested (i : PIIItem) : Bool :=
  i.requestedCardholderWrite || i.requestedAndMerchantRecorded

/-- P10 "contractually obligated to provide personal identification information in order to
complete the credit card transaction"; P11 "uses the Zip Code information solely for prevention
of fraud, theft, or identity theft"; P12 "obligated to collect and record the personal
identification information by federal or state law or regulation"; P13 "required for a special
purpose incidental but related to the individual credit card transaction".
P15 "the cardholder's driver's license number or identification card number may be recorded"
when the cardholder pays with a card number and does not make the card available.
Each exception applies to this item only. -/
def itemExcused (t : Transaction) (i : PIIItem) : Bool :=
  i.contractuallyRequired || i.legallyRequired || i.fuelZipUsedOnlyForFraudPrevention
    || i.requiredForIncidentalSpecialPurpose
    || (i.isDriverLicenseOrIdNumber && t.paidByNumberCardNotMadeAvailable)

/-- P01 "(a) Except as provided in subdivision (c), no person ... that accepts credit cards for
the transaction of business shall ..." do P02, P03 or P04.
P07 "If the credit card is being used as a deposit" and P08 "Cash advance transactions" excuse
the whole transaction.
P04 "Utilize, in any credit card transaction, a credit card form which contains preprinted
spaces specifically designated for filling in any personal identification information".
One transaction is one violation however many prohibitions it breaches. -/
def txViolates (c : Case) (t : Transaction) : Bool :=
  c.acceptsCreditCards && t.creditCardPayment && !t.cardUsedAsDeposit && !t.cashAdvance
    && (t.items.any (fun i => itemRequested i && !itemExcused t i)
        || (t.usedFormWithPreprintedSpaces && !t.preprintedSpacesOnlyForExcusedInfo))

/-- P16 "not to exceed two hundred fifty dollars ($250) for the first violation and one thousand
dollars ($1,000) for each subsequent violation". P17 "no civil penalty shall be assessed for a
violation ... if the defendant shows ... bona fide error". The pair is (whether an earlier
violation has been seen, running total in cents). A bona fide error violation still counts as
seen. -/
def penaltyStep (c : Case) (acc : Bool × Nat) (t : Transaction) : Bool × Nat :=
  if txViolates c t then
    (true, acc.2 + (if t.bonaFideErrorShown then 0 else if acc.1 then 100000 else 25000))
  else acc

/-- Number of transactions in the case that violate subdivision (a) (P01 to P04), after the
exceptions in (c) and the P15 allowance. A transaction is a violation if the merchant accepts
cards, it is a credit card payment, it is not excused by P07 or P08, and EITHER some item is
requested (P02 or P03) and not excused for that item (P10, P11, P12, P13, P15), OR it used a
preprinted-space form (P04) and preprintedSpacesOnlyForExcusedInfo is false. A transaction
that breaches several prohibitions is still ONE violation. A violating transaction counts even
if the bona fide error defense (P17) removes its penalty. Does NOT cover penalty amounts,
injunctions or costs. -/
def violationCount (c : Case) : Nat :=
  (c.transactions.filter (fun t => txViolates c t)).length

/-- The largest total civil penalty, in cents, that can be assessed under P16 and P17 against
the merchant for all transactions in the case. Violations are those of violationCount, one per
violating transaction. The first violation (earliest in the list) is capped at 25000 cents and
each later one at 100000 cents. A violation excused by the bona fide error defense (P17) is
assessed nothing, but still counts as a violation when deciding which later violations are
"subsequent". Does NOT cover injunctions or the costs of injunctive relief (P19 to P21), and
does not say who collects it (P18). -/
def maxCivilPenaltyCents (c : Case) : Nat :=
  (c.transactions.foldl (penaltyStep c) (false, 0)).2

-- Tests
-- no transactions
#guard violationCount {} == 0
#guard maxCivilPenaltyCents {} == 0
-- one item the cardholder was asked to write: first violation
#guard maxCivilPenaltyCents { transactions := [{ items := [{ requestedCardholderWrite := true }] }] } == 25000
-- merchant-recorded request counts too
#guard violationCount { transactions := [{ items := [{ requestedAndMerchantRecorded := true }] }] } == 1
-- two items in one transaction is still one violation
#guard violationCount { transactions := [{ items := [{ requestedCardholderWrite := true }, { requestedAndMerchantRecorded := true }] }] } == 1
-- second violation is capped at 100000, total 125000
#guard maxCivilPenaltyCents { transactions := [{ items := [{ requestedCardholderWrite := true }] }, { items := [{ requestedCardholderWrite := true }] }] } == 125000
-- bona fide error on the first: nothing for it, but the second is still "subsequent"
#guard maxCivilPenaltyCents { transactions := [{ bonaFideErrorShown := true, items := [{ requestedCardholderWrite := true }] }, { items := [{ requestedCardholderWrite := true }] }] } == 100000
-- bona fide error on a violation-free transaction has no effect
#guard maxCivilPenaltyCents { transactions := [{ bonaFideErrorShown := true }] } == 0
-- cash advance and deposit excuse the whole transaction
#guard violationCount { transactions := [{ cashAdvance := true, items := [{ requestedCardholderWrite := true }] }] } == 0
#guard violationCount { transactions := [{ cardUsedAsDeposit := true, items := [{ requestedCardholderWrite := true }] }] } == 0
-- exception for one item does not excuse another
#guard violationCount { transactions := [{ items := [{ requestedCardholderWrite := true, legallyRequired := true }, { requestedCardholderWrite := true }] }] } == 1
-- excused item alone is fine
#guard violationCount { transactions := [{ items := [{ requestedCardholderWrite := true, contractuallyRequired := true }] }] } == 0
-- driver's licence number: excused only with the P15 facts
#guard violationCount { transactions := [{ paidByNumberCardNotMadeAvailable := true, items := [{ requestedAndMerchantRecorded := true, isDriverLicenseOrIdNumber := true }] }] } == 0
#guard violationCount { transactions := [{ items := [{ requestedAndMerchantRecorded := true, isDriverLicenseOrIdNumber := true }] }] } == 1
-- P15 does not excuse another item
#guard violationCount { transactions := [{ paidByNumberCardNotMadeAvailable := true, items := [{ requestedAndMerchantRecorded := true }] }] } == 1
-- preprinted form
#guard violationCount { transactions := [{ usedFormWithPreprintedSpaces := true }] } == 1
#guard violationCount { transactions := [{ usedFormWithPreprintedSpaces := true, preprintedSpacesOnlyForExcusedInfo := true }] } == 0
-- merchant does not accept cards / not paid by card
#guard violationCount { acceptsCreditCards := false, transactions := [{ items := [{ requestedCardholderWrite := true }] }] } == 0
#guard violationCount { transactions := [{ creditCardPayment := false, items := [{ requestedCardholderWrite := true }] }] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no transactions (P01 P16): nothing done, no violation, no penalty
#guard (violationCount ({} : Case) == 0 && maxCivilPenaltyCents ({} : Case) == 0)

-- cardholder asked to write address (P01 P02 P05): P02 prohibits requesting the cardholder to write personal identification information
#guard (violationCount ({transactions := [{items := [{requestedCardholderWrite := true}]}]} : Case) == 1)

-- merchant records phone number (P01 P03 P05): P03 prohibits requesting it and recording it
#guard (violationCount ({transactions := [{items := [{requestedAndMerchantRecorded := true}]}]} : Case) == 1)

-- merchant does not accept credit cards (P01): (a) applies only to those that accept credit cards
#guard (violationCount ({acceptsCreditCards := false, transactions := [{items := [{requestedCardholderWrite := true}]}]} : Case) == 0 && maxCivilPenaltyCents ({acceptsCreditCards := false, transactions := [{items := [{requestedCardholderWrite := true}]}]} : Case) == 0)

-- not a credit card payment (P01 P02): prohibitions are about accepting the credit card as payment
#guard (violationCount ({transactions := [{creditCardPayment := false, items := [{requestedCardholderWrite := true}]}]} : Case) == 0)

-- card used as deposit (P06 P07): (a) does not apply when card is a deposit
#guard (violationCount ({transactions := [{cardUsedAsDeposit := true, items := [{requestedAndMerchantRecorded := true}], usedFormWithPreprintedSpaces := true}]} : Case) == 0)

-- cash advance (P06 P08): (a) does not apply to cash advances
#guard (violationCount ({transactions := [{cashAdvance := true, items := [{requestedCardholderWrite := true}]}]} : Case) == 0)

-- contractually and legally required items (P09 P10 P12): both items are excused, one by P10 and one by P12
#guard (violationCount ({transactions := [{items := [{requestedAndMerchantRecorded := true, contractuallyRequired := true}, {requestedCardholderWrite := true, legallyRequired := true}]}]} : Case) == 0)

-- fuel dispenser zip code for fraud prevention (P11): P11 exception
#guard (violationCount ({transactions := [{items := [{requestedCardholderWrite := true, fuelZipUsedOnlyForFraudPrevention := true}]}]} : Case) == 0)

-- delivery address for delivery (P13): special purpose incidental to the transaction
#guard (violationCount ({transactions := [{items := [{requestedAndMerchantRecorded := true, requiredForIncidentalSpecialPurpose := true}]}]} : Case) == 0)

-- license number recorded, card not made available (P14 P15): P15 allows recording the license number in this case
#guard (violationCount ({transactions := [{paidByNumberCardNotMadeAvailable := true, items := [{requestedAndMerchantRecorded := true, isDriverLicenseOrIdNumber := true}]}]} : Case) == 0)

-- license number recorded, card presented (P03 P14 P15): P14 allows checking ID only if nothing is recorded; P15 condition not met
#guard (violationCount ({transactions := [{items := [{requestedAndMerchantRecorded := true, isDriverLicenseOrIdNumber := true}]}]} : Case) == 1)

-- card not made available but phone recorded (P03 P15): P15 allows only the license or ID number
#guard (violationCount ({transactions := [{paidByNumberCardNotMadeAvailable := true, items := [{requestedAndMerchantRecorded := true}]}]} : Case) == 1)

-- one excused item and one not (P02 P13): the second item has no exception
#guard (violationCount ({transactions := [{items := [{requestedCardholderWrite := true, requiredForIncidentalSpecialPurpose := true}, {requestedCardholderWrite := true}]}]} : Case) == 1)

-- form with preprinted spaces, no items (P04): using such a form is itself prohibited
#guard (violationCount ({transactions := [{usedFormWithPreprintedSpaces := true}]} : Case) == 1)

-- preprinted spaces only for excused info (P04 P09 P13): (a) does not apply to excused information
#guard (violationCount ({transactions := [{usedFormWithPreprintedSpaces := true, preprintedSpacesOnlyForExcusedInfo := true}]} : Case) == 0)

-- several breaches in one transaction (P02 P03 P04 P16): one violating transaction is one violation; first violation max $250
#guard (violationCount ({transactions := [{usedFormWithPreprintedSpaces := true, items := [{requestedCardholderWrite := true}, {requestedAndMerchantRecorded := true}]}]} : Case) == 1 && maxCivilPenaltyCents ({transactions := [{usedFormWithPreprintedSpaces := true, items := [{requestedCardholderWrite := true}, {requestedAndMerchantRecorded := true}]}]} : Case) == 25000)

-- three violations (P16): 250 + 1000 + 1000 = 2250 dollars
#guard (maxCivilPenaltyCents ({transactions := [{items := [{requestedCardholderWrite := true}]}, {items := [{requestedAndMerchantRecorded := true}]}, {usedFormWithPreprintedSpaces := true}]} : Case) == 225000)

-- two violations (P16): 250 + 1000 = 1250 dollars
#guard (maxCivilPenaltyCents ({transactions := [{items := [{requestedCardholderWrite := true}]}, {items := [{requestedCardholderWrite := true}]}]} : Case) == 125000)

-- first violation bona fide error (P16 P17): first gets nothing but still counts; second is subsequent at $1000
#guard (maxCivilPenaltyCents ({transactions := [{bonaFideErrorShown := true, items := [{requestedCardholderWrite := true}]}, {items := [{requestedCardholderWrite := true}]}]} : Case) == 100000)

-- both violations bona fide error (P16 P17): violations still counted, no penalty assessed
#guard (violationCount ({transactions := [{bonaFideErrorShown := true, items := [{requestedCardholderWrite := true}]}, {bonaFideErrorShown := true, usedFormWithPreprintedSpaces := true}]} : Case) == 2 && maxCivilPenaltyCents ({transactions := [{bonaFideErrorShown := true, items := [{requestedCardholderWrite := true}]}, {bonaFideErrorShown := true, usedFormWithPreprintedSpaces := true}]} : Case) == 0)

-- clean transaction then violation (P16): first is excused by P10, so the second is the first violation
#guard (maxCivilPenaltyCents ({transactions := [{items := [{requestedCardholderWrite := true, contractuallyRequired := true}]}, {items := [{requestedCardholderWrite := true}]}]} : Case) == 25000)

-- bona fide flag on clean transaction (P16 P17): only the middle transaction violates; it is the first violation
#guard (maxCivilPenaltyCents ({transactions := [{bonaFideErrorShown := true}, {items := [{requestedAndMerchantRecorded := true}]}, {cashAdvance := true, items := [{requestedCardholderWrite := true}]}]} : Case) == 25000)

end CaliforniaLaw.CIV.S1747_08
