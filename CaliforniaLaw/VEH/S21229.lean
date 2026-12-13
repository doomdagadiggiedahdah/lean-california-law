/-!
# Vehicle Code § 21229

Status: **passed**

## The law

Stats. 1999, Ch. 722, Sec. 5 (SB 441, 1999-00 session). In force from 2000-01-01.

**P01** (a) Whenever a class II bicycle lane has been established on a roadway, any person operating a motorized scooter upon the roadway shall ride within the bicycle lane, except that the person may move out of the lane under any of the following situations:

**P02** (1) When overtaking and passing another vehicle or pedestrian within the lane or when about to enter the lane if the overtaking and passing cannot be done safely within the lane.

**P03** (2) When preparing for a left turn, the operator shall stop and dismount as close as practicable to the right-hand curb or right edge of the roadway and complete the turn by crossing the roadway on foot, subject to the restrictions placed on pedestrians in Chapter 5 (commencing with Section 21950).

**P04** (3) When reasonably necessary to leave the bicycle lane to avoid debris or other hazardous conditions.

**P05** (4) When approaching a place where a right turn is authorized.

**P06** (b) No person operating a motorized scooter shall leave a bicycle lane until the movement can be made with reasonable safety and then only after giving an appropriate signal in the manner provided in Chapter 6 (commencing with Section 22100) in the event that any vehicle may be affected by the movement.
-/

/-!
## Choices made where the text is open

- Subdivision (b) says no one may leave the lane until it can be done with reasonable safety and with a signal. I applied it to all four exceptions, including the left-turn stop-and-dismount (P03). Should the left-turn dismount also need the safety and signal conditions?
- P03 is worded as a duty ("the operator shall stop and dismount") inside a list of situations in which one may leave the lane. I read the left-turn exception as available only if the operator stopped and dismounted at the right edge.
- P02 says "when about to enter the lane" as well as when overtaking within it. I treat both as the single overtakingOrPassing fact, so entering the lane is not handled separately.
- P04 and P05 have no safety or signal condition of their own. Subdivision (b) is the only limit I applied to them.
- "Reasonably necessary", "reasonable safety", "appropriate signal" and "as close as practicable" are left to a court. I use the Case booleans as given.
- Whether the P06 safety and signal requirements apply to a left turn made by stopping, dismounting and crossing on foot (P03), e.g. left turn dismounted with a vehicle affected and no signal.
- Whether "if the overtaking and passing cannot be done safely within the lane" in P02 also qualifies the "about to enter the lane" case.
-/

/-!
## Points a checker marked as unclear or missing

- P03 — the left-turn situation is modelled as permitting exit only if the operator stops and dismounts at the right edge. This is a fair reading of the 'shall stop and dismount' wording. The text could also be read as saying a dismounting operator never 'leaves' the lane as a rider at all.
- P06 — subdivision (b)'s safety and signal requirements are applied to every exit, including the left-turn dismount. A dismounted pedestrian might fall outside (b), and then the code would be too strict for a left-turn dismount made when it is not reasonably safe. The text does not settle this.
- P02 — 'overtaking and passing ... or when about to enter the lane' is one field. Being unable to pass safely within the lane is required in both cases, which is a fair reading of where the 'if' clause attaches.
- P03 — compliance with the Chapter 5 pedestrian restrictions while crossing on foot is not modelled.
-/

namespace CaliforniaLaw.VEH.S21229

/-- Facts about a motorized scooter operator and a class II bicycle lane (P01-P06). -/
structure Case where
  /-- A class II bicycle lane has been established on the roadway (P01). -/
  laneEstablished : Bool := true
  /-- The person is operating a motorized scooter on the roadway (P01). -/
  operatingMotorizedScooter : Bool := true
  /-- Overtaking and passing another vehicle or pedestrian within the lane, or about to enter the lane (P02). -/
  overtakingOrPassing : Bool := false
  /-- The overtaking/passing cannot be done safely within the lane (P02). -/
  passingUnsafeInLane : Bool := false
  /-- Preparing for a left turn (P03). Leaving the lane is only permitted by stopping and dismounting near the right curb/edge and crossing on foot. -/
  preparingLeftTurn : Bool := false
  /-- The operator stopped and dismounted as close as practicable to the right-hand curb or right edge (P03). -/
  dismountedAtRightEdge : Bool := false
  /-- Leaving the lane is reasonably necessary to avoid debris or other hazardous conditions (P04). -/
  avoidingHazard : Bool := false
  /-- Approaching a place where a right turn is authorized (P05). -/
  approachingAuthorizedRightTurn : Bool := false
  /-- The movement out of the lane can be made with reasonable safety (P06). -/
  movementReasonablySafe : Bool := true
  /-- Any vehicle may be affected by the movement (P06). -/
  vehicleMayBeAffected : Bool := false
  /-- An appropriate signal was given (P06). -/
  signalGiven : Bool := false
  deriving DecidableEq, Repr

