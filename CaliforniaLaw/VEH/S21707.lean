/-!
# Vehicle Code § 21707

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** No motor vehicle, except an authorized emergency vehicle or a vehicle of a duly authorized member of a fire or police department, shall be operated within the block wherein an emergency situation responded to by any fire department vehicle exists, except that in the event the nearest intersection to the emergency is more than 300 feet therefrom, this section shall prohibit operation of vehicles only within 300 feet of the emergency, unless directed to do so by a member of the fire department or police department, sheriff, deputy sheriff, or member of the California Highway Patrol.

**P02** The emergency shall be deemed to have ceased to exist when the official of the fire department in charge at the scene of the emergency shall so indicate.

**P03** Officials of the fire department or police department or the Department of the California Highway Patrol who are present shall make every effort to prevent the closing off entirely of congested highway traffic passing the scene of any such emergency.
-/

/-!
## Choices made where the text is open

- "Unless directed to do so by ..." could attach only to the 300-foot clause or to the whole prohibition. I applied it to the whole prohibition.
- When the nearest intersection is more than 300 feet away, I use only the vehicle's distance (at most 300 feet) and ignore inEmergencyBlock.
- The exemption "vehicle of a duly authorized member of a fire or police department" is taken from the flag as given; no check on whether the member is on duty.
- Directed by an official: "unless directed to do so" comes right after the 300-foot exception, so it could limit only that exception or the whole prohibition. It is also unclear how it applies when the vehicle is inside the block and the intersection is near.
- Nearest intersection more than 300 feet away and vehicle within 300 feet but not "in the block": the section does not say whether the 300-foot zone still requires being within the block.
-/

/-!
## Points a checker marked as unclear or missing

- Grammatically, 'unless directed to do so' could attach only to the 300-ft clause. The code applies it to the whole prohibition, which is a fair reading.
- 'within 300 feet' is taken to include exactly 300 ft. 'More than 300 feet' correctly excludes exactly 300.
- emergencyExists folds 'responded to by any fire department vehicle' into one Bool, and 'motor vehicle' status is assumed. P03 duties of officials are not modeled.
-/

namespace CaliforniaLaw.VEH.S21707

/-- Facts about one motor vehicle near a fire-department emergency (VEH 21707). -/
structure Case where
  /-- P01: an emergency situation responded to by a fire department vehicle exists. -/
  emergencyExists : Bool := true
  /-- P02: the fire department official in charge at the scene has indicated the emergency has ended. -/
  officialIndicatedEnded : Bool := false
  /-- P01: the vehicle is an authorized emergency vehicle. -/
  isAuthorizedEmergencyVehicle : Bool := false
  /-- P01: the vehicle is the vehicle of a duly authorized member of a fire or police department. -/
  isFireOrPoliceMemberVehicle : Bool := false
  /-- P01: the vehicle is being operated within the block where the emergency is. -/
  inEmergencyBlock : Bool := false
  /-- P01: distance in feet from the emergency to the nearest intersection. -/
  nearestIntersectionFeet : Nat := 0
  /-- P01: distance in feet of the vehicle from the emergency. -/
  vehicleDistanceFeet : Nat := 0
  /-- P01: the operator was directed to operate there by a member of the fire or police department, sheriff, deputy sheriff, or CHP member. -/
  directedByOfficial : Bool := false
  deriving DecidableEq, Repr

/-- Whether operating this vehicle there is prohibited by the section (P01, P02). If the nearest intersection is more than 300 feet away, only the area within 300 feet is covered; otherwise the whole block.
It does NOT cover P03 duties of officials or any penalty. -/
/- Law (P01): "No motor vehicle, except an authorized emergency vehicle or a vehicle of a duly authorized
   member of a fire or police department, shall be operated within the block wherein an emergency
   situation responded to by any fire department vehicle exists, except that in the event the nearest
   intersection to the emergency is more than 300 feet therefrom, this section shall prohibit operation of
   vehicles only within 300 feet of the emergency, unless directed to do so by a member of the fire
   department or police department, sheriff, deputy sheriff, or member of the California Highway Patrol."
   (P02) "The emergency shall be deemed to have ceased to exist when the official of the fire department in
   charge at the scene of the emergency shall so indicate."
   Reading: "unless directed" applies to the whole prohibition. Exactly 300 feet to the intersection is
   not "more than 300", so the whole block applies; within 300 feet includes exactly 300. -/
def operationProhibited (c : Case) : Bool :=
  let active := c.emergencyExists && !c.officialIndicatedEnded
  let exempt := c.isAuthorizedEmergencyVehicle || c.isFireOrPoliceMemberVehicle || c.directedByOfficial
  let inArea :=
    if decide (c.nearestIntersectionFeet > 300) then decide (c.vehicleDistanceFeet ≤ 300)
    else c.inEmergencyBlock
  active && !exempt && inArea

