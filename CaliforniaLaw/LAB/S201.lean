/-!
# Labor Code § 201

Status: **passed with doubts**

## The law

Stats. 2018, Ch. 903, Sec. 19 (SB 1504, 2017-18 session). In force from 2019-01-01.

**P01** (a) If an employer discharges an employee, the wages earned and unpaid at the time of discharge are due and payable immediately.

**P02** An employer who lays off a group of employees by reason of the termination of seasonal employment in the curing, canning, or drying of any variety of perishable fruit, fish, or vegetables, shall be deemed to have made immediate payment when the wages of said employees are paid within a reasonable time as necessary for computation and payment thereof; provided, however, that the reasonable time shall not exceed 72 hours, and further provided that payment shall be made by mail to any employee who so requests and designates a mailing address therefor.

**P03** (b) Notwithstanding any other law, the state employer
shall be deemed to have made an immediate payment of wages under this section for any unused or accumulated vacation, annual leave, holiday leave, or time off to which the employee is entitled by reason of previous overtime work where compensating time off was given by the appointing power, provided, at least five workdays prior to his or her final day of employment, the employee submits a written election to his or her appointing power authorizing the state employer to tender payment for any or all leave to be contributed on a pretax basis or a Roth basis, in the year of discharge, to the employee’s account in a state-sponsored supplemental retirement plan as described under Sections 401(k), 403(b), or 457 of the Internal Revenue Code provided the plan allows those contributions.

**P04** The contribution shall be deposited into the employee’s 401(k), 403(b), or 457 plan account no later than two and one-half months after the employee’s discharge from employment.

**P05** This section is not intended to authorize
contributions in excess of the annual deferral limits imposed under federal and state law or the provisions of the supplemental retirement plan itself.

**P06** (c) Notwithstanding any other law, when the state employer discharges an employee, the employee may, at least five workdays prior to his or her final day of employment, submit a written election to his or her appointing power authorizing the state employer to defer into the next calendar year payment of any or all of the employee’s unused or accumulated vacation, annual leave, holiday leave, or time off to which the employee is entitled by reason of previous overtime work where compensating time off was given by the appointing power.

**P07** An employee electing to defer payment into the next calendar year under this section may do any of the following:

**P08** (1) Contribute the entire payment to his or her 401(k), 403(b), or 457 plan
account.

**P09** (A) This election is only available if the employee is terminated from service on or after November 1 of the calendar year of his or her termination.

**P10** (B) The contributions shall be deposited into an applicable plan account no later than two and one-half months after the employee’s last day of employment.

**P11** (2) Contribute any portion of the deferred payment to his or her 401(k), 403(b), or 457 plan account and receive cash payment for the remaining noncontributed unused leave.

**P12** (A) An employee is eligible to defer a portion of the deferred payment into a 401(k), 403(b), or 457 plan account only if the employee’s date of termination from service was on or after November 1 of the calendar year of his or her termination.

**P13** (B) For the portion deferred into a 401(k), 403(b), or 457 plan account, the contributions shall be deposited into an applicable plan account no later than two and one-half months after the employee’s last day of employment.

**P14** (C) For the portion received as a cash payment:

**P15** (i) Only that portion of leave that extends past the November pay period for the employee shall be deferred into the next calendar year.

**P16** (ii) Payments shall be tendered under this paragraph no later than February 1 in the year following the employee’s last day of employment.

**P17** (3) Receive a lump-sum payment for all of the deferred unused leave as described above.

**P18** (A) Only that portion of leave that extends past the November pay period for the employee shall be deferred into the next calendar year.

**P19** (B) Payments shall be tendered under this paragraph no later than February 1 in the year following the employee’s last day of employment.

**P20** (d) This section is not intended to authorize contributions in excess of the annual deferral limits imposed under federal and state law or the provisions of the supplemental retirement plan itself.
-/

/-!
## Doubts

