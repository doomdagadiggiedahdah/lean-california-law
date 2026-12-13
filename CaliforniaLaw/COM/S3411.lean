/-!
# Commercial Code § 3411

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 6 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) In this section, “obligated bank” means the acceptor of a certified check or the issuer of a cashier’s check or teller’s check bought from the issuer.

**P02** (b) If the obligated bank wrongfully (1) refuses to pay a cashier’s check or certified check, (2) stops payment of a teller’s check, or (3) refuses to pay a dishonored teller’s check, the person asserting the right to enforce the check is entitled to compensation for expenses and loss of interest resulting from the nonpayment
and may recover consequential damages if the obligated bank refuses to pay after receiving notice of particular circumstances giving rise to the damages.

**P03** (c) Expenses or consequential damages under subdivision (b) are not recoverable if the refusal of the obligated bank to pay occurs because (1) the bank suspends payments, (2) the obligated bank asserts a claim or defense of the bank that it has reasonable grounds to believe is available against the person entitled to enforce the instrument, (3) the obligated bank has a reasonable doubt whether the person demanding payment is the person entitled to enforce the instrument, or (4) payment is prohibited by law.
-/

/-!
## Choices made where the text is open

- P03 says "Expenses or consequential damages ... are not recoverable" and does not name loss of interest. I read it literally: the four excuses remove expenses and consequential damages but lost interest is still owed. If the bar should also remove lost interest, say so.
- P02 "wrongfully" is taken as the single wrongful fact in the header; what makes a refusal wrongful is not decided here.
- A refusal of a teller's check that is not "dishonored" is not covered by (b), so it gives no recovery.
- A bank stopping payment of a cashier's or certified check (conduct stoppedPayment on those kinds) may or may not be a "refusal to pay" under (b)(1).
- A teller's check where the bank simply refused to pay (refusedToPay, not a dishonored check) is not clearly within (b).
- Whether the (c) reasons and the notice condition for consequential damages apply to a teller's check stop payment, which is not literally a "refusal to pay".
-/

/-!
## Points a checker marked as unclear or missing

- stopping payment of a cashier's or certified check is not listed in (b). The code gives 0, which is consistent with the text.
- for a teller's check, the code treats a plain refusedToPay as not qualifying; only stoppedPayment or refusedDishonored qualify. Refusing to pay is arguably itself a dishonor. The code follows the literal clause (3).
- the code counts refusing to pay a dishonored cashier's or certified check under clause (1). That is a fair reading.
- P01 says a teller's check must be 'bought from the issuer'. This is assumed inside CheckKind.teller and cannot be varied.
-/

namespace CaliforniaLaw.COM.S3411

/-- Kind of check (P01). -/
inductive CheckKind where
  /-- Certified check; the obligated bank is its acceptor. -/
  | certified
  /-- Cashier's check; the obligated bank is its issuer. -/
  | cashiers
  /-- Teller's check bought from the issuer; the obligated bank is the issuer. -/
  | teller
  /-- Any other instrument. -/
  | other
  deriving DecidableEq, Repr

/-- What the obligated bank did (P02). -/
inductive Conduct where
  /-- Refused to pay the check. -/
  | refusedToPay
  /-- Stopped payment of the check. -/
  | stoppedPayment
  /-- Refused to pay a dishonored check. -/
  | refusedDishonored
  /-- Did none of these. -/
  | none
  deriving DecidableEq, Repr

/-- Facts about a claim against an obligated bank (Commercial Code 3411). -/
structure Case where
  /-- Kind of check (P01). -/
  kind : CheckKind := .other
  /-- What the obligated bank did (P02). Refusing to pay counts for cashier's and certified checks; stopping payment or refusing a dishonored check counts for teller's checks. -/
  conduct : Conduct := .none
  /-- The bank's conduct was wrongful (P02). -/
  wrongful : Bool := false
  /-- The bank received notice of the particular circumstances giving rise to consequential damages before refusing to pay (P02). -/
  noticeOfCircumstances : Bool := false
  /-- The bank refused because it suspended payments (P03). -/
  bankSuspendedPayments : Bool := false
  /-- The bank refused because it asserted a claim or defense it has reasonable grounds to believe is available against the person entitled to enforce (P03). -/
  bankAssertedReasonableClaimOrDefense : Bool := false
  /-- The bank refused because it had reasonable doubt that the person demanding payment is entitled to enforce the instrument (P03). -/
  reasonableDoubtAboutClaimant : Bool := false
  /-- The bank refused because payment is prohibited by law (P03). -/
  paymentProhibitedByLaw : Bool := false
  /-- Expenses resulting from the nonpayment, in cents (P02). -/
  expensesCents : Nat := 0
  /-- Loss of interest resulting from the nonpayment, in cents (P02). -/
  lostInterestCents : Nat := 0
  /-- Consequential damages caused by the nonpayment, in cents (P02). -/
  consequentialDamagesCents : Nat := 0
  deriving DecidableEq, Repr

