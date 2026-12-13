/-!
# Business and Professions Code § 17536

Status: **passed**

## The law

Amended November 2, 2004, by initiative Proposition 64, Sec. 6.. In force from between 2004-11-02 and 2004-12-22 (exact day not in files).

**P01** Penalty for Violations of Chapter;

**P02** Proceedings; Disposition of Proceeds

**P03** (a) Any person who violates any provision of this chapter shall be liable for a civil penalty not to exceed two thousand five hundred dollars ($2,500) for each violation, which shall be assessed and
recovered in a civil action brought in the name of the people of the State of California by the Attorney General or by any district attorney, county counsel, or city attorney in any court of competent jurisdiction.

**P04** (b) The court shall impose a civil penalty for each violation of this chapter.

**P05** In assessing the amount of the civil penalty, the court shall consider any one or more of the relevant circumstances presented by any of the parties to the case, including, but not limited to, the following: the nature and seriousness of the misconduct, the number of violations, the persistence of the misconduct, the length of time over which the misconduct occurred, the willfulness of the defendant’s misconduct, and the defendant’s assets, liabilities, and net worth.

**P06** (c) If the action is brought by the Attorney General, one-half of the penalty collected shall be paid to the treasurer of the
county in which the judgment was entered, and one-half to the State Treasurer.

**P07** If brought by a district attorney or county counsel, the entire amount of penalty collected shall be paid to the treasurer of the county in which the judgment was entered.

**P08** If brought by a city attorney or city prosecutor, one-half of the penalty shall be paid to the treasurer of the county and one-half to the city.

**P09** The aforementioned funds shall be for the exclusive use by the Attorney General, district attorney, county counsel, and city attorney for the enforcement of consumer protection laws.

**P10** (d) If the action is brought at the request of a board within the Department of Consumer Affairs or a local consumer affairs agency, the court shall determine the reasonable expenses incurred by the board or local agency in the investigation and prosecution of the action.

**P11** Before any penalty
collected is paid out pursuant to subdivision (c), the amount of such reasonable expenses incurred by the board shall be paid to the State Treasurer for deposit in the special fund of the board described in Section 205.

**P12** If the board has no such special fund the moneys shall be paid to the State Treasurer.

**P13** The amount of such reasonable expenses incurred by a local consumer affairs agency shall be paid to the general fund of the municipality which funds the local agency.

**P14** (e) As applied to the penalties for acts in violation of Section 17530, the remedies provided by this section and Section 17534 are mutually exclusive.
-/

/-!
## Choices made where the text is open

- Odd cents when halving: I gave the county (AG or city action) the rounded-down half and the other payee the extra cent. Is that right?
- (b) "The court shall impose a civil penalty for each violation": does this set a minimum above zero? The section gives no amount, so I left it to the court and did not model it.
- Expenses reimbursed (d) are deducted before the split; if expenses exceed the penalty collected, the remainder is 0 (no negative amounts).
- The deduction applies to the penalty collected; I assumed expenses are paid from the penalty, not in addition to it.
- Splitting an odd number of cents in half (AG or city actions): how the extra cent is rounded or assigned.
- Expenses exceeding the penalty collected.
- Whether a local consumer affairs agency's expenses (P13) are deducted before the (c) split, since only the board's expenses are expressly paid "before any penalty collected is paid out" (P11).
-/

/-!
## Points a checker marked as unclear or missing

- P11 explicitly puts only the board's expenses ahead of the (c) payout. P13 gives no order for a local consumer affairs agency's expenses. The code deducts both before the split, which is a fair reading.
- an odd cent goes to the state or city rather than the county. The text says 'one-half' and does not address rounding.
- P14 (17530 penalties and Section 17534 remedies are mutually exclusive) is not modeled. It cannot change the cap or split as written, but the code has no fact for a 17534 remedy already obtained.
- P04 (the court must impose a penalty for each violation) and the P05 factors are not modeled. Only the maximum is computed.
-/

namespace CaliforniaLaw.BPC.S17536

