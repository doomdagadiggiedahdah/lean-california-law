/-!
# Civil Code § 1584.5

Status: **passed**

## The law

Stats. 1985, Ch. 80, Sec. 1. In force from between 1985-01-01 and 1987-01-01 (exact day not in files).

**P01** No person, firm, partnership, association, or corporation, or agent or employee thereof, shall, in any manner, or by any means, offer for sale goods, wares, merchandise, or services, where the offer includes the voluntary and unsolicited sending or providing of goods, wares, merchandise, or services not actually ordered or requested by the recipient, either orally or in writing.

**P02** The receipt of any goods, wares, merchandise, or services shall for all purposes be deemed an unconditional gift to the recipient who may use or dispose of the goods, wares, merchandise, or services in any manner he or she sees fit without any obligation on his or her part to
the sender or provider.

**P03** If, after any receipt deemed to be an unconditional gift under this section, the sender or provider continues to send bill statements or requests for payment with respect to the gift, an action may be brought by the recipient to enjoin the conduct, in which action there may also be awarded reasonable attorney’s fees and costs to the prevailing party.

**P04** For the purposes of this section and limited to merchandise or services offered for sale through the mails, the “voluntary and unsolicited sending or providing of goods, wares, merchandise, or services not actually ordered or requested by the recipient, either orally or in writing,” includes any merchandise or services selected by the company and offered to the consumer which will be mailed to him or her for sale or on approval or provided to him or her unless he or she exercises an option to reject the offer of sale or receipt on approval.

**P05** Merchandise
or services selected by the seller and offered for sale on a periodic basis must be affirmatively ordered by a statement or card signed by the consumer as to each periodic offer of merchandise or services.

**P06** This paragraph shall not apply to any of the following:

**P07** (a) Contractual plans or arrangements complying with this subdivision under which the seller periodically provides the consumer with a form or announcement card which the consumer may use to instruct the seller not to ship the offered merchandise.

**P08** Any instructions not to ship merchandise included on the form or card shall be printed in type as large as all other instructions and terms stated on the form or card.

**P09** The form or card shall specify a date by which it shall be mailed by the consumer (the “mailing date”) or received by the seller (the “return date”) to prevent shipment of the offered merchandise.

**P10** The seller shall mail the form or card either at least 25 days prior to the return
date or at least 20 days prior to the mailing date, or provide a mailing date of at least 10 days after receipt by the consumer, except that whichever system the seller chooses for mailing the form or card, the system must be calculated to afford the consumer at least 10 days in which to mail his or her form or card.

**P11** The form or card shall be preaddressed to the seller so that it may serve as a postal reply card or, alternatively, the form or card shall be accompanied by a return envelope addressed to seller.

**P12** Upon the membership contract or application form or on the same page and immediately adjacent to the contract or form, and in clear and conspicuous language, there shall be disclosed the material terms of the plan or arrangement including all of the following:

**P13** (1) That aspect of the plan under which the subscriber must notify the seller, in the manner provided for by the seller, if he or she does not wish to purchase or receive the
selection.

**P14** (2) Any obligation assumed by the subscriber to purchase a minimum quantity of merchandise.

**P15** (3) The right of a contract-complete subscriber to cancel his or her membership at any time.

**P16** (4) Whether billing charges will include an amount for postage and handling.

**P17** (b) Other contractual plans or arrangements not covered under subdivision (a), such as continuity plans, subscription arrangements, standing order arrangements, supplements and series arrangements under which the seller periodically ships merchandise to a consumer who has consented in advance to receive the merchandise on a periodic basis.
-/

/-!
## Choices made where the text is open

- P05 (periodic offers must be affirmatively ordered by a signed card) is read as part of the mail-only rule of P04, and a signed order for each periodic offer is read as removing the P04 "unless he or she rejects" deeming. The text does not say if P05 applies outside the mails.
- P06 says "This paragraph shall not apply to": it is read as exempting the mail negative-option rule (P04-P05). The rule also lets an exempt plan escape the base P01 ban, which the text may not intend. A person should confirm.
- The section calls the exemption (a) "complying with this subdivision" and (b) "not covered under subdivision (a)". Plan (b) is exempt on advance consent alone, with no further conditions.
- P10 timing: the three named systems plus the 10-day minimum are both required; "other" never complies. The days afforded is a given fact, not computed.
- P15 refers to a "contract-complete subscriber"; it is taken as just a required disclosure item.
- The attorney's-fees award in P03 is not modelled.
- Whether the P06 exemptions ("This paragraph shall not apply") remove the basic P01 prohibition for goods that were not actually ordered, or only the mail negative-option rule of P04-P05.
- Whether P05 (signed order for each periodic offer) applies to periodic offers not made through the mails, and whether a seller-selected periodic offer with a signed order for each offer is still a prohibited negative-option sending.
- Card plan with periodicOffer and no signed order for each offer but otherwise fully compliant: whether P05 still bites once the P06 exemption applies.
- Whether "afford the consumer at least 10 days" is checked only through daysAffordedToConsumer or also against the 25/20-day mailing lead times themselves.
-/

