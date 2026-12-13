/-!
# Labor Code § 1309

Status: **passed**

## The law

Stats. 2017, Ch. 561, Sec. 159 (AB 1516, 2017-18 session). In force from 2018-01-01.

**P01** Every person who takes, receives, hires, employs, uses, exhibits, or has in custody, for any of the purposes mentioned in Section 1308, any minor under the age of 16, or under the age of 18, as specified in paragraph (3) of subdivision (a) of Section 1308, is guilty of a misdemeanor punishable by a fine of not less than one thousand dollars ($1,000) nor more than five thousand dollars ($5,000), or imprisonment for not more than six months, or both.

**P02** Any person who willfully violates this section shall, upon conviction, be subject to a fine of not more than ten thousand dollars ($10,000), or to imprisonment in the county jail for not more than six months, or both.

**P03** A person shall not be imprisoned under this section, except for an offense committed after the conviction of
that person for a prior offense under this chapter.
-/

/-!
## Choices made where the text is open

- P01 sets a fine of $1,000-$5,000 and P02 sets "not more than $10,000" for willful violations. Read as: willful raises only the ceiling to $10,000 and the $1,000 minimum stays.
- P01 allows "imprisonment for not more than six months" but P03 bars imprisonment unless there was a prior conviction under this chapter. Read as: six months only with a prior conviction, otherwise none.
- P03 says "prior offense under this chapter" while the header flag says prior conviction; the flag is used as given.
- If purposeIs1308a3 is true but purposeWithin1308 is false, the section is treated as not applying.
- Minimum fine for a willful violation: P02 states only a maximum ($10,000) with no floor, so whether P01's $1,000 minimum still applies is unclear.
- Purpose flagged as Section 1308(a)(3) while flagged as not within Section 1308: facts conflict.
-/

/-!
## Points a checker marked as unclear or missing

- P02 states no minimum fine for a willful violation. The code keeps the $1,000 minimum from P01 for willful violators. That's a fair reading, because a willful violator also falls within P01.
- the actor's conduct (takes, receives, hires, employs, uses, exhibits, or has in custody) isn't a fact. Its presence is assumed.
-/

namespace CaliforniaLaw.LAB.S1309

/-- Facts about one person convicted under LAB 1309. -/
structure Case where
  /-- P01: age of the minor in years. -/
  minorAge : Nat := 0
  /-- P01: the purpose falls within Section 1308 (one yes/no, decided by that section). -/
  purposeWithin1308 : Bool := false
  /-- P01: the purpose is one specified in paragraph (3) of subdivision (a) of Section 1308, for which the age limit is 18. -/
  purposeIs1308a3 : Bool := false
  /-- P02: the person willfully violated the section. -/
  willful : Bool := false
  /-- P03: the person was previously convicted of an offense under this chapter before committing this offense. -/
  priorConvictionBeforeOffense : Bool := false
  deriving DecidableEq, Repr

-- P01: "any minor under the age of 16, or under the age of 18, as specified in paragraph (3) of
-- subdivision (a) of Section 1308" for "any of the purposes mentioned in Section 1308".
def sectionApplies (c : Case) : Bool :=
  c.purposeWithin1308 && decide (c.minorAge < (if c.purposeIs1308a3 then 18 else 16))

/-- Minimum fine in cents (100000), or 0 if the section does not apply (minor too old or purpose not within Section 1308). -/
-- "a fine of not less than one thousand dollars ($1,000) nor more than five thousand dollars ($5,000)"
def minFineCents (c : Case) : Nat :=
  if sectionApplies c then 100000 else 0

/-- Maximum fine in cents: 500000 normally, 1000000 if willful; 0 if the section does not apply. -/
-- P02: "Any person who willfully violates this section shall, upon conviction, be subject to a fine of
-- not more than ten thousand dollars ($10,000)". Willful raises the ceiling to $10,000.
def maxFineCents (c : Case) : Nat :=
  if sectionApplies c then (if c.willful then 1000000 else 500000) else 0

/-- Maximum imprisonment in months: 6 only if there is a prior conviction before this offense (P03); 0 otherwise or if the section does not apply. -/
-- P03: "A person shall not be imprisoned under this section, except for an offense committed after the
-- conviction of that person for a prior offense under this chapter."
def maxImprisonmentMonths (c : Case) : Nat :=
  if sectionApplies c && c.priorConvictionBeforeOffense then 6 else 0

