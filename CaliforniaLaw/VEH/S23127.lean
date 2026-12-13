/-!
# Vehicle Code § 23127

Status: **passed**

## The law

Stats. 1973, Ch. 951. In force from between 1973-01-01 and 1975-01-01 (exact day not in files).

**P01** No person shall operate an unauthorized motor vehicle on any state, county, city, private, or district hiking or horseback riding trail or bicycle path that is clearly marked by an authorized agent or owner with signs at all entrances and exits and at intervals of not more than one mile indicating no unauthorized motor vehicles are permitted on the hiking or horseback riding trail or bicycle path, except bicycle paths which are contiguous or adjacent to a roadway dedicated solely to motor vehicle use.

**P02** For the purpose of this section “unauthorized motor vehicle” means any motor vehicle that is driven upon a hiking or horseback riding trail or bicycle path without the written permission of an agent or the owner of the trail or path.

**P03** This section does not apply to the operation of an authorized emergency or maintenance vehicle on a hiking or horseback riding trail or bicycle path whenever necessary in furtherance of the purpose for which the vehicle has been classed as an authorized emergency vehicle.

**P04** Any person who violates this section is guilty of a misdemeanor.
-/

/-!
## Choices made where the text is open

- P03 exempts "an authorized emergency or maintenance vehicle ... whenever necessary in furtherance of the purpose for which the vehicle has been classed as an authorized emergency vehicle". Does the necessity test apply to maintenance vehicles too? I assumed yes, since the text mentions only emergency classification.
- "At intervals of not more than one mile": I treated exactly 5280 feet as allowed and 5281 as too far.
- The "except" for bicycle paths next to motor-vehicle-only roadways is applied to bicycle paths only, not to hiking or horseback trails.
- Does the operator's knowledge of the signs matter? The text is silent, so I did not require it.
- Written permission is treated as a fact the driver has; who may grant it is not modelled.
- A maintenance (not emergency) vehicle: P03's "necessary in furtherance of the purpose for which the vehicle has been classed as an authorized emergency vehicle" fits maintenance vehicles poorly; no separate case.
-/

/-!
## Points a checker marked as unclear or missing

- P03 - the 'whenever necessary in furtherance of the purpose for which the vehicle has been classed as an authorized emergency vehicle' condition is also applied to maintenance vehicles. The text attaches that clause to the whole exemption, so this is a fair reading, though it is awkward for maintenance vehicles.
-/

namespace CaliforniaLaw.VEH.S23127

/-- Kind of way on which the vehicle was operated (P01). -/
inductive WayKind where
  /-- A state, county, city, private, or district hiking or horseback riding trail. -/
  | hikingOrHorsebackTrail
  /-- A state, county, city, private, or district bicycle path. -/
  | bicyclePath
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one operation of a motor vehicle on a way. -/
structure Case where
  /-- The vehicle is a motor vehicle (P01). -/
  isMotorVehicle : Bool := true
  /-- Kind of way operated on (P01). -/
  way : WayKind := WayKind.other
  /-- Signs placed by an authorized agent or the owner at all entrances and exits (P01). -/
  signsAtAllEntrancesAndExits : Bool := false
  /-- Largest gap in feet between signs along the way (one mile is 5280 feet); 0 if no gap (P01). -/
  largestSignGapFeet : Nat := 0
  /-- The signs indicate that no unauthorized motor vehicles are permitted (P01). -/
  signsSayNoUnauthorizedMotorVehicles : Bool := false
  /-- The way is a bicycle path contiguous or adjacent to a roadway dedicated solely to motor vehicle use (P01). -/
  bicyclePathAdjacentToMotorVehicleOnlyRoadway : Bool := false
  /-- The driver has written permission from an agent or the owner of the trail or path (P02). -/
  hasWrittenPermission : Bool := false
  /-- The vehicle is an authorized emergency or maintenance vehicle (P03). -/
  isEmergencyOrMaintenanceVehicle : Bool := false
  /-- The operation was necessary in furtherance of the purpose for which the vehicle is classed as an authorized emergency vehicle (P03). -/
  operationNecessaryForVehiclePurpose : Bool := false
  deriving DecidableEq, Repr

