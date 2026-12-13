/-!
# Vehicle Code § 22102

Status: **passed**

## The law

Stats. 1985, Ch. 47, Sec. 1. In force from between 1985-01-01 and 1987-01-01 (exact day not in files).

**P01** No person in a business district shall make a U-turn, except at an intersection, or on a divided highway where an opening has been provided in accordance with Section 21651.

**P02** This turning movement shall be made as close as practicable to the extreme left-hand edge of the lanes moving in the driver’s direction of travel immediately prior to the initiation of the turning movement, when more than one lane in the direction of travel is present.
-/

/-!
## Choices made where the text is open

- P02 says "This turning movement" must start from the extreme left edge when several lanes exist. I read it as applying only to U-turns allowed under P01 in a business district, not to U-turns outside business districts. Is that right?
- "As close as practicable" is left to a court; the output only says the requirement applies.
- Whether the intersection exception and the divided-highway exception can each stand alone is read plainly: an intersection alone suffices, and the divided-highway exception needs both the divided highway and the Section 21651 opening.
- A U-turn with 0 lanes in the direction of travel recorded: not a meaningful situation under the words.
-/

/-!
## Points a checker marked as unclear or missing

- The code reads 'This turning movement' in P02 as only the U-turns permitted in a business district. Outside a business district it applies no left-edge rule. P02 follows P01's business-district sentence, so this is a fair reading.
-/

namespace CaliforniaLaw.VEH.S22102

/-- A U-turn (P01-P02). -/
structure Case where
  /-- The U-turn is made in a business district (P01). -/
  inBusinessDistrict : Bool := false
  /-- The U-turn is made at an intersection (P01). -/
  atIntersection : Bool := false
  /-- The U-turn is made on a divided highway (P01). -/
  onDividedHighway : Bool := false
  /-- An opening has been provided at that place in accordance with Section 21651 (P01). -/
  openingProvidedPer21651 : Bool := false
  /-- Number of lanes in the driver's direction of travel immediately before the turn (P02). -/
  lanesInDirection : Nat := 1
  deriving DecidableEq, Repr

/-- How a U-turn is regulated here. -/
inductive UTurnRule where
  /-- Prohibited by this section. -/
  | prohibited
  /-- Allowed, and must be made as close as practicable to the extreme left-hand edge of the lanes in the direction of travel (P02). -/
  | allowedFromLeftEdge
  /-- Allowed, with no left-edge requirement (only one lane in the direction, or not in a business district). -/
  | allowedNoPositionRule
  deriving DecidableEq, Repr

/-- True if the U-turn is at a place the first sentence permits. -/
def permittedPlace (c : Case) : Bool :=
  c.atIntersection || (c.onDividedHighway && c.openingProvidedPer21651)

/-- Result for this U-turn under Section 22102: in a business district it is allowed only at an intersection or at a divided-highway opening
per 21651 (P01); when allowed there with more than one lane in the direction, it must start from the extreme left edge (P02).
Outside a business district this section imposes nothing. Does not cover other U-turn laws. -/
/- "No person in a business district shall make a U-turn, except at an intersection, or on a divided
   highway where an opening has been provided in accordance with Section 21651."
   "This turning movement shall be made as close as practicable to the extreme left-hand edge of the lanes
   moving in the driver's direction of travel ..., when more than one lane in the direction of travel is present."
   Reading: "this turning movement" means a U-turn that is permitted under the first sentence. -/
def uTurnRule (c : Case) : UTurnRule :=
  if !c.inBusinessDistrict then UTurnRule.allowedNoPositionRule
  else if permittedPlace c then
    (if c.lanesInDirection > 1 then UTurnRule.allowedFromLeftEdge else UTurnRule.allowedNoPositionRule)
  else UTurnRule.prohibited

#guard uTurnRule { inBusinessDistrict := true } = UTurnRule.prohibited
#guard uTurnRule { inBusinessDistrict := true, atIntersection := true, lanesInDirection := 2 } = UTurnRule.allowedFromLeftEdge
#guard uTurnRule { inBusinessDistrict := true, atIntersection := true, lanesInDirection := 1 } = UTurnRule.allowedNoPositionRule
#guard uTurnRule { inBusinessDistrict := true, atIntersection := true, lanesInDirection := 3 } = UTurnRule.allowedFromLeftEdge
#guard uTurnRule { inBusinessDistrict := true, onDividedHighway := true } = UTurnRule.prohibited
#guard uTurnRule { inBusinessDistrict := true, openingProvidedPer21651 := true } = UTurnRule.prohibited
#guard uTurnRule { inBusinessDistrict := true, onDividedHighway := true, openingProvidedPer21651 := true } = UTurnRule.allowedNoPositionRule
#guard uTurnRule { inBusinessDistrict := true, onDividedHighway := true, openingProvidedPer21651 := true, lanesInDirection := 2 } = UTurnRule.allowedFromLeftEdge
#guard uTurnRule { inBusinessDistrict := false, lanesInDirection := 4 } = UTurnRule.allowedNoPositionRule

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- outside business district (P01): section imposes nothing outside business district
#guard (uTurnRule {} == UTurnRule.allowedNoPositionRule)

-- outside business district, 3 lanes (P01 P02): section imposes nothing outside business district
#guard (uTurnRule {lanesInDirection := 3} == UTurnRule.allowedNoPositionRule)

-- business district, mid-block (P01): not at intersection or opening
#guard (uTurnRule {inBusinessDistrict := true} == UTurnRule.prohibited)

-- business district, mid-block, 2 lanes (P01): not at intersection or opening
#guard (uTurnRule {inBusinessDistrict := true, lanesInDirection := 2} == UTurnRule.prohibited)

-- business district, intersection, 1 lane (P01 P02): only one lane
#guard (uTurnRule {inBusinessDistrict := true, atIntersection := true, lanesInDirection := 1} == UTurnRule.allowedNoPositionRule)

-- business district, intersection, 2 lanes (P01 P02): more than one lane
#guard (uTurnRule {inBusinessDistrict := true, atIntersection := true, lanesInDirection := 2} == UTurnRule.allowedFromLeftEdge)

-- business district, intersection, 4 lanes (P02): more than one lane
#guard (uTurnRule {inBusinessDistrict := true, atIntersection := true, lanesInDirection := 4} == UTurnRule.allowedFromLeftEdge)

-- business district, divided highway opening, 2 lanes (P01 P02): opening exception, more than one lane
#guard (uTurnRule {inBusinessDistrict := true, onDividedHighway := true, openingProvidedPer21651 := true, lanesInDirection := 2} == UTurnRule.allowedFromLeftEdge)

-- business district, divided highway opening, 1 lane (P01 P02): opening exception, one lane
#guard (uTurnRule {inBusinessDistrict := true, onDividedHighway := true, openingProvidedPer21651 := true, lanesInDirection := 1} == UTurnRule.allowedNoPositionRule)

-- business district, divided highway no opening (P01): no opening
#guard (uTurnRule {inBusinessDistrict := true, onDividedHighway := true, lanesInDirection := 2} == UTurnRule.prohibited)

-- business district, opening but not divided highway (P01): exception requires a divided highway
#guard (uTurnRule {inBusinessDistrict := true, openingProvidedPer21651 := true} == UTurnRule.prohibited)

-- business district, intersection on divided highway, 3 lanes (P01 P02): intersection exception, more than one lane
#guard (uTurnRule {inBusinessDistrict := true, atIntersection := true, onDividedHighway := true, lanesInDirection := 3} == UTurnRule.allowedFromLeftEdge)

end CaliforniaLaw.VEH.S22102
