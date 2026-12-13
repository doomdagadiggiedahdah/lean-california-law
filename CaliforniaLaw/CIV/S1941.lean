/-!
# Civil Code § 1941

Status: **passed**

## The law

Amended by Code Amendments 1873-74, Ch. 612.. In force from between 0001-01-01 and 1990-01-01 (exact day not in files).

**P01** Section Nineteen Hundred and Forty-one.

**P02** The lessor of a building intended for the occupation of human beings must, in the absence of an agreement to the contrary, put it into a condition fit for such occupation, and repair all subsequent dilapidations thereof, which render it untenantable, except such as are mentioned in section nineteen hundred and twenty-nine.
-/

/-!
## Choices made where the text is open

- Does "except such as are mentioned in section 1929" qualify only the duty to repair subsequent dilapidations (my reading) or also the initial duty to make the building fit?
- Does "which render it untenantable" qualify all subsequent dilapidations (my reading: only untenantable ones must be repaired)?
- Section 1929 is not in the file; it is a single yes/no header fact.
- Does the "agreement to the contrary" apply to both duties (my reading) or only the first?
-/

/-!
## Points a checker marked as unclear or missing

- The section 1929 exception is applied only to subsequent dilapidations, not to the initial duty to make the building fit. Grammatically it modifies 'dilapidations', so this is a fair reading.
- Whether a dilapidation is of the section 1929 kind depends on a section that is not in the file; it is one opaque Bool.
-/

namespace CaliforniaLaw.CIV.S1941

/-- A lease situation under this section (P02). -/
structure Case where
  /-- The leased building is intended for occupation by human beings (P02). -/
  forHumanOccupation : Bool := true
  /-- The lessor and lessee have an agreement to the contrary, i.e. one that removes the lessor's duty to make or keep the building fit (P02). -/
  agreementToContrary : Bool := false
  /-- The building is not in a condition fit for human occupation at the start of the lease (P02). -/
  unfitAtStart : Bool := false
  /-- A dilapidation arose after the lease began (a "subsequent dilapidation") that renders the building untenantable (P02). -/
  subsequentDilapidationUntenantable : Bool := false
  /-- That dilapidation is one of the kind mentioned in section 1929, which is not in the file; treated as one yes/no field (P02). -/
  dilapidationIsSection1929Kind : Bool := false
  deriving DecidableEq, Repr

/-- Whether the lessor is legally required to put the building into a fit condition at the start of the lease. True only for a human-occupation building, with no contrary agreement, that is unfit at the start. Does NOT cover repairs of later dilapidations, remedies, or rent reductions. -/
-- P02: "The lessor of a building intended for the occupation of human beings must, in the absence of an
-- agreement to the contrary, put it into a condition fit for such occupation, ..."
-- Reading: the section 1929 exception attaches only to the repair of dilapidations, not to the initial duty.
def mustMakeFit (c : Case) : Bool :=
  c.forHumanOccupation && !c.agreementToContrary && c.unfitAtStart

/-- Whether the lessor is legally required to repair a subsequent dilapidation. True only for a human-occupation building, with no contrary agreement, where the dilapidation renders it untenantable and is not of the section 1929 kind. Does NOT cover remedies or damages. -/
-- P02: "... and repair all subsequent dilapidations thereof, which render it untenantable, except such as
-- are mentioned in section nineteen hundred and twenty-nine."
def mustRepairDilapidation (c : Case) : Bool :=
  c.forHumanOccupation && !c.agreementToContrary && c.subsequentDilapidationUntenantable
    && !c.dilapidationIsSection1929Kind

#guard mustMakeFit { unfitAtStart := true } = true
#guard mustMakeFit {} = false
#guard mustMakeFit { unfitAtStart := true, agreementToContrary := true } = false
#guard mustMakeFit { unfitAtStart := true, forHumanOccupation := false } = false
#guard mustMakeFit { unfitAtStart := true, dilapidationIsSection1929Kind := true } = true
#guard mustRepairDilapidation { subsequentDilapidationUntenantable := true } = true
#guard mustRepairDilapidation {} = false
#guard mustRepairDilapidation { subsequentDilapidationUntenantable := true, dilapidationIsSection1929Kind := true } = false
#guard mustRepairDilapidation { subsequentDilapidationUntenantable := true, agreementToContrary := true } = false
#guard mustRepairDilapidation { subsequentDilapidationUntenantable := true, forHumanOccupation := false } = false
#guard mustRepairDilapidation { unfitAtStart := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unfit at start (P02): lessor must put it into fit condition
#guard (mustMakeFit {unfitAtStart := true} == true)

-- fit at start (P02): already fit
#guard (mustMakeFit {unfitAtStart := false} == false)

-- unfit, contrary agreement (P02): in the absence of an agreement to the contrary
#guard (mustMakeFit {unfitAtStart := true, agreementToContrary := true} == false)

-- unfit, not for humans (P02): only buildings intended for human occupation
#guard (mustMakeFit {unfitAtStart := true, forHumanOccupation := false} == false)

-- unfit, 1929 flag irrelevant to start (P02): 1929 exception attaches to dilapidations
#guard (mustMakeFit {unfitAtStart := true, dilapidationIsSection1929Kind := true} == true)

-- untenantable dilapidation (P02): repair subsequent dilapidations rendering untenantable
#guard (mustRepairDilapidation {subsequentDilapidationUntenantable := true} == true)

-- no untenantable dilapidation (P02): only those rendering it untenantable
#guard (mustRepairDilapidation {subsequentDilapidationUntenantable := false} == false)

-- 1929 kind (P02): except such as are mentioned in section 1929
#guard (mustRepairDilapidation {subsequentDilapidationUntenantable := true, dilapidationIsSection1929Kind := true} == false)

-- dilapidation, contrary agreement (P02): agreement to the contrary
#guard (mustRepairDilapidation {subsequentDilapidationUntenantable := true, agreementToContrary := true} == false)

-- dilapidation, not for humans (P02): only human-occupation buildings
#guard (mustRepairDilapidation {subsequentDilapidationUntenantable := true, forHumanOccupation := false} == false)

-- unfit start alone, no dilapidation duty (P02): no subsequent dilapidation
#guard (mustRepairDilapidation {unfitAtStart := true} == false)

-- both duties (P02): both conditions present
#guard (mustMakeFit {unfitAtStart := true, subsequentDilapidationUntenantable := true} && mustRepairDilapidation {unfitAtStart := true, subsequentDilapidationUntenantable := true})

-- dilapidation only, no start duty (P02): was fit at start
#guard (mustMakeFit {subsequentDilapidationUntenantable := true} == false)

end CaliforniaLaw.CIV.S1941
