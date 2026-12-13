/-!
# Commercial Code § 4302

Status: **passed**

## The law

Stats. 1992, Ch. 914, Sec. 38 (SB 833, 1991-92 session). In force from 1993-01-01.

**P01** (a) If an item is presented to and received by a payor bank, the bank is accountable for the amount of either:

**P02** (1) A demand item, other than a documentary draft, whether properly payable or not, if the bank, in any case in which it is not also the depositary bank, retains the item beyond midnight of the banking day of receipt without settling for it or, whether or not it is also the depositary bank, does not pay or return the item or send notice of dishonor until after its midnight deadline.

**P03** (2) Any other properly payable item unless, within the time allowed for acceptance or payment of that item, the bank either accepts or pays the item or returns it and accompanying documents.

**P04** (b) The liability of a payor bank to pay an item pursuant to subdivision (a) is subject to defenses based on breach of a presentment warranty (Section 4208) or proof that the person seeking enforcement of the
liability presented or transferred the item for the purpose of defrauding the payor bank.
-/

/-!
## Choices made where the text is open

- (a)(1) "retains the item beyond midnight of the banking day of receipt without settling": modelled as "not settled by that midnight". There is no fact for whether the bank had already returned the item before that midnight; please confirm or add a fact.
- (b) defenses are modelled as wiping out the whole liability. The text could mean they reduce it only to the extent of the breach or fraud.
- (a)(2) "any other properly payable item" is read as any item that is not an (a)(1) item (non-demand items and documentary drafts). A demand item that escapes (a)(1) is not caught by (a)(2).
- "midnight deadline" and "time allowed for acceptance or payment" are defined elsewhere; they are taken as given facts.
- Header: no fact says who is seeking enforcement; the fraud defense is applied as a flat bar.
- A non-documentary demand item where the bank met both P02 deadlines but `acceptedPaidOrReturnedInAllowedTime` is false: whether (2)'s "any other properly payable item" could still reach it. Avoided by setting that flag true in such cases.
-/

/-!
## Points a checker marked as unclear or missing

- P04's 'subject to defenses' is treated as a complete defense that reduces the amount to 0. This is a fair reading.
- the first trigger in P02 requires that the bank 'retains the item beyond midnight of the banking day of receipt without settling for it'. The code uses only settledByMidnightOfReceiptDay, so it cannot tell a bank that returned the item on the day of receipt (no retention, not accountable under this prong) from one that kept it past that midnight. A non-depositary bank that returned the item unsettled on the day of receipt is scored accountable, but the facts cannot separate that case from a day-2 return, which really is accountable.
-/

namespace CaliforniaLaw.COM.S4302

/-- Facts about an item presented to a payor bank (COM 4302). -/
structure Case where
  /-- P01: the item was presented to and received by the payor bank. -/
  presentedAndReceived : Bool := true
  /-- P02: the item is a demand item. -/
  isDemandItem : Bool := true
  /-- P02: the item is a documentary draft. -/
  isDocumentaryDraft : Bool := false
  /-- P02: the bank is also the depositary bank. -/
  isAlsoDepositaryBank : Bool := false
  /-- P02: the bank settled for the item by midnight of the banking day of receipt. -/
  settledByMidnightOfReceiptDay : Bool := false
  /-- P02: the bank paid or returned the item or sent notice of dishonor by its midnight deadline. -/
  paidReturnedOrNoticeByMidnightDeadline : Bool := false
  /-- P03: the item is properly payable. -/
  isProperlyPayable : Bool := true
  /-- P03: within the time allowed for acceptance or payment, the bank accepted or paid the item, or returned it and accompanying documents. -/
  acceptedPaidOrReturnedInAllowedTime : Bool := false
  /-- P04: a defense of breach of a presentment warranty (Section 4208) applies. -/
  breachOfPresentmentWarranty : Bool := false
  /-- P04: the person seeking enforcement presented or transferred the item to defraud the payor bank. -/
  presentedToDefraudBank : Bool := false
  /-- P01: the amount of the item, in cents. -/
  itemAmountCents : Nat := 0
  deriving DecidableEq, Repr

