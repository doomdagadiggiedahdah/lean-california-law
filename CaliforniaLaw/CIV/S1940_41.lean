/-!
# Civil Code § 1940.41

Status: **passed**

## The law

Stats. 2023, Ch. 630, Sec. 1 (SB 712, 2023-24 session). In force from 2024-01-01.

**P01** (a) For purposes of this section:

**P02** (1) “Personal micromobility device” means a device with both of the following characteristics:

**P03** (A) It is powered by the physical exertion of the rider or an electric motor.

**P04** (B) It is designed to transport one individual or one adult accompanied by up to three minors.

**P05** (2) “Secure, long-term storage” means a location with all of the following characteristics:

**P06** (A) Access is limited to residents of
the same housing complex.

**P07** (B) It is located on the premises.

**P08** (C) It is reasonably protected against precipitation.

**P09** (D) It has a minimum of one standard electrical connection for each personal micromobility device that will be stored and recharged in that location.

**P10** (E) Tenants are not charged for its use.

**P11** (b) A landlord shall not prohibit a tenant from either of the following:

**P12** (1) Owning personal micromobility devices.

**P13** (2) (A) Storing and recharging up to one personal micromobility device in their dwelling unit for each person occupying the unit if the personal micromobility device meets one of the following:

**P14** (i) Is not powered by an electric motor.

**P15** (ii) Complies with the following safety standards:

**P16** (I) For e-bikes, UL 2849, the Standard for Electrical Systems for E-bikes, as recognized by the United States Consumer Product Safety Commission, or EN 15194, the European Standard for electrically powered assisted cycles (EPAC Bicycles).

**P17** (II) For e-scooters, UL 2272, the Standard for Electrical Systems for Personal E-Mobility Devices, as recognized by the United States Consumer Product Safety Commission, or EN 17128, the European Standard for personal light electric vehicles (PLEV).

**P18** (iii) Is insured by the tenant under an insurance policy covering storage of the device within the tenant’s dwelling unit.

**P19** The owner may prohibit the tenant from charging a device in the unit if the device does not meet the standards in subclauses (I) and (II) of clause (ii).

**P20** (B) Subparagraph (A) does not apply if the landlord provides the tenant secure, long-term storage for the tenant’s personal micromobility devices.

**P21** (C) Subparagraphs (A) and (B) do not apply to circumstances in which an occupant of the unit requires the use of a personal micromobility device as an accommodation for a disability.

**P22** (c) This section does not require a landlord to modify or approve a tenant’s request to modify a rental dwelling unit for the purpose of storing a micromobility device inside of the dwelling unit.

**P23** (d) This section does not prohibit a landlord from doing any of the following:

**P24** (1) (A) Prohibiting repair or maintenance on batteries and motors of personal micromobility devices within a dwelling unit.

**P25** (B) Subparagraph (A) does not prohibit a tenant from changing a flat tire or adjusting the brakes on a personal micromobility device within the unit.

**P26** (2) Requiring a tenant to store a personal micromobility device in compliance with applicable fire code.

**P27** (3) Requiring a tenant to store a personal micromobility device in compliance with the
Office of State Fire Marshal Information Bulletin 23-003 regarding lithium-ion battery safety, issued April 3, 2023, or any updated guidance issued by the Office of the State Fire Marshal regarding lithium-ion battery safety, if such bulletin or guidance is provided to the tenant by the landlord.

**P28** (e) This section does not limit the rights and remedies available to disabled persons under federal or state law.
-/

/-!
## Choices made where the text is open

