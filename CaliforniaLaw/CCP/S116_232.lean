/-!
# Code of Civil Procedure § 116.232

Status: **passed**

## The law

Stats. 2013, Ch. 31, Sec. 1 (SB 75, 2013-14 session). In force from 2013-06-27.

**P01** A fee of fifteen dollars ($15) shall be charged and collected from the plaintiff for each defendant to whom the court clerk mails a copy of the claim under Section 116.340.

**P02** This fee shall be distributed to the court in which it was collected.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (the fee goes to the collecting court) is not modeled. It does not affect the amount.
-/

namespace CaliforniaLaw.CCP.S116_232

/-- One small claims filing. -/
structure Case where
  /-- Number of defendants to whom the court clerk mails a copy of the claim under Section 116.340 (P01). Defendants not mailed a copy do not count. -/
  defendantsMailed : Nat := 0
  deriving DecidableEq, Repr

/-- Total fee, in cents, charged and collected from the plaintiff: $15 per defendant mailed a copy (P01). Does not cover any other court fees. -/
/- "A fee of fifteen dollars ($15) shall be charged and collected from the plaintiff for each
   defendant to whom the court clerk mails a copy of the claim under Section 116.340." -/
def feeCents (c : Case) : Nat := 1500 * c.defendantsMailed

-- Tests
#guard feeCents ({ defendantsMailed := 0 } : Case) == 0
#guard feeCents ({ defendantsMailed := 1 } : Case) == 1500
#guard feeCents ({ defendantsMailed := 2 } : Case) == 3000
#guard feeCents ({ defendantsMailed := 3 } : Case) == 4500
#guard feeCents ({ defendantsMailed := 10 } : Case) == 15000
#guard feeCents ({} : Case) == 0
#guard feeCents ({ defendantsMailed := 100 } : Case) == 150000
#guard feeCents ({ defendantsMailed := 7 } : Case) == 10500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no defendants mailed (P01): fee is per defendant mailed
#guard (feeCents {defendantsMailed := 0} == 0)

-- one defendant (P01): $15
#guard (feeCents {defendantsMailed := 1} == 1500)

-- two defendants (P01): 2 x $15
#guard (feeCents {defendantsMailed := 2} == 3000)

-- three defendants (P01): 3 x $15
#guard (feeCents {defendantsMailed := 3} == 4500)

-- four defendants (P01): 4 x $15
#guard (feeCents {defendantsMailed := 4} == 6000)

-- five defendants (P01): 5 x $15
#guard (feeCents {defendantsMailed := 5} == 7500)

-- seven defendants (P01): 7 x $15
#guard (feeCents {defendantsMailed := 7} == 10500)

-- ten defendants (P01): 10 x $15
#guard (feeCents {defendantsMailed := 10} == 15000)

-- twenty defendants (P01): 20 x $15
#guard (feeCents {defendantsMailed := 20} == 30000)

-- twenty-five defendants (P01): 25 x $15
#guard (feeCents {defendantsMailed := 25} == 37500)

-- fifty defendants (P01): 50 x $15
#guard (feeCents {defendantsMailed := 50} == 75000)

-- hundred defendants (P01): 100 x $15
#guard (feeCents {defendantsMailed := 100} == 150000)

-- default case (P01): no defendants mailed
#guard (feeCents {} == 0)

end CaliforniaLaw.CCP.S116_232
