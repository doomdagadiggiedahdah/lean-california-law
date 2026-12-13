/-!
# Business and Professions Code § 17207

Status: **passed**

## The law

Stats. 2021, Ch. 140, Sec. 3 (SB 461, 2021-22 session). In force from 2022-01-01.

**P01** (a) Any person who intentionally violates any injunction prohibiting unfair competition issued pursuant to Section 17203 shall be liable for a civil penalty not to exceed six thousand dollars ($6,000) for each violation.

**P02** Where the conduct constituting a violation is of a continuing nature, each day of that conduct is a separate and distinct violation.

**P03** In determining the amount of the civil penalty, the court shall consider all relevant circumstances, including, but not limited to, the extent of the harm caused by the conduct constituting a violation, the nature and persistence of that conduct, the length of time over which the conduct occurred, the assets, liabilities, and net worth of the person, whether corporate or individual, and any corrective action taken by the defendant.

**P04** (b) The civil penalty prescribed by this section shall be assessed and recovered in a civil action brought in any county in which the violation occurs or where the injunction was issued in the name of the people of the State of California by the Attorney General or by any district attorney, any county counsel of any county within which a city has a population in excess of 750,000 or any county counsel that is authorized by agreement with the district attorney in actions involving violation of a county ordinance, or any city attorney in any court of competent jurisdiction within the attorney’s jurisdiction without regard to the county from
which the original injunction was issued.

**P05** An action brought pursuant to this section to recover civil penalties shall take precedence over all civil matters on the calendar of the court except those matters to which equal precedence on the calendar is granted by law.

**P06** (c) If such an action is brought by the Attorney General, one-half of the penalty collected pursuant to this section shall be paid to the treasurer of the county in which the judgment was entered, and one-half to the State Treasurer.

**P07** If brought by a district attorney or county counsel the entire amount of the penalty collected shall be paid to the treasurer of the county in which the judgment is entered.

**P08** If brought by a city attorney or city prosecutor, one-half of the penalty shall be paid to the treasurer of the county in which the judgment was entered and one-half to the city, except that if the action was brought by a city attorney of a city and county the entire amount of the
penalty collected shall be paid to the treasurer of the city and county in which the judgment is entered.

**P09** (d) If the action is brought at the request of a board within the Department of Consumer Affairs or a local consumer affairs agency, the court shall determine the reasonable expenses incurred by the board or local agency in the investigation and prosecution of the action.

**P10** Before any penalty collected is paid out pursuant to subdivision (c), the amount of the reasonable expenses incurred by the board shall be paid to the State Treasurer for deposit in the special fund of the board described in Section 205.

**P11** If the board has no such special fund, the moneys shall be paid to the State Treasurer.

**P12** The amount of the reasonable expenses incurred by a local consumer affairs agency shall be paid to the general fund of the municipality or county which funds the local
agency.
-/

/-!
## Choices made where the text is open

- When the collected penalty is an odd number of cents, who gets the extra cent in a one-half split? The rule rounds the county share down.
- If the board or agency expenses exceed the penalty collected, the rule caps the deduction at the amount collected. Confirm.
- Expenses are deducted before the split in every case where a board or local agency requested the action, including city-and-county and district attorney actions. Confirm that "before any penalty collected is paid out" means this.
- Whether a local consumer affairs agency's expenses (P12) are paid before the subdivision (c) split; P10 says "before" only for the board's expenses.
- Rounding of one-half of an odd number of cents.
- Board expenses larger than the penalty collected.
- Nonzero expenses when the action was not brought at a board or agency's request.
- A continuing violation recorded with 0 days.
-/

/-!
## Points a checker marked as unclear or missing

- P10 says only the board's expenses come out 'before any penalty collected is paid out pursuant to subdivision (c)'. The code also takes a local consumer affairs agency's expenses (P12) out first. That is a plausible reading, but P12 does not state the order.
- The code rounds odd-cent halves down. The section does not address this.
- P04's rules on who may sue and where (the population above 750,000 test, county counsel by agreement, venue) and P05's calendar precedence are not modeled. The code assumes the plaintiff was authorized.
- Only the county treasurer's share is computed. The State Treasurer's and city's shares, and where expenses are paid (P10-P12), have no output.
-/

namespace CaliforniaLaw.BPC.S17207

/-- Who brought the action (P04, P06-P08). -/
inductive Plaintiff where
  /-- Attorney General (P06). -/
  | attorneyGeneral
  /-- District attorney or county counsel (P07). -/
  | districtAttorneyOrCountyCounsel
  /-- City attorney or city prosecutor of an ordinary city (P08). -/
  | cityAttorneyOrProsecutor
  /-- City attorney of a city and county (P08). -/
  | cityAttorneyOfCityAndCounty
  deriving DecidableEq, Repr

