/-!
# Vehicle Code § 22654

Status: **passed**

## The law

Stats. 1983, Ch. 913, Sec. 2. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** (a) Whenever any peace officer, as that term is defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, or other employee directing traffic or enforcing parking laws and regulations, finds a vehicle standing upon a highway, located within the territorial limits in which the officer or employee is empowered to act, in violation of Sections 22500 and 22504, the officer or employee may move the vehicle or require the driver or other person in charge of the vehicle to move it to the nearest available position off the roadway or to the nearest parking location, or may remove and store the vehicle if
moving it off the roadway to a parking location is impracticable.

**P02** (b) Whenever the officer or employee finds a vehicle standing upon a street, located within the territorial limits in which the officer or employee is empowered to act, in violation of a traffic ordinance enacted by local authorities to prevent flooding of adjacent property, he or she may move the vehicle or require the driver or person in charge of the vehicle to move it to the nearest available location in the vicinity where parking is permitted.

**P03** (c) Any state, county, or city authority charged with the maintenance of any highway may move any vehicle which is disabled or abandoned or which constitutes an obstruction to traffic from the place where it is located on a highway to the nearest available position on the same highway as may be necessary to keep the highway open or safe for public travel.

**P04** In addition,
employees of the Department of Transportation may remove any disabled vehicle which constitutes an obstruction to traffic on a freeway from the place where it is located to the nearest available location where parking is permitted; and, if the vehicle is unoccupied, the department shall comply with the notice requirements of subdivision (d).

**P05** (d) Any state, county, or city authority charged with the maintenance or operation of any highway, highway facility, or public works facility, in cases necessitating the prompt performance of any work on or service to the highway, highway facility, or public works facility, may move to the nearest available location where parking is permitted, any unattended vehicle which obstructs or interferes with the performance of the work or service or may remove and store the vehicle if moving it off the roadway to a location where parking is permitted would be impracticable.

**P06** If the vehicle is moved to another
location where it is not readily visible from its former parked location or it is stored, the person causing the movement or storage of the vehicle shall immediately, by the most expeditious means, notify the owner of the vehicle of its location.

**P07** If for any reason the vehicle owner cannot be so notified, the person causing the vehicle to be moved or stored shall immediately, by the most expeditious means, notify the police department of the city in which the vehicle was parked, or, if the vehicle had been parked in an unincorporated area of a county, notify the sheriff’s department and nearest office of the California Highway Patrol in that county.

**P08** No vehicle may be removed and stored pursuant to this subdivision unless signs indicating that no person shall stop, park, or leave standing any vehicle within the areas marked by the signs because the work or service would be done, were placed at least 24 hours prior to the movement or removal and storage.

**P09** (e) Whenever any peace officer finds a vehicle parked or standing upon a highway in a manner so as to obstruct necessary emergency services, or the routing of traffic at the scene of a disaster, the officer may move the vehicle or require the driver or other person in charge of the vehicle to move it to the nearest available parking location.

**P10** If the vehicle is unoccupied, and moving the vehicle to a parking location is impractical, the officer may store the vehicle pursuant to Sections 22850 and 22852 and subdivision (a) or (b) of Section 22853.

**P11** If the vehicle so moved or stored was otherwise lawfully parked, no moving or storage charges shall be assessed against or collected from the driver or owner.
-/

/-!
## Choices made where the text is open

- (a) says "in violation of Sections 22500 and 22504". I used the header's reading that either violation is enough. Does it need both?
- P04: Caltrans employees may "remove" a disabled freeway vehicle to a parking location. I read this as a move only, with no storage power. Is that right?
- P06 and P07 notice duties sit in subdivision (d). I applied them to every move out of sight or storage under the section. Do they apply only to (d)? P04 points that way, since it cites (d)'s notice rules.
- P11 "so moved or stored" follows (e). I applied the no-charge rule to every move or storage under the section. Should it apply only to (e)?
- (e) has no "territorial limits" wording, so I did not require withinTerritory for (e). Is that intended?
- (e) storage needs the vehicle unoccupied and moving it impractical. (d) storage does not need unoccupied beyond the header's "unattended" wording in obstructsPublicWork. Check this is right.
- Section 22850 to 22853 conditions on storage are not modelled.
- Whether the P06/P07 owner/police notice applies to vehicles moved or stored under (a), (b), (c) or (e), since it sits inside subdivision (d).
- Whether P11's no-charge rule applies to lawfully parked vehicles moved or stored under (d) or (c), or only under (e).
- Whether the territorial-limits condition (withinTerritory) limits (c), (d) or (e).
- Whether a vehicle stored under (e) with otherwiseLawfullyParked false may be charged when the charge is authorized only by other law (the section itself neither authorizes nor forbids it).
-/

