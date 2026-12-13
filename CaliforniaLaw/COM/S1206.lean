/-!
# Commercial Code § 1206

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 25 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** Whenever this code creates a “presumption” with respect to a fact, or provides that a fact is “presumed,” the trier of fact must find the existence of the fact unless and until evidence is introduced that supports a finding of its nonexistence.
-/

/-!
## Points a checker marked as unclear or missing

- evidence that is introduced but does NOT support a finding of nonexistence cannot be told apart from no evidence at all. Here that gives the right answer, because the field asks only about supporting evidence.
-/

namespace CaliforniaLaw.COM.S1206

/-- Facts about one presumed fact in a proceeding under the Commercial Code (COM 1206). -/
structure Case where
  /-- The Commercial Code creates a "presumption" with respect to the fact, or provides that the fact is "presumed" (P01). -/
  codeCreatesPresumption : Bool := false
  /-- Evidence has been introduced that supports a finding that the fact does not exist (P01). -/
  evidenceSupportsNonexistence : Bool := false
  deriving DecidableEq, Repr

/-- What the trier of fact is required to do about the presumed fact. -/
inductive Finding where
  /-- The trier of fact must find the fact exists (P01). -/
  | mustFindExists
  /-- This section does not require a finding that the fact exists. -/
  | notRequired
  deriving DecidableEq, Repr

/-- Whether the trier of fact must find the presumed fact to exist (P01). Does NOT cover how the evidence is weighed once introduced, or whether the fact in the end exists. -/
/- P01: "Whenever this code creates a 'presumption' with respect to a fact, or provides that a fact is 'presumed,'
   the trier of fact must find the existence of the fact unless and until evidence is introduced that supports a
   finding of its nonexistence." -/
def requiredFinding (c : Case) : Finding :=
  if c.codeCreatesPresumption && !c.evidenceSupportsNonexistence then
    Finding.mustFindExists
  else
    Finding.notRequired

#guard requiredFinding {} == Finding.notRequired
#guard requiredFinding { codeCreatesPresumption := true } == Finding.mustFindExists
#guard requiredFinding { codeCreatesPresumption := true, evidenceSupportsNonexistence := true } == Finding.notRequired
#guard requiredFinding { evidenceSupportsNonexistence := true } == Finding.notRequired
#guard requiredFinding { codeCreatesPresumption := false, evidenceSupportsNonexistence := false } == Finding.notRequired
#guard requiredFinding { codeCreatesPresumption := true, evidenceSupportsNonexistence := false } != Finding.notRequired
#guard requiredFinding { codeCreatesPresumption := true, evidenceSupportsNonexistence := true } != Finding.mustFindExists
#guard requiredFinding { codeCreatesPresumption := false, evidenceSupportsNonexistence := true } != Finding.mustFindExists

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- presumption, no contrary evidence (P01): must find the fact unless evidence introduced
#guard (requiredFinding { codeCreatesPresumption := true } == Finding.mustFindExists)

-- presumption, no contrary evidence (decide) (P01): must find the fact
#guard (decide (requiredFinding { codeCreatesPresumption := true, evidenceSupportsNonexistence := false } = Finding.mustFindExists))

-- presumption, not notRequired (P01): finding required
#guard (requiredFinding { codeCreatesPresumption := true } != Finding.notRequired)

-- presumption with contrary evidence (P01): until evidence supporting nonexistence is introduced
#guard (requiredFinding { codeCreatesPresumption := true, evidenceSupportsNonexistence := true } == Finding.notRequired)

-- presumption with contrary evidence (decide) (P01): requirement ends
#guard (decide (requiredFinding { codeCreatesPresumption := true, evidenceSupportsNonexistence := true } = Finding.notRequired))

-- presumption with contrary evidence, not mustFind (P01): requirement ends
#guard (requiredFinding { codeCreatesPresumption := true, evidenceSupportsNonexistence := true } != Finding.mustFindExists)

-- no presumption, no evidence (P01): section only applies to presumptions
#guard (requiredFinding {} == Finding.notRequired)

-- no presumption, no evidence (decide) (P01): no presumption
#guard (decide (requiredFinding { codeCreatesPresumption := false, evidenceSupportsNonexistence := false } = Finding.notRequired))

-- no presumption, not mustFind (P01): no presumption
#guard (requiredFinding {} != Finding.mustFindExists)

-- no presumption, contrary evidence (P01): no presumption
#guard (requiredFinding { evidenceSupportsNonexistence := true } == Finding.notRequired)

-- no presumption, contrary evidence (decide) (P01): no presumption
#guard (decide (requiredFinding { codeCreatesPresumption := false, evidenceSupportsNonexistence := true } = Finding.notRequired))

-- no presumption, contrary evidence, not mustFind (P01): no presumption
#guard (requiredFinding { evidenceSupportsNonexistence := true } != Finding.mustFindExists)

end CaliforniaLaw.COM.S1206
