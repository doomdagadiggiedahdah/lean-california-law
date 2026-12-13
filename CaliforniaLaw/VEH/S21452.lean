/-!
# Vehicle Code § 21452

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 2 (AB 2147, 2021-22 session). In force from 2023-01-01.

**P01** (a) A driver facing a steady circular yellow or yellow arrow signal is, by that signal, warned that the related green movement is ending or that a red indication will be shown immediately thereafter.

**P02** (b) A pedestrian facing a steady circular yellow or a yellow arrow signal, unless otherwise directed by a pedestrian control signal as provided in Section 21456, is, by that signal, warned that there is insufficient time to cross the roadway and shall not enter the roadway.

**P03** (c) (1) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of
Part 2 of the Penal Code, shall not stop a pedestrian for a violation of subdivision (b) unless a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power.

**P04** (2) This subdivision does not relieve a pedestrian from the duty of using due care for their safety.

**P05** (3) This subdivision does not relieve a driver of a vehicle from the duty of exercising due care for the safety of any pedestrian within the roadway.
-/

/-!
## Choices made where the text is open

- Does "stop a pedestrian for a violation" bar only stops for (b), so an officer could stop for other reasons? Modelled only the (b) stop; officerMayStop requires a violation of (b).
- Whether `officerMayStop` should return 0 or 1 when `isPeaceOfficer` is false; P03 only limits stops made by peace officers.
- Whether an officer "may stop" a pedestrian who did not actually violate (b) (for example, the pedestrian did not enter) when there is danger; the function speaks only of stops "for a violation".
-/

/-!
## Points a checker marked as unclear or missing

- steady vs. flashing yellow is folded into the Signal enum. A flashing yellow can only be entered as 'other', which correctly gives no violation.
- The due-care duties in P04/P05 are not modelled. They are savings clauses and change no output of these functions.
-/

namespace CaliforniaLaw.VEH.S21452

/-- Kind of signal shown. -/
inductive Signal where
  /-- Steady circular yellow (P01, P02). -/
  | steadyYellowCircle
  /-- Yellow arrow (P01, P02). -/
  | yellowArrow
  /-- Any other signal. -/
  | other
  deriving DecidableEq, Repr

/-- One pedestrian facing a signal (VEH 21452). -/
structure Case where
  /-- The signal the pedestrian is facing (P02). -/
  signal : Signal := Signal.other
  /-- A pedestrian control signal under Section 21456 directs the pedestrian otherwise (P02). -/
  directedOtherwiseByPedestrianSignal : Bool := false
  /-- The pedestrian entered the roadway while facing the signal (P02). -/
  enteredRoadway : Bool := false
  /-- The person who would make the stop is a peace officer under Penal Code Section 830 et seq. (P03). -/
  isPeaceOfficer : Bool := false
  /-- A reasonably careful person would realize there is an immediate danger of a collision with a
  moving vehicle or other device moving exclusively by human power (P03). A single yes/no judgment. -/
  immediateDangerOfCollision : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the pedestrian violated subdivision (b) (faced a yellow, not otherwise directed, and entered
the roadway), else 0. Does NOT cover due care duties. -/
-- "A pedestrian facing a steady circular yellow or a yellow arrow signal, unless otherwise directed
-- by a pedestrian control signal as provided in Section 21456, ... shall not enter the roadway."
-- The "unless" attaches to the whole prohibition.
def pedestrianViolated (c : Case) : Nat :=
  let yellow := c.signal == Signal.steadyYellowCircle || c.signal == Signal.yellowArrow
  if yellow && !c.directedOtherwiseByPedestrianSignal && c.enteredRoadway then 1 else 0

/-- 1 if a peace officer may stop the pedestrian for a violation of subdivision (b), else 0. -/
-- "A peace officer ... shall not stop a pedestrian for a violation of subdivision (b) unless a
-- reasonably careful person would realize there is an immediate danger of a collision ..."
-- Plainest reading: a stop for the violation needs the violation, an officer, and the danger.
def officerMayStop (c : Case) : Nat :=
  if pedestrianViolated c == 1 && c.isPeaceOfficer && c.immediateDangerOfCollision then 1 else 0

