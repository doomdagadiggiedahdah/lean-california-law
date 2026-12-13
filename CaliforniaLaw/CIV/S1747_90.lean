/-!
# Civil Code § 1747.90

Status: **passed**

## The law

Stats. 1982, Ch. 545, Sec. 11. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** (a) (1) Subject to the limitation contained in subdivision (b), a card issuer who has issued a credit card to a cardholder pursuant to an open-end consumer credit plan shall be subject to all claims and defenses, other than tort claims, arising out of any transaction in which the credit card is used as a method of payment or extension of credit if the following conditions are met:

**P02** (A) The cardholder has made a good faith attempt to obtain satisfactory resolution of a disagreement or problem relative to the transaction from the person honoring
the credit card.

**P03** (B) The amount of the initial transaction exceeds fifty dollars ($50).

**P04** (C) The place where the initial transaction occurred was in California, or, if not within California, then within 100 miles from the cardholder’s current designated address in California.

**P05** (2) The limitations set forth in subparagraphs (B) and (C) of paragraph (1) with respect to a cardholder’s right to assert claims and defenses against a card issuer shall not be applicable to any transaction in which the person honoring the credit card satisfies any of the following requirements:

**P06** (A) Is the same person as the card issuer.

**P07** (B) Is controlled by the card issuer.

**P08** (C) Is under direct or indirect common control with the card issuer.

**P09** (D) Is a franchised dealer in the card issuer’s products or services.

**P10** (E) Has obtained the order for such transaction through a mail solicitation made by or participated in by the card issuer in which the cardholder is solicited to enter into such transaction by using the credit card issued by the card issuer.

**P11** (b) The amount of claims or defenses asserted by the cardholder may not exceed the amount of credit outstanding with respect to such transaction at the time the cardholder first notifies the card issuer or the person honoring the credit card of such claim or defense.

**P12** For the purpose of determining the amount of credit outstanding, payments and credits to the cardholder’s account are
deemed to have been applied, in the order indicated, to the payment of the following:

**P13** (1) Late charges in the order of their entry to the account.

**P14** (2) Finance charges in order of their entry to the account.

**P15** (3) Debits to the account other than those set forth above, in the order in which each debit entry to the account was made.

**P16** (c) This section does not apply to the use of a check guarantee card or a debit card in connection with an overdraft credit plan, or to a check guarantee card used in connection with cash advance checks.
-/

/-!
## Choices made where the text is open

- "Exceeds fifty dollars" is read as strictly more than 5000 cents (exactly $50.00 does not qualify).
- The (a)(2) exceptions waive only the amount and place conditions (B) and (C); the good faith attempt condition (A) is still required even for related honorers. Please confirm.
- The five (a)(2) requirements are read as alternatives (any one is enough).
- The header gives no fact for the place of a related-honorer transaction or for the credit outstanding when the (b) cap is below the debit's own balance; the cap is taken as what remains unpaid on the debit(s) flagged isThisTransaction.
- If payments exceed late charges, finance charges and all earlier debits, the remainder is applied to the flagged debit(s) in order of entry; an overpayment gives 0.
- Card not issued under an open-end consumer credit plan: the function description omits this condition, though P01 is limited to such issuers; left out.
- More than one debit marked as this transaction, or the initial transaction amount differing from the debit amount: how to combine is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P04 'within 100 miles' is a boolean fact, so whether exactly 100 miles counts is left to whoever sets the fact.
- late and finance charges are given only as totals, not as individual entries. This is harmless because they are fully satisfied before any other debit, so their internal order cannot change the outstanding amount on the transaction.
-/

namespace CaliforniaLaw.CIV.S1747_90

/-- One debit entry on the cardholder's account, in order of entry (P15). -/
structure Debit where
  /-- Amount of the debit, in cents. -/
  amountCents : Nat := 0
  /-- True if this debit is the transaction on which the claim or defense is based. -/
  isThisTransaction : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a cardholder's claim or defense against a card issuer (CIV 1747.90). -/
