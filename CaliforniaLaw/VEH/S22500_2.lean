/-!
# Vehicle Code § 22500.2

Status: **passed**

## The law

Stats. 2016, Ch. 358, Sec. 1 (AB 2491, 2015-16 session). In force from 2017-01-01.

**P01** (a) A local authority may, by ordinance, prohibit a person from stopping, parking, or leaving standing a vehicle, whether attended or unattended, except if necessary to avoid conflict with other traffic or in compliance with the directions of a peace officer or official traffic control device, within 15 feet of a driveway that is used by an emergency vehicle owned or operated by a police department, ambulance service care provider, or general acute care hospital, to enter or exit a police station, ambulance service provider facility, or general acute care hospital.

**P02** This section does not apply to any vehicle owned or operated by a fire department,
police department, ambulance service provider, or general acute care hospital, if the vehicle is clearly marked as a fire department vehicle, police department vehicle, ambulance, or general acute care hospital vehicle.

**P03** (b) A local authority that enacts an ordinance pursuant to subdivision (a) shall provide appropriate curb markings or “KEEP CLEAR” pavement markings and post signs that delineate the area specified in subdivision (a).
-/

/-!
## Choices made where the text is open

- "Within 15 feet" is read as including exactly 15 feet. Is the distance measured from the driveway edge, and which edge?
- P01's "except if necessary to avoid conflict ... or in compliance with ..." sits between the verbs and "within 15 feet"; I read it as an exception to the whole prohibition.
- P03: whether the prohibition is enforceable without the curb or KEEP CLEAR markings and signs is not decided. The header says enforceability is not covered, so markingsAndSignsProvided is unused.
- P02: a vehicle owned by a listed entity that is not clearly marked is treated as still covered. Also, the P02 exemption lists "fire department" although P01's driveway list does not; a person should check.
- Whether the prohibition can be applied when the local authority has not provided markings and signs under (b); the function is documented as not covering this.
-/

/-!
## Points a checker marked as unclear or missing

- P03's duty on the local authority to provide markings and signs is recorded as a field but not used. The section does not say the prohibition depends on it.
-/

namespace CaliforniaLaw.VEH.S22500_2

/-- Facts about a vehicle stopped near a driveway (VEH 22500.2). -/
structure Case where
  /-- The local authority has enacted an ordinance under this section (P01). -/
  ordinanceEnacted : Bool := false
  /-- Distance in feet from the vehicle to the driveway (P01). -/
  distanceFeet : Nat := 0
  /-- The driveway is used by an emergency vehicle of a police department, ambulance service provider, or general acute care hospital to enter or exit its police station, ambulance facility or hospital (P01). -/
  drivewayUsedByEmergencyVehicle : Bool := false
  /-- Vehicle is stopped, parked or left standing, attended or not (P01). -/
  stoppedParkedOrStanding : Bool := true
  /-- Stopping was necessary to avoid conflict with other traffic (P01). -/
  necessaryToAvoidConflict : Bool := false
  /-- Stopping was in compliance with directions of a peace officer or official traffic control device (P01). -/
  followingOfficerOrDevice : Bool := false
  /-- Vehicle is owned or operated by a fire department, police department, ambulance service provider or general acute care hospital (P02). -/
  ownedByListedEntity : Bool := false
  /-- Vehicle is clearly marked as such a department's vehicle, ambulance or hospital vehicle (P02). -/
  clearlyMarked : Bool := false
  /-- Local authority provided curb markings or KEEP CLEAR markings and signs (P03). -/
  markingsAndSignsProvided : Bool := false
  deriving DecidableEq, Repr

/-- True iff the ordinance's prohibition applies to this vehicle: ordinance enacted, within 15 feet of a qualifying driveway, and no exception (P01, P02). Does not cover enforceability based on markings (P03). -/
-- "A local authority may, by ordinance, prohibit a person from stopping, parking, or leaving
-- standing a vehicle, whether attended or unattended, except if necessary to avoid conflict with
-- other traffic or in compliance with the directions of a peace officer or official traffic control
-- device, within 15 feet of a driveway that is used by an emergency vehicle ..."
-- "This section does not apply to any vehicle owned or operated by a fire department, police
-- department, ambulance service provider, or general acute care hospital, if the vehicle is clearly
-- marked ..."
-- "Within 15 feet" is read as distance <= 15. The P02 exemption needs both ownership and marking.
def prohibitionApplies (c : Case) : Bool :=
  c.ordinanceEnacted && decide (c.distanceFeet ≤ 15) && c.drivewayUsedByEmergencyVehicle
    && c.stoppedParkedOrStanding
    && !c.necessaryToAvoidConflict && !c.followingOfficerOrDevice
    && !(c.ownedByListedEntity && c.clearlyMarked)

