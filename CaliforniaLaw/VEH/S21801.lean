/-!
# Vehicle Code § 21801

Status: **passed**

## The law

Stats. 1993, Ch. 272, Sec. 40 (AB 301, 1993-94 session). In force from 1993-08-02.

**P01** (a) The driver of a vehicle intending to turn to the left or to complete a U-turn upon a highway, or to turn left into public or private property, or an alley, shall yield the right-of-way to all vehicles approaching from the opposite direction which are close enough to constitute a hazard at any time during the turning movement, and shall continue to yield the right-of-way to the approaching vehicles until the left turn or U-turn can be made with reasonable safety.

**P02** (b) A driver having yielded as prescribed in subdivision (a), and having given a signal when and as required by this code, may turn left or complete a U-turn, and the drivers of vehicles approaching the intersection or the entrance to the property or alley from the opposite direction shall yield the right-of-way to the turning vehicle.
-/

/-!
## Choices made where the text is open

- P02: Does the oncoming drivers' duty to yield cover every vehicle approaching from the opposite direction, or only those that are a hazard? I counted every one approaching the intersection or entrance from the opposite direction.
- P02: If no signal is required, I treat the signal condition as met (even if signalGivenAsRequired is false). Please confirm.
- P02: "may turn" is permission; I assumed the oncoming duty applies only once the turner has yielded and signaled, and the turn kind is one of the four in P01.
- P02 says "turn left or complete a U-turn" while P01 also covers left turns into property or alley; I assumed P02 covers all four turn kinds.
- P01: "continue to yield ... until the turn can be made with reasonable safety" is a reasonable-safety judgement left to the fact-finder; the header gives only the hazard flag, so this is not modelled separately.
- Header: no missing facts found.
- `signalRequired := false` with `signalGivenAsRequired := false`: the header says the flag should be true when no signal is required, so this combination contradicts itself. The section doesn't say whether (b) applies, so it is left out.
- Whether "having yielded as prescribed in subdivision (a)" is met when there were no hazardous vehicles to yield to, but `turnerYielded` is false. The section doesn't say whether yielding to nobody counts as having yielded.
-/

/-!
## Points a checker marked as unclear or missing

- P02 refers to vehicles 'approaching the intersection or the entrance to the property or alley'. For a mid-block U-turn there may be no intersection or entrance. The code leaves this to the caller-set flag approachingIntersectionOrEntrance, which is a fair choice.
- once P02's conditions hold, a vehicle can be counted both in turnerYieldCount (it is a hazard) and in oncomingYieldCount. The text sets P02's duty with no hazard limit, and the code follows that plain reading. P01's 'until reasonable safety' clause is what resolves the overlap in practice, and the model cannot express it (see the first GAP).
- P01's duty 'shall continue to yield ... until the left turn or U-turn can be made with reasonable safety' is temporal. The Case model is a single snapshot and cannot express when the duty ends. This does not change the count of vehicles owed the duty at a given moment.
- turnerYielded is a raw input, not derived from the oncoming list. Nothing ties it to P01. For example, with no hazard vehicles the turner has yielded 'as prescribed' vacuously, but a caller can still set turnerYielded := false and get oncomingYieldCount = 0. This is an input-consistency issue, not a wrong rule.
-/

namespace CaliforniaLaw.VEH.S21801

/-- Kind of turning movement the driver intends or is making (P01, P02). -/
inductive TurnKind where
  /-- A left turn upon a highway (P01). -/
  | leftOnHighway
  /-- A U-turn upon a highway (P01). -/
  | uTurn
  /-- A left turn into public or private property (P01). -/
  | leftIntoProperty
  /-- A left turn into an alley (P01). -/
  | leftIntoAlley
  /-- Any other movement, such as a right turn or going straight; the section does not apply (P01). -/
  | other
  deriving DecidableEq, Repr

/-- One vehicle approaching from the direction opposite to the turning driver (P01, P02). -/
structure OncomingVehicle where
  /-- True if this vehicle is approaching from the opposite direction to the turning vehicle (P01). -/
  fromOppositeDirection : Bool := true
  /-- True if this vehicle is close enough to constitute a hazard at ANY time during the turning
      movement (not only at its start) (P01). -/
  hazardAtAnyTimeDuringTurn : Bool := false
  /-- True if this vehicle is approaching the intersection or the entrance to the property or
      alley that the turner is turning at (P02). -/
  approachingIntersectionOrEntrance : Bool := true
  deriving DecidableEq, Repr

/-- The situation of one turning driver and the vehicles approaching from the opposite direction. -/
structure Case where
  /-- The kind of turning movement the driver intends or is making (P01). -/
  turn : TurnKind := TurnKind.leftOnHighway
  /-- True if the driver has in fact yielded the right-of-way to every oncoming vehicle that
      was a hazard, as subdivision (a) prescribes (P02). -/
  turnerYielded : Bool := false
  /-- True if some other provision of this code requires the turner to signal for this turn
      (decided by another section, not by this one) (P02). -/
  signalRequired : Bool := true
  /-- True if the turner gave the signal when and as required by this code; if no signal is
      required, this is true when the turner did what the code demanded, i.e. nothing (P02). -/
  signalGivenAsRequired : Bool := false
  /-- All vehicles approaching from the opposite direction, one entry each (P01, P02). -/
  oncoming : List OncomingVehicle := []
  deriving DecidableEq, Repr

