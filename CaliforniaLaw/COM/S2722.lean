/-!
# Commercial Code § 2722

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Where a third party so deals with goods which have been identified to a contract for sale as to cause actionable injury to a party to that contract

**P02** (a) A right of action against the third party is in either party to the contract for sale who has title to or a security interest or a special property or an insurable interest in the goods; and if the goods have been destroyed or converted a right of action is also in the party who either bore the risk of loss under the contract for sale or has since the injury assumed that risk as against the o ther;

**P03** (b) If at the time of the injury the party plaintiff did not bear the risk of loss as against the other party to the contract for sale and there is no arrangement between them for disposition of the recovery, his suit or settlement is, subject to his own interest, as a fiduciary for the other party to the contract;

**P04** (c) Either party may with the consent of the
other sue for the benefit of whom it may concern.
-/

/-!
## Choices made where the text is open

- P04: does consent of the other party by itself give the suing party a right of action (I assumed yes, if the P01 conditions and party status hold)?
- P03: I required a right of action before the fiduciary rule applies; should a suit with consent under P04 also be fiduciary-governed?
- P02: "if the goods have been destroyed or converted" - I read the risk-based right as an alternative to the interest-based right, not an extra requirement.
- Whether suitIsFiduciary should be true when the plaintiff has no right of action at all (P03 speaks of "his suit or settlement" without restating who may sue).
- Whether a suit brought with the other party's consent "for the benefit of whom it may concern" (P04) is also a fiduciary suit under P03.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats the P04 consent of the other party as an independent source of a right of action. P04 can be read either as granting standing or only as allowing a suit for the benefit of whom it may concern.
- plaintiffBoreOrAssumedRisk and plaintiffBoreRiskAtInjury are independent fields. Inconsistent inputs are possible, for example bore the risk at injury = true while bore-or-assumed = false.
-/

namespace CaliforniaLaw.COM.S2722

/-- Facts about one party (the plaintiff) to a contract for sale suing a third party. -/
structure Case where
  /-- The goods were identified to the contract for sale (P01). -/
  goodsIdentified : Bool := false
  /-- A third party dealt with the goods so as to cause actionable injury to a party to the contract (P01). -/
  actionableInjury : Bool := false
  /-- The plaintiff is a party to the contract for sale (P02). -/
  plaintiffIsParty : Bool := false
  /-- The plaintiff has title to, a security interest in, a special property in, or an insurable interest in the goods (P02). -/
  plaintiffHasInterest : Bool := false
  /-- The goods have been destroyed or converted (P02). -/
  goodsDestroyedOrConverted : Bool := false
  /-- The plaintiff bore the risk of loss under the contract for sale, or has since the injury assumed that risk as against the other party (P02). -/
  plaintiffBoreOrAssumedRisk : Bool := false
  /-- At the time of the injury the plaintiff bore the risk of loss as against the other party (P03). -/
  plaintiffBoreRiskAtInjury : Bool := false
  /-- There is an arrangement between the parties for disposition of the recovery (P03). -/
  arrangementForRecovery : Bool := false
  /-- The other party consented to the plaintiff suing for the benefit of whom it may concern (P04). -/
  otherPartyConsentedToSue : Bool := false
  deriving DecidableEq, Repr

/-- Does the plaintiff have a right of action against the third party (P02, P04)? Does NOT cover amount of recovery or defenses. -/
-- "Where a third party so deals with goods which have been identified to a contract for sale
-- as to cause actionable injury to a party to that contract (a) A right of action against the
-- third party is in either party to the contract for sale who has title to or a security interest
-- or a special property or an insurable interest in the goods; and if the goods have been destroyed
-- or converted a right of action is also in the party who either bore the risk of loss under the
-- contract for sale or has since the injury assumed that risk as against the other;
-- (c) Either party may with the consent of the other sue for the benefit of whom it may concern."
-- Plainest reading: consent gives a right of action to a party (still needs P01 conditions).
def hasRightOfAction (c : Case) : Bool :=
  c.goodsIdentified && c.actionableInjury && c.plaintiffIsParty &&
  (c.plaintiffHasInterest ||
   (c.goodsDestroyedOrConverted && c.plaintiffBoreOrAssumedRisk) ||
   c.otherPartyConsentedToSue)

