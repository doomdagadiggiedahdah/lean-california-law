/-!
# Business and Professions Code § 17535.5

Status: **passed**

## The law

Stats. 1979, Ch. 897. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** (a) Any person who intentionally violates any injunction issued pursuant to Section 17535 shall be liable for a civil penalty not to exceed six thousand dollars ($6,000) for each violation.

**P02** Where the conduct constituting a violation is of a continuing nature, each day of such conduct is a separate and distinct violation.

**P03** In determining the amount of the civil penalty, the court shall consider all relevant circumstances, including, but not limited to, the extent of harm caused by the conduct constituting a violation, the nature and persistence of such conduct, the length of time over which the
conduct occurred, the assets, liabilities and net worth of the person, whether corporate or individual, and any corrective action taken by the defendant.

**P04** (b) The civil penalty prescribed by this section shall be assessed and recovered in a civil action brought in any county in which the violation occurs or where the injunction was issued in the name of the people of the State of California by the Attorney General or by any district attorney, county counsel, or city attorney in any court of competent jurisdiction within his jurisdiction without regard to the county from which the original injunction was issued.

**P05** An action brought pursuant to this section to recover such civil penalties shall take special precedence over all civil matters on the calendar of the court except those matters to which equal precedence on the calendar is granted by law.

**P06** (c) If such an action is brought by
the Attorney General, one-half of the penalty collected pursuant to this section shall be paid to the treasurer of the county in which the judgment was entered, and one-half to the State Treasurer.

**P07** If brought by a district attorney or county counsel, the entire amount of the penalty collected shall be paid to the treasurer of the county in which the judgment is entered.

**P08** If brought by a city attorney or city prosecutor, one-half of the penalty shall be paid to the treasurer of the county in which the judgment was entered and one-half to the city.

**P09** (d) If the action is brought at the request of a board within the Department of Consumer Affairs or a local consumer affairs agency, the court shall determine the reasonable expenses incurred by the board or local agency in the investigation and prosecution of the action.

**P10** Before any penalty collected is paid out pursuant to subdivision (c), the amount of such
reasonable expenses incurred by the board shall be paid to the State Treasurer for deposit in the special fund of the board described in Section 205.

**P11** If the board has no such special fund, the moneys shall be paid to the State Treasurer.

**P12** The amount of such reasonable expenses incurred by a local consumer affairs agency shall be paid to the general fund of the municipality or county which funds the local agency.
-/

/-!
## Choices made where the text is open

- P03: the court sets the actual penalty by weighing open-ended factors (harm, persistence, duration, finances, corrective action). Only the cap is modelled.
- P02: for continuing conduct, the number of days is taken as given; whether a day of partial conduct counts is for a court.
- P01: "intentionally" is taken as a yes/no fact; whether it applies to each daily violation separately is not modelled.
- P10 to P12: expenses are taken off the collected amount first, capped at the amount collected. Whether the expenses of a board or agency can ever exceed the penalty, and what happens to the shortfall, is not stated.
- P06 and P08: when the remainder is odd, the extra cent goes to the State Treasurer or city (county gets half rounded down). The text does not say.
- P10 to P12: the text does not say who gets the expenses if both a board and a local agency requested the action. The header allows only one requester.
- Local consumer affairs agency expenses (P12): P10's "before any penalty collected is paid out" names only the board, so whether local agency expenses come out of the penalty before the (c) split is not stated.
- Board expenses larger than the penalty collected: the section does not say whether reimbursement is capped at the amount collected.
- Odd-cent amounts split "one-half": rounding is not stated.
- A continuing violation entered with 0 days.
-/

/-!
## Points a checker marked as unclear or missing

- P10 says the board's expenses come off 'before any penalty collected is paid out pursuant to subdivision (c)'. P12 (local agency) does not repeat 'before'. The code deducts the local agency's expenses before the (c) split too, which is a fair reading of subdivision (d) as a whole.
- expense reimbursement is capped at the amount collected. The section is silent, but the money can only come from what was collected.
- an odd cent in the half-and-half splits goes to the State Treasurer or the city. The section is silent on rounding.
- the venue (P04) and calendar precedence (P05) are not modelled. They do not affect the penalty amounts or distribution.
-/

