/-!
# Labor Code § 972

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** In addition to such criminal penalty, any person, or agent or officer thereof who violates any provision of Section 970 is liable to the party aggrieved, in a civil action, for double damages resulting from such misrepresentations.

**P02** Such civil action may be brought by an aggrieved person or his assigns or successors in interest, without first establishing any criminal liability.
-/

/-!
## Points a checker marked as unclear or missing

- criminalLiabilityEstablished is ignored, matching P02 ('without first establishing any criminal liability').
- whether the defendant is a person or an agent/officer of one is folded into violatedSection970; both are liable under P01, so it does not change the answer.
-/

namespace CaliforniaLaw.LAB.S972

/-- One claim for civil damages under LAB 972. -/
structure Case where
  /-- P01: the defendant (a person, or agent or officer of one) violated a provision of Section 970. -/
  violatedSection970 : Bool := false
  /-- P01: the claimant is the aggrieved party. -/
  claimantAggrieved : Bool := false
  /-- P02: the claimant is the aggrieved person's assign or successor in interest. -/
  claimantIsAssignOrSuccessor : Bool := false
  /-- P01: the damages resulting from the misrepresentations, in cents. -/
  damagesCents : Nat := 0
  /-- P02: whether criminal liability has been established; not required. -/
  criminalLiabilityEstablished : Bool := false
  deriving DecidableEq, Repr

/-- Civil damages in cents recoverable (P01-P02): double the damages if the claimant is the aggrieved person or an assign or successor and Section 970 was violated, else 0. Does not cover any criminal penalty. -/
-- P01: "any person, or agent or officer thereof who violates any provision of Section
-- 970 is liable to the party aggrieved, in a civil action, for double damages resulting
-- from such misrepresentations."
-- P02: "Such civil action may be brought by an aggrieved person or his assigns or
-- successors in interest, without first establishing any criminal liability."
-- Criminal liability is therefore ignored.
def civilDamagesCents (c : Case) : Nat :=
  if c.violatedSection970 && (c.claimantAggrieved || c.claimantIsAssignOrSuccessor) then
    2 * c.damagesCents
  else 0

#guard civilDamagesCents ({ violatedSection970 := true, claimantAggrieved := true, damagesCents := 10000 } : Case) == 20000
#guard civilDamagesCents ({ violatedSection970 := true, claimantIsAssignOrSuccessor := true, damagesCents := 10000 } : Case) == 20000
#guard civilDamagesCents ({ violatedSection970 := true, damagesCents := 10000 } : Case) == 0
#guard civilDamagesCents ({ claimantAggrieved := true, damagesCents := 10000 } : Case) == 0
#guard civilDamagesCents ({ violatedSection970 := true, claimantAggrieved := true, damagesCents := 0 } : Case) == 0
#guard civilDamagesCents ({ violatedSection970 := true, claimantAggrieved := true, damagesCents := 1 } : Case) == 2
#guard civilDamagesCents ({ violatedSection970 := true, claimantAggrieved := true, damagesCents := 5, criminalLiabilityEstablished := true } : Case) == 10
#guard civilDamagesCents ({ violatedSection970 := true, claimantAggrieved := true, damagesCents := 5, criminalLiabilityEstablished := false } : Case) == 10

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- aggrieved, $100 (P01): double damages
#guard (civilDamagesCents {violatedSection970 := true, claimantAggrieved := true, damagesCents := 10000} == 20000)

-- aggrieved, zero damages (P01): double of zero
#guard (civilDamagesCents {violatedSection970 := true, claimantAggrieved := true, damagesCents := 0} == 0)

-- aggrieved, 1 cent (P01): double
#guard (civilDamagesCents {violatedSection970 := true, claimantAggrieved := true, damagesCents := 1} == 2)

-- no violation (P01): must violate 970
#guard (civilDamagesCents {violatedSection970 := false, claimantAggrieved := true, damagesCents := 10000} == 0)

-- claimant neither aggrieved nor assign (P01 P02): liable to party aggrieved
#guard (civilDamagesCents {violatedSection970 := true, damagesCents := 10000} == 0)

-- assign or successor (P02): assigns may bring action
#guard (civilDamagesCents {violatedSection970 := true, claimantIsAssignOrSuccessor := true, damagesCents := 10000} == 20000)

-- criminal liability established (P01 P02): in addition to criminal penalty
#guard (civilDamagesCents {violatedSection970 := true, claimantAggrieved := true, damagesCents := 5000, criminalLiabilityEstablished := true} == 10000)

-- no criminal liability established (P02): without first establishing criminal liability
#guard (civilDamagesCents {violatedSection970 := true, claimantAggrieved := true, damagesCents := 5000, criminalLiabilityEstablished := false} == 10000)

-- aggrieved and assign (P01 P02): double
#guard (civilDamagesCents {violatedSection970 := true, claimantAggrieved := true, claimantIsAssignOrSuccessor := true, damagesCents := 7000} == 14000)

-- assign, no violation (P02): no violation
#guard (civilDamagesCents {violatedSection970 := false, claimantIsAssignOrSuccessor := true, damagesCents := 7000} == 0)

-- odd amount (P01): 2 x 123457
#guard (civilDamagesCents {violatedSection970 := true, claimantAggrieved := true, damagesCents := 123457} == 246914)

-- default (P01): nothing
#guard (civilDamagesCents {} == 0)

-- not single damages (P01): double, not single
#guard (civilDamagesCents {violatedSection970 := true, claimantAggrieved := true, damagesCents := 10000} != 10000)

end CaliforniaLaw.LAB.S972