structure Case where
  /-- P01: the card was issued to the cardholder under an open-end consumer credit plan. -/
  openEndConsumerCreditPlan : Bool := false
  /-- P16: the card use is a check guarantee card or a debit card with an overdraft credit plan, or a check guarantee card with cash advance checks. -/
  excludedCardUse : Bool := false
  /-- P01: the claim or defense is a tort claim. -/
  claimIsTort : Bool := false
  /-- P02: the cardholder made a good faith attempt to obtain satisfactory resolution from the person honoring the card. -/
  goodFaithAttemptToResolve : Bool := false
  /-- P03: amount of the initial transaction, in cents. -/
  initialTransactionCents : Nat := 0
  /-- P04: the initial transaction occurred in California. -/
  transactionInCalifornia : Bool := false
  /-- P04: the initial transaction occurred within 100 miles of the cardholder's current designated California address (matters only if not in California). -/
  transactionWithin100MilesOfCardholderAddress : Bool := false
  /-- P06: the person honoring the card is the same person as the issuer. -/
  honorerIsIssuer : Bool := false
  /-- P07: the person honoring the card is controlled by the issuer. -/
  honorerControlledByIssuer : Bool := false
  /-- P08: the person honoring the card is under direct or indirect common control with the issuer. -/
  honorerUnderCommonControl : Bool := false
  /-- P09: the person honoring the card is a franchised dealer in the issuer's products or services. -/
  honorerIsFranchisedDealer : Bool := false
  /-- P10: the honorer obtained the order through a mail solicitation made or participated in by the issuer, soliciting use of the issuer's card. -/
  orderFromIssuerMailSolicitation : Bool := false
  /-- P13: total late charges on the account, in cents, as of when the cardholder first notified the issuer or honorer of the claim or defense. -/
  lateChargesCents : Nat := 0
  /-- P14: total finance charges on the account, in cents, as of that same time. -/
  financeChargesCents : Nat := 0
  /-- P12: total payments and credits to the account, in cents, as of that same time. -/
  paymentsAndCreditsCents : Nat := 0
  /-- P15: the other debits to the account, in order of entry, as of that same time. -/
  debits : List Debit := []
  deriving DecidableEq, Repr

/- (a)(2): "shall not be applicable to any transaction in which the person honoring the
credit card satisfies any of the following requirements: (A) Is the same person as the card
issuer. (B) Is controlled by the card issuer. (C) ... common control ... (D) Is a franchised
dealer ... (E) Has obtained the order ... through a mail solicitation".
Read: the five are alternatives ("any of"). -/
def isRelatedHonorer (c : Case) : Bool :=
  c.honorerIsIssuer || c.honorerControlledByIssuer || c.honorerUnderCommonControl ||
    c.honorerIsFranchisedDealer || c.orderFromIssuerMailSolicitation

/- (a)(1)(C): "The place where the initial transaction occurred was in California, or, if not
within California, then within 100 miles from the cardholder's current designated address". -/
def distanceOk (c : Case) : Bool :=
  c.transactionInCalifornia || c.transactionWithin100MilesOfCardholderAddress

/- (b)/P12-P15: payments are applied to late charges, finance charges, then other debits in
order of entry. Returns the unpaid part of the flagged debits, given `rem` left to apply. -/
def applyDebits : List Debit → Nat → Nat
  | [], _ => 0
  | d :: ds, rem =>
    (if d.isThisTransaction then d.amountCents - rem else 0) + applyDebits ds (rem - d.amountCents)

/-- 1 if the issuer is subject to the cardholder's claim or defense (card not excluded under (c), not a tort claim, good faith attempt made, and either the honorer is a related one under (a)(2) or the amount exceeds 5000 cents and the place is in California or within 100 miles of the cardholder's California address); else 0. The (b) cap on the amount is NOT applied here. -/
/- (a)(1): "a card issuer who has issued a credit card ... pursuant to an open-end consumer
credit plan shall be subject to all claims and defenses, other than tort claims ... if ...
(A) good faith attempt ... (B) The amount of the initial transaction exceeds fifty dollars
... (C) place ...". (a)(2): (B) and (C) do not apply for related honorers; (A) still does.
(c): "does not apply to the use of a check guarantee card or a debit card ...".
Plainest reading: "exceeds" is strictly greater than 5000 cents. -/
def issuerSubjectToClaim (c : Case) : Nat :=
  if c.openEndConsumerCreditPlan && !c.excludedCardUse && !c.claimIsTort &&
      c.goodFaithAttemptToResolve &&
      (isRelatedHonorer c || (decide (c.initialTransactionCents > 5000) && distanceOk c))
  then 1 else 0

