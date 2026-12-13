/-!
# Code of Civil Procedure § 404.8

Status: **passed**

## The law

Stats. 1996, Ch. 713, Sec. 7 (SB 1726, 1995-96 session). In force from 1996-09-23.

**P01** Expenses of the assigned judge, other necessary judicial officers and employees, and facilities for cases coordinated under Section 404 shall be paid or reimbursed by the state from funds appropriated to the Judicial Council.
-/

/-!
## Choices made where the text is open

- "other necessary judicial officers and employees": does "necessary" also limit employees, and who decides what is necessary? The header has no field for it, so I pay every listed expense in full.
- Whether an expense must be reasonable or approved before payment is not stated; I do not model it.
- The header has no field saying whether the expense actually relates to the coordinated case itself; I assume coordinatedUnder404 covers that.
-/

/-!
## Points a checker marked as unclear or missing

- It is ambiguous whether 'necessary' in 'other necessary judicial officers and employees' also limits employees. The code doesn't test necessity; the otherJudicialOfficer kind is described as necessary, but the employee kind is not. Treating the kinds as already-necessary is a fair reading, but an unnecessary employee's expense would be paid in full.
-/

namespace CaliforniaLaw.CCP.S404_8

/-- Kind of expense incurred (P01). -/
inductive ExpenseKind where
  /-- Expense of the assigned judge (P01). -/
  | assignedJudge
  /-- Expense of another necessary judicial officer (P01). -/
  | otherJudicialOfficer
  /-- Expense of an employee (P01). -/
  | employee
  /-- Expense of facilities (P01). -/
  | facilities
  /-- Any other expense not listed in P01. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one expense of a coordinated case (CCP 404.8). -/
structure Case where
  /-- The case is coordinated under Section 404 (P01). -/
  coordinatedUnder404 : Bool := true
  /-- Kind of expense (P01). -/
  kind : ExpenseKind := ExpenseKind.facilities
  /-- Amount of the expense in cents (P01). -/
  expenseCents : Nat := 0
  deriving DecidableEq, Repr

/-- Cents the state must pay or reimburse for this expense, from funds appropriated to the Judicial Council (P01). 0 if the expense is not covered by P01. Does NOT cover who is paid or when. -/
-- P01: "Expenses of the assigned judge, other necessary judicial officers and employees, and
-- facilities for cases coordinated under Section 404 shall be paid or reimbursed by the state from
-- funds appropriated to the Judicial Council."
-- Reading chosen: all four listed kinds are covered in full; "necessary" is not tested.
def statePaysCents (c : Case) : Nat :=
  if c.coordinatedUnder404 then
    match c.kind with
    | ExpenseKind.assignedJudge => c.expenseCents
    | ExpenseKind.otherJudicialOfficer => c.expenseCents
    | ExpenseKind.employee => c.expenseCents
    | ExpenseKind.facilities => c.expenseCents
    | ExpenseKind.other => 0
  else 0

#guard statePaysCents { expenseCents := 100 } == 100
#guard statePaysCents { kind := ExpenseKind.assignedJudge, expenseCents := 250 } == 250
#guard statePaysCents { kind := ExpenseKind.otherJudicialOfficer, expenseCents := 1 } == 1
#guard statePaysCents { kind := ExpenseKind.employee, expenseCents := 999 } == 999
#guard statePaysCents { kind := ExpenseKind.other, expenseCents := 100 } == 0
#guard statePaysCents { coordinatedUnder404 := false, expenseCents := 100 } == 0
#guard statePaysCents { expenseCents := 0 } == 0
#guard statePaysCents { coordinatedUnder404 := false, kind := ExpenseKind.other, expenseCents := 5 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- assigned judge (P01): expenses of assigned judge paid by state
#guard (statePaysCents {kind := ExpenseKind.assignedJudge, expenseCents := 10000} == 10000)

-- other judicial officer (P01): other necessary judicial officers
#guard (statePaysCents {kind := ExpenseKind.otherJudicialOfficer, expenseCents := 2500} == 2500)

-- employee small (P01): employees covered
#guard (statePaysCents {kind := ExpenseKind.employee, expenseCents := 1} == 1)

-- employee large (P01): employees covered
#guard (statePaysCents {kind := ExpenseKind.employee, expenseCents := 123456} == 123456)

-- facilities (P01): facilities covered
#guard (statePaysCents {kind := ExpenseKind.facilities, expenseCents := 999999} == 999999)

-- other expense (P01): not listed
#guard (statePaysCents {kind := ExpenseKind.other, expenseCents := 5000} == 0)

-- judge, not coordinated (P01): only cases coordinated under 404
#guard (statePaysCents {coordinatedUnder404 := false, kind := ExpenseKind.assignedJudge, expenseCents := 5000} == 0)

-- facilities, not coordinated (P01): only coordinated cases
#guard (statePaysCents {coordinatedUnder404 := false, kind := ExpenseKind.facilities, expenseCents := 7000} == 0)

-- officer, not coordinated (P01): only coordinated cases
#guard (statePaysCents {coordinatedUnder404 := false, kind := ExpenseKind.otherJudicialOfficer, expenseCents := 300} == 0)

-- other, not coordinated (P01): neither condition
#guard (statePaysCents {coordinatedUnder404 := false, kind := ExpenseKind.other, expenseCents := 300} == 0)

-- zero judge expense (P01): nothing to pay
#guard (statePaysCents {kind := ExpenseKind.assignedJudge, expenseCents := 0} == 0)

-- default (P01): facilities with 0 cents
#guard (statePaysCents {} == 0)

end CaliforniaLaw.CCP.S404_8
