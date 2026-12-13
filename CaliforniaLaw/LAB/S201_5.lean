/-!
# Labor Code § 201.5

Status: **passed**

## The law

Stats. 2006, Ch. 824, Sec. 2 (AB 3051, 2005-06 session). In force from 2007-01-01.

**P01** (a) For purposes of this section, the following definitions apply:

**P02** (1) “An employee engaged in the production or broadcasting of motion pictures” means an employee to whom both of the following apply:

**P03** (A) The employee’s job duties relate to or support the production or broadcasting of motion pictures or the facilities or equipment used in the production or broadcasting of motion pictures.

**P04** (B) The employee is hired for a period of limited duration to render services relating to or supporting a particular motion picture production or broadcasting project, or is hired on the basis of one or more daily or weekly calls.

**P05** (2) “Daily or weekly call” means an employment that, by its terms, will expire at the conclusion of one day or one week, unless renewed.

**P06** (3) “Next regular payday” means the day designated by the employer, pursuant to Section 204, for payment of wages earned during the payroll period in which the termination occurs.

**P07** (4) “Production or broadcasting of motion pictures” means the development, creation, presentation, or broadcasting of theatrical or televised motion pictures, television programs, commercial advertisements, music videos, or any other moving images, including, but not limited to, productions made for entertainment, commercial, religious, or educational purposes, whether these productions are presented by means of film, tape, live broadcast, cable, satellite transmission, Web cast, or any other technology that is now in use or may be adopted in the future.

**P08** (b) An employee engaged in the production or broadcasting of motion pictures whose employment terminates is entitled to receive payment of the wages earned and unpaid at the time of the termination by the next regular payday.

**P09** (c) The payment of wages to employees covered by this section may be mailed to the employee or made available to the employee at a location specified by the employer in the county where the employee was hired or performed labor.

**P10** The payment shall be deemed to have been made on the date that the employee’s wages are mailed to the employee or made available to the employee at the location specified by the employer, whichever is earlier.

**P11** (d) For purposes of this section, an employment terminates when the employment relationship ends, whether by discharge, lay off, resignation, completion of employment for a specified term, or otherwise.

**P12** (e) Nothing in this section prohibits the parties to a valid collective bargaining agreement from establishing alternative provisions for final payment of wages to employees covered by this section if those provisions do not exceed the time limitation established in Section 204.
-/

/-!
## Choices made where the text is open

- "by the next regular payday" is read as inclusive: payment on the payday itself is on time. Confirm.
- A valid CBA deadline is read as replacing the next regular payday when it is within the Section 204 limit; the header supplies "within the limit" as a fact. The Section 204 limit itself is not in this file.
- The due day is returned for a covered, terminated employee even if unpaid wages are zero. Confirm.
- Payment is "made available ... at a location specified by the employer in the county where the employee was hired or performed labor"; the header assumes wagesAvailableDay is only set when that location condition is met.
- Header gap: no fact says whether the CBA deadline applies only to employees covered by a CBA; it is assumed the caller sets the CBA fields only when one covers the employee.
- Whether a hire is "for a period of limited duration" for "a particular" project is a judgment left to a court; it is an input.
- Covered, terminated employee with zero unpaid wages and no payment made: whether paidOnTime is true (nothing owed) or false (not paid).
- Not terminated but wages paid: paidOnTime value (header implies false only via "not covered").
-/

/-!
## Points a checker marked as unclear or missing

- paidOnTime is false when no payment is recorded even though unpaidWagesCents is 0. Nothing was owed, so it is arguable whether that is a failure. The doc comment states this behavior: 'False if ... not paid'.
- when a P12 CBA deadline is within the Section 204 limit, it replaces the next regular payday even if it is later. That is a fair reading of 'alternative provisions'.
- P09 requires the pickup location to be in the county where the employee was hired or worked. The model folds this into wagesAvailableDay and cannot represent availability at an out-of-county location.
-/

namespace CaliforniaLaw.LAB.S201_5

