/-!
# Vehicle Code § 22406

Status: **passed**

## The law

Stats. 2000, Ch. 787, Sec. 22 (SB 1404, 1999-00 session). In force from 2001-01-01.

**P01** No person may drive any of the following vehicles on a highway at a speed in excess of 55 miles per hour:

**P02** (a) A motortruck or truck tractor having three or more axles or any motortruck or truck tractor drawing any other vehicle.

**P03** (b) A passenger vehicle or bus drawing any other vehicle.

**P04** (c) A schoolbus transporting any school pupil.

**P05** (d) A farm labor vehicle when transporting passengers.

**P06** (e) A vehicle transporting explosives.

**P07** (f) A trailer bus, as defined in Section 636.
-/

/-!
## Choices made where the text is open

- Axle count in (a): read as the axles of the motortruck or truck tractor itself, not of the whole combination with what it draws.
- Whether a trailer bus (f) is also a "bus drawing any other vehicle" under (b) is left to Section 636; the rule treats (f) as a separate flag and any trailer bus as covered.
- Speed is taken as whole mph; a reading such as 55.4 is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- Whether a vehicle counts as a 'trailer bus' depends on Section 636, which is not in this section. The code reduces it to one input flag.
-/

namespace CaliforniaLaw.VEH.S22406

/-- One vehicle being driven at one moment. Speed in miles per hour. -/
structure Case where
  /-- The vehicle is being driven on a highway (P01). -/
  onHighway : Bool := true
  /-- Speed being driven, whole miles per hour (P01). -/
  speedMph : Nat := 0
  /-- The vehicle is a motortruck or truck tractor (P02). -/
  isMotortruckOrTruckTractor : Bool := false
  /-- Number of axles of the vehicle (P02). -/
  axles : Nat := 2
  /-- The vehicle is drawing any other vehicle (P02, P03). -/
  drawingAnotherVehicle : Bool := false
  /-- The vehicle is a passenger vehicle or a bus (P03). -/
  isPassengerVehicleOrBus : Bool := false
  /-- The vehicle is a schoolbus (P04). -/
  isSchoolbus : Bool := false
  /-- The vehicle is transporting at least one school pupil (P04). -/
  transportingSchoolPupil : Bool := false
  /-- The vehicle is a farm labor vehicle (P05). -/
  isFarmLaborVehicle : Bool := false
  /-- The vehicle is transporting passengers (P05). -/
  transportingPassengers : Bool := false
  /-- The vehicle is transporting explosives (P06). -/
  transportingExplosives : Bool := false
  /-- The vehicle is a trailer bus as defined in Section 636 (left to that section; one yes/no) (P07). -/
  isTrailerBus : Bool := false
  deriving DecidableEq, Repr

/-- True if driving the vehicle at this speed violates the 55 mph limit: on a highway, speed above 55, and the vehicle falls in one of the listed classes (P01 to P07). Does NOT cover other speed limits or penalties. -/
-- P01: "No person may drive any of the following vehicles on a highway at a speed in excess of 55 miles per hour:"
-- (a) "A motortruck or truck tractor having three or more axles or any motortruck or truck tractor drawing any other vehicle."
-- (b) "A passenger vehicle or bus drawing any other vehicle."
-- (c) "A schoolbus transporting any school pupil."
-- (d) "A farm labor vehicle when transporting passengers."
-- (e) "A vehicle transporting explosives."
-- (f) "A trailer bus, as defined in Section 636."
def exceeds55Limit (c : Case) : Bool :=
  c.onHighway && decide (c.speedMph > 55) &&
  ((c.isMotortruckOrTruckTractor && (decide (c.axles ≥ 3) || c.drawingAnotherVehicle)) ||
   (c.isPassengerVehicleOrBus && c.drawingAnotherVehicle) ||
   (c.isSchoolbus && c.transportingSchoolPupil) ||
   (c.isFarmLaborVehicle && c.transportingPassengers) ||
   c.transportingExplosives ||
   c.isTrailerBus)

