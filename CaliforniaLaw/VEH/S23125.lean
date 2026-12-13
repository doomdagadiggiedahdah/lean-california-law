/-!
# Vehicle Code § 23125

Status: **passed**

## The law

Stats. 2004, Ch. 505, Sec. 1 (AB 2785, 2003-04 session). In force from 2005-01-01.

**P01** (a) A person may not drive a schoolbus or transit vehicle, as defined in subdivision (g) of Section 99247 of the Public Utilities Code, while using a wireless telephone.

**P02** (b) This section does not apply to a driver using a wireless telephone for work-related purposes, or for emergency purposes, including, but not limited to, an emergency call to a law enforcement agency, health care provider, fire department, or other emergency service agency or entity.

**P03** (c) Notwithstanding any other provision of law, a violation of subdivision (a) does not constitute a serious traffic violation within the meaning of subdivision (i) of Section 15210.
-/

/-!
## Choices made where the text is open

- P02 "work-related purposes" is not defined; I took the header's workRelated flag as given and made it a complete exemption. Please confirm that any work-related use (not only emergency use) is exempt.
- P01 "schoolbus or transit vehicle, as defined in subdivision (g) of Section 99247": the definition is outside this section; I rely on the header's VehicleKind.
- P03: the serious-traffic-violation point is not modelled.
-/

namespace CaliforniaLaw.VEH.S23125

/-- Kind of vehicle driven (P01). -/
inductive VehicleKind where
  /-- A schoolbus (P01). -/
  | schoolbus
  /-- A transit vehicle as defined in PUC 99247(g) (P01). -/
  | transitVehicle
  /-- Any other vehicle (P01). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a driver using a wireless telephone (P01-P02). -/
structure Case where
  /-- Kind of vehicle (P01). -/
  vehicle : VehicleKind := VehicleKind.other
  /-- The person is driving (P01). -/
  driving : Bool := true
  /-- The driver is using a wireless telephone (P01). -/
  usingWirelessPhone : Bool := false
  /-- The use is for work-related purposes (P02). -/
  workRelated : Bool := false
  /-- The use is for emergency purposes, including calls to law enforcement, health care, fire or other
  emergency service (P02). -/
  emergency : Bool := false
  deriving DecidableEq, Repr

/-- True if the driver's phone use violates subdivision (a) (not exempt under (b)). Does NOT cover
penalties or whether it is a serious traffic violation. -/
-- (a) "A person may not drive a schoolbus or transit vehicle ... while using a wireless telephone."
-- (b) "This section does not apply to a driver using a wireless telephone for work-related purposes,
-- or for emergency purposes, including, but not limited to, an emergency call ..."
-- Reading: banned for schoolbus or transit vehicle; exempt if work-related OR emergency.
def violatesPhoneBan (c : Case) : Bool :=
  c.driving
    && c.usingWirelessPhone
    && decide (c.vehicle ≠ VehicleKind.other)
    && !c.workRelated
    && !c.emergency

#guard violatesPhoneBan { vehicle := VehicleKind.schoolbus, usingWirelessPhone := true } == true
#guard violatesPhoneBan { vehicle := VehicleKind.transitVehicle, usingWirelessPhone := true } == true
#guard violatesPhoneBan { vehicle := VehicleKind.other, usingWirelessPhone := true } == false
#guard violatesPhoneBan { vehicle := VehicleKind.schoolbus } == false
#guard violatesPhoneBan { vehicle := VehicleKind.schoolbus, usingWirelessPhone := true, workRelated := true } == false
#guard violatesPhoneBan { vehicle := VehicleKind.schoolbus, usingWirelessPhone := true, emergency := true } == false
#guard violatesPhoneBan { vehicle := VehicleKind.transitVehicle, usingWirelessPhone := true, workRelated := true, emergency := true } == false
#guard violatesPhoneBan { vehicle := VehicleKind.schoolbus, usingWirelessPhone := true, driving := false } == false
#guard violatesPhoneBan { vehicle := VehicleKind.transitVehicle, usingWirelessPhone := true, driving := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- schoolbus driver using phone (P01): may not drive a schoolbus while using a wireless phone
#guard (violatesPhoneBan {vehicle := VehicleKind.schoolbus, usingWirelessPhone := true} == true)

-- transit driver using phone (P01): transit vehicle covered
#guard (violatesPhoneBan {vehicle := VehicleKind.transitVehicle, usingWirelessPhone := true} == true)

-- other vehicle using phone (P01): only schoolbus or transit vehicle
#guard (violatesPhoneBan {vehicle := VehicleKind.other, usingWirelessPhone := true} == false)

-- schoolbus not using phone (P01): no phone use
#guard (violatesPhoneBan {vehicle := VehicleKind.schoolbus} == false)

-- schoolbus work-related use (P01 P02): work-related exemption
#guard (violatesPhoneBan {vehicle := VehicleKind.schoolbus, usingWirelessPhone := true, workRelated := true} == false)

-- schoolbus emergency use (P01 P02): emergency exemption
#guard (violatesPhoneBan {vehicle := VehicleKind.schoolbus, usingWirelessPhone := true, emergency := true} == false)

-- transit work and emergency (P01 P02): exempt
#guard (violatesPhoneBan {vehicle := VehicleKind.transitVehicle, usingWirelessPhone := true, workRelated := true, emergency := true} == false)

-- schoolbus not driving (P01): prohibition is on driving while using
#guard (violatesPhoneBan {vehicle := VehicleKind.schoolbus, driving := false, usingWirelessPhone := true} == false)

-- transit emergency use (P01 P02): emergency exemption
#guard (violatesPhoneBan {vehicle := VehicleKind.transitVehicle, usingWirelessPhone := true, emergency := true} == false)

-- transit work-related use (P01 P02): work-related exemption
#guard (violatesPhoneBan {vehicle := VehicleKind.transitVehicle, usingWirelessPhone := true, workRelated := true} == false)

-- other vehicle work use (P01 P02): not covered vehicle
#guard (violatesPhoneBan {vehicle := VehicleKind.other, usingWirelessPhone := true, workRelated := true} == false)

-- schoolbus explicit all non-exempt (P01 P02): violation
#guard (violatesPhoneBan {vehicle := VehicleKind.schoolbus, driving := true, usingWirelessPhone := true, workRelated := false, emergency := false} == true)

-- transit not using (P01): no phone use
#guard (violatesPhoneBan {vehicle := VehicleKind.transitVehicle, usingWirelessPhone := false} == false)

end CaliforniaLaw.VEH.S23125