/-- A motion picture employee whose employment ended (LAB 201.5). All days are day numbers on one common calendar count. -/
structure Case where
  /-- P03: job duties relate to or support production or broadcasting of motion pictures (P07 definition) or their facilities or equipment. -/
  dutiesRelateToProduction : Bool := false
  /-- P04: hired for limited duration for a particular production/broadcasting project. -/
  hiredForLimitedDuration : Bool := false
  /-- P04, P05: hired on one or more daily or weekly calls (employment by its terms expires after one day or week unless renewed). -/
  hiredOnDailyOrWeeklyCall : Bool := false
  /-- P11: the employment relationship ended (discharge, lay off, resignation, completion of term, or otherwise). -/
  employmentTerminated : Bool := false
  /-- P08: wages earned and unpaid at termination, in cents. -/
  unpaidWagesCents : Nat := 0
  /-- P06: day number of the next regular payday, designated by the employer under Section 204 for the payroll period in which termination occurred. -/
  nextRegularPayday : Nat := 0
  /-- P12: a valid collective bargaining agreement provides an alternative final-pay deadline: day number, if any. -/
  cbaAlternativeDeadlineDay : Option Nat := none
  /-- P12: that alternative does not exceed the time limit in Section 204. -/
  cbaAlternativeWithinSection204Limit : Bool := false
  /-- P10: day number wages were mailed to the employee, if mailed. -/
  wagesMailedDay : Option Nat := none
  /-- P09, P10: day number wages were made available at the employer's specified location in the county of hire or work, if so. -/
  wagesAvailableDay : Option Nat := none
  deriving DecidableEq, Repr

-- P02: "'An employee engaged in the production or broadcasting of motion pictures' means an
-- employee to whom both of the following apply: (A) The employee's job duties relate to or support
-- the production or broadcasting of motion pictures ... (B) The employee is hired for a period of
-- limited duration ... or is hired on the basis of one or more daily or weekly calls."
-- P11: "an employment terminates when the employment relationship ends".
-- (A) AND (B1 OR B2), and the employment must have terminated for (b) to apply.
def isCovered (c : Case) : Bool :=
  c.dutiesRelateToProduction && (c.hiredForLimitedDuration || c.hiredOnDailyOrWeeklyCall) &&
  c.employmentTerminated

/-- Day number by which final wages must be paid (P08, P12). none if the employee is not covered or has not terminated. Does not cover other wage-payment sections. -/
-- P08: "An employee engaged in the production or broadcasting of motion pictures whose employment
-- terminates is entitled to receive payment of the wages earned and unpaid at the time of the
-- termination by the next regular payday."
-- P12: "Nothing in this section prohibits the parties to a valid collective bargaining agreement
-- from establishing alternative provisions for final payment of wages ... if those provisions do
-- not exceed the time limitation established in Section 204."
-- A CBA deadline replaces the payday only if it is within the Section 204 limit.
-- The deadline is given even when unpaid wages are zero.
def paymentDueDay (c : Case) : Option Nat :=
  if isCovered c then
    match c.cbaAlternativeDeadlineDay with
    | some d => if c.cbaAlternativeWithinSection204Limit then some d else some c.nextRegularPayday
    | none => some c.nextRegularPayday
  else none

-- P10: "The payment shall be deemed to have been made on the date that the employee's wages are
-- mailed to the employee or made available to the employee at the location specified by the
-- employer, whichever is earlier."
def deemedPaymentDay (c : Case) : Option Nat :=
  match c.wagesMailedDay, c.wagesAvailableDay with
  | some m, some a => some (min m a)
  | some m, none => some m
  | none, some a => some a
  | none, none => none

/-- True if the wages were paid on time: payment is deemed made on the earlier of the mailing day and the made-available day (P10) and that day is no later than the due day. False if not covered, not paid, or late. -/
-- P08 (by the next regular payday) read as inclusive of the payday itself.
def paidOnTime (c : Case) : Bool :=
  match paymentDueDay c, deemedPaymentDay c with
  | some d, some p => Nat.ble p d
  | _, _ => false

def testBase : Case :=
  { dutiesRelateToProduction := true, hiredForLimitedDuration := true,
    employmentTerminated := true, nextRegularPayday := 100 }

#guard paymentDueDay testBase == some 100
#guard paymentDueDay { testBase with hiredForLimitedDuration := false } == none
#guard paymentDueDay { testBase with hiredForLimitedDuration := false, hiredOnDailyOrWeeklyCall := true } == some 100
#guard paymentDueDay { testBase with dutiesRelateToProduction := false } == none
#guard paymentDueDay { testBase with employmentTerminated := false } == none
#guard paymentDueDay { testBase with cbaAlternativeDeadlineDay := some 120, cbaAlternativeWithinSection204Limit := true } == some 120
#guard paymentDueDay { testBase with cbaAlternativeDeadlineDay := some 120, cbaAlternativeWithinSection204Limit := false } == some 100
#guard paidOnTime { testBase with wagesMailedDay := some 100 } == true
#guard paidOnTime { testBase with wagesMailedDay := some 101 } == false
#guard paidOnTime { testBase with wagesMailedDay := some 99 } == true
#guard paidOnTime { testBase with wagesMailedDay := some 105, wagesAvailableDay := some 98 } == true
#guard paidOnTime { testBase with wagesMailedDay := some 98, wagesAvailableDay := some 105 } == true
#guard paidOnTime testBase == false
#guard paidOnTime { testBase with dutiesRelateToProduction := false, wagesMailedDay := some 50 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- due next regular payday (P02 P03 P04 P06 P08): covered employee is paid by next regular payday
#guard (paymentDueDay {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100} == (some 100 : Option Nat))

