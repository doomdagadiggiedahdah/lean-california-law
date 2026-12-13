/-!
# Vehicle Code § 21251

Status: **passed**

## The law

Stats. 2018, Ch. 564, Sec. 5 (SB 1151, 2017-18 session). In force from 2019-01-01.

**P01** Except as provided in Chapter 8 (commencing with Section 1965) of Division 2.5 of the Streets and Highways Code, and Sections 4023, 21115, and 21115.1, a low-speed vehicle is subject to all the provisions applicable to a motor vehicle, and the driver of a low-speed vehicle is subject to all the provisions applicable to the driver of a motor vehicle or other vehicle, when applicable, by this code or another code, with the exception of those provisions that, by their very nature, can have no application.
-/

/-!
## Choices made where the text is open

- A provision for a vehicle that is not a low-speed vehicle: I return false (the section says nothing about it).
- "When applicable" and "by their very nature, can have no application" are left to the caller (noApplicationByNature); a court may decide that.
-/

/-!
## Points a checker marked as unclear or missing

- the exceptions are modeled as 'provides otherwise' inputs, so what those sections themselves say is not modeled.
-/

namespace CaliforniaLaw.VEH.S21251

/-- One provision and one road user. -/
structure Case where
  /-- The vehicle is a low-speed vehicle (P01). -/
  isLowSpeedVehicle : Bool := false
  /-- The question is about the driver (true) rather than the vehicle (false) (P01). -/
  aboutDriver : Bool := false
  /-- The provision applies to motor vehicles (or, for a driver, to drivers of motor vehicles or other vehicles) (P01). -/
  appliesToMotorVehicleOrDriver : Bool := true
  /-- Streets and Highways Code Chapter 8 (commencing with Section 1965) of Division 2.5 provides otherwise for low-speed vehicles on this subject, displacing the provision (P01 exception). -/
  shcChapter8ProvidesOtherwise : Bool := false
  /-- Vehicle Code Section 4023 provides otherwise for low-speed vehicles on this subject (P01 exception). -/
  vc4023ProvidesOtherwise : Bool := false
  /-- Vehicle Code Section 21115 provides otherwise for low-speed vehicles on this subject (P01 exception). -/
  vc21115ProvidesOtherwise : Bool := false
  /-- Vehicle Code Section 21115.1 provides otherwise for low-speed vehicles on this subject (P01 exception). -/
  vc21115_1ProvidesOtherwise : Bool := false
  /-- By its very nature the provision can have no application to a low-speed vehicle or its driver (P01). -/
  noApplicationByNature : Bool := false
  deriving DecidableEq, Repr

/- "Except as provided in Chapter 8 ... and Sections 4023, 21115, and 21115.1, a low-speed vehicle is
subject to all the provisions applicable to a motor vehicle, and the driver of a low-speed vehicle is
subject to all the provisions applicable to the driver of a motor vehicle or other vehicle ... with the
exception of those provisions that, by their very nature, can have no application." -/
/-- True if the provision applies to the low-speed vehicle or its driver under P01. Does NOT cover what the excepted sections themselves provide. -/
def provisionApplies (c : Case) : Bool :=
  c.isLowSpeedVehicle && c.appliesToMotorVehicleOrDriver &&
  !c.shcChapter8ProvidesOtherwise && !c.vc4023ProvidesOtherwise &&
  !c.vc21115ProvidesOtherwise && !c.vc21115_1ProvidesOtherwise &&
  !c.noApplicationByNature

#guard provisionApplies { isLowSpeedVehicle := true } = true
#guard provisionApplies {} = false
#guard provisionApplies { isLowSpeedVehicle := true, aboutDriver := true } = true
#guard provisionApplies { isLowSpeedVehicle := true, appliesToMotorVehicleOrDriver := false } = false
#guard provisionApplies { isLowSpeedVehicle := true, shcChapter8ProvidesOtherwise := true } = false
#guard provisionApplies { isLowSpeedVehicle := true, vc4023ProvidesOtherwise := true } = false
#guard provisionApplies { isLowSpeedVehicle := true, vc21115ProvidesOtherwise := true } = false
#guard provisionApplies { isLowSpeedVehicle := true, vc21115_1ProvidesOtherwise := true } = false
#guard provisionApplies { isLowSpeedVehicle := true, noApplicationByNature := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- LSV, motor vehicle provision (P01): subject to all provisions applicable to a motor vehicle
#guard (provisionApplies {isLowSpeedVehicle := true} == true)

-- LSV driver, driver provision (P01): driver subject to provisions applicable to drivers
#guard (provisionApplies {isLowSpeedVehicle := true, aboutDriver := true} == true)

-- not an LSV (P01): P01 concerns low-speed vehicles only
#guard (provisionApplies {isLowSpeedVehicle := false} == false)

-- provision not for motor vehicles (P01): only provisions applicable to motor vehicles
#guard (provisionApplies {isLowSpeedVehicle := true, appliesToMotorVehicleOrDriver := false} == false)

-- driver, provision not for drivers (P01): only provisions applicable to drivers
#guard (provisionApplies {isLowSpeedVehicle := true, aboutDriver := true, appliesToMotorVehicleOrDriver := false} == false)

-- SHC chapter 8 exception (P01): except as provided in SHC Ch. 8
#guard (provisionApplies {isLowSpeedVehicle := true, shcChapter8ProvidesOtherwise := true} == false)

-- 4023 exception (P01): except Section 4023
#guard (provisionApplies {isLowSpeedVehicle := true, vc4023ProvidesOtherwise := true} == false)

-- 21115 exception (P01): except Section 21115
#guard (provisionApplies {isLowSpeedVehicle := true, vc21115ProvidesOtherwise := true} == false)

-- 21115.1 exception (P01): except Section 21115.1
#guard (provisionApplies {isLowSpeedVehicle := true, vc21115_1ProvidesOtherwise := true} == false)

-- no application by nature (P01): provisions that by their very nature can have no application
#guard (provisionApplies {isLowSpeedVehicle := true, noApplicationByNature := true} == false)

-- driver, 21115 exception (P01): exception applies to driver too
#guard (provisionApplies {isLowSpeedVehicle := true, aboutDriver := true, vc21115ProvidesOtherwise := true} == false)

-- driver, no application by nature (P01): nature exception
#guard (provisionApplies {isLowSpeedVehicle := true, aboutDriver := true, noApplicationByNature := true} == false)

-- all exceptions (P01): excepted
#guard (provisionApplies {isLowSpeedVehicle := true, shcChapter8ProvidesOtherwise := true, vc4023ProvidesOtherwise := true, vc21115ProvidesOtherwise := true, vc21115_1ProvidesOtherwise := true, noApplicationByNature := true} == false)

-- not LSV driver (P01): not a low-speed vehicle driver
#guard (provisionApplies {aboutDriver := true} == false)

end CaliforniaLaw.VEH.S21251
