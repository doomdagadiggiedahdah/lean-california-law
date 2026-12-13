/-!
# Code of Civil Procedure § 436

Status: **passed**

## The law

Stats. 1983, Ch. 1167, Sec. 4. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** The court may, upon a motion made pursuant to Section 435, or at any time in its discretion, and upon terms it deems proper:

**P02** (a) Strike out any irrelevant, false, or improper matter inserted in any pleading.

**P03** (b) Strike out all or any part of any pleading not drawn or filed in conformity with the laws of this state, a court rule, or an order of the court.
-/

/-!
## Choices made where the text is open

- Whether matter is "irrelevant, false, or improper" is a court judgment; the model takes it as a given fact.
- "upon terms it deems proper" (the conditions of striking) is not modelled.
- The text does not say who must raise the issue or whether a motion is needed; read as: the court may act on a Section 435 motion or on its own at any time.
-/

/-!
## Points a checker marked as unclear or missing

- 'upon terms it deems proper' (P01) is not modeled. It affects how the court strikes, not whether it may.
-/

namespace CaliforniaLaw.CCP.S436

/-- A pleading before the court (CCP 436). -/
structure Case where
  /-- The pleading contains irrelevant, false, or improper matter (P02). -/
  hasIrrelevantFalseOrImproperMatter : Bool := false
  /-- The pleading, or part of it, was not drawn or filed in conformity with California law, a court rule, or a court order (P03). -/
  notInConformity : Bool := false
  deriving DecidableEq, Repr

/-- True when the court has power to strike out the irrelevant, false, or improper matter inserted in the pleading (P02), on a Section 435 motion or on its own at any time, on terms it deems proper. Does NOT say the court must strike it. -/
-- "The court may, upon a motion made pursuant to Section 435, or at any time in its discretion,
-- and upon terms it deems proper: (a) Strike out any irrelevant, false, or improper matter
-- inserted in any pleading."  Power exists with or without a motion.
def mayStrikeMatter (c : Case) : Bool :=
  c.hasIrrelevantFalseOrImproperMatter

/-- True when the court has power to strike out all or any part of the pleading for nonconformity with law, court rule, or court order (P03). Does NOT say the court must. -/
-- "(b) Strike out all or any part of any pleading not drawn or filed in conformity with the
-- laws of this state, a court rule, or an order of the court."
def mayStrikePleadingPart (c : Case) : Bool :=
  c.notInConformity

#guard mayStrikeMatter ({} : Case) = false
#guard mayStrikeMatter ({ hasIrrelevantFalseOrImproperMatter := true } : Case) = true
#guard mayStrikeMatter ({ notInConformity := true } : Case) = false
#guard mayStrikePleadingPart ({} : Case) = false
#guard mayStrikePleadingPart ({ notInConformity := true } : Case) = true
#guard mayStrikePleadingPart ({ hasIrrelevantFalseOrImproperMatter := true } : Case) = false
#guard mayStrikePleadingPart ({ hasIrrelevantFalseOrImproperMatter := true, notInConformity := true } : Case) = true
#guard mayStrikeMatter ({ hasIrrelevantFalseOrImproperMatter := true, notInConformity := true } : Case) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- improper matter: may strike matter (P01 P02): (a)
#guard (mayStrikeMatter {hasIrrelevantFalseOrImproperMatter := true} == true)

-- no improper matter: no power under (a) (P02): (a) needs such matter
#guard (mayStrikeMatter {hasIrrelevantFalseOrImproperMatter := false} == false)

-- nonconforming: may strike pleading part (P01 P03): (b)
#guard (mayStrikePleadingPart {notInConformity := true} == true)

-- conforming: no power under (b) (P03): (b) needs nonconformity
#guard (mayStrikePleadingPart {notInConformity := false} == false)

-- improper matter only: (b) not triggered (P03): separate grounds
#guard (mayStrikePleadingPart {hasIrrelevantFalseOrImproperMatter := true, notInConformity := false} == false)

-- nonconforming only: (a) not triggered (P02): separate grounds
#guard (mayStrikeMatter {hasIrrelevantFalseOrImproperMatter := false, notInConformity := true} == false)

-- both: (a) power (P02): (a)
#guard (mayStrikeMatter {hasIrrelevantFalseOrImproperMatter := true, notInConformity := true} == true)

-- both: (b) power (P03): (b)
#guard (mayStrikePleadingPart {hasIrrelevantFalseOrImproperMatter := true, notInConformity := true} == true)

-- defaults: no power (P02 P03): neither ground
#guard ((mayStrikeMatter {} || mayStrikePleadingPart {}) == false)

-- improper matter only: combined (P02 P03): only (a)
#guard ((mayStrikeMatter {hasIrrelevantFalseOrImproperMatter := true} && !mayStrikePleadingPart {hasIrrelevantFalseOrImproperMatter := true}) == true)

-- nonconformity only: combined (P02 P03): only (b)
#guard ((!mayStrikeMatter {notInConformity := true} && mayStrikePleadingPart {notInConformity := true}) == true)

-- both grounds: combined (P02 P03): both
#guard ((mayStrikeMatter {hasIrrelevantFalseOrImproperMatter := true, notInConformity := true} && mayStrikePleadingPart {hasIrrelevantFalseOrImproperMatter := true, notInConformity := true}) == true)

end CaliforniaLaw.CCP.S436
