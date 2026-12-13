/-!
# Vehicle Code § 23213

Status: **passed**

## The law

Stats. 1982, Ch. 1339, Sec. 30. In force from 1982-09-24.

**P01** No patient or other person residing in a social rehabilitation facility licensed pursuant to Chapter 3 (commencing with Section 1500) of Division 2 of the Health and Safety Code for the rehabilitation of persons who have abused alcohol or drugs, shall have a motor vehicle registered in the name of that patient or person on or near the premises of that facility unless the patient or person has an operator’s license issued pursuant to this code which is not suspended or revoked.
-/

/-!
## Choices made where the text is open

- "Not suspended or revoked" is read as the license being neither suspended nor revoked; "suspended or revoked" in the header is one flag.
- "On or near the premises" is taken as a given fact; no distance is stated.
- The license exception is read as lifting the prohibition entirely; the text does not say whether the license must be valid for the vehicle's class.
-/

/-!
## Points a checker marked as unclear or missing

- 'near the premises' has no defined distance. The code leaves it to a Bool fact, which is fair.
-/

namespace CaliforniaLaw.VEH.S23213

/-- Facts about a person and a motor vehicle (VEH 23213). -/
structure Case where
  /-- The person is a patient or other resident of a social rehabilitation facility licensed under Chapter 3 (Section 1500 and following) of Division 2 of the Health and Safety Code (P01). -/
  residesInLicensedFacility : Bool := false
  /-- The facility is for rehabilitating persons who have abused alcohol or drugs (P01). -/
  facilityForAlcoholOrDrugAbuse : Bool := false
  /-- The motor vehicle is registered in the name of that person (P01). -/
  vehicleRegisteredInPersonsName : Bool := false
  /-- The vehicle is on or near the premises of the facility (P01). -/
  vehicleOnOrNearPremises : Bool := false
  /-- The person has an operator's license issued under the Vehicle Code (P01). -/
  hasOperatorsLicense : Bool := false
  /-- That license is suspended or revoked (P01). -/
  licenseSuspendedOrRevoked : Bool := false
  deriving DecidableEq, Repr

/-- Whether having the vehicle registered in the person's name on or near the premises is prohibited. True means prohibited. Does NOT cover penalties. -/
-- P01: "No patient or other person residing in a social rehabilitation facility ... shall have a motor vehicle registered in the name of that patient or person on or near the premises of that facility unless the patient or person has an operator's license ... which is not suspended or revoked."
-- The "unless" attaches to the whole prohibition: a valid license (held and not suspended or revoked) lifts it.
def registrationProhibited (c : Case) : Bool :=
  c.residesInLicensedFacility && c.facilityForAlcoholOrDrugAbuse
    && c.vehicleRegisteredInPersonsName && c.vehicleOnOrNearPremises
    && !(c.hasOperatorsLicense && !c.licenseSuspendedOrRevoked)

#guard registrationProhibited {} == false
#guard registrationProhibited { residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true } == true
#guard registrationProhibited { residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true, hasOperatorsLicense := true } == false
#guard registrationProhibited { residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true, hasOperatorsLicense := true, licenseSuspendedOrRevoked := true } == true
#guard registrationProhibited { residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true, licenseSuspendedOrRevoked := true } == true
#guard registrationProhibited { residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := false, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true } == false
#guard registrationProhibited { residesInLicensedFacility := false, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true } == false
#guard registrationProhibited { residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := false, vehicleOnOrNearPremises := true } == false
#guard registrationProhibited { residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- resident, no license (P01): no operator's license
#guard (registrationProhibited {residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true} == true)

-- resident, valid license (P01): license not suspended or revoked
#guard (registrationProhibited {residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true, hasOperatorsLicense := true} == false)

-- resident, suspended license (P01): license suspended or revoked
#guard (registrationProhibited {residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true, hasOperatorsLicense := true, licenseSuspendedOrRevoked := true} == true)

-- not a resident (P01): applies only to residents
#guard (registrationProhibited {facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true} == false)

-- facility not for alcohol or drugs (P01): facility type
#guard (registrationProhibited {residesInLicensedFacility := true, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true} == false)

-- not registered in person's name (P01): must be registered in that person's name
#guard (registrationProhibited {residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleOnOrNearPremises := true} == false)

-- not on or near premises (P01): must be on or near premises
#guard (registrationProhibited {residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true} == false)

-- suspended flag without license (P01): no license
#guard (registrationProhibited {residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true, licenseSuspendedOrRevoked := true} == true)

-- default (P01): no facts
#guard (registrationProhibited {} == false)

-- suspended license, not near (P01): not on or near premises
#guard (registrationProhibited {residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleRegisteredInPersonsName := true, hasOperatorsLicense := true, licenseSuspendedOrRevoked := true} == false)

-- suspended license, not registered (P01): not registered in person's name
#guard (registrationProhibited {residesInLicensedFacility := true, facilityForAlcoholOrDrugAbuse := true, vehicleOnOrNearPremises := true, hasOperatorsLicense := true, licenseSuspendedOrRevoked := true} == false)

-- non-resident, no license (P01): not a resident
#guard (registrationProhibited {vehicleRegisteredInPersonsName := true, vehicleOnOrNearPremises := true} == false)

end CaliforniaLaw.VEH.S23213
