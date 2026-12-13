/-!
# Business and Professions Code § 17200

Status: **passed**

## The law

Stats. 1992, Ch. 430, Sec. 2 (SB 1586, 1991-92 session). In force from 1993-01-01.

**P01** As used in this chapter, unfair competition shall mean and include any unlawful, unfair or fraudulent business act or practice and unfair, deceptive, untrue or misleading advertising and any act prohibited by Chapter 1 (commencing with Section 17500) of Part 3 of Division 7 of the Business and Professions Code.
-/

/-!
## Choices made where the text is open

- The "and" between the business-practice, advertising and Chapter 1 limbs: I read it as any one limb being enough (the limbs are alternatives). Confirm.
- Whether "unfair", "unlawful" and "fraudulent" are read together or separately is left to a court; the header gives each as a separate yes/no.
-/

/-!
## Points a checker marked as unclear or missing

- the 'and' joining the categories is read as listing alternatives, not requiring all of them together; this is the natural reading of a 'mean and include' definition.
-/

namespace CaliforniaLaw.BPC.S17200

/-- Facts about a business act, practice or advertisement (BPC 17200). Each field is a yes/no question a court decides. -/
structure Case where
  /-- The business act or practice is unlawful (P01). -/
  unlawfulBusinessPractice : Bool := false
  /-- The business act or practice is unfair (P01). -/
  unfairBusinessPractice : Bool := false
  /-- The business act or practice is fraudulent (P01). -/
  fraudulentBusinessPractice : Bool := false
  /-- The advertising is unfair (P01). -/
  unfairAdvertising : Bool := false
  /-- The advertising is deceptive (P01). -/
  deceptiveAdvertising : Bool := false
  /-- The advertising is untrue (P01). -/
  untrueAdvertising : Bool := false
  /-- The advertising is misleading (P01). -/
  misleadingAdvertising : Bool := false
  /-- The act is prohibited by Chapter 1 (commencing with Section 17500) of Part 3 of Division 7 of the Business and Professions Code (P01). -/
  prohibitedByChapter17500 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the conduct is "unfair competition" as defined here: 1 yes, 0 no. Does NOT cover remedies, standing or penalties. -/
-- P01: "unfair competition shall mean and include any unlawful, unfair or fraudulent business act or
-- practice and unfair, deceptive, untrue or misleading advertising and any act prohibited by Chapter 1
-- (commencing with Section 17500) of Part 3 of Division 7 of the Business and Professions Code."
-- Reading chosen: the "and" joins alternative categories; any one suffices.
def isUnfairCompetition (c : Case) : Nat :=
  if c.unlawfulBusinessPractice || c.unfairBusinessPractice || c.fraudulentBusinessPractice
      || c.unfairAdvertising || c.deceptiveAdvertising || c.untrueAdvertising
      || c.misleadingAdvertising || c.prohibitedByChapter17500
  then 1 else 0

#guard isUnfairCompetition {} == 0
#guard isUnfairCompetition { unlawfulBusinessPractice := true } == 1
#guard isUnfairCompetition { unfairBusinessPractice := true } == 1
#guard isUnfairCompetition { fraudulentBusinessPractice := true } == 1
#guard isUnfairCompetition { unfairAdvertising := true } == 1
#guard isUnfairCompetition { deceptiveAdvertising := true } == 1
#guard isUnfairCompetition { untrueAdvertising := true } == 1
#guard isUnfairCompetition { misleadingAdvertising := true } == 1
#guard isUnfairCompetition { prohibitedByChapter17500 := true } == 1
#guard isUnfairCompetition { unlawfulBusinessPractice := true, misleadingAdvertising := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01): no listed element
#guard (isUnfairCompetition {} == 0)

-- unlawful practice (P01): unlawful act or practice
#guard (isUnfairCompetition {unlawfulBusinessPractice := true} == 1)

-- unfair practice (P01): unfair act or practice
#guard (isUnfairCompetition {unfairBusinessPractice := true} == 1)

-- fraudulent practice (P01): fraudulent
#guard (isUnfairCompetition {fraudulentBusinessPractice := true} == 1)

-- unfair advertising (P01): listed
#guard (isUnfairCompetition {unfairAdvertising := true} == 1)

-- deceptive advertising (P01): listed
#guard (isUnfairCompetition {deceptiveAdvertising := true} == 1)

-- untrue advertising (P01): listed
#guard (isUnfairCompetition {untrueAdvertising := true} == 1)

-- misleading advertising (P01): listed
#guard (isUnfairCompetition {misleadingAdvertising := true} == 1)

-- Chapter 17500 act (P01): act prohibited by Chapter 1
#guard (isUnfairCompetition {prohibitedByChapter17500 := true} == 1)

-- two practice elements (P01): any one suffices
#guard (isUnfairCompetition {unlawfulBusinessPractice := true, fraudulentBusinessPractice := true} == 1)

-- two advertising elements (P01): any one suffices
#guard (isUnfairCompetition {untrueAdvertising := true, misleadingAdvertising := true} == 1)

-- everything (P01): all elements
#guard (isUnfairCompetition {unlawfulBusinessPractice := true, unfairBusinessPractice := true, fraudulentBusinessPractice := true, unfairAdvertising := true, deceptiveAdvertising := true, untrueAdvertising := true, misleadingAdvertising := true, prohibitedByChapter17500 := true} == 1)

end CaliforniaLaw.BPC.S17200
