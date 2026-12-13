/-!
# Vehicle Code § 21809

Status: **passed**

## The law

Stats. 2025, Ch. 58, Sec. 1 (AB 390, 2025-26 session). In force from 2026-01-01.

**P01** (a) A person driving a vehicle on a highway approaching a stationary authorized emergency vehicle that is displaying emergency lights, a stationary tow truck that is displaying flashing amber warning lights, a stationary marked highway maintenance vehicle that is displaying flashing amber warning lights, or any other stationary vehicle displaying flashing hazard lights or another warning device, including, but not limited to, cones, flares, or retroreflective devices, shall approach with due caution and, before passing in a lane immediately adjacent to the authorized emergency vehicle, tow truck, highway maintenance vehicle, or any other vehicle, absent other direction by a peace officer, proceed to do one of the following:

**P02** (1) Make a lane change into an available
lane not immediately adjacent to the authorized emergency vehicle that is displaying emergency lights, a stationary tow truck that is displaying flashing amber warning lights, a stationary marked highway maintenance vehicle that is displaying flashing amber warning lights, or any other stationary vehicle displaying flashing hazard lights or another warning device, including, but not limited to, cones, flares, or retroreflective devices, with due regard for safety and traffic conditions, if practicable and not prohibited by law.

**P03** (2) If the maneuver described in paragraph (1) would be unsafe or impracticable, slow to a reasonable and prudent speed that is safe for existing weather, road, and vehicular or pedestrian traffic conditions.

**P04** (b) A violation of subdivision (a) is an infraction, punishable by a fine of not more than fifty dollars ($50).

**P05** (c) The requirements of subdivision (a) do not apply if the stationary authorized emergency vehicle that is displaying emergency lights, the stationary tow truck that is displaying flashing amber warning lights, the stationary marked highway maintenance vehicle that is displaying flashing amber warning lights, or any other stationary vehicle displaying flashing hazard lights or another warning device, including, but not limited to, cones, flares, or retroreflective devices, is not adjacent to the highway or is separated from the highway by a protective physical barrier.

**P06** (d) For the purposes of this section, “highway maintenance vehicle” means a vehicle used for the maintenance of highways and roadways in this state and is either of the following:

**P07** (1) Owned or operated by the Department of Transportation, a county, or a
municipality or other political subdivision of this state.

**P08** (2) Owned or operated by a contractor under contract with the Department of Transportation, a county, a municipality, or other political subdivision of this state to maintain highways, roadways, or both.
-/

/-!
## Choices made where the text is open

- P01 says "absent other direction by a peace officer". It could excuse the lane change or slowing only, or it could excuse the whole duty including due caution. I applied it to the lane change or slowing only. The due-caution duty still applies.
- P01 says the driver "shall approach with due caution", but it names passing in an adjacent lane only for the lane change or slowing. I applied due caution to any driver approaching a covered vehicle on a highway, whether or not passing in an adjacent lane.
- A maintenance vehicle that is not a qualifying "highway maintenance vehicle" under P06 to P08 is treated as not covered. The section could also cover it as "any other stationary vehicle displaying flashing hazard lights". A person should decide this. I did not model the second route.
- P01 uses "marked highway maintenance vehicle". P06 defines "highway maintenance vehicle" without "marked". The header has one flag for both, and I used it.
- P02 sets the lane-change duty "if practicable and not prohibited by law". P03 sets the slowing duty when the lane change "would be unsafe or impracticable". These two conditions may not cover the same cases, for example a lane change that is lawful, safe and practicable but not "available". I used the single laneChangePossible field from the header.
- If laneChangePossible is false but the driver changed lanes anyway, I required slowing. That follows the header's wording. A person may decide that a lane change should also satisfy the duty.
- P04 sets a maximum fine of $50. maxFineCents returns that maximum. It does not cover penalty assessments or other consequences.
- Maintenance vehicle with amber lights that does not meet the P06 definition: it may still count as "any other stationary vehicle displaying ... another warning device".
- Driver not passing in an adjacent lane, or directed by a peace officer, but not approaching with due caution: unclear whether the due-caution duty is limited by those conditions.
- Lane change impracticable but the driver changed lanes anyway without slowing.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says 'proceed to do one of the following', but P03 lets the driver slow only when a lane change would be unsafe or impracticable. The code treats slowing instead of an available lane change as a violation. That is a fair reading of P03's condition.
- the code reads 'absent other direction by a peace officer' as excusing only the lane-change-or-slow step, not due caution.
- P01 says 'do one of the following', but P03 makes slowing the alternative only 'if the maneuver described in paragraph (1) would be unsafe or impracticable'. The code treats slowing alone as a violation when a lane change was possible. That is a fair reading of the conditional in P03.
- a 'maintenance' vehicle with amber lights that fails the P06-P08 definition is treated by the code as covered by the catch-all ('another warning device'). Flashing amber warning lights are plausibly a warning device, so this is a fair reading. The opposite reading would remove the duty in that case.
- 'with due regard for safety and traffic conditions' for the manner of the lane change is folded into changedLane and is not separately modeled.
-/