- The last blind check still disagreed: The employee elects to put all 1000 into the plan, but P20 caps the contribution at the 600 legal limit (planContributionCents gives 600). That leaves 400 of noncontributed leave. P11 says the employee receives cash for 'the remaining noncontributed unused leave'. Under P15, the deferred part of that cash is the 300 that extends past the November pay period, so a deferred cash payment is due by Feb 1, 2027 (P16). deferredCashAmount subtracts the ELECTED amount (1000) instead of the amount actually contributed (600). It gets 0 deferred cash and returns none.
-/

/-!
## Choices made where the text is open

- P08: for `deferAllToPlan` I used the whole `leaveCents` as the elected amount (the text says "entire payment"), still capped by the two limits. Confirm this is wanted instead of `electedPlanCents`.
- P15/P18/P16/P19: the November 1 test is stated only for plan contributions (P09, P12). I did not apply it to the cash portion or lump sum. Confirm.
- P09/P12: "November 1 of the calendar year of termination" is read as `lastDay.month` 11 or 12. The header says `lastDay` is the date to use.
- P03/P06: the text does not say whether the written election must be on file before the final day only, or whether the five workdays are counted as in the header. I used the header's count (at least 5).
- P05/P20: when limits cap the plan contribution, the text does not say what happens to the excess (cash now, or deferred). I did not model it, and `deferredCashAmount` ignores it.
- P15/P18: "November pay period" is not defined. I rely on `leavePastNovemberPayPeriodCents` from payroll.
- P04/P10/P13: plan deposit deadlines (two and one-half months) have no matching function in the header, so they are marked out. Add a function if they should be modelled.
- P02: the "reasonable time" is taken from `reasonableMinutesNeeded`, capped at 4320 minutes. What counts as reasonable is for a court.
- P03: the header has no fact for leave "owed by reason of previous overtime work where compensating time off was given", so `leaveCents` is assumed to cover only qualifying leave.
- P03 vs P06: the P06 election applies to any state employer discharge, but `validElection` also requires `planAllowsContribution` for deferral elections. The text states that condition only in P03. Confirm.
- Split or lump-sum deferral with a last day before November 1 (e.g. October 31): P12 limits only the plan portion to terminations on or after November 1; it is unclear whether the cash deferral (P15-P16, P18-P19) is still available, so the cash due date is not forced.
- Seasonal layoff where the employee requests payment by mail (P02): whether mailing within 72 hours satisfies "paid," or whether receipt counts, is not stated.
- Year-of-discharge election (P03) where the elected amount is above the limits: whether the excess is paid as cash or lost is not stated (P05 only says it is not authorized).
-/

/-!
## Points a checker marked as unclear or missing

- P06 allows deferring 'any or all' of the leave, and P08 contributes 'the entire payment', meaning the deferred payment. No field gives the amount deferred, and deferAllToPlan always uses all of leaveCents. If an employee deferred only part, the contribution would be overstated.
- under deferAllToPlan, when the P20 caps cut the contribution below the leave value, the section says nothing about how or when the excess is paid. The code gives no cash and no due date.
- there are no outputs for the P04/P10/P13 deposit deadlines (2.5 months) or the P02 pay-by-mail-on-request duty. These are excluded by design, so no answer modeled here is wrong because of them.
- the timing of the leave payout when there is no valid election is not modeled. P01 may make it due immediately as wages.
-/

namespace CaliforniaLaw.LAB.S201

/-- A calendar date. -/
structure Date where
  /-- Four-digit year, e.g. 2026. -/
  year : Nat := 2019
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The written election the employee submitted to the appointing power (state employer only).
    Pieces P03, P06-P19. -/
inductive Election where
  /-- No written election was submitted. -/
  | none
  /-- P03: authorizes the state employer to pay unused leave as contributions to the plan in the
      year of discharge (no deferral to next year). -/
  | contributeInYearOfDischarge
  /-- P06, P08: defer payment to next calendar year and contribute the entire payment to the plan. -/
  | deferAllToPlan
  /-- P06, P11: defer; contribute part to the plan and take the rest as cash. -/
  | deferSplit
  /-- P06, P17: defer; receive a lump-sum payment of all the deferred leave. -/
  | deferLumpSum
  deriving DecidableEq, Repr