/-- Who brought the civil action (P03, P06-P08). -/
inductive Bringer where
  /-- Attorney General. -/
  | attorneyGeneral
  /-- District attorney or county counsel. -/
  | districtAttorneyOrCountyCounsel
  /-- City attorney or city prosecutor. -/
  | cityAttorneyOrProsecutor
  deriving DecidableEq, Repr

/-- Facts about a civil action for violations of the chapter. -/
structure Case where
  /-- Number of violations of the chapter found (P03). -/
  violations : Nat := 0
  /-- Who brought the action (P03, P06-P08). -/
  bringer : Bringer := Bringer.attorneyGeneral
  /-- Total civil penalty actually collected, in cents (P06-P08). -/
  penaltyCollectedCents : Nat := 0
  /-- Reasonable investigation/prosecution expenses determined by the court, in cents, when the action was brought at the request of a Consumer Affairs board or local consumer affairs agency; 0 otherwise (P10-P13). -/
  reimbursedExpensesCents : Nat := 0
  deriving DecidableEq, Repr

-- (d) "Before any penalty collected is paid out pursuant to subdivision (c), the amount of
-- such reasonable expenses ... shall be paid ..." so the split is of the remainder.
def netCents (c : Case) : Nat := c.penaltyCollectedCents - c.reimbursedExpensesCents

/-- Maximum total civil penalty in cents: $2,500 per violation (P03). Does NOT say what the court actually imposes (P05), nor the Section 17530 exclusivity rule (P14). -/
-- "liable for a civil penalty not to exceed two thousand five hundred dollars ($2,500)
-- for each violation"
def maxPenaltyCents (c : Case) : Nat := c.violations * 250000

/-- Cents of the collected penalty paid to the county treasurer after deducting reimbursed expenses (P06-P13): half if AG or city, all if DA/county counsel. Excludes the expense reimbursement itself. -/
-- "(c) If the action is brought by the Attorney General, one-half ... to the treasurer of
-- the county ... If brought by a district attorney or county counsel, the entire amount ...
-- to the treasurer of the county ... If brought by a city attorney or city prosecutor,
-- one-half of the penalty shall be paid to the treasurer of the county and one-half to the city."
-- An odd cent: county gets the rounded-down half (the other payee gets the extra cent).
def countyShareCents (c : Case) : Nat :=
  match c.bringer with
  | Bringer.districtAttorneyOrCountyCounsel => netCents c
  | _ => netCents c / 2

/-- Cents of the collected penalty paid to the State Treasurer under (c), after deducting reimbursed expenses (P06): half if AG, else 0. Excludes expense reimbursement paid to the State Treasurer. -/
-- "one-half to the State Treasurer" (Attorney General action only)
def stateShareCents (c : Case) : Nat :=
  match c.bringer with
  | Bringer.attorneyGeneral => netCents c - netCents c / 2
  | _ => 0

/-- Cents of the collected penalty paid to the city after deducting reimbursed expenses (P08): half if brought by a city attorney or prosecutor, else 0. -/
-- "one-half to the city"
def cityShareCents (c : Case) : Nat :=
  match c.bringer with
  | Bringer.cityAttorneyOrProsecutor => netCents c - netCents c / 2
  | _ => 0

#guard maxPenaltyCents {} = 0
#guard maxPenaltyCents { violations := 1 } = 250000
#guard maxPenaltyCents { violations := 2 } = 500000
#guard countyShareCents { penaltyCollectedCents := 10000 } = 5000
#guard stateShareCents { penaltyCollectedCents := 10000 } = 5000
#guard cityShareCents { penaltyCollectedCents := 10000 } = 0
#guard countyShareCents { bringer := Bringer.districtAttorneyOrCountyCounsel, penaltyCollectedCents := 10000 } = 10000
#guard stateShareCents { bringer := Bringer.districtAttorneyOrCountyCounsel, penaltyCollectedCents := 10000 } = 0
#guard countyShareCents { bringer := Bringer.cityAttorneyOrProsecutor, penaltyCollectedCents := 10000 } = 5000
#guard cityShareCents { bringer := Bringer.cityAttorneyOrProsecutor, penaltyCollectedCents := 10000 } = 5000
#guard countyShareCents { penaltyCollectedCents := 10000, reimbursedExpensesCents := 2000 } = 4000
#guard stateShareCents { penaltyCollectedCents := 10000, reimbursedExpensesCents := 2000 } = 4000
#guard countyShareCents { penaltyCollectedCents := 1000, reimbursedExpensesCents := 1000 } = 0
#guard countyShareCents { penaltyCollectedCents := 1000, reimbursedExpensesCents := 1500 } = 0
#guard countyShareCents { bringer := Bringer.districtAttorneyOrCountyCounsel, penaltyCollectedCents := 10000, reimbursedExpensesCents := 2000 } = 8000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- zero violations max (P03): 2500 dollars times 0
#guard (maxPenaltyCents {violations := 0} == 0)

