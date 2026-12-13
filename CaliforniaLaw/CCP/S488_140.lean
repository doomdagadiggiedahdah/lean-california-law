/-!
# Code of Civil Procedure § 488.140

Status: **passed**

## The law

Stats. 1983, Ch. 155, Sec. 5.5. In force from 1983-07-01.

**P01** (a) The levying officer or registered process server is not liable for actions taken in conformance with the provisions of this title, including actions taken in conformance with the provisions of this title in reliance on information contained in the written instructions of the plaintiff except to the extent the levying officer or registered process server has actual knowledge that the information is incorrect.

**P02** Nothing in this subdivision limits any liability the plaintiff may have if the levying officer or registered process server acts on the basis of incorrect information given in the written
instructions.

**P03** (b) Unless the levying officer is negligent in the care or handling of the property, the levying officer is not liable to either the plaintiff or the defendant for loss by fire, theft, injury, or damage of any kind to personal property while (1) in the possession of the levying officer either in a warehouse or other storage place or in the custody of a keeper or (2) in transit to or from a warehouse or other storage place.
-/

/-!
## Choices made where the text is open

- P01: "except to the extent" actual knowledge exists suggests partial protection; the yes/no result treats knowledge of incorrect relied-on information as removing protection entirely.
- P01: if the actor had actual knowledge but did not rely on the plaintiff's information, I still treated the action as protected (if it conformed to the title).
- P03: "negligent in the care or handling" is a court's finding, taken as the header's yes/no fact.
- Conforming action where the actor knew information in the plaintiff's written instructions was incorrect but did not rely on it: P01's "except to the extent ... has actual knowledge" may attach only to the reliance clause or to the whole protection.
-/

/-!
## Points a checker marked as unclear or missing

- P01's 'except to the extent' the actor has actual knowledge is reduced to all-or-nothing. Partial immunity cannot be expressed in a yes/no output.
-/

namespace CaliforniaLaw.CCP.S488_140

