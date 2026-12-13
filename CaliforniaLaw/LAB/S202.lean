/-!
# Labor Code § 202

Status: **passed**

## The law

Stats. 2018, Ch. 903, Sec. 20 (SB 1504, 2017-18 session). In force from 2019-01-01.

**P01** (a) If an employee not having a written contract for a definite period quits his or her employment, his or her wages shall become due and payable not later than 72 hours thereafter, unless the employee has given 72 hours previous notice of his or her intention to quit, in which case the employee is entitled to his or her wages at the time of quitting.

**P02** Notwithstanding any other law, an employee who quits without providing a 72-hour notice shall be entitled to receive payment by mail if he or she so requests and designates a mailing address.

**P03** The date of the mailing shall constitute the date of payment for purposes of the requirement to provide payment within 72 hours of the notice of quitting.

**P04** (b) Notwithstanding any other law,
the state employer shall be deemed to have made an immediate payment of wages under this section for any unused or accumulated vacation, annual leave, holiday leave, sick leave to which the employee is otherwise entitled due to a disability retirement, or time off to which the employee is entitled by reason of previous overtime work where compensating time off was given by the appointing power, provided at least five workdays prior to his or her final day of employment, the employee submits a written election to his or her appointing power authorizing the state employer to tender payment for any or all leave to be contributed on a pretax basis or a Roth basis, in the year of separation, to the employee’s account in a state-sponsored supplemental retirement plan as described under Sections 401(k), 403(b), or 457 of the Internal Revenue Code provided the plan allows those contributions.

**P05** The contribution shall be deposited into the employee’s 401(k), 403(b), or 457 plan account no later than two and one-half
months after the employee’s final day of employment.

**P06** This section is not intended to authorize contributions in excess of the annual deferral limits imposed under federal and state law or the provisions of the supplemental retirement plan itself.

**P07** (c) Notwithstanding any other law, when a state employee quits, retires, or disability retires from his or her employment with the state, the employee may, at least five workdays prior to his or her final day of employment, submit a written election to his or her appointing power authorizing the state employer to defer into the next calendar year payment of any or all of the employee’s unused or accumulated vacation, annual leave, holiday leave, sick leave to which the employee is otherwise entitled due to a disability, retirement, or time off to which the employee is entitled by reason of previous overtime work where compensating time off was given by the appointing power.

**P08** The employee may elect any
of the following:

**P09** (1) Contribute the entire payment to his or her 401(k), 403(b), or 457 plan account.

**P10** (A) This election is only available if the employee’s last day of employment is on or after November 1 of the calendar year of his or her last day of employment.

**P11** (B) The contributions shall be deposited into the applicable plan account no later than two and one-half months after the employee’s last day of employment.

**P12** (2) Contribute any portion of the deferred payment to his or her 401(k), 403(b), or 457 plan account and receive cash payment for the remaining noncontributed unused leave.

**P13** (A) An employee is eligible to defer a portion of the deferred payment into a 401(k), 403(b), or 457
plan account only if the employee’s last day of employment was on or after November 1 of the calendar year of his or her last day of employment.

**P14** (B) For the portion deferred into a 401(k), 403(b), or 457 plan account, the contributions shall be deposited into an applicable plan account no later than two and one-half months after the employee’s last day of employment.

**P15** (C) For the portion received as a cash payment:

**P16** (i) Only that portion of leave that extends past the November pay period for the employee shall be deferred into the next calendar year.

**P17** (ii) Payments shall be tendered under this paragraph no later than February 1 in the year following the employee’s last day of employment.

**P18** (3) Receive a lump-sum payment for all of the deferred unused leave as described above.

**P19** (A) Only that portion of leave that extends past the November pay period for the employee shall be deferred into the next calendar year.

**P20** (B) Payments shall be tendered under this section no later than February 1 in the year following the employee’s last day of employment.

**P21** (d) This section is not intended to authorize contributions in excess of the annual deferral limits imposed under federal and state law or the provisions of the supplemental retirement plan itself.
-/

/-!
## Choices made where the text is open