/-!
## Points a checker marked as unclear or missing

- P01 says 'in violation of Sections 22500 and 22504'. The code treats a violation of either section as enough. That is a fair reading, but read literally the text requires both.
- The code reads P11's no-charge rule as limited to subdivision (e) moves, which is fair given where it appears.
- P04 covers only a 'disabled' vehicle, but the field disabledOrAbandoned merges disabled and abandoned. A Caltrans freeway removal of an abandoned, non-disabled vehicle would trigger notice in the code but is not covered by P04.
- P02 and P03 (power to move only) and the P01 move power are not modelled; only storage, charges and notice are.
-/

namespace CaliforniaLaw.VEH.S22654

/-- One vehicle-removal situation. Several roles and reasons can be true at once; set every one that applies. -/
structure Case where
  /-- Actor is a peace officer as defined in Penal Code ch. 4.5 (P01, P09). -/
  isPeaceOfficer : Bool := false
  /-- Actor is another employee directing traffic or enforcing parking laws (P01, P02). -/
  isTrafficOrParkingEmployee : Bool := false
  /-- Actor is a state, county or city authority charged with maintenance or operation of the highway/facility (P03, P05). A Department of Transportation crew that maintains a state highway is also this; set both this and isCaltransEmployee. -/
  isMaintenanceAuthority : Bool := false
  /-- Actor is an employee of the Department of Transportation (P04). -/
  isCaltransEmployee : Bool := false
  /-- Vehicle is within the territorial limits where the actor is empowered to act (P01, P02). -/
  withinTerritory : Bool := true
  /-- Vehicle stands on a highway in violation of Section 22500 (P01). -/
  violatesSection22500 : Bool := false
  /-- Vehicle stands on a highway in violation of Section 22504 (P01). Either 22500 or 22504 violation is treated as enough for (a) in this file. -/
  violatesSection22504 : Bool := false
  /-- Vehicle stands on a street in violation of a local traffic ordinance preventing flooding of adjacent property (P02). -/
  violatesFloodOrdinance : Bool := false
  /-- Vehicle is disabled or abandoned (P03, P04). -/
  disabledOrAbandoned : Bool := false
  /-- Vehicle obstructs traffic (P03, P04). -/
  obstructsTraffic : Bool := false
  /-- Vehicle is on a freeway (P04). -/
  onFreeway : Bool := false
  /-- Vehicle is unattended/unoccupied and obstructs or interferes with prompt work on or service to a highway, highway facility or public works facility (P05). -/
  obstructsPublicWork : Bool := false
  /-- Vehicle is parked or standing on a highway so as to obstruct necessary emergency services or traffic routing at a disaster scene (P09). -/
  obstructsEmergency : Bool := false
  /-- The vehicle is unoccupied (P04, P10). -/
  unoccupied : Bool := false
  /-- Moving the vehicle off the roadway / to a parking location is impracticable (P01, P05, P10). -/
  movingToParkingImpracticable : Bool := false
  /-- Hours before the movement/removal that no-stopping signs naming the work or service were placed; 0 if none (P08). Needed for (d) removal and storage. -/
  signsPlacedHoursBefore : Nat := 0
  /-- The vehicle was otherwise lawfully parked (P11). -/
  otherwiseLawfullyParked : Bool := false
  /-- The vehicle was moved to a place not readily visible from where it was parked (P06). -/
  movedOutOfSight : Bool := false
  /-- The vehicle was stored (P06). -/
  stored : Bool := false
  /-- The owner can be notified (P07). -/
  ownerCanBeNotified : Bool := true
  /-- The vehicle was parked in an unincorporated area of a county (P07); false means inside a city. -/
  inUnincorporatedArea : Bool := false
  deriving DecidableEq, Repr

