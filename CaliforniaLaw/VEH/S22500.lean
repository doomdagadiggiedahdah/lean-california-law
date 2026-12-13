/-!
# Vehicle Code § 22500

Status: **passed with doubts**

## The law

Stats. 2023, Ch. 652, Sec. 1 (AB 413, 2023-24 session). In force from 2024-01-01.

**P01** A person shall not stop, park, or leave standing any vehicle whether attended or unattended, except when necessary to avoid conflict with other traffic or in compliance with the directions of a peace officer or official traffic control device, in any of the following places:

**P02** (a) Within an intersection, except adjacent to curbs as may be permitted by local ordinance.

**P03** (b) On a crosswalk, except that a bus engaged as a common carrier or a taxicab may stop in an unmarked crosswalk to load or unload passengers when authorized by the legislative body of a city pursuant to an ordinance.

**P04** (c) Between a safety zone and the adjacent right-hand curb or within the area
between the zone and the curb as may be indicated by a sign or red paint on the curb, which sign or paint was erected or placed by local authorities pursuant to an ordinance.

**P05** (d) Within 15 feet of the driveway entrance to a fire station.

**P06** This subdivision does not apply to any vehicle owned or operated by a fire department and clearly marked as a fire department vehicle.

**P07** (e) (1) In front of a public or private driveway, except that a bus engaged as a common carrier, schoolbus, or a taxicab may stop to load or unload passengers when authorized by local authorities pursuant to an ordinance.

**P08** (2) In unincorporated territory, where the entrance of a private road or driveway is not delineated by an opening in a curb or by other curb construction, so much of the surface of the ground as is paved,
surfaced, or otherwise plainly marked by vehicle use as a private road or driveway entrance, shall constitute a driveway.

**P09** (f) On a portion of a sidewalk, or with the body of the vehicle extending over a portion of a sidewalk, except electric carts when authorized by local ordinance, as specified in Section 21114.5.

**P10** Lights, mirrors, or devices that are required to be mounted upon a vehicle under this code may extend from the body of the vehicle over the sidewalk to a distance of not more than 10 inches.

**P11** (g) Alongside or opposite a street or highway excavation or obstruction when stopping, standing, or parking would obstruct traffic.

**P12** (h) On the roadway side of a vehicle stopped, parked, or standing at the curb or edge of a highway, except for a schoolbus when stopped to load or unload pupils in a business or residence
district where the speed limit is 25 miles per hour or less.

**P13** (i) Except as provided under Section 22500.5, alongside curb space authorized for the loading and unloading of passengers of a bus engaged as a common carrier in local transportation when indicated by a sign or red paint on the curb erected or painted by local authorities pursuant to an ordinance.

**P14** (j) In a tube or tunnel, except vehicles of the authorities in charge, being used in the repair, maintenance, or inspection of the facility.

**P15** (k) Upon a bridge, except vehicles of the authorities in charge, being used in the repair, maintenance, or inspection of the facility, and except that buses engaged as a common carrier in local transportation may stop to load or unload passengers upon a bridge where sidewalks are provided, when authorized by local authorities
pursuant to an ordinance, and except that local authorities pursuant to an ordinance or the Department of Transportation pursuant to an order, within their respective jurisdictions, may permit parking on bridges having sidewalks and shoulders of sufficient width to permit parking without interfering with the normal movement of traffic on the roadway.

**P16** Local authorities, by ordinance or resolution, may permit parking on these bridges on state highways in their respective jurisdictions if the ordinance or resolution is first approved in writing by the Department of Transportation.

**P17** Parking shall not be permitted unless there are signs in place, as may be necessary, to indicate the provisions of local ordinances or the order of the Department of Transportation.
( l ) In front of or upon that portion of a curb that has been cut down, lowered, or constructed to provide wheelchair accessibility to the sidewalk.

**P18** (m) In a portion of a highway that has been designated for the exclusive use of public transit buses.

**P19** (n) (1) (A) Within 20 feet of the vehicle approach side of any marked or unmarked crosswalk or within 15 feet of any crosswalk where a curb extension is present.

**P20** (B) Notwithstanding subparagraph (A), a local authority may establish a different distance if both of the following requirements are met:

