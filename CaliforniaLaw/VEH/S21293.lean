/-!
# Vehicle Code § 21293

Status: **passed**

## The law

Stats. 2015, Ch. 777, Sec. 3 (AB 604, 2015-16 session). In force from 2016-01-01.

**P01** (a) Every electrically motorized board operated upon a highway during darkness shall be equipped with all of the following:

**P02** (1) Except as provided in subdivision (b), a lamp emitting a white light that, while the electrically motorized board is in motion, illuminates the highway in front of the operator and is visible from a distance of 300 feet in front of the electrically motorized board.

**P03** (2) Except as provided in subdivision (c), a red reflector on the rear that is visible from a distance of 500 feet to the rear when directly in front of lawful upper beams of headlamps on a motor vehicle.

**P04** (3) Except as
provided in subdivision (d), a white or yellow reflector on each side that is visible from a distance of 200 feet from the sides of the electrically motorized board.

**P05** (b) A lamp or lamp combination, emitting a white light, attached to the operator and visible from a distance of 300 feet in front of the electrically motorized board, may be used in lieu of the lamp required by paragraph (1) of subdivision (a).

**P06** (c) A red reflector, or reflectorizing material meeting the requirements of Section 25500, attached to the operator and visible from a distance of 500 feet to the rear when directly in front of lawful upper beams of headlamps on a motor vehicle, may be used in lieu of the reflector required by paragraph (2) of subdivision (a).

**P07** (d) A white or yellow reflector, or reflectorizing material meeting the requirements of
Section 25500, attached to the operator and visible from a distance of 200 feet from the sides of the electrically motorized board, may be used in lieu of the reflector required by paragraph (3) of subdivision (a).
-/

/-!
## Choices made where the text is open

- "may be used in lieu of": read as the operator-worn item satisfying the requirement alone, with the board's own item also sufficing (either one is enough). Confirm.
- Header gap: no fact covers reflectorizing material meeting Section 25500 on the board itself; only operator-attached material is covered by the operator flags.
-/

/-!
## Points a checker marked as unclear or missing

- colours, distances and Section 25500 compliance are folded into single Bool flags, so the code cannot test them separately. 'Highway' and 'darkness' are also combined into one flag.
-/

namespace CaliforniaLaw.VEH.S21293

/-- An electrically motorized board's equipment and use (P01-P07). -/
structure Case where
  /-- True if the board is operated upon a highway during darkness (P01). -/
  operatedOnHighwayInDarkness : Bool := true
  /-- True if the board itself has a white-light lamp that illuminates the highway in front
of the operator while in motion and is visible from 300 feet in front (P02). -/
  boardHasFrontLamp : Bool := false
  /-- True if a white-light lamp or lamp combination attached to the operator is visible
from 300 feet in front of the board (P05). -/
  operatorHasFrontLamp : Bool := false
  /-- True if the board has a red rear reflector visible from 500 feet to the rear when directly
in front of lawful upper beams of motor vehicle headlamps (P03). -/
  boardHasRearReflector : Bool := false
  /-- True if the operator has a red reflector or Section 25500 reflectorizing material attached,
visible from 500 feet to the rear in lawful upper beams (P06). -/
  operatorHasRearReflector : Bool := false
  /-- True if the board has a white or yellow reflector on each side visible from 200 feet
from the sides (P04). -/
  boardHasSideReflectors : Bool := false
  /-- True if the operator has a white or yellow reflector or Section 25500 reflectorizing
material attached, visible from 200 feet from the sides (P07). -/
  operatorHasSideReflector : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the board meets the lighting and reflector requirements for operation in darkness
(or if not operated on a highway in darkness, so no requirement applies), else 0.
Does NOT cover penalties. -/
/- P01: "Every electrically motorized board operated upon a highway during darkness shall be equipped with all of the following:"
   P02 (1): "a lamp emitting a white light ..." P05 (b): a lamp attached to the operator "may be used in lieu of".
   P03 (2): "a red reflector on the rear ..." P06 (c): operator-attached red reflector "may be used in lieu of".
   P04 (3): "a white or yellow reflector on each side ..." P07 (d): operator-attached reflector "may be used in lieu of".
   All three items are required (and); each is satisfied by the board's item or the operator's substitute (or). -/
def meetsEquipmentRequirements (c : Case) : Nat :=
  if !c.operatedOnHighwayInDarkness then 1
  else if (c.boardHasFrontLamp || c.operatorHasFrontLamp)
       && (c.boardHasRearReflector || c.operatorHasRearReflector)
       && (c.boardHasSideReflectors || c.operatorHasSideReflector) then 1
  else 0

