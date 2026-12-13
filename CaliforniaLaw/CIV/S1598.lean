/-!
# Civil Code § 1598

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Where a contract has but a single object, and such object is unlawful, whether in whole or in part, or wholly impossible of performance, or so vaguely expressed as to be wholly unascertainable, the entire contract is void.
-/

/-!
## Choices made where the text is open

- Is "wholly" in "wholly impossible" and "wholly unascertainable" the only qualifier, i.e. does "in whole or in part" apply only to unlawfulness? I read it that way; the facts are given as flags by the header.
- Whether a single object that is unlawful only in part really voids the entire contract (rather than being severed) is for a court; I followed the text literally.
-/

/-!
## Points a checker marked as unclear or missing

- the code returns false (not void) for a contract with several objects, or a lawful single object. The section is silent on those cases; it does not say they are valid.
-/

namespace CaliforniaLaw.CIV.S1598

/-- A contract whose voidness is asked (CIV 1598). -/
structure Case where
  /-- P01: the contract has but a single object. -/
  hasSingleObject : Bool := true
  /-- P01: that object is unlawful, in whole or in part. -/
  objectUnlawfulInWholeOrPart : Bool := false
  /-- P01: that object is wholly impossible of performance. -/
  objectWhollyImpossible : Bool := false
  /-- P01: that object is so vaguely expressed as to be wholly unascertainable. -/
  objectWhollyUnascertainable : Bool := false
  deriving DecidableEq, Repr

/-- Whether the entire contract is void under P01. Does NOT cover contracts with more than one object (answer false), nor any other ground of voidness. -/
-- P01: "Where a contract has but a single object, and such object is unlawful, whether
--   in whole or in part, or wholly impossible of performance, or so vaguely expressed as
--   to be wholly unascertainable, the entire contract is void."
-- The three grounds are alternatives; the single-object condition applies to all.
-- Plainest reading: even partial unlawfulness of the single object voids the whole.
def entireContractVoid (c : Case) : Bool :=
  c.hasSingleObject
  && (c.objectUnlawfulInWholeOrPart || c.objectWhollyImpossible || c.objectWhollyUnascertainable)

-- Tests
#guard entireContractVoid {} == false
#guard entireContractVoid { objectUnlawfulInWholeOrPart := true } == true
#guard entireContractVoid { objectWhollyImpossible := true } == true
#guard entireContractVoid { objectWhollyUnascertainable := true } == true
#guard entireContractVoid { hasSingleObject := false, objectUnlawfulInWholeOrPart := true } == false
#guard entireContractVoid { hasSingleObject := false } == false
#guard entireContractVoid { objectUnlawfulInWholeOrPart := true, objectWhollyImpossible := true, objectWhollyUnascertainable := true } == true
#guard entireContractVoid { hasSingleObject := false, objectWhollyImpossible := true, objectWhollyUnascertainable := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lawful, possible, clear single object (P01): no ground applies
#guard (entireContractVoid {} == false)

-- single unlawful object (P01): unlawful in whole or part
#guard (entireContractVoid {objectUnlawfulInWholeOrPart := true} == true)

-- single impossible object (P01): wholly impossible
#guard (entireContractVoid {objectWhollyImpossible := true} == true)

-- single unascertainable object (P01): wholly unascertainable
#guard (entireContractVoid {objectWhollyUnascertainable := true} == true)

-- several objects, unlawful (P01): section covers single-object contracts only
#guard (entireContractVoid {hasSingleObject := false, objectUnlawfulInWholeOrPart := true} == false)

-- several objects, impossible (P01): single object required
#guard (entireContractVoid {hasSingleObject := false, objectWhollyImpossible := true} == false)

-- several objects, unascertainable (P01): single object required
#guard (entireContractVoid {hasSingleObject := false, objectWhollyUnascertainable := true} == false)

-- several objects, nothing wrong (P01): no ground
#guard (entireContractVoid {hasSingleObject := false} == false)

-- unlawful and impossible (P01): any ground suffices
#guard (entireContractVoid {objectUnlawfulInWholeOrPart := true, objectWhollyImpossible := true} == true)

-- impossible and unascertainable (P01): any ground suffices
#guard (entireContractVoid {objectWhollyImpossible := true, objectWhollyUnascertainable := true} == true)

-- unlawful and unascertainable (P01): any ground suffices
#guard (entireContractVoid {objectUnlawfulInWholeOrPart := true, objectWhollyUnascertainable := true} == true)

-- all three grounds (P01): any ground suffices
#guard (entireContractVoid {objectUnlawfulInWholeOrPart := true, objectWhollyImpossible := true, objectWhollyUnascertainable := true} == true)

end CaliforniaLaw.CIV.S1598