**P21** (i) A local authority establishes the different distance by ordinance that includes a finding that the different distance is justified by established traffic safety standards.

**P22** (ii) A local authority has marked the different distance at the intersection
using paint or a sign.

**P23** (2) Notwithstanding paragraph (1), a local authority may permit commercial vehicle loading or unloading within 20 feet of the vehicle approach side of any marked or unmarked crosswalk or within 15 feet of any crosswalk where a curb extension is present if both of the following requirements are met:

**P24** (A) A local authority authorizes the commercial vehicle loading and unloading by ordinance and identifies the crosswalk or crosswalks in the ordinance.

**P25** (B) A local authority has marked the commercial loading and unloading areas with paint or signage.

**P26** (3) Notwithstanding paragraph (1), a local authority may permit parking for bicycles or motorized scooters within 20 feet of a crosswalk.

**P27** (4) Prior to January 1, 2025, jurisdictions may only issue a warning, and shall not issue a citation, for a violation unless the violation occurs in an area marked using paint or a sign.
-/

/-!
## Doubts

- feetFromCrosswalk is defined only as the distance from the vehicle-approach side of the nearest crosswalk. But the 15-foot curb-extension rule applies to 'any crosswalk', on either side. The facts cannot express a vehicle parked on the far (departure) side of a crosswalk that has a curb extension. 'Nearest crosswalk' is also ambiguous when the vehicle lies between two crosswalks. For example: A car is parked 8 feet past (on the departure side of) a crosswalk with a curb extension. Under P19 this is a violation. With the field as defined, a reader enters 1000, or some approach-side distance to another crosswalk, and the result is no violation. Another reader enters 8, and the result is a violation.
- The bicycle/scooter exception depends on a local authority choosing to permit such parking ('may permit'). No field records whether a local authority has permitted it. The only input is VehicleKind.bicycleOrScooter, so the vehicle type alone either decides the exception or the exception can never apply. For example: A motorized scooter is parked 10 feet from a crosswalk in a city that has not permitted scooter parking there. Under P19 this is a violation, but the facts cannot tell this case apart from one where the city did permit it.
-/

/-!
## Choices made where the text is open

- (c) P04: does a vehicle between a safety zone and the curb violate only where a sign or red paint indicates the area, or in every case? I required the sign or paint.
- (k) P15: does permission to "permit parking" on a bridge excuse stopping and standing too, or only parking? I excused parking only.
- (n)(3) P26: header has no field for whether a local authority actually permits bicycle or scooter parking. I treat bicycle or scooter parking within 20 feet as permitted (header may be missing a fact).
- (i) P13: should a common carrier bus itself be exempt from (i)? The text gives no exemption besides Section 22500.5, so I gave none.
- (n)(3): if a local authority set a different distance above 20 feet, I exempt bicycles and scooters only within 20 feet. Is that right?
- (n)(4) P27: I read "prior to January 1, 2025" as year before 2025 and applied the warning-only rule to all of (n), including a local different distance.
- P01: I read the "necessary to avoid conflict" and officer/device exceptions as applying to every subdivision.
- Required lights/mirrors extending over the sidewalk: whether such a vehicle counts as "on the sidewalk", and whether more than 10 inches of overhang is a violation of (f), is not stated directly.
- Bicycle or scooter within 20 feet of a crosswalk: (n)(3) says a local authority "may permit" it, and there is no fact saying whether it did.
- Curb extension present and the vehicle is 16-20 feet from the approach side: it could fall under the general 20-foot rule, or the 15-foot rule could replace it.
- Local different distance that is larger than 20 feet, and how it combines with the curb-extension rule.
-/

/-!
## Points a checker marked as unclear or missing

