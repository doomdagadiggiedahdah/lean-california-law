/-!
# Civil Code § 1748.1

Status: **passed**

## The law

Stats. 2005, Ch. 426, Sec. 1 (AB 746, 2005-06 session). In force from 2006-01-01.

**P01** (a) No retailer in any sales, service, or lease transaction with a consumer may impose a surcharge on a cardholder who elects to use a credit card in lieu of payment by cash, check, or similar means.

**P02** A retailer may, however, offer discounts for the purpose of inducing payment by cash, check, or other means not involving the use of a credit card, provided that the discount is offered to all prospective buyers.

**P03** (b) Any retailer who willfully violates this section by imposing a
surcharge on a cardholder who elects to use a credit card and who fails to pay that amount to the cardholder within 30 days of a written demand by the cardholder to the retailer by certified mail, shall be liable to the cardholder for three times the amount at which actual damages are assessed.

**P04** The cardholder shall also be entitled to recover reasonable attorney’s fees and costs incurred in the action.

**P05** A cause of action under this section may be brought in small claims court, if it does not exceed the jurisdiction of that court, or in any other appropriate court.

**P06** (c) A consumer shall not be deemed to have elected to use a credit card in lieu of another means of payment for purposes of this section in a transaction with a retailer if only credit cards are accepted by that retailer in payment for an order made by a consumer over a telephone, and only cash is accepted at a public store or other facility
of the same retailer.

**P07** (d) Charges for third-party credit card guarantee services, when added to the price charged by the retailer if cash were to be paid, shall be deemed surcharges for purposes of this section even if they are payable directly to the third party or are charged separately.

**P08** (e) It is the intent of the Legislature to promote the effective operation of the free market and protect consumers from deceptive price increases for goods and services by prohibiting credit card surcharges and encouraging the availability of discounts by those retailers who wish to offer a lower price for goods and services purchased by some form of payment other than credit card.

**P09** (f) This section does not apply to charges for payment by credit card or debit card that are made by an electrical, gas, or water corporation and
approved by the Public Utilities Commission pursuant to Section 755 of the Public Utilities Code.
-/

/-!
## Choices made where the text is open

- Header gap: the discount rule (P02) requires the discount to be offered to all prospective buyers, but the header has no fact for this. A discount is modelled as simply not being a surcharge (cardSurchargeCents = 0). A person must decide how a discount not offered to all buyers is treated.
- P03: "three times the amount at which actual damages are assessed" is read as 3 x actualDamagesCents, not 3 x the surcharge.
- P03: "fails to pay that amount" is read as the retailer not repaying the surcharge within 30 days of a certified-mail written demand; all three of willful, demand and non-repayment are required.
- P06: the telephone-only-cards and store-only-cash exception is read as removing the election, so no surcharge is prohibited at all.
- P07: third-party guarantee charges are added to the card surcharge, and any positive total is a prohibited surcharge.
- Whether the demand must come before suit, or whether a surcharge refund after the 30 days cures liability, is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says a discount is allowed only if offered to all prospective buyers. The section does not say that a discount offered selectively is itself a surcharge, so the model does not treat it as one, which is a fair reading.
- P04 attorney's fees and P05 forum are not modeled. Both are documented as out of scope.
-/

namespace CaliforniaLaw.CIV.S1748_1

