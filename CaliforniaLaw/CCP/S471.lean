/-!
# Code of Civil Procedure § 471

Status: **passed**

## The law

Stats. 1986, Ch. 540, Sec. 5. In force from between 1986-01-01 and 1988-01-01 (exact day not in files).

**P01** Where, however, the allegation of the claim or defense to which the proof is directed, is unproved, not in some particular or particulars only, but in its general scope and meaning, it is not to be deemed a case of variance, within the meaning of Sections 469 and 470, but a failure of proof.
-/

/-!
## Choices made where the text is open

- Whether an allegation is unproved "in its general scope and meaning" rather than only in some particular is a judgment for the court. It is taken as an input fact.
-/

namespace CaliforniaLaw.CCP.S471

/-- Facts about proof directed at an allegation of a claim or defense (P01). -/
structure Case where
  /-- The allegation is unproved in its general scope and meaning, not merely in some particular or particulars (P01). False means it is unproved only in particulars (or is proved). -/
  unprovedInGeneralScopeAndMeaning : Bool := false
  deriving DecidableEq, Repr

/-- True if the situation is a failure of proof and is not to be deemed a variance within Sections 469 and 470 (P01). Does not cover whether a variance is material. -/
-- P01: "Where, however, the allegation of the claim or defense to which the proof is directed, is
-- unproved, not in some particular or particulars only, but in its general scope and meaning, it is
-- not to be deemed a case of variance, within the meaning of Sections 469 and 470, but a failure of
-- proof."
def isFailureOfProof (c : Case) : Bool :=
  c.unprovedInGeneralScopeAndMeaning

#guard isFailureOfProof { unprovedInGeneralScopeAndMeaning := true } = true
#guard isFailureOfProof { unprovedInGeneralScopeAndMeaning := false } = false
#guard isFailureOfProof {} = false
#guard (isFailureOfProof { unprovedInGeneralScopeAndMeaning := true } && isFailureOfProof {}) = false
#guard (isFailureOfProof { unprovedInGeneralScopeAndMeaning := true } || isFailureOfProof {}) = true
#guard (!isFailureOfProof {}) = true
#guard (!isFailureOfProof { unprovedInGeneralScopeAndMeaning := true }) = false
#guard isFailureOfProof { unprovedInGeneralScopeAndMeaning := true } != isFailureOfProof {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unproved in general scope (P01): P01: unproved in general scope and meaning is a failure of proof
#guard (isFailureOfProof {unprovedInGeneralScopeAndMeaning := true} == true)

-- unproved only in particulars (P01): P01: failure only in particulars is not a failure of proof under this section
#guard (isFailureOfProof {unprovedInGeneralScopeAndMeaning := false} == false)

-- default case (P01): default is unproved only in particulars or proved
#guard (isFailureOfProof {} == false)

-- anonymous constructor, general (P01): failure of proof
#guard (isFailureOfProof ⟨true⟩ == true)

-- anonymous constructor, particulars (P01): not failure of proof
#guard (isFailureOfProof ⟨false⟩ == false)

-- decide form, general (P01): failure of proof
#guard (decide (isFailureOfProof {unprovedInGeneralScopeAndMeaning := true} = true))

-- negation, particulars (P01): not failure of proof
#guard (!(isFailureOfProof {unprovedInGeneralScopeAndMeaning := false}))

-- outcomes differ (P01): scope of non-proof decides
#guard (isFailureOfProof {unprovedInGeneralScopeAndMeaning := true} != isFailureOfProof {unprovedInGeneralScopeAndMeaning := false})

-- direct Bool, general (P01): failure of proof
#guard (isFailureOfProof {unprovedInGeneralScopeAndMeaning := true})

-- both together (P01): true for general, false by default
#guard (isFailureOfProof {unprovedInGeneralScopeAndMeaning := true} && !isFailureOfProof {})

-- result equals general-scope flag (P01): failure of proof exactly when unproved in general scope
#guard ([true, false].all (fun b => isFailureOfProof {unprovedInGeneralScopeAndMeaning := b} == b))

-- decide form, default (P01): not failure of proof
#guard (decide (isFailureOfProof {} = false))

end CaliforniaLaw.CCP.S471