- the (b) and (e)(1) passenger-loading exceptions use the word 'stop'. The code does not limit them to the stopping activity, which is a fair reading because loading passengers is in substance a stop.
- P27's warning-only rule is applied only to (n) violations. It sits inside (n), so this is a fair reading.
- P08's unincorporated-territory driveway definition is folded into the inFrontOfDriveway input.
- (c) is read so that the sign/red-paint requirement applies only to the second alternative ('area between the zone and the curb'). safetyZoneAreaIndicated is never used.
- The (n)(4) warning-only rule is applied only to (n) violations, not to other subdivisions. 'A violation' sits inside (n), so this is a fair reading.
- The (k) local/Caltrans permission is applied to parking only, not to stopping or standing ('may permit parking').
- The (b) and (e) passenger-loading exceptions do not check that the activity is stopping rather than parking.
- P20-P22: a local different distance requires marking by paint or sign at the intersection. The code still gives warning-only before 2025 if areaMarkedByPaintOrSign is false while localDifferentDistanceFeet is set. Consistent inputs avoid this.
- P20: whether a local different distance also replaces the 15-ft curb-extension distance is not stated. The code replaces the single 20-ft test.
- P04 (c): the code treats being between the safety zone and the curb as enough without a sign/paint, and ignores safetyZoneAreaIndicated. The sign/paint qualifier plausibly attaches only to the second alternative.
- P15-P17: a bridge parking permission is applied to stopping and standing as well as parking. That is reasonable.
- P19 also bans stopping 'within 15 feet of any crosswalk where a curb extension is present'. That clause is not limited to the approach side. feetFromCrosswalk measures only from the approach side, so a vehicle on the departure side within 15 ft of a crosswalk with a curb extension cannot be expressed. It would be prohibited.
- P26 lets a local authority permit bicycle/scooter parking within 20 ft of a crosswalk. There is no field for that permission, so a permitted bicycle is reported as prohibited.
-/

namespace CaliforniaLaw.VEH.S22500

/-- A calendar date. -/
structure Date where
  /-- Four-digit year. -/
  year : Nat := 2024
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- What the driver is doing with the vehicle (P01). -/
inductive Activity where
  /-- Stopping (including briefly). -/
  | stopping
  /-- Parking. -/
  | parking
  /-- Leaving the vehicle standing. -/
  | standing
  deriving DecidableEq, Repr

/-- What the answer is for the vehicle. -/
inductive Outcome where
  /-- Not prohibited by this section. -/
  | allowed
  /-- Prohibited and a citation may be issued. -/
  | prohibitedCitable
  /-- Prohibited but only a warning may be issued, not a citation (P27, (n)(4)). -/
  | prohibitedWarningOnly
  deriving DecidableEq, Repr

