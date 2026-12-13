/-!
# Vehicle Code § 21227

Status: **passed**

## The law

Stats. 1999, Ch. 722, Sec. 5 (SB 441, 1999-00 session). In force from 2000-01-01.

**P01** (a) A motorized scooter shall comply with one of the following:

**P02** (1) Operate in a manner so that the electric motor is disengaged or ceases to function when the brakes are applied.

**P03** (2) Operate in a manner so that the motor is engaged through a switch or mechanism that, when released, will cause the electric motor to disengage or cease to function.

**P04** (b) It is unlawful for a person to operate a motorized scooter that does not meet one of the requirements of subdivision (a).
-/

/-!
## Points a checker marked as unclear or missing

- whether the vehicle is a motorized scooter at all is folded into isOperated; a non-scooter cannot be expressed separately, but setting isOperated false gives the same answer (0).
-/

namespace CaliforniaLaw.VEH.S21227

/-- Facts about one motorized scooter as operated (P01-P04). -/
structure Case where
  /-- The scooter is a motorized scooter being operated by a person (P04). -/
  isOperated : Bool := true
  /-- P02: the electric motor disengages or ceases to function when the brakes are applied. -/
  motorStopsOnBrake : Bool := false
  /-- P03: the motor is engaged through a switch or mechanism that, when released, makes the electric motor disengage or cease to function. -/
  motorStopsOnSwitchRelease : Bool := false
  deriving DecidableEq, Repr

/-- Whether operating this scooter is unlawful under P04: 1 if it is operated and meets neither P02 nor P03, else 0.
It does NOT cover penalties or any other scooter rule. -/
-- (a) "A motorized scooter shall comply with one of the following: (1) ... motor is disengaged or
-- ceases to function when the brakes are applied. (2) ... motor is engaged through a switch or
-- mechanism that, when released, will cause the electric motor to disengage ..."
-- (b) "It is unlawful for a person to operate a motorized scooter that does not meet one of the
-- requirements of subdivision (a)."
def operationUnlawful (c : Case) : Nat :=
  if c.isOperated && !(c.motorStopsOnBrake || c.motorStopsOnSwitchRelease) then 1 else 0

#guard operationUnlawful {} == 1
#guard operationUnlawful { motorStopsOnBrake := true } == 0
#guard operationUnlawful { motorStopsOnSwitchRelease := true } == 0
#guard operationUnlawful { motorStopsOnBrake := true, motorStopsOnSwitchRelease := true } == 0
#guard operationUnlawful { isOperated := false } == 0
#guard operationUnlawful { isOperated := false, motorStopsOnBrake := true } == 0
#guard operationUnlawful { isOperated := true, motorStopsOnBrake := false, motorStopsOnSwitchRelease := false } == 1
#guard operationUnlawful { isOperated := true, motorStopsOnSwitchRelease := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- operated, meets neither (P01 P04): meets neither requirement of (a)
#guard (operationUnlawful {} == 1)

-- operated, meets neither explicit (P01 P04): meets neither requirement
#guard (operationUnlawful {isOperated := true, motorStopsOnBrake := false, motorStopsOnSwitchRelease := false} == 1)

-- brake cutoff (P02 P04): meets (a)(1)
#guard (operationUnlawful {motorStopsOnBrake := true} == 0)

-- switch release cutoff (P03 P04): meets (a)(2)
#guard (operationUnlawful {motorStopsOnSwitchRelease := true} == 0)

-- both (P02 P03 P04): meets both
#guard (operationUnlawful {motorStopsOnBrake := true, motorStopsOnSwitchRelease := true} == 0)

-- not operated, neither (P04): unlawful only to operate
#guard (operationUnlawful {isOperated := false} == 0)

-- not operated, brake (P04): not operated
#guard (operationUnlawful {isOperated := false, motorStopsOnBrake := true} == 0)

-- not operated, switch (P04): not operated
#guard (operationUnlawful {isOperated := false, motorStopsOnSwitchRelease := true} == 0)

-- not operated, both (P04): not operated
#guard (operationUnlawful {isOperated := false, motorStopsOnBrake := true, motorStopsOnSwitchRelease := true} == 0)

-- either one alone suffices (P01 P02 P03): one of the following
#guard (operationUnlawful {motorStopsOnBrake := true} + operationUnlawful {motorStopsOnSwitchRelease := true} == 0)

-- brake only, switch false explicit (P02 P04): meets (a)(1)
#guard (operationUnlawful {isOperated := true, motorStopsOnBrake := true, motorStopsOnSwitchRelease := false} == 0)

-- switch only, brake false explicit (P03 P04): meets (a)(2)
#guard (operationUnlawful {isOperated := true, motorStopsOnBrake := false, motorStopsOnSwitchRelease := true} == 0)

end CaliforniaLaw.VEH.S21227
