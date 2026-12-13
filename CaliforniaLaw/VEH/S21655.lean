/-!
# Vehicle Code § 21655

Status: **passed**

## The law

Stats. 1988, Ch. 843, Sec. 4. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) Whenever the Department of Transportation or local authorities with respect to highways under their respective jurisdictions determines upon the basis of an engineering and traffic investigation that the designation of a specific lane or lanes for the travel of vehicles required to travel at reduced speeds would facilitate the safe and orderly movement of traffic, the department or local authority may designate a specific lane or lanes for the travel of vehicles which are subject to the provisions of Section 22406 and shall erect signs at reasonable intervals giving notice thereof.

**P02** (b) Any trailer bus, except as provided in Section 21655.5, and any vehicle subject to the provisions of Section 22406 shall be driven in the lane or lanes designated pursuant to subdivision (a) whenever signs have been erected giving notice of that designation.

**P03** Except as otherwise provided in this subdivision, when a specific lane or lanes have not been so designated, any of those vehicles shall be driven in the right-hand lane for traffic or as close as practicable to the right edge or curb.

**P04** If, however, a specific lane or lanes have not been designated on a divided highway having four or more clearly marked lanes for traffic in one direction, any of those vehicles may also be driven in the lane to the immediate left of that right-hand lane, unless otherwise prohibited under this code.

**P05** When overtaking and passing another vehicle proceeding in the same direction, the driver shall use either the designated lane, the lane to the immediate left of the right-hand lane, or the right-hand lane for traffic as permitted under this code.

**P06** This subdivision does not apply to a driver who is preparing for a left- or right-hand turn or who is entering into or exiting from a highway or to a driver who must necessarily drive in a lane other than the right-hand lane to continue on his or her intended route.
-/

/-!
## Choices made where the text is open

- P06 says "This subdivision does not apply" to turning, entering/exiting, or must-use-other-lane drivers. I read it as removing the whole of subdivision (b), including the overtaking set in P05, so such a driver is unrestricted even when overtaking. The header comment could be read the other way (overtaking still gives the overtaking set). Please decide.
- "must necessarily drive in a lane other than the right-hand lane to continue on his or her intended route" is left to a court. It is a given yes/no input here.
- "Designated" is modelled as designation plus signs in one input. The text does not say what happens when a lane is designated but signs are not yet erected. I treated that as not designated.
- P03 and P04 say "when a specific lane or lanes have not been so designated". I read "so" as designated under (a) and signed.
- The "four or more clearly marked lanes" is read as lanesInDirection >= 4.
- P01 gives the authority power to designate lanes (a "may" for the agency). It is not modelled except through the designation input.
- A covered driver who is overtaking and also preparing to turn / entering or exiting / needing another lane: whether P06 removes the P05 overtaking rule (unrestricted) or overtakingSet applies.
-/

/-!
## Points a checker marked as unclear or missing

- a lane that is designated but has no signs is folded into 'not designated', which yields the P03 right-lane rule. P03's 'not so designated' could be read either way; this is a fair reading.
- P06 exempt drivers are unrestricted even while overtaking. P06 says 'this subdivision does not apply', and P05 is in the same subdivision, so this is consistent with the text.
- a trailer bus excepted by Section 21655.5 is treated as fully uncovered. The 21655.5 contents are outside the files.
-/

namespace CaliforniaLaw.VEH.S21655

/-- Which lanes a driver is allowed to use. -/
inductive LaneRule where
  /-- This section puts no lane restriction on the driver. -/
  | unrestricted
  /-- Must drive in the designated lane or lanes (P02). -/
  | designatedLaneOnly
  /-- Must drive in the right-hand lane or as close as practicable to the right edge or curb (P03). -/
  | rightLaneOrRightEdge
  /-- As above, and may also use the lane immediately left of the right-hand lane (P04). -/
  | rightLaneOrRightEdgeOrAdjacentLeft
  /-- Overtaking and passing: may use the designated lane (if any), the lane immediately left of the
  right-hand lane, or the right-hand lane (P05). -/
  | overtakingSet
  deriving DecidableEq, Repr

