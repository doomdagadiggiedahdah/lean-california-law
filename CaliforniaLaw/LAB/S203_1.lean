/-!
# Labor Code § 203.1

Status: **passed**

## The law

Stats. 2019, Ch. 700, Sec. 3.5 (SB 286, 2019-20 session). In force from 2020-01-01.

**P01** If an employer pays an employee in the regular course of employment or in accordance with Section 201, 201.3, 201.5, 201.6, 201.7, 201.8, or 202 any wages or fringe benefits, or both, by check, draft or voucher, which check, draft or voucher is subsequently refused payment because the employer or maker has no account with the bank, institution, or person on which the instrument is drawn, or has insufficient funds in the account upon which the instrument is drawn at the time of its presentation, so long as the same is presented within 30 days of receipt by the employee of the check, draft or
voucher, those wages or fringe benefits, or both, shall continue as a penalty from the due date thereof at the same rate until paid or until an action therefor is commenced.

**P02** However, those wages and fringe benefits shall not continue for more than 30 days and this penalty shall not apply if the employer can establish to the satisfaction of the Labor Commissioner or an appropriate court of law that the violation of this section was unintentional.

**P03** This penalty also shall not apply in any case in which an employee recovers the service charge authorized by Section 1719 of the Civil Code in an action brought by the employee thereunder.
-/

/-!
## Choices made where the text is open

- "Within 30 days of receipt" is read as including day 30 (30 qualifies, 31 does not).
- The 30-day cap in P02 is read as a cap on the number of penalty days, whatever the delay.
- The 1719 exception (P03) is read as removing the whole penalty, not just a credit.
- "Unintentional" is a court or Labor Commissioner finding, taken as a yes/no input.
- "Until paid or until an action is commenced" is taken from the header field as whichever comes first.
- Presentation exactly 30 days after receipt: whether "within 30 days" includes day 30 is not settled by the text.
- Presentation on day 0 combined with other edge facts is fine, but whether day counts are inclusive of the receipt day is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- 'presented within 30 days of receipt' is read as inclusive of day 30; a fair reading.
- paidByInstrumentInRegularOrFinalPay folds together the payment method (check, draft, voucher) and the payment context (regular course or Sections 201, 201.3, 201.5, 201.6, 201.7, 201.8, 202) into one Bool.
-/

namespace CaliforniaLaw.LAB.S203_1

/-- A dishonored wage payment. -/
structure Case where
  /-- Employer paid wages/fringe benefits by check, draft or voucher in the regular course of employment or under Section 201, 201.3, 201.5, 201.6, 201.7, 201.8 or 202 (P01). -/
  paidByInstrumentInRegularOrFinalPay : Bool := false
  /-- The instrument was refused payment because the maker has no account at the drawee, or insufficient funds at presentation (P01). -/
  refusedForNoAccountOrInsufficientFunds : Bool := false
  /-- Days from the employee's receipt of the instrument to its presentation (P01). -/
  daysReceiptToPresentation : Nat := 0
  /-- Days from the original due date until the wages are paid or an action is commenced, whichever is first (P01). -/
  daysDueUntilPaidOrActionCommenced : Nat := 0
  /-- Daily rate of the unpaid wages and fringe benefits in cents (P01). -/
  dailyRateCents : Nat := 0
  /-- Employer established, to the satisfaction of the Labor Commissioner or court, that the violation was unintentional (P02). -/
  employerShowsUnintentional : Bool := false
  /-- The employee recovered the service charge under Civil Code Section 1719 in an action under it (P03). -/
  employeeRecoveredCivil1719Charge : Bool := false
  deriving DecidableEq, Repr

/-- Number of days the wage penalty runs from the due date: 0 if the conditions are not met, the violation was unintentional (P02), or the 1719 charge was recovered (P03); otherwise days until paid or action commenced, at most 30 (P02). -/
-- P01: "so long as the same is presented within 30 days of receipt by the employee ... those
-- wages or fringe benefits ... shall continue as a penalty from the due date thereof at the same
-- rate until paid or until an action therefor is commenced."
-- P02: "those wages and fringe benefits shall not continue for more than 30 days and this penalty
-- shall not apply if the employer can establish ... that the violation of this section was unintentional."
-- P03: "This penalty also shall not apply in any case in which an employee recovers the service
-- charge authorized by Section 1719"
-- Reading: "within 30 days" includes day 30.
def penaltyDays (c : Case) : Nat :=
  if c.paidByInstrumentInRegularOrFinalPay && c.refusedForNoAccountOrInsufficientFunds &&
      decide (c.daysReceiptToPresentation ≤ 30) && !c.employerShowsUnintentional &&
      !c.employeeRecoveredCivil1719Charge
  then Nat.min c.daysDueUntilPaidOrActionCommenced 30 else 0

