/-!
# Labor Code § 201.3

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 142 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** (a) For purposes of this section, the following definitions apply:

**P02** (1) “Temporary services employer” means an employing unit that contracts with clients or customers to supply workers to perform services for the clients or customers and that performs all of the following functions:

**P03** (A) Negotiates with clients and customers for matters such as the time and place where the services are to be provided, the type of work, the working conditions, and the quality and price of the services.

**P04** (B) Determines assignments or reassignments of workers, even if workers retain the right to refuse specific assignments.

**P05** (C) Retains the authority to assign or reassign a worker to another client or customer when the worker is determined unacceptable by a specific client or customer.

**P06** (D) Assigns or reassigns workers to perform services for clients or customers.

**P07** (E) Sets the rate of pay of workers, whether or not through negotiation.

**P08** (F) Pays workers from its own account or accounts.

**P09** (G) Retains the right to hire and terminate workers.

**P10** (2) “Temporary services employer” does not include any of the following:

**P11** (A) A bona fide nonprofit organization that provides temporary service
employees to clients.

**P12** (B) A farm labor contractor, as defined in subdivision (b) of Section 1682.

**P13** (C) A garment manufacturing employer, which, for purposes of this section, has the same meaning as “contractor,” as defined in subdivision (d) of Section 2671.

**P14** (3) “Employing unit” has the same meaning as defined in Section 135 of the Unemployment Insurance Code.

**P15** (4) “Client” and “customer” mean the person with whom a temporary services employer has a contractual relationship to provide the services of one or more individuals employed by the temporary services employer.

**P16** (b) (1) (A) Except as provided in paragraphs (2) to (5), inclusive, if an
employee of a temporary services employer is assigned to work for a client, that employee’s wages are due and payable no less frequently than weekly, regardless of when the assignment ends, and wages for work performed during any calendar week shall be due and payable not later than the regular payday of the following calendar week.

**P17** A temporary services employer shall be deemed to have timely paid wages upon completion of an assignment if wages are paid in compliance with this subdivision.

**P18** (B) Except as provided in paragraphs (2) to (5), inclusive, if an employee of a temporary services employer in the security services industry is a security guard who is registered pursuant to Chapter 11.5 (commencing with Section 7580) of Division 3 of the Business and Professions Code, is employed by a private patrol operator licensed pursuant to that chapter, and is assigned to work for a client, that employee’s wages are due and payable no less frequently
than weekly, regardless of when the assignment ends, and wages for work performed during any workweek, as defined under Section 500, shall be due and payable not later than the regular payday of the following workweek.

**P19** (2) If an employee of a temporary services employer is assigned to work for a client on a day-to-day basis, that employee’s wages are due and payable at the end of each day, regardless of when the assignment ends, if each of the following occurs:

**P20** (A) The employee reports to or assembles at the office of the temporary services employer or other location.

**P21** (B) The employee is dispatched to a client’s worksite each day and returns to or reports to the office of the temporary services employer or other location upon completion of the assignment.

**P22** (C) The employee’s work is not executive, administrative, or professional, as defined in the wage orders of the Industrial Welfare Commission, and is not clerical.

**P23** (3) If an employee of a temporary services employer is assigned to work for a client engaged in a trade dispute, that employee’s wages are due and payable at the end of each day, regardless of when the assignment ends.

**P24** (4) If an employee of a temporary services employer is assigned to work for a client and is discharged by the temporary services employer or leasing employer, wages are due and payable as provided in Section 201.

**P25** (5) If an employee of a temporary services employer is assigned to work for a client and quits his or her employment with the temporary services employer, wages are due and payable as provided in Section 202.

**P26** (6) If an employee of a temporary services employer is assigned to work for a client for over 90 consecutive calendar days, this section does not apply unless the temporary services employer pays the employee weekly in compliance with paragraph (1) of subdivision (b).

**P27** (c) A temporary services employer who violates this section is subject to the civil penalties provided for in Section 203 and to any other penalties available at law.

**P28** (d) This section shall not be interpreted to limit any rights or remedies otherwise available under state or federal law.
-/