/-- One driver on one highway (VEH 21655). -/
structure Case where
  /-- The vehicle is a trailer bus (P02). -/
  isTrailerBus : Bool := false
  /-- The vehicle is subject to Section 22406 (P02). -/
  subjectTo22406 : Bool := false
  /-- The trailer bus falls within the exception of Section 21655.5 (P02). -/
  exceptedBy21655_5 : Bool := false
  /-- A specific lane or lanes have been designated under subdivision (a) AND signs giving notice
  have been erected (P01, P02). -/
  designatedLaneWithSigns : Bool := false
  /-- The highway is a divided highway (P04). -/
  dividedHighway : Bool := false
  /-- Number of clearly marked traffic lanes in the driver's direction (P04). -/
  lanesInDirection : Nat := 1
  /-- Another provision of the code prohibits use of the lane left of the right-hand lane (P04). -/
  leftAdjacentLaneProhibited : Bool := false
  /-- The driver is overtaking and passing another vehicle going the same direction (P05). -/
  overtaking : Bool := false
  /-- The driver is preparing for a left or right turn (P06). -/
  preparingToTurn : Bool := false
  /-- The driver is entering or exiting the highway (P06). -/
  enteringOrExiting : Bool := false
  /-- The driver must necessarily use a lane other than the right-hand lane to continue the
  intended route (P06). -/
  mustUseOtherLaneForRoute : Bool := false
  deriving DecidableEq, Repr

/-- The lane rule that applies to the driver. `unrestricted` if the vehicle is not covered or a
P06 exception applies (except overtaking, which gives `overtakingSet`). Does NOT cover speed
limits or other lane laws. -/
-- P02: "Any trailer bus, except as provided in Section 21655.5, and any vehicle subject to the
-- provisions of Section 22406 shall be driven in the lane or lanes designated pursuant to
-- subdivision (a) whenever signs have been erected giving notice of that designation."
-- (The 21655.5 exception attaches only to the trailer bus, not to a vehicle subject to 22406.)
-- P03: "when a specific lane or lanes have not been so designated, any of those vehicles shall be
-- driven in the right-hand lane for traffic or as close as practicable to the right edge or curb."
-- P04: "If, however, a specific lane or lanes have not been designated on a divided highway having
-- four or more clearly marked lanes for traffic in one direction, any of those vehicles may also be
-- driven in the lane to the immediate left of that right-hand lane, unless otherwise prohibited
-- under this code."
-- P05: "When overtaking and passing another vehicle proceeding in the same direction, the driver
-- shall use either the designated lane, the lane to the immediate left of the right-hand lane, or
-- the right-hand lane for traffic as permitted under this code."
-- P06: "This subdivision does not apply to a driver who is preparing for a left- or right-hand turn
-- or who is entering into or exiting from a highway or to a driver who must necessarily drive in a
-- lane other than the right-hand lane to continue on his or her intended route."
-- Reading chosen: the P06 exemption removes the whole subdivision, so an exempt driver is
-- unrestricted even while overtaking (see the open points above).
def laneRule (c : Case) : LaneRule :=
  let covered := c.subjectTo22406 || (c.isTrailerBus && !c.exceptedBy21655_5)
  let exempt := c.preparingToTurn || c.enteringOrExiting || c.mustUseOtherLaneForRoute
  if !covered then LaneRule.unrestricted
  else if exempt then LaneRule.unrestricted
  else if c.overtaking then LaneRule.overtakingSet
  else if c.designatedLaneWithSigns then LaneRule.designatedLaneOnly
  else if c.dividedHighway && decide (c.lanesInDirection ≥ 4) && !c.leftAdjacentLaneProhibited then
    LaneRule.rightLaneOrRightEdgeOrAdjacentLeft
  else LaneRule.rightLaneOrRightEdge

#guard laneRule { } = LaneRule.unrestricted
#guard laneRule { subjectTo22406 := true } = LaneRule.rightLaneOrRightEdge
#guard laneRule { isTrailerBus := true } = LaneRule.rightLaneOrRightEdge
#guard laneRule { isTrailerBus := true, exceptedBy21655_5 := true } = LaneRule.unrestricted
#guard laneRule { isTrailerBus := true, exceptedBy21655_5 := true, subjectTo22406 := true } = LaneRule.rightLaneOrRightEdge
#guard laneRule { subjectTo22406 := true, designatedLaneWithSigns := true } = LaneRule.designatedLaneOnly
#guard laneRule { subjectTo22406 := true, dividedHighway := true, lanesInDirection := 4 } = LaneRule.rightLaneOrRightEdgeOrAdjacentLeft
#guard laneRule { subjectTo22406 := true, dividedHighway := true, lanesInDirection := 3 } = LaneRule.rightLaneOrRightEdge
#guard laneRule { subjectTo22406 := true, dividedHighway := false, lanesInDirection := 5 } = LaneRule.rightLaneOrRightEdge
#guard laneRule { subjectTo22406 := true, dividedHighway := true, lanesInDirection := 5, leftAdjacentLaneProhibited := true } = LaneRule.rightLaneOrRightEdge
#guard laneRule { subjectTo22406 := true, dividedHighway := true, lanesInDirection := 4, designatedLaneWithSigns := true } = LaneRule.designatedLaneOnly
#guard laneRule { subjectTo22406 := true, overtaking := true } = LaneRule.overtakingSet
#guard laneRule { overtaking := true } = LaneRule.unrestricted
#guard laneRule { subjectTo22406 := true, preparingToTurn := true } = LaneRule.unrestricted
#guard laneRule { subjectTo22406 := true, enteringOrExiting := true, designatedLaneWithSigns := true } = LaneRule.unrestricted
#guard laneRule { subjectTo22406 := true, mustUseOtherLaneForRoute := true } = LaneRule.unrestricted
#guard laneRule { subjectTo22406 := true, preparingToTurn := true, overtaking := true } = LaneRule.unrestricted

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary vehicle (P02): not trailer bus nor subject to 22406
#guard (laneRule {} == LaneRule.unrestricted)

