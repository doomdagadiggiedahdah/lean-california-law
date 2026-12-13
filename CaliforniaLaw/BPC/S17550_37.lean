/-!
# Business and Professions Code § 17550.37

Status: **passed**

## The law

Stats. 2016, Ch. 517, Sec. 4 (AB 2106, 2015-16 session). In force from 2017-01-01.

**P01** (a) “Person aggrieved,” as used in this article, means a passenger, as defined in Section 17550.3, located in California at the time of sale, or a person located in California at the time of sale who made any payment on behalf of the passenger for air or sea transportation or travel services, who has sustained a loss as a result of the failure of a seller of travel to refund payments made by or on behalf of a passenger as payment for air or sea transportation or travel services, where a refund is due as a result of the bankruptcy, insolvency, cessation of operations, or material failure to provide the transportation or travel services purchased by the passenger, regardless of whether the passenger or a person making
payment on behalf of the passenger initially contracted with that seller of travel. “Loss,” as used herein, shall be limited to losses that are incurred in a transaction with a seller of travel who, at the time of sale, was registered pursuant to Section 17550.20, and who had been a paid participant at any time during the period commencing with 18 months previous to the time of sale, and ending with the expiration of the applicable time period provided in law for the filing of a civil, administrative, or other available action under the law that is available to the person aggrieved. “Person aggrieved” shall not mean or include a passenger, or person making payment on behalf of a passenger, in a transaction where the air or sea transportation or travel services are furnished by a business entity that is located and providing transportation or travel services outside of the United States and is not
in compliance with Article 2.6 (commencing with Section 17550).

**P02** (b) Any person aggrieved who files a claim for payment from the Travel Consumer Restitution Fund thereby waives his or her right to bring any action at law or equity that is against the seller of travel as to whom the claim is made and arises from the transaction that is the subject of the claim against the restitution fund.

**P03** The claim form required by Section 17550.46 shall include a clear and conspicuous notice of the waiver.

**P04** (c) The waiver of rights provided for by subdivision (b) shall not apply to any claimant whose claim is denied on any of the following grounds, as set forth in the statement of decision required by subdivision (d) of Section 17550.47:

**P05** (1) The seller of travel had not been a paid-up participant in the Travel Consumer Restitution Fund at any time during the period of time provided in subdivision (a).

**P06** (2) The seller of travel was not, at the time of sale, registered pursuant to Section 17550.20.

**P07** (3) The claimant was not located in California at the time of sale, as required by subdivision (a).
-/

/-!
## Choices made where the text is open

- P01 says "paid participant" and P05 says "paid-up participant". They may or may not mean the same; I treated them as the same (header facts use one idea for each).
- P01: the California-location requirement applies to the passenger or to the payer, whichever is the claimant; I use the one fact inCaliforniaAtSale for the claimant.
- P02: a claim that was filed but not yet decided (denial = notDenied) is treated as waived.
- P01: "the applicable time period" for the paid-participant window is not defined here; I rely on the header fact.
- The header's claim-denial ground comes from the statement of decision (Section 17550.47), which is not in this section.
- Whether a claimant who is not a "person aggrieved" but files a Fund claim (denied on an unlisted ground or not denied) waives the right to sue; P02 speaks only of "any person aggrieved who files".
-/

/-!
## Points a checker marked as unclear or missing

- P02 says 'any person aggrieved who files a claim' waives, but rightToSueWaived does not require isPersonAggrieved. P07 exempts claimants denied for not being in California, who by definition are not persons aggrieved. That implies the legislature treated all claimants as subject to the waiver, so the code's reading is defensible.
- the waiver's scope (only actions against that seller arising from that transaction, P02) and the claim-form notice (P03) are not modelled.
- the P01 'located outside the US and providing services outside the US and noncompliant' test is one Bool.
-/

namespace CaliforniaLaw.BPC.S17550_37

