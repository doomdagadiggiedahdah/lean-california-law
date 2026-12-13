/-!
# Business and Professions Code § 17071

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** In all actions brought under this chapter proof of one or more acts of selling or giving away any article or product below cost or at discriminatory prices, together with proof of the injurious effect of such acts, is presumptive evidence of the purpose or intent to injure competitors or destroy competition.
-/

/-!
## Choices made where the text is open

- The presumption is only presumptive evidence; whether it is rebutted, and whether intent in fact existed, is left to a court and not modelled.
- "such acts" in the injury clause is read as the same proved acts; the header has one injury flag, so that is all it can hold.
-/

namespace CaliforniaLaw.BPC.S17071

/-- Proof offered in an action under this chapter (P01). -/
structure Case where
  /-- The action is brought under this chapter (P01). -/
  actionBroughtUnderChapter : Bool := false
  /-- Number of proved acts of selling or giving away an article or product below cost or at discriminatory prices (P01). -/
  provedBelowCostOrDiscriminatoryActs : Nat := 0
  /-- The injurious effect of those acts is proved (P01). -/
  injuriousEffectProved : Bool := false
  deriving DecidableEq, Repr

/-- True if the proof is presumptive evidence of the purpose or intent to injure competitors or destroy competition: action under this chapter, at least one proved act, and injurious effect proved (P01). Does not decide whether intent actually existed, or whether the presumption is rebutted. -/
/- "In all actions brought under this chapter proof of one or more acts of selling or giving away any article or product below
   cost or at discriminatory prices, together with proof of the injurious effect of such acts, is presumptive evidence of the
   purpose or intent to injure competitors or destroy competition." -/
def presumptionOfIntentArises (c : Case) : Bool :=
  c.actionBroughtUnderChapter && decide (1 ≤ c.provedBelowCostOrDiscriminatoryActs) && c.injuriousEffectProved

#guard presumptionOfIntentArises {} == false
#guard presumptionOfIntentArises { actionBroughtUnderChapter := true, provedBelowCostOrDiscriminatoryActs := 1, injuriousEffectProved := true } == true
#guard presumptionOfIntentArises { actionBroughtUnderChapter := true, provedBelowCostOrDiscriminatoryActs := 0, injuriousEffectProved := true } == false
#guard presumptionOfIntentArises { actionBroughtUnderChapter := true, provedBelowCostOrDiscriminatoryActs := 5, injuriousEffectProved := true } == true
#guard presumptionOfIntentArises { actionBroughtUnderChapter := true, provedBelowCostOrDiscriminatoryActs := 2, injuriousEffectProved := false } == false
#guard presumptionOfIntentArises { actionBroughtUnderChapter := false, provedBelowCostOrDiscriminatoryActs := 2, injuriousEffectProved := true } == false
#guard presumptionOfIntentArises { provedBelowCostOrDiscriminatoryActs := 1, injuriousEffectProved := true } == false
#guard presumptionOfIntentArises { actionBroughtUnderChapter := true, injuriousEffectProved := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one act with injury (P01): one or more acts plus injurious effect
#guard (presumptionOfIntentArises {actionBroughtUnderChapter := true, provedBelowCostOrDiscriminatoryActs := 1, injuriousEffectProved := true} == true)

-- two acts with injury (P01): more than one act
#guard (presumptionOfIntentArises {actionBroughtUnderChapter := true, provedBelowCostOrDiscriminatoryActs := 2, injuriousEffectProved := true} == true)

-- many acts with injury (P01): more than one act
#guard (presumptionOfIntentArises {actionBroughtUnderChapter := true, provedBelowCostOrDiscriminatoryActs := 50, injuriousEffectProved := true} == true)

-- zero acts (P01): needs at least one act
#guard (presumptionOfIntentArises {actionBroughtUnderChapter := true, provedBelowCostOrDiscriminatoryActs := 0, injuriousEffectProved := true} == false)

-- one act, no injury proof (P01): injurious effect must be proved together
#guard (presumptionOfIntentArises {actionBroughtUnderChapter := true, provedBelowCostOrDiscriminatoryActs := 1, injuriousEffectProved := false} == false)

-- many acts, no injury proof (P01): injurious effect must be proved
#guard (presumptionOfIntentArises {actionBroughtUnderChapter := true, provedBelowCostOrDiscriminatoryActs := 10, injuriousEffectProved := false} == false)

-- not under chapter (P01): applies only in actions under this chapter
#guard (presumptionOfIntentArises {actionBroughtUnderChapter := false, provedBelowCostOrDiscriminatoryActs := 1, injuriousEffectProved := true} == false)

-- not under chapter, many acts (P01): applies only in actions under this chapter
#guard (presumptionOfIntentArises {actionBroughtUnderChapter := false, provedBelowCostOrDiscriminatoryActs := 5, injuriousEffectProved := true} == false)

-- under chapter, nothing proved (P01): no acts, no injury
#guard (presumptionOfIntentArises {actionBroughtUnderChapter := true} == false)

-- zero acts, no injury (P01): neither proof
#guard (presumptionOfIntentArises {actionBroughtUnderChapter := true, provedBelowCostOrDiscriminatoryActs := 0, injuriousEffectProved := false} == false)

-- all defaults (P01): nothing present
#guard (presumptionOfIntentArises {} == false)

-- injury only, not chapter (P01): missing chapter and acts
#guard (presumptionOfIntentArises {injuriousEffectProved := true} == false)

end CaliforniaLaw.BPC.S17071