-- P01 "obligated bank means the acceptor of a certified check or the issuer of a cashier's check or teller's check
-- bought from the issuer."
-- P02 "(1) refuses to pay a cashier's check or certified check, (2) stops payment of a teller's check, or
-- (3) refuses to pay a dishonored teller's check"
def conductQualifies (c : Case) : Bool :=
  match c.kind, c.conduct with
  | CheckKind.cashiers, Conduct.refusedToPay => true
  | CheckKind.certified, Conduct.refusedToPay => true
  -- refusing to pay a dishonored cashier's or certified check is still a refusal to pay it (clause 1)
  | CheckKind.cashiers, Conduct.refusedDishonored => true
  | CheckKind.certified, Conduct.refusedDishonored => true
  | CheckKind.teller, Conduct.stoppedPayment => true
  | CheckKind.teller, Conduct.refusedDishonored => true
  | _, _ => false

-- P03 "(c) Expenses or consequential damages under subdivision (b) are not recoverable if the refusal ... occurs
-- because (1) the bank suspends payments, (2) ... reasonable grounds to believe [claim or defense] is available...,
-- (3) ... reasonable doubt whether the person demanding payment is the person entitled to enforce..., or
-- (4) payment is prohibited by law."
def excusedExpenses (c : Case) : Bool :=
  c.bankSuspendedPayments || c.bankAssertedReasonableClaimOrDefense
    || c.reasonableDoubtAboutClaimant || c.paymentProhibitedByLaw

-- P02 "the person asserting the right to enforce the check is entitled to compensation for expenses and loss of
-- interest resulting from the nonpayment"
-- Literal reading (see the open points above): P03 removes "expenses" (and consequential damages) only; loss of interest is
-- not named in (c), so it is still owed.
def expensesAndInterestOwedCents (c : Case) : Nat :=
  if conductQualifies c && c.wrongful then
    (if excusedExpenses c then 0 else c.expensesCents) + c.lostInterestCents
  else 0

-- P02 "and may recover consequential damages if the obligated bank refuses to pay after receiving notice of
-- particular circumstances giving rise to the damages." Not recoverable under P03 reasons.
def consequentialOwedCents (c : Case) : Nat :=
  if conductQualifies c && c.wrongful && c.noticeOfCircumstances && !excusedExpenses c
  then c.consequentialDamagesCents else 0

def base : Case :=
  { kind := .cashiers, conduct := .refusedToPay, wrongful := true, noticeOfCircumstances := true,
    expensesCents := 100, lostInterestCents := 20, consequentialDamagesCents := 5000 }

#guard expensesAndInterestOwedCents base == 120
#guard consequentialOwedCents base == 5000
#guard consequentialOwedCents { base with noticeOfCircumstances := false } == 0
#guard expensesAndInterestOwedCents { base with noticeOfCircumstances := false } == 120
#guard expensesAndInterestOwedCents { base with wrongful := false } == 0
#guard consequentialOwedCents { base with wrongful := false } == 0
#guard expensesAndInterestOwedCents { base with kind := .certified } == 120
#guard expensesAndInterestOwedCents { base with kind := .teller } == 0
#guard expensesAndInterestOwedCents { base with kind := .teller, conduct := .stoppedPayment } == 120
#guard expensesAndInterestOwedCents { base with kind := .teller, conduct := .refusedDishonored } == 120
#guard expensesAndInterestOwedCents { base with kind := .cashiers, conduct := .stoppedPayment } == 0
#guard expensesAndInterestOwedCents { base with kind := .other } == 0
#guard expensesAndInterestOwedCents { base with kind := .cashiers, conduct := .refusedDishonored } == 120
#guard expensesAndInterestOwedCents { base with kind := .certified, conduct := .refusedDishonored } == 120
#guard expensesAndInterestOwedCents { base with bankSuspendedPayments := true } == 20
#guard consequentialOwedCents { base with bankSuspendedPayments := true } == 0
#guard consequentialOwedCents { base with bankAssertedReasonableClaimOrDefense := true } == 0
#guard consequentialOwedCents { base with reasonableDoubtAboutClaimant := true } == 0
#guard consequentialOwedCents { base with paymentProhibitedByLaw := true } == 0
#guard expensesAndInterestOwedCents { base with conduct := .none } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cashier's check wrongful refusal (P01 P02): expenses plus loss of interest
#guard (expensesAndInterestOwedCents {kind := CheckKind.cashiers, conduct := Conduct.refusedToPay, wrongful := true, expensesCents := 5000, lostInterestCents := 1200} == 6200)

-- certified check wrongful refusal (P01 P02): expenses plus loss of interest
#guard (expensesAndInterestOwedCents {kind := CheckKind.certified, conduct := Conduct.refusedToPay, wrongful := true, expensesCents := 5000, lostInterestCents := 1200} == 6200)

