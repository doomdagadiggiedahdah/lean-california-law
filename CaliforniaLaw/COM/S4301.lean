/-!
# Commercial Code § 4301

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 37 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) If a payor bank settles for a demand item other than a documentary draft presented otherwise than for immediate payment over the counter before midnight of the banking day of receipt, the payor bank may revoke the settlement and recover the settlement if, before it has made final payment and before its midnight deadline, it either:

**P02** (1) Returns the item.
(2) Sends written notice of dishonor or nonpayment if the item is unavailable for return.

**P03** (b) If a demand item is received by a payor bank for credit on its books, it may return the item or send notice of dishonor and may revoke any credit given or recover the amount thereof withdrawn by its customer, if it acts within the time limit and in the manner specified in subdivision (a).

**P04** (c) Unless previous notice of dishonor has been sent an item is dishonored at the time when for purposes of dishonor it is
returned or notice sent in accordance with this section.

**P05** (d) An item is returned either:

**P06** (1) As to an item presented through a clearing house, when it is delivered to the presenting or last collecting bank or to the clearing house or is sent or delivered in accordance with clearing house rules.

**P07** (2) In all other cases, when it is sent or delivered to the bank’s customer or transferor or pursuant to his instructions.
-/

/-!
## Choices made where the text is open

- P03: "within the time limit and in the manner specified in subdivision (a)" is read to include both before final payment and before the midnight deadline. Could mean only the midnight deadline.
- P03: the documentary-draft exclusion in (a) is not applied to (b), and (b) does not need a settlement before midnight. Please confirm.
- P03: "return the item or send notice of dishonor" in (b) is read with (a)'s manner rule (notice only if the item is unavailable for return).
- P02: a notice must be "written" only for the unavailable-item case; header gives no timing fact for the notice other than the two acted-before flags.
- Under (b), whether notice of dishonor is allowed when the item is available for return ("may return the item or send notice" vs. "in the manner specified in subdivision (a)").
- Under (b), whether acting before final payment is part of the "time limit" of (a).
- Under (b), whether documentary drafts not presented over the counter are excluded as in (a).
-/

/-!
## Points a checker marked as unclear or missing

