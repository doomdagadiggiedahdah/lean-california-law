/-!
# Vehicle Code § 21761

Status: **passed**

## The law

Stats. 2018, Ch. 710, Sec. 1 (AB 2115, 2017-18 session). In force from 2020-01-01.

**P01** (a) The driver of a vehicle on a public street or highway approaching and overtaking a stopped waste service vehicle shall make a lane change into an available lane adjacent to the waste service vehicle and shall pass at a safe distance without interfering with the safe operation of the waste service vehicle, with due regard for safety and traffic conditions, if practicable and not prohibited by law.

**P02** (b) If the maneuver described in subdivision (a) would be unsafe or impractical, a driver approaching and overtaking a stopped waste service vehicle shall slow to a reasonable and prudent speed that is safe for existing weather, road, and vehicular or pedestrian traffic conditions.

**P03** (c) For purposes of this section, “waste service vehicle” means a refuse collection vehicle, including a vehicle collecting recyclables or yard waste that is used for curbside collection, and sewer and catch basin maintenance vehicles.

**P04** (d) The requirements in subdivisions (a) and (b) apply when both of the following circumstances exist:

**P05** (1) The waste service vehicle is readily identifiable as a waste service vehicle based on the vehicle configuration or markings on the vehicle.

**P06** (2) The waste service vehicle displays flashing amber lights.

**P07** (e) Subdivisions (a) and (b) do not apply to a waste service vehicle that is located on a private driveway or highway, when the waste service vehicle is not adjacent to the street or highway, or is
separated from the street or highway by a protective physical barrier.

**P08** (f) This section shall be operative on and after January 1, 2020.
-/

/-!
## Choices made where the text is open

- P01 "if practicable and not prohibited by law" and P02 "unsafe or impractical": I treat the lane change duty as applying only when an adjacent lane is available, the change is practicable and lawful, and it is safe; otherwise the slow-down duty. Whether "practicable" and "safe and practical" are the same test is for a court.
- P07 "private driveway or highway, when the waste service vehicle is not adjacent to the street or highway, or is separated ... by a protective physical barrier": "or highway" and the grouping of "when ... not adjacent, or ... barrier" are unclear. The header folds this into one fact; I treat it as an exclusion when true.
- P03 "including a vehicle collecting recyclables or yard waste that is used for curbside collection": whether a non-curbside recycling vehicle counts is unclear; the header has only the two kinds.
- The section does not say whether the driver must also slow while making the lane change; only the two alternatives are modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P07 is grammatically ambiguous. The code reads it as 'on a private driveway/highway AND (not adjacent OR separated by a barrier)'; another reading treats each clause as an independent exclusion.
- If the lane change is safe and practicable but prohibited by law, (a) does not apply and (b) literally covers only 'unsafe or impractical'. The code assigns slowDown, which is a reasonable reading.
- There is no date fact. The function is documented as applying on and after 2020-01-01 (P08), so pre-2020 events cannot be represented.
-/

namespace CaliforniaLaw.VEH.S21761

/-- Kind of vehicle ahead (P03). -/
inductive VehicleKind where
  /-- Refuse collection vehicle, including curbside recyclables or yard waste collection. -/
  | refuseCollection
  /-- Sewer or catch basin maintenance vehicle. -/
  | sewerOrCatchBasin
  /-- Any other vehicle. -/
  | other
  deriving DecidableEq, Repr

/-- What the driver must do (P01-P02). -/
inductive Duty where
  /-- Section imposes no duty. -/
  | none
  /-- Make a lane change into an available adjacent lane and pass at a safe distance. -/
  | changeLaneAndPass
  /-- Slow to a reasonable and prudent speed safe for conditions. -/
  | slowDown
  deriving DecidableEq, Repr

/-- Facts about one driver approaching a vehicle (VEH 21761). -/
structure Case where
  /-- P01: driver is on a public street or highway approaching and overtaking the vehicle. -/
  approachingAndOvertaking : Bool := true
  /-- P01: the vehicle is stopped. -/
  vehicleStopped : Bool := false
  /-- P03: kind of vehicle. -/
  vehicleKind : VehicleKind := VehicleKind.other
  /-- P05: the vehicle is readily identifiable as a waste service vehicle by configuration or markings. -/
  readilyIdentifiable : Bool := false
  /-- P06: the vehicle displays flashing amber lights. -/
  flashingAmberLights : Bool := false
  /-- P07: the vehicle is on a private driveway or highway, and either not adjacent to the street or separated from it by a protective physical barrier. -/
  onPrivateRoadNotAdjacentOrBarrier : Bool := false
  /-- P01: an available lane adjacent to the vehicle exists. -/
  adjacentLaneAvailable : Bool := false
  /-- P01: a lane change and safe pass is practicable and not prohibited by law. -/
  laneChangePracticableAndLawful : Bool := false
  /-- P02: the lane-change maneuver is safe and practical given traffic and conditions. -/
  maneuverSafe : Bool := false
  deriving DecidableEq, Repr

