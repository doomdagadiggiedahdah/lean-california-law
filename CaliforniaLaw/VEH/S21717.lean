/-!
# Vehicle Code § 21717

Status: **passed**

## The law

Stats. 1976, Ch. 751. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** Whenever it is necessary for the driver of a motor vehicle to cross a bicycle lane that is adjacent to his lane of travel to make a turn, the driver shall drive the motor vehicle into the bicycle lane prior to making the turn and shall make the turn pursuant to Section 22100.
-/

/-!
## Choices made where the text is open

- The exact start date of this version (between 1976-01-01 and 1978-01-01) is unknown, and the header has no date, so no date check is made.
- Whether the turn complied with Section 22100 is one given yes/no; its content is not decided here.
-/

namespace CaliforniaLaw.VEH.S21717

/-- Facts about a driver turning across a bicycle lane (VEH 21717). -/
structure Case where
  /-- A bicycle lane is adjacent to the driver's lane of travel (P01). -/
  bikeLaneAdjacent : Bool := false
  /-- It is necessary for the driver to cross that bicycle lane in order to make a turn (P01). -/
  mustCrossToTurn : Bool := false
  /-- The driver drove the motor vehicle into the bicycle lane prior to making the turn (P01). -/
  enteredBikeLaneBeforeTurn : Bool := false
  /-- The turn was made as Section 22100 requires (P01). One yes/no; the content of 22100 is not decided here. -/
  turnPerSection22100 : Bool := false
  deriving DecidableEq, Repr

/- Helper. "Whenever it is necessary for the driver of a motor vehicle to cross a bicycle lane that is adjacent to his lane of travel to make a turn" -/
def applies (c : Case) : Bool := c.bikeLaneAdjacent && c.mustCrossToTurn

/-- 1 if the driver complied with this section (either it does not apply because no adjacent bicycle lane must be crossed, or the driver entered the lane before turning and turned per Section 22100), else 0.
Does NOT cover penalties or other duties toward cyclists. -/
/- "the driver shall drive the motor vehicle into the bicycle lane prior to making the turn and shall make the turn pursuant to Section 22100." Both duties must be met. -/
def complied (c : Case) : Nat :=
  if applies c then
    (if c.enteredBikeLaneBeforeTurn && c.turnPerSection22100 then 1 else 0)
  else 1

#guard complied ({} : Case) = 1
#guard complied ({ bikeLaneAdjacent := true } : Case) = 1
#guard complied ({ mustCrossToTurn := true } : Case) = 1
#guard complied ({ bikeLaneAdjacent := true, mustCrossToTurn := true } : Case) = 0
#guard complied ({ bikeLaneAdjacent := true, mustCrossToTurn := true, enteredBikeLaneBeforeTurn := true } : Case) = 0
#guard complied ({ bikeLaneAdjacent := true, mustCrossToTurn := true, turnPerSection22100 := true } : Case) = 0
#guard complied ({ bikeLaneAdjacent := true, mustCrossToTurn := true, enteredBikeLaneBeforeTurn := true, turnPerSection22100 := true } : Case) = 1
#guard complied ({ enteredBikeLaneBeforeTurn := true } : Case) = 1
#guard complied ({ mustCrossToTurn := true, enteredBikeLaneBeforeTurn := false, turnPerSection22100 := false } : Case) = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no bike lane, nothing done (P01): section does not apply
#guard (complied {} == 1)

-- adjacent, no need to cross (P01): only when necessary to cross
#guard (complied {bikeLaneAdjacent := true} == 1)

-- must cross, lane not adjacent (P01): lane must be adjacent
#guard (complied {mustCrossToTurn := true} == 1)

-- applies, both done (P01): entered lane and turned per 22100
#guard (complied {bikeLaneAdjacent := true, mustCrossToTurn := true, enteredBikeLaneBeforeTurn := true, turnPerSection22100 := true} == 1)

-- applies, entered only (P01): turn not per 22100
#guard (complied {bikeLaneAdjacent := true, mustCrossToTurn := true, enteredBikeLaneBeforeTurn := true} == 0)

-- applies, 22100 only (P01): did not enter bike lane first
#guard (complied {bikeLaneAdjacent := true, mustCrossToTurn := true, turnPerSection22100 := true} == 0)

-- applies, neither (P01): neither duty met
#guard (complied {bikeLaneAdjacent := true, mustCrossToTurn := true} == 0)

-- adjacent, no need, both done (P01): not applicable
#guard (complied {bikeLaneAdjacent := true, enteredBikeLaneBeforeTurn := true, turnPerSection22100 := true} == 1)

-- adjacent, no need, entered only (P01): not applicable
#guard (complied {bikeLaneAdjacent := true, enteredBikeLaneBeforeTurn := true} == 1)

-- not adjacent, must cross, 22100 only (P01): lane not adjacent
#guard (complied {mustCrossToTurn := true, turnPerSection22100 := true} == 1)

-- not adjacent, must cross, entered only (P01): lane not adjacent
#guard (complied {mustCrossToTurn := true, enteredBikeLaneBeforeTurn := true} == 1)

-- no lane, 22100 only (P01): not applicable
#guard (complied {turnPerSection22100 := true} == 1)

end CaliforniaLaw.VEH.S21717