#guard meetsEquipmentRequirements {} = 0
#guard meetsEquipmentRequirements { operatedOnHighwayInDarkness := false } = 1
#guard meetsEquipmentRequirements { boardHasFrontLamp := true, boardHasRearReflector := true, boardHasSideReflectors := true } = 1
#guard meetsEquipmentRequirements { operatorHasFrontLamp := true, operatorHasRearReflector := true, operatorHasSideReflector := true } = 1
#guard meetsEquipmentRequirements { boardHasFrontLamp := true, operatorHasRearReflector := true, boardHasSideReflectors := true } = 1
#guard meetsEquipmentRequirements { boardHasFrontLamp := true, boardHasRearReflector := true } = 0
#guard meetsEquipmentRequirements { boardHasFrontLamp := true, boardHasSideReflectors := true } = 0
#guard meetsEquipmentRequirements { boardHasRearReflector := true, boardHasSideReflectors := true } = 0
#guard meetsEquipmentRequirements { operatedOnHighwayInDarkness := false, boardHasFrontLamp := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not in darkness, no equipment (P01): requirements apply only on a highway during darkness
#guard (meetsEquipmentRequirements {operatedOnHighwayInDarkness := false} == 1)

-- darkness, no equipment (P01 P02 P03 P04): lamp and reflectors required
#guard (meetsEquipmentRequirements {} == 0)

-- all board equipment (P01 P02 P03 P04): all of (a)(1)-(3)
#guard (meetsEquipmentRequirements {boardHasFrontLamp := true, boardHasRearReflector := true, boardHasSideReflectors := true} == 1)

-- all operator equipment (P05 P06 P07): each item may be replaced by operator-attached equivalent
#guard (meetsEquipmentRequirements {operatorHasFrontLamp := true, operatorHasRearReflector := true, operatorHasSideReflector := true} == 1)

-- board lamp, operator rear, board side (P02 P04 P06): mix allowed; (c) in lieu of (a)(2)
#guard (meetsEquipmentRequirements {boardHasFrontLamp := true, operatorHasRearReflector := true, boardHasSideReflectors := true} == 1)

-- operator lamp, board rear, operator side (P03 P05 P07): (b) and (d) in lieu
#guard (meetsEquipmentRequirements {operatorHasFrontLamp := true, boardHasRearReflector := true, operatorHasSideReflector := true} == 1)

-- operator lamp and rear, board side (P04 P05 P06): each requirement satisfied
#guard (meetsEquipmentRequirements {operatorHasFrontLamp := true, operatorHasRearReflector := true, boardHasSideReflectors := true} == 1)

-- missing front lamp (P02 P05): no lamp either on board or operator
#guard (meetsEquipmentRequirements {boardHasRearReflector := true, boardHasSideReflectors := true, operatorHasRearReflector := true, operatorHasSideReflector := true} == 0)

-- missing rear reflector (P03 P06): no red rear reflector
#guard (meetsEquipmentRequirements {boardHasFrontLamp := true, operatorHasFrontLamp := true, boardHasSideReflectors := true, operatorHasSideReflector := true} == 0)

-- missing side reflector (P04 P07): no side reflector
#guard (meetsEquipmentRequirements {boardHasFrontLamp := true, operatorHasFrontLamp := true, boardHasRearReflector := true, operatorHasRearReflector := true} == 0)

-- only lamps (P01): must have all of the following
#guard (meetsEquipmentRequirements {boardHasFrontLamp := true, operatorHasFrontLamp := true} == 0)

-- everything (P01-P07): all satisfied
#guard (meetsEquipmentRequirements {boardHasFrontLamp := true, operatorHasFrontLamp := true, boardHasRearReflector := true, operatorHasRearReflector := true, boardHasSideReflectors := true, operatorHasSideReflector := true} == 1)

-- not in darkness, everything (P01): no requirement applies
#guard (meetsEquipmentRequirements {operatedOnHighwayInDarkness := false, boardHasFrontLamp := true, boardHasRearReflector := true, boardHasSideReflectors := true} == 1)

-- only rear and side, darkness (P01 P02): front lamp missing
#guard (meetsEquipmentRequirements {boardHasRearReflector := true, boardHasSideReflectors := true} == 0)

end CaliforniaLaw.VEH.S21293