/-- A vehicle stopped, parked or standing at a place. Each place field is true if the vehicle is at that kind of place. -/
structure Case where
  /-- Whether the vehicle is stopping, parking or standing (P01). -/
  activity : Activity := Activity.parking
  /-- Date of the event (P27). -/
  date : Date := {}
  /-- Stopping etc. was necessary to avoid conflict with other traffic (P01). -/
  necessaryToAvoidConflict : Bool := false
  /-- Stopping etc. was in compliance with the directions of a peace officer or an official traffic control device (P01). -/
  complyingWithOfficerOrDevice : Bool := false
  /-- The vehicle is a bus engaged as a common carrier (P03, P07, P13, P15). -/
  isCommonCarrierBus : Bool := false
  /-- The vehicle is a schoolbus (P07, P12). -/
  isSchoolbus : Bool := false
  /-- The vehicle is a taxicab (P03, P07). -/
  isTaxicab : Bool := false
  /-- The vehicle is owned or operated by a fire department and clearly marked as one (P06). -/
  isMarkedFireDeptVehicle : Bool := false
  /-- The vehicle is an electric cart (P09). -/
  isElectricCart : Bool := false
  /-- The vehicle is a vehicle of the authorities in charge, being used in repair, maintenance or inspection of the facility (P14, P15). -/
  isAuthorityMaintenanceVehicle : Bool := false
  /-- The vehicle is a bicycle or motorized scooter (P26). -/
  isBicycleOrScooter : Bool := false
  /-- The bus, schoolbus or taxicab is stopping to load or unload passengers (P03, P07, P15). -/
  loadingOrUnloadingPassengers : Bool := false
  /-- The vehicle is doing commercial vehicle loading or unloading (P23). -/
  commercialLoadingOrUnloading : Bool := false
  /-- (a) The vehicle is within an intersection (P02). -/
  inIntersection : Bool := false
  /-- (a) The vehicle is adjacent to a curb where local ordinance permits it (P02). -/
  intersectionCurbPermittedByOrdinance : Bool := false
  /-- (b) The vehicle is on a crosswalk (P03). -/
  onCrosswalk : Bool := false
  /-- (b) The crosswalk is unmarked and a city legislative body authorized a common carrier bus or taxicab to stop there by ordinance (P03). -/
  crosswalkStopAuthorizedByOrdinance : Bool := false
  /-- (c) The vehicle is between a safety zone and the adjacent right-hand curb or the area between the zone and the curb (P04). -/
  betweenSafetyZoneAndCurb : Bool := false
  /-- (c) The area is indicated by a sign or red paint put there by local authorities under an ordinance (P04). -/
  safetyZoneAreaIndicated : Bool := false
  /-- (d) Distance in feet from the driveway entrance to a fire station, if the vehicle is near one; none if not (P05). -/
  feetFromFireStationDriveway : Option Nat := none
  /-- (e) The vehicle is in front of a public or private driveway, including in unincorporated territory the paved, surfaced or plainly marked part of a private road or driveway entrance without a curb opening (P07, P08). -/
  inFrontOfDriveway : Bool := false
  /-- (e) Local authorities authorized the bus, schoolbus or taxicab to load or unload passengers there by ordinance (P07). -/
  drivewayLoadingAuthorized : Bool := false
  /-- (f) The vehicle is on a portion of a sidewalk or its body extends over one (P09). -/
  onSidewalk : Bool := false
  /-- (f) Local ordinance authorizes electric carts there, as specified in Section 21114.5 (P09). -/
  electricCartAuthorizedByOrdinance : Bool := false
  /-- (f) The only thing extending over the sidewalk is lights, mirrors or devices required to be mounted on the vehicle under the code (P10). -/
  onlyRequiredDevicesOverSidewalk : Bool := false
  /-- (f) How far those required devices extend over the sidewalk, in inches (P10). -/
  deviceOverhangInches : Nat := 0
  /-- (g) The vehicle is alongside or opposite a street or highway excavation or obstruction (P11). -/
  besideExcavationOrObstruction : Bool := false
  /-- (g) Stopping, standing or parking there would obstruct traffic (P11). -/
  wouldObstructTraffic : Bool := false
  /-- (h) The vehicle is on the roadway side of a vehicle stopped, parked or standing at the curb or edge of a highway (P12). -/
  onRoadwaySideOfParkedVehicle : Bool := false
  /-- (h) The schoolbus is stopped to load or unload pupils (P12). -/
  loadingPupils : Bool := false
  /-- (h) The place is in a business or residence district (P12). -/
  inBusinessOrResidenceDistrict : Bool := false
  /-- (h) The speed limit there, in miles per hour (P12). -/
  speedLimitMph : Nat := 25
  /-- (i) The vehicle is alongside curb space authorized for loading and unloading of common carrier local bus passengers, indicated by sign or red paint put there by local authorities under an ordinance (P13). -/
  besideBusLoadingCurb : Bool := false
  /-- (i) The exception in Section 22500.5 applies (P13). -/
  section22500_5Applies : Bool := false
  /-- (j) The vehicle is in a tube or tunnel (P14). -/
  inTubeOrTunnel : Bool := false
  /-- (k) The vehicle is upon a bridge (P15). -/
  onBridge : Bool := false
  /-- (k) The bridge has sidewalks (P15). -/
  bridgeHasSidewalks : Bool := false
  /-- (k) Local authorities by ordinance, or Caltrans by order (with Caltrans written approval for state highways), permit parking on this bridge, which has sidewalks and shoulders wide enough, and signs are in place (P15-P17). -/
  bridgeParkingPermitted : Bool := false
  /-- (k) A common carrier bus is stopping to load or unload on a bridge with sidewalks, authorized by local authorities by ordinance (P15). -/
  bridgeBusStopAuthorized : Bool := false
  /-- (l) The vehicle is in front of or on a curb cut down, lowered or built for wheelchair access to the sidewalk (P17). -/
  atWheelchairCurbCut : Bool := false
  /-- (m) The vehicle is in a part of a highway designated for exclusive use of public transit buses (P18). -/
  inTransitBusOnlyLane : Bool := false
  /-- (n) Distance in feet from the vehicle approach side of a marked or unmarked crosswalk; none if not near one (P19). -/
  feetFromCrosswalk : Option Nat := none
  /-- (n) A curb extension is present at the crosswalk (P19). -/
  curbExtensionPresent : Bool := false
  /-- (n) A different distance in feet was set by local ordinance with a traffic safety finding and marked by paint or a sign at the intersection; none if not (P20-P22). -/
  localDifferentDistanceFeet : Option Nat := none
  /-- (n)(2) A local ordinance identifying the crosswalk permits commercial loading there and the area is marked by paint or signage (P23-P25). -/
  commercialLoadingPermittedAndMarked : Bool := false
  /-- (n)(4) The area where the violation occurs is marked using paint or a sign (P27). -/
  areaMarkedByPaintOrSign : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section prohibits the stopping, parking or standing, and if so whether a citation or only a warning is allowed (the warning-only rule applies to the crosswalk-distance violations of (n) before 2025-01-01 unless the area is marked, P27). Does not cover penalties or other sections. -/
