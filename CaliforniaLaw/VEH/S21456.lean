/-!
# Vehicle Code § 21456

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 4.6 (AB 2147, 2021-22 session). In force from 2024-01-01.

**P01** (a) If a pedestrian control signal showing the words “WALK” or “WAIT” or “DON’T WALK” or other approved symbol is in place, the signal shall indicate as follows:

**P02** (1) A “WALK” or approved “Walking Person” symbol means a pedestrian facing the signal may proceed across the roadway in the direction of the signal, but shall yield the right-of-way to vehicles lawfully within the intersection at the time that signal is first shown.

**P03** Except as otherwise directed by a bicycle control signal described in Section 21456.3, the operator of a bicycle facing a pedestrian control signal displaying a “WALK” or approved “Walking Person” symbol may proceed across the roadway in the direction of the signal, but shall yield the right-of-way to any vehicles or
pedestrians lawfully within the intersection.

**P04** (2) A flashing “DON’T WALK” or “WAIT” or approved “Upraised Hand” symbol with a “countdown” signal indicating the time remaining for a pedestrian to cross the roadway means a pedestrian facing the signal may start to cross the roadway in the direction of the signal, but must complete the crossing prior to the display of the steady “DON’T WALK” or “WAIT” or approved “Upraised Hand” symbol when the “countdown” ends.

**P05** (3) A steady “DON’T WALK” or “WAIT” or approved “Upraised Hand” symbol or a flashing “DON’T WALK” or “WAIT” or approved “Upraised Hand” without a “countdown” signal indicating the time remaining for a pedestrian to cross the roadway means a pedestrian facing the signal shall not start to cross the roadway in the direction of the signal, but any pedestrian who started the crossing during the display of the “WALK” or approved
“Walking Person” symbol and who has partially completed crossing shall proceed to a sidewalk or safety zone or otherwise leave the roadway while the steady “WAIT” or “DON’T WALK” or approved “Upraised Hand” symbol is showing.

**P06** (b) (1) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, shall not stop a pedestrian for a violation of this section unless a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power.

**P07** (2) This subdivision does not relieve a pedestrian from the duty of using due care for their safety.

**P08** (3) This subdivision does not relieve a driver of a vehicle from the duty of exercising due care for the safety of any pedestrian
within the roadway.

**P09** (c) This section shall become operative on January 1, 2024.
-/

/-!
## Choices made where the text is open

- A bicyclist's permission is stated only for WALK (P03). For flashing or steady DON'T WALK the text addresses pedestrians only; I treated a bicyclist as having no permission to start then. Confirm.
- P02 asks pedestrians to yield to vehicles lawfully within the intersection "at the time that signal is first shown", while P03 asks bicyclists to yield to vehicles or pedestrians lawfully within the intersection (no time stated). I used the two header fields as given; is the bicyclist's test meant to be the same moment?
- The duty in P04 to finish crossing before the countdown ends, and the duty in P05 to leave the roadway for someone who started on WALK, are not returned by any of the three functions (they only answer start / yield / officer stop). Is a separate function wanted?
- A bicyclist directed otherwise by a bicycle control signal: I took the yield duty of P03 as not applying either. The "Except as otherwise directed" could be read as attaching only to "may proceed".
- P06 protects "a pedestrian"; I returned false for a bicyclist in officerMayStopPedestrian.
- Header: no field for a pedestrian who started on WALK and is partly across when the display changes, for yielding purposes; I treated "crossing on WALK" as the display now being WALK.
- Bicyclist facing WALK when a bicycle control signal directs otherwise: the section does not say what the bicycle signal directs (proceed or stop), so mayStartCrossing / mustYieldRightOfWay are not forced.
- Bicyclist facing a flashing or steady DON'T WALK: P04 and P05 speak only of pedestrians.
- Bicyclist on WALK where a vehicle was in the intersection when WALK was first shown but not now: P03 gives no time reference for "lawfully within".
- officerMayStopPedestrian when the road user is a bicyclist: P06 only speaks of stopping a pedestrian.
-/

/-!
## Points a checker marked as unclear or missing

- P03 gives a bicyclist permission only on WALK; the code returns false for a bicyclist on any other display. The section says nothing about bicyclists on other displays, so this is a fair reading.
- officerMayStopPedestrian does not check that a violation occurred; its doc says so. That fits the P06 wording 'shall not stop ... unless'.
- P09 makes the section operative only from 2024-01-01; Case has no date field, so a situation before that date gets the same answers.
- P05's duty of a pedestrian who started on WALK and partially crossed to proceed to a sidewalk or safety zone is not modelled by any function (startedCrossingDuringWalk is unused).
-/

namespace CaliforniaLaw.VEH.S21456

/-- Who is facing the pedestrian control signal (P02, P03). -/
inductive RoadUser where
  /-- A pedestrian (P02, P04, P05). -/
  | pedestrian
  /-- The operator of a bicycle (P03). -/
  | bicyclist
  deriving DecidableEq, Repr

