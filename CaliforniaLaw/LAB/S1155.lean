/-!
# Labor Code § 1155

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** The expressing of any views, arguments, or opinions, or the dissemination thereof, whether in written, printed, graphic, or visual form, shall not constitute evidence of an unfair labor practice under the provisions of this part, if such expression contains no threat of reprisal or force, or promise of benefit.
-/

/-!
## Choices made where the text is open

- "contains no threat of reprisal or force, or promise of benefit": I read it as no threat and no promise. The words could also be read as "no threat, or (a) promise is allowed". Please confirm.
- Whether a statement is a "threat" or a "promise of benefit" is a matter for the fact-finder; I take it as a given fact.
-/

/-!
## Points a checker marked as unclear or missing

- whether oral expression is covered ('whether in written, printed, graphic, or visual form'). The code leaves this to the isExpressionOfViews fact.
-/

namespace CaliforniaLaw.LAB.S1155

/-- What this section says about the expression as evidence. -/
inductive Result where
  /-- The expression does not constitute evidence of an unfair labor practice (P01). -/
  | notEvidence
  /-- This section does not decide the matter. -/
  | notDecidedBySection
  deriving DecidableEq, Repr

/-- Facts about one expression of views (P01). -/
structure Case where
  /-- It is an expression, or dissemination, of views, arguments or opinions, whether written, printed, graphic or visual (P01). -/
  isExpressionOfViews : Bool := false
  /-- The expression contains a threat of reprisal or force (P01). -/
  containsThreatOfReprisalOrForce : Bool := false
  /-- The expression contains a promise of benefit (P01). -/
  containsPromiseOfBenefit : Bool := false
  deriving DecidableEq, Repr

/-- Whether the expression is barred from constituting evidence of an unfair labor practice under this part (P01): notEvidence if it is an expression of views with no threat and no promise; otherwise not decided by this section.
Does NOT cover whether the expression is an unfair labor practice by other evidence. -/
-- "The expressing of any views, arguments, or opinions, or the dissemination thereof,
-- whether in written, printed, graphic, or visual form, shall not constitute evidence of an
-- unfair labor practice ... if such expression contains no threat of reprisal or force, or
-- promise of benefit."
-- Plainest reading: no threat AND no promise.
def evidenceStatus (c : Case) : Result :=
  if c.isExpressionOfViews && !c.containsThreatOfReprisalOrForce && !c.containsPromiseOfBenefit then
    Result.notEvidence
  else
    Result.notDecidedBySection

#guard evidenceStatus { isExpressionOfViews := true } = Result.notEvidence
#guard evidenceStatus {} = Result.notDecidedBySection
#guard evidenceStatus { isExpressionOfViews := true, containsThreatOfReprisalOrForce := true } = Result.notDecidedBySection
#guard evidenceStatus { isExpressionOfViews := true, containsPromiseOfBenefit := true } = Result.notDecidedBySection
#guard evidenceStatus { isExpressionOfViews := true, containsThreatOfReprisalOrForce := true, containsPromiseOfBenefit := true } = Result.notDecidedBySection
#guard evidenceStatus { containsThreatOfReprisalOrForce := true } = Result.notDecidedBySection
#guard evidenceStatus { containsPromiseOfBenefit := true } = Result.notDecidedBySection
#guard evidenceStatus { isExpressionOfViews := false, containsThreatOfReprisalOrForce := false, containsPromiseOfBenefit := false } = Result.notDecidedBySection

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain expression of views (P01): no threat, no promise
#guard (evidenceStatus {isExpressionOfViews := true} == Result.notEvidence)

-- expression with threat (P01): contains threat of reprisal or force
#guard (evidenceStatus {isExpressionOfViews := true, containsThreatOfReprisalOrForce := true} == Result.notDecidedBySection)

-- expression with promise (P01): contains promise of benefit
#guard (evidenceStatus {isExpressionOfViews := true, containsPromiseOfBenefit := true} == Result.notDecidedBySection)

-- expression with threat and promise (P01): both
#guard (evidenceStatus {isExpressionOfViews := true, containsThreatOfReprisalOrForce := true, containsPromiseOfBenefit := true} == Result.notDecidedBySection)

-- not an expression (P01): section covers expressions of views only
#guard (evidenceStatus {} == Result.notDecidedBySection)

-- not an expression, threat (P01): not covered
#guard (evidenceStatus {containsThreatOfReprisalOrForce := true} == Result.notDecidedBySection)

-- not an expression, promise (P01): not covered
#guard (evidenceStatus {containsPromiseOfBenefit := true} == Result.notDecidedBySection)

-- not an expression, both (P01): not covered
#guard (evidenceStatus {containsThreatOfReprisalOrForce := true, containsPromiseOfBenefit := true} == Result.notDecidedBySection)

-- plain expression via decide (P01): no threat, no promise
#guard (decide (evidenceStatus {isExpressionOfViews := true, containsThreatOfReprisalOrForce := false, containsPromiseOfBenefit := false} = Result.notEvidence))

-- threat is not shielded (P01): threat removes protection
#guard (evidenceStatus {isExpressionOfViews := true, containsThreatOfReprisalOrForce := true} != Result.notEvidence)

-- promise is not shielded (P01): promise removes protection
#guard (evidenceStatus {isExpressionOfViews := true, containsPromiseOfBenefit := true} != Result.notEvidence)

-- plain expression is decided (P01): section says not evidence
#guard (evidenceStatus {isExpressionOfViews := true} != Result.notDecidedBySection)

end CaliforniaLaw.LAB.S1155
