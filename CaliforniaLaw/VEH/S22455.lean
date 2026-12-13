/-!
# Vehicle Code § 22455

Status: **passed**

## The law

Stats. 2008, Ch. 139, Sec. 3 (AB 2588, 2007-08 session). In force from 2009-01-01.

**P01** (a) The driver of any commercial vehicle engaged in vending upon a street may vend products on a street in a residence district only after bringing the vehicle to a complete stop and lawfully parking adjacent to the curb, consistent with the requirements of Chapter 9 (commencing with Section 22500) and local ordinances adopted pursuant thereto.

**P02** (b) Notwithstanding subdivision (a) of Section 114315 of the Health and Safety Code or any other provision of law, a local authority may, by ordinance or resolution, adopt additional requirements for the public safety regulating the type of vending and the time, place, and manner of vending from vehicles upon any street.
-/

/-!
## Choices made where the text is open

- Outside a residence district, (a) is silent; I return true (not restricted by this subdivision). Please confirm.
-/

/-!
## Points a checker marked as unclear or missing

- Additional local requirements under P02 can make vending unlawful even when P01 is met. These are not modelled. The function is explicitly scoped to the state rule.
-/

namespace CaliforniaLaw.VEH.S22455

structure Case where
  /-- True if the driver is driving a commercial vehicle engaged in vending upon a street (P01). -/
  commercialVendingVehicle : Bool := false
  /-- True if the street is in a residence district (P01). -/
  residenceDistrict : Bool := false
  /-- True if the vehicle has been brought to a complete stop (P01). -/
  completeStop : Bool := false
  /-- True if the vehicle is lawfully parked adjacent to the curb, consistent with Chapter 9 (Section 22500 et seq.) and local ordinances under it (P01). -/
  lawfullyParkedAtCurb : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver may vend products as far as subdivision (a) is concerned: not a vending vehicle in a residence district, or stopped and lawfully parked adjacent to the curb (P01). Does NOT cover additional local requirements on type, time, place and manner of vending allowed by subdivision (b). -/
-- "The driver of any commercial vehicle engaged in vending upon a street may vend products on
-- a street in a residence district only after bringing the vehicle to a complete stop and
-- lawfully parking adjacent to the curb"
-- Both stopping AND parking are needed. Outside the restricted case, (a) says nothing: true.
def mayVendUnderStateRule (c : Case) : Bool :=
  if c.commercialVendingVehicle && c.residenceDistrict then
    c.completeStop && c.lawfullyParkedAtCurb
  else true

#guard mayVendUnderStateRule { commercialVendingVehicle := true, residenceDistrict := true } = false
#guard mayVendUnderStateRule { commercialVendingVehicle := true, residenceDistrict := true, completeStop := true } = false
#guard mayVendUnderStateRule { commercialVendingVehicle := true, residenceDistrict := true, lawfullyParkedAtCurb := true } = false
#guard mayVendUnderStateRule { commercialVendingVehicle := true, residenceDistrict := true, completeStop := true, lawfullyParkedAtCurb := true } = true
#guard mayVendUnderStateRule { commercialVendingVehicle := true, residenceDistrict := false } = true
#guard mayVendUnderStateRule { commercialVendingVehicle := false, residenceDistrict := true } = true
#guard mayVendUnderStateRule {} = true
#guard mayVendUnderStateRule { commercialVendingVehicle := true, residenceDistrict := false, completeStop := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- residence district, stopped and parked at curb (P01): both conditions met
#guard (mayVendUnderStateRule {commercialVendingVehicle := true, residenceDistrict := true, completeStop := true, lawfullyParkedAtCurb := true} == true)

-- residence district, stopped but not parked at curb (P01): must also lawfully park adjacent to the curb
#guard (mayVendUnderStateRule {commercialVendingVehicle := true, residenceDistrict := true, completeStop := true, lawfullyParkedAtCurb := false} == false)

-- residence district, parked flag but no complete stop (P01): complete stop required
#guard (mayVendUnderStateRule {commercialVendingVehicle := true, residenceDistrict := true, completeStop := false, lawfullyParkedAtCurb := true} == false)

-- residence district, moving (P01): neither stopped nor parked
#guard (mayVendUnderStateRule {commercialVendingVehicle := true, residenceDistrict := true} == false)

-- vending vehicle outside residence district, moving (P01): subdivision (a) only restricts residence districts
#guard (mayVendUnderStateRule {commercialVendingVehicle := true, residenceDistrict := false} == true)

-- vending outside residence district, stopped not parked (P01): not in a residence district
#guard (mayVendUnderStateRule {commercialVendingVehicle := true, residenceDistrict := false, completeStop := true} == true)

-- vending outside residence district, stopped and parked (P01): not restricted
#guard (mayVendUnderStateRule {commercialVendingVehicle := true, residenceDistrict := false, completeStop := true, lawfullyParkedAtCurb := true} == true)

-- not vending vehicle, residence district, moving (P01): rule applies only to commercial vending vehicles
#guard (mayVendUnderStateRule {commercialVendingVehicle := false, residenceDistrict := true} == true)

-- not vending vehicle, residence, stopped not parked (P01): rule applies only to commercial vending vehicles
#guard (mayVendUnderStateRule {commercialVendingVehicle := false, residenceDistrict := true, completeStop := true} == true)

-- all false (P01): no restriction applies
#guard (mayVendUnderStateRule {} == true)

-- not vending, not residence, stopped and parked (P01): no restriction applies
#guard (mayVendUnderStateRule {completeStop := true, lawfullyParkedAtCurb := true} == true)

-- not vending, residence, stopped and parked (P01): no restriction applies
#guard (mayVendUnderStateRule {residenceDistrict := true, completeStop := true, lawfullyParkedAtCurb := true} == true)

end CaliforniaLaw.VEH.S22455
