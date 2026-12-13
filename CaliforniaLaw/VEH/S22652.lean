/-!
# Vehicle Code § 22652

Status: **passed**

## The law

Stats. 2004, Ch. 404, Sec. 17 (SB 1725, 2003-04 session). In force from 2005-01-01.

**P01** (a) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, or any regularly employed and salaried employee engaged in directing traffic or enforcing parking laws and regulations of a city, county, or jurisdiction of a state agency may remove any vehicle from a stall or space designated for physically disabled persons pursuant to Section 22511.7 or 22511.8, located within the jurisdictional limits in which the officer or employee is authorized to act, if the vehicle is parked in
violation of Section 22507.8 and if the police or sheriff’s department or the Department of the California Highway Patrol is notified.

**P02** (b) In a privately or publicly owned or operated offstreet parking facility, this section applies only to those stalls and spaces if the posting requirements under subdivisions (a) and (d) of Section 22511.8 have been complied with and if the stalls or spaces are clearly signed or marked.
-/

/-!
## Choices made where the text is open

- P01: "if ... the police or sheriff's department or the Department of the California Highway Patrol is notified" does not say whether notification must come before removal. Modelled as a plain condition (notified = true).
-/

namespace CaliforniaLaw.VEH.S22652

/-- Who is acting (P01). -/
inductive Actor where
  /-- A peace officer as defined in Penal Code Chapter 4.5 (Section 830 ff.). -/
  | peaceOfficer
  /-- A regularly employed and salaried employee engaged in directing traffic or enforcing parking laws of a city, county, or state agency jurisdiction. -/
  | trafficOrParkingEmployee
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Where the vehicle is parked (P02). -/
inductive Place where
  /-- On a street or other place that is not an offstreet parking facility. -/
  | onStreet
  /-- A privately or publicly owned or operated offstreet parking facility. -/
  | offstreetFacility
  deriving DecidableEq, Repr

/-- One removal situation. -/
structure Case where
  /-- Who wants to remove the vehicle (P01). -/
  actor : Actor := Actor.other
  /-- The location is within the jurisdictional limits in which the officer or employee is authorized to act (P01). -/
  withinAuthorizedJurisdiction : Bool := false
  /-- The vehicle is in a stall or space designated for physically disabled persons under Section 22511.7 or 22511.8 (P01). -/
  inDisabledStall : Bool := false
  /-- The vehicle is parked in violation of Section 22507.8 (P01). -/
  parkedInViolation22507_8 : Bool := false
  /-- The police or sheriff's department or the California Highway Patrol is notified (P01). -/
  authoritiesNotified : Bool := false
  /-- Where the stall is (P02). -/
  place : Place := Place.onStreet
  /-- The posting requirements under subdivisions (a) and (d) of Section 22511.8 have been complied with (P02). -/
  postingRequirementsMet : Bool := false
  /-- The stalls or spaces are clearly signed or marked (P02). -/
  clearlySignedOrMarked : Bool := false
  deriving DecidableEq, Repr

/-- True if the person may remove the vehicle under this section. Does not cover towing fees, liability, or other removal authority. -/
-- P01: "A peace officer ... or any regularly employed and salaried employee engaged in directing
-- traffic or enforcing parking laws ... may remove any vehicle from a stall or space designated for
-- physically disabled persons ... located within the jurisdictional limits in which the officer or
-- employee is authorized to act, if the vehicle is parked in violation of Section 22507.8 and if the
-- police or sheriff's department or the Department of the California Highway Patrol is notified."
-- P02: "In a privately or publicly owned or operated offstreet parking facility, this section applies
-- only to those stalls and spaces if the posting requirements ... have been complied with and if the
-- stalls or spaces are clearly signed or marked." Both P02 conditions are required (and).
def mayRemove (c : Case) : Bool :=
  (match c.actor with
    | Actor.peaceOfficer => true
    | Actor.trafficOrParkingEmployee => true
    | Actor.other => false)
  && c.withinAuthorizedJurisdiction
  && c.inDisabledStall
  && c.parkedInViolation22507_8
  && c.authoritiesNotified
  && (match c.place with
      | Place.onStreet => true
      | Place.offstreetFacility => c.postingRequirementsMet && c.clearlySignedOrMarked)

