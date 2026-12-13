/-!
# Penal Code § 502.9

Status: **passed**

## The law

Stats. 2004, Ch. 823, Sec. 8 (AB 20, 2003-04 session). In force from 2005-01-01.

**P01** Upon conviction of a felony violation under this chapter, the fact that the victim was an elder or dependent person, as defined in Section 288, shall be considered a circumstance in aggravation when imposing a term under subdivision (b) of Section 1170.
-/

/-!
## Points a checker marked as unclear or missing

- 'elder or dependent person' is a single boolean. The OR is folded into the fact, which is acceptable.
-/

namespace CaliforniaLaw.PEN.S502_9

/-- Facts about one sentencing (PEN 502.9). -/
structure Case where
  /-- The defendant was convicted of a felony violation under this chapter (Chapter 4, Part 1, Title 13). P01 -/
  felonyConvictionUnderChapter : Bool := false
  /-- The victim was an elder or dependent person, as defined in Section 288. P01 -/
  victimElderOrDependent : Bool := false
  /-- The court is imposing a term under subdivision (b) of Section 1170. P01 -/
  imposingTermUnder1170b : Bool := false
  deriving DecidableEq, Repr

/-- True if the victim's status must be considered a circumstance in aggravation. It does NOT cover how much weight it gets or the resulting term. -/
/- P01: "Upon conviction of a felony violation under this chapter, the fact that the victim was an elder or dependent person, as defined in Section 288, shall be considered a circumstance in aggravation when imposing a term under subdivision (b) of Section 1170." -/
def isAggravatingCircumstance (c : Case) : Bool :=
  c.felonyConvictionUnderChapter && c.victimElderOrDependent && c.imposingTermUnder1170b

#guard isAggravatingCircumstance { felonyConvictionUnderChapter := true, victimElderOrDependent := true, imposingTermUnder1170b := true } == true
#guard isAggravatingCircumstance { victimElderOrDependent := true, imposingTermUnder1170b := true } == false
#guard isAggravatingCircumstance { felonyConvictionUnderChapter := true, imposingTermUnder1170b := true } == false
#guard isAggravatingCircumstance { felonyConvictionUnderChapter := true, victimElderOrDependent := true } == false
#guard isAggravatingCircumstance {} == false
#guard isAggravatingCircumstance { felonyConvictionUnderChapter := true } == false
#guard isAggravatingCircumstance { victimElderOrDependent := true } == false
#guard isAggravatingCircumstance { imposingTermUnder1170b := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions (P01): felony, elder victim, 1170(b) term
#guard (isAggravatingCircumstance {felonyConvictionUnderChapter := true, victimElderOrDependent := true, imposingTermUnder1170b := true} == true)

-- no felony conviction (P01): requires felony conviction under chapter
#guard (isAggravatingCircumstance {victimElderOrDependent := true, imposingTermUnder1170b := true} == false)

-- victim not elder (P01): victim must be elder or dependent
#guard (isAggravatingCircumstance {felonyConvictionUnderChapter := true, imposingTermUnder1170b := true} == false)

-- not 1170(b) term (P01): only when imposing 1170(b) term
#guard (isAggravatingCircumstance {felonyConvictionUnderChapter := true, victimElderOrDependent := true} == false)

-- none (P01): nothing
#guard (isAggravatingCircumstance {} == false)

-- felony only (P01): victim not elder, no 1170(b) term
#guard (isAggravatingCircumstance {felonyConvictionUnderChapter := true} == false)

-- elder victim only (P01): no felony conviction
#guard (isAggravatingCircumstance {victimElderOrDependent := true} == false)

-- 1170(b) term only (P01): no felony, no elder victim
#guard (isAggravatingCircumstance {imposingTermUnder1170b := true} == false)

-- all conditions vs none differ (P01): all three required and sufficient
#guard (isAggravatingCircumstance {felonyConvictionUnderChapter := true, victimElderOrDependent := true, imposingTermUnder1170b := true} != isAggravatingCircumstance {})

-- all conditions via decide (P01): felony, elder victim, 1170(b) term
#guard (decide (isAggravatingCircumstance {felonyConvictionUnderChapter := true, victimElderOrDependent := true, imposingTermUnder1170b := true} = true))

-- missing elder via decide (P01): victim must be elder or dependent
#guard (decide (isAggravatingCircumstance {felonyConvictionUnderChapter := true, victimElderOrDependent := false, imposingTermUnder1170b := true} = false))

-- missing felony, explicit fields (P01): upon conviction of a felony only
#guard (isAggravatingCircumstance {felonyConvictionUnderChapter := false, victimElderOrDependent := true, imposingTermUnder1170b := true} == false)

end CaliforniaLaw.PEN.S502_9
