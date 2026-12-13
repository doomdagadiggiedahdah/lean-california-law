/-!
# Labor Code § 351

Status: **passed**

## The law

Stats. 2025, Ch. 93, Sec. 1 (SB 648, 2025-26 session). In force from 2026-01-01.

**P01** (a) No employer or agent shall collect, take, or receive any gratuity or a part thereof that is paid, given to, or left for an employee by a patron, or deduct any amount from wages due an employee on account of a gratuity, or require an employee to credit the amount, or any part thereof, of a gratuity against and as a part of the wages due the employee from the employer.

**P02** Every gratuity is hereby declared to be the sole property of the employee or employees to whom it was paid, given, or left for.

**P03** An employer that permits patrons to pay gratuities by credit card shall pay the employees the full amount of the gratuity that the patron indicated on the credit card slip, without any deductions for any credit card payment
processing fees or costs that may be charged to the employer by the credit card company.

**P04** Payment of gratuities made by patrons using credit cards shall be made to the employees not later than the next regular payday following the date the patron authorized the credit card payment.

**P05** (b) The Labor Commissioner may investigate and issue a citation or file a civil action for gratuities taken or withheld in violation of this section.

**P06** If a citation is issued, the procedures for issuing, contesting, and enforcing judgments for citations and civil penalties issued by the Labor Commissioner shall be the same as those set out in Section 1197.1, as appropriate.
-/

/-!
## Choices made where the text is open

- Whether feeDeductedCents on a non-credit-card gratuity is a violation (it would be keeping part of the gratuity, but the input makes little sense).
-/

/-!
## Points a checker marked as unclear or missing

- How a tip is split among several employees (P02, 'employee or employees') is not modelled.
- The Labor Commissioner's enforcement procedures (P05-P06) are not modelled.
-/

namespace CaliforniaLaw.LAB.S351

/-- One gratuity left by a patron for an employee (Lab. Code 351). Money in cents. -/
structure Case where
  /-- The gratuity was paid by credit card (P03, P04). -/
  paidByCreditCard : Bool := false
  /-- Full amount of the gratuity paid, given or left by the patron (for a credit card, the amount the patron indicated on the credit card slip), in cents (P01, P03). -/
  gratuityCents : Nat := 0
  /-- Part of the gratuity, in cents, that the employer or its agent collected, took or received for itself (P01). -/
  employerKeptCents : Nat := 0
  /-- Amount, in cents, deducted from wages due the employee on account of the gratuity (P01). -/
  wageDeductionCents : Nat := 0
  /-- The employer required the employee to credit the gratuity, or part of it, against the wages due (P01). -/
  creditedAgainstWages : Bool := false
  /-- Credit card processing fees or costs, in cents, that the credit card company charged the employer on this gratuity (P03). -/
  processingFeeCents : Nat := 0
  /-- Amount, in cents, the employer subtracted from the employee's gratuity to cover those processing fees (P03). -/
  feeDeductedCents : Nat := 0
  /-- For a credit card gratuity, the employee was paid not later than the next regular payday following the date the patron authorized the payment (P04). -/
  paidByNextRegularPayday : Bool := true
  deriving DecidableEq, Repr

/-- The amount in cents the employee must receive of this gratuity: the full amount (for a credit card, the full amount on the slip, with no deduction for processing fees) (P02, P03). Does NOT cover timing or penalties. -/
/-
"Every gratuity is hereby declared to be the sole property of the employee or employees to whom it
was paid, given, or left for." and "shall pay the employees the full amount of the gratuity that the
patron indicated on the credit card slip, without any deductions for any credit card payment
processing fees or costs".
-/
def employeeMustReceiveCents (c : Case) : Nat :=
  c.gratuityCents