/-- Facts about one act or loss involving a levying officer or registered process server (CCP 488.140). -/
structure Case where
  /-- P01, P03: the actor is a levying officer (false = registered process server). Subdivision (b) covers only levying officers. -/
  actorIsLevyingOfficer : Bool := true
  /-- P01: the action taken was in conformance with the provisions of this title. -/
  actionConformedToTitle : Bool := false
  /-- P01: the action was taken in reliance on information in the plaintiff's written instructions. -/
  reliedOnPlaintiffWrittenInstructions : Bool := false
  /-- P01: the officer or process server had actual knowledge that the information relied on was incorrect. -/
  hadActualKnowledgeInfoIncorrect : Bool := false
  /-- P03: the loss is a loss by fire, theft, injury, or damage of any kind to personal property. -/
  lossIsToPersonalProperty : Bool := false
  /-- P03: at the time of loss the property was in the officer's possession in a warehouse or other storage place, or in the custody of a keeper. -/
  inStorageOrKeeperCustody : Bool := false
  /-- P03: at the time of loss the property was in transit to or from a warehouse or other storage place. -/
  inTransitToOrFromStorage : Bool := false
  /-- P03: the levying officer was negligent in the care or handling of the property (one yes/no for a court's finding). -/
  officerNegligent : Bool := false
  deriving DecidableEq, Repr

/-- 1 if this section protects the levying officer or process server from liability for the action (P01): the action conformed to the title and it is not the case that the action relied on plaintiff's information the actor actually knew was incorrect; 0 otherwise. Does NOT cover the plaintiff's own liability for incorrect instructions (P02) or liability under other law. -/
/- "The levying officer or registered process server is not liable for actions taken in conformance with the provisions of this title, including actions taken in conformance with the provisions of this title in reliance on information contained in the written instructions of the plaintiff except to the extent the levying officer or registered process server has actual knowledge that the information is incorrect."
   "except to the extent" is read as all-or-nothing for the yes/no result. -/
def protectedFromLiabilityForAction (c : Case) : Nat :=
  if c.actionConformedToTitle
      && !(c.reliedOnPlaintiffWrittenInstructions && c.hadActualKnowledgeInfoIncorrect)
  then 1 else 0

/-- 1 if this section protects the levying officer from liability to plaintiff and defendant for the property loss (P03): actor is a levying officer, loss is to personal property, the property was in storage/keeper custody or in transit, and the officer was not negligent; 0 otherwise. Does not cover liability for other kinds of loss. -/
/- "Unless the levying officer is negligent in the care or handling of the property, the levying officer is not liable to either the plaintiff or the defendant for loss by fire, theft, injury, or damage of any kind to personal property while (1) in the possession of the levying officer either in a warehouse or other storage place or in the custody of a keeper or (2) in transit to or from a warehouse or other storage place." -/
def protectedFromLiabilityForPropertyLoss (c : Case) : Nat :=
  if c.actorIsLevyingOfficer && c.lossIsToPersonalProperty
      && (c.inStorageOrKeeperCustody || c.inTransitToOrFromStorage)
      && !c.officerNegligent
  then 1 else 0

#guard protectedFromLiabilityForAction { actionConformedToTitle := true } == 1
#guard protectedFromLiabilityForAction {} == 0
#guard protectedFromLiabilityForAction { actionConformedToTitle := true, reliedOnPlaintiffWrittenInstructions := true } == 1
#guard protectedFromLiabilityForAction { actionConformedToTitle := true, reliedOnPlaintiffWrittenInstructions := true, hadActualKnowledgeInfoIncorrect := true } == 0
#guard protectedFromLiabilityForAction { actorIsLevyingOfficer := false, actionConformedToTitle := true } == 1
#guard protectedFromLiabilityForAction { reliedOnPlaintiffWrittenInstructions := true } == 0
#guard protectedFromLiabilityForPropertyLoss { lossIsToPersonalProperty := true, inStorageOrKeeperCustody := true } == 1
#guard protectedFromLiabilityForPropertyLoss { lossIsToPersonalProperty := true, inTransitToOrFromStorage := true } == 1
#guard protectedFromLiabilityForPropertyLoss { lossIsToPersonalProperty := true, inStorageOrKeeperCustody := true, officerNegligent := true } == 0
#guard protectedFromLiabilityForPropertyLoss { lossIsToPersonalProperty := true } == 0
#guard protectedFromLiabilityForPropertyLoss { inStorageOrKeeperCustody := true } == 0
#guard protectedFromLiabilityForPropertyLoss { actorIsLevyingOfficer := false, lossIsToPersonalProperty := true, inStorageOrKeeperCustody := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- conforming action, no reliance (P01): not liable for conforming actions
#guard (protectedFromLiabilityForAction { actionConformedToTitle := true } == 1)

-- reliance without knowledge (P01): reliance on instructions protected
#guard (protectedFromLiabilityForAction { actionConformedToTitle := true, reliedOnPlaintiffWrittenInstructions := true, hadActualKnowledgeInfoIncorrect := false } == 1)

-- reliance with actual knowledge (P01): except actual knowledge
#guard (protectedFromLiabilityForAction { actionConformedToTitle := true, reliedOnPlaintiffWrittenInstructions := true, hadActualKnowledgeInfoIncorrect := true } == 0)

-- nonconforming action (P01): only conforming actions
#guard (protectedFromLiabilityForAction { actionConformedToTitle := false } == 0)

-- nonconforming, reliance without knowledge (P01): must conform to title
#guard (protectedFromLiabilityForAction { actionConformedToTitle := false, reliedOnPlaintiffWrittenInstructions := true } == 0)

-- process server, reliance without knowledge (P01): (a) covers registered process servers
#guard (protectedFromLiabilityForAction { actorIsLevyingOfficer := false, actionConformedToTitle := true, reliedOnPlaintiffWrittenInstructions := true } == 1)

-- process server, reliance with knowledge (P01): except actual knowledge
#guard (protectedFromLiabilityForAction { actorIsLevyingOfficer := false, actionConformedToTitle := true, reliedOnPlaintiffWrittenInstructions := true, hadActualKnowledgeInfoIncorrect := true } == 0)

-- property in storage, not negligent (P03): (b)(1)
#guard (protectedFromLiabilityForPropertyLoss { lossIsToPersonalProperty := true, inStorageOrKeeperCustody := true } == 1)

-- property in transit, not negligent (P03): (b)(2)
#guard (protectedFromLiabilityForPropertyLoss { lossIsToPersonalProperty := true, inTransitToOrFromStorage := true } == 1)

-- property in storage, negligent (P03): unless negligent
#guard (protectedFromLiabilityForPropertyLoss { lossIsToPersonalProperty := true, inStorageOrKeeperCustody := true, officerNegligent := true } == 0)

-- property in transit, negligent (P03): unless negligent
#guard (protectedFromLiabilityForPropertyLoss { lossIsToPersonalProperty := true, inTransitToOrFromStorage := true, officerNegligent := true } == 0)

-- process server, property in storage (P03): (b) covers only levying officer
#guard (protectedFromLiabilityForPropertyLoss { actorIsLevyingOfficer := false, lossIsToPersonalProperty := true, inStorageOrKeeperCustody := true } == 0)

-- neither storage nor transit (P03): not in storage, keeper custody, or transit
#guard (protectedFromLiabilityForPropertyLoss { lossIsToPersonalProperty := true } == 0)

-- not personal property (P03): (b) covers personal property
#guard (protectedFromLiabilityForPropertyLoss { lossIsToPersonalProperty := false, inStorageOrKeeperCustody := true } == 0)

end CaliforniaLaw.CCP.S488_140
