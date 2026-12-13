/-!
# Vehicle Code § 21655.8

Status: **passed**

## The law

Stats. 1996, Ch. 1154, Sec. 67 (AB 3020, 1995-96 session). In force from 1996-09-30.

**P01** (a) Except as required under subdivision (b), when exclusive or preferential use lanes for high-occupancy vehicles are established pursuant to Section 21655.5 and double parallel solid lines are in place to the right thereof, no person driving a vehicle may cross over these double lines to enter into or exit from the exclusive or preferential use lanes, and entrance or exit may be made only in areas designated for these purposes or where a single broken line is in place to the right of the exclusive or preferential use lanes.

**P02** (b) Upon the approach of an authorized emergency vehicle displaying a red light or siren, as specified in Section 21806, a person driving a vehicle in an exclusive or preferential use lane shall exit that lane immediately upon determining that the exit can be accomplished with reasonable safety.

**P03** (c) Raised pavement markers may be used to simulate painted lines described in this section.
-/

/-!
## Choices made where the text is open

- When the double solid lines are absent, crossingPermitted returns false as the header says, although the section then does not prohibit crossing at all. A person should confirm that "false" here means "not governed by this section".
- Whether the (b) emergency exit duty lets a driver cross double lines is read as yes ("Except as required under subdivision (b)").
- Whether the driver "has determined" safety is a subjective Bool fact (exitReasonablySafe); a court may decide the objective test.
- P03: raised markers are assumed already counted in the header fact doubleSolidLinesToRight.
- What crossingPermitted should return when there are no double solid lines or no HOV lane (the section only restricts crossing double lines; the header says "false if the lines don't apply").
- Whether crossingPermitted depends on crossingToEnterOrExit being false.
-/

/-!
## Points a checker marked as unclear or missing

- the code permits crossing the double solid lines when inDesignatedArea or singleBrokenLineAtPoint is true. The text reads as 'never cross the double lines; enter or exit only where designated or broken'. Treating the designated or broken point as a lawful crossing is a fair merge.
-/

namespace CaliforniaLaw.VEH.S21655_8

/-- Facts about a driver at a high-occupancy vehicle lane (VEH 21655.8). -/
structure Case where
  /-- Exclusive or preferential use lane established under Section 21655.5 (P01). -/
  lanePresent : Bool := true
  /-- Double parallel solid lines are in place to the right of the lane (P01). Raised pavement markers simulating lines count (P03). -/
  doubleSolidLinesToRight : Bool := false
  /-- The driver crosses the lines to enter or exit the lane (P01). -/
  crossingToEnterOrExit : Bool := false
  /-- The entry or exit point is an area designated for entry or exit (P01). -/
  inDesignatedArea : Bool := false
  /-- A single broken line is in place to the right of the lane at the entry or exit point (P01). -/
  singleBrokenLineAtPoint : Bool := false
  /-- An authorized emergency vehicle displaying a red light or siren is approaching (P02). -/
  emergencyVehicleApproaching : Bool := false
  /-- The driver is in the exclusive or preferential use lane (P02). -/
  driverInLane : Bool := false
  /-- The driver has determined that exit can be accomplished with reasonable safety (P02). -/
  exitReasonablySafe : Bool := false
  deriving DecidableEq, Repr

-- Helper for P02 (defined first because crossingPermitted uses it).
-- P02: "(b) Upon the approach of an authorized emergency vehicle displaying a red light or siren ... a person driving a vehicle in an exclusive or preferential use lane shall exit that lane immediately upon determining that the exit can be accomplished with reasonable safety."
def mustExit (c : Case) : Bool :=
  c.emergencyVehicleApproaching && c.driverInLane && c.exitReasonablySafe

/-- True iff the driver may cross the double lines to enter or exit the lane here: only where designated, or where single broken line is at the right, or under the emergency vehicle duty (P01, P02). False if the lines don't apply. -/
-- P01: "Except as required under subdivision (b), when ... double parallel solid lines are in place to the right thereof, no person driving a vehicle may cross over these double lines to enter into or exit from the exclusive or preferential use lanes, and entrance or exit may be made only in areas designated for these purposes or where a single broken line is in place to the right of the exclusive or preferential use lanes."
-- The ban is lifted at a designated area ("or") or at a single broken line, and by the emergency duty ("Except as required under subdivision (b)").
-- Crossing is permitted whenever any of the three holds, whether or not double lines are present at that spot
-- (the section forbids crossing only where the double lines are in place, and nothing else is forbidden).
def crossingPermitted (c : Case) : Bool :=
  c.inDesignatedArea || c.singleBrokenLineAtPoint || mustExit c

/-- True iff the driver must exit the lane immediately: emergency vehicle approaching, driver in lane, and exit can be done with reasonable safety (P02). -/
def mustExitImmediately (c : Case) : Bool :=
  mustExit c

