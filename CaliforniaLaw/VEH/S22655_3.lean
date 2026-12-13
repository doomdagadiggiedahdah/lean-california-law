/-!
# Vehicle Code § 22655.3

Status: **passed**

## The law

Stats. 1988, Ch. 160, Sec. 181. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** Any peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, pursuing a fleeing or evading person in a motor vehicle may remove and store, or cause to be removed and stored, any vehicle used in violation of Section 2800.1 or 2800.2 from property other than that of the registered owner of the vehicle for the purposes of investigation, identification, or apprehension of the driver if the driver of the vehicle abandons the vehicle and leaves it unattended.

**P02** All towing and storage fees for a vehicle removed under this section shall be paid by the owner, unless the vehicle was stolen or taken without
permission.

**P03** No vehicle shall be impounded under this section if the driver is arrested before arrival of the towing equipment or if the registered owner is in the vehicle.

**P04** As used in this section, “remove and store a vehicle” means that the peace officer may cause the removal of a vehicle to, and storage of a vehicle in, a private lot where the vehicle may be secured by the owner of the facility or by the owner’s representative.

**P05** This section is not intended to change current statute and case law governing searches and seizures.
-/

/-!
## Choices made where the text is open

- P02 says fees are paid "by the owner". It is unclear whether that means the registered owner or any owner. The rule is only that the owner pays unless the vehicle was stolen or taken without permission.
- P03 bars impoundment if the driver is arrested before the towing equipment arrives. It is unclear whether an arrest before the tow is even called counts. I use the header fact as given.
- Whether "may remove and store" under P01 also needs the removal to be for the stated purposes (investigation, identification, apprehension) is not modelled. There is no header fact for purpose, so I assume it.
- Header gap: no fact says whether the towing equipment has arrived other than via the arrest fact.
- Who pays fees when the vehicle was removed without meeting this section's conditions: P02 covers only vehicles "removed under this section".
-/

/-!
## Points a checker marked as unclear or missing

- P01's purpose limitation (removal for investigation, identification, or apprehension of the driver) has no field; an officer removing for some other purpose would still get true.
- P04 (storage in a private lot) is not modeled.
-/

namespace CaliforniaLaw.VEH.S22655_3

/-- A vehicle abandoned during a pursuit. -/
structure Case where
  /-- The person is a peace officer as defined in Penal Code Chapter 4.5 (commencing with 830) (P01). -/
  isPeaceOfficer : Bool := false
  /-- The officer is pursuing a fleeing or evading person in a motor vehicle (P01). -/
  pursuingFleeingMotorVehicle : Bool := false
  /-- The vehicle was used in violation of Vehicle Code 2800.1 or 2800.2 (P01). -/
  usedInViolation2800 : Bool := false
  /-- The driver abandoned the vehicle and left it unattended (P01). -/
  driverAbandonedUnattended : Bool := false
  /-- The vehicle is on property that is not the registered owner's (P01). -/
  onPropertyOtherThanOwners : Bool := true
  /-- The driver was arrested before the towing equipment arrived (P03). -/
  driverArrestedBeforeTowArrived : Bool := false
  /-- The registered owner is in the vehicle (P03). -/
  registeredOwnerInVehicle : Bool := false
  /-- The vehicle was stolen or taken without permission (P02). -/
  stolenOrTakenWithoutPermission : Bool := false
  deriving DecidableEq, Repr

/-- Whether the officer may remove and store (impound) the vehicle under this section, for
investigation, identification or apprehension of the driver (P01, P03). Does not cover searches
(P05). -/
-- "Any peace officer ... pursuing a fleeing or evading person in a motor vehicle may remove and
-- store ... any vehicle used in violation of Section 2800.1 or 2800.2 from property other than that
-- of the registered owner of the vehicle ... if the driver of the vehicle abandons the vehicle and
-- leaves it unattended." (P01)
-- "No vehicle shall be impounded under this section if the driver is arrested before arrival of the
-- towing equipment or if the registered owner is in the vehicle." (P03)
def mayRemoveAndStore (c : Case) : Bool :=
  c.isPeaceOfficer && c.pursuingFleeingMotorVehicle && c.usedInViolation2800
    && c.driverAbandonedUnattended && c.onPropertyOtherThanOwners
    && !c.driverArrestedBeforeTowArrived && !c.registeredOwnerInVehicle

/-- Whether the vehicle's owner must pay the towing and storage fees for a vehicle removed under this
section (P02). Meaningful when removal was permitted. -/
-- "All towing and storage fees for a vehicle removed under this section shall be paid by the owner,
-- unless the vehicle was stolen or taken without permission." (P02)
def ownerPaysFees (c : Case) : Bool :=
  !c.stolenOrTakenWithoutPermission

