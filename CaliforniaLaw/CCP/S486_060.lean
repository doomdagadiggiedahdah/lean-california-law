/-!
# Code of Civil Procedure § 486.060

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 43. In force from 1983-07-01.

**P01** (a) Notwithstanding any terms of the temporary protective order, the defendant may issue any number of checks against any of the defendant’s accounts in a financial institution in this state to the extent permitted by this section.

**P02** (b) The defendant may issue any number of checks in any amount for the following purposes:

**P03** (1) Payment of any payroll expense (including fringe benefits and taxes and premiums for workers’ compensation and unemployment insurance) falling due in the ordinary course of
business prior to the levy of a writ of attachment.

**P04** (2) Payment for goods thereafter delivered to the defendant C.O.D. for use in the defendant’s trade, business, or profession.

**P05** (3) Payment of taxes if payment is necessary to avoid penalties which will accrue if there is any further delay in payment.

**P06** (4) Payment of reasonable legal fees and reasonable costs and expenses required for the representation of the defendant in the action.

**P07** (c) In addition to the checks permitted to be issued by subdivision (b), the defendant may issue any number of checks for any purpose so long as the total amount of the checks does not exceed the greater of the following:

**P08** (1) The amount by which the total
amount on deposit exceeds the sum of the amount sought to be secured by the attachment and the amounts permitted to be paid pursuant to subdivision (b).

**P09** (2) One thousand dollars ($1,000).
-/

/-!
## Choices made where the text is open

- "Total amount on deposit" is read as in-state accounts only, per the header; confirm that accounts outside the state are excluded from the sum.
- P03 payroll "falling due ... prior to the levy": all three payroll facts (payroll expense, ordinary course, before levy) are required together.
- P04 "thereafter delivered": read as delivered after the temporary protective order, as in the header.
- P08 uses the intended (b) checks from the input list as "amounts permitted to be paid"; whether actual or intended checks should count is for a person to decide.
- The cap in (c) covers only the (c) checks; whether (c) checks already issued reduce later room is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P08 'total amount on deposit' counts only accounts in this state. That is a fair reading given P01's scope.
- '(b) amounts' are taken as the (b) checks the defendant intends to issue, not as some other measure of permitted (b) payments.
-/

namespace CaliforniaLaw.CCP.S486_060

/-- Purpose of a check under subdivision (b) (P02-P06). -/
inductive Purpose where
  /-- Payroll expense (P03). -/
  | payroll
  /-- Payment for goods delivered C.O.D. (P04). -/
  | codGoods
  /-- Payment of taxes (P05). -/
  | taxes
  /-- Legal fees, costs and expenses (P06). -/
  | legalFees
  /-- Any other purpose. -/
  | other
  deriving DecidableEq, Repr

/-- One intended check. Each condition is a separate fact; only those for the check's purpose matter. -/
structure Payment where
  /-- Purpose of the check. -/
  purpose : Purpose := Purpose.other
  /-- Amount of the check in cents. -/
  amountCents : Nat := 0
  /-- P03 (payroll): the expense is a payroll expense, including fringe benefits and taxes and premiums for workers' compensation and unemployment insurance. -/
  isPayrollExpense : Bool := false
  /-- P03 (payroll): the expense fell due in the ordinary course of business. -/
  fellDueInOrdinaryCourse : Bool := false
  /-- P03 (payroll): the expense fell due before the levy of a writ of attachment. -/
  fellDueBeforeLevy : Bool := false
  /-- P04 (C.O.D.): the goods were delivered to the defendant after the temporary protective order, and paid for C.O.D. -/
  deliveredCODAfterOrder : Bool := false
  /-- P04 (C.O.D.): the goods are for use in the defendant's trade, business, or profession. -/
  forTradeBusinessOrProfession : Bool := false
  /-- P05 (taxes): payment is necessary to avoid penalties that will accrue with further delay. -/
  necessaryToAvoidPenalties : Bool := false
  /-- P06 (legal fees): the fees, costs or expenses are reasonable (one yes/no field decided outside this section). -/
  legalAmountsReasonable : Bool := false
  /-- P06 (legal fees): they are required for representing the defendant in this action. -/
  requiredForRepresentationInThisAction : Bool := false
  deriving DecidableEq, Repr

/-- One of the defendant's accounts. -/
structure Account where
  /-- P01: the account is in a financial institution in this state. -/
  inThisState : Bool := true
  /-- Amount on deposit in the account, in cents, at the time the checks are issued. -/
  depositCents : Nat := 0
  deriving DecidableEq, Repr

/-- Facts for CCP 486.060. -/
structure Case where
  /-- P01/P08: all the defendant's accounts. Only accounts in this state count toward "total amount on deposit". -/
  accounts : List Account := []
  /-- P08: amount sought to be secured by the attachment, in cents. -/
  amountSecuredCents : Nat := 0
  /-- P02-P06: the checks the defendant intends to issue for subdivision (b) purposes; only those whose purpose's conditions are all met count as "amounts permitted to be paid pursuant to subdivision (b)". -/
  subdivisionBPayments : List Payment := []
  deriving DecidableEq, Repr