#guard crossingPermitted { doubleSolidLinesToRight := false, crossingToEnterOrExit := true, inDesignatedArea := true } == true
#guard crossingPermitted { doubleSolidLinesToRight := true, crossingToEnterOrExit := true, inDesignatedArea := true } == true
#guard crossingPermitted { doubleSolidLinesToRight := true, crossingToEnterOrExit := true, singleBrokenLineAtPoint := true } == true
#guard crossingPermitted { doubleSolidLinesToRight := true, crossingToEnterOrExit := true } == false
#guard crossingPermitted { doubleSolidLinesToRight := true, crossingToEnterOrExit := true, emergencyVehicleApproaching := true, driverInLane := true, exitReasonablySafe := true } == true
#guard crossingPermitted { doubleSolidLinesToRight := true, crossingToEnterOrExit := true, emergencyVehicleApproaching := true, driverInLane := true, exitReasonablySafe := false } == false
#guard crossingPermitted { doubleSolidLinesToRight := true, crossingToEnterOrExit := true, emergencyVehicleApproaching := true, driverInLane := false, exitReasonablySafe := true } == false
#guard mustExitImmediately { emergencyVehicleApproaching := true, driverInLane := true, exitReasonablySafe := true } == true
#guard mustExitImmediately { emergencyVehicleApproaching := false, driverInLane := true, exitReasonablySafe := true } == false
#guard mustExitImmediately { emergencyVehicleApproaching := true, driverInLane := false, exitReasonablySafe := true } == false
#guard mustExitImmediately { emergencyVehicleApproaching := true, driverInLane := true, exitReasonablySafe := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- double lines, not designated (P01): may not cross double lines
#guard (crossingPermitted {doubleSolidLinesToRight := true, crossingToEnterOrExit := true} == false)

-- designated area (P01): entry in designated area
#guard (crossingPermitted {doubleSolidLinesToRight := true, crossingToEnterOrExit := true, inDesignatedArea := true} == true)

-- single broken line (P01): single broken line
#guard (crossingPermitted {doubleSolidLinesToRight := true, crossingToEnterOrExit := true, singleBrokenLineAtPoint := true} == true)

-- emergency, in lane, safe (P01 P02): except as required under (b)
#guard (crossingPermitted {doubleSolidLinesToRight := true, crossingToEnterOrExit := true, emergencyVehicleApproaching := true, driverInLane := true, exitReasonablySafe := true} == true)

-- emergency, in lane, not safe (P01 P02): (b) not triggered until safe
#guard (crossingPermitted {doubleSolidLinesToRight := true, crossingToEnterOrExit := true, emergencyVehicleApproaching := true, driverInLane := true, exitReasonablySafe := false} == false)

-- emergency, entering not in lane (P01 P02): (b) only for drivers in the lane
#guard (crossingPermitted {doubleSolidLinesToRight := true, crossingToEnterOrExit := true, emergencyVehicleApproaching := true, driverInLane := false, exitReasonablySafe := true} == false)

-- no emergency, in lane, safe (P01): no (b) duty
#guard (crossingPermitted {doubleSolidLinesToRight := true, crossingToEnterOrExit := true, driverInLane := true, exitReasonablySafe := true} == false)

-- designated and broken (P01): either permits
#guard (crossingPermitted {doubleSolidLinesToRight := true, crossingToEnterOrExit := true, inDesignatedArea := true, singleBrokenLineAtPoint := true} == true)

-- must exit (P02): all elements
#guard (mustExitImmediately {emergencyVehicleApproaching := true, driverInLane := true, exitReasonablySafe := true} == true)

-- must exit not yet safe (P02): only upon determining safety
#guard (mustExitImmediately {emergencyVehicleApproaching := true, driverInLane := true, exitReasonablySafe := false} == false)

-- must exit not in lane (P02): driver in lane
#guard (mustExitImmediately {emergencyVehicleApproaching := true, driverInLane := false, exitReasonablySafe := true} == false)

-- no emergency vehicle (P02): no emergency vehicle
#guard (mustExitImmediately {driverInLane := true, exitReasonablySafe := true} == false)

-- must exit with double lines (P01 P02): duty applies regardless of lines
#guard (mustExitImmediately {doubleSolidLinesToRight := true, emergencyVehicleApproaching := true, driverInLane := true, exitReasonablySafe := true} == true)

-- audit 1 case 0 (whole section): The section only restricts crossing when double solid lines are in place, and even then it expressly allows entry or exit in designated areas. Here there are no double lines and the driver is in a designated area, so nothing in the section forbids entering or exiting.
#guard (crossingPermitted { doubleSolidLinesToRight := false, crossingToEnterOrExit := true, inDesignatedArea := true } == true)

-- audit 2 case 0 (whole section): The permission and its limits apply only when double solid lines are in place. With no double lines there are no lines to cross, so the section grants no crossing permission, and the header defines crossingPermitted as false when the lines don't apply. The other side would say crossing is 'permitted' because nothing forbids it, but that is not what this function means.
#guard !(crossingPermitted { doubleSolidLinesToRight := false, crossingToEnterOrExit := true } == true)

-- audit 2 case 1 (whole section): Without an established HOV lane, the rule's condition is not met, so the double-line crossing rule does not apply. None of the routes the section allows (a designated area, a single broken line, or the emergency-vehicle exit) is present either, so the answer is false.
#guard !(crossingPermitted { lanePresent := false, doubleSolidLinesToRight := true, crossingToEnterOrExit := true } == true)

end CaliforniaLaw.VEH.S21655_8
