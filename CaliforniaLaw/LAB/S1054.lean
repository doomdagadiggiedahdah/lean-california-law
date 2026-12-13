/-!
# Labor Code § 1054

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** In addition to and apart from the criminal penalty provided any person or agent or officer thereof, who violates any provision of sections 1050 to 1052, inclusive, is liable to the party aggrieved, in a civil action, for treble damages.

**P02** Such civil action may be brought by such aggrieved person or his assigns, or successors in interest, without first establishing any criminal liability under this article.
-/

/-!
## Choices made where the text is open

- P01: "any person or agent or officer thereof" is liable; the header gives one yes/no for the defendant's violation, so I did not model who is liable (person vs agent vs officer) separately.
-/

/-!
## Points a checker marked as unclear or missing

- The violation is a single Bool, so the model cannot tell whether the violated provision is inside 1050-1052 or that the defendant is a person, agent or officer; the caller has to decide that.
-/

namespace CaliforniaLaw.LAB.S1054

/-- Facts about one civil action for a violation of sections 1050 to 1052. -/
structure Case where
  /-- The defendant (a person, or agent or officer of one) violated a provision of sections 1050 to 1052 inclusive (decided under those sections; one yes/no) (P01). -/
  violated1050To1052 : Bool := false
  /-- The plaintiff is the aggrieved party, or that party's assign or successor in interest (P01, P02). -/
  plaintiffIsAggrievedOrAssignOrSuccessor : Bool := false
  /-- The aggrieved party's actual damages, in cents (P01). -/
  actualDamagesCents : Nat := 0
  /-- Criminal liability has been established (P02; not required for the civil action). -/
  criminalLiabilityEstablished : Bool := false
  deriving DecidableEq, Repr

/-- Damages, in cents, the defendant is liable for in the civil action: three times actual damages if liable, otherwise 0 (P01, P02). Does NOT cover criminal penalties, fees, or costs. -/
-- "...who violates any provision of sections 1050 to 1052, inclusive, is liable to the party
-- aggrieved, in a civil action, for treble damages. Such civil action may be brought by such
-- aggrieved person or his assigns, or successors in interest, without first establishing any
-- criminal liability under this article."
-- Criminal liability is deliberately ignored.
def civilDamagesCents (c : Case) : Nat :=
  if c.violated1050To1052 && c.plaintiffIsAggrievedOrAssignOrSuccessor then
    3 * c.actualDamagesCents
  else 0

#guard civilDamagesCents { violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 100 } == 300
#guard civilDamagesCents { violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 0 } == 0
#guard civilDamagesCents { violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 1 } == 3
#guard civilDamagesCents { violated1050To1052 := false, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 100 } == 0
#guard civilDamagesCents { violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := false, actualDamagesCents := 100 } == 0
#guard civilDamagesCents { violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 100, criminalLiabilityEstablished := true } == 300
#guard civilDamagesCents { violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 100, criminalLiabilityEstablished := false } == 300
#guard civilDamagesCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation, aggrieved plaintiff, $10 actual (P01): treble damages: 3 x 1000
#guard (civilDamagesCents {violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 1000} == 3000)

-- criminal liability established too (P01 P02): civil liability is in addition to and apart from criminal penalty
#guard (civilDamagesCents {violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 1000, criminalLiabilityEstablished := true} == 3000)

-- no criminal liability needed (P02): action brought without first establishing criminal liability; 3 x 5000
#guard (civilDamagesCents {violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 5000, criminalLiabilityEstablished := false} == 15000)

-- no violation (P01): liability only for violating 1050-1052
#guard (civilDamagesCents {violated1050To1052 := false, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 5000} == 0)

-- plaintiff not aggrieved or assign/successor (P01 P02): liable to the party aggrieved; action brought by aggrieved person, assigns or successors
#guard (civilDamagesCents {violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := false, actualDamagesCents := 5000} == 0)

-- neither (P01): no violation, no proper plaintiff
#guard (civilDamagesCents {actualDamagesCents := 5000} == 0)

-- zero actual damages (P01): 3 x 0
#guard (civilDamagesCents {violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 0} == 0)

-- one cent (P01): 3 x 1
#guard (civilDamagesCents {violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 1} == 3)

-- odd amount (P01): 3 x 12345 = 37035
#guard (civilDamagesCents {violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 12345} == 37035)

-- large amount (P01): 3 x 1000000
#guard (civilDamagesCents {violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 1000000} == 3000000)

-- 333 cents (P01): 3 x 333 = 999
#guard (civilDamagesCents {violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 333} == 999)

-- improper plaintiff, criminal established (P01 P02): criminal liability does not give a non-aggrieved plaintiff a civil claim
#guard (civilDamagesCents {violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := false, actualDamagesCents := 1000, criminalLiabilityEstablished := true} == 0)

-- not double damages (P01): treble, 3 x 100
#guard (decide (civilDamagesCents {violated1050To1052 := true, plaintiffIsAggrievedOrAssignOrSuccessor := true, actualDamagesCents := 100} = 300))

end CaliforniaLaw.LAB.S1054