namespace CaliforniaLaw.BPC.S17535_5

/-- Who brought the civil penalty action (P04, P06, P07, P08). -/
inductive Bringer where
  /-- The Attorney General (P06). -/
  | attorneyGeneral
  /-- A district attorney (P07). -/
  | districtAttorney
  /-- A county counsel (P07). -/
  | countyCounsel
  /-- A city attorney or city prosecutor (P08). -/
  | cityOfficial
  deriving DecidableEq, Repr

/-- Whether the action was requested by a consumer agency (P09). -/
inductive Requester where
  /-- Not requested by a board or local consumer affairs agency. -/
  | none
  /-- A board within the Department of Consumer Affairs that has a special fund (P10). -/
  | boardWithFund
  /-- A board within the Department of Consumer Affairs with no special fund (P11). -/
  | boardNoFund
  /-- A local consumer affairs agency (P12). -/
  | localAgency
  deriving DecidableEq, Repr

/-- One violation of an injunction (P01, P02). -/
structure Violation where
  /-- The conduct is of a continuing nature (P02). -/
  continuing : Bool := false
  /-- If continuing, the number of days of conduct; each day is a separate violation. Ignored
  if not continuing (counts as one violation) (P02). -/
  days : Nat := 1
  deriving DecidableEq, Repr

/-- A civil penalty action for violating an injunction under Section 17535. -/
structure Case where
  /-- The violations proven (P01, P02). -/
  violations : List Violation := []
  /-- The injunction was violated intentionally (P01). -/
  intentional : Bool := true
  /-- Who brought the action (P06, P07, P08). -/
  bringer : Bringer := Bringer.attorneyGeneral
  /-- Who requested the action (P09 to P12). -/
  requester : Requester := Requester.none
  /-- Penalty actually collected, in cents (P06). -/
  penaltyCollectedCents : Nat := 0
  /-- Reasonable expenses of the board or local agency as determined by the court, in
  cents (P09). -/
  reasonableExpensesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum civil penalty in cents: $6,000 (600000 cents) per violation, where a continuing
violation counts one per day; 0 if the violation was not intentional (P01, P02). Does NOT
cover the amount the court actually sets (P03 factors). -/
-- P01: "Any person who intentionally violates any injunction issued pursuant to Section 17535
-- shall be liable for a civil penalty not to exceed six thousand dollars ($6,000) for each
-- violation."
-- P02: "Where the conduct constituting a violation is of a continuing nature, each day of such
-- conduct is a separate and distinct violation."
def maxPenaltyCents (c : Case) : Nat :=
  if c.intentional then
    600000 * (c.violations.foldl (fun acc v => acc + (if v.continuing then v.days else 1)) 0)
  else 0

/-- Cents of the collected penalty paid first as reasonable expenses to the board's special
fund / State Treasurer / local agency's general fund, per P10 to P12: the lesser of expenses
and penalty collected, 0 if no board or agency requested the action (P09 to P12). -/
-- P09: "the court shall determine the reasonable expenses incurred by the board or local agency"
-- P10: "Before any penalty collected is paid out pursuant to subdivision (c), the amount of such
-- reasonable expenses incurred by the board shall be paid to the State Treasurer"
-- P11: "If the board has no such special fund, the moneys shall be paid to the State Treasurer."
-- P12: "The amount of such reasonable expenses incurred by a local consumer affairs agency shall
-- be paid to the general fund of the municipality or county which funds the local agency."
-- Reading: the payee differs but the amount is the same; it cannot exceed what was collected.
def expenseReimbursementCents (c : Case) : Nat :=
  match c.requester with
  | Requester.none => 0
  | _ => min c.reasonableExpensesCents c.penaltyCollectedCents