/-- Who must be told where the vehicle is. -/
inductive Notice where
  /-- No notice required by this section. -/
  | none
  /-- The owner, immediately by the most expeditious means (P06). -/
  | owner
  /-- City police department (owner can't be notified, city) (P07). -/
  | cityPolice
  /-- Sheriff's department and nearest CHP office (owner can't be notified, unincorporated) (P07). -/
  | sheriffAndCHP
  deriving DecidableEq, Repr

/-- Whether some actor in the case may remove AND store the vehicle (not merely move it) under this section. Does not cover Sections 22850-22853 requirements beyond what is stated here. -/
-- (a) "the officer or employee may move the vehicle ... or may remove and store the vehicle if
-- moving it off the roadway to a parking location is impracticable." (territory required; 22500
-- or 22504 violation treated as enough, per the header)
-- (d) "may remove and store the vehicle if moving it ... would be impracticable." and "No vehicle
-- may be removed and stored pursuant to this subdivision unless signs ... were placed at least
-- 24 hours prior to the movement or removal and storage."
-- (e) "If the vehicle is unoccupied, and moving the vehicle to a parking location is impractical,
-- the officer may store the vehicle". (e) has no territory condition in its text.
-- Subdivisions (b), (c) and (e)'s first sentence give only power to move, so they add nothing here.
def storeUnderA (c : Case) : Bool :=
  (c.isPeaceOfficer || c.isTrafficOrParkingEmployee) && c.withinTerritory &&
  (c.violatesSection22500 || c.violatesSection22504) && c.movingToParkingImpracticable

def storeUnderD (c : Case) : Bool :=
  c.isMaintenanceAuthority && c.obstructsPublicWork && c.movingToParkingImpracticable &&
  decide (24 ≤ c.signsPlacedHoursBefore)

def storeUnderE (c : Case) : Bool :=
  c.isPeaceOfficer && c.obstructsEmergency && c.unoccupied && c.movingToParkingImpracticable

def mayRemoveAndStore (c : Case) : Bool :=
  storeUnderA c || storeUnderD c || storeUnderE c

/-- Whether moving or storage charges may be assessed against or collected from the driver or owner (P11). Does not cover other laws' charges. -/
-- (e) "If the vehicle so moved or stored was otherwise lawfully parked, no moving or storage
-- charges shall be assessed against or collected from the driver or owner."
-- Reading: sits at the end of (e), so it bars charges only for (e) moves (peace officer,
-- obstructing emergency services). Otherwise this section does not bar charges.
def mayChargeOwner (c : Case) : Bool :=
  !(c.otherwiseLawfullyParked && c.isPeaceOfficer && c.obstructsEmergency)

/-- Who must be notified of the vehicle's location after a move or storage (P06, P07); Notice.none if no notice is triggered. -/
-- (d) "If the vehicle is moved to another location where it is not readily visible from its
-- former parked location or it is stored, the person causing the movement or storage ... shall
-- immediately ... notify the owner"; if the owner cannot be notified, "the police department of
-- the city ... or, if ... an unincorporated area of a county, notify the sheriff's department
-- and nearest office of the California Highway Patrol".
-- (c) "if the vehicle is unoccupied, the department shall comply with the notice requirements of (d)"
-- for a Caltrans removal of a disabled vehicle obstructing traffic on a freeway.
def noticeTriggered (c : Case) : Bool :=
  (c.movedOutOfSight || c.stored) &&
  ((c.isMaintenanceAuthority && c.obstructsPublicWork) ||
   (c.isCaltransEmployee && c.disabledOrAbandoned && c.obstructsTraffic && c.onFreeway &&
    c.unoccupied))

def requiredNotice (c : Case) : Notice :=
  if noticeTriggered c then
    if c.ownerCanBeNotified then Notice.owner
    else if c.inUnincorporatedArea then Notice.sheriffAndCHP
    else Notice.cityPolice
  else Notice.none

def aCase : Case :=
  { isPeaceOfficer := true, violatesSection22500 := true, movingToParkingImpracticable := true }

def dCase : Case :=
  { isMaintenanceAuthority := true, obstructsPublicWork := true, movingToParkingImpracticable := true,
    signsPlacedHoursBefore := 24 }

