/-!
# Civil Code § 1917.617

Status: **passed**

## The law

Stats. 1984, Ch. 1701, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** The qualification requirements of Sections 25110, 25120, and 25130 of the Corporations Code do not apply to a shared appreciation loan for seniors to the extent the exemption afforded by subdivision (p) of Section 25100 of that code is applicable.
-/

/-!
## Choices made where the text is open

- "To the extent" the 25100(p) exemption applies could mean a partial exemption; the header has one yes/no field, so it is modelled as all or nothing.
-/

/-!
## Points a checker marked as unclear or missing

- P01's 'to the extent the exemption ... is applicable' could mean a partial exemption. The code reduces this to one yes/no fact (whether 25100(p) applies), which is a fair simplification.
-/

namespace CaliforniaLaw.CIV.S1917_617

/-- Facts about one loan. -/
structure Case where
  /-- The loan is a shared appreciation loan for seniors (P01). -/
  isSharedAppreciationLoanForSeniors : Bool := false
  /-- The exemption in Corporations Code Section 25100(p) is applicable to this loan (decided under that
  other section; one yes/no field) (P01). -/
  corpCode25100pExemptionApplies : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the Corporations Code qualification requirements (Sections 25110, 25120, 25130) are NOT
applicable to the loan under this section (loan is a senior shared appreciation loan and the 25100(p)
exemption applies); 0 otherwise (meaning this section grants no exemption). -/
/- P01: "The qualification requirements of Sections 25110, 25120, and 25130 of the Corporations Code do
not apply to a shared appreciation loan for seniors to the extent the exemption afforded by subdivision
(p) of Section 25100 of that code is applicable." Both facts are needed. -/
def qualificationExempt (c : Case) : Nat :=
  if c.isSharedAppreciationLoanForSeniors && c.corpCode25100pExemptionApplies then 1 else 0

#guard qualificationExempt { isSharedAppreciationLoanForSeniors := true, corpCode25100pExemptionApplies := true } == 1
#guard qualificationExempt { isSharedAppreciationLoanForSeniors := true, corpCode25100pExemptionApplies := false } == 0
#guard qualificationExempt { isSharedAppreciationLoanForSeniors := false, corpCode25100pExemptionApplies := true } == 0
#guard qualificationExempt { isSharedAppreciationLoanForSeniors := false, corpCode25100pExemptionApplies := false } == 0
#guard qualificationExempt {} == 0
#guard qualificationExempt { corpCode25100pExemptionApplies := true } == 0
#guard qualificationExempt { isSharedAppreciationLoanForSeniors := true } == 0
#guard qualificationExempt { isSharedAppreciationLoanForSeniors := true, corpCode25100pExemptionApplies := true } != 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- senior SAL with 25100(p) exemption (P01): both conditions met
#guard (qualificationExempt ({isSharedAppreciationLoanForSeniors := true, corpCode25100pExemptionApplies := true} : Case) == 1)

-- senior SAL without exemption (P01): only to the extent the 25100(p) exemption applies
#guard (qualificationExempt ({isSharedAppreciationLoanForSeniors := true, corpCode25100pExemptionApplies := false} : Case) == 0)

-- other loan with exemption (P01): must be a shared appreciation loan for seniors
#guard (qualificationExempt ({isSharedAppreciationLoanForSeniors := false, corpCode25100pExemptionApplies := true} : Case) == 0)

-- neither (P01): no condition met
#guard (qualificationExempt ({} : Case) == 0)

-- both met, nonzero (P01): exempt
#guard (qualificationExempt ({isSharedAppreciationLoanForSeniors := true, corpCode25100pExemptionApplies := true} : Case) != 0)

-- senior SAL alone is not enough (P01): exemption must also apply
#guard (qualificationExempt ({isSharedAppreciationLoanForSeniors := true} : Case) == 0)

-- exemption alone is not enough (P01): loan type must also match
#guard (qualificationExempt ({corpCode25100pExemptionApplies := true} : Case) == 0)

-- sum over all four combinations (P01): only the combination with both conditions is exempt
#guard (qualificationExempt ({isSharedAppreciationLoanForSeniors := true, corpCode25100pExemptionApplies := true} : Case) + qualificationExempt ({isSharedAppreciationLoanForSeniors := true} : Case) + qualificationExempt ({corpCode25100pExemptionApplies := true} : Case) + qualificationExempt ({} : Case) == 1)

-- both met, decide form (P01): both conditions met
#guard (decide (qualificationExempt ({isSharedAppreciationLoanForSeniors := true, corpCode25100pExemptionApplies := true} : Case) = 1))

-- senior SAL without exemption, decide form (P01): exemption not applicable
#guard (decide (qualificationExempt ({isSharedAppreciationLoanForSeniors := true, corpCode25100pExemptionApplies := false} : Case) = 0))

-- exempt result at most 1 (P01): result is 1
#guard (decide (qualificationExempt ({isSharedAppreciationLoanForSeniors := true, corpCode25100pExemptionApplies := true} : Case) ≤ 1))

-- non-SAL with exemption, decide form (P01): wrong loan type
#guard (decide (qualificationExempt ({isSharedAppreciationLoanForSeniors := false, corpCode25100pExemptionApplies := true} : Case) = 0))

end CaliforniaLaw.CIV.S1917_617
