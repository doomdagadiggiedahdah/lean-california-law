/-!
# Labor Code § 408

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 191. In force from 1984-01-01.

**P01** Any person or agent or officer thereof, who violates any provision of this article, except the provisions of Section 405, is guilty of a misdemeanor, punishable by a fine of not less than fifty dollars ($50) and not exceeding one thousand dollars ($1,000), or imprisonment for not exceeding six months, or both.
-/

/-!
## Choices made where the text is open

- "or imprisonment ... or both": read as fine, imprisonment, or both. Both may be imposed. The functions give only the limits.
- Section 405 violations get 0 for all limits, because this section does not cover them. Other law may punish them.
- When a person violates both Section 405 and another provision of the article, the section doesn't say how to handle it. The single `violatedSection405` flag can't represent this, so no answer covers it.
-/

/-!
## Points a checker marked as unclear or missing

- a person who violated both Section 405 and another provision of the article cannot be represented. violatedSection405 = true reads as 'the violated provision is 405' and turns off the misdemeanor, though the violation of the other provision should still be a misdemeanor.
-/

namespace CaliforniaLaw.LAB.S408

/-- Facts about a violation of the article (LAB 408). -/
structure Case where
  /-- P01: the person (or agent or officer) violated a provision of this article. -/
  violatedArticle : Bool := false
  /-- P01: the violated provision is Section 405 (excepted). -/
  violatedSection405 : Bool := false
  deriving DecidableEq, Repr

/-- True if the violation is a misdemeanor under P01. -/
/- P01: "Any person or agent or officer thereof, who violates any provision of this article, except the
   provisions of Section 405, is guilty of a misdemeanor". -/
def isMisdemeanor (c : Case) : Bool :=
  c.violatedArticle && !c.violatedSection405

/-- Minimum fine in cents (P01: $50 = 5000); 0 if not covered. -/
/- P01: "a fine of not less than fifty dollars ($50)" -/
def minFineCents (c : Case) : Nat :=
  if isMisdemeanor c then 5000 else 0

/-- Maximum fine in cents (P01: $1,000 = 100000); 0 if not covered. -/
/- P01: "not exceeding one thousand dollars ($1,000)" -/
def maxFineCents (c : Case) : Nat :=
  if isMisdemeanor c then 100000 else 0

/-- Maximum imprisonment in months (P01: 6); 0 if not covered. Fine and imprisonment may be combined. -/
/- P01: "or imprisonment for not exceeding six months, or both." -/
def maxImprisonmentMonths (c : Case) : Nat :=
  if isMisdemeanor c then 6 else 0

#guard isMisdemeanor {} == false
#guard isMisdemeanor { violatedArticle := true } == true
#guard isMisdemeanor { violatedArticle := true, violatedSection405 := true } == false
#guard isMisdemeanor { violatedSection405 := true } == false
#guard minFineCents { violatedArticle := true } == 5000
#guard maxFineCents { violatedArticle := true } == 100000
#guard maxImprisonmentMonths { violatedArticle := true } == 6
#guard minFineCents { violatedArticle := true, violatedSection405 := true } == 0
#guard maxFineCents {} == 0
#guard maxImprisonmentMonths { violatedArticle := true, violatedSection405 := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation not 405 is misdemeanor (P01): violates a provision of this article, not Section 405: guilty of a misdemeanor
#guard (isMisdemeanor {violatedArticle := true, violatedSection405 := false} == true)

-- violation not 405 min fine $50 (P01): fine of not less than fifty dollars = 5000 cents
#guard (minFineCents {violatedArticle := true, violatedSection405 := false} == 5000)

-- violation not 405 max fine $1000 (P01): not exceeding one thousand dollars = 100000 cents
#guard (maxFineCents {violatedArticle := true, violatedSection405 := false} == 100000)

-- violation not 405 max jail 6 months (P01): imprisonment for not exceeding six months
#guard (maxImprisonmentMonths {violatedArticle := true, violatedSection405 := false} == 6)

-- fine and jail both available (P01): or both: fine and imprisonment may be combined
#guard (maxFineCents {violatedArticle := true} > 0 && maxImprisonmentMonths {violatedArticle := true} > 0)

-- min fine below max fine (P01): $50 is less than $1,000
#guard (decide (minFineCents {violatedArticle := true} < maxFineCents {violatedArticle := true}))

-- Section 405 violation excepted (P01): except the provisions of Section 405
#guard (isMisdemeanor {violatedArticle := true, violatedSection405 := true} == false)

-- Section 405 violation no min fine (P01): excepted, so not covered: 0
#guard (minFineCents {violatedArticle := true, violatedSection405 := true} == 0)

-- Section 405 violation no max fine (P01): excepted, so not covered: 0
#guard (maxFineCents {violatedArticle := true, violatedSection405 := true} == 0)

-- Section 405 violation no jail (P01): excepted, so not covered: 0
#guard (maxImprisonmentMonths {violatedArticle := true, violatedSection405 := true} == 0)

-- no violation not misdemeanor (P01): penalty applies only to one who violates a provision of the article
#guard (isMisdemeanor {} == false)

-- no violation no min fine (P01): not covered: 0
#guard (minFineCents {} == 0)

-- no violation no max fine (P01): not covered: 0
#guard (maxFineCents {} == 0)

-- no violation no jail (P01): not covered: 0
#guard (maxImprisonmentMonths {} == 0)

-- 405 flag only not misdemeanor (P01): either no article violation or a Section 405 violation, which is excepted; not a misdemeanor either way
#guard (isMisdemeanor {violatedArticle := false, violatedSection405 := true} == false)

-- 405 flag only no max fine (P01): not covered either way
#guard (maxFineCents {violatedArticle := false, violatedSection405 := true} == 0)

-- 405 flag only no jail (P01): not covered either way
#guard (maxImprisonmentMonths {violatedArticle := false, violatedSection405 := true} == 0)

end CaliforniaLaw.LAB.S408