- P13: if an employee chooses option (2) but the last day is before November 1, I read only the plan contribution as unavailable and still apply the February 1 cash deadline to the cash portion. A person should confirm this, or say whether the whole election fails.
- P01/P03: for an employee who quits without 72-hour notice and asks for mail payment, I keep the deadline at 72 hours (4320 minutes), counted as the mailing deadline. Confirm that is intended.
- P01: I treat 72 or more hours of notice as due at the time of quitting (`some 0`). The text says "72 hours previous notice", so I read it as at least 72.
- P07/P16: I give no deadline when no leave extends past the November pay period, since nothing is then deferred.
- P07: an election made with fewer than 5 workdays of notice is treated as invalid, so no deadline applies. The header has no field saying whether the appointing power accepted it.
- P04/P07: I treat the `Separation` values quit, retire and disabilityRetire as the only ones that qualify for subdivision (c).
- Option (2) (contributeSplit) with a last day before November 1 (e.g. October 31): P13 bars the plan-account portion, but it is unclear whether the whole election fails or the cash portion still gets a February 1 deadline.
- P03 says payment within 72 hours "of the notice of quitting", while P01 counts 72 hours from quitting. When an employee asks for mail and gave some notice under 72 hours (e.g. 10 hours), the mailing deadline could be 72 hours after the notice or 72 hours after quitting.
- Lump sum (option 3) with a last day well before November, when the leave fact still says it extends past the November pay period: P19/P20 do not restrict lump sums by date, but it is unclear how leave could extend past the November pay period in that case.
- Separations before the section took effect (last day in 2018): unclear whether the deadline applies.
-/

/-!
## Points a checker marked as unclear or missing

- P04 (the state employer is deemed to have paid immediately when leave goes to a plan in the year of separation, if the plan allows it), plus the P05/P11/P14 2.5-month plan-deposit deadlines and the P06/P21 limits, are not modeled. The docstrings say these are out of scope.
- Case cannot express whether the supplemental retirement plan allows the contributions (a P04 condition). It also cannot express a state employee's quit that is governed by subdivisions (b)/(c) alongside (a). wageDueMinutes ignores isStateEmployee and leave elections, so for leave covered by a P04 election it still reports the general 72h deadline.
- electionWorkdaysBeforeLastDay is given as a number rather than worked out from dates and workday calendars, and Date is never checked for validity (e.g. month 13). Neither affects outputs for valid inputs.
-/

namespace CaliforniaLaw.LAB.S202

/-- A calendar date (Gregorian). -/
structure Date where
  /-- Four-digit year, e.g. 2019. -/
  year : Nat := 2019
  /-- Month number 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- How the employment ended (P01, P07). -/
inductive Separation where
  /-- The employee quit (resigned). P01, P07. -/
  | quit
  /-- The employee retired (not a disability retirement). P07. -/
  | retire
  /-- The employee disability retired. P07. -/
  | disabilityRetire
  /-- Any other ending (fired, laid off, etc.); not covered by the facts here. -/
  | other
  deriving DecidableEq, Repr

/-- Which payment option the employee's written election chose under subdivision (c) (P08 to P20). -/
inductive LeaveChoice where
  /-- No election was made. -/
  | none
  /-- Option (1), P09: contribute the entire deferred payment to a 401(k), 403(b) or 457 account. -/
  | contributeAll
  /-- Option (2), P12: contribute part to the plan account and take the remaining unused leave as cash. -/
  | contributeSplit
  /-- Option (3), P18: receive a lump-sum payment of all the deferred unused leave. -/
  | lumpSum
  deriving DecidableEq, Repr