/-!
## Points a checker marked as unclear or missing

- P06 says 'This paragraph shall not apply', which literally exempts only the P04-P05 negative-option rule. The code lets an exempt plan override P01 entirely. For card plans that is the only way the exemption has effect, so it is a fair reading.
- The code limits P05 to mail offers (throughMails). P05 is a separate sentence from P04's 'limited to merchandise or services offered for sale through the mails', so this is a fair but contestable reading.
- P05 applies only to merchandise 'selected by the seller' and offered periodically. The facts have no stand-alone 'seller selected' flag (sellerSelectedUnlessRejected also bundles the negative-option feature), and negativeOption's second branch (periodicOffer && !signed) does not require seller selection. A consumer-selected periodic mail order without a signed card is therefore reported as prohibited. Whether that is wrong depends on a fact the model cannot express.
- P03 attorney's fees and costs to the prevailing party are not modeled.
-/

namespace CaliforniaLaw.CIV.S1584_5

/-- How the seller times a form or card under the periodic-offer exemption (P10). -/
inductive TimingSystem where
  /-- Form mailed at least 25 days before the return date (received-by date). -/
  | return25
  /-- Form mailed at least 20 days before the mailing date (mailed-by date). -/
  | mailing20
  /-- A mailing date at least 10 days after the consumer's receipt. -/
  | after10
  /-- None of those systems. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a contractual plan with an announcement card (subdivision (a), P07-P16). -/
structure CardPlan where
  /-- The seller periodically provides a form/announcement card the consumer may use to instruct the seller not to ship (P07). -/
  providesCard : Bool := false
  /-- The no-ship instructions are printed in type as large as all other instructions and terms on the card (P08). -/
  instructionsLargeType : Bool := false
  /-- The card specifies a mailing date or return date (P09). -/
  specifiesDate : Bool := false
  /-- Which timing system the seller uses (P10). -/
  timing : TimingSystem := TimingSystem.other
  /-- Days the system actually affords the consumer to mail the card (P10; at least 10 needed). -/
  daysAffordedToConsumer : Nat := 0
  /-- The card is preaddressed as a postal reply card, or comes with a return envelope addressed to the seller (P11). -/
  preaddressedOrEnvelope : Bool := false
  /-- Material terms are disclosed clearly and conspicuously on or immediately adjacent to the contract or application (P12). -/
  disclosedConspicuouslyAdjacent : Bool := false
  /-- Disclosure covers the subscriber's duty to notify the seller if not wanting the selection (P13). -/
  discloseNotifyDuty : Bool := false
  /-- Disclosure covers any obligation to buy a minimum quantity (P14). -/
  discloseMinimumQuantity : Bool := false
  /-- Disclosure covers the contract-complete subscriber's right to cancel at any time (P15). -/
  discloseCancelRight : Bool := false
  /-- Disclosure covers whether billing includes postage and handling (P16). -/
  disclosePostageHandling : Bool := false
  deriving DecidableEq, Repr

/-- One offer or sending of goods or services, and what followed. -/
structure Case where
  /-- The sender is a person, firm, partnership, association, corporation, or agent/employee of one (P01). -/
  senderCovered : Bool := true
  /-- The sender offered goods or services for sale and the offer includes sending or providing them (P01). -/
  offerForSaleWithSending : Bool := false
  /-- The goods or services sent were actually ordered or requested by the recipient, orally or in writing (P01). -/
  actuallyOrderedOrRequested : Bool := false
  /-- Offered for sale through the mails (P04). -/
  throughMails : Bool := false
  /-- Merchandise or services were selected by the seller and will be mailed/provided unless the consumer exercises an option to reject (P04). -/
  sellerSelectedUnlessRejected : Bool := false
  /-- Offered on a periodic basis (P05). -/
  periodicOffer : Bool := false
  /-- Consumer affirmatively ordered each periodic offer by a signed statement or card (P05). -/
  signedOrderForEachPeriodicOffer : Bool := false
  /-- The arrangement is a card plan, if any (subdivision (a), P07). -/
  cardPlan : Option CardPlan := none
  /-- The arrangement is a continuity, subscription, standing order, supplement or series plan where the consumer consented in advance to periodic shipment (subdivision (b), P17). -/
  consentedInAdvancePeriodicPlan : Bool := false
  /-- The recipient received the goods or services (P02). -/
  received : Bool := false
  /-- After receipt the sender continued to send bills or payment requests for them (P03). -/
  continuedBilling : Bool := false
  deriving DecidableEq, Repr

