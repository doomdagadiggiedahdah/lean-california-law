/-!
# Labor Code § 1311.5

Status: **passed**

## The law

Stats. 2015, Ch. 303, Sec. 376 (AB 731, 2015-16 session). In force from 2016-01-01.

**P01** (a) This section shall be known and may be cited as the Child Labor Protection Act of 2014.

**P02** (b) The statute of limitations for claims arising under this code shall be tolled until an individual allegedly aggrieved by an unlawful practice attains the age of majority.

**P03** This subdivision is declaratory of existing law.

**P04** (c) In addition to other remedies available, an individual who is discharged, threatened with discharge, demoted, suspended, retaliated against, subjected to an adverse action, or in any other manner discriminated against in the terms or conditions of his or her employment because the individual filed a claim or civil action alleging a violation of
this code that arose while the individual was a minor, whether the claim or civil action was filed before or after the individual reached the age of majority, is entitled to treble damages.

**P05** (d) A class “A” violation, as defined in subdivision (a) of Section 1288, that involves a minor 12 years of age or younger shall be subject to a civil penalty in an amount not less than twenty-five thousand dollars ($25,000) and not exceeding fifty thousand dollars ($50,000) for each violation.
-/

/-!
## Choices made where the text is open

- "A minor 12 years of age or younger": the text does not say at what time the age is measured. I use the age at the time of the violation (the header field).
- "Treble damages": the text does not say which damages are trebled (all damages, or only lost wages). I only return the multiplier 3.
- Tolling is "until" the age of majority. I return true only while the person is still below majority; once majority is reached it is false. The header has no fact that the claim "arises under this code"; I assume it does.
- Subdivision (c) does not say whether the three facts (adverse action, because of a claim, arose while a minor) must all hold. I require all three.
- The civil penalty is a range ($25,000 to $50,000 per violation). The actual amount within it is left to the court.
- Class "A" violation is defined in Section 1288(a), which is not in this section. I use the header fact.
-/

/-!
## Points a checker marked as unclear or missing

- P04's list of adverse acts and its 'because filed' link are each folded into one flag (adverseActionTaken, becauseFiledClaim). That is a fair encoding.
-/

namespace CaliforniaLaw.LAB.S1311_5

/-- One violation of the Labor Code (LAB 1311.5(d), P05). -/
structure Violation where
  /-- The violation is a class "A" violation as defined in Labor Code 1288(a) (P05). -/
  isClassA : Bool := false
  /-- Age in whole years of the minor involved at the time of the violation (P05). -/
  minorAgeYears : Nat := 18
  /-- A minor is involved in the violation at all (P05). -/
  involvesMinor : Bool := false
  deriving DecidableEq, Repr

/-- Facts for LAB 1311.5. -/
structure Case where
  /-- The violations at issue, each counted separately for the civil penalty (P05 "for each violation"). -/
  violations : List Violation := []
  /-- The claimant is an individual allegedly aggrieved by an unlawful practice under this code (P02). -/
  allegedlyAggrieved : Bool := false
  /-- That individual has not yet attained the age of majority (P02). -/
  stillBelowMajority : Bool := false
  /-- The individual was discharged, threatened with discharge, demoted, suspended, retaliated against, subjected to adverse action, or otherwise discriminated against in terms or conditions of employment (P04). -/
  adverseActionTaken : Bool := false
  /-- The adverse action was because the individual filed a claim or civil action alleging a violation of this code (P04). -/
  becauseFiledClaim : Bool := false
  /-- The alleged violation arose while the individual was a minor (P04). -/
  violationAroseWhileMinor : Bool := false
  deriving DecidableEq, Repr

/- Helper: a violation that gets the (d) penalty: class "A", involving a minor 12 years of age or younger. -/
def qualifiesForPenalty (v : Violation) : Bool :=
  v.isClassA && v.involvesMinor && decide (v.minorAgeYears ≤ 12)

/-- Minimum total civil penalty in cents under subdivision (d): $25,000 per class A violation involving a minor aged 12 or younger, summed over violations. Does NOT cover other remedies. -/
/- "A class "A" violation, as defined in subdivision (a) of Section 1288, that involves a minor 12 years of
   age or younger shall be subject to a civil penalty in an amount not less than twenty-five thousand
   dollars ($25,000) ... for each violation." -/
def minCivilPenaltyCents (c : Case) : Nat :=
  (c.violations.filter qualifiesForPenalty).length * 2500000

/-- Maximum total civil penalty in cents under subdivision (d): $50,000 per qualifying violation, summed. Does NOT cover other remedies. -/
/- "... and not exceeding fifty thousand dollars ($50,000) for each violation." -/
def maxCivilPenaltyCents (c : Case) : Nat :=
  (c.violations.filter qualifiesForPenalty).length * 5000000

/-- Multiplier applied to damages for retaliation under subdivision (c): 3 if the individual is entitled to treble damages, otherwise 1. -/
/- "an individual who is discharged, threatened with discharge, demoted, suspended, retaliated against,
   subjected to an adverse action, or in any other manner discriminated against ... because the individual
   filed a claim or civil action alleging a violation of this code that arose while the individual was a
   minor, whether the claim or civil action was filed before or after the individual reached the age of
   majority, is entitled to treble damages." -/
def damagesMultiplier (c : Case) : Nat :=
  if c.adverseActionTaken && c.becauseFiledClaim && c.violationAroseWhileMinor then 3 else 1

/-- Whether the statute of limitations on the individual's claims under this code is tolled (true) at this time under subdivision (b). Does NOT say how long the ordinary period is. -/
/- "The statute of limitations for claims arising under this code shall be tolled until an individual
   allegedly aggrieved by an unlawful practice attains the age of majority." -/
