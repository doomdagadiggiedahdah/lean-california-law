/-!
# Commercial Code § 8508

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** A securities intermediary shall act at the direction of an entitlement holder to change a security entitlement into another available form of holding for which the entitlement holder is eligible, or to cause the financial asset to be transferred to a securities account of the entitlement holder with another securities intermediary.

**P02** A securities intermediary satisfies the duty if it does either of the following:

**P03** (1) The securities intermediary acts as agreed upon by the entitlement holder and the securities intermediary.

**P04** (2) In the absence of agreement, the securities intermediary exercises due care in accordance with reasonable commercial standards to follow the direction of the entitlement holder.
-/

/-!
## Choices made where the text is open

- If there is an agreement but the intermediary did not act as agreed, I treat the duty as unmet even with due care (P04 applies only "in the absence of agreement"). Please confirm.
- "Available" and "eligible" are read as limits on a change of form only, not on a transfer to another intermediary.
- "Due care in accordance with reasonable commercial standards" is a judgment for a court; the header reduces it to a yes/no fact.
- No agreement exists but actedAsAgreed is marked true and no due care was exercised: whether "acts as agreed" (P03) can be met with no agreement is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- dutySatisfied does not check dutyApplies; it is documented as meaningful only when the duty applies.
- the transfer must be to a securities account 'of the entitlement holder'; the enum value presumes it is the holder's own account, so a transfer to a third party's account cannot be expressed except as 'other'.
-/

namespace CaliforniaLaw.COM.S8508

/-- What the entitlement holder directed. -/
inductive Direction where
  /-- Change the security entitlement into another available form of holding (P01). -/
  | changeForm
  /-- Cause the financial asset to be transferred to the holder's securities account with another intermediary (P01). -/
  | transferToOtherIntermediary
  /-- Some other direction; no duty under this section. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one direction given to a securities intermediary. -/
structure Case where
  /-- What the entitlement holder directed (P01). -/
  direction : Direction := Direction.other
  /-- For a change of form: the other form of holding is available and the holder is eligible for it (P01). Ignored for transfers. -/
  formAvailableAndHolderEligible : Bool := false
  /-- The holder and intermediary have an agreement on how the intermediary acts (P03). -/
  hasAgreement : Bool := false
  /-- The intermediary acted as agreed (P03). -/
  actedAsAgreed : Bool := false
  /-- The intermediary exercised due care in accordance with reasonable commercial standards to follow the direction (P04). -/
  exercisedDueCare : Bool := false
  deriving DecidableEq, Repr

/-- Whether the intermediary has a duty to act on the direction (P01). -/
/- "A securities intermediary shall act at the direction of an entitlement holder to change a security entitlement into another available form of holding for which the entitlement holder is eligible, or to cause the financial asset to be transferred to a securities account of the entitlement holder with another securities intermediary."
   "available" and "eligible" attach to the change of form only; a transfer needs neither. -/
def dutyApplies (c : Case) : Bool :=
  match c.direction with
  | Direction.changeForm => c.formAvailableAndHolderEligible
  | Direction.transferToOtherIntermediary => true
  | Direction.other => false

/-- Whether the intermediary has satisfied the duty (P02-P04): acted as agreed if there is an agreement, else exercised due care. Meaningful only when the duty applies. -/
/- "(1) The securities intermediary acts as agreed upon by the entitlement holder and the securities intermediary.
   (2) In the absence of agreement, the securities intermediary exercises due care in accordance with reasonable commercial standards to follow the direction of the entitlement holder."
   With an agreement only (1) can satisfy the duty. -/
def dutySatisfied (c : Case) : Bool :=
  if c.hasAgreement then c.actedAsAgreed else c.exercisedDueCare

#guard dutyApplies { direction := Direction.changeForm, formAvailableAndHolderEligible := true } = true
#guard dutyApplies { direction := Direction.changeForm, formAvailableAndHolderEligible := false } = false
#guard dutyApplies { direction := Direction.transferToOtherIntermediary } = true
#guard dutyApplies { direction := Direction.transferToOtherIntermediary, formAvailableAndHolderEligible := false } = true
#guard dutyApplies { direction := Direction.other, formAvailableAndHolderEligible := true } = false
#guard dutyApplies {} = false
#guard dutySatisfied { hasAgreement := true, actedAsAgreed := true } = true
#guard dutySatisfied { hasAgreement := true, actedAsAgreed := false, exercisedDueCare := true } = false
#guard dutySatisfied { hasAgreement := false, exercisedDueCare := true } = true
#guard dutySatisfied { hasAgreement := false, actedAsAgreed := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- change form, available and eligible (P01): change into another available form for which holder is eligible
#guard (dutyApplies {direction := Direction.changeForm, formAvailableAndHolderEligible := true} == true)

-- change form, not available or not eligible (P01): duty limited to available forms the holder is eligible for
#guard (dutyApplies {direction := Direction.changeForm, formAvailableAndHolderEligible := false} == false)

-- transfer, flag false (P01): transfer to holder's account at another intermediary is covered without eligibility limit
#guard (dutyApplies {direction := Direction.transferToOtherIntermediary} == true)

-- transfer, flag true (P01): transfer is covered
#guard (dutyApplies {direction := Direction.transferToOtherIntermediary, formAvailableAndHolderEligible := true} == true)

-- other direction (P01): not one of the two directions
#guard (dutyApplies {direction := Direction.other, formAvailableAndHolderEligible := true} == false)

-- default case (P01): other direction
#guard (dutyApplies {} == false)

-- agreement, acted as agreed (P02 P03): acting as agreed satisfies the duty
#guard (dutySatisfied {direction := Direction.transferToOtherIntermediary, hasAgreement := true, actedAsAgreed := true} == true)

-- agreement, acted as agreed and due care (P02 P03): acted as agreed
#guard (dutySatisfied {direction := Direction.changeForm, formAvailableAndHolderEligible := true, hasAgreement := true, actedAsAgreed := true, exercisedDueCare := true} == true)

-- agreement, not as agreed but due care (P02 P03 P04): due care route only in the absence of agreement
#guard (dutySatisfied {direction := Direction.transferToOtherIntermediary, hasAgreement := true, actedAsAgreed := false, exercisedDueCare := true} == false)

-- agreement, neither (P02 P03): did not act as agreed
#guard (dutySatisfied {direction := Direction.transferToOtherIntermediary, hasAgreement := true} == false)

-- no agreement, due care (P02 P04): due care in absence of agreement
#guard (dutySatisfied {direction := Direction.changeForm, formAvailableAndHolderEligible := true, hasAgreement := false, exercisedDueCare := true} == true)

-- no agreement, no due care (P02 P04): neither route met
#guard (dutySatisfied {direction := Direction.changeForm, formAvailableAndHolderEligible := true, hasAgreement := false, exercisedDueCare := false} == false)

-- transfer, no agreement, due care (P01 P02 P04): duty applies and is satisfied by due care
#guard (dutyApplies {direction := Direction.transferToOtherIntermediary, exercisedDueCare := true} && dutySatisfied {direction := Direction.transferToOtherIntermediary, exercisedDueCare := true})

end CaliforniaLaw.COM.S8508
