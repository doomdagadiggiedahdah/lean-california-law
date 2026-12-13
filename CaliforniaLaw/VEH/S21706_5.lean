/-!
# Vehicle Code § 21706.5

Status: **passed**

## The law

Stats. 2006, Ch. 375, Sec. 1 (SB 1610, 2005-06 session). In force from 2007-01-01.

**P01** (a) For purposes of this section, the following terms have the following meanings:

**P02** (1) “Emergency incident zone” means an area on a freeway that is within 500 feet of, and in the direction of travel of, a stationary authorized emergency vehicle that has its emergency lights activated.

**P03** Traffic in the opposite lanes of the freeway is not in an “emergency incident zone.”

**P04** (2) “Operate a vehicle in an unsafe manner” means operating a motor vehicle in violation of an act made unlawful under this division, except a violation of Section 21809.

**P05** (b) A person shall not operate a vehicle in an unsafe manner within an emergency incident zone.
-/

/-!
## Choices made where the text is open

- "In the direction of travel of" the emergency vehicle: unclear whether this is the area approaching the vehicle, or also beyond it. I rely on the header field feetAheadInDirectionOfTravel as given.
- "Within 500 feet" is read as including exactly 500 feet.
- P04 says "violation of an act made unlawful under this division" but a driver who violates only 21809 plus another act: I treat the other act as enough (violationIsOnly21809 false).
- Section says "operate a vehicle" in P05 but "motor vehicle" in P04; I treat them as the same.
-/

/-!
## Points a checker marked as unclear or missing

- 'within 500 feet of, and in the direction of travel of' — the code models the distance as measured in the direction of travel and includes exactly 500 feet. That is a fair reading.
- there is no field for whether the emergency vehicle is an 'authorized' emergency vehicle; the code assumes it is.
-/

namespace CaliforniaLaw.VEH.S21706_5

/-- Facts about a driver's conduct near a stationary emergency vehicle (VEH 21706.5). -/
structure Case where
  /-- P02: the driver is on a freeway. -/
  onFreeway : Bool := false
  /-- P02: distance in feet from the stationary authorized emergency vehicle, measured in the direction of travel; none if the driver is not in its direction of travel. -/
  feetAheadInDirectionOfTravel : Option Nat := none
  /-- P03: the driver is in the opposite lanes of the freeway (not in the zone). -/
  inOppositeLanes : Bool := false
  /-- P02: the authorized emergency vehicle is stationary. -/
  emergencyVehicleStationary : Bool := false
  /-- P02: the emergency vehicle has its emergency lights activated. -/
  emergencyLightsActivated : Bool := false
  /-- P04: the driver operated a motor vehicle in violation of some act made unlawful under this division. -/
  violatedActUnderDivision : Bool := false
  /-- P04: the only such violation is of Section 21809 (excluded from unsafe operation). -/
  violationIsOnly21809 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the driver operated a vehicle in an unsafe manner within an emergency incident zone, violating P05. Does NOT cover penalties. -/
/- Law (P02): "'Emergency incident zone' means an area on a freeway that is within 500 feet of, and in the
   direction of travel of, a stationary authorized emergency vehicle that has its emergency lights
   activated." (P03) "Traffic in the opposite lanes of the freeway is not in an 'emergency incident zone.'"
   (P04) "'Operate a vehicle in an unsafe manner' means operating a motor vehicle in violation of an act
   made unlawful under this division, except a violation of Section 21809."
   (P05) "A person shall not operate a vehicle in an unsafe manner within an emergency incident zone."
   "Within 500 feet" includes exactly 500. -/
def violatesSection (c : Case) : Bool :=
  let inZone :=
    c.onFreeway && !c.inOppositeLanes && c.emergencyVehicleStationary && c.emergencyLightsActivated &&
      (match c.feetAheadInDirectionOfTravel with
       | none => false
       | some d => decide (d ≤ 500))
  inZone && c.violatedActUnderDivision && !c.violationIsOnly21809

-- Tests
#guard violatesSection { onFreeway := true, feetAheadInDirectionOfTravel := some 500, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true }
#guard !violatesSection { onFreeway := true, feetAheadInDirectionOfTravel := some 501, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true }
#guard violatesSection { onFreeway := true, feetAheadInDirectionOfTravel := some 0, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true }
#guard !violatesSection { onFreeway := true, feetAheadInDirectionOfTravel := none, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true }
#guard !violatesSection { onFreeway := true, feetAheadInDirectionOfTravel := some 100, inOppositeLanes := true, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true }
#guard !violatesSection { onFreeway := true, feetAheadInDirectionOfTravel := some 100, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true, violationIsOnly21809 := true }
#guard !violatesSection { onFreeway := true, feetAheadInDirectionOfTravel := some 100, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := false }
#guard !violatesSection { onFreeway := true, feetAheadInDirectionOfTravel := some 100, emergencyVehicleStationary := true, emergencyLightsActivated := false, violatedActUnderDivision := true }
#guard !violatesSection { onFreeway := false, feetAheadInDirectionOfTravel := some 100, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true }
#guard !violatesSection { onFreeway := true, feetAheadInDirectionOfTravel := some 100, emergencyVehicleStationary := false, emergencyLightsActivated := true, violatedActUnderDivision := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 200 ft, violation (P02 P04 P05): unsafe operation in zone
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := some 200, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true} == true)

-- exactly 500 ft (P02): within 500 feet
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := some 500, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true} == true)

-- 499 ft (P02): within 500 feet
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := some 499, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true} == true)

-- 501 ft (P02): outside zone
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := some 501, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true} == false)

-- 0 ft (P02): within 500 feet
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := some 0, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true} == true)

-- not in direction of travel (P02): zone is in direction of travel
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := none, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true} == false)

-- opposite lanes (P03): opposite lanes not in zone
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := some 100, inOppositeLanes := true, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true} == false)

-- not freeway (P02): zone is on a freeway
#guard (violatesSection {onFreeway := false, feetAheadInDirectionOfTravel := some 100, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true} == false)

-- emergency vehicle moving (P02): must be stationary
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := some 100, emergencyVehicleStationary := false, emergencyLightsActivated := true, violatedActUnderDivision := true} == false)

-- lights off (P02): lights must be activated
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := some 100, emergencyVehicleStationary := true, emergencyLightsActivated := false, violatedActUnderDivision := true} == false)

-- no violation of division (P04): not unsafe manner
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := some 100, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := false} == false)

-- only 21809 (P04): 21809 violation excluded
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := some 100, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true, violationIsOnly21809 := true} == false)

-- only 21809 at 501 ft (P02 P04): outside zone and excluded
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := some 501, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true, violationIsOnly21809 := true} == false)

-- opposite lanes at 500 ft (P02 P03): opposite lanes excluded
#guard (violatesSection {onFreeway := true, feetAheadInDirectionOfTravel := some 500, inOppositeLanes := true, emergencyVehicleStationary := true, emergencyLightsActivated := true, violatedActUnderDivision := true} == false)

end CaliforniaLaw.VEH.S21706_5
