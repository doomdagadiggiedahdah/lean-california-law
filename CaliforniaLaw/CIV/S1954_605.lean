/-!
# Civil Code § 1954.605

Status: **passed**

## The law

Stats. 2016, Ch. 599, Sec. 3 (AB 551, 2015-16 session). In force from 2017-01-01.

**P01** The landlord shall notify the tenants of those units inspected by the pest control operator pursuant to Section 1954.604 of the pest control operator’s findings.

**P02** The notification shall be in writing and made within two business days of receipt of the pest control operator’s findings.

**P03** For confirmed infestations in common areas, all tenants shall be provided notice of the pest control operator’s findings.
-/

/-!
## Choices made where the text is open

- "Business day" is not defined in this section; the deadline is returned as a count of 2 business days and no calendar is modelled.
- P01 requires notice to tenants of inspected units whatever the findings were (even if no infestation was found). I read it that way.
- For common-area infestations, "all tenants" is read as every tenant of the premises, whether or not their unit was inspected.
- It is unclear whether the two-business-day deadline (P02) applies to the common-area notice in P03 for tenants whose units were not inspected. It is also unclear what the deadline is when no notice is required.
-/

/-!
## Points a checker marked as unclear or missing

- P02's writing and two-business-day rules clearly apply to the P01 notice. Whether they also apply to the P03 notice to all tenants is not stated. The code applies the 2-day constant in every case, which is a fair reading.
- Nothing models whether the notice is in writing, when the findings were received, or how many business days passed, so compliance with P02 cannot be checked. Only the 2-business-day limit is encoded as a constant.
- The confirmedCommonAreaInfestation flag combines 'confirmed' and 'in a common area'. A confirmed infestation only inside a unit, or a suspected one in a common area, must be entered as false. The facts cannot tell these cases apart, but the result is correct if they are entered properly.
-/

namespace CaliforniaLaw.CIV.S1954_605

/-- Facts for CIV 1954.605. -/
structure Case where
  /-- True if the tenant's unit was inspected by the pest control operator under Section 1954.604. P01 -/
  tenantUnitInspected : Bool := false
  /-- True if the pest control operator confirmed an infestation in common areas. P03 -/
  confirmedCommonAreaInfestation : Bool := false
  deriving DecidableEq, Repr

/-- Whether the landlord must notify this tenant, in writing, of the pest control operator's findings. Does NOT cover content. -/
/- P01: "The landlord shall notify the tenants of those units inspected by the pest control operator ... of the pest control operator's findings."
   P03: "For confirmed infestations in common areas, all tenants shall be provided notice of the pest control operator's findings."
   Two separate triggers joined by "or". -/
def mustNotifyTenant (c : Case) : Bool :=
  c.tenantUnitInspected || c.confirmedCommonAreaInfestation

/-- Maximum number of business days after receipt of the operator's findings within which the notice must be made. -/
/- P02: "The notification shall be in writing and made within two business days of receipt of the pest control operator's findings." -/
def noticeDeadlineBusinessDays (c : Case) : Nat :=
  2

#guard mustNotifyTenant { tenantUnitInspected := true } = true
#guard mustNotifyTenant { confirmedCommonAreaInfestation := true } = true
#guard mustNotifyTenant { tenantUnitInspected := true, confirmedCommonAreaInfestation := true } = true
#guard mustNotifyTenant {} = false
#guard noticeDeadlineBusinessDays {} = 2
#guard noticeDeadlineBusinessDays { tenantUnitInspected := true } = 2
#guard noticeDeadlineBusinessDays { confirmedCommonAreaInfestation := true } = 2
#guard noticeDeadlineBusinessDays { tenantUnitInspected := true, confirmedCommonAreaInfestation := true } = 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unit inspected (P01): tenants of inspected units must be notified
#guard (mustNotifyTenant {tenantUnitInspected := true} == true)

-- common-area infestation confirmed (P03): all tenants notified of confirmed common-area infestation
#guard (mustNotifyTenant {confirmedCommonAreaInfestation := true} == true)

-- inspected and common area (P01 P03): either ground suffices
#guard (mustNotifyTenant {tenantUnitInspected := true, confirmedCommonAreaInfestation := true} == true)

-- neither (P01 P03): unit not inspected and no confirmed common-area infestation
#guard (mustNotifyTenant {} == false)

-- deadline inspected unit (P02): within two business days of receipt of findings
#guard (noticeDeadlineBusinessDays {tenantUnitInspected := true} == 2)

-- deadline inspected unit plus common area (P02): two business days
#guard (noticeDeadlineBusinessDays {tenantUnitInspected := true, confirmedCommonAreaInfestation := true} == 2)

-- inspected (decide form) (P01): inspected unit
#guard (decide (mustNotifyTenant {tenantUnitInspected := true, confirmedCommonAreaInfestation := false} = true))

-- common area (decide form) (P03): all tenants for common areas
#guard (decide (mustNotifyTenant {tenantUnitInspected := false, confirmedCommonAreaInfestation := true} = true))

-- neither (decide form) (P01 P03): no ground
#guard (decide (mustNotifyTenant {tenantUnitInspected := false, confirmedCommonAreaInfestation := false} = false))

-- neither (negation) (P01 P03): no ground
#guard (!mustNotifyTenant {})

-- deadline (decide form) (P02): two business days
#guard (decide (noticeDeadlineBusinessDays {tenantUnitInspected := true, confirmedCommonAreaInfestation := false} = 2))

-- deadline not more than 2 (P02): within two business days
#guard (decide (noticeDeadlineBusinessDays {tenantUnitInspected := true} ≤ 2))

end CaliforniaLaw.CIV.S1954_605