- P01 'a demand item other than a documentary draft presented otherwise than for immediate payment over the counter' can be parsed two ways. (i) The exclusion covers documentary drafts presented not over the counter (the code's reading, one combined field). (ii) It excludes every documentary draft, and separately requires that any item was presented otherwise than over the counter. The code picked (i), which the grammar allows.
- under reading (ii) the answer depends on whether an ordinary (non-documentary) item was presented for immediate payment over the counter, and on whether a documentary draft was presented over the counter. The Case has no field for either, so these items cannot be told apart from an ordinary item.
- P04-P07 (when an item counts as dishonored; when it counts as returned through a clearing house or otherwise) are not computed. itemReturned is taken as given.
-/

namespace CaliforniaLaw.COM.S4301

/-- Facts about one item handled by a payor bank (COM 4301). -/
structure Case where
  /-- The item is a demand item (P01). -/
  isDemandItem : Bool := true
  /-- The item is a documentary draft presented otherwise than for immediate payment over the counter (P01 excludes these from subdivision (a)). -/
  isDocumentaryDraftNotOverCounter : Bool := false
  /-- The payor bank settled for the item before midnight of the banking day of receipt (P01). -/
  settledBeforeMidnightOfReceiptDay : Bool := false
  /-- The item was received by the payor bank for credit on its books (P03, subdivision (b)). -/
  receivedForCreditOnBooks : Bool := false
  /-- The bank returned the item; "returned" means sent or delivered as in P05-P07 (P02 (1)). -/
  itemReturned : Bool := false
  /-- The item is unavailable for return (P02 (2)). -/
  itemUnavailableForReturn : Bool := false
  /-- The bank sent written notice of dishonor or nonpayment (P02 (2)). -/
  writtenNoticeSent : Bool := false
  /-- The bank acted (returned or sent notice) before it made final payment (P01). -/
  actedBeforeFinalPayment : Bool := false
  /-- The bank acted before its midnight deadline (P01). -/
  actedBeforeMidnightDeadline : Bool := false
  deriving DecidableEq, Repr

/-- Whether the payor bank may revoke the settlement and recover it (subdivision (a), P01-P02), or, for an item received for credit, may revoke the credit or recover the amount withdrawn by the customer (subdivision (b), P03). True means allowed. Does NOT cover when the item counts as dishonored or returned, or any other remedy. -/
-- P01: "If a payor bank settles for a demand item other than a documentary draft presented otherwise than for immediate payment over the counter before midnight of the banking day of receipt, the payor bank may revoke the settlement and recover the settlement if, before it has made final payment and before its midnight deadline, it either:"
-- P02: "(1) Returns the item. (2) Sends written notice of dishonor or nonpayment if the item is unavailable for return."
-- P03: "If a demand item is received by a payor bank for credit on its books, it may return the item or send notice of dishonor and may revoke any credit ... if it acts within the time limit and in the manner specified in subdivision (a)."
-- Plain reading: (b) needs the same manner and the same two time limits as (a), but not a settlement, and the documentary-draft exclusion is not repeated in (b).
def mayRevoke (c : Case) : Bool :=
  let manner := c.itemReturned || (c.itemUnavailableForReturn && c.writtenNoticeSent)
  let timely := c.actedBeforeFinalPayment && c.actedBeforeMidnightDeadline
  let subA := c.settledBeforeMidnightOfReceiptDay && !c.isDocumentaryDraftNotOverCounter
  c.isDemandItem && manner && timely && (subA || c.receivedForCreditOnBooks)

#guard mayRevoke { settledBeforeMidnightOfReceiptDay := true, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true } == true
#guard mayRevoke { settledBeforeMidnightOfReceiptDay := true, itemReturned := true, actedBeforeFinalPayment := false, actedBeforeMidnightDeadline := true } == false
#guard mayRevoke { settledBeforeMidnightOfReceiptDay := true, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := false } == false
#guard mayRevoke { settledBeforeMidnightOfReceiptDay := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true } == false
#guard mayRevoke { settledBeforeMidnightOfReceiptDay := true, itemUnavailableForReturn := true, writtenNoticeSent := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true } == true
#guard mayRevoke { settledBeforeMidnightOfReceiptDay := true, writtenNoticeSent := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true } == false
#guard mayRevoke { settledBeforeMidnightOfReceiptDay := true, isDocumentaryDraftNotOverCounter := true, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true } == false
#guard mayRevoke { receivedForCreditOnBooks := true, isDocumentaryDraftNotOverCounter := true, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true } == true
#guard mayRevoke { receivedForCreditOnBooks := true, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true, isDemandItem := false } == false
#guard mayRevoke { itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) returned in time (P01 P02): settled, returned before final payment and midnight deadline
#guard (mayRevoke {settledBeforeMidnightOfReceiptDay := true, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true} == true)

-- (a) after midnight deadline (P01): must act before midnight deadline
#guard (mayRevoke {settledBeforeMidnightOfReceiptDay := true, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := false} == false)

-- (a) after final payment (P01): must act before final payment
#guard (mayRevoke {settledBeforeMidnightOfReceiptDay := true, itemReturned := true, actedBeforeFinalPayment := false, actedBeforeMidnightDeadline := true} == false)

-- (a) documentary draft (P01): documentary drafts excluded
#guard (mayRevoke {isDocumentaryDraftNotOverCounter := true, settledBeforeMidnightOfReceiptDay := true, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true} == false)

-- (a) not settled before midnight (P01): subdivision (a) needs settlement before midnight of receipt day; not received for credit
#guard (mayRevoke {settledBeforeMidnightOfReceiptDay := false, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true} == false)

-- (a) not demand item (P01): only demand items
#guard (mayRevoke {isDemandItem := false, settledBeforeMidnightOfReceiptDay := true, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true} == false)

-- (a) notice, item unavailable (P02): written notice allowed if unavailable
#guard (mayRevoke {settledBeforeMidnightOfReceiptDay := true, itemUnavailableForReturn := true, writtenNoticeSent := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true} == true)

-- (a) notice, item available, not returned (P02): notice only allowed when item unavailable for return
#guard (mayRevoke {settledBeforeMidnightOfReceiptDay := true, writtenNoticeSent := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true} == false)

-- (a) unavailable, no notice (P02): must send notice
#guard (mayRevoke {settledBeforeMidnightOfReceiptDay := true, itemUnavailableForReturn := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true} == false)

-- (a) did nothing (P01 P02): neither returned nor notice
#guard (mayRevoke {settledBeforeMidnightOfReceiptDay := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true} == false)

-- (b) credit, returned in time (P03): acts within time and manner of (a)
#guard (mayRevoke {receivedForCreditOnBooks := true, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true} == true)

-- (b) credit, returned late (P03): outside time limit
#guard (mayRevoke {receivedForCreditOnBooks := true, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := false} == false)

-- (b) credit, not demand item (P03): (b) covers demand items
#guard (mayRevoke {isDemandItem := false, receivedForCreditOnBooks := true, itemReturned := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true} == false)

-- (b) credit, nothing done (P03): must return or send notice
#guard (mayRevoke {receivedForCreditOnBooks := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true} == false)

-- (b) credit, unavailable with notice (P03): notice of dishonor in manner of (a)
#guard (mayRevoke {receivedForCreditOnBooks := true, itemUnavailableForReturn := true, writtenNoticeSent := true, actedBeforeFinalPayment := true, actedBeforeMidnightDeadline := true} == true)

end CaliforniaLaw.COM.S4301
