/-!
# Labor Code § 1197

Status: **passed**

## The law

Stats. 2015, Ch. 783, Sec. 2 (AB 970, 2015-16 session). In force from 2016-01-01.

**P01** The minimum wage for employees fixed by the commission or by any applicable state or local law, is the minimum wage to be paid to employees, and the payment of a lower wage than the minimum so fixed is unlawful.

**P02** This section does not change the applicability of local minimum wage laws
to any entity.
-/

/-!
## Choices made where the text is open

- When more than one minimum applies (commission, state, local), I assumed the highest governs. The text does not say so expressly.
- Whether a given local law applies to a given entity (P02) is decided outside this model; it is an input.
-/

/-!
## Points a checker marked as unclear or missing

- when several minimums apply, the code takes the highest (P01 'the minimum so fixed'). Paying below any applicable fixed minimum is unlawful, so using the max matches the words.
- which local laws apply (P02) is supplied from outside in applicableMinimums. That is consistent with P02, which leaves applicability unchanged.
-/

namespace CaliforniaLaw.LAB.S1197

/-- A pay situation for one employee (P01). Money in cents per hour. -/
structure Case where
  /-- The worker is an employee (P01). -/
  isEmployee : Bool := true
  /-- Hourly wage actually paid, in cents (P01). -/
  wagePaid : Nat := 0
  /-- Minimum hourly wages, in cents, each fixed by the commission or by an applicable state or local law for this employee (P01, P02). Empty if none applies. -/
  applicableMinimums : List Nat := []
  deriving DecidableEq, Repr

/-- The minimum hourly wage in cents the employee must be paid: the highest of the applicableMinimums (so every applicable one is met), 0 if none or not an employee (P01, P02). Does NOT decide which local laws apply; that is given in applicableMinimums. -/
-- "The minimum wage for employees fixed by the commission or by any applicable state or local law, is the minimum wage to be paid to employees"
-- Reading: where several apply, the highest governs.
def requiredMinimumWage (c : Case) : Nat :=
  if c.isEmployee then c.applicableMinimums.foldl max 0 else 0

/-- True if the wage paid is lower than the required minimum wage, so the payment is unlawful (P01). Does NOT cover penalties. -/
-- "the payment of a lower wage than the minimum so fixed is unlawful."
def paymentUnlawful (c : Case) : Bool :=
  c.isEmployee && decide (c.wagePaid < requiredMinimumWage c)

#guard requiredMinimumWage {} == 0
#guard requiredMinimumWage { applicableMinimums := [1500, 1600, 1400] } == 1600
#guard requiredMinimumWage { isEmployee := false, applicableMinimums := [1500] } == 0
#guard paymentUnlawful { wagePaid := 1499, applicableMinimums := [1500] } == true
#guard paymentUnlawful { wagePaid := 1500, applicableMinimums := [1500] } == false
#guard paymentUnlawful { wagePaid := 1501, applicableMinimums := [1500] } == false
#guard paymentUnlawful { wagePaid := 1550, applicableMinimums := [1500, 1600] } == true
#guard paymentUnlawful { wagePaid := 0, applicableMinimums := [] } == false
#guard paymentUnlawful { isEmployee := false, wagePaid := 0, applicableMinimums := [1500] } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- single minimum (P01): the one fixed minimum
#guard (requiredMinimumWage {applicableMinimums := [1600]} == 1600)

-- state and higher local (P01 P02): every applicable minimum must be met, so the highest
#guard (requiredMinimumWage {applicableMinimums := [1600, 1650]} == 1650)

-- highest first in list (P01): highest of three
#guard (requiredMinimumWage {applicableMinimums := [1700, 1600, 1650]} == 1700)

-- no minimums (P01): none applies
#guard (requiredMinimumWage {applicableMinimums := []} == 0)

-- not an employee (P01): minimum wage is for employees
#guard (requiredMinimumWage {isEmployee := false, applicableMinimums := [1600]} == 0)

-- one cent under (P01): lower than the minimum
#guard (paymentUnlawful {wagePaid := 1599, applicableMinimums := [1600]} == true)

-- exactly the minimum (P01): not lower
#guard (paymentUnlawful {wagePaid := 1600, applicableMinimums := [1600]} == false)

-- one cent over (P01): above minimum
#guard (paymentUnlawful {wagePaid := 1601, applicableMinimums := [1600]} == false)

-- meets state but not local (P01 P02): below the applicable local minimum
#guard (paymentUnlawful {wagePaid := 1600, applicableMinimums := [1600, 1650]} == true)

-- meets the highest (P01 P02): meets all minimums
#guard (paymentUnlawful {wagePaid := 1650, applicableMinimums := [1600, 1650]} == false)

-- one under the highest, order reversed (P01): below 1650
#guard (paymentUnlawful {wagePaid := 1649, applicableMinimums := [1650, 1600]} == true)

-- no minimum, zero wage (P01): no minimum fixed
#guard (paymentUnlawful {wagePaid := 0, applicableMinimums := []} == false)

-- non-employee paid nothing (P01): not an employee
#guard (paymentUnlawful {isEmployee := false, wagePaid := 0, applicableMinimums := [1600]} == false)

end CaliforniaLaw.LAB.S1197