/-- The most, in cents, the cardholder may assert (P11): 0 if issuerSubjectToClaim is 0; otherwise the credit outstanding on this transaction, found by applying payments and credits first to late charges, then finance charges, then to the other debits in order of entry; the amount is what remains of the debit(s) with isThisTransaction after that. Does NOT say how much the claim is actually worth. -/
/- (b): "The amount of claims or defenses asserted by the cardholder may not exceed the amount
of credit outstanding with respect to such transaction ...". Payments and credits "are deemed
to have been applied, in the order indicated, to ... (1) Late charges ... (2) Finance charges
... (3) Debits to the account other than those set forth above, in the order in which each
debit entry ... was made." -/
def maxClaimCents (c : Case) : Nat :=
  if issuerSubjectToClaim c == 0 then 0
  else applyDebits c.debits (c.paymentsAndCreditsCents - c.lateChargesCents - c.financeChargesCents)

def testBase : Case :=
  { openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true,
    initialTransactionCents := 5001, transactionInCalifornia := true }

#guard issuerSubjectToClaim testBase == 1
#guard issuerSubjectToClaim { testBase with initialTransactionCents := 5000 } == 0
#guard issuerSubjectToClaim { testBase with initialTransactionCents := 5001, transactionInCalifornia := false } == 0
#guard issuerSubjectToClaim { testBase with transactionInCalifornia := false, transactionWithin100MilesOfCardholderAddress := true } == 1
#guard issuerSubjectToClaim { testBase with initialTransactionCents := 100, transactionInCalifornia := false, honorerIsIssuer := true } == 1
#guard issuerSubjectToClaim { testBase with initialTransactionCents := 100, honorerIsFranchisedDealer := true, goodFaithAttemptToResolve := false } == 0
#guard issuerSubjectToClaim { testBase with claimIsTort := true } == 0
#guard issuerSubjectToClaim { testBase with excludedCardUse := true } == 0
#guard maxClaimCents { testBase with lateChargesCents := 1000, financeChargesCents := 500, paymentsAndCreditsCents := 2000, debits := [{ amountCents := 10000, isThisTransaction := true }] } == 9500
#guard maxClaimCents { testBase with paymentsAndCreditsCents := 20000, debits := [{ amountCents := 10000, isThisTransaction := true }] } == 0
#guard maxClaimCents { testBase with paymentsAndCreditsCents := 4000, debits := [{ amountCents := 3000 }, { amountCents := 10000, isThisTransaction := true }] } == 9000
#guard maxClaimCents { testBase with claimIsTort := true, debits := [{ amountCents := 10000, isThisTransaction := true }] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 5001 cents in California, good faith (P01 P02 P03 P04): all three conditions met; 5001 exceeds 5000
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 5001, transactionInCalifornia := true} == 1)

-- exactly 5000 cents (P03): must exceed $50; $50 does not
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 5000, transactionInCalifornia := true} == 0)

-- 4999 cents (P03): under $50
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 4999, transactionInCalifornia := true} == 0)

-- outside CA within 100 miles (P04): not in California but within 100 miles of the designated address
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 5001, transactionWithin100MilesOfCardholderAddress := true} == 1)

-- outside CA and beyond 100 miles (P04): place condition fails
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 5001} == 0)

-- honorer is issuer, small and far (P05 P06): amount and place limits do not apply when honorer is the issuer
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 5000, honorerIsIssuer := true} == 1)

-- honorer controlled by issuer (P05 P07): (B) and (C) waived
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 100, honorerControlledByIssuer := true} == 1)

-- honorer under common control (P05 P08): (B) and (C) waived
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 100, honorerUnderCommonControl := true} == 1)

-- franchised dealer (P05 P09): (B) and (C) waived
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 100, honorerIsFranchisedDealer := true} == 1)

