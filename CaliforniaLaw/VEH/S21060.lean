/-!
# Vehicle Code § 21060

Status: **passed**

## The law

Stats. 1979, Ch. 469. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** Between the hours of 1 a.m. and 5 a.m., Sections 21650, 21660, 22502, 22504, and subdivision (h) of Section 22500 do not apply to the operation of a streetsweeper vehicle or watering vehicle, operated by a local authority, while the vehicle is actually sweeping streets or watering landscaping or vegetation within a business or residence district.

**P02** The exemption is not applicable unless the turn signal lamps at each side of the front and rear of the streetsweeper vehicle or watering vehicle are being flashed simultaneously.

**P03** This provision shall not apply when the vehicle is being driven to and from such work, nor does it relieve the driver of such a vehicle from the duty to drive with due regard for the safety of all persons using the highway or protect the driver from the consequences of an arbitrary exercise of the privilege granted.
-/

/-!
## Choices made where the text is open

- "Between the hours of 1 a.m. and 5 a.m." is read as 1:00 up to but not including 5:00, as the header says. Confirm that exactly 5:00 a.m. is outside.
- "Consequences of an arbitrary exercise of the privilege" is left to a court and is not modelled. Whether the exemption is lost for arbitrary use is a person's decision.
- It is unclear whether "driven to and from such work" can overlap with "actually sweeping or watering". Both conditions were required separately.
- Exactly 1:00 a.m. (minute 60): whether "between the hours of 1 a.m. and 5 a.m." includes the start instant.
- Exactly 5:00 a.m. (minute 300): whether "between ... and 5 a.m." includes the end instant.
-/

/-!
## Points a checker marked as unclear or missing

- 'Between the hours of 1 a.m. and 5 a.m.' is coded as 60 <= minute < 300, so 5:00 a.m. is excluded. Whether the end bound is inclusive is ambiguous, and excluding it is a fair reading.
- actuallyWorking does not check that the work matches the vehicle (sweeping for a sweeper, watering for a watering vehicle). The text's pairing is loose, so this does not change any answer.
-/

namespace CaliforniaLaw.VEH.S21060

/-- Kind of vehicle (P01). -/
inductive VehicleKind where
  /-- Streetsweeper vehicle (P01). -/
  | streetsweeper
  /-- Watering vehicle (P01). -/
  | watering
  /-- Any other vehicle. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a vehicle's operation. -/
structure Case where
  /-- Kind of vehicle (P01). -/
  vehicle : VehicleKind := .other
  /-- Operated by a local authority (P01). -/
  operatedByLocalAuthority : Bool := false
  /-- Time of operation, in minutes after midnight (0 to 1439); 1 a.m. = 60, 5 a.m. = 300 (P01). -/
  minuteOfDay : Nat := 0
  /-- The vehicle is actually sweeping streets or watering landscaping or vegetation at the time (P01). -/
  actuallyWorking : Bool := false
  /-- The work is within a business or residence district (P01). -/
  inBusinessOrResidenceDistrict : Bool := false
  /-- Turn signal lamps at each side of the front and rear are being flashed simultaneously (P02). -/
  turnSignalsFlashingSimultaneously : Bool := false
  /-- The vehicle is being driven to or from the work (P03). -/
  drivenToOrFromWork : Bool := false
  /-- The rule in question is one of Sections 21650, 21660, 22502, 22504, or subdivision (h) of 22500 (P01). -/
  ruleIsListedSection : Bool := true
  deriving DecidableEq, Repr

/-- True when the listed rules (21650, 21660, 22502, 22504, 22500(h)) do not apply to this vehicle's operation because of this exemption (P01-P03). The hours 1 a.m. to 5 a.m. are taken as minuteOfDay from 60 to 300 inclusive of start, exclusive of end. Does NOT cover duty of due care or consequences of arbitrary use of the privilege. -/
/- P01: "Between the hours of 1 a.m. and 5 a.m., Sections 21650, 21660, 22502, 22504, and subdivision (h) of Section 22500
   do not apply to the operation of a streetsweeper vehicle or watering vehicle, operated by a local authority, while the
   vehicle is actually sweeping streets or watering landscaping or vegetation within a business or residence district."
   P02: "The exemption is not applicable unless the turn signal lamps at each side of the front and rear ... are being
   flashed simultaneously."
   P03: "This provision shall not apply when the vehicle is being driven to and from such work, nor does it relieve the
   driver ... from the duty to drive with due regard for the safety of all persons ... or protect the driver from the
   consequences of an arbitrary exercise of the privilege granted."
   The due-care and arbitrary-exercise parts are not modelled (the header excludes them). -/
