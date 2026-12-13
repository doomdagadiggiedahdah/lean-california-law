/-!
# Commercial Code § 4215

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 35 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) An item is finally paid by a payor bank when the bank has first done any of the following:

**P02** (1) Paid the item in cash.

**P03** (2) Settled for the item without having a right to revoke the settlement under statute, clearing house rule, or agreement.

**P04** (3) Made a provisional settlement for the item and failed to revoke the settlement in the time and manner permitted by statute, clearing house rule, or agreement.

**P05** (b) If provisional settlement for an item does not become final, the item is not finally paid.

**P06** (c) If provisional settlement for an item between the presenting and payor banks is made through a clearing house or by debits or credits in an account between them, then to the extent that provisional debits or credits for the item are entered in accounts between the presenting and payor banks or between the presenting and successive
prior collecting banks seriatim, they become final upon final payment of the items by the payor bank.

**P07** (d) If a collecting bank receives a settlement for an item which is or becomes final, the bank is accountable to its customer for the amount of the item and any provisional credit given for the item in an account with its customer becomes final.

**P08** (e) Subject to (i) applicable law stating a time for availability of funds and (ii) any right of the bank to apply the credit to an obligation of the customer, credit given by a bank for an item in a customer’s account becomes available for withdrawal as of right:

**P09** (1) If the bank has received a provisional settlement for the item, when the settlement becomes final and the bank has had a reasonable time to receive return of the item and the item has not been received within that time.

**P10** (2) If the bank is both the depositary bank and the payor bank, and
the item is finally paid, the opening of the bank’s second banking day following receipt of the item.

**P11** (f) Subject to applicable law stating a time for availability of funds and any right of a bank to apply a deposit to an obligation of the depositor, a deposit of money becomes available for withdrawal as of right at the opening of the bank’s next banking day after receipt of the deposit.
-/

/-!
## Choices made where the text is open

- P05 says a provisional settlement that does not become final means the item is not finally paid. The rule lets this override even a cash payment or a settlement without right to revoke. It could instead apply only to the provisional-settlement route in (a)(3). Confirm.
- "Has first done any of the following" in (a): the order of events is not modelled; any one of the three suffices.
- (e)(1): "a reasonable time to receive return of the item" is for a court; the rule returns 0 (not determinable).
- For an item with a provisional settlement where the bank is also depositary and payor, (e)(2) is applied when the item is finally paid; (e)(1) is not combined with it.
- The header gives no field for "the opening of the next banking day" timing or for applicable availability laws; those limits ("subject to ...") are ignored as the header instructs.
- The facts say "failed to revoke in time" and also "provisional settlement did not become final": these contradict each other.
- Paid in cash (or settled without right to revoke) and also a provisional settlement that did not become final: unclear which wins.
- "Failed to revoke in time" set with no provisional settlement made.
-/

/-!
## Points a checker marked as unclear or missing

- the code lets P05 ('if provisional settlement does not become final, the item is not finally paid') override every (a) route, including payment in cash (P02). Read literally, P05 is unconditional, so this is a fair reading. Another reading would limit P05 to the provisional-settlement route (P04).
- 'when the bank has first done' (the time of final payment) is not modelled. Only whether the item is finally paid is.
- P09 (reasonable time for return) returns 0, meaning undetermined. P06-P07 and the 'subject to' qualifiers in P08/P11 are not modelled.
-/

namespace CaliforniaLaw.COM.S4215

/-- What was deposited (P08, P11). -/
inductive DepositKind where
  /-- P11: a deposit of money. -/
  | money
  /-- P08: credit given for an item in a customer's account. -/
  | item
  deriving DecidableEq, Repr

/-- Facts about payment of an item by a payor bank and availability of a deposit. -/
structure Case where
  /-- P02: the payor bank paid the item in cash. -/
  paidInCash : Bool := false
  /-- P03: the payor bank settled for the item without a right to revoke the settlement under
  statute, clearing house rule or agreement. -/
  settledWithoutRightToRevoke : Bool := false
  /-- P04: the payor bank made a provisional settlement. -/
  madeProvisionalSettlement : Bool := false
  /-- P04: the payor bank failed to revoke the provisional settlement in the time and manner
  permitted. -/
  failedToRevokeInTime : Bool := false
  /-- P05: the provisional settlement did not become final (e.g. was revoked). -/
  provisionalSettlementNotFinal : Bool := false
  /-- P08, P11: what was deposited. -/
  depositKind : DepositKind := DepositKind.money
  /-- P10: the bank that took the deposit is both the depositary bank and the payor bank. -/
  bankIsDepositaryAndPayor : Bool := false
  /-- P09: the bank received a provisional settlement for the item. -/
  receivedProvisionalSettlement : Bool := false
  deriving DecidableEq, Repr

/-- Whether the item is finally paid by the payor bank (true = finally paid), per P01-P05.
Does NOT cover provisional credits between collecting banks (P06-P07). -/
-- (a) "An item is finally paid by a payor bank when the bank has first done any of the following:
-- (1) Paid the item in cash. (2) Settled for the item without having a right to revoke the
-- settlement under statute, clearing house rule, or agreement. (3) Made a provisional settlement
-- for the item and failed to revoke the settlement in the time and manner permitted ..."
-- (b) "If provisional settlement for an item does not become final, the item is not finally
-- paid."
-- Reading: (b) overrides everything: a provisional settlement that did not become final means
-- not finally paid. "first done" is not modelled as an ordering.
def finallyPaid (c : Case) : Bool :=
  (c.paidInCash || c.settledWithoutRightToRevoke
    || (c.madeProvisionalSettlement && c.failedToRevokeInTime))
  && !c.provisionalSettlementNotFinal