def exampleOk : Case :=
  { isPeaceOfficer := true, pursuingFleeingMotorVehicle := true, usedInViolation2800 := true,
    driverAbandonedUnattended := true }

#guard mayRemoveAndStore exampleOk == true
#guard mayRemoveAndStore { exampleOk with isPeaceOfficer := false } == false
#guard mayRemoveAndStore { exampleOk with pursuingFleeingMotorVehicle := false } == false
#guard mayRemoveAndStore { exampleOk with usedInViolation2800 := false } == false
#guard mayRemoveAndStore { exampleOk with driverAbandonedUnattended := false } == false
#guard mayRemoveAndStore { exampleOk with onPropertyOtherThanOwners := false } == false
#guard mayRemoveAndStore { exampleOk with driverArrestedBeforeTowArrived := true } == false
#guard mayRemoveAndStore { exampleOk with registeredOwnerInVehicle := true } == false
#guard ownerPaysFees exampleOk == true
#guard ownerPaysFees { exampleOk with stolenOrTakenWithoutPermission := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): every P01 condition met, no P03 bar
#guard (mayRemoveAndStore {isPeaceOfficer := true, pursuingFleeingMotorVehicle := true, usedInViolation2800 := true, driverAbandonedUnattended := true} == true)

-- not a peace officer (P01): power is given to peace officers
#guard (mayRemoveAndStore {isPeaceOfficer := false, pursuingFleeingMotorVehicle := true, usedInViolation2800 := true, driverAbandonedUnattended := true} == false)

-- not pursuing (P01): officer must be pursuing
#guard (mayRemoveAndStore {isPeaceOfficer := true, pursuingFleeingMotorVehicle := false, usedInViolation2800 := true, driverAbandonedUnattended := true} == false)

-- no 2800 violation (P01): vehicle must be used in violation of 2800.1/2800.2
#guard (mayRemoveAndStore {isPeaceOfficer := true, pursuingFleeingMotorVehicle := true, usedInViolation2800 := false, driverAbandonedUnattended := true} == false)

-- not abandoned (P01): driver must abandon and leave it unattended
#guard (mayRemoveAndStore {isPeaceOfficer := true, pursuingFleeingMotorVehicle := true, usedInViolation2800 := true, driverAbandonedUnattended := false} == false)

-- on owner's property (P01): only from property other than the registered owner's
#guard (mayRemoveAndStore {isPeaceOfficer := true, pursuingFleeingMotorVehicle := true, usedInViolation2800 := true, driverAbandonedUnattended := true, onPropertyOtherThanOwners := false} == false)

-- driver arrested before tow (P01 P03): no impound if driver arrested before tow arrives
#guard (mayRemoveAndStore {isPeaceOfficer := true, pursuingFleeingMotorVehicle := true, usedInViolation2800 := true, driverAbandonedUnattended := true, driverArrestedBeforeTowArrived := true} == false)

-- owner in vehicle (P01 P03): no impound if registered owner is in the vehicle
#guard (mayRemoveAndStore {isPeaceOfficer := true, pursuingFleeingMotorVehicle := true, usedInViolation2800 := true, driverAbandonedUnattended := true, registeredOwnerInVehicle := true} == false)

-- arrested and owner in vehicle (P03): both bars
#guard (mayRemoveAndStore {isPeaceOfficer := true, pursuingFleeingMotorVehicle := true, usedInViolation2800 := true, driverAbandonedUnattended := true, driverArrestedBeforeTowArrived := true, registeredOwnerInVehicle := true} == false)

-- stolen vehicle may still be removed (P01 P02): theft only affects who pays fees
#guard (mayRemoveAndStore {isPeaceOfficer := true, pursuingFleeingMotorVehicle := true, usedInViolation2800 := true, driverAbandonedUnattended := true, stolenOrTakenWithoutPermission := true} == true)

-- fees, not stolen (P02): owner pays towing and storage
#guard (ownerPaysFees {isPeaceOfficer := true, pursuingFleeingMotorVehicle := true, usedInViolation2800 := true, driverAbandonedUnattended := true} == true)

-- fees, stolen (P02): stolen or taken without permission exception
#guard (ownerPaysFees {isPeaceOfficer := true, pursuingFleeingMotorVehicle := true, usedInViolation2800 := true, driverAbandonedUnattended := true, stolenOrTakenWithoutPermission := true} == false)

-- nothing true (P01): no condition met
#guard (mayRemoveAndStore {onPropertyOtherThanOwners := false} == false)

end CaliforniaLaw.VEH.S22655_3
