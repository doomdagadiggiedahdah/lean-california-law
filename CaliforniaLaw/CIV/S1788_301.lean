/-!
# Civil Code § 1788.301

Status: **passed**

## The law

Stats. 2021, Ch. 454, Sec. 1 (AB 1405, 2021-22 session). In force from 2022-01-01.

**P01** For purposes of this title:

**P02** (a) “Debt settlement provider” means a person who, for compensation and on behalf of a consumer, provides debt settlement services.

**P03** (b) “Debt settlement services” means any of the following:

**P04** (1) Providing advice, or offering to act or acting as an intermediary, including, but not limited to, offering debt negotiation, debt reduction, or debt relief services between a consumer and one or more of the consumer’s creditors, if the primary purpose of that advice or action is to obtain a settlement for less than the full amount of the debt.

**P05** (2) Advising, encouraging, or counseling a consumer to accumulate funds in an account for future payment of a reduced amount of debt to one or more of the consumer’s creditors.

**P06** (c) “Settlement account” means a depository account established and used for the purpose of holding funds of a consumer to be distributed to a creditor in the event of a settlement of a consumer’s debt with the creditor.

**P07** (d) “Consumer” means a person who is allegedly legally responsible for a debt.

**P08** (e) “Person” means a natural person or entity, whether a corporation, partnership, association, trust, limited liability company, cooperative, or other organization.

**P09** (f) “Creditor” means the person who originated the debt or is assigned, or has purchased for collection, a
debt for which a consumer is allegedly legally responsible.

**P10** (g) “Debt” means money, whether in principal, interest, fees, or other charges, which is due or owing or alleged to be due or owing from a natural person to another person and incurred primarily for personal, family, or household purposes.

**P11** (h) “Payment processor” means a person who provides payment processing services.

**P12** (i) “Payment processing services” means accepting, maintaining, holding, or distributing funds, or facilitating the acceptance, maintenance, holding, or distribution of funds, on behalf of a consumer for the purpose of facilitating debt settlement services.
-/

/-!
## Choices made where the text is open

- In (b)(1) the "primary purpose" condition is read as attaching to the whole of paragraph (1) (advice, offering or acting as intermediary) and not to (b)(2). Is that right?
- "Debt settlement provider" is also required to deal with a "debt" as defined in (g) (natural person, personal/family/household purposes), since the header facts and the definition of "consumer" tie to it; the text of (a) does not say this expressly.
- The header has no facts for "settlement account" (P06) or "creditor" (P09), so they are not modelled; functions may be missing from the header.
- A payment processor is required to be a "person" (P08) and the funds handling must be on behalf of a consumer for debt settlement services; "consumer" status of the other party is not a separate header fact there.
- Payment processor where the consumer/debt facts (otherPartyAllegedlyResponsibleForDebt, natural-person debt, personal purpose) are false: P12 says "on behalf of a consumer", but whether the function must re-check the consumer and debt definitions beyond handlesFundsOnBehalfOfConsumer is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- P05's 'one or more of the consumer's creditors' and P04's 'between a consumer and ... creditors' are folded into single flags. That is fair.
- Not modelled: the definitions of settlement account (P06) and creditor (P09). isPaymentProcessor does not check that the person served is a 'consumer' with a P10 debt; the field name 'onBehalfOfConsumer' assumes it.
-/

namespace CaliforniaLaw.CIV.S1788_301

/-- Facts about one person and one debt relationship, for the definitions of this title. -/
structure Case where
  /-- The person is a natural person or any entity (corporation, partnership, association, trust, LLC, cooperative, other organization) (P08). -/
  isPerson : Bool := true
  /-- The person acts for compensation (P02). -/
  forCompensation : Bool := false
  /-- The person acts on behalf of a consumer (P02). -/
  onBehalfOfConsumer : Bool := false
  /-- The person gives advice, or offers to act or acts as an intermediary (including debt negotiation, reduction or relief) between a consumer and one or more of the consumer's creditors (P04). -/
  advisesOrIntermediatesWithCreditors : Bool := false
  /-- The primary purpose of that advice or action is to obtain a settlement for less than the full amount of the debt (P04). -/
  primaryPurposeSettleForLess : Bool := false
  /-- The person advises, encourages, or counsels a consumer to accumulate funds in an account for future payment of a reduced amount of debt to creditors (P05). -/
  advisesAccumulatingFundsForReducedPayment : Bool := false
  /-- The other party is allegedly legally responsible for the debt, i.e. a consumer (P07). -/
  otherPartyAllegedlyResponsibleForDebt : Bool := false
  /-- The money is due or owing, or alleged to be, from a natural person to another person (principal, interest, fees or other charges) (P10). -/
  moneyOwedOrAllegedlyOwedByNaturalPerson : Bool := false
  /-- The money was incurred primarily for personal, family, or household purposes (P10). -/
  incurredPrimarilyPersonalFamilyHousehold : Bool := false
  /-- The person accepts, maintains, holds, or distributes funds, or facilitates that, on behalf of a consumer (P12). -/
  handlesFundsOnBehalfOfConsumer : Bool := false
  /-- That funds handling is for the purpose of facilitating debt settlement services (P12). -/
  forPurposeOfFacilitatingDebtSettlement : Bool := false
  deriving DecidableEq, Repr

