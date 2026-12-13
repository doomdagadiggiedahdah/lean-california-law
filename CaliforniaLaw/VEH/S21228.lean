/-!
# Vehicle Code § 21228

Status: **passed**

## The law

Stats. 2003, Ch. 62, Sec. 306 (SB 600, 2003-04 session). In force from 2004-01-01.

**P01** Any person operating a motorized scooter upon a highway at a speed less than the normal speed of traffic moving in the same direction at that time shall ride as close as practicable to the right-hand curb or right edge of the roadway, except under the following situations:

**P02** (a) When overtaking and passing another vehicle proceeding in the same direction.

**P03** (b) When preparing for a left turn, the operator shall stop and dismount as close as practicable to the right-hand curb or right edge of the roadway and complete the turn by crossing the roadway on foot, subject to the restrictions placed on pedestrians in Chapter 5 (commencing with Section 21950).

**P04** (c) (1) When reasonably necessary to avoid conditions, including, but not limited to, fixed or moving objects, vehicles, bicycles, pedestrians, animals, surface hazards, or substandard width lanes, which make it unsafe to continue along the right-hand curb or right edge of the roadway, subject to Section 21656.

**P05** (2) For the purposes of paragraph (1), a “substandard width lane” is a lane that is too narrow for a motorized scooter and another vehicle to travel safely side by side within the lane.

**P06** (d) Any person operating a motorized scooter upon a highway that carries traffic in one direction only and has two or more marked traffic lanes may operate the motorized scooter as near the left-hand curb or left edge of that roadway as practicable.

**P07** However, when preparing for a right turn, the operator shall stop and dismount as close as practicable to the left-hand curb or left edge of the highway and complete the turn by crossing the roadway on foot, subject to the restrictions placed on pedestrians in Chapter 5 (commencing with Section 21950).
-/

/-!
## Choices made where the text is open

- P07 "However, when preparing for a right turn" is placed after (d): I read it as applying only on a one-way highway with two or more marked lanes, where the left-edge permission exists. The header has no field saying the rider actually is on the left side, so I apply it whenever those conditions hold.
- On a one-way multi-lane highway, a left turn still gives "dismountRight" under (b); the text does not say whether (b) is displaced by (d).
- When several situations are true at once (turn plus overtaking or hazard), I gave the turn dismount priority. The text does not say which wins.
- On a one-way multi-lane road with a hazard (c), I return noRequirement rather than rightOrLeftEdge.
- "Normal speed of traffic" and "as close as practicable" are left to the input facts and to a court.
- Operator not slower than traffic but preparing a left turn, or on a one-way multi-lane highway (P03, P06, P07 sentences are not clearly limited to slower riders).
- Left turn on a one-way highway with two or more lanes: dismount right (P03) or may use left side (P06)?
- Two exceptions at once (e.g. overtaking plus left turn, hazard plus one-way multi-lane): which position wins.
-/

/-!
## Points a checker marked as unclear or missing

- P07's right-turn dismount-left duty arguably applies only when the operator is using the P06 left-side option. The code imposes it on any slower operator on a one-way, multi-lane highway who is preparing a right turn. There is no field for which side the operator is riding on.
- The turn dismount duties are given priority over the overtaking and hazard exceptions. The text does not order them, so this is a fair choice.
- The left-turn dismount duty (P03) is applied only when the operator is slower than traffic, because it sits inside the exception list of P01. This is a fair reading.
- Being on a highway at all is not a field; it is assumed.
-/

namespace CaliforniaLaw.VEH.S21228

/-- Facts about a motorized scooter operator on a highway (VEH 21228). -/
structure Case where
  /-- Operator is riding at a speed less than the normal speed of traffic moving in the same direction (P01). -/
  slowerThanTraffic : Bool := false
  /-- Operator is overtaking and passing another vehicle in the same direction (P02). -/
  overtaking : Bool := false
  /-- Operator is preparing for a left turn (P03). -/
  preparingLeftTurn : Bool := false
  /-- Operator is preparing for a right turn (P07). -/
  preparingRightTurn : Bool := false
  /-- It is reasonably necessary to leave the right edge to avoid fixed or moving objects, vehicles, bicycles, pedestrians, animals, surface hazards or substandard width lanes that make it unsafe to continue there (P04, P05). -/
  avoidingHazard : Bool := false
  /-- The highway carries traffic in one direction only (P06). -/
  oneWay : Bool := false
  /-- Number of marked traffic lanes (P06). -/
  markedLanes : Nat := 1
  deriving DecidableEq, Repr

/-- Where the operator must be. -/
inductive Position where
  /-- As close as practicable to the right-hand curb or right edge. -/
  | rightEdge
  /-- May ride as near as practicable to the left curb/edge of a one-way roadway (a permission; right edge also allowed). -/
  | rightOrLeftEdge
  /-- Must stop and dismount near the right edge and cross on foot (left turn). -/
  | dismountRight
  /-- Must stop and dismount near the left edge and cross on foot (right turn on a one-way highway using the left side). -/
  | dismountLeft
  /-- No edge requirement applies (an exception, or not slower than traffic). -/
  | noRequirement
  deriving DecidableEq, Repr

-- (d) applies on a one-way highway with "two or more marked traffic lanes".
def oneWayMultiLane (c : Case) : Bool := c.oneWay && decide (c.markedLanes ≥ 2)