/-- Cents of the remainder (collected minus expense reimbursement) paid to the county
treasurer of the county where judgment was entered: all of it for a district attorney or
county counsel, half (rounded down) for the Attorney General or city official (P06 to P08). -/
-- P06: "If such an action is brought by the Attorney General, one-half of the penalty collected
-- ... shall be paid to the treasurer of the county in which the judgment was entered, and
-- one-half to the State Treasurer."
-- P07: "If brought by a district attorney or county counsel, the entire amount of the penalty
-- collected shall be paid to the treasurer of the county in which the judgment is entered."
-- P08: "If brought by a city attorney or city prosecutor, one-half of the penalty shall be paid
-- to the treasurer of the county ... and one-half to the city."
def countyShareCents (c : Case) : Nat :=
  let rem := c.penaltyCollectedCents - expenseReimbursementCents c
  match c.bringer with
  | Bringer.districtAttorney => rem
  | Bringer.countyCounsel => rem
  | _ => rem / 2

/-- Cents of the remainder (collected minus expense reimbursement) paid to the State
Treasurer (Attorney General action) or the city (city attorney or prosecutor action): the
remainder minus the county share; 0 for a district attorney or county counsel (P06 to P08). -/
-- Same quotations as above; the odd cent (if any) goes to the State Treasurer or city.
def stateOrCityShareCents (c : Case) : Nat :=
  (c.penaltyCollectedCents - expenseReimbursementCents c) - countyShareCents c

#guard maxPenaltyCents { violations := [{}] } = 600000
#guard maxPenaltyCents { violations := [{ continuing := true, days := 3 }] } = 1800000
#guard maxPenaltyCents { violations := [{}, { continuing := true, days := 2 }] } = 1800000
#guard maxPenaltyCents { violations := [{ continuing := false, days := 5 }] } = 600000
#guard maxPenaltyCents { violations := [{}], intentional := false } = 0
#guard maxPenaltyCents {} = 0
#guard expenseReimbursementCents { requester := Requester.boardWithFund, reasonableExpensesCents := 500, penaltyCollectedCents := 300 } = 300
#guard expenseReimbursementCents { requester := Requester.localAgency, reasonableExpensesCents := 100, penaltyCollectedCents := 300 } = 100
#guard expenseReimbursementCents { requester := Requester.boardNoFund, reasonableExpensesCents := 300, penaltyCollectedCents := 300 } = 300
#guard expenseReimbursementCents { reasonableExpensesCents := 100, penaltyCollectedCents := 300 } = 0
#guard countyShareCents { penaltyCollectedCents := 1001 } = 500
#guard stateOrCityShareCents { penaltyCollectedCents := 1001 } = 501
#guard countyShareCents { bringer := Bringer.districtAttorney, penaltyCollectedCents := 1001 } = 1001
#guard stateOrCityShareCents { bringer := Bringer.countyCounsel, penaltyCollectedCents := 1001 } = 0
#guard countyShareCents { bringer := Bringer.cityOfficial, penaltyCollectedCents := 1000 } = 500
#guard stateOrCityShareCents { bringer := Bringer.cityOfficial, penaltyCollectedCents := 1000 } = 500
#guard countyShareCents { requester := Requester.boardWithFund, reasonableExpensesCents := 200, penaltyCollectedCents := 1000 } = 400
#guard stateOrCityShareCents { requester := Requester.boardWithFund, reasonableExpensesCents := 200, penaltyCollectedCents := 1000 } = 400

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one intentional non-continuing violation (P01): $6,000 per violation
#guard (maxPenaltyCents {violations := [{}]} == 600000)

-- no violations (P01): no violation, no penalty
#guard (maxPenaltyCents {violations := []} == 0)

-- unintentional violation (P01): only intentional violations are penalized
#guard (maxPenaltyCents {violations := [{}], intentional := false} == 0)

-- continuing 3 days (P01 P02): each day a separate violation: 3 x 600000
#guard (maxPenaltyCents {violations := [{continuing := true, days := 3}]} == 1800000)

-- continuing 1 day (P01 P02): one day, one violation
#guard (maxPenaltyCents {violations := [{continuing := true, days := 1}]} == 600000)

-- non-continuing with days field 5 (P01 P02): days count only for continuing conduct
#guard (maxPenaltyCents {violations := [{continuing := false, days := 5}]} == 600000)

