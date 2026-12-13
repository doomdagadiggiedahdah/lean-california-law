/-!
# Vehicle Code § 21062

Status: **passed**

## The law

Stats. 1986, Ch. 304, Sec. 4. In force from 1987-07-01.

**P01** The arresting officer shall, before the end of the next working day, transmit, or cause to be transmitted, a legible copy of the notice of reexamination to the Department of Motor Vehicles, and the department shall enter the record of the notice in the driver’s license record maintained by electronic recording and storage media by the department within five working days of its receipt.
-/

/-!
## Choices made where the text is open

- "Within five working days of its receipt": I count receipt day number + 5 (day of receipt is day 0). Confirm this is the intended counting.
- The legibility of the copy is not modelled (no fact in the header).
- "Within five working days of its receipt" could count the receipt day as day one (deadline receipt + 4) or start counting the day after (receipt + 5); the header picks + 5, so answers only use that convention and no case tests the receipt-day-counts reading.
- The section does not say what happens if the officer or the DMV misses its deadline, so there are no cases about that.
-/

/-!
## Points a checker marked as unclear or missing

- The working-day numbering convention (a non-working day takes the number of the preceding working day) makes 'next working day' equal to n+1 and 'within five working days of receipt' equal to receipt+5. Both are fair readings.
- Legibility of the copy, and whether the officer transmitted it or caused it to be transmitted, are not modeled. The code gives deadlines only.
-/

namespace CaliforniaLaw.VEH.S21062

/-- Facts about a notice of reexamination (VEH 21062). Working days are counted as a running total: the number of a date is the count of working days up to and including that date. A date that is not a working day (weekend, holiday) gets the same number as the preceding working day. -/
structure Case where
  /-- P01: working-day number of the date the notice was issued by the arresting officer. If issued on a non-working day, the number of the preceding working day (so the next working day is this number + 1). -/
  noticeWorkingDay : Nat := 0
  /-- P01: working-day number of the date the DMV received the copy, by the same convention. -/
  dmvReceiptWorkingDay : Nat := 0
  deriving DecidableEq, Repr

/-- Working-day number by which the officer must transmit the copy to the DMV: the end of the next working day after issuance (P01), i.e. noticeWorkingDay + 1. Does NOT cover consequences of lateness. -/
-- "The arresting officer shall, before the end of the next working day, transmit, or cause
-- to be transmitted, a legible copy of the notice of reexamination to the Department of
-- Motor Vehicles"
def officerTransmitDeadline (c : Case) : Nat :=
  c.noticeWorkingDay + 1

/-- Working-day number by which the DMV must enter the record: within five working days of receipt (P01), i.e. dmvReceiptWorkingDay + 5. Does NOT cover consequences of lateness. -/
-- "the department shall enter the record of the notice in the driver's license record
-- maintained by electronic recording and storage media by the department within five
-- working days of its receipt."
def dmvEntryDeadline (c : Case) : Nat :=
  c.dmvReceiptWorkingDay + 5

#guard officerTransmitDeadline ({} : Case) == 1
#guard officerTransmitDeadline ({ noticeWorkingDay := 10 } : Case) == 11
#guard officerTransmitDeadline ({ noticeWorkingDay := 99 } : Case) == 100
#guard officerTransmitDeadline ({ noticeWorkingDay := 10, dmvReceiptWorkingDay := 50 } : Case) == 11
#guard dmvEntryDeadline ({} : Case) == 5
#guard dmvEntryDeadline ({ dmvReceiptWorkingDay := 10 } : Case) == 15
#guard dmvEntryDeadline ({ dmvReceiptWorkingDay := 100 } : Case) == 105
#guard dmvEntryDeadline ({ noticeWorkingDay := 3, dmvReceiptWorkingDay := 4 } : Case) == 9

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- officer: notice on working day 0 (P01): end of the next working day after day 0 is day 1
#guard (officerTransmitDeadline {noticeWorkingDay := 0} == 1)

-- officer: notice on working day 1 (P01): next working day after day 1 is day 2
#guard (officerTransmitDeadline {noticeWorkingDay := 1} == 2)

-- officer: notice on working day 10 (P01): next working day after 10 is 11
#guard (officerTransmitDeadline {noticeWorkingDay := 10} == 11)

-- officer: deadline not same day (P01): deadline is the next working day, not the issue day
#guard (officerTransmitDeadline {noticeWorkingDay := 10} != 10)

-- officer: deadline not two days later (P01): only one working day is allowed
#guard (officerTransmitDeadline {noticeWorkingDay := 10} != 12)

-- officer: large day number (P01): 250 + 1 = 251
#guard (officerTransmitDeadline {noticeWorkingDay := 250} == 251)

-- officer: receipt day irrelevant (P01): officer deadline depends only on issuance; 7 + 1 = 8
#guard (officerTransmitDeadline {noticeWorkingDay := 7, dmvReceiptWorkingDay := 40} == 8)

-- dmv: receipt on working day 0 (P01): five working days after receipt: 0 + 5
#guard (dmvEntryDeadline {dmvReceiptWorkingDay := 0} == 5)

-- dmv: receipt on working day 1 (P01): 1 + 5 = 6
#guard (dmvEntryDeadline {dmvReceiptWorkingDay := 1} == 6)

-- dmv: receipt on working day 12 (P01): 12 + 5 = 17
#guard (dmvEntryDeadline {dmvReceiptWorkingDay := 12} == 17)

-- dmv: not four days (P01): five working days, not four
#guard (dmvEntryDeadline {dmvReceiptWorkingDay := 12} != 16)

-- dmv: not six days (P01): five working days, not six
#guard (dmvEntryDeadline {dmvReceiptWorkingDay := 12} != 18)

-- dmv: notice day irrelevant (P01): DMV deadline counts from receipt, not issuance; 4 + 5 = 9
#guard (dmvEntryDeadline {noticeWorkingDay := 3, dmvReceiptWorkingDay := 4} == 9)

-- dmv: large day number (P01): 300 + 5 = 305
#guard (dmvEntryDeadline {dmvReceiptWorkingDay := 300} == 305)

-- both deadlines together (P01): officer: 20 + 1 = 21; DMV: 21 + 5 = 26
#guard (officerTransmitDeadline {noticeWorkingDay := 20, dmvReceiptWorkingDay := 21} == 21 && dmvEntryDeadline {noticeWorkingDay := 20, dmvReceiptWorkingDay := 21} == 26)

-- late receipt still counts from receipt (P01): DMV period runs from its own receipt, 30 + 5 = 35, even if officer was late
#guard (dmvEntryDeadline {noticeWorkingDay := 5, dmvReceiptWorkingDay := 30} == 35)

end CaliforniaLaw.VEH.S21062
