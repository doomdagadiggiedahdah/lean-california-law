/-!
# Labor Code § 1402

Status: **passed**

## The law

Stats. 2002, Ch. 780, Sec. 1 (AB 2957, 2001-02 session). In force from 2003-01-01.

**P01** (a) An employer who fails to give notice as required by paragraph (1) of subdivision (a) of Section 1401 before ordering a mass layoff, relocation, or termination is liable to each employee entitled to notice who lost his or her employment for:

**P02** (1) Back pay at the average regular rate of compensation received by the employee during the last three years of his or her employment, or the employee’s final rate of compensation, whichever is higher.

**P03** (2) The value of the cost of any benefits to which the employee would have been entitled had his or her employment not been lost, including the cost of any medical expenses incurred by the employee that would have been covered under an employee benefit plan.

**P04** (b) Liability under this section is calculated for the period of the employer’s violation, up to a maximum of 60 days, or one-half the number of days that the employee was employed by the employer, whichever period is smaller.

**P05** (c) The amount of an employer’s liability under subdivision (a) is reduced by the following:

**P06** (1) Any wages, except vacation moneys accrued prior to the period of the employer’s violation, paid by the employer to the employee during the period of the employer’s violation.

**P07** (2) Any voluntary and unconditional payments made by the employer to the employee that were not required to satisfy any legal obligation.

**P08** (3) Any payments by the employer to a third party or trustee, such as premiums for health benefits or payments to a defined contribution pension plan, on behalf of and attributable to the employee for the period of the violation.
-/

/-!
## Choices made where the text is open

- P04 "one-half the number of days that the employee was employed": I rounded half of an odd number of days down to whole days. A person should confirm (a half day of pay could also be allowed).
- P04 "whichever period is smaller" is read as the smallest of the violation period, 60 days, and half the days employed.
- P02 "whichever is higher" is read as the higher of the two daily rates, applied to every liability day.
- P03 benefits: I added the header's total benefits cost once, not scaled by the liability days; the header already limits it to the liability period.
- P05 to P08: the three reductions are applied against the total (back pay plus benefits), not just against back pay; this is not stated. The result is floored at zero.
- P06: the vacation-money exception is assumed to be already applied in the header's wagesPaidDuringViolationCents.
- P07 "voluntary and unconditional ... not required to satisfy any legal obligation": assumed already decided in the header fact.
- P01: whether a minimum number of employees or an employer size is needed for the duty to give notice is outside this section (Section 1401 is not in the source).
- Odd number of days employed (e.g. 101 days, half = 50.5): how a fractional day is treated is not stated.
- Whether the benefits cost is itself limited by the day cap beyond what the input already represents.
-/

/-!
## Points a checker marked as unclear or missing

- 'one-half the number of days that the employee was employed' is rounded down for odd counts (daysEmployed / 2 in Nat); the text gives no rounding rule.
- The result is floored at 0 by Nat subtraction; the text is silent on reductions exceeding liability.
- Back pay is computed as a daily rate times calendar days of the period; the text does not say whether non-working days count.
- The vacation-money exception (P06) and the 'voluntary and unconditional, not legally required' test (P07) are pre-applied by the caller in the input amounts rather than checked by the code.
-/

namespace CaliforniaLaw.LAB.S1402

/-- Facts about one employee's claim against an employer who failed to give required notice. -/
structure Case where
  /-- The employer failed to give the notice required by Section 1401(a)(1) before a mass layoff, relocation, or termination. (P01) -/
  noticeNotGiven : Bool := false
  /-- The employee was entitled to notice and lost employment. (P01) -/
  entitledAndLostJob : Bool := false
  /-- Number of days of the employer's violation (days of notice missed). Days. (P04) -/
  violationDays : Nat := 0
  /-- Number of days the employee was employed by the employer. Days. (P04) -/
  daysEmployed : Nat := 0
  /-- Employee's average regular daily compensation over the last three years of employment. Cents per day. (P02) -/
  averageDailyRateCents : Nat := 0
  /-- Employee's final daily rate of compensation. Cents per day. (P02) -/
  finalDailyRateCents : Nat := 0
  /-- Total cost of benefits the employee would have been entitled to over the violation period, including covered medical expenses incurred, for the liability period. Cents. (P03) -/
  benefitsCostCents : Nat := 0
  /-- Wages paid by the employer to the employee during the violation period, excluding vacation moneys accrued before that period. Cents. (P06) -/
  wagesPaidDuringViolationCents : Nat := 0
  /-- Voluntary and unconditional payments by the employer to the employee not required by any legal obligation. Cents. (P07) -/
  voluntaryPaymentsCents : Nat := 0
  /-- Payments by the employer to a third party or trustee (e.g., health premiums, defined contribution plan) on behalf of and attributable to the employee for the violation period. Cents. (P08) -/
  thirdPartyPaymentsCents : Nat := 0
  deriving DecidableEq, Repr