-- continuing 2 days plus one single violation (P01 P02): 2 + 1 = 3 violations x 600000
#guard (maxPenaltyCents {violations := [{continuing := true, days := 2}, {}]} == 1800000)

-- continuing unintentional (P01 P02): not intentional
#guard (maxPenaltyCents {violations := [{continuing := true, days := 10}], intentional := false} == 0)

-- AG action county half (P06): one-half to county
#guard (countyShareCents {bringer := Bringer.attorneyGeneral, penaltyCollectedCents := 1000000} == 500000)

-- AG action state half (P06): one-half to State Treasurer
#guard (stateOrCityShareCents {bringer := Bringer.attorneyGeneral, penaltyCollectedCents := 1000000} == 500000)

-- DA action county all (P07): entire amount to county
#guard (countyShareCents {bringer := Bringer.districtAttorney, penaltyCollectedCents := 1000000} == 1000000)

-- DA action nothing to state (P07): entire amount to county
#guard (stateOrCityShareCents {bringer := Bringer.districtAttorney, penaltyCollectedCents := 1000000} == 0)

-- county counsel action county all (P07): entire amount to county
#guard (countyShareCents {bringer := Bringer.countyCounsel, penaltyCollectedCents := 700000} == 700000 && stateOrCityShareCents {bringer := Bringer.countyCounsel, penaltyCollectedCents := 700000} == 0)

-- city attorney split (P08): half county, half city
#guard (countyShareCents {bringer := Bringer.cityOfficial, penaltyCollectedCents := 600000} == 300000 && stateOrCityShareCents {bringer := Bringer.cityOfficial, penaltyCollectedCents := 600000} == 300000)

-- no requester no reimbursement (P09 P10): expenses only when a board or local agency requested
#guard (expenseReimbursementCents {requester := Requester.none, penaltyCollectedCents := 1000000, reasonableExpensesCents := 200000} == 0)

-- board with fund reimbursed (P09 P10): board expenses paid before split
#guard (expenseReimbursementCents {requester := Requester.boardWithFund, penaltyCollectedCents := 1000000, reasonableExpensesCents := 200000} == 200000)

-- board without fund reimbursed (P10 P11): still paid, to State Treasurer
#guard (expenseReimbursementCents {requester := Requester.boardNoFund, penaltyCollectedCents := 1000000, reasonableExpensesCents := 200000} == 200000)

-- board expenses equal to collected (P10): all of collected covers expenses exactly
#guard (expenseReimbursementCents {requester := Requester.boardWithFund, penaltyCollectedCents := 300000, reasonableExpensesCents := 300000} == 300000)

-- AG with board expenses: county half of remainder (P06 P10): (1000000-200000)/2
#guard (countyShareCents {bringer := Bringer.attorneyGeneral, requester := Requester.boardWithFund, penaltyCollectedCents := 1000000, reasonableExpensesCents := 200000} == 400000)

-- AG with board expenses: state half of remainder (P06 P10): (1000000-200000)/2
#guard (stateOrCityShareCents {bringer := Bringer.attorneyGeneral, requester := Requester.boardWithFund, penaltyCollectedCents := 1000000, reasonableExpensesCents := 200000} == 400000)

-- DA with board expenses (P07 P10): remainder after expenses all to county
#guard (countyShareCents {bringer := Bringer.districtAttorney, requester := Requester.boardWithFund, penaltyCollectedCents := 1000000, reasonableExpensesCents := 200000} == 800000)

-- city with no-fund board expenses (P08 P10 P11): remainder 400000 split in half
#guard (countyShareCents {bringer := Bringer.cityOfficial, requester := Requester.boardNoFund, penaltyCollectedCents := 500000, reasonableExpensesCents := 100000} == 200000 && stateOrCityShareCents {bringer := Bringer.cityOfficial, requester := Requester.boardNoFund, penaltyCollectedCents := 500000, reasonableExpensesCents := 100000} == 200000)

end CaliforniaLaw.BPC.S17535_5
