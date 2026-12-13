/-!
# Labor Code § 203

Status: **passed with doubts**

## The law

Stats. 2019, Ch. 700, Sec. 2.5 (SB 286, 2019-20 session). In force from 2020-01-01.

**P01** (a) If an employer willfully fails to pay, without abatement or reduction, in accordance with Sections 201, 201.3, 201.5, 201.6, 201.8, 201.9, 202, and 205.5, any wages of an employee who is discharged or who quits, the wages of the employee shall continue as a penalty from the due date thereof at the same rate until paid or until an action therefor is commenced; but the wages shall not continue for more than 30 days.

**P02** An employee who secretes or absents themselves to avoid payment to
them, or who refuses to receive the payment when fully tendered to them, including any penalty then accrued under this section, is not entitled to any benefit under this section for the time during which the employee so avoids payment.

**P03** (b) Suit may be filed for these penalties at any time before the expiration of the statute of limitations on an action for the wages from which the penalties arise.
-/

/-!
## Doubts

- Under P02, a refused tender only counts against the employee if it was a full tender, and a full tender has to include any penalty already accrued. The doc comment for daysAvoidingPaymentWithinPenaltyPeriod says only 'refused a full tender' and never says the tender must include the accrued penalty. Its example ('full tender refused on day 5') suggests the final wages alone are enough. Two careful readers would fill this field differently, and one who follows the example would cut the penalty when the section does not. For example: Final wages fall due on day 0. On day 10 the employer offers only the unpaid wages and no penalty, and the employee refuses. Under the section this was not a full tender, so days 10 to 30 still count and the penalty is 30 days of wages. A reader who treats the wages-only offer as a full tender enters 21 avoidance days, and the penalty comes out as 9 days.
- Under P02, being absent counts against the employee only if they secrete or absent themselves 'to avoid payment'. The doc comment says the employee is avoiding payment 'on every day from when they first secreted or absented themselves', which drops that purpose. A reader who follows the doc comment counts any absence. For example: On the day they quit, the employee moves out of state for a new job and leaves no forwarding address. They are not trying to avoid being paid, and the employer never pays. Under the section none of those days count against the employee, so the penalty is 30 days. Under the doc comment's wording they 'absented themselves' from day 1, so the field is 30 and the penalty is 0.
-/

/-!
## Choices made where the text is open

- Whether `suitTimely` should depend on the P01 conditions (e.g. not willful, not separated). P03 says suit "may be filed for these penalties"; if no penalty arises, it is unclear whether the suit is "timely" or the question is moot. Left out.
- How to get a daily rate for employees not paid by the day (hourly with varying hours, salary, commission). The section says only "the same rate". Left out; the cases use a given daily rate.
- A `daysAvoidingPaymentWithinPenaltyPeriod` larger than the capped day count is outside the field's definition, so the result is not set by the text. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'at the same rate' - the section gives no method for deriving a daily rate for hourly-varying, salaried or commissioned employees; the case supplies dailyRateCents precomputed, so different derivation methods change the answer outside the model.
- P01 'until paid' - partial payment after the due date (some but not all wages paid later) cannot be expressed; daysDueUntilPaidOrSuit is a single count, so whether a partial later payment stops or reduces the running penalty is decided by whoever fills in the field.
-/

namespace CaliforniaLaw.LAB.S203

/-- A calendar date. -/
structure Date where
  /-- Four-digit year. -/
  year : Nat
  /-- Month, 1 to 12. -/
  month : Nat
  /-- Day of month, 1 to 31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Result of a question under this text. This text is in force from 2020-01-01. -/
inductive Ruling (α : Type) where
  /-- The wages fell due before 2020-01-01, so this text does not decide the case
      (another version may govern). This does NOT mean no penalty is owed. -/
  | notGoverned : Ruling α
  /-- This text governs, and the answer is the value. -/
  | answer : α → Ruling α
  deriving DecidableEq, Repr