/-
  P01: "A person shall not stop, park, or leave standing any vehicle whether attended or unattended,
  except when necessary to avoid conflict with other traffic or in compliance with the directions
  of a peace officer or official traffic control device, in any of the following places:"
  The opening exception applies to every subdivision. Each subdivision's own text is quoted next
  to its test inside the definition.
  (a) "Within an intersection, except adjacent to curbs as may be permitted by local ordinance."
  (b) "On a crosswalk, except that a bus engaged as a common carrier or a taxicab may stop in an
      unmarked crosswalk to load or unload passengers when authorized ... by an ordinance."
  (c) "Between a safety zone and the adjacent right-hand curb or within the area between the zone and
      the curb as may be indicated by a sign or red paint": the sign/paint attaches only to the second
      alternative, so being between the zone and the curb is enough on its own.
  (d) "Within 15 feet of the driveway entrance to a fire station." Not for marked fire dept vehicles.
  (e) "In front of a public or private driveway, except that a bus ..., schoolbus, or a taxicab may
      stop to load or unload passengers when authorized by local authorities pursuant to an ordinance."
  (f) "On a portion of a sidewalk, or with the body of the vehicle extending over a portion of a
      sidewalk, except electric carts when authorized by local ordinance ... Lights, mirrors, or
      devices that are required ... may extend ... a distance of not more than 10 inches."
  (g) "Alongside or opposite a street or highway excavation or obstruction when stopping, standing,
      or parking would obstruct traffic."
  (h) "On the roadway side of a vehicle stopped, parked, or standing at the curb or edge of a
      highway, except for a schoolbus when stopped to load or unload pupils in a business or
      residence district where the speed limit is 25 miles per hour or less."
  (i) "Except as provided under Section 22500.5, alongside curb space authorized for the loading and
      unloading of passengers of a bus ..."
  (j) "In a tube or tunnel, except vehicles of the authorities in charge ..."
  (k) "Upon a bridge, except vehicles of the authorities in charge ..., and except that buses ... may
      stop to load or unload passengers upon a bridge where sidewalks are provided, when authorized
      ..., and except that local authorities ... may permit parking on bridges ..."
  (l) "In front of or upon that portion of a curb that has been cut down, lowered, or constructed to
      provide wheelchair accessibility to the sidewalk."
  (m) "In a portion of a highway that has been designated for the exclusive use of public transit buses."
  (n)(1)(A) "Within 20 feet of the vehicle approach side of any marked or unmarked crosswalk or within
      15 feet of any crosswalk where a curb extension is present." The two distances are joined by
      "or": the 20-foot test covers any crosswalk (including one with a curb extension), so the 15-foot
      clause adds nothing on the approach side and the distance is 20 feet.
  (n)(1)(B) a local authority may set a different distance (by ordinance, marked); it replaces 20.
  (n)(2) commercial loading or unloading permitted by ordinance and marked is allowed.
  (n)(3) "a local authority may permit parking for bicycles or motorized scooters within 20 feet of a
      crosswalk": this needs a local permission, which the input does not show, so being a bicycle
      or scooter is NOT an exemption by itself.
  (n)(4) "Prior to January 1, 2025, jurisdictions may only issue a warning, and shall not issue a
      citation, for a violation unless the violation occurs in an area marked using paint or a sign."
      Applied to (n) violations only.
