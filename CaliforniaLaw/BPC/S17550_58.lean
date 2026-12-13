/-!
# Business and Professions Code § 17550.58

Status: **passed**

## The law

Stats. 1998, Ch. 924, Sec. 29 (SB 2175, 1997-98 session). In force from 1999-01-01.

**P01** All costs and expenses incurred by the Department of Justice in the administration of this article, including those incurred pursuant to Section 17550.38, shall be paid to the department by the Travel Consumer Restitution Corporation.

**P02** The department may institute an action for the recovery of costs and expenses incurred in the administration of this article in any court of competent jurisdiction.
-/

/-!
## Points a checker marked as unclear or missing

- Subtracting payments already made is not stated in the section. It is a fair reading of what is still owed.
-/

namespace CaliforniaLaw.BPC.S17550_58

/-- One cost incurred by the Department of Justice (P01). -/
structure Cost where
  /-- Amount in cents (P01). -/
  cents : Nat := 0
  /-- Incurred in administering this article, including under Section 17550.38 (P01). -/
  inAdministration : Bool := false
  deriving DecidableEq, Repr

/-- Facts about the Department's costs. -/
structure Case where
  /-- Costs and expenses incurred by the Department of Justice (P01). -/
  costs : List Cost := []
  /-- Cents already paid to the department by the Travel Consumer Restitution Corporation (P01). -/
  paidCents : Nat := 0
  deriving DecidableEq, Repr

/-- Sum of the cents of costs incurred in administration. -/
def adminTotal (cs : List Cost) : Nat :=
  cs.foldl (fun acc x => if x.inAdministration then acc + x.cents else acc) 0

/-- Cents the Travel Consumer Restitution Corporation still owes the department: administration costs minus payments, not below 0 (P01). Does not cover collection actions (P02) or interest. -/
-- P01: "All costs and expenses incurred by the Department of Justice in the administration of this article,
-- including those incurred pursuant to Section 17550.38, shall be paid to the department by the Travel
-- Consumer Restitution Corporation."
-- Only costs flagged inAdministration count; owed = total minus paid, floored at 0 (Nat subtraction).
def corporationOwesCents (c : Case) : Nat :=
  adminTotal c.costs - c.paidCents

#guard corporationOwesCents {} == 0
#guard corporationOwesCents { costs := [{ cents := 100, inAdministration := true }] } == 100
#guard corporationOwesCents { costs := [{ cents := 100, inAdministration := true }], paidCents := 30 } == 70
#guard corporationOwesCents { costs := [{ cents := 100, inAdministration := true }], paidCents := 100 } == 0
#guard corporationOwesCents { costs := [{ cents := 100, inAdministration := true }], paidCents := 101 } == 0
#guard corporationOwesCents { costs := [{ cents := 100, inAdministration := false }] } == 0
#guard corporationOwesCents { costs := [{ cents := 100, inAdministration := true }, { cents := 50, inAdministration := true }, { cents := 999, inAdministration := false }], paidCents := 99 } == 51
#guard corporationOwesCents { costs := [{ cents := 100, inAdministration := true }], paidCents := 99 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no costs (P01): nothing incurred
#guard (corporationOwesCents {} == 0)

-- one admin cost, unpaid (P01): all administration costs shall be paid
#guard (corporationOwesCents { costs := [{ cents := 1000, inAdministration := true }] } == 1000)

-- one admin cost, part paid (P01): 1000 - 400 = 600
#guard (corporationOwesCents { costs := [{ cents := 1000, inAdministration := true }], paidCents := 400 } == 600)

-- paid exactly (P01): 1000 - 1000 = 0
#guard (corporationOwesCents { costs := [{ cents := 1000, inAdministration := true }], paidCents := 1000 } == 0)

-- paid one under (P01): 1000 - 999 = 1
#guard (corporationOwesCents { costs := [{ cents := 1000, inAdministration := true }], paidCents := 999 } == 1)

-- paid one over (P01): not below 0
#guard (corporationOwesCents { costs := [{ cents := 1000, inAdministration := true }], paidCents := 1001 } == 0)

-- only non-administration cost (P01): only costs in administration of this article
#guard (corporationOwesCents { costs := [{ cents := 5000, inAdministration := false }] } == 0)

-- mixed costs, unpaid (P01): 1000 + 250 = 1250
#guard (corporationOwesCents { costs := [{ cents := 1000, inAdministration := true }, { cents := 5000, inAdministration := false }, { cents := 250, inAdministration := true }] } == 1250)

-- mixed costs, paid exactly admin total (P01): 1250 - 1250 = 0
#guard (corporationOwesCents { costs := [{ cents := 1000, inAdministration := true }, { cents := 5000, inAdministration := false }, { cents := 250, inAdministration := true }], paidCents := 1250 } == 0)

-- mixed costs, paid one under admin total (P01): 1250 - 1249 = 1
#guard (corporationOwesCents { costs := [{ cents := 1000, inAdministration := true }, { cents := 5000, inAdministration := false }, { cents := 250, inAdministration := true }], paidCents := 1249 } == 1)

-- overpaid admin, non-admin does not count (P01): admin total 1000 < 1500 paid; non-admin 2000 not owed
#guard (corporationOwesCents { costs := [{ cents := 1000, inAdministration := true }, { cents := 2000, inAdministration := false }], paidCents := 1500 } == 0)

-- two admin costs, small payment (P01): 300 + 700 - 100 = 900
#guard (corporationOwesCents { costs := [{ cents := 300, inAdministration := true }, { cents := 700, inAdministration := true }], paidCents := 100 } == 900)

-- zero admin cost (P01): nothing incurred
#guard (corporationOwesCents { costs := [{ cents := 0, inAdministration := true }] } == 0)

-- payment with no costs (P01): not below 0
#guard (corporationOwesCents { paidCents := 500 } == 0)

end CaliforniaLaw.BPC.S17550_58