/-- Facts about one employee's unpaid final wages (LAB:203, waiting-time penalty). -/
structure Case where
  /-- Header: the date the unpaid wages fell due. The section says only that it is "in force
      from 2020-01-01"; this file fixes the rule that the due date alone decides, for both
      functions, whatever dates the penalty days or the suit fall on. A due date before
      2020-01-01 means this text does not govern (both functions return
      `Ruling.notGoverned`). -/
  dueDate : Date := { year := 2020, month := 1, day := 1 }
  /-- P01: the employee was discharged or quit (separated from employment). -/
  separated : Bool := true
  /-- P01: the unpaid wages are wages due under Sections 201, 201.3, 201.5,
      201.6, 201.8, 201.9, 202 or 205.5 (decided under those sections; one yes/no). -/
  wagesDueUnderListedSections : Bool := true
  /-- P01: some of the wages due were not paid in full when due. This is true also when the
      employer paid part of the final wages but left part unpaid (for example, an
      unauthorized deduction never repaid). The phrase "without abatement or reduction"
      describes the payment owed (it must be paid in full), so it is not a separate field. -/
  wagesNotPaidWhenDue : Bool := true
  /-- P01: the employer's failure to pay was willful (one yes/no; a fact for a court). -/
  willful : Bool := true
  /-- P01: the daily rate of the employee's wages, in cents per day ("the same rate").
      The section gives no method for employees not paid by the day (hourly with varying
      hours, salary, commission); the case supplies this number already worked out, and
      the functions use it as given. Whoever writes a case must state how the figure was
      derived; the section does not choose among methods (last day's pay, average,
      scheduled hours), so cases should use employees whose daily rate is plain. -/
  dailyRateCents : Nat := 0
  /-- P01: calendar days (weekends included) from the due date until the earlier of
      (a) the wages actually being paid or (b) an action for them being commenced. The due
      date is day 0, so payment on the due date gives 0 and payment 5 days later gives 5.
      A tender the employee refuses is not payment. If neither payment nor suit has
      happened, count to the day the question is asked. -/
  daysDueUntilPaidOrSuit : Nat := 0
  /-- P02: among days 1 to N after the due date, where N is `daysDueUntilPaidOrSuit` or 30,
      whichever is smaller, the number of days on which the employee was avoiding payment.
      The employee is avoiding payment on every day from when they (a) secreted or absented
      themselves IN ORDER TO avoid payment (absence for another reason, such as moving away
      for a job, does not count), or (b) refused a FULL tender, until they stop (for example
      by accepting payment); that first day is included. A tender is full only if it offers
      all the wages due AND any penalty already accrued under this section on the day of the
      tender; a tender of the wages alone is not full, and refusing it does not count. Days
      after day N are not counted here. Example: wages and the penalty accrued so far are
      tendered on day 5 and refused, never accepted, no suit: with N = 30 this is 26.
      Example: only the wages are tendered on day 10 and refused: those days do not count. -/
  daysAvoidingPaymentWithinPenaltyPeriod : Nat := 0
  /-- P03: the date a suit for the penalties is (or would be) filed. -/
  filingDate : Date := { year := 2020, month := 1, day := 1 }
  /-- P03: the last day on which an action for the underlying wages could still be filed
      (the end of the statute of limitations on the wages; the period itself is not in this
      section). A suit filed on or before this date is timely. -/
  wageLimitationLastDay : Date := { year := 2020, month := 1, day := 1 }
  deriving DecidableEq, Repr

/-- Helper: `a` is on or before `b` (year, then month, then day). -/
def dateLe (a b : Date) : Bool :=
  a.year < b.year ||
  (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

/-- Helper: the due date is before 2020-01-01, so this text does not govern.
    Header: "A due date before 2020-01-01 means this text does not govern". -/
def beforeEffective (c : Case) : Bool :=
  !(dateLe { year := 2020, month := 1, day := 1 } c.dueDate)

/-- Waiting-time penalty owed to the employee, in cents.
    P01: "If an employer willfully fails to pay, without abatement or reduction, in
    accordance with Sections 201, 201.3, 201.5, 201.6, 201.8, 201.9, 202, and 205.5, any
    wages of an employee who is discharged or who quits, the wages of the employee shall
    continue as a penalty from the due date thereof at the same rate until paid or until an
    action therefor is commenced; but the wages shall not continue for more than 30 days."
    P02: "is not entitled to any benefit under this section for the time during which the
    employee so avoids payment." The avoided days (already limited to the 30-day period by
    the header) are subtracted; subtraction stops at 0.
    Plainest reading: all four conditions must hold, otherwise the answer is 0. -/
def penaltyCents (c : Case) : Ruling Nat :=
  if beforeEffective c then Ruling.notGoverned
  else if c.separated && c.wagesDueUnderListedSections && c.wagesNotPaidWhenDue && c.willful then
    Ruling.answer
      (c.dailyRateCents *
        (Nat.min c.daysDueUntilPaidOrSuit 30 - c.daysAvoidingPaymentWithinPenaltyPeriod))
  else Ruling.answer 0

/-- P03: "Suit may be filed for these penalties at any time before the expiration of the
    statute of limitations on an action for the wages from which the penalties arise."
    Timely when the filing date is on or before the last day for the wages action
    (the header says a suit filed on that date is timely). -/
