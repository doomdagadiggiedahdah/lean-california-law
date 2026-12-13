/-!
# Code of Civil Procedure § 365

Status: **passed**

## The law

Stats. 1975, 2 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Failure to comply with this chapter shall not invalidate any proceedings of any court of this state, nor shall it affect the jurisdiction of the court to render a judgment therein.

**P02** However, failure to comply with such provisions by any attorney at law shall be grounds for professional discipline and the State Bar of California shall investigate and take appropriate action in any such cases brought to its attention.
-/

/-!
## Points a checker marked as unclear or missing

- the section does not say what 'this chapter' requires. The code rightly treats compliance as one yes/no fact.
- the State Bar's duty to investigate and act (P02, 'in any such cases brought to its attention') is not modeled. There is no fact for whether the case was brought to the Bar's attention.
-/

namespace CaliforniaLaw.CCP.S365

/-- A failure to comply with the chapter (P01-P02). -/
structure Case where
  /-- Whether someone failed to comply with the provisions of this chapter (P01). -/
  failedToComply : Bool := false
  /-- Whether the person who failed to comply is an attorney at law (P02). -/
  isAttorney : Bool := false
  deriving DecidableEq, Repr

/-- Whether the failure invalidates the court proceedings or affects the court's jurisdiction to render judgment (P01). -/
/- P01: "Failure to comply with this chapter shall not invalidate any proceedings of any court of this
   state, nor shall it affect the jurisdiction of the court to render a judgment therein."
   So the answer is always false, whatever the facts. -/
def proceedingsAffected (c : Case) : Bool :=
  false

/-- Whether the failure is grounds for professional discipline by the State Bar (P02). Does not cover what discipline results. -/
/- P02: "failure to comply with such provisions by any attorney at law shall be grounds for
   professional discipline". Needs both a failure and an attorney. -/
def groundsForDiscipline (c : Case) : Bool :=
  c.failedToComply && c.isAttorney

#guard proceedingsAffected {} = false
#guard proceedingsAffected { failedToComply := true } = false
#guard proceedingsAffected { failedToComply := true, isAttorney := true } = false
#guard proceedingsAffected { isAttorney := true } = false
#guard groundsForDiscipline {} = false
#guard groundsForDiscipline { failedToComply := true } = false
#guard groundsForDiscipline { isAttorney := true } = false
#guard groundsForDiscipline { failedToComply := true, isAttorney := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-attorney failure does not invalidate proceedings (P01): failure to comply shall not invalidate proceedings nor affect jurisdiction
#guard (proceedingsAffected {failedToComply := true, isAttorney := false} == false)

-- attorney failure does not invalidate proceedings (P01 P02): P01 is unconditional; P02 only adds discipline
#guard (proceedingsAffected {failedToComply := true, isAttorney := true} == false)

-- no failure, proceedings unaffected (P01): nothing to affect proceedings
#guard (proceedingsAffected {failedToComply := false, isAttorney := false} == false)

-- no failure by attorney, proceedings unaffected (P01): nothing to affect proceedings
#guard (proceedingsAffected {failedToComply := false, isAttorney := true} == false)

-- attorney failed to comply: grounds for discipline (P02): failure by any attorney at law shall be grounds for professional discipline
#guard (groundsForDiscipline {failedToComply := true, isAttorney := true} == true)

-- non-attorney failed: no discipline grounds (P02): P02 discipline applies only to failure by an attorney at law
#guard (groundsForDiscipline {failedToComply := true, isAttorney := false} == false)

-- attorney complied: no discipline grounds (P02): grounds arise only from failure to comply
#guard (groundsForDiscipline {failedToComply := false, isAttorney := true} == false)

-- non-attorney complied: no discipline grounds (P02): no failure and no attorney
#guard (groundsForDiscipline {failedToComply := false, isAttorney := false} == false)

-- default case: nothing (P01 P02): no failure at all
#guard (proceedingsAffected {} == false && groundsForDiscipline {} == false)

-- attorney failure: discipline but proceedings valid (P01 P02): 'However' in P02 adds discipline without changing P01
#guard (groundsForDiscipline {failedToComply := true, isAttorney := true} == true && proceedingsAffected {failedToComply := true, isAttorney := true} == false)

-- non-attorney failure: neither consequence (P01 P02): P01 protects proceedings; P02 limited to attorneys
#guard (groundsForDiscipline {failedToComply := true} == false && proceedingsAffected {failedToComply := true} == false)

-- attorney flag alone yields discipline only with failure (P02): being an attorney is not itself a failure to comply
#guard (groundsForDiscipline {isAttorney := true} == false)

end CaliforniaLaw.CCP.S365