/-- Role of the claimant (P01). -/
inductive Role where
  | passenger
  | payerOnBehalfOfPassenger
  | other
  deriving DecidableEq, Repr

/-- Why a Restitution Fund claim was denied (P04-P07). -/
inductive DenialGround where
  | sellerNotPaidUpParticipant
  | sellerNotRegistered
  | claimantNotInCalifornia
  | otherGround
  | notDenied
  deriving DecidableEq, Repr

/-- Facts about a claimant against a seller of travel. -/
structure Case where
  /-- P01: the claimant's role. -/
  role : Role := Role.passenger
  /-- P01: claimant was located in California at the time of sale. -/
  inCaliforniaAtSale : Bool := false
  /-- P01: claimant sustained a loss from the seller's failure to refund payments. -/
  sustainedLossFromNoRefund : Bool := false
  /-- P01: a refund is due because of bankruptcy, insolvency, cessation of operations, or material failure to provide the services. -/
  refundDueForListedReason : Bool := false
  /-- P01: the seller was registered under Section 17550.20 at the time of sale. -/
  sellerRegisteredAtSale : Bool := false
  /-- P01: the seller was a paid participant in the Fund at some time from 18 months before sale until the end of the period for filing an action. -/
  sellerPaidParticipantInPeriod : Bool := false
  /-- P01: services were furnished by a business entity located and operating outside the United States that is not in compliance with Article 2.6 (Section 17550 etc.). -/
  foreignNoncompliantProvider : Bool := false
  /-- P02: the claimant filed a claim for payment from the Travel Consumer Restitution Fund. -/
  filedFundClaim : Bool := false
  /-- P04: ground on which the claim was denied, per the statement of decision. -/
  denial : DenialGround := DenialGround.notDenied
  deriving DecidableEq, Repr

/-- True if the claimant is a "person aggrieved" with a covered loss (P01). -/
/- P01: "'Person aggrieved' ... means a passenger ... located in California at the time of sale, or a person located in California at the time of sale who made any payment on behalf of the passenger ..., who has sustained a loss as a result of the failure of a seller of travel to refund payments ... where a refund is due as a result of the bankruptcy, insolvency, cessation of operations, or material failure ... 'Loss' ... shall be limited to losses that are incurred in a transaction with a seller of travel who, at the time of sale, was registered pursuant to Section 17550.20, and who had been a paid participant at any time during the period ... 'Person aggrieved' shall not mean or include a passenger, or person making payment on behalf of a passenger, in a transaction where the air or sea transportation or travel services are furnished by a business entity that is located and providing transportation or travel services outside of the United States and is not in compliance with Article 2.6."
   All conditions are conjunctive. -/
def isPersonAggrieved (c : Case) : Bool :=
  (c.role == Role.passenger || c.role == Role.payerOnBehalfOfPassenger)
    && c.inCaliforniaAtSale && c.sustainedLossFromNoRefund && c.refundDueForListedReason
    && c.sellerRegisteredAtSale && c.sellerPaidParticipantInPeriod && !c.foreignNoncompliantProvider

/-- True if the claimant has waived the right to sue the seller (P02, P04-P07): filed a Fund claim and the denial was not on a listed ground. -/
/- P02: "Any person aggrieved who files a claim for payment from the Travel Consumer Restitution Fund thereby waives his or her right to bring any action ..."
   P04: "The waiver ... shall not apply to any claimant whose claim is denied on any of the following grounds: (1) not a paid-up participant ... (2) not registered ... (3) claimant not located in California."
   Waived = filed a claim and the denial is not one of those three grounds. -/
def rightToSueWaived (c : Case) : Bool :=
  c.filedFundClaim
    && !(c.denial == DenialGround.sellerNotPaidUpParticipant
         || c.denial == DenialGround.sellerNotRegistered
         || c.denial == DenialGround.claimantNotInCalifornia)

def baseCase : Case :=
  { inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true,
    sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true }