/-- The number of banking days after receipt of the deposit at whose opening the credit/deposit
becomes available for withdrawal as of right, ignoring other laws on availability and the
bank's right to apply it to obligations: 1 for a deposit of money (P11); 2 for an item when the
bank is both depositary and payor and the item is finally paid (P10); 0 when not determinable
here (including P09, which depends on a reasonable time and the settlement becoming final). -/
-- (f) "... a deposit of money becomes available for withdrawal as of right at the opening of the
-- bank's next banking day after receipt of the deposit."
-- (e)(2) "If the bank is both the depositary bank and the payor bank, and the item is finally
-- paid, the opening of the bank's second banking day following receipt of the item."
-- (e)(1) depends on a reasonable time and so is not determinable here: 0.
def bankingDaysUntilAvailable (c : Case) : Nat :=
  match c.depositKind with
  | DepositKind.money => 1
  | DepositKind.item =>
    if c.bankIsDepositaryAndPayor && finallyPaid c then 2 else 0

#guard finallyPaid {} = false
#guard finallyPaid { paidInCash := true } = true
#guard finallyPaid { settledWithoutRightToRevoke := true } = true
#guard finallyPaid { madeProvisionalSettlement := true } = false
#guard finallyPaid { madeProvisionalSettlement := true, failedToRevokeInTime := true } = true
#guard finallyPaid { failedToRevokeInTime := true } = false
#guard finallyPaid { madeProvisionalSettlement := true, provisionalSettlementNotFinal := true } = false
#guard finallyPaid { madeProvisionalSettlement := true, failedToRevokeInTime := true, provisionalSettlementNotFinal := true } = false
#guard finallyPaid { paidInCash := true, provisionalSettlementNotFinal := true } = false
#guard bankingDaysUntilAvailable {} = 1
#guard bankingDaysUntilAvailable { depositKind := DepositKind.item } = 0
#guard bankingDaysUntilAvailable { depositKind := DepositKind.item, bankIsDepositaryAndPayor := true } = 0
#guard bankingDaysUntilAvailable { depositKind := DepositKind.item, bankIsDepositaryAndPayor := true, paidInCash := true } = 2
#guard bankingDaysUntilAvailable { depositKind := DepositKind.item, paidInCash := true } = 0
#guard bankingDaysUntilAvailable { depositKind := DepositKind.item, receivedProvisionalSettlement := true } = 0
#guard bankingDaysUntilAvailable { depositKind := DepositKind.money, bankIsDepositaryAndPayor := true, paidInCash := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing done (P01): none of the acts
#guard (finallyPaid {} == false)

-- paid in cash (P02): paid in cash
#guard (finallyPaid {paidInCash := true} == true)

-- settled without right to revoke (P03): settled without right to revoke
#guard (finallyPaid {settledWithoutRightToRevoke := true} == true)

-- provisional settlement not revoked in time (P04): failed to revoke in time
#guard (finallyPaid {madeProvisionalSettlement := true, failedToRevokeInTime := true} == true)

-- provisional settlement, revoked in time (P04): provisional settlement alone is not final payment
#guard (finallyPaid {madeProvisionalSettlement := true, failedToRevokeInTime := false} == false)

-- provisional settlement not final (P05): not finally paid
#guard (finallyPaid {madeProvisionalSettlement := true, provisionalSettlementNotFinal := true} == false)

-- money deposit (P11): next banking day
#guard (bankingDaysUntilAvailable {depositKind := DepositKind.money} == 1)

-- money deposit default (P11): default is money
#guard (bankingDaysUntilAvailable {} == 1)

-- money deposit at depositary-payor bank (P11): money deposit rule
#guard (bankingDaysUntilAvailable {depositKind := DepositKind.money, bankIsDepositaryAndPayor := true, paidInCash := true} == 1)

-- item, depositary and payor, paid in cash (P10): second banking day
#guard (bankingDaysUntilAvailable {depositKind := DepositKind.item, bankIsDepositaryAndPayor := true, paidInCash := true} == 2)

-- item, depositary and payor, settled without right (P03 P10): finally paid, second banking day
#guard (bankingDaysUntilAvailable {depositKind := DepositKind.item, bankIsDepositaryAndPayor := true, settledWithoutRightToRevoke := true} == 2)

-- item, depositary and payor, provisional not revoked (P04 P10): finally paid, second banking day
#guard (bankingDaysUntilAvailable {depositKind := DepositKind.item, bankIsDepositaryAndPayor := true, madeProvisionalSettlement := true, failedToRevokeInTime := true} == 2)

-- item, depositary and payor, not finally paid (P10): P10 requires final payment
#guard (bankingDaysUntilAvailable {depositKind := DepositKind.item, bankIsDepositaryAndPayor := true} == 0)

-- item, not both banks, paid (P10): P10 requires same bank
#guard (bankingDaysUntilAvailable {depositKind := DepositKind.item, bankIsDepositaryAndPayor := false, paidInCash := true} == 0)

-- item, received provisional settlement (P09): depends on reasonable time; not determinable
#guard (bankingDaysUntilAvailable {depositKind := DepositKind.item, receivedProvisionalSettlement := true} == 0)

-- item, depositary and payor, provisional revoked (P05 P10): not finally paid
#guard (bankingDaysUntilAvailable {depositKind := DepositKind.item, bankIsDepositaryAndPayor := true, madeProvisionalSettlement := true, provisionalSettlementNotFinal := true} == 0)

end CaliforniaLaw.COM.S4215
