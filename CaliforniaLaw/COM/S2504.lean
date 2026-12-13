/-!
# Commercial Code § 2504

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Where the seller is required or authorized to send the goods to the buyer and the contract does not require him to deliver them at a particular destination, then unless otherwise agreed he must

**P02** (a) Put the goods in the possession of such a carrier and make such a contract for their transportation as may be reasonable having regard to the nature of the goods and other circumstances of the case; and

**P03** (b) Obtain and promptly deliver or tender in due form any document
necessary to enable the buyer to obtain possession of the goods or otherwise required by the agreement or by usage of trade; and

**P04** (c) Promptly notify the buyer of the shipment.

**P05** Failure to notify the buyer under paragraph (c) or to make a proper contract under paragraph (a) is a ground for rejection only if material delay or loss ensues.
-/

/-!
## Choices made where the text is open

- "Proper contract under paragraph (a)": I read it as the transport contract being reasonable; never giving any carrier the goods is treated as not limited by P05, as the header says.
- Whether delay or loss must be caused by the specific failure is not modelled; the header gives one flag, materialDelayOrLoss.
- Whether "unless otherwise agreed" can displace each duty separately is read as yes, per the header's three flags.
-/

/-!
## Points a checker marked as unclear or missing

- when a P05-limited failure without loss occurs together with an unlimited failure, the code returns notLimitedBySection rather than noGround; a fair way to report a mixed case.
- materialDelayOrLoss is a single flag; it cannot say which failure caused the delay or loss. If an unlimited failure (e.g. documents) caused the loss and a separate notice failure caused nothing, the code still returns `ground` for the notice failure.
-/

namespace CaliforniaLaw.COM.S2504

/-- Result of asking whether the buyer may reject for the seller's shipping failures (P05). -/
inductive RejectionResult where
  /-- This section's duties do not apply (seller not to send, destination required, or all duties displaced by agreement). -/
  | dutiesNotApplicable
  /-- The seller breached no duty of P02-P04. -/
  | noFailure
  /-- Only failures limited by P05 occurred, and no material delay or loss ensued: no ground for rejection. -/
  | noGround
  /-- A failure limited by P05 occurred and material delay or loss ensued: ground for rejection. -/
  | ground
  /-- Only failures not limited by P05 occurred (carrier never given the goods, or documents not delivered); this section neither grants nor denies rejection. -/
  | notLimitedBySection
  deriving DecidableEq, Repr

/-- Facts about a seller's shipment under a contract (COM 2504). -/
structure Case where
  /-- The seller is required or authorized to send the goods to the buyer (P01). -/
  sellerToSend : Bool := true
  /-- The contract requires delivery at a particular destination (P01). If true, the duties do not apply. -/
  destinationRequired : Bool := false
  /-- The parties agreed otherwise about the duty to ship with a carrier and make a transport contract (P02, "unless otherwise agreed"). -/
  carrierDutyAgreedOtherwise : Bool := false
  /-- The parties agreed otherwise about the duty to obtain and deliver documents (P03). -/
  documentsDutyAgreedOtherwise : Bool := false
  /-- The parties agreed otherwise about the duty to notify the buyer of shipment (P04). -/
  noticeDutyAgreedOtherwise : Bool := false
  /-- The seller put the goods in the possession of a carrier (P02). -/
  goodsGivenToCarrier : Bool := true
  /-- The transport contract the seller made was reasonable given the nature of the goods and other circumstances (P02). Ignored if no carrier was given the goods. -/
  transportContractReasonable : Bool := true
  /-- The seller obtained and promptly delivered or tendered, in due form, all documents needed by the buyer or required by agreement or trade usage (P03). -/
  documentsDelivered : Bool := true
  /-- The seller promptly notified the buyer of the shipment (P04). -/
  buyerNotified : Bool := true
  /-- Material delay or loss ensued from the seller's failure (P05). -/
  materialDelayOrLoss : Bool := false
  deriving DecidableEq, Repr

/-- Whether the buyer has a ground for rejection arising from the shipping duties, as a RejectionResult. Each duty applies only if not displaced by agreement. P05 limits only failure to notify (P04) and failure to make a proper transport contract (P02, contract unreasonable); those give a ground only if material delay or loss ensued. Failure to give any carrier the goods, and failure to deliver documents, are not limited by P05 (notLimitedBySection). If both kinds occurred, a P05-limited failure with material loss gives `ground`; otherwise `notLimitedBySection`. Does NOT cover rejection grounds from other sections. -/
-- P01: "Where the seller is required or authorized to send the goods to the buyer and the contract
-- does not require him to deliver them at a particular destination, then unless otherwise agreed he must"
-- P02: "(a) Put the goods in the possession of such a carrier and make such a contract for their
-- transportation as may be reasonable ..."
-- P03: "(b) Obtain and promptly deliver or tender in due form any document necessary ..."
-- P04: "(c) Promptly notify the buyer of the shipment."
-- P05: "Failure to notify the buyer under paragraph (c) or to make a proper contract under paragraph (a)
-- is a ground for rejection only if material delay or loss ensues."
def rejectionGround (c : Case) : RejectionResult :=
  let carrierFail := !c.carrierDutyAgreedOtherwise && !c.goodsGivenToCarrier
  let contractFail := !c.carrierDutyAgreedOtherwise && c.goodsGivenToCarrier && !c.transportContractReasonable
  let docFail := !c.documentsDutyAgreedOtherwise && !c.documentsDelivered
  let noticeFail := !c.noticeDutyAgreedOtherwise && !c.buyerNotified
  let limited := contractFail || noticeFail
  let unlimited := carrierFail || docFail
  if !c.sellerToSend || c.destinationRequired
      || (c.carrierDutyAgreedOtherwise && c.documentsDutyAgreedOtherwise && c.noticeDutyAgreedOtherwise)
  then RejectionResult.dutiesNotApplicable
  else if !limited && !unlimited then RejectionResult.noFailure
  else if limited && c.materialDelayOrLoss then RejectionResult.ground
  else if unlimited then RejectionResult.notLimitedBySection
  else RejectionResult.noGround