/-!
## Choices made where the text is open

- If several of paragraphs (2) to (5) apply at once (e.g. discharge during a trade dispute), which governs? I chose discharge, quit, trade dispute, day-to-day, then weekly.
- Paragraph (6): over 90 days and paid weekly, I treat the rest of the section as applying normally (so discharge or quit still follow 201/202). Please confirm.
- Header gap: no fact says the employee is in the security services industry for the registered guard rule; P18 gives the same "weekly" result so it does not change the output.
- "Over 90 consecutive calendar days" taken as 91 or more days.
- Paragraph (b)(2)(C) "and is not clerical" is read as: not (executive/administrative/professional or clerical), matching the header's single flag.
- Which rule wins when several of paragraphs (2)-(5) apply at once (e.g. discharged or quit while on a day-to-day assignment or with a client in a trade dispute, or both discharged and quit).
- Over 90 consecutive days and not paid weekly combined with discharge, quit, day-to-day or trade dispute: whether "this section does not apply" overrides paragraphs (2)-(5).
- Over 90 days and not paid weekly for an employer that is not a temporary services employer: notCovered vs sectionNotApplicable.
- reportsToOffice and dispatchedDailyAndReturns true but dayToDay false.
-/

/-!
## Points a checker marked as unclear or missing

- The section gives no priority when several of paragraphs (2)-(5) apply at once (for example, discharge during a trade-dispute assignment). The code picks discharge > quit > trade dispute > day-to-day, which is a fair choice.
- Security guards (P18) and other employees both map to DueRule.weekly. The workweek vs calendar-week distinction is not represented in the output, so the reference week for a guard cannot be checked.
-/

namespace CaliforniaLaw.LAB.S201_3

/-- Which payment-timing rule governs the wages. -/
inductive DueRule where
  /-- The employer is not a "temporary services employer" (P02-P15), or the employee was not assigned to a client; this section gives no rule. -/
  | notCovered
  /-- Due at the end of each day (P19-P23: day-to-day assignment or trade dispute). -/
  | endOfDay
  /-- Due at least weekly; wages for a calendar week (or workweek for registered security guards) due by the regular payday of the following week (P16-P18). -/
  | weekly
  /-- Due as provided in Section 201 (discharge) (P24). -/
  | section201
  /-- Due as provided in Section 202 (quit) (P25). -/
  | section202
  /-- This section does not apply (over 90 consecutive days and not paid weekly) (P26). -/
  | sectionNotApplicable
  deriving DecidableEq, Repr

/-- Facts about an employee assigned by an employing unit to a client. -/
structure Case where
  /-- Employing unit contracts with clients/customers to supply workers (P02). -/
  contractsToSupplyWorkers : Bool := false
  /-- Negotiates with clients time, place, type of work, conditions, quality and price (P03). -/
  negotiatesWithClients : Bool := false
  /-- Determines assignments or reassignments of workers (P04). -/
  determinesAssignments : Bool := false
  /-- Retains authority to reassign a worker found unacceptable by a client (P05). -/
  retainsReassignAuthority : Bool := false
  /-- Assigns or reassigns workers to perform services for clients (P06). -/
  assignsWorkers : Bool := false
  /-- Sets the rate of pay of workers (P07). -/
  setsPayRate : Bool := false
  /-- Pays workers from its own account(s) (P08). -/
  paysFromOwnAccount : Bool := false
  /-- Retains the right to hire and terminate workers (P09). -/
  retainsHireFire : Bool := false
  /-- Is a bona fide nonprofit organization providing temporary service employees (P11). -/
  isBonaFideNonprofit : Bool := false
  /-- Is a farm labor contractor as defined in Section 1682(b) (P12). -/
  isFarmLaborContractor : Bool := false
  /-- Is a garment manufacturing employer (a "contractor" under Section 2671(d)) (P13). -/
  isGarmentManufacturer : Bool := false
  /-- The employee is assigned to work for a client (P16). -/
  assignedToClient : Bool := false
  /-- The employee was discharged by the temporary services employer or leasing employer (P24). -/
  discharged : Bool := false
  /-- The employee quit employment with the temporary services employer (P25). -/
  quit : Bool := false
  /-- The assignment is on a day-to-day basis (P19). -/
  dayToDay : Bool := false
  /-- Employee reports to or assembles at the employer's office or other location (P20). -/
  reportsToOffice : Bool := false
  /-- Employee is dispatched to client worksite each day and returns/reports back after completion (P21). -/
  dispatchedDailyAndReturns : Bool := false
  /-- Work is executive, administrative or professional per IWC wage orders, or clerical (P22). -/
  workIsExecAdminProfOrClerical : Bool := false
  /-- The client is engaged in a trade dispute (P23). -/
  clientInTradeDispute : Bool := false
  /-- Employee is a registered security guard (Ch. 11.5 BPC) employed by a licensed private patrol operator, in the security services industry (P18). -/
  isRegisteredSecurityGuard : Bool := false
  /-- Number of consecutive calendar days the employee has been assigned to the client (P26). -/
  consecutiveDaysAssigned : Nat := 0
  /-- The employer pays the employee weekly in compliance with subdivision (b)(1) (P26). -/
  paysWeekly : Bool := false
  deriving DecidableEq, Repr

