/-!
# Vehicle Code § 21956

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 12 (AB 2147, 2021-22 session). In force from 2023-01-01.

**P01** (a) A pedestrian shall not walk upon a roadway outside of a business or residence district otherwise than close to the pedestrian’s left-hand edge of the roadway.

**P02** (b) A pedestrian may walk close to their right-hand edge of the roadway if a crosswalk or other means of safely crossing the roadway is not available or if existing traffic or other conditions would compromise the safety of a pedestrian attempting to cross the road.

**P03** (c) (1) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, shall not stop a
pedestrian for a violation of this section unless a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power.

**P04** (2) This subdivision does not relieve a pedestrian from the duty of using due care for their safety.

**P05** (3) This subdivision does not relieve a driver of a vehicle from the duty of exercising due care for the safety of any pedestrian within the roadway.
-/

/-!
## Choices made where the text is open

- P02's right-edge permission is read as joined by "or" (either no safe crossing or conditions compromising safety is enough). Confirm.
- P02 is read as excusing only right-edge walking, not walking elsewhere on the roadway.
- Due-care duties (P04, P05) are not modelled.
- The header has no field saying whether the person stopping is a peace officer; officerMayStop does not check it.
-/

/-!
## Points a checker marked as unclear or missing

- officerMayStop requires an actual violation plus immediate danger; P03 is phrased only as a restriction, and the code's reading is fair.
- P04 and P05 (due care duties of pedestrians and drivers) are not modeled; they are not decided by this section.
-/

namespace CaliforniaLaw.VEH.S21956

/-- Where on the roadway the pedestrian walks (P01, P02). -/
inductive Position where
  /-- Close to the pedestrian's left-hand edge of the roadway. -/
  | leftEdge
  /-- Close to the pedestrian's right-hand edge of the roadway. -/
  | rightEdge
  /-- Anywhere else on the roadway. -/
  | elsewhere
  deriving DecidableEq, Repr

/-- One pedestrian on a roadway. -/
structure Case where
  /-- True if the pedestrian walks upon a roadway (P01). -/
  walkingOnRoadway : Bool := false
  /-- True if the place is outside a business or residence district (P01). -/
  outsideBusinessOrResidenceDistrict : Bool := false
  /-- Where the pedestrian walks (P01, P02). -/
  position : Position := Position.leftEdge
  /-- True if a crosswalk or other means of safely crossing the roadway is not available (P02). -/
  noSafeCrossingAvailable : Bool := false
  /-- True if existing traffic or other conditions would compromise the safety of a pedestrian attempting to cross (P02). -/
  conditionsCompromiseCrossing : Bool := false
  /-- True if a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power (P03). -/
  immediateDangerOfCollision : Bool := false
  deriving DecidableEq, Repr

/-- Whether the pedestrian violates subdivisions (a)/(b) (P01, P02). Does not cover police stops or due care duties. -/
-- P01: "A pedestrian shall not walk upon a roadway outside of a business or residence district
-- otherwise than close to the pedestrian's left-hand edge of the roadway."
-- P02: "A pedestrian may walk close to their right-hand edge of the roadway if a crosswalk or
-- other means of safely crossing the roadway is not available or if existing traffic or other
-- conditions would compromise the safety of a pedestrian attempting to cross the road."
-- Reading: the P02 permission applies only to the right edge, and either condition suffices.
def pedestrianViolates (c : Case) : Bool :=
  c.walkingOnRoadway && c.outsideBusinessOrResidenceDistrict &&
    match c.position with
    | Position.leftEdge => false
    | Position.rightEdge => !(c.noSafeCrossingAvailable || c.conditionsCompromiseCrossing)
    | Position.elsewhere => true

/-- Whether a peace officer may stop the pedestrian for a violation of this section: only if there is a violation and immediate danger of collision (P03). Does not cover stops for other reasons. -/
-- P03: "A peace officer ... shall not stop a pedestrian for a violation of this section unless a
-- reasonably careful person would realize there is an immediate danger of a collision"
def officerMayStop (c : Case) : Bool :=
  pedestrianViolates c && c.immediateDangerOfCollision

#guard pedestrianViolates { walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.rightEdge } == true
#guard pedestrianViolates { walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.leftEdge } == false
#guard pedestrianViolates { walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.elsewhere } == true
#guard pedestrianViolates { walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.rightEdge, noSafeCrossingAvailable := true } == false
#guard pedestrianViolates { walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.rightEdge, conditionsCompromiseCrossing := true } == false
#guard pedestrianViolates { walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.elsewhere, noSafeCrossingAvailable := true } == true
#guard pedestrianViolates { walkingOnRoadway := true, position := Position.elsewhere } == false
#guard pedestrianViolates { outsideBusinessOrResidenceDistrict := true, position := Position.elsewhere } == false
#guard officerMayStop { walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.elsewhere, immediateDangerOfCollision := true } == true
#guard officerMayStop { walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.elsewhere } == false
#guard officerMayStop { position := Position.leftEdge, immediateDangerOfCollision := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- left edge outside district (P01): close to left edge is required
#guard (pedestrianViolates {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.leftEdge} == false)

-- elsewhere outside district (P01): not close to left edge
#guard (pedestrianViolates {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.elsewhere} == true)

-- right edge, no excuse (P01 P02): right edge allowed only with (b) conditions
#guard (pedestrianViolates {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.rightEdge} == true)

-- right edge, no safe crossing (P02): (b) permits right edge
#guard (pedestrianViolates {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.rightEdge, noSafeCrossingAvailable := true} == false)

-- right edge, conditions compromise crossing (P02): (b) second alternative
#guard (pedestrianViolates {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.rightEdge, conditionsCompromiseCrossing := true} == false)

-- right edge, both excuses (P02): either suffices
#guard (pedestrianViolates {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.rightEdge, noSafeCrossingAvailable := true, conditionsCompromiseCrossing := true} == false)

-- elsewhere with excuses (P01 P02): (b) only allows right edge, not elsewhere
#guard (pedestrianViolates {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.elsewhere, noSafeCrossingAvailable := true, conditionsCompromiseCrossing := true} == true)

-- inside district elsewhere (P01): rule applies only outside business/residence district
#guard (pedestrianViolates {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := false, position := Position.elsewhere} == false)

-- not on roadway (P01): rule applies to walking upon roadway
#guard (pedestrianViolates {walkingOnRoadway := false, outsideBusinessOrResidenceDistrict := true, position := Position.elsewhere} == false)

-- stop: violation and danger (P03): violation plus immediate danger
#guard (officerMayStop {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.elsewhere, immediateDangerOfCollision := true} == true)

-- stop: violation without danger (P03): no stop unless immediate danger
#guard (officerMayStop {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.elsewhere} == false)

-- stop: danger but no violation (P03): no violation of this section
#guard (officerMayStop {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.leftEdge, immediateDangerOfCollision := true} == false)

-- stop: excused right edge with danger (P02 P03): (b) excuses, so no violation
#guard (officerMayStop {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.rightEdge, noSafeCrossingAvailable := true, immediateDangerOfCollision := true} == false)

-- stop: unexcused right edge with danger (P01 P03): violation plus danger
#guard (officerMayStop {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := true, position := Position.rightEdge, immediateDangerOfCollision := true} == true)

-- stop: inside district with danger (P01 P03): no violation inside district
#guard (officerMayStop {walkingOnRoadway := true, outsideBusinessOrResidenceDistrict := false, position := Position.elsewhere, immediateDangerOfCollision := true} == false)

end CaliforniaLaw.VEH.S21956
