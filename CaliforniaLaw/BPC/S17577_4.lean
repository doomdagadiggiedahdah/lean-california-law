/-!
# Business and Professions Code § 17577.4

Status: **passed**

## The law

Stats. 1986, Ch. 1278, Sec. 1. In force from between 1986-01-01 and 1988-01-01 (exact day not in files).

**P01** Any violation of this article is a misdemeanor punishable by imprisonment in the county jail not exceeding six months, or by a fine not exceeding two thousand five hundred dollars ($2,500), or by both.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - the code gives only the caps (6 months, $2,500). It does not model the choice of jail, fine, or both, or the fact that the offense is a misdemeanor. The caps are correct and inclusive.
-/

namespace CaliforniaLaw.BPC.S17577_4

/-- Facts about an alleged violation. -/
structure Case where
  /-- P01: the person violated this article (is convicted of a violation). -/
  violatedArticle : Bool := false
  deriving DecidableEq, Repr

/-- Maximum county jail term in months (6) for a violation; 0 if no violation. -/
/- P01: "Any violation of this article is a misdemeanor punishable by imprisonment in the county jail not exceeding six months" -/
def maxJailMonths (c : Case) : Nat :=
  if c.violatedArticle then 6 else 0

/-- Maximum fine in cents (250000) for a violation; 0 if no violation. Jail and fine may be imposed together. -/
/- P01: "or by a fine not exceeding two thousand five hundred dollars ($2,500), or by both." -/
def maxFineCents (c : Case) : Nat :=
  if c.violatedArticle then 250000 else 0

#guard maxJailMonths { violatedArticle := true } == 6
#guard maxJailMonths { violatedArticle := false } == 0
#guard maxJailMonths {} == 0
#guard maxFineCents { violatedArticle := true } == 250000
#guard maxFineCents { violatedArticle := false } == 0
#guard maxFineCents {} == 0
#guard maxJailMonths { violatedArticle := true } != 7
#guard maxFineCents { violatedArticle := true } != 250001

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation jail max (P01): not exceeding six months
#guard (maxJailMonths {violatedArticle := true} == 6)

-- no violation jail (P01): no violation
#guard (maxJailMonths {violatedArticle := false} == 0)

-- default jail (P01): default no violation
#guard (maxJailMonths {} == 0)

-- violation fine max (P01): $2,500
#guard (maxFineCents {violatedArticle := true} == 250000)

-- no violation fine (P01): no violation
#guard (maxFineCents {violatedArticle := false} == 0)

-- default fine (P01): default no violation
#guard (maxFineCents {} == 0)

-- fine not one cent over (P01): cap $2,500
#guard (decide (maxFineCents {violatedArticle := true} < 250001))

-- fine not one cent under (P01): cap is exactly $2,500
#guard (decide (maxFineCents {violatedArticle := true} > 249999))

-- jail not over six (P01): not exceeding six months
#guard (decide (maxJailMonths {violatedArticle := true} < 7))

-- jail not under six (P01): max is six months
#guard (decide (maxJailMonths {violatedArticle := true} > 5))

-- both together (P01): or by both
#guard (maxJailMonths {violatedArticle := true} == 6 && maxFineCents {violatedArticle := true} == 250000)

-- not $5,000 fine (P01): cap is $2,500
#guard (decide (maxFineCents {violatedArticle := true} ≠ 500000))

end CaliforniaLaw.BPC.S17577_4