/-- A retailer's charge on a consumer paying by credit card (P01-P09). -/
structure Case where
  /-- The transaction is a sales, service or lease transaction between a retailer and a consumer (P01). -/
  isRetailTransaction : Bool := true
  /-- The cardholder elected to use a credit card instead of cash, check or similar means (P01). -/
  cardholderUsedCreditCard : Bool := false
  /-- Extra amount in cents charged because a credit card was used (0 if none), not counting
  third-party guarantee charges (P01). -/
  cardSurchargeCents : Nat := 0
  /-- Charges in cents for third-party credit card guarantee services, payable directly to the
  third party or charged separately; these count as surcharges (P07). -/
  thirdPartyGuaranteeChargeCents : Nat := 0
  /-- The retailer accepts only credit cards for telephone orders, and only cash at its public
  store or facility; then the consumer is not deemed to have elected the card (P06). -/
  cardOnlyByPhoneAndCashOnlyInStore : Bool := false
  /-- The charge is a credit/debit card payment charge made by an electrical, gas, or water
  corporation and approved by the Public Utilities Commission under PU Code 755 (P09). -/
  utilityChargeApprovedByPUC : Bool := false
  /-- The retailer willfully violated the section by imposing the surcharge (P03). -/
  willful : Bool := false
  /-- The cardholder made a written demand by certified mail for repayment (P03). -/
  writtenDemandByCertifiedMail : Bool := false
  /-- The retailer paid the surcharge back to the cardholder within 30 days of that demand (P03). -/
  repaidWithin30Days : Bool := false
  /-- Actual damages assessed, in cents (P03). -/
  actualDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the retailer imposed a prohibited surcharge (P01, P06, P07, P09). A cash discount
offered to all prospective buyers is not a surcharge (P02) and a lower price is not itself
the card surcharge. -/
/- (a): "No retailer in any sales, service, or lease transaction with a consumer may impose a
surcharge on a cardholder who elects to use a credit card in lieu of payment by cash, check,
or similar means." (c): no election if only cards are accepted by phone and only cash in
store. (d): third-party guarantee charges "shall be deemed surcharges". (f): does not apply to
PUC-approved utility charges. -/
def surchargeProhibited (c : Case) : Bool :=
  c.isRetailTransaction && c.cardholderUsedCreditCard && !c.cardOnlyByPhoneAndCashOnlyInStore &&
    !c.utilityChargeApprovedByPUC &&
    decide (c.cardSurchargeCents + c.thirdPartyGuaranteeChargeCents > 0)

/-- Amount in cents the retailer is liable for as multiplied damages: three times the actual
damages assessed if the retailer willfully imposed a prohibited surcharge and failed to repay
within 30 days of the certified-mail written demand; else 0 (P03). Does NOT cover attorney's
fees and costs (P04). -/
/- (b): "Any retailer who willfully violates this section by imposing a surcharge on a
cardholder ... and who fails to pay that amount to the cardholder within 30 days of a written
demand by the cardholder to the retailer by certified mail, shall be liable to the cardholder
for three times the amount at which actual damages are assessed." -/
def trebleDamagesCents (c : Case) : Nat :=
  if surchargeProhibited c && c.willful && c.writtenDemandByCertifiedMail && !c.repaidWithin30Days
  then 3 * c.actualDamagesCents else 0

def surchargeCase : Case := { cardholderUsedCreditCard := true, cardSurchargeCents := 100 }

#guard surchargeProhibited surchargeCase == true
#guard surchargeProhibited { surchargeCase with cardSurchargeCents := 0 } == false
#guard surchargeProhibited { surchargeCase with cardSurchargeCents := 0, thirdPartyGuaranteeChargeCents := 1 } == true
#guard surchargeProhibited { surchargeCase with cardholderUsedCreditCard := false } == false
#guard surchargeProhibited { surchargeCase with cardOnlyByPhoneAndCashOnlyInStore := true } == false
#guard surchargeProhibited { surchargeCase with utilityChargeApprovedByPUC := true } == false
#guard surchargeProhibited { surchargeCase with isRetailTransaction := false } == false
#guard trebleDamagesCents { surchargeCase with willful := true, writtenDemandByCertifiedMail := true, actualDamagesCents := 500 } == 1500
#guard trebleDamagesCents { surchargeCase with willful := true, writtenDemandByCertifiedMail := true, repaidWithin30Days := true, actualDamagesCents := 500 } == 0
#guard trebleDamagesCents { surchargeCase with willful := false, writtenDemandByCertifiedMail := true, actualDamagesCents := 500 } == 0
#guard trebleDamagesCents { surchargeCase with willful := true, writtenDemandByCertifiedMail := false, actualDamagesCents := 500 } == 0
#guard trebleDamagesCents { surchargeCase with cardSurchargeCents := 0, willful := true, writtenDemandByCertifiedMail := true, actualDamagesCents := 500 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- card surcharge (P01): surcharge on card use
#guard (surchargeProhibited {cardholderUsedCreditCard := true, cardSurchargeCents := 100} == true)

