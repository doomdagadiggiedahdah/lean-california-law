/-!
# Vehicle Code § 22655

Status: **passed**

## The law

Stats. 1997, Ch. 945, Sec. 21 (AB 1561, 1997-98 session). In force from 1998-01-01.

**P01** (a) When any peace officer, as that term is defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code or any regularly employed and salaried employee who is engaged in directing traffic or enforcing parking statutes and regulations, has reasonable cause to believe that a motor vehicle on a highway or on private property open to the general public onto which the public is explicitly or implicitly invited, located within the territorial limits in which the officer is empowered to act, has been involved in a
hit-and-run accident, and the operator of the vehicle has failed to stop and comply with Sections 20002 to 20006, inclusive, the officer may remove the vehicle from the highway or from public or private property for the purpose of inspection.

**P02** (b) Unless sooner released, the vehicle shall be released upon the expiration of 48 hours after the removal from the highway or private property upon demand of the owner.

**P03** When determining the 48-hour period, weekends, and holidays shall not be included.

**P04** (c) Notwithstanding subdivision (b), when a motor vehicle to be inspected pursuant to subdivision (a) is a commercial vehicle, any cargo within the vehicle may be removed or transferred to another vehicle.

**P05** This section shall not be construed to authorize the removal of any vehicle from an enclosed structure on private property that is not open to the
general public.
-/

/-!
## Choices made where the text is open

- Subdivision (a) conditions the belief on a vehicle "on a highway or on private property open to the general public", but then allows removal "from the highway or from public or private property". I read the location condition strictly (highway or open private property only); other public property and closed private property (not enclosed) are not covered. A person should confirm.
- It is unclear whether "reasonable cause to believe" covers both the hit-and-run and the failure to stop and comply, or whether the failure to comply must be an actual fact. I require both flags.
- "Upon the expiration of 48 hours" is read as at 48 counted hours or more; how partial days on weekends or holidays are excluded is left to the caller's count.
- Whether (c) cargo removal needs the vehicle to be lawfully removable under (a), or just to have been removed, is unclear; I accept either.
- The header has no flag for the time limit "unless sooner released", so release before 48 hours is not modelled.
- Vehicle on other public property (not a highway): P01's condition names a vehicle "on a highway or on private property open to the general public", but the removal power speaks of removal "from public or private property".
- Cargo of a commercial vehicle where the vehicle has not been or could not be removed under subdivision (a) (e.g., other actor, or enclosed structure): "to be inspected pursuant to subdivision (a)" could mean merely intended for inspection.
- Whether mustRelease depends on the removal having met subdivision (a)'s conditions, beyond the vehicle having been removed.
-/

/-!
## Points a checker marked as unclear or missing

- P01 states the location condition as 'on a highway or on private property open to the general public', yet the removal clause says 'from public or private property'. The code allows removal only from a highway or private property open to the public, so otherPublicProperty and privateNotOpen give false. That follows the condition clause, which is a fair reading.
- P04 'a motor vehicle to be inspected pursuant to subdivision (a)'. The code requires the vehicle to be removable or already removed. That is a fair reading. P04's 'notwithstanding (b)' is respected because mayMoveCargo does not depend on the 48-hour rule.
- whether exactly 48 counted hours counts as 'expiration'. The code treats 48 as expired, which is a fair reading.
- P03's exclusion of weekends and holidays is pushed into the input countedHoursSinceRemoval. The code cannot check whether the caller excluded those hours correctly. 'Holidays' is not defined in the section.
-/

namespace CaliforniaLaw.VEH.S22655

/-- Who is acting (P01). -/
inductive Actor where
  /-- Peace officer as defined in Penal Code Chapter 4.5 (Sec. 830 ff.) (P01). -/
  | peaceOfficer
  /-- Regularly employed and salaried employee engaged in directing traffic or enforcing parking statutes and regulations (P01). -/
  | trafficOrParkingEmployee
  /-- Anyone else (P01). -/
  | other
  deriving DecidableEq, Repr

