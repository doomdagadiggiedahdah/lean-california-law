/-!
# Vehicle Code § 21663

Status: **passed**

## The law

Stats. 1996, Ch. 124, Sec. 126 (AB 3470, 1995-96 session). In force from 1997-01-01.

**P01** Except as expressly permitted pursuant to this code, including Sections 21100.4 and 21114.5, no person shall operate or move a motor vehicle upon a sidewalk except as may be necessary to enter or leave adjacent property.
-/

namespace CaliforniaLaw.VEH.S21663

/-- A motor vehicle on a sidewalk (VEH 21663). -/
structure Case where
  /-- The vehicle is a motor vehicle (P01). -/
  isMotorVehicle : Bool := true
  /-- The person operated or moved the vehicle upon a sidewalk (P01). -/
  onSidewalk : Bool := false
  /-- The operation is expressly permitted by the Vehicle Code, including Sections 21100.4 and 21114.5 (P01). -/
  expresslyPermitted : Bool := false
  /-- The operation was necessary to enter or leave adjacent property (P01). -/
  necessaryToEnterOrLeaveProperty : Bool := false
  deriving DecidableEq, Repr

/-- True if the operation is prohibited by this section (P01). Does not cover penalties. -/
/- "Except as expressly permitted pursuant to this code, including Sections 21100.4 and 21114.5, no person shall
   operate or move a motor vehicle upon a sidewalk except as may be necessary to enter or leave adjacent property."
   Both exceptions apply independently. -/
def isProhibited (c : Case) : Bool :=
  c.isMotorVehicle && c.onSidewalk && !c.expresslyPermitted && !c.necessaryToEnterOrLeaveProperty

-- Tests
#guard isProhibited { onSidewalk := true } == true
#guard isProhibited { onSidewalk := false } == false
#guard isProhibited { onSidewalk := true, isMotorVehicle := false } == false
#guard isProhibited { onSidewalk := true, expresslyPermitted := true } == false
#guard isProhibited { onSidewalk := true, necessaryToEnterOrLeaveProperty := true } == false
#guard isProhibited { onSidewalk := true, expresslyPermitted := true, necessaryToEnterOrLeaveProperty := true } == false
#guard isProhibited { onSidewalk := false, necessaryToEnterOrLeaveProperty := true } == false
#guard isProhibited {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- motor vehicle on sidewalk (P01): no person shall operate a motor vehicle upon a sidewalk
#guard (isProhibited {onSidewalk := true} == true)

-- not on sidewalk (P01): not on a sidewalk
#guard (isProhibited {onSidewalk := false} == false)

-- non-motor vehicle on sidewalk (P01): only motor vehicles
#guard (isProhibited {isMotorVehicle := false, onSidewalk := true} == false)

-- expressly permitted (P01): except as expressly permitted by the code
#guard (isProhibited {onSidewalk := true, expresslyPermitted := true} == false)

-- entering adjacent property (P01): except as necessary to enter or leave adjacent property
#guard (isProhibited {onSidewalk := true, necessaryToEnterOrLeaveProperty := true} == false)

-- both exceptions (P01): either exception suffices
#guard (isProhibited {onSidewalk := true, expresslyPermitted := true, necessaryToEnterOrLeaveProperty := true} == false)

-- non-motor not on sidewalk (P01): no element
#guard (isProhibited {isMotorVehicle := false, onSidewalk := false} == false)

-- permitted, not on sidewalk (P01): not on sidewalk
#guard (isProhibited {onSidewalk := false, expresslyPermitted := true} == false)

-- non-motor, necessary (P01): not motor vehicle
#guard (isProhibited {isMotorVehicle := false, onSidewalk := true, necessaryToEnterOrLeaveProperty := true} == false)

-- non-motor, permitted (P01): not motor vehicle
#guard (isProhibited {isMotorVehicle := false, onSidewalk := true, expresslyPermitted := true} == false)

-- necessary, not on sidewalk (P01): not on sidewalk
#guard (isProhibited {onSidewalk := false, necessaryToEnterOrLeaveProperty := true} == false)

-- motor on sidewalk, explicit no exceptions (P01): all elements, no exception
#guard (isProhibited {isMotorVehicle := true, onSidewalk := true, expresslyPermitted := false, necessaryToEnterOrLeaveProperty := false} == true)

end CaliforniaLaw.VEH.S21663
