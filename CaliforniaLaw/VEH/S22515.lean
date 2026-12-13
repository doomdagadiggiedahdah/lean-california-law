/-!
# Vehicle Code § 22515

Status: **passed**

## The law

Stats. 1986, Ch. 362, Sec. 3. In force from between 1986-01-01 and 1988-01-01 (exact day not in files).

**P01** (a) No person driving, or in control of, or in charge of, a motor vehicle shall permit it to stand on any highway unattended without first effectively setting the brakes thereon and stopping the motor thereof.

**P02** (b) No person in control of, or in charge of, any vehicle, other than a motor vehicle, shall permit it to stand on any highway without first effectively setting the brakes thereon, or blocking the wheels thereof, to effectively prevent the movement of the vehicle.
-/

/-!
## Choices made where the text is open

- The header has no separate fact for "unattended" (P01); it is folded into standingOnHighway. A motor vehicle standing on a highway but attended by the driver would then be counted as a violation if standingOnHighway is true. I believe a separate fact is missing from the header.
- P02: "setting the brakes ... or blocking the wheels ... to effectively prevent the movement": I read either measure as enough, so long as it is effective (the header flags are already "effective").
- P02 does not say "unattended"; I assume it applies whether or not the vehicle is attended.
- "Stand" on a highway: whether momentary stopping in traffic counts is for a court; supplied as a fact.
-/

/-!
## Points a checker marked as unclear or missing

- P02: (b) lists only 'in control of, or in charge of'. It omits 'driving', but personInControl lumps driving in with control. In practice a driver is in control, so this makes no difference.
- P01/P02: there is no separate 'unattended' fact. standingOnHighway is documented as meaning 'unattended' for motor vehicles but not for other vehicles. An attended motor vehicle standing on a highway therefore cannot be told apart from an unattended one. (a) applies only to unattended motor vehicles, while (b) applies whether or not the vehicle is attended.
-/

namespace CaliforniaLaw.VEH.S22515

/-- Kind of vehicle. P01, P02 -/
inductive VehicleKind where
  /-- A motor vehicle (P01). -/
  | motor
  /-- Any vehicle other than a motor vehicle (P02). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a vehicle standing on a highway. -/
structure Case where
  /-- Kind of vehicle. P01, P02 -/
  kind : VehicleKind := .motor
  /-- The person is driving, in control of, or in charge of the vehicle. P01, P02 -/
  personInControl : Bool := true
  /-- The vehicle is permitted to stand on a highway (motor vehicles: unattended). P01, P02 -/
  standingOnHighway : Bool := false
  /-- The brakes were effectively set. P01, P02 -/
  brakesSet : Bool := false
  /-- The motor was stopped (relevant to motor vehicles). P01 -/
  motorStopped : Bool := false
  /-- The wheels were blocked to effectively prevent movement (relevant to non-motor vehicles). P02 -/
  wheelsBlocked : Bool := false
  deriving DecidableEq, Repr

/-- Does the person violate this section? true = violation. Does not cover penalty. -/
-- P01: "No person driving, or in control of, or in charge of, a motor vehicle shall permit it
-- to stand on any highway unattended without first effectively setting the brakes thereon and
-- stopping the motor thereof." -- both brakes AND motor stop are needed.
-- P02: "No person in control of, or in charge of, any vehicle, other than a motor vehicle,
-- shall permit it to stand on any highway without first effectively setting the brakes
-- thereon, or blocking the wheels thereof" -- either one suffices.
-- The header's standingOnHighway field already covers "unattended" for motor vehicles.
def isViolation (c : Case) : Bool :=
  let missing : Bool :=
    match c.kind with
    | .motor => !(c.brakesSet && c.motorStopped)
    | .other => !(c.brakesSet || c.wheelsBlocked)
  c.personInControl && c.standingOnHighway && missing

#guard isViolation { standingOnHighway := true } == true
#guard isViolation { standingOnHighway := true, brakesSet := true } == true
#guard isViolation { standingOnHighway := true, motorStopped := true } == true
#guard isViolation { standingOnHighway := true, brakesSet := true, motorStopped := true } == false
#guard isViolation { standingOnHighway := false } == false
#guard isViolation { standingOnHighway := true, personInControl := false } == false
#guard isViolation { kind := .other, standingOnHighway := true } == true
#guard isViolation { kind := .other, standingOnHighway := true, brakesSet := true } == false
#guard isViolation { kind := .other, standingOnHighway := true, wheelsBlocked := true } == false
#guard isViolation { kind := .other, standingOnHighway := true, motorStopped := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- motor: brakes set and motor stopped (P01): both required steps done
#guard (isViolation {kind := .motor, standingOnHighway := true, brakesSet := true, motorStopped := true} == false)

-- motor: brakes only (P01): motor must also be stopped
#guard (isViolation {kind := .motor, standingOnHighway := true, brakesSet := true, motorStopped := false} == true)

-- motor: motor stopped only (P01): brakes must also be set
#guard (isViolation {kind := .motor, standingOnHighway := true, brakesSet := false, motorStopped := true} == true)

-- motor: neither (P01): neither step done
#guard (isViolation {kind := .motor, standingOnHighway := true} == true)

-- motor: wheels blocked, motor stopped, no brakes (P01): blocking wheels is not an alternative for motor vehicles
#guard (isViolation {kind := .motor, standingOnHighway := true, wheelsBlocked := true, motorStopped := true} == true)

-- motor: not standing on highway (P01): only applies when permitted to stand on a highway
#guard (isViolation {kind := .motor, standingOnHighway := false} == false)

-- motor: person not in control (P01): applies to the person driving, in control or in charge
#guard (isViolation {kind := .motor, personInControl := false, standingOnHighway := true} == false)

-- other: brakes set (P02): setting brakes suffices
#guard (isViolation {kind := .other, standingOnHighway := true, brakesSet := true} == false)

-- other: wheels blocked (P02): blocking wheels is an alternative
#guard (isViolation {kind := .other, standingOnHighway := true, wheelsBlocked := true} == false)

-- other: both (P02): secured
#guard (isViolation {kind := .other, standingOnHighway := true, brakesSet := true, wheelsBlocked := true} == false)

-- other: neither (P02): neither brakes nor wheel blocks
#guard (isViolation {kind := .other, standingOnHighway := true} == true)

-- other: motor stopped only (P02): stopping a motor does not satisfy (b)
#guard (isViolation {kind := .other, standingOnHighway := true, motorStopped := true} == true)

-- other: not standing (P02): not standing on a highway
#guard (isViolation {kind := .other, standingOnHighway := false} == false)

-- other: not in control (P02): applies to person in control or in charge
#guard (isViolation {kind := .other, personInControl := false, standingOnHighway := true} == false)

end CaliforniaLaw.VEH.S22515