- P13/P14-P18 "meets one of the following": read as any one of non-motorized, meets standard, or insured is enough for storage. Header says so; the text could be read as requiring (ii) for charging only (P19), which I did.
- P19: the charging rule gives the owner power to prohibit charging of non-compliant devices. I count a non-motorized device as protected for charging (nothing to charge). Is that intended?
- P20: "Subparagraph (A) does not apply if the landlord provides ... secure, long-term storage": I apply it when all five characteristics are present, with a single outlet flag for "each device" (header fact). It is not stated whether the provided storage must have room for all the tenant's devices.
- P21: disability accommodation is checked before secure storage, so a disabled occupant keeps protection even when storage is provided. Also, I count all micromobility devices (not only the one needed for the disability), as the header says. "Subparagraphs (A) and (B) do not apply" could instead mean the landlord's rights are unchanged.
- P13 "up to one ... for each person occupying the unit": which devices are chosen when there are more qualifying devices than occupants is not stated; I only count.
- Header may be missing: whether a device is an e-bike or e-scooter (the two standards differ by type); the header folds this into one meetsSafetyStandard fact.
- P12 ownership, P22-P28 (repairs, fire code, other law) are not modelled.
- Disability accommodation (P21): "Subparagraphs (A) and (B) do not apply" can mean the per-occupant cap and conditions are lifted (all devices protected) or that (b)(2) gives no protection at all in that case; left out.
- Charging a non-motorized device: P19 lets the owner prohibit charging of a device that "does not meet the standards" in (I) and (II), which a non-motorized device cannot meet; whether its charging is protected is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- P21 could be read purposively as lifting (A)'s limits for disabled occupants rather than removing (A)'s protection. The code took the purposive reading, but nothing in the text creates the unlimited protection it returns.
- audit 1 case 0: Read literally, (A) does not apply, so (b)(2) itself protects no devices (count 0), and subdivision (e) leaves disability rights to other law. Read for its purpose, (C) only lifts the cap, the device conditions and the storage alternative, so every device is protected. Both readings can be fairly defended from these words.
- audit 1 case 1: The charging right also comes from (A), so the same split applies. Literally, (A) does not apply and no charging is protected under this section (0). On the purposive reading, (C) removes the limits, so all devices may be charged.
- meetsSafetyStandard does not distinguish device type (e-bike vs e-scooter vs other electric devices for which no standard is listed in P16/P17).
- P22-P27 landlord permissions (repair bans, fire code, OSFM bulletin if provided) are not modeled.
-/

namespace CaliforniaLaw.CIV.S1940_41

/-- A location the landlord provides for storing devices (P05-P10). -/
structure SecureStorage where
  /-- Access limited to residents of the same housing complex (P06). -/
  accessLimitedToResidents : Bool := false
  /-- Located on the premises (P07). -/
  onPremises : Bool := false
  /-- Reasonably protected against precipitation (P08). -/
  protectedFromPrecipitation : Bool := false
  /-- At least one standard electrical connection for each device to be stored and recharged there (P09). -/
  outletPerDevice : Bool := false
  /-- Tenants are NOT charged for its use (P10). -/
  freeToTenants : Bool := false
  deriving DecidableEq, Repr

/-- One device the tenant has. -/
structure Device where
  /-- Powered by rider's physical exertion or an electric motor (P03). -/
  poweredByExertionOrMotor : Bool := true
  /-- Designed to transport one individual or one adult with up to three minors (P04). -/
  designedForOneAdultPlusUpToThreeMinors : Bool := true
  /-- Powered by an electric motor (P14). -/
  hasElectricMotor : Bool := false
  /-- Complies with the applicable safety standard: e-bike UL 2849 or EN 15194; e-scooter UL 2272 or EN 17128 (P15-P17). -/
  meetsSafetyStandard : Bool := false
  /-- Tenant insures it under a policy covering storage of the device in the unit (P18). -/
  insuredByTenant : Bool := false
  deriving DecidableEq, Repr

/-- A tenant's situation. -/
structure Case where
  /-- The tenant's devices (P12). -/
  devices : List Device := []
  /-- Number of persons occupying the unit (P13). -/
  occupants : Nat := 1
  /-- Storage the landlord provides to the tenant, if any (P20). -/
  storageProvided : Option SecureStorage := none
  /-- An occupant requires a device as a disability accommodation (P21). -/
  disabilityAccommodation : Bool := false
  deriving DecidableEq, Repr

/- Helper (P02-P04): "Personal micromobility device" means a device with both of the following characteristics: (A) powered by the physical exertion of the rider or an electric motor; (B) designed to transport one individual or one adult accompanied by up to three minors. -/
def isMicromobility (d : Device) : Bool :=
  d.poweredByExertionOrMotor && d.designedForOneAdultPlusUpToThreeMinors

/- Helper (P05-P10): "Secure, long-term storage" means a location with all of the following characteristics. -/
def secureStorageOk (s : SecureStorage) : Bool :=
  s.accessLimitedToResidents && s.onPremises && s.protectedFromPrecipitation &&
  s.outletPerDevice && s.freeToTenants

/-- Helper (P20): the landlord provides secure, long-term storage. -/
def providesSecureStorage (c : Case) : Bool :=
  match c.storageProvided with
  | none => false
  | some s => secureStorageOk s