-- Tests
#guard operationProhibited { inEmergencyBlock := true }
#guard !operationProhibited { inEmergencyBlock := false }
#guard operationProhibited { nearestIntersectionFeet := 301, vehicleDistanceFeet := 300 }
#guard !operationProhibited { nearestIntersectionFeet := 301, vehicleDistanceFeet := 301, inEmergencyBlock := true }
#guard operationProhibited { nearestIntersectionFeet := 300, inEmergencyBlock := true, vehicleDistanceFeet := 400 }
#guard !operationProhibited { nearestIntersectionFeet := 300, inEmergencyBlock := false, vehicleDistanceFeet := 100 }
#guard !operationProhibited { inEmergencyBlock := true, directedByOfficial := true }
#guard !operationProhibited { inEmergencyBlock := true, isAuthorizedEmergencyVehicle := true }
#guard !operationProhibited { inEmergencyBlock := true, isFireOrPoliceMemberVehicle := true }
#guard !operationProhibited { inEmergencyBlock := true, officialIndicatedEnded := true }
#guard !operationProhibited { inEmergencyBlock := true, emergencyExists := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary car in block, intersection near (P01): within the block, intersection not more than 300 feet
#guard (operationProhibited {inEmergencyBlock := true, nearestIntersectionFeet := 200, vehicleDistanceFeet := 150} == true)

-- intersection exactly 300, vehicle 500 in block (P01): 300 is not more than 300, whole block covered
#guard (operationProhibited {inEmergencyBlock := true, nearestIntersectionFeet := 300, vehicleDistanceFeet := 500} == true)

-- intersection 301, vehicle 500 in block (P01): intersection more than 300 feet, only within 300 feet prohibited
#guard (operationProhibited {inEmergencyBlock := true, nearestIntersectionFeet := 301, vehicleDistanceFeet := 500} == false)

-- intersection 301, vehicle 299 in block (P01): within 300 feet
#guard (operationProhibited {inEmergencyBlock := true, nearestIntersectionFeet := 301, vehicleDistanceFeet := 299} == true)

-- intersection 301, vehicle exactly 300 in block (P01): 300 feet is within 300 feet
#guard (operationProhibited {inEmergencyBlock := true, nearestIntersectionFeet := 301, vehicleDistanceFeet := 300} == true)

-- intersection 301, vehicle 301 in block (P01): beyond 300 feet
#guard (operationProhibited {inEmergencyBlock := true, nearestIntersectionFeet := 301, vehicleDistanceFeet := 301} == false)

-- intersection 299, outside block (P01): whole-block rule; vehicle not in block
#guard (operationProhibited {inEmergencyBlock := false, nearestIntersectionFeet := 299, vehicleDistanceFeet := 400} == false)

-- authorized emergency vehicle (P01): emergency vehicles excepted
#guard (operationProhibited {inEmergencyBlock := true, nearestIntersectionFeet := 200, vehicleDistanceFeet := 50, isAuthorizedEmergencyVehicle := true} == false)

-- fire or police member vehicle (P01): member vehicles excepted
#guard (operationProhibited {inEmergencyBlock := true, nearestIntersectionFeet := 200, vehicleDistanceFeet := 50, isFireOrPoliceMemberVehicle := true} == false)

-- official said emergency ended (P01 P02): emergency deemed ceased
#guard (operationProhibited {inEmergencyBlock := true, nearestIntersectionFeet := 200, vehicleDistanceFeet := 50, officialIndicatedEnded := true} == false)

-- no emergency (P01): requires existing emergency
#guard (operationProhibited {emergencyExists := false, inEmergencyBlock := true, nearestIntersectionFeet := 200, vehicleDistanceFeet := 50} == false)

-- member vehicle beyond 300 with far intersection (P01): excepted vehicle
#guard (operationProhibited {inEmergencyBlock := true, nearestIntersectionFeet := 1000, vehicleDistanceFeet := 100, isFireOrPoliceMemberVehicle := true} == false)

-- far intersection, vehicle close (P01): within 300 feet
#guard (operationProhibited {inEmergencyBlock := true, nearestIntersectionFeet := 1000, vehicleDistanceFeet := 0} == true)

-- ended emergency, far intersection, close vehicle (P01 P02): emergency ceased
#guard (operationProhibited {inEmergencyBlock := true, nearestIntersectionFeet := 1000, vehicleDistanceFeet := 10, officialIndicatedEnded := true} == false)

end CaliforniaLaw.VEH.S21707
