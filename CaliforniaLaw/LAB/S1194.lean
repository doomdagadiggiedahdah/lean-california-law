/-!
# Labor Code § 1194

Status: **passed**

## The law

Stats. 1992, Ch. 427, Sec. 120 (AB 3355, 1991-92 session). In force from 1993-01-01.

**P01** (a) Notwithstanding any agreement to work for a lesser wage, any employee receiving less than the legal minimum wage or the legal overtime compensation applicable to the employee is entitled to recover in a civil action the unpaid balance of the full amount of this minimum wage or overtime compensation, including interest thereon, reasonable attorney’s fees, and costs of suit.

**P02** (b) The amendments made to this section by Chapter 825 of the Statutes of 1991 shall apply only to civil actions commenced on or after January 1, 1992.
-/

/-!
## Choices made where the text is open

- The header gives no field for interest, attorney's fees or costs of suit, which P01 also lets the employee recover; they are not computed.
- P02 limits the 1991 amendments to actions commenced on or after 1992-01-01. The header has no commencement date, so it is not modelled.
- Overpayment in one category while the other is short (e.g. minimum wage overpaid by 200, overtime short by 500): the section does not say whether the overpayment offsets the other shortfall.
-/

/-!
## Points a checker marked as unclear or missing

- P01 also lets the employee recover interest, reasonable attorney's fees and costs of suit. The Case has no fields for these, and unpaidBalanceCents models only the wage shortfall (its doc says so).
- P02 limits the Ch. 825 (1991) amendments to actions commenced on or after 1992-01-01. There is no action commencement date or amendment content in the facts, so this cannot be expressed.
-/

namespace CaliforniaLaw.LAB.S1194

/-- Facts about one employee's pay in a civil action for unpaid wages. -/
structure Case where
  /-- Legal minimum wage owed to the employee for the work, in cents (P01). -/
  minimumWageDueCents : Nat := 0
  /-- Amount actually paid toward the minimum wage, in cents (P01). -/
  minimumWagePaidCents : Nat := 0
  /-- Legal overtime compensation owed to the employee, in cents (P01). -/
  overtimeDueCents : Nat := 0
  /-- Amount actually paid toward overtime compensation, in cents (P01). -/
  overtimePaidCents : Nat := 0
  /-- Whether the employee agreed to work for a lesser wage (P01); this does not reduce the entitlement. -/
  agreedLesserWage : Bool := false
  deriving DecidableEq, Repr

/-- Unpaid balance in cents the employee may recover in a civil action: the shortfall in minimum wage
(due minus paid, not below 0) plus the shortfall in overtime (due minus paid, not below 0) (P01).
Does NOT include interest, attorney's fees or costs of suit. -/
/- P01: "Notwithstanding any agreement to work for a lesser wage, any employee receiving less than the
legal minimum wage or the legal overtime compensation applicable to the employee is entitled to recover
in a civil action the unpaid balance of the full amount of this minimum wage or overtime compensation".
Each shortfall is computed separately (Nat subtraction floors at 0), so overpaying one does not offset
the other. The lesser-wage agreement is ignored ("notwithstanding"). -/
def unpaidBalanceCents (c : Case) : Nat :=
  (c.minimumWageDueCents - c.minimumWagePaidCents) + (c.overtimeDueCents - c.overtimePaidCents)

#guard unpaidBalanceCents { minimumWageDueCents := 1000, minimumWagePaidCents := 600 } == 400
#guard unpaidBalanceCents { minimumWageDueCents := 1000, minimumWagePaidCents := 1000 } == 0
#guard unpaidBalanceCents { minimumWageDueCents := 1000, minimumWagePaidCents := 1001 } == 0
#guard unpaidBalanceCents { minimumWageDueCents := 1000, minimumWagePaidCents := 999 } == 1
#guard unpaidBalanceCents { overtimeDueCents := 500, overtimePaidCents := 200 } == 300
#guard unpaidBalanceCents { minimumWageDueCents := 1000, minimumWagePaidCents := 600, overtimeDueCents := 500, overtimePaidCents := 200 } == 700
#guard unpaidBalanceCents { minimumWageDueCents := 100, minimumWagePaidCents := 500, overtimeDueCents := 300 } == 300
#guard unpaidBalanceCents { minimumWageDueCents := 1000, minimumWagePaidCents := 600, agreedLesserWage := true } == 400
#guard unpaidBalanceCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- minimum wage short 20000 (P01): 100000 - 80000 = 20000
#guard (unpaidBalanceCents ({minimumWageDueCents := 100000, minimumWagePaidCents := 80000} : Case) == 20000)

-- paid exactly (P01): no shortfall
#guard (unpaidBalanceCents ({minimumWageDueCents := 100000, minimumWagePaidCents := 100000} : Case) == 0)

-- one cent short (P01): 100000 - 99999 = 1
#guard (unpaidBalanceCents ({minimumWageDueCents := 100000, minimumWagePaidCents := 99999} : Case) == 1)

-- overtime short only (P01): overtime shortfall 12000
#guard (unpaidBalanceCents ({minimumWageDueCents := 50000, minimumWagePaidCents := 50000, overtimeDueCents := 12000, overtimePaidCents := 0} : Case) == 12000)

-- both short (P01): 300 + 300 = 600
#guard (unpaidBalanceCents ({minimumWageDueCents := 1000, minimumWagePaidCents := 700, overtimeDueCents := 500, overtimePaidCents := 200} : Case) == 600)

-- agreed lesser wage (P01): notwithstanding any agreement to work for a lesser wage
#guard (unpaidBalanceCents ({minimumWageDueCents := 100000, minimumWagePaidCents := 80000, agreedLesserWage := true} : Case) == 20000)

-- agreed lesser wage, both short (P01): agreement does not reduce recovery
#guard (unpaidBalanceCents ({minimumWageDueCents := 1000, minimumWagePaidCents := 700, overtimeDueCents := 500, overtimePaidCents := 200, agreedLesserWage := true} : Case) == 600)

-- nothing paid (P01): 72000 + 13500 = 85500
#guard (unpaidBalanceCents ({minimumWageDueCents := 72000, overtimeDueCents := 13500} : Case) == 85500)

-- nothing due (P01): no wages owed
#guard (unpaidBalanceCents ({} : Case) == 0)

-- overtime paid exactly (P01): no shortfall
#guard (unpaidBalanceCents ({overtimeDueCents := 4000, overtimePaidCents := 4000} : Case) == 0)

-- overtime one cent short (P01): 4000 - 3999 = 1
#guard (unpaidBalanceCents ({overtimeDueCents := 4000, overtimePaidCents := 3999} : Case) == 1)

-- overtime overpaid, no minimum wage due (P01): paid more than owed; nothing unpaid
#guard (unpaidBalanceCents ({overtimeDueCents := 4000, overtimePaidCents := 4500} : Case) == 0)

-- minimum wage overpaid alone (P01): no unpaid balance
#guard (unpaidBalanceCents ({minimumWageDueCents := 1000, minimumWagePaidCents := 1200} : Case) == 0)

end CaliforniaLaw.LAB.S1194
