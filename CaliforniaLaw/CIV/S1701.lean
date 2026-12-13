/-!
# Civil Code § 1701

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Where a contract is executed in duplicate, an alteration or destruction of one copy, while the other exists, is not within the provisions of the last section.
-/

/-!
## Choices made where the text is open

- "The last section" is not identified in this text, so what it provides cannot be modelled. A person must say which section it is.
- If the section says nothing when the contract is not in duplicate (or the other copy is gone), the result is false here; the text does not say those cases are inside the last section.
-/

/-!
## Points a checker marked as unclear or missing

- 'while the other exists' is a timing condition, the other copy existing at the time of the alteration or destruction. otherCopyExists does not say which moment it refers to, so the caller must supply the value as of the time of the act.
- the section only takes a case out of 'the last section', and that section's content is not in the files. The code rightly models only the exclusion and does not model the consequences.
-/

namespace CaliforniaLaw.CIV.S1701

/-- A contract and what happened to its copies (P01). -/
structure Case where
  /-- The contract was executed in duplicate (P01). -/
  executedInDuplicate : Bool := false
  /-- One copy was altered or destroyed (P01). -/
  oneCopyAlteredOrDestroyed : Bool := false
  /-- The other copy still exists (P01). -/
  otherCopyExists : Bool := false
  deriving DecidableEq, Repr

/-- True if the alteration or destruction is not within the provisions of the preceding section (P01). Does not say what those provisions are or what happens otherwise. -/
-- "Where a contract is executed in duplicate, an alteration or destruction of one copy, while the
-- other exists, is not within the provisions of the last section."
-- All three conditions must hold.
def outsideLastSection (c : Case) : Bool :=
  c.executedInDuplicate && c.oneCopyAlteredOrDestroyed && c.otherCopyExists

#guard outsideLastSection { executedInDuplicate := true, oneCopyAlteredOrDestroyed := true, otherCopyExists := true } = true
#guard outsideLastSection { executedInDuplicate := false, oneCopyAlteredOrDestroyed := true, otherCopyExists := true } = false
#guard outsideLastSection { executedInDuplicate := true, oneCopyAlteredOrDestroyed := false, otherCopyExists := true } = false
#guard outsideLastSection { executedInDuplicate := true, oneCopyAlteredOrDestroyed := true, otherCopyExists := false } = false
#guard outsideLastSection {} = false
#guard outsideLastSection { executedInDuplicate := true } = false
#guard outsideLastSection { oneCopyAlteredOrDestroyed := true, otherCopyExists := true } = false
#guard outsideLastSection { executedInDuplicate := true, otherCopyExists := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- duplicate, one altered, other exists (P01): exactly the situation P01 takes outside the last section
#guard (outsideLastSection {executedInDuplicate := true, oneCopyAlteredOrDestroyed := true, otherCopyExists := true} == true)

-- duplicate, one altered, other gone (P01): requires the other copy to exist
#guard (outsideLastSection {executedInDuplicate := true, oneCopyAlteredOrDestroyed := true, otherCopyExists := false} == false)

-- single copy altered (P01): not executed in duplicate
#guard (outsideLastSection {executedInDuplicate := false, oneCopyAlteredOrDestroyed := true, otherCopyExists := false} == false)

-- single copy flagged other exists (P01): rule applies only where executed in duplicate
#guard (outsideLastSection {executedInDuplicate := false, oneCopyAlteredOrDestroyed := true, otherCopyExists := true} == false)

-- nothing altered (P01): no alteration or destruction
#guard (outsideLastSection {executedInDuplicate := true, oneCopyAlteredOrDestroyed := false, otherCopyExists := true} == false)

-- all false (P01): none of the conditions
#guard (outsideLastSection {} == false)

-- duplicate only (P01): no alteration
#guard (outsideLastSection {executedInDuplicate := true} == false)

-- other exists only (P01): not duplicate, no alteration
#guard (outsideLastSection {otherCopyExists := true} == false)

-- altered only (P01): not duplicate
#guard (outsideLastSection {oneCopyAlteredOrDestroyed := true} == false)

-- all true via decide (P01): alteration of one copy while the other exists
#guard (decide (outsideLastSection {executedInDuplicate := true, oneCopyAlteredOrDestroyed := true, otherCopyExists := true} = true))

-- other copy gone via decide (P01): other copy does not exist
#guard (decide (outsideLastSection {executedInDuplicate := true, oneCopyAlteredOrDestroyed := true} = false))

-- all true not false (P01): within P01
#guard (outsideLastSection {executedInDuplicate := true, oneCopyAlteredOrDestroyed := true, otherCopyExists := true} != false)

end CaliforniaLaw.CIV.S1701