/- Helper: whether a check meets the conditions of its (b) purpose.
   (b)(1) "Payment of any payroll expense (including fringe benefits and taxes and premiums for workers'
   compensation and unemployment insurance) falling due in the ordinary course of business prior to the levy of a
   writ of attachment." (2) "Payment for goods thereafter delivered to the defendant C.O.D. for use in the
   defendant's trade, business, or profession." (3) "Payment of taxes if payment is necessary to avoid penalties
   which will accrue if there is any further delay in payment." (4) "Payment of reasonable legal fees and
   reasonable costs and expenses required for the representation of the defendant in the action." -/
def paymentPermitted (p : Payment) : Bool :=
  match p.purpose with
  | Purpose.payroll => p.isPayrollExpense && p.fellDueInOrdinaryCourse && p.fellDueBeforeLevy
  | Purpose.codGoods => p.deliveredCODAfterOrder && p.forTradeBusinessOrProfession
  | Purpose.taxes => p.necessaryToAvoidPenalties
  | Purpose.legalFees => p.legalAmountsReasonable && p.requiredForRepresentationInThisAction
  | Purpose.other => false

/-- P07-P09: maximum total, in cents, of checks the defendant may issue for any purpose under subdivision (c), in addition to the (b) checks: the greater of (total deposit in this-state accounts minus (amount secured plus permitted (b) payments), floored at 0) and $1,000 (100000 cents). Does NOT limit the (b) checks, which are unlimited in number and amount. -/
/- (c) "the total amount of the checks does not exceed the greater of the following: (1) The amount by which the total
   amount on deposit exceeds the sum of the amount sought to be secured by the attachment and the amounts permitted
   to be paid pursuant to subdivision (b). (2) One thousand dollars ($1,000)." -/
def generalCheckCapCents (c : Case) : Nat :=
  let deposit := c.accounts.foldl (fun acc a => if a.inThisState then acc + a.depositCents else acc) 0
  let permittedB := c.subdivisionBPayments.foldl (fun acc p => if paymentPermitted p then acc + p.amountCents else acc) 0
  let excess := deposit - (c.amountSecuredCents + permittedB)
  if excess ≥ 100000 then excess else 100000

#guard generalCheckCapCents {} == 100000
#guard generalCheckCapCents { accounts := [{ depositCents := 500000 }], amountSecuredCents := 100000 } == 400000
#guard generalCheckCapCents { accounts := [{ depositCents := 110000 }], amountSecuredCents := 10000 } == 100000
#guard generalCheckCapCents { accounts := [{ depositCents := 110001 }], amountSecuredCents := 10000 } == 100001
#guard generalCheckCapCents { accounts := [{ depositCents := 109999 }], amountSecuredCents := 10000 } == 100000
#guard generalCheckCapCents { accounts := [{ depositCents := 50000 }], amountSecuredCents := 450000 } == 100000
#guard generalCheckCapCents { accounts := [{ depositCents := 500000 }, { inThisState := false, depositCents := 900000 }], amountSecuredCents := 100000 } == 400000
#guard generalCheckCapCents { accounts := [{ depositCents := 500000 }], amountSecuredCents := 100000, subdivisionBPayments := [{ purpose := Purpose.payroll, amountCents := 50000, isPayrollExpense := true, fellDueInOrdinaryCourse := true, fellDueBeforeLevy := true }] } == 350000
#guard generalCheckCapCents { accounts := [{ depositCents := 500000 }], amountSecuredCents := 100000, subdivisionBPayments := [{ purpose := Purpose.payroll, amountCents := 50000, isPayrollExpense := true, fellDueInOrdinaryCourse := true }] } == 400000
#guard generalCheckCapCents { accounts := [{ depositCents := 500000 }], amountSecuredCents := 100000, subdivisionBPayments := [{ purpose := Purpose.taxes, amountCents := 20000, necessaryToAvoidPenalties := true }, { purpose := Purpose.legalFees, amountCents := 10000, legalAmountsReasonable := true }] } == 380000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- large surplus (P07 P08): 10,000 - 5,000 = $5,000 > $1,000
#guard (generalCheckCapCents {accounts := [{depositCents := 1000000}], amountSecuredCents := 500000} == 500000)

-- small surplus, $1,000 floor (P07 P09): $500 surplus < $1,000
#guard (generalCheckCapCents {accounts := [{depositCents := 500000}], amountSecuredCents := 450000} == 100000)

-- surplus exactly $1,000 (P08 P09): both $1,000
#guard (generalCheckCapCents {accounts := [{depositCents := 600000}], amountSecuredCents := 500000} == 100000)

-- surplus $1,000.01 (P08 P09): greater of the two
#guard (generalCheckCapCents {accounts := [{depositCents := 600001}], amountSecuredCents := 500000} == 100001)

