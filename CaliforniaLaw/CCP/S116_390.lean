/-!
# Code of Civil Procedure § 116.390

Status: **passed**

## The law

Stats. 2006, Ch. 167, Sec. 5 (AB 2618, 2005-06 session). In force from 2007-01-01.

**P01** (a) If a defendant has a claim against a plaintiff that exceeds the jurisdictional limits stated in Sections 116.220, 116.221, and 116.231, and the claim relates to the contract, transaction, matter, or event which is the subject of the plaintiff’s claim, the defendant may commence an action against the plaintiff in a court of competent jurisdiction and request the small claims court to transfer the small claims action to that court.

**P02** (b) The defendant may make the request
by filing with the small claims court in which the plaintiff commenced the action, at or before the time set for the hearing of that action, a declaration stating the facts concerning the defendant’s action against the plaintiff with a true copy of the complaint so filed by the defendant against the plaintiff.

**P03** The defendant shall cause a copy of the declaration and complaint to be personally delivered to the plaintiff at or before the time set for the hearing of the small claims action.

**P04** (c) In ruling on a motion to transfer, the small claims court may do any of the following: (1) render judgment on the small claims case prior to the transfer; (2) not render judgment and transfer the small claims case; (3) refuse to transfer the small claims case on the grounds that the ends of justice would not be served.

**P05** If the small claims action is transferred prior to judgment, both actions shall be tried together in the transferee court.

**P06** (d) When the small claims court orders the action transferred, it shall transmit all files and papers to the transferee court.

**P07** (e) The plaintiff in the small claims action shall not be required to pay to the clerk of the transferee court any transmittal, appearance, or filing fee unless the plaintiff appears in the transferee court, in which event the plaintiff shall be required to pay the filing fee and any other fee required of a defendant in the transferee court.

**P08** However, if the transferee court rules against the plaintiff in the action filed in that court, the court may award to the defendant in that action the costs incurred as a consequence of the transfer, including attorney’s fees and filing fees.
-/

/-!
## Choices made where the text is open

- Whether the small claims court actually transfers, renders judgment first, or refuses on the ends of justice (P04) is left to the court; not modelled.
- Header gap: there is no field saying the transfer was ordered. plaintiffMustPayTransfereeFees and courtMayAwardTransferCosts assume a transfer happened; I did not tie them to transferRequestProper.
- "At or before the time set for the hearing" for filing and delivery: the header gives one yes/no each, so late filing is simply false.
- The defendant's later costs award under P08 is "the defendant in that action"; I assumed that is the same person who requested transfer.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires defendantCommencedAction as a condition of a proper request. P01 and P02 assume the defendant has filed a complaint, so this is a fair reading.
- The P04 discretionary options, P05 joint trial and P06 transmittal of files are not modelled. P08 is modelled only as permission, which matches 'may'.
-/

namespace CaliforniaLaw.CCP.S116_390

/-- A defendant's request to transfer a small claims action (CCP 116.390). -/
structure Case where
  /-- True if the defendant's claim against the plaintiff exceeds the jurisdictional limits in Sections 116.220, 116.221, and 116.231 (P01). -/
  claimExceedsLimits : Bool := false
  /-- True if the defendant's claim relates to the contract, transaction, matter, or event that is the subject of the plaintiff's claim (P01). -/
  claimRelatesToSameSubject : Bool := false
  /-- True if the defendant has commenced an action against the plaintiff in a court of competent jurisdiction (P01). -/
  defendantCommencedAction : Bool := false
  /-- True if the defendant filed, in the small claims court, at or before the time set for hearing, a declaration of facts with a true copy of the defendant's complaint (P02). -/
  declarationAndComplaintFiledByHearing : Bool := false
  /-- True if a copy of the declaration and complaint was personally delivered to the plaintiff at or before the time set for hearing (P03). -/
  personallyDeliveredByHearing : Bool := false
  /-- True if the plaintiff appears in the transferee court (P07). -/
  plaintiffAppearsInTransfereeCourt : Bool := false
  /-- True if the transferee court rules against the plaintiff in the action filed there (P08). -/
  transfereeCourtRulesAgainstPlaintiff : Bool := false
  deriving DecidableEq, Repr

/-- True if the defendant has satisfied the conditions of subdivisions (a) and (b) to request transfer (P01-P03). Does NOT cover whether the small claims court grants transfer (P04, a discretionary ruling). -/
-- "(a) If a defendant has a claim against a plaintiff that exceeds the jurisdictional limits ..., and
-- the claim relates to the contract, transaction, matter, or event which is the subject of the
-- plaintiff's claim, the defendant may commence an action against the plaintiff in a court of
-- competent jurisdiction and request the small claims court to transfer ..."
-- "(b) ... by filing with the small claims court ..., at or before the time set for the hearing ...,
-- a declaration ... with a true copy of the complaint" and "shall cause a copy of the declaration and
-- complaint to be personally delivered to the plaintiff at or before the time set for the hearing"
-- All of these are required together.
def transferRequestProper (c : Case) : Bool :=
  c.claimExceedsLimits && c.claimRelatesToSameSubject && c.defendantCommencedAction &&
    c.declarationAndComplaintFiledByHearing && c.personallyDeliveredByHearing

