/-!
# Vehicle Code § 22507.1

Status: **passed**

## The law

Stats. 2016, Ch. 86, Sec. 303 (SB 1171, 2015-16 session). In force from 2017-01-01.

**P01** (a) A local authority may, by ordinance or resolution, designate certain streets or portions of streets for the exclusive or nonexclusive parking privilege of motor vehicles participating in a car share vehicle program or ridesharing program.

**P02** The ordinance or resolution shall establish the criteria for a public or private company or organization to participate in the program, and may limit the types of motor vehicles that may be included in the program.

**P03** Under the car share vehicle program, a car share vehicle or ridesharing vehicle shall be assigned a permit, if necessary, by the local authority that allows that vehicle to park in the exclusive or nonexclusive designated parking areas.

**P04** (b) If exclusive parking privilege is authorized, the ordinance or resolution
described in subdivision (a) does not apply until signs or markings giving adequate notice thereof have been placed.

**P05** (c) A local ordinance or resolution adopted pursuant to subdivision (a) may contain provisions that are reasonable and necessary to ensure the effectiveness of a car share vehicle program or ridesharing program.

**P06** (d) For purposes of this section, a “car share vehicle” is a motor vehicle that is operated as part of a regional fleet by a public or private car sharing company or organization and provides hourly or daily service.
-/

/-!
## Choices made where the text is open

- "Ridesharing vehicle" and "ridesharing program" are not defined in this section; the header has no fact for them, so they are not modelled.
- The section gives no sign requirement for nonexclusive privilege, so ordinanceApplies is true there. Other law may differ.
- The "hourly or daily service" element is one yes/no flag in the header.
- Program criteria, permits and other local provisions are left to the local authority and not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- there is no field for whether the vehicle is a 'motor vehicle' (P06). It is assumed.
- the adoption power (P01-P03, P05) is not modeled: the program criteria, the vehicle-type limits, and permits 'if necessary'.
-/

namespace CaliforniaLaw.VEH.S22507_1

/-- Kind of parking privilege the local ordinance or resolution designates (P01, P04). -/
inductive Privilege where
  /-- Exclusive parking privilege. -/
  | exclusive
  /-- Nonexclusive parking privilege. -/
  | nonexclusive
  deriving DecidableEq, Repr

/-- A designated car share parking area and a vehicle. -/
structure Case where
  /-- Privilege designated by the ordinance or resolution (P04). -/
  privilege : Privilege := Privilege.exclusive
  /-- Signs or markings giving adequate notice have been placed (P04). -/
  signsPlaced : Bool := false
  /-- The vehicle is operated as part of a regional fleet (P06). -/
  inRegionalFleet : Bool := false
  /-- The fleet is run by a public or private car sharing company or organization (P06). -/
  byCarSharingOrg : Bool := false
  /-- The service provides hourly or daily service (P06). -/
  hourlyOrDailyService : Bool := false
  deriving DecidableEq, Repr

/-- Whether the ordinance or resolution is in effect: false for exclusive privilege until signs or markings are placed; true otherwise. Does NOT cover whether a given vehicle qualifies. -/
/- (b) "If exclusive parking privilege is authorized, the ordinance or resolution described in
   subdivision (a) does not apply until signs or markings giving adequate notice thereof have
   been placed." Nonexclusive: no such condition in this section. -/
def ordinanceApplies (c : Case) : Bool :=
  match c.privilege with
  | Privilege.exclusive => c.signsPlaced
  | Privilege.nonexclusive => true

/-- Whether the vehicle is a "car share vehicle" under subdivision (d). Does NOT cover ridesharing vehicles or program criteria set by the local authority. -/
/- (d) "a 'car share vehicle' is a motor vehicle that is operated as part of a regional fleet by a
   public or private car sharing company or organization and provides hourly or daily service."
   All three elements are required; "hourly or daily" is the alternative inside the last. -/
def isCarShareVehicle (c : Case) : Bool :=
  c.inRegionalFleet && c.byCarSharingOrg && c.hourlyOrDailyService

#guard !ordinanceApplies ({ privilege := Privilege.exclusive, signsPlaced := false } : Case)
#guard ordinanceApplies ({ privilege := Privilege.exclusive, signsPlaced := true } : Case)
#guard ordinanceApplies ({ privilege := Privilege.nonexclusive, signsPlaced := false } : Case)
#guard ordinanceApplies ({ privilege := Privilege.nonexclusive, signsPlaced := true } : Case)
#guard isCarShareVehicle ({ inRegionalFleet := true, byCarSharingOrg := true, hourlyOrDailyService := true } : Case)
#guard !isCarShareVehicle ({ inRegionalFleet := false, byCarSharingOrg := true, hourlyOrDailyService := true } : Case)
#guard !isCarShareVehicle ({ inRegionalFleet := true, byCarSharingOrg := false, hourlyOrDailyService := true } : Case)
#guard !isCarShareVehicle ({ inRegionalFleet := true, byCarSharingOrg := true, hourlyOrDailyService := false } : Case)
#guard !isCarShareVehicle ({} : Case)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exclusive, no signs (P04): exclusive privilege not effective until signs placed
#guard (ordinanceApplies {} == false)

-- exclusive, signs placed (P04): signs placed
#guard (ordinanceApplies {signsPlaced := true} == true)

-- nonexclusive, no signs (P01 P04): sign condition only for exclusive
#guard (ordinanceApplies {privilege := Privilege.nonexclusive} == true)

-- nonexclusive, signs (P01 P04): applies
#guard (ordinanceApplies {privilege := Privilege.nonexclusive, signsPlaced := true} == true)

-- all three car share elements (P06): meets the definition
#guard (isCarShareVehicle {inRegionalFleet := true, byCarSharingOrg := true, hourlyOrDailyService := true} == true)

-- not in regional fleet (P06): must be in a regional fleet
#guard (isCarShareVehicle {byCarSharingOrg := true, hourlyOrDailyService := true} == false)

-- not car sharing org (P06): must be a car sharing company or organization
#guard (isCarShareVehicle {inRegionalFleet := true, hourlyOrDailyService := true} == false)

-- no hourly/daily service (P06): must provide hourly or daily service
#guard (isCarShareVehicle {inRegionalFleet := true, byCarSharingOrg := true} == false)

-- none (P06): no elements
#guard (isCarShareVehicle {} == false)

-- only regional fleet (P06): missing org and service
#guard (isCarShareVehicle {inRegionalFleet := true} == false)

-- only car sharing org (P06): missing fleet and service
#guard (isCarShareVehicle {byCarSharingOrg := true} == false)

-- only hourly service (P06): missing fleet and org
#guard (isCarShareVehicle {hourlyOrDailyService := true} == false)

-- car share vehicle, nonexclusive area, no signs (P04 P06): definition does not depend on signs or privilege
#guard (isCarShareVehicle {privilege := Privilege.nonexclusive, inRegionalFleet := true, byCarSharingOrg := true, hourlyOrDailyService := true} == true)

-- exclusive no signs even with qualifying vehicle (P04): exclusive needs signs
#guard (ordinanceApplies {inRegionalFleet := true, byCarSharingOrg := true, hourlyOrDailyService := true} == false)

end CaliforniaLaw.VEH.S22507_1
