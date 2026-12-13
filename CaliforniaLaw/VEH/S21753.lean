/-!
# Vehicle Code § 21753

Status: **passed**

## The law

Stats. 1999, Ch. 724, Sec. 40 (AB 1650, 1999-00 session). In force from 2000-01-01.

**P01** Except when passing on the right is permitted, the driver of an overtaken vehicle shall safely move to the right-hand side of the highway in favor of the overtaking vehicle after an audible signal or a momentary flash of headlights by the overtaking vehicle, and shall not increase the speed of his or her vehicle until completely passed by the overtaking vehicle.

**P02** This section does not require the driver of an overtaken vehicle to drive on the shoulder of the highway in order to allow the overtaking vehicle to pass.
-/

/-!
## Choices made where the text is open

- Does "Except when passing on the right is permitted" also lift the speed restriction, or only the duty to move right? Plainest reading: it applies to the whole sentence.
- Does the duty to move right (and the speed ban) require a signal? Read as: the speed ban requires a signal since the header says so; the move-right duty also arises only after a signal.
- Whether the duty to move right ends once the vehicle is completely passed is not stated; the rule ignores that fact.
- Whether the ban on increasing speed applies when no audible signal or headlight flash was given: the speed clause is joined to the signal-triggered duty but could be read as standing alone.
- Whether the duty to move right still exists once the overtaking vehicle has completely passed.
-/

/-!
## Points a checker marked as unclear or missing

- The code makes the no-speed-increase duty depend on a signal having been given and on passing on the right not being permitted. The sentence structure in P01 supports that, so it is a fair reading.
- P02 is modeled as removing the duty to move right only when moving right would require using the shoulder. That is a fair reading of 'does not require ... to drive on the shoulder'.
-/

namespace CaliforniaLaw.VEH.S21753

/-- Facts about one overtaking situation. -/
structure Case where
  /-- True if passing on the right is permitted in this situation (P01 exception). -/
  passingOnRightPermitted : Bool := false
  /-- True if the overtaking vehicle gave an audible signal or a momentary flash of headlights (P01). -/
  signalGiven : Bool := false
  /-- True if the overtaking vehicle has been completely passed (P01). -/
  completelyPassed : Bool := false
  /-- True if the only way to move right would be driving on the shoulder (P02). -/
  onlyByDrivingOnShoulder : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver of the overtaken vehicle must safely move to the right-hand side of the highway for the overtaking vehicle. Does NOT cover the speed rule or safety judgments. -/
-- P01: "Except when passing on the right is permitted, the driver of an overtaken vehicle shall
-- safely move to the right-hand side ... after an audible signal or a momentary flash of headlights"
-- P02: "does not require the driver ... to drive on the shoulder"
def mustMoveRight (c : Case) : Bool :=
  !c.passingOnRightPermitted && c.signalGiven && !c.onlyByDrivingOnShoulder

/-- True if the overtaken driver is forbidden to increase speed (signal given, not yet completely passed, passing on right not permitted). -/
-- P01: "shall not increase the speed of his or her vehicle until completely passed"
-- Reading: the "Except" opening applies to the whole sentence, so also to the speed rule.
def mustNotSpeedUp (c : Case) : Bool :=
  !c.passingOnRightPermitted && c.signalGiven && !c.completelyPassed

#guard mustMoveRight { signalGiven := true }
#guard !mustMoveRight { signalGiven := false }
#guard !mustMoveRight { signalGiven := true, passingOnRightPermitted := true }
#guard !mustMoveRight { signalGiven := true, onlyByDrivingOnShoulder := true }
#guard mustNotSpeedUp { signalGiven := true }
#guard !mustNotSpeedUp { signalGiven := true, completelyPassed := true }
#guard !mustNotSpeedUp { signalGiven := false }
#guard !mustNotSpeedUp { signalGiven := true, passingOnRightPermitted := true }
#guard mustNotSpeedUp { signalGiven := true, onlyByDrivingOnShoulder := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- signal given, must move right (P01): after an audible signal or flash the overtaken driver moves right
#guard (mustMoveRight {signalGiven := true} == true)

-- no signal (P01): duty arises after a signal
#guard (mustMoveRight {signalGiven := false} == false)

-- signal but passing on right permitted (P01): exception when passing on right is permitted
#guard (mustMoveRight {signalGiven := true, passingOnRightPermitted := true} == false)

-- signal but only by shoulder (P01 P02): not required to drive on shoulder
#guard (mustMoveRight {signalGiven := true, onlyByDrivingOnShoulder := true} == false)

-- shoulder and right permitted (P01 P02): both exceptions
#guard (mustMoveRight {signalGiven := true, onlyByDrivingOnShoulder := true, passingOnRightPermitted := true} == false)

-- no signal, no exceptions (P01): no signal
#guard (mustMoveRight {} == false)

-- speed: signal, not yet passed (P01): shall not increase speed until completely passed
#guard (mustNotSpeedUp {signalGiven := true, completelyPassed := false} == true)

-- speed: completely passed (P01): restriction ends when completely passed
#guard (mustNotSpeedUp {signalGiven := true, completelyPassed := true} == false)

-- speed: passing on right permitted (P01): whole rule excepted when passing on right permitted
#guard (mustNotSpeedUp {signalGiven := true, passingOnRightPermitted := true} == false)

-- speed: shoulder only still no speeding up (P01 P02): P02 only relieves shoulder driving, not the speed rule
#guard (mustNotSpeedUp {signalGiven := true, onlyByDrivingOnShoulder := true} == true)

-- speed: passed and right permitted (P01): both end the restriction
#guard (mustNotSpeedUp {signalGiven := true, completelyPassed := true, passingOnRightPermitted := true} == false)

-- move right not affected by shoulder flag false (P01 P02): can move right without shoulder
#guard (mustMoveRight {signalGiven := true, onlyByDrivingOnShoulder := false, passingOnRightPermitted := false} == true)

end CaliforniaLaw.VEH.S21753
