/-!
# Vehicle Code § 21655.1

Status: **passed**

## The law

Stats. 2023, Ch. 672, Sec. 1 (AB 971, 2023-24 session). In force from 2024-01-01.

**P01** (a) A person shall not operate a motor vehicle on a portion of a highway that has been designated as a transit-only traffic lane except in compliance with the directions of a peace officer or official traffic control device.

**P02** (b) This section does not apply to a driver who is required to enter a lane designated as a transit-only traffic lane in order to make a right turn or a left turn in a location where there is no left-turn lane for motorists, or who is entering into or exiting from a highway, unless there are signs prohibiting turns across the lane or the lane is delineated by a physical separation, including, but not limited to, a curb, fence, landscaping, or other barrier.

**P03** (c) (1) The agency with jurisdiction over the highway or a public transit agency shall place and maintain, or cause to be placed and maintained, signs and other official traffic control devices, as necessary, indicating that a portion of a highway has been designated as a transit-only traffic lane for the exclusive use of public transit buses and other vehicles designated by a local authority or the Department of Transportation and to advise motorists of the hours of operation of the lane as a transit-only traffic
lane.

**P04** (2) A public transit agency placing and maintaining signs and other official traffic control devices pursuant to paragraph (1) shall do so with the agreement of the agency with jurisdiction over the highway.

**P05** (d) For purposes of this section, “transit-only traffic lane” shall have the same meaning as that term is defined in Section 40240.
-/

/-!
## Choices made where the text is open

- Hours of operation: subdivision (a) does not mention hours, but (c)(1) speaks of "hours of operation of the lane as a transit-only traffic lane". I read the lane as transit-only only during those hours, so no violation outside them. Please confirm.
- The "unless there are signs prohibiting turns ... or ... physical separation" clause: I applied it to the whole exception, including entering or exiting a highway, not only to turns.
- "Required to enter" the lane is a given yes/no input; the text does not say how necessity is judged.
- The text does not say what follows if the agency fails to post signs (subdivision (c)); whether that affects a violation is not modelled.
- Driving on a transit-only lane outside its posted hours of operation: subdivision (a) does not mention hours; only (c) refers to advising motorists of hours.
- Entering or exiting a highway across a lane where signs prohibit turns across the lane: unclear whether a sign about "turns" removes the entry/exit exception.
-/

/-!
## Points a checker marked as unclear or missing

- withinHoursOfOperation limits the prohibition to the lane's hours. The section itself mentions hours only in the signage duty (P03); the Section 40240 definition (P05) is outside the files. This is a fair reading, and with the default true it does not change any answer.
- the 'unless' (turn-prohibition signs or physical separation) is applied to all three exempt situations, including highway entry and exit. That is the natural grammatical reading.
-/

namespace CaliforniaLaw.VEH.S21655_1

/-- A motor vehicle in a transit-only traffic lane (P01-P05). -/
structure Case where
  /-- The portion of highway is designated a transit-only traffic lane (defined in Section 40240) (P01, P05). -/
  laneIsTransitOnly : Bool := false
  /-- The lane is in its hours of operation as a transit-only lane (P03). -/
  withinHoursOfOperation : Bool := true
  /-- The driver operated a motor vehicle on the lane (P01). -/
  vehicleOnLane : Bool := false
  /-- The driver was in compliance with directions of a peace officer or an official traffic control device
  (e.g. the vehicle is a public transit bus or other designated vehicle) (P01). -/
  compliedWithOfficerOrDevice : Bool := false
  /-- The driver was required to enter the lane to make a right turn (P02). -/
  enteringToTurnRight : Bool := false
  /-- The driver was required to enter the lane to make a left turn where there is no left-turn lane for motorists (P02). -/
  enteringToTurnLeftNoLeftTurnLane : Bool := false
  /-- The driver was entering into or exiting from a highway (P02). -/
  enteringOrExitingHighway : Bool := false
  /-- Signs prohibit turns across the lane (P02). -/
  signsProhibitTurnsAcross : Bool := false
  /-- The lane is delineated by a physical separation such as a curb, fence, landscaping or other barrier (P02). -/
  physicallySeparated : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver violated subdivision (a): operated a motor vehicle on a transit-only lane without compliance with an officer or