-- one violation max (P03): $2,500 = 250000 cents
#guard (maxPenaltyCents {violations := 1} == 250000)

-- two violations max (P03): 2 x 250000
#guard (maxPenaltyCents {violations := 2} == 500000)

-- ten violations max (P03): 10 x 250000
#guard (maxPenaltyCents {violations := 10} == 2500000)

-- AG county half (P06): one-half to county
#guard (countyShareCents {bringer := Bringer.attorneyGeneral, penaltyCollectedCents := 1000000} == 500000)

-- AG state half (P06): one-half to State Treasurer
#guard (stateShareCents {bringer := Bringer.attorneyGeneral, penaltyCollectedCents := 1000000} == 500000)

-- AG city zero (P06): no city share for AG action
#guard (cityShareCents {bringer := Bringer.attorneyGeneral, penaltyCollectedCents := 1000000} == 0)

-- DA county all (P07): entire amount to county
#guard (countyShareCents {bringer := Bringer.districtAttorneyOrCountyCounsel, penaltyCollectedCents := 1000000} == 1000000)

-- DA state zero (P07): entire amount to county
#guard (stateShareCents {bringer := Bringer.districtAttorneyOrCountyCounsel, penaltyCollectedCents := 1000000} == 0)

-- DA city zero (P07): entire amount to county
#guard (cityShareCents {bringer := Bringer.districtAttorneyOrCountyCounsel, penaltyCollectedCents := 1000000} == 0)

-- city attorney county half (P08): half to county
#guard (countyShareCents {bringer := Bringer.cityAttorneyOrProsecutor, penaltyCollectedCents := 1000000} == 500000)

-- city attorney city half (P08): half to city
#guard (cityShareCents {bringer := Bringer.cityAttorneyOrProsecutor, penaltyCollectedCents := 1000000} == 500000)

-- city attorney state zero (P08): no state share
#guard (stateShareCents {bringer := Bringer.cityAttorneyOrProsecutor, penaltyCollectedCents := 1000000} == 0)

-- AG with expenses county (P06 P10 P11): expenses paid first: 1000000-200000=800000, half = 400000
#guard (countyShareCents {bringer := Bringer.attorneyGeneral, penaltyCollectedCents := 1000000, reimbursedExpensesCents := 200000} == 400000)

-- AG with expenses state (P06 P10 P11): half of 800000, excluding expense reimbursement
#guard (stateShareCents {bringer := Bringer.attorneyGeneral, penaltyCollectedCents := 1000000, reimbursedExpensesCents := 200000} == 400000)

-- DA with expenses county (P07 P11): 1000000-200000 all to county
#guard (countyShareCents {bringer := Bringer.districtAttorneyOrCountyCounsel, penaltyCollectedCents := 1000000, reimbursedExpensesCents := 200000} == 800000)

-- city with expenses city (P08 P11): half of 800000
#guard (cityShareCents {bringer := Bringer.cityAttorneyOrProsecutor, penaltyCollectedCents := 1000000, reimbursedExpensesCents := 200000} == 400000)

-- nothing collected (P06): half of nothing
#guard (countyShareCents {bringer := Bringer.attorneyGeneral, penaltyCollectedCents := 0} == 0)

end CaliforniaLaw.BPC.S17536
