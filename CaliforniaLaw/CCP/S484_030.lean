/-!
# Code of Civil Procedure § 484.030

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The application shall be supported by an affidavit showing that the plaintiff on the facts presented would be entitled to a judgment on the claim upon which the attachment is based.
-/

/-!
## Choices made where the text is open

- Whether the affidavit shows, "on the facts presented", that the plaintiff would be entitled to a judgment is left to the court. The rule takes it as the given yes/no fact affidavitShowsEntitlementToJudgment.
- Whether an affidavit that shows entitlement but is not sworn or signed properly counts as an "affidavit" is not decided here.
-/

/-!
## Points a checker marked as unclear or missing

- whether the affidavit 'shows' entitlement to judgment is left to a single Bool. The code requires both the affidavit and the showing, which matches P01.
-/

namespace CaliforniaLaw.CCP.S484_030

/-- One application for an attachment (CCP 484.030). -/
structure Case where
  /-- The application is supported by an affidavit (P01). -/
  hasAffidavit : Bool := false
  /-- The affidavit shows that, on the facts presented, the plaintiff would be entitled to a judgment on the claim on which the attachment is based (P01). One yes/no left to the court. -/
  affidavitShowsEntitlementToJudgment : Bool := false
  deriving DecidableEq, Repr

/-- True if the application satisfies the affidavit requirement of CCP 484.030. Does NOT cover other requirements for an attachment. -/
/- "The application shall be supported by an affidavit showing that the plaintiff on the facts presented would be entitled to a judgment on the claim upon which the attachment is based." -/
def affidavitRequirementMet (c : Case) : Bool :=
  c.hasAffidavit && c.affidavitShowsEntitlementToJudgment

#guard affidavitRequirementMet { hasAffidavit := true, affidavitShowsEntitlementToJudgment := true } = true
#guard affidavitRequirementMet { hasAffidavit := true, affidavitShowsEntitlementToJudgment := false } = false
#guard affidavitRequirementMet { hasAffidavit := false, affidavitShowsEntitlementToJudgment := true } = false
#guard affidavitRequirementMet { hasAffidavit := false, affidavitShowsEntitlementToJudgment := false } = false
#guard affidavitRequirementMet {} = false
#guard affidavitRequirementMet { affidavitShowsEntitlementToJudgment := true } = false
#guard affidavitRequirementMet { hasAffidavit := true } = false
#guard affidavitRequirementMet { hasAffidavit := true, affidavitShowsEntitlementToJudgment := true } != false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- affidavit showing entitlement (P01): both required elements present
#guard (affidavitRequirementMet {hasAffidavit := true, affidavitShowsEntitlementToJudgment := true} == true)

-- affidavit not showing entitlement (P01): affidavit must show entitlement
#guard (affidavitRequirementMet {hasAffidavit := true, affidavitShowsEntitlementToJudgment := false} == false)

-- no affidavit (P01): must be supported by affidavit
#guard (affidavitRequirementMet {hasAffidavit := false, affidavitShowsEntitlementToJudgment := false} == false)

-- no affidavit but entitlement flag set (P01): no affidavit, requirement unmet
#guard (affidavitRequirementMet {hasAffidavit := false, affidavitShowsEntitlementToJudgment := true} == false)

-- defaults (P01): no affidavit
#guard (affidavitRequirementMet {} == false)

-- only affidavit flag set (P01): showing missing
#guard (affidavitRequirementMet {hasAffidavit := true} == false)

-- only showing flag set (P01): affidavit missing
#guard (affidavitRequirementMet {affidavitShowsEntitlementToJudgment := true} == false)

-- met, decide form (P01): both elements present
#guard (decide (affidavitRequirementMet {hasAffidavit := true, affidavitShowsEntitlementToJudgment := true} = true))

-- not met, negation form (P01): showing missing
#guard (!affidavitRequirementMet {hasAffidavit := true, affidavitShowsEntitlementToJudgment := false})

-- adding showing turns unmet into met (P01): showing is decisive with affidavit present
#guard ((affidavitRequirementMet {hasAffidavit := true, affidavitShowsEntitlementToJudgment := true} && !affidavitRequirementMet {hasAffidavit := true, affidavitShowsEntitlementToJudgment := false}))

-- adding affidavit turns unmet into met (P01): affidavit is decisive with showing present
#guard ((affidavitRequirementMet {hasAffidavit := true, affidavitShowsEntitlementToJudgment := true} && !affidavitRequirementMet {hasAffidavit := false, affidavitShowsEntitlementToJudgment := true}))

-- neither element, negation form (P01): nothing supplied
#guard (!affidavitRequirementMet {hasAffidavit := false, affidavitShowsEntitlementToJudgment := false})

end CaliforniaLaw.CCP.S484_030