#guard mayRemoveAndStore aCase = true
#guard mayRemoveAndStore { aCase with violatesSection22500 := false } = false
#guard mayRemoveAndStore { aCase with violatesSection22500 := false, violatesSection22504 := true } = true
#guard mayRemoveAndStore { aCase with movingToParkingImpracticable := false } = false
#guard mayRemoveAndStore { aCase with withinTerritory := false } = false
#guard mayRemoveAndStore { aCase with isPeaceOfficer := false } = false
#guard mayRemoveAndStore { aCase with isPeaceOfficer := false, isTrafficOrParkingEmployee := true } = true
#guard mayRemoveAndStore dCase = true
#guard mayRemoveAndStore { dCase with signsPlacedHoursBefore := 23 } = false
#guard mayRemoveAndStore { dCase with signsPlacedHoursBefore := 25 } = true
#guard mayRemoveAndStore { dCase with movingToParkingImpracticable := false } = false
#guard mayRemoveAndStore
  { isPeaceOfficer := true, obstructsEmergency := true, unoccupied := true, movingToParkingImpracticable := true } = true
#guard mayRemoveAndStore
  { isPeaceOfficer := true, obstructsEmergency := true, movingToParkingImpracticable := true } = false
#guard mayRemoveAndStore { violatesFloodOrdinance := true, isPeaceOfficer := true, movingToParkingImpracticable := true } = false
#guard mayChargeOwner {} = true
#guard mayChargeOwner { isPeaceOfficer := true, obstructsEmergency := true } = true
#guard mayChargeOwner { isPeaceOfficer := true, obstructsEmergency := true, otherwiseLawfullyParked := true } = false
#guard mayChargeOwner { otherwiseLawfullyParked := true } = true
#guard requiredNotice { dCase with stored := true } = Notice.owner
#guard requiredNotice { dCase with movedOutOfSight := true, ownerCanBeNotified := false } = Notice.cityPolice
#guard requiredNotice { dCase with stored := true, ownerCanBeNotified := false, inUnincorporatedArea := true } = Notice.sheriffAndCHP
#guard requiredNotice dCase = Notice.none
#guard requiredNotice { isCaltransEmployee := true, disabledOrAbandoned := true, obstructsTraffic := true, onFreeway := true, unoccupied := true, movedOutOfSight := true } = Notice.owner
#guard requiredNotice { isCaltransEmployee := true, disabledOrAbandoned := true, obstructsTraffic := true, onFreeway := true, movedOutOfSight := true } = Notice.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- officer, 22500, moving impracticable (P01): (a) allows remove and store if moving to parking is impracticable
#guard (mayRemoveAndStore {isPeaceOfficer := true, violatesSection22500 := true, movingToParkingImpracticable := true} == true)

-- parking employee, 22504, impracticable (P01): (a) covers other employees enforcing parking laws
#guard (mayRemoveAndStore {isTrafficOrParkingEmployee := true, violatesSection22504 := true, movingToParkingImpracticable := true} == true)

-- officer, 22500, moving practicable (P01): storage under (a) only if moving off roadway is impracticable
#guard (mayRemoveAndStore {isPeaceOfficer := true, violatesSection22500 := true} == false)

-- outside territory (P01): (a) requires territorial limits where employee is empowered
#guard (mayRemoveAndStore {isTrafficOrParkingEmployee := true, violatesSection22500 := true, movingToParkingImpracticable := true, withinTerritory := false} == false)

-- no qualifying actor under (a) (P01): (a) only for peace officer or traffic/parking employee
#guard (mayRemoveAndStore {violatesSection22500 := true, movingToParkingImpracticable := true} == false)

-- public work, signs exactly 24h (P05 P08): at least 24 hours
#guard (mayRemoveAndStore {isMaintenanceAuthority := true, obstructsPublicWork := true, movingToParkingImpracticable := true, signsPlacedHoursBefore := 24} == true)

-- public work, signs 23h (P05 P08): less than 24 hours of signs
#guard (mayRemoveAndStore {isMaintenanceAuthority := true, obstructsPublicWork := true, movingToParkingImpracticable := true, signsPlacedHoursBefore := 23} == false)

-- public work, signs 25h (P05 P08): more than 24 hours
#guard (mayRemoveAndStore {isMaintenanceAuthority := true, obstructsPublicWork := true, movingToParkingImpracticable := true, signsPlacedHoursBefore := 25} == true)

-- public work, signs but moving practicable (P05): (d) storage only if moving would be impracticable
#guard (mayRemoveAndStore {isMaintenanceAuthority := true, obstructsPublicWork := true, signsPlacedHoursBefore := 48} == false)