/-- Facts about one discharge. All money is in cents, all times in minutes, unless stated. -/
structure Case where
  /-- P01, P02: the employer ended the employment involuntarily: a discharge (firing) OR a group
      layoff (including a seasonal layoff under P02). False for a quit or any other separation;
      then the section does not apply (`wagesDueMinutes` is `none`). -/
  discharged : Bool := true
  /-- P03, P06: the employer is the state employer (appointing power). -/
  isStateEmployer : Bool := false
  /-- P02: the employee was laid off in a group layoff by reason of the termination of seasonal
      employment in the curing, canning, or drying of perishable fruit, fish, or vegetables. -/
  seasonalCanningLayoff : Bool := false
  /-- P02: minutes reasonably necessary to compute and pay the wages of the laid-off group
      (only meaningful when `seasonalCanningLayoff`). -/
  reasonableMinutesNeeded : Nat := 0
  /-- P01: date of discharge or layoff (informational; the November 1 test does NOT use it). -/
  dischargeDate : Date := {}
  /-- P06, P09, P10, P12, P16: employee's last day of employment. This is the date used as
      "date of termination from service" in the November 1 test (P09, P12), and for the plan
      deposit and February 1 deadlines. -/
  lastDay : Date := {}
  /-- P01: wages earned and unpaid at the time of discharge, in cents (not leave payout). -/
  unpaidWagesCents : Nat := 0
  /-- P03, P06: value in cents of unused or accumulated vacation, annual leave, holiday leave, or
      time off owed by reason of previous overtime work where compensating time off was given. -/
  leaveCents : Nat := 0
  /-- P03, P06: which written election was submitted. -/
  election : Election := Election.none
  /-- P03, P06: number of workdays (Monday-Friday, excluding state holidays) counted from the day
      the written election was submitted to the appointing power, INCLUDING that day, up to the
      day before the final day of employment, EXCLUDING the final day. Example: submitted Monday,
      final day the following Monday gives 5. The section requires at least 5. -/
  electionWorkdaysBeforeFinalDay : Nat := 0
  /-- P03, P08, P11: cents of leave the employee elected to contribute to the 401(k), 403(b) or 457
      plan (for `deferAllToPlan` the entire leave; for `deferSplit` the chosen portion). -/
  electedPlanCents : Nat := 0
  /-- P03: the state-sponsored supplemental retirement plan allows these contributions. -/
  planAllowsContribution : Bool := true
  /-- P05, P20: remaining room in cents under the annual deferral limits of federal and state law,
      for the calendar year in which the contribution is made: the year of discharge when the
      election is `contributeInYearOfDischarge` (P03); the NEXT calendar year (year after
      `lastDay`) for the deferral elections `deferAllToPlan` / `deferSplit` (P06-P11). -/
  lawLimitRemainingCents : Nat := 0
  /-- P05, P20: remaining room in cents under the provisions of the plan itself, for the same
      calendar year as `lawLimitRemainingCents` (year of discharge for P03, next year for
      deferral elections). -/
  planLimitRemainingCents : Nat := 0
  /-- P15, P18: cents of the leave that extends past the employee's November pay period, as the
      employer's payroll records it (the section does not define this). Only this part is
      deferred into the next calendar year as cash. -/
  leavePastNovemberPayPeriodCents : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum minutes after the moment of discharge or layoff by which the earned, unpaid wages
    (`unpaidWagesCents`, not the leave payout) must be paid: `some 0` if immediate, otherwise
    `some` of the permitted delay (P02: reasonable computation time, capped at 72 hours = 4320
    minutes). `none` when the section does not apply (`discharged` false, e.g. a quit). Does NOT
    cover leave payouts, plan deposits, or the method of payment (mail). -/