def suitTimely (c : Case) : Ruling Bool :=
  if beforeEffective c then Ruling.notGoverned
  else Ruling.answer (dateLe c.filingDate c.wageLimitationLastDay)

-- Tests
#guard penaltyCents { dailyRateCents := 1000, daysDueUntilPaidOrSuit := 10 } == Ruling.answer 10000
#guard penaltyCents { dailyRateCents := 1000, daysDueUntilPaidOrSuit := 30 } == Ruling.answer 30000
#guard penaltyCents { dailyRateCents := 1000, daysDueUntilPaidOrSuit := 31 } == Ruling.answer 30000
#guard penaltyCents { dailyRateCents := 1000, daysDueUntilPaidOrSuit := 29 } == Ruling.answer 29000
#guard penaltyCents { dailyRateCents := 1000, daysDueUntilPaidOrSuit := 0 } == Ruling.answer 0
#guard penaltyCents { dailyRateCents := 1000, daysDueUntilPaidOrSuit := 60, daysAvoidingPaymentWithinPenaltyPeriod := 26 } == Ruling.answer 4000
#guard penaltyCents { dailyRateCents := 1000, daysDueUntilPaidOrSuit := 5, daysAvoidingPaymentWithinPenaltyPeriod := 5 } == Ruling.answer 0
#guard penaltyCents { dailyRateCents := 1000, daysDueUntilPaidOrSuit := 10, willful := false } == Ruling.answer 0
#guard penaltyCents { dailyRateCents := 1000, daysDueUntilPaidOrSuit := 10, dueDate := { year := 2019, month := 12, day := 31 } } == Ruling.notGoverned
#guard suitTimely { filingDate := { year := 2022, month := 5, day := 1 }, wageLimitationLastDay := { year := 2022, month := 5, day := 1 } } == Ruling.answer true
#guard suitTimely { filingDate := { year := 2022, month := 5, day := 2 }, wageLimitationLastDay := { year := 2022, month := 5, day := 1 } } == Ruling.answer false
#guard suitTimely { filingDate := { year := 2022, month := 4, day := 30 }, wageLimitationLastDay := { year := 2022, month := 5, day := 1 } } == Ruling.answer true
#guard suitTimely { dueDate := { year := 2019, month := 6, day := 1 } } == Ruling.notGoverned

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 30 days (P01): wages continue for 30 days at the same rate: 12345 * 30 = 370350
#guard (penaltyCents { dailyRateCents := 12345, daysDueUntilPaidOrSuit := 30 } == (Ruling.answer 370350 : Ruling Nat))

-- 29 days, one under the cap (P01): under 30 days, every day counts: 10000 * 29
#guard (penaltyCents { dailyRateCents := 10000, daysDueUntilPaidOrSuit := 29 } == (Ruling.answer 290000 : Ruling Nat))

-- 31 days, one over the cap (P01): shall not continue for more than 30 days: 10000 * 30
#guard (penaltyCents { dailyRateCents := 10000, daysDueUntilPaidOrSuit := 31 } == (Ruling.answer 300000 : Ruling Nat))

-- long delay, 200 days (P01): capped at 30 days
#guard (penaltyCents { dailyRateCents := 10000, daysDueUntilPaidOrSuit := 200 } == (Ruling.answer 300000 : Ruling Nat))

-- paid on the due date (P01): zero days from due date until paid
#guard (penaltyCents { dailyRateCents := 10000, daysDueUntilPaidOrSuit := 0 } == (Ruling.answer 0 : Ruling Nat))

-- paid one day late (P01): one day at the daily rate
#guard (penaltyCents { dailyRateCents := 10000, daysDueUntilPaidOrSuit := 1 } == (Ruling.answer 10000 : Ruling Nat))

-- not willful (P01): penalty only if the employer willfully fails to pay
#guard (penaltyCents { willful := false, dailyRateCents := 10000, daysDueUntilPaidOrSuit := 10 } == (Ruling.answer 0 : Ruling Nat))

-- not separated (P01): only for an employee who is discharged or who quits
#guard (penaltyCents { separated := false, dailyRateCents := 10000, daysDueUntilPaidOrSuit := 10 } == (Ruling.answer 0 : Ruling Nat))

-- wages not under listed sections (P01): failure must be to pay in accordance with the listed sections
#guard (penaltyCents { wagesDueUnderListedSections := false, dailyRateCents := 10000, daysDueUntilPaidOrSuit := 10 } == (Ruling.answer 0 : Ruling Nat))

