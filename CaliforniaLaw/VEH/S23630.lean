/-!
# Vehicle Code § 23630

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** The fact that any person charged with driving under the influence of any drug or the combined influence of alcoholic beverages and any drug in violation of Section 23152 or 23153 is, or has been entitled to use, the drug under the laws of this state shall not constitute a defense against any violation of the sections.
-/

/-!
## Choices made where the text is open

- Person not charged with a drug DUI under 23152 or 23153: the section does not speak to it, so the result of `entitlementIsDefense` is not forced.
-/

namespace CaliforniaLaw.VEH.S23630

/-- Facts about a person charged with drug-related driving under the influence. -/
structure Case where
  /-- True if charged with driving under the influence of a drug, or the combined influence of alcohol and a drug, in violation of Section 23152 or 23153 (P01). -/
  chargedDrugDui : Bool := false
  /-- True if the person is, or has been, entitled under California law to use the drug (P01). -/
  entitledToUseDrugUnderStateLaw : Bool := false
  deriving DecidableEq, Repr

/-- Whether the entitlement to use the drug is a defense to the charge (P01). Does NOT cover whether the person is guilty or any other defense. -/
/- "The fact that any person charged with driving under the influence of any drug ... is, or has been
entitled to use, the drug under the laws of this state shall not constitute a defense". -/
def entitlementIsDefense (c : Case) : Bool := false

#guard entitlementIsDefense {} = false
#guard entitlementIsDefense { chargedDrugDui := true, entitledToUseDrugUnderStateLaw := true } = false
#guard entitlementIsDefense { chargedDrugDui := true, entitledToUseDrugUnderStateLaw := false } = false
#guard entitlementIsDefense { chargedDrugDui := false, entitledToUseDrugUnderStateLaw := true } = false
#guard entitlementIsDefense { entitledToUseDrugUnderStateLaw := true } = false
#guard entitlementIsDefense { chargedDrugDui := true } = false
#guard entitlementIsDefense { chargedDrugDui := true, entitledToUseDrugUnderStateLaw := true } = false
#guard entitlementIsDefense { chargedDrugDui := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- charged, entitled (P01): entitlement shall not constitute a defense
#guard (entitlementIsDefense {chargedDrugDui := true, entitledToUseDrugUnderStateLaw := true} == false)

-- charged, not entitled (P01): no entitlement to rely on, and none would be a defense
#guard (entitlementIsDefense {chargedDrugDui := true, entitledToUseDrugUnderStateLaw := false} == false)

-- charged, entitled (decide form) (P01): entitlement is no defense
#guard (decide (entitlementIsDefense {chargedDrugDui := true, entitledToUseDrugUnderStateLaw := true} = false))

-- charged, entitled (negation) (P01): entitlement is no defense
#guard (!entitlementIsDefense {chargedDrugDui := true, entitledToUseDrugUnderStateLaw := true})

-- entitlement makes no difference when charged (P01): entitlement does not change the result
#guard (entitlementIsDefense {chargedDrugDui := true, entitledToUseDrugUnderStateLaw := true} == entitlementIsDefense {chargedDrugDui := true, entitledToUseDrugUnderStateLaw := false})

-- charged, entitled, neither case is a defense (P01): no defense either way
#guard ((entitlementIsDefense {chargedDrugDui := true, entitledToUseDrugUnderStateLaw := true} || entitlementIsDefense {chargedDrugDui := true, entitledToUseDrugUnderStateLaw := false}) == false)

-- charged under 23152 with prescribed drug (P01): person has been entitled to use the drug; still no defense
#guard (entitlementIsDefense {entitledToUseDrugUnderStateLaw := true, chargedDrugDui := true} == false)

-- charged under 23153 with entitled drug (P01): applies to 23153 too
#guard (decide (entitlementIsDefense {chargedDrugDui := true, entitledToUseDrugUnderStateLaw := true} = false) == true)

-- combined alcohol and drug, entitled (P01): combined influence charge covered
#guard ((entitlementIsDefense {chargedDrugDui := true, entitledToUseDrugUnderStateLaw := true} && true) == false)

-- formerly entitled (P01): 'is, or has been entitled' still no defense
#guard ((!entitlementIsDefense {chargedDrugDui := true, entitledToUseDrugUnderStateLaw := true}) == true)

-- charged, not entitled (decide) (P01): no defense
#guard (decide (entitlementIsDefense {chargedDrugDui := true} = false))

-- charged, not entitled (negation) (P01): no defense
#guard (!entitlementIsDefense {chargedDrugDui := true, entitledToUseDrugUnderStateLaw := false})

end CaliforniaLaw.VEH.S23630