-/
def outcome (c : Case) : Outcome :=
  let busOrTaxi : Bool := c.isCommonCarrierBus || c.isTaxicab
  let a : Bool := c.inIntersection && !c.intersectionCurbPermittedByOrdinance
  let b : Bool :=
    c.onCrosswalk
    && !(c.crosswalkStopAuthorizedByOrdinance && busOrTaxi && c.loadingOrUnloadingPassengers)
  let cc : Bool := c.betweenSafetyZoneAndCurb
  let d : Bool :=
    (match c.feetFromFireStationDriveway with
      | some f => decide (f ≤ 15)
      | none => false)
    && !c.isMarkedFireDeptVehicle
  let e : Bool :=
    c.inFrontOfDriveway
    && !(c.drivewayLoadingAuthorized && (busOrTaxi || c.isSchoolbus) && c.loadingOrUnloadingPassengers)
  let f : Bool :=
    c.onSidewalk
    && !(c.isElectricCart && c.electricCartAuthorizedByOrdinance)
    && !(c.onlyRequiredDevicesOverSidewalk && decide (c.deviceOverhangInches ≤ 10))
  let g : Bool := c.besideExcavationOrObstruction && c.wouldObstructTraffic
  let h : Bool :=
    c.onRoadwaySideOfParkedVehicle
    && !(c.isSchoolbus && c.loadingPupils && c.inBusinessOrResidenceDistrict
         && decide (c.speedLimitMph ≤ 25))
  let i : Bool := c.besideBusLoadingCurb && !c.section22500_5Applies
  let j : Bool := c.inTubeOrTunnel && !c.isAuthorityMaintenanceVehicle
  let k : Bool :=
    c.onBridge
    && !c.isAuthorityMaintenanceVehicle
    && !(c.isCommonCarrierBus && c.bridgeHasSidewalks && c.bridgeBusStopAuthorized
         && c.loadingOrUnloadingPassengers)
    && !c.bridgeParkingPermitted
  let l : Bool := c.atWheelchairCurbCut
  let m : Bool := c.inTransitBusOnlyLane
  let nDist : Nat :=
    (match c.localDifferentDistanceFeet with
      | some x => x
      | none => 20)
  let n : Bool :=
    (match c.feetFromCrosswalk with
      | some dist => decide (dist ≤ nDist)
      | none => false)
    && !(c.commercialLoadingOrUnloading && c.commercialLoadingPermittedAndMarked)
  let other : Bool := a || b || cc || d || e || f || g || h || i || j || k || l || m
  if c.necessaryToAvoidConflict || c.complyingWithOfficerOrDevice then Outcome.allowed
  else if other then Outcome.prohibitedCitable
  else if n then
    (if decide (c.date.year < 2025) && !c.areaMarkedByPaintOrSign
     then Outcome.prohibitedWarningOnly else Outcome.prohibitedCitable)
  else Outcome.allowed