/-- Helper: the section applies only to the four turn kinds named in P01. -/
def isTurnKind (t : TurnKind) : Bool :=
  match t with
  | TurnKind.other => false
  | _ => true

/-- Helper: a vehicle from the opposite direction that is a hazard at any time during the turn. -/
def hazardToTurner (v : OncomingVehicle) : Bool :=
  v.fromOppositeDirection && v.hazardAtAnyTimeDuringTurn

/-- Helper: signal condition of P02. If no signal is required, nothing is owed
    (plainest reading), so the condition holds. -/
def signalOk (c : Case) : Bool :=
  !c.signalRequired || c.signalGivenAsRequired

/-- Number of oncoming vehicles (entries of `c.oncoming`) to which the turning driver must yield
    the right-of-way under subdivision (a): those from the opposite direction that are a hazard
    at any time during the turn, when the turn is a left turn, U-turn, or left turn into property
    or alley. Unit: vehicles. Does NOT cover the oncoming drivers' duty to yield to the turner
    (subdivision (b)), nor any other section's duties, nor liability. -/
-- P01: "The driver of a vehicle intending to turn to the left or to complete a U-turn upon a
-- highway, or to turn left into public or private property, or an alley, shall yield the
-- right-of-way to all vehicles approaching from the opposite direction which are close enough
-- to constitute a hazard at any time during the turning movement"
def turnerYieldCount (c : Case) : Nat :=
  if isTurnKind c.turn then c.oncoming.countP hazardToTurner else 0

/-- Number of oncoming vehicles (entries of `c.oncoming`) whose drivers must yield the
    right-of-way to the turning vehicle under subdivision (b): those approaching the
    intersection or entrance from the opposite direction, when the turner has yielded as
    subdivision (a) prescribes and has signaled when and as required. Unit: vehicles. Does NOT
    cover the turner's own duty to yield, other sections' duties, or liability. -/
-- P02: "A driver having yielded as prescribed in subdivision (a), and having given a signal
-- when and as required by this code, may turn left or complete a U-turn, and the drivers of
-- vehicles approaching the intersection or the entrance to the property or alley from the
-- opposite direction shall yield the right-of-way to the turning vehicle."
-- Plainest reading: the duty covers every such vehicle, not only hazards.
def oncomingYieldCount (c : Case) : Nat :=
  if isTurnKind c.turn && c.turnerYielded && signalOk c then
    c.oncoming.countP (fun v => v.fromOppositeDirection && v.approachingIntersectionOrEntrance)
  else 0

-- Tests
#guard turnerYieldCount {} == 0
#guard turnerYieldCount { oncoming := [{ hazardAtAnyTimeDuringTurn := true }] } == 1
#guard turnerYieldCount { oncoming := [{ hazardAtAnyTimeDuringTurn := false }] } == 0
#guard turnerYieldCount { oncoming := [{ hazardAtAnyTimeDuringTurn := true }, { hazardAtAnyTimeDuringTurn := true }, {}] } == 2
#guard turnerYieldCount { turn := TurnKind.other, oncoming := [{ hazardAtAnyTimeDuringTurn := true }] } == 0
#guard turnerYieldCount { turn := TurnKind.uTurn, oncoming := [{ hazardAtAnyTimeDuringTurn := true, fromOppositeDirection := false }] } == 0
#guard oncomingYieldCount { turnerYielded := true, signalGivenAsRequired := true, oncoming := [{}, {}] } == 2
#guard oncomingYieldCount { turnerYielded := false, signalGivenAsRequired := true, oncoming := [{}] } == 0
#guard oncomingYieldCount { turnerYielded := true, signalGivenAsRequired := false, oncoming := [{}] } == 0
#guard oncomingYieldCount { turnerYielded := true, signalRequired := false, oncoming := [{}] } == 1
#guard oncomingYieldCount { turn := TurnKind.leftIntoAlley, turnerYielded := true, signalGivenAsRequired := true, oncoming := [{ approachingIntersectionOrEntrance := false }, {}] } == 1
#guard oncomingYieldCount { turn := TurnKind.other, turnerYielded := true, signalGivenAsRequired := true, oncoming := [{}] } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- left turn, no oncoming vehicles (P01): no vehicles approaching, nothing to yield to
#guard (turnerYieldCount {} == 0)

-- left turn, one hazardous oncoming vehicle (P01): (a) yield to all opposite-direction vehicles close enough to be a hazard
#guard (turnerYieldCount { turn := TurnKind.leftOnHighway, oncoming := [{ hazardAtAnyTimeDuringTurn := true }] } == 1)

-- left turn, oncoming vehicle not a hazard (P01): only vehicles close enough to constitute a hazard
#guard (turnerYieldCount { turn := TurnKind.leftOnHighway, oncoming := [{ hazardAtAnyTimeDuringTurn := false }] } == 0)