-- certified, no notice, no consequential (P02): consequential needs notice before refusal
#guard (consequentialOwedCents {kind := CheckKind.certified, conduct := Conduct.refusedToPay, wrongful := true, noticeOfCircumstances := false, consequentialDamagesCents := 30000} == 0)

-- certified, notice, consequential (P02): refused after notice
#guard (consequentialOwedCents {kind := CheckKind.certified, conduct := Conduct.refusedToPay, wrongful := true, noticeOfCircumstances := true, consequentialDamagesCents := 30000} == 30000)

-- not wrongful (P02): only wrongful refusal
#guard (expensesAndInterestOwedCents {kind := CheckKind.cashiers, conduct := Conduct.refusedToPay, wrongful := false, expensesCents := 5000, lostInterestCents := 1200} == 0)

-- not wrongful, consequential (P02): only wrongful refusal
#guard (consequentialOwedCents {kind := CheckKind.cashiers, conduct := Conduct.refusedToPay, wrongful := false, noticeOfCircumstances := true, consequentialDamagesCents := 30000} == 0)

-- teller's check stop payment (P01 P02): (b)(2)
#guard (expensesAndInterestOwedCents {kind := CheckKind.teller, conduct := Conduct.stoppedPayment, wrongful := true, expensesCents := 5000, lostInterestCents := 1200} == 6200)

-- teller's dishonored, notice (P01 P02): (b)(3) refusal after notice
#guard (consequentialOwedCents {kind := CheckKind.teller, conduct := Conduct.refusedDishonored, wrongful := true, noticeOfCircumstances := true, consequentialDamagesCents := 30000} == 30000)

-- other instrument (P01 P02): no obligated bank
#guard (expensesAndInterestOwedCents {kind := CheckKind.other, conduct := Conduct.refusedToPay, wrongful := true, expensesCents := 5000, lostInterestCents := 1200} == 0)

-- no conduct (P02): no refusal or stop
#guard (expensesAndInterestOwedCents {kind := CheckKind.cashiers, conduct := Conduct.none, wrongful := true, expensesCents := 5000, lostInterestCents := 1200} == 0)

-- bank suspended payments: interest only (P02 P03): expenses not recoverable; loss of interest is not barred by (c)
#guard (expensesAndInterestOwedCents {kind := CheckKind.cashiers, conduct := Conduct.refusedToPay, wrongful := true, bankSuspendedPayments := true, expensesCents := 5000, lostInterestCents := 1200} == 1200)

-- bank suspended payments: no consequential (P02 P03): (c)(1)
#guard (consequentialOwedCents {kind := CheckKind.cashiers, conduct := Conduct.refusedToPay, wrongful := true, noticeOfCircumstances := true, bankSuspendedPayments := true, consequentialDamagesCents := 30000} == 0)

-- reasonable claim or defense (P02 P03): (c)(2) bars expenses only
#guard (expensesAndInterestOwedCents {kind := CheckKind.certified, conduct := Conduct.refusedToPay, wrongful := true, bankAssertedReasonableClaimOrDefense := true, expensesCents := 5000, lostInterestCents := 1200} == 1200)

-- reasonable doubt about claimant (P02 P03): (c)(3)
#guard (consequentialOwedCents {kind := CheckKind.certified, conduct := Conduct.refusedToPay, wrongful := true, noticeOfCircumstances := true, reasonableDoubtAboutClaimant := true, consequentialDamagesCents := 30000} == 0)

-- payment prohibited by law (P02 P03): (c)(4)
#guard (consequentialOwedCents {kind := CheckKind.cashiers, conduct := Conduct.refusedToPay, wrongful := true, noticeOfCircumstances := true, paymentProhibitedByLaw := true, consequentialDamagesCents := 30000} == 0)

-- prohibited by law, interest still owed (P02 P03): (c) mentions expenses and consequential damages only
#guard (expensesAndInterestOwedCents {kind := CheckKind.cashiers, conduct := Conduct.refusedToPay, wrongful := true, paymentProhibitedByLaw := true, expensesCents := 5000, lostInterestCents := 1200} == 1200)

-- audit 1 case 0 (whole section): A bank that wrongfully refuses to pay a dishonored cashier's check has still refused to pay a cashier's check, so clause (1) applies; the word 'dishonored' in clause (3) does not take that conduct out of clause (1). No P03 reason is present, so it owes expenses plus interest: 100 + 50 = 150.
#guard (expensesAndInterestOwedCents { kind := .cashiers, conduct := .refusedDishonored, wrongful := true, expensesCents := 100, lostInterestCents := 50 } == 150)

-- audit 1 case 1 (whole section): Wrongfully refusing to pay a dishonored certified check is still a refusal to pay a certified check under clause (1). No P03 reason applies, so it owes 100 + 50 = 150.
#guard (expensesAndInterestOwedCents { kind := .certified, conduct := .refusedDishonored, wrongful := true, expensesCents := 100, lostInterestCents := 50 } == 150)

end CaliforniaLaw.COM.S3411
