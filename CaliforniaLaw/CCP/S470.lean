/-!
# Code of Civil Procedure § 470

Status: **passed**

## The law

Stats. 1986, Ch. 540, Sec. 4. In force from between 1986-01-01 and 1988-01-01 (exact day not in files).

**P01** Where the variance is not material, as provided in Section 469 the court may direct the fact to be found according to the evidence, or may order an immediate amendment, without costs.
-/

/-!
## Choices made where the text is open

- Materiality of a variance is decided under Section 469, which is not in this file. It is taken as an input fact. A person must decide how to feed it in.
- Does the power apply only when the variance is not material, or is the court barred otherwise? I assumed the section gives the power only in that case and says nothing more.
-/

namespace CaliforniaLaw.CCP.S470

/-- Facts about a variance between an allegation and the proof (P01). -/
structure Case where
  /-- The variance is not material, as determined under Section 469 (a question left to that section and the court) (P01). -/
  varianceNotMaterial : Bool := false
  deriving DecidableEq, Repr

/-- True if the court has the power, without costs, to direct the fact to be found according to the evidence or to order an immediate amendment (P01). False means this section gives no such power. Does not cover which of the two the court chooses or any other consequence. -/
-- P01: "Where the variance is not material, as provided in Section 469 the court may direct the fact
-- to be found according to the evidence, or may order an immediate amendment, without costs."
-- The power exists exactly when the variance is not material; materiality itself is left to the court.
def courtMayFindFactOrAmend (c : Case) : Bool :=
  c.varianceNotMaterial

#guard courtMayFindFactOrAmend { varianceNotMaterial := true } = true
#guard courtMayFindFactOrAmend { varianceNotMaterial := false } = false
#guard courtMayFindFactOrAmend {} = false
#guard courtMayFindFactOrAmend { varianceNotMaterial := true } != courtMayFindFactOrAmend {}
#guard (courtMayFindFactOrAmend { varianceNotMaterial := true } && courtMayFindFactOrAmend { varianceNotMaterial := false }) = false
#guard (courtMayFindFactOrAmend { varianceNotMaterial := true } || courtMayFindFactOrAmend { varianceNotMaterial := false }) = true
#guard (!courtMayFindFactOrAmend { varianceNotMaterial := false }) = true
#guard (!courtMayFindFactOrAmend { varianceNotMaterial := true }) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- variance not material (P01): P01: where variance is not material the court may direct the fact found or order amendment
#guard (courtMayFindFactOrAmend {varianceNotMaterial := true} == true)

-- variance material (P01): P01 only gives the power where the variance is not material
#guard (courtMayFindFactOrAmend {varianceNotMaterial := false} == false)

-- default case (material) (P01): default varianceNotMaterial is false
#guard (courtMayFindFactOrAmend {} == false)

-- anonymous constructor, not material (P01): same as not-material case
#guard (courtMayFindFactOrAmend ⟨true⟩ == true)

-- anonymous constructor, material (P01): same as material case
#guard (courtMayFindFactOrAmend ⟨false⟩ == false)

-- decide form, not material (P01): power exists when not material
#guard (decide (courtMayFindFactOrAmend {varianceNotMaterial := true} = true))

-- negation, material (P01): no power when material
#guard (!(courtMayFindFactOrAmend {varianceNotMaterial := false}))

-- outcomes differ (P01): materiality decides the power
#guard (courtMayFindFactOrAmend {varianceNotMaterial := true} != courtMayFindFactOrAmend {varianceNotMaterial := false})

-- direct Bool, not material (P01): power exists when not material
#guard (courtMayFindFactOrAmend {varianceNotMaterial := true})

-- both together (P01): true when not material, false by default
#guard (courtMayFindFactOrAmend {varianceNotMaterial := true} && !courtMayFindFactOrAmend {})

-- result equals non-materiality (P01): power exactly when variance is not material
#guard ([true, false].all (fun b => courtMayFindFactOrAmend {varianceNotMaterial := b} == b))

-- decide form, default (P01): no power when material
#guard (decide (courtMayFindFactOrAmend {} = false))

end CaliforniaLaw.CCP.S470