-- U-turn, two hazards and one non-hazard (P01): (a) covers U-turns; count the 2 hazards
#guard (turnerYieldCount { turn := TurnKind.uTurn, oncoming := [{ hazardAtAnyTimeDuringTurn := true }, { hazardAtAnyTimeDuringTurn := false }, { hazardAtAnyTimeDuringTurn := true }] } == 2)

-- left into property, one hazard (P01): (a) covers left turns into public or private property
#guard (turnerYieldCount { turn := TurnKind.leftIntoProperty, oncoming := [{ hazardAtAnyTimeDuringTurn := true }] } == 1)

-- left into alley, one hazard (P01): (a) covers left turns into an alley
#guard (turnerYieldCount { turn := TurnKind.leftIntoAlley, oncoming := [{ hazardAtAnyTimeDuringTurn := true }] } == 1)

-- other movement, hazard present (P01): (a) applies only to left turns and U-turns
#guard (turnerYieldCount { turn := TurnKind.other, oncoming := [{ hazardAtAnyTimeDuringTurn := true }] } == 0)

-- hazard not from opposite direction (P01): (a) only vehicles approaching from the opposite direction
#guard (turnerYieldCount { turn := TurnKind.leftOnHighway, oncoming := [{ fromOppositeDirection := false, hazardAtAnyTimeDuringTurn := true }] } == 0)

-- turner duty ignores whether vehicle approaches the entrance (P01): (a) test is opposite direction and hazard only
#guard (turnerYieldCount { turn := TurnKind.leftIntoProperty, oncoming := [{ hazardAtAnyTimeDuringTurn := true, approachingIntersectionOrEntrance := false }] } == 1)

-- turner duty unaffected by having yielded and signaled (P01): (a) duty to yield to hazards does not depend on signal; continues until safe
#guard (turnerYieldCount { turn := TurnKind.leftOnHighway, turnerYielded := true, signalGivenAsRequired := true, oncoming := [{ hazardAtAnyTimeDuringTurn := true }] } == 1)

-- yielded and signaled, one approaching vehicle (P02): (b) both conditions met; approaching opposite-direction drivers yield
#guard (oncomingYieldCount { turn := TurnKind.leftOnHighway, turnerYielded := true, signalGivenAsRequired := true, oncoming := [{}] } == 1)

-- yielded but did not signal as required (P02): (b) requires signal given when and as required
#guard (oncomingYieldCount { turn := TurnKind.leftOnHighway, turnerYielded := true, signalRequired := true, signalGivenAsRequired := false, oncoming := [{}] } == 0)

-- signaled but did not yield (P02): (b) requires having yielded as in (a)
#guard (oncomingYieldCount { turn := TurnKind.leftOnHighway, turnerYielded := false, signalGivenAsRequired := true, oncoming := [{}] } == 0)

-- neither yielded nor signaled (P02): neither condition of (b) met
#guard (oncomingYieldCount { turn := TurnKind.uTurn, oncoming := [{}, {}] } == 0)

-- U-turn, yielded and signaled, three vehicles mixed (P02): only vehicles approaching the intersection from the opposite direction
#guard (oncomingYieldCount { turn := TurnKind.uTurn, turnerYielded := true, signalGivenAsRequired := true, oncoming := [{}, { approachingIntersectionOrEntrance := false }, { fromOppositeDirection := false }] } == 1)

-- left into alley, yielded and signaled, two approaching (P02): (b) mentions entrance to alley
#guard (oncomingYieldCount { turn := TurnKind.leftIntoAlley, turnerYielded := true, signalGivenAsRequired := true, oncoming := [{}, {}] } == 2)

-- left into property, yielded and signaled, one approaching (P02): (b) mentions entrance to property
#guard (oncomingYieldCount { turn := TurnKind.leftIntoProperty, turnerYielded := true, signalGivenAsRequired := true, oncoming := [{}] } == 1)

-- oncoming duty includes non-hazard vehicles (P02): (b) covers all drivers approaching from the opposite direction, no hazard test
#guard (oncomingYieldCount { turn := TurnKind.leftOnHighway, turnerYielded := true, signalGivenAsRequired := true, oncoming := [{ hazardAtAnyTimeDuringTurn := false }, { hazardAtAnyTimeDuringTurn := true }] } == 2)

-- no signal required and none given counts as signaled (P02): did what the code required; yielded as well
#guard (oncomingYieldCount { turn := TurnKind.leftOnHighway, turnerYielded := true, signalRequired := false, signalGivenAsRequired := true, oncoming := [{}] } == 1)

-- yielded and signaled, no oncoming vehicles (P02): no vehicles approaching
#guard (oncomingYieldCount { turn := TurnKind.leftOnHighway, turnerYielded := true, signalGivenAsRequired := true } == 0)

-- other movement, yielded and signaled (P01 P02): (b) only for drivers who may turn left or complete a U-turn
#guard (oncomingYieldCount { turn := TurnKind.other, turnerYielded := true, signalGivenAsRequired := true, oncoming := [{}] } == 0)

end CaliforniaLaw.VEH.S21801
