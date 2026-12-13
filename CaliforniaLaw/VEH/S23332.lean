/-!
# Vehicle Code § 23332

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** It is unlawful for any person to be upon any portion of a vehicular crossing which is not intended for public use without the permission of the Department of Transportation.

**P02** This section does not apply to a person engaged in the operation, maintenance, or repair of a vehicular crossing or any facility thereon nor to any person attempting to effect a rescue.
-/

/-!
## Choices made where the text is open

- "without the permission of the Department of Transportation" could attach only to the non-public portion (my reading) or to any presence on a crossing; I used the first.
-/

namespace CaliforniaLaw.VEH.S23332

/-- Facts about one person on a vehicular crossing. -/
structure Case where
  /-- The person is upon a portion of a vehicular crossing (P01). -/
  onCrossing : Bool := false
  /-- That portion is intended for public use (P01). -/
  intendedForPublicUse : Bool := false
  /-- The person has the permission of the Department of Transportation (P01). -/
  hasDotPermission : Bool := false
  /-- The person is engaged in operation, maintenance, or repair of the crossing or any facility on it (P02). -/
  operatingMaintainingOrRepairing : Bool := false
  /-- The person is attempting to effect a rescue (P02). -/
  attemptingRescue : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person's presence is unlawful under this section. Does not cover penalties. -/
-- "It is unlawful for any person to be upon any portion of a vehicular crossing which is not
-- intended for public use without the permission of the Department of Transportation."
-- "This section does not apply to a person engaged in the operation, maintenance, or repair
-- of a vehicular crossing or any facility thereon nor to any person attempting to effect a
-- rescue."
-- Reading: unlawful only if on a portion not intended for public use AND without permission,
-- and neither exemption applies.
def isUnlawful (c : Case) : Bool :=
  c.onCrossing && !c.intendedForPublicUse && !c.hasDotPermission &&
  !c.operatingMaintainingOrRepairing && !c.attemptingRescue

#guard isUnlawful { onCrossing := true } == true
#guard isUnlawful { onCrossing := false } == false
#guard isUnlawful { onCrossing := true, intendedForPublicUse := true } == false
#guard isUnlawful { onCrossing := true, hasDotPermission := true } == false
#guard isUnlawful { onCrossing := true, operatingMaintainingOrRepairing := true } == false
#guard isUnlawful { onCrossing := true, attemptingRescue := true } == false
#guard isUnlawful { onCrossing := true, operatingMaintainingOrRepairing := true, attemptingRescue := true } == false
#guard isUnlawful { onCrossing := true, intendedForPublicUse := true, hasDotPermission := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-public portion, no permission (P01): not public, no permission
#guard (isUnlawful {onCrossing := true} == true)

-- public portion (P01): portion is intended for public use
#guard (isUnlawful {onCrossing := true, intendedForPublicUse := true} == false)

-- with permission (P01): Department permission
#guard (isUnlawful {onCrossing := true, hasDotPermission := true} == false)

-- maintenance worker (P02): exempt
#guard (isUnlawful {onCrossing := true, operatingMaintainingOrRepairing := true} == false)

-- rescuer (P02): exempt
#guard (isUnlawful {onCrossing := true, attemptingRescue := true} == false)

-- not on crossing (P01): not on crossing
#guard (isUnlawful {onCrossing := false} == false)

-- public, no permission explicit (P01): public portion
#guard (isUnlawful {onCrossing := true, intendedForPublicUse := true, hasDotPermission := false} == false)

-- maintenance and rescue (P02): exempt
#guard (isUnlawful {onCrossing := true, operatingMaintainingOrRepairing := true, attemptingRescue := true} == false)

-- permission and rescue (P01 P02): either suffices
#guard (isUnlawful {onCrossing := true, hasDotPermission := true, attemptingRescue := true} == false)

-- all defaults (P01): not on crossing
#guard (isUnlawful {} == false)

-- rescue on public portion (P01 P02): lawful
#guard (isUnlawful {onCrossing := true, intendedForPublicUse := true, attemptingRescue := true} == false)

-- explicit all false except on crossing (P01 P02): no exception
#guard (isUnlawful {onCrossing := true, intendedForPublicUse := false, hasDotPermission := false, operatingMaintainingOrRepairing := false, attemptingRescue := false} == true)

end CaliforniaLaw.VEH.S23332
