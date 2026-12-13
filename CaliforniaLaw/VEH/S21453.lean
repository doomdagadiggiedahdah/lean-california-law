/-!
# Vehicle Code § 21453

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 3 (AB 2147, 2021-22 session). In force from 2023-01-01.

**P01** (a) A driver facing a steady circular red signal alone shall stop at a marked limit line, but if none, before entering the crosswalk on the near side of the intersection or, if none, then before entering the intersection, and shall remain stopped until an indication to proceed is shown, except as provided in subdivision (b).

**P02** (b) Except when a sign is in place prohibiting a turn, a driver, after stopping as required by subdivision (a), facing a steady circular red signal, may turn right, or turn left from a one-way street onto a one-way street.

**P03** A driver making that turn shall yield the right-of-way to pedestrians lawfully within an adjacent crosswalk
and to any vehicle that has approached or is approaching so closely as to constitute an immediate hazard to the driver, and shall continue to yield the right-of-way to that vehicle until the driver can proceed with reasonable safety.

**P04** (c) A driver facing a steady red arrow signal shall not enter the intersection to make the movement indicated by the arrow and, unless entering the intersection to make a movement permitted by another signal, shall stop at a clearly marked limit line, but if none, before entering the crosswalk on the near side of the intersection, or if none, then before entering the intersection, and shall remain stopped until an indication permitting movement is shown.

**P05** (d) Unless otherwise directed by a pedestrian control signal as provided in Section 21456, a pedestrian facing a
steady circular red or red arrow signal shall not enter the roadway.

**P06** (e) (1) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, shall not stop a pedestrian for a violation of subdivision (d) unless a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power.

**P07** (2) This subdivision does not relieve a pedestrian from the duty of using due care for their safety.

**P08** (3) This subdivision does not relieve a driver of a vehicle from the duty of exercising due care for the safety of any pedestrian within the roadway.
-/

/-!
## Choices made where the text is open

- Subdivision (c) bars entering "to make the movement indicated by the arrow", but the header does not say which movement the arrow shows. I treat any movement other than staying stopped as the arrow's movement unless another signal permits it. Should a header field say whether the movement is the arrow's?
- Subdivision (b) lets a driver turn only on a steady circular red; the text gives no turn-on-red exception for a red arrow, so I treat a turn on a red arrow as a violation unless another signal permits it.
- Subdivision (e)(1) restricts only a peace officer. For a stopper who is not a peace officer, I allow the stop whenever (d) is violated. Is that right?
- Under (a), a driver who did not stop at the required point is a violator even if turning right. The text says "after stopping", so I read it that way.
- The "alone" in "steady circular red signal alone" is not modelled; the header has no field for it.
- Whether officerMayStopPedestrian should be false when the stopper is not a peace officer: the section only restricts peace officers and says nothing of others.
-/

/-!
## Points a checker marked as unclear or missing

- officerMayStopPedestrian returns true for a stopper who is not a peace officer, as long as there was a (d) violation and no danger. P06 restricts only peace officers, so the code's reading is fair. The function name overstates this slightly.
- The duties to yield in P03 are treated as conditions of a lawful turn on red. A failure to yield is counted as a violation of (a)/(b).
- Under P04 a red arrow bans the movement the arrow indicates, even when another signal permits other movements. The facts have one flag, movementPermittedByOtherSignal, and no field saying whether the move is the arrow's movement. If a caller sets that flag for the arrow's own movement, the code says no violation.
-/

namespace CaliforniaLaw.VEH.S21453

/-- Signal shown to the driver. -/
inductive Signal where
  /-- Steady circular red signal alone. -/
  | circularRed
  /-- Steady red arrow. -/
  | redArrow
  /-- Any other signal. -/
  | other
  deriving DecidableEq, Repr

/-- Movement the driver makes after stopping. -/
inductive Move where
  /-- Stays stopped / does not enter. -/
  | stay
  /-- Right turn. -/
  | rightTurn
  /-- Left turn from a one-way street onto a one-way street. -/
  | leftOneWayToOneWay
  /-- Any other movement (straight, other left turn, etc.). -/
  | other
  deriving DecidableEq, Repr

