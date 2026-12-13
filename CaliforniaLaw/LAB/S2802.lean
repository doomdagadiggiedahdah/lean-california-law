/-!
# Labor Code § 2802

Status: **passed**

## The law

Stats. 2015, Ch. 783, Sec. 4 (AB 970, 2015-16 session). In force from 2016-01-01.

**P01** (a) An employer shall indemnify his or her employee for all necessary expenditures or losses incurred by the employee in direct consequence of the discharge of his or her duties, or of his or her obedience to the directions of the employer, even though unlawful, unless the employee, at the time of obeying the directions, believed them to be unlawful.

**P02** (b) All awards made by a court or by the Division of Labor Standards Enforcement for reimbursement of necessary expenditures under this section shall carry interest at the same rate as judgments in civil actions.

**P03** Interest shall accrue from the date on which the employee incurred the necessary expenditure
or loss.

**P04** (c) For purposes of this section, the term “necessary expenditures or losses” shall include all reasonable costs, including, but not limited to, attorney’s fees incurred by the employee enforcing the rights granted by this section.

**P05** (d) In addition to recovery of penalties under this section in a court action or proceedings pursuant to Section 98, the commissioner may issue a citation against an employer or other person acting on behalf of the employer who violates reimbursement obligations for an amount determined to be due to an employee under this section.

**P06** The procedures for issuing, contesting, and enforcing judgments for citations or civil penalties issued by the commissioner shall be the same as those set forth in Section 1197.1.

**P07** Amounts recovered pursuant to
this section shall be paid to the affected employee.
-/

/-!
## Choices made where the text is open

