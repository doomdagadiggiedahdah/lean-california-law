/-!
# Vehicle Code § 21802

Status: **passed**

## The law

Stats. 1988, Ch. 623, Sec. 3. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) The driver of any vehicle approaching a stop sign at the entrance to, or within, an intersection shall stop as required by Section 22450.

**P02** The driver shall then yield the right-of-way to any vehicles which have approached from another highway, or which are approaching so closely as to constitute an immediate hazard, and shall continue to yield the right-of-way to those vehicles until he or she can proceed with reasonable safety.

**P03** (b) A driver having yielded as prescribed in subdivision (a) may proceed to enter the intersection, and the drivers of all other approaching vehicles shall yield the right-of-way to the vehicle entering or crossing the intersection.

**P04** (c) This section does not apply where stop signs are erected upon all approaches to an intersection.
-/

/-!
## Choices made where the text is open

- Does "vehicles which have approached from another highway" mean any such vehicle, or only those close enough to be a hazard? Rules read the two as alternatives (either triggers yielding).
- Is a driver who failed to stop still bound to yield? Rules say yes (the yield duty does not depend on hasStopped).
- Yielding duty of the stop-sign driver ends when it "can proceed with reasonable safety"; this is a court question, supplied as a yes/no field.
- Whether a stop-sign driver who has NOT stopped still must yield (P02 says "shall then yield") is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- Under P03, other drivers must yield only to a driver who 'yielded as prescribed'. The code relies on the yieldedDriverEntering flag to assert that. It does not re-check hasStopped, but the flag already carries the condition.
- There is no fact for whether the stop sign is at the entrance to, or within, an intersection (P01). This is assumed.
-/

namespace CaliforniaLaw.VEH.S21802

/-- Which driver is being asked about (P01-P03). -/
inductive Role where
  /-- Driver approaching a stop sign (P01). -/
  | stopSignDriver
  /-- Driver of any other approaching vehicle facing a vehicle that has yielded and is entering or crossing (P03). -/
  | otherDriver
  deriving DecidableEq, Repr

/-- Facts about an intersection with a stop sign (VEH 21802). -/
structure Case where
  /-- Which driver the question is about. -/
  role : Role := Role.stopSignDriver
  /-- True if stop signs are erected upon all approaches to the intersection (P04). -/
  stopSignsOnAllApproaches : Bool := false
  /-- True if the driver has stopped as required by Section 22450 (P01, P02). -/
  hasStopped : Bool := true
  /-- True if another vehicle has approached from another highway (P02). -/
  otherVehicleApproachedFromOtherHighway : Bool := false
  /-- True if another vehicle is approaching so closely as to constitute an immediate hazard (P02). -/
  otherVehicleImmediateHazard : Bool := false
  /-- True if the stop-sign driver can proceed with reasonable safety (P02). -/
  canProceedWithReasonableSafety : Bool := false
  /-- True if a driver who has yielded as required is entering or crossing the intersection (P03). -/
  yieldedDriverEntering : Bool := false
  deriving DecidableEq, Repr

/-- Whether the driver in `role` must yield the right-of-way: true means yes. Does not cover the duty to stop itself or liability. -/
-- "(c) This section does not apply where stop signs are erected upon all approaches to an intersection."
-- "The driver shall then yield the right-of-way to any vehicles which have approached from another
-- highway, or which are approaching so closely as to constitute an immediate hazard, and shall
-- continue to yield the right-of-way to those vehicles until he or she can proceed with reasonable safety."
-- "(b) ... the drivers of all other approaching vehicles shall yield the right-of-way to the
-- vehicle entering or crossing the intersection."
-- Reading: the stop-sign driver yields when either kind of other vehicle is present, until safe to
-- proceed. The yield duty is not made to depend on having stopped (the stop duty is separate).
def mustYield (c : Case) : Bool :=
  if c.stopSignsOnAllApproaches then false
  else
    match c.role with
    | Role.stopSignDriver =>
        (c.otherVehicleApproachedFromOtherHighway || c.otherVehicleImmediateHazard) &&
          !c.canProceedWithReasonableSafety
    | Role.otherDriver => c.yieldedDriverEntering

#guard mustYield { otherVehicleApproachedFromOtherHighway := true } = true
#guard mustYield { otherVehicleImmediateHazard := true } = true
#guard mustYield {} = false
#guard mustYield { otherVehicleImmediateHazard := true, canProceedWithReasonableSafety := true } = false
#guard mustYield { otherVehicleImmediateHazard := true, stopSignsOnAllApproaches := true } = false
#guard mustYield { role := Role.otherDriver, yieldedDriverEntering := true } = true
#guard mustYield { role := Role.otherDriver } = false
#guard mustYield { role := Role.otherDriver, yieldedDriverEntering := true, stopSignsOnAllApproaches := true } = false
#guard mustYield { otherVehicleImmediateHazard := true, hasStopped := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- vehicle approached from other highway (P02): yield to vehicles that approached from another highway
#guard (mustYield {otherVehicleApproachedFromOtherHighway := true} == true)

-- vehicle immediate hazard (P02): yield to vehicle approaching closely as immediate hazard
#guard (mustYield {otherVehicleImmediateHazard := true} == true)

-- both other-vehicle conditions (P02): either suffices
#guard (mustYield {otherVehicleApproachedFromOtherHighway := true, otherVehicleImmediateHazard := true} == true)

-- approached but can proceed safely (P02): yield only until can proceed with reasonable safety
#guard (mustYield {otherVehicleApproachedFromOtherHighway := true, canProceedWithReasonableSafety := true} == false)

-- hazard but can proceed safely (P02): yield ends when reasonably safe
#guard (mustYield {otherVehicleImmediateHazard := true, canProceedWithReasonableSafety := true} == false)

-- no other vehicles (P02): no vehicle to yield to
#guard (mustYield {} == false)

-- all-way stop, vehicle approached (P02 P04): section does not apply where stop signs on all approaches
#guard (mustYield {stopSignsOnAllApproaches := true, otherVehicleApproachedFromOtherHighway := true} == false)

-- all-way stop, hazard (P04): section does not apply
#guard (mustYield {stopSignsOnAllApproaches := true, otherVehicleImmediateHazard := true} == false)

-- other driver, yielded driver entering (P03): other drivers yield to vehicle entering after yielding
#guard (mustYield {role := Role.otherDriver, yieldedDriverEntering := true} == true)

-- other driver, nobody entering (P03): no yielded vehicle entering
#guard (mustYield {role := Role.otherDriver, yieldedDriverEntering := false} == false)

-- other driver, all-way stop (P03 P04): section does not apply
#guard (mustYield {role := Role.otherDriver, yieldedDriverEntering := true, stopSignsOnAllApproaches := true} == false)

-- other driver, stop-sign facts irrelevant (P03): duty under (b) depends on yielded vehicle entering
#guard (mustYield {role := Role.otherDriver, yieldedDriverEntering := true, otherVehicleApproachedFromOtherHighway := true, canProceedWithReasonableSafety := true} == true)

end CaliforniaLaw.VEH.S21802