/-- True if the operator violates this section and so is guilty of a misdemeanor (P01-P04). Does not cover penalties or other laws. -/
-- P01: "No person shall operate an unauthorized motor vehicle on any ... hiking or horseback riding
-- trail or bicycle path that is clearly marked ... with signs at all entrances and exits and at
-- intervals of not more than one mile indicating no unauthorized motor vehicles are permitted ...,
-- except bicycle paths which are contiguous or adjacent to a roadway dedicated solely to motor
-- vehicle use." The "except" attaches to bicycle paths only. Gap of exactly one mile (5280 ft) counts.
-- P02: "'unauthorized motor vehicle' means any motor vehicle that is driven upon a ... trail or ...
-- path without the written permission of an agent or the owner of the trail or path."
-- P03: "This section does not apply to the operation of an authorized emergency or maintenance vehicle
-- ... whenever necessary in furtherance of the purpose for which the vehicle has been classed as an
-- authorized emergency vehicle." Necessity is required for maintenance vehicles too (see the open points above).
-- P04: "Any person who violates this section is guilty of a misdemeanor."
def isGuiltyOfMisdemeanor (c : Case) : Bool :=
  let wayCovered :=
    match c.way with
    | WayKind.hikingOrHorsebackTrail => true
    | WayKind.bicyclePath => !c.bicyclePathAdjacentToMotorVehicleOnlyRoadway
    | WayKind.other => false
  let marked := c.signsAtAllEntrancesAndExits
    && decide (c.largestSignGapFeet ≤ 5280)
    && c.signsSayNoUnauthorizedMotorVehicles
  let unauthorized := c.isMotorVehicle && !c.hasWrittenPermission
  let exempt := c.isEmergencyOrMaintenanceVehicle && c.operationNecessaryForVehiclePurpose
  wayCovered && marked && unauthorized && !exempt

def markedTrail : Case :=
  { way := WayKind.hikingOrHorsebackTrail, signsAtAllEntrancesAndExits := true,
    signsSayNoUnauthorizedMotorVehicles := true }

#guard isGuiltyOfMisdemeanor markedTrail = true
#guard isGuiltyOfMisdemeanor { markedTrail with largestSignGapFeet := 5280 } = true
#guard isGuiltyOfMisdemeanor { markedTrail with largestSignGapFeet := 5281 } = false
#guard isGuiltyOfMisdemeanor { markedTrail with largestSignGapFeet := 5279 } = true
#guard isGuiltyOfMisdemeanor { markedTrail with signsAtAllEntrancesAndExits := false } = false
#guard isGuiltyOfMisdemeanor { markedTrail with signsSayNoUnauthorizedMotorVehicles := false } = false
#guard isGuiltyOfMisdemeanor { markedTrail with hasWrittenPermission := true } = false
#guard isGuiltyOfMisdemeanor { markedTrail with isMotorVehicle := false } = false
#guard isGuiltyOfMisdemeanor { markedTrail with way := WayKind.bicyclePath } = true
#guard isGuiltyOfMisdemeanor { markedTrail with way := WayKind.bicyclePath, bicyclePathAdjacentToMotorVehicleOnlyRoadway := true } = false
#guard isGuiltyOfMisdemeanor { markedTrail with bicyclePathAdjacentToMotorVehicleOnlyRoadway := true } = true
#guard isGuiltyOfMisdemeanor { markedTrail with way := WayKind.other } = false
#guard isGuiltyOfMisdemeanor { markedTrail with isEmergencyOrMaintenanceVehicle := true, operationNecessaryForVehiclePurpose := true } = false
#guard isGuiltyOfMisdemeanor { markedTrail with isEmergencyOrMaintenanceVehicle := true, operationNecessaryForVehiclePurpose := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- trail, signs one mile apart (P01 P02 P04): not more than one mile includes exactly 5280 feet
#guard (isGuiltyOfMisdemeanor {way := WayKind.hikingOrHorsebackTrail, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 5280, signsSayNoUnauthorizedMotorVehicles := true} == true)