-- P07-P16: a card plan is exempt only if every requirement is met.
-- "The seller shall mail the form or card either at least 25 days prior to the return date
-- or at least 20 days prior to the mailing date, or provide a mailing date of at least 10
-- days after receipt by the consumer, except that whichever system the seller chooses ...
-- the system must be calculated to afford the consumer at least 10 days"
-- So: one of the three named systems AND at least 10 days afforded.
def cardPlanComplies (p : CardPlan) : Bool :=
  p.providesCard && p.instructionsLargeType && p.specifiesDate
    && (p.timing != TimingSystem.other) && decide (10 ≤ p.daysAffordedToConsumer)
    && p.preaddressedOrEnvelope && p.disclosedConspicuouslyAdjacent
    && p.discloseNotifyDuty && p.discloseMinimumQuantity && p.discloseCancelRight
    && p.disclosePostageHandling

-- P06/P07/P17: "This paragraph shall not apply to any of the following: (a) [card plans
-- complying] ... (b) Other contractual plans ... under which the seller periodically ships
-- merchandise to a consumer who has consented in advance"
def isExempt (c : Case) : Bool :=
  (match c.cardPlan with
    | none => false
    | some p => cardPlanComplies p) || c.consentedInAdvancePeriodicPlan

-- P04-P05: mail negative option. "includes any merchandise or services selected by the
-- company and offered to the consumer which will be mailed ... unless he or she exercises
-- an option to reject" and "Merchandise or services selected by the seller and offered for
-- sale on a periodic basis must be affirmatively ordered by a statement or card signed by
-- the consumer as to each periodic offer".
-- Reading: limited to mail; a signed order for each periodic offer cures both.
def negativeOption (c : Case) : Bool :=
  c.throughMails &&
    ((c.sellerSelectedUnlessRejected
        && !(c.periodicOffer && c.signedOrderForEachPeriodicOffer))
      || (c.periodicOffer && !c.signedOrderForEachPeriodicOffer))

/-- True if the sending is an offer prohibited by P01 (including the mail negative-option rule of P04-P05, with the exemptions of P06-P17 applied). A card plan is exempt only if every requirement of P07-P16 is met. Does not cover remedies. -/
-- "No person, firm, ... or agent or employee thereof, shall ... offer for sale goods, wares,
-- merchandise, or services, where the offer includes the voluntary and unsolicited sending
-- or providing of goods, ... not actually ordered or requested by the recipient"
-- Reading: an exempt plan is not prohibited at all (exemption overrides P01 too).
def isProhibitedOffer (c : Case) : Bool :=
  c.senderCovered && c.offerForSaleWithSending && !isExempt c
    && (!c.actuallyOrderedOrRequested || negativeOption c)

/-- True if the received goods or services are deemed an unconditional gift with no obligation to the sender (P02): received and the sending was a prohibited unsolicited sending. -/
-- "The receipt of any goods, wares, merchandise, or services shall for all purposes be
-- deemed an unconditional gift to the recipient"
def isDeemedGift (c : Case) : Bool :=
  c.received && isProhibitedOffer c

/-- True if the recipient may bring an action to enjoin continued billing (P03). Does not say who wins or the attorney's fees award. -/
-- "If, after any receipt deemed to be an unconditional gift ..., the sender or provider
-- continues to send bill statements or requests for payment ..., an action may be brought
-- by the recipient to enjoin the conduct"
def mayBringInjunction (c : Case) : Bool :=
  isDeemedGift c && c.continuedBilling

def goodPlan : CardPlan :=
  { providesCard := true, instructionsLargeType := true, specifiesDate := true,
    timing := TimingSystem.return25, daysAffordedToConsumer := 10,
    preaddressedOrEnvelope := true, disclosedConspicuouslyAdjacent := true,
    discloseNotifyDuty := true, discloseMinimumQuantity := true,
    discloseCancelRight := true, disclosePostageHandling := true }