def exemptionApplies (c : Case) : Bool :=
  let kindOk :=
    match c.vehicle with
    | VehicleKind.other => false
    | _ => true
  c.ruleIsListedSection && kindOk && c.operatedByLocalAuthority
    && decide (60 ≤ c.minuteOfDay) && decide (c.minuteOfDay < 300)
    && c.actuallyWorking && c.inBusinessOrResidenceDistrict
    && c.turnSignalsFlashingSimultaneously && !c.drivenToOrFromWork

#guard exemptionApplies {} == false
#guard exemptionApplies { vehicle := .streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 120, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == true
#guard exemptionApplies { vehicle := .watering, operatedByLocalAuthority := true, minuteOfDay := 120, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == true
#guard exemptionApplies { vehicle := .streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 60, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == true
#guard exemptionApplies { vehicle := .streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 59, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == false
#guard exemptionApplies { vehicle := .streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 299, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == true
#guard exemptionApplies { vehicle := .streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 300, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == false
#guard exemptionApplies { vehicle := .streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 120, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := false } == false
#guard exemptionApplies { vehicle := .streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 120, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true, drivenToOrFromWork := true } == false
#guard exemptionApplies { vehicle := .other, operatedByLocalAuthority := true, minuteOfDay := 120, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == false
#guard exemptionApplies { vehicle := .streetsweeper, operatedByLocalAuthority := false, minuteOfDay := 120, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == false
#guard exemptionApplies { vehicle := .streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 120, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true, ruleIsListedSection := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- streetsweeper 3 a.m. all conditions (P01 P02): all conditions met
#guard (exemptionApplies { vehicle := VehicleKind.streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 180, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == true)

-- watering vehicle 2 a.m. (P01 P02): watering vehicle covered
#guard (exemptionApplies { vehicle := VehicleKind.watering, operatedByLocalAuthority := true, minuteOfDay := 120, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == true)

-- other vehicle (P01): only streetsweeper or watering
#guard (exemptionApplies { vehicle := VehicleKind.other, operatedByLocalAuthority := true, minuteOfDay := 180, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == false)

-- not local authority (P01): operated by a local authority
#guard (exemptionApplies { vehicle := VehicleKind.streetsweeper, operatedByLocalAuthority := false, minuteOfDay := 180, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == false)

-- 12:59 a.m. (P01): before 1 a.m.
#guard (exemptionApplies { vehicle := VehicleKind.streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 59, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == false)

-- 1:01 a.m. (P01): between 1 and 5 a.m.
#guard (exemptionApplies { vehicle := VehicleKind.streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 61, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == true)

-- 4:59 a.m. (P01): between 1 and 5 a.m.
#guard (exemptionApplies { vehicle := VehicleKind.watering, operatedByLocalAuthority := true, minuteOfDay := 299, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == true)

-- 5:01 a.m. (P01): after 5 a.m.
#guard (exemptionApplies { vehicle := VehicleKind.watering, operatedByLocalAuthority := true, minuteOfDay := 301, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == false)

-- noon (P01): outside hours
#guard (exemptionApplies { vehicle := VehicleKind.streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 720, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == false)

-- not actually working (P01): must be actually sweeping or watering
#guard (exemptionApplies { vehicle := VehicleKind.streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 180, actuallyWorking := false, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true } == false)

-- outside district (P01): within business or residence district
#guard (exemptionApplies { vehicle := VehicleKind.streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 180, actuallyWorking := true, inBusinessOrResidenceDistrict := false, turnSignalsFlashingSimultaneously := true } == false)

-- signals not flashing (P02): turn signals must be flashed simultaneously
#guard (exemptionApplies { vehicle := VehicleKind.streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 180, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := false } == false)

-- driven to work (P03): not when driven to and from work
#guard (exemptionApplies { vehicle := VehicleKind.streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 180, actuallyWorking := false, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true, drivenToOrFromWork := true } == false)

-- working and driven flag both (P01 P03): shall not apply when driven to and from work
#guard (exemptionApplies { vehicle := VehicleKind.watering, operatedByLocalAuthority := true, minuteOfDay := 180, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true, drivenToOrFromWork := true } == false)

-- rule not listed (P01): only listed sections
#guard (exemptionApplies { vehicle := VehicleKind.streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 180, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := true, ruleIsListedSection := false } == false)

-- outside hours and signals off (P01 P02): two failures
#guard (exemptionApplies { vehicle := VehicleKind.streetsweeper, operatedByLocalAuthority := true, minuteOfDay := 400, actuallyWorking := true, inBusinessOrResidenceDistrict := true, turnSignalsFlashingSimultaneously := false } == false)

-- defaults (P01): other vehicle
#guard (exemptionApplies {} == false)

end CaliforniaLaw.VEH.S21060