/-- True if the employer or agent violated the section: it kept part of the gratuity, deducted from wages on account of it, required crediting it against wages, or (credit card) deducted processing fees or paid after the next regular payday (P01, P03, P04). Does NOT cover the Labor Commissioner's procedures or penalty amounts (P05, P06). -/
/-
"No employer or agent shall collect, take, or receive any gratuity or a part thereof ..., or deduct
any amount from wages due an employee on account of a gratuity, or require an employee to credit the
amount, or any part thereof, of a gratuity against and as a part of the wages due the employee"
Credit card: "without any deductions for any credit card payment processing fees" and "Payment ...
shall be made to the employees not later than the next regular payday".
-/
def employerViolated (c : Case) : Bool :=
  decide (0 < c.employerKeptCents) || decide (0 < c.wageDeductionCents) ||
  c.creditedAgainstWages ||
  (c.paidByCreditCard && (decide (0 < c.feeDeductedCents) || !c.paidByNextRegularPayday))

#guard employerViolated {} = false
#guard employerViolated { employerKeptCents := 1 } = true
#guard employerViolated { employerKeptCents := 0, gratuityCents := 500 } = false
#guard employerViolated { wageDeductionCents := 1 } = true
#guard employerViolated { creditedAgainstWages := true } = true
#guard employerViolated { paidByCreditCard := true, feeDeductedCents := 1 } = true
#guard employerViolated { paidByCreditCard := true, feeDeductedCents := 0, processingFeeCents := 30 } = false
#guard employerViolated { paidByCreditCard := false, feeDeductedCents := 30 } = false
#guard employerViolated { paidByCreditCard := true, paidByNextRegularPayday := false } = true
#guard employerViolated { paidByCreditCard := false, paidByNextRegularPayday := false } = false
#guard employerViolated { paidByCreditCard := true, paidByNextRegularPayday := true } = false
#guard employeeMustReceiveCents { gratuityCents := 500 } = 500
#guard employeeMustReceiveCents { paidByCreditCard := true, gratuityCents := 1000, processingFeeCents := 30 } = 1000
#guard employeeMustReceiveCents {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cash full amount (P02): sole property of employee
#guard (employeeMustReceiveCents {gratuityCents := 1000} == 1000)

-- card full amount despite fee (P03): no fee deduction
#guard (employeeMustReceiveCents {paidByCreditCard := true, gratuityCents := 1000, processingFeeCents := 30} == 1000)

-- card fee deducted still full owed (P03): full slip amount
#guard (employeeMustReceiveCents {paidByCreditCard := true, gratuityCents := 2500, processingFeeCents := 75, feeDeductedCents := 75} == 2500)

-- employer kept part still full owed (P01 P02): sole property
#guard (employeeMustReceiveCents {gratuityCents := 1000, employerKeptCents := 200} == 1000)

-- zero gratuity (P02): nothing
#guard (employeeMustReceiveCents {} == 0)

-- clean cash (P01): no violation
#guard (employerViolated {gratuityCents := 1000} == false)

-- employer kept 1 cent (P01): any part
#guard (employerViolated {gratuityCents := 1000, employerKeptCents := 1} == true)

-- wage deduction (P01): deduct on account of gratuity
#guard (employerViolated {gratuityCents := 1000, wageDeductionCents := 1} == true)

-- credited against wages (P01): tip credit barred
#guard (employerViolated {gratuityCents := 1000, creditedAgainstWages := true} == true)

-- card fee deducted (P03): no fee deductions
#guard (employerViolated {paidByCreditCard := true, gratuityCents := 1000, processingFeeCents := 30, feeDeductedCents := 30} == true)

-- card fee charged but absorbed (P03): employer bears fee
#guard (employerViolated {paidByCreditCard := true, gratuityCents := 1000, processingFeeCents := 30, feeDeductedCents := 0} == false)

-- card paid late (P04): after next payday
#guard (employerViolated {paidByCreditCard := true, gratuityCents := 1000, paidByNextRegularPayday := false} == true)

-- card paid on time (P04): timely
#guard (employerViolated {paidByCreditCard := true, gratuityCents := 1000, paidByNextRegularPayday := true} == false)

-- cash timing flag irrelevant (P04): P04 only for card tips
#guard (employerViolated {paidByCreditCard := false, gratuityCents := 1000, paidByNextRegularPayday := false} == false)

end CaliforniaLaw.LAB.S351
