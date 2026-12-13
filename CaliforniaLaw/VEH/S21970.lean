/-!
# Vehicle Code § 21970

Status: **passed**

## The law

Stats. 2000, Ch. 833, Sec. 11 (AB 2522, 1999-00 session). In force from 2001-01-01.

**P01** (a) No person may stop a vehicle unnecessarily in a manner that causes the vehicle to block a marked or unmarked crosswalk or sidewalk.

**P02** (b) Subdivision (a) does not preclude the driver of a vehicle facing a steady circular red light from turning right or turning left from a one-way street onto a one-way street pursuant to subdivision (b) of Section 21453.
-/

/-!
## Choices made where the text is open

- Does the P02 red-light turn exception apply to a driver who has stopped "unnecessarily" and blocks the crosswalk? I read it as yes: a permitted turn on red is never a violation.
- Does "stop" in P01 cover a vehicle that stops only briefly or only because of traffic? The header leaves this to the stopUnnecessary flag, so I did not decide it.
- Whether the (b) exception applies when the turn is flagged as permitted by 21453(b) but the driver is not facing a steady circular red light.
-/

namespace CaliforniaLaw.VEH.S21970

/-- A stopped vehicle near a crosswalk or sidewalk (VEH 21970). -/
structure Case where
  /-- The driver stopped the vehicle (P01). -/
  vehicleStopped : Bool := true
  /-- The stop was unnecessary (P01). -/
  stopUnnecessary : Bool := false
  /-- The stopped vehicle blocks a marked or unmarked crosswalk (P01). -/
  blocksCrosswalk : Bool := false
  /-- The stopped vehicle blocks a sidewalk (P01). -/
  blocksSidewalk : Bool := false
  /-- The driver faces a steady circular red light (P02). -/
  facingSteadyCircularRed : Bool := false
  /-- The driver is turning right, or turning left from a one-way street onto a one-way street, as permitted by Section 21453(b) (P02). -/
  turnPermittedBy21453b : Bool := false
  deriving DecidableEq, Repr

/-- True if the stop violates subdivision (a), after the subdivision (b) exception (P01, P02). Does not cover penalties. -/
/- P01: "No person may stop a vehicle unnecessarily in a manner that causes the vehicle to block a marked or unmarked crosswalk or sidewalk."
   P02: "Subdivision (a) does not preclude the driver of a vehicle facing a steady circular red light from turning right or turning left from a one-way street onto a one-way street pursuant to subdivision (b) of Section 21453."
   Reading: the exception removes the violation only when the driver faces a red AND the turn is the permitted one. -/
def isViolation (c : Case) : Bool :=
  c.vehicleStopped && c.stopUnnecessary && (c.blocksCrosswalk || c.blocksSidewalk) &&
    !(c.facingSteadyCircularRed && c.turnPermittedBy21453b)

#guard isViolation {} = false
#guard isViolation { stopUnnecessary := true, blocksCrosswalk := true } = true
#guard isViolation { stopUnnecessary := true, blocksSidewalk := true } = true
#guard isViolation { stopUnnecessary := false, blocksCrosswalk := true } = false
#guard isViolation { stopUnnecessary := true } = false
#guard isViolation { stopUnnecessary := true, blocksCrosswalk := true, facingSteadyCircularRed := true, turnPermittedBy21453b := true } = false
#guard isViolation { stopUnnecessary := true, blocksCrosswalk := true, turnPermittedBy21453b := true } = true
#guard isViolation { stopUnnecessary := true, blocksCrosswalk := true, facingSteadyCircularRed := true } = true
#guard isViolation { vehicleStopped := false, stopUnnecessary := true, blocksCrosswalk := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unnecessary stop blocking crosswalk (P01): unnecessary stop blocking crosswalk
#guard (isViolation {stopUnnecessary := true, blocksCrosswalk := true} == true)

-- unnecessary stop blocking sidewalk (P01): blocking sidewalk
#guard (isViolation {stopUnnecessary := true, blocksSidewalk := true} == true)

-- unnecessary stop blocking both (P01): blocks both
#guard (isViolation {stopUnnecessary := true, blocksCrosswalk := true, blocksSidewalk := true} == true)

-- unnecessary stop blocking nothing (P01): must block crosswalk or sidewalk
#guard (isViolation {stopUnnecessary := true} == false)

-- necessary stop blocking crosswalk (P01): only unnecessary stops
#guard (isViolation {stopUnnecessary := false, blocksCrosswalk := true} == false)

-- necessary stop blocking sidewalk (P01): only unnecessary stops
#guard (isViolation {stopUnnecessary := false, blocksSidewalk := true} == false)

-- not stopped (P01): no stop
#guard (isViolation {vehicleStopped := false, stopUnnecessary := true, blocksCrosswalk := true} == false)

-- not stopped, sidewalk (P01): no stop
#guard (isViolation {vehicleStopped := false, stopUnnecessary := true, blocksSidewalk := true} == false)

-- red-light turn under 21453(b) (P01 P02): (a) does not preclude a turn on steady red under 21453(b)
#guard (isViolation {stopUnnecessary := true, blocksCrosswalk := true, facingSteadyCircularRed := true, turnPermittedBy21453b := true} == false)

-- facing red but not turning (P01 P02): (b) only covers turning
#guard (isViolation {stopUnnecessary := true, blocksCrosswalk := true, facingSteadyCircularRed := true, turnPermittedBy21453b := false} == true)

-- red-light turn, necessary stop (P01 P02): no violation in any case
#guard (isViolation {stopUnnecessary := false, blocksCrosswalk := true, facingSteadyCircularRed := true, turnPermittedBy21453b := true} == false)

-- red-light turn, blocks nothing (P01 P02): nothing blocked
#guard (isViolation {stopUnnecessary := true, facingSteadyCircularRed := true, turnPermittedBy21453b := true} == false)

end CaliforniaLaw.VEH.S21970