/-- At whose request the action was brought (P09-P12). -/
inductive RequestedBy where
  /-- Nobody in particular. -/
  | none
  /-- A board within the Department of Consumer Affairs (P09-P10). -/
  | consumerAffairsBoard
  /-- A local consumer affairs agency (P09, P12). -/
  | localConsumerAgency
  deriving DecidableEq, Repr

/-- One violation of an injunction (P01-P02). -/
structure Violation where
  /-- The violation was intentional (P01). -/
  intentional : Bool := true
  /-- The conduct is of a continuing nature, so each day is a separate violation (P02). -/
  continuing : Bool := false
  /-- Number of days the conduct continued (counts only if continuing) (P02). -/
  days : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a civil penalty action. -/
structure Case where
  /-- Violations of an injunction issued under Sec. 17203 (P01). -/
  violations : List Violation := []
  /-- Who brought the action (P04-P08). -/
  plaintiff : Plaintiff := Plaintiff.attorneyGeneral
  /-- Penalty actually collected, in cents (P06-P08). -/
  penaltyCollectedCents : Nat := 0
  /-- At whose request the action was brought (P09). -/
  requestedBy : RequestedBy := RequestedBy.none
  /-- Reasonable expenses of the board or agency determined by the court, in cents (P09-P12). -/
  reasonableExpensesCents : Nat := 0
  deriving DecidableEq, Repr

-- Helper: maximum penalty for one violation record.
-- "any person who intentionally violates any injunction ... shall be liable for a civil penalty
-- not to exceed six thousand dollars ($6,000) for each violation. Where the conduct ... is of a
-- continuing nature, each day of that conduct is a separate and distinct violation."
def violationMax (v : Violation) : Nat :=
  if v.intentional then (if v.continuing then 600000 * v.days else 600000) else 0

/-- Maximum total civil penalty in cents: $6,000 (600000 cents) per intentional violation, each day of a continuing violation counting separately (P01-P02). The court chooses the actual amount (P03). -/
def maxPenaltyCents (c : Case) : Nat :=
  (c.violations.map violationMax).foldl (· + ·) 0

-- Helper: expenses paid first, before the split.
-- "Before any penalty collected is paid out pursuant to subdivision (c), the amount of the
-- reasonable expenses incurred by the board shall be paid ..."; local agency expenses likewise (P12).
-- Only when the action was brought at the request of a board or local agency (P09).
-- Expenses cannot exceed what was collected.
def expensesDeducted (c : Case) : Nat :=
  match c.requestedBy with
  | RequestedBy.none => 0
  | _ => min c.reasonableExpensesCents c.penaltyCollectedCents

/-- Cents of the collected penalty paid to the treasurer of the county where judgment was entered (or to the city-and-county treasurer), after paying board/agency expenses first (P06-P12). Does NOT cover the State Treasurer's or city's share. -/
-- "If ... brought by the Attorney General, one-half of the penalty collected ... shall be paid to
-- the treasurer of the county in which the judgment was entered, and one-half to the State Treasurer.
-- If brought by a district attorney or county counsel the entire amount ... to the treasurer of the county.
-- If brought by a city attorney or city prosecutor, one-half ... to the treasurer of the county ...
-- and one-half to the city, except that if ... a city attorney of a city and county the entire
-- amount ... shall be paid to the treasurer of the city and county."
-- Half is rounded down (odd cent not addressed); see the open points above.
def countyTreasurerShareCents (c : Case) : Nat :=
  let net := c.penaltyCollectedCents - expensesDeducted c
  match c.plaintiff with
  | Plaintiff.attorneyGeneral => net / 2
  | Plaintiff.districtAttorneyOrCountyCounsel => net
  | Plaintiff.cityAttorneyOrProsecutor => net / 2
  | Plaintiff.cityAttorneyOfCityAndCounty => net