/-- Helper: days of liability. -/
/- "(b) Liability under this section is calculated for the period of the employer's violation, up to a maximum of 60 days, or one-half the number of days that the employee was employed by the employer, whichever period is smaller."
   Reading: smallest of the three; half of an odd number of days is rounded down (whole days). -/
def liabilityDays (c : Case) : Nat :=
  min c.violationDays (min 60 (c.daysEmployed / 2))

/-- Employer's liability to this employee in cents: (higher of average and final daily rate times liability days, plus benefits cost), where liability days is the smaller of violation days, 60, and half the days employed; minus the three reductions; not below 0. Zero if no liability arises. Does not cover other remedies. (P01-P08) -/
/- "(a) An employer who fails to give notice ... is liable to each employee entitled to notice who lost his or her employment for: (1) Back pay at the average regular rate of compensation received by the employee during the last three years of his or her employment, or the employee's final rate of compensation, whichever is higher. (2) The value of the cost of any benefits ..."
   "(c) The amount of an employer's liability under subdivision (a) is reduced by the following: (1) Any wages, except vacation moneys accrued prior to the period of the employer's violation, paid by the employer ... during the period of the employer's violation. (2) Any voluntary and unconditional payments ... (3) Any payments by the employer to a third party or trustee ..."
   Reading: all three reductions are added and taken off the total (back pay plus benefits); the result is not below zero. -/
def liabilityCents (c : Case) : Nat :=
  if c.noticeNotGiven && c.entitledAndLostJob then
    let rate := max c.averageDailyRateCents c.finalDailyRateCents
    let gross := rate * liabilityDays c + c.benefitsCostCents
    gross - (c.wagesPaidDuringViolationCents + c.voluntaryPaymentsCents + c.thirdPartyPaymentsCents)
  else 0

/-- Helper for tests. -/
def lb : Case :=
  { noticeNotGiven := true, entitledAndLostJob := true, daysEmployed := 1000,
    averageDailyRateCents := 1000, finalDailyRateCents := 900 }

#guard liabilityCents { } == 0
#guard liabilityCents { lb with violationDays := 30, entitledAndLostJob := false } == 0
#guard liabilityCents { lb with violationDays := 30, noticeNotGiven := false } == 0
#guard liabilityCents { lb with violationDays := 30, benefitsCostCents := 5000 } == 35000
#guard liabilityCents { lb with violationDays := 30, averageDailyRateCents := 800, finalDailyRateCents := 1000 } == 30000
#guard liabilityCents { lb with violationDays := 90 } == 60000
#guard liabilityCents { lb with violationDays := 61 } == 60000
#guard liabilityCents { lb with violationDays := 60 } == 60000
#guard liabilityCents { lb with violationDays := 59 } == 59000
#guard liabilityCents { lb with violationDays := 50, daysEmployed := 60 } == 30000
#guard liabilityCents { lb with violationDays := 30, daysEmployed := 60 } == 30000
#guard liabilityCents { lb with violationDays := 31, daysEmployed := 60 } == 30000
#guard liabilityCents { lb with violationDays := 10, benefitsCostCents := 2000, wagesPaidDuringViolationCents := 3000, voluntaryPaymentsCents := 1000, thirdPartyPaymentsCents := 500 } == 7500
#guard liabilityCents { lb with violationDays := 10, wagesPaidDuringViolationCents := 20000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 60 days, final rate higher (P01 P02 P03 P04): 60*12000 + 50000
#guard (liabilityCents {noticeNotGiven := true, entitledAndLostJob := true, violationDays := 60, daysEmployed := 1000, averageDailyRateCents := 10000, finalDailyRateCents := 12000, benefitsCostCents := 50000} == 770000)