-- issuer mail solicitation (P05 P10): (B) and (C) waived
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 100, orderFromIssuerMailSolicitation := true} == 1)

-- related honorer but no good faith attempt (P02 P05 P06): (a)(2) waives only (B) and (C), not the good faith attempt (A)
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, initialTransactionCents := 5001, transactionInCalifornia := true, honorerIsIssuer := true} == 0)

-- tort claim (P01): tort claims excluded
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, claimIsTort := true, goodFaithAttemptToResolve := true, initialTransactionCents := 5001, transactionInCalifornia := true} == 0)

-- check guarantee / debit card excluded (P16): section does not apply
#guard (issuerSubjectToClaim {openEndConsumerCreditPlan := true, excludedCardUse := true, goodFaithAttemptToResolve := true, initialTransactionCents := 5001, transactionInCalifornia := true} == 0)

-- payments only cover late and finance charges (P11 P12 P13 P14 P15): 3000 paid goes to late 1000 then finance 2000; transaction untouched
#guard (maxClaimCents {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 10000, transactionInCalifornia := true, lateChargesCents := 1000, financeChargesCents := 2000, paymentsAndCreditsCents := 3000, debits := [{amountCents := 3000}, {amountCents := 10000, isThisTransaction := true}]} == 10000)

-- payments spill into earlier debit (P11 P12 P15): 5000-1000-2000=2000 goes to the earlier 3000 debit; transaction untouched
#guard (maxClaimCents {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 10000, transactionInCalifornia := true, lateChargesCents := 1000, financeChargesCents := 2000, paymentsAndCreditsCents := 5000, debits := [{amountCents := 3000}, {amountCents := 10000, isThisTransaction := true}]} == 10000)

-- payments reach transaction (P11 P12 P15): 8000-1000-2000-3000=2000 applied to transaction; 10000-2000=8000 outstanding
#guard (maxClaimCents {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 10000, transactionInCalifornia := true, lateChargesCents := 1000, financeChargesCents := 2000, paymentsAndCreditsCents := 8000, debits := [{amountCents := 3000}, {amountCents := 10000, isThisTransaction := true}]} == 8000)

-- one cent outstanding (P11 P15): 15999-6000=9999 applied; 1 left
#guard (maxClaimCents {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 10000, transactionInCalifornia := true, lateChargesCents := 1000, financeChargesCents := 2000, paymentsAndCreditsCents := 15999, debits := [{amountCents := 3000}, {amountCents := 10000, isThisTransaction := true}]} == 1)

-- fully paid (P11 P15): 16000 covers all 16000 of debits
#guard (maxClaimCents {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 10000, transactionInCalifornia := true, lateChargesCents := 1000, financeChargesCents := 2000, paymentsAndCreditsCents := 16000, debits := [{amountCents := 3000}, {amountCents := 10000, isThisTransaction := true}]} == 0)

-- overpaid (P11 P15): nothing outstanding
#guard (maxClaimCents {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 10000, transactionInCalifornia := true, lateChargesCents := 1000, financeChargesCents := 2000, paymentsAndCreditsCents := 20000, debits := [{amountCents := 3000}, {amountCents := 10000, isThisTransaction := true}]} == 0)

-- transaction entered first (P15): 8000-3000=5000 goes to the earlier-entered transaction; 5000 left
#guard (maxClaimCents {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 10000, transactionInCalifornia := true, lateChargesCents := 1000, financeChargesCents := 2000, paymentsAndCreditsCents := 8000, debits := [{amountCents := 10000, isThisTransaction := true}, {amountCents := 3000}]} == 5000)

-- no payments (P11): whole transaction outstanding
#guard (maxClaimCents {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 10000, transactionInCalifornia := true, debits := [{amountCents := 10000, isThisTransaction := true}]} == 10000)

-- cap is 0 when not subject (P03 P11): $50 does not exceed $50, issuer not subject
#guard (maxClaimCents {openEndConsumerCreditPlan := true, goodFaithAttemptToResolve := true, initialTransactionCents := 5000, transactionInCalifornia := true, debits := [{amountCents := 5000, isThisTransaction := true}]} == 0)

end CaliforniaLaw.CIV.S1747_90