#guard mayRemove ({ actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true } : Case) = true
#guard mayRemove ({ actor := Actor.trafficOrParkingEmployee, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true } : Case) = true
#guard mayRemove ({ actor := Actor.other, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true } : Case) = false
#guard mayRemove ({ actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := false, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true } : Case) = false
#guard mayRemove ({ actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := false, parkedInViolation22507_8 := true, authoritiesNotified := true } : Case) = false
#guard mayRemove ({ actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := false, authoritiesNotified := true } : Case) = false
#guard mayRemove ({ actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := false } : Case) = false
#guard mayRemove ({ actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true, place := Place.offstreetFacility } : Case) = false
#guard mayRemove ({ actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true, place := Place.offstreetFacility, postingRequirementsMet := true } : Case) = false
#guard mayRemove ({ actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true, place := Place.offstreetFacility, clearlySignedOrMarked := true } : Case) = false
#guard mayRemove ({ actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true, place := Place.offstreetFacility, postingRequirementsMet := true, clearlySignedOrMarked := true } : Case) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- peace officer, all P01 conditions, on street (P01): every P01 condition is met and P02 only limits offstreet facilities
#guard (mayRemove {actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true} == true)

-- traffic employee, all P01 conditions (P01): salaried traffic/parking employee is an authorized remover
#guard (mayRemove {actor := Actor.trafficOrParkingEmployee, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true} == true)

-- other person (P01): only peace officers or listed employees may remove
#guard (mayRemove {actor := Actor.other, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true} == false)

-- authorities not notified (P01): removal requires that police, sheriff or CHP is notified
#guard (mayRemove {actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := false} == false)

-- outside jurisdiction (P01): stall must be within limits where officer may act
#guard (mayRemove {actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := false, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true} == false)

-- not a disabled stall (P01): section covers only designated disabled stalls
#guard (mayRemove {actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := false, parkedInViolation22507_8 := true, authoritiesNotified := true} == false)

-- no 22507.8 violation (P01): vehicle must be parked in violation of 22507.8
#guard (mayRemove {actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := false, authoritiesNotified := true} == false)

-- offstreet, posting met and signed (P01 P02): both P02 conditions met
#guard (mayRemove {actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true, place := Place.offstreetFacility, postingRequirementsMet := true, clearlySignedOrMarked := true} == true)

-- offstreet, posting met but not signed (P01 P02): offstreet stalls must also be clearly signed or marked
#guard (mayRemove {actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true, place := Place.offstreetFacility, postingRequirementsMet := true, clearlySignedOrMarked := false} == false)

-- offstreet, signed but posting not met (P01 P02): posting requirements of 22511.8(a),(d) must be complied with
#guard (mayRemove {actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true, place := Place.offstreetFacility, postingRequirementsMet := false, clearlySignedOrMarked := true} == false)

-- offstreet, neither (P01 P02): neither P02 condition met
#guard (mayRemove {actor := Actor.trafficOrParkingEmployee, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true, place := Place.offstreetFacility} == false)

-- on street, P02 facts false (P01 P02): P02 limits apply only in offstreet parking facilities
#guard (mayRemove {actor := Actor.trafficOrParkingEmployee, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true, place := Place.onStreet, postingRequirementsMet := false, clearlySignedOrMarked := false} == true)

-- offstreet all met but other actor (P01 P02): P02 compliance does not authorize unlisted persons
#guard (mayRemove {actor := Actor.other, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := true, place := Place.offstreetFacility, postingRequirementsMet := true, clearlySignedOrMarked := true} == false)

-- offstreet all met but not notified (P01 P02): notification still required in offstreet facility
#guard (mayRemove {actor := Actor.peaceOfficer, withinAuthorizedJurisdiction := true, inDisabledStall := true, parkedInViolation22507_8 := true, authoritiesNotified := false, place := Place.offstreetFacility, postingRequirementsMet := true, clearlySignedOrMarked := true} == false)

end CaliforniaLaw.VEH.S22652
