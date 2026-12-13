/-!
# Vehicle Code § 21756

Status: **passed**

## The law

Stats. 1959, Ch. 969. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** (a) The driver of a vehicle overtaking any interurban electric or streetcar stopped or about to stop for the purpose of receiving or discharging any passenger shall stop the vehicle to the rear of the nearest running board or door of such car and thereupon remain standing until all passengers have boarded the car or upon alighting have reached a place of safety, except as provided in subdivision (b) hereof.

**P02** (b) Where a safety zone has been established or at an intersection where traffic is controlled by an officer or a traffic control signal device, a vehicle need not be brought to a stop
before passing any interurban electric or streetcar but may proceed past such car at a speed not greater than 10 miles per hour and with due caution for the safety of pedestrians.

**P03** (c) Whenever any trolley coach or bus has stopped at a safety zone to receive or discharge passengers, a vehicle may proceed past such trolley coach or bus at a speed not greater than 10 miles per hour.
-/

/-!
## Choices made where the text is open

- (b) P02: does the 10 mph permission apply only when the driver is overtaking a streetcar stopped or about to stop (the situation in (a)), or to any passing of a streetcar? I required the (a) situation.
- (b) P02: does "where a safety zone has been established" mean one at the streetcar's stop, or anywhere? I used the single input field as given.
- (b) P02: does the 10 mph limit apply even when passengers are already safe? I did not require passengers to be unsafe.
- (c) P03: I did not require the driver to be overtaking for the 10 mph permission.
- (a) P01: I required that passengers are not yet safe for the duty to stop to apply, as the header describes.
- Whether `mustStop` is true when all passengers have already boarded or reached safety (duty to stop vs. duty to remain standing).
- Whether the P02 10 mph limit applies to a streetcar that is not stopped/about to stop for passengers, or when the driver is not overtaking.
- Whether the P03 10 mph permission requires the driver to be overtaking the trolley coach or bus.
- Whether a streetcar "stopped at a safety zone" (stoppedAtSafetyZone) without safetyZoneEstablished set triggers P02.
-/

/-!
## Points a checker marked as unclear or missing

- the code does not require overtaking for the (c) trolley coach/bus permission. (c) says 'proceed past' and does not say 'overtaking', so this is a fair reading.
- the 'due caution for the safety of pedestrians' condition in (b) is not modeled.
-/

namespace CaliforniaLaw.VEH.S21756

/-- Kind of public transit vehicle the driver is dealing with (P01 to P03). -/
inductive TransitKind where
  /-- Interurban electric car or streetcar (P01, P02). -/
  | streetcar
  /-- Trolley coach or bus (P03). -/
  | trolleyCoachOrBus
  /-- Anything else; this section does not apply. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a driver passing a transit vehicle (P01 to P03). -/
structure Case where
  /-- Kind of transit vehicle. -/
  kind : TransitKind := TransitKind.other
  /-- The driver is overtaking the transit vehicle (P01). -/
  overtaking : Bool := false
  /-- The transit vehicle is stopped or about to stop to receive or discharge passengers (P01). -/
  stoppedOrAboutToStop : Bool := false
  /-- The transit vehicle has stopped at a safety zone to receive or discharge passengers (P03). -/
  stoppedAtSafetyZone : Bool := false
  /-- A safety zone has been established (P02). -/
  safetyZoneEstablished : Bool := false
  /-- The place is an intersection where traffic is controlled by an officer or a traffic control signal device (P02). -/
  controlledIntersection : Bool := false
  /-- Some passengers have not yet boarded, or have alighted but not yet reached a place of safety (P01). -/
  passengersNotYetSafe : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver must stop to the rear of the nearest running board or door and remain standing while passengers are not yet safe (P01), i.e. the P01 duty applies and neither exception in (b) applies. Does NOT cover trolley coaches or buses (P03). -/
/- (a): "The driver of a vehicle overtaking any interurban electric or streetcar stopped or about to
   stop for the purpose of receiving or discharging any passenger shall stop the vehicle to the rear
   of the nearest running board or door of such car and thereupon remain standing until all passengers
   have boarded the car or upon alighting have reached a place of safety, except as provided in
   subdivision (b) hereof."
   (b): "Where a safety zone has been established or at an intersection where traffic is controlled by
   an officer or a traffic control signal device, a vehicle need not be brought to a stop".
   READING: "or" in (b) means either condition alone lifts the duty. -/
def mustStop (c : Case) : Bool :=
  decide (c.kind = TransitKind.streetcar)
    && c.overtaking
    && c.stoppedOrAboutToStop
    && c.passengersNotYetSafe
    && !(c.safetyZoneEstablished || c.controlledIntersection)

/-- Maximum speed in miles per hour at which the driver may pass under the exceptions (P02 for streetcars, P03 for trolley coaches/buses at a safety zone). `none` if no such speed permission applies. Does NOT cover other speed limits. -/
/- (b): "... but may proceed past such car at a speed not greater than 10 miles per hour and with due
   caution for the safety of pedestrians." (c): "Whenever any trolley coach or bus has stopped at a
   safety zone to receive or discharge passengers, a vehicle may proceed past such trolley coach or
   bus at a speed not greater than 10 miles per hour."
   READING: the (b) permission is tied to the (a) situation (overtaking a streetcar that is stopped
   or about to stop) and to either (b) condition; passengersNotYetSafe is not required for it.
   The (c) permission does not need overtaking. -/
