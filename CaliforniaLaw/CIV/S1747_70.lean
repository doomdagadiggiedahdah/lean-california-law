/-!
# Civil Code § 1747.70

Status: **passed**

## The law

Stats. 1971, Ch. 1019. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) No card issuer shall knowingly give any untrue credit information to any other person concerning a cardholder.

**P02** (b) No card issuer, after receiving an inquiry from a cardholder regarding a billing error and prior to satisfying the requirements of Section 1747.50, shall communicate unfavorable credit information concerning the cardholder to any person solely because of the cardholder’s failure to pay the amount by which the outstanding balance of the cardholder’s account is greater than the correct balance.

**P03** (c) No card
issuer shall cancel or refuse to renew a credit card for the reason that the cardholder has obtained relief under Section 1747.50.

**P04** (d) Any cardholder who is injured by a willful violation of this section may bring an action for the recovery of damages.

**P05** Judgment may be entered for three times the amount at which actual damages are assessed.

**P06** The cardholder shall be entitled to recover reasonable attorney’s fees and costs incurred in the action.
-/

/-!
## Choices made where the text is open

- "Judgment may be entered for three times" (P05) is discretionary ("may"); I model only the largest amount allowed (3x), not what the court enters.
- Whether the "willful" requirement in (d) also applies to violations (b) and (c) (which do not say "knowingly"): I require willful for every route, as (d) says.
- Whether the (b) violation needs the "solely because" condition to be the only reason: I use the header flag as given.
- Whether fees and costs are recoverable when the cardholder wins no damages, or when the violation is not willful: the text ties them to the (d) action only; I return 0 unless the action is available (willful, injured violation).
- Whether the trebling includes zero-assessed damages: 3 x 0 = 0; no minimum is stated.
- Cardholder injured by a willful violation but actual damages assessed at zero: whether fees and costs are still recoverable.
-/

/-!
## Points a checker marked as unclear or missing

- the two P02 timing conditions (inquiry received; §1747.50 not yet satisfied) are merged into one Bool, billingErrorInquiryPending.
- the 'reasonable' limit on attorney's fees is not checked. The code takes the fee input as given.
-/

namespace CaliforniaLaw.CIV.S1747_70

/-- Facts about one card issuer's conduct toward one cardholder (CIV 1747.70). -/
structure Case where
  /-- P01: the actor is a card issuer. -/
  isCardIssuer : Bool := true
  /-- P01(a): the issuer knowingly gave untrue credit information about the cardholder to another person. -/
  gaveUntrueInfoKnowingly : Bool := false
  /-- P02(b): the cardholder made an inquiry about a billing error and the issuer had not yet satisfied Section 1747.50. -/
  billingErrorInquiryPending : Bool := false
  /-- P02(b): the issuer communicated unfavorable credit information to someone solely because the cardholder did not pay the part of the balance exceeding the correct balance. -/
  communicatedUnfavorableSolelyForDisputedAmount : Bool := false
  /-- P03(c): the issuer cancelled or refused to renew a card because the cardholder obtained relief under Section 1747.50. -/
  cancelledOrRefusedRenewalForRelief : Bool := false
  /-- P04: the violation was willful. -/
  willful : Bool := false
  /-- P04: the cardholder was injured by the violation. -/
  cardholderInjured : Bool := false
  /-- P04-P05: actual damages assessed, in cents. -/
  actualDamagesCents : Nat := 0
  /-- P06: reasonable attorney's fees incurred in the action, in cents. -/
  attorneyFeesCents : Nat := 0
  /-- P06: costs incurred in the action, in cents. -/
  costsCents : Nat := 0
  deriving DecidableEq, Repr

-- Helper: a violation of (a), (b) or (c) occurred.
-- (a) "No card issuer shall knowingly give any untrue credit information to any other person concerning a cardholder."
-- (b) "No card issuer, after receiving an inquiry from a cardholder regarding a billing error and prior to satisfying
-- the requirements of Section 1747.50, shall communicate unfavorable credit information ... solely because of the
-- cardholder's failure to pay the amount by which the outstanding balance ... is greater than the correct balance."
-- (c) "No card issuer shall cancel or refuse to renew a credit card for the reason that the cardholder has obtained
-- relief under Section 1747.50."
def violatesSection (c : Case) : Bool :=
  c.isCardIssuer &&
    (c.gaveUntrueInfoKnowingly ||
     (c.billingErrorInquiryPending && c.communicatedUnfavorableSolelyForDisputedAmount) ||
     c.cancelledOrRefusedRenewalForRelief)

-- Helper: (d) "Any cardholder who is injured by a willful violation of this section may bring an action for the recovery of damages."
def actionable (c : Case) : Bool :=
  violatesSection c && c.willful && c.cardholderInjured

/-- Largest damages judgment in cents the court may enter (three times assessed actual damages, P05). 0 if there is no actionable willful violation with injury. Does NOT include attorney's fees and costs. -/
-- "Judgment may be entered for three times the amount at which actual damages are assessed."
def maxDamagesJudgmentCents (c : Case) : Nat :=
  if actionable c then 3 * c.actualDamagesCents else 0

/-- Attorney's fees plus costs in cents the cardholder is entitled to recover (P06). 0 if there is no actionable willful violation with injury. -/
-- "The cardholder shall be entitled to recover reasonable attorney's fees and costs incurred in the action."
def feesAndCostsRecoverableCents (c : Case) : Nat :=
  if actionable c then c.attorneyFeesCents + c.costsCents else 0

