/-!
# Vehicle Code § 21254

Status: **passed**

## The law

Stats. 1999, Ch. 140, Sec. 6 (SB 186, 1999-00 session). In force from 2000-01-01.

**P01** A motor vehicle that was originally designated as a low-speed vehicle and that has been modified or altered to exceed 25 miles per hour shall not qualify for the relaxed federal Motor Vehicle Safety Standards established for low-speed vehicles and instead shall meet all federal Motor Vehicle Safety Standards for a passenger vehicle.
-/

/-!
## Choices made where the text is open

- "Modified or altered to exceed 25 miles per hour" is read as: modified, and the resulting top speed is over 25. I don't check that the modification caused the extra speed.
- The text says "exceed 25", so exactly 25 mph is not enough.
-/

/-!
## Points a checker marked as unclear or missing

- 'modified or altered to exceed 25 mph' implies the modification causes the speed to go over 25. The code only checks a modified flag together with the current max speed. If an LSV was modified for some unrelated reason and its speed is somehow above 25, the code returns fullPassenger. That is a fair simplification, since an LSV is by definition capped at 25 mph.
- maxSpeedMph is a Nat, so the code cannot express a fractional speed just over 25 (e.g. 25.5 mph). By the words such a vehicle exceeds 25 mph, but no Nat can represent it.
- there is no date fact, so the code cannot express the in-force date of 2000-01-01.
-/

namespace CaliforniaLaw.VEH.S21254

/-- Facts about a motor vehicle. -/
structure Case where
  /-- The vehicle was originally designated as a low-speed vehicle (P01). -/
  originallyLowSpeedVehicle : Bool := false
  /-- The vehicle has been modified or altered (P01). -/
  modifiedOrAltered : Bool := false
  /-- The vehicle's maximum speed after modification, in miles per hour (P01). -/
  maxSpeedMph : Nat := 0
  deriving DecidableEq, Repr

/-- Which federal Motor Vehicle Safety Standards (FMVSS) apply. -/
inductive Standards where
  /-- The vehicle must meet all FMVSS for a passenger vehicle; it does not qualify for the relaxed low-speed standards (P01). -/
  | fullPassenger
  /-- This section does not say (vehicle is not an originally-low-speed vehicle modified to exceed 25 mph). -/
  | notAddressed
  deriving DecidableEq, Repr

/-- fullPassenger if the vehicle was originally designated low-speed, has been modified or altered, and now exceeds 25 mph (strictly more); otherwise notAddressed. Does NOT cover whether an unmodified low-speed vehicle qualifies for relaxed standards. -/
/- "A motor vehicle that was originally designated as a low-speed vehicle and that has been modified or altered to
   exceed 25 miles per hour shall not qualify for the relaxed federal Motor Vehicle Safety Standards ... and instead
   shall meet all federal Motor Vehicle Safety Standards for a passenger vehicle." -/
def applicableStandards (c : Case) : Standards :=
  if c.originallyLowSpeedVehicle && c.modifiedOrAltered && decide (c.maxSpeedMph > 25) then
    Standards.fullPassenger
  else Standards.notAddressed

#guard applicableStandards {} == Standards.notAddressed
#guard applicableStandards { originallyLowSpeedVehicle := true, modifiedOrAltered := true, maxSpeedMph := 26 } == Standards.fullPassenger
#guard applicableStandards { originallyLowSpeedVehicle := true, modifiedOrAltered := true, maxSpeedMph := 25 } == Standards.notAddressed
#guard applicableStandards { originallyLowSpeedVehicle := true, modifiedOrAltered := true, maxSpeedMph := 24 } == Standards.notAddressed
#guard applicableStandards { originallyLowSpeedVehicle := true, modifiedOrAltered := false, maxSpeedMph := 30 } == Standards.notAddressed
#guard applicableStandards { originallyLowSpeedVehicle := false, modifiedOrAltered := true, maxSpeedMph := 30 } == Standards.notAddressed
#guard applicableStandards { originallyLowSpeedVehicle := true, modifiedOrAltered := true, maxSpeedMph := 100 } == Standards.fullPassenger
#guard applicableStandards { maxSpeedMph := 40 } == Standards.notAddressed

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- modified LSV at 26 mph (P01): exceeds 25 mph
#guard (applicableStandards {originallyLowSpeedVehicle := true, modifiedOrAltered := true, maxSpeedMph := 26} == Standards.fullPassenger)

-- modified LSV at exactly 25 mph (P01): 25 does not exceed 25
#guard (applicableStandards {originallyLowSpeedVehicle := true, modifiedOrAltered := true, maxSpeedMph := 25} == Standards.notAddressed)

-- modified LSV at 24 mph (P01): below limit
#guard (applicableStandards {originallyLowSpeedVehicle := true, modifiedOrAltered := true, maxSpeedMph := 24} == Standards.notAddressed)

-- modified LSV at 40 mph (P01): well over 25
#guard (applicableStandards {originallyLowSpeedVehicle := true, modifiedOrAltered := true, maxSpeedMph := 40} == Standards.fullPassenger)

-- not originally LSV, modified 40 (P01): must be originally designated LSV
#guard (applicableStandards {originallyLowSpeedVehicle := false, modifiedOrAltered := true, maxSpeedMph := 40} == Standards.notAddressed)

-- LSV unmodified at 30 (P01): must have been modified or altered
#guard (applicableStandards {originallyLowSpeedVehicle := true, modifiedOrAltered := false, maxSpeedMph := 30} == Standards.notAddressed)

-- LSV unmodified at 25 (P01): no modification, no excess
#guard (applicableStandards {originallyLowSpeedVehicle := true, modifiedOrAltered := false, maxSpeedMph := 25} == Standards.notAddressed)

-- not LSV not modified at 60 (P01): none of the conditions
#guard (applicableStandards {originallyLowSpeedVehicle := false, modifiedOrAltered := false, maxSpeedMph := 60} == Standards.notAddressed)

-- default (P01): nothing met
#guard (applicableStandards {} == Standards.notAddressed)

-- modified LSV at 0 (P01): does not exceed 25
#guard (applicableStandards {originallyLowSpeedVehicle := true, modifiedOrAltered := true, maxSpeedMph := 0} == Standards.notAddressed)

-- not LSV modified at 26 (P01): not originally LSV
#guard (applicableStandards {originallyLowSpeedVehicle := false, modifiedOrAltered := true, maxSpeedMph := 26} == Standards.notAddressed)

-- LSV unmodified at 26 (P01): not modified or altered
#guard (applicableStandards {originallyLowSpeedVehicle := true, modifiedOrAltered := false, maxSpeedMph := 26} == Standards.notAddressed)

end CaliforniaLaw.VEH.S21254
