/-!
# Civil Code § 1613

Status: **passed**

## The law

Stats. 1931, Ch. 1070. In force from between 1931-01-01 and 1933-01-01 (exact day not in files).

**P01** Where a contract provides an exclusive method by which its consideration is to be ascertained, which method appears possible on its face, but in fact is, or becomes, impossible of execution, such provision only is void; but this section shall not apply to the cases provided for in sections 1729 and 1730 of this code.
-/

/-!
## Choices made where the text is open

- The section says the method must appear possible on its face but in fact be impossible. I required both facts, as the header gives them. A method that was plainly impossible on its face is not voided by this section. Please confirm.
-/

namespace CaliforniaLaw.CIV.S1613

/-- Facts about a contract's method for ascertaining consideration (CIV 1613). -/
structure Case where
  /-- True if the contract provides an exclusive method by which its consideration is to be ascertained (P01). -/
  exclusiveMethodForConsideration : Bool := false
  /-- True if the method appears possible on its face (P01). -/
  appearsPossibleOnFace : Bool := false
  /-- True if the method is in fact impossible to execute, or has become impossible (P01). -/
  inFactOrBecomesImpossible : Bool := false
  /-- True if the case is one provided for in Civil Code sections 1729 or 1730 (P01). -/
  coveredBySection1729Or1730 : Bool := false
  deriving DecidableEq, Repr

/-- True if this section makes the method-of-ascertaining-consideration provision void (and only that provision). False means this section does not void it. It does NOT cover whether the rest of the contract stands or what consideration is then owed. -/
-- "Where a contract provides an exclusive method by which its consideration is to be
-- ascertained, which method appears possible on its face, but in fact is, or becomes,
-- impossible of execution, such provision only is void; but this section shall not apply
-- to the cases provided for in sections 1729 and 1730 of this code."
def methodProvisionVoid (c : Case) : Bool :=
  c.exclusiveMethodForConsideration &&
    c.appearsPossibleOnFace &&
    c.inFactOrBecomesImpossible &&
    !c.coveredBySection1729Or1730

#guard methodProvisionVoid { exclusiveMethodForConsideration := true, appearsPossibleOnFace := true, inFactOrBecomesImpossible := true } = true
#guard methodProvisionVoid { exclusiveMethodForConsideration := true, appearsPossibleOnFace := true, inFactOrBecomesImpossible := true, coveredBySection1729Or1730 := true } = false
#guard methodProvisionVoid { appearsPossibleOnFace := true, inFactOrBecomesImpossible := true } = false
#guard methodProvisionVoid { exclusiveMethodForConsideration := true, inFactOrBecomesImpossible := true } = false
#guard methodProvisionVoid { exclusiveMethodForConsideration := true, appearsPossibleOnFace := true } = false
#guard methodProvisionVoid {} = false
#guard methodProvisionVoid { coveredBySection1729Or1730 := true } = false
#guard methodProvisionVoid { exclusiveMethodForConsideration := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): exclusive method, possible on face, impossible in fact: provision void
#guard (methodProvisionVoid {exclusiveMethodForConsideration := true, appearsPossibleOnFace := true, inFactOrBecomesImpossible := true} == true)

-- method not exclusive (P01): section applies only to an exclusive method
#guard (methodProvisionVoid {appearsPossibleOnFace := true, inFactOrBecomesImpossible := true} == false)

-- not possible on its face (P01): method must appear possible on its face
#guard (methodProvisionVoid {exclusiveMethodForConsideration := true, inFactOrBecomesImpossible := true} == false)

-- method still possible (P01): method must be or become impossible
#guard (methodProvisionVoid {exclusiveMethodForConsideration := true, appearsPossibleOnFace := true} == false)

-- sections 1729/1730 case (P01): section shall not apply to cases in 1729 and 1730
#guard (methodProvisionVoid {exclusiveMethodForConsideration := true, appearsPossibleOnFace := true, inFactOrBecomesImpossible := true, coveredBySection1729Or1730 := true} == false)

-- defaults (P01): no conditions
#guard (methodProvisionVoid {} == false)

-- only 1729 flag (P01): excluded and conditions unmet
#guard (methodProvisionVoid {coveredBySection1729Or1730 := true} == false)

-- exclusive and impossible but 1729 and not possible on face (P01): not void
#guard (methodProvisionVoid {exclusiveMethodForConsideration := true, inFactOrBecomesImpossible := true, coveredBySection1729Or1730 := true} == false)

-- only impossible (P01): needs exclusive method appearing possible
#guard (methodProvisionVoid {inFactOrBecomesImpossible := true} == false)

-- only exclusive (P01): not impossible
#guard (methodProvisionVoid {exclusiveMethodForConsideration := true} == false)

-- possible on face and impossible, but not exclusive, with 1729 (P01): not void
#guard (methodProvisionVoid {appearsPossibleOnFace := true, inFactOrBecomesImpossible := true, coveredBySection1729Or1730 := true} == false)

-- only possible on face (P01): not void
#guard (methodProvisionVoid {appearsPossibleOnFace := true} == false)

end CaliforniaLaw.CIV.S1613