namespace CaliforniaLaw.VEH.S21809

/-- Kind of stationary vehicle approached (P01). -/
inductive StationaryKind where
  /-- Authorized emergency vehicle displaying emergency lights. -/
  | emergencyWithLights
  /-- Tow truck displaying flashing amber warning lights. -/
  | towTruckAmber
  /-- Marked highway maintenance vehicle displaying flashing amber warning lights. -/
  | maintenanceAmber
  /-- Any other vehicle displaying flashing hazard lights or another warning device (cones, flares, retroreflective devices). -/
  | otherWarning
  /-- A vehicle with none of the above displays. -/
  | none
  deriving DecidableEq, Repr

/-- One driver approaching one stationary vehicle. -/
structure Case where
  /-- True if the driver is driving on a highway (P01). -/
  onHighway : Bool := true
  /-- Kind of stationary vehicle approached (P01). -/
  kind : StationaryKind := StationaryKind.none
  /-- True if the maintenance vehicle is used for highway/roadway maintenance and is owned or operated by Caltrans, a county, a municipality or other political subdivision, or by a contractor under contract with one of them (P06, P07, P08). Only matters when kind is maintenanceAmber. -/
  maintenanceVehicleQualifies : Bool := false
  /-- True if the stationary vehicle is not adjacent to the highway (P05). -/
  notAdjacentToHighway : Bool := false
  /-- True if it is separated from the highway by a protective physical barrier (P05). -/
  separatedByBarrier : Bool := false
  /-- True if the driver is passing in a lane immediately adjacent to the stationary vehicle (P01). -/
  passingInAdjacentLane : Bool := true
  /-- True if a peace officer directed otherwise (P01). -/
  officerDirectedOtherwise : Bool := false
  /-- True if a lane change into an available non-adjacent lane was safe, practicable and not prohibited by law (P02, P03). -/
  laneChangePossible : Bool := false
  /-- True if the driver changed into a non-adjacent lane (P02). -/
  changedLane : Bool := false
  /-- True if the driver slowed to a reasonable and prudent speed safe for weather, road and traffic conditions (P03). -/
  slowedToSafeSpeed : Bool := false
  /-- True if the driver approached with due caution (P01). -/
  approachedWithDueCaution : Bool := true
  deriving DecidableEq, Repr

-- Helper: subdivision (a) applies at all. Needs a highway, a stationary vehicle of a listed kind
-- and, per (c), the vehicle must be adjacent to the highway and not behind a protective physical
-- barrier. A maintenance vehicle failing the definition in (d) is still covered by the catch-all
-- "any other stationary vehicle displaying flashing hazard lights or another warning device",
-- so maintenanceVehicleQualifies does not change the result.
def dutyApplies (c : Case) : Bool :=
  c.onHighway
  && (match c.kind with
      | .none => false
      | _ => true)
  && !(c.notAdjacentToHighway || c.separatedByBarrier)

/-- Whether the driver violated subdivision (a): the duty applies (P01, P05, P06 to P08) and the driver did not approach with due caution or did not change lanes when possible, or when not possible did not slow safely (P02, P03). -/
-- "shall approach with due caution and, before passing in a lane immediately adjacent to the
-- [vehicle], absent other direction by a peace officer, proceed to do one of the following: (1) Make
-- a lane change into an available lane not immediately adjacent ... if practicable ...; (2) If the
-- maneuver described in paragraph (1) would be unsafe or impracticable, slow to a reasonable and
-- prudent speed ..." and "(c) The requirements of subdivision (a) do not apply if the [vehicle] is
-- not adjacent to the highway or is separated from the highway by a protective physical barrier."
-- Reading: due caution is always required when (a) applies; the lane-change-or-slow duty applies only
-- when passing in an adjacent lane and no officer directed otherwise.
def violates (c : Case) : Bool :=
  dutyApplies c
  && (!c.approachedWithDueCaution
      || (c.passingInAdjacentLane && !c.officerDirectedOtherwise
          && (if c.laneChangePossible then !c.changedLane else !c.slowedToSafeSpeed)))

/-- Maximum fine in cents for the driver's violation (P04): 5000 if violates, otherwise 0. Does not cover other penalties or assessments. -/
-- "A violation of subdivision (a) is an infraction, punishable by a fine of not more than fifty dollars ($50)."
def maxFineCents (c : Case) : Nat :=
  if violates c then 5000 else 0

