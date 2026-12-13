/-!
# Labor Code § 354

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 190. In force from 1984-01-01.

**P01** Any employer who violates any provision of this article is guilty of a misdemeanor, punishable by a fine not exceeding one thousand dollars ($1,000) or by imprisonment for not exceeding 60 days, or both.
-/

/-!
## Choices made where the text is open

- "Or both" is read as allowing the fine and the jail term together, so both maxima are reported independently.
-/

namespace CaliforniaLaw.LAB.S354

/-- Facts about one person's possible violation of the article containing LAB 354. -/
structure Case where
  /-- True if the person is an employer (P01). -/
  isEmployer : Bool := false
  /-- True if the person violated any provision of this article (P01). -/
  violatedArticleProvision : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the misdemeanor applies when an employer violates a provision of the article. -/
def misdemeanorApplies (c : Case) : Bool := c.isEmployer && c.violatedArticleProvision

/-- Maximum fine in cents for the misdemeanor; 0 if no misdemeanor applies. It does NOT say what fine a court actually imposes. -/
-- "guilty of a misdemeanor, punishable by a fine not exceeding one thousand dollars ($1,000)"
def maxFineCents (c : Case) : Nat := if misdemeanorApplies c then 100000 else 0

/-- Maximum imprisonment in days for the misdemeanor; 0 if no misdemeanor applies. It does NOT say what term a court actually imposes. -/
-- "or by imprisonment for not exceeding 60 days, or both."
def maxJailDays (c : Case) : Nat := if misdemeanorApplies c then 60 else 0

#guard maxFineCents { isEmployer := true, violatedArticleProvision := true } == 100000
#guard maxJailDays { isEmployer := true, violatedArticleProvision := true } == 60
#guard maxFineCents { isEmployer := true, violatedArticleProvision := false } == 0
#guard maxJailDays { isEmployer := true, violatedArticleProvision := false } == 0
#guard maxFineCents { isEmployer := false, violatedArticleProvision := true } == 0
#guard maxJailDays { isEmployer := false, violatedArticleProvision := true } == 0
#guard maxFineCents {} == 0
#guard maxJailDays {} == 0
#guard misdemeanorApplies { isEmployer := true, violatedArticleProvision := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employer violates: fine (P01): fine not exceeding $1,000
#guard (maxFineCents {isEmployer := true, violatedArticleProvision := true} == 100000)

-- employer violates: jail (P01): imprisonment not exceeding 60 days
#guard (maxJailDays {isEmployer := true, violatedArticleProvision := true} == 60)

-- employer no violation: fine (P01): no violation, no misdemeanor
#guard (maxFineCents {isEmployer := true, violatedArticleProvision := false} == 0)

-- employer no violation: jail (P01): no violation, no misdemeanor
#guard (maxJailDays {isEmployer := true, violatedArticleProvision := false} == 0)

-- non-employer violation: fine (P01): section covers employers only
#guard (maxFineCents {isEmployer := false, violatedArticleProvision := true} == 0)

-- non-employer violation: jail (P01): section covers employers only
#guard (maxJailDays {isEmployer := false, violatedArticleProvision := true} == 0)

-- neither: fine (P01): no employer, no violation
#guard (maxFineCents {} == 0)

-- neither: jail (P01): no employer, no violation
#guard (maxJailDays {} == 0)

-- fine and jail together (P01): or both
#guard (maxFineCents {isEmployer := true, violatedArticleProvision := true} == 100000 && maxJailDays {isEmployer := true, violatedArticleProvision := true} == 60)

-- fine not over $1,000 (P01): maximum is exactly $1,000
#guard (maxFineCents {isEmployer := true, violatedArticleProvision := true} != 100001 && maxFineCents {isEmployer := true, violatedArticleProvision := true} != 99999)

-- jail not 61 or 59 (P01): maximum is exactly 60 days
#guard (maxJailDays {isEmployer := true, violatedArticleProvision := true} != 61 && maxJailDays {isEmployer := true, violatedArticleProvision := true} != 59)

-- fine in cents not dollars (P01): $1,000 is 100000 cents
#guard (maxFineCents {isEmployer := true, violatedArticleProvision := true} != 1000)

end CaliforniaLaw.LAB.S354