/-- Penalty in cents: penaltyDays times the daily rate (P01). -/
def penaltyCents (c : Case) : Nat :=
  penaltyDays c * c.dailyRateCents

#guard penaltyDays { paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 10 } == 10
#guard penaltyDays { paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 30 } == 30
#guard penaltyDays { paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 31 } == 30
#guard penaltyDays { paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 29 } == 29
#guard penaltyDays { paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysReceiptToPresentation := 30, daysDueUntilPaidOrActionCommenced := 5 } == 5
#guard penaltyDays { paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysReceiptToPresentation := 31, daysDueUntilPaidOrActionCommenced := 5 } == 0
#guard penaltyDays { paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 5, employerShowsUnintentional := true } == 0
#guard penaltyDays { paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 5, employeeRecoveredCivil1719Charge := true } == 0
#guard penaltyDays { refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 5 } == 0
#guard penaltyCents { paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 40, dailyRateCents := 2000 } == 60000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic 10 days (P01): continues until paid
#guard (penaltyDays {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysReceiptToPresentation := 5, daysDueUntilPaidOrActionCommenced := 10, dailyRateCents := 2000} == 10)

-- basic 10 days cents (P01): 10 x 2000
#guard (penaltyCents {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysReceiptToPresentation := 5, daysDueUntilPaidOrActionCommenced := 10, dailyRateCents := 2000} == 20000)

-- 29 days (P01 P02): under cap
#guard (penaltyDays {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 29, dailyRateCents := 100} == 29)

-- exactly 30 days (P02): not more than 30 allows 30
#guard (penaltyDays {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 30, dailyRateCents := 100} == 30)

-- 31 days capped (P02): capped at 30
#guard (penaltyDays {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 31, dailyRateCents := 100} == 30)

-- 90 days capped cents (P01 P02): 30 x 15000
#guard (penaltyCents {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 90, dailyRateCents := 15000} == 450000)

-- presented day 29 (P01): within 30 days
#guard (penaltyDays {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysReceiptToPresentation := 29, daysDueUntilPaidOrActionCommenced := 12, dailyRateCents := 100} == 12)

-- presented day 31 (P01): not presented within 30 days
#guard (penaltyDays {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysReceiptToPresentation := 31, daysDueUntilPaidOrActionCommenced := 12, dailyRateCents := 100} == 0)

-- presented day 31 cents (P01): no penalty
#guard (penaltyCents {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysReceiptToPresentation := 31, daysDueUntilPaidOrActionCommenced := 12, dailyRateCents := 100} == 0)

-- not refused for funds (P01): requires refusal for no account/insufficient funds
#guard (penaltyDays {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := false, daysDueUntilPaidOrActionCommenced := 12, dailyRateCents := 100} == 0)

-- not paid by instrument (P01): requires payment by check/draft/voucher
#guard (penaltyDays {paidByInstrumentInRegularOrFinalPay := false, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 12, dailyRateCents := 100} == 0)

-- unintentional (P02): penalty shall not apply
#guard (penaltyDays {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 12, dailyRateCents := 100, employerShowsUnintentional := true} == 0)

-- unintentional cents (P02): penalty shall not apply
#guard (penaltyCents {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 40, dailyRateCents := 100, employerShowsUnintentional := true} == 0)

-- 1719 recovered (P03): penalty shall not apply
#guard (penaltyDays {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 12, dailyRateCents := 100, employeeRecoveredCivil1719Charge := true} == 0)

-- 1719 recovered cents (P03): penalty shall not apply
#guard (penaltyCents {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 12, dailyRateCents := 100, employeeRecoveredCivil1719Charge := true} == 0)

-- 30 days cents (P01 P02): 30 x 333
#guard (penaltyCents {paidByInstrumentInRegularOrFinalPay := true, refusedForNoAccountOrInsufficientFunds := true, daysDueUntilPaidOrActionCommenced := 30, dailyRateCents := 333} == 9990)

end CaliforniaLaw.LAB.S203_1
