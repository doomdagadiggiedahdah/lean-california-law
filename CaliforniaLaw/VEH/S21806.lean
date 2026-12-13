/-!
# Vehicle Code § 21806

Status: **passed**

## The law

Stats. 1996, Ch. 1154, Sec. 68 (AB 3020, 1995-96 session). In force from 1996-09-30.

**P01** Upon the immediate approach of an authorized emergency vehicle which is sounding a siren and which has at least one lighted lamp exhibiting red light that is visible, under normal atmospheric conditions, from a distance of 1,000 feet to the front of the vehicle, the surrounding traffic shall, except as otherwise directed by a traffic officer, do the following:

**P02** (a) (1) Except as required under paragraph (2), the driver of every other vehicle shall yield the right-of-way and shall immediately drive to the right-hand edge or curb of the highway, clear of any intersection, and thereupon shall stop and remain stopped until the authorized emergency vehicle has passed.

**P03** (2) A person driving a vehicle in an exclusive or preferential use lane shall exit that lane immediately upon determining that the exit can be accomplished with reasonable safety.

**P04** (b) The operator of every street car shall immediately stop the street car, clear of any intersection, and remain stopped until the authorized emergency vehicle has passed.

**P05** (c) All pedestrians upon the highway shall proceed to the nearest curb or place of safety and remain there until the authorized emergency vehicle has passed.
-/

/-!
## Choices made where the text is open

- A driver in an exclusive or preferential use lane: I gave only the exit-lane duty (paragraph (2) overrides paragraph (1)). The text does not say whether they must also yield and stop at the right edge after exiting.
- Whether the officer's direction overrides the lane-exit duty and the street car and pedestrian duties: I applied "except as otherwise directed by a traffic officer" to all of them, since it is in the lead-in.
- "Immediate approach" is a single yes/no input; the text gives no distance or time.
-/

/-!
## Points a checker marked as unclear or missing

- a driver in an exclusive or preferential lane gets only the exitLane duty. 'Except as required under paragraph (2)' could instead mean the driver must exit and then also yield and stop at the right edge. The Duty type cannot express both duties at once. Treating (a)(2) as replacing (a)(1) for that driver is a fair reading of the carve-out.
- whether the vehicle is an 'authorized' emergency vehicle is folded into immediateApproachOfEmergencyVehicle, and the 1,000-foot visibility is a single boolean. Both are acceptable encodings.
-/

namespace CaliforniaLaw.VEH.S21806

/-- Who the person asked about is (P02-P05). -/
inductive Role where
  /-- Driver of a vehicle other than the emergency vehicle (P02). -/
  | driver
  /-- Driver in an exclusive or preferential use lane (P03). -/
  | laneDriver
  /-- Operator of a street car (P04). -/
  | streetCarOperator
  /-- Pedestrian upon the highway (P05). -/
  | pedestrian
  deriving DecidableEq, Repr

/-- What the person must do. -/
inductive Duty where
  /-- Section imposes no duty (conditions unmet or directed otherwise). -/
  | none
  /-- Yield, drive to right-hand edge or curb clear of any intersection, stop and remain stopped until the emergency vehicle passes (P02). -/
  | yieldAndStopAtRightEdge
  /-- Exit the exclusive or preferential lane immediately once the exit can be done with reasonable safety (P03). -/
  | exitLane
  /-- Immediately stop the street car clear of any intersection and remain stopped until it passes (P04). -/
  | stopStreetCar
  /-- Proceed to the nearest curb or place of safety and remain until it passes (P05). -/
  | goToCurb
  deriving DecidableEq, Repr

/-- Facts about an approaching emergency vehicle (VEH 21806). -/
structure Case where
  /-- Who is asked about. -/
  role : Role := Role.driver
  /-- True if the approaching vehicle is an authorized emergency vehicle and its approach is immediate (P01). -/
  immediateApproachOfEmergencyVehicle : Bool := true
  /-- True if it is sounding a siren (P01). -/
  sirenSounding : Bool := true
  /-- True if it has at least one lighted lamp showing red light visible under normal atmospheric conditions from 1,000 feet to the front (P01). -/
  redLampVisible1000Feet : Bool := true
  /-- True if a traffic officer has directed otherwise (P01). -/
  directedOtherwiseByOfficer : Bool := false
  deriving DecidableEq, Repr

