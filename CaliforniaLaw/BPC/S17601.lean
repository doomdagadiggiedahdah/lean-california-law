/-!
# Business and Professions Code § 17601

Status: **passed**

## The law

Stats. 2024, Ch. 515, Sec. 1 (AB 2863, 2023-24 session). In force from 2025-01-01.

**P01** (a) For the purposes of this article, the following definitions shall apply:

**P02** (1) “Automatic renewal” means a plan, arrangement, or provision of a contract that contains a free-to-pay conversion or in which a paid subscription or purchasing agreement is automatically renewed at the end of a definite term for a subsequent term.

**P03** (2) “Automatic renewal offer terms” and “continuous service offer terms” means the following clear and conspicuous disclosures:

**P04** (A) That the subscription or purchasing agreement will continue until the consumer cancels.

**P05** (B) The description of the
cancellation policy that applies to the offer.

**P06** (C) The recurring charges that will be charged to the consumer’s credit or debit card or payment account with a third party as part of the automatic renewal plan or arrangement, and that the amount of the charge may change, if that is the case, and the amount to which the charge will change, if known.

**P07** (D) The length of the automatic renewal term or that the service is continuous, unless the length of the term is chosen by the consumer.

**P08** (E) The minimum purchase obligation, if any.

**P09** (3) “Clear and conspicuous” or “clearly and conspicuously” means in larger type than the surrounding text, or in contrasting type, font, or color to the surrounding text of the same size, or set off from the surrounding text of the
same size by symbols or other marks, in a manner that clearly calls attention to the language.

**P10** In the case of an audio disclosure, “clear and conspicuous” and “clearly and conspicuously” means in a volume and cadence sufficient to be readily audible and understandable.

**P11** (4) “Consumer” means any individual who seeks or acquires, by purchase or lease, any goods, services, money, or credit for personal, family, or household purposes.

**P12** (5) “Continuous service” means a plan, arrangement, or provision of a contract that contains a free-to-pay conversion or in which a paid subscription or purchasing agreement continues until the consumer cancels the service.

**P13** (6) “Free-to-pay conversion” means, in an offer or agreement to sell or provide any goods or services, a provision under which a customer receives a product or service
for free for an initial period and will incur an obligation to pay for the product or service if they do not take affirmative action to cancel before the end of that period.

**P14** (b) The amendments made to this section by the act adding this subdivision shall only apply to a contract entered into, amended, or extended under this article on or after July 1, 2025.
-/

/-!
## Choices made where the text is open

- Is disclosure (A) ("will continue until the consumer cancels") required for every automatic renewal, including a fixed-term renewal or a free-to-pay conversion? I required it always.
- Does "in a manner that clearly calls attention to the language" apply to all three visual alternatives (larger type, contrasting type, set off by symbols), or only the last? I applied it to all three.
- Does "if known" in (C) apply only to the new amount, and only when the charge may change? I read it that way.
- For P14, only the latest entering, amendment or extension is checked against 1 July 2025. Is that right for a contract first entered earlier and later extended?
- P12 (continuous service) is not modelled because the header does not ask for it.
- Visual disclosure in larger type (or contrasting type) that does not "clearly call attention to the language": P09's "in a manner that clearly calls attention" may modify only the last alternative (set off by symbols) or all of them.
- Whether a charge that may change but with an unknown new amount still requires disclosure of "the amount" when chargeMayChange is false but newChargeAmountKnown is true (inconsistent facts).
-/

/-!
## Points a checker marked as unclear or missing

- P06 — the code requires the new charge amount only when the charge may change and the new amount is known. That is the natural reading of 'if known'.
- P09 — the code applies 'in a manner that clearly calls attention' to all three visual alternatives. That is a fair reading.
- P12 'continuous service' has no predicate of its own, though the continuesUntilCancelled fact exists. isAutomaticRenewal correctly leaves it out.
- P14 uses a single 'latest event' date. That works because any qualifying event on or after 2025-07-01 makes the latest one qualify too. Impossible dates (month 0 or 13) are not rejected.
-/

