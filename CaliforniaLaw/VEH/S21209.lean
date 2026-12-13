/-!
# Vehicle Code § 21209

Status: **passed**

## The law

Stats. 1988, Ch. 262, Sec. 1. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) No person shall drive a motor vehicle in a bicycle lane established on a roadway pursuant to Section 21207 except as follows:

**P02** (1) To park where parking is permitted.

**P03** (2) To enter or leave the roadway.

**P04** (3) To prepare for a turn within a distance of 200 feet from the intersection.

**P05** (b) This section does not prohibit the use of a motorized bicycle in a bicycle lane, pursuant to Section 21207.5, at a speed no greater than is reasonable or prudent, having due regard for visibility, traffic conditions, and the condition of the roadway surface of the bicycle lane, and in a manner which does not endanger the safety of bicyclists.
-/

/-!
## Choices made where the text is open

- P04: "within a distance of 200 feet from the intersection" is read as 200 feet or less (exactly 200 is allowed). Confirm.
- P02: "where parking is permitted" is taken as already true when the purpose is parkWherePermitted; the header has no separate fact.
- P05: a motorized bicycle is a "motor vehicle" for (a) only if the header's isMotorVehicle says so; the section does not say whether a motorized bicycle that fails the (b) conditions is covered by (a). The rule treats it as covered if isMotorVehicle is true.
- P05: whether the speed/endangerment conditions in (b) are required for the allowance (the rule requires all of them) or are only descriptive is a reading choice.
-/

/-!
## Points a checker marked as unclear or missing

- 'within a distance of 200 feet' is read as inclusive (<= 200); a fair reading.
- 'where parking is permitted' is folded into the Purpose.parkWherePermitted tag; parking where not permitted can only be expressed as Purpose.other.
- inBicycleLane covers 'established pursuant to Section 21207' as one fact.
-/

namespace CaliforniaLaw.VEH.S21209

/-- Why the vehicle is in the bicycle lane (VEH 21209). -/
inductive Purpose where
  /-- To park where parking is permitted (P02). -/
  | parkWherePermitted
  /-- To enter or leave the roadway (P03). -/
  | enterOrLeaveRoadway
  /-- To prepare for a turn (P04). -/
  | prepareForTurn
  /-- Any other purpose. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a vehicle in a bicycle lane (VEH 21209). -/
structure Case where
  /-- The vehicle is driven in a bicycle lane established on a roadway under Section 21207 (P01). -/
  inBicycleLane : Bool := false
  /-- The vehicle is a motor vehicle (P01). -/
  isMotorVehicle : Bool := true
  /-- The vehicle is a motorized bicycle whose use in the lane is allowed under Section 21207.5 (a question for that section) (P05). -/
  motorizedBicycleUseAllowedBy21207_5 : Bool := false
  /-- Purpose for which the vehicle is in the lane (P02-P04). -/
  purpose : Purpose := Purpose.other
  /-- For a turn: distance in feet from the intersection where the vehicle entered the lane to prepare (P04). -/
  distanceToIntersectionFeet : Nat := 0
  /-- Speed no greater than reasonable or prudent given visibility, traffic, and surface (P05). -/
  speedReasonable : Bool := true
  /-- The driving endangers the safety of bicyclists (P05). -/
  endangersBicyclists : Bool := false
  deriving DecidableEq, Repr

/- (a)(1)-(3): "except as follows: (1) To park where parking is permitted. (2) To enter or leave the roadway. (3) To prepare for a turn within a distance of 200 feet from the intersection."
   "within a distance of 200 feet" is read as 200 feet or less (inclusive). -/
def exceptionApplies (c : Case) : Bool :=
  match c.purpose with
  | Purpose.parkWherePermitted => true
  | Purpose.enterOrLeaveRoadway => true
  | Purpose.prepareForTurn => decide (c.distanceToIntersectionFeet ≤ 200)
  | Purpose.other => false

/- (b): "This section does not prohibit the use of a motorized bicycle in a bicycle lane, pursuant to Section 21207.5, at a speed no greater than is reasonable or prudent ... and in a manner which does not endanger the safety of bicyclists."
   All three must hold: allowed by 21207.5, reasonable speed, and no endangerment. -/
def motorizedBicycleAllowance (c : Case) : Bool :=
  c.motorizedBicycleUseAllowedBy21207_5 && c.speedReasonable && !c.endangersBicyclists

/-- True when driving in the bicycle lane violates this section: a motor vehicle in the lane without an exception (parking where permitted, entering/leaving the roadway, preparing for a turn within 200 feet of the intersection) and without the motorized-bicycle allowance under (b). It does NOT cover other violations. -/
/- (a) "No person shall drive a motor vehicle in a bicycle lane established on a roadway pursuant to Section 21207 except as follows: ..." -/
def violatesBikeLaneRule (c : Case) : Bool :=
  c.inBicycleLane && c.isMotorVehicle && !exceptionApplies c && !motorizedBicycleAllowance c

