/-!
# Vehicle Code § 22656

Status: **passed**

## The law

Stats. 2002, Ch. 438, Sec. 29 (AB 3026, 2001-02 session). In force from 2003-01-01.

**P01** Any peace officer, as that term is defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, may remove a vehicle from the right-of-way of a railroad, street railway, or light rail line located within the territorial limits in which the officer is empowered to act if the vehicle is parked or abandoned upon any track or within 7 1 2 feet of the nearest rail.

**P02** The officer may also remove a vehicle that is parked beyond
7 1 2 feet of the nearest rail but within the right-of-way of a railroad, street railway, or light rail if signs are posted giving notice that vehicles may be removed.
-/

/-!
## Choices made where the text is open

- P01 says "parked or abandoned upon any track or within 7 1/2 feet". I read "any" so that a vehicle on a track qualifies at any distance, and I required the vehicle to be in the right-of-way for both clauses.
- P02 names only "parked" vehicles beyond 7 1/2 feet. I did not extend it to abandoned vehicles there. Please confirm.
- "Within 7 1/2 feet" is read as including exactly 90 inches; "beyond" means more than 90 inches.
- An abandoned (not described as parked) vehicle beyond 90 inches but in the right-of-way with signs posted: P02 says only "parked"; whether an abandoned vehicle counts as parked is not stated.
- Whether P01 removal requires `inRailRightOfWay` to be true for a vehicle on a track or within 90 inches (all tests set it true).
-/

/-!
## Points a checker marked as unclear or missing

- P02 names only 'parked' vehicles. The code excludes abandoned vehicles beyond 7.5 feet even when signs are posted, which follows the literal text.
- The code measures distance in whole inches, so fractions of an inch just over 90 can't be expressed. 'Within 7 1/2 feet' correctly includes exactly 90 inches.
-/

namespace CaliforniaLaw.VEH.S22656

/-- A vehicle near a railroad, street railway or light rail line. -/
structure Case where
  /-- The person acting is a peace officer as defined in Penal Code Chapter 4.5 (commencing with Section 830) (P01). -/
  isPeaceOfficer : Bool := false
  /-- The vehicle is within the territorial limits in which the officer is empowered to act (P01). -/
  withinOfficerTerritory : Bool := false
  /-- The vehicle is within the right-of-way of a railroad, street railway or light rail line (P01, P02). -/
  inRailRightOfWay : Bool := false
  /-- The vehicle is parked (P01, P02). -/
  parked : Bool := false
  /-- The vehicle is abandoned (P01). -/
  abandoned : Bool := false
  /-- The vehicle is upon a track (P01). -/
  onTrack : Bool := false
  /-- Distance in inches from the vehicle to the nearest rail (P01: within 7 1/2 feet = 90 inches). -/
  distanceToNearestRailInches : Nat := 0
  /-- Signs are posted giving notice that vehicles may be removed (P02). -/
  removalSignsPosted : Bool := false
  deriving DecidableEq, Repr

/- "...if the vehicle is parked or abandoned upon any track or within 7 1/2 feet of the nearest rail."
   "within 7 1/2 feet" includes exactly 90 inches. -/
def nearOrOnTrack (c : Case) : Bool :=
  (c.parked || c.abandoned) && (c.onTrack || decide (c.distanceToNearestRailInches ≤ 90))

/- "The officer may also remove a vehicle that is parked beyond 7 1/2 feet of the nearest rail but within
   the right-of-way ... if signs are posted giving notice that vehicles may be removed."
   Only "parked" is named here, so an abandoned vehicle beyond 90 inches is not covered by this clause. -/
def farWithSigns (c : Case) : Bool :=
  c.parked && !c.onTrack && decide (c.distanceToNearestRailInches > 90) && c.removalSignsPosted

/-- Whether the officer may remove the vehicle under this section (P01, P02): parked or abandoned on a track or within 90 inches of the nearest rail; or parked beyond that distance but within the right-of-way with removal signs posted. 1 = may remove, 0 = not. Does NOT cover costs or other removal authority. -/
/- "Any peace officer ... may remove a vehicle from the right-of-way of a railroad, street railway, or
   light rail line located within the territorial limits in which the officer is empowered to act ..." -/
