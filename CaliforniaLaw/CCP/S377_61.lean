/-!
# Code of Civil Procedure § 377.61

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** In an action under this article, damages may be awarded that, under all the circumstances of the case, may be just, but may not include damages recoverable under Section 377.34.

**P02** The court shall determine the respective rights in an award of the persons entitled to assert the cause of action.
-/

/-!
## Choices made where the text is open

- The result is a maximum (the text says damages "may" be awarded); the court's discretion to award less is not decided here.
- If the 377.34 part is larger than the just damages, the maximum is 0 (header says not below zero).
- "just under all the circumstances" is a court judgment and is taken as the input justDamagesCents.
-/

/-!
## Points a checker marked as unclear or missing

- P01 is modelled as just damages minus the part recoverable under 377.34, floored at zero. That reading is fair, given that justDamagesCents is defined to include the 377.34 part.
- P02 (the court decides each entitled person's share of the award) is not modelled.
-/

namespace CaliforniaLaw.CCP.S377_61

/-- Facts about one action under this article (Code of Civil Procedure 377.61). -/
structure Case where
  /-- Total damages that are just under all the circumstances, in cents, before excluding anything (P01). -/
  justDamagesCents : Nat := 0
  /-- Part of those damages that is recoverable under Section 377.34, in cents (P01). -/
  damagesUnder37734Cents : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum damages in cents that may be awarded: just damages minus the part recoverable under Section 377.34, not below zero (P01). Does NOT cover how the court divides the award among the persons entitled (P02). -/
-- P01: "damages may be awarded that, under all the circumstances of the case, may be just, but may not include damages recoverable under Section 377.34."
-- Nat subtraction stops at zero.
def maxAwardCents (c : Case) : Nat :=
  c.justDamagesCents - c.damagesUnder37734Cents

#guard maxAwardCents {} == 0
#guard maxAwardCents { justDamagesCents := 100000 } == 100000
#guard maxAwardCents { justDamagesCents := 100000, damagesUnder37734Cents := 30000 } == 70000
#guard maxAwardCents { justDamagesCents := 100000, damagesUnder37734Cents := 99999 } == 1
#guard maxAwardCents { justDamagesCents := 100000, damagesUnder37734Cents := 100000 } == 0
#guard maxAwardCents { justDamagesCents := 100000, damagesUnder37734Cents := 100001 } == 0
#guard maxAwardCents { justDamagesCents := 0, damagesUnder37734Cents := 5 } == 0
#guard maxAwardCents { justDamagesCents := 1, damagesUnder37734Cents := 0 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- $1000 just, $300 under 377.34 (P01): 100000 - 30000
#guard (maxAwardCents {justDamagesCents := 100000, damagesUnder37734Cents := 30000} == 70000)

-- excluded equals just (P01): all excluded
#guard (maxAwardCents {justDamagesCents := 50000, damagesUnder37734Cents := 50000} == 0)

-- excluded one cent under just (P01): 50000 - 49999
#guard (maxAwardCents {justDamagesCents := 50000, damagesUnder37734Cents := 49999} == 1)

-- excluded one cent over just (P01): not below zero
#guard (maxAwardCents {justDamagesCents := 50000, damagesUnder37734Cents := 50001} == 0)

-- nothing under 377.34 (P01): nothing excluded
#guard (maxAwardCents {justDamagesCents := 50000} == 50000)

-- all zero (P01): no damages
#guard (maxAwardCents {} == 0)

-- no just damages but 377.34 amount (P01): not below zero
#guard (maxAwardCents {damagesUnder37734Cents := 100} == 0)

-- one cent just (P01): 1 - 0
#guard (maxAwardCents {justDamagesCents := 1} == 1)

-- 123456 minus 23456 (P01): 123456 - 23456 = 100000
#guard (maxAwardCents {justDamagesCents := 123456, damagesUnder37734Cents := 23456} == 100000)

-- 999999 minus 1 (P01): subtraction
#guard (maxAwardCents {justDamagesCents := 999999, damagesUnder37734Cents := 1} == 999998)

-- 2500000 minus 2499999 (P01): subtraction
#guard (maxAwardCents {justDamagesCents := 2500000, damagesUnder37734Cents := 2499999} == 1)

-- 7 minus 3 (P01): subtraction
#guard (maxAwardCents {justDamagesCents := 7, damagesUnder37734Cents := 3} == 4)

-- large excluded, far over (P01): not below zero
#guard (maxAwardCents {justDamagesCents := 1000, damagesUnder37734Cents := 1000000} == 0)

end CaliforniaLaw.CCP.S377_61
