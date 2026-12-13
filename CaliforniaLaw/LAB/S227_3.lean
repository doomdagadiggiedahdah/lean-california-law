/-!
# Labor Code § 227.3

Status: **passed**

## The law

Stats. 1976, Ch. 1041. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** Unless otherwise provided by a collective-bargaining agreement, whenever a contract of employment or employer policy provides for paid vacations, and an employee is terminated without having taken off his vested vacation time, all vested vacation shall be paid to him as wages at his final rate in accordance with such contract of employment or employer policy respecting eligibility or time served; provided, however, that an employment contract or employer policy shall not provide for forfeiture of vested vacation time upon termination.

**P02** The Labor Commissioner or a designated representative, in the resolution of any dispute with regard to vested vacation time, shall apply the principles of equity and fairness.
-/

/-!
## Choices made where the text is open

- If a collective-bargaining agreement provides otherwise but no vacation is provided or the employee is not terminated, I return `some 0`; I return `none` only when the duty would otherwise arise. The text could be read as `none` in every CBA case.
- "Final rate" is taken as the hourly rate times vested hours; salaried or variable pay is not modelled.
- Vesting itself (eligibility and time served) is decided by the contract or policy and is given as vestedUnusedHours.
- P02: how the Labor Commissioner applies "equity and fairness" is left to the Commissioner and not modelled.
- CBA provides otherwise but the employee was not terminated or no paid vacation is provided: whether the answer is `none` or `some 0` is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- when a CBA provides otherwise, the code returns none (the section does not set the answer), even with respect to the forfeiture bar. Reading 'unless' as covering the whole sentence is fair.
- P02 (the Labor Commissioner applies equity and fairness in disputes) is not modeled.
- vacation is measured in whole hours, so fractional vested hours cannot be expressed.
-/

namespace CaliforniaLaw.LAB.S227_3

/-- Facts about one terminated employee's unused vacation (LAB 227.3). -/
structure Case where
  /-- P01: a contract of employment or employer policy provides for paid vacations. -/
  vacationProvided : Bool := false
  /-- P01: the employee has been terminated (any reason). -/
  terminated : Bool := false
  /-- P01: a collective-bargaining agreement provides otherwise about payout of vested vacation. -/
  cbaProvidesOtherwise : Bool := false
  /-- P01: hours of vacation already vested under the contract/policy (its eligibility and time-served rules) at termination and not taken off. Unit: hours. -/
  vestedUnusedHours : Nat := 0
  /-- P01: the employee's final hourly wage rate. Unit: cents per hour. -/
  finalRateCentsPerHour : Nat := 0
  /-- P01: the contract or policy says vested vacation is forfeited on termination. -/
  policyForfeitsOnTermination : Bool := false
  deriving DecidableEq, Repr

/-- Wages owed for vested unused vacation at termination, in cents (vested hours times final rate).
`none` means the section does not set the answer because a collective-bargaining agreement provides otherwise.
`some 0` means nothing is owed under this section. Does NOT cover interest, penalties, or the Labor Commissioner's equity decisions (P02). A forfeiture clause has no effect. -/
-- "Unless otherwise provided by a collective-bargaining agreement, whenever a contract of employment or employer
-- policy provides for paid vacations, and an employee is terminated without having taken off his vested vacation
-- time, all vested vacation shall be paid to him as wages at his final rate ...; provided, however, that an
-- employment contract or employer policy shall not provide for forfeiture of vested vacation time upon termination."
-- The "unless" attaches to the whole duty. If no vacation is provided or no termination, nothing is owed (some 0)
-- whether or not a CBA says otherwise. policyForfeitsOnTermination is deliberately ignored.
def vacationPayCents (c : Case) : Option Nat :=
  if !(c.vacationProvided && c.terminated) then some 0
  else if c.cbaProvidesOtherwise then none
  else some (c.vestedUnusedHours * c.finalRateCentsPerHour)