/-- Whether the person is a "debt settlement provider" (P02-P05, P07, P10): a person who, for compensation and on behalf of a consumer, provides debt settlement services (either P04 with its primary-purpose condition, or P05), where the consumer is allegedly responsible for a debt that is a consumer "debt" (P10). Does not cover the duties in other sections. -/
/- "(a) 'Debt settlement provider' means a person who, for compensation and on behalf of a consumer, provides debt settlement services."
   "(b) ... (1) Providing advice, or offering to act or acting as an intermediary ... if the primary purpose of that advice or action is to obtain a settlement for less than the full amount of the debt. (2) Advising, encouraging, or counseling a consumer to accumulate funds in an account for future payment of a reduced amount of debt ..."
   Reading: the primary-purpose condition attaches to (1) only, not (2). -/
def isDebtSettlementProvider (c : Case) : Bool :=
  c.isPerson && c.forCompensation && c.onBehalfOfConsumer &&
  ((c.advisesOrIntermediatesWithCreditors && c.primaryPurposeSettleForLess) ||
   c.advisesAccumulatingFundsForReducedPayment) &&
  c.otherPartyAllegedlyResponsibleForDebt &&
  c.moneyOwedOrAllegedlyOwedByNaturalPerson && c.incurredPrimarilyPersonalFamilyHousehold

/-- Whether the person is a "payment processor" (P11, P12): a person who provides payment processing services. Does not cover other duties. -/
/- "(h) 'Payment processor' means a person who provides payment processing services. (i) 'Payment processing services' means accepting, maintaining, holding, or distributing funds, or facilitating ..., on behalf of a consumer for the purpose of facilitating debt settlement services." -/
def isPaymentProcessor (c : Case) : Bool :=
  c.isPerson && c.handlesFundsOnBehalfOfConsumer && c.forPurposeOfFacilitatingDebtSettlement

#guard isDebtSettlementProvider { } == false
#guard isDebtSettlementProvider { forCompensation := true, onBehalfOfConsumer := true, advisesOrIntermediatesWithCreditors := true, primaryPurposeSettleForLess := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true } == true
#guard isDebtSettlementProvider { forCompensation := true, onBehalfOfConsumer := true, advisesOrIntermediatesWithCreditors := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true } == false
#guard isDebtSettlementProvider { forCompensation := true, onBehalfOfConsumer := true, advisesAccumulatingFundsForReducedPayment := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true } == true
#guard isDebtSettlementProvider { onBehalfOfConsumer := true, advisesAccumulatingFundsForReducedPayment := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true } == false
#guard isDebtSettlementProvider { forCompensation := true, advisesAccumulatingFundsForReducedPayment := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true } == false
#guard isDebtSettlementProvider { forCompensation := true, onBehalfOfConsumer := true, advisesAccumulatingFundsForReducedPayment := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true } == false
#guard isDebtSettlementProvider { isPerson := false, forCompensation := true, onBehalfOfConsumer := true, advisesAccumulatingFundsForReducedPayment := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true } == false
#guard isDebtSettlementProvider { forCompensation := true, onBehalfOfConsumer := true, advisesAccumulatingFundsForReducedPayment := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true } == false
#guard isPaymentProcessor { } == false
#guard isPaymentProcessor { handlesFundsOnBehalfOfConsumer := true, forPurposeOfFacilitatingDebtSettlement := true } == true
#guard isPaymentProcessor { handlesFundsOnBehalfOfConsumer := true } == false
#guard isPaymentProcessor { forPurposeOfFacilitatingDebtSettlement := true } == false
#guard isPaymentProcessor { isPerson := false, handlesFundsOnBehalfOfConsumer := true, forPurposeOfFacilitatingDebtSettlement := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- provider via settlement advice (P02 P04 P07 P10): all elements of P02 with P04
#guard (isDebtSettlementProvider {forCompensation := true, onBehalfOfConsumer := true, advisesOrIntermediatesWithCreditors := true, primaryPurposeSettleForLess := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == true)

