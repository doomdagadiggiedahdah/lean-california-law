/-!
# Labor Code § 201.7

Status: **passed**

## The law

Stats. 1980, Ch. 440. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** An employer who lays off an employee or a group of employees engaged in the business of oil drilling shall be deemed to have made immediate payment within the meaning of Section 201 if the wages of such employees are paid within such reasonable time as may be necessary for computation or payment thereof; provided, however, that such reasonable time shall not exceed 24 hours after discharge excluding Saturdays, Sundays, and holidays; and provided further, such payment may be mailed and the date of mailing is the date of payment.

**P02** The Legislature finds and determines that special provision must be made for the payment of wages on discharge of employees engaged in oil drilling because their employment at various locations is often far removed from the employer’s principal administrative offices, which makes the computation and payment of wages on an immediate basis unduly burdensome.
-/

/-!
## Choices made where the text is open

- "Reasonable time" is a court question; it is a single yes/no input in the header and is required in addition to the 24-hour cap.
- "24 hours ... excluding Saturdays, Sundays, and holidays" is taken as the header's pre-computed hour count; exactly 24 hours counts as within the limit.
- For mailed payment, the hour count is assumed to be measured to the mailing time, so no extra rule for mail is needed.
- Which days are "holidays" is not defined in this section; the header's count is trusted.
-/

/-!
## Points a checker marked as unclear or missing

- The hours are given already computed, with Saturdays, Sundays, and holidays excluded and measured to the mailing date when paid by mail. The code does not check that exclusion or the mailing rule itself.
-/

namespace CaliforniaLaw.LAB.S201_7

/-- Final wage payment to a laid-off employee (P01). -/
structure Case where
  /-- The employee is engaged in the business of oil drilling (P01). -/
  oilDrillingEmployee : Bool := false
  /-- The employee was laid off (discharged) by the employer (P01). -/
  laidOff : Bool := false
  /-- Hours from discharge until wages were paid (or mailed, if paid by mail), EXCLUDING Saturdays, Sundays and holidays; none if unpaid (P01). -/
  hoursUntilPaymentExcludingWeekendsHolidays : Option Nat := none
  /-- Payment was made by mail; the mailing date is then the payment date (P01). -/
  paidByMail : Bool := false
  /-- The time taken was within a reasonable time as necessary for computation or payment (P01). Judgment question, one yes/no. -/
  timeWasReasonableForComputation : Bool := false
  deriving DecidableEq, Repr

/-- True if the wages are deemed immediately paid within the meaning of Section 201: oil-drilling layoff, paid
(or mailed) within a reasonable time not exceeding 24 hours after discharge excluding Saturdays, Sundays and holidays (P01).
False means this section does not deem payment immediate; it does not itself say a penalty is owed. -/
-- "shall be deemed to have made immediate payment ... if the wages of such employees are paid within
-- such reasonable time as may be necessary for computation or payment thereof; provided, however,
-- that such reasonable time shall not exceed 24 hours after discharge excluding Saturdays, Sundays,
-- and holidays; and provided further, such payment may be mailed and the date of mailing is the date of payment."
-- Both the reasonableness test and the 24-hour cap must hold. The hours field already is measured to
-- the mailing time when paid by mail, so paidByMail needs no extra handling.
def deemedImmediatePayment (c : Case) : Bool :=
  c.oilDrillingEmployee && c.laidOff && c.timeWasReasonableForComputation &&
    (match c.hoursUntilPaymentExcludingWeekendsHolidays with
     | some h => decide (h ≤ 24)
     | none => false)

#guard deemedImmediatePayment { oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 24, timeWasReasonableForComputation := true } == true
#guard deemedImmediatePayment { oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 25, timeWasReasonableForComputation := true } == false
#guard deemedImmediatePayment { oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 23, timeWasReasonableForComputation := true } == true
#guard deemedImmediatePayment { oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 0, timeWasReasonableForComputation := true } == true
#guard deemedImmediatePayment { oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 10, timeWasReasonableForComputation := false } == false
#guard deemedImmediatePayment { oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := none, timeWasReasonableForComputation := true } == false
#guard deemedImmediatePayment { oilDrillingEmployee := false, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 5, timeWasReasonableForComputation := true } == false
#guard deemedImmediatePayment { oilDrillingEmployee := true, laidOff := false, hoursUntilPaymentExcludingWeekendsHolidays := some 5, timeWasReasonableForComputation := true } == false
#guard deemedImmediatePayment { oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 20, paidByMail := true, timeWasReasonableForComputation := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- paid at exactly 24 hours (P01): shall not exceed 24 hours
#guard (deemedImmediatePayment {oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 24, timeWasReasonableForComputation := true} == true)

-- paid at 23 hours (P01): under 24
#guard (deemedImmediatePayment {oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 23, timeWasReasonableForComputation := true} == true)

-- paid at 25 hours (P01): exceeds 24 hours
#guard (deemedImmediatePayment {oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 25, timeWasReasonableForComputation := true} == false)

-- paid at 0 hours (P01): within reasonable time and 24 hours
#guard (deemedImmediatePayment {oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 0, timeWasReasonableForComputation := true} == true)

-- mailed at 24 hours (P01): date of mailing is the date of payment
#guard (deemedImmediatePayment {oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 24, paidByMail := true, timeWasReasonableForComputation := true} == true)

-- mailed at 25 hours (P01): mailing later than 24 hours
#guard (deemedImmediatePayment {oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 25, paidByMail := true, timeWasReasonableForComputation := true} == false)

-- unpaid (P01): wages not paid
#guard (deemedImmediatePayment {oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := (none : Option Nat), timeWasReasonableForComputation := true} == false)

-- within 24 hours but unreasonable delay (P01): must be paid within such reasonable time as necessary
#guard (deemedImmediatePayment {oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 20, timeWasReasonableForComputation := false} == false)

-- reasonable but over 24 hours (P01): reasonable time shall not exceed 24 hours
#guard (deemedImmediatePayment {oilDrillingEmployee := true, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 30, timeWasReasonableForComputation := true} == false)

-- not oil drilling (P01): only oil drilling employees
#guard (deemedImmediatePayment {oilDrillingEmployee := false, laidOff := true, hoursUntilPaymentExcludingWeekendsHolidays := some 10, timeWasReasonableForComputation := true} == false)

-- not laid off (P01): only applies on layoff
#guard (deemedImmediatePayment {oilDrillingEmployee := true, laidOff := false, hoursUntilPaymentExcludingWeekendsHolidays := some 10, timeWasReasonableForComputation := true} == false)

-- defaults (P01): not oil drilling, not laid off
#guard (deemedImmediatePayment {hoursUntilPaymentExcludingWeekendsHolidays := some 10} == false)

-- unpaid and unreasonable (P01): nothing paid
#guard (deemedImmediatePayment {oilDrillingEmployee := true, laidOff := true} == false)

end CaliforniaLaw.LAB.S201_7