#guard !(violates {})
#guard violates { kind := .emergencyWithLights }
#guard !(violates { kind := .emergencyWithLights, changedLane := true, laneChangePossible := true })
#guard !(violates { kind := .emergencyWithLights, laneChangePossible := false, slowedToSafeSpeed := true })
#guard violates { kind := .emergencyWithLights, laneChangePossible := true, slowedToSafeSpeed := true }
#guard violates { kind := .towTruckAmber, approachedWithDueCaution := false, changedLane := true, laneChangePossible := true }
#guard violates { kind := .maintenanceAmber, maintenanceVehicleQualifies := false }
#guard violates { kind := .maintenanceAmber, maintenanceVehicleQualifies := true }
#guard !(violates { kind := .otherWarning, notAdjacentToHighway := true })
#guard !(violates { kind := .otherWarning, separatedByBarrier := true })
#guard !(violates { kind := .otherWarning, onHighway := false })
#guard !(violates { kind := .otherWarning, officerDirectedOtherwise := true })
#guard violates { kind := .otherWarning, officerDirectedOtherwise := true, approachedWithDueCaution := false }
#guard !(violates { kind := .otherWarning, passingInAdjacentLane := false })
#guard maxFineCents { kind := .otherWarning } == 5000
#guard maxFineCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- emergency vehicle, changed lanes (P01 P02): made the lane change
#guard (violates {kind := StationaryKind.emergencyWithLights, laneChangePossible := true, changedLane := true} == false)

-- emergency vehicle, could change but only slowed (P01 P02 P03): slowing is only allowed if lane change unsafe or impracticable
#guard (violates {kind := StationaryKind.emergencyWithLights, laneChangePossible := true, changedLane := false, slowedToSafeSpeed := true} == true)

-- fine for not changing lanes (P02 P04): fine not more than $50
#guard (maxFineCents {kind := StationaryKind.emergencyWithLights, laneChangePossible := true, changedLane := false, slowedToSafeSpeed := true} == 5000)

-- tow truck, change impossible, slowed (P01 P03): slowed when lane change impracticable
#guard (violates {kind := StationaryKind.towTruckAmber, laneChangePossible := false, slowedToSafeSpeed := true} == false)

-- tow truck, change impossible, did not slow (P01 P03): neither option done
#guard (violates {kind := StationaryKind.towTruckAmber, laneChangePossible := false, slowedToSafeSpeed := false} == true)

-- changed lane without due caution (P01): must approach with due caution
#guard (violates {kind := StationaryKind.emergencyWithLights, laneChangePossible := true, changedLane := true, approachedWithDueCaution := false} == true)

-- no warning display (P01): duty only for listed displays
#guard (violates {kind := StationaryKind.none, laneChangePossible := true} == false)

-- separated by barrier (P05): barrier exception
#guard (violates {kind := StationaryKind.emergencyWithLights, separatedByBarrier := true, laneChangePossible := true} == false)

-- not adjacent to highway (P05): not-adjacent exception
#guard (violates {kind := StationaryKind.towTruckAmber, notAdjacentToHighway := true} == false)

-- officer directed otherwise (P01): absent other direction by a peace officer
#guard (violates {kind := StationaryKind.emergencyWithLights, officerDirectedOtherwise := true, laneChangePossible := true} == false)

-- not on highway (P01): applies to driving on a highway
#guard (violates {onHighway := false, kind := StationaryKind.emergencyWithLights, laneChangePossible := true} == false)

-- qualifying maintenance vehicle, did not slow (P01 P03 P06 P07): duty applies, neither option done
#guard (violates {kind := StationaryKind.maintenanceAmber, maintenanceVehicleQualifies := true, laneChangePossible := false} == true)

-- qualifying maintenance vehicle, fine (P04 P06 P08): $50 max
#guard (maxFineCents {kind := StationaryKind.maintenanceAmber, maintenanceVehicleQualifies := true, laneChangePossible := false} == 5000)

-- cones on other vehicle, could change, didn't (P01 P02): other warning device covered
#guard (violates {kind := StationaryKind.otherWarning, laneChangePossible := true} == true)

-- not passing in adjacent lane (P01): lane-change duty is before passing in adjacent lane
#guard (violates {kind := StationaryKind.emergencyWithLights, passingInAdjacentLane := false, laneChangePossible := true} == false)

-- no violation no fine (P04): no violation
#guard (maxFineCents {kind := StationaryKind.emergencyWithLights, laneChangePossible := true, changedLane := true} == 0)

-- barrier exception fine zero (P04 P05): no violation
#guard (maxFineCents {kind := StationaryKind.otherWarning, separatedByBarrier := true} == 0)

-- audit 1 case 0 (whole section): Opposing argument: a vehicle that fails the definition in (d) is not a 'highway maintenance vehicle', so the duty never applies. But the catch-all covers 'any other stationary vehicle' displaying flashing hazard lights or another warning device, and the section itself calls flashing amber lights 'warning lights', so the duty still applies. With defaults (adjacent lane, lane change not possible, did not slow), the driver violated (a)(2).
#guard (violates { kind := StationaryKind.maintenanceAmber, maintenanceVehicleQualifies := false } == true)

end CaliforniaLaw.VEH.S21809