namespace CaliforniaLaw.BPC.S17601

/-- Facts about one contract or arrangement and its offer disclosures under Business and Professions Code 17601. -/
structure Case where
  /-- P12-P13: the customer gets the product or service free for an initial period and incurs an obligation to pay unless they take affirmative action to cancel before that period ends. -/
  freeToPayConversion : Bool := false
  /-- P02: a paid subscription or purchasing agreement is automatically renewed at the end of a definite term for a subsequent term. -/
  autoRenewsAfterDefiniteTerm : Bool := false
  /-- P12: a paid subscription or purchasing agreement continues until the consumer cancels. -/
  continuesUntilCancelled : Bool := false
  /-- P11: the buyer is an individual (a natural person, not an entity). -/
  buyerIsIndividual : Bool := false
  /-- P11: the individual seeks or acquires the thing by purchase or lease. -/
  acquiresByPurchaseOrLease : Bool := false
  /-- P11: the thing sought or acquired is goods, services, money, or credit. -/
  subjectIsGoodsServicesMoneyOrCredit : Bool := false
  /-- P11: the purpose is personal, family, or household (false for a business purpose). -/
  purposePersonalFamilyHousehold : Bool := false
  /-- P14: year the contract was entered into, amended, or extended (latest such event). -/
  eventYear : Nat := 0
  /-- P14: month (1-12) of that event. -/
  eventMonth : Nat := 1
  /-- P14: day of month of that event. -/
  eventDay : Nat := 1
  /-- P04: the offer terms disclose that the subscription or purchasing agreement continues until the consumer cancels. -/
  disclosedContinuesUntilCancel : Bool := false
  /-- P05: the offer terms describe the cancellation policy that applies to the offer. -/
  disclosedCancellationPolicy : Bool := false
  /-- P06: the offer terms disclose the recurring charges to the consumer's card or third-party payment account. -/
  disclosedRecurringCharges : Bool := false
  /-- P06: the charge may change. -/
  chargeMayChange : Bool := false
  /-- P06: the offer terms disclose that the charge may change. -/
  disclosedChargeMayChange : Bool := false
  /-- P06: the amount to which the charge will change is known. -/
  newChargeAmountKnown : Bool := false
  /-- P06: the offer terms disclose the amount to which the charge will change. -/
  disclosedNewChargeAmount : Bool := false
  /-- P07: the length of the term is chosen by the consumer. -/
  termLengthChosenByConsumer : Bool := false
  /-- P07: the offer terms disclose the length of the automatic renewal term, or that the service is continuous. -/
  disclosedTermLengthOrContinuous : Bool := false
  /-- P08: the offer has a minimum purchase obligation. -/
  hasMinimumPurchaseObligation : Bool := false
  /-- P08: the offer terms disclose the minimum purchase obligation. -/
  disclosedMinimumPurchase : Bool := false
  /-- P09-P10: the disclosures are given by audio (otherwise they are visual). -/
  disclosureIsAudio : Bool := false
  /-- P09: visual disclosure is in larger type than the surrounding text. -/
  visualLargerType : Bool := false
  /-- P09: visual disclosure is in contrasting type, font, or color to surrounding text of the same size. -/
  visualContrastingType : Bool := false
  /-- P09: visual disclosure is set off from surrounding text of the same size by symbols or other marks. -/
  visualSetOffBySymbols : Bool := false
  /-- P09: the visual manner clearly calls attention to the language. -/
  visualClearlyCallsAttention : Bool := false
  /-- P10: audio disclosure is in a volume and cadence sufficient to be readily audible and understandable. -/
  audioReadilyAudibleUnderstandable : Bool := false
  deriving DecidableEq, Repr

