/-!
# Vehicle Code § 21223

Status: **passed**

## The law

Stats. 1999, Ch. 722, Sec. 5 (SB 441, 1999-00 session). In force from 2000-01-01.

**P01** (a) Every motorized scooter operated upon any highway during darkness shall be equipped with the following:

**P02** (1) Except as provided in subdivision (b), a lamp emitting a white light which, while the motorized scooter is in motion, illuminates the highway in front of the operator and is visible from a distance of 300 feet in front and from the sides of the motorized scooter.

**P03** (2) Except as provided in subdivision (c), a red reflector on the rear that is visible from a distance of 500 feet to the rear when directly in front of lawful upper beams of headlamps on a motor vehicle.

**P04** (3) A white or yellow reflector on each side visible from the front and rear of the motorized scooter from a distance of 200 feet.

**P05** (b) A lamp or lamp combination, emitting a white light, attached to the operator and visible from a distance of 300 feet in front and from the sides of the motorized scooter, may be used in lieu of the lamp required by paragraph (1) of subdivision (a).

**P06** (c) A red reflector, or reflectorized material meeting the requirements of Section 25500, attached to the operator and visible from a distance of 500 feet to the rear when directly in front of lawful upper beams of headlamps on a motor vehicle, may be used in lieu of the reflector required by paragraph (2) of subdivision (a).
-/

/-!
## Choices made where the text is open

- The operator-worn lamp in (b) is treated as satisfying the front lamp item with no extra condition. The text does not say it must also illuminate the highway; I did not require that.
- The header facts do not say whether the side reflectors may be replaced by something worn by the operator. This section allows no such substitute, so none is modelled.
-/

namespace CaliforniaLaw.VEH.S21223

/-- Facts about one motorized scooter and its operator (P01-P06). -/
structure Case where
  /-- The scooter is operated on a highway. (P01) -/
  onHighway : Bool := false
  /-- It is operated during darkness. (P01) -/
  duringDarkness : Bool := false
  /-- The scooter has a lamp emitting white light that, while in motion, illuminates the highway in front of the operator and is visible 300 feet or more in front and from the sides. (P02) -/
  hasWhiteFrontLamp : Bool := false
  /-- The operator wears a white lamp or lamp combination, visible 300 feet or more in front and from the sides of the scooter. (P05) -/
  operatorWhiteLamp : Bool := false
  /-- The scooter has a red rear reflector visible 500 feet or more to the rear when directly in front of lawful upper beams of motor vehicle headlamps. (P03) -/
  hasRedRearReflector : Bool := false
  /-- The operator wears a red reflector or reflectorized material meeting Section 25500, visible 500 feet or more to the rear in front of lawful upper beams. (P06) -/
  operatorRedReflector : Bool := false
  /-- The scooter has a white or yellow reflector on each side, visible from front and rear from 200 feet or more. (P04) -/
  hasSideReflectors : Bool := false
  deriving DecidableEq, Repr

-- Helper. (a)(1) "a lamp emitting a white light ..." and (b) "A lamp or lamp combination, emitting a white light, attached to the operator ... may be used in lieu of the lamp required by paragraph (1)"
def frontLampOk (c : Case) : Bool := c.hasWhiteFrontLamp || c.operatorWhiteLamp

-- Helper. (a)(2) "a red reflector on the rear ..." and (c) "A red reflector, or reflectorized material ... attached to the operator ... may be used in lieu of the reflector required by paragraph (2)"
def rearReflectorOk (c : Case) : Bool := c.hasRedRearReflector || c.operatorRedReflector

/-- Number of the three required items (front lamp, rear reflector, side reflectors) that are missing, counting an allowed operator-worn substitute as satisfying the item. Zero if not on a highway in darkness. -/
-- (a) "Every motorized scooter operated upon any highway during darkness shall be equipped with the following:"
-- (3) "A white or yellow reflector on each side" (no operator substitute is allowed for this item)
def missingItems (c : Case) : Nat :=
  if c.onHighway && c.duringDarkness then
    (if frontLampOk c then 0 else 1)
    + (if rearReflectorOk c then 0 else 1)
    + (if c.hasSideReflectors then 0 else 1)
  else 0

/-- True if the scooter meets all the equipment required by this section for its situation. If it is not operated on a highway during darkness, the section requires nothing and the answer is true. Does not cover other equipment rules. -/
def meetsEquipmentRequirement (c : Case) : Bool := missingItems c == 0