/-- A driver and a pedestrian at a red signal (VEH 21453). -/
structure Case where
  /-- P01, P04: signal faced by the driver. -/
  signal : Signal := .other
  /-- P01, P02, P04: driver stopped at the marked limit line, else before the near-side crosswalk, else before the intersection. -/
  stoppedAtRequiredPoint : Bool := true
  /-- P01, P04: movement the driver makes while the signal is still red. -/
  move : Move := .stay
  /-- P02: a sign is in place prohibiting a turn. -/
  turnProhibitedBySign : Bool := false
  /-- P03: driver yielded to pedestrians lawfully in an adjacent crosswalk. -/
  yieldedToPedestrians : Bool := true
  /-- P03: driver yielded to any vehicle approaching so closely as to be an immediate hazard, until able to proceed with reasonable safety. -/
  yieldedToVehicles : Bool := true
  /-- P04: the movement is permitted by another signal. -/
  movementPermittedByOtherSignal : Bool := false
  /-- P05: a pedestrian faces a steady circular red or red arrow signal and entered the roadway. -/
  pedestrianEnteredRoadwayOnRed : Bool := false
  /-- P05: a pedestrian control signal under Section 21456 directed otherwise. -/
  pedestrianSignalDirectedOtherwise : Bool := false
  /-- P06: a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power. -/
  immediateDangerOfCollision : Bool := false
  /-- P06: the stopping person is a peace officer (Penal Code Chapter 4.5). -/
  stopperIsPeaceOfficer : Bool := false
  deriving DecidableEq, Repr

/- (a) "shall stop at a marked limit line, but if none, before entering the crosswalk ... and shall
   remain stopped until an indication to proceed is shown, except as provided in subdivision (b)."
   (b) "Except when a sign is in place prohibiting a turn, a driver, after stopping ... may turn right,
   or turn left from a one-way street onto a one-way street. A driver making that turn shall yield the
   right-of-way to pedestrians ... and to any vehicle ..." -/
def circularRedViolates (c : Case) : Bool :=
  if c.stoppedAtRequiredPoint then
    match c.move with
    | .stay => false
    | .rightTurn => c.turnProhibitedBySign || !c.yieldedToPedestrians || !c.yieldedToVehicles
    | .leftOneWayToOneWay => c.turnProhibitedBySign || !c.yieldedToPedestrians || !c.yieldedToVehicles
    | .other => true
  else true

/- (c) "A driver facing a steady red arrow signal shall not enter the intersection to make the movement
   indicated by the arrow and, unless entering the intersection to make a movement permitted by another
   signal, shall stop at a clearly marked limit line, but if none, ..."
   Reading: any movement is taken to be the arrow's movement unless permitted by another signal;
   a driver who does not enter must have stopped at the required point. -/
def redArrowViolates (c : Case) : Bool :=
  if c.move == Move.stay then !c.stoppedAtRequiredPoint
  else !c.movementPermittedByOtherSignal

/-- True if the driver violates subdivision (a), (b) or (c) (P01-P04). Does not cover penalties. -/
def driverViolates (c : Case) : Bool :=
  match c.signal with
  | .circularRed => circularRedViolates c
  | .redArrow => redArrowViolates c
  | .other => false

/- (d) "a pedestrian facing a steady circular red or red arrow signal shall not enter the roadway"
   unless directed otherwise by a pedestrian control signal.
   (e)(1) "A peace officer ... shall not stop a pedestrian for a violation of subdivision (d) unless a
   reasonably careful person would realize there is an immediate danger of a collision ..."
   Reading: the danger condition binds only a peace officer; others are not restricted by (e). -/
def officerMayStopPedestrian (c : Case) : Bool :=
  c.pedestrianEnteredRoadwayOnRed
  && !c.pedestrianSignalDirectedOtherwise
  && (!c.stopperIsPeaceOfficer || c.immediateDangerOfCollision)