#guard prohibitionApplies { ordinanceEnacted := true, drivewayUsedByEmergencyVehicle := true, distanceFeet := 15 } == true
#guard prohibitionApplies { ordinanceEnacted := true, drivewayUsedByEmergencyVehicle := true, distanceFeet := 16 } == false
#guard prohibitionApplies { ordinanceEnacted := true, drivewayUsedByEmergencyVehicle := true, distanceFeet := 14 } == true
#guard prohibitionApplies { ordinanceEnacted := false, drivewayUsedByEmergencyVehicle := true } == false
#guard prohibitionApplies { ordinanceEnacted := true, drivewayUsedByEmergencyVehicle := false } == false
#guard prohibitionApplies { ordinanceEnacted := true, drivewayUsedByEmergencyVehicle := true, necessaryToAvoidConflict := true } == false
#guard prohibitionApplies { ordinanceEnacted := true, drivewayUsedByEmergencyVehicle := true, followingOfficerOrDevice := true } == false
#guard prohibitionApplies { ordinanceEnacted := true, drivewayUsedByEmergencyVehicle := true, ownedByListedEntity := true, clearlyMarked := true } == false
#guard prohibitionApplies { ordinanceEnacted := true, drivewayUsedByEmergencyVehicle := true, ownedByListedEntity := true, clearlyMarked := false } == true
#guard prohibitionApplies { ordinanceEnacted := true, drivewayUsedByEmergencyVehicle := true, stoppedParkedOrStanding := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- parked 10 ft from qualifying driveway (P01): within 15 feet
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 10, drivewayUsedByEmergencyVehicle := true} == true)

-- exactly 15 ft (P01): 15 feet is within 15 feet
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 15, drivewayUsedByEmergencyVehicle := true} == true)

-- 14 ft (P01): within 15 feet
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 14, drivewayUsedByEmergencyVehicle := true} == true)

-- 16 ft (P01): beyond 15 feet
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 16, drivewayUsedByEmergencyVehicle := true} == false)

-- 0 ft (P01): within 15 feet
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 0, drivewayUsedByEmergencyVehicle := true} == true)

-- no ordinance (P01): only by ordinance
#guard (prohibitionApplies {ordinanceEnacted := false, distanceFeet := 5, drivewayUsedByEmergencyVehicle := true} == false)

-- driveway not used by emergency vehicle (P01): only qualifying driveways
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 5, drivewayUsedByEmergencyVehicle := false} == false)

-- not stopped (P01): only stopping, parking or standing
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 5, drivewayUsedByEmergencyVehicle := true, stoppedParkedOrStanding := false} == false)

-- avoid traffic conflict (P01): exception
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 5, drivewayUsedByEmergencyVehicle := true, necessaryToAvoidConflict := true} == false)

-- officer direction (P01): exception
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 5, drivewayUsedByEmergencyVehicle := true, followingOfficerOrDevice := true} == false)

-- listed and marked vehicle (P02): section does not apply
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 5, drivewayUsedByEmergencyVehicle := true, ownedByListedEntity := true, clearlyMarked := true} == false)

-- listed but unmarked (P02): must be clearly marked
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 5, drivewayUsedByEmergencyVehicle := true, ownedByListedEntity := true, clearlyMarked := false} == true)

-- marked but not listed owner (P02): must be owned or operated by listed entity
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 5, drivewayUsedByEmergencyVehicle := true, ownedByListedEntity := false, clearlyMarked := true} == true)

-- markings irrelevant (P01 P03): markings do not change applicability
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 5, drivewayUsedByEmergencyVehicle := true, markingsAndSignsProvided := true} == true)

-- listed marked vehicle at 16 ft (P01 P02): both fail
#guard (prohibitionApplies {ordinanceEnacted := true, distanceFeet := 16, drivewayUsedByEmergencyVehicle := true, ownedByListedEntity := true, clearlyMarked := true} == false)

end CaliforniaLaw.VEH.S22500_2
