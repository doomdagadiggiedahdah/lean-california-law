/-!
# Vehicle Code § 21455

Status: **passed**

## The law

Stats. 2017, Ch. 555, Sec. 1 (AB 1094, 2017-18 session). In force from 2018-01-01.

**P01** If an official traffic control signal is erected and maintained at a place other than an intersection, including a freeway or highway on ramp, this article applies, except those provisions that by their nature can have no application.

**P02** A stop required shall be made at a sign, crosswalk, or limit line indicating where the stop shall be made, but, in the absence of that sign or marking, the stop shall be made at the signal.
-/

/-!
## Choices made where the text is open

- If several markings exist (sign, crosswalk, limit line) at different spots, which one governs? Modelled only that some marking exists.
- Does "this article applies" at an intersection signal come from other sections? Modelled as notCovered by this section.
-/

/-!
## Points a checker marked as unclear or missing

- The 'except those provisions that by their nature can have no application' clause is not modelled. It affects which article provisions apply, not the stop place.
-/

namespace CaliforniaLaw.VEH.S21455

/-- A traffic signal situation (P01-P02). -/
structure Case where
  /-- An official traffic control signal is erected and maintained at the place (P01). -/
  signalErectedAndMaintained : Bool := false
  /-- The place is an intersection. P01 covers places OTHER than intersections (including freeway or highway on ramps). -/
  placeIsIntersection : Bool := false
  /-- A sign indicates where the stop shall be made (P02). -/
  hasStopSign : Bool := false
  /-- A crosswalk indicates where the stop shall be made (P02). -/
  hasCrosswalkIndicatingStop : Bool := false
  /-- A limit line indicates where the stop shall be made (P02). -/
  hasLimitLine : Bool := false
  deriving DecidableEq, Repr

/-- Where a required stop must be made. -/
inductive StopPlace where
  /-- Article does not apply by this section (no signal, or the place is an intersection which this section does not address). -/
  | notCovered
  /-- Stop at the sign, crosswalk, or limit line (P02). -/
  | atMarking
  /-- No sign or marking: stop at the signal (P02). -/
  | atSignal
  deriving DecidableEq, Repr

/-- For a signal at a place other than an intersection (P01): where the required stop is made (P02).
Does not say whether a stop is required at a given moment (signal phase). -/
-- P01: "If an official traffic control signal is erected and maintained at a place other than an
-- intersection, including a freeway or highway on ramp, this article applies".
-- P02: "A stop required shall be made at a sign, crosswalk, or limit line indicating where the stop
-- shall be made, but, in the absence of that sign or marking, the stop shall be made at the signal."
def stopPlace (c : Case) : StopPlace :=
  if c.signalErectedAndMaintained && !c.placeIsIntersection then
    if c.hasStopSign || c.hasCrosswalkIndicatingStop || c.hasLimitLine then StopPlace.atMarking
    else StopPlace.atSignal
  else StopPlace.notCovered

#guard stopPlace {} == StopPlace.notCovered
#guard stopPlace { signalErectedAndMaintained := true } == StopPlace.atSignal
#guard stopPlace { signalErectedAndMaintained := true, placeIsIntersection := true } == StopPlace.notCovered
#guard stopPlace { placeIsIntersection := false, hasLimitLine := true } == StopPlace.notCovered
#guard stopPlace { signalErectedAndMaintained := true, hasStopSign := true } == StopPlace.atMarking
#guard stopPlace { signalErectedAndMaintained := true, hasCrosswalkIndicatingStop := true } == StopPlace.atMarking
#guard stopPlace { signalErectedAndMaintained := true, hasLimitLine := true } == StopPlace.atMarking
#guard stopPlace { signalErectedAndMaintained := true, placeIsIntersection := true, hasLimitLine := true } == StopPlace.notCovered

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no signal (P01): section applies only where a signal is erected and maintained
#guard (stopPlace {signalErectedAndMaintained := false, placeIsIntersection := false, hasLimitLine := true} == StopPlace.notCovered)

-- signal at intersection (P01): section covers places other than intersections
#guard (stopPlace {signalErectedAndMaintained := true, placeIsIntersection := true, hasLimitLine := true} == StopPlace.notCovered)

-- signal at intersection, no marking (P01): intersection not covered
#guard (stopPlace {signalErectedAndMaintained := true, placeIsIntersection := true} == StopPlace.notCovered)

-- nothing at all (P01): no signal
#guard (stopPlace {} == StopPlace.notCovered)

-- non-intersection, sign (P01 P02): stop at the sign
#guard (stopPlace {signalErectedAndMaintained := true, hasStopSign := true} == StopPlace.atMarking)

-- non-intersection, crosswalk (P01 P02): stop at the crosswalk
#guard (stopPlace {signalErectedAndMaintained := true, hasCrosswalkIndicatingStop := true} == StopPlace.atMarking)

-- non-intersection, limit line (P01 P02): stop at the limit line
#guard (stopPlace {signalErectedAndMaintained := true, hasLimitLine := true} == StopPlace.atMarking)

-- non-intersection, all markings (P01 P02): markings present
#guard (stopPlace {signalErectedAndMaintained := true, hasStopSign := true, hasCrosswalkIndicatingStop := true, hasLimitLine := true} == StopPlace.atMarking)

-- non-intersection, crosswalk and limit line (P01 P02): markings present
#guard (stopPlace {signalErectedAndMaintained := true, hasCrosswalkIndicatingStop := true, hasLimitLine := true} == StopPlace.atMarking)

-- non-intersection, no markings (P01 P02): absent sign or marking, stop at the signal
#guard (stopPlace {signalErectedAndMaintained := true} == StopPlace.atSignal)

-- non-intersection explicit false flags (P01 P02): no sign or marking
#guard (stopPlace {signalErectedAndMaintained := true, placeIsIntersection := false, hasStopSign := false, hasCrosswalkIndicatingStop := false, hasLimitLine := false} == StopPlace.atSignal)

-- no signal, no markings (P01): no signal erected
#guard (stopPlace {placeIsIntersection := false} == StopPlace.notCovered)

end CaliforniaLaw.VEH.S21455
