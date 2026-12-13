/-!
# Labor Code § 243

Status: **passed**

## The law

Stats. 2011, Ch. 655, Sec. 6 (AB 469, 2011-12 session). In force from 2012-01-01.

**P01** (a) If, within 10 years of either a conviction for a violation of this article or failing to satisfy a judgment for nonpayment of wages, or of both, it is alleged that an employer on a second occasion has been convicted of again violating this article or is failing to satisfy a judgment for nonpayment of wages, an employee or the employee’s legal representative, an attorney licensed to practice law in this state, may, on behalf of himself or herself and others, bring an action in a court of competent jurisdiction for a temporary restraining order prohibiting the employer from doing business in this state unless the employer deposits with the court a bond to secure compliance by the employer with this article or to satisfy the judgment for nonpayment
of wages.

**P02** (b) Upon the filing of an affidavit that, to the satisfaction of the court, shows reasonable proof that an employer, for the second time within 10 years, has been convicted of violating this article or has failed to satisfy a judgment for the nonpayment of wages, or both, the court may grant an order that prohibits the employer within 30 days from conducting any business within the state unless the employer deposits a bond payable to the Labor Commissioner, with the condition that the employer make wage payments in accordance with this article, or that the employer pay any unsatisfied judgment for nonpayment of wages, or both.

**P03** The court shall order that the bond be on deposit with the Labor Commissioner at all times within a five-year period from the date of the order, that the employer employs more than 10 employees.

**P04** The court shall order that the bond be in an amount equal to twenty-five thousand dollars ($25,000) or 25 percent of
the weekly gross payroll of the employer at the time of the posting of the bond, whichever is greater, and that the term of the bond be for the duration of the service of the employee who brought the action, until past due wages have been paid, or until satisfaction of all judgments for nonpayment of wages.

**P05** The bond shall also be payable for wages, interest on wages and for any damages arising from any violation of orders of the Industrial Welfare Commission, and for any other monetary relief awarded to an employee as a result of a violation of this code.

**P06** To aid in the enforcement of this section, upon a request by the Labor Commissioner or an employee bringing an action pursuant to this section, the court may additionally require the employer to provide an accounting of assets of the employer, including a list of all bank accounts, accounts receivable, personal property, real property, automobiles or other vehicles, and any other assets, in a form and manner as prescribed by the court.

**P07** An employer shall
provide an amended accounting of assets if ordered by the court to do so.

**P08** If, within 10 days after a demand for an accounting of assets, which demand may be made by certified or registered mail, the employer shall fail to provide an accounting, or if the employer fails to provide an amended accounting being ordered to do so, the court may take all appropriate action to enforce its order, including the imposition of appropriate sanctions.

**P09** (c) For purposes of subdivision (b), an employer shall be deemed to have been convicted of having violated this article or to have failed to satisfy a judgment for the second time within 10 years if, to secure labor or personal services in connection with his or her business, the employer uses the services of an agent, contractor, or subcontractor who is convicted of a violation of this article or fails to satisfy a judgment for wages respecting those employees, or both, but only if the employer had actual
knowledge of the person’s failure to pay wages.

**P10** In issuing a temporary restraining order pursuant to this section, the court, in determining the amount and term of the bond, shall count the agent’s, contractor’s, or subcontractor’s employees as part of the employer’s total workforce.

**P11** This subdivision shall not apply where a temporary restraining order against the agent, contractor, or subcontractor as an employer has been issued pursuant to subdivision (b).

**P12** (d) An employer who, for the third time within 10 years of the first occurrence, is alleged to have violated this article or to have failed to satisfy a judgment for nonpayment of wages, or both, shall be deemed by the court to have commenced a new five-year period for which the posting of a bond may be ordered in accordance with subdivision (b), except that the court may, in its discretion, require the posting of a bond in a greater amount as it determines appropriate under the
circumstances.

**P13** (e) A former employee who was a party to an earlier action against an employer in which a judgment for the payment of wages was obtained, and who alleges that the employer has failed to satisfy the judgment for the payment of wages, in addition to any other available remedy, may petition the court pursuant to subdivision (b) for a temporary restraining order against the employer to cease doing business in this state unless the employer posts a bond with the court.

**P14** (f) Actions brought pursuant to this section shall be set for trial at the earliest possible date, and shall take precedence over all other cases, except older matters of the same character and matters to which special precedence may be given by law.

**P15** (g) Nothing in this section shall be construed to impose any mandatory duties on the Labor
Commissioner.
-/

/-!
## Choices made where the text is open

