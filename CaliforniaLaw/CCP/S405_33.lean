/-!
# Code of Civil Procedure § 405.33

Status: **passed**

## The law

Stats. 1992, Ch. 883, Sec. 2 (AB 3620, 1991-92 session). In force from 1993-01-01.

**P01** In proceedings under this chapter, the court shall order that the notice be expunged if the court finds that the real property claim has probable validity, but adequate relief can be secured to the claimant by the giving of an undertaking.

**P02** The expungement order shall be conditioned upon the giving of the undertaking of such nature and in such amount as will indemnify the claimant for all damages proximately resulting from the expungement which the claimant may incur if the claimant prevails upon the real property claim.

**P03** In its order conditionally expunging the notice, the court shall set a return date for the moving party to show fulfillment of the condition,
and if the moving party fails to show fulfillment of the condition on the return day, the court shall deny the motion to expunge without further notice or hearing.

**P04** Recovery may be had on the undertaking pursuant to Section 996.440.

**P05** For purposes only of determining under this section whether the giving of an undertaking will secure adequate relief to the claimant, the presumption of Section 3387 of the Civil Code that real property is unique shall not apply, except in the case of real property improved with a single-family dwelling which the claimant intends to occupy.
-/

/-!
## Choices made where the text is open

- If the return day has arrived and the moving party DID show the condition fulfilled, the text does not say what the outcome is. I return expungeConditionedOnUndertaking (the order stands). Please confirm, or add an outcome for "expunged".
- Whether "probable validity" and "adequate relief" are two findings that must both be made, rather than the court's overall judgment, is a court's call. I treat both as inputs.
- The exception in P05 is read so that the presumption applies only when the property has a single-family dwelling and the claimant intends to occupy it. Outside this section, the presumption applies to real property generally. Please confirm.
- Return day arrived and fulfillment shown: the section says nothing about what happens then, and none of the outcomes clearly fits.
-/

/-!
## Points a checker marked as unclear or missing

- the code does not link uniquenessPresumptionApplies to adequateReliefByUndertaking. Adequacy is left as a court finding, which is fair because the presumption is rebuttable and only informs that finding.
- P02 (the amount of the undertaking) and P04 (recovery under Section 996.440) are not modeled.
-/

namespace CaliforniaLaw.CCP.S405_33

/-- Result of the motion to expunge a lis pendens under this section. -/
inductive Outcome where
  /-- This section does not require expungement (no probable validity, or no adequate relief by undertaking). -/
  | notRequiredByThisSection
  /-- The court must order expungement conditioned on the undertaking and set a return date; the return day has not yet passed (P01-P03). -/
  | expungeConditionedOnUndertaking
  /-- The return day has passed without the moving party showing the condition fulfilled; the motion is denied (P03). -/
  | motionDenied
  deriving DecidableEq, Repr

/-- Facts about a motion to expunge a notice of pendency. -/
structure Case where
  /-- The court finds the real property claim has probable validity (P01). -/
  probableValidity : Bool := false
  /-- The court finds adequate relief can be secured to the claimant by an undertaking (P01); a court judgment. -/
  adequateReliefByUndertaking : Bool := false
  /-- The return day set by the court in its conditional expungement order has arrived or passed (P03). False at the initial hearing, before any return day. -/
  returnDayHasArrived : Bool := false
  /-- The moving party showed on the return day that the undertaking condition was fulfilled (P03). Only meaningful when returnDayHasArrived is true. -/
  conditionShownFulfilledOnReturnDay : Bool := false
  /-- The property is improved with a single-family dwelling (P05). -/
  singleFamilyDwelling : Bool := false
  /-- The claimant intends to occupy that dwelling (P05). -/
  claimantIntendsToOccupy : Bool := false
  deriving DecidableEq, Repr

/-- What the court must do under this section (P01-P03). If the return day has not arrived, the answer is the conditional expungement order (when findings are made); if it has arrived and the condition was not shown fulfilled, the motion is denied. Does NOT cover the amount of the undertaking or recovery on it. -/
-- P01 "the court shall order that the notice be expunged if the court finds that the real property claim has probable validity, but adequate relief can be secured to the claimant by the giving of an undertaking."
-- P03 "the court shall set a return date ... and if the moving party fails to show fulfillment of the condition on the return day, the court shall deny the motion to expunge without further notice or hearing."
-- Reading: both findings are needed. If the return day has arrived and the condition was shown, the conditional order stands (see the open points above).
def outcome (c : Case) : Outcome :=
  if c.probableValidity && c.adequateReliefByUndertaking then
    if c.returnDayHasArrived && !c.conditionShownFulfilledOnReturnDay then
      Outcome.motionDenied
    else
      Outcome.expungeConditionedOnUndertaking
  else
    Outcome.notRequiredByThisSection