-- "'Temporary services employer' means an employing unit that contracts with clients or
-- customers to supply workers ... and that performs all of the following functions: (A)-(G)"
-- "does not include any of the following: nonprofit, farm labor contractor, garment
-- manufacturing employer." All seven functions are needed; any exclusion defeats status.
def isTempServicesEmployer (c : Case) : Bool :=
  c.contractsToSupplyWorkers && c.negotiatesWithClients && c.determinesAssignments &&
  c.retainsReassignAuthority && c.assignsWorkers && c.setsPayRate &&
  c.paysFromOwnAccount && c.retainsHireFire &&
  !c.isBonaFideNonprofit && !c.isFarmLaborContractor && !c.isGarmentManufacturer

-- "(2) If an employee ... is assigned to work for a client on a day-to-day basis, that
-- employee's wages are due and payable at the end of each day ... if each of the following
-- occurs: (A) reports ... (B) dispatched ... (C) work is not executive, administrative, or
-- professional ... and is not clerical." All three needed.
def dayToDayRule (c : Case) : Bool :=
  c.dayToDay && c.reportsToOffice && c.dispatchedDailyAndReturns &&
  !c.workIsExecAdminProfOrClerical

/-- Which wage payment rule governs this employee's wages under this section.
Does NOT cover penalties (Section 203) or the content of Sections 201/202. -/
-- "(6) ... assigned to work for a client for over 90 consecutive calendar days, this section
-- does not apply unless the temporary services employer pays the employee weekly".
-- "(1) Except as provided in paragraphs (2) to (5), ... due and payable no less frequently
-- than weekly". So (2)-(5) override weekly. Order among (2)-(5) when several hold is not
-- stated; I use: discharge, quit, trade dispute, day-to-day, then weekly.
def dueRule (c : Case) : DueRule :=
  if !isTempServicesEmployer c || !c.assignedToClient then DueRule.notCovered
  else if decide (90 < c.consecutiveDaysAssigned) && !c.paysWeekly then DueRule.sectionNotApplicable
  else if c.discharged then DueRule.section201
  else if c.quit then DueRule.section202
  else if c.clientInTradeDispute then DueRule.endOfDay
  else if dayToDayRule c then DueRule.endOfDay
  else DueRule.weekly

def tse : Case :=
  { contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true,
    retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true,
    paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true }

