/-!
# Vehicle Code § 23120

Status: **passed**

## The law

Stats. 1959, Ch. 531. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** No person shall operate a motor vehicle while wearing glasses having a temple width of one-half inch or more if any part of such temple extends below the horizontal center of the lens so as to interfere with lateral vision.
-/

/-!
## Choices made where the text is open

- Must the temple actually interfere with lateral vision, or is it enough that it extends below the lens center? I required both ("so as to interfere").
- Is the interference judged objectively or case by case? I take the input fact as given.
- A temple half an inch or wider that extends below the horizontal center of the lens but does not in fact interfere with lateral vision: "so as to interfere" can be read as a separate requirement or as the legislature's description of what such a temple does.
-/

/-!
## Points a checker marked as unclear or missing

- 'so as to interfere with lateral vision' could be a separate required condition or just a description of what any extension below the lens center does. The code requires actual interference, which is a fair reading.
-/

namespace CaliforniaLaw.VEH.S23120

/-- Facts about a driver wearing glasses (P01). -/
structure Case where
  /-- True if the person is operating a motor vehicle (P01). -/
  operatingMotorVehicle : Bool := false
  /-- True if the person is wearing glasses (P01). -/
  wearingGlasses : Bool := false
  /-- Temple width of the glasses in hundredths of an inch; one-half inch is 50 (P01). -/
  templeWidthHundredthsInch : Nat := 0
  /-- True if any part of the temple extends below the horizontal center of the lens (P01). -/
  templeBelowLensCenter : Bool := false
  /-- True if that extension interferes with lateral vision (P01). -/
  interferesLateralVision : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person violates the section (true = prohibited conduct). Does NOT cover penalty. -/
-- P01: "No person shall operate a motor vehicle while wearing glasses having a temple width of
-- one-half inch or more if any part of such temple extends below the horizontal center of the
-- lens so as to interfere with lateral vision."
-- Reading: all conditions are required, including actual interference with lateral vision.
def violates (c : Case) : Bool :=
  c.operatingMotorVehicle && c.wearingGlasses &&
  decide (50 ≤ c.templeWidthHundredthsInch) &&
  c.templeBelowLensCenter && c.interferesLateralVision

def wide : Case :=
  { operatingMotorVehicle := true, wearingGlasses := true, templeWidthHundredthsInch := 50,
    templeBelowLensCenter := true, interferesLateralVision := true }

#guard violates wide = true
#guard violates { wide with templeWidthHundredthsInch := 49 } = false
#guard violates { wide with templeWidthHundredthsInch := 51 } = true
#guard violates { wide with templeWidthHundredthsInch := 0 } = false
#guard violates { wide with operatingMotorVehicle := false } = false
#guard violates { wide with wearingGlasses := false } = false
#guard violates { wide with templeBelowLensCenter := false } = false
#guard violates { wide with interferesLateralVision := false } = false
#guard violates {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- half-inch temple below center (P01): one-half inch or more
#guard (violates {operatingMotorVehicle := true, wearingGlasses := true, templeWidthHundredthsInch := 50, templeBelowLensCenter := true, interferesLateralVision := true} == true)

-- 0.49 inch temple (P01): under one-half inch
#guard (violates {operatingMotorVehicle := true, wearingGlasses := true, templeWidthHundredthsInch := 49, templeBelowLensCenter := true, interferesLateralVision := true} == false)

-- 0.51 inch temple (P01): over one-half inch
#guard (violates {operatingMotorVehicle := true, wearingGlasses := true, templeWidthHundredthsInch := 51, templeBelowLensCenter := true, interferesLateralVision := true} == true)

-- one-inch temple (P01): well over one-half inch
#guard (violates {operatingMotorVehicle := true, wearingGlasses := true, templeWidthHundredthsInch := 100, templeBelowLensCenter := true, interferesLateralVision := true} == true)

-- quarter-inch temple (P01): under one-half inch
#guard (violates {operatingMotorVehicle := true, wearingGlasses := true, templeWidthHundredthsInch := 25, templeBelowLensCenter := true, interferesLateralVision := true} == false)

-- wide temple not below center (P01): no part extends below horizontal center
#guard (violates {operatingMotorVehicle := true, wearingGlasses := true, templeWidthHundredthsInch := 80} == false)

-- wide temple not below center but flagged interfering (P01): requires extension below center of lens
#guard (violates {operatingMotorVehicle := true, wearingGlasses := true, templeWidthHundredthsInch := 50, interferesLateralVision := true} == false)

-- not operating (P01): applies only while operating a motor vehicle
#guard (violates {wearingGlasses := true, templeWidthHundredthsInch := 50, templeBelowLensCenter := true, interferesLateralVision := true} == false)

-- not wearing glasses (P01): not wearing glasses
#guard (violates {operatingMotorVehicle := true, templeWidthHundredthsInch := 50, templeBelowLensCenter := true, interferesLateralVision := true} == false)

-- narrow and not operating (P01): both conditions fail
#guard (violates {wearingGlasses := true, templeWidthHundredthsInch := 49, templeBelowLensCenter := true, interferesLateralVision := true} == false)

-- 0.75 inch temple (P01): over one-half inch
#guard (violates {operatingMotorVehicle := true, wearingGlasses := true, templeWidthHundredthsInch := 75, templeBelowLensCenter := true, interferesLateralVision := true} == true)

-- nothing (P01): no conduct
#guard (violates {} == false)

end CaliforniaLaw.VEH.S23120
