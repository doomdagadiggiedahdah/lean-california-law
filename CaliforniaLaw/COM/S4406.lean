/-!
# Commercial Code § 4406

Status: **passed**

## The law

Stats. 2016, Ch. 277, Sec. 3 (AB 2907, 2015-16 session). In force from 2017-01-01.

**P01** (a) A bank that sends or makes available to a customer a statement of account showing payment of items for the account shall either return or make available to the customer the items paid or provide information in the statement of account sufficient to allow the customer to reasonably identify the items paid.

**P02** The statement of account provides sufficient information if the item is described by item number, amount, and date of payment.

**P03** If the bank does not return the items, it shall provide in the statement of account the telephone number that the customer may call to request an item, a substitute check, or a legible copy thereof pursuant to subdivision (b).

**P04** (b) If the items
are not returned to the customer, the person retaining the items shall either retain the items or, if the items are destroyed, maintain the capacity to furnish legible copies of the items until the expiration of seven years after receipt of the items.

**P05** A customer may request an item from the bank that paid the item, and that bank shall provide in a reasonable time either the item or, if the item has been destroyed or is not otherwise obtainable, a legible copy of the item.

**P06** If the paid item requested by a customer was presented as a substitute check, the bank shall provide, in a reasonable time, either the substitute check or, if the substitute check has been destroyed or is not otherwise obtainable, a legible copy of the substitute check.

**P07** A bank shall provide, upon request, and without charge to the customer, at least two items, substitute checks, or legible copies thereof, with respect to each statement of
account sent to the customer.

**P08** (c) If a bank sends or makes available a statement of account or items pursuant to subdivision (a), the customer shall exercise reasonable promptness in examining the statement or the items to determine whether any payment was not authorized because of an alteration of an item or because a purported signature by or on behalf of the customer was not authorized.

**P09** If, based on the statement or items provided, the customer should reasonably have discovered the unauthorized payment, the customer shall promptly notify the bank of the relevant facts.

**P10** (d) If the bank proves that the customer failed, with respect to an item, to comply with the duties imposed on the customer by subdivision (c), the customer is precluded from asserting any of the following
against the bank:

**P11** (1) The customer’s unauthorized signature or any alteration on the item if the bank also proves that it suffered a loss by reason of the failure.

**P12** (2) The customer’s unauthorized signature or alteration by the same wrongdoer on any other item paid in good faith by the bank if the payment was made before the bank received notice from the customer of the unauthorized signature or alteration and after the customer had been afforded a reasonable period of time, not exceeding 30 days, in which to examine the item or statement of account and notify the bank.

**P13** (e) If subdivision (d) applies and the customer proves that the bank failed to exercise ordinary care in paying the item and that the failure
contributed to loss, the loss is allocated between the customer precluded and the bank asserting the preclusion according to the extent to which the failure of the customer to comply with subdivision (c) and the failure of the bank to exercise ordinary care contributed to the loss.

**P14** If the customer proves that the bank did not pay the item in good faith, the preclusion under subdivision (d) does not apply.

**P15** (f) Without regard to care or lack of care of either the customer or the bank, a customer who does not within one year after the statement or items are made available to the customer (subdivision (a)) discover and report the customer’s unauthorized signature on or any alteration on the item is precluded from asserting against the bank the unauthorized signature or alteration.

**P16** If there is a preclusion under this subdivision, the payer bank may not
recover for breach of warranty under Section 4208 with respect to the unauthorized signature or alteration to which the preclusion applies.

**P17** (g) As used in this section, “substitute check” shall have the same meaning as used in Section 229.2 of Title 12 of the Code of Federal Regulations.
-/

/-!
## Choices made where the text is open