-- (a)(1) "A demand item, other than a documentary draft"
def demandNonDocumentary (c : Case) : Bool :=
  c.isDemandItem && !c.isDocumentaryDraft

-- (a)(1) "... whether properly payable or not, if the bank, in any case in which it is not also
-- the depositary bank, retains the item beyond midnight of the banking day of receipt without
-- settling for it or, whether or not it is also the depositary bank, does not pay or return the
-- item or send notice of dishonor until after its midnight deadline."
-- Two triggers joined by "or": (not depositary AND not settled) OR (missed midnight deadline).
-- Proper payability is irrelevant here.
def accountableUnderA1 (c : Case) : Bool :=
  demandNonDocumentary c &&
    ((!c.isAlsoDepositaryBank && !c.settledByMidnightOfReceiptDay) ||
      !c.paidReturnedOrNoticeByMidnightDeadline)

-- (a)(2) "Any other properly payable item unless, within the time allowed for acceptance or
-- payment of that item, the bank either accepts or pays the item or returns it and
-- accompanying documents."  "Other" = not an (a)(1) item.
def accountableUnderA2 (c : Case) : Bool :=
  !demandNonDocumentary c && c.isProperlyPayable && !c.acceptedPaidOrReturnedInAllowedTime

-- (b) "subject to defenses based on breach of a presentment warranty (Section 4208) or proof that
-- the person seeking enforcement of the liability presented or transferred the item for the
-- purpose of defrauding the payor bank."  Read as a complete defense.
def defenseApplies (c : Case) : Bool :=
  c.breachOfPresentmentWarranty || c.presentedToDefraudBank

/-- Amount in cents for which the payor bank is accountable under subdivision (a), after the subdivision (b) defenses; 0 if not accountable (P01-P04). Does NOT cover other damages. -/
-- (a) "If an item is presented to and received by a payor bank, the bank is accountable for
-- the amount of either: ..."
def accountableCents (c : Case) : Nat :=
  if c.presentedAndReceived && (accountableUnderA1 c || accountableUnderA2 c) && !defenseApplies c
  then c.itemAmountCents else 0

#guard accountableCents ({ itemAmountCents := 100 } : Case) = 100
#guard accountableCents ({ itemAmountCents := 100, settledByMidnightOfReceiptDay := true, paidReturnedOrNoticeByMidnightDeadline := true } : Case) = 0
#guard accountableCents ({ itemAmountCents := 100, settledByMidnightOfReceiptDay := true, paidReturnedOrNoticeByMidnightDeadline := false } : Case) = 100
#guard accountableCents ({ itemAmountCents := 100, isAlsoDepositaryBank := true, paidReturnedOrNoticeByMidnightDeadline := true } : Case) = 0
#guard accountableCents ({ itemAmountCents := 100, isAlsoDepositaryBank := true, paidReturnedOrNoticeByMidnightDeadline := false } : Case) = 100
#guard accountableCents ({ itemAmountCents := 100, isProperlyPayable := false } : Case) = 100
#guard accountableCents ({ itemAmountCents := 100, isDemandItem := false } : Case) = 100
#guard accountableCents ({ itemAmountCents := 100, isDemandItem := false, acceptedPaidOrReturnedInAllowedTime := true } : Case) = 0
#guard accountableCents ({ itemAmountCents := 100, isDemandItem := false, isProperlyPayable := false } : Case) = 0
#guard accountableCents ({ itemAmountCents := 100, isDocumentaryDraft := true } : Case) = 100
#guard accountableCents ({ itemAmountCents := 100, isDocumentaryDraft := true, acceptedPaidOrReturnedInAllowedTime := true } : Case) = 0
#guard accountableCents ({ itemAmountCents := 100, breachOfPresentmentWarranty := true } : Case) = 0
#guard accountableCents ({ itemAmountCents := 100, presentedToDefraudBank := true } : Case) = 0
#guard accountableCents ({ itemAmountCents := 100, presentedAndReceived := false } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- demand item, non-depositary, no settlement, no timely action (P01 P02): retained beyond midnight without settling and missed midnight deadline
#guard (accountableCents {itemAmountCents := 50000} == 50000)