def mayRemoveVehicle (c : Case) : Nat :=
  if c.isPeaceOfficer && c.withinOfficerTerritory && c.inRailRightOfWay
      && (nearOrOnTrack c || farWithSigns c) then 1 else 0

def base : Case :=
  { isPeaceOfficer := true, withinOfficerTerritory := true, inRailRightOfWay := true,
    parked := true, distanceToNearestRailInches := 90 }

#guard mayRemoveVehicle base == 1
#guard mayRemoveVehicle { base with distanceToNearestRailInches := 91 } == 0
#guard mayRemoveVehicle { base with distanceToNearestRailInches := 89 } == 1
#guard mayRemoveVehicle { base with distanceToNearestRailInches := 91, removalSignsPosted := true } == 1
#guard mayRemoveVehicle { base with distanceToNearestRailInches := 90, removalSignsPosted := true } == 1
#guard mayRemoveVehicle { base with distanceToNearestRailInches := 500, onTrack := true } == 1
#guard mayRemoveVehicle { base with parked := false, abandoned := true } == 1
#guard mayRemoveVehicle { base with parked := false, abandoned := true, distanceToNearestRailInches := 91, removalSignsPosted := true } == 0
#guard mayRemoveVehicle { base with parked := false } == 0
#guard mayRemoveVehicle { base with isPeaceOfficer := false } == 0
#guard mayRemoveVehicle { base with withinOfficerTerritory := false } == 0
#guard mayRemoveVehicle { base with inRailRightOfWay := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- parked exactly 90 inches (P01): within 7 1/2 feet
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, inRailRightOfWay := true, parked := true, distanceToNearestRailInches := 90} == 1)

-- parked 89 inches (P01): within 7 1/2 feet
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, inRailRightOfWay := true, parked := true, distanceToNearestRailInches := 89} == 1)

-- parked 91 inches no signs (P01 P02): beyond 7 1/2 feet needs signs
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, inRailRightOfWay := true, parked := true, distanceToNearestRailInches := 91} == 0)

-- parked 91 inches with signs (P02): signs posted within right-of-way
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, inRailRightOfWay := true, parked := true, distanceToNearestRailInches := 91, removalSignsPosted := true} == 1)

-- parked 500 inches with signs (P02): signs posted within right-of-way
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, inRailRightOfWay := true, parked := true, distanceToNearestRailInches := 500, removalSignsPosted := true} == 1)

-- parked 91 with signs but outside right-of-way (P02): must be within right-of-way
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, parked := true, distanceToNearestRailInches := 91, removalSignsPosted := true} == 0)

-- abandoned 50 inches (P01): abandoned within 7 1/2 feet
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, inRailRightOfWay := true, abandoned := true, distanceToNearestRailInches := 50} == 1)

-- abandoned on track (P01): abandoned upon a track
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, inRailRightOfWay := true, abandoned := true, onTrack := true} == 1)

-- neither parked nor abandoned (P01 P02): must be parked or abandoned
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, inRailRightOfWay := true, distanceToNearestRailInches := 10} == 0)

-- neither parked nor abandoned, far, signs (P02): P02 requires parked
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, inRailRightOfWay := true, distanceToNearestRailInches := 500, removalSignsPosted := true} == 0)

-- not a peace officer (P01): only peace officers
#guard (mayRemoveVehicle {withinOfficerTerritory := true, inRailRightOfWay := true, parked := true, onTrack := true} == 0)

-- outside officer territory (P01): must be within territorial limits
#guard (mayRemoveVehicle {isPeaceOfficer := true, inRailRightOfWay := true, parked := true, onTrack := true} == 0)

-- parked at 90 with signs (P01 P02): within 7 1/2 feet
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, inRailRightOfWay := true, parked := true, distanceToNearestRailInches := 90, removalSignsPosted := true} == 1)

-- parked on track (P01): parked upon a track
#guard (mayRemoveVehicle {isPeaceOfficer := true, withinOfficerTerritory := true, inRailRightOfWay := true, parked := true, onTrack := true} == 1)

end CaliforniaLaw.VEH.S22656
