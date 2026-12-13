/-!
# Business and Professions Code § 17603

Status: **passed**

## The law

Stats. 2009, Ch. 350, Sec. 1 (SB 340, 2009-10 session). In force from 2010-12-01.

**P01** In any case in which a business sends any goods, wares, merchandise, or products to a consumer, under a continuous service agreement or automatic renewal of a purchase, without first obtaining the consumer’s affirmative consent as described in Section 17602, the goods, wares, merchandise, or products shall for all purposes be deemed an unconditional gift to the consumer, who may use or dispose of the
same in any manner he or she sees fit without any obligation whatsoever on the consumer’s part to the business, including, but not limited to, bearing the cost of, or responsibility for, shipping any goods, wares, merchandise, or products to the business.
-/

/-!
## Choices made where the text is open

- P01: whether consent met the requirements of Section 17602 is not decided here; the header gives it as one yes/no fact.
- P01: "continuous service agreement or automatic renewal of a purchase" is taken as one yes/no fact covering either.
-/

/-!
## Points a checker marked as unclear or missing

- the timing word 'first' (consent must come before sending) is folded into the affirmativeConsentObtained Bool. Consent obtained after shipping cannot be expressed separately.
-/

namespace CaliforniaLaw.BPC.S17603

/-- Facts about goods sent by a business to a consumer (BPC 17603). -/
structure Case where
  /-- P01: the business sent goods, wares, merchandise, or products to a consumer. -/
  goodsSent : Bool := false
  /-- P01: the goods were sent under a continuous service agreement or automatic renewal of a purchase. -/
  underContinuousServiceOrAutoRenewal : Bool := false
  /-- P01: before sending, the business obtained the consumer's affirmative consent as described in Section 17602 (one yes/no field; whether the Section 17602 requirements were met is decided outside this section). -/
  affirmativeConsentObtained : Bool := false
  deriving DecidableEq, Repr

/-- P01: 1 if the goods are deemed an unconditional gift to the consumer (the consumer may use or dispose of them freely, with no obligation to the business, including shipping cost or responsibility); 0 otherwise. Does NOT cover other remedies or any amount owed. -/
/- "In any case in which a business sends any goods, wares, merchandise, or products to a consumer, under a continuous service agreement or automatic renewal of a purchase, without first obtaining the consumer’s affirmative consent as described in Section 17602, the goods, wares, merchandise, or products shall for all purposes be deemed an unconditional gift to the consumer" -/
def isUnconditionalGift (c : Case) : Nat :=
  if c.goodsSent && c.underContinuousServiceOrAutoRenewal && !c.affirmativeConsentObtained
  then 1 else 0

#guard isUnconditionalGift { goodsSent := true, underContinuousServiceOrAutoRenewal := true } == 1
#guard isUnconditionalGift { goodsSent := true, underContinuousServiceOrAutoRenewal := true, affirmativeConsentObtained := true } == 0
#guard isUnconditionalGift { underContinuousServiceOrAutoRenewal := true } == 0
#guard isUnconditionalGift { goodsSent := true } == 0
#guard isUnconditionalGift {} == 0
#guard isUnconditionalGift { affirmativeConsentObtained := true } == 0
#guard isUnconditionalGift { goodsSent := true, affirmativeConsentObtained := true } == 0
#guard isUnconditionalGift { underContinuousServiceOrAutoRenewal := true, affirmativeConsentObtained := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- auto-renewal shipment without consent (P01): all conditions met: unconditional gift
#guard (isUnconditionalGift {goodsSent := true, underContinuousServiceOrAutoRenewal := true, affirmativeConsentObtained := false} == 1)

-- auto-renewal shipment with consent (P01): consent was obtained first
#guard (isUnconditionalGift {goodsSent := true, underContinuousServiceOrAutoRenewal := true, affirmativeConsentObtained := true} == 0)

-- not under auto-renewal, no consent (P01): only applies to continuous service or automatic renewal
#guard (isUnconditionalGift {goodsSent := true, underContinuousServiceOrAutoRenewal := false, affirmativeConsentObtained := false} == 0)

-- not under auto-renewal, consent (P01): neither condition met
#guard (isUnconditionalGift {goodsSent := true, underContinuousServiceOrAutoRenewal := false, affirmativeConsentObtained := true} == 0)

-- nothing sent (P01): no goods sent, nothing to deem a gift
#guard (isUnconditionalGift {goodsSent := false, underContinuousServiceOrAutoRenewal := true, affirmativeConsentObtained := false} == 0)

-- nothing sent, consent (P01): no goods sent
#guard (isUnconditionalGift {goodsSent := false, underContinuousServiceOrAutoRenewal := true, affirmativeConsentObtained := true} == 0)

-- nothing sent, no agreement (P01): no goods sent
#guard (isUnconditionalGift {goodsSent := false, underContinuousServiceOrAutoRenewal := false, affirmativeConsentObtained := false} == 0)

-- nothing sent, no agreement, consent (P01): no goods sent
#guard (isUnconditionalGift {goodsSent := false, underContinuousServiceOrAutoRenewal := false, affirmativeConsentObtained := true} == 0)

-- defaults (P01): nothing sent
#guard (isUnconditionalGift {} == 0)

-- consent flips gift off (P01): without consent 1, with consent 0
#guard (isUnconditionalGift {goodsSent := true, underContinuousServiceOrAutoRenewal := true} + isUnconditionalGift {goodsSent := true, underContinuousServiceOrAutoRenewal := true, affirmativeConsentObtained := true} == 1)

-- gift via decide (P01): unconditional gift
#guard (decide (isUnconditionalGift {goodsSent := true, underContinuousServiceOrAutoRenewal := true, affirmativeConsentObtained := false} = 1))

-- agreement required (P01): same facts except agreement: 1 vs 0
#guard (isUnconditionalGift {goodsSent := true, underContinuousServiceOrAutoRenewal := true} - isUnconditionalGift {goodsSent := true} == 1)

end CaliforniaLaw.BPC.S17603
