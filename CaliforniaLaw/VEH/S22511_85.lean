/-!
# Vehicle Code § 22511.85

Status: **passed**

## The law

Stats. 2008, Ch. 179, Sec. 221 (SB 1498, 2007-08 session). In force from 2009-01-01.

**P01** A vehicle, identified with a special license plate issued pursuant to Section 5007 or a distinguishing placard issued pursuant to Section 22511.55 or 22511.59, which is equipped with a lift, ramp, or assistive equipment that is used for the loading and unloading of a person with a disability may park in not more than two adjacent stalls or spaces on a street or highway or in a public or private off-street parking facility if the equipment has been or will be used for loading or unloading a person with a disability, and if there is no single parking space
immediately available on the street or highway or within the facility that is suitable for that purpose, including, but not limited to, when there is not sufficient space to operate a vehicle lift, ramp, or assistive equipment, or there is not sufficient room for a person with a disability to exit the vehicle or maneuver once outside the vehicle.
-/

/-!
## Choices made where the text is open

- "No single parking space immediately available ... suitable for that purpose" is read as exactly the header's suitableSingleSpaceAvailable flag; what counts as suitable (the "including" examples are not exhaustive) is left to a court.
- With one stall (or zero) occupied, the rule still requires all the other conditions, as the header describes; ordinary one-space parking is governed by other law.
- A vehicle occupying one stall (or zero stalls) when the conditions of P01 are not met: the section only grants permission to use up to two stalls; whether parking in a single stall is "lawful under this section" without the conditions is not addressed.
-/

/-!
## Points a checker marked as unclear or missing

- For 0 or 1 stalls the function's answer only tracks the section's conditions. This section does not govern ordinary single-stall parking.
- The code does not represent whether the stalls are adjacent; it assumes they are. Two stalls that are not adjacent would be wrongly treated as permitted.
-/

namespace CaliforniaLaw.VEH.S22511_85

/-- Facts about one vehicle parking across stalls. -/
structure Case where
  /-- True if the vehicle displays a special license plate under Section 5007 or a placard under Section 22511.55 or 22511.59 (P01). -/
  hasPlateOrPlacard : Bool := false
  /-- True if the vehicle is equipped with a lift, ramp, or assistive equipment used for loading/unloading a person with a disability (P01). -/
  hasEquipment : Bool := false
  /-- True if the equipment has been or will be used to load or unload a person with a disability (P01). -/
  equipmentUsedOrWillBe : Bool := false
  /-- True if a single parking space suitable for that purpose is immediately available on the street or in the facility (P01). -/
  suitableSingleSpaceAvailable : Bool := false
  /-- Number of adjacent stalls or spaces the vehicle occupies (P01). -/
  stallsOccupied : Nat := 1
  deriving DecidableEq, Repr

/-- True if the vehicle may lawfully park in the stalls it occupies under this section: all conditions met, no suitable single space, and at most two adjacent stalls (or one stall). Does NOT cover other parking rules. -/
-- "A vehicle, identified with a special license plate ... or a distinguishing placard ...,
-- which is equipped with a lift, ramp, or assistive equipment ... may park in not more than
-- two adjacent stalls or spaces ... if the equipment has been or will be used for loading or
-- unloading a person with a disability, and if there is no single parking space immediately
-- available ... that is suitable for that purpose"
-- All four conditions are joined by "and"; the stall limit is "not more than two".
def mayParkInMultipleStalls (c : Case) : Bool :=
  c.hasPlateOrPlacard && c.hasEquipment && c.equipmentUsedOrWillBe
    && !c.suitableSingleSpaceAvailable && c.stallsOccupied ≤ 2