/-- Helper: number of micromobility devices satisfying a condition. -/
def countMicro (c : Case) (p : Device → Bool) : Nat :=
  (c.devices.filter (fun d => isMicromobility d && p d)).length

/-- Number of devices whose storage in the dwelling unit the landlord may not prohibit under (b)(2). A device counts if it is a micromobility device and is non-motorized, or meets the standard, or is insured; capped at occupants. 0 if the landlord provides secure long-term storage (all five characteristics). With a disability accommodation the cap and conditions do not apply: all micromobility devices count. Does not cover ownership, repair rules, fire code, or other laws. -/
/- P13 "Storing and recharging up to one personal micromobility device in their dwelling unit for each person occupying the unit if the personal micromobility device meets one of the following: (i) Is not powered by an electric motor. (ii) Complies with the following safety standards ... (iii) Is insured by the tenant ..."
   P20 "Subparagraph (A) does not apply if the landlord provides the tenant secure, long-term storage for the tenant's personal micromobility devices."
   P21 "Subparagraphs (A) and (B) do not apply to circumstances in which an occupant of the unit requires the use of a personal micromobility device as an accommodation for a disability." (checked first, so the disability protection survives provided storage) -/
def storageProtectedCount (c : Case) : Nat :=
  if c.disabilityAccommodation then
    countMicro c (fun _ => true)
  else if providesSecureStorage c then
    0
  else
    min c.occupants
      (countMicro c (fun d => !d.hasElectricMotor || d.meetsSafetyStandard || d.insuredByTenant))

/-- Number of devices whose recharging in the unit the landlord may not prohibit: like storage, but a motorized device must meet the safety standard (insurance alone does not suffice); capped at occupants; 0 if secure long-term storage provided; all micromobility devices with a disability accommodation. -/
/- P19 "The owner may prohibit the tenant from charging a device in the unit if the device does not meet the standards in subclauses (I) and (II) of clause (ii)." -/
def chargingProtectedCount (c : Case) : Nat :=
  if c.disabilityAccommodation then
    countMicro c (fun _ => true)
  else if providesSecureStorage c then
    0
  else
    min c.occupants
      (countMicro c (fun d => !d.hasElectricMotor || d.meetsSafetyStandard))

/-- Test helper: storage with all five characteristics. -/
def fullStorage : SecureStorage :=
  { accessLimitedToResidents := true, onPremises := true, protectedFromPrecipitation := true,
    outletPerDevice := true, freeToTenants := true }

#guard storageProtectedCount { } == 0
#guard storageProtectedCount { devices := [{}, {}, {}], occupants := 2 } == 2
#guard storageProtectedCount { devices := [{}, {}, {}], occupants := 3 } == 3
#guard storageProtectedCount { devices := [{}, {}, {}], occupants := 4 } == 3
#guard storageProtectedCount { devices := [{ hasElectricMotor := true }] } == 0
#guard storageProtectedCount { devices := [{ hasElectricMotor := true, insuredByTenant := true }] } == 1
#guard storageProtectedCount { devices := [{ hasElectricMotor := true, meetsSafetyStandard := true }] } == 1
#guard chargingProtectedCount { devices := [{ hasElectricMotor := true, insuredByTenant := true }] } == 0
#guard chargingProtectedCount { devices := [{ hasElectricMotor := true, meetsSafetyStandard := true }] } == 1
#guard chargingProtectedCount { devices := [{}, {}], occupants := 1 } == 1
#guard storageProtectedCount { devices := [{}, {}], occupants := 2, storageProvided := some fullStorage } == 0
#guard chargingProtectedCount { devices := [{}, {}], occupants := 2, storageProvided := some fullStorage } == 0
#guard storageProtectedCount { devices := [{}, {}], occupants := 2, storageProvided := some { fullStorage with freeToTenants := false } } == 2
#guard storageProtectedCount { devices := [{ poweredByExertionOrMotor := false }] } == 0
#guard storageProtectedCount { devices := [{ hasElectricMotor := true }, { hasElectricMotor := true }, {}], disabilityAccommodation := true } == 3
#guard chargingProtectedCount { devices := [{ hasElectricMotor := true }, { hasElectricMotor := true }], disabilityAccommodation := true, storageProvided := some fullStorage } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- storage: non-motorized device (P13 P14): not powered by electric motor
#guard (storageProtectedCount { devices := [{ hasElectricMotor := false }], occupants := 1 } == 1)

