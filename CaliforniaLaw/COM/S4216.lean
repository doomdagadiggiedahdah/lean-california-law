/-!
# Commercial Code § 4216

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 36 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) If an item is in or comes into the possession of a payor or collecting bank that suspends payment and the item has not been finally paid, the item shall be returned by the receiver, trustee, or agent in charge of the closed bank to the presenting bank or the closed bank’s customer.

**P02** (b) If a payor bank finally pays an item and suspends payments without making a settlement for the item with its customer or the presenting bank which settlement is or becomes final, the owner of the item has a preferred claim against the payor bank.

**P03** (c) If a payor bank gives or a collecting bank gives or receives a provisional settlement for an item and thereafter suspends payments, the suspension does not prevent or interfere with the settlement’s becoming final if the finality occurs automatically upon the lapse of certain time or the happening of certain events.

**P04** (d) If a collecting bank receives
from subsequent parties settlement for an item, which settlement is or becomes final and the bank suspends payments without making a settlement for the item with its customer which settlement is or becomes final, the owner of the item has a preferred claim against the collecting bank.
-/

/-!
## Choices made where the text is open

- P02: "without making a settlement ... with its customer or the presenting bank": I read it as no final settlement with either of them. If the owner has a claim when only one is missing, the rule must change.
- P03: when finality is not automatic, the section is silent; the rule returns false, meaning "not covered by this protection", not "suspension prevents finality".
- P01: which recipient gets the item (presenting bank or customer) is not decided here.
- P02 and P04 are both modelled as separate triggers for the same preferred claim; P02 does not say it is limited to the payor bank's own customer's settlement being final, beyond the header flag.
- settlementMayBecomeFinal when finality is not automatic: P03 is silent on whether suspension then prevents finality, so false is not forced.
- settlementMayBecomeFinal when there was no provisional settlement: P03 does not apply; result not forced.
-/

/-!
## Points a checker marked as unclear or missing

- the field provisionalSettlementThenSuspension is described as covering a settlement 'given or received by a payor or collecting bank'. P03 covers a payor bank only when it GIVES a settlement. A payor bank that received a provisional settlement would be wrongly included if the flag were set from that description. The Boolean facts cannot express which bank gave or received.
- P04's precondition that the settlement received from subsequent parties 'is or becomes final' is folded into one flag together with the suspension.
-/

namespace CaliforniaLaw.COM.S4216

/-- Facts about an item held by a bank that suspends payments (COM 4216). -/
structure Case where
  /-- P01: the item is in or comes into the possession of a payor or collecting bank that suspends payment. -/
  inPossessionOfSuspendingBank : Bool := false
  /-- P01: the item has been finally paid. -/
  finallyPaid : Bool := false
  /-- P02: a payor bank finally paid the item and suspended payments. -/
  payorFinallyPaidThenSuspended : Bool := false
  /-- P02: that payor bank made a settlement for the item with its customer or the presenting bank which is or becomes final. -/
  payorFinalSettlementMade : Bool := false
  /-- P03: a provisional settlement was given or received by a payor or collecting bank that thereafter suspended payments. -/
  provisionalSettlementThenSuspension : Bool := false
  /-- P03: the settlement's finality occurs automatically on the lapse of time or the happening of events. -/
  finalityAutomatic : Bool := false
  /-- P04: a collecting bank received from subsequent parties a settlement for the item which is or becomes final, and then suspended payments. -/
  collectingBankReceivedFinalSettlementThenSuspended : Bool := false
  /-- P04: that collecting bank made a settlement for the item with its customer which is or becomes final. -/
  collectingBankFinalSettlementWithCustomer : Bool := false
  deriving DecidableEq, Repr

/-- True if the owner of the item has a preferred claim against the bank (P02 or P04). Does NOT cover the claim's amount. -/
/- P02: "If a payor bank finally pays an item and suspends payments without making a settlement for the item with its customer or the presenting bank which settlement is or becomes final, the owner of the item has a preferred claim against the payor bank."
   P04: "If a collecting bank receives from subsequent parties settlement for an item, which settlement is or becomes final and the bank suspends payments without making a settlement for the item with its customer which settlement is or becomes final, the owner of the item has a preferred claim against the collecting bank."
   Reading: "with its customer or the presenting bank" means no final settlement with either (the header folds it into one flag). -/
def ownerHasPreferredClaim (c : Case) : Bool :=
  (c.payorFinallyPaidThenSuspended && !c.payorFinalSettlementMade)
  || (c.collectingBankReceivedFinalSettlementThenSuspended && !c.collectingBankFinalSettlementWithCustomer)

