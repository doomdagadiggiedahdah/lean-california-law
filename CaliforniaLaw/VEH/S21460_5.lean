/-!
# Vehicle Code § 21460.5

Status: **passed**

## The law

Stats. 1990, Ch. 232, Sec. 1 (AB 2769, 1989-90 session). In force from 1991-01-01.

**P01** (a) The Department of Transportation and local authorities in their respective jurisdictions may designate a two-way left-turn lane on a highway.

**P02** A two-way left-turn lane is a lane near the center of the highway set aside for use by vehicles making left turns in both directions from or into the highway.

**P03** (b) Two-way left-turn lanes shall be designated by distinctive roadway markings consisting of parallel double yellow lines, interior line dashed and exterior line solid, on each side of the lane.

**P04** The Department of Transportation may determine and prescribe standards and specifications governing length, width, and positioning of the distinctive pavement markings.

**P05** All pavement markings designating a two-way left-turn lane shall conform to the Department of Transportation’s standards and specifications.

**P06** (c) A vehicle shall not be driven in a designated two-way left-turn lane except when preparing for or making a left turn from or into a highway or when preparing for or making a U-turn when otherwise permitted by law, and shall not be driven in that lane for more than 200 feet while preparing for and making the turn or while preparing to merge into the adjacent lanes of travel.

**P07** A left turn or U-turn shall not be made from any other lane where a two-way left-turn lane has been designated.

**P08** (d) This section does not prohibit driving across a two-way left-turn lane.

**P09** (e) Raised pavement markers may be used to simulate the painted lines described in this section when those markers are placed in accordance with standards established by the Department of Transportation.
-/

/-!
## Choices made where the text is open

- Is merging within the lane allowed at all? P06's exception list names only left turns and U-turns, yet the 200 feet limit mentions "preparing to merge". I treated merging as allowed up to 200 feet.
- Does the 200 feet limit apply to U-turns as well as left turns? Modelled yes.
- Is a U-turn that is not otherwise permitted by law a violation even when short? Modelled yes.
- If a designated lane's markings do not conform to the Department's standards (P03-P05), is the lane still "designated" so P06 applies? Not modelled; the header takes laneDesignated as a fact.
- Is a vehicle crossing the lane while turned from another lane (P07) still a violation? Modelled yes, whenever turnMadeFromOtherLane and the lane is designated.
- Preparing to merge, driven 200 feet or less in the lane: the first clause of P06 excepts only left turns and U-turns, but the second clause limits merging to 200 feet, implying merging within 200 feet may be allowed.
-/

/-!
## Points a checker marked as unclear or missing

- P06's 'except' list names only left turns and U-turns, yet its 200 ft limit mentions 'preparing to merge'. The code treats merging as permitted up to 200 ft. That is a fair reading.
- the marking and designation rules (P01-P05, P09) are not modelled; designation is taken as a single Bool.
-/

namespace CaliforniaLaw.VEH.S21460_5

/-- What the driver is doing with respect to a two-way left-turn lane (P06, P08). -/
inductive Movement where
  /-- Driving straight across the lane (P08: not prohibited). -/
  | crossing
  /-- Preparing for or making a left turn from or into a highway (P06). -/
  | leftTurn
  /-- Preparing for or making a U-turn (P06). -/
  | uTurn
  /-- Preparing to merge into the adjacent lanes of travel (P06). -/
  | merge
  /-- Any other driving in the lane (e.g. traveling along it). -/
  | other
  deriving DecidableEq, Repr

/-- One vehicle movement on a highway (P06, P07). -/
structure Case where
  /-- The lane has been designated as a two-way left-turn lane (P01). -/
  laneDesignated : Bool := false
  /-- What the driver is doing in the lane (P06, P08). -/
  movement : Movement := Movement.other
  /-- Distance driven within the lane while preparing for and making the turn or preparing to merge, in feet (P06). -/
  feetDrivenInLane : Nat := 0
  /-- Other law permits a U-turn at this place (P06 "when otherwise permitted by law"). -/
  uTurnOtherwisePermitted : Bool := false
  /-- A left turn or U-turn is made from a lane other than the two-way left-turn lane, on a highway where such a lane is designated (P07). -/
  turnMadeFromOtherLane : Bool := false
  deriving DecidableEq, Repr

/- Helper for P06 and P08. P06: "A vehicle shall not be driven in a designated two-way left-turn lane
   except when preparing for or making a left turn from or into a highway or when preparing for or
   making a U-turn when otherwise permitted by law, and shall not be driven in that lane for more
   than 200 feet while preparing for and making the turn or while preparing to merge into the
   adjacent lanes of travel." P08: "This section does not prohibit driving across a two-way
   left-turn lane."
   Merge is read as permitted for up to 200 feet (see the open points above). Exactly 200 feet is allowed. -/
