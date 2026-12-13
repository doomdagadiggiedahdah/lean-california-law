/-!
# Vehicle Code § 21215.5

Status: **passed**

## The law

Stats. 2015, Ch. 496, Sec. 2 (SB 530, 2015-16 session). In force from 2016-01-01.

**P01** This article does not preclude a local authority from imposing more stringent operating or equipment requirements on a pedicab subject to this article.
-/

namespace CaliforniaLaw.VEH.S21215_5

/-- Facts about a local authority's pedicab requirement (Vehicle Code 21215.5). -/
structure Case where
  /-- The pedicab is subject to the article this section belongs to (P01). -/
  pedicabSubjectToArticle : Bool := false
  /-- The local authority's requirement concerns operating or equipment requirements (P01). -/
  isOperatingOrEquipmentRequirement : Bool := false
  /-- The requirement is more stringent than the article's (P01). -/
  isMoreStringent : Bool := false
  deriving DecidableEq, Repr

/-- Whether the article does NOT preclude the local authority from imposing this requirement
(1 = permitted by this section, 0 = not covered by this section's permission).
Does NOT cover whether other law forbids it. -/
/- "This article does not preclude a local authority from imposing more stringent operating
or equipment requirements on a pedicab subject to this article."
All three facts must hold (and-conjunction of the three conditions). -/
def localRequirementNotPrecluded (c : Case) : Nat :=
  if c.pedicabSubjectToArticle && c.isOperatingOrEquipmentRequirement && c.isMoreStringent
  then 1 else 0

#guard localRequirementNotPrecluded { pedicabSubjectToArticle := true, isOperatingOrEquipmentRequirement := true, isMoreStringent := true } = 1
#guard localRequirementNotPrecluded { pedicabSubjectToArticle := true, isOperatingOrEquipmentRequirement := true, isMoreStringent := false } = 0
#guard localRequirementNotPrecluded { pedicabSubjectToArticle := true, isOperatingOrEquipmentRequirement := false, isMoreStringent := true } = 0
#guard localRequirementNotPrecluded { pedicabSubjectToArticle := false, isOperatingOrEquipmentRequirement := true, isMoreStringent := true } = 0
#guard localRequirementNotPrecluded {} = 0
#guard localRequirementNotPrecluded { isMoreStringent := true } = 0
#guard localRequirementNotPrecluded { pedicabSubjectToArticle := true } = 0
#guard localRequirementNotPrecluded { pedicabSubjectToArticle := true, isOperatingOrEquipmentRequirement := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three conditions met (P01): more stringent operating/equipment requirement on a pedicab subject to the article is not precluded
#guard (localRequirementNotPrecluded ({pedicabSubjectToArticle := true, isOperatingOrEquipmentRequirement := true, isMoreStringent := true} : Case) == 1)

-- all three met, decide form (P01): same as above
#guard (decide (localRequirementNotPrecluded ({pedicabSubjectToArticle := true, isOperatingOrEquipmentRequirement := true, isMoreStringent := true} : Case) = 1))

-- nothing met (P01): none of the section's conditions hold
#guard (localRequirementNotPrecluded ({} : Case) == 0)

-- not more stringent (P01): section only covers more stringent requirements
#guard (localRequirementNotPrecluded ({pedicabSubjectToArticle := true, isOperatingOrEquipmentRequirement := true, isMoreStringent := false} : Case) == 0)

-- not operating or equipment requirement (P01): section only covers operating or equipment requirements
#guard (localRequirementNotPrecluded ({pedicabSubjectToArticle := true, isOperatingOrEquipmentRequirement := false, isMoreStringent := true} : Case) == 0)

-- pedicab not subject to article (P01): section only covers pedicabs subject to the article
#guard (localRequirementNotPrecluded ({pedicabSubjectToArticle := false, isOperatingOrEquipmentRequirement := true, isMoreStringent := true} : Case) == 0)

-- only subject to article (P01): missing two conditions
#guard (localRequirementNotPrecluded ({pedicabSubjectToArticle := true} : Case) == 0)

-- only operating/equipment (P01): missing two conditions
#guard (localRequirementNotPrecluded ({isOperatingOrEquipmentRequirement := true} : Case) == 0)

-- only more stringent (P01): missing two conditions
#guard (localRequirementNotPrecluded ({isMoreStringent := true} : Case) == 0)

-- all met is not 0 (P01): permitted case
#guard (localRequirementNotPrecluded ({pedicabSubjectToArticle := true, isOperatingOrEquipmentRequirement := true, isMoreStringent := true} : Case) != 0)

-- not stringent is not 1 (P01): less or equally stringent requirement not covered
#guard (localRequirementNotPrecluded ({pedicabSubjectToArticle := true, isOperatingOrEquipmentRequirement := true} : Case) != 1)

-- not subject, not stringent (P01): two conditions fail
#guard (localRequirementNotPrecluded ({isOperatingOrEquipmentRequirement := true, isMoreStringent := false} : Case) == 0)

end CaliforniaLaw.VEH.S21215_5
