/-!
# Vehicle Code § 21296

Status: **passed**

## The law

Stats. 2015, Ch. 777, Sec. 3 (AB 604, 2015-16 session). In force from 2016-01-01.

**P01** (a) It is unlawful for a person to operate an electrically motorized board upon a highway while under the influence of an alcoholic beverage or any drug, or under the combined influence of an alcoholic beverage and any drug.

**P02** (b) A person arrested for a violation of this section may request to have a chemical test made of his or her blood or breath for the purpose of determining the alcoholic or drug content of that person’s blood pursuant to subdivision (d) of Section 23612, and, if so requested, the arresting officer shall have the test performed.

**P03** (c) A conviction for a violation of this section shall be punished by a fine of not more than two hundred fifty dollars
($250).
-/

/-!
## Choices made where the text is open

- P02 refers to the test "pursuant to subdivision (d) of Section 23612", which is not in this section. Its terms (for example, who chooses blood or breath) are not modelled.
- P03 "not more than $250" is modelled as a maximum of 25000 cents; whether other penalties or assessments are added is outside this section.
- The unlawfulness test in (a) does not require an arrest or conviction.
-/

namespace CaliforniaLaw.VEH.S21296

/-- A person operating an electrically motorized board (VEH 21296). -/
structure Case where
  /-- The person operated an electrically motorized board (P01). -/
  operatedBoard : Bool := false
  /-- The operation was upon a highway (P01). -/
  onHighway : Bool := false
  /-- The person was under the influence of an alcoholic beverage alone (P01). -/
  underInfluenceOfAlcohol : Bool := false
  /-- The person was under the influence of a drug alone (P01). -/
  underInfluenceOfDrug : Bool := false
  /-- The person was under the combined influence of an alcoholic beverage and a drug, even if neither alone would suffice (P01). -/
  underCombinedInfluence : Bool := false
  /-- The person was arrested for violating this section (P02). -/
  arrestedForViolation : Bool := false
  /-- The arrested person requested a chemical test of blood or breath (P02). -/
  requestedChemicalTest : Bool := false
  /-- The person was convicted of violating this section (P03). -/
  convicted : Bool := false
deriving DecidableEq, Repr

/-- 1 if the person's conduct is unlawful under (a): operated a board upon a highway while under the influence of alcohol, a drug, or the combination; else 0. -/
-- "(a) It is unlawful for a person to operate an electrically motorized board upon a highway while
-- under the influence of an alcoholic beverage or any drug, or under the combined influence of an
-- alcoholic beverage and any drug."
def isUnlawful (c : Case) : Nat :=
  if c.operatedBoard && c.onHighway
      && (c.underInfluenceOfAlcohol || c.underInfluenceOfDrug || c.underCombinedInfluence) then 1 else 0

/-- 1 if the arresting officer must have the requested chemical test performed (arrested for violation and requested the test), else 0 (P02). -/
-- "A person arrested for a violation of this section may request to have a chemical test made ...
-- and, if so requested, the arresting officer shall have the test performed."
def officerMustPerformTest (c : Case) : Nat :=
  if c.arrestedForViolation && c.requestedChemicalTest then 1 else 0

/-- Largest fine in cents for a conviction under this section: 25000 if convicted, else 0. Does NOT cover other penalties or assessments. -/
-- "A conviction for a violation of this section shall be punished by a fine of not more than two
-- hundred fifty dollars ($250)."
def maxFineCents (c : Case) : Nat :=
  if c.convicted then 25000 else 0

#guard isUnlawful { operatedBoard := true, onHighway := true, underInfluenceOfAlcohol := true } == 1
#guard isUnlawful { operatedBoard := true, onHighway := true, underInfluenceOfDrug := true } == 1
#guard isUnlawful { operatedBoard := true, onHighway := true, underCombinedInfluence := true } == 1
#guard isUnlawful { operatedBoard := true, onHighway := true } == 0
#guard isUnlawful { operatedBoard := true, onHighway := false, underInfluenceOfAlcohol := true } == 0
#guard isUnlawful { operatedBoard := false, onHighway := true, underInfluenceOfAlcohol := true } == 0
#guard isUnlawful {} == 0
#guard officerMustPerformTest { arrestedForViolation := true, requestedChemicalTest := true } == 1
#guard officerMustPerformTest { arrestedForViolation := true, requestedChemicalTest := false } == 0
#guard officerMustPerformTest { arrestedForViolation := false, requestedChemicalTest := true } == 0
#guard maxFineCents { convicted := true } == 25000
#guard maxFineCents { convicted := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- alcohol on highway (P01): under influence of alcohol
#guard (isUnlawful {operatedBoard := true, onHighway := true, underInfluenceOfAlcohol := true} == 1)

-- drug on highway (P01): under influence of drug
#guard (isUnlawful {operatedBoard := true, onHighway := true, underInfluenceOfDrug := true} == 1)

-- combined on highway (P01): combined influence
#guard (isUnlawful {operatedBoard := true, onHighway := true, underCombinedInfluence := true} == 1)

-- sober on highway (P01): not under influence
#guard (isUnlawful {operatedBoard := true, onHighway := true} == 0)

-- drunk off highway (P01): not upon a highway
#guard (isUnlawful {operatedBoard := true, onHighway := false, underInfluenceOfAlcohol := true} == 0)

-- drunk not operating (P01): did not operate board
#guard (isUnlawful {operatedBoard := false, onHighway := true, underInfluenceOfAlcohol := true} == 0)

-- all influences (P01): under influence
#guard (isUnlawful {operatedBoard := true, onHighway := true, underInfluenceOfAlcohol := true, underInfluenceOfDrug := true, underCombinedInfluence := true} == 1)

-- arrested and requested (P02): officer shall have test performed
#guard (officerMustPerformTest {arrestedForViolation := true, requestedChemicalTest := true} == 1)

-- arrested not requested (P02): no request
#guard (officerMustPerformTest {arrestedForViolation := true, requestedChemicalTest := false} == 0)

-- requested not arrested (P02): applies to arrested person
#guard (officerMustPerformTest {arrestedForViolation := false, requestedChemicalTest := true} == 0)

-- convicted fine (P03): not more than $250
#guard (maxFineCents {convicted := true} == 25000)

-- not convicted fine (P03): no conviction
#guard (maxFineCents {convicted := false, operatedBoard := true, onHighway := true, underInfluenceOfAlcohol := true} == 0)

-- convicted fine full facts (P01 P03): $250 maximum
#guard (maxFineCents {convicted := true, operatedBoard := true, onHighway := true, underInfluenceOfDrug := true, arrestedForViolation := true} == 25000)

end CaliforniaLaw.VEH.S21296