#guard minFineCents { minorAge := 15, purposeWithin1308 := true } = 100000
#guard minFineCents { minorAge := 16, purposeWithin1308 := true } = 0
#guard minFineCents { minorAge := 17, purposeWithin1308 := true, purposeIs1308a3 := true } = 100000
#guard minFineCents { minorAge := 18, purposeWithin1308 := true, purposeIs1308a3 := true } = 0
#guard minFineCents { minorAge := 5, purposeWithin1308 := false } = 0
#guard maxFineCents { minorAge := 15, purposeWithin1308 := true } = 500000
#guard maxFineCents { minorAge := 15, purposeWithin1308 := true, willful := true } = 1000000
#guard maxFineCents { minorAge := 16, purposeWithin1308 := true, willful := true } = 0
#guard maxImprisonmentMonths { minorAge := 15, purposeWithin1308 := true } = 0
#guard maxImprisonmentMonths { minorAge := 15, purposeWithin1308 := true, priorConvictionBeforeOffense := true } = 6
#guard maxImprisonmentMonths { minorAge := 16, purposeWithin1308 := true, priorConvictionBeforeOffense := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 15 min fine (P01): under 16; fine not less than $1,000
#guard (minFineCents {minorAge := 15, purposeWithin1308 := true} == 100000)

-- age 15 max fine (P01): not more than $5,000
#guard (maxFineCents {minorAge := 15, purposeWithin1308 := true} == 500000)

-- age 15 willful max fine (P02): willful: not more than $10,000
#guard (maxFineCents {minorAge := 15, purposeWithin1308 := true, willful := true} == 1000000)

-- age 16 general purpose min (P01): 16 is not under 16
#guard (minFineCents {minorAge := 16, purposeWithin1308 := true} == 0)

-- age 16 general purpose max (P01): section does not apply
#guard (maxFineCents {minorAge := 16, purposeWithin1308 := true} == 0)

-- age 16 para (3) purpose (P01): under 18 for paragraph (3) purposes
#guard (minFineCents {minorAge := 16, purposeWithin1308 := true, purposeIs1308a3 := true} == 100000)

-- age 17 para (3) willful (P01 P02): under 18; willful
#guard (maxFineCents {minorAge := 17, purposeWithin1308 := true, purposeIs1308a3 := true, willful := true} == 1000000)

-- age 18 para (3) min (P01): 18 is not under 18
#guard (minFineCents {minorAge := 18, purposeWithin1308 := true, purposeIs1308a3 := true} == 0)

-- age 18 para (3) max (P01): section does not apply
#guard (maxFineCents {minorAge := 18, purposeWithin1308 := true, purposeIs1308a3 := true} == 0)

-- prior conviction imprisonment (P01 P03): not more than six months, allowed after a prior conviction
#guard (maxImprisonmentMonths {minorAge := 15, purposeWithin1308 := true, priorConvictionBeforeOffense := true} == 6)

-- no prior conviction (P03): no imprisonment without prior conviction
#guard (maxImprisonmentMonths {minorAge := 15, purposeWithin1308 := true} == 0)

-- willful, no prior (P02 P03): P03 bars imprisonment under this section absent prior conviction
#guard (maxImprisonmentMonths {minorAge := 15, purposeWithin1308 := true, willful := true} == 0)

-- willful with prior (P02 P03): six months in county jail
#guard (maxImprisonmentMonths {minorAge := 15, purposeWithin1308 := true, willful := true, priorConvictionBeforeOffense := true} == 6)

-- too old with prior (P01 P03): section does not apply
#guard (maxImprisonmentMonths {minorAge := 16, purposeWithin1308 := true, priorConvictionBeforeOffense := true} == 0)

-- purpose not in 1308 (P01): must be for a Section 1308 purpose
#guard (minFineCents {minorAge := 10, purposeWithin1308 := false} == 0 && maxFineCents {minorAge := 10, purposeWithin1308 := false} == 0)

-- age 17 para (3) prior (P01 P03): under 18, prior conviction
#guard (maxImprisonmentMonths {minorAge := 17, purposeWithin1308 := true, purposeIs1308a3 := true, priorConvictionBeforeOffense := true} == 6)

-- prior non-willful max fine (P01): prior does not change fine cap
#guard (maxFineCents {minorAge := 15, purposeWithin1308 := true, priorConvictionBeforeOffense := true} == 500000)

-- age 17 general purpose (P01): over 16, not a paragraph (3) purpose
#guard (minFineCents {minorAge := 17, purposeWithin1308 := true} == 0)

end CaliforniaLaw.LAB.S1309