/-- The facts about one employee's separation from employment. -/
structure Case where
  /-- The employee has a written contract for a definite period (P01). If true, P01's deadline does not apply. -/
  hasWrittenDefiniteContract : Bool := false
  /-- How the employment ended (P01, P07). -/
  separation : Separation := Separation.quit
  /-- Hours of advance notice of intent to quit that the employee actually gave the employer before quitting; 0 if none (P01). 72 or more counts as the 72-hour notice. -/
  noticeHours : Nat := 0
  /-- The employee asked for payment by mail AND designated a mailing address (P02). -/
  requestedMailWithAddress : Bool := false
  /-- The employee is a state employee and the employer is the state (P04, P07). -/
  isStateEmployee : Bool := false
  /-- The employee's last (final) day of employment (P10, P13, P17, P20). -/
  lastDay : Date := {}
  /-- The employee submitted a written election to the appointing power under subdivision (c) (P07). -/
  submittedWrittenElection : Bool := false
  /-- Number of workdays before the final day of employment on which the written election was submitted (P07). Needs to be at least 5. -/
  electionWorkdaysBeforeLastDay : Nat := 0
  /-- The option chosen in the written election (P08 to P20). -/
  choice : LeaveChoice := LeaveChoice.none
  /-- Some of the employee's unused leave (vacation, annual leave, holiday leave, sick leave due to disability retirement, or compensating time off for earlier overtime) extends past the November pay period for the employee (P16, P19). -/
  leaveExtendsPastNovemberPayPeriod : Bool := false
  deriving DecidableEq, Repr

/-- Latest time, in minutes after the moment of quitting, by which the employee's final wages must be paid, under P01 to P03. `some 0` means due at the time of quitting; `some 4320` means 72 hours. `none` means the section sets no deadline for this case (the employee did not quit, or has a written contract for a definite period). Mailing to a requested address counts as payment on the mailing date (P03), so this is the deadline for mailing. Does NOT cover the leave-payout rules for state employees in subdivisions (b) and (c). -/
/-
P01: "If an employee not having a written contract for a definite period quits his or her
employment, his or her wages shall become due and payable not later than 72 hours thereafter,
unless the employee has given 72 hours previous notice of his or her intention to quit, in which
case the employee is entitled to his or her wages at the time of quitting."
P02/P03: mail payment is allowed, and "The date of the mailing shall constitute the date of
payment", so the deadline stays 72 hours (the mailing deadline).
Reading: 72 or more hours of notice counts as "72 hours previous notice".
-/
def wageDueMinutes (c : Case) : Option Nat :=
  if c.hasWrittenDefiniteContract then none
  else if c.separation = Separation.quit then
    if c.noticeHours ≥ 72 then some 0 else some 4320
  else none

/-- For a state employee who quit, retired or disability retired and made a valid written election under subdivision (c) that includes cash payment (options (2) or (3), P12 to P20), the latest date by which that cash payment of deferred leave must be tendered. `none` means no such deadline applies (no valid election, an election of option (1) with no cash, or no leave deferred into the next year). Does NOT cover the plan-deposit deadline, annual deferral limits, or the subdivision (b) immediate-payment rule. -/
/-
P07: "when a state employee quits, retires, or disability retires ... the employee may, at least
five workdays prior to his or her final day of employment, submit a written election".
P17/P20: "Payments shall be tendered ... no later than February 1 in the year following the
employee's last day of employment."
P16/P19: "Only that portion of leave that extends past the November pay period for the employee
shall be deferred into the next calendar year." (no such leave: nothing deferred, so no deadline)
P09: option (1) is all contribution, so no cash.
Reading (P13): for option (2), the cash deadline applies even if the last day is before
November 1; see the open points above.
-/
def deferredCashPaymentDeadline (c : Case) : Option Date :=
  let qualifyingSeparation :=
    c.separation = Separation.quit || c.separation = Separation.retire
      || c.separation = Separation.disabilityRetire
  let cash :=
    c.choice = LeaveChoice.contributeSplit || c.choice = LeaveChoice.lumpSum
  if c.isStateEmployee && qualifyingSeparation && c.submittedWrittenElection
      && c.electionWorkdaysBeforeLastDay ≥ 5 && cash
      && c.leaveExtendsPastNovemberPayPeriod then
    some { year := c.lastDay.year + 1, month := 2, day := 1 }
  else none

-- Tests
#guard wageDueMinutes {} = some 4320
#guard wageDueMinutes { noticeHours := 72 } = some 0
#guard wageDueMinutes { noticeHours := 71 } = some 4320
#guard wageDueMinutes { requestedMailWithAddress := true } = some 4320
#guard wageDueMinutes { hasWrittenDefiniteContract := true } = none
#guard wageDueMinutes { separation := Separation.other } = none
#guard deferredCashPaymentDeadline
    { isStateEmployee := true, submittedWrittenElection := true,
      electionWorkdaysBeforeLastDay := 5, choice := LeaveChoice.lumpSum,
      leaveExtendsPastNovemberPayPeriod := true, lastDay := { year := 2024, month := 12, day := 31 } }
  = some { year := 2025, month := 2, day := 1 }