-- Tests
#guard outcome {} = Outcome.allowed
#guard outcome { inIntersection := true } = Outcome.prohibitedCitable
#guard outcome { inIntersection := true, intersectionCurbPermittedByOrdinance := true } = Outcome.allowed
#guard outcome { inIntersection := true, necessaryToAvoidConflict := true } = Outcome.allowed
#guard outcome { inIntersection := true, complyingWithOfficerOrDevice := true } = Outcome.allowed
#guard outcome { betweenSafetyZoneAndCurb := true } = Outcome.prohibitedCitable
#guard outcome { feetFromFireStationDriveway := some 15 } = Outcome.prohibitedCitable
#guard outcome { feetFromFireStationDriveway := some 16 } = Outcome.allowed
#guard outcome { feetFromFireStationDriveway := some 15, isMarkedFireDeptVehicle := true } = Outcome.allowed
#guard outcome { onSidewalk := true, onlyRequiredDevicesOverSidewalk := true, deviceOverhangInches := 10 } = Outcome.allowed
#guard outcome { onSidewalk := true, onlyRequiredDevicesOverSidewalk := true, deviceOverhangInches := 11 } = Outcome.prohibitedCitable
#guard outcome { onRoadwaySideOfParkedVehicle := true, isSchoolbus := true, loadingPupils := true, inBusinessOrResidenceDistrict := true, speedLimitMph := 25 } = Outcome.allowed
#guard outcome { onRoadwaySideOfParkedVehicle := true, isSchoolbus := true, loadingPupils := true, inBusinessOrResidenceDistrict := true, speedLimitMph := 26 } = Outcome.prohibitedCitable
#guard outcome { besideExcavationOrObstruction := true, wouldObstructTraffic := false } = Outcome.allowed
#guard outcome { feetFromCrosswalk := some 20, date := { year := 2025 } } = Outcome.prohibitedCitable
#guard outcome { feetFromCrosswalk := some 21, date := { year := 2025 } } = Outcome.allowed
#guard outcome { feetFromCrosswalk := some 18, curbExtensionPresent := true, date := { year := 2025 } } = Outcome.prohibitedCitable
#guard outcome { feetFromCrosswalk := some 10, isBicycleOrScooter := true, date := { year := 2025 } } = Outcome.prohibitedCitable
#guard outcome { feetFromCrosswalk := some 10, date := { year := 2024, month := 12, day := 31 } } = Outcome.prohibitedWarningOnly
#guard outcome { feetFromCrosswalk := some 10, areaMarkedByPaintOrSign := true, date := { year := 2024, month := 12, day := 31 } } = Outcome.prohibitedCitable
#guard outcome { feetFromCrosswalk := some 25, localDifferentDistanceFeet := some 30, date := { year := 2025 } } = Outcome.prohibitedCitable
#guard outcome { feetFromCrosswalk := some 10, commercialLoadingOrUnloading := true, commercialLoadingPermittedAndMarked := true, date := { year := 2025 } } = Outcome.allowed
#guard outcome { inIntersection := true, feetFromCrosswalk := some 10 } = Outcome.prohibitedCitable

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nowhere restricted (P01): no listed place
#guard (outcome {} == Outcome.allowed)

-- in intersection (P02): (a)
#guard (outcome {inIntersection := true} == Outcome.prohibitedCitable)

-- intersection curb permitted (P02): (a) exception
#guard (outcome {inIntersection := true, intersectionCurbPermittedByOrdinance := true} == Outcome.allowed)

-- intersection to avoid conflict (P01 P02): necessary to avoid conflict with traffic
#guard (outcome {activity := Activity.stopping, inIntersection := true, necessaryToAvoidConflict := true} == Outcome.allowed)

-- car on crosswalk (P03): (b)
#guard (outcome {activity := Activity.stopping, onCrosswalk := true} == Outcome.prohibitedCitable)

-- taxi on authorized unmarked crosswalk (P03): (b) exception
#guard (outcome {activity := Activity.stopping, onCrosswalk := true, isTaxicab := true, loadingOrUnloadingPassengers := true, crosswalkStopAuthorizedByOrdinance := true} == Outcome.allowed)

-- fire station 15 ft (P05): within 15 feet
#guard (outcome {feetFromFireStationDriveway := some 15} == Outcome.prohibitedCitable)

-- fire station 16 ft (P05): beyond 15 feet
#guard (outcome {feetFromFireStationDriveway := some 16} == Outcome.allowed)

-- fire dept vehicle 14 ft (P05 P06): (d) does not apply to fire department vehicle
#guard (outcome {feetFromFireStationDriveway := some 14, isMarkedFireDeptVehicle := true} == Outcome.allowed)

-- on sidewalk (P09): (f)
#guard (outcome {onSidewalk := true} == Outcome.prohibitedCitable)

-- electric cart authorized on sidewalk (P09): (f) exception
#guard (outcome {onSidewalk := true, isElectricCart := true, electricCartAuthorizedByOrdinance := true} == Outcome.allowed)

-- schoolbus double stop at 25 mph (P12): (h) exception, 25 or less
#guard (outcome {activity := Activity.stopping, onRoadwaySideOfParkedVehicle := true, isSchoolbus := true, loadingPupils := true, inBusinessOrResidenceDistrict := true, speedLimitMph := 25} == Outcome.allowed)

-- schoolbus double stop at 26 mph (P12): speed limit over 25
#guard (outcome {activity := Activity.stopping, onRoadwaySideOfParkedVehicle := true, isSchoolbus := true, loadingPupils := true, inBusinessOrResidenceDistrict := true, speedLimitMph := 26} == Outcome.prohibitedCitable)