#guard maxPenaltyCents {} = 0
#guard maxPenaltyCents { violations := [{}] } = 600000
#guard maxPenaltyCents { violations := [{ intentional := false }] } = 0
#guard maxPenaltyCents { violations := [{ continuing := true, days := 3 }] } = 1800000
#guard maxPenaltyCents { violations := [{ continuing := false, days := 5 }] } = 600000
#guard maxPenaltyCents { violations := [{ continuing := true, days := 1 }] } = 600000
#guard maxPenaltyCents { violations := [{}, { continuing := true, days := 2 }, { intentional := false }] } = 1800000
#guard countyTreasurerShareCents { penaltyCollectedCents := 100000 } = 50000
#guard countyTreasurerShareCents { plaintiff := Plaintiff.districtAttorneyOrCountyCounsel, penaltyCollectedCents := 100000 } = 100000
#guard countyTreasurerShareCents { plaintiff := Plaintiff.cityAttorneyOrProsecutor, penaltyCollectedCents := 100001 } = 50000
#guard countyTreasurerShareCents { plaintiff := Plaintiff.cityAttorneyOfCityAndCounty, penaltyCollectedCents := 100000 } = 100000
#guard countyTreasurerShareCents { penaltyCollectedCents := 100000, requestedBy := RequestedBy.consumerAffairsBoard, reasonableExpensesCents := 20000 } = 40000
#guard countyTreasurerShareCents { plaintiff := Plaintiff.districtAttorneyOrCountyCounsel, penaltyCollectedCents := 100000, requestedBy := RequestedBy.localConsumerAgency, reasonableExpensesCents := 30000 } = 70000
#guard countyTreasurerShareCents { penaltyCollectedCents := 10000, requestedBy := RequestedBy.consumerAffairsBoard, reasonableExpensesCents := 20000 } = 0
#guard countyTreasurerShareCents { plaintiff := Plaintiff.districtAttorneyOrCountyCounsel, penaltyCollectedCents := 100000, reasonableExpensesCents := 999 } = 100000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no violations (P01): nothing to penalize
#guard (maxPenaltyCents {} == 0)

-- one intentional (P01): $6,000 per violation
#guard (maxPenaltyCents {violations := [{intentional := true}]} == 600000)

-- one unintentional (P01): only intentional violations
#guard (maxPenaltyCents {violations := [{intentional := false}]} == 0)

-- continuing 5 days (P01 P02): each day separate: 5 x 600000
#guard (maxPenaltyCents {violations := [{intentional := true, continuing := true, days := 5}]} == 3000000)

-- non-continuing with days 5 (P02): days count only if continuing
#guard (maxPenaltyCents {violations := [{intentional := true, continuing := false, days := 5}]} == 600000)

-- continuing 1 day (P02): one day
#guard (maxPenaltyCents {violations := [{intentional := true, continuing := true, days := 1}]} == 600000)

-- unintentional continuing (P01 P02): not intentional
#guard (maxPenaltyCents {violations := [{intentional := false, continuing := true, days := 10}]} == 0)

-- mixed list (P01 P02): 3 + 1 + 0 violations
#guard (maxPenaltyCents {violations := [{intentional := true, continuing := true, days := 3}, {intentional := true}, {intentional := false}]} == 2400000)

-- two single intentional (P01): 2 x 600000
#guard (maxPenaltyCents {violations := [{intentional := true}, {intentional := true}]} == 1200000)

-- AG half to county (P06): one-half to county
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.attorneyGeneral, penaltyCollectedCents := 1000000} == 500000)

-- DA entire to county (P07): entire amount
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.districtAttorneyOrCountyCounsel, penaltyCollectedCents := 1000000} == 1000000)

-- city attorney half (P08): one-half to county
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.cityAttorneyOrProsecutor, penaltyCollectedCents := 1000000} == 500000)

-- city and county entire (P08): entire to city and county treasurer
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.cityAttorneyOfCityAndCounty, penaltyCollectedCents := 1000000} == 1000000)

-- AG, board expenses first (P06 P09 P10): (1000000-200000)/2
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.attorneyGeneral, penaltyCollectedCents := 1000000, requestedBy := RequestedBy.consumerAffairsBoard, reasonableExpensesCents := 200000} == 400000)

-- DA, board expenses first (P07 P09 P10): 1000000-200000
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.districtAttorneyOrCountyCounsel, penaltyCollectedCents := 1000000, requestedBy := RequestedBy.consumerAffairsBoard, reasonableExpensesCents := 200000} == 800000)

-- city attorney, board expenses (P08 P10): (1000000-200000)/2
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.cityAttorneyOrProsecutor, penaltyCollectedCents := 1000000, requestedBy := RequestedBy.consumerAffairsBoard, reasonableExpensesCents := 200000} == 400000)

-- city and county, board expenses (P08 P10): 1000000-100000
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.cityAttorneyOfCityAndCounty, penaltyCollectedCents := 1000000, requestedBy := RequestedBy.consumerAffairsBoard, reasonableExpensesCents := 100000} == 900000)

-- nothing collected (P06): nothing to split
#guard (countyTreasurerShareCents {plaintiff := Plaintiff.attorneyGeneral, penaltyCollectedCents := 0} == 0)

end CaliforniaLaw.BPC.S17207