-- non-depositary settled but missed midnight deadline (P02): second prong: no pay/return/notice by midnight deadline
#guard (accountableCents {settledByMidnightOfReceiptDay := true, paidReturnedOrNoticeByMidnightDeadline := false, itemAmountCents := 50000} == 50000)

-- non-depositary not settled though acted by deadline (P02): non-depositary retaining beyond midnight of receipt day without settling
#guard (accountableCents {settledByMidnightOfReceiptDay := false, paidReturnedOrNoticeByMidnightDeadline := true, itemAmountCents := 50000} == 50000)

-- non-depositary settled and acted by deadline: not accountable (P02): neither prong met
#guard (accountableCents {settledByMidnightOfReceiptDay := true, paidReturnedOrNoticeByMidnightDeadline := true, acceptedPaidOrReturnedInAllowedTime := true, itemAmountCents := 50000} == 0)

-- depositary bank not settled but acted by deadline: not accountable (P02): settlement prong applies only when not also depositary bank
#guard (accountableCents {isAlsoDepositaryBank := true, settledByMidnightOfReceiptDay := false, paidReturnedOrNoticeByMidnightDeadline := true, acceptedPaidOrReturnedInAllowedTime := true, itemAmountCents := 50000} == 0)

-- depositary bank missed midnight deadline (P02): whether or not also depositary bank
#guard (accountableCents {isAlsoDepositaryBank := true, settledByMidnightOfReceiptDay := true, paidReturnedOrNoticeByMidnightDeadline := false, itemAmountCents := 50000} == 50000)

-- demand item not properly payable, missed deadline (P02): whether properly payable or not
#guard (accountableCents {isProperlyPayable := false, itemAmountCents := 77777} == 77777)

-- documentary draft, properly payable, not accepted/paid/returned in time (P02 P03): documentary draft falls under (2)
#guard (accountableCents {isDocumentaryDraft := true, isProperlyPayable := true, acceptedPaidOrReturnedInAllowedTime := false, itemAmountCents := 50000} == 50000)

-- documentary draft returned in allowed time: not accountable despite missing midnight steps (P02 P03): (1) excludes documentary drafts; (2) met
#guard (accountableCents {isDocumentaryDraft := true, isProperlyPayable := true, acceptedPaidOrReturnedInAllowedTime := true, itemAmountCents := 50000} == 0)

-- documentary draft not properly payable (P03): (2) only properly payable items
#guard (accountableCents {isDocumentaryDraft := true, isProperlyPayable := false, acceptedPaidOrReturnedInAllowedTime := false, itemAmountCents := 50000} == 0)

-- non-demand properly payable, no timely action (P03): (2)
#guard (accountableCents {isDemandItem := false, isProperlyPayable := true, acceptedPaidOrReturnedInAllowedTime := false, itemAmountCents := 123456} == 123456)

-- non-demand accepted in time (P03): (2) unless accepted or paid or returned
#guard (accountableCents {isDemandItem := false, isProperlyPayable := true, acceptedPaidOrReturnedInAllowedTime := true, itemAmountCents := 123456} == 0)

-- non-demand not properly payable (P03): (2) only properly payable
#guard (accountableCents {isDemandItem := false, isProperlyPayable := false, acceptedPaidOrReturnedInAllowedTime := false, itemAmountCents := 123456} == 0)

-- presentment warranty breach defense (P04): subject to defense
#guard (accountableCents {breachOfPresentmentWarranty := true, itemAmountCents := 50000} == 0)

-- fraud defense (P04): subject to defense
#guard (accountableCents {presentedToDefraudBank := true, itemAmountCents := 50000} == 0)

-- non-demand with breach defense (P03 P04): defense
#guard (accountableCents {isDemandItem := false, breachOfPresentmentWarranty := true, itemAmountCents := 50000} == 0)

-- not presented and received (P01): (a) requires presentment and receipt
#guard (accountableCents {presentedAndReceived := false, itemAmountCents := 50000} == 0)

-- documentary draft with fraud defense (P03 P04): defense
#guard (accountableCents {isDocumentaryDraft := true, presentedToDefraudBank := true, itemAmountCents := 50000} == 0)

end CaliforniaLaw.COM.S4302