- P03 is garbled ("the bond be on deposit ... within a five-year period ..., that the employer employs more than 10 employees"). The rule follows the header: 5 years whenever a bond may be ordered, with no test on employeeCount. It may instead mean the duty only applies while the employer has more than 10 employees. A person should decide.
- Ten years is counted from the earlier event's date to the same calendar date ten years later, inclusive (an event exactly 10 years later still counts).
- A conviction and an unsatisfied judgment on the same date are counted as two events.
- 25 percent of payroll is rounded up to the next cent.
- The agent's employees' payroll is added to the employer's for the 25 percent figure, as P10 says the court counts them in the workforce; it is not stated that payroll is meant.
- A "third occurrence" (P12) and the court's power to set a greater bond are not modelled.
- Second event falling exactly on the 10-year anniversary of the first (e.g. 2012-03-01 and 2022-03-01): "within 10 years" could include or exclude the anniversary day.
- Employer with 10 or fewer employees: P03's "that the employer employs more than 10 employees" is garbled; it may limit the bond order, the deposit period, or nothing.
- Former employee with a judgment (P13) when the two events are convictions only, not unsatisfied judgments.
- Rounding of 25 percent when weekly payroll in cents is not divisible by 4.
- Two events on the same date (whether that is a "second occasion").
- Third occurrence: whether it changes the minimum bond or deposit period (P12 gives court discretion for a greater amount).
-/

/-!
## Points a checker marked as unclear or missing

- P03 requires the bond on deposit within five years from the order 'that the employer employs more than 10 employees'. bondDepositYears ignores employeeCount and always returns 5. The garbled text can be read as limiting the deposit duty to times when the employer has more than 10 employees, but because the employee count can change during the five years, a flat 5-year period is a defensible encoding.
- The Plaintiff variant formerEmployeeWithJudgment (P13) is authorized even when the event list holds only convictions. P13 presupposes an unsatisfied judgment, which the variant's doc folds in.
- 'Within 10 years' is inclusive of the tenth anniversary, which is a fair reading.
- P12 (a third occurrence starts a new 5-year period and allows a larger discretionary bond), P05-P08 (bond coverage, accounting of assets, sanctions) and P14 (trial priority) are not modeled.
-/

namespace CaliforniaLaw.LAB.S243

/-- A calendar date. Ten years is counted in calendar years. -/
structure Date where
  /-- Year. -/
  year : Nat := 2012
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of qualifying event (P01, P02). -/
inductive EventKind where
  /-- A conviction for violating this article (P01). -/
  | conviction
  /-- A failure to satisfy a judgment for nonpayment of wages (P01). -/
  | unsatisfiedJudgment
  deriving DecidableEq, Repr

/-- Who is bringing the action (P01, P13). -/
inductive Plaintiff where
  /-- An employee of the employer (P01). -/
  | employee
  /-- The employee's legal representative, or an attorney licensed in California (P01). -/
  | representative
  /-- A former employee who was a party to the earlier wage judgment and alleges it
  is unsatisfied (P13). -/
  | formerEmployeeWithJudgment
  /-- Anyone else; not authorized by the section. -/
  | other
  deriving DecidableEq, Repr

/-- One conviction or unsatisfied-judgment event (P01, P02, P09). -/
structure Event where
  /-- Conviction or unsatisfied judgment. -/
  kind : EventKind := EventKind.conviction
  /-- Date of the conviction; for a judgment, the date from which it was left unsatisfied. -/
  date : Date := {}
  /-- The event is of an agent, contractor, or subcontractor the employer used to secure
  labor, not of the employer itself (P09). -/
  byAgentOrContractor : Bool := false
  /-- For an agent/contractor event: the employer had actual knowledge of the failure to
  pay wages (P09). Ignored for the employer's own events. -/
  employerKnewOfNonpayment : Bool := false
  /-- For an agent/contractor event: a temporary restraining order under (b) has already
  been issued against that agent/contractor as an employer (P11). -/
  agentAlreadyRestrained : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one employer and one action under this section. -/
structure Case where
  /-- Events counted against the employer, own or through agents (P01, P09). -/
  events : List Event := []
  /-- Who brings the action (P01, P13). -/
  plaintiff : Plaintiff := Plaintiff.employee
  /-- An affidavit was filed that, to the court's satisfaction, shows reasonable proof of
  the second occurrence within 10 years (P02). -/
  affidavitShowsReasonableProof : Bool := false
  /-- Number of employees of the employer (P03; that text is garbled, so how the
  "more than 10 employees" condition works is for the rule writer). -/
  employeeCount : Nat := 0
  /-- The employer's own weekly gross payroll at the time of posting, in cents (P04). -/
  employerWeeklyPayrollCents : Nat := 0
  /-- Weekly gross payroll in cents of agents', contractors', or subcontractors'
  employees whose events are imputed to the employer under (c); the court counts them
  as part of the workforce (P10). 0 if none. -/
  imputedWorkforceWeeklyPayrollCents : Nat := 0
  deriving DecidableEq, Repr

