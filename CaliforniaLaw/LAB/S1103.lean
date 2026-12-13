/-!
# Labor Code § 1103

Status: **passed**

## The law

Stats. 2013, Ch. 732, Sec. 7 (AB 263, 2013-14 session). In force from 2014-01-01.

**P01** An employer or any other person or entity that violates this chapter is guilty of a misdemeanor punishable, in the case of an individual, by imprisonment in the county jail not to exceed one year or a fine not to exceed one thousand dollars ($1,000) or both that fine and imprisonment, or, in the case of a corporation, by a fine not to exceed five thousand dollars ($5,000).
-/

/-!
## Choices made where the text is open

- P01: "one year" in county jail is counted as 365 days (as in the header). A leap year could be 366.
- P01: the text gives the individual penalty as jail or fine or both, and a corporation only a fine. A corporation is given 0 jail days.
- P01: "to not exceed" figures are maximums, so exactly $1,000 or $5,000 is allowed.
-/

/-!
## Points a checker marked as unclear or missing

- 'not to exceed one year' is encoded as 365 days. A leap year would allow 366; counting a year as 365 days is a fair simplification.
- maxJailDays returns 0 for a corporation. P01 provides only a fine for corporations, so this is correct.
- P01 covers 'an employer or any other person or entity', but Violator has only individual and corporation. Entities such as partnerships or LLCs can't be expressed; the section gives them no stated penalty.
- the model has no field for whether a violation of the chapter occurred; it assumes one did.
-/

namespace CaliforniaLaw.LAB.S1103

/-- Kind of violator (P01). -/
inductive Violator where
  /-- An individual person. -/
  | individual
  /-- A corporation. -/
  | corporation
  deriving DecidableEq, Repr

/-- A person who violated the chapter (LAB 1103). -/
structure Case where
  /-- P01: whether the violator is an individual or a corporation. -/
  violator : Violator := Violator.individual
  deriving DecidableEq, Repr

/-- Maximum fine in cents for the misdemeanor (P01): $1,000 individual, $5,000 corporation. Does not cover imprisonment. -/
-- "in the case of an individual, by imprisonment in the county jail not to exceed one year or a
-- fine not to exceed one thousand dollars ($1,000) or both that fine and imprisonment, or, in the
-- case of a corporation, by a fine not to exceed five thousand dollars ($5,000)."
def maxFineCents (c : Case) : Nat :=
  match c.violator with
  | Violator.individual => 100000
  | Violator.corporation => 500000

/-- Maximum county jail time in days (one year counted as 365 days); 0 for a corporation, which cannot be jailed under P01. -/
def maxJailDays (c : Case) : Nat :=
  match c.violator with
  | Violator.individual => 365
  | Violator.corporation => 0

-- Tests
#guard maxFineCents { violator := Violator.individual } == 100000
#guard maxFineCents { violator := Violator.corporation } == 500000
#guard maxFineCents {} == 100000
#guard maxJailDays { violator := Violator.individual } == 365
#guard maxJailDays { violator := Violator.corporation } == 0
#guard maxJailDays {} == 365
#guard decide (maxFineCents { violator := Violator.corporation } > maxFineCents { violator := Violator.individual })
#guard maxFineCents { violator := Violator.individual } != 99999

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- individual fine (P01): $1,000 = 100000 cents
#guard (maxFineCents {violator := .individual} == 100000)

-- individual fine default (P01): default violator is individual
#guard (maxFineCents {} == 100000)

-- individual fine not one over (P01): not to exceed $1,000
#guard (maxFineCents {violator := .individual} != 100001)

-- individual fine not one under (P01): cap is exactly $1,000
#guard (maxFineCents {violator := .individual} != 99999)

-- corporation fine (P01): $5,000 = 500000 cents
#guard (maxFineCents {violator := .corporation} == 500000)

-- corporation fine not one over (P01): not to exceed $5,000
#guard (maxFineCents {violator := .corporation} != 500001)

-- corporation fine not one under (P01): cap is exactly $5,000
#guard (maxFineCents {violator := .corporation} != 499999)

-- corporation fine is five times individual (P01): 5000 vs 1000
#guard (maxFineCents {violator := .corporation} == 5 * maxFineCents {violator := .individual})

-- individual jail (P01): not to exceed one year
#guard (maxJailDays {violator := .individual} == 365)

-- individual jail not one over (P01): one year counted as 365 days
#guard (maxJailDays {violator := .individual} != 366)

-- individual jail not one under (P01): one year counted as 365 days
#guard (maxJailDays {violator := .individual} != 364)

-- corporation jail (P01): corporation punishable by fine only
#guard (maxJailDays {violator := .corporation} == 0)

end CaliforniaLaw.LAB.S1103
