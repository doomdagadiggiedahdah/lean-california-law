/-!
# Vehicle Code § 21460

Status: **passed**

## The law

Stats. 2011, Ch. 114, Sec. 2 (AB 1105, 2011-12 session). In force from 2012-01-01.

**P01** (a) If double parallel solid yellow lines are in place, a person driving a vehicle shall not drive to the left of the lines, except as permitted in this section.

**P02** (b) If double parallel solid white lines are in place, a person driving a vehicle shall not cross any part of those double solid white lines, except as permitted in this section or Section 21655.8.

**P03** (c) If the double parallel lines, one of which is broken, are in place, a person driving a vehicle shall not drive to the left of the lines, except as follows:

**P04** (1) If the driver is on the side of the
roadway in which the broken line is in place, the driver may cross over the double lines or drive to the left of the double lines when overtaking or passing other vehicles.

**P05** (2) As provided in Section 21460.5.

**P06** (d) The markings as specified in subdivision (a), (b), or (c) do not prohibit a driver from crossing the marking if (1) turning to the left at an intersection or into or out of a driveway or private road, or (2) making a U-turn under the rules governing that turn, and the markings shall be disregarded when authorized signs have been erected designating offcenter traffic lanes as permitted pursuant to Section 21657.

**P07** (e) Raised pavement markers may be used to simulate painted lines described in this section if the markers are placed in accordance with standards established by the Department of
Transportation.
-/

/-!
## Choices made where the text is open