/-- True if the item must be returned by the receiver, trustee or agent in charge of the closed bank to the presenting bank or the closed bank's customer (P01). -/
/- P01: "If an item is in or comes into the possession of a payor or collecting bank that suspends payment and the item has not been finally paid, the item shall be returned by the receiver, trustee, or agent in charge of the closed bank to the presenting bank or the closed bank's customer." -/
def mustReturnItem (c : Case) : Bool :=
  c.inPossessionOfSuspendingBank && !c.finallyPaid

/-- True if the suspension does not prevent or interfere with the provisional settlement becoming final (P03). -/
/- P03: "the suspension does not prevent or interfere with the settlement's becoming final if the finality occurs automatically upon the lapse of certain time or the happening of certain events." -/
def settlementMayBecomeFinal (c : Case) : Bool :=
  c.provisionalSettlementThenSuspension && c.finalityAutomatic

-- Tests
#guard ownerHasPreferredClaim {} = false
#guard ownerHasPreferredClaim { payorFinallyPaidThenSuspended := true } = true
#guard ownerHasPreferredClaim { payorFinallyPaidThenSuspended := true, payorFinalSettlementMade := true } = false
#guard ownerHasPreferredClaim { payorFinalSettlementMade := false } = false
#guard ownerHasPreferredClaim { collectingBankReceivedFinalSettlementThenSuspended := true } = true
#guard ownerHasPreferredClaim { collectingBankReceivedFinalSettlementThenSuspended := true, collectingBankFinalSettlementWithCustomer := true } = false
#guard ownerHasPreferredClaim { payorFinallyPaidThenSuspended := true, payorFinalSettlementMade := true, collectingBankReceivedFinalSettlementThenSuspended := true } = true
#guard mustReturnItem {} = false
#guard mustReturnItem { inPossessionOfSuspendingBank := true } = true
#guard mustReturnItem { inPossessionOfSuspendingBank := true, finallyPaid := true } = false
#guard mustReturnItem { finallyPaid := false } = false
#guard settlementMayBecomeFinal {} = false
#guard settlementMayBecomeFinal { provisionalSettlementThenSuspension := true, finalityAutomatic := true } = true
#guard settlementMayBecomeFinal { provisionalSettlementThenSuspension := true } = false
#guard settlementMayBecomeFinal { finalityAutomatic := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unpaid item at suspended bank (P01): not finally paid, must be returned
#guard (mustReturnItem ({ inPossessionOfSuspendingBank := true } : Case) == true)

-- finally paid item at suspended bank (P01): return only if not finally paid
#guard (mustReturnItem ({ inPossessionOfSuspendingBank := true, finallyPaid := true } : Case) == false)

-- item not at suspending bank (P01): no suspending bank possession
#guard (mustReturnItem ({} : Case) == false)

-- payor paid, suspended, no final settlement (P02): preferred claim against payor bank
#guard (ownerHasPreferredClaim ({ payorFinallyPaidThenSuspended := true } : Case) == true)

-- payor paid, suspended, settled finally (P02): settlement made
#guard (ownerHasPreferredClaim ({ payorFinallyPaidThenSuspended := true, payorFinalSettlementMade := true } : Case) == false)

-- collecting bank received, suspended, no settlement with customer (P04): preferred claim against collecting bank
#guard (ownerHasPreferredClaim ({ collectingBankReceivedFinalSettlementThenSuspended := true } : Case) == true)

-- collecting bank settled with customer (P04): settlement made
#guard (ownerHasPreferredClaim ({ collectingBankReceivedFinalSettlementThenSuspended := true, collectingBankFinalSettlementWithCustomer := true } : Case) == false)

-- nothing happened (P02 P04): no triggering facts
#guard (ownerHasPreferredClaim ({} : Case) == false)

-- payor settled, collecting did not (P02 P04): P04 applies
#guard (ownerHasPreferredClaim ({ payorFinallyPaidThenSuspended := true, payorFinalSettlementMade := true, collectingBankReceivedFinalSettlementThenSuspended := true } : Case) == true)

-- suspended bank possession alone gives no claim (P01 P02): P01 is return, not claim
#guard (ownerHasPreferredClaim ({ inPossessionOfSuspendingBank := true } : Case) == false)

-- paid item, payor unsettled (P01 P02): finally paid: claim instead of return
#guard (mustReturnItem ({ inPossessionOfSuspendingBank := true, finallyPaid := true, payorFinallyPaidThenSuspended := true } : Case) == false && ownerHasPreferredClaim ({ inPossessionOfSuspendingBank := true, finallyPaid := true, payorFinallyPaidThenSuspended := true } : Case) == true)

-- provisional settlement with automatic finality (P03): suspension does not interfere
#guard (settlementMayBecomeFinal ({ provisionalSettlementThenSuspension := true, finalityAutomatic := true } : Case) == true)

end CaliforniaLaw.COM.S4216
