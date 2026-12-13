/-!
# Business and Professions Code § 17581

Status: **passed**

## The law

Stats. 1990, Ch. 1413, Sec. 2 (AB 3994, 1989-90 session). In force from 1991-01-01.

**P01** Any violation of this article is a misdemeanor punishable by imprisonment in the county jail not to exceed six months, or by a fine not to exceed two thousand five hundred dollars ($2,500), or by both.
-/

namespace CaliforniaLaw.BPC.S17581

/-- Facts for the penalty. -/
structure Case where
  /-- The person committed a violation of this article (the article's content is outside this section; one yes/no field) (P01). -/
  violatedArticle : Bool := false
  deriving DecidableEq, Repr

/-- Maximum county jail term in months for the violation (P01); 0 if no violation. Does NOT cover the minimum, or whether a jail term is actually imposed. -/
-- "Any violation of this article is a misdemeanor punishable by imprisonment in the county jail
-- not to exceed six months, or by a fine not to exceed two thousand five hundred dollars
-- ($2,500), or by both."
def maxJailMonths (c : Case) : Nat :=
  if c.violatedArticle then 6 else 0

/-- Maximum fine in cents for the violation (P01); 0 if no violation. Does NOT cover assessments or surcharges. The jail term and fine may be imposed together. -/
-- "... or by a fine not to exceed two thousand five hundred dollars ($2,500), or by both."
-- $2,500 = 250000 cents.
def maxFineCents (c : Case) : Nat :=
  if c.violatedArticle then 250000 else 0

-- Tests
#guard maxJailMonths { violatedArticle := true } == 6
#guard maxJailMonths { violatedArticle := true } != 5
#guard maxJailMonths { violatedArticle := true } != 7
#guard maxJailMonths {} == 0
#guard maxFineCents { violatedArticle := true } == 250000
#guard maxFineCents { violatedArticle := true } != 2500
#guard maxFineCents { violatedArticle := true } != 250001
#guard maxFineCents {} == 0
#guard maxJailMonths { violatedArticle := true } * 1 == 6 && maxFineCents { violatedArticle := true } == 250000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation jail max 6 (P01): not to exceed six months
#guard (maxJailMonths {violatedArticle := true} == 6)

-- violation jail not 7 (P01): one over limit
#guard (maxJailMonths {violatedArticle := true} != 7)

-- violation jail not 5 (P01): one under limit
#guard (maxJailMonths {violatedArticle := true} != 5)

-- no violation jail 0 (P01): no violation
#guard (maxJailMonths {violatedArticle := false} == 0)

-- default case jail 0 (P01): default is no violation
#guard (maxJailMonths {} == 0)

-- violation fine 250000 cents (P01): $2,500
#guard (maxFineCents {violatedArticle := true} == 250000)

-- violation fine not 250001 (P01): one cent over
#guard (maxFineCents {violatedArticle := true} != 250001)

-- violation fine not 249999 (P01): one cent under
#guard (maxFineCents {violatedArticle := true} != 249999)

-- fine not in dollars (P01): result is cents
#guard (maxFineCents {violatedArticle := true} != 2500)

-- no violation fine 0 (P01): no violation
#guard (maxFineCents {violatedArticle := false} == 0)

-- both penalties together (P01): or by both
#guard (maxJailMonths {violatedArticle := true} == 6 && maxFineCents {violatedArticle := true} == 250000)

-- no violation, both zero (P01): no violation
#guard (maxJailMonths {violatedArticle := false} + maxFineCents {violatedArticle := false} == 0)

end CaliforniaLaw.BPC.S17581