#guard violatesBikeLaneRule {} == false
#guard violatesBikeLaneRule { inBicycleLane := true } == true
#guard violatesBikeLaneRule { inBicycleLane := true, isMotorVehicle := false } == false
#guard violatesBikeLaneRule { inBicycleLane := true, purpose := Purpose.parkWherePermitted } == false
#guard violatesBikeLaneRule { inBicycleLane := true, purpose := Purpose.enterOrLeaveRoadway } == false
#guard violatesBikeLaneRule { inBicycleLane := true, purpose := Purpose.prepareForTurn, distanceToIntersectionFeet := 200 } == false
#guard violatesBikeLaneRule { inBicycleLane := true, purpose := Purpose.prepareForTurn, distanceToIntersectionFeet := 201 } == true
#guard violatesBikeLaneRule { inBicycleLane := true, purpose := Purpose.prepareForTurn, distanceToIntersectionFeet := 199 } == false
#guard violatesBikeLaneRule { inBicycleLane := true, motorizedBicycleUseAllowedBy21207_5 := true } == false
#guard violatesBikeLaneRule { inBicycleLane := true, motorizedBicycleUseAllowedBy21207_5 := true, speedReasonable := false } == true
#guard violatesBikeLaneRule { inBicycleLane := true, motorizedBicycleUseAllowedBy21207_5 := true, endangersBicyclists := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- motor vehicle in lane, no reason (P01): no exception applies
#guard (violatesBikeLaneRule {inBicycleLane := true, purpose := Purpose.other} == true)

-- not in bicycle lane (P01): rule only covers driving in a bicycle lane
#guard (violatesBikeLaneRule {inBicycleLane := false, purpose := Purpose.other} == false)

-- not a motor vehicle (P01): rule only covers motor vehicles
#guard (violatesBikeLaneRule {inBicycleLane := true, isMotorVehicle := false, purpose := Purpose.other} == false)

-- parking where permitted (P01 P02): exception (1)
#guard (violatesBikeLaneRule {inBicycleLane := true, purpose := Purpose.parkWherePermitted} == false)

-- entering or leaving roadway (P01 P03): exception (2)
#guard (violatesBikeLaneRule {inBicycleLane := true, purpose := Purpose.enterOrLeaveRoadway} == false)

-- turn at exactly 200 feet (P01 P04): within a distance of 200 feet includes 200
#guard (violatesBikeLaneRule {inBicycleLane := true, purpose := Purpose.prepareForTurn, distanceToIntersectionFeet := 200} == false)

-- turn at 199 feet (P01 P04): within 200 feet
#guard (violatesBikeLaneRule {inBicycleLane := true, purpose := Purpose.prepareForTurn, distanceToIntersectionFeet := 199} == false)

-- turn at 201 feet (P01 P04): beyond 200 feet, exception does not apply
#guard (violatesBikeLaneRule {inBicycleLane := true, purpose := Purpose.prepareForTurn, distanceToIntersectionFeet := 201} == true)

-- turn at 50 feet (P01 P04): well within 200 feet
#guard (violatesBikeLaneRule {inBicycleLane := true, purpose := Purpose.prepareForTurn, distanceToIntersectionFeet := 50} == false)

-- turn at 500 feet (P01 P04): beyond 200 feet
#guard (violatesBikeLaneRule {inBicycleLane := true, purpose := Purpose.prepareForTurn, distanceToIntersectionFeet := 500} == true)

-- motorized bicycle, reasonable, safe (P05): (b) does not prohibit this use
#guard (violatesBikeLaneRule {inBicycleLane := true, motorizedBicycleUseAllowedBy21207_5 := true, speedReasonable := true, endangersBicyclists := false} == false)

-- motorized bicycle, unreasonable speed (P01 P05): (b) requires speed no greater than reasonable; motor vehicle with no (a) exception
#guard (violatesBikeLaneRule {inBicycleLane := true, motorizedBicycleUseAllowedBy21207_5 := true, speedReasonable := false, endangersBicyclists := false} == true)

-- motorized bicycle endangering bicyclists (P01 P05): (b) requires manner not endangering bicyclists
#guard (violatesBikeLaneRule {inBicycleLane := true, motorizedBicycleUseAllowedBy21207_5 := true, speedReasonable := true, endangersBicyclists := true} == true)

-- motorized bicycle ok, turn far away (P04 P05): turn exception fails but (b) allowance applies
#guard (violatesBikeLaneRule {inBicycleLane := true, motorizedBicycleUseAllowedBy21207_5 := true, purpose := Purpose.prepareForTurn, distanceToIntersectionFeet := 201} == false)

-- parking with unreasonable speed flag (P02): (a) exceptions do not depend on speed
#guard (violatesBikeLaneRule {inBicycleLane := true, purpose := Purpose.parkWherePermitted, speedReasonable := false} == false)

-- motorized bicycle not allowed by 21207.5 (P01 P05): (b) only applies to use pursuant to 21207.5
#guard (violatesBikeLaneRule {inBicycleLane := true, motorizedBicycleUseAllowedBy21207_5 := false, speedReasonable := true, endangersBicyclists := false, purpose := Purpose.other} == true)

end CaliforniaLaw.VEH.S21209
