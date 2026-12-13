/-!
# Vehicle Code § 21208

Status: **passed**

## The law

Stats. 1996, Ch. 674, Sec. 5 (SB 515, 1995-96 session). In force from 1997-01-01.

**P01** (a) Whenever a bicycle lane has been established on a roadway pursuant to Section 21207, any person operating a bicycle upon the roadway at a speed less than the normal speed of traffic moving in the same direction at that time shall ride within the bicycle lane, except that the person may move out of the lane under any of the following situations:

**P02** (1) When overtaking and passing another bicycle, vehicle, or pedestrian within the lane or about to enter the lane if the overtaking and passing cannot be done safely within the lane.

**P03** (2) When preparing for a left turn at an intersection or into a private road or driveway.

**P04** (3) When reasonably necessary to leave the bicycle lane to avoid debris or other hazardous conditions.

**P05** (4) When approaching a place where a right turn is authorized.

**P06** (b) No person operating a bicycle shall leave a bicycle lane until the movement can be made with reasonable safety and then only after giving an appropriate signal in the manner provided in Chapter 6 (commencing with Section 22100) in the event that any vehicle may be affected by the movement.
-/

/-!
## Choices made where the text is open

- Subdivision (b) applies to any bicyclist leaving a lane, and applies even when an (a) exception lets them leave. I applied it that way, and leavingComplies ignores the `leavingLane` flag.
- Is a bicyclist who is not slower than traffic still barred by (b) from leaving the lane unsafely? I assumed yes, since (b) is not limited to (a)'s speed condition.
- What counts as "normal speed of traffic" or "reasonably necessary" is left to the facts; the header has single yes/no flags for them.
- leavingComplies when leavingLane is false: header says it is only meaningful when leaving.
-/

/-!
## Points a checker marked as unclear or missing

- mustStayInLane returns 0 for both 'allowed out' and 'not covered'; the section's duty is captured correctly either way.
-/

namespace CaliforniaLaw.VEH.S21208

/-- One bicyclist on a roadway with a bicycle lane (VEH 21208). -/
structure Case where
  /-- A bicycle lane has been established on the roadway under Section 21207 (P01). -/
  laneEstablished : Bool := false
  /-- The bicyclist is going slower than the normal speed of traffic moving in the same direction (P01). -/
  slowerThanTraffic : Bool := false
  /-- Overtaking and passing another bicycle, vehicle or pedestrian within or about to enter the lane,
  and this cannot be done safely within the lane (P02). -/
  overtakingUnsafeWithinLane : Bool := false
  /-- Preparing for a left turn at an intersection or into a private road or driveway (P03). -/
  preparingLeftTurn : Bool := false
  /-- Reasonably necessary to leave the lane to avoid debris or other hazardous conditions (P04). -/
  avoidingHazard : Bool := false
  /-- Approaching a place where a right turn is authorized (P05). -/
  approachingRightTurnPlace : Bool := false
  /-- The bicyclist is leaving the bicycle lane (P06). -/
  leavingLane : Bool := false
  /-- The movement out of the lane can be made with reasonable safety (P06). -/
  movementReasonablySafe : Bool := false
  /-- Any vehicle may be affected by the movement (P06). -/
  vehicleMayBeAffected : Bool := false
  /-- An appropriate signal under Chapter 6 (Section 22100 et seq.) was given (P06). -/
  appropriateSignalGiven : Bool := false
  deriving DecidableEq, Repr

/- (a) "Whenever a bicycle lane has been established ..., any person operating a bicycle upon the roadway
at a speed less than the normal speed of traffic moving in the same direction at that time shall ride
within the bicycle lane, except that the person may move out of the lane under any of the following
situations: (1) overtaking and passing ... (2) preparing for a left turn ... (3) avoid debris or other
hazardous conditions (4) approaching a place where a right turn is authorized." -/
/-- 1 if the bicyclist must ride within the bicycle lane (subdivision (a)), 0 if allowed out of it or
not covered. -/
def mustStayInLane (c : Case) : Nat :=
  if c.laneEstablished && c.slowerThanTraffic &&
      !(c.overtakingUnsafeWithinLane || c.preparingLeftTurn || c.avoidingHazard ||
        c.approachingRightTurnPlace) then 1 else 0

/- (b) "No person operating a bicycle shall leave a bicycle lane until the movement can be made with
reasonable safety and then only after giving an appropriate signal ... in the event that any vehicle may
be affected by the movement." Complies when safe, and signalled if any vehicle may be affected. -/
/-- 1 if the bicyclist's leaving the lane complies with subdivision (b) (safe, and signalled if any
vehicle may be affected), else 0. Meaningful when `leavingLane` is true. -/
def leavingComplies (c : Case) : Nat :=
  if c.movementReasonablySafe && (!c.vehicleMayBeAffected || c.appropriateSignalGiven) then 1 else 0