-- surplus $999.99 (P08 P09): $1,000 is greater
#guard (generalCheckCapCents {accounts := [{depositCents := 599999}], amountSecuredCents := 500000} == 100000)

-- secured exceeds deposit (P09): no surplus; $1,000
#guard (generalCheckCapCents {accounts := [{depositCents := 100000}], amountSecuredCents := 900000} == 100000)

-- no accounts (P09): $1,000 minimum
#guard (generalCheckCapCents {} == 100000)

-- two in-state accounts summed (P08): total deposit $10,000
#guard (generalCheckCapCents {accounts := [{depositCents := 400000}, {depositCents := 600000}], amountSecuredCents := 500000} == 500000)

-- out-of-state account excluded (P01 P08): only accounts in this state
#guard (generalCheckCapCents {accounts := [{inThisState := false, depositCents := 10000000}, {depositCents := 1000000}], amountSecuredCents := 500000} == 500000)

-- qualifying payroll deducted (P03 P08): 10,000 - (5,000 + 2,000) = $3,000
#guard (generalCheckCapCents {accounts := [{depositCents := 1000000}], amountSecuredCents := 500000, subdivisionBPayments := [{purpose := Purpose.payroll, amountCents := 200000, isPayrollExpense := true, fellDueInOrdinaryCourse := true, fellDueBeforeLevy := true}]} == 300000)

-- payroll falling due after levy not deducted (P03 P08): not permitted under (b)
#guard (generalCheckCapCents {accounts := [{depositCents := 1000000}], amountSecuredCents := 500000, subdivisionBPayments := [{purpose := Purpose.payroll, amountCents := 200000, isPayrollExpense := true, fellDueInOrdinaryCourse := true, fellDueBeforeLevy := false}]} == 500000)

-- payroll not in ordinary course (P03 P08): not permitted under (b)
#guard (generalCheckCapCents {accounts := [{depositCents := 1000000}], amountSecuredCents := 500000, subdivisionBPayments := [{purpose := Purpose.payroll, amountCents := 200000, isPayrollExpense := true, fellDueInOrdinaryCourse := false, fellDueBeforeLevy := true}]} == 500000)

-- C.O.D. goods for business (P04 P08): $10,000 - $6,000
#guard (generalCheckCapCents {accounts := [{depositCents := 1000000}], amountSecuredCents := 500000, subdivisionBPayments := [{purpose := Purpose.codGoods, amountCents := 100000, deliveredCODAfterOrder := true, forTradeBusinessOrProfession := true}]} == 400000)

-- C.O.D. goods for personal use (P04 P08): not for trade, business, or profession
#guard (generalCheckCapCents {accounts := [{depositCents := 1000000}], amountSecuredCents := 500000, subdivisionBPayments := [{purpose := Purpose.codGoods, amountCents := 100000, deliveredCODAfterOrder := true, forTradeBusinessOrProfession := false}]} == 500000)

-- taxes to avoid penalties (P05 P08): only necessary tax payments count
#guard (generalCheckCapCents {accounts := [{depositCents := 1000000}], amountSecuredCents := 500000, subdivisionBPayments := [{purpose := Purpose.taxes, amountCents := 150000, necessaryToAvoidPenalties := true}]} == 350000 && generalCheckCapCents {accounts := [{depositCents := 1000000}], amountSecuredCents := 500000, subdivisionBPayments := [{purpose := Purpose.taxes, amountCents := 150000, necessaryToAvoidPenalties := false}]} == 500000)

-- legal fees (P06 P08): only reasonable fees for this action count
#guard (generalCheckCapCents {accounts := [{depositCents := 1000000}], amountSecuredCents := 500000, subdivisionBPayments := [{purpose := Purpose.legalFees, amountCents := 250000, legalAmountsReasonable := true, requiredForRepresentationInThisAction := true}]} == 250000 && generalCheckCapCents {accounts := [{depositCents := 1000000}], amountSecuredCents := 500000, subdivisionBPayments := [{purpose := Purpose.legalFees, amountCents := 250000, legalAmountsReasonable := false, requiredForRepresentationInThisAction := true}]} == 500000)

-- other purpose not deducted (P07 P08): not a (b) purpose
#guard (generalCheckCapCents {accounts := [{depositCents := 1000000}], amountSecuredCents := 500000, subdivisionBPayments := [{purpose := Purpose.other, amountCents := 300000, isPayrollExpense := true, fellDueInOrdinaryCourse := true, fellDueBeforeLevy := true}]} == 500000)

-- (b) payments push surplus under $1,000 (P08 P09): 10,000 - 9,500 = $500 < $1,000
#guard (generalCheckCapCents {accounts := [{depositCents := 1000000}], amountSecuredCents := 500000, subdivisionBPayments := [{purpose := Purpose.payroll, amountCents := 300000, isPayrollExpense := true, fellDueInOrdinaryCourse := true, fellDueBeforeLevy := true}, {purpose := Purpose.taxes, amountCents := 150000, necessaryToAvoidPenalties := true}]} == 100000)

end CaliforniaLaw.CCP.S486_060
