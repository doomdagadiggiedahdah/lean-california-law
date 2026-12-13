/-!
# Vehicle Code § 21664

Status: **passed**

## The law

Stats. 1988, Ch. 765, Sec. 2. In force from between 1988-01-01 and 1990-01-01 (exact day not in files).

**P01** It is unlawful for the driver of any vehicle to enter or exit any freeway which has full control of access and no crossings at grade, except upon a designated on ramp with respect to entering the freeway or a designated off ramp with respect to exiting the freeway.
-/

/-!
## Choices made where the text is open

- Entering via a designated off ramp (or exiting via an on ramp) is treated as unlawful, since the text pairs each ramp type with its own movement.
-/

namespace CaliforniaLaw.VEH.S21664

/-- Where the vehicle entered or exited the freeway (P01). -/
inductive AccessPoint where
  /-- A designated on ramp. -/
  | designatedOnRamp
  /-- A designated off ramp. -/
  | designatedOffRamp
  /-- Any other point (shoulder, embankment, cross-over, etc.). -/
  | other
  deriving DecidableEq, Repr

/-- Whether the driver was entering or exiting (P01). -/
inductive Movement where
  | entering
  | exiting
  deriving DecidableEq, Repr

structure Case where
  /-- The highway has full control of access (P01). -/
  fullControlOfAccess : Bool := true
  /-- The highway has no crossings at grade (P01). -/
  noGradeCrossings : Bool := true
  /-- The driver was entering or exiting (P01). -/
  movement : Movement := Movement.entering
  /-- The point used (P01). -/
  accessPoint : AccessPoint := AccessPoint.designatedOnRamp
  deriving DecidableEq, Repr

/-- True if the driver's entry or exit was unlawful under this section. Does NOT cover penalties. -/
/- "It is unlawful for the driver of any vehicle to enter or exit any freeway which has full control of access and
   no crossings at grade, except upon a designated on ramp with respect to entering the freeway or a designated
   off ramp with respect to exiting the freeway."
   Entering must use an on ramp; exiting must use an off ramp. -/
def unlawful (c : Case) : Bool :=
  c.fullControlOfAccess && c.noGradeCrossings &&
    (match c.movement, c.accessPoint with
      | Movement.entering, AccessPoint.designatedOnRamp => false
      | Movement.exiting, AccessPoint.designatedOffRamp => false
      | _, _ => true)

-- Tests
#guard unlawful {} == false
#guard unlawful { movement := Movement.exiting, accessPoint := AccessPoint.designatedOffRamp } == false
#guard unlawful { movement := Movement.entering, accessPoint := AccessPoint.designatedOffRamp } == true
#guard unlawful { movement := Movement.exiting, accessPoint := AccessPoint.designatedOnRamp } == true
#guard unlawful { accessPoint := AccessPoint.other } == true
#guard unlawful { movement := Movement.exiting, accessPoint := AccessPoint.other } == true
#guard unlawful { accessPoint := AccessPoint.other, fullControlOfAccess := false } == false
#guard unlawful { accessPoint := AccessPoint.other, noGradeCrossings := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- enter by on ramp (P01): designated on ramp for entering
#guard (unlawful {movement := Movement.entering, accessPoint := AccessPoint.designatedOnRamp} == false)

-- enter by off ramp (P01): entering is allowed only on a designated on ramp
#guard (unlawful {movement := Movement.entering, accessPoint := AccessPoint.designatedOffRamp} == true)

-- enter elsewhere (P01): not a designated on ramp
#guard (unlawful {movement := Movement.entering, accessPoint := AccessPoint.other} == true)

-- exit by off ramp (P01): designated off ramp for exiting
#guard (unlawful {movement := Movement.exiting, accessPoint := AccessPoint.designatedOffRamp} == false)

-- exit by on ramp (P01): exiting is allowed only on a designated off ramp
#guard (unlawful {movement := Movement.exiting, accessPoint := AccessPoint.designatedOnRamp} == true)

-- exit elsewhere (P01): not a designated off ramp
#guard (unlawful {movement := Movement.exiting, accessPoint := AccessPoint.other} == true)

-- no full control, enter elsewhere (P01): section only covers freeways with full control of access
#guard (unlawful {fullControlOfAccess := false, movement := Movement.entering, accessPoint := AccessPoint.other} == false)

-- grade crossings, exit elsewhere (P01): section only covers freeways with no crossings at grade
#guard (unlawful {noGradeCrossings := false, movement := Movement.exiting, accessPoint := AccessPoint.other} == false)

-- neither freeway condition (P01): not covered freeway
#guard (unlawful {fullControlOfAccess := false, noGradeCrossings := false, movement := Movement.entering, accessPoint := AccessPoint.other} == false)

-- grade crossings, enter elsewhere (P01): both freeway conditions needed
#guard (unlawful {noGradeCrossings := false, movement := Movement.entering, accessPoint := AccessPoint.other} == false)

-- no full control, enter on ramp (P01): lawful anyway
#guard (unlawful {fullControlOfAccess := false, movement := Movement.entering, accessPoint := AccessPoint.designatedOnRamp} == false)

-- no full control, exit by on ramp (P01): not covered freeway
#guard (unlawful {fullControlOfAccess := false, movement := Movement.exiting, accessPoint := AccessPoint.designatedOnRamp} == false)

end CaliforniaLaw.VEH.S21664