/-- Where the vehicle is located (P01, P05). -/
inductive Place where
  /-- A highway (P01). -/
  | highway
  /-- Private property open to the general public, public explicitly or implicitly invited (P01). -/
  | privateOpenToPublic
  /-- Other public property (P01). -/
  | otherPublicProperty
  /-- Other private property not open to the public, not an enclosed structure (P01). -/
  | privateNotOpen
  /-- An enclosed structure on private property not open to the general public (P05). -/
  | enclosedPrivateStructure
  deriving DecidableEq, Repr

/-- Facts about a vehicle removal for hit-and-run inspection. -/
structure Case where
  /-- Who is acting (P01). -/
  actor : Actor := Actor.other
  /-- The actor has reasonable cause to believe the vehicle was involved in a hit-and-run accident (P01). -/
  reasonableCause : Bool := false
  /-- The operator failed to stop and comply with Sections 20002 to 20006 (P01). -/
  operatorFailedToComply : Bool := false
  /-- The vehicle is located within the territorial limits where the actor is empowered to act (P01). -/
  withinTerritory : Bool := false
  /-- Where the vehicle is (P01, P05). -/
  place : Place := Place.highway
  /-- The vehicle is a commercial vehicle (P04). -/
  isCommercialVehicle : Bool := false
  /-- The vehicle has been removed under this section (P02). -/
  removed : Bool := false
  /-- The owner has demanded release (P02). -/
  ownerDemanded : Bool := false
  /-- Hours elapsed since removal, counting only hours that are not on weekends or holidays (P02, P03). -/
  countedHoursSinceRemoval : Nat := 0
  deriving DecidableEq, Repr

/-- True if the actor may remove the vehicle for inspection (P01, P05). Does not cover release or cargo. -/
-- "When any peace officer ... or any regularly employed and salaried employee who is engaged in
-- directing traffic or enforcing parking statutes and regulations, has reasonable cause to believe
-- that a motor vehicle on a highway or on private property open to the general public ..., located
-- within the territorial limits in which the officer is empowered to act, has been involved in a
-- hit-and-run accident, and the operator of the vehicle has failed to stop and comply with Sections
-- 20002 to 20006, inclusive, the officer may remove the vehicle ... for the purpose of inspection."
-- "This section shall not be construed to authorize the removal of any vehicle from an enclosed
-- structure on private property that is not open to the general public."
-- Read: the vehicle must be on a highway or on private property open to the public (plainest
-- reading of the condition); other public property / closed private property is not covered.
def mayRemove (c : Case) : Bool :=
  (c.actor == Actor.peaceOfficer || c.actor == Actor.trafficOrParkingEmployee)
  && c.reasonableCause
  && c.operatorFailedToComply
  && c.withinTerritory
  && (c.place == Place.highway || c.place == Place.privateOpenToPublic)
  && c.place != Place.enclosedPrivateStructure

/-- True if the vehicle must be released on the owner's demand under the 48-hour rule (P02, P03). Does not cover earlier release at the authority's discretion. -/
-- "the vehicle shall be released upon the expiration of 48 hours after the removal ... upon demand
-- of the owner. When determining the 48-hour period, weekends, and holidays shall not be included."
-- The input already counts only non-weekend, non-holiday hours; 48 counted hours is "expiration".
def mustRelease (c : Case) : Bool :=
  c.removed && c.ownerDemanded && Nat.ble 48 c.countedHoursSinceRemoval

/-- True if cargo within the vehicle may be removed or transferred to another vehicle (P04). -/
-- "when a motor vehicle to be inspected pursuant to subdivision (a) is a commercial vehicle, any
-- cargo within the vehicle may be removed or transferred to another vehicle."
-- Read: applies to a vehicle that may be (or has been) removed under subdivision (a).
def mayMoveCargo (c : Case) : Bool :=
  c.isCommercialVehicle && (mayRemove c || c.removed)

/-- Test helper: a hit-and-run vehicle on a highway, with a peace officer. -/
def hitRun : Case :=
  { actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true,
    withinTerritory := true, place := Place.highway }