def passingSpeedLimitMph (c : Case) : Option Nat :=
  if decide (c.kind = TransitKind.streetcar) && c.overtaking && c.stoppedOrAboutToStop
      && (c.safetyZoneEstablished || c.controlledIntersection) then some 10
  else if decide (c.kind = TransitKind.trolleyCoachOrBus) && c.stoppedAtSafetyZone then some 10
  else none

#guard mustStop ({ kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true } : Case) = true
#guard mustStop ({ kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := false } : Case) = false
#guard mustStop ({ kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := false, passengersNotYetSafe := true } : Case) = false
#guard mustStop ({ kind := TransitKind.streetcar, overtaking := false, stoppedOrAboutToStop := true, passengersNotYetSafe := true } : Case) = false
#guard mustStop ({ kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true, safetyZoneEstablished := true } : Case) = false
#guard mustStop ({ kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true, controlledIntersection := true } : Case) = false
#guard mustStop ({ kind := TransitKind.trolleyCoachOrBus, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true } : Case) = false
#guard mustStop ({ kind := TransitKind.other, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true } : Case) = false
#guard passingSpeedLimitMph ({ kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, safetyZoneEstablished := true } : Case) = some 10
#guard passingSpeedLimitMph ({ kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, controlledIntersection := true } : Case) = some 10
#guard passingSpeedLimitMph ({ kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true } : Case) = none
#guard passingSpeedLimitMph ({ kind := TransitKind.trolleyCoachOrBus, stoppedAtSafetyZone := true } : Case) = some 10
#guard passingSpeedLimitMph ({ kind := TransitKind.trolleyCoachOrBus, stoppedAtSafetyZone := false } : Case) = none
#guard passingSpeedLimitMph ({ kind := TransitKind.other, stoppedAtSafetyZone := true, safetyZoneEstablished := true } : Case) = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- streetcar stopping, no exception (P01): basic duty to stop
#guard (mustStop {kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true} == true)

-- streetcar not overtaking (P01): duty applies to overtaking drivers
#guard (mustStop {kind := TransitKind.streetcar, overtaking := false, stoppedOrAboutToStop := true, passengersNotYetSafe := true} == false)

-- streetcar not stopping (P01): car must be stopped or about to stop for passengers
#guard (mustStop {kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := false, passengersNotYetSafe := true} == false)

-- streetcar, safety zone (P01 P02): exception (b) safety zone
#guard (mustStop {kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true, safetyZoneEstablished := true} == false)

-- streetcar, controlled intersection (P01 P02): exception (b) controlled intersection
#guard (mustStop {kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true, controlledIntersection := true} == false)

-- streetcar, both exceptions (P02): exception applies
#guard (mustStop {kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true, safetyZoneEstablished := true, controlledIntersection := true} == false)

-- bus no stop duty (P01 P03): P01 covers only interurban electric or streetcars
#guard (mustStop {kind := TransitKind.trolleyCoachOrBus, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true} == false)

-- other vehicle no stop duty (P01): section does not apply
#guard (mustStop {kind := TransitKind.other, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true} == false)

-- streetcar safety zone speed (P02): not greater than 10 mph
#guard (passingSpeedLimitMph {kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true, safetyZoneEstablished := true} == some 10)

-- streetcar controlled intersection speed (P02): not greater than 10 mph
#guard (passingSpeedLimitMph {kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true, controlledIntersection := true} == some 10)

-- streetcar no exception speed (P01 P02): must stop; no passing permission
#guard (passingSpeedLimitMph {kind := TransitKind.streetcar, overtaking := true, stoppedOrAboutToStop := true, passengersNotYetSafe := true} == (none : Option Nat))

-- bus at safety zone speed (P03): P03 10 mph
#guard (passingSpeedLimitMph {kind := TransitKind.trolleyCoachOrBus, overtaking := true, stoppedOrAboutToStop := true, stoppedAtSafetyZone := true, safetyZoneEstablished := true} == some 10)

-- bus not at safety zone (P03): P03 requires stop at safety zone
#guard (passingSpeedLimitMph {kind := TransitKind.trolleyCoachOrBus, overtaking := true, stoppedOrAboutToStop := true, stoppedAtSafetyZone := false} == (none : Option Nat))

-- bus at controlled intersection only (P02 P03): intersection exception is for streetcars only
#guard (passingSpeedLimitMph {kind := TransitKind.trolleyCoachOrBus, overtaking := true, stoppedOrAboutToStop := true, controlledIntersection := true} == (none : Option Nat))

-- other vehicle speed (P02 P03): section does not apply
#guard (passingSpeedLimitMph {kind := TransitKind.other, overtaking := true, stoppedOrAboutToStop := true, stoppedAtSafetyZone := true, safetyZoneEstablished := true, controlledIntersection := true} == (none : Option Nat))

end CaliforniaLaw.VEH.S21756