/-- True if the arrangement is an "automatic renewal" under P02 (free-to-pay conversion, or paid agreement automatically renewed at the end of a definite term). Does NOT cover "continuous service" (P12, deliberately not asked) and not whether disclosures were made. -/
-- P02: "'Automatic renewal' means a plan, arrangement, or provision of a contract that contains a
--   free-to-pay conversion or in which a paid subscription or purchasing agreement is
--   automatically renewed at the end of a definite term for a subsequent term."
-- P13: free-to-pay conversion is defined by the freeToPayConversion fact.
def isAutomaticRenewal (c : Case) : Bool :=
  c.freeToPayConversion || c.autoRenewsAfterDefiniteTerm

/-- True if the buyer is a "consumer" under P11: an individual who acquires by purchase or lease goods, services, money or credit for personal, family or household purposes (all four elements). -/
-- P11: "'Consumer' means any individual who seeks or acquires, by purchase or lease, any goods,
--   services, money, or credit for personal, family, or household purposes."
def isConsumer (c : Case) : Bool :=
  c.buyerIsIndividual && c.acquiresByPurchaseOrLease
    && c.subjectIsGoodsServicesMoneyOrCredit && c.purposePersonalFamilyHousehold

/-- True if all the required offer-term disclosures of P03-P08 were made (A continues until cancel, B cancellation policy, C recurring charges plus that the charge may change if so and the new amount if known, D term length or continuous unless chosen by consumer, E minimum purchase obligation if any) AND the disclosure is clear and conspicuous under P09 (visual: larger type, or contrasting type, or set off by symbols, and clearly calls attention) or P10 (audio: readily audible and understandable). Does NOT cover whether the offer is subject to this article or to the date rule. -/
-- P04-P08: "(A) That the subscription or purchasing agreement will continue until the consumer
--   cancels. (B) The description of the cancellation policy ... (C) The recurring charges ... and
--   that the amount of the charge may change, if that is the case, and the amount to which the
--   charge will change, if known. (D) The length of the automatic renewal term or that the service
--   is continuous, unless the length of the term is chosen by the consumer. (E) The minimum
--   purchase obligation, if any."
-- P09: "in larger type than the surrounding text, or in contrasting type, font, or color ..., or
--   set off ... by symbols or other marks, in a manner that clearly calls attention to the language."
-- P10: audio: "in a volume and cadence sufficient to be readily audible and understandable."
-- Readings chosen: item (A) is always required. "In a manner that clearly calls attention"
-- applies to all three visual alternatives. "If known" applies only when the charge may change.
def offerTermsClearlyDisclosed (c : Case) : Bool :=
  let termA := c.disclosedContinuesUntilCancel
  let termB := c.disclosedCancellationPolicy
  let termC :=
    c.disclosedRecurringCharges
      && (!c.chargeMayChange || c.disclosedChargeMayChange)
      && (!(c.chargeMayChange && c.newChargeAmountKnown) || c.disclosedNewChargeAmount)
  let termD := c.termLengthChosenByConsumer || c.disclosedTermLengthOrContinuous
  let termE := !c.hasMinimumPurchaseObligation || c.disclosedMinimumPurchase
  let conspicuous :=
    if c.disclosureIsAudio then
      c.audioReadilyAudibleUnderstandable
    else
      (c.visualLargerType || c.visualContrastingType || c.visualSetOffBySymbols)
        && c.visualClearlyCallsAttention
  termA && termB && termC && termD && termE && conspicuous

/-- True if the amendments made by the 2024 act apply to this contract: the entering, amendment or extension happened on or after 2025-07-01 (P14). -/
-- P14: "The amendments made to this section ... shall only apply to a contract entered into,
--   amended, or extended under this article on or after July 1, 2025."
def amendmentsApply (c : Case) : Bool :=
  decide (c.eventYear > 2025
    ∨ (c.eventYear = 2025 ∧ (c.eventMonth > 7 ∨ (c.eventMonth = 7 ∧ c.eventDay ≥ 1))))