-- gap 5281 feet (P01): intervals more than one mile, not clearly marked as required
#guard (isGuiltyOfMisdemeanor {way := WayKind.hikingOrHorsebackTrail, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 5281, signsSayNoUnauthorizedMotorVehicles := true} == false)

-- gap 5279 feet (P01): under one mile
#guard (isGuiltyOfMisdemeanor {way := WayKind.hikingOrHorsebackTrail, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 5279, signsSayNoUnauthorizedMotorVehicles := true} == true)

-- other way (P01): only trails and bicycle paths
#guard (isGuiltyOfMisdemeanor {way := WayKind.other, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 100, signsSayNoUnauthorizedMotorVehicles := true} == false)

-- bicycle path not adjacent to roadway (P01): bicycle path is covered
#guard (isGuiltyOfMisdemeanor {way := WayKind.bicyclePath, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 1000, signsSayNoUnauthorizedMotorVehicles := true} == true)

-- bicycle path adjacent to motor-vehicle-only roadway (P01): P01 excepts such bicycle paths
#guard (isGuiltyOfMisdemeanor {way := WayKind.bicyclePath, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 1000, signsSayNoUnauthorizedMotorVehicles := true, bicyclePathAdjacentToMotorVehicleOnlyRoadway := true} == false)

-- written permission (P02): not an unauthorized motor vehicle
#guard (isGuiltyOfMisdemeanor {way := WayKind.hikingOrHorsebackTrail, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 1000, signsSayNoUnauthorizedMotorVehicles := true, hasWrittenPermission := true} == false)

-- signs missing at some entrance (P01): signs required at all entrances and exits
#guard (isGuiltyOfMisdemeanor {way := WayKind.hikingOrHorsebackTrail, signsAtAllEntrancesAndExits := false, largestSignGapFeet := 1000, signsSayNoUnauthorizedMotorVehicles := true} == false)

-- signs don't say no unauthorized vehicles (P01): signs must so indicate
#guard (isGuiltyOfMisdemeanor {way := WayKind.hikingOrHorsebackTrail, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 1000, signsSayNoUnauthorizedMotorVehicles := false} == false)

-- not a motor vehicle (P01): only motor vehicles
#guard (isGuiltyOfMisdemeanor {isMotorVehicle := false, way := WayKind.hikingOrHorsebackTrail, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 1000, signsSayNoUnauthorizedMotorVehicles := true} == false)

-- emergency vehicle when necessary (P03): P03 exception
#guard (isGuiltyOfMisdemeanor {way := WayKind.hikingOrHorsebackTrail, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 1000, signsSayNoUnauthorizedMotorVehicles := true, isEmergencyOrMaintenanceVehicle := true, operationNecessaryForVehiclePurpose := true} == false)

-- emergency vehicle not necessary (P03): P03 only when necessary
#guard (isGuiltyOfMisdemeanor {way := WayKind.hikingOrHorsebackTrail, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 1000, signsSayNoUnauthorizedMotorVehicles := true, isEmergencyOrMaintenanceVehicle := true, operationNecessaryForVehiclePurpose := false} == true)

-- bicycle path, gap 5281 (P01): intervals over one mile
#guard (isGuiltyOfMisdemeanor {way := WayKind.bicyclePath, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 5281, signsSayNoUnauthorizedMotorVehicles := true} == false)

-- no gap (P01): within one mile
#guard (isGuiltyOfMisdemeanor {way := WayKind.bicyclePath, signsAtAllEntrancesAndExits := true, largestSignGapFeet := 0, signsSayNoUnauthorizedMotorVehicles := true} == true)

end CaliforniaLaw.VEH.S23127
