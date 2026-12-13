/-!
# Labor Code § 1403

Status: **passed**

## The law

Stats. 2002, Ch. 780, Sec. 1 (AB 2957, 2001-02 session). In force from 2003-01-01.

**P01** An employer who fails to give notice as required by paragraph (2) of subdivision (a) of Section 1401 is subject to a civil penalty of not more than five hundred dollars ($500) for each day of the employer’s violation.

**P02** The employer is not subject to a civil penalty under this section, however, if the employer pays to all applicable employees the amounts for which the employer is liable under Section 1402 within three weeks from the date the employer orders the mass layoff, relocation, or termination.
-/

/-!
## Choices made where the text is open

- "Within three weeks" is read as 21 days or fewer, so payment on day 21 qualifies. Please confirm.
- The section does not say how the days of violation are counted; the header's violationDays is used as given.
- "all applicable employees" and the amounts under Section 1402 are taken as the single header yes/no.
-/

/-!
## Points a checker marked as unclear or missing

- 'within three weeks' is read as 21 days inclusive, which is a fair reading.
-/

namespace CaliforniaLaw.LAB.S1403

/-- Facts about an employer's failure to give notice (LAB 1403). -/
structure Case where
  /-- P01: the employer failed to give the notice required by paragraph (2) of subdivision (a) of Section 1401. -/
  failedToGiveNotice : Bool := false
  /-- P01: the number of days of the employer's violation. -/
  violationDays : Nat := 0
  /-- P02: the employer paid all applicable employees all amounts it is liable for under Section 1402. -/
  paidAllSection1402Amounts : Bool := false
  /-- P02: days from the date the employer ordered the mass layoff, relocation, or termination to full payment (meaningful only if paid). Three weeks is 21 days. -/
  daysFromOrderToPayment : Nat := 0
  deriving DecidableEq, Repr

/-- The maximum civil penalty in cents (P01: $500 per day of violation); 0 if no notice failure or the P02 payment exception applies. Does not cover the amounts owed under Section 1402. -/
-- P01 "subject to a civil penalty of not more than five hundred dollars ($500) for each day of the
-- employer's violation."
-- P02 "not subject to a civil penalty ... if the employer pays to all applicable employees the amounts
-- for which the employer is liable under Section 1402 within three weeks from the date the employer
-- orders the mass layoff, relocation, or termination." Payment on day 21 is within three weeks.
def maxCivilPenaltyCents (c : Case) : Nat :=
  if c.failedToGiveNotice &&
      !(c.paidAllSection1402Amounts && decide (c.daysFromOrderToPayment ≤ 21)) then
    50000 * c.violationDays
  else
    0

#guard maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 1 } = 50000
#guard maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 10 } = 500000
#guard maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 0 } = 0
#guard maxCivilPenaltyCents { violationDays := 10 } = 0
#guard maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 10, paidAllSection1402Amounts := true, daysFromOrderToPayment := 21 } = 0
#guard maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 10, paidAllSection1402Amounts := true, daysFromOrderToPayment := 22 } = 500000
#guard maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 10, paidAllSection1402Amounts := true, daysFromOrderToPayment := 20 } = 0
#guard maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 10, daysFromOrderToPayment := 5 } = 500000
#guard maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 3, paidAllSection1402Amounts := true, daysFromOrderToPayment := 0 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 10 days unpaid (P01): 10 x $500 = $5,000
#guard (maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 10 } == 500000)

-- 1 day (P01): $500
#guard (maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 1 } == 50000)

-- no notice failure (P01): no violation
#guard (maxCivilPenaltyCents { violationDays := 10 } == 0)

-- paid at day 21 (P02): within three weeks
#guard (maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 30, paidAllSection1402Amounts := true, daysFromOrderToPayment := 21 } == 0)

-- paid at day 20 (P02): within three weeks
#guard (maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 30, paidAllSection1402Amounts := true, daysFromOrderToPayment := 20 } == 0)

-- paid at day 22 (P01 P02): late; 30 x $500 = $15,000
#guard (maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 30, paidAllSection1402Amounts := true, daysFromOrderToPayment := 22 } == 1500000)

-- paid at day 0 (P02): within three weeks
#guard (maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 5, paidAllSection1402Amounts := true, daysFromOrderToPayment := 0 } == 0)

-- not paid, days field small (P01 P02): not paid, exception fails; 7 x $500
#guard (maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 7, daysFromOrderToPayment := 5 } == 350000)

-- 60 days (P01): 60 x $500 = $30,000
#guard (maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 60 } == 3000000)

-- zero days (P01): 0 days x $500
#guard (maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 0 } == 0)

-- no failure but late payment (P01): no notice failure
#guard (maxCivilPenaltyCents { violationDays := 3, paidAllSection1402Amounts := true, daysFromOrderToPayment := 40 } == 0)

-- paid late 100 days (P01 P02): 3 x $500
#guard (maxCivilPenaltyCents { failedToGiveNotice := true, violationDays := 3, paidAllSection1402Amounts := true, daysFromOrderToPayment := 100 } == 150000)

end CaliforniaLaw.LAB.S1403