/-- Answer 1 if the operator may lawfully leave the bicycle lane now under P01-P06 (a P02-P05 situation applies, and P06's reasonable safety and, if a vehicle may be affected, signal are met), else 0. If the section does not apply (no established lane, or not a motorized scooter) the answer is 1, since no lane requirement binds. Does NOT cover other traffic rules or penalties. -/
-- (a) "... shall ride within the bicycle lane, except that the person may move out of the lane
-- under any of the following situations: (1) When overtaking and passing ... if the overtaking and
-- passing cannot be done safely within the lane. (2) When preparing for a left turn, the operator
-- shall stop and dismount as close as practicable to the right-hand curb or right edge ...
-- (3) When reasonably necessary to leave the bicycle lane to avoid debris or other hazardous
-- conditions. (4) When approaching a place where a right turn is authorized."
-- (b) "No person operating a motorized scooter shall leave a bicycle lane until the movement can be
-- made with reasonable safety and then only after giving an appropriate signal ... in the event
-- that any vehicle may be affected by the movement."
-- Plainest reading: (b) applies to every exit, including the left-turn dismount (see questions).
def exceptionApplies (c : Case) : Bool :=
  (c.overtakingOrPassing && c.passingUnsafeInLane)
    || (c.preparingLeftTurn && c.dismountedAtRightEdge)
    || c.avoidingHazard
    || c.approachingAuthorizedRightTurn

def mayLeaveLane (c : Case) : Nat :=
  if !(c.laneEstablished && c.operatingMotorizedScooter) then 1
  else if exceptionApplies c && c.movementReasonablySafe && (!c.vehicleMayBeAffected || c.signalGiven) then 1
  else 0

#guard mayLeaveLane { laneEstablished := false } == 1
#guard mayLeaveLane { operatingMotorizedScooter := false } == 1
#guard mayLeaveLane {} == 0
#guard mayLeaveLane { avoidingHazard := true } == 1
#guard mayLeaveLane { avoidingHazard := true, vehicleMayBeAffected := true } == 0
#guard mayLeaveLane { avoidingHazard := true, vehicleMayBeAffected := true, signalGiven := true } == 1
#guard mayLeaveLane { avoidingHazard := true, movementReasonablySafe := false } == 0
#guard mayLeaveLane { overtakingOrPassing := true, passingUnsafeInLane := false } == 0
#guard mayLeaveLane { overtakingOrPassing := true, passingUnsafeInLane := true } == 1
#guard mayLeaveLane { passingUnsafeInLane := true } == 0
#guard mayLeaveLane { preparingLeftTurn := true } == 0
#guard mayLeaveLane { preparingLeftTurn := true, dismountedAtRightEdge := true } == 1
#guard mayLeaveLane { approachingAuthorizedRightTurn := true } == 1
#guard mayLeaveLane { approachingAuthorizedRightTurn := true, vehicleMayBeAffected := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no reason to leave (P01): must ride within bicycle lane absent an exception
#guard (mayLeaveLane {} == 0)

-- approaching authorized right turn (P01 P05 P06): exception (4), safe, no vehicle affected
#guard (mayLeaveLane {approachingAuthorizedRightTurn := true} == 1)

-- avoiding hazard (P01 P04 P06): exception (3)
#guard (mayLeaveLane {avoidingHazard := true} == 1)

-- overtaking unsafe in lane (P01 P02 P06): exception (1)
#guard (mayLeaveLane {overtakingOrPassing := true, passingUnsafeInLane := true} == 1)

-- overtaking safely possible in lane (P01 P02): exception (1) only if passing cannot be done safely within lane
#guard (mayLeaveLane {overtakingOrPassing := true, passingUnsafeInLane := false} == 0)

-- unsafe flag without overtaking (P01 P02): not overtaking
#guard (mayLeaveLane {passingUnsafeInLane := true} == 0)

-- left turn after dismount at right edge (P01 P03 P06): exception (2) by dismounting and crossing on foot
#guard (mayLeaveLane {preparingLeftTurn := true, dismountedAtRightEdge := true} == 1)

-- left turn without dismount (P01 P03): operator shall stop and dismount at right edge
#guard (mayLeaveLane {preparingLeftTurn := true, dismountedAtRightEdge := false} == 0)

-- hazard but movement not reasonably safe (P04 P06): shall not leave until movement can be made with reasonable safety
#guard (mayLeaveLane {avoidingHazard := true, movementReasonablySafe := false} == 0)

-- right turn, vehicle affected, no signal (P05 P06): signal required when a vehicle may be affected
#guard (mayLeaveLane {approachingAuthorizedRightTurn := true, vehicleMayBeAffected := true, signalGiven := false} == 0)

-- right turn, vehicle affected, signal given (P05 P06): signal given
#guard (mayLeaveLane {approachingAuthorizedRightTurn := true, vehicleMayBeAffected := true, signalGiven := true} == 1)

-- hazard, no vehicle affected, no signal (P04 P06): signal only needed if a vehicle may be affected
#guard (mayLeaveLane {avoidingHazard := true, vehicleMayBeAffected := false, signalGiven := false} == 1)

-- overtaking, vehicle affected, no signal (P02 P06): signal required
#guard (mayLeaveLane {overtakingOrPassing := true, passingUnsafeInLane := true, vehicleMayBeAffected := true} == 0)

-- no lane established (P01): section applies only where class II lane established
#guard (mayLeaveLane {laneEstablished := false} == 1)

-- not a motorized scooter (P01): section applies only to motorized scooter operators
#guard (mayLeaveLane {operatingMotorizedScooter := false} == 1)

-- no lane, unsafe movement (P01): section does not apply
#guard (mayLeaveLane {laneEstablished := false, movementReasonablySafe := false, vehicleMayBeAffected := true} == 1)

-- signal given but no exception (P01 P06): signal alone does not permit leaving
#guard (mayLeaveLane {signalGiven := true, vehicleMayBeAffected := true} == 0)

-- right turn, unsafe movement (P05 P06): reasonable safety required
#guard (mayLeaveLane {approachingAuthorizedRightTurn := true, movementReasonablySafe := false, signalGiven := true} == 0)

end CaliforniaLaw.VEH.S21229