#guard mayRemove hitRun = true
#guard mayRemove { hitRun with actor := Actor.trafficOrParkingEmployee } = true
#guard mayRemove { hitRun with actor := Actor.other } = false
#guard mayRemove { hitRun with place := Place.privateOpenToPublic } = true
#guard mayRemove { hitRun with place := Place.enclosedPrivateStructure } = false
#guard mayRemove { hitRun with place := Place.privateNotOpen } = false
#guard mayRemove { hitRun with reasonableCause := false } = false
#guard mayRemove { hitRun with operatorFailedToComply := false } = false
#guard mayRemove { hitRun with withinTerritory := false } = false
#guard mustRelease { removed := true, ownerDemanded := true, countedHoursSinceRemoval := 47 } = false
#guard mustRelease { removed := true, ownerDemanded := true, countedHoursSinceRemoval := 48 } = true
#guard mustRelease { removed := true, ownerDemanded := true, countedHoursSinceRemoval := 49 } = true
#guard mustRelease { removed := true, ownerDemanded := false, countedHoursSinceRemoval := 60 } = false
#guard mayMoveCargo { hitRun with isCommercialVehicle := true } = true
#guard mayMoveCargo hitRun = false
#guard mayMoveCargo { isCommercialVehicle := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- peace officer, highway (P01): all P01 conditions met
#guard (mayRemove {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.highway} == true)

-- traffic employee, highway (P01): salaried traffic/parking employee also covered
#guard (mayRemove {actor := Actor.trafficOrParkingEmployee, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.highway} == true)

-- other actor (P01): only peace officers and traffic/parking employees
#guard (mayRemove {actor := Actor.other, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.highway} == false)

-- no reasonable cause (P01): requires reasonable cause to believe hit-and-run
#guard (mayRemove {actor := Actor.peaceOfficer, reasonableCause := false, operatorFailedToComply := true, withinTerritory := true, place := Place.highway} == false)

-- operator complied (P01): operator must have failed to stop and comply
#guard (mayRemove {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := false, withinTerritory := true, place := Place.highway} == false)

-- outside territory (P01): must be within territorial limits
#guard (mayRemove {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true, withinTerritory := false, place := Place.highway} == false)

-- private property open to public (P01): private property open to the general public is covered
#guard (mayRemove {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.privateOpenToPublic} == true)

-- private property not open (P01): only private property open to the general public
#guard (mayRemove {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.privateNotOpen} == false)

-- enclosed private structure (P01 P05): no removal from enclosed structure on private property not open to public
#guard (mayRemove {actor := Actor.trafficOrParkingEmployee, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.enclosedPrivateStructure} == false)

-- release at exactly 48 hours (P02 P03): 48 hours have expired
#guard (mustRelease {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.highway, removed := true, ownerDemanded := true, countedHoursSinceRemoval := 48} == true)

-- 47 counted hours (P02 P03): 48 hours not yet expired
#guard (mustRelease {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.highway, removed := true, ownerDemanded := true, countedHoursSinceRemoval := 47} == false)

-- 49 counted hours (P02 P03): past 48 hours
#guard (mustRelease {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.highway, removed := true, ownerDemanded := true, countedHoursSinceRemoval := 49} == true)

-- no owner demand (P02): release is upon demand of the owner
#guard (mustRelease {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.highway, removed := true, ownerDemanded := false, countedHoursSinceRemoval := 72} == false)

-- zero hours (P02): period not expired
#guard (mustRelease {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.highway, removed := true, ownerDemanded := true, countedHoursSinceRemoval := 0} == false)

-- commercial vehicle cargo (P04): cargo of commercial vehicle to be inspected may be removed or transferred
#guard (mayMoveCargo {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.highway, isCommercialVehicle := true, removed := true} == true)

-- non-commercial vehicle cargo (P04): P04 applies only to commercial vehicles
#guard (mayMoveCargo {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.highway, isCommercialVehicle := false, removed := true} == false)

-- commercial, highway, release too (P02 P04): commercial status does not change the vehicle's 48-hour release
#guard (mustRelease {actor := Actor.peaceOfficer, reasonableCause := true, operatorFailedToComply := true, withinTerritory := true, place := Place.highway, isCommercialVehicle := true, removed := true, ownerDemanded := true, countedHoursSinceRemoval := 48} == true)

end CaliforniaLaw.VEH.S22655
