/-!
# Vehicle Code § 22514

Status: **passed**

## The law

Stats. 1987, Ch. 488, Sec. 1. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** No person shall stop, park, or leave standing any vehicle within 15 feet of a fire hydrant except as follows:

**P02** (a) If the vehicle is attended by a licensed driver who is seated in the front seat and who can immediately move such vehicle in case of necessity.

**P03** (b) If the local authority adopts an ordinance or resolution reducing that distance.

**P04** If the distance is less than 10 feet total length when measured along the curb or edge of the street, the distance shall be indicated by signs or markings.

**P05** (c) If the vehicle is owned or operated by a fire department and is clearly marked as a fire department vehicle.
-/

/-!
## Choices made where the text is open

- P04 says "If the distance is less than 10 feet total length when measured along the curb": I read this as the reduced distance being under 10 feet, and an unmarked reduction then has no effect (the full 15 feet applies). It could instead mean the ordinance is void only as to the marking requirement. Confirm.
- A reduction to exactly 10 feet (120 inches) needs no marking in my reading ("less than 10 feet").
- "Within 15 feet" is taken as 180 inches or less, as the header says; the same "within" is used for a reduced distance.
- A local ordinance reducing the distance to more than 15 feet is treated as no more than 15 feet (it is a "reduction").
- Attended-vehicle exception: I require all four facts (attended, licensed, front seat, can move at once).
- A local "reduced" distance greater than 15 feet (left out).
-/

/-!
## Points a checker marked as unclear or missing

- P04 requires signs or markings for a reduced distance under 10 feet. The code treats an unmarked sub-10-foot reduction as having no effect (15 ft still applies), which is a fair reading; the statute does not say what happens when such a reduction is unmarked.
-/

namespace CaliforniaLaw.VEH.S22514

/-- Facts about a vehicle stopped, parked or left standing near a fire hydrant (VEH 22514). -/
structure Case where
  /-- Distance from the vehicle to the fire hydrant, in inches. "Within 15 feet" means 180 inches or less (P01). -/
  distanceInches : Nat := 0
  /-- The vehicle is attended by a driver (P02). -/
  attended : Bool := false
  /-- The attending driver is licensed (P02). -/
  driverLicensed : Bool := false
  /-- The attending driver is seated in the front seat (P02). -/
  driverInFrontSeat : Bool := false
  /-- The attending driver can immediately move the vehicle in case of necessity (P02). -/
  driverCanMoveImmediately : Bool := false
  /-- The local authority adopted an ordinance or resolution reducing the 15-foot distance; the reduced distance in inches. None if no such ordinance (P03). -/
  localReducedDistanceInches : Option Nat := none
  /-- The reduced distance is indicated by signs or markings (P04). -/
  reducedDistanceMarked : Bool := false
  /-- The vehicle is owned or operated by a fire department (P05). -/
  fireDeptVehicle : Bool := false
  /-- The vehicle is clearly marked as a fire department vehicle (P05). -/
  clearlyMarkedFireDept : Bool := false
  deriving DecidableEq, Repr

/--True if stopping, parking or leaving the vehicle standing there violates the 15-foot hydrant rule, after the exceptions in P02-P05. A reduced distance of under 120 inches (10 feet) counts only if marked (P04). Does NOT cover penalties or other parking rules. -/
-- "No person shall stop, park, or leave standing any vehicle within 15 feet of a fire hydrant except as follows:
-- (a) If the vehicle is attended by a licensed driver who is seated in the front seat and who can immediately move such vehicle
-- (b) If the local authority adopts an ordinance or resolution reducing that distance. If the distance is less than 10 feet ...
-- the distance shall be indicated by signs or markings. (c) If the vehicle is owned or operated by a fire department and is clearly marked"
-- Reading: an unmarked reduction below 120 inches has no effect (the 15-foot limit stays);
-- a valid reduction to d inches means only distances up to d inches are prohibited.
-- Exceptions (a) and (c) each remove the prohibition on their own.
def isProhibited (c : Case) : Bool :=
  let effective : Nat :=
    match c.localReducedDistanceInches with
    | none => 180
    | some d => if decide (d < 120) && !c.reducedDistanceMarked then 180 else min d 180
  let attendedOk : Bool :=
    c.attended && c.driverLicensed && c.driverInFrontSeat && c.driverCanMoveImmediately
  let fireOk : Bool := c.fireDeptVehicle && c.clearlyMarkedFireDept
  decide (c.distanceInches ≤ effective) && !attendedOk && !fireOk