#guard driverViolates { signal := .circularRed, stoppedAtRequiredPoint := false }
#guard !(driverViolates { signal := .circularRed })
#guard !(driverViolates { signal := .circularRed, move := .rightTurn })
#guard driverViolates { signal := .circularRed, move := .rightTurn, turnProhibitedBySign := true }
#guard driverViolates { signal := .circularRed, move := .rightTurn, yieldedToPedestrians := false }
#guard driverViolates { signal := .circularRed, move := .leftOneWayToOneWay, yieldedToVehicles := false }
#guard !(driverViolates { signal := .circularRed, move := .leftOneWayToOneWay })
#guard driverViolates { signal := .circularRed, move := .other }
#guard driverViolates { signal := .redArrow, move := .rightTurn }
#guard !(driverViolates { signal := .redArrow, move := .other, movementPermittedByOtherSignal := true })
#guard driverViolates { signal := .redArrow, stoppedAtRequiredPoint := false }
#guard !(driverViolates { signal := .other, move := .other })
#guard officerMayStopPedestrian { pedestrianEnteredRoadwayOnRed := true, stopperIsPeaceOfficer := true, immediateDangerOfCollision := true }
#guard !(officerMayStopPedestrian { pedestrianEnteredRoadwayOnRed := true, stopperIsPeaceOfficer := true })
#guard !(officerMayStopPedestrian { pedestrianEnteredRoadwayOnRed := true, pedestrianSignalDirectedOtherwise := true, stopperIsPeaceOfficer := true, immediateDangerOfCollision := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- circular red, stopped and stays (P01): stopped and remains stopped
#guard (driverViolates {signal := .circularRed} == false)

-- circular red, did not stop at required point (P01): must stop at limit line
#guard (driverViolates {signal := .circularRed, stoppedAtRequiredPoint := false} == true)

-- circular red, right turn after stop, yielded (P02 P03): right turn on red allowed after stopping
#guard (driverViolates {signal := .circularRed, move := .rightTurn} == false)

-- circular red, right turn, sign prohibits (P02): sign prohibits the turn
#guard (driverViolates {signal := .circularRed, move := .rightTurn, turnProhibitedBySign := true} == true)

-- circular red, right turn without stopping (P02): must stop first
#guard (driverViolates {signal := .circularRed, move := .rightTurn, stoppedAtRequiredPoint := false} == true)

-- circular red, one-way to one-way left (P02): permitted turn
#guard (driverViolates {signal := .circularRed, move := .leftOneWayToOneWay} == false)

-- circular red, one-way left with sign prohibiting (P02): sign prohibits
#guard (driverViolates {signal := .circularRed, move := .leftOneWayToOneWay, turnProhibitedBySign := true} == true)

-- circular red, go straight (P01): must remain stopped
#guard (driverViolates {signal := .circularRed, move := .other} == true)

-- circular red, right turn not yielding to pedestrians (P03): must yield to pedestrians
#guard (driverViolates {signal := .circularRed, move := .rightTurn, yieldedToPedestrians := false} == true)

-- circular red, right turn not yielding to vehicles (P03): must yield to hazardous vehicles
#guard (driverViolates {signal := .circularRed, move := .rightTurn, yieldedToVehicles := false} == true)

-- red arrow, stopped and stays (P04): stopped
#guard (driverViolates {signal := .redArrow} == false)

-- red arrow, not stopped (P04): must stop at limit line
#guard (driverViolates {signal := .redArrow, stoppedAtRequiredPoint := false} == true)

-- red arrow, right turn after stop, no other signal (P02 P04): turn on red only allowed for circular red; must remain stopped
#guard (driverViolates {signal := .redArrow, move := .rightTurn} == true)

-- red arrow, movement permitted by other signal (P04): exception for movement permitted by another signal
#guard (driverViolates {signal := .redArrow, move := .other, movementPermittedByOtherSignal := true} == false)

-- other signal, straight (P01 P04): no red signal
#guard (driverViolates {signal := .other, move := .other} == false)

-- pedestrian on red, danger, officer (P05 P06): violation and immediate danger
#guard (officerMayStopPedestrian {pedestrianEnteredRoadwayOnRed := true, immediateDangerOfCollision := true, stopperIsPeaceOfficer := true} == true)

-- pedestrian on red, no danger (P06): no immediate danger
#guard (officerMayStopPedestrian {pedestrianEnteredRoadwayOnRed := true, stopperIsPeaceOfficer := true} == false)

-- pedestrian signal directed otherwise (P05): no violation of (d)
#guard (officerMayStopPedestrian {pedestrianEnteredRoadwayOnRed := true, pedestrianSignalDirectedOtherwise := true, immediateDangerOfCollision := true, stopperIsPeaceOfficer := true} == false)

-- pedestrian did not enter (P05): no violation of (d)
#guard (officerMayStopPedestrian {immediateDangerOfCollision := true, stopperIsPeaceOfficer := true} == false)

end CaliforniaLaw.VEH.S21453