#guard isAutomaticRenewal { freeToPayConversion := true } == true
#guard isAutomaticRenewal { autoRenewsAfterDefiniteTerm := true } == true
#guard isAutomaticRenewal { continuesUntilCancelled := true } == false
#guard isConsumer { buyerIsIndividual := true, acquiresByPurchaseOrLease := true, subjectIsGoodsServicesMoneyOrCredit := true, purposePersonalFamilyHousehold := true } == true
#guard isConsumer { buyerIsIndividual := true, acquiresByPurchaseOrLease := true, subjectIsGoodsServicesMoneyOrCredit := true, purposePersonalFamilyHousehold := false } == false
#guard isConsumer { buyerIsIndividual := false, acquiresByPurchaseOrLease := true, subjectIsGoodsServicesMoneyOrCredit := true, purposePersonalFamilyHousehold := true } == false
#guard amendmentsApply { eventYear := 2025, eventMonth := 6, eventDay := 30 } == false
#guard amendmentsApply { eventYear := 2025, eventMonth := 7, eventDay := 1 } == true
#guard amendmentsApply { eventYear := 2024, eventMonth := 12, eventDay := 31 } == false
#guard amendmentsApply { eventYear := 2026, eventMonth := 1, eventDay := 1 } == true
#guard amendmentsApply { eventYear := 2025, eventMonth := 12, eventDay := 31 } == true
#guard offerTermsClearlyDisclosed { disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, visualLargerType := true, visualClearlyCallsAttention := true } == true
#guard offerTermsClearlyDisclosed { disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, visualLargerType := true, visualClearlyCallsAttention := false } == false
#guard offerTermsClearlyDisclosed { disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true } == false
#guard offerTermsClearlyDisclosed { disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, termLengthChosenByConsumer := true, visualSetOffBySymbols := true, visualClearlyCallsAttention := true } == true
#guard offerTermsClearlyDisclosed { disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, chargeMayChange := true, visualContrastingType := true, visualClearlyCallsAttention := true } == false
#guard offerTermsClearlyDisclosed { disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, hasMinimumPurchaseObligation := true, disclosedMinimumPurchase := true, disclosureIsAudio := true, audioReadilyAudibleUnderstandable := true } == true
#guard offerTermsClearlyDisclosed { disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, chargeMayChange := true, disclosedChargeMayChange := true, newChargeAmountKnown := true, visualLargerType := true, visualClearlyCallsAttention := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- free-to-pay conversion (P02 P13): contains a free-to-pay conversion
#guard (isAutomaticRenewal {freeToPayConversion := true} == true)

-- renews after definite term (P02): paid agreement automatically renewed at end of definite term
#guard (isAutomaticRenewal {autoRenewsAfterDefiniteTerm := true} == true)

-- continues until cancelled only (P02 P12): that is continuous service, not automatic renewal
#guard (isAutomaticRenewal {continuesUntilCancelled := true} == false)

-- neither feature (P02): no conversion and no renewal
#guard (isAutomaticRenewal {} == false)

-- consumer, all elements (P11): all four elements
#guard (isConsumer {buyerIsIndividual := true, acquiresByPurchaseOrLease := true, subjectIsGoodsServicesMoneyOrCredit := true, purposePersonalFamilyHousehold := true} == true)

-- entity buyer (P11): must be an individual
#guard (isConsumer {buyerIsIndividual := false, acquiresByPurchaseOrLease := true, subjectIsGoodsServicesMoneyOrCredit := true, purposePersonalFamilyHousehold := true} == false)

-- not by purchase or lease (P11): must be by purchase or lease
#guard (isConsumer {buyerIsIndividual := true, acquiresByPurchaseOrLease := false, subjectIsGoodsServicesMoneyOrCredit := true, purposePersonalFamilyHousehold := true} == false)

-- not goods/services/money/credit (P11): subject element missing
#guard (isConsumer {buyerIsIndividual := true, acquiresByPurchaseOrLease := true, subjectIsGoodsServicesMoneyOrCredit := false, purposePersonalFamilyHousehold := true} == false)