- "Except as permitted in this section" in (a) and (b) could include (c)(1) and (c)(2), but those sit under (c). I limited yellow to (d), white to (d) plus Section 21655.8, and broken to (c) plus (d).
- (c)(1) requires being on the broken-line side and overtaking or passing. I required both facts.
- Section 21460.5 may also bear on yellow or white lines, but this section only mentions it under (c)(2). I applied it only to the broken-line case.
- In (d), "under the rules governing that turn" is attached only to the U-turn. I did not require a lawful left turn, only that a left turn is being made.
- The off-center lanes clause says markings "shall be disregarded". I treated that as permitting crossing for all line kinds.
- Raised pavement markers (P07) are folded into the `lines` fact. Whether a marker set meets the Caltrans standards is for a person to decide.
- Double solid yellow or double solid white with permittedBy21460_5: (a) and (b) say "except as permitted in this section", and 21460.5 is named only in (c)(2); whether it reaches (a)/(b) markings is not clear.
- Double solid yellow with permittedBy21655_8: (a) does not name 21655.8, but whether that section itself permits crossing is outside this file.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats raised pavement markers (P07) as covered by the lines field (the field's doc says markers placed to standard count as lines). Markers not placed to standard are expected to be entered as LineKind.none. This is a fair encoding.
- The code returns one answer for both 'drive to the left of' (yellow, broken) and 'cross any part of' (white). The difference in the prohibited act is not modeled separately, but each line type is matched to its own exceptions correctly.
-/

namespace CaliforniaLaw.VEH.S21460

/-- Kind of double parallel lines in place (P01-P03). -/
inductive LineKind where
  /-- Double parallel solid yellow lines (P01). -/
  | doubleSolidYellow
  /-- Double parallel solid white lines (P02). -/
  | doubleSolidWhite
  /-- Double parallel lines, one of which is broken (P03). -/
  | oneBroken
  /-- No such lines are in place. -/
  | none
  deriving DecidableEq, Repr

/-- Facts about a driver and the markings. -/
structure Case where
  /-- Which double lines are in place (P01-P03). Raised pavement markers placed to Caltrans standards simulating the lines count as the lines (P07). -/
  lines : LineKind := LineKind.none
  /-- For broken-line markings: the driver is on the side of the roadway where the broken line is (P04). -/
  driverOnBrokenLineSide : Bool := false
  /-- The driver is overtaking or passing other vehicles (P04). -/
  overtakingOrPassing : Bool := false
  /-- The crossing is permitted by Section 21460.5 (P05). One yes/no, decided by that section. -/
  permittedBy21460_5 : Bool := false
  /-- The crossing is permitted by Section 21655.8 (applies to white lines, P02). -/
  permittedBy21655_8 : Bool := false
  /-- The driver is turning left at an intersection (P06). -/
  leftTurnAtIntersection : Bool := false
  /-- The driver is turning left into or out of a driveway or private road (P06). -/
  leftTurnDrivewayOrPrivateRoad : Bool := false
  /-- The driver is making a U-turn under the rules governing that turn (P06). -/
  uTurnLawful : Bool := false
  /-- Authorized signs designating off-center traffic lanes under Section 21657 have been erected (P06). -/
  offCenterLaneSignsErected : Bool := false
  deriving DecidableEq, Repr

/- "(d) The markings as specified in subdivision (a), (b), or (c) do not prohibit a driver
   from crossing the marking if (1) turning to the left at an intersection or into or out
   of a driveway or private road, or (2) making a U-turn under the rules governing that
   turn, and the markings shall be disregarded when authorized signs have been erected
   designating offcenter traffic lanes as permitted pursuant to Section 21657."
   Applies to all three kinds of lines. -/
def disregardedMarkings (c : Case) : Bool :=
  c.leftTurnAtIntersection || c.leftTurnDrivewayOrPrivateRoad || c.uTurnLawful
    || c.offCenterLaneSignsErected

/-- Whether the driver's crossing of / driving to the left of the lines is allowed (true) or forbidden (false). Answers only the line prohibition of this section; does NOT cover other traffic rules or safety. -/
/- "(a) If double parallel solid yellow lines are in place, a person driving a vehicle shall
   not drive to the left of the lines, except as permitted in this section."
   "(b) If double parallel solid white lines are in place, a person driving a vehicle shall
   not cross any part of those double solid white lines, except as permitted in this section
   or Section 21655.8."
   "(c) If the double parallel lines, one of which is broken, are in place, ... shall not
   drive to the left of the lines, except as follows: (1) If the driver is on the side of
   the roadway in which the broken line is in place, the driver may cross over ... when
   overtaking or passing other vehicles. (2) As provided in Section 21460.5."
   Reading chosen: yellow is excused only by (d); white by (d) or 21655.8; broken by (d),
   by (c)(1) (both on the broken-line side AND overtaking), or by 21460.5. -/
def mayCrossOrDriveLeft (c : Case) : Bool :=
  match c.lines with
  | LineKind.none => true
  | LineKind.doubleSolidYellow => disregardedMarkings c
  | LineKind.doubleSolidWhite => disregardedMarkings c || c.permittedBy21655_8
  | LineKind.oneBroken =>
      disregardedMarkings c || (c.driverOnBrokenLineSide && c.overtakingOrPassing)
        || c.permittedBy21460_5

#guard mayCrossOrDriveLeft { } == true
#guard mayCrossOrDriveLeft { lines := LineKind.doubleSolidYellow } == false
#guard mayCrossOrDriveLeft { lines := LineKind.doubleSolidYellow, leftTurnAtIntersection := true } == true
#guard mayCrossOrDriveLeft { lines := LineKind.doubleSolidYellow, overtakingOrPassing := true, driverOnBrokenLineSide := true } == false
#guard mayCrossOrDriveLeft { lines := LineKind.doubleSolidWhite } == false
#guard mayCrossOrDriveLeft { lines := LineKind.doubleSolidWhite, permittedBy21655_8 := true } == true
#guard mayCrossOrDriveLeft { lines := LineKind.doubleSolidWhite, uTurnLawful := true } == true
#guard mayCrossOrDriveLeft { lines := LineKind.oneBroken } == false
#guard mayCrossOrDriveLeft { lines := LineKind.oneBroken, driverOnBrokenLineSide := true, overtakingOrPassing := true } == true
#guard mayCrossOrDriveLeft { lines := LineKind.oneBroken, driverOnBrokenLineSide := true } == false
#guard mayCrossOrDriveLeft { lines := LineKind.oneBroken, overtakingOrPassing := true } == false
#guard mayCrossOrDriveLeft { lines := LineKind.oneBroken, permittedBy21460_5 := true } == true
#guard mayCrossOrDriveLeft { lines := LineKind.doubleSolidYellow, permittedBy21460_5 := true } == false
#guard mayCrossOrDriveLeft { lines := LineKind.doubleSolidYellow, offCenterLaneSignsErected := true } == true
#guard mayCrossOrDriveLeft { lines := LineKind.doubleSolidYellow, leftTurnDrivewayOrPrivateRoad := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no lines (P01 P02 P03): no marking prohibition
#guard (mayCrossOrDriveLeft {lines := LineKind.none} == true)

-- yellow, nothing (P01): shall not drive left of double yellow
#guard (mayCrossOrDriveLeft {lines := LineKind.doubleSolidYellow} == false)

-- yellow, overtaking (P01 P04): overtaking exception only for broken-line markings
#guard (mayCrossOrDriveLeft {lines := LineKind.doubleSolidYellow, overtakingOrPassing := true, driverOnBrokenLineSide := true} == false)

-- yellow, left turn at intersection (P01 P06): (d)(1)
#guard (mayCrossOrDriveLeft {lines := LineKind.doubleSolidYellow, leftTurnAtIntersection := true} == true)

-- yellow, driveway left turn (P01 P06): (d)(1) into or out of driveway
#guard (mayCrossOrDriveLeft {lines := LineKind.doubleSolidYellow, leftTurnDrivewayOrPrivateRoad := true} == true)

-- yellow, lawful U-turn (P01 P06): (d)(2)
#guard (mayCrossOrDriveLeft {lines := LineKind.doubleSolidYellow, uTurnLawful := true} == true)

-- yellow, offcenter signs (P01 P06): markings disregarded
#guard (mayCrossOrDriveLeft {lines := LineKind.doubleSolidYellow, offCenterLaneSignsErected := true} == true)

-- white, nothing (P02): shall not cross double white
#guard (mayCrossOrDriveLeft {lines := LineKind.doubleSolidWhite} == false)

-- white, 21655.8 (P02): except as permitted by 21655.8
#guard (mayCrossOrDriveLeft {lines := LineKind.doubleSolidWhite, permittedBy21655_8 := true} == true)

-- white, overtaking (P02 P04): overtaking exception only for broken-line markings
#guard (mayCrossOrDriveLeft {lines := LineKind.doubleSolidWhite, overtakingOrPassing := true, driverOnBrokenLineSide := true} == false)

-- white, left turn at intersection (P02 P06): (d) covers (b) markings
#guard (mayCrossOrDriveLeft {lines := LineKind.doubleSolidWhite, leftTurnAtIntersection := true} == true)

-- white, U-turn (P02 P06): (d) covers (b) markings
#guard (mayCrossOrDriveLeft {lines := LineKind.doubleSolidWhite, uTurnLawful := true} == true)

-- broken, nothing (P03): shall not drive left except as follows
#guard (mayCrossOrDriveLeft {lines := LineKind.oneBroken} == false)

-- broken, broken side, overtaking (P03 P04): (c)(1)
#guard (mayCrossOrDriveLeft {lines := LineKind.oneBroken, driverOnBrokenLineSide := true, overtakingOrPassing := true} == true)

-- broken, broken side, not overtaking (P03 P04): (c)(1) only when overtaking or passing
#guard (mayCrossOrDriveLeft {lines := LineKind.oneBroken, driverOnBrokenLineSide := true, overtakingOrPassing := false} == false)

-- broken, solid side, overtaking (P03 P04): (c)(1) only on broken-line side
#guard (mayCrossOrDriveLeft {lines := LineKind.oneBroken, driverOnBrokenLineSide := false, overtakingOrPassing := true} == false)

-- broken, 21460.5 (P03 P05): (c)(2)
#guard (mayCrossOrDriveLeft {lines := LineKind.oneBroken, permittedBy21460_5 := true} == true)

-- broken, solid side, left turn intersection (P03 P06): (d) covers (c) markings
#guard (mayCrossOrDriveLeft {lines := LineKind.oneBroken, leftTurnAtIntersection := true} == true)

-- broken, solid side, offcenter signs (P03 P06): markings disregarded
#guard (mayCrossOrDriveLeft {lines := LineKind.oneBroken, offCenterLaneSignsErected := true} == true)

-- broken, solid side, driveway (P03 P06): (d)(1)
#guard (mayCrossOrDriveLeft {lines := LineKind.oneBroken, leftTurnDrivewayOrPrivateRoad := true} == true)

end CaliforniaLaw.VEH.S21460