#guard isProhibitedOffer { offerForSaleWithSending := true } = true
#guard isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true } = false
#guard isProhibitedOffer { offerForSaleWithSending := true, senderCovered := false } = false
#guard isProhibitedOffer { actuallyOrderedOrRequested := false } = false
#guard isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true } = true
#guard isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, periodicOffer := true } = true
#guard isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, periodicOffer := true, signedOrderForEachPeriodicOffer := true } = false
#guard isProhibitedOffer { offerForSaleWithSending := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some goodPlan } = false
#guard isProhibitedOffer { offerForSaleWithSending := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some { goodPlan with daysAffordedToConsumer := 10 } } = false
#guard isProhibitedOffer { offerForSaleWithSending := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some { goodPlan with daysAffordedToConsumer := 9 } } = true
#guard isProhibitedOffer { offerForSaleWithSending := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some { goodPlan with timing := TimingSystem.other } } = true
#guard isProhibitedOffer { offerForSaleWithSending := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some { goodPlan with disclosePostageHandling := false } } = true
#guard isProhibitedOffer { offerForSaleWithSending := true, throughMails := true, sellerSelectedUnlessRejected := true, consentedInAdvancePeriodicPlan := true } = false
#guard isDeemedGift { offerForSaleWithSending := true, received := true } = true
#guard isDeemedGift { offerForSaleWithSending := true } = false
#guard isDeemedGift { received := true, actuallyOrderedOrRequested := true, offerForSaleWithSending := true } = false
#guard mayBringInjunction { offerForSaleWithSending := true, received := true, continuedBilling := true } = true
#guard mayBringInjunction { offerForSaleWithSending := true, received := true } = false
#guard mayBringInjunction { offerForSaleWithSending := true, continuedBilling := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unordered goods sent with offer (P01): offer includes sending goods not ordered or requested
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := false } == true)

-- ordered goods sent (P01): goods were actually ordered
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true } == false)

-- sender not a covered person (P01): applies to person, firm, partnership, association, corporation or their agents
#guard (isProhibitedOffer { senderCovered := false, offerForSaleWithSending := true, actuallyOrderedOrRequested := false } == false)

-- no offer for sale with sending (P01): prohibition is on offers for sale that include sending
#guard (isProhibitedOffer { offerForSaleWithSending := false, actuallyOrderedOrRequested := false } == false)

-- mail negative option, no exemption (P04): seller-selected mail goods sent unless rejected are deemed unsolicited
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true } == true)

-- negative option not through mails (P04): P04 is limited to offers through the mails
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := false, sellerSelectedUnlessRejected := true } == false)

-- negative option with fully compliant card plan, return25, 10 days (P04 P06 P07 P08 P09 P10 P11 P12 P13 P14 P15 P16): exactly 10 days afforded meets 'at least 10'; all card plan requirements met
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some ({ providesCard := true, instructionsLargeType := true, specifiesDate := true, timing := TimingSystem.return25, daysAffordedToConsumer := 10, preaddressedOrEnvelope := true, disclosedConspicuouslyAdjacent := true, discloseNotifyDuty := true, discloseMinimumQuantity := true, discloseCancelRight := true, disclosePostageHandling := true } : CardPlan) } == false)

-- card plan affords 9 days (P10): system must afford at least 10 days
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some ({ providesCard := true, instructionsLargeType := true, specifiesDate := true, timing := TimingSystem.return25, daysAffordedToConsumer := 9, preaddressedOrEnvelope := true, disclosedConspicuouslyAdjacent := true, discloseNotifyDuty := true, discloseMinimumQuantity := true, discloseCancelRight := true, disclosePostageHandling := true } : CardPlan) } == true)

-- card plan affords 11 days (P10): more than 10 days, exempt
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some ({ providesCard := true, instructionsLargeType := true, specifiesDate := true, timing := TimingSystem.return25, daysAffordedToConsumer := 11, preaddressedOrEnvelope := true, disclosedConspicuouslyAdjacent := true, discloseNotifyDuty := true, discloseMinimumQuantity := true, discloseCancelRight := true, disclosePostageHandling := true } : CardPlan) } == false)

-- card plan mailing20 system, 10 days (P10): 20 days before mailing date is an allowed system
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some ({ providesCard := true, instructionsLargeType := true, specifiesDate := true, timing := TimingSystem.mailing20, daysAffordedToConsumer := 10, preaddressedOrEnvelope := true, disclosedConspicuouslyAdjacent := true, discloseNotifyDuty := true, discloseMinimumQuantity := true, discloseCancelRight := true, disclosePostageHandling := true } : CardPlan) } == false)

