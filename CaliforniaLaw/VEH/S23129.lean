/-!
# Vehicle Code § 23129

Status: **passed**

## The law

Stats. 1972, Ch. 432. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** No person shall drive a motor vehicle upon which is mounted a camper containing any passengers unless there is at least one unobstructed exit capable of being opened from both the interior and exterior of such camper.
-/

/-!
## Choices made where the text is open

- "Unobstructed exit capable of being opened from both the interior and exterior" is read as one single exit that meets both tests (as the header counts it), not one exit openable from inside and a different one from outside. Please confirm.
- "Containing any passengers" is read as one or more passengers.
-/

namespace CaliforniaLaw.VEH.S23129

/-- Facts about one person driving a motor vehicle (P01). -/
structure Case where
  /-- The person is driving a motor vehicle (P01). -/
  drivingMotorVehicle : Bool := false
  /-- A camper is mounted upon the motor vehicle being driven (P01). -/
  camperMounted : Bool := false
  /-- Number of passengers inside the camper while it is being driven (P01). -/
  passengersInCamper : Nat := 0
  /-- Number of exits of the camper that are unobstructed AND capable of being opened from both the interior and the exterior (P01). -/
  unobstructedBothSideExits : Nat := 0
  deriving DecidableEq, Repr

/-- True when the driver violates the section: driving with a camper mounted that contains at least one passenger while no unobstructed exit openable from both inside and outside exists. Does not cover penalties. -/
/- "No person shall drive a motor vehicle upon which is mounted a camper containing any passengers unless
   there is at least one unobstructed exit capable of being opened from both the interior and exterior of
   such camper." -/
def violates (c : Case) : Bool :=
  c.drivingMotorVehicle && c.camperMounted && decide (0 < c.passengersInCamper) &&
    decide (c.unobstructedBothSideExits = 0)

#guard violates {} == false
#guard violates { drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 1 } == true
#guard violates { drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 0 } == false
#guard violates { drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 1, unobstructedBothSideExits := 1 } == false
#guard violates { drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 5, unobstructedBothSideExits := 0 } == true
#guard violates { drivingMotorVehicle := false, camperMounted := true, passengersInCamper := 1 } == false
#guard violates { drivingMotorVehicle := true, camperMounted := false, passengersInCamper := 1 } == false
#guard violates { drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 2, unobstructedBothSideExits := 2 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one passenger, no exit (P01): passenger and no qualifying exit
#guard (violates {drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 1, unobstructedBothSideExits := 0} == true)

-- one passenger, one exit (P01): at least one exit, exactly at limit
#guard (violates {drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 1, unobstructedBothSideExits := 1} == false)

-- one passenger, two exits (P01): more than one exit
#guard (violates {drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 1, unobstructedBothSideExits := 2} == false)

-- no passengers, no exit (P01): camper must contain passengers
#guard (violates {drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 0, unobstructedBothSideExits := 0} == false)

-- five passengers, no exit (P01): passengers and no exit
#guard (violates {drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 5, unobstructedBothSideExits := 0} == true)

-- not driving (P01): only applies to driving
#guard (violates {drivingMotorVehicle := false, camperMounted := true, passengersInCamper := 2, unobstructedBothSideExits := 0} == false)

-- no camper (P01): requires mounted camper
#guard (violates {drivingMotorVehicle := true, camperMounted := false, passengersInCamper := 2, unobstructedBothSideExits := 0} == false)

-- defaults (P01): not driving
#guard (violates {} == false)

-- ten passengers, one exit (P01): one exit suffices regardless of passenger count
#guard (violates {drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 10, unobstructedBothSideExits := 1} == false)

-- not driving, one passenger, one exit (P01): not driving and exit present
#guard (violates {drivingMotorVehicle := false, camperMounted := true, passengersInCamper := 1, unobstructedBothSideExits := 1} == false)

-- no camper, no passengers (P01): no camper
#guard (violates {drivingMotorVehicle := true, camperMounted := false, passengersInCamper := 0, unobstructedBothSideExits := 0} == false)

-- empty camper with exit (P01): no passengers and exit present
#guard (violates {drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 0, unobstructedBothSideExits := 1} == false)

-- two passengers, no exit (P01): passengers, no exit
#guard (violates {drivingMotorVehicle := true, camperMounted := true, passengersInCamper := 2, unobstructedBothSideExits := 0} == true)

end CaliforniaLaw.VEH.S23129
