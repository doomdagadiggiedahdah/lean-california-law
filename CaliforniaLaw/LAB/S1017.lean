/-!
# Labor Code § 1017

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Any person who wilfully uses the card of any labor union to obtain aid, assistance, or employment, unless entitled to use such card under the rules and regulations of a labor union within this State is guilty of a misdemeanor.
-/

/-!
## Choices made where the text is open

- "unless entitled to use such card under the rules and regulations of a labor union": read as attaching to the use of the card (entitled means no offense), not to the purpose of obtaining aid or employment.
-/

namespace CaliforniaLaw.LAB.S1017

/-- A person's use of a labor union card (P01). -/
structure Case where
  /-- True if the person acted wilfully (P01). -/
  wilful : Bool := false
  /-- True if the person used a labor union's card (P01). -/
  usedUnionCard : Bool := false
  /-- True if the card was used to obtain aid, assistance, or employment (P01). -/
  toObtainAidOrEmployment : Bool := false
  /-- True if the person was entitled to use the card under the rules and regulations
of a labor union within California (P01). -/
  entitledUnderUnionRules : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the person is guilty of a misdemeanor under this section, else 0.
Does NOT cover the punishment. -/
/- P01: "Any person who wilfully uses the card of any labor union to obtain aid, assistance, or employment,
   unless entitled to use such card under the rules and regulations of a labor union within this State is
   guilty of a misdemeanor." -/
def isMisdemeanor (c : Case) : Nat :=
  if c.wilful && c.usedUnionCard && c.toObtainAidOrEmployment && !c.entitledUnderUnionRules then 1 else 0

#guard isMisdemeanor {} = 0
#guard isMisdemeanor { wilful := true, usedUnionCard := true, toObtainAidOrEmployment := true } = 1
#guard isMisdemeanor { wilful := true, usedUnionCard := true, toObtainAidOrEmployment := true, entitledUnderUnionRules := true } = 0
#guard isMisdemeanor { wilful := false, usedUnionCard := true, toObtainAidOrEmployment := true } = 0
#guard isMisdemeanor { wilful := true, usedUnionCard := false, toObtainAidOrEmployment := true } = 0
#guard isMisdemeanor { wilful := true, usedUnionCard := true, toObtainAidOrEmployment := false } = 0
#guard isMisdemeanor { wilful := true, usedUnionCard := true, toObtainAidOrEmployment := true, entitledUnderUnionRules := false } = 1
#guard isMisdemeanor { entitledUnderUnionRules := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- guilty (P01): all elements, not entitled
#guard (isMisdemeanor {wilful := true, usedUnionCard := true, toObtainAidOrEmployment := true, entitledUnderUnionRules := false} == 1)

-- entitled (P01): unless entitled under union rules
#guard (isMisdemeanor {wilful := true, usedUnionCard := true, toObtainAidOrEmployment := true, entitledUnderUnionRules := true} == 0)

-- not wilful (P01): must be wilful
#guard (isMisdemeanor {wilful := false, usedUnionCard := true, toObtainAidOrEmployment := true, entitledUnderUnionRules := false} == 0)

-- no union card (P01): must use the card of a labor union
#guard (isMisdemeanor {wilful := true, usedUnionCard := false, toObtainAidOrEmployment := true, entitledUnderUnionRules := false} == 0)

-- not to obtain aid or employment (P01): use must be to obtain aid, assistance, or employment
#guard (isMisdemeanor {wilful := true, usedUnionCard := true, toObtainAidOrEmployment := false, entitledUnderUnionRules := false} == 0)

-- defaults (P01): no elements
#guard (isMisdemeanor {} == 0)

-- only wilful (P01): no card use
#guard (isMisdemeanor {wilful := true} == 0)

-- only card (P01): not wilful, no purpose
#guard (isMisdemeanor {usedUnionCard := true} == 0)

-- not wilful and entitled (P01): neither wilful nor unentitled
#guard (isMisdemeanor {wilful := false, usedUnionCard := true, toObtainAidOrEmployment := true, entitledUnderUnionRules := true} == 0)

-- wilful card no purpose entitled (P01): missing purpose and entitled
#guard (isMisdemeanor {wilful := true, usedUnionCard := true, toObtainAidOrEmployment := false, entitledUnderUnionRules := true} == 0)

-- card and purpose but not wilful, not entitled (P01): not wilful
#guard (isMisdemeanor {usedUnionCard := true, toObtainAidOrEmployment := true} == 0)

-- wilful purpose no card entitled (P01): no card used
#guard (isMisdemeanor {wilful := true, toObtainAidOrEmployment := true, entitledUnderUnionRules := true} == 0)

-- entitlement flips result (P01): unless entitled
#guard (isMisdemeanor {wilful := true, usedUnionCard := true, toObtainAidOrEmployment := true, entitledUnderUnionRules := false} != isMisdemeanor {wilful := true, usedUnionCard := true, toObtainAidOrEmployment := true, entitledUnderUnionRules := true})

end CaliforniaLaw.LAB.S1017
