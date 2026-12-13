/-!
# Business and Professions Code § 16701

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** Section 24 of this code shall not determine the separability of the provisions of this chapter, one from another.

**P02** Such separability shall be determined by whether the provisions of Chapter 530 of the Statutes of 1907 and the provisions of Chapter 362 of the Statutes of 1909 are separable among themselves and as to each other.

**P03** If the words “or reduce” (following the word “increase”) were not effectively deleted from Subdivision 2 of Section 1 of Chapter 530 of the Statutes of 1907 by Section 1 of Chapter 362 of the Statutes of 1909, a combination of capital, skill or acts by two or more persons for the purpose of reducing the price of merchandise or of any commodity is a trust.
-/

/-!
## Choices made where the text is open

- Whether "or reduce" was effectively deleted by the 1909 chapter is a legal question the section does not answer. It is taken as an input fact.
- When the words were effectively deleted, the section does not say whether a price-reducing combination is a trust. The function returns notDetermined. A person should confirm that this is the intended meaning.
- "capital, skill or acts": I treat the combination as needing at least one of these, held as a single fact.
- P01-P02 (separability) are not modelled because the header excludes them.
-/

/-!
## Points a checker marked as unclear or missing

- The separability rule (P01-P02) is not modelled.
-/

namespace CaliforniaLaw.BPC.S16701

/-- Result of the trust question. -/
inductive TrustResult where
  /-- The section says it is a trust. -/
  | isTrust
  /-- The section does not decide it. -/
  | notDetermined
  deriving DecidableEq, Repr

/-- Facts about a combination (BPC 16701). -/
structure Case where
  /-- P03: the words "or reduce" were effectively deleted from Subdivision 2 of Section 1 of Chapter 530 of 1907 by Chapter 362 of 1909. -/
  orReduceEffectivelyDeleted : Bool := false
  /-- P03: the combination is of capital, skill or acts. -/
  combinationOfCapitalSkillOrActs : Bool := false
  /-- P03: the combination is by two or more persons. -/
  twoOrMorePersons : Bool := false
  /-- P03: the purpose is reducing the price of merchandise or of any commodity. -/
  purposeReducePrice : Bool := false
  deriving DecidableEq, Repr

/-- Whether the combination is a trust under P03. `notDetermined` if the section does not say (e.g. the words were effectively deleted). Does NOT cover separability (P01-P02). -/
/- P03: "If the words 'or reduce' ... were not effectively deleted ..., a combination of capital, skill
   or acts by two or more persons for the purpose of reducing the price of merchandise or of any
   commodity is a trust." The condition is that the words were NOT deleted, plus the combination facts.
   Otherwise the section does not decide. -/
def trustStatus (c : Case) : TrustResult :=
  if !c.orReduceEffectivelyDeleted && c.combinationOfCapitalSkillOrActs &&
     c.twoOrMorePersons && c.purposeReducePrice then
    TrustResult.isTrust
  else
    TrustResult.notDetermined

#guard trustStatus {} == TrustResult.notDetermined
#guard trustStatus { combinationOfCapitalSkillOrActs := true, twoOrMorePersons := true, purposeReducePrice := true } == TrustResult.isTrust
#guard trustStatus { orReduceEffectivelyDeleted := true, combinationOfCapitalSkillOrActs := true, twoOrMorePersons := true, purposeReducePrice := true } == TrustResult.notDetermined
#guard trustStatus { twoOrMorePersons := true, purposeReducePrice := true } == TrustResult.notDetermined
#guard trustStatus { combinationOfCapitalSkillOrActs := true, purposeReducePrice := true } == TrustResult.notDetermined
#guard trustStatus { combinationOfCapitalSkillOrActs := true, twoOrMorePersons := true } == TrustResult.notDetermined
#guard trustStatus { orReduceEffectivelyDeleted := true } == TrustResult.notDetermined
#guard trustStatus { combinationOfCapitalSkillOrActs := true, twoOrMorePersons := true, purposeReducePrice := true } != TrustResult.notDetermined

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not deleted, all elements (P03): P03 condition met
#guard (trustStatus {orReduceEffectivelyDeleted := false, combinationOfCapitalSkillOrActs := true, twoOrMorePersons := true, purposeReducePrice := true} == TrustResult.isTrust)

-- deleted, all elements (P03): conditional not met
#guard (trustStatus {orReduceEffectivelyDeleted := true, combinationOfCapitalSkillOrActs := true, twoOrMorePersons := true, purposeReducePrice := true} == TrustResult.notDetermined)

-- one person (P03): needs two or more persons
#guard (trustStatus {orReduceEffectivelyDeleted := false, combinationOfCapitalSkillOrActs := true, twoOrMorePersons := false, purposeReducePrice := true} == TrustResult.notDetermined)

-- not combination (P03): needs combination
#guard (trustStatus {orReduceEffectivelyDeleted := false, combinationOfCapitalSkillOrActs := false, twoOrMorePersons := true, purposeReducePrice := true} == TrustResult.notDetermined)

-- purpose not reducing price (P03): section only speaks to reducing price
#guard (trustStatus {orReduceEffectivelyDeleted := false, combinationOfCapitalSkillOrActs := true, twoOrMorePersons := true, purposeReducePrice := false} == TrustResult.notDetermined)

-- defaults (P03): no elements
#guard (trustStatus {} == TrustResult.notDetermined)

-- deleted and missing element (P03): both fail
#guard (trustStatus {orReduceEffectivelyDeleted := true, combinationOfCapitalSkillOrActs := true, twoOrMorePersons := false, purposeReducePrice := true} == TrustResult.notDetermined)

-- deleted, no purpose (P03): both fail
#guard (trustStatus {orReduceEffectivelyDeleted := true, combinationOfCapitalSkillOrActs := true, twoOrMorePersons := true, purposeReducePrice := false} == TrustResult.notDetermined)

-- not deleted, only purpose (P03): needs combination by two or more
#guard (trustStatus {orReduceEffectivelyDeleted := false, purposeReducePrice := true} == TrustResult.notDetermined)

-- not deleted, two persons only (P03): needs combination and purpose
#guard (trustStatus {orReduceEffectivelyDeleted := false, twoOrMorePersons := true} == TrustResult.notDetermined)

-- not deleted, combination and purpose only (P03): needs two or more persons
#guard (trustStatus {combinationOfCapitalSkillOrActs := true, purposeReducePrice := true} == TrustResult.notDetermined)

-- deleted, nothing else (P03): condition not met
#guard (trustStatus {orReduceEffectivelyDeleted := true} == TrustResult.notDetermined)

end CaliforniaLaw.BPC.S16701
