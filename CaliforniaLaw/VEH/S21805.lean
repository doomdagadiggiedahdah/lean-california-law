/-!
# Vehicle Code § 21805

Status: **passed**

## The law

Stats. 1988, Ch. 623, Sec. 6. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** (a) The Department of Transportation, and local authorities with respect to highways under their jurisdiction, may designate any intersection of a highway as a bridle path or equestrian crossing by erecting appropriate signs.

**P02** The signs shall be erected on the highway at or near the approach to the intersection, and shall be of a type approved by the Department of Transportation.

**P03** The signs shall indicate the crossing and any crossmarks, safety devices, or signals the authorities deem necessary to safeguard vehicular and equestrian traffic at the intersection.

**P04** (b) The driver of any vehicle shall yield the right-of-way to any horseback rider who is crossing the highway at any designated equestrian crossing which is marked by signs as prescribed in subdivision (a).

**P05** (c) Subdivision (b) does not relieve any horseback rider from the duty of using due care for his or her own safety.

**P06** No horseback rider shall leave a curb or other place of safety and proceed suddenly into the path of a vehicle which is close enough to constitute an immediate hazard.
-/

/-!
## Choices made where the text is open

- If a rider suddenly enters the path of a close vehicle (P06), is the driver's duty to yield (P04) still in force? I kept it in force, since P05 says only that the rider's duty of care remains.
- Whether the signs are "of a type approved by the Department of Transportation" and show the needed safety devices (P02, P03) is left to the input field designatedAndSigned.
- The "or" in "leave a curb or other place of safety" is read as covering any place of safety; the header has one field for it.
- P04/P06: whether the driver must still yield when the rider at the crossing left a place of safety suddenly into the path of a vehicle that is an immediate hazard.
-/

namespace CaliforniaLaw.VEH.S21805

/-- A horseback rider and a vehicle at a highway intersection (P01-P06). -/
structure Case where
  /-- The intersection has been designated a bridle path or equestrian crossing and is marked by signs as prescribed in (a) (P01-P04). -/
  designatedAndSigned : Bool := false
  /-- A horseback rider is crossing the highway at that crossing (P04). -/
  riderCrossingAtCrossing : Bool := false
  /-- The rider left a curb or other place of safety and proceeded suddenly into the path of a vehicle (P06). -/
  riderEnteredSuddenly : Bool := false
  /-- The vehicle was close enough to constitute an immediate hazard (P06). -/
  vehicleImmediateHazard : Bool := false
  deriving DecidableEq, Repr

/-- True if the vehicle driver must yield the right-of-way to the rider (P04). The rider's own duty of care (P05)
does not relieve the driver of this duty. Does not cover civil liability. -/
/- "The driver of any vehicle shall yield the right-of-way to any horseback rider who is crossing the highway at any designated equestrian crossing which is marked by signs as prescribed in subdivision (a).
   (c) Subdivision (b) does not relieve any horseback rider from the duty of using due care for his or her own safety."
   The rider's sudden entry does not remove the driver's duty here (P05 only keeps the rider's own duty). -/
def driverMustYield (c : Case) : Bool :=
  c.designatedAndSigned && c.riderCrossingAtCrossing

/-- True if the rider violated the duty not to leave a curb or place of safety and proceed suddenly into the path of a vehicle
close enough to be an immediate hazard (P06). -/
/- "No horseback rider shall leave a curb or other place of safety and proceed suddenly into the path of a vehicle which is close enough to constitute an immediate hazard." -/
def riderViolatesDuty (c : Case) : Bool :=
  c.riderEnteredSuddenly && c.vehicleImmediateHazard

#guard driverMustYield { designatedAndSigned := true, riderCrossingAtCrossing := true }
#guard !driverMustYield { designatedAndSigned := true }
#guard !driverMustYield { riderCrossingAtCrossing := true }
#guard !driverMustYield {}
#guard driverMustYield { designatedAndSigned := true, riderCrossingAtCrossing := true, riderEnteredSuddenly := true, vehicleImmediateHazard := true }
#guard riderViolatesDuty { riderEnteredSuddenly := true, vehicleImmediateHazard := true }
#guard !riderViolatesDuty { riderEnteredSuddenly := true }
#guard !riderViolatesDuty { vehicleImmediateHazard := true }
#guard !riderViolatesDuty {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- rider at signed crossing (P04): driver shall yield
#guard (driverMustYield {designatedAndSigned := true, riderCrossingAtCrossing := true} == true)

-- crossing not designated (P04): must be designated and signed
#guard (driverMustYield {riderCrossingAtCrossing := true} == false)

-- designated but rider not crossing (P04): no rider crossing
#guard (driverMustYield {designatedAndSigned := true} == false)

-- nothing (P04): no conditions
#guard (driverMustYield {} == false)

-- rider sudden into hazard (P06): prohibited
#guard (riderViolatesDuty {riderEnteredSuddenly := true, vehicleImmediateHazard := true} == true)

-- sudden but no hazard (P06): vehicle not immediate hazard
#guard (riderViolatesDuty {riderEnteredSuddenly := true} == false)

-- hazard but not sudden (P06): did not proceed suddenly
#guard (riderViolatesDuty {vehicleImmediateHazard := true} == false)

-- rider nothing (P06): no conduct
#guard (riderViolatesDuty {} == false)

-- rider violation at designated crossing (P05 P06): (b) does not relieve rider
#guard (riderViolatesDuty {designatedAndSigned := true, riderCrossingAtCrossing := true, riderEnteredSuddenly := true, vehicleImmediateHazard := true} == true)

-- rider violation outside crossing (P06): duty applies anywhere
#guard (riderViolatesDuty {designatedAndSigned := false, riderEnteredSuddenly := true, vehicleImmediateHazard := true} == true)

-- careful rider at crossing (P04 P06): no sudden entry
#guard (riderViolatesDuty {designatedAndSigned := true, riderCrossingAtCrossing := true} == false)

-- yield with no hazard facts (P04): driver yields at marked crossing
#guard (driverMustYield {designatedAndSigned := true, riderCrossingAtCrossing := true, vehicleImmediateHazard := true} == true)

end CaliforniaLaw.VEH.S21805