/-- Is the plaintiff's suit or settlement, subject to the plaintiff's own interest, held as a fiduciary for the other party to the contract (P03)? Does NOT cover how recovery is divided. -/
-- "(b) If at the time of the injury the party plaintiff did not bear the risk of loss as against
-- the other party to the contract for sale and there is no arrangement between them for disposition
-- of the recovery, his suit or settlement is, subject to his own interest, as a fiduciary for the
-- other party to the contract;"
-- Both conditions must hold ("and"). Applies only where there is a right of action.
def suitIsFiduciary (c : Case) : Bool :=
  hasRightOfAction c && !c.plaintiffBoreRiskAtInjury && !c.arrangementForRecovery

def baseCase : Case :=
  { goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true,
    plaintiffHasInterest := true }

#guard hasRightOfAction baseCase == true
#guard hasRightOfAction { baseCase with plaintiffHasInterest := false } == false
#guard hasRightOfAction { baseCase with plaintiffHasInterest := false, goodsDestroyedOrConverted := true, plaintiffBoreOrAssumedRisk := true } == true
#guard hasRightOfAction { baseCase with plaintiffHasInterest := false, goodsDestroyedOrConverted := true } == false
#guard hasRightOfAction { baseCase with plaintiffHasInterest := false, plaintiffBoreOrAssumedRisk := true } == false
#guard hasRightOfAction { baseCase with plaintiffHasInterest := false, otherPartyConsentedToSue := true } == true
#guard hasRightOfAction { baseCase with plaintiffIsParty := false } == false
#guard hasRightOfAction { baseCase with goodsIdentified := false } == false
#guard suitIsFiduciary baseCase == true
#guard suitIsFiduciary { baseCase with arrangementForRecovery := true } == false
#guard suitIsFiduciary { baseCase with plaintiffBoreRiskAtInjury := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- party with interest (P01 P02): party with title/security/special property/insurable interest
#guard (hasRightOfAction {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true, plaintiffHasInterest := true} == true)

-- party, no interest, nothing else (P02): no qualifying basis
#guard (hasRightOfAction {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true} == false)

-- destroyed, bore risk (P02): goods destroyed and plaintiff bore risk
#guard (hasRightOfAction {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true, goodsDestroyedOrConverted := true, plaintiffBoreOrAssumedRisk := true} == true)

-- destroyed, no risk, no interest (P02): risk of loss required for that basis
#guard (hasRightOfAction {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true, goodsDestroyedOrConverted := true} == false)

-- bore risk, not destroyed (P02): risk basis applies only if destroyed or converted
#guard (hasRightOfAction {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true, plaintiffBoreOrAssumedRisk := true} == false)

-- consent of other party (P04): either party may sue with consent of the other
#guard (hasRightOfAction {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true, otherPartyConsentedToSue := true} == true)

-- goods not identified (P01): goods must be identified to the contract
#guard (hasRightOfAction {goodsIdentified := false, actionableInjury := true, plaintiffIsParty := true, plaintiffHasInterest := true} == false)

-- no actionable injury (P01): requires actionable injury
#guard (hasRightOfAction {goodsIdentified := true, actionableInjury := false, plaintiffIsParty := true, plaintiffHasInterest := true} == false)

-- not a party (P02): must be a party to the contract
#guard (hasRightOfAction {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := false, plaintiffHasInterest := true} == false)

-- fiduciary: no risk at injury, no arrangement (P03): suit is as fiduciary for the other party
#guard (suitIsFiduciary {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true, plaintiffHasInterest := true, plaintiffBoreRiskAtInjury := false, arrangementForRecovery := false} == true)

-- bore risk at injury (P03): bore the risk at time of injury
#guard (suitIsFiduciary {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true, plaintiffHasInterest := true, plaintiffBoreRiskAtInjury := true} == false)

-- arrangement exists (P03): arrangement for disposition of recovery
#guard (suitIsFiduciary {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true, plaintiffHasInterest := true, arrangementForRecovery := true} == false)

-- risk assumed after injury only (P02 P03): P03 looks at risk at the time of injury
#guard (suitIsFiduciary {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true, plaintiffHasInterest := true, plaintiffBoreOrAssumedRisk := true, plaintiffBoreRiskAtInjury := false} == true)

-- destroyed, risk at injury, not fiduciary (P02 P03): plaintiff bore risk at injury
#guard (suitIsFiduciary {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true, goodsDestroyedOrConverted := true, plaintiffBoreOrAssumedRisk := true, plaintiffBoreRiskAtInjury := true} == false)

-- destroyed, risk assumed after injury, right (P02): assumed risk since the injury counts
#guard (hasRightOfAction {goodsIdentified := true, actionableInjury := true, plaintiffIsParty := true, goodsDestroyedOrConverted := true, plaintiffBoreOrAssumedRisk := true, plaintiffBoreRiskAtInjury := false} == true)

end CaliforniaLaw.COM.S2722