-- provider via accumulate funds advice (P02 P05 P07 P10): P05 service
#guard (isDebtSettlementProvider {forCompensation := true, onBehalfOfConsumer := true, advisesAccumulatingFundsForReducedPayment := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == true)

-- intermediary without settle-for-less purpose (P04): P04 needs primary purpose
#guard (isDebtSettlementProvider {forCompensation := true, onBehalfOfConsumer := true, advisesOrIntermediatesWithCreditors := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == false)

-- purpose but no advice or intermediation (P04): no service
#guard (isDebtSettlementProvider {forCompensation := true, onBehalfOfConsumer := true, primaryPurposeSettleForLess := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == false)

-- no compensation (P02): for compensation required
#guard (isDebtSettlementProvider {onBehalfOfConsumer := true, advisesOrIntermediatesWithCreditors := true, primaryPurposeSettleForLess := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == false)

-- not on behalf of consumer (P02): on behalf of a consumer required
#guard (isDebtSettlementProvider {forCompensation := true, advisesAccumulatingFundsForReducedPayment := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == false)

-- not a person (P02 P08): must be a person
#guard (isDebtSettlementProvider {isPerson := false, forCompensation := true, onBehalfOfConsumer := true, advisesAccumulatingFundsForReducedPayment := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == false)

-- business debt (P10): not personal, family, household
#guard (isDebtSettlementProvider {forCompensation := true, onBehalfOfConsumer := true, advisesAccumulatingFundsForReducedPayment := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true} == false)

-- debt not owed by natural person (P10): debt must be from a natural person
#guard (isDebtSettlementProvider {forCompensation := true, onBehalfOfConsumer := true, advisesAccumulatingFundsForReducedPayment := true, otherPartyAllegedlyResponsibleForDebt := true, incurredPrimarilyPersonalFamilyHousehold := true} == false)

-- other party not allegedly responsible (P07): not a consumer
#guard (isDebtSettlementProvider {forCompensation := true, onBehalfOfConsumer := true, advisesAccumulatingFundsForReducedPayment := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == false)

-- defaults (P02): nothing
#guard (isDebtSettlementProvider {} == false)

-- both services (P04 P05): either suffices
#guard (isDebtSettlementProvider {forCompensation := true, onBehalfOfConsumer := true, advisesOrIntermediatesWithCreditors := true, primaryPurposeSettleForLess := true, advisesAccumulatingFundsForReducedPayment := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == true)

-- payment processor (P11 P12): provides payment processing services
#guard (isPaymentProcessor {handlesFundsOnBehalfOfConsumer := true, forPurposeOfFacilitatingDebtSettlement := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == true)

-- payment processor needs no compensation (P11 P12): no compensation element
#guard (isPaymentProcessor {forCompensation := false, handlesFundsOnBehalfOfConsumer := true, forPurposeOfFacilitatingDebtSettlement := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == true)

-- handles funds, other purpose (P12): purpose required
#guard (isPaymentProcessor {handlesFundsOnBehalfOfConsumer := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == false)

-- purpose but no funds handling (P12): no services
#guard (isPaymentProcessor {forPurposeOfFacilitatingDebtSettlement := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == false)

-- payment processor not a person (P08 P11): must be a person
#guard (isPaymentProcessor {isPerson := false, handlesFundsOnBehalfOfConsumer := true, forPurposeOfFacilitatingDebtSettlement := true, otherPartyAllegedlyResponsibleForDebt := true, moneyOwedOrAllegedlyOwedByNaturalPerson := true, incurredPrimarilyPersonalFamilyHousehold := true} == false)

-- payment processor defaults (P11): nothing
#guard (isPaymentProcessor {} == false)

end CaliforniaLaw.CIV.S1788_301