#guard deferredCashPaymentDeadline
    { isStateEmployee := true, submittedWrittenElection := true,
      electionWorkdaysBeforeLastDay := 4, choice := LeaveChoice.lumpSum,
      leaveExtendsPastNovemberPayPeriod := true } = none
#guard deferredCashPaymentDeadline
    { isStateEmployee := true, submittedWrittenElection := true,
      electionWorkdaysBeforeLastDay := 6, choice := LeaveChoice.contributeAll,
      leaveExtendsPastNovemberPayPeriod := true } = none
#guard deferredCashPaymentDeadline
    { isStateEmployee := true, submittedWrittenElection := true,
      electionWorkdaysBeforeLastDay := 6, choice := LeaveChoice.contributeSplit,
      leaveExtendsPastNovemberPayPeriod := false } = none
#guard deferredCashPaymentDeadline
    { isStateEmployee := true, submittedWrittenElection := true,
      electionWorkdaysBeforeLastDay := 6, choice := LeaveChoice.contributeSplit,
      separation := Separation.retire, leaveExtendsPastNovemberPayPeriod := true,
      lastDay := { year := 2020, month := 11, day := 1 } }
  = some { year := 2021, month := 2, day := 1 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- quit, no notice (P01): no 72-hour notice: due not later than 72 hours (4320 minutes) after quitting
#guard (wageDueMinutes {separation := Separation.quit, noticeHours := 0} == (some 4320 : Option Nat))

-- quit, 71 hours notice (P01): one hour short of 72 hours notice, so 72-hour deadline
#guard (wageDueMinutes {separation := Separation.quit, noticeHours := 71} == (some 4320 : Option Nat))

-- quit, exactly 72 hours notice (P01): 72 hours previous notice: wages due at the time of quitting
#guard (wageDueMinutes {separation := Separation.quit, noticeHours := 72} == (some 0 : Option Nat))

-- quit, 73 hours notice (P01): more than 72 hours notice still includes 72 hours notice: due at quitting
#guard (wageDueMinutes {separation := Separation.quit, noticeHours := 73} == (some 0 : Option Nat))

-- written definite contract, no notice (P01): P01 only applies to employees not having a written contract for a definite period
#guard (wageDueMinutes {hasWrittenDefiniteContract := true, separation := Separation.quit, noticeHours := 0} == (none : Option Nat))

-- written definite contract, 72 hours notice (P01): contract excludes P01 even with notice
#guard (wageDueMinutes {hasWrittenDefiniteContract := true, separation := Separation.quit, noticeHours := 72} == (none : Option Nat))

-- retired, not quit (P01): P01 deadline applies only when the employee quits
#guard (wageDueMinutes {separation := Separation.retire} == (none : Option Nat))

-- other separation (P01): not a quit; section sets no deadline
#guard (wageDueMinutes {separation := Separation.other, noticeHours := 100} == (none : Option Nat))

-- quit no notice, mail requested (P01 P02 P03): mailing date counts as payment date; deadline remains 72 hours
#guard (wageDueMinutes {separation := Separation.quit, noticeHours := 0, requestedMailWithAddress := true} == (some 4320 : Option Nat))

-- state employee quits without notice (P01 P04): P01 applies to any employee without a definite contract; (b)/(c) concern only leave payout
#guard (wageDueMinutes {separation := Separation.quit, noticeHours := 0, isStateEmployee := true} == (some 4320 : Option Nat))

-- lump sum, 5 workdays, quit (P07 P18 P19 P20): valid election exactly 5 workdays before; tender by February 1 of following year
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.quit, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 5, choice := LeaveChoice.lumpSum, leaveExtendsPastNovemberPayPeriod := true, lastDay := {year := 2020, month := 12, day := 15}} == (some ({year := 2021, month := 2, day := 1} : Date) : Option Date))