#guard isPersonAggrieved baseCase == true
#guard isPersonAggrieved { baseCase with role := Role.payerOnBehalfOfPassenger } == true
#guard isPersonAggrieved { baseCase with role := Role.other } == false
#guard isPersonAggrieved { baseCase with inCaliforniaAtSale := false } == false
#guard isPersonAggrieved { baseCase with sellerRegisteredAtSale := false } == false
#guard isPersonAggrieved { baseCase with sellerPaidParticipantInPeriod := false } == false
#guard isPersonAggrieved { baseCase with refundDueForListedReason := false } == false
#guard isPersonAggrieved { baseCase with sustainedLossFromNoRefund := false } == false
#guard isPersonAggrieved { baseCase with foreignNoncompliantProvider := true } == false
#guard rightToSueWaived { filedFundClaim := true } == true
#guard rightToSueWaived { filedFundClaim := false } == false
#guard rightToSueWaived { filedFundClaim := true, denial := DenialGround.otherGround } == true
#guard rightToSueWaived { filedFundClaim := true, denial := DenialGround.sellerNotRegistered } == false
#guard rightToSueWaived { filedFundClaim := true, denial := DenialGround.sellerNotPaidUpParticipant } == false
#guard rightToSueWaived { filedFundClaim := true, denial := DenialGround.claimantNotInCalifornia } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- passenger all conditions (P01): all P01 elements
#guard (isPersonAggrieved {role := Role.passenger, inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true} == true)

-- payer on behalf (P01): payer on behalf is covered
#guard (isPersonAggrieved {role := Role.payerOnBehalfOfPassenger, inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true} == true)

-- other role (P01): only passenger or payer
#guard (isPersonAggrieved {role := Role.other, inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true} == false)

-- not in California (P01): must be located in California at sale
#guard (isPersonAggrieved {inCaliforniaAtSale := false, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true} == false)

-- no loss (P01): must sustain loss
#guard (isPersonAggrieved {inCaliforniaAtSale := true, sustainedLossFromNoRefund := false, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true} == false)

-- refund not due for listed reason (P01): refund must be due from bankruptcy etc.
#guard (isPersonAggrieved {inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := false, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true} == false)

-- seller not registered (P01): loss limited to registered sellers
#guard (isPersonAggrieved {inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := false, sellerPaidParticipantInPeriod := true} == false)

-- seller not paid participant (P01): loss limited to paid participants in period
#guard (isPersonAggrieved {inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := false} == false)

-- foreign noncompliant provider (P01): excluded
#guard (isPersonAggrieved {inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true, foreignNoncompliantProvider := true} == false)

-- aggrieved filed, not denied: waived (P02): filing waives
#guard (rightToSueWaived {inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true, filedFundClaim := true, denial := DenialGround.notDenied} == true)

-- aggrieved filed, denied other ground: waived (P02 P04): unlisted ground keeps waiver
#guard (rightToSueWaived {inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true, filedFundClaim := true, denial := DenialGround.otherGround} == true)

-- aggrieved not filed (P02): waiver only on filing
#guard (rightToSueWaived {inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true, filedFundClaim := false} == false)

-- denied not paid-up (P04 P05): listed ground, no waiver
#guard (rightToSueWaived {inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true, filedFundClaim := true, denial := DenialGround.sellerNotPaidUpParticipant} == false)

-- denied not registered (P04 P06): listed ground, no waiver
#guard (rightToSueWaived {inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true, filedFundClaim := true, denial := DenialGround.sellerNotRegistered} == false)

-- denied not in California (P04 P07): listed ground, no waiver
#guard (rightToSueWaived {inCaliforniaAtSale := true, sustainedLossFromNoRefund := true, refundDueForListedReason := true, sellerRegisteredAtSale := true, sellerPaidParticipantInPeriod := true, filedFundClaim := true, denial := DenialGround.claimantNotInCalifornia} == false)

end CaliforniaLaw.BPC.S17550_37
