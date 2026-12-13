/-!
# Vehicle Code § 23229

Status: **passed**

## The law

Stats. 2019, Ch. 636, Sec. 8 (AB 1810, 2019-20 session). In force from 2020-01-01.

**P01** (a) Except as provided in Section 23229.1, Section 23221, as it applies to an alcoholic beverage, and Section 23223 do not apply to passengers in any bus, taxicab, or limousine for hire licensed to transport passengers pursuant to the Public Utilities Code or proper local authority, the living quarters of a housecar or camper, or of a pedicab operated pursuant to Article 4.5 (commencing with Section 21215) of Chapter 1.

**P02** (b) Except as provided in Section
23229.1, Section 23225 does not apply to the driver or owner of a bus, taxicab, or limousine for hire licensed to transport passengers pursuant to the Public Utilities Code or proper local authority, or of a pedicab operated pursuant to Article 4.5 (commencing with Section 21215) of Chapter 1.
-/

/-!
## Choices made where the text is open

- In (a), does "passengers in" apply to the housecar/camper living quarters and the pedicab, or only to the bus/taxicab/limousine? I applied it to all three.
- In (a), "Section 23221, as it applies to an alcoholic beverage" is read as exempting only when the item is an alcoholic beverage.
- Is the pedicab driver (as opposed to a passenger) covered by (a)? I read no: (a) covers passengers only, (b) covers driver or owner only.
- Is a person in the living quarters of a housecar who is a driver or owner covered for 23221/23223? I read no (passengers only).
-/

/-!
## Points a checker marked as unclear or missing

- P01 says 'the living quarters of a housecar or camper, or of a pedicab'. The code reads it as passengers in a pedicab, which is a fair reading.
- the code treats section23229_1Applies as removing every exemption, including the passenger exemption in (a). Because the flag is defined as 'Section 23229.1 makes the provision apply anyway', this is consistent.
-/

namespace CaliforniaLaw.VEH.S23229

/-- Which Vehicle Code provision is being asked about. -/
inductive Provision where
  /-- Section 23221 as it applies to an alcoholic beverage (P01). -/
  | s23221
  /-- Section 23223 (P01, P02 context). -/
  | s23223
  /-- Section 23225 (P02). -/
  | s23225
  deriving DecidableEq, Repr

/-- Kind of vehicle or place involved. -/
inductive Place where
  /-- P01, P02: a bus, taxicab, or limousine for hire licensed to transport passengers under the
  Public Utilities Code or by proper local authority. -/
  | licensedForHireVehicle
  /-- P01: the living quarters of a housecar or camper. -/
  | housecarOrCamperLivingQuarters
  /-- P01, P02: a pedicab operated pursuant to Article 4.5 (Section 21215 ff.) of Chapter 1. -/
  | pedicab
  /-- Any other vehicle or place. -/
  | other
  deriving DecidableEq, Repr

/-- Who the person is. -/
inductive Role where
  /-- A passenger (P01). -/
  | passenger
  /-- The driver or owner of the vehicle (P02). -/
  | driverOrOwner
  deriving DecidableEq, Repr

/-- Facts for VEH 23229. -/
structure Case where
  /-- The provision whose application is asked about. -/
  provision : Provision
  /-- Vehicle or place involved. -/
  place : Place
  /-- Role of the person asked about. -/
  role : Role
  /-- P01: for Section 23221, the thing at issue is an alcoholic beverage. -/
  isAlcoholicBeverage : Bool := false
  /-- P01, P02: Section 23229.1 makes the provision apply anyway (a single yes/no decided by
  that section). -/
  section23229_1Applies : Bool := false
  deriving DecidableEq, Repr

/-- True if the provision is made not to apply to this person by Section 23229 (P01, P02). Covers
only this section's exemptions: false means this section gives no exemption, not that the
provision was violated. -/
-- (a) "Except as provided in Section 23229.1, Section 23221, as it applies to an alcoholic
-- beverage, and Section 23223 do not apply to passengers in any bus, taxicab, or limousine for
-- hire ..., the living quarters of a housecar or camper, or of a pedicab ..."
-- Reading: "passengers in" governs all three places (bus etc., housecar living quarters, pedicab).
-- (b) "Except as provided in Section 23229.1, Section 23225 does not apply to the driver or owner
-- of a bus, taxicab, or limousine for hire ..., or of a pedicab ..."
def exemptByThisSection (c : Case) : Bool :=
  if c.section23229_1Applies then false else
  match c.provision with
  | Provision.s23221 =>
      c.isAlcoholicBeverage && c.role == Role.passenger &&
      (c.place == Place.licensedForHireVehicle ||
       c.place == Place.housecarOrCamperLivingQuarters || c.place == Place.pedicab)
  | Provision.s23223 =>
      c.role == Role.passenger &&
      (c.place == Place.licensedForHireVehicle ||
       c.place == Place.housecarOrCamperLivingQuarters || c.place == Place.pedicab)
  | Provision.s23225 =>
      c.role == Role.driverOrOwner &&
      (c.place == Place.licensedForHireVehicle || c.place == Place.pedicab)