- Header problem: freeCopiesOwed takes a CopyCase, but the list of facts declares CopyCase after the FILL for freeCopiesOwed, so the signature cannot compile in that place. I left the header text unchanged and put the definition after CopyCase. Please confirm or fix the header order.
- Subd. (f) one-year bar is applied before (d)/(e); I read the bad-faith carve-out as only switching off (d) preclusion, not (f). Confirm.
- If the bank sent no statement, I return notPrecluded, because (c)-(f) are triggered by a statement or items made available.
- The (e) bad-faith carve-out ("preclusion under subdivision (d) does not apply") is applied to both first items and later items.
- Whether the (d)(2) good-faith element and the (e) customer-proves-bad-faith are one question or two is unclear; I apply both.
- The loss shares under (e) are not computed (a court decides).
- Header gap: no field says whether the unauthorized signature/alteration is by the same wrongdoer as the first item; isFirstItem is the only marker.
- P05/P06 "reasonable time" and P01-P04 bank duties are not modelled (no fields).
- P07 "at least two": I return min(requested, 2); the bank could owe more, but the section sets no larger number.
- No statement or items made available and not reported within one year: whether the one-year bar of (f) can apply when nothing was made available.
- Not reported within one year but customer proved the bank paid in bad faith: whether "without regard to care" also overrides bad faith.
-/

/-!
## Points a checker marked as unclear or missing

- P07 'at least two' is modelled as min(requested, 2) owed free; a floor of two is consistent with that.
- The (f) one-year bar is checked before the bad-faith and allocation rules; this is consistent with P14 switching off only the (d) preclusion and with P15 'without regard to care'.
- P12 needs the later item to be by the 'same wrongdoer'; isFirstItem = false assumes this without a field.
-/

namespace CaliforniaLaw.COM.S4406

/-- Outcome of the customer's attempt to assert an unauthorized signature or alteration against the bank. -/
inductive Outcome where
  /-- Customer is precluded from asserting it against the bank (P10-P12, P15). -/
  | precluded
  /-- Customer is not precluded. -/
  | notPrecluded
  /-- Preclusion applies under (d) but loss is split between customer and bank according to contribution of each (P13); the shares are for a court, not computed here. -/
  | lossAllocated
  deriving DecidableEq, Repr

/-- Facts about one item paid on the customer's account with an unauthorized signature or alteration, and one statement of account. -/
structure Case where
  /-- True if the bank sent or made available a statement of account showing payment of items (P01, P15). -/
  statementProvided : Bool := true
  /-- True if the customer failed to exercise reasonable promptness in examining, or failed to promptly notify the bank of an unauthorized payment that should reasonably have been discovered (P08-P09). -/
  customerFailedDuty : Bool := false
  /-- True if the bank proved the customer's failure (P10). -/
  bankProvedFailure : Bool := false
  /-- True if this item is the first item with the unauthorized signature/alteration itself, rather than a later item by the same wrongdoer (P11-P12). -/
  isFirstItem : Bool := true
  /-- True if the bank proved it suffered a loss by reason of the customer's failure (P11). Needed for the first item. -/
  bankProvedLoss : Bool := false
  /-- For a later item by the same wrongdoer: true if paid before the bank received the customer's notice and after the customer had a reasonable period, not over 30 days, to examine and notify (P12). -/
  paidAfterReasonablePeriodBeforeNotice : Bool := false
  /-- For a later item by the same wrongdoer: true if the bank paid it in good faith (P12). -/
  paidInGoodFaith : Bool := true
  /-- True if the customer proved the bank did not pay the item in good faith (P14). -/
  customerProvedBadFaith : Bool := false
  /-- True if the customer proved the bank failed to exercise ordinary care in paying the item and that failure contributed to loss (P13). -/
  customerProvedBankCareFailureContributed : Bool := false
  /-- True if the customer discovered and reported the unauthorized signature or alteration within one year after the statement or items were made available (P15). -/
  reportedWithinOneYear : Bool := true
  deriving DecidableEq, Repr

-- Helper for (d)(1) and (d)(2): what the bank must additionally show.
-- (d)(1) "if the bank also proves that it suffered a loss by reason of the failure" (first item).
-- (d)(2) later item "paid in good faith by the bank if the payment was made before the bank
--        received notice ... and after the customer had been afforded a reasonable period of
--        time, not exceeding 30 days".
def dElementsMet (c : Case) : Bool :=
  if c.isFirstItem then c.bankProvedLoss
  else c.paidAfterReasonablePeriodBeforeNotice && c.paidInGoodFaith

