/-!
# Civil Code § 1711

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** One who practices a deceit with intent to defraud the public, or a particular class of persons, is deemed to have intended to defraud every individual in that class, who is actually misled by the deceit.
-/

namespace CaliforniaLaw.CIV.S1711

/-- Facts about one individual and one deceit (P01). -/
structure Case where
  /-- The defendant practiced a deceit (P01). -/
  practicedDeceit : Bool := false
  /-- The deceit was practiced with intent to defraud the public or a particular class of persons (P01). -/
  intentToDefraudPublicOrClass : Bool := false
  /-- The individual is a member of the public or of the class targeted (P01). -/
  individualInTargetGroup : Bool := false
  /-- The individual was actually misled by the deceit (P01). -/
  individualActuallyMisled : Bool := false
  deriving DecidableEq, Repr

/-- True if the defendant is deemed to have intended to defraud this individual (P01).
Does NOT cover whether the individual has a claim, damages, or any other element of liability. -/
/- "One who practices a deceit with intent to defraud the public, or a particular class of
   persons, is deemed to have intended to defraud every individual in that class, who is
   actually misled by the deceit." All four facts are required. -/
def deemedIntendedToDefraud (c : Case) : Bool :=
  c.practicedDeceit && c.intentToDefraudPublicOrClass && c.individualInTargetGroup &&
    c.individualActuallyMisled

#guard deemedIntendedToDefraud ({} : Case) == false
#guard deemedIntendedToDefraud ({ practicedDeceit := true, intentToDefraudPublicOrClass := true, individualInTargetGroup := true, individualActuallyMisled := true } : Case) == true
#guard deemedIntendedToDefraud ({ intentToDefraudPublicOrClass := true, individualInTargetGroup := true, individualActuallyMisled := true } : Case) == false
#guard deemedIntendedToDefraud ({ practicedDeceit := true, individualInTargetGroup := true, individualActuallyMisled := true } : Case) == false
#guard deemedIntendedToDefraud ({ practicedDeceit := true, intentToDefraudPublicOrClass := true, individualActuallyMisled := true } : Case) == false
#guard deemedIntendedToDefraud ({ practicedDeceit := true, intentToDefraudPublicOrClass := true, individualInTargetGroup := true } : Case) == false
#guard deemedIntendedToDefraud ({ practicedDeceit := true } : Case) == false
#guard deemedIntendedToDefraud ({ individualActuallyMisled := true, individualInTargetGroup := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements met (P01): deceit with intent to defraud the class; individual in class and actually misled
#guard (deemedIntendedToDefraud {practicedDeceit := true, intentToDefraudPublicOrClass := true, individualInTargetGroup := true, individualActuallyMisled := true} == true)

-- no deceit practiced (P01): rule applies only to one who practices a deceit
#guard (deemedIntendedToDefraud {practicedDeceit := false, intentToDefraudPublicOrClass := true, individualInTargetGroup := true, individualActuallyMisled := true} == false)

-- no intent to defraud public or class (P01): deeming requires intent to defraud the public or a class
#guard (deemedIntendedToDefraud {practicedDeceit := true, intentToDefraudPublicOrClass := false, individualInTargetGroup := true, individualActuallyMisled := true} == false)

-- individual outside class (P01): only individuals in that class are covered
#guard (deemedIntendedToDefraud {practicedDeceit := true, intentToDefraudPublicOrClass := true, individualInTargetGroup := false, individualActuallyMisled := true} == false)

-- individual not actually misled (P01): only those actually misled by the deceit
#guard (deemedIntendedToDefraud {practicedDeceit := true, intentToDefraudPublicOrClass := true, individualInTargetGroup := true, individualActuallyMisled := false} == false)

-- nothing true (P01): no element present
#guard (deemedIntendedToDefraud {} == false)

-- only misled (P01): no deceit, intent, or class membership
#guard (deemedIntendedToDefraud {individualActuallyMisled := true} == false)

-- deceit and intent only (P01): individual neither in class nor misled
#guard (deemedIntendedToDefraud {practicedDeceit := true, intentToDefraudPublicOrClass := true} == false)

-- in class and misled but no deceit or intent (P01): no deceit with intent
#guard (deemedIntendedToDefraud {individualInTargetGroup := true, individualActuallyMisled := true} == false)

-- deceit and misled only (P01): missing intent and class membership
#guard (deemedIntendedToDefraud {practicedDeceit := true, individualActuallyMisled := true} == false)

-- intent and in class only (P01): no deceit and not misled
#guard (deemedIntendedToDefraud {intentToDefraudPublicOrClass := true, individualInTargetGroup := true} == false)

-- deceit, in class, misled, no intent (P01): intent to defraud public or class missing
#guard (deemedIntendedToDefraud {practicedDeceit := true, individualInTargetGroup := true, individualActuallyMisled := true} == false)

end CaliforniaLaw.CIV.S1711
