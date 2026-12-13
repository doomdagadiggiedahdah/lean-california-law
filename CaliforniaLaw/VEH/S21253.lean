/-!
# Vehicle Code § 21253

Status: **passed**

## The law

Stats. 1999, Ch. 140, Sec. 6 (SB 186, 1999-00 session). In force from 2000-01-01.

**P01** A low-speed vehicle operated or parked on the roadway shall at all times meet federal Motor Vehicle Safety Standards established for low-speed vehicles in Section 571.500 of Title 49 of the Code of Federal Regulations.
-/

namespace CaliforniaLaw.VEH.S21253

/-- A vehicle on a roadway (P01). -/
structure Case where
  /-- The vehicle is a low-speed vehicle (P01). -/
  isLowSpeedVehicle : Bool := false
  /-- The vehicle is operated or parked on the roadway (P01). -/
  operatedOrParkedOnRoadway : Bool := false
  /-- The vehicle at all times meets the federal Motor Vehicle Safety Standards for low-speed vehicles in 49 CFR 571.500 (P01). -/
  meetsFederalLowSpeedStandardsAtAllTimes : Bool := false
  deriving DecidableEq, Repr

/-- True if the vehicle satisfies this section: it is not a low-speed vehicle on the roadway, or it meets the federal standards at all times (P01). Does not cover penalties or other equipment rules. -/
/- "A low-speed vehicle operated or parked on the roadway shall at all times meet federal Motor Vehicle Safety Standards
   established for low-speed vehicles in Section 571.500 of Title 49 of the Code of Federal Regulations." -/
def satisfiesSection (c : Case) : Bool :=
  !(c.isLowSpeedVehicle && c.operatedOrParkedOnRoadway) || c.meetsFederalLowSpeedStandardsAtAllTimes

#guard satisfiesSection {} == true
#guard satisfiesSection { isLowSpeedVehicle := true } == true
#guard satisfiesSection { operatedOrParkedOnRoadway := true } == true
#guard satisfiesSection { isLowSpeedVehicle := true, operatedOrParkedOnRoadway := true } == false
#guard satisfiesSection { isLowSpeedVehicle := true, operatedOrParkedOnRoadway := true, meetsFederalLowSpeedStandardsAtAllTimes := true } == true
#guard satisfiesSection { isLowSpeedVehicle := true, meetsFederalLowSpeedStandardsAtAllTimes := true } == true
#guard satisfiesSection { operatedOrParkedOnRoadway := true, meetsFederalLowSpeedStandardsAtAllTimes := false } == true
#guard satisfiesSection { meetsFederalLowSpeedStandardsAtAllTimes := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- LSV on roadway meets standards (P01): meets the required standards
#guard (satisfiesSection {isLowSpeedVehicle := true, operatedOrParkedOnRoadway := true, meetsFederalLowSpeedStandardsAtAllTimes := true} == true)

-- LSV on roadway fails standards (P01): must meet standards at all times
#guard (satisfiesSection {isLowSpeedVehicle := true, operatedOrParkedOnRoadway := true, meetsFederalLowSpeedStandardsAtAllTimes := false} == false)

-- LSV off roadway fails standards (P01): duty only applies on the roadway
#guard (satisfiesSection {isLowSpeedVehicle := true, operatedOrParkedOnRoadway := false, meetsFederalLowSpeedStandardsAtAllTimes := false} == true)

-- LSV off roadway meets (P01): no duty, and complies anyway
#guard (satisfiesSection {isLowSpeedVehicle := true, operatedOrParkedOnRoadway := false, meetsFederalLowSpeedStandardsAtAllTimes := true} == true)

-- other vehicle on roadway fails (P01): section only covers low-speed vehicles
#guard (satisfiesSection {isLowSpeedVehicle := false, operatedOrParkedOnRoadway := true, meetsFederalLowSpeedStandardsAtAllTimes := false} == true)

-- other vehicle on roadway meets (P01): not covered
#guard (satisfiesSection {isLowSpeedVehicle := false, operatedOrParkedOnRoadway := true, meetsFederalLowSpeedStandardsAtAllTimes := true} == true)

-- other vehicle off roadway fails (P01): not covered
#guard (satisfiesSection {isLowSpeedVehicle := false, operatedOrParkedOnRoadway := false, meetsFederalLowSpeedStandardsAtAllTimes := false} == true)

-- other vehicle off roadway meets (P01): not covered
#guard (satisfiesSection {isLowSpeedVehicle := false, operatedOrParkedOnRoadway := false, meetsFederalLowSpeedStandardsAtAllTimes := true} == true)

-- all defaults (P01): not a low-speed vehicle
#guard (satisfiesSection {} == true)

-- LSV only, defaults otherwise (P01): not on roadway
#guard (satisfiesSection {isLowSpeedVehicle := true} == true)

-- on roadway only (P01): not a low-speed vehicle
#guard (satisfiesSection {operatedOrParkedOnRoadway := true} == true)

-- LSV on roadway, standards default (P01): does not meet standards
#guard (satisfiesSection {isLowSpeedVehicle := true, operatedOrParkedOnRoadway := true} == false)

end CaliforniaLaw.VEH.S21253