/-- The driver's duty under this section on and after 2020-01-01: `changeLaneAndPass` if covered and the lane change is available, practicable and safe; `slowDown` if covered and it is not; `none` if the section does not apply. Does NOT cover other traffic laws or penalties. -/
-- "(a) The driver ... approaching and overtaking a stopped waste service vehicle shall make a lane change into an
-- available lane adjacent ... if practicable and not prohibited by law. (b) If the maneuver described in subdivision (a)
-- would be unsafe or impractical, a driver ... shall slow to a reasonable and prudent speed ..."
-- "(d) The requirements ... apply when both of the following circumstances exist: (1) readily identifiable ... (2) flashing amber lights."
-- "(e) Subdivisions (a) and (b) do not apply to a waste service vehicle that is located on a private driveway or highway ..."
-- Reading: all of (d)(1), (d)(2), stopped, waste vehicle kind, and not excluded by (e) are needed to be covered.
def driverDuty (c : Case) : Duty :=
  let covered : Bool :=
    c.approachingAndOvertaking && c.vehicleStopped && (c.vehicleKind != VehicleKind.other) &&
    c.readilyIdentifiable && c.flashingAmberLights && !c.onPrivateRoadNotAdjacentOrBarrier
  if !covered then
    Duty.none
  else if c.adjacentLaneAvailable && c.laneChangePracticableAndLawful && c.maneuverSafe then
    Duty.changeLaneAndPass
  else
    Duty.slowDown

#guard driverDuty {} == Duty.none
#guard driverDuty { vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true } == Duty.slowDown
#guard driverDuty { vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := true, maneuverSafe := true } == Duty.changeLaneAndPass
#guard driverDuty { vehicleStopped := true, vehicleKind := VehicleKind.sewerOrCatchBasin, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := true, maneuverSafe := true } == Duty.changeLaneAndPass
#guard driverDuty { vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := true, maneuverSafe := false } == Duty.slowDown
#guard driverDuty { vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := false, laneChangePracticableAndLawful := true, maneuverSafe := true } == Duty.slowDown
#guard driverDuty { vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := false, maneuverSafe := true } == Duty.slowDown
#guard driverDuty { vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := false } == Duty.none
#guard driverDuty { vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := false, flashingAmberLights := true } == Duty.none
#guard driverDuty { vehicleStopped := false, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true } == Duty.none
#guard driverDuty { vehicleStopped := true, vehicleKind := VehicleKind.other, readilyIdentifiable := true, flashingAmberLights := true } == Duty.none
#guard driverDuty { vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true, onPrivateRoadNotAdjacentOrBarrier := true } == Duty.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- refuse truck, lane available (P01 P03 P04 P05 P06): covered and lane change possible
#guard (driverDuty {vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := true, maneuverSafe := true} == Duty.changeLaneAndPass)

-- sewer truck, lane available (P01 P03): sewer maintenance vehicles are waste service vehicles
#guard (driverDuty {vehicleStopped := true, vehicleKind := VehicleKind.sewerOrCatchBasin, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := true, maneuverSafe := true} == Duty.changeLaneAndPass)

-- unsafe maneuver (P02): maneuver unsafe: slow down
#guard (driverDuty {vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := true, maneuverSafe := false} == Duty.slowDown)

-- no adjacent lane (P01 P02): no available lane
#guard (driverDuty {vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := false, laneChangePracticableAndLawful := true, maneuverSafe := true} == Duty.slowDown)

-- lane change prohibited (P01 P02): not practicable/lawful
#guard (driverDuty {vehicleStopped := true, vehicleKind := VehicleKind.sewerOrCatchBasin, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := false, maneuverSafe := true} == Duty.slowDown)

-- other vehicle (P03): not a waste service vehicle
#guard (driverDuty {vehicleStopped := true, vehicleKind := VehicleKind.other, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := true, maneuverSafe := true} == Duty.none)

-- not stopped (P01): applies to stopped vehicles
#guard (driverDuty {vehicleStopped := false, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := true, maneuverSafe := true} == Duty.none)

-- no amber lights (P04 P06): both circumstances required
#guard (driverDuty {vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := false, adjacentLaneAvailable := true, laneChangePracticableAndLawful := true, maneuverSafe := true} == Duty.none)

-- not identifiable (P04 P05): both circumstances required
#guard (driverDuty {vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := false, flashingAmberLights := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := true, maneuverSafe := true} == Duty.none)

-- not identifiable, unsafe (P04 P05 P02): slow-down duty also needs both circumstances
#guard (driverDuty {vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := false, flashingAmberLights := true} == Duty.none)

-- private road with barrier (P07): exclusion
#guard (driverDuty {vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true, onPrivateRoadNotAdjacentOrBarrier := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := true, maneuverSafe := true} == Duty.none)

-- private road, would be slow down (P07): exclusion covers (b) too
#guard (driverDuty {vehicleStopped := true, vehicleKind := VehicleKind.sewerOrCatchBasin, readilyIdentifiable := true, flashingAmberLights := true, onPrivateRoadNotAdjacentOrBarrier := true} == Duty.none)

-- not approaching (P01): only drivers approaching and overtaking
#guard (driverDuty {approachingAndOvertaking := false, vehicleStopped := true, vehicleKind := VehicleKind.refuseCollection, readilyIdentifiable := true, flashingAmberLights := true, adjacentLaneAvailable := true, laneChangePracticableAndLawful := true, maneuverSafe := true} == Duty.none)

end CaliforniaLaw.VEH.S21761