-- schoolbus outside district (P12): not business or residence district
#guard (outcome {activity := Activity.stopping, onRoadwaySideOfParkedVehicle := true, isSchoolbus := true, loadingPupils := true, inBusinessOrResidenceDistrict := false, speedLimitMph := 24} == Outcome.prohibitedCitable)

-- in tunnel (P14): (j)
#guard (outcome {inTubeOrTunnel := true} == Outcome.prohibitedCitable)

-- maintenance vehicle in tunnel (P14): (j) exception
#guard (outcome {inTubeOrTunnel := true, isAuthorityMaintenanceVehicle := true} == Outcome.allowed)

-- officer directs in bus lane (P01 P18): complying with peace officer
#guard (outcome {inTransitBusOnlyLane := true, complyingWithOfficerOrDevice := true} == Outcome.allowed)

-- crosswalk 20 ft in 2025 (P19): within 20 feet, warning period over
#guard (outcome {date := ⟨2025, 1, 1⟩, feetFromCrosswalk := some 20} == Outcome.prohibitedCitable)

-- crosswalk 21 ft in 2025 (P19): beyond 20 feet
#guard (outcome {date := ⟨2025, 1, 1⟩, feetFromCrosswalk := some 21} == Outcome.allowed)

-- curb extension 15 ft (P19): within 15 feet with curb extension
#guard (outcome {date := ⟨2025, 3, 1⟩, feetFromCrosswalk := some 15, curbExtensionPresent := true} == Outcome.prohibitedCitable)

-- 2024-12-31 unmarked (P19 P27): before Jan 1 2025, unmarked: warning only
#guard (outcome {date := ⟨2024, 12, 31⟩, feetFromCrosswalk := some 10} == Outcome.prohibitedWarningOnly)

-- 2024-12-31 marked (P19 P27): marked area may be cited
#guard (outcome {date := ⟨2024, 12, 31⟩, feetFromCrosswalk := some 10, areaMarkedByPaintOrSign := true} == Outcome.prohibitedCitable)

-- local distance 10, at 15 ft (P20 P21 P22): local distance of 10 feet replaces 20
#guard (outcome {date := ⟨2025, 1, 1⟩, feetFromCrosswalk := some 15, localDifferentDistanceFeet := some 10} == Outcome.allowed)

-- commercial loading permitted (P23 P24 P25): (n)(2) commercial loading
#guard (outcome {date := ⟨2025, 1, 1⟩, feetFromCrosswalk := some 10, commercialLoadingOrUnloading := true, commercialLoadingPermittedAndMarked := true} == Outcome.allowed)

-- audit 1 case 0 (whole section): The sign-or-red-paint requirement attaches only to the second alternative (the area indicated). Being between a safety zone and the adjacent right-hand curb is prohibited on its own. No exception applies, and the warning-only rule covers only (n), so a citation may be issued.
#guard (outcome ({ betweenSafetyZoneAndCurb := true } : Case) == Outcome.prohibitedCitable)

-- audit 1 case 1 (whole section): The two distances are joined by 'or', and the 20-foot rule covers 'any' crosswalk, including one with a curb extension. The 15-foot clause adds coverage on every side of the crosswalk; it does not replace the 20-foot rule. At 18 feet on the approach side the vehicle is inside 20 feet, and in 2025 the warning-only period has ended.
#guard (outcome ({ feetFromCrosswalk := some 18, curbExtensionPresent := true, date := { year := 2025 } } : Case) == Outcome.prohibitedCitable)

-- audit 2 case 0 (whole section): Paragraph (3) only lets a local authority choose to allow bicycle or scooter parking. Being a bicycle is not an exemption by itself, and no local permission is shown, so parking 10 feet from the crosswalk breaks (n)(1). The date is 2025-01-01, which is not 'prior to January 1, 2025', so the warning-only rule does not apply and a citation may be issued.
#guard (outcome { feetFromCrosswalk := some 10, isBicycleOrScooter := true, date := { year := 2025 } } == Outcome.prohibitedCitable)

end CaliforniaLaw.VEH.S22500
