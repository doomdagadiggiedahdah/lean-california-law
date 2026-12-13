/-!
# Vehicle Code § 21703

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** The driver of a motor vehicle shall not follow another vehicle more closely than is reasonable and prudent, having due regard for the speed of such vehicle and the traffic upon, and the condition of, the roadway.
-/

/-!
## Choices made where the text is open

- What distance is "reasonable and prudent" (with due regard for speed, traffic and roadway condition) is left to a court; the rule takes it as the single given fact closerThanReasonableAndPrudent.
-/

/-!
## Points a checker marked as unclear or missing

- 'speed of such vehicle' could mean the followed vehicle or the driver's own. The code does not need to decide, because the factors sit inside the single judgment Bool.
-/

namespace CaliforniaLaw.VEH.S21703

/-- Facts about a driver following another vehicle. -/
structure Case where
  /-- The person is driving a motor vehicle (P01). -/
  isMotorVehicleDriver : Bool := true
  /-- The driver is following another vehicle (P01). -/
  followingAnotherVehicle : Bool := true
  /-- The following distance is closer than reasonable and prudent, having due regard for the other vehicle's speed, the traffic on the roadway, and the roadway's condition. This is a judgment left to the finder of fact, as a single yes/no (P01). -/
  closerThanReasonableAndPrudent : Bool := false
  deriving DecidableEq, Repr

/-- True when the driver violates the rule against following more closely than reasonable and prudent (P01). Does NOT cover penalties or liability. -/
-- "The driver of a motor vehicle shall not follow another vehicle more closely than is reasonable
-- and prudent, having due regard for the speed of such vehicle and the traffic upon, and the
-- condition of, the roadway."
def violatesFollowingRule (c : Case) : Bool :=
  c.isMotorVehicleDriver && c.followingAnotherVehicle && c.closerThanReasonableAndPrudent

#guard violatesFollowingRule { closerThanReasonableAndPrudent := true }
#guard !violatesFollowingRule {}
#guard !violatesFollowingRule { closerThanReasonableAndPrudent := true, isMotorVehicleDriver := false }
#guard !violatesFollowingRule { closerThanReasonableAndPrudent := true, followingAnotherVehicle := false }
#guard !violatesFollowingRule
  { closerThanReasonableAndPrudent := false, isMotorVehicleDriver := true,
    followingAnotherVehicle := true }
#guard !violatesFollowingRule
  { closerThanReasonableAndPrudent := false, isMotorVehicleDriver := false,
    followingAnotherVehicle := false }
#guard !violatesFollowingRule { isMotorVehicleDriver := false, followingAnotherVehicle := false }
#guard violatesFollowingRule
  { closerThanReasonableAndPrudent := true, isMotorVehicleDriver := true,
    followingAnotherVehicle := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- too close (P01): following more closely than reasonable and prudent
#guard (violatesFollowingRule {isMotorVehicleDriver := true, followingAnotherVehicle := true, closerThanReasonableAndPrudent := true} == true)

-- safe distance (P01): reasonable distance
#guard (violatesFollowingRule {isMotorVehicleDriver := true, followingAnotherVehicle := true, closerThanReasonableAndPrudent := false} == false)

-- not motor vehicle driver (P01): applies to drivers of motor vehicles
#guard (violatesFollowingRule {isMotorVehicleDriver := false, followingAnotherVehicle := true, closerThanReasonableAndPrudent := true} == false)

-- not following (P01): must be following another vehicle
#guard (violatesFollowingRule {isMotorVehicleDriver := true, followingAnotherVehicle := false, closerThanReasonableAndPrudent := true} == false)

-- neither driver nor following (P01): missing elements
#guard (violatesFollowingRule {isMotorVehicleDriver := false, followingAnotherVehicle := false, closerThanReasonableAndPrudent := true} == false)

-- not driver, safe (P01): missing elements
#guard (violatesFollowingRule {isMotorVehicleDriver := false, followingAnotherVehicle := true, closerThanReasonableAndPrudent := false} == false)

-- not following, safe (P01): missing elements
#guard (violatesFollowingRule {isMotorVehicleDriver := true, followingAnotherVehicle := false, closerThanReasonableAndPrudent := false} == false)

-- nothing (P01): no elements
#guard (violatesFollowingRule {isMotorVehicleDriver := false, followingAnotherVehicle := false, closerThanReasonableAndPrudent := false} == false)

-- defaults (P01): default: not too close
#guard (violatesFollowingRule {} == false)

-- defaults plus too close (P01): driver following, too close
#guard (violatesFollowingRule {closerThanReasonableAndPrudent := true} == true)

-- too close, non-motor (short) (P01): not a motor vehicle driver
#guard (violatesFollowingRule {isMotorVehicleDriver := false, closerThanReasonableAndPrudent := true} == false)

-- too close, not following (short) (P01): not following
#guard (violatesFollowingRule {followingAnotherVehicle := false, closerThanReasonableAndPrudent := true} == false)

end CaliforniaLaw.VEH.S21703