-- wages paid in full when due (P01): no failure to pay, no penalty
#guard (penaltyCents { wagesNotPaidWhenDue := false, dailyRateCents := 10000, daysDueUntilPaidOrSuit := 10 } == (Ruling.answer 0 : Ruling Nat))

-- due date first day in force (P01): text governs from 2020-01-01: 20000 * 5
#guard (penaltyCents { dueDate := { year := 2020, month := 1, day := 1 }, dailyRateCents := 20000, daysDueUntilPaidOrSuit := 5 } == (Ruling.answer 100000 : Ruling Nat))

-- due date day before in force (header): due before 2020-01-01: this text does not govern
#guard (penaltyCents { dueDate := { year := 2019, month := 12, day := 31 }, dailyRateCents := 20000, daysDueUntilPaidOrSuit := 5 } == (Ruling.notGoverned : Ruling Nat))

-- old due date and not willful (header P01): the due date alone decides whether this text governs
#guard (penaltyCents { dueDate := { year := 2019, month := 6, day := 15 }, willful := false, dailyRateCents := 20000, daysDueUntilPaidOrSuit := 5 } == (Ruling.notGoverned : Ruling Nat))

-- full tender refused on day 5 (P01 P02): 30 capped days minus 26 avoiding days = 4 days * 10000
#guard (penaltyCents { dailyRateCents := 10000, daysDueUntilPaidOrSuit := 40, daysAvoidingPaymentWithinPenaltyPeriod := 26 } == (Ruling.answer 40000 : Ruling Nat))

-- avoiding every day (P01 P02): no benefit for the time the employee avoids payment
#guard (penaltyCents { dailyRateCents := 10000, daysDueUntilPaidOrSuit := 10, daysAvoidingPaymentWithinPenaltyPeriod := 10 } == (Ruling.answer 0 : Ruling Nat))

-- avoiding some days under the cap (P01 P02): (10 - 3) * 15000 = 105000
#guard (penaltyCents { dailyRateCents := 15000, daysDueUntilPaidOrSuit := 10, daysAvoidingPaymentWithinPenaltyPeriod := 3 } == (Ruling.answer 105000 : Ruling Nat))

-- avoiding days with cap exceeded (P01 P02): cap 30 first, then minus 5: 25 * 10000
#guard (penaltyCents { dailyRateCents := 10000, daysDueUntilPaidOrSuit := 31, daysAvoidingPaymentWithinPenaltyPeriod := 5 } == (Ruling.answer 250000 : Ruling Nat))

-- not willful with avoidance (P01 P02): no penalty at all without willfulness
#guard (penaltyCents { willful := false, dailyRateCents := 10000, daysDueUntilPaidOrSuit := 20, daysAvoidingPaymentWithinPenaltyPeriod := 5 } == (Ruling.answer 0 : Ruling Nat))

-- suit on last day (P03): filed on or before the last day is timely
#guard (suitTimely { filingDate := { year := 2023, month := 3, day := 10 }, wageLimitationLastDay := { year := 2023, month := 3, day := 10 } } == (Ruling.answer true : Ruling Bool))

-- suit one day late (P03): after the statute of limitations expires, barred
#guard (suitTimely { filingDate := { year := 2023, month := 3, day := 11 }, wageLimitationLastDay := { year := 2023, month := 3, day := 10 } } == (Ruling.answer false : Ruling Bool))

-- suit one day early (P03): before expiration
#guard (suitTimely { filingDate := { year := 2023, month := 3, day := 9 }, wageLimitationLastDay := { year := 2023, month := 3, day := 10 } } == (Ruling.answer true : Ruling Bool))

-- suit late across year boundary (P03): 2024-01-01 is after 2023-12-31
#guard (suitTimely { filingDate := { year := 2024, month := 1, day := 1 }, wageLimitationLastDay := { year := 2023, month := 12, day := 31 } } == (Ruling.answer false : Ruling Bool))

-- suit early across year boundary (P03): 2023-12-31 is before 2024-01-01
#guard (suitTimely { filingDate := { year := 2023, month := 12, day := 31 }, wageLimitationLastDay := { year := 2024, month := 1, day := 1 } } == (Ruling.answer true : Ruling Bool))

-- suit for old wages (header P03): due before 2020-01-01: this text does not govern
#guard (suitTimely { dueDate := { year := 2019, month := 12, day := 31 }, filingDate := { year := 2020, month := 6, day := 1 }, wageLimitationLastDay := { year := 2022, month := 12, day := 31 } } == (Ruling.notGoverned : Ruling Bool))

end CaliforniaLaw.LAB.S203