device, and not within the exception in (b) (turn or highway entry/exit, which fails if turns are prohibited by signs or the lane is physically separated).
Does not cover penalties or the agency's duty to post signs. -/
-- (a) "A person shall not operate a motor vehicle on a portion of a highway that has been designated
-- as a transit-only traffic lane except in compliance with the directions of a peace officer or
-- official traffic control device."
-- (b) "This section does not apply to a driver who is required to enter a lane designated as a
-- transit-only traffic lane in order to make a right turn or a left turn in a location where there
-- is no left-turn lane for motorists, or who is entering into or exiting from a highway, unless
-- there are signs prohibiting turns across the lane or the lane is delineated by a physical
-- separation ..."
-- The "unless" is read as attaching to the whole exception (turns and entry/exit), as the header says.
-- Hours of operation (P03): plainest reading is the lane is only transit-only during its hours, so
-- outside those hours there is no violation. Listed in the open points above.
def violatesTransitLaneRule (c : Case) : Bool :=
  let exceptionKind := c.enteringToTurnRight || c.enteringToTurnLeftNoLeftTurnLane || c.enteringOrExitingHighway
  let exceptionApplies := exceptionKind && !c.signsProhibitTurnsAcross && !c.physicallySeparated
  c.laneIsTransitOnly && c.withinHoursOfOperation && c.vehicleOnLane
    && !c.compliedWithOfficerOrDevice && !exceptionApplies

#guard violatesTransitLaneRule { laneIsTransitOnly := true, vehicleOnLane := true } = true
#guard violatesTransitLaneRule { vehicleOnLane := true } = false
#guard violatesTransitLaneRule { laneIsTransitOnly := true } = false
#guard violatesTransitLaneRule { laneIsTransitOnly := true, vehicleOnLane := true, compliedWithOfficerOrDevice := true } = false
#guard violatesTransitLaneRule { laneIsTransitOnly := true, vehicleOnLane := true, withinHoursOfOperation := false } = false
#guard violatesTransitLaneRule { laneIsTransitOnly := true, vehicleOnLane := true, enteringToTurnRight := true } = false
#guard violatesTransitLaneRule { laneIsTransitOnly := true, vehicleOnLane := true, enteringToTurnLeftNoLeftTurnLane := true } = false
#guard violatesTransitLaneRule { laneIsTransitOnly := true, vehicleOnLane := true, enteringOrExitingHighway := true } = false
#guard violatesTransitLaneRule { laneIsTransitOnly := true, vehicleOnLane := true, enteringToTurnRight := true, signsProhibitTurnsAcross := true } = true
#guard violatesTransitLaneRule { laneIsTransitOnly := true, vehicleOnLane := true, enteringToTurnRight := true, physicallySeparated := true } = true
#guard violatesTransitLaneRule { laneIsTransitOnly := true, vehicleOnLane := true, enteringOrExitingHighway := true, physicallySeparated := true } = true
#guard violatesTransitLaneRule { laneIsTransitOnly := true, vehicleOnLane := true, signsProhibitTurnsAcross := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic violation (P01): operating on transit-only lane without compliance
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := true} == true)

-- not a transit lane (P01): lane not designated
#guard (violatesTransitLaneRule {laneIsTransitOnly := false, vehicleOnLane := true} == false)

-- not on lane (P01): did not operate on it
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := false} == false)

-- complied with officer or device (P01): except in compliance
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := true, compliedWithOfficerOrDevice := true} == false)

-- right turn (P02): right-turn exception
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := true, enteringToTurnRight := true} == false)

-- right turn, signs prohibit (P02): unless signs prohibit turns across the lane
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := true, enteringToTurnRight := true, signsProhibitTurnsAcross := true} == true)

-- right turn, physical separation (P02): unless physically separated
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := true, enteringToTurnRight := true, physicallySeparated := true} == true)

-- left turn no left-turn lane (P02): left-turn exception
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := true, enteringToTurnLeftNoLeftTurnLane := true} == false)

-- left turn, signs prohibit (P02): turns prohibited by signs
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := true, enteringToTurnLeftNoLeftTurnLane := true, signsProhibitTurnsAcross := true} == true)

-- left turn, physical separation (P02): curb/barrier separation
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := true, enteringToTurnLeftNoLeftTurnLane := true, physicallySeparated := true} == true)

-- entering or exiting highway (P02): highway entry/exit exception
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := true, enteringOrExitingHighway := true} == false)

-- entering highway, physical separation (P02): exception lost if lane physically separated
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := true, enteringOrExitingHighway := true, physicallySeparated := true} == true)

-- signs alone, no turn (P01 P02): no exception claimed
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := true, signsProhibitTurnsAcross := true} == true)

-- complied despite separation (P01): compliance with officer/device is never a violation
#guard (violatesTransitLaneRule {laneIsTransitOnly := true, vehicleOnLane := true, compliedWithOfficerOrDevice := true, enteringToTurnRight := true, physicallySeparated := true} == false)

-- turn exception but not on transit lane (P01): lane not transit-only
#guard (violatesTransitLaneRule {vehicleOnLane := true, enteringToTurnRight := true, physicallySeparated := true} == false)

end CaliforniaLaw.VEH.S21655_1
