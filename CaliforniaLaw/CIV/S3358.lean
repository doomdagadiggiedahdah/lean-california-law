/-!
# Civil Code § 3358

Status: **passed**

## The law

Stats. 1977, Ch. 198. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** Except as expressly provided by statute, no person can recover a greater amount in damages for the breach of an obligation, than he could have gained by the full performance thereof on both sides.
-/

/-!
## Choices made where the text is open

- "Greater amount ... than he could have gained by the full performance" is read as a cap equal to the gain from full performance (no recovery above it); the section is silent on whether reliance or other damages count toward the cap.
- "Except as expressly provided by statute" is read as lifting the cap entirely (none) when a statute expressly allows more, not as raising it to a stated figure.
-/

/-!
## Points a checker marked as unclear or missing

- the flag is named statuteExpresslyAllowsGreater, while the text says 'except as expressly provided by statute'. Treating any express statutory provision as lifting the cap entirely is a fair reading.
-/

namespace CaliforniaLaw.CIV.S3358

/-- Facts about a damages claim for breach of an obligation (CIV 3358). -/
structure Case where
  /-- P01: the claim is for damages for breach of an obligation. -/
  claimIsForBreachOfObligation : Bool := true
  /-- P01: the amount in cents the claimant could have gained by full performance of the obligation on both sides. -/
  gainFromFullPerformanceCents : Nat := 0
  /-- P01: a statute expressly provides for recovery of a greater amount in this case. -/
  statuteExpresslyAllowsGreater : Bool := false
  deriving DecidableEq, Repr

/-- The most, in cents, the claimant can recover in damages under this section: `some gainFromFullPerformanceCents`; `none` if the section sets no limit (the claim is not for breach of an obligation, or a statute expressly provides otherwise). Does NOT say what the claimant actually proves. -/
/- "Except as expressly provided by statute, no person can recover a greater amount in damages
for the breach of an obligation, than he could have gained by the full performance thereof on
both sides." -/
def maxDamagesCents (c : Case) : Option Nat :=
  if !c.claimIsForBreachOfObligation || c.statuteExpresslyAllowsGreater then none
  else some c.gainFromFullPerformanceCents

#guard maxDamagesCents {} == some 0
#guard maxDamagesCents { gainFromFullPerformanceCents := 100 } == some 100
#guard maxDamagesCents { gainFromFullPerformanceCents := 1 } == some 1
#guard maxDamagesCents { gainFromFullPerformanceCents := 100, statuteExpresslyAllowsGreater := true } == none
#guard maxDamagesCents { gainFromFullPerformanceCents := 100, claimIsForBreachOfObligation := false } == none
#guard maxDamagesCents { claimIsForBreachOfObligation := false, statuteExpresslyAllowsGreater := true } == none
#guard maxDamagesCents { gainFromFullPerformanceCents := 99999999 } == some 99999999
#guard maxDamagesCents { gainFromFullPerformanceCents := 100 } != some 101

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cap equals full-performance gain (P01): cannot recover more than full performance would give
#guard (maxDamagesCents {gainFromFullPerformanceCents := 100000} == some 100000)

-- zero gain (P01): cap is 0
#guard (maxDamagesCents {gainFromFullPerformanceCents := 0} == some 0)

-- one cent gain (P01): cap is 1
#guard (maxDamagesCents {gainFromFullPerformanceCents := 1} == some 1)

-- large gain (P01): cap equals gain
#guard (maxDamagesCents {gainFromFullPerformanceCents := 123456789} == some 123456789)

-- statute allows greater (P01): except as expressly provided by statute
#guard (maxDamagesCents {gainFromFullPerformanceCents := 100000, statuteExpresslyAllowsGreater := true} == (none : Option Nat))

-- not breach of obligation (P01): section only limits breach of obligation damages
#guard (maxDamagesCents {claimIsForBreachOfObligation := false, gainFromFullPerformanceCents := 100000} == (none : Option Nat))

-- not breach and statute (P01): no limit
#guard (maxDamagesCents {claimIsForBreachOfObligation := false, gainFromFullPerformanceCents := 5, statuteExpresslyAllowsGreater := true} == (none : Option Nat))

-- statute, zero gain (P01): statute exception
#guard (maxDamagesCents {statuteExpresslyAllowsGreater := true} == (none : Option Nat))

-- not breach, zero gain (P01): outside section
#guard (maxDamagesCents {claimIsForBreachOfObligation := false} == (none : Option Nat))

-- cap is not one more (P01): cap is exactly the gain
#guard (!(maxDamagesCents {gainFromFullPerformanceCents := 100000} == some 100001))

-- decide form (P01): cap equals gain
#guard (decide (maxDamagesCents {claimIsForBreachOfObligation := true, gainFromFullPerformanceCents := 2500, statuteExpresslyAllowsGreater := false} = some 2500))

-- explicit breach true (P01): cap equals gain
#guard (maxDamagesCents {claimIsForBreachOfObligation := true, gainFromFullPerformanceCents := 99} == some 99)

end CaliforniaLaw.CIV.S3358
