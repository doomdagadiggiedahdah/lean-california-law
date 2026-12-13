/-!
# Labor Code § 853

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 196. In force from 1984-01-01.

**P01** Any person who violates any provision of this chapter is guilty of a misdemeanor punishable by a fine of not less than forty dollars ($40) nor more than one hundred dollars ($100) or by imprisonment for not exceeding 60 days, or both.
-/

/-!
## Choices made where the text is open

- The $40 minimum applies only if a fine is imposed; the text allows imprisonment alone ("or both"). The functions give the fine range and jail limit separately and do not say which penalty a court picks.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the court imposes a fine, jail or both is not modelled. minFineCents is a floor only when a fine is imposed, because jail alone is an allowed sentence.
-/

namespace CaliforniaLaw.LAB.S853

/-- Facts for the penalty under Labor Code 853. -/
structure Case where
  /-- True if the person violated any provision of this chapter (P01). -/
  violatedChapter : Bool := false
  deriving DecidableEq, Repr

/-- Minimum fine in cents ($40 = 4000) for a misdemeanor violation; 0 if no violation (P01). Does not cover whether the court imposes a fine or imprisonment instead. -/
/- "guilty of a misdemeanor punishable by a fine of not less than forty dollars ($40) ..." -/
def minFineCents (c : Case) : Nat :=
  if c.violatedChapter then 4000 else 0

/-- Maximum fine in cents ($100 = 10000); 0 if no violation (P01). -/
/- "... nor more than one hundred dollars ($100) ..." -/
def maxFineCents (c : Case) : Nat :=
  if c.violatedChapter then 10000 else 0

/-- Maximum imprisonment in days (60); 0 if no violation (P01). -/
/- "... or by imprisonment for not exceeding 60 days, or both." -/
def maxJailDays (c : Case) : Nat :=
  if c.violatedChapter then 60 else 0

#guard minFineCents { violatedChapter := true } == 4000
#guard minFineCents { violatedChapter := false } == 0
#guard maxFineCents { violatedChapter := true } == 10000
#guard maxFineCents { violatedChapter := false } == 0
#guard maxJailDays { violatedChapter := true } == 60
#guard maxJailDays { violatedChapter := false } == 0
#guard minFineCents {} == 0
#guard maxFineCents { violatedChapter := true } > minFineCents { violatedChapter := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation min fine (P01): not less than $40
#guard (minFineCents {violatedChapter := true} == 4000)

-- violation max fine (P01): nor more than $100
#guard (maxFineCents {violatedChapter := true} == 10000)

-- violation max jail (P01): not exceeding 60 days
#guard (maxJailDays {violatedChapter := true} == 60)

-- no violation min fine (P01): no violation
#guard (minFineCents {violatedChapter := false} == 0)

-- no violation max fine (P01): no violation
#guard (maxFineCents {violatedChapter := false} == 0)

-- no violation jail (P01): no violation
#guard (maxJailDays {violatedChapter := false} == 0)

-- min below max (P01): 40 < 100
#guard (decide (minFineCents {violatedChapter := true} < maxFineCents {violatedChapter := true}))

-- default case (P01): default is no violation
#guard (maxJailDays {} == 0)

-- jail not 61 (P01): limit is exactly 60
#guard (maxJailDays {violatedChapter := true} != 61)

-- min fine not 3999 (P01): exactly $40.00
#guard (minFineCents {violatedChapter := true} != 3999)

-- max fine not 10001 (P01): exactly $100.00
#guard (maxFineCents {violatedChapter := true} != 10001)

-- default min fine (P01): default is no violation
#guard (minFineCents {} == 0)

end CaliforniaLaw.LAB.S853
