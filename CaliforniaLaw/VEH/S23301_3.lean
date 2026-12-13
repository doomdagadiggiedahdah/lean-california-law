/-!
# Vehicle Code § 23301.3

Status: **passed**

## The law

Stats. 2022, Ch. 871, Sec. 2 (AB 2949, 2021-22 session). In force from 2023-01-01.

**P01** (a) A vehicle described in subdivision (b) is exempt from a toll or other charge on a toll road, toll bridge, toll highway, vehicular crossing, or other toll facility.

**P02** (b) The exemption described in subdivision (a) applies only to a vehicle that meets all of the following criteria:

**P03** (1) The vehicle is registered to a veteran.

**P04** (2) The vehicle is displaying one of the following license plates:

**P05** (A) A license plate issued to a disabled veteran, pursuant to Section 5007.

**P06** (B) A license plate
issued to a Pearl Harbor survivor, pursuant to Section 5101.3.

**P07** (C) A license plate issued to a recipient of the Army Medal of Honor, Navy Medal of Honor, Air Force Medal of Honor, Army Distinguished Service Cross, Navy Cross, or Air Force Cross, pursuant to Section 5101.4.

**P08** (D) A license plate issued to a former American prisoner of war, pursuant to Section 5101.5.

**P09** (E) A license plate issued to a recipient of the Congressional Medal of Honor, pursuant to Section 5101.6.

**P10** (F) A license plate issued to a recipient of the Purple Heart, pursuant to Section 5101.8.

**P11** (3) The vehicle is registered to a transponder or other electronic toll payment device account with an issuing agency as defined in
Section 40250.

**P12** (c) This section does not exempt a vehicle described in subdivision (b) from a toll on a high-occupancy toll (HOT) lane.

**P13** (d) Sections 23302 and 23302.5 do not apply to a vehicle exempt pursuant to this section.
-/

/-!
## Choices made where the text is open

- "Registered to a veteran" and the issuing of each plate under the cited sections are taken as given facts; a person must decide whether they are true.
- "Displaying one of the following license plates": read as at least one qualifying plate (the header holds only one plate per vehicle).
- Whether the toll account has an "issuing agency as defined in Section 40250" is taken as the given fact registeredToTollAccount.
-/

/-!
## Points a checker marked as unclear or missing

- P12 removes only 'a toll' on a HOT lane, while P01 also exempts 'other charge[s]'. The model has a single HOT-lane flag and denies the exemption for any HOT-lane charge.
- there is no date field, so a toll incurred before the 2023-01-01 effective date would still be treated as exempt.
- P13 (Sections 23302 and 23302.5 do not apply) is not modelled. The code says so.
-/

namespace CaliforniaLaw.VEH.S23301_3

/-- Kind of special license plate displayed (P04-P10). -/
inductive PlateKind where
  /-- Plate issued to a disabled veteran under Section 5007 (P05). -/
  | disabledVeteran
  /-- Plate issued to a Pearl Harbor survivor under Section 5101.3 (P06). -/
  | pearlHarborSurvivor
  /-- Plate issued to a recipient of Army/Navy/Air Force Medal of Honor, Army Distinguished Service Cross, Navy Cross, or Air Force Cross under Section 5101.4 (P07). -/
  | medalOfHonorOrServiceCross
  /-- Plate issued to a former American prisoner of war under Section 5101.5 (P08). -/
  | formerPrisonerOfWar
  /-- Plate issued to a recipient of the Congressional Medal of Honor under Section 5101.6 (P09). -/
  | congressionalMedalOfHonor
  /-- Plate issued to a recipient of the Purple Heart under Section 5101.8 (P10). -/
  | purpleHeart
  /-- Any other plate. -/
  | other
  deriving DecidableEq, Repr

/-- One vehicle using one toll facility (VEH 23301.3). -/
structure Case where
  /-- The vehicle is registered to a veteran (P03). -/
  registeredToVeteran : Bool := false
  /-- The plate displayed on the vehicle; none if no plate of any kind is displayed (P04). -/
  plate : Option PlateKind := none
  /-- The vehicle is registered to a transponder or other electronic toll payment device account with an issuing agency as defined in Section 40250 (P11). -/
  registeredToTollAccount : Bool := false
  /-- The toll is charged on a high-occupancy toll (HOT) lane (P12). -/
  tollIsOnHotLane : Bool := false
  deriving DecidableEq, Repr

/-- Helper: one of the six listed plates (P05-P10) is displayed. -/
def hasQualifyingPlate (p : Option PlateKind) : Bool :=
  match p with
  | none => false
  | some PlateKind.disabledVeteran => true
  | some PlateKind.pearlHarborSurvivor => true
  | some PlateKind.medalOfHonorOrServiceCross => true
  | some PlateKind.formerPrisonerOfWar => true
  | some PlateKind.congressionalMedalOfHonor => true
  | some PlateKind.purpleHeart => true
  | some PlateKind.other => false

