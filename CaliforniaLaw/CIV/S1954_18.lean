/-!
# Civil Code § 1954.18

Status: **passed**

## The law

Stats. 2016, Ch. 714, Sec. 5 (SB 944, 2015-16 session). In force from 2017-01-01.

**P01** If the program operator takes possession of the property, pursuant to this article, the program operator shall give the subject participant a reasonable opportunity to remove the participant’s property from his or her dwelling unit on the program site, and, thereafter, the program operator may consider the remaining subject participant’s property to be abandoned property pursuant to Chapter 5 (commencing with Section 1980).
-/

/-!
## Choices made where the text is open

- P01: "reasonable opportunity" is a judgment for a court; the header gives one yes/no and I used it as is.
- P01: "thereafter" implies the opportunity must come before the property is treated as abandoned; the header has no timing fact, so only the two booleans are checked.
-/

/-!
## Points a checker marked as unclear or missing

- 'thereafter' (after the reasonable opportunity has run) is folded into the single reasonableOpportunityGiven flag; timing can't be expressed separately.
-/

namespace CaliforniaLaw.CIV.S1954_18

/-- Facts about one participant's property after the operator takes possession. -/
structure Case where
  /-- P01: the program operator took possession of the dwelling unit under this article. -/
  operatorTookPossession : Bool := false
  /-- P01: the participant was given a reasonable opportunity to remove their property from the dwelling unit (a question of reasonableness; one yes/no judgment). -/
  reasonableOpportunityGiven : Bool := false
  deriving DecidableEq, Repr

/-- P01: true if the operator may consider the participant's remaining property abandoned property under Chapter 5 (Section 1980 et seq.). Does not cover how abandoned property is then handled. -/
-- "If the program operator takes possession of the property, pursuant to this article, the program operator shall give the subject participant a reasonable opportunity to remove the participant's property ... and, thereafter, the program operator may consider the remaining subject participant's property to be abandoned property"
def mayTreatAsAbandoned (c : Case) : Bool :=
  c.operatorTookPossession && c.reasonableOpportunityGiven

#guard mayTreatAsAbandoned { operatorTookPossession := true, reasonableOpportunityGiven := true } = true
#guard mayTreatAsAbandoned { operatorTookPossession := true, reasonableOpportunityGiven := false } = false
#guard mayTreatAsAbandoned { operatorTookPossession := false, reasonableOpportunityGiven := true } = false
#guard mayTreatAsAbandoned {} = false
#guard mayTreatAsAbandoned { reasonableOpportunityGiven := true } = false
#guard mayTreatAsAbandoned { operatorTookPossession := true } = false
#guard mayTreatAsAbandoned { operatorTookPossession := false, reasonableOpportunityGiven := false } = false
#guard mayTreatAsAbandoned { reasonableOpportunityGiven := true, operatorTookPossession := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- possession and opportunity given (P01): after a reasonable opportunity, remaining property may be considered abandoned
#guard (mayTreatAsAbandoned { operatorTookPossession := true, reasonableOpportunityGiven := true } == true)

-- possession, no opportunity (P01): opportunity must come first ('thereafter')
#guard (mayTreatAsAbandoned { operatorTookPossession := true, reasonableOpportunityGiven := false } == false)

-- no possession, opportunity (P01): section applies only if operator takes possession
#guard (mayTreatAsAbandoned { operatorTookPossession := false, reasonableOpportunityGiven := true } == false)

-- neither (P01): no possession, no opportunity
#guard (mayTreatAsAbandoned { operatorTookPossession := false, reasonableOpportunityGiven := false } == false)

-- defaults (P01): nothing happened
#guard (mayTreatAsAbandoned {} == false)

-- possession only, default opportunity (P01): no opportunity given
#guard (mayTreatAsAbandoned { operatorTookPossession := true } == false)

-- opportunity only, default possession (P01): no possession taken
#guard (mayTreatAsAbandoned { reasonableOpportunityGiven := true } == false)

-- both, decide form (P01): both conditions met
#guard (decide (mayTreatAsAbandoned { operatorTookPossession := true, reasonableOpportunityGiven := true } = true))

-- no opportunity, negated (P01): opportunity required before abandonment
#guard (!mayTreatAsAbandoned { operatorTookPossession := true, reasonableOpportunityGiven := false })

-- no possession, negated (P01): possession required
#guard (!mayTreatAsAbandoned { operatorTookPossession := false, reasonableOpportunityGiven := true })

-- giving opportunity changes outcome (P01): opportunity is decisive once possession taken
#guard (mayTreatAsAbandoned { operatorTookPossession := true, reasonableOpportunityGiven := true } != mayTreatAsAbandoned { operatorTookPossession := true, reasonableOpportunityGiven := false })

-- possession changes outcome (P01): possession is decisive once opportunity given
#guard (mayTreatAsAbandoned { operatorTookPossession := true, reasonableOpportunityGiven := true } != mayTreatAsAbandoned { operatorTookPossession := false, reasonableOpportunityGiven := true })

end CaliforniaLaw.CIV.S1954_18