/-- What the pedestrian control signal facing the person currently shows (P02-P05). -/
inductive SignalDisplay where
  /-- "WALK" or approved "Walking Person" symbol (P02, P03). -/
  | walk
  /-- Flashing "DON'T WALK"/"WAIT"/"Upraised Hand" WITH a countdown showing time remaining (P04). -/
  | flashingWithCountdown
  /-- Flashing "DON'T WALK"/"WAIT"/"Upraised Hand" WITHOUT a countdown (P05). -/
  | flashingWithoutCountdown
  /-- Steady "DON'T WALK"/"WAIT"/"Upraised Hand" (P05). -/
  | steadyDontWalk
  deriving DecidableEq, Repr

/-- One situation at a pedestrian control signal (Veh. Code 21456, operative 2024-01-01). -/
structure Case where
  /-- Whether the person is a pedestrian or a bicycle operator (P02, P03). -/
  roadUser : RoadUser := .pedestrian
  /-- The signal display the person faces (P02-P05). -/
  signal : SignalDisplay := .walk
  /-- True if a bicycle control signal (Section 21456.3) directs the bicyclist otherwise (P03). -/
  bicycleSignalDirectsOtherwise : Bool := false
  /-- True if the person started crossing during the WALK display (P05). -/
  startedCrossingDuringWalk : Bool := false
  /-- True if a vehicle was lawfully within the intersection at the time the WALK signal was first shown (P02). -/
  vehicleLawfullyInIntersectionWhenWalkFirstShown : Bool := false
  /-- True if a vehicle is lawfully within the intersection now (P03, bicyclist). -/
  vehicleLawfullyInIntersectionNow : Bool := false
  /-- True if a pedestrian is lawfully within the intersection now (P03, bicyclist). -/
  pedestrianLawfullyInIntersectionNow : Bool := false
  /-- True if a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power (P06). One yes/no field; a judgment. -/
  immediateDangerOfCollision : Bool := false
  deriving DecidableEq, Repr

/-- True if the person facing the signal may start to cross the roadway in the direction of the signal (P02-P05). Does NOT cover yielding, or the duty of due care (P07, P08). -/
-- P02: "A 'WALK' ... symbol means a pedestrian facing the signal may proceed across the roadway".
-- P03: "Except as otherwise directed by a bicycle control signal ..., the operator of a bicycle facing
--       a pedestrian control signal displaying a 'WALK' ... symbol may proceed across the roadway".
-- P04: "A flashing 'DON'T WALK' ... with a 'countdown' ... means a pedestrian facing the signal may
--       start to cross the roadway".
-- P05: "A steady 'DON'T WALK' ... or a flashing ... without a 'countdown' ... means a pedestrian
--       facing the signal shall not start to cross the roadway".
-- Reading: the statute gives a bicyclist permission only on WALK; on any other display a bicyclist
-- gets no permission here, so false (see the open points above).
def mayStartCrossing (c : Case) : Bool :=
  match c.roadUser with
  | .pedestrian =>
    (match c.signal with
      | .walk => true
      | .flashingWithCountdown => true
      | .flashingWithoutCountdown => false
      | .steadyDontWalk => false)
  | .bicyclist =>
    (match c.signal with
      | .walk => !c.bicycleSignalDirectsOtherwise
      | .flashingWithCountdown => false
      | .flashingWithoutCountdown => false
      | .steadyDontWalk => false)

/-- True if the person must yield the right-of-way to vehicles (and for a bicyclist, also pedestrians) lawfully within the intersection when crossing on WALK (P02, P03). False if the person is not crossing on a WALK display. Does NOT cover due care. -/
-- P02: "shall yield the right-of-way to vehicles lawfully within the intersection at the time that
--       signal is first shown."
-- P03: "shall yield the right-of-way to any vehicles or pedestrians lawfully within the intersection."
-- Reading: "crossing on WALK" means the display now is WALK; a bicyclist directed otherwise by a
-- bicycle control signal is outside this rule.
def mustYieldRightOfWay (c : Case) : Bool :=
  match c.roadUser with
  | .pedestrian =>
    (match c.signal with
      | .walk => c.vehicleLawfullyInIntersectionWhenWalkFirstShown
      | .flashingWithCountdown => false
      | .flashingWithoutCountdown => false
      | .steadyDontWalk => false)
  | .bicyclist =>
    (match c.signal with
      | .walk =>
        (!c.bicycleSignalDirectsOtherwise) &&
          (c.vehicleLawfullyInIntersectionNow || c.pedestrianLawfullyInIntersectionNow)
      | .flashingWithCountdown => false
      | .flashingWithoutCountdown => false
      | .steadyDontWalk => false)

/-- True if a peace officer may stop a pedestrian for a violation of this section (P06). Does NOT cover whether a violation occurred. -/
-- "A peace officer ... shall not stop a pedestrian for a violation of this section unless a
-- reasonably careful person would realize there is an immediate danger of a collision with a moving
-- vehicle or other device moving exclusively by human power."
-- Applies to pedestrians only; a bicyclist is not a "pedestrian" here, so false.
def officerMayStopPedestrian (c : Case) : Bool :=
  (c.roadUser == RoadUser.pedestrian) && c.immediateDangerOfCollision

