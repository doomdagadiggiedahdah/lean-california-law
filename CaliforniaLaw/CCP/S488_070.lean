/-!
# Code of Civil Procedure § 488.070

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** If a writ of attachment has been issued and personal property sought to be attached under the writ is located in a private place of the defendant:

**P02** (a) The levying officer shall comply with the provisions of Section 699.030.

**P03** (b) The plaintiff may obtain the relief provided under Section 699.030 in the manner and subject to the requirements of that section.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the plaintiff actually meets the requirements of Section 699.030 (P03) is outside this section and is not modeled; the function only says the relief is available under this section.
-/

namespace CaliforniaLaw.CCP.S488_070

/-- Facts about a writ of attachment levy (CCP 488.070). -/
structure Case where
  /-- A writ of attachment has been issued (P01). -/
  writ_issued : Bool := false
  /-- The property sought to be attached under the writ is personal property (P01). -/
  property_is_personal : Bool := false
  /-- The property is located in a private place of the defendant (P01). -/
  in_private_place_of_defendant : Bool := false
  deriving DecidableEq, Repr

/-- Whether the levying officer must comply with Section 699.030 (P01, P02). It does NOT cover what that section requires. -/
-- "If a writ of attachment has been issued and personal property sought to be attached
-- under the writ is located in a private place of the defendant: (a) The levying officer
-- shall comply with the provisions of Section 699.030."
def officer_must_comply_699_030 (c : Case) : Bool :=
  c.writ_issued && c.property_is_personal && c.in_private_place_of_defendant

/-- Whether the plaintiff may obtain the relief provided under Section 699.030, in the manner and subject to the requirements of that section (P01, P03). It does NOT say whether the plaintiff meets those requirements. -/
-- "(b) The plaintiff may obtain the relief provided under Section 699.030 in the manner
-- and subject to the requirements of that section." Same three conditions from P01.
def plaintiff_may_obtain_699_030_relief (c : Case) : Bool :=
  c.writ_issued && c.property_is_personal && c.in_private_place_of_defendant

#guard officer_must_comply_699_030 ({ writ_issued := true, property_is_personal := true, in_private_place_of_defendant := true } : Case) = true
#guard officer_must_comply_699_030 ({ writ_issued := false, property_is_personal := true, in_private_place_of_defendant := true } : Case) = false
#guard officer_must_comply_699_030 ({ writ_issued := true, property_is_personal := false, in_private_place_of_defendant := true } : Case) = false
#guard officer_must_comply_699_030 ({ writ_issued := true, property_is_personal := true, in_private_place_of_defendant := false } : Case) = false
#guard officer_must_comply_699_030 ({} : Case) = false
#guard plaintiff_may_obtain_699_030_relief ({ writ_issued := true, property_is_personal := true, in_private_place_of_defendant := true } : Case) = true
#guard plaintiff_may_obtain_699_030_relief ({ writ_issued := false, property_is_personal := true, in_private_place_of_defendant := true } : Case) = false
#guard plaintiff_may_obtain_699_030_relief ({ writ_issued := true, property_is_personal := true, in_private_place_of_defendant := false } : Case) = false
#guard plaintiff_may_obtain_699_030_relief ({ writ_issued := true, property_is_personal := false, in_private_place_of_defendant := true } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, officer (P01 P02): all conditions met
#guard (officer_must_comply_699_030 {writ_issued := true, property_is_personal := true, in_private_place_of_defendant := true} == true)

-- all conditions, plaintiff (P01 P03): all conditions met
#guard (plaintiff_may_obtain_699_030_relief {writ_issued := true, property_is_personal := true, in_private_place_of_defendant := true} == true)

-- no writ, officer (P01): writ must have been issued
#guard (officer_must_comply_699_030 {writ_issued := false, property_is_personal := true, in_private_place_of_defendant := true} == false)

-- no writ, plaintiff (P01): writ must have been issued
#guard (plaintiff_may_obtain_699_030_relief {writ_issued := false, property_is_personal := true, in_private_place_of_defendant := true} == false)

-- real property, officer (P01): must be personal property
#guard (officer_must_comply_699_030 {writ_issued := true, property_is_personal := false, in_private_place_of_defendant := true} == false)

-- real property, plaintiff (P01): must be personal property
#guard (plaintiff_may_obtain_699_030_relief {writ_issued := true, property_is_personal := false, in_private_place_of_defendant := true} == false)

-- not private place, officer (P01): must be in a private place of defendant
#guard (officer_must_comply_699_030 {writ_issued := true, property_is_personal := true, in_private_place_of_defendant := false} == false)

-- not private place, plaintiff (P01): must be in a private place of defendant
#guard (plaintiff_may_obtain_699_030_relief {writ_issued := true, property_is_personal := true, in_private_place_of_defendant := false} == false)

-- defaults, officer (P01): nothing met
#guard (officer_must_comply_699_030 {} == false)

-- defaults, plaintiff (P01): nothing met
#guard (plaintiff_may_obtain_699_030_relief {} == false)

-- only private place, officer (P01): no writ, not personal
#guard (officer_must_comply_699_030 {in_private_place_of_defendant := true} == false)

-- only writ, plaintiff (P01): other conditions missing
#guard (plaintiff_may_obtain_699_030_relief {writ_issued := true} == false)

end CaliforniaLaw.CCP.S488_070
