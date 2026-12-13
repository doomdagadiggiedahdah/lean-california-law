/-!
# Vehicle Code § 21953

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 9 (AB 2147, 2021-22 session). In force from 2023-01-01.

**P01** (a) Whenever any pedestrian crosses a roadway other than by means of a pedestrian tunnel or overhead pedestrian crossing, if a pedestrian tunnel or overhead crossing serves the place where the pedestrian is crossing the roadway, such pedestrian shall yield the right-of-way to all vehicles on the highway so near as to constitute an immediate hazard.

**P02** (b) This section shall not be construed to mean that a marked crosswalk, with or without a signal device, cannot be installed where a pedestrian tunnel or overhead crossing exists.

**P03** (c) (1) A peace officer, as defined in Chapter
4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, shall not stop a pedestrian for a violation of subdivision (a) unless a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power.

**P04** (2) This subdivision does not relieve a pedestrian from the duty of using due care for their safety.

**P05** (3) This subdivision does not relieve a driver of a vehicle from the duty of exercising due care for the safety of any pedestrian within the roadway.
-/

/-!
## Choices made where the text is open

- Subdivision (c)(1) speaks of danger from a moving vehicle or a human-powered device. The header has one danger flag. Is that enough? I treat it as covering both.
- Can an officer stop a pedestrian for a reason other than a (a) violation? That is outside this section. officerMayStop covers only stops for a (a) violation.
-/

/-!
## Points a checker marked as unclear or missing

- officerMayStop requires an actual (a) violation plus the P03 danger condition. An officer may also stop on reasonable belief that a violation happened, but the facts cannot express that. This is a fair reading of 'stop a pedestrian for a violation of subdivision (a)'.
-/

namespace CaliforniaLaw.VEH.S21953

/-- Facts about a pedestrian crossing a roadway (VEH 21953). -/
structure Case where
  /-- The pedestrian crossed the roadway by means of a pedestrian tunnel or overhead crossing. P01 -/
  usedTunnelOrOverhead : Bool := false
  /-- A pedestrian tunnel or overhead crossing serves the place where the pedestrian crossed. P01 -/
  tunnelOrOverheadServesPlace : Bool := false
  /-- A vehicle on the highway was so near as to constitute an immediate hazard. P01 -/
  vehicleImmediateHazard : Bool := false
  /-- The pedestrian yielded the right-of-way to that vehicle. P01 -/
  pedestrianYielded : Bool := false
  /-- A reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power. P03 -/
  immediateDangerOfCollision : Bool := false
  deriving DecidableEq, Repr

/-- True if the pedestrian violated subdivision (a). Does NOT cover the duties of drivers or of due care. -/
/-
"(a) Whenever any pedestrian crosses a roadway other than by means of a pedestrian tunnel or overhead pedestrian crossing, if a pedestrian tunnel or overhead crossing serves the place where the pedestrian is crossing the roadway, such pedestrian shall yield the right-of-way to all vehicles on the highway so near as to constitute an immediate hazard."
-/
def pedestrianViolated (c : Case) : Bool :=
  !c.usedTunnelOrOverhead && c.tunnelOrOverheadServesPlace &&
  c.vehicleImmediateHazard && !c.pedestrianYielded

/-- True if a peace officer may stop the pedestrian for a violation of subdivision (a) under subdivision (c)(1). -/
/-
"(c)(1) A peace officer ... shall not stop a pedestrian for a violation of subdivision (a) unless a reasonably careful person would realize there is an immediate danger of a collision..."
Reading: a stop for a (a) violation needs both the violation and the immediate danger.
-/
def officerMayStop (c : Case) : Bool :=
  pedestrianViolated c && c.immediateDangerOfCollision

#guard pedestrianViolated {} = false
#guard pedestrianViolated { tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true } = true
#guard pedestrianViolated { tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true, pedestrianYielded := true } = false
#guard pedestrianViolated { tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true, usedTunnelOrOverhead := true } = false
#guard pedestrianViolated { vehicleImmediateHazard := true } = false
#guard pedestrianViolated { tunnelOrOverheadServesPlace := true } = false
#guard officerMayStop { tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true, immediateDangerOfCollision := true } = true
#guard officerMayStop { tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true } = false
#guard officerMayStop { immediateDangerOfCollision := true } = false
#guard officerMayStop { tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true, pedestrianYielded := true, immediateDangerOfCollision := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation: all elements (P01): crossed at grade where tunnel serves, did not yield to hazardous vehicle
#guard (pedestrianViolated {tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true} == true)

-- used tunnel (P01): section applies only to crossing other than by tunnel/overhead
#guard (pedestrianViolated {usedTunnelOrOverhead := true, tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true} == false)

-- no tunnel serves place (P01): duty arises only if tunnel/overhead serves the place
#guard (pedestrianViolated {tunnelOrOverheadServesPlace := false, vehicleImmediateHazard := true} == false)

-- no immediate hazard (P01): duty is to yield to vehicles constituting immediate hazard
#guard (pedestrianViolated {tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := false} == false)

-- pedestrian yielded (P01): yielding satisfies the duty
#guard (pedestrianViolated {tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true, pedestrianYielded := true} == false)

-- all false (P01): no tunnel serving, no hazard
#guard (pedestrianViolated {} == false)

-- violation regardless of collision-danger flag (P01 P03): (c) limits stops, not the violation
#guard (pedestrianViolated {tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true, immediateDangerOfCollision := true} == true)

-- stop: violation and danger (P01 P03): violation plus reasonably perceived immediate danger
#guard (officerMayStop {tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true, immediateDangerOfCollision := true} == true)

-- no stop: violation without danger (P03): (c)(1) bars stop without immediate danger
#guard (officerMayStop {tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true, immediateDangerOfCollision := false} == false)

-- no stop: danger but used tunnel (P01 P03): no violation of (a)
#guard (officerMayStop {usedTunnelOrOverhead := true, tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true, immediateDangerOfCollision := true} == false)

-- no stop: danger but pedestrian yielded (P01 P03): no violation of (a)
#guard (officerMayStop {tunnelOrOverheadServesPlace := true, vehicleImmediateHazard := true, pedestrianYielded := true, immediateDangerOfCollision := true} == false)

-- no stop: danger but no tunnel serves (P01 P03): no violation of (a)
#guard (officerMayStop {vehicleImmediateHazard := true, immediateDangerOfCollision := true} == false)

-- no stop: danger but no hazard vehicle (P01 P03): no violation of (a)
#guard (officerMayStop {tunnelOrOverheadServesPlace := true, immediateDangerOfCollision := true} == false)

-- no stop: nothing (P03): no violation, no danger
#guard (officerMayStop {} == false)

end CaliforniaLaw.VEH.S21953