-- 22406 vehicle, designated lane with signs (P02): must use designated lane
#guard (laneRule {subjectTo22406 := true, designatedLaneWithSigns := true} == LaneRule.designatedLaneOnly)

-- trailer bus, designated lane with signs (P02): trailer bus must use designated lane
#guard (laneRule {isTrailerBus := true, designatedLaneWithSigns := true} == LaneRule.designatedLaneOnly)

-- trailer bus excepted by 21655.5 (P02): except as provided in 21655.5
#guard (laneRule {isTrailerBus := true, exceptedBy21655_5 := true, designatedLaneWithSigns := true} == LaneRule.unrestricted)

-- excepted trailer bus also subject to 22406 (P02): covered as a 22406 vehicle
#guard (laneRule {isTrailerBus := true, exceptedBy21655_5 := true, subjectTo22406 := true, designatedLaneWithSigns := true} == LaneRule.designatedLaneOnly)

-- no designation, single lane (P03): right-hand lane or right edge
#guard (laneRule {subjectTo22406 := true} == LaneRule.rightLaneOrRightEdge)

-- divided, 3 lanes (P03 P04): one under four lanes
#guard (laneRule {subjectTo22406 := true, dividedHighway := true, lanesInDirection := 3} == LaneRule.rightLaneOrRightEdge)

-- divided, 4 lanes (P04): four or more lanes on divided highway
#guard (laneRule {subjectTo22406 := true, dividedHighway := true, lanesInDirection := 4} == LaneRule.rightLaneOrRightEdgeOrAdjacentLeft)

-- divided, 5 lanes trailer bus (P04): five lanes, divided
#guard (laneRule {isTrailerBus := true, dividedHighway := true, lanesInDirection := 5} == LaneRule.rightLaneOrRightEdgeOrAdjacentLeft)

-- not divided, 4 lanes (P03 P04): must be a divided highway
#guard (laneRule {subjectTo22406 := true, dividedHighway := false, lanesInDirection := 4} == LaneRule.rightLaneOrRightEdge)

-- divided 4 lanes, left lane prohibited (P04): unless otherwise prohibited
#guard (laneRule {subjectTo22406 := true, dividedHighway := true, lanesInDirection := 4, leftAdjacentLaneProhibited := true} == LaneRule.rightLaneOrRightEdge)

-- divided 4 lanes but designated (P02 P04): P04 only when no lane designated
#guard (laneRule {subjectTo22406 := true, dividedHighway := true, lanesInDirection := 4, designatedLaneWithSigns := true} == LaneRule.designatedLaneOnly)

-- overtaking, no designation (P05): overtaking rule
#guard (laneRule {subjectTo22406 := true, overtaking := true} == LaneRule.overtakingSet)

-- overtaking, designated lane (P05): overtaking may use designated, adjacent left or right lane
#guard (laneRule {subjectTo22406 := true, designatedLaneWithSigns := true, overtaking := true} == LaneRule.overtakingSet)

-- overtaking, uncovered vehicle (P02 P05): vehicle not covered
#guard (laneRule {overtaking := true} == LaneRule.unrestricted)

-- preparing to turn (P06): subdivision does not apply
#guard (laneRule {subjectTo22406 := true, preparingToTurn := true} == LaneRule.unrestricted)

-- entering or exiting (P06): subdivision does not apply
#guard (laneRule {subjectTo22406 := true, enteringOrExiting := true} == LaneRule.unrestricted)

-- must use other lane for route (P06): subdivision does not apply
#guard (laneRule {isTrailerBus := true, mustUseOtherLaneForRoute := true} == LaneRule.unrestricted)

-- turning, designated lane (P02 P06): P06 exempts from all of subdivision (b)
#guard (laneRule {subjectTo22406 := true, designatedLaneWithSigns := true, preparingToTurn := true} == LaneRule.unrestricted)

end CaliforniaLaw.VEH.S21655