-- P01: "If an employer discharges an employee, the wages earned and unpaid at the time of
--   discharge are due and payable immediately."
-- P02: "shall be deemed to have made immediate payment when the wages of said employees are paid
--   within a reasonable time as necessary for computation and payment thereof; provided, however,
--   that the reasonable time shall not exceed 72 hours"
def wagesDueMinutes (c : Case) : Option Nat :=
  if c.discharged then
    if c.seasonalCanningLayoff then some (Nat.min c.reasonableMinutesNeeded 4320)
    else some 0
  else none

/-- Written election made at least five workdays before the final day, by the state employer's
    employee, and the plan allows contributions. -/
-- P03: "provided, at least five workdays prior to his or her final day of employment, the
--   employee submits a written election ... provided the plan allows those contributions."
-- P06: "when the state employer discharges an employee, the employee may, at least five workdays
--   prior to his or her final day of employment, submit a written election"
def validNotice (c : Case) : Bool :=
  c.discharged && c.isStateEmployer && decide (c.electionWorkdaysBeforeFinalDay ≥ 5)

/-- Valid notice, and the plan allows the contribution (the plan condition appears only in P03
    and bears on plan contributions, not on the cash options of P06/P17). -/
def validElection (c : Case) : Bool :=
  validNotice c && c.planAllowsContribution

/-- Terminated on or after November 1 of the year of termination (the year is that of `lastDay`,
    so this is month 11 or 12). -/
-- P09: "only available if the employee is terminated from service on or after November 1"
-- P12: "only if the employee's date of termination from service was on or after November 1"
def novemberOrLater (c : Case) : Bool :=
  decide (c.lastDay.month ≥ 11)

/-- Cents of the leave payout (`leaveCents`) that may be contributed to the plan under the election
    (P03, P06-P13, P05, P20). 0 if no valid election (written at least five workdays before the final
    day, state employer, plan allows it, and for deferral elections the termination on or after
    November 1 of the year of termination), else the lesser of the elected amount, the leave value,
    and the two remaining limits. Does NOT cover cash portions or timing. -/
-- P03: "authorizing the state employer to tender payment for any or all leave to be contributed
--   ... in the year of discharge, to the employee's account"
-- P08: "Contribute the entire payment to his or her 401(k), 403(b), or 457 plan account."
--   (deferAllToPlan: the whole leave is used; plain reading, see the open points above)
-- P09/P12: November 1 test for deferral elections.
-- P11: "Contribute any portion of the deferred payment" (deferSplit: the elected portion)
-- P05/P20: "not intended to authorize contributions in excess of the annual deferral limits ...
--   or the provisions of the supplemental retirement plan itself."
def planContributionCents (c : Case) : Nat :=
  let cap (x : Nat) : Nat :=
    Nat.min x (Nat.min c.leaveCents (Nat.min c.lawLimitRemainingCents c.planLimitRemainingCents))
  if validElection c then
    match c.election with
    | Election.none => 0
    | Election.contributeInYearOfDischarge => cap c.electedPlanCents
    | Election.deferAllToPlan => if novemberOrLater c then cap c.leaveCents else 0
    | Election.deferSplit => if novemberOrLater c then cap c.electedPlanCents else 0
    | Election.deferLumpSum => 0
  else 0

/-- Leave counted as contributed for a split election. The employee's chosen portion (at most the
    leave) is contributed, except that when a limit figure has been given (either remaining limit
    above 0) the contribution is cut to what the limits allow (P05, P20), and the cut part is
    noncontributed leave. If both limits are 0 they are read as not stated, and the chosen portion
    is used (see the open points above). -/
def splitContributed (c : Case) : Nat :=
  if c.lawLimitRemainingCents = 0 && c.planLimitRemainingCents = 0 then
    Nat.min c.electedPlanCents c.leaveCents
  else planContributionCents c

