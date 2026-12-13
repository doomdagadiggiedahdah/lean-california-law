/-!
# Civil Code § 1714.7

Status: **passed**

## The law

Stats. 1971, Ch. 1554. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** No person who is injured while getting on, or attempting to get on, a moving locomotive or railroad car, without authority from the owner or operator of the railroad, or who, having gotten on a locomotive or railroad car while in motion without such authority, is injured while so riding or getting off, shall recover any damages from the owner or operator thereof for such injuries unless proximately caused by an intentional act of such owner or operator with knowledge that serious injury is the probable result of such act, or with a wanton and reckless disregard of the probable result of such act.
-/

/-!
## Choices made where the text is open

- "without authority" follows the first limb in the text; I applied it to both limbs (the second says "without such authority"). Confirm.
- The "unless proximately caused by an intentional act ... with knowledge ..., or with a wanton and reckless disregard" exception: I applied it to both limbs and treated either kind of act as enough.
- "Wanton and reckless disregard of the probable result" is not tied to serious injury in the text; I take the header fact as given.
-/

/-!
## Points a checker marked as unclear or missing

- the statute's exception needs an *intentional* act in both branches ('an intentional act ... with knowledge ..., or with a wanton and reckless disregard'). The field causedByWantonRecklessAct is described as 'an act ... done with wanton and reckless disregard' and does not require intent, so an unintentional but wanton act cannot be represented as such. If a user sets this flag for one, the code un-bars recovery when the words would still bar it.
-/

namespace CaliforniaLaw.CIV.S1714_7

/-- Whether damages are barred. -/
inductive Result where
  /-- No damages may be recovered from the owner or operator for the injury (P01). -/
  | barred
  /-- This section does not bar recovery. -/
  | notBarredBySection
  deriving DecidableEq, Repr

/-- Facts about an injury involving a locomotive or railroad car and a claim against its owner or operator (P01). -/
structure Case where
  /-- The claim is against the owner or operator of the railroad (P01). -/
  claimAgainstOwnerOrOperator : Bool := false
  /-- The injured person had authority from the owner or operator to get on or ride (P01). -/
  hadAuthority : Bool := false
  /-- The injured person was injured while getting on, or attempting to get on, a locomotive or railroad car (P01). -/
  injuredWhileGettingOnOrAttempting : Bool := false
  /-- The locomotive or car was moving when the person was getting on or attempting to (P01). -/
  vehicleMovingWhenGettingOn : Bool := false
  /-- The person got on the locomotive or car while it was in motion (P01). -/
  gotOnWhileInMotion : Bool := false
  /-- The person was injured while riding it or getting off (P01). -/
  injuredWhileRidingOrGettingOff : Bool := false
  /-- The injury was proximately caused by an intentional act of the owner or operator done with knowledge that serious injury was the probable result (P01). -/
  causedByIntentionalActWithKnowledge : Bool := false
  /-- The injury was proximately caused by an act of the owner or operator done with wanton and reckless disregard of the probable result (P01). -/
  causedByWantonRecklessAct : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section bars recovery of damages (P01): barred if the claim is against the owner or operator, the person had no authority, was injured either getting on a moving vehicle or, having boarded in motion, while riding or getting off, and the injury was not proximately caused by an intentional act with knowledge of probable serious injury or by wanton and reckless disregard.
Does NOT cover other defenses or liability otherwise. -/
-- "No person who is injured while getting on, or attempting to get on, a moving locomotive
-- or railroad car, without authority ..., or who, having gotten on a locomotive or railroad
-- car while in motion without such authority, is injured while so riding or getting off,
-- shall recover any damages from the owner or operator ... unless proximately caused by an
-- intentional act ... with knowledge that serious injury is the probable result of such act,
-- or with a wanton and reckless disregard of the probable result of such act."
-- "without authority" is applied to both limbs; the "unless" exception covers both limbs.
def recoveryStatus (c : Case) : Result :=
  let limb1 := c.injuredWhileGettingOnOrAttempting && c.vehicleMovingWhenGettingOn
  let limb2 := c.gotOnWhileInMotion && c.injuredWhileRidingOrGettingOff
  let culpable := c.causedByIntentionalActWithKnowledge || c.causedByWantonRecklessAct
  if c.claimAgainstOwnerOrOperator && !c.hadAuthority && (limb1 || limb2) && !culpable then
    Result.barred
  else
    Result.notBarredBySection

