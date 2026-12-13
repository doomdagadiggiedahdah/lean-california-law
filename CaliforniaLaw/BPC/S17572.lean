/-!
# Business and Professions Code § 17572

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 53. In force from 1984-01-01.

**P01** Any person who violates this article is guilty of a misdemeanor punishable by imprisonment in the county jail not to exceed six months, or a fine of not to exceed one thousand dollars ($1,000), or by both, for each violation.
-/

/-!
## Choices made where the text is open

- The text says jail "or" fine "or both". I give the maximum of each separately; whether both can be imposed together is allowed by "or by both".
- Whether several violations can run consecutively or be added up is left to the court; I simply multiply by the number of violations.
-/

/-!
## Points a checker marked as unclear or missing

- the model only gives maximums; P01's choice of jail, fine, or both, and the absence of any minimum, are not represented. No limit is contradicted.
-/

namespace CaliforniaLaw.BPC.S17572

/-- Facts about one person's violations of the article. -/
structure Case where
  /-- Number of separate violations of this article by the person (P01: penalty applies for each violation). -/
  violations : Nat := 0
  deriving DecidableEq, Repr

-- P01: "guilty of a misdemeanor punishable by imprisonment in the county jail not to exceed six
-- months, or a fine of not to exceed one thousand dollars ($1,000), or by both, for each violation."
/-- Maximum county jail term in months for the person's violations combined, counting six months for each violation (P01). Does NOT cover whether a court would impose it or whether terms run consecutively. -/
def maxJailMonths (c : Case) : Nat := 6 * c.violations

-- P01: same text; $1,000 = 100000 cents per violation.
/-- Maximum fine in cents for the person's violations combined, counting $1,000 (100000 cents) for each violation (P01). Does NOT cover penalty assessments or fees. -/
def maxFineCents (c : Case) : Nat := 100000 * c.violations

#guard maxJailMonths { violations := 0 } == 0
#guard maxJailMonths { violations := 1 } == 6
#guard maxJailMonths { violations := 2 } == 12
#guard maxJailMonths { violations := 3 } == 18
#guard maxFineCents { violations := 0 } == 0
#guard maxFineCents { violations := 1 } == 100000
#guard maxFineCents { violations := 2 } == 200000
#guard maxFineCents { violations := 10 } == 1000000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- zero violations jail (P01): no violation
#guard (maxJailMonths {violations := 0} == 0)

-- one violation jail (P01): six months per violation
#guard (maxJailMonths {violations := 1} == 6)

-- two violations jail (P01): 2 x 6
#guard (maxJailMonths {violations := 2} == 12)

-- three violations jail (P01): 3 x 6
#guard (maxJailMonths {violations := 3} == 18)

-- ten violations jail (P01): 10 x 6
#guard (maxJailMonths {violations := 10} == 60)

-- zero violations fine (P01): no violation
#guard (maxFineCents {violations := 0} == 0)

-- one violation fine (P01): $1,000 per violation
#guard (maxFineCents {violations := 1} == 100000)

-- two violations fine (P01): 2 x $1,000
#guard (maxFineCents {violations := 2} == 200000)

-- three violations fine (P01): 3 x $1,000
#guard (maxFineCents {violations := 3} == 300000)

-- ten violations fine (P01): 10 x $1,000
#guard (maxFineCents {violations := 10} == 1000000)

-- jail and fine together (P01): or both, for each violation
#guard (maxJailMonths {violations := 4} == 24 && maxFineCents {violations := 4} == 400000)

-- seven violations fine (P01): 7 x $1,000
#guard (maxFineCents {violations := 7} == 700000)

end CaliforniaLaw.BPC.S17572