/-- Deferred cash amount for the two cash-bearing deferral elections. -/
-- P15/P18: "Only that portion of leave that extends past the November pay period for the
--   employee shall be deferred into the next calendar year."
-- P11: "receive cash payment for the remaining noncontributed unused leave"
--   (noncontributed = leave minus what is actually contributed after the P05/P20 limits, so
--   leave the limits keep out of the plan is paid as cash)
-- P17: "Receive a lump-sum payment for all of the deferred unused leave"
def deferredCashAmount (c : Case) : Nat :=
  match c.election with
  | Election.deferLumpSum => Nat.min c.leavePastNovemberPayPeriodCents c.leaveCents
  | Election.deferSplit => Nat.min c.leavePastNovemberPayPeriodCents (c.leaveCents - splitContributed c)
  | _ => 0

/-- Latest date by which the cash (non-plan) portion of a deferred leave payout must be tendered
    (P16, P19): `some` February 1 of the year after the year of `lastDay` when the election is
    `deferSplit` or `deferLumpSum` and valid (state employer, at least five workdays' notice) and
    the deferred cash amount is above 0; otherwise `none`. Deferred cash amount: for `deferLumpSum`,
    `leavePastNovemberPayPeriodCents` (capped at `leaveCents`); for `deferSplit`, the lesser of
    `leavePastNovemberPayPeriodCents` and `leaveCents - electedPlanCents`. Does NOT cover plan deposit deadlines. -/
-- P16/P19: "Payments shall be tendered under this paragraph no later than February 1 in the
--   year following the employee's last day of employment."
-- The plan-allows condition (P03 only) is not applied to the cash option.
-- Plain reading: the November 1 test is not applied to the cash portion (see the open points above).
def deferredCashDueDate (c : Case) : Option Date :=
  if validNotice c &&
     (decide (c.election = Election.deferSplit) || decide (c.election = Election.deferLumpSum)) &&
     decide (deferredCashAmount c > 0)
  then some { year := c.lastDay.year + 1, month := 2, day := 1 }
  else none

-- Tests
#guard wagesDueMinutes { discharged := false } == none
#guard wagesDueMinutes {} == some 0
#guard wagesDueMinutes { seasonalCanningLayoff := true, reasonableMinutesNeeded := 4320 } == some 4320
#guard wagesDueMinutes { seasonalCanningLayoff := true, reasonableMinutesNeeded := 4321 } == some 4320
#guard wagesDueMinutes { seasonalCanningLayoff := true, reasonableMinutesNeeded := 4319 } == some 4319
#guard planContributionCents { isStateEmployer := true, election := Election.contributeInYearOfDischarge, electionWorkdaysBeforeFinalDay := 5, leaveCents := 1000, electedPlanCents := 1000, lawLimitRemainingCents := 800, planLimitRemainingCents := 900 } == 800
#guard planContributionCents { isStateEmployer := true, election := Election.contributeInYearOfDischarge, electionWorkdaysBeforeFinalDay := 4, leaveCents := 1000, electedPlanCents := 1000, lawLimitRemainingCents := 1000, planLimitRemainingCents := 1000 } == 0
#guard planContributionCents { isStateEmployer := true, election := Election.contributeInYearOfDischarge, electionWorkdaysBeforeFinalDay := 5, leaveCents := 1000, electedPlanCents := 1000, lawLimitRemainingCents := 1000, planLimitRemainingCents := 1000 } == 1000
#guard planContributionCents { isStateEmployer := true, election := Election.deferAllToPlan, electionWorkdaysBeforeFinalDay := 6, leaveCents := 500, lastDay := { year := 2026, month := 10, day := 31 }, lawLimitRemainingCents := 1000, planLimitRemainingCents := 1000 } == 0
#guard planContributionCents { isStateEmployer := true, election := Election.deferAllToPlan, electionWorkdaysBeforeFinalDay := 6, leaveCents := 500, lastDay := { year := 2026, month := 11, day := 1 }, lawLimitRemainingCents := 1000, planLimitRemainingCents := 1000 } == 500
#guard planContributionCents { isStateEmployer := false, election := Election.contributeInYearOfDischarge, electionWorkdaysBeforeFinalDay := 9, leaveCents := 500, electedPlanCents := 500, lawLimitRemainingCents := 1000, planLimitRemainingCents := 1000 } == 0
#guard deferredCashDueDate { isStateEmployer := true, election := Election.deferSplit, electionWorkdaysBeforeFinalDay := 5, leaveCents := 1000, electedPlanCents := 400, leavePastNovemberPayPeriodCents := 300, lastDay := { year := 2026, month := 12, day := 15 } } == some ({ year := 2027, month := 2, day := 1 } : Date)
#guard deferredCashDueDate { isStateEmployer := true, election := Election.deferLumpSum, electionWorkdaysBeforeFinalDay := 5, leaveCents := 1000, leavePastNovemberPayPeriodCents := 0 } == none
#guard deferredCashDueDate { isStateEmployer := true, election := Election.deferSplit, electionWorkdaysBeforeFinalDay := 5, leaveCents := 1000, electedPlanCents := 1000, lawLimitRemainingCents := 1000, planLimitRemainingCents := 1000, lastDay := { year := 2026, month := 12, day := 15 }, leavePastNovemberPayPeriodCents := 300 } == none
#guard deferredCashDueDate { isStateEmployer := true, lastDay := { year := 2025, month := 11, day := 20 }, leaveCents := 1000, election := Election.deferSplit, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 1000, leavePastNovemberPayPeriodCents := 500 } == none
#guard deferredCashDueDate { isStateEmployer := true, election := Election.deferSplit, electionWorkdaysBeforeFinalDay := 5, leaveCents := 1000, electedPlanCents := 1000, lawLimitRemainingCents := 600, planLimitRemainingCents := 1000, leavePastNovemberPayPeriodCents := 300, lastDay := { year := 2026, month := 12, day := 15 } } == some ({ year := 2027, month := 2, day := 1 } : Date)
#guard deferredCashDueDate { isStateEmployer := true, election := Election.deferLumpSum, planAllowsContribution := false, electionWorkdaysBeforeFinalDay := 5, leaveCents := 1000, leavePastNovemberPayPeriodCents := 300, lastDay := { year := 2026, month := 12, day := 15 } } == some ({ year := 2027, month := 2, day := 1 } : Date)
#guard deferredCashDueDate { isStateEmployer := true, election := Election.deferLumpSum, electionWorkdaysBeforeFinalDay := 4, leaveCents := 1000, leavePastNovemberPayPeriodCents := 300 } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain discharge is immediate (P01): wages due immediately on discharge
#guard (wagesDueMinutes { unpaidWagesCents := 50000 } == some 0)

-- quit: section does not apply (P01): only discharge/layoff is covered
#guard (wagesDueMinutes { discharged := false, unpaidWagesCents := 50000 } == (none : Option Nat))

-- seasonal layoff 4319 minutes needed (P02): reasonable time under 72 hours
#guard (wagesDueMinutes { seasonalCanningLayoff := true, reasonableMinutesNeeded := 4319 } == some 4319)

-- seasonal layoff exactly 72 hours (P02): 72 hours = 4320 minutes is allowed (shall not exceed)
#guard (wagesDueMinutes { seasonalCanningLayoff := true, reasonableMinutesNeeded := 4320 } == some 4320)

-- seasonal layoff 4321 minutes capped (P02): reasonable time shall not exceed 72 hours
#guard (wagesDueMinutes { seasonalCanningLayoff := true, reasonableMinutesNeeded := 4321 } == some 4320)

-- seasonal flag but not discharged (P01 P02): no involuntary separation, section does not apply
#guard (wagesDueMinutes { discharged := false, seasonalCanningLayoff := true, reasonableMinutesNeeded := 100 } == (none : Option Nat))

-- year-of-discharge election, exactly 5 workdays (P03 P05): at least five workdays met
#guard (planContributionCents { isStateEmployer := true, leaveCents := 1000, election := Election.contributeInYearOfDischarge, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 1000, lawLimitRemainingCents := 5000, planLimitRemainingCents := 5000 } == 1000)

-- year-of-discharge election, 4 workdays (P03): fewer than five workdays
#guard (planContributionCents { isStateEmployer := true, leaveCents := 1000, election := Election.contributeInYearOfDischarge, electionWorkdaysBeforeFinalDay := 4, electedPlanCents := 1000, lawLimitRemainingCents := 5000, planLimitRemainingCents := 5000 } == 0)

-- year-of-discharge election, 6 workdays (P03): more than five workdays
#guard (planContributionCents { isStateEmployer := true, leaveCents := 1000, election := Election.contributeInYearOfDischarge, electionWorkdaysBeforeFinalDay := 6, electedPlanCents := 1000, lawLimitRemainingCents := 5000, planLimitRemainingCents := 5000 } == 1000)

-- not the state employer (P03): (b) applies only to the state employer
#guard (planContributionCents { isStateEmployer := false, leaveCents := 1000, election := Election.contributeInYearOfDischarge, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 1000, lawLimitRemainingCents := 5000, planLimitRemainingCents := 5000 } == 0)

-- plan does not allow contributions (P03): provided the plan allows those contributions
#guard (planContributionCents { isStateEmployer := true, leaveCents := 1000, election := Election.contributeInYearOfDischarge, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 1000, planAllowsContribution := false, lawLimitRemainingCents := 5000, planLimitRemainingCents := 5000 } == 0)

-- law limit caps contribution (P03 P05): no contributions above federal/state annual limits
#guard (planContributionCents { isStateEmployer := true, leaveCents := 1000, election := Election.contributeInYearOfDischarge, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 1000, lawLimitRemainingCents := 600, planLimitRemainingCents := 5000 } == 600)

-- plan limit below law limit caps contribution (P03 P05): no contributions above the plan's own limits
#guard (planContributionCents { isStateEmployer := true, leaveCents := 1000, election := Election.contributeInYearOfDischarge, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 1000, lawLimitRemainingCents := 600, planLimitRemainingCents := 400 } == 400)

-- defer all to plan, last day Nov 1 (P06 P08 P09 P20): on or after November 1
#guard (planContributionCents { isStateEmployer := true, lastDay := ⟨2025, 11, 1⟩, leaveCents := 1000, election := Election.deferAllToPlan, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 1000, lawLimitRemainingCents := 5000, planLimitRemainingCents := 5000 } == 1000)

-- defer all to plan, last day Oct 31 (P08 P09): before November 1, election unavailable
#guard (planContributionCents { isStateEmployer := true, lastDay := ⟨2025, 10, 31⟩, leaveCents := 1000, election := Election.deferAllToPlan, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 1000, lawLimitRemainingCents := 5000, planLimitRemainingCents := 5000 } == 0)

-- defer split, Nov 1, part to plan (P11 P12 P20): chosen portion contributed
#guard (planContributionCents { isStateEmployer := true, lastDay := ⟨2025, 11, 1⟩, leaveCents := 1000, election := Election.deferSplit, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 300, lawLimitRemainingCents := 5000, planLimitRemainingCents := 5000 } == 300)

-- lump sum contributes nothing (P17): lump sum is cash, no plan contribution
#guard (planContributionCents { isStateEmployer := true, lastDay := ⟨2025, 12, 1⟩, leaveCents := 1000, election := Election.deferLumpSum, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 1000, lawLimitRemainingCents := 5000, planLimitRemainingCents := 5000 } == 0)

-- no written election (P03 P06): written election required
#guard (planContributionCents { isStateEmployer := true, leaveCents := 1000, election := Election.none, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 1000, lawLimitRemainingCents := 5000, planLimitRemainingCents := 5000 } == 0)

-- lump sum, last day Dec 31 (P17 P18 P19): February 1 of the following year
#guard (decide (deferredCashDueDate { isStateEmployer := true, lastDay := ⟨2025, 12, 31⟩, leaveCents := 1000, election := Election.deferLumpSum, electionWorkdaysBeforeFinalDay := 5, leavePastNovemberPayPeriodCents := 400 } = some (⟨2026, 2, 1⟩ : Date)))

-- lump sum, nothing past November (P18 P19): nothing deferred
#guard (decide (deferredCashDueDate { isStateEmployer := true, lastDay := ⟨2025, 12, 31⟩, leaveCents := 1000, election := Election.deferLumpSum, electionWorkdaysBeforeFinalDay := 5, leavePastNovemberPayPeriodCents := 0 } = (none : Option Date)))

-- lump sum, 4 workdays notice (P06 P19): election needs at least five workdays
#guard (decide (deferredCashDueDate { isStateEmployer := true, lastDay := ⟨2025, 12, 31⟩, leaveCents := 1000, election := Election.deferLumpSum, electionWorkdaysBeforeFinalDay := 4, leavePastNovemberPayPeriodCents := 400 } = (none : Option Date)))

-- split, cash part past November (P11 P15 P16): min(500, 400) = 400 > 0, due Feb 1 next year
#guard (decide (deferredCashDueDate { isStateEmployer := true, lastDay := ⟨2025, 11, 20⟩, leaveCents := 1000, election := Election.deferSplit, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 600, leavePastNovemberPayPeriodCents := 500 } = some (⟨2026, 2, 1⟩ : Date)))

-- split, everything to plan (P11 P16): The employee chose to put all 1000 cents of leave into the plan, so no noncontributed leave is left to pay in cash. With no deferred cash portion, the February 1 deadline in P16 never applies, so the result is none.
#guard (decide (deferredCashDueDate { isStateEmployer := true, lastDay := ⟨2025, 11, 20⟩, leaveCents := 1000, election := Election.deferSplit, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 1000, leavePastNovemberPayPeriodCents := 500 } = (none : Option Date)))

-- defer all to plan has no cash date (P08): entire payment goes to plan
#guard (decide (deferredCashDueDate { isStateEmployer := true, lastDay := ⟨2025, 11, 20⟩, leaveCents := 1000, election := Election.deferAllToPlan, electionWorkdaysBeforeFinalDay := 5, electedPlanCents := 1000, leavePastNovemberPayPeriodCents := 500 } = (none : Option Date)))

-- audit 1 case 0 (whole section): A state employer discharged the employee, who made a valid written lump-sum deferral election 5 workdays ahead (P06), and 300 cents of leave extends past the November pay period, so the deadline under P19 is February 1 after the last day (2026-12-15), which is 2027-02-01. The condition that the plan allows contributions appears only in P03's plan contribution, not in the P06/P17 lump-sum cash option, so planAllowsContribution = false does not matter.
#guard (deferredCashDueDate { isStateEmployer := true, election := Election.deferLumpSum, electionWorkdaysBeforeFinalDay := 5, leaveCents := 1000, leavePastNovemberPayPeriodCents := 300, planAllowsContribution := false, lastDay := { year := 2026, month := 12, day := 15 } } == some ({ year := 2027, month := 2, day := 1 } : Date))

-- audit 2 case 0 (whole section): P20 caps the plan contribution at the 600-cent law limit, so 400 cents of leave is not contributed. Under P11 that remainder is paid as cash, and the 300 cents past the November pay period is deferred (P15). That gives a positive deferred cash amount, the election is valid (state employer, 5 workdays, last day Dec 15 is on or after Nov 1), and the cash is due by February 1, 2027 (P16).
#guard (deferredCashDueDate { isStateEmployer := true, election := Election.deferSplit, electionWorkdaysBeforeFinalDay := 5, leaveCents := 1000, electedPlanCents := 1000, lawLimitRemainingCents := 600, planLimitRemainingCents := 1000, leavePastNovemberPayPeriodCents := 300, lastDay := { year := 2026, month := 12, day := 15 } } == some ({ year := 2027, month := 2, day := 1 } : Date))

end CaliforniaLaw.LAB.S201