/-- Whether the customer is precluded from asserting the unauthorized signature or alteration against the bank under (d)-(f). The one-year bar in (f) applies regardless of care. Does not cover warranty recovery details or the amount of any allocation. -/
-- (f) "Without regard to care or lack of care of either the customer or the bank, a customer who
--     does not within one year after the statement ... discover and report ... is precluded"
--     -> checked first; bad faith (e) only switches off "the preclusion under subdivision (d)".
-- (d) "If the bank proves that the customer failed ... the customer is precluded ..."
-- (e) "If the customer proves that the bank did not pay the item in good faith, the preclusion
--     under subdivision (d) does not apply." and, if the customer proves lack of ordinary care
--     that contributed to loss, "the loss is allocated".
def preclusion (c : Case) : Outcome :=
  if !c.statementProvided then Outcome.notPrecluded
  else if !c.reportedWithinOneYear then Outcome.precluded
  else if !(c.customerFailedDuty && c.bankProvedFailure) then Outcome.notPrecluded
  else if c.customerProvedBadFaith then Outcome.notPrecluded
  else if !(dElementsMet c) then Outcome.notPrecluded
  else if c.customerProvedBankCareFailureContributed then Outcome.lossAllocated
  else Outcome.precluded

/-- Facts about copy requests for one statement of account. -/
structure CopyCase where
  /-- Number of items (or substitute checks or copies) the customer requested for this statement (P05-P07). -/
  itemsRequested : Nat := 0
  deriving DecidableEq, Repr

/-- Number of items, substitute checks or legible copies the bank must provide free of charge on request, for one statement of account where the items were not returned: at least two per statement, capped by the number requested (P07). Unit: count. -/
-- (b) "A bank shall provide, upon request, and without charge to the customer, at least two
--     items, substitute checks, or legible copies thereof, with respect to each statement of
--     account sent to the customer." -> two, or fewer if fewer were requested.
-- NOTE: in the list of facts this definition stands before CopyCase, which would not compile, so it
-- is placed after CopyCase (see the open points above).
def freeCopiesOwed (c : CopyCase) : Nat :=
  Nat.min c.itemsRequested 2

#guard preclusion {} == Outcome.notPrecluded
#guard preclusion { customerFailedDuty := true } == Outcome.notPrecluded
#guard preclusion { customerFailedDuty := true, bankProvedFailure := true } == Outcome.notPrecluded
#guard preclusion { customerFailedDuty := true, bankProvedFailure := true, bankProvedLoss := true } == Outcome.precluded
#guard preclusion { customerFailedDuty := true, bankProvedFailure := true, bankProvedLoss := true, customerProvedBankCareFailureContributed := true } == Outcome.lossAllocated
#guard preclusion { customerFailedDuty := true, bankProvedFailure := true, bankProvedLoss := true, customerProvedBadFaith := true } == Outcome.notPrecluded
#guard preclusion { customerFailedDuty := true, bankProvedFailure := true, isFirstItem := false, paidAfterReasonablePeriodBeforeNotice := true } == Outcome.precluded
#guard preclusion { customerFailedDuty := true, bankProvedFailure := true, isFirstItem := false, paidAfterReasonablePeriodBeforeNotice := true, paidInGoodFaith := false } == Outcome.notPrecluded
#guard preclusion { customerFailedDuty := true, bankProvedFailure := true, isFirstItem := false } == Outcome.notPrecluded
#guard preclusion { reportedWithinOneYear := false } == Outcome.precluded
#guard preclusion { reportedWithinOneYear := false, customerProvedBadFaith := true, customerProvedBankCareFailureContributed := true } == Outcome.precluded
#guard preclusion { reportedWithinOneYear := false, statementProvided := false } == Outcome.notPrecluded
#guard freeCopiesOwed { itemsRequested := 0 } == 0
#guard freeCopiesOwed { itemsRequested := 1 } == 1
#guard freeCopiesOwed { itemsRequested := 2 } == 2
#guard freeCopiesOwed { itemsRequested := 3 } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- customer complied, reported in time (P10 P15): no failure, reported within a year
#guard (preclusion {} == Outcome.notPrecluded)