def limitationsTolled (c : Case) : Bool :=
  c.allegedlyAggrieved && c.stillBelowMajority

#guard minCivilPenaltyCents {} = 0
#guard minCivilPenaltyCents { violations := [{ isClassA := true, involvesMinor := true, minorAgeYears := 12 }] } = 2500000
#guard minCivilPenaltyCents { violations := [{ isClassA := true, involvesMinor := true, minorAgeYears := 13 }] } = 0
#guard minCivilPenaltyCents { violations := [{ isClassA := true, involvesMinor := true, minorAgeYears := 0 }] } = 2500000
#guard minCivilPenaltyCents { violations := [{ isClassA := false, involvesMinor := true, minorAgeYears := 10 }] } = 0
#guard minCivilPenaltyCents { violations := [{ isClassA := true, involvesMinor := false, minorAgeYears := 10 }] } = 0
#guard maxCivilPenaltyCents { violations := [{ isClassA := true, involvesMinor := true, minorAgeYears := 12 }, { isClassA := true, involvesMinor := true, minorAgeYears := 5 }] } = 10000000
#guard maxCivilPenaltyCents { violations := [{ isClassA := true, involvesMinor := true, minorAgeYears := 12 }, { isClassA := true, involvesMinor := true, minorAgeYears := 14 }] } = 5000000
#guard damagesMultiplier { adverseActionTaken := true, becauseFiledClaim := true, violationAroseWhileMinor := true } = 3
#guard damagesMultiplier { adverseActionTaken := true, becauseFiledClaim := true, violationAroseWhileMinor := false } = 1
#guard damagesMultiplier { adverseActionTaken := true, becauseFiledClaim := false, violationAroseWhileMinor := true } = 1
#guard damagesMultiplier { adverseActionTaken := false, becauseFiledClaim := true, violationAroseWhileMinor := true } = 1
#guard limitationsTolled { allegedlyAggrieved := true, stillBelowMajority := true } = true
#guard limitationsTolled { allegedlyAggrieved := true, stillBelowMajority := false } = false
#guard limitationsTolled { allegedlyAggrieved := false, stillBelowMajority := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no violations min (P05): nothing to penalize
#guard (minCivilPenaltyCents {} == 0)

-- class A, minor age 12, min (P05): 12 or younger: at least $25,000
#guard (minCivilPenaltyCents {violations := [{isClassA := true, involvesMinor := true, minorAgeYears := 12}]} == 2500000)

-- class A, minor age 12, max (P05): not exceeding $50,000
#guard (maxCivilPenaltyCents {violations := [{isClassA := true, involvesMinor := true, minorAgeYears := 12}]} == 5000000)

-- class A, minor age 13, min (P05): over 12
#guard (minCivilPenaltyCents {violations := [{isClassA := true, involvesMinor := true, minorAgeYears := 13}]} == 0)

-- class A, minor age 13, max (P05): over 12
#guard (maxCivilPenaltyCents {violations := [{isClassA := true, involvesMinor := true, minorAgeYears := 13}]} == 0)

-- class A, minor age 11 (P05): under 12
#guard (minCivilPenaltyCents {violations := [{isClassA := true, involvesMinor := true, minorAgeYears := 11}]} == 2500000)

-- not class A, age 10 (P05): only class A
#guard (maxCivilPenaltyCents {violations := [{isClassA := false, involvesMinor := true, minorAgeYears := 10}]} == 0)

-- class A, no minor involved (P05): must involve a minor
#guard (maxCivilPenaltyCents {violations := [{isClassA := true, involvesMinor := false, minorAgeYears := 10}]} == 0)

-- two qualifying and one not, min (P05): 2 x $25,000
#guard (minCivilPenaltyCents {violations := [{isClassA := true, involvesMinor := true, minorAgeYears := 5}, {isClassA := true, involvesMinor := true, minorAgeYears := 12}, {isClassA := true, involvesMinor := true, minorAgeYears := 15}]} == 5000000)

-- two qualifying and one not, max (P05): 2 x $50,000
#guard (maxCivilPenaltyCents {violations := [{isClassA := true, involvesMinor := true, minorAgeYears := 5}, {isClassA := true, involvesMinor := true, minorAgeYears := 12}, {isClassA := true, involvesMinor := true, minorAgeYears := 15}]} == 10000000)

-- treble damages (P04): all elements
#guard (damagesMultiplier {adverseActionTaken := true, becauseFiledClaim := true, violationAroseWhileMinor := true} == 3)

-- treble after majority still applies (P04): filed before or after majority
#guard (damagesMultiplier {adverseActionTaken := true, becauseFiledClaim := true, violationAroseWhileMinor := true, stillBelowMajority := false} == 3)

-- not because of claim (P04): must be because of claim
#guard (damagesMultiplier {adverseActionTaken := true, violationAroseWhileMinor := true} == 1)

-- violation not while minor (P04): violation must arise while a minor
#guard (damagesMultiplier {adverseActionTaken := true, becauseFiledClaim := true} == 1)

-- no adverse action (P04): no retaliation
#guard (damagesMultiplier {becauseFiledClaim := true, violationAroseWhileMinor := true} == 1)

-- tolled while minor (P02): tolled until majority
#guard (limitationsTolled {allegedlyAggrieved := true, stillBelowMajority := true} == true)

-- not tolled after majority (P02): majority attained
#guard (limitationsTolled {allegedlyAggrieved := true, stillBelowMajority := false} == false)

-- not aggrieved (P02): applies to aggrieved individual
#guard (limitationsTolled {stillBelowMajority := true} == false)

end CaliforniaLaw.LAB.S1311_5