/-- True if the plaintiff must pay the transferee court's filing fee and other fees required of a defendant (P07). False if no transmittal, appearance, or filing fee is required. -/
-- "The plaintiff in the small claims action shall not be required to pay to the clerk of the
-- transferee court any transmittal, appearance, or filing fee unless the plaintiff appears in the
-- transferee court, in which event the plaintiff shall be required to pay the filing fee and any
-- other fee required of a defendant in the transferee court."
def plaintiffMustPayTransfereeFees (c : Case) : Bool :=
  c.plaintiffAppearsInTransfereeCourt

/-- True if the transferee court is permitted (not required) to award the defendant costs incurred because of the transfer, including attorney's fees and filing fees (P08). Does NOT cover the amount. -/
-- "if the transferee court rules against the plaintiff in the action filed in that court, the court
-- may award to the defendant in that action the costs incurred as a consequence of the transfer,
-- including attorney's fees and filing fees."
def courtMayAwardTransferCosts (c : Case) : Bool :=
  c.transfereeCourtRulesAgainstPlaintiff

-- Tests
#guard transferRequestProper { claimExceedsLimits := true, claimRelatesToSameSubject := true, defendantCommencedAction := true, declarationAndComplaintFiledByHearing := true, personallyDeliveredByHearing := true } == true
#guard transferRequestProper { claimExceedsLimits := false, claimRelatesToSameSubject := true, defendantCommencedAction := true, declarationAndComplaintFiledByHearing := true, personallyDeliveredByHearing := true } == false
#guard transferRequestProper { claimExceedsLimits := true, claimRelatesToSameSubject := false, defendantCommencedAction := true, declarationAndComplaintFiledByHearing := true, personallyDeliveredByHearing := true } == false
#guard transferRequestProper { claimExceedsLimits := true, claimRelatesToSameSubject := true, defendantCommencedAction := false, declarationAndComplaintFiledByHearing := true, personallyDeliveredByHearing := true } == false
#guard transferRequestProper { claimExceedsLimits := true, claimRelatesToSameSubject := true, defendantCommencedAction := true, declarationAndComplaintFiledByHearing := false, personallyDeliveredByHearing := true } == false
#guard transferRequestProper { claimExceedsLimits := true, claimRelatesToSameSubject := true, defendantCommencedAction := true, declarationAndComplaintFiledByHearing := true, personallyDeliveredByHearing := false } == false
#guard transferRequestProper {} == false
#guard plaintiffMustPayTransfereeFees { plaintiffAppearsInTransfereeCourt := true } == true
#guard plaintiffMustPayTransfereeFees {} == false
#guard courtMayAwardTransferCosts { transfereeCourtRulesAgainstPlaintiff := true } == true
#guard courtMayAwardTransferCosts {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01 P02 P03): every condition of (a) and (b) satisfied
#guard (transferRequestProper {claimExceedsLimits := true, claimRelatesToSameSubject := true, defendantCommencedAction := true, declarationAndComplaintFiledByHearing := true, personallyDeliveredByHearing := true} == true)

-- claim within limits (P01): claim must exceed limits
#guard (transferRequestProper {claimExceedsLimits := false, claimRelatesToSameSubject := true, defendantCommencedAction := true, declarationAndComplaintFiledByHearing := true, personallyDeliveredByHearing := true} == false)

-- unrelated claim (P01): claim must relate to same subject
#guard (transferRequestProper {claimExceedsLimits := true, claimRelatesToSameSubject := false, defendantCommencedAction := true, declarationAndComplaintFiledByHearing := true, personallyDeliveredByHearing := true} == false)

-- no action commenced (P01): defendant must commence action
#guard (transferRequestProper {claimExceedsLimits := true, claimRelatesToSameSubject := true, defendantCommencedAction := false, declarationAndComplaintFiledByHearing := true, personallyDeliveredByHearing := true} == false)

-- declaration not filed by hearing (P02): request made by filing declaration
#guard (transferRequestProper {claimExceedsLimits := true, claimRelatesToSameSubject := true, defendantCommencedAction := true, declarationAndComplaintFiledByHearing := false, personallyDeliveredByHearing := true} == false)

-- not personally delivered (P03): shall cause personal delivery
#guard (transferRequestProper {claimExceedsLimits := true, claimRelatesToSameSubject := true, defendantCommencedAction := true, declarationAndComplaintFiledByHearing := true, personallyDeliveredByHearing := false} == false)

-- nothing done (P01): no conditions met
#guard (transferRequestProper {} == false)

-- plaintiff appears: pays fees (P07): if plaintiff appears, must pay filing fee
#guard (plaintiffMustPayTransfereeFees {plaintiffAppearsInTransfereeCourt := true} == true)

-- plaintiff does not appear: no fees (P07): not required to pay unless appears
#guard (plaintiffMustPayTransfereeFees {plaintiffAppearsInTransfereeCourt := false} == false)

-- rules against plaintiff: may award costs (P08): court may award costs if rules against plaintiff
#guard (courtMayAwardTransferCosts {plaintiffAppearsInTransfereeCourt := true, transfereeCourtRulesAgainstPlaintiff := true} == true)

-- rules against non-appearing plaintiff (P08): only condition is ruling against plaintiff
#guard (courtMayAwardTransferCosts {plaintiffAppearsInTransfereeCourt := false, transfereeCourtRulesAgainstPlaintiff := true} == true)

-- does not rule against plaintiff (P08): power arises only on ruling against plaintiff
#guard (courtMayAwardTransferCosts {plaintiffAppearsInTransfereeCourt := true, transfereeCourtRulesAgainstPlaintiff := false} == false)

end CaliforniaLaw.CCP.S116_390
