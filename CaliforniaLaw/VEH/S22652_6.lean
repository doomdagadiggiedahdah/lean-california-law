/-!
# Vehicle Code § 22652.6

Status: **passed**

## The law

Stats. 1994, Ch. 221, Sec. 3 (SB 1378, 1993-94 session). In force from 1995-07-01.

**P01** Any peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, or any regularly employed and salaried employee engaged in directing traffic or enforcing parking laws and regulations of a city or county, may remove any vehicle parked or standing on the streets or highways or from a stall or space of a privately or publicly owned or operated offstreet parking facility within the jurisdiction of the city or county when the vehicle is in violation of a local ordinance or resolution adopted pursuant to Section
22511.57.
-/

/-!
## Choices made where the text is open

- Whether "within the jurisdiction of the city or county" limits streets and highways as well as offstreet facilities; a vehicle on a street outside the jurisdiction is left out.
-/

/-!
## Points a checker marked as unclear or missing

- Remover.trafficOrParkingEmployee bundles 'regularly employed and salaried' and 'of a city or county' into one constructor. A non-salaried or irregular employee must be encoded as Remover.other, and then the answer is correct.
- 'parked or standing' is folded into Location.streetOrHighway; this is acceptable.
-/

namespace CaliforniaLaw.VEH.S22652_6

/-- Who is removing the vehicle. -/
inductive Remover where
  /-- Peace officer as defined in Penal Code Ch. 4.5 (Section 830 et seq.) (P01). -/
  | peaceOfficer
  /-- Regularly employed and salaried employee of a city or county engaged in directing traffic or enforcing parking laws (P01). -/
  | trafficOrParkingEmployee
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Where the vehicle is. -/
inductive Location where
  /-- Parked or standing on a street or highway (P01). -/
  | streetOrHighway
  /-- In a stall or space of a privately or publicly owned or operated offstreet parking facility (P01). -/
  | offstreetFacility
  /-- Anywhere else. -/
  | elsewhere
  deriving DecidableEq, Repr

/-- Facts about one vehicle removal. -/
structure Case where
  /-- Who removes the vehicle (P01). For an employee, assume they work for the city or county whose jurisdiction applies. -/
  remover : Remover := Remover.other
  /-- Where the vehicle is parked or standing (P01). -/
  location : Location := Location.elsewhere
  /-- The location is within the jurisdiction of the city or county (P01). -/
  withinJurisdiction : Bool := true
  /-- The vehicle is in violation of a local ordinance or resolution adopted pursuant to Section 22511.57 (P01). -/
  violatesOrdinance22511_57 : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section authorizes the remover to remove the vehicle (P01). Does not cover other removal authority or procedures after removal. -/
-- "Any peace officer ... or any regularly employed and salaried employee engaged in directing
-- traffic or enforcing parking laws and regulations of a city or county, may remove any vehicle
-- parked or standing on the streets or highways or from a stall or space of a privately or publicly
-- owned or operated offstreet parking facility within the jurisdiction of the city or county when
-- the vehicle is in violation of a local ordinance or resolution adopted pursuant to Section 22511.57."
-- All four conditions (remover, location, jurisdiction, violation) are required together.
def mayRemove (c : Case) : Bool :=
  (c.remover == Remover.peaceOfficer || c.remover == Remover.trafficOrParkingEmployee)
  && (c.location == Location.streetOrHighway || c.location == Location.offstreetFacility)
  && c.withinJurisdiction
  && c.violatesOrdinance22511_57

#guard mayRemove { remover := Remover.peaceOfficer, location := Location.streetOrHighway, violatesOrdinance22511_57 := true } = true
#guard mayRemove { remover := Remover.trafficOrParkingEmployee, location := Location.offstreetFacility, violatesOrdinance22511_57 := true } = true
#guard mayRemove { remover := Remover.other, location := Location.streetOrHighway, violatesOrdinance22511_57 := true } = false
#guard mayRemove { remover := Remover.peaceOfficer, location := Location.elsewhere, violatesOrdinance22511_57 := true } = false
#guard mayRemove { remover := Remover.peaceOfficer, location := Location.streetOrHighway, violatesOrdinance22511_57 := false } = false
#guard mayRemove { remover := Remover.peaceOfficer, location := Location.streetOrHighway, withinJurisdiction := false, violatesOrdinance22511_57 := true } = false
#guard mayRemove {} = false
#guard mayRemove { remover := Remover.trafficOrParkingEmployee, location := Location.streetOrHighway, violatesOrdinance22511_57 := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- peace officer, street, violation (P01): all elements
#guard (mayRemove {remover := Remover.peaceOfficer, location := Location.streetOrHighway, violatesOrdinance22511_57 := true} == true)

-- parking employee, offstreet facility, violation (P01): all elements
#guard (mayRemove {remover := Remover.trafficOrParkingEmployee, location := Location.offstreetFacility, violatesOrdinance22511_57 := true} == true)

-- parking employee, street, violation (P01): all elements
#guard (mayRemove {remover := Remover.trafficOrParkingEmployee, location := Location.streetOrHighway, violatesOrdinance22511_57 := true} == true)

-- peace officer, offstreet facility, violation (P01): all elements
#guard (mayRemove {remover := Remover.peaceOfficer, location := Location.offstreetFacility, violatesOrdinance22511_57 := true} == true)

-- other remover (P01): not an authorized remover
#guard (mayRemove {remover := Remover.other, location := Location.streetOrHighway, violatesOrdinance22511_57 := true} == false)

-- elsewhere (P01): not a listed location
#guard (mayRemove {remover := Remover.peaceOfficer, location := Location.elsewhere, violatesOrdinance22511_57 := true} == false)

-- no ordinance violation, street (P01): violation required
#guard (mayRemove {remover := Remover.peaceOfficer, location := Location.streetOrHighway, violatesOrdinance22511_57 := false} == false)

-- no ordinance violation, facility (P01): violation required
#guard (mayRemove {remover := Remover.trafficOrParkingEmployee, location := Location.offstreetFacility, violatesOrdinance22511_57 := false} == false)

-- facility outside jurisdiction (P01): facility must be within the jurisdiction
#guard (mayRemove {remover := Remover.peaceOfficer, location := Location.offstreetFacility, withinJurisdiction := false, violatesOrdinance22511_57 := true} == false)

-- employee, facility outside jurisdiction (P01): facility must be within the jurisdiction
#guard (mayRemove {remover := Remover.trafficOrParkingEmployee, location := Location.offstreetFacility, withinJurisdiction := false, violatesOrdinance22511_57 := true} == false)

-- default case (P01): other remover, elsewhere, no violation
#guard (mayRemove {} == false)

-- other remover, facility (P01): not an authorized remover
#guard (mayRemove {remover := Remover.other, location := Location.offstreetFacility, violatesOrdinance22511_57 := true} == false)

end CaliforniaLaw.VEH.S22652_6
