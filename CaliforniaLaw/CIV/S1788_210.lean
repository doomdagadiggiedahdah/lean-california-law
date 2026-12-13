/-!
# Civil Code § 1788.210

Status: **passed**

## The law

Stats. 2021, Ch. 559, Sec. 1 (AB 424, 2021-22 session). In force from 2022-07-01.

**P01** The provisions of this title are severable.

**P02** If any provision of this title or its application is held invalid, that invalidity shall not affect other provisions or applications that can be given effect without the invalid provision or application.
-/

/-!
## Choices made where the text is open

- P02: when nothing has been held invalid, I return 1 (nothing is affected). The header does not say what is wanted in that case. Confirm.
- P02: "can be given effect without the invalid provision" is a court's judgment, taken as the header's yes/no fact.
- When no provision has been held invalid (provisionHeldInvalid false), whether the result should be 1 (nothing affects the other provision) or 0 (this section does not operate, so nothing is "preserved by this section").
-/

namespace CaliforniaLaw.CIV.S1788_210

/-- Facts for CIV 1788.210 (severability). -/
structure Case where
  /-- P02: a provision of this title, or its application, has been held invalid. -/
  provisionHeldInvalid : Bool := false
  /-- P02: the other provision or application in question is a different one from the invalid one. -/
  isOtherProvisionOrApplication : Bool := true
  /-- P02: the other provision or application can be given effect without the invalid provision or application. -/
  canBeGivenEffectWithoutInvalid : Bool := true
  deriving DecidableEq, Repr

/-- P01/P02: 1 if the other provision or application remains unaffected by the invalidity (still valid and operative); 0 if it is not preserved by this section. Does NOT cover whether the other provision is itself valid. -/
/- "The provisions of this title are severable. If any provision of this title or its application is held invalid, that invalidity shall not affect other provisions or applications that can be given effect without the invalid provision or application."
   If nothing has been held invalid there is no invalidity to affect anything, so the answer is 1. -/
def otherProvisionSurvives (c : Case) : Nat :=
  if !c.provisionHeldInvalid then 1
  else if c.isOtherProvisionOrApplication && c.canBeGivenEffectWithoutInvalid then 1
  else 0

#guard otherProvisionSurvives {} == 1
#guard otherProvisionSurvives { provisionHeldInvalid := true } == 1
#guard otherProvisionSurvives { provisionHeldInvalid := true, canBeGivenEffectWithoutInvalid := false } == 0
#guard otherProvisionSurvives { provisionHeldInvalid := true, isOtherProvisionOrApplication := false } == 0
#guard otherProvisionSurvives { provisionHeldInvalid := true, isOtherProvisionOrApplication := false, canBeGivenEffectWithoutInvalid := false } == 0
#guard otherProvisionSurvives { canBeGivenEffectWithoutInvalid := false } == 1
#guard otherProvisionSurvives { provisionHeldInvalid := true, isOtherProvisionOrApplication := true, canBeGivenEffectWithoutInvalid := true } == 1
#guard otherProvisionSurvives { isOtherProvisionOrApplication := false } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other provision can stand alone (P02): invalidity does not affect it
#guard (otherProvisionSurvives {provisionHeldInvalid := true, isOtherProvisionOrApplication := true, canBeGivenEffectWithoutInvalid := true} == 1)

-- other provision depends on invalid one (P02): only those that can be given effect without the invalid one are saved
#guard (otherProvisionSurvives {provisionHeldInvalid := true, isOtherProvisionOrApplication := true, canBeGivenEffectWithoutInvalid := false} == 0)

-- the invalid provision itself (P02): only other provisions are preserved
#guard (otherProvisionSurvives {provisionHeldInvalid := true, isOtherProvisionOrApplication := false, canBeGivenEffectWithoutInvalid := true} == 0)

-- invalid provision itself, cannot stand (P02): not another provision
#guard (otherProvisionSurvives {provisionHeldInvalid := true, isOtherProvisionOrApplication := false, canBeGivenEffectWithoutInvalid := false} == 0)

-- defaults with invalidity (P01 P02): defaults: other provision that can be given effect
#guard (otherProvisionSurvives {provisionHeldInvalid := true} == 1)

-- decide form, survives (P02): severable
#guard (decide (otherProvisionSurvives {provisionHeldInvalid := true, canBeGivenEffectWithoutInvalid := true} = 1))

-- decide form, dependent (P02): cannot be given effect without the invalid one
#guard (decide (otherProvisionSurvives {provisionHeldInvalid := true, canBeGivenEffectWithoutInvalid := false} = 0))

-- dependence flips result (P02): 1 vs 0
#guard (otherProvisionSurvives {provisionHeldInvalid := true, canBeGivenEffectWithoutInvalid := true} - otherProvisionSurvives {provisionHeldInvalid := true, canBeGivenEffectWithoutInvalid := false} == 1)

-- identity flips result (P02): 1 vs 0
#guard (otherProvisionSurvives {provisionHeldInvalid := true, isOtherProvisionOrApplication := true} - otherProvisionSurvives {provisionHeldInvalid := true, isOtherProvisionOrApplication := false} == 1)

-- sum of four invalidity cases (P02): only the first survives
#guard (otherProvisionSurvives {provisionHeldInvalid := true, isOtherProvisionOrApplication := true, canBeGivenEffectWithoutInvalid := true} + otherProvisionSurvives {provisionHeldInvalid := true, isOtherProvisionOrApplication := true, canBeGivenEffectWithoutInvalid := false} + otherProvisionSurvives {provisionHeldInvalid := true, isOtherProvisionOrApplication := false, canBeGivenEffectWithoutInvalid := true} + otherProvisionSurvives {provisionHeldInvalid := true, isOtherProvisionOrApplication := false, canBeGivenEffectWithoutInvalid := false} == 1)

-- neither condition, not equal to 1 (P02): not preserved
#guard (otherProvisionSurvives {provisionHeldInvalid := true, isOtherProvisionOrApplication := false, canBeGivenEffectWithoutInvalid := false} != 1)

-- separate application can stand (P02): applications that can be given effect are not affected
#guard (otherProvisionSurvives {provisionHeldInvalid := true, isOtherProvisionOrApplication := true, canBeGivenEffectWithoutInvalid := true} != 0)

end CaliforniaLaw.CIV.S1788_210