/-- True if the vehicle is exempt from the toll or charge under VEH 23301.3: all criteria in (b) are met and the toll is not on a HOT lane. Does NOT cover Sections 23302 and 23302.5 penalties, or other exemptions. -/
/- "(a) A vehicle described in subdivision (b) is exempt from a toll ... (b) ... applies only to a vehicle that meets all of the following criteria:
   (1) registered to a veteran. (2) displaying one of the following license plates: (A)-(F). (3) registered to a transponder or other electronic toll payment device account ...
   (c) This section does not exempt a vehicle described in subdivision (b) from a toll on a high-occupancy toll (HOT) lane." -/
def tollExempt (c : Case) : Bool :=
  c.registeredToVeteran && hasQualifyingPlate c.plate && c.registeredToTollAccount && !c.tollIsOnHotLane

#guard tollExempt { registeredToVeteran := true, plate := some PlateKind.purpleHeart, registeredToTollAccount := true } = true
#guard tollExempt { registeredToVeteran := true, plate := some PlateKind.disabledVeteran, registeredToTollAccount := true, tollIsOnHotLane := true } = false
#guard tollExempt { registeredToVeteran := false, plate := some PlateKind.purpleHeart, registeredToTollAccount := true } = false
#guard tollExempt { registeredToVeteran := true, plate := none, registeredToTollAccount := true } = false
#guard tollExempt { registeredToVeteran := true, plate := some PlateKind.other, registeredToTollAccount := true } = false
#guard tollExempt { registeredToVeteran := true, plate := some PlateKind.formerPrisonerOfWar, registeredToTollAccount := false } = false
#guard tollExempt { registeredToVeteran := true, plate := some PlateKind.pearlHarborSurvivor, registeredToTollAccount := true } = true
#guard tollExempt { registeredToVeteran := true, plate := some PlateKind.medalOfHonorOrServiceCross, registeredToTollAccount := true } = true
#guard tollExempt { registeredToVeteran := true, plate := some PlateKind.congressionalMedalOfHonor, registeredToTollAccount := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- disabled veteran plate (P01 P03 P05 P11): all criteria
#guard (tollExempt {registeredToVeteran := true, plate := some PlateKind.disabledVeteran, registeredToTollAccount := true} == true)

-- Pearl Harbor plate (P06): listed plate
#guard (tollExempt {registeredToVeteran := true, plate := some PlateKind.pearlHarborSurvivor, registeredToTollAccount := true} == true)

-- Medal of Honor / Cross plate (P07): listed plate
#guard (tollExempt {registeredToVeteran := true, plate := some PlateKind.medalOfHonorOrServiceCross, registeredToTollAccount := true} == true)

-- POW plate (P08): listed plate
#guard (tollExempt {registeredToVeteran := true, plate := some PlateKind.formerPrisonerOfWar, registeredToTollAccount := true} == true)

-- Congressional Medal plate (P09): listed plate
#guard (tollExempt {registeredToVeteran := true, plate := some PlateKind.congressionalMedalOfHonor, registeredToTollAccount := true} == true)

-- Purple Heart plate (P10): listed plate
#guard (tollExempt {registeredToVeteran := true, plate := some PlateKind.purpleHeart, registeredToTollAccount := true} == true)

-- other plate (P04): plate not listed
#guard (tollExempt {registeredToVeteran := true, plate := some PlateKind.other, registeredToTollAccount := true} == false)

-- no plate (P04): must display a listed plate
#guard (tollExempt {registeredToVeteran := true, plate := (none : Option PlateKind), registeredToTollAccount := true} == false)

-- not registered to veteran (P03): must be registered to veteran
#guard (tollExempt {registeredToVeteran := false, plate := some PlateKind.purpleHeart, registeredToTollAccount := true} == false)

-- no toll account (P11): must be registered to transponder account
#guard (tollExempt {registeredToVeteran := true, plate := some PlateKind.purpleHeart, registeredToTollAccount := false} == false)

-- HOT lane (P12): HOT lane not exempt
#guard (tollExempt {registeredToVeteran := true, plate := some PlateKind.disabledVeteran, registeredToTollAccount := true, tollIsOnHotLane := true} == false)

-- defaults (P02): no criteria met
#guard (tollExempt {} == false)

-- HOT lane, not veteran (P03 P12): fails twice
#guard (tollExempt {registeredToVeteran := false, plate := some PlateKind.formerPrisonerOfWar, registeredToTollAccount := true, tollIsOnHotLane := true} == false)

-- only account (P02): missing veteran and plate
#guard (tollExempt {registeredToTollAccount := true} == false)

end CaliforniaLaw.VEH.S23301_3