#guard meetsEquipmentRequirement {}
#guard meetsEquipmentRequirement { onHighway := true }
#guard meetsEquipmentRequirement { duringDarkness := true }
#guard !meetsEquipmentRequirement { onHighway := true, duringDarkness := true }
#guard missingItems { onHighway := true, duringDarkness := true } == 3
#guard missingItems { onHighway := true, duringDarkness := true, hasWhiteFrontLamp := true, hasRedRearReflector := true, hasSideReflectors := true } == 0
#guard missingItems { onHighway := true, duringDarkness := true, operatorWhiteLamp := true, operatorRedReflector := true, hasSideReflectors := true } == 0
#guard missingItems { onHighway := true, duringDarkness := true, operatorWhiteLamp := true, operatorRedReflector := true } == 1
#guard missingItems { onHighway := true, duringDarkness := true, hasWhiteFrontLamp := true, hasRedRearReflector := true } == 1
#guard missingItems { onHighway := true, duringDarkness := true, hasSideReflectors := true, hasRedRearReflector := true } == 1
#guard missingItems { duringDarkness := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default: not on highway, not dark (P01): requirements apply only on highway during darkness
#guard (meetsEquipmentRequirement {} == true && missingItems {} == 0)

-- highway in daylight with nothing (P01): not during darkness
#guard (meetsEquipmentRequirement {onHighway := true} == true && missingItems {onHighway := true} == 0)

-- darkness off highway with nothing (P01): not on a highway
#guard (meetsEquipmentRequirement {duringDarkness := true} == true && missingItems {duringDarkness := true} == 0)

-- highway darkness, nothing (P01 P02 P03 P04): all three items missing
#guard (meetsEquipmentRequirement {onHighway := true, duringDarkness := true} == false)

-- highway darkness, nothing: three missing (P02 P03 P04): lamp, rear reflector, side reflectors all missing
#guard (missingItems {onHighway := true, duringDarkness := true} == 3)

-- all scooter-mounted items (P02 P03 P04): everything present
#guard (meetsEquipmentRequirement {onHighway := true, duringDarkness := true, hasWhiteFrontLamp := true, hasRedRearReflector := true, hasSideReflectors := true} == true && missingItems {onHighway := true, duringDarkness := true, hasWhiteFrontLamp := true, hasRedRearReflector := true, hasSideReflectors := true} == 0)

-- operator-worn lamp and reflector substitutes (P04 P05 P06): (b) and (c) allow operator-worn substitutes
#guard (meetsEquipmentRequirement {onHighway := true, duringDarkness := true, operatorWhiteLamp := true, operatorRedReflector := true, hasSideReflectors := true} == true)

-- substitutes count as present (P05 P06): substitutes satisfy items 1 and 2
#guard (missingItems {onHighway := true, duringDarkness := true, operatorWhiteLamp := true, operatorRedReflector := true, hasSideReflectors := true} == 0)

-- no side reflectors (P04): side reflectors have no substitute
#guard (meetsEquipmentRequirement {onHighway := true, duringDarkness := true, hasWhiteFrontLamp := true, hasRedRearReflector := true} == false && missingItems {onHighway := true, duringDarkness := true, hasWhiteFrontLamp := true, hasRedRearReflector := true} == 1)

-- operator lamp plus scooter rear reflector, no sides (P03 P04 P05): only side reflectors missing
#guard (missingItems {onHighway := true, duringDarkness := true, operatorWhiteLamp := true, hasRedRearReflector := true} == 1)

-- only side reflectors (P02 P03 P04): front lamp and rear reflector missing
#guard (missingItems {onHighway := true, duringDarkness := true, hasSideReflectors := true} == 2 && meetsEquipmentRequirement {onHighway := true, duringDarkness := true, hasSideReflectors := true} == false)

-- no rear reflector of either kind (P03 P06): two lamps do not replace the rear reflector
#guard (meetsEquipmentRequirement {onHighway := true, duringDarkness := true, hasWhiteFrontLamp := true, operatorWhiteLamp := true, hasSideReflectors := true} == false && missingItems {onHighway := true, duringDarkness := true, hasWhiteFrontLamp := true, operatorWhiteLamp := true, hasSideReflectors := true} == 1)

-- no front lamp of either kind (P02 P05): front lamp missing
#guard (missingItems {onHighway := true, duringDarkness := true, hasRedRearReflector := true, operatorRedReflector := true, hasSideReflectors := true} == 1)

-- scooter lamp plus operator reflector (P02 P04 P06): operator reflector replaces rear reflector
#guard (meetsEquipmentRequirement {onHighway := true, duringDarkness := true, hasWhiteFrontLamp := true, operatorRedReflector := true, hasSideReflectors := true} == true)

-- daylight on highway, everything missing still fine (P01): no darkness
#guard (missingItems {onHighway := true, duringDarkness := false, hasSideReflectors := false} == 0)

end CaliforniaLaw.VEH.S21223
