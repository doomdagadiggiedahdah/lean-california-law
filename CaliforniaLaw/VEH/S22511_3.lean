/-!
# Vehicle Code § 22511.3

Status: **passed**

## The law

Stats. 2008, Ch. 588, Sec. 1 (AB 190, 2007-08 session). In force from 2009-01-01.

**P01** (a) A veteran displaying special license plates issued under Section 5101.3, 5101.4, 5101.5, 5101.6, or 5101.8 may park his or her motor vehicle, weighing not more than 6,000 pounds gross weight, without charge, in a metered parking space.

**P02** (b) Nothing in this section restricts the rights of a person displaying either a special identification license plate issued pursuant to Section 5007 or a distinguishing placard issued pursuant to Section 22511.55 or 22511.59.

**P03** (c) (1) This section does not exempt a vehicle displaying special license plates issued under Section 5101.3, 5101.4, 5101.5, 5101.6, or 5101.8 from compliance with any other state law or ordinance, including, but not limited to, vehicle height restrictions, zones that prohibit stopping, parking, or standing of all vehicles, parking time limitations, street sweeping, restrictions of the parking space to a particular type of vehicle, or the parking of a vehicle that is involved in the operation of a street vending business.

**P04** (2) This section does not authorize a vehicle displaying special license plates issued under Section 5101.3, 5101.4, 5101.5, 5101.6, or 5101.8 to park in a state parking facility that is designated only for state employees.

**P05** (3) This section does not authorize a vehicle displaying
special license plates issued under Section 5101.3, 5101.4, 5101.5, 5101.6, or 5101.8 to park during time periods other than the normal business hours of, or the maximum time allotted by, a state or local authority parking facility.

**P06** (4) This section does not require the state or a local authority to designate specific parking spaces for vehicles displaying special license plates issued under Section 5101.3, 5101.4, 5101.5, 5101.6, or 5101.8.

**P07** (d) A local authority’s compliance with subdivision (a) is solely contingent upon the approval of its governing body.
-/

/-!
## Choices made where the text is open

- (d) says a local authority's compliance is "solely contingent upon" governing body approval. I read it as: in a local-authority space, free parking is available only if the governing body approved. Is that right?
- The header has no flag for whether the veteran is actually a veteran apart from the plates (folded into hasVeteranPlates). Fine as is unless plates can be displayed by a non-veteran.
- Header has no field for state-run (non-local) metered spaces needing separate treatment; I treat them as needing no approval.
- Whether parking without charge at a meter controlled by the state (not a local authority) needs any approval: P07 names only local authorities, so I treated state meters as needing none, but the section does not say so directly.
-/

/-!
## Points a checker marked as unclear or missing

- P03 lists 'the parking of a vehicle that is involved in the operation of a street vending business' among the laws the veteran is not exempt from. Read literally, it only keeps vending-parking laws in force. The code denies free parking to any vending vehicle outright. That is a fair reading of the intent but stricter than the literal one.
- P03 says 'including, but not limited to'. Any other state law or ordinance the vehicle violates cannot be expressed in the facts, so it would still get free parking.
- hasVeteranPlates merges 'is a veteran', 'plates under the listed sections' and 'his or her vehicle' into one flag, so those conditions cannot be tested separately.
-/

namespace CaliforniaLaw.VEH.S22511_3

/-- One veteran parking situation (VEH 22511.3). -/
structure Case where
  /-- P01: the vehicle displays special license plates issued under Section 5101.3, 5101.4,
      5101.5, 5101.6, or 5101.8 and the driver is a veteran. -/
  hasVeteranPlates : Bool := false
  /-- P01: gross weight of the vehicle in pounds. -/
  grossWeightPounds : Nat := 0
  /-- P01: the space is a metered parking space. -/
  isMeteredSpace : Bool := false
  /-- P03: vehicle violates a vehicle height restriction. -/
  violatesHeightRestriction : Bool := false
  /-- P03: parking is in a zone that prohibits stopping, parking, or standing of all vehicles. -/
  inNoStoppingZone : Bool := false
  /-- P03, P05: the parking exceeds a parking time limitation or the maximum time allotted. -/
  exceedsTimeLimit : Bool := false
  /-- P03: parking conflicts with street sweeping. -/
  violatesStreetSweeping : Bool := false
  /-- P03: the space is restricted to a particular type of vehicle and this vehicle is not that type. -/
  spaceRestrictedToOtherVehicleType : Bool := false
  /-- P03: the vehicle is involved in the operation of a street vending business. -/
  isStreetVendingVehicle : Bool := false
  /-- P04: the space is in a state parking facility designated only for state employees. -/
  inStateEmployeesOnlyFacility : Bool := false
  /-- P05: parking occurs during the normal business hours of the state or local authority
      parking facility (false if outside those hours). -/
  withinNormalBusinessHours : Bool := true
  /-- P07: the meter is controlled by a local authority. -/
  isLocalAuthoritySpace : Bool := false
  /-- P07: that local authority's governing body has approved complying with subdivision (a). -/
  governingBodyApproved : Bool := false
  deriving DecidableEq, Repr

/-- True when the vehicle may park in the metered space without charge under this section
    (subdivision (a), as limited by (c) and (d)). Does NOT cover placard/Section 5007 rights
    in (b) or other laws' consequences. -/