-- storage: motorized meets standard (P13 P15): complies with safety standard
#guard (storageProtectedCount { devices := [{ hasElectricMotor := true, meetsSafetyStandard := true }], occupants := 1 } == 1)

-- storage: motorized insured only (P13 P18): insured by tenant
#guard (storageProtectedCount { devices := [{ hasElectricMotor := true, insuredByTenant := true }], occupants := 1 } == 1)

-- storage: motorized, no standard, no insurance (P13): meets none of the three
#guard (storageProtectedCount { devices := [{ hasElectricMotor := true }], occupants := 1 } == 0)

-- storage: three devices, two occupants (P13): up to one per occupant
#guard (storageProtectedCount { devices := [{}, {}, {}], occupants := 2 } == 2)

-- storage: two devices, two occupants (P13): at the cap
#guard (storageProtectedCount { devices := [{}, {}], occupants := 2 } == 2)

-- storage: two devices, three occupants (P13): under the cap
#guard (storageProtectedCount { devices := [{}, {}], occupants := 3 } == 2)

-- storage: secure long-term storage provided (P05 P20): (A) does not apply
#guard (storageProtectedCount { devices := [{}], occupants := 1, storageProvided := some { accessLimitedToResidents := true, onPremises := true, protectedFromPrecipitation := true, outletPerDevice := true, freeToTenants := true } } == 0)

-- storage: provided storage charges a fee (P10 P20): not secure long-term storage, so (A) applies
#guard (storageProtectedCount { devices := [{}], occupants := 1, storageProvided := some { accessLimitedToResidents := true, onPremises := true, protectedFromPrecipitation := true, outletPerDevice := true, freeToTenants := false } } == 1)

-- storage: provided storage off premises (P07 P20): not on premises
#guard (storageProtectedCount { devices := [{}], occupants := 1, storageProvided := some { accessLimitedToResidents := true, onPremises := false, protectedFromPrecipitation := true, outletPerDevice := true, freeToTenants := true } } == 1)

-- storage: not designed for one rider (P04): not a personal micromobility device
#guard (storageProtectedCount { devices := [{ designedForOneAdultPlusUpToThreeMinors := false }], occupants := 1 } == 0)

-- storage: not exertion or electric powered (P03): not a personal micromobility device
#guard (storageProtectedCount { devices := [{ poweredByExertionOrMotor := false }], occupants := 1 } == 0)

-- charging: motorized insured only (P19): owner may prohibit charging a device not meeting standards
#guard (chargingProtectedCount { devices := [{ hasElectricMotor := true, insuredByTenant := true }], occupants := 1 } == 0)

-- charging: motorized meets standard (P15 P19): meets standard
#guard (chargingProtectedCount { devices := [{ hasElectricMotor := true, meetsSafetyStandard := true }], occupants := 1 } == 1)

-- charging: three standard devices, two occupants (P13): one per occupant
#guard (chargingProtectedCount { devices := [{ hasElectricMotor := true, meetsSafetyStandard := true }, { hasElectricMotor := true, meetsSafetyStandard := true }, { hasElectricMotor := true, meetsSafetyStandard := true }], occupants := 2 } == 2)

-- charging: secure storage provided (P20): (A) does not apply
#guard (chargingProtectedCount { devices := [{ hasElectricMotor := true, meetsSafetyStandard := true }], occupants := 1, storageProvided := some { accessLimitedToResidents := true, onPremises := true, protectedFromPrecipitation := true, outletPerDevice := true, freeToTenants := true } } == 0)

-- mixed devices: storage (P13 P18): both qualify for storage
#guard (storageProtectedCount { devices := [{ hasElectricMotor := true, insuredByTenant := true }, { hasElectricMotor := true, meetsSafetyStandard := true }], occupants := 2 } == 2)

-- mixed devices: charging (P19): only the standard-meeting one
#guard (chargingProtectedCount { devices := [{ hasElectricMotor := true, insuredByTenant := true }, { hasElectricMotor := true, meetsSafetyStandard := true }], occupants := 2 } == 1)

-- no devices (P13): nothing to store
#guard (storageProtectedCount { devices := [], occupants := 3 } == 0)

end CaliforniaLaw.CIV.S1940_41
