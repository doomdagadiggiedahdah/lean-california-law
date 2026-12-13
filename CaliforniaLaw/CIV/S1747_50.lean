/-!
# Civil Code § 1747.50

Status: **passed**

## The law

Stats. 1982, Ch. 545, Sec. 9. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** (a) Every card issuer shall correct any billing error made by the card issuer within two complete billing cycles, but in no event later than 90 days, after receiving an inquiry.

**P02** (b) Any card issuer who fails to correct a billing error made by the card issuer within the period prescribed by subdivision (a) shall not be entitled to the amount by which the outstanding balance of the cardholder’s account is greater than the correct balance, nor any interest, finance charges, service charges, or other charges on the obligation giving rise to the billing error.

**P03** (c) Any cardholder who is injured by a willful violation of this section may bring an action for the recovery of damages.

**P04** Judgment may be entered for three times the amount at which actual damages are assessed.

**P05** The cardholder shall be entitled to recover reasonable attorney’s fees and costs incurred in the action.
-/

/-!
## Choices made where the text is open

- Correcting exactly on the deadline day: I treated that as "within" the period (in time). Please confirm.
- "Two complete billing cycles ... but in no event later than 90 days": I read it as the earlier of the two. Please confirm.
- P04 says judgment "may be" entered for three times actual damages, so a court may award less; I model the maximum only.
- P05 (attorney's fees and costs) is not modelled.
- "Willful" is taken as a given fact in the header; what counts as willful is for a court.
- Late correction where the outstanding balance is below the correct balance (whether forfeited amount is 0 or something else).
-/

/-!
## Points a checker marked as unclear or missing

- P05 attorney's fees and costs not modelled.
-/

namespace CaliforniaLaw.CIV.S1747_50

/-- One billing error dispute between a card issuer and a cardholder. All money is in cents, all time in days. -/
structure Case where
  /-- The billing error was made by the card issuer (P01, P02). -/
  errorMadeByIssuer : Bool := true
  /-- Days from the issuer's receipt of the cardholder's inquiry to the end of the second complete billing cycle after receipt (P01). -/
  daysToEndOfSecondCompleteCycle : Nat := 60
  /-- Days from receipt of the inquiry until the issuer corrected the error; none if never corrected (P01, P02). -/
  daysUntilCorrected : Option Nat := none
  /-- Outstanding balance on the cardholder's account, in cents (P02). -/
  outstandingBalanceCents : Nat := 0
  /-- Correct balance of the account, in cents (P02). -/
  correctBalanceCents : Nat := 0
  /-- Interest, finance, service and other charges on the obligation giving rise to the error, in cents (P02). -/
  chargesOnObligationCents : Nat := 0
  /-- The cardholder was injured by a willful violation of this section (P03). -/
  injuredByWillfulViolation : Bool := false
  /-- Actual damages assessed, in cents (P03, P04). -/
  actualDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Latest day, counted in days after receipt of the inquiry, by which the issuer must correct the error: the earlier of the end of two complete billing cycles and 90 days (P01). -/
-- P01: "within two complete billing cycles, but in no event later than 90 days, after
-- receiving an inquiry." The deadline is the earlier (smaller) of the two.
def correctionDeadlineDays (c : Case) : Nat :=
  min c.daysToEndOfSecondCompleteCycle 90

/-- Helper: the issuer corrected the error, and did so no later than the deadline (P01, P02). -/
-- Correcting exactly on the deadline day counts as in time ("within"). Flagged in the open points above.
def correctedInTime (c : Case) : Bool :=
  match c.daysUntilCorrected with
  | some d => decide (d ≤ correctionDeadlineDays c)
  | none => false

/-- Cents of the outstanding balance the issuer is not entitled to (balance above the correct balance) because it failed to correct in time; 0 if corrected in time or no issuer error (P02). Does NOT include the interest and other charges, which are in the next function. -/
-- P02: "shall not be entitled to the amount by which the outstanding balance of the
-- cardholder's account is greater than the correct balance"
def forfeitedBalanceCents (c : Case) : Nat :=
  if c.errorMadeByIssuer && !correctedInTime c then
    c.outstandingBalanceCents - c.correctBalanceCents
  else 0

/-- Cents of interest, finance, service and other charges on the obligation the issuer is not entitled to; 0 if corrected in time or no issuer error (P02). -/
-- P02: "nor any interest, finance charges, service charges, or other charges on the
-- obligation giving rise to the billing error."
def forfeitedChargesCents (c : Case) : Nat :=
  if c.errorMadeByIssuer && !correctedInTime c then c.chargesOnObligationCents else 0

/-- The largest judgment for damages, in cents, that may be entered: three times actual damages if the cardholder was injured by a willful violation, else 0 (P03, P04). Does NOT cover attorney's fees and costs (P05). -/
-- P03: "Any cardholder who is injured by a willful violation of this section may bring an
-- action for the recovery of damages." P04: "Judgment may be entered for three times the
-- amount at which actual damages are assessed."
def maxDamagesJudgmentCents (c : Case) : Nat :=
  if c.injuredByWillfulViolation then 3 * c.actualDamagesCents else 0

#guard correctionDeadlineDays { daysToEndOfSecondCompleteCycle := 60 } == 60
#guard correctionDeadlineDays { daysToEndOfSecondCompleteCycle := 90 } == 90
#guard correctionDeadlineDays { daysToEndOfSecondCompleteCycle := 120 } == 90
#guard forfeitedBalanceCents { daysToEndOfSecondCompleteCycle := 60, daysUntilCorrected := some 60, outstandingBalanceCents := 5000, correctBalanceCents := 3000 } == 0
#guard forfeitedBalanceCents { daysToEndOfSecondCompleteCycle := 60, daysUntilCorrected := some 61, outstandingBalanceCents := 5000, correctBalanceCents := 3000 } == 2000
#guard forfeitedBalanceCents { daysToEndOfSecondCompleteCycle := 120, daysUntilCorrected := some 90, outstandingBalanceCents := 5000, correctBalanceCents := 3000 } == 0
#guard forfeitedBalanceCents { daysToEndOfSecondCompleteCycle := 120, daysUntilCorrected := some 91, outstandingBalanceCents := 5000, correctBalanceCents := 3000 } == 2000
#guard forfeitedBalanceCents { outstandingBalanceCents := 2000, correctBalanceCents := 3000 } == 0
#guard forfeitedBalanceCents { errorMadeByIssuer := false, outstandingBalanceCents := 5000, correctBalanceCents := 3000 } == 0
#guard forfeitedChargesCents { chargesOnObligationCents := 700 } == 700
#guard forfeitedChargesCents { daysUntilCorrected := some 10, chargesOnObligationCents := 700 } == 0
#guard forfeitedChargesCents { errorMadeByIssuer := false, chargesOnObligationCents := 700 } == 0
#guard maxDamagesJudgmentCents { injuredByWillfulViolation := true, actualDamagesCents := 100 } == 300
#guard maxDamagesJudgmentCents { injuredByWillfulViolation := false, actualDamagesCents := 100 } == 0
#guard maxDamagesJudgmentCents { injuredByWillfulViolation := true, actualDamagesCents := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- deadline two cycles 60 days (P01): 60 is earlier than 90
#guard (correctionDeadlineDays {daysToEndOfSecondCompleteCycle := 60} == 60)

-- deadline cycles 89 days (P01): 89 < 90
#guard (correctionDeadlineDays {daysToEndOfSecondCompleteCycle := 89} == 89)

-- deadline cycles 90 days (P01): equal
#guard (correctionDeadlineDays {daysToEndOfSecondCompleteCycle := 90} == 90)

-- deadline cycles 95 days capped (P01): no event later than 90 days
#guard (correctionDeadlineDays {daysToEndOfSecondCompleteCycle := 95} == 90)

-- corrected on deadline day (P01 P02): within the period
#guard (forfeitedBalanceCents {daysToEndOfSecondCompleteCycle := 60, daysUntilCorrected := some 60, outstandingBalanceCents := 150000, correctBalanceCents := 100000, chargesOnObligationCents := 2500} == 0)

-- corrected one day late (P02): 150000 - 100000
#guard (forfeitedBalanceCents {daysToEndOfSecondCompleteCycle := 60, daysUntilCorrected := some 61, outstandingBalanceCents := 150000, correctBalanceCents := 100000, chargesOnObligationCents := 2500} == 50000)

-- charges forfeited when late (P02): nor any interest or charges
#guard (forfeitedChargesCents {daysToEndOfSecondCompleteCycle := 60, daysUntilCorrected := some 61, outstandingBalanceCents := 150000, correctBalanceCents := 100000, chargesOnObligationCents := 2500} == 2500)

-- charges kept when on time (P02): corrected in time
#guard (forfeitedChargesCents {daysToEndOfSecondCompleteCycle := 60, daysUntilCorrected := some 59, outstandingBalanceCents := 150000, correctBalanceCents := 100000, chargesOnObligationCents := 2500} == 0)

-- never corrected (P02): failed to correct
#guard (forfeitedBalanceCents {daysToEndOfSecondCompleteCycle := 60, outstandingBalanceCents := 150000, correctBalanceCents := 100000, chargesOnObligationCents := 2500} == 50000)

-- long cycles, corrected day 90 (P01 P02): within 90 days
#guard (forfeitedBalanceCents {daysToEndOfSecondCompleteCycle := 100, daysUntilCorrected := some 90, outstandingBalanceCents := 150000, correctBalanceCents := 100000} == 0)

-- long cycles, corrected day 91 (P01 P02): later than 90 days even though inside two cycles
#guard (forfeitedBalanceCents {daysToEndOfSecondCompleteCycle := 100, daysUntilCorrected := some 91, outstandingBalanceCents := 150000, correctBalanceCents := 100000} == 50000)

-- long cycles, charges day 91 (P01 P02): late, charges forfeited
#guard (forfeitedChargesCents {daysToEndOfSecondCompleteCycle := 100, daysUntilCorrected := some 91, chargesOnObligationCents := 7300} == 7300)

-- error not by issuer (P02): applies only to issuer's errors
#guard (forfeitedBalanceCents {errorMadeByIssuer := false, daysToEndOfSecondCompleteCycle := 60, outstandingBalanceCents := 150000, correctBalanceCents := 100000, chargesOnObligationCents := 2500} == 0)

-- error not by issuer charges (P02): applies only to issuer's errors
#guard (forfeitedChargesCents {errorMadeByIssuer := false, daysToEndOfSecondCompleteCycle := 60, outstandingBalanceCents := 150000, correctBalanceCents := 100000, chargesOnObligationCents := 2500} == 0)

-- treble damages (P03 P04): 3 x 12345 = 37035
#guard (maxDamagesJudgmentCents {injuredByWillfulViolation := true, actualDamagesCents := 12345} == 37035)

-- no willful violation (P03): action only for willful violation
#guard (maxDamagesJudgmentCents {injuredByWillfulViolation := false, actualDamagesCents := 12345} == 0)

-- willful, zero damages (P04): 3 x 0
#guard (maxDamagesJudgmentCents {injuredByWillfulViolation := true, actualDamagesCents := 0} == 0)

end CaliforniaLaw.CIV.S1747_50
