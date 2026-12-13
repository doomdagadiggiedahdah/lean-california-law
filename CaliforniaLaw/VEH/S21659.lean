/-!
# Vehicle Code § 21659

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Upon a roadway which is divided into three lanes a vehicle shall not be driven in the extreme left lane at any time, nor in the center lane except when overtaking and passing another vehicle where the roadway ahead is clearly visible and the center lane is clear of traffic within a safe distance, or in preparation for a left turn, or where the center lane is at the time allocated exclusively to traffic moving in the direction the vehicle is proceeding and is signposted to give notice of such allocation.

**P02** This section does not apply upon a one-way roadway.
-/

/-!
## Choices made where the text is open

- The conditions "roadway ahead clearly visible" and "center lane clear of traffic within a safe distance" are read as attaching only to the overtaking exception, not to the left-turn or signposted-allocation exceptions.
- "Allocated exclusively ... and is signposted" is read as requiring both facts together.
- The extreme left lane is read as barred "at any time" with no exceptions (including left turn or overtaking); the exceptions are read as attaching to the center lane only.
- The right lane is treated as unrestricted by this section.
- The section applies only to a roadway divided into exactly three lanes; other roadways are treated as not covered.
-/

/-!
## Points a checker marked as unclear or missing

- whether 'where the roadway ahead is clearly visible...' attaches only to overtaking. The code's reading (overtaking only) follows the comma structure and is a fair reading.
-/

namespace CaliforniaLaw.VEH.S21659

/-- Which lane a vehicle is in (P01). -/
inductive Lane where
  /-- Extreme left lane. -/
  | left
  /-- Center lane. -/
  | center
  /-- Extreme right lane. -/
  | right
  deriving DecidableEq, Repr

/-- A vehicle being driven on a roadway. -/
structure Case where
  /-- The roadway is divided into exactly three lanes (P01). -/
  threeLaneRoadway : Bool := true
  /-- The roadway is one-way (P02). -/
  oneWayRoadway : Bool := false
  /-- Lane the vehicle is driven in (P01). -/
  lane : Lane := Lane.right
  /-- The vehicle is overtaking and passing another vehicle (P01). -/
  overtakingAndPassing : Bool := false
  /-- The roadway ahead is clearly visible (P01). -/
  roadwayAheadClearlyVisible : Bool := false
  /-- The center lane is clear of traffic within a safe distance (P01). -/
  centerLaneClearSafeDistance : Bool := false
  /-- The vehicle is in preparation for a left turn (P01). -/
  preparingLeftTurn : Bool := false
  /-- The center lane is at the time allocated exclusively to traffic moving in the vehicle's direction (P01). -/
  centerLaneAllocatedToDirection : Bool := false
  /-- The center lane is signposted to give notice of that allocation (P01). -/
  centerLaneSignposted : Bool := false
  deriving DecidableEq, Repr

/-- True if driving in the vehicle's lane violates this section. Does NOT cover penalties or other vehicle laws. -/
-- "Upon a roadway which is divided into three lanes a vehicle shall not be driven in the extreme
-- left lane at any time, nor in the center lane except when overtaking and passing another vehicle
-- where the roadway ahead is clearly visible and the center lane is clear of traffic within a safe
-- distance, or in preparation for a left turn, or where the center lane is at the time allocated
-- exclusively to traffic moving in the direction the vehicle is proceeding and is signposted to give
-- notice of such allocation. This section does not apply upon a one-way roadway."
-- The visibility and clear-lane conditions attach to overtaking only; left turn and signposted
-- allocation are separate exceptions. The right lane is not restricted.
def violatesSection (c : Case) : Bool :=
  if !c.threeLaneRoadway || c.oneWayRoadway then false
  else
    match c.lane with
    | .left => true
    | .right => false
    | .center =>
        !((c.overtakingAndPassing && c.roadwayAheadClearlyVisible && c.centerLaneClearSafeDistance)
          || c.preparingLeftTurn
          || (c.centerLaneAllocatedToDirection && c.centerLaneSignposted))

