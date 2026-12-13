/-!
# Labor Code § 225.5

Status: **passed**

## The law

Stats. 2003, Ch. 329, Sec. 2 (AB 276, 2003-04 session). In force from 2004-01-01.

**P01** In addition to, and entirely independent and apart from, any other penalty provided in this article, every person who unlawfully withholds wages due any employee in violation of Section 212, 216, 221, 222, or 223 shall be subject to a civil penalty as follows:

**P02** (a) For any initial violation, one hundred dollars ($100) for each failure to pay each employee.

**P03** (b) For each subsequent violation, or any willful or intentional violation, two hundred dollars ($200) for each failure to pay each employee, plus 25 percent of the amount unlawfully withheld.

**P04** The penalty shall be recovered by the Labor Commissioner as part of a hearing held to recover unpaid wages and penalties or in an independent civil action.

**P05** The action shall be brought in the name of the people of the State of California and the Labor Commissioner and attorneys thereof may proceed and act for and on behalf of the people in bringing the action.

**P06** Twelve and one-half percent of the penalty recovered shall be paid into a fund within the Labor and Workforce Development Agency dedicated to educating employers about state labor laws, and the remainder shall be paid into the State Treasury to the credit of the General Fund.
-/

/-!
## Choices made where the text is open

- "Subsequent violation": subsequent to what (any earlier violation, or one that was already penalised)? The header gives a yes/no fact, taken as given.
- Rounding: 25 percent of the withheld amount is rounded down to a cent, and 12.5 percent of the total is rounded down to a cent. The text does not say how to round; this follows the header.
- When a violation is both subsequent and willful, the penalty is counted once (20000 plus 25 percent), not twice. Plainest reading.
- Who receives the rounding remainder: the General Fund gets total minus the education share (remainder), as the header says.
- How to round 25 percent of a withheld amount that is not a multiple of 4 cents, and 12.5 percent of a penalty that is not a multiple of 8 cents. The section gives no rounding rule.
-/

/-!
## Points a checker marked as unclear or missing

- the 25 percent of the withheld amount and the 12.5 percent education share are rounded down to the cent, and per violation rather than on the total. The section does not say how to round.
- 'each failure to pay each employee' is modelled as one list entry per failure per employee, with that entry's withheld amount used for the 25 percent.
- P04-P05 (who recovers the penalty and in whose name the action is brought) are not modelled. They do not affect the amounts.
-/

namespace CaliforniaLaw.LAB.S225_5