-- business purpose (P11): must be personal, family or household purpose
#guard (isConsumer {buyerIsIndividual := true, acquiresByPurchaseOrLease := true, subjectIsGoodsServicesMoneyOrCredit := true, purposePersonalFamilyHousehold := false} == false)

-- all disclosures, larger type (P03-P09): A-E satisfied, clear and conspicuous
#guard (offerTermsClearlyDisclosed {disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, visualLargerType := true, visualClearlyCallsAttention := true} == true)

-- missing continues-until-cancel (P04): disclosure A missing
#guard (offerTermsClearlyDisclosed {disclosedContinuesUntilCancel := false, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, visualLargerType := true, visualClearlyCallsAttention := true} == false)

-- missing cancellation policy (P05): disclosure B missing
#guard (offerTermsClearlyDisclosed {disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := false, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, visualLargerType := true, visualClearlyCallsAttention := true} == false)

-- charge may change, not disclosed (P06): must disclose that charge may change, if so
#guard (offerTermsClearlyDisclosed {disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, chargeMayChange := true, disclosedChargeMayChange := false, disclosedTermLengthOrContinuous := true, visualLargerType := true, visualClearlyCallsAttention := true} == false)

-- new amount known, not disclosed (P06): known new amount must be disclosed
#guard (offerTermsClearlyDisclosed {disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, chargeMayChange := true, disclosedChargeMayChange := true, newChargeAmountKnown := true, disclosedNewChargeAmount := false, disclosedTermLengthOrContinuous := true, visualLargerType := true, visualClearlyCallsAttention := true} == false)

-- new amount unknown (P06): amount only required if known
#guard (offerTermsClearlyDisclosed {disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, chargeMayChange := true, disclosedChargeMayChange := true, newChargeAmountKnown := false, disclosedNewChargeAmount := false, disclosedTermLengthOrContinuous := true, visualLargerType := true, visualClearlyCallsAttention := true} == true)

-- term chosen by consumer, length not disclosed (P07): unless length chosen by consumer
#guard (offerTermsClearlyDisclosed {disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, termLengthChosenByConsumer := true, disclosedTermLengthOrContinuous := false, visualLargerType := true, visualClearlyCallsAttention := true} == true)

-- minimum purchase not disclosed (P08): minimum purchase obligation must be disclosed if any
#guard (offerTermsClearlyDisclosed {disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, hasMinimumPurchaseObligation := true, disclosedMinimumPurchase := false, visualLargerType := true, visualClearlyCallsAttention := true} == false)

-- contrasting type (P09): contrasting type that calls attention is clear and conspicuous
#guard (offerTermsClearlyDisclosed {disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, visualContrastingType := true, visualClearlyCallsAttention := true} == true)

-- plain type (P09): not larger, contrasting, or set off
#guard (offerTermsClearlyDisclosed {disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, visualClearlyCallsAttention := true} == false)

-- audio readily audible (P10): audio volume and cadence sufficient
#guard (offerTermsClearlyDisclosed {disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, disclosureIsAudio := true, audioReadilyAudibleUnderstandable := true} == true)

-- audio not audible (P10): audio not clear and conspicuous
#guard (offerTermsClearlyDisclosed {disclosedContinuesUntilCancel := true, disclosedCancellationPolicy := true, disclosedRecurringCharges := true, disclosedTermLengthOrContinuous := true, disclosureIsAudio := true, audioReadilyAudibleUnderstandable := false} == false)

-- 2025-07-01 (P14): on July 1, 2025
#guard (amendmentsApply {eventYear := 2025, eventMonth := 7, eventDay := 1} == true)

-- 2025-06-30 (P14): day before
#guard (amendmentsApply {eventYear := 2025, eventMonth := 6, eventDay := 30} == false)

-- 2025-07-02 and 2026-01-15 (P14): after July 1, 2025
#guard ((amendmentsApply {eventYear := 2025, eventMonth := 7, eventDay := 2} && amendmentsApply {eventYear := 2026, eventMonth := 1, eventDay := 15}) == true)

end CaliforniaLaw.BPC.S17601
