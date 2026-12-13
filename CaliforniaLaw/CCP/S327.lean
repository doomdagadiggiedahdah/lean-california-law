/-!
# Code of Civil Procedure § 327

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The right of a person to the possession of real property is not impaired or affected by a descent cast in consequence of the death of a person in possession of such property.
-/

namespace CaliforniaLaw.CCP.S327

/-- Facts about a possessor of real property (CCP 327, P01). -/
structure Case where
  /-- A person in possession of the real property died (P01). -/
  possessorDied : Bool := false
  /-- A descent was cast (title passed by inheritance) because of that death (P01). -/
  descentCast : Bool := false
  deriving DecidableEq, Repr

/-- Is a person's right to possession of the real property impaired or affected by the descent cast? true = yes. Does NOT cover other causes of impairment. -/
-- "The right of a person to the possession of real property is not impaired or affected by a descent
-- cast in consequence of the death of a person in possession of such property."
-- Reading: whatever the facts, a descent cast does not impair the right, so the answer is always false.
def possessionRightImpaired (c : Case) : Bool :=
  c.possessorDied && false

#guard possessionRightImpaired {} = false
#guard possessionRightImpaired { possessorDied := true } = false
#guard possessionRightImpaired { descentCast := true } = false
#guard possessionRightImpaired { possessorDied := true, descentCast := true } = false
#guard (!possessionRightImpaired { possessorDied := true, descentCast := true }) = true
#guard possessionRightImpaired { possessorDied := false, descentCast := true } = false
#guard possessionRightImpaired { possessorDied := true, descentCast := false } = false
#guard possessionRightImpaired { possessorDied := false, descentCast := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- possessor died, descent cast (P01): a descent cast doesn't impair or affect the right of possession
#guard (possessionRightImpaired {possessorDied := true, descentCast := true} == false)

-- possessor died, no descent cast (P01): no descent cast, so nothing in this section impairs the right
#guard (possessionRightImpaired {possessorDied := true, descentCast := false} == false)

-- descent cast, no death flagged (P01): this section never impairs the right; the header excludes other causes
#guard (possessionRightImpaired {possessorDied := false, descentCast := true} == false)

-- default (P01): nothing happened
#guard (possessionRightImpaired {} == false)

-- possessor died, descent cast (decide) (P01): the core rule: a descent cast doesn't impair possession
#guard (decide (possessionRightImpaired {possessorDied := true, descentCast := true} = false))

-- nothing happened (decide) (P01): no event, no impairment
#guard (decide (possessionRightImpaired {possessorDied := false, descentCast := false} = false))

-- death only (decide) (P01): the death alone doesn't impair the right under this section
#guard (decide (possessionRightImpaired {possessorDied := true} = false))

-- descent only (decide) (P01): a descent cast doesn't impair the right
#guard (decide (possessionRightImpaired {descentCast := true} = false))

-- not impaired, negated form (P01): the right is not impaired or affected
#guard (!(possessionRightImpaired {possessorDied := true, descentCast := true}))

-- death only, negated form (P01): no impairment
#guard (!(possessionRightImpaired {possessorDied := true, descentCast := false}))

-- descent only, negated form (P01): no impairment
#guard (!(possessionRightImpaired {possessorDied := false, descentCast := true}))

-- nothing, negated form (P01): no impairment
#guard (!(possessionRightImpaired {possessorDied := false, descentCast := false}))

end CaliforniaLaw.CCP.S327