#guard exceeds55Limit { speedMph := 56, isSchoolbus := true, transportingSchoolPupil := true }
#guard !exceeds55Limit { speedMph := 55, isSchoolbus := true, transportingSchoolPupil := true }
#guard !exceeds55Limit { speedMph := 54, isSchoolbus := true, transportingSchoolPupil := true }
#guard exceeds55Limit { speedMph := 60, isMotortruckOrTruckTractor := true, axles := 3 }
#guard !exceeds55Limit { speedMph := 60, isMotortruckOrTruckTractor := true, axles := 2 }
#guard exceeds55Limit { speedMph := 60, isMotortruckOrTruckTractor := true, axles := 2, drawingAnotherVehicle := true }
#guard exceeds55Limit { speedMph := 60, isPassengerVehicleOrBus := true, drawingAnotherVehicle := true }
#guard !exceeds55Limit { speedMph := 60, isPassengerVehicleOrBus := true }
#guard !exceeds55Limit { speedMph := 60, isSchoolbus := true }
#guard exceeds55Limit { speedMph := 56, isFarmLaborVehicle := true, transportingPassengers := true }
#guard !exceeds55Limit { speedMph := 60, isFarmLaborVehicle := true }
#guard exceeds55Limit { speedMph := 56, transportingExplosives := true }
#guard exceeds55Limit { speedMph := 56, isTrailerBus := true }
#guard !exceeds55Limit { onHighway := false, speedMph := 70, isTrailerBus := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 3-axle truck at 56 (P01 P02): three axles, over 55
#guard (exceeds55Limit {speedMph := 56, isMotortruckOrTruckTractor := true, axles := 3} == true)

-- 3-axle truck at exactly 55 (P01 P02): 55 is not in excess of 55
#guard (exceeds55Limit {speedMph := 55, isMotortruckOrTruckTractor := true, axles := 3} == false)

-- 3-axle truck at 54 (P01 P02): under 55
#guard (exceeds55Limit {speedMph := 54, isMotortruckOrTruckTractor := true, axles := 3} == false)

-- 4-axle truck at 56 (P01 P02): three or more axles
#guard (exceeds55Limit {speedMph := 56, isMotortruckOrTruckTractor := true, axles := 4} == true)

-- 2-axle truck alone at 70 (P01 P02): fewer than three axles and not drawing
#guard (exceeds55Limit {speedMph := 70, isMotortruckOrTruckTractor := true, axles := 2} == false)

-- 2-axle truck drawing at 56 (P01 P02): truck drawing another vehicle
#guard (exceeds55Limit {speedMph := 56, isMotortruckOrTruckTractor := true, axles := 2, drawingAnotherVehicle := true} == true)

-- 3-axle non-truck at 70 (P01 P02): axle rule applies only to motortrucks or truck tractors
#guard (exceeds55Limit {speedMph := 70, axles := 3} == false)

-- 3-axle truck off highway at 70 (P01 P02): limit applies on a highway
#guard (exceeds55Limit {onHighway := false, speedMph := 70, isMotortruckOrTruckTractor := true, axles := 3} == false)

-- passenger vehicle drawing at 56 (P01 P03): passenger vehicle drawing another vehicle
#guard (exceeds55Limit {speedMph := 56, isPassengerVehicleOrBus := true, drawingAnotherVehicle := true} == true)

-- passenger vehicle drawing at 55 (P01 P03): not in excess of 55
#guard (exceeds55Limit {speedMph := 55, isPassengerVehicleOrBus := true, drawingAnotherVehicle := true} == false)

-- passenger vehicle not drawing at 70 (P01 P03): not drawing anything
#guard (exceeds55Limit {speedMph := 70, isPassengerVehicleOrBus := true} == false)

-- schoolbus with pupil at 56 (P01 P04): schoolbus transporting a pupil
#guard (exceeds55Limit {speedMph := 56, isSchoolbus := true, transportingSchoolPupil := true} == true)

-- schoolbus empty at 70 (P01 P04): no pupil aboard
#guard (exceeds55Limit {speedMph := 70, isSchoolbus := true} == false)

-- farm labor vehicle with passengers at 56 (P01 P05): transporting passengers
#guard (exceeds55Limit {speedMph := 56, isFarmLaborVehicle := true, transportingPassengers := true} == true)

-- farm labor vehicle empty at 70 (P01 P05): only when transporting passengers
#guard (exceeds55Limit {speedMph := 70, isFarmLaborVehicle := true} == false)

-- explosives at 56 (P01 P06): any vehicle transporting explosives
#guard (exceeds55Limit {speedMph := 56, transportingExplosives := true} == true)

-- explosives at 55 (P01 P06): not in excess
#guard (exceeds55Limit {speedMph := 55, transportingExplosives := true} == false)

-- trailer bus at 56 (P01 P07): trailer bus listed
#guard (exceeds55Limit {speedMph := 56, isTrailerBus := true} == true)

-- ordinary car at 80 (P01): not a listed vehicle
#guard (exceeds55Limit {speedMph := 80} == false)

-- unlisted vehicle drawing at 70 (P01 P02 P03): drawing counts only for trucks, passenger vehicles or buses
#guard (exceeds55Limit {speedMph := 70, drawingAnotherVehicle := true} == false)

end CaliforniaLaw.VEH.S22406
