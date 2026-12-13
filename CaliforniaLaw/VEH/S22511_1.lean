/-!
# Vehicle Code § 22511.1

Status: **passed**

## The law

Stats. 2011, Ch. 274, Sec. 2 (AB 475, 2011-12 session). In force from 2012-01-01.

**P01** (a) A person shall not park or leave standing a vehicle in a stall or space designated pursuant to Section 22511 unless the vehicle is connected for electric charging purposes.

**P02** (b) A person shall not obstruct, block, or otherwise bar access to parking stalls or spaces described in subdivision (a) except as provided in subdivision
(a).
-/

/-!
## Choices made where the text is open

- What does "except as provided in subdivision (a)" in (b) excuse? I read it as excusing a vehicle that is parked in the stall and connected for charging. Another reading is that it excuses nothing beyond what (a) permits in general, or that it excuses any person with a connected vehicle nearby.
- Is the obstruction ban in (b) limited to designated stalls (those described in (a))? I assumed yes.
- A vehicle parked in the stall while connected for charging and also flagged as obstructing access: "except as provided in subdivision (a)" may excuse it.
- obstructsAccess true with stallDesignatedUnder22511 false: whether the obstruction flag alone (already describing "such stalls") is a violation.
-/

/-!
## Points a checker marked as unclear or missing

- the (b) exception 'except as provided in subdivision (a)' is read as covering only a vehicle parked in the stall and connected for charging; that is a fair reading.
-/

namespace CaliforniaLaw.VEH.S22511_1

/-- Facts about a vehicle at a parking stall. -/
structure Case where
  /-- P01: the stall or space is designated pursuant to Section 22511. -/
  stallDesignatedUnder22511 : Bool := false
  /-- P01: the vehicle is parked or left standing in that stall. -/
  vehicleParkedOrStanding : Bool := false
  /-- P01: the vehicle is connected for electric charging purposes. -/
  connectedForCharging : Bool := false
  /-- P02: the person obstructs, blocks, or otherwise bars access to such stalls. -/
  obstructsAccess : Bool := false
  deriving DecidableEq, Repr

/-
P01: "A person shall not park or leave standing a vehicle in a stall or space designated
pursuant to Section 22511 unless the vehicle is connected for electric charging purposes."
P02: "A person shall not obstruct, block, or otherwise bar access to parking stalls or
spaces described in subdivision (a) except as provided in subdivision (a)."
Reading chosen: the (b) exception covers a vehicle that is parked in the stall and connected
for charging (the conduct (a) allows); any other obstruction of a designated stall violates (b).
-/
/-- True when the person violates subdivision (a) or (b). Does not cover penalties or towing. -/
def isViolation (c : Case) : Bool :=
  let violatesA := c.stallDesignatedUnder22511 && c.vehicleParkedOrStanding && !c.connectedForCharging
  let allowedByA := c.vehicleParkedOrStanding && c.connectedForCharging
  let violatesB := c.stallDesignatedUnder22511 && c.obstructsAccess && !allowedByA
  violatesA || violatesB

-- Tests
#guard isViolation { stallDesignatedUnder22511 := true, vehicleParkedOrStanding := true } = true
#guard isViolation { stallDesignatedUnder22511 := true, vehicleParkedOrStanding := true, connectedForCharging := true } = false
#guard isViolation { vehicleParkedOrStanding := true } = false
#guard isViolation {} = false
#guard isViolation { stallDesignatedUnder22511 := true } = false
#guard isViolation { stallDesignatedUnder22511 := true, obstructsAccess := true } = true
#guard isViolation { obstructsAccess := true } = false
#guard isViolation { stallDesignatedUnder22511 := true, vehicleParkedOrStanding := true, connectedForCharging := true, obstructsAccess := true } = false
#guard isViolation { stallDesignatedUnder22511 := true, vehicleParkedOrStanding := true, obstructsAccess := true } = true
#guard isViolation { stallDesignatedUnder22511 := true, connectedForCharging := true, obstructsAccess := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- parked not charging in EV stall (P01): (a)
#guard (isViolation {stallDesignatedUnder22511 := true, vehicleParkedOrStanding := true, connectedForCharging := false} == true)

-- parked and charging (P01): connected for charging
#guard (isViolation {stallDesignatedUnder22511 := true, vehicleParkedOrStanding := true, connectedForCharging := true} == false)

-- ordinary stall (P01): stall not designated
#guard (isViolation {stallDesignatedUnder22511 := false, vehicleParkedOrStanding := true, connectedForCharging := false} == false)

-- not parked, no obstruction (P01 P02): nothing done
#guard (isViolation {stallDesignatedUnder22511 := true} == false)

-- obstructs access (P02): (b)
#guard (isViolation {stallDesignatedUnder22511 := true, obstructsAccess := true} == true)

-- default (P01 P02): nothing done
#guard (isViolation {} == false)

-- parked not charging and obstructs (P01 P02): violates both
#guard (isViolation {stallDesignatedUnder22511 := true, vehicleParkedOrStanding := true, obstructsAccess := true} == true)

-- ordinary stall, charging cable irrelevant (P01): not a designated stall
#guard (isViolation {stallDesignatedUnder22511 := false, vehicleParkedOrStanding := true, connectedForCharging := true} == false)

-- designated, not parked, connected flag only (P01): no parking, no obstruction
#guard (isViolation {stallDesignatedUnder22511 := true, connectedForCharging := true} == false)

-- parked charging no obstruction (P01 P02): allowed by (a)
#guard (isViolation {stallDesignatedUnder22511 := true, vehicleParkedOrStanding := true, connectedForCharging := true, obstructsAccess := false} == false)

-- not designated, parked, not charging, no obstruction (P01): not designated
#guard (isViolation {vehicleParkedOrStanding := true} == false)

-- obstructs, not parked, not charging (P02): (b) blocking
#guard (isViolation {stallDesignatedUnder22511 := true, vehicleParkedOrStanding := false, connectedForCharging := false, obstructsAccess := true} == true)

end CaliforniaLaw.VEH.S22511_1