-- lump sum, 4 workdays (P07): election must be at least five workdays before final day
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.quit, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 4, choice := LeaveChoice.lumpSum, leaveExtendsPastNovemberPayPeriod := true, lastDay := {year := 2020, month := 12, day := 15}} == (none : Option Date))

-- lump sum, 6 workdays (P07 P20): more than five workdays is at least five
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.quit, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 6, choice := LeaveChoice.lumpSum, leaveExtendsPastNovemberPayPeriod := true, lastDay := {year := 2020, month := 12, day := 15}} == (some ({year := 2021, month := 2, day := 1} : Date) : Option Date))

-- no written election submitted (P07): deferral requires a written election
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.quit, submittedWrittenElection := false, electionWorkdaysBeforeLastDay := 5, choice := LeaveChoice.lumpSum, leaveExtendsPastNovemberPayPeriod := true, lastDay := {year := 2020, month := 12, day := 15}} == (none : Option Date))

-- not a state employee (P07): subdivision (c) applies only to state employees leaving state employment
#guard (deferredCashPaymentDeadline {isStateEmployee := false, separation := Separation.quit, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 5, choice := LeaveChoice.lumpSum, leaveExtendsPastNovemberPayPeriod := true, lastDay := {year := 2020, month := 12, day := 15}} == (none : Option Date))

-- other separation (fired) (P07): (c) covers only quits, retires, or disability retires
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.other, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 5, choice := LeaveChoice.lumpSum, leaveExtendsPastNovemberPayPeriod := true, lastDay := {year := 2020, month := 12, day := 15}} == (none : Option Date))

-- retire, lump sum (P07 P20): retirement is covered by (c)
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.retire, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 5, choice := LeaveChoice.lumpSum, leaveExtendsPastNovemberPayPeriod := true, lastDay := {year := 2020, month := 12, day := 15}} == (some ({year := 2021, month := 2, day := 1} : Date) : Option Date))

-- disability retire, lump sum (P07 P20): disability retirement is covered by (c)
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.disabilityRetire, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 5, choice := LeaveChoice.lumpSum, leaveExtendsPastNovemberPayPeriod := true, lastDay := {year := 2020, month := 12, day := 15}} == (some ({year := 2021, month := 2, day := 1} : Date) : Option Date))

-- contribute all, no cash (P09 P10): option (1) has no cash payment
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.quit, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 5, choice := LeaveChoice.contributeAll, leaveExtendsPastNovemberPayPeriod := true, lastDay := {year := 2020, month := 12, day := 15}} == (none : Option Date))

-- election chose nothing (P08): no cash option chosen
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.quit, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 5, choice := LeaveChoice.none, leaveExtendsPastNovemberPayPeriod := true, lastDay := {year := 2020, month := 12, day := 15}} == (none : Option Date))

-- lump sum, no leave past November pay period (P19): only leave extending past the November pay period is deferred; none here, so nothing deferred
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.quit, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 5, choice := LeaveChoice.lumpSum, leaveExtendsPastNovemberPayPeriod := false, lastDay := {year := 2020, month := 12, day := 15}} == (none : Option Date))

-- split, last day exactly November 1 (P12 P13 P16 P17): on or after November 1 qualifies; cash tendered by February 1 of the following year
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.quit, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 5, choice := LeaveChoice.contributeSplit, leaveExtendsPastNovemberPayPeriod := true, lastDay := {year := 2019, month := 11, day := 1}} == (some ({year := 2020, month := 2, day := 1} : Date) : Option Date))

-- split, last day Dec 31 (P12 P17): year following 2022 is 2023
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.retire, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 10, choice := LeaveChoice.contributeSplit, leaveExtendsPastNovemberPayPeriod := true, lastDay := {year := 2022, month := 12, day := 31}} == (some ({year := 2023, month := 2, day := 1} : Date) : Option Date))

-- split, no leave past November pay period (P16): no cash portion deferred into next year
#guard (deferredCashPaymentDeadline {isStateEmployee := true, separation := Separation.quit, submittedWrittenElection := true, electionWorkdaysBeforeLastDay := 5, choice := LeaveChoice.contributeSplit, leaveExtendsPastNovemberPayPeriod := false, lastDay := {year := 2020, month := 11, day := 20}} == (none : Option Date))

end CaliforniaLaw.LAB.S202