-- first item, failure and loss proved (P10 P11): (d)(1)
#guard (preclusion {customerFailedDuty := true, bankProvedFailure := true, isFirstItem := true, bankProvedLoss := true} == Outcome.precluded)

-- first item, loss not proved (P11): bank must also prove loss
#guard (preclusion {customerFailedDuty := true, bankProvedFailure := true, isFirstItem := true, bankProvedLoss := false} == Outcome.notPrecluded)

-- failure not proved by bank (P10): bank must prove failure
#guard (preclusion {customerFailedDuty := true, bankProvedFailure := false, bankProvedLoss := true} == Outcome.notPrecluded)

-- later item, good faith, after reasonable period (P12): (d)(2)
#guard (preclusion {customerFailedDuty := true, bankProvedFailure := true, isFirstItem := false, paidAfterReasonablePeriodBeforeNotice := true, paidInGoodFaith := true} == Outcome.precluded)

-- later item, paid within reasonable period or after notice (P12): timing condition not met
#guard (preclusion {customerFailedDuty := true, bankProvedFailure := true, isFirstItem := false, paidAfterReasonablePeriodBeforeNotice := false, paidInGoodFaith := true} == Outcome.notPrecluded)

-- later item, not paid in good faith (P12): good-faith payment required
#guard (preclusion {customerFailedDuty := true, bankProvedFailure := true, isFirstItem := false, paidAfterReasonablePeriodBeforeNotice := true, paidInGoodFaith := false} == Outcome.notPrecluded)

-- first item precluded, bank lacked ordinary care (P13): (e) comparative allocation
#guard (preclusion {customerFailedDuty := true, bankProvedFailure := true, bankProvedLoss := true, customerProvedBankCareFailureContributed := true} == Outcome.lossAllocated)

-- later item precluded, bank lacked ordinary care (P12 P13): (e)
#guard (preclusion {customerFailedDuty := true, bankProvedFailure := true, isFirstItem := false, paidAfterReasonablePeriodBeforeNotice := true, customerProvedBankCareFailureContributed := true} == Outcome.lossAllocated)

-- first item, bad faith proved (P14): preclusion under (d) does not apply
#guard (preclusion {customerFailedDuty := true, bankProvedFailure := true, bankProvedLoss := true, customerProvedBadFaith := true} == Outcome.notPrecluded)

-- bad faith and lack of care both proved (P13 P14): no (d) preclusion, so nothing to allocate
#guard (preclusion {customerFailedDuty := true, bankProvedFailure := true, bankProvedLoss := true, customerProvedBadFaith := true, customerProvedBankCareFailureContributed := true} == Outcome.notPrecluded)

-- not reported within one year (P15): (f) absolute bar
#guard (preclusion {reportedWithinOneYear := false} == Outcome.precluded)

-- not reported within a year, bank lacked care (P15): without regard to care
#guard (preclusion {reportedWithinOneYear := false, customerProvedBankCareFailureContributed := true} == Outcome.precluded)

-- not reported within a year, first item, no bank loss (P15): (f) does not need (d) conditions
#guard (preclusion {reportedWithinOneYear := false, customerFailedDuty := true, bankProvedFailure := true, bankProvedLoss := false} == Outcome.precluded)

-- copies: none requested (P07): capped by number requested
#guard (freeCopiesOwed ({itemsRequested := 0} : CopyCase) == 0)

-- copies: one requested (P07): below two
#guard (freeCopiesOwed ({itemsRequested := 1} : CopyCase) == 1)

-- copies: two requested (P07): at the limit
#guard (freeCopiesOwed ({itemsRequested := 2} : CopyCase) == 2)

-- copies: three requested (P07): at least two free per statement
#guard (freeCopiesOwed ({itemsRequested := 3} : CopyCase) == 2)

-- copies: ten requested (P07): two free per statement
#guard (freeCopiesOwed ({itemsRequested := 10} : CopyCase) == 2)

end CaliforniaLaw.COM.S4406
