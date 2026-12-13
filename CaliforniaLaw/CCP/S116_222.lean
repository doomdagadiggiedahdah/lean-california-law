/-!
# Code of Civil Procedure § 116.222

Status: **passed**

## The law

Stats. 2005, Ch. 618, Sec. 3 (AB 1459, 2005-06 session). In force from 2006-01-01.

**P01** If the action is to enforce the payment of a debt, the statement of calculation of liability shall separately state the original debt, each payment credited to the debt, each fee and charge added to the debt, each payment credited against those fees and charges, all other debits or charges to the account, and an explanation of the nature of those fees, charges, debits, and all other credits to the debt, by source and amount.
-/

/-!
## Choices made where the text is open

- Where there are no fees, charges, other debits or payments to state, the text does not say whether the item is excused. As the header instructs, every item must be stated (no vacuous pass). Header may be missing a fact such as "no fees exist".
- If the action is not a debt action the function returns true (this section imposes nothing). Please confirm.
- "Separately state" and "by source and amount" are taken as plain booleans; whether a given statement is detailed enough is left to a court.
-/

/-!
## Points a checker marked as unclear or missing

- where there are no payments, fees or other debits, an item is vacuous; the model expects the caller to set that item true. The structure's comment says this is not modeled, but because the item Bools are inputs, a vacuous item can be expressed by setting it true.
-/

namespace CaliforniaLaw.CCP.S116_222

/-- Facts about a statement of calculation of liability in a small claims debt action. -/
structure Case where
  /-- The action is to enforce payment of a debt (P01). -/
  isDebtAction : Bool := true
  /-- Statement separately states the original debt (P01). -/
  statesOriginalDebt : Bool := false
  /-- Statement separately states each payment credited to the debt (P01). -/
  statesEachPaymentCredited : Bool := false
  /-- Statement separately states each fee and charge added to the debt (P01). -/
  statesEachFeeAndCharge : Bool := false
  /-- Statement separately states each payment credited against those fees and charges (P01). -/
  statesPaymentsAgainstFees : Bool := false
  /-- Statement separately states all other debits or charges to the account (P01). -/
  statesOtherDebits : Bool := false
  /-- Statement explains the nature of the fees, charges, debits and other credits, by source and amount (P01). -/
  explainsNatureBySourceAndAmount : Bool := false
  /-- There are no fees, charges, other debits or payments of that kind to state (so the item is vacuously satisfied) is NOT modeled; items above must be true. -/
  unused : Bool := false
  deriving DecidableEq, Repr

/-- True if the statement of calculation of liability meets this section's content requirements.
Does NOT cover other requirements for the statement or its accuracy. -/
/- "If the action is to enforce the payment of a debt, the statement of calculation of liability shall
separately state the original debt, each payment credited to the debt, each fee and charge added to the
debt, each payment credited against those fees and charges, all other debits or charges to the
account, and an explanation of the nature of those fees, charges, debits, and all other credits to the
debt, by source and amount."
Reading: the items are joined by "and", so all six are required; if the action is not a debt action
this section imposes nothing, so the result is true. -/
def statementComplies (c : Case) : Bool :=
  !c.isDebtAction ||
    (c.statesOriginalDebt && c.statesEachPaymentCredited && c.statesEachFeeAndCharge &&
      c.statesPaymentsAgainstFees && c.statesOtherDebits && c.explainsNatureBySourceAndAmount)

def fullStatement : Case :=
  { statesOriginalDebt := true, statesEachPaymentCredited := true, statesEachFeeAndCharge := true,
    statesPaymentsAgainstFees := true, statesOtherDebits := true, explainsNatureBySourceAndAmount := true }

#guard statementComplies fullStatement
#guard !statementComplies {}
#guard !statementComplies { fullStatement with statesOriginalDebt := false }
#guard !statementComplies { fullStatement with statesEachPaymentCredited := false }
#guard !statementComplies { fullStatement with statesEachFeeAndCharge := false }
#guard !statementComplies { fullStatement with statesPaymentsAgainstFees := false }
#guard !statementComplies { fullStatement with statesOtherDebits := false }
#guard !statementComplies { fullStatement with explainsNatureBySourceAndAmount := false }
#guard statementComplies { isDebtAction := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all items stated (P01): every required item stated
#guard (statementComplies {statesOriginalDebt := true, statesEachPaymentCredited := true, statesEachFeeAndCharge := true, statesPaymentsAgainstFees := true, statesOtherDebits := true, explainsNatureBySourceAndAmount := true} == true)

-- missing original debt (P01): original debt required
#guard (statementComplies {statesOriginalDebt := false, statesEachPaymentCredited := true, statesEachFeeAndCharge := true, statesPaymentsAgainstFees := true, statesOtherDebits := true, explainsNatureBySourceAndAmount := true} == false)

-- missing payments credited (P01): each payment credited required
#guard (statementComplies {statesOriginalDebt := true, statesEachPaymentCredited := false, statesEachFeeAndCharge := true, statesPaymentsAgainstFees := true, statesOtherDebits := true, explainsNatureBySourceAndAmount := true} == false)

-- missing fees and charges (P01): each fee and charge required
#guard (statementComplies {statesOriginalDebt := true, statesEachPaymentCredited := true, statesEachFeeAndCharge := false, statesPaymentsAgainstFees := true, statesOtherDebits := true, explainsNatureBySourceAndAmount := true} == false)

-- missing payments against fees (P01): payments against fees required
#guard (statementComplies {statesOriginalDebt := true, statesEachPaymentCredited := true, statesEachFeeAndCharge := true, statesPaymentsAgainstFees := false, statesOtherDebits := true, explainsNatureBySourceAndAmount := true} == false)

-- missing other debits (P01): all other debits required
#guard (statementComplies {statesOriginalDebt := true, statesEachPaymentCredited := true, statesEachFeeAndCharge := true, statesPaymentsAgainstFees := true, statesOtherDebits := false, explainsNatureBySourceAndAmount := true} == false)

-- missing explanation (P01): explanation by source and amount required
#guard (statementComplies {statesOriginalDebt := true, statesEachPaymentCredited := true, statesEachFeeAndCharge := true, statesPaymentsAgainstFees := true, statesOtherDebits := true, explainsNatureBySourceAndAmount := false} == false)

-- all defaults (P01): debt action, nothing stated
#guard (statementComplies {} == false)

-- only original debt (P01): other items missing
#guard (statementComplies {statesOriginalDebt := true} == false)

-- not a debt action, nothing stated (P01): requirement applies only to debt enforcement
#guard (statementComplies {isDebtAction := false} == true)

-- not a debt action, everything stated (P01): no requirement applies
#guard (statementComplies {isDebtAction := false, statesOriginalDebt := true, statesEachPaymentCredited := true, statesEachFeeAndCharge := true, statesPaymentsAgainstFees := true, statesOtherDebits := true, explainsNatureBySourceAndAmount := true} == true)

-- unused flag irrelevant (P01): all items stated
#guard (statementComplies {unused := true, statesOriginalDebt := true, statesEachPaymentCredited := true, statesEachFeeAndCharge := true, statesPaymentsAgainstFees := true, statesOtherDebits := true, explainsNatureBySourceAndAmount := true} == true)

end CaliforniaLaw.CCP.S116_222