/-- The edge-position requirement under this section. It does NOT cover Section 21656 or other rules. -/
-- "Any person operating a motorized scooter upon a highway at a speed less than the normal speed of
-- traffic ... shall ride as close as practicable to the right-hand curb or right edge of the roadway,
-- except ... (a) When overtaking and passing another vehicle ... (b) When preparing for a left turn,
-- the operator shall stop and dismount ... (c)(1) When reasonably necessary to avoid conditions ...
-- (d) ... one direction only and has two or more marked traffic lanes may operate the motorized
-- scooter as near the left-hand curb or left edge ... However, when preparing for a right turn, the
-- operator shall stop and dismount as close as practicable to the left-hand curb ..."
-- Reading: turn dismount duties take priority over the overtaking and hazard exceptions.
def requiredPosition (c : Case) : Position :=
  if !c.slowerThanTraffic then Position.noRequirement
  else if c.preparingLeftTurn then Position.dismountRight
  else if oneWayMultiLane c && c.preparingRightTurn then Position.dismountLeft
  else if c.overtaking then Position.noRequirement
  else if c.avoidingHazard then Position.noRequirement
  else if oneWayMultiLane c then Position.rightOrLeftEdge
  else Position.rightEdge

#guard requiredPosition {} = Position.noRequirement
#guard requiredPosition { slowerThanTraffic := true } = Position.rightEdge
#guard requiredPosition { slowerThanTraffic := true, overtaking := true } = Position.noRequirement
#guard requiredPosition { slowerThanTraffic := true, preparingLeftTurn := true } = Position.dismountRight
#guard requiredPosition { preparingLeftTurn := true } = Position.noRequirement
#guard requiredPosition { slowerThanTraffic := true, avoidingHazard := true } = Position.noRequirement
#guard requiredPosition { slowerThanTraffic := true, oneWay := true, markedLanes := 2 } = Position.rightOrLeftEdge
#guard requiredPosition { slowerThanTraffic := true, oneWay := true, markedLanes := 1 } = Position.rightEdge
#guard requiredPosition { slowerThanTraffic := true, oneWay := true, markedLanes := 3, preparingRightTurn := true } = Position.dismountLeft
#guard requiredPosition { slowerThanTraffic := true, preparingRightTurn := true } = Position.rightEdge
#guard requiredPosition { slowerThanTraffic := true, oneWay := true, markedLanes := 2, avoidingHazard := true } = Position.noRequirement

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- slower, no exception (P01): base rule: ride near right edge
#guard (requiredPosition {slowerThanTraffic := true} == Position.rightEdge)

-- slower, overtaking (P01 P02): exception (a)
#guard (requiredPosition {slowerThanTraffic := true, overtaking := true} == Position.noRequirement)

-- slower, left turn on two-way (P01 P03): (b) stop and dismount near right edge
#guard (requiredPosition {slowerThanTraffic := true, preparingLeftTurn := true} == Position.dismountRight)

-- slower, avoiding hazard (P01 P04 P05): exception (c)
#guard (requiredPosition {slowerThanTraffic := true, avoidingHazard := true} == Position.noRequirement)

-- slower, one-way with 2 lanes (P06): two or more marked lanes on one-way: may ride near left
#guard (requiredPosition {slowerThanTraffic := true, oneWay := true, markedLanes := 2} == Position.rightOrLeftEdge)

-- slower, one-way with 1 lane (P01 P06): one lane is under two
#guard (requiredPosition {slowerThanTraffic := true, oneWay := true, markedLanes := 1} == Position.rightEdge)

-- slower, one-way with 3 lanes (P06): more than two lanes
#guard (requiredPosition {slowerThanTraffic := true, oneWay := true, markedLanes := 3} == Position.rightOrLeftEdge)

-- slower, two-way with 2 lanes (P01 P06): (d) needs one-way traffic
#guard (requiredPosition {slowerThanTraffic := true, oneWay := false, markedLanes := 2} == Position.rightEdge)

-- slower, one-way 2 lanes, right turn (P06 P07): right turn on such highway: dismount near left edge
#guard (requiredPosition {slowerThanTraffic := true, oneWay := true, markedLanes := 2, preparingRightTurn := true} == Position.dismountLeft)

-- slower, two-way, right turn (P01): no exception for right turns outside (d)
#guard (requiredPosition {slowerThanTraffic := true, preparingRightTurn := true} == Position.rightEdge)

-- slower, one-way 1 lane, right turn (P01 P07): (d) and its right-turn rule need two or more lanes
#guard (requiredPosition {slowerThanTraffic := true, oneWay := true, markedLanes := 1, preparingRightTurn := true} == Position.rightEdge)

-- not slower than traffic (P01): rule applies only below normal speed
#guard (requiredPosition {slowerThanTraffic := false} == Position.noRequirement)

-- not slower, overtaking (P01 P02): no requirement either way
#guard (requiredPosition {slowerThanTraffic := false, overtaking := true} == Position.noRequirement)

-- slower, two-way 3 lanes, left turn (P03): lanes irrelevant on two-way road
#guard (requiredPosition {slowerThanTraffic := true, markedLanes := 3, preparingLeftTurn := true} == Position.dismountRight)

end CaliforniaLaw.VEH.S21228