#guard isProhibited {} == true
#guard isProhibited { distanceInches := 180 } == true
#guard isProhibited { distanceInches := 181 } == false
#guard isProhibited { attended := true, driverLicensed := true, driverInFrontSeat := true, driverCanMoveImmediately := true } == false
#guard isProhibited { attended := true, driverLicensed := false, driverInFrontSeat := true, driverCanMoveImmediately := true } == true
#guard isProhibited { distanceInches := 150, localReducedDistanceInches := some 100 } == true
#guard isProhibited { distanceInches := 150, localReducedDistanceInches := some 100, reducedDistanceMarked := true } == false
#guard isProhibited { distanceInches := 100, localReducedDistanceInches := some 100, reducedDistanceMarked := true } == true
#guard isProhibited { distanceInches := 101, localReducedDistanceInches := some 100, reducedDistanceMarked := true } == false
#guard isProhibited { distanceInches := 120, localReducedDistanceInches := some 120 } == true
#guard isProhibited { distanceInches := 121, localReducedDistanceInches := some 120 } == false
#guard isProhibited { fireDeptVehicle := true, clearlyMarkedFireDept := true } == false
#guard isProhibited { fireDeptVehicle := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 15 feet (P01): within 15 feet
#guard (isProhibited {distanceInches := 180} == true)

-- 15 feet 1 inch (P01): beyond 15 feet
#guard (isProhibited {distanceInches := 181} == false)

-- 14 feet 11 inches (P01): within 15 feet
#guard (isProhibited {distanceInches := 179} == true)

-- attended by licensed driver in front seat who can move (P02): exception (a)
#guard (isProhibited {distanceInches := 100, attended := true, driverLicensed := true, driverInFrontSeat := true, driverCanMoveImmediately := true} == false)

-- attended by unlicensed driver (P02): driver must be licensed
#guard (isProhibited {distanceInches := 100, attended := true, driverLicensed := false, driverInFrontSeat := true, driverCanMoveImmediately := true} == true)

-- licensed driver in back seat (P02): must be in front seat
#guard (isProhibited {distanceInches := 100, attended := true, driverLicensed := true, driverInFrontSeat := false, driverCanMoveImmediately := true} == true)

-- driver cannot move immediately (P02): must be able to move immediately
#guard (isProhibited {distanceInches := 100, attended := true, driverLicensed := true, driverInFrontSeat := true, driverCanMoveImmediately := false} == true)

-- marked fire department vehicle (P05): exception (c)
#guard (isProhibited {distanceInches := 50, fireDeptVehicle := true, clearlyMarkedFireDept := true} == false)

-- unmarked fire department vehicle (P05): must be clearly marked
#guard (isProhibited {distanceInches := 50, fireDeptVehicle := true, clearlyMarkedFireDept := false} == true)

-- local 10 feet unmarked, parked at 12.5 feet (P03 P04): 10 feet is not less than 10 feet so no marking needed; outside reduced zone
#guard (isProhibited {distanceInches := 150, localReducedDistanceInches := some 120} == false)

-- local 10 feet, parked at 10 feet (P03): within reduced distance
#guard (isProhibited {distanceInches := 120, localReducedDistanceInches := some 120} == true)

-- local 10 feet, parked at 10 feet 1 inch (P03): outside reduced distance
#guard (isProhibited {distanceInches := 121, localReducedDistanceInches := some 120} == false)

-- local 8 feet unmarked, parked at 12.5 feet (P03 P04): reduction under 10 feet counts only if marked; 15 feet applies
#guard (isProhibited {distanceInches := 150, localReducedDistanceInches := some 96, reducedDistanceMarked := false} == true)

-- local 8 feet marked, parked at 12.5 feet (P03 P04): marked reduced distance applies
#guard (isProhibited {distanceInches := 150, localReducedDistanceInches := some 96, reducedDistanceMarked := true} == false)

-- local 8 feet marked, parked at 8 feet (P03 P04): within reduced distance
#guard (isProhibited {distanceInches := 96, localReducedDistanceInches := some 96, reducedDistanceMarked := true} == true)

-- local 119 inches unmarked, parked at 130 (P04): just under 10 feet, unmarked, 15 feet applies
#guard (isProhibited {distanceInches := 130, localReducedDistanceInches := some 119, reducedDistanceMarked := false} == true)

-- local reduction plus attended exception (P02 P03): attended exception still applies
#guard (isProhibited {distanceInches := 50, localReducedDistanceInches := some 120, attended := true, driverLicensed := true, driverInFrontSeat := true, driverCanMoveImmediately := true} == false)

-- zero distance, no exception (P01): within 15 feet
#guard (isProhibited {distanceInches := 0} == true)

end CaliforniaLaw.VEH.S22514