#guard exemptByThisSection { provision := .s23221, place := .licensedForHireVehicle, role := .passenger, isAlcoholicBeverage := true } = true
#guard exemptByThisSection { provision := .s23221, place := .licensedForHireVehicle, role := .passenger, isAlcoholicBeverage := false } = false
#guard exemptByThisSection { provision := .s23221, place := .licensedForHireVehicle, role := .passenger, isAlcoholicBeverage := true, section23229_1Applies := true } = false
#guard exemptByThisSection { provision := .s23223, place := .housecarOrCamperLivingQuarters, role := .passenger } = true
#guard exemptByThisSection { provision := .s23223, place := .pedicab, role := .passenger } = true
#guard exemptByThisSection { provision := .s23223, place := .other, role := .passenger } = false
#guard exemptByThisSection { provision := .s23223, place := .licensedForHireVehicle, role := .driverOrOwner } = false
#guard exemptByThisSection { provision := .s23225, place := .licensedForHireVehicle, role := .driverOrOwner } = true
#guard exemptByThisSection { provision := .s23225, place := .pedicab, role := .driverOrOwner } = true
#guard exemptByThisSection { provision := .s23225, place := .housecarOrCamperLivingQuarters, role := .driverOrOwner } = false
#guard exemptByThisSection { provision := .s23225, place := .pedicab, role := .passenger } = false
#guard exemptByThisSection { provision := .s23225, place := .pedicab, role := .driverOrOwner, section23229_1Applies := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- passenger, licensed for-hire vehicle, 23223 (P01): 23223 does not apply to passengers in licensed bus/taxi/limo
#guard (exemptByThisSection {provision := .s23223, place := .licensedForHireVehicle, role := .passenger} == true)

-- passenger, housecar living quarters, 23223 (P01): living quarters of a housecar or camper
#guard (exemptByThisSection {provision := .s23223, place := .housecarOrCamperLivingQuarters, role := .passenger} == true)

-- passenger, pedicab, 23223 (P01): pedicab passengers
#guard (exemptByThisSection {provision := .s23223, place := .pedicab, role := .passenger} == true)

-- passenger, other vehicle, 23223 (P01): not a listed place
#guard (exemptByThisSection {provision := .s23223, place := .other, role := .passenger} == false)

-- passenger, for-hire, 23221 alcoholic (P01): 23221 as it applies to an alcoholic beverage
#guard (exemptByThisSection {provision := .s23221, place := .licensedForHireVehicle, role := .passenger, isAlcoholicBeverage := true} == true)

-- passenger, for-hire, 23221 not alcoholic (P01): exemption for 23221 only as it applies to an alcoholic beverage
#guard (exemptByThisSection {provision := .s23221, place := .licensedForHireVehicle, role := .passenger, isAlcoholicBeverage := false} == false)

-- passenger, housecar, 23221 alcoholic (P01): housecar living quarters listed
#guard (exemptByThisSection {provision := .s23221, place := .housecarOrCamperLivingQuarters, role := .passenger, isAlcoholicBeverage := true} == true)

-- passenger, pedicab, 23221 alcoholic (P01): pedicab listed
#guard (exemptByThisSection {provision := .s23221, place := .pedicab, role := .passenger, isAlcoholicBeverage := true} == true)

-- passenger, for-hire, 23223, but 23229.1 applies (P01): except as provided in 23229.1
#guard (exemptByThisSection {provision := .s23223, place := .licensedForHireVehicle, role := .passenger, section23229_1Applies := true} == false)

-- passenger, for-hire, 23225 (P01 P02): (a) does not cover 23225; (b) covers only driver or owner
#guard (exemptByThisSection {provision := .s23225, place := .licensedForHireVehicle, role := .passenger} == false)

-- driver, for-hire, 23225 (P02): 23225 does not apply to driver/owner of licensed bus/taxi/limo
#guard (exemptByThisSection {provision := .s23225, place := .licensedForHireVehicle, role := .driverOrOwner} == true)

-- driver, pedicab, 23225 (P02): pedicab driver/owner
#guard (exemptByThisSection {provision := .s23225, place := .pedicab, role := .driverOrOwner} == true)

-- driver, housecar, 23225 (P02): (b) does not list housecars
#guard (exemptByThisSection {provision := .s23225, place := .housecarOrCamperLivingQuarters, role := .driverOrOwner} == false)

-- driver, other, 23225 (P02): not listed
#guard (exemptByThisSection {provision := .s23225, place := .other, role := .driverOrOwner} == false)

-- driver, for-hire, 23225, 23229.1 applies (P02): except as provided in 23229.1
#guard (exemptByThisSection {provision := .s23225, place := .licensedForHireVehicle, role := .driverOrOwner, section23229_1Applies := true} == false)

-- driver, for-hire, 23223 (P01 P02): (a) covers passengers only; (b) covers only 23225
#guard (exemptByThisSection {provision := .s23223, place := .licensedForHireVehicle, role := .driverOrOwner} == false)

-- driver, for-hire, 23221 alcoholic (P01 P02): (a) covers passengers only
#guard (exemptByThisSection {provision := .s23221, place := .licensedForHireVehicle, role := .driverOrOwner, isAlcoholicBeverage := true} == false)

-- passenger, other, 23221 alcoholic (P01): not a listed place
#guard (exemptByThisSection {provision := .s23221, place := .other, role := .passenger, isAlcoholicBeverage := true} == false)

-- passenger, pedicab, 23223, 23229.1 applies (P01): except as provided in 23229.1
#guard (exemptByThisSection {provision := .s23223, place := .pedicab, role := .passenger, section23229_1Applies := true} == false)

end CaliforniaLaw.VEH.S23229