def lanePart (c : Case) : Bool :=
  match c.movement with
  | Movement.crossing => false
  | Movement.leftTurn => decide (200 < c.feetDrivenInLane)
  | Movement.uTurn => !c.uTurnOtherwisePermitted || decide (200 < c.feetDrivenInLane)
  | Movement.merge => decide (200 < c.feetDrivenInLane)
  | Movement.other => true

/-- True when the driver violates P06 or P07 as described by the case. Does not cover marking standards (P03-P05, P09)
or any other traffic law. -/
/- P07: "A left turn or U-turn shall not be made from any other lane where a two-way left-turn lane
   has been designated." Only applies where the lane is designated. -/
def isViolation (c : Case) : Bool :=
  c.laneDesignated && (lanePart c || c.turnMadeFromOtherLane)

#guard isViolation ({ laneDesignated := true, movement := Movement.leftTurn, feetDrivenInLane := 200 } : Case) = false
#guard isViolation ({ laneDesignated := true, movement := Movement.leftTurn, feetDrivenInLane := 201 } : Case) = true
#guard isViolation ({ laneDesignated := true, movement := Movement.leftTurn, feetDrivenInLane := 199 } : Case) = false
#guard isViolation ({ laneDesignated := true, movement := Movement.uTurn, feetDrivenInLane := 50, uTurnOtherwisePermitted := true } : Case) = false
#guard isViolation ({ laneDesignated := true, movement := Movement.uTurn, feetDrivenInLane := 50 } : Case) = true
#guard isViolation ({ laneDesignated := true, movement := Movement.merge, feetDrivenInLane := 200 } : Case) = false
#guard isViolation ({ laneDesignated := true, movement := Movement.merge, feetDrivenInLane := 201 } : Case) = true
#guard isViolation ({ laneDesignated := true, movement := Movement.crossing, feetDrivenInLane := 500 } : Case) = false
#guard isViolation ({ laneDesignated := true, movement := Movement.other } : Case) = true
#guard isViolation ({ laneDesignated := false, movement := Movement.other } : Case) = false
#guard isViolation ({ laneDesignated := true, movement := Movement.crossing, turnMadeFromOtherLane := true } : Case) = true
#guard isViolation ({ laneDesignated := false, movement := Movement.crossing, turnMadeFromOtherLane := true } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- traveling along designated lane (P06): not driven in lane except for turns
#guard (isViolation {laneDesignated := true, movement := Movement.other, feetDrivenInLane := 50} == true)

-- crossing the lane (P08): driving across not prohibited
#guard (isViolation {laneDesignated := true, movement := Movement.crossing, feetDrivenInLane := 0} == false)

-- left turn 200 ft (P06): not more than 200 feet
#guard (isViolation {laneDesignated := true, movement := Movement.leftTurn, feetDrivenInLane := 200} == false)

-- left turn 199 ft (P06): under 200 feet
#guard (isViolation {laneDesignated := true, movement := Movement.leftTurn, feetDrivenInLane := 199} == false)

-- left turn 201 ft (P06): more than 200 feet
#guard (isViolation {laneDesignated := true, movement := Movement.leftTurn, feetDrivenInLane := 201} == true)

-- left turn 0 ft (P06): permitted use
#guard (isViolation {laneDesignated := true, movement := Movement.leftTurn, feetDrivenInLane := 0} == false)

-- permitted U-turn 200 ft (P06): U-turn otherwise permitted, within 200 ft
#guard (isViolation {laneDesignated := true, movement := Movement.uTurn, feetDrivenInLane := 200, uTurnOtherwisePermitted := true} == false)

-- permitted U-turn 201 ft (P06): more than 200 feet
#guard (isViolation {laneDesignated := true, movement := Movement.uTurn, feetDrivenInLane := 201, uTurnOtherwisePermitted := true} == true)

-- U-turn not otherwise permitted (P06): U-turn exception only when otherwise permitted by law
#guard (isViolation {laneDesignated := true, movement := Movement.uTurn, feetDrivenInLane := 100, uTurnOtherwisePermitted := false} == true)

-- merge 201 ft (P06): more than 200 feet while preparing to merge
#guard (isViolation {laneDesignated := true, movement := Movement.merge, feetDrivenInLane := 201} == true)

-- turn from other lane where TWLTL designated (P07): left turn shall not be made from any other lane
#guard (isViolation {laneDesignated := true, movement := Movement.leftTurn, feetDrivenInLane := 0, turnMadeFromOtherLane := true} == true)

-- lane not designated, traveling (P06): P06 applies only to designated two-way left-turn lanes
#guard (isViolation {laneDesignated := false, movement := Movement.other, feetDrivenInLane := 1000} == false)

-- lane not designated, turn from other lane (P07): P07 applies only where a two-way left-turn lane has been designated
#guard (isViolation {laneDesignated := false, movement := Movement.leftTurn, turnMadeFromOtherLane := true} == false)

-- lane not designated, left turn 500 ft (P06): 200-foot limit only in a designated lane
#guard (isViolation {laneDesignated := false, movement := Movement.leftTurn, feetDrivenInLane := 500} == false)

end CaliforniaLaw.VEH.S21460_5
