/-!
# Business and Professions Code § 17075

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** In any action where it is alleged and shown that the person complained against is selling below his cost of doing business, and such person is including labor at less than the prevailing wage scale in the trade in which such person is engaged for the locality or vicinity in which he is doing business, evidence of such prevailing wage scale shall be admissible to prove the intent or purpose of such person to violate this chapter.
-/

/-!
## Choices made where the text is open

- P01 only says when the evidence "shall be admissible". I return false when the conditions are not met, but the text does not say it is inadmissible otherwise. Please confirm this reading.
- "Alleged and shown" is read as both required for each of the two conditions (below-cost selling and sub-prevailing wage).
- Below-cost selling alleged and shown, sub-prevailing wage shown but not alleged: it is unclear whether "alleged and shown" governs the second clause ("and such person is including labor...") or only the below-cost clause.
- Below-cost selling alleged and shown, sub-prevailing wage alleged but not shown: under a reading where the second clause is a bare fact condition, not tied to "shown", the outcome is not fixed by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P01 'alleged and shown that [selling below cost], and such person is including labor at less than the prevailing wage scale' - the code requires the sub-prevailing-wage element to be both alleged and shown. One could read the second clause as a bare factual condition (not necessarily alleged). Reading 'alleged and shown that' as governing both 'that' clauses is fair.
- there are no separate facts for whether the prevailing wage scale is that of the person's trade and of the locality/vicinity where they do business; these are folded into the subPrevailingWage fields' meaning.
-/

namespace CaliforniaLaw.BPC.S17075

/-- Facts about an action under the chapter on selling below cost (P01). -/
structure Case where
  /-- It is alleged that the person complained against is selling below their cost of doing business (P01). -/
  sellingBelowCostAlleged : Bool := false
  /-- That below-cost selling has been shown (P01). -/
  sellingBelowCostShown : Bool := false
  /-- It is alleged that the person includes labor at less than the prevailing wage scale in their trade for the locality (P01). -/
  subPrevailingWageAlleged : Bool := false
  /-- That sub-prevailing-wage labor has been shown (P01). -/
  subPrevailingWageShown : Bool := false
  deriving DecidableEq, Repr

/-- True if evidence of the prevailing wage scale is admissible to prove intent or purpose to
violate the chapter (P01). Does NOT cover whether the violation is proven. -/
/- "In any action where it is alleged and shown that the person complained against is selling below
his cost of doing business, and such person is including labor at less than the prevailing wage
scale ..., evidence of such prevailing wage scale shall be admissible to prove the intent or
purpose of such person to violate this chapter."
Both conditions joined by "and"; each must be alleged and shown. -/
def prevailingWageEvidenceAdmissible (c : Case) : Bool :=
  c.sellingBelowCostAlleged && c.sellingBelowCostShown
    && c.subPrevailingWageAlleged && c.subPrevailingWageShown

#guard prevailingWageEvidenceAdmissible { sellingBelowCostAlleged := true, sellingBelowCostShown := true, subPrevailingWageAlleged := true, subPrevailingWageShown := true }
#guard !prevailingWageEvidenceAdmissible { sellingBelowCostAlleged := true, sellingBelowCostShown := false, subPrevailingWageAlleged := true, subPrevailingWageShown := true }
#guard !prevailingWageEvidenceAdmissible { sellingBelowCostAlleged := true, sellingBelowCostShown := true, subPrevailingWageAlleged := true, subPrevailingWageShown := false }
#guard !prevailingWageEvidenceAdmissible { sellingBelowCostAlleged := false, sellingBelowCostShown := true, subPrevailingWageAlleged := true, subPrevailingWageShown := true }
#guard !prevailingWageEvidenceAdmissible { sellingBelowCostAlleged := true, sellingBelowCostShown := true, subPrevailingWageAlleged := false, subPrevailingWageShown := true }
#guard !prevailingWageEvidenceAdmissible {}
#guard !prevailingWageEvidenceAdmissible { sellingBelowCostAlleged := true, sellingBelowCostShown := true }
#guard !prevailingWageEvidenceAdmissible { subPrevailingWageAlleged := true, subPrevailingWageShown := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all alleged and shown (P01): below cost alleged and shown and sub-prevailing labor alleged and shown
#guard (prevailingWageEvidenceAdmissible {sellingBelowCostAlleged := true, sellingBelowCostShown := true, subPrevailingWageAlleged := true, subPrevailingWageShown := true} == true)

-- below cost not alleged (P01): below cost must be alleged
#guard (prevailingWageEvidenceAdmissible {sellingBelowCostAlleged := false, sellingBelowCostShown := true, subPrevailingWageAlleged := true, subPrevailingWageShown := true} == false)

-- below cost not shown (P01): below cost must be shown
#guard (prevailingWageEvidenceAdmissible {sellingBelowCostAlleged := true, sellingBelowCostShown := false, subPrevailingWageAlleged := true, subPrevailingWageShown := true} == false)

-- below cost neither alleged nor shown (P01): below cost element missing
#guard (prevailingWageEvidenceAdmissible {sellingBelowCostAlleged := false, sellingBelowCostShown := false, subPrevailingWageAlleged := true, subPrevailingWageShown := true} == false)

-- wage element absent entirely (P01): sub-prevailing labor element missing
#guard (prevailingWageEvidenceAdmissible {sellingBelowCostAlleged := true, sellingBelowCostShown := true, subPrevailingWageAlleged := false, subPrevailingWageShown := false} == false)

-- nothing (P01): no element
#guard (prevailingWageEvidenceAdmissible {} == false)

-- only below cost alleged (P01): not shown, no wage element
#guard (prevailingWageEvidenceAdmissible {sellingBelowCostAlleged := true} == false)

-- only below cost shown (P01): not alleged, no wage element
#guard (prevailingWageEvidenceAdmissible {sellingBelowCostShown := true} == false)

-- wage alleged only, below cost shown not alleged (P01): below cost not alleged
#guard (prevailingWageEvidenceAdmissible {sellingBelowCostShown := true, subPrevailingWageAlleged := true} == false)

-- wage alleged only, below cost alleged not shown (P01): below cost not shown
#guard (prevailingWageEvidenceAdmissible {sellingBelowCostAlleged := true, subPrevailingWageAlleged := true} == false)

-- wage shown only, below cost alleged not shown (P01): below cost not shown
#guard (prevailingWageEvidenceAdmissible {sellingBelowCostAlleged := true, subPrevailingWageShown := true} == false)

-- wage shown only, below cost shown not alleged (P01): below cost not alleged
#guard (prevailingWageEvidenceAdmissible {sellingBelowCostShown := true, subPrevailingWageShown := true} == false)

-- only wage elements (P01): below cost element missing
#guard (prevailingWageEvidenceAdmissible {subPrevailingWageAlleged := true, subPrevailingWageShown := true} == false)

-- only wage alleged (P01): below cost element missing
#guard (prevailingWageEvidenceAdmissible {subPrevailingWageAlleged := true} == false)

end CaliforniaLaw.BPC.S17075