/-- Whether the Civil Code 3387 presumption that real property is unique applies when deciding adequacy of an undertaking (P05). -/
-- P05 "the presumption of Section 3387 of the Civil Code that real property is unique shall not apply, except in the case of real property improved with a single-family dwelling which the claimant intends to occupy."
-- Reading: "which the claimant intends to occupy" attaches to the dwelling, so both facts are needed for the presumption to apply.
def uniquenessPresumptionApplies (c : Case) : Bool :=
  c.singleFamilyDwelling && c.claimantIntendsToOccupy

#guard outcome {} = Outcome.notRequiredByThisSection
#guard outcome { probableValidity := true } = Outcome.notRequiredByThisSection
#guard outcome { adequateReliefByUndertaking := true } = Outcome.notRequiredByThisSection
#guard outcome { probableValidity := true, adequateReliefByUndertaking := true } = Outcome.expungeConditionedOnUndertaking
#guard outcome { probableValidity := true, adequateReliefByUndertaking := true, returnDayHasArrived := true } = Outcome.motionDenied
#guard outcome { probableValidity := true, adequateReliefByUndertaking := true, returnDayHasArrived := true, conditionShownFulfilledOnReturnDay := true } = Outcome.expungeConditionedOnUndertaking
#guard outcome { returnDayHasArrived := true } = Outcome.notRequiredByThisSection
#guard uniquenessPresumptionApplies {} = false
#guard uniquenessPresumptionApplies { singleFamilyDwelling := true } = false
#guard uniquenessPresumptionApplies { claimantIntendsToOccupy := true } = false
#guard uniquenessPresumptionApplies { singleFamilyDwelling := true, claimantIntendsToOccupy := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both findings, before return day (P01 P02 P03): shall order expunged, conditioned on undertaking
#guard (outcome {probableValidity := true, adequateReliefByUndertaking := true} == Outcome.expungeConditionedOnUndertaking)

-- probable validity only (P01): adequate relief finding needed
#guard (outcome {probableValidity := true, adequateReliefByUndertaking := false} == Outcome.notRequiredByThisSection)

-- adequate relief only (P01): probable validity finding needed
#guard (outcome {probableValidity := false, adequateReliefByUndertaking := true} == Outcome.notRequiredByThisSection)

-- neither finding (P01): no findings
#guard (outcome {} == Outcome.notRequiredByThisSection)

-- return day arrived, fulfillment not shown (P03): shall deny the motion
#guard (outcome {probableValidity := true, adequateReliefByUndertaking := true, returnDayHasArrived := true, conditionShownFulfilledOnReturnDay := false} == Outcome.motionDenied)

-- no findings, return day flags set (P01 P03): no conditional order was required
#guard (outcome {probableValidity := false, adequateReliefByUndertaking := false, returnDayHasArrived := true, conditionShownFulfilledOnReturnDay := false} == Outcome.notRequiredByThisSection)

-- findings with single-family dwelling to be occupied (P01 P05): adequacy already found by the court
#guard (outcome {probableValidity := true, adequateReliefByUndertaking := true, singleFamilyDwelling := true, claimantIntendsToOccupy := true} == Outcome.expungeConditionedOnUndertaking)

-- presumption applies: SFD claimant will occupy (P05): exception to the non-application
#guard (uniquenessPresumptionApplies {singleFamilyDwelling := true, claimantIntendsToOccupy := true} == true)

-- SFD but claimant will not occupy (P05): both needed for exception
#guard (uniquenessPresumptionApplies {singleFamilyDwelling := true, claimantIntendsToOccupy := false} == false)

-- intends to occupy but not SFD (P05): must be single-family dwelling
#guard (uniquenessPresumptionApplies {singleFamilyDwelling := false, claimantIntendsToOccupy := true} == false)

-- neither SFD nor occupancy (P05): presumption shall not apply
#guard (uniquenessPresumptionApplies {} == false)

-- presumption with other facts (P05): depends only on dwelling and occupancy
#guard (uniquenessPresumptionApplies {probableValidity := true, adequateReliefByUndertaking := true, singleFamilyDwelling := true, claimantIntendsToOccupy := true} == true)

end CaliforniaLaw.CCP.S405_33