#guard vacationPayCents {} = some 0
#guard vacationPayCents { vacationProvided := true, terminated := true, vestedUnusedHours := 10, finalRateCentsPerHour := 2500 } = some 25000
#guard vacationPayCents { vacationProvided := true, terminated := true, vestedUnusedHours := 1, finalRateCentsPerHour := 1 } = some 1
#guard vacationPayCents { vacationProvided := true, terminated := true, vestedUnusedHours := 0, finalRateCentsPerHour := 2500 } = some 0
#guard vacationPayCents { vacationProvided := true, terminated := true, vestedUnusedHours := 10, finalRateCentsPerHour := 0 } = some 0
#guard vacationPayCents { vacationProvided := true, terminated := true, vestedUnusedHours := 10, finalRateCentsPerHour := 2500, policyForfeitsOnTermination := true } = some 25000
#guard vacationPayCents { vacationProvided := true, terminated := false, vestedUnusedHours := 10, finalRateCentsPerHour := 2500 } = some 0
#guard vacationPayCents { vacationProvided := false, terminated := true, vestedUnusedHours := 10, finalRateCentsPerHour := 2500 } = some 0
#guard vacationPayCents { vacationProvided := true, terminated := true, cbaProvidesOtherwise := true, vestedUnusedHours := 10, finalRateCentsPerHour := 2500 } = none
#guard vacationPayCents { vacationProvided := false, terminated := true, cbaProvidesOtherwise := true, vestedUnusedHours := 10, finalRateCentsPerHour := 2500 } = some 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic payout (P01): 40 x 2500 = 100000
#guard (vacationPayCents {vacationProvided := true, terminated := true, vestedUnusedHours := 40, finalRateCentsPerHour := 2500} == some 100000)

-- forfeiture clause ignored (P01): policy may not provide for forfeiture
#guard (vacationPayCents {vacationProvided := true, terminated := true, vestedUnusedHours := 40, finalRateCentsPerHour := 2500, policyForfeitsOnTermination := true} == some 100000)

-- CBA provides otherwise (P01): unless otherwise provided by a CBA
#guard (vacationPayCents {vacationProvided := true, terminated := true, cbaProvidesOtherwise := true, vestedUnusedHours := 40, finalRateCentsPerHour := 2500} == (none : Option Nat))

-- not terminated (P01): payout on termination only
#guard (vacationPayCents {vacationProvided := true, terminated := false, vestedUnusedHours := 40, finalRateCentsPerHour := 2500} == some 0)

-- no paid vacation policy (P01): applies only where contract or policy provides paid vacation
#guard (vacationPayCents {vacationProvided := false, terminated := true, vestedUnusedHours := 40, finalRateCentsPerHour := 2500} == some 0)

-- zero vested hours (P01): nothing vested
#guard (vacationPayCents {vacationProvided := true, terminated := true, vestedUnusedHours := 0, finalRateCentsPerHour := 2500} == some 0)

-- one hour at one cent (P01): 1 x 1
#guard (vacationPayCents {vacationProvided := true, terminated := true, vestedUnusedHours := 1, finalRateCentsPerHour := 1} == some 1)

-- 80 hours at $31.25 (P01): 80 x 3125 = 250000
#guard (vacationPayCents {vacationProvided := true, terminated := true, vestedUnusedHours := 80, finalRateCentsPerHour := 3125} == some 250000)

-- 123 hours at $19.99 (P01): 123 x 1999 = 245877
#guard (vacationPayCents {vacationProvided := true, terminated := true, vestedUnusedHours := 123, finalRateCentsPerHour := 1999} == some 245877)

-- rate zero (P01): 40 x 0
#guard (vacationPayCents {vacationProvided := true, terminated := true, vestedUnusedHours := 40, finalRateCentsPerHour := 0} == some 0)

-- CBA with forfeiture clause (P01): CBA controls
#guard (vacationPayCents {vacationProvided := true, terminated := true, cbaProvidesOtherwise := true, policyForfeitsOnTermination := true, vestedUnusedHours := 10, finalRateCentsPerHour := 2000} == (none : Option Nat))

-- forfeiture clause, small amount (P01): 3 x 1500 = 4500; forfeiture void
#guard (vacationPayCents {vacationProvided := true, terminated := true, policyForfeitsOnTermination := true, vestedUnusedHours := 3, finalRateCentsPerHour := 1500} == some 4500)

end CaliforniaLaw.LAB.S227_3