-- Tests
#guard mustStayInLane { laneEstablished := true, slowerThanTraffic := true } == 1
#guard mustStayInLane { laneEstablished := false, slowerThanTraffic := true } == 0
#guard mustStayInLane { laneEstablished := true, slowerThanTraffic := false } == 0
#guard mustStayInLane { laneEstablished := true, slowerThanTraffic := true, overtakingUnsafeWithinLane := true } == 0
#guard mustStayInLane { laneEstablished := true, slowerThanTraffic := true, preparingLeftTurn := true } == 0
#guard mustStayInLane { laneEstablished := true, slowerThanTraffic := true, avoidingHazard := true } == 0
#guard mustStayInLane { laneEstablished := true, slowerThanTraffic := true, approachingRightTurnPlace := true } == 0
#guard mustStayInLane {} == 0
#guard leavingComplies { leavingLane := true, movementReasonablySafe := true } == 1
#guard leavingComplies { leavingLane := true, movementReasonablySafe := true, vehicleMayBeAffected := true } == 0
#guard leavingComplies { leavingLane := true, movementReasonablySafe := true, vehicleMayBeAffected := true, appropriateSignalGiven := true } == 1
#guard leavingComplies { leavingLane := true, vehicleMayBeAffected := true, appropriateSignalGiven := true } == 0
#guard leavingComplies { leavingLane := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lane, slower, no exception (P01): must ride within lane
#guard (mustStayInLane {laneEstablished := true, slowerThanTraffic := true} == 1)

-- no lane established (P01): rule needs a lane under 21207
#guard (mustStayInLane {laneEstablished := false, slowerThanTraffic := true} == 0)

-- not slower than traffic (P01): rule only for riders slower than traffic
#guard (mustStayInLane {laneEstablished := true, slowerThanTraffic := false} == 0)

-- unsafe overtaking (P01 P02): exception (1)
#guard (mustStayInLane {laneEstablished := true, slowerThanTraffic := true, overtakingUnsafeWithinLane := true} == 0)

-- left turn (P01 P03): exception (2)
#guard (mustStayInLane {laneEstablished := true, slowerThanTraffic := true, preparingLeftTurn := true} == 0)

-- hazard (P01 P04): exception (3)
#guard (mustStayInLane {laneEstablished := true, slowerThanTraffic := true, avoidingHazard := true} == 0)

-- right turn place (P01 P05): exception (4)
#guard (mustStayInLane {laneEstablished := true, slowerThanTraffic := true, approachingRightTurnPlace := true} == 0)

-- two exceptions (P01 P03 P04): any exception allows leaving
#guard (mustStayInLane {laneEstablished := true, slowerThanTraffic := true, preparingLeftTurn := true, avoidingHazard := true} == 0)

-- neither lane nor slower (P01): rule does not apply
#guard (mustStayInLane {} == 0)

-- leaving without exception still must stay (P01): safety alone is not an exception
#guard (mustStayInLane {laneEstablished := true, slowerThanTraffic := true, leavingLane := true, movementReasonablySafe := true} == 1)

-- safe, no vehicle affected, no signal (P06): signal only needed if a vehicle may be affected
#guard (leavingComplies {leavingLane := true, movementReasonablySafe := true, vehicleMayBeAffected := false} == 1)

-- safe, vehicle affected, no signal (P06): signal required
#guard (leavingComplies {leavingLane := true, movementReasonablySafe := true, vehicleMayBeAffected := true, appropriateSignalGiven := false} == 0)

-- safe, vehicle affected, signal (P06): safe and signalled
#guard (leavingComplies {leavingLane := true, movementReasonablySafe := true, vehicleMayBeAffected := true, appropriateSignalGiven := true} == 1)

-- unsafe with signal (P06): must be reasonably safe
#guard (leavingComplies {leavingLane := true, movementReasonablySafe := false, vehicleMayBeAffected := true, appropriateSignalGiven := true} == 0)

-- unsafe, no vehicle (P06): must be reasonably safe
#guard (leavingComplies {leavingLane := true, movementReasonablySafe := false} == 0)

-- safe, signal given though no vehicle (P06): safe; extra signal harmless
#guard (leavingComplies {leavingLane := true, movementReasonablySafe := true, appropriateSignalGiven := true} == 1)

-- hazard exception but unsafe move (P04 P06): may leave, but only when reasonably safe
#guard (mustStayInLane {laneEstablished := true, slowerThanTraffic := true, avoidingHazard := true, leavingLane := true} == 0 && leavingComplies {laneEstablished := true, slowerThanTraffic := true, avoidingHazard := true, leavingLane := true} == 0)

-- left turn, safe, signalled (P03 P06): safe and signalled
#guard (leavingComplies {laneEstablished := true, slowerThanTraffic := true, preparingLeftTurn := true, leavingLane := true, movementReasonablySafe := true, vehicleMayBeAffected := true, appropriateSignalGiven := true} == 1)

end CaliforniaLaw.VEH.S21208