-- card plan after10 system, 10 days (P10): mailing date 10 days after receipt is an allowed system
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some ({ providesCard := true, instructionsLargeType := true, specifiesDate := true, timing := TimingSystem.after10, daysAffordedToConsumer := 10, preaddressedOrEnvelope := true, disclosedConspicuouslyAdjacent := true, discloseNotifyDuty := true, discloseMinimumQuantity := true, discloseCancelRight := true, disclosePostageHandling := true } : CardPlan) } == false)

-- card plan with no allowed timing system (P10): seller shall use one of the three systems
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some ({ providesCard := true, instructionsLargeType := true, specifiesDate := true, timing := TimingSystem.other, daysAffordedToConsumer := 15, preaddressedOrEnvelope := true, disclosedConspicuouslyAdjacent := true, discloseNotifyDuty := true, discloseMinimumQuantity := true, discloseCancelRight := true, disclosePostageHandling := true } : CardPlan) } == true)

-- card plan missing postage disclosure (P12 P16): all of the material terms must be disclosed
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some ({ providesCard := true, instructionsLargeType := true, specifiesDate := true, timing := TimingSystem.return25, daysAffordedToConsumer := 10, preaddressedOrEnvelope := true, disclosedConspicuouslyAdjacent := true, discloseNotifyDuty := true, discloseMinimumQuantity := true, discloseCancelRight := true, disclosePostageHandling := false } : CardPlan) } == true)

-- card plan small-type instructions (P08): no-ship instructions must be in type as large as others
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some ({ providesCard := true, instructionsLargeType := false, specifiesDate := true, timing := TimingSystem.return25, daysAffordedToConsumer := 10, preaddressedOrEnvelope := true, disclosedConspicuouslyAdjacent := true, discloseNotifyDuty := true, discloseMinimumQuantity := true, discloseCancelRight := true, disclosePostageHandling := true } : CardPlan) } == true)

-- card plan not preaddressed, no envelope (P11): card must be preaddressed or come with return envelope
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some ({ providesCard := true, instructionsLargeType := true, specifiesDate := true, timing := TimingSystem.return25, daysAffordedToConsumer := 10, preaddressedOrEnvelope := false, disclosedConspicuouslyAdjacent := true, discloseNotifyDuty := true, discloseMinimumQuantity := true, discloseCancelRight := true, disclosePostageHandling := true } : CardPlan) } == true)

-- card plan specifies no date (P09): card shall specify a mailing or return date
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true, cardPlan := some ({ providesCard := true, instructionsLargeType := true, specifiesDate := false, timing := TimingSystem.return25, daysAffordedToConsumer := 10, preaddressedOrEnvelope := true, disclosedConspicuouslyAdjacent := true, discloseNotifyDuty := true, discloseMinimumQuantity := true, discloseCancelRight := true, disclosePostageHandling := true } : CardPlan) } == true)

-- negative option with advance-consent periodic plan (P06 P17): subdivision (b) plans are exempt
#guard (isProhibitedOffer { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, throughMails := true, sellerSelectedUnlessRejected := true, consentedInAdvancePeriodicPlan := true } == false)

-- gift: unordered goods received (P01 P02): receipt of unsolicited goods is an unconditional gift
#guard (isDeemedGift { offerForSaleWithSending := true, actuallyOrderedOrRequested := false, received := true } == true)

-- gift: unordered goods not received (P02): gift arises on receipt
#guard (isDeemedGift { offerForSaleWithSending := true, actuallyOrderedOrRequested := false, received := false } == false)

-- gift: ordered goods received (P02): ordered goods are not an unsolicited sending
#guard (isDeemedGift { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, received := true } == false)

-- injunction: gift and continued billing (P03): sender continues to bill for a gift
#guard (mayBringInjunction { offerForSaleWithSending := true, actuallyOrderedOrRequested := false, received := true, continuedBilling := true } == true)

-- injunction: gift, no billing (P03): action is to enjoin continued billing
#guard (mayBringInjunction { offerForSaleWithSending := true, actuallyOrderedOrRequested := false, received := true, continuedBilling := false } == false)

-- injunction: ordered goods billed (P03): not a gift, billing allowed
#guard (mayBringInjunction { offerForSaleWithSending := true, actuallyOrderedOrRequested := true, received := true, continuedBilling := true } == false)

-- injunction: billing but never received (P03): needs a receipt deemed a gift
#guard (mayBringInjunction { offerForSaleWithSending := true, actuallyOrderedOrRequested := false, received := false, continuedBilling := true } == false)

end CaliforniaLaw.CIV.S1584_5