/-- The duty this section places on the person asked about. Does not cover the emergency vehicle driver's own duties. -/
-- P01: "Upon the immediate approach of an authorized emergency vehicle which is sounding a siren and
-- which has at least one lighted lamp exhibiting red light that is visible, under normal atmospheric
-- conditions, from a distance of 1,000 feet to the front of the vehicle, the surrounding traffic
-- shall, except as otherwise directed by a traffic officer, do the following:"
-- P02: "(a)(1) Except as required under paragraph (2), the driver of every other vehicle shall yield
-- the right-of-way and shall immediately drive to the right-hand edge or curb ... and thereupon shall
-- stop and remain stopped until the authorized emergency vehicle has passed."
-- P03: "(2) A person driving a vehicle in an exclusive or preferential use lane shall exit that lane
-- immediately upon determining that the exit can be accomplished with reasonable safety."
-- P04: "(b) The operator of every street car shall immediately stop the street car ..."
-- P05: "(c) All pedestrians upon the highway shall proceed to the nearest curb or place of safety ..."
-- A lane driver gets only the exit-lane duty (the "except as required under paragraph (2)" carve-out).
def duty (c : Case) : Duty :=
  if c.immediateApproachOfEmergencyVehicle && c.sirenSounding && c.redLampVisible1000Feet
      && !c.directedOtherwiseByOfficer then
    (match c.role with
      | Role.driver => Duty.yieldAndStopAtRightEdge
      | Role.laneDriver => Duty.exitLane
      | Role.streetCarOperator => Duty.stopStreetCar
      | Role.pedestrian => Duty.goToCurb)
  else Duty.none

#guard duty { } = Duty.yieldAndStopAtRightEdge
#guard duty { role := Role.laneDriver } = Duty.exitLane
#guard duty { role := Role.streetCarOperator } = Duty.stopStreetCar
#guard duty { role := Role.pedestrian } = Duty.goToCurb
#guard duty { sirenSounding := false } = Duty.none
#guard duty { redLampVisible1000Feet := false } = Duty.none
#guard duty { immediateApproachOfEmergencyVehicle := false } = Duty.none
#guard duty { directedOtherwiseByOfficer := true } = Duty.none
#guard duty { role := Role.pedestrian, directedOtherwiseByOfficer := true } = Duty.none
#guard duty { role := Role.laneDriver, sirenSounding := false } = Duty.none
#guard duty { role := Role.streetCarOperator, redLampVisible1000Feet := false } = Duty.none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- driver, all conditions (P01 P02): driver must yield, pull right and stop
#guard (duty {role := Role.driver} == Duty.yieldAndStopAtRightEdge)

-- lane driver, all conditions (P01 P02 P03): paragraph (2) governs exclusive/preferential lane drivers
#guard (duty {role := Role.laneDriver} == Duty.exitLane)

-- street car, all conditions (P01 P04): street car operator must stop
#guard (duty {role := Role.streetCarOperator} == Duty.stopStreetCar)

-- pedestrian, all conditions (P01 P05): pedestrian goes to curb
#guard (duty {role := Role.pedestrian} == Duty.goToCurb)

-- driver, no siren (P01): siren required
#guard (duty {role := Role.driver, sirenSounding := false} == Duty.none)

-- driver, no red lamp (P01): red lamp required
#guard (duty {role := Role.driver, redLampVisible1000Feet := false} == Duty.none)

-- driver, no immediate approach (P01): immediate approach required
#guard (duty {role := Role.driver, immediateApproachOfEmergencyVehicle := false} == Duty.none)

-- driver, officer directs otherwise (P01): except as otherwise directed by a traffic officer
#guard (duty {role := Role.driver, directedOtherwiseByOfficer := true} == Duty.none)

-- lane driver, no siren (P01): siren required
#guard (duty {role := Role.laneDriver, sirenSounding := false} == Duty.none)

-- lane driver, officer directs (P01): officer direction overrides
#guard (duty {role := Role.laneDriver, directedOtherwiseByOfficer := true} == Duty.none)

-- street car, no red lamp (P01): red lamp required
#guard (duty {role := Role.streetCarOperator, redLampVisible1000Feet := false} == Duty.none)

-- street car, officer directs (P01): officer direction overrides
#guard (duty {role := Role.streetCarOperator, directedOtherwiseByOfficer := true} == Duty.none)

-- pedestrian, no immediate approach (P01): immediate approach required
#guard (duty {role := Role.pedestrian, immediateApproachOfEmergencyVehicle := false} == Duty.none)

-- pedestrian, officer directs (P01): officer direction overrides
#guard (duty {role := Role.pedestrian, directedOtherwiseByOfficer := true} == Duty.none)

-- pedestrian, no siren and no lamp (P01): both signals missing
#guard (duty {role := Role.pedestrian, sirenSounding := false, redLampVisible1000Feet := false} == Duty.none)

end CaliforniaLaw.VEH.S21806