-- one cent surcharge (P01): any surcharge
#guard (surchargeProhibited {cardholderUsedCreditCard := true, cardSurchargeCents := 1} == true)

-- no surcharge (P01 P02): nothing imposed
#guard (surchargeProhibited {cardholderUsedCreditCard := true} == false)

-- third-party guarantee charge only (P07): deemed a surcharge even if paid to third party
#guard (surchargeProhibited {cardholderUsedCreditCard := true, thirdPartyGuaranteeChargeCents := 1} == true)

-- not a retail transaction (P01): only retailer-consumer transactions
#guard (surchargeProhibited {isRetailTransaction := false, cardholderUsedCreditCard := true, cardSurchargeCents := 100} == false)

-- paid by cash (P01): no card elected
#guard (surchargeProhibited {cardSurchargeCents := 100} == false)

-- phone card-only, store cash-only (P06): not deemed to have elected card
#guard (surchargeProhibited {cardholderUsedCreditCard := true, cardSurchargeCents := 100, cardOnlyByPhoneAndCashOnlyInStore := true} == false)

-- PUC-approved utility charge (P09): section does not apply
#guard (surchargeProhibited {cardholderUsedCreditCard := true, cardSurchargeCents := 100, utilityChargeApprovedByPUC := true} == false)

-- treble damages (P03): 3 x 100
#guard (trebleDamagesCents {cardholderUsedCreditCard := true, cardSurchargeCents := 100, willful := true, writtenDemandByCertifiedMail := true, actualDamagesCents := 100} == 300)

-- treble on third-party charge (P03 P07): 3 x 500
#guard (trebleDamagesCents {cardholderUsedCreditCard := true, thirdPartyGuaranteeChargeCents := 500, willful := true, writtenDemandByCertifiedMail := true, actualDamagesCents := 500} == 1500)

-- repaid within 30 days (P03): liability only if not repaid
#guard (trebleDamagesCents {cardholderUsedCreditCard := true, cardSurchargeCents := 100, willful := true, writtenDemandByCertifiedMail := true, repaidWithin30Days := true, actualDamagesCents := 100} == 0)

-- no certified-mail demand (P03): failure must follow a written demand
#guard (trebleDamagesCents {cardholderUsedCreditCard := true, cardSurchargeCents := 100, willful := true, actualDamagesCents := 100} == 0)

-- not willful (P03): requires willful violation
#guard (trebleDamagesCents {cardholderUsedCreditCard := true, cardSurchargeCents := 100, writtenDemandByCertifiedMail := true, actualDamagesCents := 100} == 0)

-- treble with P06 exception (P03 P06): no violation
#guard (trebleDamagesCents {cardholderUsedCreditCard := true, cardSurchargeCents := 100, cardOnlyByPhoneAndCashOnlyInStore := true, willful := true, writtenDemandByCertifiedMail := true, actualDamagesCents := 100} == 0)

-- treble with utility exception (P03 P09): no violation
#guard (trebleDamagesCents {cardholderUsedCreditCard := true, cardSurchargeCents := 100, utilityChargeApprovedByPUC := true, willful := true, writtenDemandByCertifiedMail := true, actualDamagesCents := 100} == 0)

-- zero damages (P03): 3 x 0
#guard (trebleDamagesCents {cardholderUsedCreditCard := true, cardSurchargeCents := 100, willful := true, writtenDemandByCertifiedMail := true} == 0)

end CaliforniaLaw.CIV.S1748_1