#guard violatesSection { lane := .left }
#guard violatesSection { lane := .left, overtakingAndPassing := true, roadwayAheadClearlyVisible := true, centerLaneClearSafeDistance := true }
#guard violatesSection { lane := .left, preparingLeftTurn := true }
#guard !(violatesSection { lane := .right })
#guard violatesSection { lane := .center }
#guard !(violatesSection { lane := .center, overtakingAndPassing := true, roadwayAheadClearlyVisible := true, centerLaneClearSafeDistance := true })
#guard violatesSection { lane := .center, overtakingAndPassing := true, roadwayAheadClearlyVisible := true }
#guard violatesSection { lane := .center, overtakingAndPassing := true, centerLaneClearSafeDistance := true }
#guard violatesSection { lane := .center, roadwayAheadClearlyVisible := true, centerLaneClearSafeDistance := true }
#guard !(violatesSection { lane := .center, preparingLeftTurn := true })
#guard !(violatesSection { lane := .center, centerLaneAllocatedToDirection := true, centerLaneSignposted := true })
#guard violatesSection { lane := .center, centerLaneAllocatedToDirection := true }
#guard violatesSection { lane := .center, centerLaneSignposted := true }
#guard !(violatesSection { lane := .left, oneWayRoadway := true })
#guard !(violatesSection { lane := .left, threeLaneRoadway := false })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- right lane (P01): right lane not restricted
#guard (violatesSection {lane := Lane.right} == false)

-- left lane (P01): never in extreme left lane
#guard (violatesSection {lane := Lane.left} == true)

-- left lane while passing with all conditions (P01): at any time
#guard (violatesSection {lane := Lane.left, overtakingAndPassing := true, roadwayAheadClearlyVisible := true, centerLaneClearSafeDistance := true} == true)

-- left lane preparing left turn (P01): exceptions only for center lane
#guard (violatesSection {lane := Lane.left, preparingLeftTurn := true} == true)

-- left lane allocated and signposted (P01): at any time
#guard (violatesSection {lane := Lane.left, centerLaneAllocatedToDirection := true, centerLaneSignposted := true} == true)

-- center lane no reason (P01): no exception
#guard (violatesSection {lane := Lane.center} == true)

-- center passing all conditions (P01): passing exception
#guard (violatesSection {lane := Lane.center, overtakingAndPassing := true, roadwayAheadClearlyVisible := true, centerLaneClearSafeDistance := true} == false)

-- center passing, not clear (P01): center lane must be clear
#guard (violatesSection {lane := Lane.center, overtakingAndPassing := true, roadwayAheadClearlyVisible := true} == true)

-- center passing, not visible (P01): roadway ahead must be clearly visible
#guard (violatesSection {lane := Lane.center, overtakingAndPassing := true, centerLaneClearSafeDistance := true} == true)

-- center visible and clear but not passing (P01): must be overtaking
#guard (violatesSection {lane := Lane.center, roadwayAheadClearlyVisible := true, centerLaneClearSafeDistance := true} == true)

-- center left turn (P01): left turn exception
#guard (violatesSection {lane := Lane.center, preparingLeftTurn := true} == false)

-- center allocated and signposted (P01): allocation exception
#guard (violatesSection {lane := Lane.center, centerLaneAllocatedToDirection := true, centerLaneSignposted := true} == false)

-- center allocated not signposted (P01): must be signposted
#guard (violatesSection {lane := Lane.center, centerLaneAllocatedToDirection := true} == true)

-- center signposted not allocated (P01): must be allocated
#guard (violatesSection {lane := Lane.center, centerLaneSignposted := true} == true)

-- one-way left lane (P02): not applicable on one-way roadway
#guard (violatesSection {lane := Lane.left, oneWayRoadway := true} == false)

-- one-way center lane (P02): not applicable on one-way roadway
#guard (violatesSection {lane := Lane.center, oneWayRoadway := true} == false)

-- not three lanes, left (P01): only three-lane roadways
#guard (violatesSection {lane := Lane.left, threeLaneRoadway := false} == false)

-- not three lanes, center (P01): only three-lane roadways
#guard (violatesSection {lane := Lane.center, threeLaneRoadway := false} == false)

end CaliforniaLaw.VEH.S21659