-- Date a is on or before date b.
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (a.year == b.year &&
      (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

-- Same date ten calendar years later.
def plusTenYears (d : Date) : Date :=
  { d with year := d.year + 10 }

-- Two events are within 10 years of each other: the later is on or before the earlier's
-- tenth anniversary.
def within10 (a b : Date) : Bool :=
  (dateLe a b && dateLe b (plusTenYears a)) || (dateLe b a && dateLe a (plusTenYears b))

-- P01, P13: "an employee or the employee's legal representative, an attorney licensed to
-- practice law in this state" may sue; P13 adds a former employee with the judgment.
def authorizedPlaintiff (p : Plaintiff) : Bool :=
  match p with
  | Plaintiff.other => false
  | _ => true

-- P09, P11: an agent's or contractor's event counts for the employer only "if the employer
-- had actual knowledge of the person's failure to pay wages", and not where a restraining
-- order against the agent as an employer has been issued. Own events always count.
def qualifies (e : Event) : Bool :=
  !e.byAgentOrContractor || (e.employerKnewOfNonpayment && !e.agentAlreadyRestrained)

-- Some two different qualifying events fall within 10 years of each other.
def anyPair : List Event → Bool
  | [] => false
  | e :: t => t.any (fun f => qualifies e && qualifies f && within10 e.date f.date) || anyPair t

/-- True if the court may order, on this record, that the employer stop doing business
in the state unless it deposits the bond: the plaintiff is authorized, there is an
affidavit with reasonable proof, and two qualifying events (own, or an agent's with
employer's actual knowledge and no existing restraining order against the agent) fall
within 10 calendar years of each other. It is a "may": the court decides. It does NOT
cover the accounting of assets, sanctions, trial priority, or Labor Commissioner duties. -/
-- "If, within 10 years of either a conviction ... or failing to satisfy a judgment ...,
-- it is alleged that an employer on a second occasion has been convicted ... or is failing
-- to satisfy a judgment ..., an employee or the employee's legal representative, an
-- attorney ..., may ... bring an action ... for a temporary restraining order" and "Upon
-- the filing of an affidavit that, to the satisfaction of the court, shows reasonable proof
-- that an employer, for the second time within 10 years, ... the court may grant an order"
def courtMayOrderBond (c : Case) : Bool :=
  authorizedPlaintiff c.plaintiff && c.affidavitShowsReasonableProof && anyPair c.events

/-- Minimum bond in cents the court must order if it orders a bond: the greater of
$25,000 (2,500,000 cents) and 25 percent of weekly gross payroll (employer's plus
imputed workforce). 0 if no bond may be ordered. A third occurrence may allow a larger
bond at the court's discretion; that is not covered. -/
-- "the bond be in an amount equal to twenty-five thousand dollars ($25,000) or 25 percent
-- of the weekly gross payroll of the employer at the time of the posting of the bond,
-- whichever is greater" and "shall count the agent's, contractor's, or subcontractor's
-- employees as part of the employer's total workforce".
-- 25 percent is rounded up to a whole cent so the bond is never short.
def minimumBondCents (c : Case) : Nat :=
  if courtMayOrderBond c then
    max 2500000
      ((25 * (c.employerWeeklyPayrollCents + c.imputedWorkforceWeeklyPayrollCents) + 99) / 100)
  else 0

/-- Years the bond must stay on deposit with the Labor Commissioner from the date of
the order: 5 if a bond may be ordered, else 0 (P03). It does NOT cover the bond's
separate term tied to the employee's service or the unpaid wages (P04). -/
-- "The court shall order that the bond be on deposit with the Labor Commissioner at all
-- times within a five-year period from the date of the order, that the employer employs
-- more than 10 employees." (garbled; the employee count is not used, as the header says)
def bondDepositYears (c : Case) : Nat :=
  if courtMayOrderBond c then 5 else 0

def ev (y m d : Nat) : Event :=
  { date := { year := y, month := m, day := d } }

def twoEvents (a b : Event) : Case :=
  { events := [a, b], affidavitShowsReasonableProof := true }

#guard courtMayOrderBond (twoEvents (ev 2012 3 1) (ev 2022 3 1)) = true
#guard courtMayOrderBond (twoEvents (ev 2012 3 1) (ev 2022 3 2)) = false
#guard courtMayOrderBond (twoEvents (ev 2022 3 1) (ev 2012 3 1)) = true
#guard courtMayOrderBond (twoEvents (ev 2012 3 1) (ev 2022 2 28)) = true
#guard courtMayOrderBond { events := [ev 2012 3 1], affidavitShowsReasonableProof := true } = false
#guard courtMayOrderBond { events := [ev 2012 3 1, ev 2013 3 1] } = false
#guard courtMayOrderBond { twoEvents (ev 2012 3 1) (ev 2013 3 1) with plaintiff := Plaintiff.other } = false
#guard courtMayOrderBond { twoEvents (ev 2012 3 1) (ev 2013 3 1) with plaintiff := Plaintiff.formerEmployeeWithJudgment } = true
#guard courtMayOrderBond { twoEvents (ev 2012 3 1) (ev 2013 3 1) with plaintiff := Plaintiff.representative } = true
#guard courtMayOrderBond (twoEvents (ev 2012 3 1) { ev 2013 3 1 with byAgentOrContractor := true }) = false
#guard courtMayOrderBond (twoEvents (ev 2012 3 1) { ev 2013 3 1 with byAgentOrContractor := true, employerKnewOfNonpayment := true }) = true
#guard courtMayOrderBond (twoEvents (ev 2012 3 1) { ev 2013 3 1 with byAgentOrContractor := true, employerKnewOfNonpayment := true, agentAlreadyRestrained := true }) = false
#guard minimumBondCents { twoEvents (ev 2012 3 1) (ev 2013 3 1) with employerWeeklyPayrollCents := 8000000 } = 2500000
#guard minimumBondCents { twoEvents (ev 2012 3 1) (ev 2013 3 1) with employerWeeklyPayrollCents := 10000000 } = 2500000
#guard minimumBondCents { twoEvents (ev 2012 3 1) (ev 2013 3 1) with employerWeeklyPayrollCents := 20000000 } = 5000000
#guard minimumBondCents { twoEvents (ev 2012 3 1) (ev 2013 3 1) with employerWeeklyPayrollCents := 4000000, imputedWorkforceWeeklyPayrollCents := 8000000 } = 3000000
#guard minimumBondCents { employerWeeklyPayrollCents := 20000000 } = 0
#guard bondDepositYears (twoEvents (ev 2012 3 1) (ev 2013 3 1)) = 5
#guard bondDepositYears {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- two own convictions five years apart (P01 P02): second conviction within 10 years, employee plaintiff, affidavit
#guard (courtMayOrderBond { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 } }], affidavitShowsReasonableProof := true, employeeCount := 20 } == true)

-- unauthorized plaintiff (P01): only employee, legal representative/attorney, or former employee may bring it
#guard (courtMayOrderBond { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 } }], plaintiff := Plaintiff.other, affidavitShowsReasonableProof := true, employeeCount := 20 } == false)

-- legal representative plaintiff (P01): employee's legal representative may bring the action
#guard (courtMayOrderBond { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 } }], plaintiff := Plaintiff.representative, affidavitShowsReasonableProof := true, employeeCount := 20 } == true)

-- no affidavit (P02): order is upon filing of an affidavit showing reasonable proof
#guard (courtMayOrderBond { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 } }], affidavitShowsReasonableProof := false, employeeCount := 20 } == false)

-- only one event (P01 P02): needs a second occurrence
#guard (courtMayOrderBond { events := [{ date := { year := 2020, month := 6, day := 1 } }], affidavitShowsReasonableProof := true, employeeCount := 20 } == false)

-- second event one day before 10-year anniversary (P02): inside 10 calendar years
#guard (courtMayOrderBond { events := [{ date := { year := 2012, month := 3, day := 1 } }, { date := { year := 2022, month := 2, day := 28 } }], affidavitShowsReasonableProof := true, employeeCount := 20 } == true)

-- second event one day after 10-year anniversary (P02): more than 10 years apart
#guard (courtMayOrderBond { events := [{ date := { year := 2012, month := 3, day := 1 } }, { date := { year := 2022, month := 3, day := 2 } }], affidavitShowsReasonableProof := true, employeeCount := 20 } == false)

-- events listed later first (P02): order of listing does not change the dates
#guard (courtMayOrderBond { events := [{ date := { year := 2020, month := 6, day := 1 } }, { date := { year := 2015, month := 6, day := 1 } }], affidavitShowsReasonableProof := true, employeeCount := 20 } == true)

-- conviction plus unsatisfied judgment (P01 P02): convicted or failed to satisfy a judgment, or both
#guard (courtMayOrderBond { events := [{ date := { year := 2015, month := 6, day := 1 } }, { kind := EventKind.unsatisfiedJudgment, date := { year := 2020, month := 6, day := 1 } }], affidavitShowsReasonableProof := true, employeeCount := 20 } == true)

-- former employee, two unsatisfied judgments (P02 P13): former employee with judgment may petition under (b)
#guard (courtMayOrderBond { events := [{ kind := EventKind.unsatisfiedJudgment, date := { year := 2015, month := 6, day := 1 } }, { kind := EventKind.unsatisfiedJudgment, date := { year := 2020, month := 6, day := 1 } }], plaintiff := Plaintiff.formerEmployeeWithJudgment, affidavitShowsReasonableProof := true, employeeCount := 20 } == true)

-- own conviction plus agent's with knowledge (P02 P09): agent's conviction imputed when employer had actual knowledge
#guard (courtMayOrderBond { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 }, byAgentOrContractor := true, employerKnewOfNonpayment := true }], affidavitShowsReasonableProof := true, employeeCount := 20 } == true)

-- agent's conviction without knowledge (P09): only if employer had actual knowledge
#guard (courtMayOrderBond { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 }, byAgentOrContractor := true, employerKnewOfNonpayment := false }], affidavitShowsReasonableProof := true, employeeCount := 20 } == false)

-- agent already restrained (P09 P11): (c) does not apply where a TRO was issued against the agent
#guard (courtMayOrderBond { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 }, byAgentOrContractor := true, employerKnewOfNonpayment := true, agentAlreadyRestrained := true }], affidavitShowsReasonableProof := true, employeeCount := 20 } == false)

-- three events, last two close (P02): 2012 and 2015 events are within 10 years
#guard (courtMayOrderBond { events := [{ date := { year := 2000, month := 1, day := 1 } }, { date := { year := 2012, month := 6, day := 1 } }, { date := { year := 2015, month := 6, day := 1 } }], affidavitShowsReasonableProof := true, employeeCount := 20 } == true)

-- bond with no payroll (P04): greater of $25,000 and 25% of 0
#guard (minimumBondCents { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 } }], affidavitShowsReasonableProof := true, employeeCount := 20 } == 2500000)

-- payroll where 25% equals $25,000 (P04): 25% of 10,000,000 = 2,500,000
#guard (minimumBondCents { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 } }], affidavitShowsReasonableProof := true, employeeCount := 20, employerWeeklyPayrollCents := 10000000 } == 2500000)

-- payroll just over break-even (P04): 25% of 10,000,004 = 2,500,001, greater
#guard (minimumBondCents { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 } }], affidavitShowsReasonableProof := true, employeeCount := 20, employerWeeklyPayrollCents := 10000004 } == 2500001)

-- payroll just under break-even (P04): 25% = 2,499,999, so $25,000 floor
#guard (minimumBondCents { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 } }], affidavitShowsReasonableProof := true, employeeCount := 20, employerWeeklyPayrollCents := 9999996 } == 2500000)

-- large payroll (P04): 25% of 40,000,000 = 10,000,000
#guard (minimumBondCents { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 } }], affidavitShowsReasonableProof := true, employeeCount := 20, employerWeeklyPayrollCents := 40000000 } == 10000000)

-- imputed contractor workforce counted (P04 P10): 25% of 12,000,000 = 3,000,000 > 2,500,000
#guard (minimumBondCents { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 }, byAgentOrContractor := true, employerKnewOfNonpayment := true }], affidavitShowsReasonableProof := true, employeeCount := 20, employerWeeklyPayrollCents := 6000000, imputedWorkforceWeeklyPayrollCents := 6000000 } == 3000000)

-- no bond possible, bond amount zero (P02 P04): no affidavit, no bond order
#guard (minimumBondCents { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 } }], affidavitShowsReasonableProof := false, employeeCount := 20, employerWeeklyPayrollCents := 40000000 } == 0)

-- deposit period five years (P03): on deposit within a five-year period from the order
#guard (bondDepositYears { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 } }], affidavitShowsReasonableProof := true, employeeCount := 20 } == 5)

-- deposit years with unauthorized plaintiff (P01 P03): no bond may be ordered
#guard (bondDepositYears { events := [{ date := { year := 2015, month := 6, day := 1 } }, { date := { year := 2020, month := 6, day := 1 } }], plaintiff := Plaintiff.other, affidavitShowsReasonableProof := true, employeeCount := 20 } == 0)

-- deposit years with one event (P02 P03): no second occurrence
#guard (bondDepositYears { events := [{ date := { year := 2020, month := 6, day := 1 } }], affidavitShowsReasonableProof := true, employeeCount := 20 } == 0)

end CaliforniaLaw.LAB.S243
