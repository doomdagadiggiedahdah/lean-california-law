/-!
# Code of Civil Procedure § 488.335

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** Unless another method of attachment is provided by this article, to attach tangible personal property in the possession or under the control of the defendant, the levying officer shall take the property into custody.
-/

namespace CaliforniaLaw.CCP.S488_335

/-- Facts for CCP 488.335. -/
structure Case where
  /-- P01: the property is tangible personal property. -/
  isTangiblePersonalProperty : Bool := false
  /-- P01: the property is in the defendant's possession or under the defendant's control. -/
  inDefendantPossessionOrControl : Bool := false
  /-- P01: another method of attachment for this property is provided by this article. -/
  otherMethodProvided : Bool := false
  deriving DecidableEq, Repr

/-- P01: 1 if the levying officer must attach the property by taking it into custody; 0 otherwise. Does NOT cover what the other methods are. -/
/- "Unless another method of attachment is provided by this article, to attach tangible personal property in the
   possession or under the control of the defendant, the levying officer shall take the property into custody." -/
def mustTakeIntoCustody (c : Case) : Nat :=
  if c.isTangiblePersonalProperty && c.inDefendantPossessionOrControl && !c.otherMethodProvided then 1 else 0

#guard mustTakeIntoCustody { isTangiblePersonalProperty := true, inDefendantPossessionOrControl := true } == 1
#guard mustTakeIntoCustody { isTangiblePersonalProperty := true, inDefendantPossessionOrControl := true, otherMethodProvided := true } == 0
#guard mustTakeIntoCustody { inDefendantPossessionOrControl := true } == 0
#guard mustTakeIntoCustody { isTangiblePersonalProperty := true } == 0
#guard mustTakeIntoCustody {} == 0
#guard mustTakeIntoCustody { isTangiblePersonalProperty := true, otherMethodProvided := true } == 0
#guard mustTakeIntoCustody { isTangiblePersonalProperty := true, inDefendantPossessionOrControl := true, otherMethodProvided := false } == 1
#guard mustTakeIntoCustody { isTangiblePersonalProperty := false, inDefendantPossessionOrControl := true, otherMethodProvided := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- tangible, in possession, no other method (P01): default rule: take into custody
#guard (mustTakeIntoCustody {isTangiblePersonalProperty := true, inDefendantPossessionOrControl := true, otherMethodProvided := false} == 1)

-- other method provided (P01): unless another method is provided
#guard (mustTakeIntoCustody {isTangiblePersonalProperty := true, inDefendantPossessionOrControl := true, otherMethodProvided := true} == 0)

-- not in defendant's possession (P01): rule covers only property in possession or control of defendant
#guard (mustTakeIntoCustody {isTangiblePersonalProperty := true, inDefendantPossessionOrControl := false, otherMethodProvided := false} == 0)

-- not tangible (P01): rule covers tangible personal property
#guard (mustTakeIntoCustody {isTangiblePersonalProperty := false, inDefendantPossessionOrControl := true, otherMethodProvided := false} == 0)

-- not tangible, not possessed (P01): outside the rule
#guard (mustTakeIntoCustody {isTangiblePersonalProperty := false, inDefendantPossessionOrControl := false, otherMethodProvided := false} == 0)

-- not possessed, other method (P01): outside the rule
#guard (mustTakeIntoCustody {isTangiblePersonalProperty := true, inDefendantPossessionOrControl := false, otherMethodProvided := true} == 0)

-- not tangible, other method (P01): outside the rule
#guard (mustTakeIntoCustody {isTangiblePersonalProperty := false, inDefendantPossessionOrControl := true, otherMethodProvided := true} == 0)

-- nothing true but other method (P01): outside the rule
#guard (mustTakeIntoCustody {isTangiblePersonalProperty := false, inDefendantPossessionOrControl := false, otherMethodProvided := true} == 0)

-- defaults (P01): not tangible personal property
#guard (mustTakeIntoCustody {} == 0)

-- other method flips result (P01): 1 vs 0
#guard (mustTakeIntoCustody {isTangiblePersonalProperty := true, inDefendantPossessionOrControl := true} - mustTakeIntoCustody {isTangiblePersonalProperty := true, inDefendantPossessionOrControl := true, otherMethodProvided := true} == 1)

-- decide form (P01): custody required
#guard (decide (mustTakeIntoCustody {isTangiblePersonalProperty := true, inDefendantPossessionOrControl := true} = 1))

-- possession flips result (P01): 1 + 0
#guard (mustTakeIntoCustody {isTangiblePersonalProperty := true, inDefendantPossessionOrControl := true} + mustTakeIntoCustody {isTangiblePersonalProperty := true} == 1)

end CaliforniaLaw.CCP.S488_335