-- daily call employee due (P04 P05 P08): hired on daily or weekly calls satisfies (B)
#guard (paymentDueDay {dutiesRelateToProduction := true, hiredOnDailyOrWeeklyCall := true, employmentTerminated := true, nextRegularPayday := 100} == (some 100 : Option Nat))

-- duties unrelated (P02 P03): both (A) and (B) must apply
#guard (paymentDueDay {hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100} == (none : Option Nat))

-- not limited nor call (P02 P04): (B) not met
#guard (paymentDueDay {dutiesRelateToProduction := true, employmentTerminated := true, nextRegularPayday := 100} == (none : Option Nat))

-- not terminated (P08 P11): no termination
#guard (paymentDueDay {dutiesRelateToProduction := true, hiredForLimitedDuration := true, nextRegularPayday := 100} == (none : Option Nat))

-- CBA earlier deadline within 204 (P12): valid CBA alternative provision governs
#guard (paymentDueDay {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, cbaAlternativeDeadlineDay := some 90, cbaAlternativeWithinSection204Limit := true} == (some 90 : Option Nat))

-- CBA later deadline within 204 (P12): CBA may set alternative if not exceeding Section 204 limit
#guard (paymentDueDay {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, cbaAlternativeDeadlineDay := some 120, cbaAlternativeWithinSection204Limit := true} == (some 120 : Option Nat))

-- CBA exceeds 204 limit (P08 P12): alternative not permitted; next regular payday applies
#guard (paymentDueDay {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, cbaAlternativeDeadlineDay := some 120} == (some 100 : Option Nat))

-- mailed on payday (P08 P10): by the next regular payday
#guard (paidOnTime {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, wagesMailedDay := some 100} == true)

-- mailed day before (P08 P10): before the deadline
#guard (paidOnTime {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, wagesMailedDay := some 99} == true)

-- mailed day after (P08 P10): late
#guard (paidOnTime {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, wagesMailedDay := some 101} == false)

-- available earlier than mailed (P09 P10): deemed paid on earlier date, day 100
#guard (paidOnTime {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, wagesMailedDay := some 105, wagesAvailableDay := some 100} == true)

-- mailed earlier than available (P09 P10): deemed paid on earlier date, day 98
#guard (paidOnTime {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, wagesMailedDay := some 98, wagesAvailableDay := some 110} == true)

-- available only, late (P09 P10): day 101 after payday 100
#guard (paidOnTime {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, wagesAvailableDay := some 101} == false)

-- both late (P10): earlier is 101, still late
#guard (paidOnTime {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, wagesMailedDay := some 102, wagesAvailableDay := some 101} == false)

-- never paid (P08): not paid
#guard (paidOnTime {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100} == false)

-- not covered, paid (P02): not covered: false by definition
#guard (paidOnTime {hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, wagesMailedDay := some 50} == false)

-- CBA earlier deadline missed (P10 P12): CBA deadline 90 governs; 95 is late
#guard (paidOnTime {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, cbaAlternativeDeadlineDay := some 90, cbaAlternativeWithinSection204Limit := true, wagesMailedDay := some 95} == false)

-- CBA later deadline met (P10 P12): CBA deadline 120 governs
#guard (paidOnTime {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, cbaAlternativeDeadlineDay := some 120, cbaAlternativeWithinSection204Limit := true, wagesMailedDay := some 110} == true)

-- invalid CBA, late vs payday (P08 P12): CBA exceeds 204; payday 100 governs
#guard (paidOnTime {dutiesRelateToProduction := true, hiredForLimitedDuration := true, employmentTerminated := true, nextRegularPayday := 100, cbaAlternativeDeadlineDay := some 120, wagesMailedDay := some 110} == false)

end CaliforniaLaw.LAB.S201_5