#guard pedestrianViolated { signal := Signal.steadyYellowCircle, enteredRoadway := true } == 1
#guard pedestrianViolated { signal := Signal.yellowArrow, enteredRoadway := true } == 1
#guard pedestrianViolated { signal := Signal.other, enteredRoadway := true } == 0
#guard pedestrianViolated { signal := Signal.yellowArrow, enteredRoadway := false } == 0
#guard pedestrianViolated { signal := Signal.yellowArrow, enteredRoadway := true, directedOtherwiseByPedestrianSignal := true } == 0
#guard officerMayStop { signal := Signal.yellowArrow, enteredRoadway := true, isPeaceOfficer := true, immediateDangerOfCollision := true } == 1
#guard officerMayStop { signal := Signal.yellowArrow, enteredRoadway := true, isPeaceOfficer := true, immediateDangerOfCollision := false } == 0
#guard officerMayStop { signal := Signal.yellowArrow, enteredRoadway := true, isPeaceOfficer := false, immediateDangerOfCollision := true } == 0
#guard officerMayStop { signal := Signal.other, enteredRoadway := true, isPeaceOfficer := true, immediateDangerOfCollision := true } == 0
#guard officerMayStop {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- circular yellow, entered (P02): facing steady circular yellow shall not enter the roadway
#guard (pedestrianViolated {signal := Signal.steadyYellowCircle, enteredRoadway := true} == 1)

-- yellow arrow, entered (P02): yellow arrow also covered
#guard (pedestrianViolated {signal := Signal.yellowArrow, enteredRoadway := true} == 1)

-- circular yellow, did not enter (P02): only entering is prohibited
#guard (pedestrianViolated {signal := Signal.steadyYellowCircle, enteredRoadway := false} == 0)

-- other signal, entered (P02): (b) only applies to yellow signals
#guard (pedestrianViolated {signal := Signal.other, enteredRoadway := true} == 0)

-- yellow but pedestrian signal directs otherwise (P02): unless otherwise directed by a pedestrian control signal
#guard (pedestrianViolated {signal := Signal.steadyYellowCircle, enteredRoadway := true, directedOtherwiseByPedestrianSignal := true} == 0)

-- yellow arrow, directed otherwise (P02): exception applies to arrow too
#guard (pedestrianViolated {signal := Signal.yellowArrow, enteredRoadway := true, directedOtherwiseByPedestrianSignal := true} == 0)

-- officer stop, violation and danger (P02 P03): danger exception to the stop bar
#guard (officerMayStop {signal := Signal.steadyYellowCircle, enteredRoadway := true, isPeaceOfficer := true, immediateDangerOfCollision := true} == 1)

-- officer stop, violation without danger (P02 P03): shall not stop unless immediate danger
#guard (officerMayStop {signal := Signal.steadyYellowCircle, enteredRoadway := true, isPeaceOfficer := true, immediateDangerOfCollision := false} == 0)

-- officer stop, arrow violation and danger (P02 P03): arrow violation with danger
#guard (officerMayStop {signal := Signal.yellowArrow, enteredRoadway := true, isPeaceOfficer := true, immediateDangerOfCollision := true} == 1)

-- officer stop, arrow violation no danger (P02 P03): no danger, no stop
#guard (officerMayStop {signal := Signal.yellowArrow, enteredRoadway := true, isPeaceOfficer := true} == 0)

-- officer stop, directed otherwise, danger (P02 P03): no violation of (b) to stop for
#guard (officerMayStop {signal := Signal.steadyYellowCircle, enteredRoadway := true, directedOtherwiseByPedestrianSignal := true, isPeaceOfficer := true, immediateDangerOfCollision := true} == 0)

-- officer stop, other signal, danger (P02 P03): no violation of (b)
#guard (officerMayStop {signal := Signal.other, enteredRoadway := true, isPeaceOfficer := true, immediateDangerOfCollision := true} == 0)

-- violation unaffected by danger flag (P02 P04): (c) limits stops, not the violation itself
#guard (pedestrianViolated {signal := Signal.steadyYellowCircle, enteredRoadway := true, isPeaceOfficer := true, immediateDangerOfCollision := false} == 1)

end CaliforniaLaw.VEH.S21452
