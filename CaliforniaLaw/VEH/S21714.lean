/-!
# Vehicle Code § 21714

Status: **passed**

## The law

Stats. 2008, Ch. 672, Sec. 2 (AB 2272, 2007-08 session). In force from 2009-01-01.

**P01** The driver of a vehicle described in subdivision (f) of Section 27803 shall not operate the vehicle in either of the following areas:

**P02** (a) On, or immediately adjacent to, the striping or other markers designating adjacent traffic lanes.

**P03** (b) Between two or more vehicles that are traveling in adjacent traffic lanes.
-/

/-!
## Choices made where the text is open

- The two areas (a) and (b) are read as alternatives ("either of the following"), so being in either one is prohibited.
-/

/-!
## Points a checker marked as unclear or missing

- whether a vehicle is one described in Section 27803(f) is taken as a given Bool; this section does not define it.
-/

namespace CaliforniaLaw.VEH.S21714

/-- Facts about where a driver operates a vehicle (P01-P03). -/
structure Case where
  /-- True if the vehicle is one described in Vehicle Code 27803(f) (question left to that section) (P01). -/
  isSection27803fVehicle : Bool := false
  /-- True if the vehicle is operated on, or immediately adjacent to, the striping or other markers designating adjacent traffic lanes (P02). -/
  onOrAdjacentToLaneMarkers : Bool := false
  /-- True if the vehicle is operated between two or more vehicles traveling in adjacent traffic lanes (P03). -/
  betweenVehiclesInAdjacentLanes : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver's operation of the vehicle is prohibited by this section. Does NOT cover penalties. -/
-- "The driver of a vehicle described in subdivision (f) of Section 27803 shall not operate the vehicle
-- in either of the following areas: (a) On, or immediately adjacent to, the striping or other markers
-- designating adjacent traffic lanes. (b) Between two or more vehicles that are traveling in adjacent traffic lanes."
def operationProhibited (c : Case) : Bool :=
  c.isSection27803fVehicle && (c.onOrAdjacentToLaneMarkers || c.betweenVehiclesInAdjacentLanes)

#guard operationProhibited { isSection27803fVehicle := true, onOrAdjacentToLaneMarkers := true } == true
#guard operationProhibited { isSection27803fVehicle := true, betweenVehiclesInAdjacentLanes := true } == true
#guard operationProhibited { isSection27803fVehicle := true, onOrAdjacentToLaneMarkers := true, betweenVehiclesInAdjacentLanes := true } == true
#guard operationProhibited { isSection27803fVehicle := true } == false
#guard operationProhibited { onOrAdjacentToLaneMarkers := true } == false
#guard operationProhibited { betweenVehiclesInAdjacentLanes := true } == false
#guard operationProhibited {} == false
#guard operationProhibited { onOrAdjacentToLaneMarkers := true, betweenVehiclesInAdjacentLanes := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- covered vehicle on lane markers (P01 P02): area (a)
#guard (operationProhibited { isSection27803fVehicle := true, onOrAdjacentToLaneMarkers := true } == true)

-- covered vehicle between vehicles (P01 P03): area (b)
#guard (operationProhibited { isSection27803fVehicle := true, betweenVehiclesInAdjacentLanes := true } == true)

-- covered vehicle in both areas (P01 P02 P03): either area suffices
#guard (operationProhibited { isSection27803fVehicle := true, onOrAdjacentToLaneMarkers := true, betweenVehiclesInAdjacentLanes := true } == true)

-- covered vehicle in neither area (P01): not in a listed area
#guard (operationProhibited { isSection27803fVehicle := true } == false)

-- other vehicle on lane markers (P01): only 27803(f) vehicles
#guard (operationProhibited { onOrAdjacentToLaneMarkers := true } == false)

-- other vehicle between vehicles (P01): only 27803(f) vehicles
#guard (operationProhibited { betweenVehiclesInAdjacentLanes := true } == false)

-- other vehicle in both areas (P01): only 27803(f) vehicles
#guard (operationProhibited { onOrAdjacentToLaneMarkers := true, betweenVehiclesInAdjacentLanes := true } == false)

-- all false (P01): nothing applies
#guard (operationProhibited {} == false)

-- covered on markers, explicit not between (P01 P02): area (a) alone
#guard (operationProhibited { isSection27803fVehicle := true, onOrAdjacentToLaneMarkers := true, betweenVehiclesInAdjacentLanes := false } == true)

-- covered between, explicit not on markers (P01 P03): area (b) alone
#guard (operationProhibited { isSection27803fVehicle := true, onOrAdjacentToLaneMarkers := false, betweenVehiclesInAdjacentLanes := true } == true)

-- covered, explicit neither (P01): not in a listed area
#guard (operationProhibited { isSection27803fVehicle := true, onOrAdjacentToLaneMarkers := false, betweenVehiclesInAdjacentLanes := false } == false)

-- explicit non-covered both (P01): only 27803(f) vehicles
#guard (operationProhibited { isSection27803fVehicle := false, onOrAdjacentToLaneMarkers := true, betweenVehiclesInAdjacentLanes := true } == false)

end CaliforniaLaw.VEH.S21714