/-- One failure to pay one employee wages due (P01-P03). -/
structure Violation where
  /-- True if the withholding violates Section 212, 216, 221, 222, or 223 and the wages were unlawfully withheld (P01). -/
  underListedSection : Bool := true
  /-- Amount unlawfully withheld from this employee, in cents (P03). -/
  withheldCents : Nat := 0
  /-- True if this is a subsequent violation (not the person's initial violation) (P03). -/
  isSubsequent : Bool := false
  /-- True if the violation was willful or intentional (P03). -/
  isWillful : Bool := false
  deriving DecidableEq, Repr

/-- The employer's violations being penalized together. Each entry is one failure to pay one employee. -/
structure Case where
  /-- The failures to pay, each for one employee (P02-P03). -/
  violations : List Violation := []
  deriving DecidableEq, Repr

/-- Helper: the penalty in cents for one failure to pay one employee. -/
-- P02: "(a) For any initial violation, one hundred dollars ($100) for each failure to pay each employee."
-- P03: "(b) For each subsequent violation, or any willful or intentional violation, two hundred
-- dollars ($200) for each failure to pay each employee, plus 25 percent of the amount unlawfully
-- withheld." Division by 100 rounds the 25 percent down to a cent.
def violationPenaltyCents (v : Violation) : Nat :=
  if v.underListedSection then
    (if v.isSubsequent || v.isWillful then 20000 + v.withheldCents * 25 / 100 else 10000)
  else 0

/-- Total civil penalty in cents: per qualifying violation, 10000 for an initial non-willful violation; 20000 plus 25 percent of the withheld amount (rounded down to a cent) for a subsequent or willful violation (P02-P03). Does NOT cover other penalties or unpaid wages themselves. -/
-- P01: "every person who unlawfully withholds wages due any employee in violation of Section 212,
-- 216, 221, 222, or 223 shall be subject to a civil penalty as follows:" (sum over failures)
def totalPenaltyCents (c : Case) : Nat :=
  c.violations.foldl (fun acc v => acc + violationPenaltyCents v) 0

/-- Cents of the recovered total penalty paid to the Labor and Workforce Development Agency fund for educating employers: 12.5 percent of the total penalty, rounded down (P06). The remainder goes to the General Fund. -/
-- P06: "Twelve and one-half percent of the penalty recovered shall be paid into a fund within the
-- Labor and Workforce Development Agency dedicated to educating employers".
def educationFundShareCents (c : Case) : Nat :=
  totalPenaltyCents c * 125 / 1000

#guard (totalPenaltyCents {}) == 0
#guard (totalPenaltyCents { violations := [{ withheldCents := 5000 }] }) == 10000
#guard (totalPenaltyCents { violations := [{ withheldCents := 5000, isSubsequent := true }] }) == 21250
#guard (totalPenaltyCents { violations := [{ withheldCents := 5000, isWillful := true }] }) == 21250
#guard (totalPenaltyCents { violations := [{ withheldCents := 5000, isWillful := true, isSubsequent := true }] }) == 21250
#guard (totalPenaltyCents { violations := [{ withheldCents := 0, isWillful := true }] }) == 20000
#guard (totalPenaltyCents { violations := [{ withheldCents := 3, isWillful := true }] }) == 20000
#guard (totalPenaltyCents { violations := [{ withheldCents := 4, isWillful := true }] }) == 20001
#guard (totalPenaltyCents { violations := [{ withheldCents := 5000, underListedSection := false }] }) == 0
#guard (totalPenaltyCents { violations := [{}, { isSubsequent := true, withheldCents := 400 }] }) == 30100
#guard (educationFundShareCents { violations := [{}] }) == 1250
#guard (educationFundShareCents { violations := [{ isWillful := true, withheldCents := 4 }] }) == 2500
#guard (educationFundShareCents {}) == 0
#guard (educationFundShareCents { violations := [{ isWillful := true, withheldCents := 8 }] }) == 2500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no violations (P01): nothing to penalize
#guard (totalPenaltyCents {violations := []} == 0)

-- one initial violation (P02): $100
#guard (totalPenaltyCents {violations := [{withheldCents := 50000}]} == 10000)

-- one subsequent violation (P03): 20000 + 25% of 50000 = 20000 + 12500
#guard (totalPenaltyCents {violations := [{withheldCents := 50000, isSubsequent := true}]} == 32500)

-- willful initial violation (P03): 20000 + 2500
#guard (totalPenaltyCents {violations := [{withheldCents := 10000, isWillful := true}]} == 22500)

-- subsequent and willful (P03): 20000 + 100
#guard (totalPenaltyCents {violations := [{withheldCents := 400, isSubsequent := true, isWillful := true}]} == 20100)

-- not under listed section (P01): only for violations of 212, 216, 221, 222, 223
#guard (totalPenaltyCents {violations := [{underListedSection := false, withheldCents := 50000, isSubsequent := true}]} == 0)

-- initial and subsequent together (P02 P03): 10000 + (20000 + 250)
#guard (totalPenaltyCents {violations := [{withheldCents := 0}, {withheldCents := 1000, isSubsequent := true}]} == 30250)

-- two initial failures (P02): $100 for each failure to pay each employee
#guard (totalPenaltyCents {violations := [{withheldCents := 100}, {withheldCents := 200}]} == 20000)

-- subsequent with zero withheld (P03): 20000 + 0
#guard (totalPenaltyCents {violations := [{withheldCents := 0, isSubsequent := true}]} == 20000)

-- mixed with unlisted (P01 P02): only the listed one counts
#guard (totalPenaltyCents {violations := [{withheldCents := 100}, {underListedSection := false, withheldCents := 100}]} == 10000)

-- education share, no penalty (P06): 12.5% of 0
#guard (educationFundShareCents {violations := []} == 0)

-- education share of $100 (P06): 12.5% of 10000 = 1250
#guard (educationFundShareCents {violations := [{withheldCents := 50000}]} == 1250)

-- education share of 32000 (P03 P06): 20000 + 12000 = 32000; 12.5% = 4000
#guard (educationFundShareCents {violations := [{withheldCents := 48000, isSubsequent := true}]} == 4000)

-- education share of 28000 (P03 P06): 20000 + 8000 = 28000; 12.5% = 3500
#guard (educationFundShareCents {violations := [{withheldCents := 32000, isWillful := true}]} == 3500)

-- education share two initial (P02 P06): 20000 x 12.5% = 2500
#guard (educationFundShareCents {violations := [{withheldCents := 1}, {withheldCents := 2}]} == 2500)

end CaliforniaLaw.LAB.S225_5