-- (a) "A veteran displaying special license plates ... may park his or her motor vehicle,
-- weighing not more than 6,000 pounds gross weight, without charge, in a metered parking space."
-- (c)(1) "does not exempt a vehicle ... from compliance with any other state law or ordinance,
-- including ... vehicle height restrictions, zones that prohibit stopping, parking, or standing
-- of all vehicles, parking time limitations, street sweeping, restrictions of the parking space
-- to a particular type of vehicle, or the parking of a vehicle ... [in] a street vending business."
-- (c)(2) no state-employee-only facility. (c)(3) no parking outside normal business hours or
-- beyond the maximum time allotted. (c)(4) no duty to designate spaces (no code needed).
-- (d) "A local authority's compliance ... is solely contingent upon the approval of its
-- governing body." Read: in a local-authority space, no free parking without approval.
def mayParkFree (c : Case) : Bool :=
  c.hasVeteranPlates && c.isMeteredSpace && decide (c.grossWeightPounds ≤ 6000)
  && !c.violatesHeightRestriction && !c.inNoStoppingZone && !c.exceedsTimeLimit
  && !c.violatesStreetSweeping && !c.spaceRestrictedToOtherVehicleType
  && !c.isStreetVendingVehicle && !c.inStateEmployeesOnlyFacility
  && c.withinNormalBusinessHours
  && (!c.isLocalAuthoritySpace || c.governingBodyApproved)

#guard mayParkFree { hasVeteranPlates := true, isMeteredSpace := true, grossWeightPounds := 6000 } = true
#guard mayParkFree { hasVeteranPlates := true, isMeteredSpace := true, grossWeightPounds := 6001 } = false
#guard mayParkFree { hasVeteranPlates := true, isMeteredSpace := true, grossWeightPounds := 5999 } = true
#guard mayParkFree { isMeteredSpace := true } = false
#guard mayParkFree { hasVeteranPlates := true } = false
#guard mayParkFree { hasVeteranPlates := true, isMeteredSpace := true, exceedsTimeLimit := true } = false
#guard mayParkFree { hasVeteranPlates := true, isMeteredSpace := true, inStateEmployeesOnlyFacility := true } = false
#guard mayParkFree { hasVeteranPlates := true, isMeteredSpace := true, withinNormalBusinessHours := false } = false
#guard mayParkFree { hasVeteranPlates := true, isMeteredSpace := true, isLocalAuthoritySpace := true } = false
#guard mayParkFree { hasVeteranPlates := true, isMeteredSpace := true, isLocalAuthoritySpace := true, governingBodyApproved := true } = true
#guard mayParkFree { hasVeteranPlates := true, isMeteredSpace := true, isStreetVendingVehicle := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- veteran plates, 6000 lb, metered (P01): not more than 6,000 pounds
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 6000, isMeteredSpace := true} == true)

-- veteran plates, 5999 lb (P01): under 6,000
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 5999, isMeteredSpace := true} == true)

-- veteran plates, 6001 lb (P01): more than 6,000 pounds
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 6001, isMeteredSpace := true} == false)

-- no veteran plates (P01): requires special plates
#guard (mayParkFree {hasVeteranPlates := false, grossWeightPounds := 3000, isMeteredSpace := true} == false)

-- not a metered space (P01): applies only to metered spaces
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := false} == false)

-- height restriction (P03): no exemption from height restrictions
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := true, violatesHeightRestriction := true} == false)

-- no stopping zone (P03): no exemption from no-stopping zones
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := true, inNoStoppingZone := true} == false)

-- exceeds time limit (P03 P05): time limits and maximum time still apply
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := true, exceedsTimeLimit := true} == false)

-- street sweeping (P03): no exemption from street sweeping
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := true, violatesStreetSweeping := true} == false)

-- space for other vehicle type (P03): no exemption from vehicle-type restrictions
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := true, spaceRestrictedToOtherVehicleType := true} == false)

-- street vending vehicle (P03): no exemption for street vending
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := true, isStreetVendingVehicle := true} == false)

-- state employees only facility (P04): not authorized to park there
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := true, inStateEmployeesOnlyFacility := true} == false)

-- outside business hours (P05): not authorized outside normal business hours
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := true, withinNormalBusinessHours := false} == false)

-- local authority not approved (P07): local compliance contingent on governing body approval
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := true, isLocalAuthoritySpace := true, governingBodyApproved := false} == false)

-- local authority approved (P01 P07): approval given, all else met
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := true, isLocalAuthoritySpace := true, governingBodyApproved := true} == true)

-- local approved but 6001 lb (P01 P07): weight limit still applies
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 6001, isMeteredSpace := true, isLocalAuthoritySpace := true, governingBodyApproved := true} == false)

-- local approved, 6000 lb (P01 P07): exactly at weight limit, approved
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 6000, isMeteredSpace := true, isLocalAuthoritySpace := true, governingBodyApproved := true} == true)

-- non-local meter needs no approval (P01 P07): approval condition only for local authorities
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := true, isLocalAuthoritySpace := false, governingBodyApproved := false} == true)

-- approved local but outside hours (P05 P07): approval does not override hours limit
#guard (mayParkFree {hasVeteranPlates := true, grossWeightPounds := 3000, isMeteredSpace := true, isLocalAuthoritySpace := true, governingBodyApproved := true, withinNormalBusinessHours := false} == false)

end CaliforniaLaw.VEH.S22511_3