-- Tests
#guard mayStartCrossing {} == true
#guard mayStartCrossing { signal := .flashingWithCountdown } == true
#guard mayStartCrossing { signal := .flashingWithoutCountdown } == false
#guard mayStartCrossing { signal := .steadyDontWalk, startedCrossingDuringWalk := true } == false
#guard mayStartCrossing { roadUser := .bicyclist } == true
#guard mayStartCrossing { roadUser := .bicyclist, bicycleSignalDirectsOtherwise := true } == false
#guard mayStartCrossing { roadUser := .bicyclist, signal := .flashingWithCountdown } == false
#guard mustYieldRightOfWay { vehicleLawfullyInIntersectionWhenWalkFirstShown := true } == true
#guard mustYieldRightOfWay { vehicleLawfullyInIntersectionNow := true } == false
#guard mustYieldRightOfWay { signal := .steadyDontWalk, vehicleLawfullyInIntersectionWhenWalkFirstShown := true } == false
#guard mustYieldRightOfWay { roadUser := .bicyclist, pedestrianLawfullyInIntersectionNow := true } == true
#guard mustYieldRightOfWay { roadUser := .bicyclist } == false
#guard mustYieldRightOfWay { roadUser := .bicyclist, vehicleLawfullyInIntersectionNow := true, bicycleSignalDirectsOtherwise := true } == false
#guard officerMayStopPedestrian { immediateDangerOfCollision := true } == true
#guard officerMayStopPedestrian { immediateDangerOfCollision := false } == false
#guard officerMayStopPedestrian { roadUser := .bicyclist, immediateDangerOfCollision := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- pedestrian on WALK may start (P01 P02): WALK means pedestrian may proceed
#guard (mayStartCrossing {roadUser := .pedestrian, signal := .walk} == true)

-- bicyclist on WALK, no bicycle signal (P03): bicycle operator facing WALK may proceed
#guard (mayStartCrossing {roadUser := .bicyclist, signal := .walk} == true)

-- pedestrian flashing with countdown may start (P04): flashing with countdown: may start to cross
#guard (mayStartCrossing {roadUser := .pedestrian, signal := .flashingWithCountdown} == true)

-- pedestrian flashing without countdown may not start (P05): flashing without countdown: shall not start
#guard (mayStartCrossing {roadUser := .pedestrian, signal := .flashingWithoutCountdown} == false)

-- pedestrian steady DON'T WALK may not start (P05): steady: shall not start
#guard (mayStartCrossing {roadUser := .pedestrian, signal := .steadyDontWalk} == false)

-- steady, started during WALK still may not start (P05): such a pedestrian must leave the roadway; no permission to start
#guard (mayStartCrossing {roadUser := .pedestrian, signal := .steadyDontWalk, startedCrossingDuringWalk := true} == false)

-- pedestrian WALK, vehicle in intersection when WALK first shown (P02): must yield to vehicles lawfully within when signal first shown
#guard (mustYieldRightOfWay {roadUser := .pedestrian, signal := .walk, vehicleLawfullyInIntersectionWhenWalkFirstShown := true} == true)

-- pedestrian WALK, no vehicle (P02): no vehicle to yield to
#guard (mustYieldRightOfWay {roadUser := .pedestrian, signal := .walk} == false)

-- pedestrian WALK, vehicle only entered later (P02): pedestrian duty is tied to vehicles there when WALK first shown
#guard (mustYieldRightOfWay {roadUser := .pedestrian, signal := .walk, vehicleLawfullyInIntersectionNow := true} == false)

-- bicyclist WALK, pedestrian in intersection (P03): bicyclist yields to pedestrians lawfully within
#guard (mustYieldRightOfWay {roadUser := .bicyclist, signal := .walk, pedestrianLawfullyInIntersectionNow := true} == true)

-- bicyclist WALK, vehicle in intersection (P03): bicyclist yields to vehicles lawfully within
#guard (mustYieldRightOfWay {roadUser := .bicyclist, signal := .walk, vehicleLawfullyInIntersectionNow := true} == true)

-- bicyclist WALK, nobody in intersection (P03): no one to yield to
#guard (mustYieldRightOfWay {roadUser := .bicyclist, signal := .walk} == false)

-- pedestrian steady, not on WALK (P02 P05): function false when not crossing on WALK
#guard (mustYieldRightOfWay {roadUser := .pedestrian, signal := .steadyDontWalk, vehicleLawfullyInIntersectionWhenWalkFirstShown := true} == false)

-- officer stop with immediate danger (P06): stop allowed when reasonably careful person would realize immediate danger
#guard (officerMayStopPedestrian {roadUser := .pedestrian, signal := .steadyDontWalk, immediateDangerOfCollision := true} == true)

-- officer stop without immediate danger (P06): shall not stop unless immediate danger
#guard (officerMayStopPedestrian {roadUser := .pedestrian, signal := .steadyDontWalk, immediateDangerOfCollision := false} == false)

end CaliforniaLaw.VEH.S21456