#guard rejectionGround {} == RejectionResult.noFailure
#guard rejectionGround { sellerToSend := false } == RejectionResult.dutiesNotApplicable
#guard rejectionGround { destinationRequired := true, buyerNotified := false } == RejectionResult.dutiesNotApplicable
#guard rejectionGround { carrierDutyAgreedOtherwise := true, documentsDutyAgreedOtherwise := true, noticeDutyAgreedOtherwise := true } == RejectionResult.dutiesNotApplicable
#guard rejectionGround { buyerNotified := false } == RejectionResult.noGround
#guard rejectionGround { buyerNotified := false, materialDelayOrLoss := true } == RejectionResult.ground
#guard rejectionGround { transportContractReasonable := false } == RejectionResult.noGround
#guard rejectionGround { transportContractReasonable := false, materialDelayOrLoss := true } == RejectionResult.ground
#guard rejectionGround { goodsGivenToCarrier := false, materialDelayOrLoss := true } == RejectionResult.notLimitedBySection
#guard rejectionGround { documentsDelivered := false } == RejectionResult.notLimitedBySection
#guard rejectionGround { documentsDelivered := false, buyerNotified := false, materialDelayOrLoss := true } == RejectionResult.ground
#guard rejectionGround { documentsDelivered := false, buyerNotified := false } == RejectionResult.notLimitedBySection
#guard rejectionGround { noticeDutyAgreedOtherwise := true, buyerNotified := false, materialDelayOrLoss := true } == RejectionResult.noFailure
#guard rejectionGround { carrierDutyAgreedOtherwise := true, goodsGivenToCarrier := false } == RejectionResult.noFailure

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all duties done (P01 P02 P03 P04): no failure
#guard (decide (rejectionGround {} = RejectionResult.noFailure))

-- seller not to send (P01): section applies only where seller is to send
#guard (decide (rejectionGround {sellerToSend := false, buyerNotified := false, materialDelayOrLoss := true} = RejectionResult.dutiesNotApplicable))

-- destination contract (P01): contract requires delivery at destination
#guard (decide (rejectionGround {destinationRequired := true, buyerNotified := false} = RejectionResult.dutiesNotApplicable))

-- all duties agreed otherwise (P01): unless otherwise agreed
#guard (decide (rejectionGround {carrierDutyAgreedOtherwise := true, documentsDutyAgreedOtherwise := true, noticeDutyAgreedOtherwise := true, buyerNotified := false, documentsDelivered := false} = RejectionResult.dutiesNotApplicable))

-- no notice, no material loss (P04 P05): ground only if material delay or loss ensues
#guard (decide (rejectionGround {buyerNotified := false} = RejectionResult.noGround))

-- no notice, material loss (P04 P05): material delay or loss ensued
#guard (decide (rejectionGround {buyerNotified := false, materialDelayOrLoss := true} = RejectionResult.ground))

-- unreasonable contract, no loss (P02 P05): P05 limit
#guard (decide (rejectionGround {transportContractReasonable := false} = RejectionResult.noGround))

-- unreasonable contract, material loss (P02 P05): P05 ground
#guard (decide (rejectionGround {transportContractReasonable := false, materialDelayOrLoss := true} = RejectionResult.ground))

-- goods not given to carrier (P02 P05): P05 does not limit this failure
#guard (decide (rejectionGround {goodsGivenToCarrier := false} = RejectionResult.notLimitedBySection))

-- goods not given to carrier, contract flag false, loss (P02 P05): contract flag ignored with no carrier
#guard (decide (rejectionGround {goodsGivenToCarrier := false, transportContractReasonable := false, materialDelayOrLoss := true} = RejectionResult.notLimitedBySection))

-- documents not delivered (P03 P05): not limited by P05
#guard (decide (rejectionGround {documentsDelivered := false} = RejectionResult.notLimitedBySection))

-- no notice and no documents, loss (P03 P04 P05): limited failure with material loss gives ground
#guard (decide (rejectionGround {documentsDelivered := false, buyerNotified := false, materialDelayOrLoss := true} = RejectionResult.ground))

-- no notice and no documents, no loss (P03 P04 P05): both kinds, no material loss
#guard (decide (rejectionGround {documentsDelivered := false, buyerNotified := false} = RejectionResult.notLimitedBySection))

-- notice duty agreed away (P01 P04): duty displaced by agreement
#guard (decide (rejectionGround {noticeDutyAgreedOtherwise := true, buyerNotified := false, materialDelayOrLoss := true} = RejectionResult.noFailure))

-- documents duty agreed away (P01 P03): duty displaced
#guard (decide (rejectionGround {documentsDutyAgreedOtherwise := true, documentsDelivered := false} = RejectionResult.noFailure))

-- carrier duty agreed away (P01 P02): duty displaced
#guard (decide (rejectionGround {carrierDutyAgreedOtherwise := true, goodsGivenToCarrier := false} = RejectionResult.noFailure))

-- material loss without failure (P05): no duty breached
#guard (decide (rejectionGround {materialDelayOrLoss := true} = RejectionResult.noFailure))

end CaliforniaLaw.COM.S2504