#guard mayParkInMultipleStalls { hasPlateOrPlacard := true, hasEquipment := true, equipmentUsedOrWillBe := true, stallsOccupied := 2 } == true
#guard mayParkInMultipleStalls { hasPlateOrPlacard := true, hasEquipment := true, equipmentUsedOrWillBe := true, stallsOccupied := 3 } == false
#guard mayParkInMultipleStalls { hasPlateOrPlacard := true, hasEquipment := true, equipmentUsedOrWillBe := true, stallsOccupied := 1 } == true
#guard mayParkInMultipleStalls { hasPlateOrPlacard := true, hasEquipment := true, equipmentUsedOrWillBe := true, suitableSingleSpaceAvailable := true, stallsOccupied := 2 } == false
#guard mayParkInMultipleStalls { hasEquipment := true, equipmentUsedOrWillBe := true, stallsOccupied := 2 } == false
#guard mayParkInMultipleStalls { hasPlateOrPlacard := true, equipmentUsedOrWillBe := true, stallsOccupied := 2 } == false
#guard mayParkInMultipleStalls { hasPlateOrPlacard := true, hasEquipment := true, stallsOccupied := 2 } == false
#guard mayParkInMultipleStalls { hasPlateOrPlacard := true, hasEquipment := true, equipmentUsedOrWillBe := true, stallsOccupied := 0 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, two stalls (P01): not more than two adjacent stalls, all conditions met
#guard (mayParkInMultipleStalls {hasPlateOrPlacard := true, hasEquipment := true, equipmentUsedOrWillBe := true, suitableSingleSpaceAvailable := false, stallsOccupied := 2} == true)

-- all conditions, one stall (P01): one is not more than two
#guard (mayParkInMultipleStalls {hasPlateOrPlacard := true, hasEquipment := true, equipmentUsedOrWillBe := true, suitableSingleSpaceAvailable := false, stallsOccupied := 1} == true)

-- all conditions, three stalls (P01): more than two stalls
#guard (mayParkInMultipleStalls {hasPlateOrPlacard := true, hasEquipment := true, equipmentUsedOrWillBe := true, suitableSingleSpaceAvailable := false, stallsOccupied := 3} == false)

-- all conditions, four stalls (P01): more than two stalls
#guard (mayParkInMultipleStalls {hasPlateOrPlacard := true, hasEquipment := true, equipmentUsedOrWillBe := true, suitableSingleSpaceAvailable := false, stallsOccupied := 4} == false)

-- no plate or placard (P01): vehicle must be identified with plate or placard
#guard (mayParkInMultipleStalls {hasPlateOrPlacard := false, hasEquipment := true, equipmentUsedOrWillBe := true, suitableSingleSpaceAvailable := false, stallsOccupied := 2} == false)

-- no equipment (P01): must be equipped with lift, ramp or assistive equipment
#guard (mayParkInMultipleStalls {hasPlateOrPlacard := true, hasEquipment := false, equipmentUsedOrWillBe := true, suitableSingleSpaceAvailable := false, stallsOccupied := 2} == false)

-- equipment not used (P01): equipment must have been or will be used
#guard (mayParkInMultipleStalls {hasPlateOrPlacard := true, hasEquipment := true, equipmentUsedOrWillBe := false, suitableSingleSpaceAvailable := false, stallsOccupied := 2} == false)

-- suitable single space available (P01): only if no suitable single space immediately available
#guard (mayParkInMultipleStalls {hasPlateOrPlacard := true, hasEquipment := true, equipmentUsedOrWillBe := true, suitableSingleSpaceAvailable := true, stallsOccupied := 2} == false)

-- nothing met, two stalls (P01): no conditions met
#guard (mayParkInMultipleStalls {stallsOccupied := 2} == false)

-- space available and three stalls (P01): two failures together
#guard (mayParkInMultipleStalls {hasPlateOrPlacard := true, hasEquipment := true, equipmentUsedOrWillBe := true, suitableSingleSpaceAvailable := true, stallsOccupied := 3} == false)

-- no placard and three stalls (P01): two failures together
#guard (mayParkInMultipleStalls {hasPlateOrPlacard := false, hasEquipment := true, equipmentUsedOrWillBe := true, suitableSingleSpaceAvailable := false, stallsOccupied := 3} == false)

-- no equipment and not used (P01): equipment requirements both unmet
#guard (mayParkInMultipleStalls {hasPlateOrPlacard := true, hasEquipment := false, equipmentUsedOrWillBe := false, suitableSingleSpaceAvailable := false, stallsOccupied := 2} == false)

end CaliforniaLaw.VEH.S22511_85