#guard maxDamagesJudgmentCents { gaveUntrueInfoKnowingly := true, willful := true, cardholderInjured := true, actualDamagesCents := 1000 } = 3000
#guard maxDamagesJudgmentCents { billingErrorInquiryPending := true, communicatedUnfavorableSolelyForDisputedAmount := true, willful := true, cardholderInjured := true, actualDamagesCents := 1000 } = 3000
#guard maxDamagesJudgmentCents { cancelledOrRefusedRenewalForRelief := true, willful := true, cardholderInjured := true, actualDamagesCents := 1 } = 3
#guard maxDamagesJudgmentCents { billingErrorInquiryPending := true, willful := true, cardholderInjured := true, actualDamagesCents := 1000 } = 0
#guard maxDamagesJudgmentCents { communicatedUnfavorableSolelyForDisputedAmount := true, willful := true, cardholderInjured := true, actualDamagesCents := 1000 } = 0
#guard maxDamagesJudgmentCents { gaveUntrueInfoKnowingly := true, willful := false, cardholderInjured := true, actualDamagesCents := 1000 } = 0
#guard maxDamagesJudgmentCents { gaveUntrueInfoKnowingly := true, willful := true, cardholderInjured := false, actualDamagesCents := 1000 } = 0
#guard maxDamagesJudgmentCents { isCardIssuer := false, gaveUntrueInfoKnowingly := true, willful := true, cardholderInjured := true, actualDamagesCents := 1000 } = 0
#guard maxDamagesJudgmentCents { gaveUntrueInfoKnowingly := true, willful := true, cardholderInjured := true, actualDamagesCents := 0 } = 0
#guard feesAndCostsRecoverableCents { gaveUntrueInfoKnowingly := true, willful := true, cardholderInjured := true, attorneyFeesCents := 500, costsCents := 70 } = 570
#guard feesAndCostsRecoverableCents { gaveUntrueInfoKnowingly := true, willful := false, cardholderInjured := true, attorneyFeesCents := 500, costsCents := 70 } = 0
#guard feesAndCostsRecoverableCents { willful := true, cardholderInjured := true, attorneyFeesCents := 500, costsCents := 70 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- untrue info, treble damages (P01 P04 P05): three times 10000
#guard (maxDamagesJudgmentCents {gaveUntrueInfoKnowingly := true, willful := true, cardholderInjured := true, actualDamagesCents := 10000} == 30000)

-- untrue info, fees and costs (P01 P04 P06): fees 5000 plus costs 1000
#guard (feesAndCostsRecoverableCents {gaveUntrueInfoKnowingly := true, willful := true, cardholderInjured := true, actualDamagesCents := 10000, attorneyFeesCents := 5000, costsCents := 1000} == 6000)

-- not willful, no damages (P04): action only for willful violation
#guard (maxDamagesJudgmentCents {gaveUntrueInfoKnowingly := true, willful := false, cardholderInjured := true, actualDamagesCents := 10000} == 0)

-- not willful, no fees (P04 P06): no action
#guard (feesAndCostsRecoverableCents {gaveUntrueInfoKnowingly := true, willful := false, cardholderInjured := true, actualDamagesCents := 10000, attorneyFeesCents := 5000, costsCents := 1000} == 0)

-- not injured (P04): cardholder must be injured
#guard (maxDamagesJudgmentCents {gaveUntrueInfoKnowingly := true, willful := true, cardholderInjured := false, actualDamagesCents := 10000} == 0)

-- billing dispute pending, unfavorable info (P02 P04 P05): violation of (b), 3 x 2500
#guard (maxDamagesJudgmentCents {billingErrorInquiryPending := true, communicatedUnfavorableSolelyForDisputedAmount := true, willful := true, cardholderInjured := true, actualDamagesCents := 2500} == 7500)

-- unfavorable info but no pending inquiry (P02): (b) applies only after inquiry and before 1747.50 satisfied
#guard (maxDamagesJudgmentCents {billingErrorInquiryPending := false, communicatedUnfavorableSolelyForDisputedAmount := true, willful := true, cardholderInjured := true, actualDamagesCents := 2500} == 0)

-- inquiry pending but no communication (P02): no prohibited act
#guard (maxDamagesJudgmentCents {billingErrorInquiryPending := true, willful := true, cardholderInjured := true, actualDamagesCents := 2500} == 0)

-- cancelled for obtaining relief (P03 P04 P05): 3 x 333
#guard (maxDamagesJudgmentCents {cancelledOrRefusedRenewalForRelief := true, willful := true, cardholderInjured := true, actualDamagesCents := 333} == 999)

-- cancelled for relief, fees (P03 P06): fees plus zero costs
#guard (feesAndCostsRecoverableCents {cancelledOrRefusedRenewalForRelief := true, willful := true, cardholderInjured := true, actualDamagesCents := 333, attorneyFeesCents := 20000, costsCents := 0} == 20000)

-- not a card issuer (P01): duties are on card issuers
#guard (maxDamagesJudgmentCents {isCardIssuer := false, gaveUntrueInfoKnowingly := true, willful := true, cardholderInjured := true, actualDamagesCents := 10000} == 0)

-- no violation at all (P04): no violation of section
#guard (feesAndCostsRecoverableCents {willful := true, cardholderInjured := true, actualDamagesCents := 10000, attorneyFeesCents := 5000, costsCents := 1000} == 0)

end CaliforniaLaw.CIV.S1747_70