-- 61 days capped at 60 (P04): max 60 days
#guard (liabilityCents {noticeNotGiven := true, entitledAndLostJob := true, violationDays := 61, daysEmployed := 1000, averageDailyRateCents := 10000, finalDailyRateCents := 12000, benefitsCostCents := 50000} == 770000)

-- 59 days (P04): 59*12000 + 50000
#guard (liabilityCents {noticeNotGiven := true, entitledAndLostJob := true, violationDays := 59, daysEmployed := 1000, averageDailyRateCents := 10000, finalDailyRateCents := 12000, benefitsCostCents := 50000} == 758000)

-- half days employed smaller (P04): half of 100 = 50 days: 600000 + 50000
#guard (liabilityCents {noticeNotGiven := true, entitledAndLostJob := true, violationDays := 60, daysEmployed := 100, averageDailyRateCents := 10000, finalDailyRateCents := 12000, benefitsCostCents := 50000} == 650000)

-- half days exactly 60 (P04): min(90,60,60)=60 * 10000
#guard (liabilityCents {noticeNotGiven := true, entitledAndLostJob := true, violationDays := 90, daysEmployed := 120, averageDailyRateCents := 10000, finalDailyRateCents := 10000} == 600000)

-- average rate higher (P02): 30*15000
#guard (liabilityCents {noticeNotGiven := true, entitledAndLostJob := true, violationDays := 30, daysEmployed := 1000, averageDailyRateCents := 15000, finalDailyRateCents := 12000} == 450000)

-- reductions (P05 P06 P07 P08): 770000 - 170000
#guard (liabilityCents {noticeNotGiven := true, entitledAndLostJob := true, violationDays := 60, daysEmployed := 1000, averageDailyRateCents := 10000, finalDailyRateCents := 12000, benefitsCostCents := 50000, wagesPaidDuringViolationCents := 100000, voluntaryPaymentsCents := 50000, thirdPartyPaymentsCents := 20000} == 600000)

-- reductions exceed liability (P05 P06): 100000 - 500000 floors at 0
#guard (liabilityCents {noticeNotGiven := true, entitledAndLostJob := true, violationDays := 10, daysEmployed := 1000, averageDailyRateCents := 10000, finalDailyRateCents := 10000, wagesPaidDuringViolationCents := 500000} == 0)

-- only third-party reduction (P08): 130000 - 30000
#guard (liabilityCents {noticeNotGiven := true, entitledAndLostJob := true, violationDays := 10, daysEmployed := 1000, averageDailyRateCents := 10000, finalDailyRateCents := 10000, benefitsCostCents := 30000, thirdPartyPaymentsCents := 30000} == 100000)

-- voluntary payment reduction (P07): 20*5000 = 100000 - 20000
#guard (liabilityCents {noticeNotGiven := true, entitledAndLostJob := true, violationDays := 20, daysEmployed := 1000, averageDailyRateCents := 5000, finalDailyRateCents := 4000, voluntaryPaymentsCents := 20000} == 80000)

-- notice given (P01): no failure to give notice
#guard (liabilityCents {noticeNotGiven := false, entitledAndLostJob := true, violationDays := 60, daysEmployed := 1000, averageDailyRateCents := 10000, finalDailyRateCents := 12000, benefitsCostCents := 50000} == 0)

-- not entitled or kept job (P01): liability only to entitled employees who lost employment
#guard (liabilityCents {noticeNotGiven := true, entitledAndLostJob := false, violationDays := 60, daysEmployed := 1000, averageDailyRateCents := 10000, finalDailyRateCents := 12000, benefitsCostCents := 50000} == 0)

end CaliforniaLaw.LAB.S1402