#guard recoveryStatus { claimAgainstOwnerOrOperator := true, injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := true } = Result.barred
#guard recoveryStatus { claimAgainstOwnerOrOperator := true, gotOnWhileInMotion := true, injuredWhileRidingOrGettingOff := true } = Result.barred
#guard recoveryStatus { claimAgainstOwnerOrOperator := true, hadAuthority := true, injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := true } = Result.notBarredBySection
#guard recoveryStatus { claimAgainstOwnerOrOperator := true, injuredWhileGettingOnOrAttempting := true } = Result.notBarredBySection
#guard recoveryStatus { claimAgainstOwnerOrOperator := true, gotOnWhileInMotion := true } = Result.notBarredBySection
#guard recoveryStatus { injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := true } = Result.notBarredBySection
#guard recoveryStatus { claimAgainstOwnerOrOperator := true, injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := true, causedByIntentionalActWithKnowledge := true } = Result.notBarredBySection
#guard recoveryStatus { claimAgainstOwnerOrOperator := true, injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := true, causedByWantonRecklessAct := true } = Result.notBarredBySection
#guard recoveryStatus { claimAgainstOwnerOrOperator := true, gotOnWhileInMotion := true, injuredWhileRidingOrGettingOff := true, causedByWantonRecklessAct := true } = Result.notBarredBySection
#guard recoveryStatus {} = Result.notBarredBySection

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- getting on moving train without authority (P01): first branch, no exception
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := true} == Result.barred)

-- with authority (P01): bar applies only without authority
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, hadAuthority := true, injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := true} == Result.notBarredBySection)

-- claim not against owner or operator (P01): bar is on recovery from owner or operator
#guard (recoveryStatus {claimAgainstOwnerOrOperator := false, injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := true} == Result.notBarredBySection)

-- getting on stationary train (P01): must be a moving locomotive or car
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := false} == Result.notBarredBySection)

-- boarded in motion, injured riding (P01): second branch
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, gotOnWhileInMotion := true, injuredWhileRidingOrGettingOff := true} == Result.barred)

-- boarded in motion, intentional act (P01): intentional act exception
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, gotOnWhileInMotion := true, injuredWhileRidingOrGettingOff := true, causedByIntentionalActWithKnowledge := true} == Result.notBarredBySection)

-- boarded in motion, wanton act (P01): wanton and reckless exception
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, gotOnWhileInMotion := true, injuredWhileRidingOrGettingOff := true, causedByWantonRecklessAct := true} == Result.notBarredBySection)

-- boarded while stopped, injured riding (P01): second branch requires boarding in motion
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, gotOnWhileInMotion := false, injuredWhileRidingOrGettingOff := true} == Result.notBarredBySection)

-- boarded in motion, not injured riding (P01): injury must be while riding or getting off
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, gotOnWhileInMotion := true, injuredWhileRidingOrGettingOff := false} == Result.notBarredBySection)

-- getting on moving train, wanton act (P01): exception applies to first branch too
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := true, causedByWantonRecklessAct := true} == Result.notBarredBySection)

-- getting on moving train, intentional act (P01): intentional act exception
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := true, causedByIntentionalActWithKnowledge := true} == Result.notBarredBySection)

-- both exceptions (P01): either exception suffices
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := true, causedByIntentionalActWithKnowledge := true, causedByWantonRecklessAct := true} == Result.notBarredBySection)

-- both branches (P01): barred
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, injuredWhileGettingOnOrAttempting := true, vehicleMovingWhenGettingOn := true, gotOnWhileInMotion := true, injuredWhileRidingOrGettingOff := true} == Result.barred)

-- moving train but injury not while getting on (P01): no covered injury
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, injuredWhileGettingOnOrAttempting := false, vehicleMovingWhenGettingOn := true} == Result.notBarredBySection)

-- boarded in motion with authority (P01): authority defeats bar
#guard (recoveryStatus {claimAgainstOwnerOrOperator := true, hadAuthority := true, gotOnWhileInMotion := true, injuredWhileRidingOrGettingOff := true} == Result.notBarredBySection)

end CaliforniaLaw.CIV.S1714_7
