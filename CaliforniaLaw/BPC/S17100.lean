/-!
# Business and Professions Code § 17100

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** Any person, whether as principal, agent, officer or director, for himself, or for another person, or for any firm or corporation, or any corporation, who or which violates this chapter is guilty of a misdemeanor for each single violation and upon conviction thereof, shall be punished by a fine of not less than one hundred dollars ($100) nor more than one thousand dollars ($1,000) or by imprisonment not exceeding six months or by both such fine and imprisonment, in the discretion of the court.
-/

/-!
## Choices made where the text is open

- "for each single violation" is read as limits applying per violation and adding up across violations; the text could also be read as one cap per prosecution.
- Whether the court may impose consecutive terms for several violations is taken as yes (summed).
- Who counts as liable (principal, agent, officer, director, corporation) is not modelled; the header only counts convictions.
-/

/-!
## Points a checker marked as unclear or missing

- The field counts convicted violations. Summing the limits across violations assumes each conviction is punished separately; the text supports this ('for each single violation').
- The model only gives bounds. It cannot check whether a particular sentence is one of the allowed choices (fine only, imprisonment only, or both), and it does not reject a sentence with neither (P01).
-/

namespace CaliforniaLaw.BPC.S17100

/-- Facts about one person's conduct under the chapter (P01). -/
structure Case where
  /-- Number of separate, single violations of the chapter the person was convicted of; each is a separate misdemeanor (P01). 0 means no conviction. -/
  convictedViolations : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum total fine in cents the court may impose across all convicted violations (P01: $1,000 each, i.e. 100000 cents each). Does not cover imprisonment, and the minimum fine is not part of this answer. -/
-- "is guilty of a misdemeanor for each single violation and upon conviction thereof, shall be
-- punished by a fine of not less than one hundred dollars ($100) nor more than one thousand
-- dollars ($1,000) or by imprisonment not exceeding six months or by both"
def maxFineCents (c : Case) : Nat := c.convictedViolations * 100000

/-- Minimum fine in cents per convicted violation that applies if a fine is imposed, summed across violations (P01: $100 each, 10000 cents). Does not cover imprisonment; the court may instead impose imprisonment only or both, as it sees fit. -/
-- "a fine of not less than one hundred dollars ($100)" for each single violation.
def minFineCents (c : Case) : Nat := c.convictedViolations * 10000

/-- Maximum imprisonment in months that may be imposed for each convicted violation (P01: six months), summed across violations. Does not cover fines. -/
-- "or by imprisonment not exceeding six months" for each single violation.
def maxImprisonmentMonths (c : Case) : Nat := c.convictedViolations * 6

#guard maxFineCents {} == 0
#guard maxFineCents { convictedViolations := 1 } == 100000
#guard maxFineCents { convictedViolations := 3 } == 300000
#guard minFineCents {} == 0
#guard minFineCents { convictedViolations := 1 } == 10000
#guard minFineCents { convictedViolations := 2 } == 20000
#guard maxImprisonmentMonths {} == 0
#guard maxImprisonmentMonths { convictedViolations := 1 } == 6
#guard maxImprisonmentMonths { convictedViolations := 4 } == 24

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no conviction max fine (P01): punishment only upon conviction; zero violations gives zero
#guard (maxFineCents {convictedViolations := 0} == 0)

-- no conviction min fine (P01): no conviction, nothing summed
#guard (minFineCents {convictedViolations := 0} == 0)

-- no conviction imprisonment (P01): no conviction, nothing summed
#guard (maxImprisonmentMonths {convictedViolations := 0} == 0)

-- one violation max fine (P01): not more than $1,000
#guard (maxFineCents {convictedViolations := 1} == 100000)

-- one violation min fine (P01): not less than $100
#guard (minFineCents {convictedViolations := 1} == 10000)

-- one violation imprisonment (P01): not exceeding six months
#guard (maxImprisonmentMonths {convictedViolations := 1} == 6)

-- two violations max fine (P01): misdemeanor for each single violation: 2 x $1,000
#guard (maxFineCents {convictedViolations := 2} == 200000)

-- two violations min fine (P01): 2 x $100
#guard (minFineCents {convictedViolations := 2} == 20000)

-- two violations imprisonment (P01): 2 x 6 months
#guard (maxImprisonmentMonths {convictedViolations := 2} == 12)

-- three violations max fine (P01): 3 x $1,000
#guard (maxFineCents {convictedViolations := 3} == 300000)

-- three violations min fine (P01): 3 x $100
#guard (minFineCents {convictedViolations := 3} == 30000)

-- three violations imprisonment (P01): 3 x 6 months
#guard (maxImprisonmentMonths {convictedViolations := 3} == 18)

-- ten violations max fine (P01): 10 x $1,000 = $10,000
#guard (maxFineCents {convictedViolations := 10} == 1000000)

-- ten violations min fine (P01): 10 x $100 = $1,000
#guard (minFineCents {convictedViolations := 10} == 100000)

-- ten violations imprisonment (P01): 10 x 6 months
#guard (maxImprisonmentMonths {convictedViolations := 10} == 60)

end CaliforniaLaw.BPC.S17100