- The "unless the employee ... believed them to be unlawful" is read as limiting only expenses from obeying directions, not expenses from ordinary duties. Confirm.
- An expense with both fromObeyingDirections and duties origins is treated as excluded when the employee believed the directions unlawful. Confirm.
- Enforcement costs (attorney's fees) are added whether or not any expense qualifies. Confirm.
- Interest (P02, P03), citations (P05, P06) and payment to the employee (P07) are not modelled; the header returns principal only.
- Whether enforcement costs (attorney's fees) are owed when no expense qualifies for indemnity (P04 ties them to "enforcing the rights granted by this section").
-/

/-!
## Points a checker marked as unclear or missing

- The belief-of-unlawfulness exception is applied only to the obedience-to-directions limb, so a duty expense is owed even if the employee believed something unlawful. 'At the time of obeying the directions' supports this, and it is a fair reading.
- Enforcement costs (P04) are added even when no qualifying expense exists (indemnityOwedCents { enforcementCostsCents := 99 } == 99). P04 includes fees incurred 'enforcing the rights granted by this section'. Whether fees are owed when no right to indemnity existed is not settled by the text.
- Interest (P02/P03), citations (P05/P06) and payment to the employee (P07) are not modelled. daysSinceIncurred is an input but is never used.
-/

namespace CaliforniaLaw.LAB.S2802

/-- One expenditure or loss incurred by an employee (LAB 2802). -/
structure Expense where
  /-- Amount of the expenditure or loss, in cents (P01). -/
  amountCents : Nat := 0
  /-- The expenditure or loss was necessary and incurred in direct consequence of discharging the employee's duties or of obeying the employer's directions (P01). -/
  directConsequenceOfDutiesOrDirections : Bool := false
  /-- The expense resulted from obeying the employer's directions, as opposed to the employee's ordinary duties (P01). -/
  fromObeyingDirections : Bool := false
  /-- The employee, at the time of obeying the directions, believed those directions to be unlawful (P01). -/
  employeeBelievedDirectionsUnlawful : Bool := false
  /-- Days from the date the expense was incurred to the date of the award; interest accrues from the incurred date (P03). -/
  daysSinceIncurred : Nat := 0
  deriving DecidableEq, Repr

/-- Facts for an employee's claim for reimbursement (LAB 2802). -/
structure Case where
  /-- The claimant is an employee of the party from whom reimbursement is sought (P01). -/
  isEmployee : Bool := true
  /-- The expenses claimed (P01). -/
  expenses : List Expense := []
  /-- Reasonable costs, including attorney's fees, the employee incurred enforcing rights under this section, in cents (P04). -/
  enforcementCostsCents : Nat := 0
  deriving DecidableEq, Repr

-- P01: "An employer shall indemnify his or her employee for all necessary expenditures or losses
-- incurred by the employee in direct consequence of the discharge of his or her duties, or of his
-- or her obedience to the directions of the employer, even though unlawful, unless the employee,
-- at the time of obeying the directions, believed them to be unlawful."
-- The "unless" is read as attaching only to the obedience-to-directions limb.
def expenseOwed (e : Expense) : Nat :=
  if e.directConsequenceOfDutiesOrDirections &&
      !(e.fromObeyingDirections && e.employeeBelievedDirectionsUnlawful)
  then e.amountCents else 0

def sumOwed : List Expense → Nat
  | [] => 0
  | e :: es => expenseOwed e + sumOwed es

/-- Total principal in cents the employer must indemnify: qualifying expenses plus reasonable enforcement costs (attorney's fees). It does NOT include interest (rate is that of civil judgments, not in this section), citations, or penalties. -/
-- P04: "the term 'necessary expenditures or losses' shall include all reasonable costs, including,
-- but not limited to, attorney's fees incurred by the employee enforcing the rights granted by this
-- section." Enforcement costs are added for an employee claimant.
def indemnityOwedCents (c : Case) : Nat :=
  if c.isEmployee then sumOwed c.expenses + c.enforcementCostsCents else 0

#guard indemnityOwedCents { expenses := [{ amountCents := 1000, directConsequenceOfDutiesOrDirections := true }] } == 1000
#guard indemnityOwedCents { isEmployee := false, expenses := [{ amountCents := 1000, directConsequenceOfDutiesOrDirections := true }], enforcementCostsCents := 50 } == 0
#guard indemnityOwedCents { expenses := [{ amountCents := 1000, directConsequenceOfDutiesOrDirections := true, fromObeyingDirections := true, employeeBelievedDirectionsUnlawful := true }] } == 0
#guard indemnityOwedCents { expenses := [{ amountCents := 500, directConsequenceOfDutiesOrDirections := true, fromObeyingDirections := true }] } == 500
#guard indemnityOwedCents { expenses := [{ amountCents := 700, directConsequenceOfDutiesOrDirections := true, employeeBelievedDirectionsUnlawful := true }] } == 700
#guard indemnityOwedCents { expenses := [{ amountCents := 100, directConsequenceOfDutiesOrDirections := true }], enforcementCostsCents := 250 } == 350
#guard indemnityOwedCents { expenses := [{ amountCents := 1000 }] } == 0
#guard indemnityOwedCents { expenses := [{ amountCents := 100, directConsequenceOfDutiesOrDirections := true }, { amountCents := 200, directConsequenceOfDutiesOrDirections := true }] } == 300
#guard indemnityOwedCents {} == 0
#guard indemnityOwedCents { enforcementCostsCents := 99 } == 99

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no expenses (P01): nothing incurred, nothing to indemnify
#guard (indemnityOwedCents {} == 0)

-- one duty expense (P01): necessary expense in direct consequence of duties is indemnified
#guard (indemnityOwedCents {expenses := [{amountCents := 10000, directConsequenceOfDutiesOrDirections := true}]} == 10000)

-- expense not direct consequence (P01): only necessary expenditures in direct consequence of duties or directions
#guard (indemnityOwedCents {expenses := [{amountCents := 10000}]} == 0)

-- obeyed directions believed unlawful (P01): unless the employee believed the directions unlawful at the time of obeying
#guard (indemnityOwedCents {expenses := [{amountCents := 10000, directConsequenceOfDutiesOrDirections := true, fromObeyingDirections := true, employeeBelievedDirectionsUnlawful := true}]} == 0)

-- obeyed directions not believed unlawful (P01): obedience to directions, even though unlawful, is covered when employee did not believe them unlawful
#guard (indemnityOwedCents {expenses := [{amountCents := 10000, directConsequenceOfDutiesOrDirections := true, fromObeyingDirections := true}]} == 10000)

-- duty expense with belief flag set (P01): the belief exception concerns the time of obeying directions; this expense came from ordinary duties
#guard (indemnityOwedCents {expenses := [{amountCents := 10000, directConsequenceOfDutiesOrDirections := true, employeeBelievedDirectionsUnlawful := true}]} == 10000)

-- two qualifying expenses (P01): all necessary expenditures: 1234 + 5678 = 6912
#guard (indemnityOwedCents {expenses := [{amountCents := 1234, directConsequenceOfDutiesOrDirections := true}, {amountCents := 5678, directConsequenceOfDutiesOrDirections := true}]} == 6912)

-- mixed list (P01): only the qualifying 10000 counts
#guard (indemnityOwedCents {expenses := [{amountCents := 10000, directConsequenceOfDutiesOrDirections := true}, {amountCents := 3000}, {amountCents := 2000, directConsequenceOfDutiesOrDirections := true, fromObeyingDirections := true, employeeBelievedDirectionsUnlawful := true}]} == 10000)

-- attorney fees added (P01 P04): necessary expenditures include attorney's fees enforcing the section: 10000 + 25000
#guard (indemnityOwedCents {expenses := [{amountCents := 10000, directConsequenceOfDutiesOrDirections := true}], enforcementCostsCents := 25000} == 35000)

-- fees plus excluded expense (P01 P04): 4000 + 500; the 1000 is excluded
#guard (indemnityOwedCents {expenses := [{amountCents := 4000, directConsequenceOfDutiesOrDirections := true}, {amountCents := 1000, directConsequenceOfDutiesOrDirections := true, fromObeyingDirections := true, employeeBelievedDirectionsUnlawful := true}], enforcementCostsCents := 500} == 4500)

-- not an employee (P01): the duty runs from an employer to its employee
#guard (indemnityOwedCents {isEmployee := false, expenses := [{amountCents := 10000, directConsequenceOfDutiesOrDirections := true}], enforcementCostsCents := 500} == 0)

-- interest not in principal (P02 P03): interest accrues separately; principal unchanged by elapsed days
#guard (indemnityOwedCents {expenses := [{amountCents := 10000, directConsequenceOfDutiesOrDirections := true, daysSinceIncurred := 365}]} == 10000)

end CaliforniaLaw.LAB.S2802