#guard dueRule {} = DueRule.notCovered
#guard dueRule tse = DueRule.weekly
#guard dueRule { tse with assignedToClient := false } = DueRule.notCovered
#guard dueRule { tse with retainsHireFire := false } = DueRule.notCovered
#guard dueRule { tse with isBonaFideNonprofit := true } = DueRule.notCovered
#guard dueRule { tse with discharged := true } = DueRule.section201
#guard dueRule { tse with quit := true } = DueRule.section202
#guard dueRule { tse with clientInTradeDispute := true } = DueRule.endOfDay
#guard dueRule { tse with dayToDay := true, reportsToOffice := true, dispatchedDailyAndReturns := true } = DueRule.endOfDay
#guard dueRule { tse with dayToDay := true, reportsToOffice := true, dispatchedDailyAndReturns := true, workIsExecAdminProfOrClerical := true } = DueRule.weekly
#guard dueRule { tse with consecutiveDaysAssigned := 90 } = DueRule.weekly
#guard dueRule { tse with consecutiveDaysAssigned := 91 } = DueRule.sectionNotApplicable
#guard dueRule { tse with consecutiveDaysAssigned := 91, paysWeekly := true } = DueRule.weekly

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- temp services employer, plain assignment (P02-P09 P16): default rule is weekly
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true} == DueRule.weekly)

-- does not set pay rate (P02 P07): must perform all listed functions
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := false, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true} == DueRule.notCovered)

-- does not retain hire/fire (P02 P09): must perform all listed functions
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := false, assignedToClient := true} == DueRule.notCovered)

-- does not contract to supply workers (P02): not a temporary services employer
#guard (dueRule {contractsToSupplyWorkers := false, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true} == DueRule.notCovered)

-- bona fide nonprofit (P10 P11): excluded
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, isBonaFideNonprofit := true} == DueRule.notCovered)

-- farm labor contractor (P10 P12): excluded
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, isFarmLaborContractor := true} == DueRule.notCovered)

-- garment manufacturing employer (P10 P13): excluded
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, isGarmentManufacturer := true} == DueRule.notCovered)

-- not assigned to a client (P16): rules apply to employees assigned to a client
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := false} == DueRule.notCovered)

-- day-to-day, all conditions (P19-P22): day-to-day with all of (A)-(C)
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, dayToDay := true, reportsToOffice := true, dispatchedDailyAndReturns := true} == DueRule.endOfDay)

-- day-to-day but clerical work (P16 P19 P22): (C) fails, falls back to weekly
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, dayToDay := true, reportsToOffice := true, dispatchedDailyAndReturns := true, workIsExecAdminProfOrClerical := true} == DueRule.weekly)

-- day-to-day but not dispatched daily (P16 P19 P21): (B) fails
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, dayToDay := true, reportsToOffice := true, dispatchedDailyAndReturns := false} == DueRule.weekly)

-- day-to-day but does not report to office (P16 P19 P20): (A) fails
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, dayToDay := true, reportsToOffice := false, dispatchedDailyAndReturns := true} == DueRule.weekly)

-- client in trade dispute (P23): trade dispute: end of each day
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, clientInTradeDispute := true} == DueRule.endOfDay)

-- discharged (P24): discharge: Section 201
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, discharged := true} == DueRule.section201)

-- quit (P25): quit: Section 202
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, quit := true} == DueRule.section202)

-- registered security guard (P18): weekly by workweek
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, isRegisteredSecurityGuard := true} == DueRule.weekly)

-- exactly 90 days, not paid weekly (P16 P26): not over 90 days
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, consecutiveDaysAssigned := 90, paysWeekly := false} == DueRule.weekly)

-- 91 days, not paid weekly (P26): over 90 days and not paid weekly
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, consecutiveDaysAssigned := 91, paysWeekly := false} == DueRule.sectionNotApplicable)

-- 91 days, paid weekly (P16 P26): section still applies when paid weekly
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, consecutiveDaysAssigned := 91, paysWeekly := true} == DueRule.weekly)

-- 89 days, not paid weekly (P16 P26): under 90 days
#guard (dueRule {contractsToSupplyWorkers := true, negotiatesWithClients := true, determinesAssignments := true, retainsReassignAuthority := true, assignsWorkers := true, setsPayRate := true, paysFromOwnAccount := true, retainsHireFire := true, assignedToClient := true, consecutiveDaysAssigned := 89, paysWeekly := false} == DueRule.weekly)

end CaliforniaLaw.LAB.S201_3