-- flood ordinance only (P02): (b) only allows moving, not storing
#guard (mayRemoveAndStore {isPeaceOfficer := true, violatesFloodOrdinance := true, movingToParkingImpracticable := true} == false)

-- emergency, unoccupied, impractical (P09 P10): (e) officer may store unoccupied vehicle
#guard (mayRemoveAndStore {isPeaceOfficer := true, obstructsEmergency := true, unoccupied := true, movingToParkingImpracticable := true} == true)

-- emergency, occupied (P09 P10): (e) storage requires unoccupied
#guard (mayRemoveAndStore {isPeaceOfficer := true, obstructsEmergency := true, movingToParkingImpracticable := true} == false)

-- emergency, unoccupied, practicable (P10): (e) storage requires moving to be impractical
#guard (mayRemoveAndStore {isPeaceOfficer := true, obstructsEmergency := true, unoccupied := true} == false)

-- emergency, non-officer employee (P09 P10): (e) is for peace officers only
#guard (mayRemoveAndStore {isTrafficOrParkingEmployee := true, obstructsEmergency := true, unoccupied := true, movingToParkingImpracticable := true} == false)

-- Caltrans freeway disabled vehicle (P03 P04): P04 only allows removal to nearest parking location, not storage
#guard (mayRemoveAndStore {isCaltransEmployee := true, onFreeway := true, disabledOrAbandoned := true, obstructsTraffic := true, unoccupied := true, movingToParkingImpracticable := true} == false)

-- emergency stored, lawfully parked (P10 P11): no charges if otherwise lawfully parked
#guard (mayChargeOwner {isPeaceOfficer := true, obstructsEmergency := true, unoccupied := true, movingToParkingImpracticable := true, stored := true, otherwiseLawfullyParked := true} == false)

-- emergency moved, lawfully parked (P09 P11): no moving charges if otherwise lawfully parked
#guard (mayChargeOwner {isPeaceOfficer := true, obstructsEmergency := true, movedOutOfSight := true, otherwiseLawfullyParked := true} == false)

-- emergency stored, not lawfully parked (P10 P11): bar only applies to otherwise lawfully parked vehicles
#guard (mayChargeOwner {isPeaceOfficer := true, obstructsEmergency := true, unoccupied := true, movingToParkingImpracticable := true, stored := true} == true)

-- public work, moved out of sight (P05 P06): notify owner when moved where not readily visible
#guard (requiredNotice {isMaintenanceAuthority := true, obstructsPublicWork := true, movedOutOfSight := true} == Notice.owner)

-- public work, moved within sight (P05 P06): visible and not stored: no notice
#guard (requiredNotice {isMaintenanceAuthority := true, obstructsPublicWork := true} == Notice.none)

-- public work stored, owner unreachable, city (P06 P07 P08): owner cannot be notified, parked in city
#guard (requiredNotice {isMaintenanceAuthority := true, obstructsPublicWork := true, movingToParkingImpracticable := true, signsPlacedHoursBefore := 24, stored := true, ownerCanBeNotified := false} == Notice.cityPolice)

-- public work moved, owner unreachable, unincorporated (P06 P07): unincorporated area: sheriff and CHP
#guard (requiredNotice {isMaintenanceAuthority := true, obstructsPublicWork := true, movedOutOfSight := true, ownerCanBeNotified := false, inUnincorporatedArea := true} == Notice.sheriffAndCHP)

-- Caltrans unoccupied freeway vehicle moved out of sight (P04 P06): unoccupied: department complies with (d) notice
#guard (requiredNotice {isCaltransEmployee := true, onFreeway := true, disabledOrAbandoned := true, obstructsTraffic := true, unoccupied := true, movedOutOfSight := true} == Notice.owner)

-- Caltrans occupied freeway vehicle (P04): The Caltrans freeway removal power in P04 brings in the (d) notice duty only when the vehicle is unoccupied, and this vehicle is occupied. P06's notice rule belongs to subdivision (d), which covers public-work moves, so it is not triggered here. No notice is required, so Notice.none is correct.
#guard (requiredNotice {isCaltransEmployee := true, onFreeway := true, disabledOrAbandoned := true, obstructsTraffic := true, movedOutOfSight := true} == Notice.none)

end CaliforniaLaw.VEH.S22654
