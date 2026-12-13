/-!
# Vehicle Code § 21803

Status: **passed**

## The law

Stats. 1988, Ch. 623, Sec. 4. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) The driver of any vehicle approaching any intersection which is controlled by a yield right-of-way sign shall, upon arriving at the sign, yield the right-of-way to any vehicles which have entered the intersection, or which are approaching on the intersecting highway close enough to constitute an immediate hazard, and shall continue to yield the right-of-way to those vehicles until he or she can proceed with reasonable safety.

**P02** (b) A driver having yielded as prescribed in subdivision (a) may proceed to enter the intersection, and the drivers of all other approaching vehicles shall yield the right-of-way to the vehicle entering or crossing the intersection.
-/

/-!
## Choices made where the text is open

- Before the driver "arrives at the sign" I return false for the yield-sign driver, because the duty starts "upon arriving". Should a driver still approaching also be required to yield?
- "Shall continue to yield ... until he or she can proceed with reasonable safety": I read this as ending the duty once canProceedWithReasonableSafety is true, even if a vehicle has entered or is a hazard. Is that right?
- For "all other approaching vehicles" in (b), I require yieldedDriverEntering and ignore the other driver's arrival at the sign.
- Whether "close enough to constitute an immediate hazard" is met is a court question; I rely on the field otherVehicleImmediateHazard.
- Yield-sign driver with a vehicle in the intersection or approaching but who can already proceed with reasonable safety: "continue to yield until" could end the duty, or could only govern how long the duty lasts once triggered.
- Yield-sign driver who has not yet arrived at the sign while a hazard exists: the duty arises "upon arriving at the sign", but a function might not treat arrival as a gate.
-/

/-!
## Points a checker marked as unclear or missing

- The duty to yield starts 'upon arriving at the sign'. The code returns false before arrival, which is a fair reading.
- For the other driver in P02, the code does not check that this driver is 'approaching'. It also does not check that the entering driver actually yielded as (a) requires. Both are folded into the one flag yieldedDriverEntering.
-/

namespace CaliforniaLaw.VEH.S21803

/-- Which driver is being asked about (P01, P02). -/
inductive Role where
  /-- Driver approaching an intersection controlled by a yield sign (P01). -/
  | yieldSignDriver
  /-- Driver of any other approaching vehicle, facing a vehicle that has yielded and is entering or crossing (P02). -/
  | otherDriver
  deriving DecidableEq, Repr

/-- Facts about an intersection controlled by a yield right-of-way sign (VEH 21803). -/
structure Case where
  /-- Which driver the question is about. -/
  role : Role := Role.yieldSignDriver
  /-- True if the driver has arrived at the yield sign (P01). -/
  arrivedAtSign : Bool := true
  /-- True if some other vehicle has already entered the intersection (P01). -/
  otherVehicleEntered : Bool := false
  /-- True if some other vehicle is approaching on the intersecting highway close enough to constitute an immediate hazard (P01). -/
  otherVehicleImmediateHazard : Bool := false
  /-- True if the yield-sign driver can proceed with reasonable safety (P01). -/
  canProceedWithReasonableSafety : Bool := false
  /-- True if a driver who has yielded as required is entering or crossing the intersection (P02). -/
  yieldedDriverEntering : Bool := false
  deriving DecidableEq, Repr

/-- Whether the driver in `role` must yield the right-of-way at this moment: true means yes. Does not cover fault or liability. -/
/- (a) "The driver of any vehicle approaching any intersection which is controlled by a yield right-of-way
   sign shall, upon arriving at the sign, yield the right-of-way to any vehicles which have entered the
   intersection, or which are approaching on the intersecting highway close enough to constitute an
   immediate hazard, and shall continue to yield ... until he or she can proceed with reasonable safety."
   (b) "...the drivers of all other approaching vehicles shall yield the right-of-way to the vehicle
   entering or crossing the intersection."
   Reading for (a): must yield once arrived, when a vehicle has entered or is an immediate hazard, until
   the driver can proceed with reasonable safety. -/
def mustYield (c : Case) : Bool :=
  match c.role with
  | .yieldSignDriver =>
    c.arrivedAtSign
    && (c.otherVehicleEntered || c.otherVehicleImmediateHazard)
    && !c.canProceedWithReasonableSafety
  | .otherDriver => c.yieldedDriverEntering

#guard mustYield { otherVehicleEntered := true }
#guard mustYield { otherVehicleImmediateHazard := true }
#guard !(mustYield {})
#guard !(mustYield { otherVehicleEntered := true, canProceedWithReasonableSafety := true })
#guard !(mustYield { otherVehicleImmediateHazard := true, canProceedWithReasonableSafety := true })
#guard !(mustYield { arrivedAtSign := false, otherVehicleEntered := true })
#guard mustYield { role := Role.otherDriver, yieldedDriverEntering := true }
#guard !(mustYield { role := Role.otherDriver })
#guard !(mustYield { role := Role.otherDriver, otherVehicleEntered := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- vehicle entered, cannot proceed (P01): yield to vehicles in intersection
#guard (mustYield {otherVehicleEntered := true} == true)

-- hazard approaching, cannot proceed (P01): yield to immediate hazard
#guard (mustYield {otherVehicleImmediateHazard := true} == true)

-- both entered and hazard (P01): yield
#guard (mustYield {otherVehicleEntered := true, otherVehicleImmediateHazard := true} == true)

-- no other vehicles (P01): nobody to yield to
#guard (mustYield {} == false)

-- no other vehicles, can proceed (P01 P02): nobody to yield to
#guard (mustYield {canProceedWithReasonableSafety := true} == false)

-- yield-sign driver, P02 fact irrelevant (P01 P02): P02 binds other drivers, not this one; no vehicles to yield to
#guard (mustYield {yieldedDriverEntering := true} == false)

-- other driver, yielded driver entering (P02): others yield to entering vehicle
#guard (mustYield {role := Role.otherDriver, yieldedDriverEntering := true} == true)

-- other driver, none entering (P02): no yielded vehicle entering
#guard (mustYield {role := Role.otherDriver} == false)

-- other driver, entering, not at sign (P02): arrival at sign is irrelevant to other drivers
#guard (mustYield {role := Role.otherDriver, arrivedAtSign := false, yieldedDriverEntering := true} == true)

-- other driver, P01 facts only (P01 P02): P01 duty is the yield-sign driver's
#guard (mustYield {role := Role.otherDriver, otherVehicleEntered := true, otherVehicleImmediateHazard := true} == false)

-- hazard and entered, explicit cannot proceed (P01): continue to yield
#guard (mustYield {arrivedAtSign := true, otherVehicleImmediateHazard := true, canProceedWithReasonableSafety := false} == true)

-- other driver entering, can proceed flag (P02): others yield to entering vehicle
#guard (mustYield {role := Role.otherDriver, yieldedDriverEntering := true, canProceedWithReasonableSafety := true} == true)

end CaliforniaLaw.VEH.S21803
