/-!
# Business and Professions Code § 17550.15

Status: **passed**

## The law

Stats. 2015, Ch. 253, Sec. 1 (AB 1107, 2015-16 session). In force from 2016-01-01.

**P01** (a) This section applies to a seller of travel as defined in Section 17550.1.

**P02** (b) The seller of travel shall deposit directly into a trust account in a federally insured bank, savings and loan association, or credit union 100 percent of all sums received from any person or entity, including, but not limited to, those payments made in cash, by credit card, or any other method of payment, for air or sea transportation for any person, or for any travel services offered by the seller of travel, and any refunds made by carriers or providers of travel services.

**P03** This subdivision does not require that a seller of travel establish a separate trust account for
each transaction.

**P04** (c) The seller of travel shall not in any manner encumber the corpus of the trust account and shall not withdraw money therefrom except as follows:

**P05** (1) In partial or full payment to the carrier for transportation, or to the provider of travel services, for the services or transportation purchased by the passenger.

**P06** (2) In partial or full payment to the carrier or provider of travel services if payment is made by wire transfer directly to an account of the Airlines Reporting Corporation, or by check or draft paid to the Airlines Reporting Corporation for the transportation or services contracted for by the passenger.

**P07** (3) Upon delivery of all
tickets or vouchers necessary for the passenger to obtain from the carrier or provider of travel services the transportation or services purchased by the passenger, at which time the seller of travel may withdraw the portion of the sum paid by the passenger that is due the seller of travel as compensation for sale of the transportation or travel services to that passenger.

**P08** Tickets or vouchers shall be deemed delivered if personally delivered, turned over to an independent third-party delivery service for regular delivery to the passenger at the address designated by the passenger on the next business day, or deposited in the United States mail with first-class postage prepaid.

**P09** (4) Upon full payment to the provider of transportation or travel services, directly to the trust account identified in the registration of another seller of travel to
whom the funds are paid, or to another registered seller of travel whose registration states that the other registered seller of travel is exempt pursuant to subdivision (b) or (c) of Section 17550.16 from the requirements of this section, of the total amount that is required by the carrier or provider of transportation or travel services or other registered seller of travel in order to provide the transportation or services purchased by the passenger, at which time the seller of travel may withdraw from the trust account that portion of the sum paid by the passenger which is commission due the seller of travel for sale of the transportation or travel services to that passenger.

**P10** (5) To make refunds to the passenger.

**P11** (d) Subdivision (c) shall not prevent payment of the interest earned
on the trust account to the seller of travel.

**P12** (e) The seller of travel shall serve as trustee of the trust accounts required by this article.

**P13** If an individual person is the seller of travel, the individual person shall be the trustee; if the seller of travel is a corporation, partnership, limited liability company, or other legal entity, a managing partner or partners, or the chief executive officer of the corporation, or executive officer or manager of a limited liability company shall be the trustee.

**P14** The trustee may designate in writing that an officer or employee may manage the trust account if that officer or employee is under the trustee’s supervision and control, and the original of that writing is on file with the Attorney General’s office.

**P15** (f) (1) Except as
otherwise provided in this section, all trust accounts required by this article shall be maintained at a branch of a federally insured bank, savings and loan association, or credit union.

**P16** (2) The seller of travel shall file with the Attorney General an irrevocable agreement in writing allowing the Attorney General, a district attorney, or their representatives, upon written request, to examine and obtain copies of all business records, including, but not limited to, those related to the trust account wherever those records may be, and including, but not limited to, those records relating to any travel business account, or any account used for any travel business transaction, or account to which trust funds have been deposited.

**P17** The statement shall indicate that the authorization remains in effect as long as the seller of travel, financial
institution, or other custodian of records retains records.

**P18** (3) A seller of travel shall maintain all business records described in paragraph (2) for a minimum period of three years.

**P19** (4) The Attorney General may maintain an action for recovery of examination costs and expenses in any court of competent jurisdiction, and may recover his or her reasonable costs and attorney’s fees as an item of costs, as provided for in paragraph (10) of subdivision (a) and paragraph (5) of subdivision (c) of Section 1033.5 of the Code of Civil Procedure.

**P20** Costs and expenses for an examination under this section shall be paid for by the seller of travel if the Attorney General bills the seller of travel for those costs and expenses, provided that the
examination shows that the seller of travel has failed to comply with any requirements of this chapter.

**P21** (g) Every seller of travel has a fiduciary responsibility with respect to all sums received for transportation or travel services.

**P22** (h) The following are deemed to be held in trust for passengers:

**P23** (1) All sums received by the seller of travel for transportation or travel services whether or not required to be deposited in an actual trust account and regardless of whether any of these sums were required to be deposited or actually were deposited in a trust account.

**P24** (2) All property with which any of the sums described in paragraph (1) has been commingled if any of these sums cannot be identified because of the commingling.

**P25** (i) Upon any judicially ordered distribution of any money or property required to be held in trust and after all expenses of distribution approved by the court have been paid, every passenger has a claim on the trust for payments made for transportation and other travel services not provided.

**P26** Unless a passenger can identify his or her funds in the trust within the time established by the court, each passenger shall receive a proportional share based on the amount paid.

**P27** (j) The seller of travel is not required to comply with the direct deposit requirement set forth in subdivision (b) if all of the following
apply:

**P28** (1) The payment is made by credit card.

**P29** (2) The seller of travel does not deposit, negotiate, or factor the credit card charge or otherwise seek or obtain payment of the credit card charge or the crediting of the amount of the credit card charge to any account over which the seller of travel has any control.

**P30** (3) (A) If the charge includes transportation, the carrier that is to provide the transportation processes the credit card charge.

**P31** (B) If the charge is only for services, the provider of services processes the credit card charge.

**P32** (k) In lieu of the trust account required by this
article, an adequate bond as set forth in Section 17550.11 may be maintained by the seller of travel.

**P33** Prior to the advertisement of transportation or services, or both, by the seller of travel, the seller of travel shall file a copy of that bond with the Attorney General.
-/

/-!
## Choices made where the text is open

- If a bond is maintained but not filed with the Attorney General before advertising, I read the deposit duty as still applying (bond excuses only when both hold). Please confirm.
- If a charge includes both transportation and services, I apply P30 (carrier processes) because it "includes transportation"; P31 says "only for services". Please confirm.
- withdrawalAllowed does not check isSellerOfTravel; a non-seller is not addressed by the withdrawal rules. The header has no fact for whether the seller has actually established a trust account.
- P08 delivery: any of the three listed methods counts as delivered; P07 says "all tickets or vouchers" and the header has only one delivery fact, so I assume it covers all of them.
- P09 commission: I treat the single header flag as covering all three payee alternatives (provider, other seller's trust account, exempt seller) and the "total amount required".
- Withdrawal for "payCarrierOrProvider" and "refundToPassenger" are allowed unconditionally; the text does not require that the amount match what the passenger bought (amount is out of scope).
- An adequate bond maintained but not filed with the Attorney General before advertising: P32 lets a bond replace the trust account, and P33 only adds a separate duty to file a copy before advertising. It is unclear whether failing to file removes the bond's in-lieu effect.
- A withdrawal for compensation (P07) when the tickets were not delivered but full payment was made to the provider (P09). The seller might take the same money as commission under P09, so the result depends on how the purpose is labeled.
- Whether withdrawalAllowed should depend on isSellerOfTravel or on an exemption from the trust account.
-/

/-!
## Points a checker marked as unclear or missing

- if a seller with a bond has already advertised without filing, one could argue the bond does not count. Even so, nothing in P32 makes the substitution depend on filing. Either way the code is wrong for the seller who has not advertised.
- audit 1 case 0: Reading 1: the 'in lieu' sentence makes maintaining an adequate bond enough on its own, and filing is a separate duty whose breach does not revive the trust-deposit duty, so the claim is true. Reading 2: filing before advertising is part of the bond alternative, so an unfiled bond is not a valid substitute and the deposit duty still applies, so the claim is false. Both readings are defensible from these words.
- the code only models the deposit duty and allowed withdrawals. Trustee identity (P13-P14), account location (P15), AG records access and retention (P16-P18), examination costs (P20: AG bills the seller AND the exam shows non-compliance), trust-deemed property (P23-P24), and proportional distribution (P25-P26) are not modeled.
-/

namespace CaliforniaLaw.BPC.S17550_15

/-- What a withdrawal from the trust account is for (P04-P10). -/
inductive WithdrawalPurpose where
  /-- Partial or full payment to the carrier or provider for what the passenger bought (P05). -/
  | payCarrierOrProvider
  /-- Payment by wire to an Airlines Reporting Corporation account, or by check or draft to it, for the passenger's transportation or services (P06). -/
  | payViaARC
  /-- The seller's compensation for the sale (P07). -/
  | sellerCompensationAfterDelivery
  /-- The seller's commission after full payment as in P09. -/
  | sellerCommissionAfterFullPayment
  /-- A refund to the passenger (P10). -/
  | refundToPassenger
  /-- Interest earned on the account paid to the seller (P11). -/
  | interestEarned
  /-- Any other purpose, including encumbering the account (P04). -/
  | other
  deriving DecidableEq, Repr

/-- How tickets or vouchers were delivered (P08). -/
inductive Delivery where
  /-- Personally delivered. -/
  | personal
  /-- Handed to an independent third-party delivery service for regular delivery to the passenger's designated address on the next business day. -/
  | thirdPartyNextBusinessDay
  /-- Deposited in US mail, first-class postage prepaid. -/
  | firstClassMail
  /-- Not delivered, or delivered another way. -/
  | notDelivered
  deriving DecidableEq, Repr

/-- One payment received by a seller of travel, and one withdrawal question (P02-P10, P27-P32). -/
structure Case where
  /-- True if the person is a seller of travel as defined in Section 17550.1 (P01). A single yes/no because the definition is in another section. -/
  isSellerOfTravel : Bool := true
  /-- True if the money was received for air or sea transportation, travel services, or is a refund from a carrier or provider (P02). -/
  moneyForTravelOrCarrierRefund : Bool := true
  /-- True if the payment was made by credit card (P28). -/
  paidByCreditCard : Bool := false
  /-- True if the seller does not deposit, negotiate, or factor the charge or seek or obtain payment or credit to an account the seller controls (P29). -/
  sellerDoesNotTouchCharge : Bool := false
  /-- True if the charge includes transportation (P30). -/
  chargeIncludesTransportation : Bool := false
  /-- True if the carrier providing the transportation processes the credit card charge (P30). -/
  carrierProcessesCharge : Bool := false
  /-- True if the charge is only for services and the provider of services processes it (P31). -/
  serviceOnlyProviderProcesses : Bool := false
  /-- True if the seller maintains an adequate bond under Section 17550.11 in lieu of the trust account (P32). -/
  adequateBondMaintained : Bool := false
  /-- True if the bond copy was filed with the Attorney General before advertising (P33). -/
  bondFiledBeforeAdvertising : Bool := false
  /-- The purpose of the withdrawal in question (P04-P11). -/
  withdrawalPurpose : WithdrawalPurpose := WithdrawalPurpose.other
  /-- How tickets or vouchers were delivered, if relevant (P07, P08). -/
  delivery : Delivery := Delivery.notDelivered
  /-- True if the seller has fully paid the provider, or the other registered seller's trust account or exempt seller, the total required (P09). -/
  fullPaymentMadeToProviderOrOtherSeller : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the credit-card exemption of (j): all of (1), (2), and (3) hold.
    (3) is (A) if the charge includes transportation, else (B) for services only. -/
def creditCardExempt (c : Case) : Bool :=
  c.paidByCreditCard && c.sellerDoesNotTouchCharge &&
    (if c.chargeIncludesTransportation then c.carrierProcessesCharge
     else c.serviceOnlyProviderProcesses)

/-- Helper: the bond alternative of (k): bond maintained AND filed before advertising. -/
def bondInLieu (c : Case) : Bool :=
  c.adequateBondMaintained && c.bondFiledBeforeAdvertising

/- (b) "The seller of travel shall deposit directly into a trust account ... 100 percent of all sums received ... for air or sea transportation ... or for any travel services ..., and any refunds made by carriers or providers of travel services."
   (j) "not required to comply with the direct deposit requirement ... if all of the following apply: (1) The payment is made by credit card. (2) The seller ... does not deposit, negotiate, or factor ... (3)(A) If the charge includes transportation, the carrier ... processes ... (B) If the charge is only for services, the provider of services processes"
   (k) "In lieu of the trust account ..., an adequate bond ... may be maintained ... Prior to the advertisement ... the seller of travel shall file a copy of that bond with the Attorney General."
   Reading: a bond not yet filed does not excuse deposit. -/
/-- True if the seller must deposit the sums directly into a trust account under P02 (false if credit-card exemption in P27-P31 applies or an adequate bond with filing is used under P32-P33). Does not cover where or how the account is kept. -/
def mustDepositToTrust (c : Case) : Bool :=
  c.isSellerOfTravel && c.moneyForTravelOrCarrierRefund &&
    !creditCardExempt c && !bondInLieu c

/- (c) "shall not withdraw money therefrom except as follows: (1) payment to the carrier or provider ... (2) ... payment ... to the Airlines Reporting Corporation ... (3) Upon delivery of all tickets or vouchers ... the seller of travel may withdraw the portion ... due the seller ... Tickets or vouchers shall be deemed delivered if personally delivered, turned over to an independent third-party delivery service ... next business day, or deposited in the United States mail with first-class postage prepaid. (4) Upon full payment to the provider ... the seller may withdraw ... commission (5) To make refunds to the passenger."
   (d) "Subdivision (c) shall not prevent payment of the interest earned on the trust account to the seller of travel."
   Reading: each purpose is allowed on its own condition; everything else is not. -/
/-- True if the seller may make the withdrawal described by `withdrawalPurpose` from the trust account under P04-P11. Does not cover amount. -/
def withdrawalAllowed (c : Case) : Bool :=
  match c.withdrawalPurpose with
  | WithdrawalPurpose.payCarrierOrProvider => true
  | WithdrawalPurpose.payViaARC => true
  | WithdrawalPurpose.sellerCompensationAfterDelivery =>
      match c.delivery with
      | Delivery.notDelivered => false
      | _ => true
  | WithdrawalPurpose.sellerCommissionAfterFullPayment =>
      c.fullPaymentMadeToProviderOrOtherSeller
  | WithdrawalPurpose.refundToPassenger => true
  | WithdrawalPurpose.interestEarned => true
  | WithdrawalPurpose.other => false

#guard mustDepositToTrust {} = true
#guard mustDepositToTrust { isSellerOfTravel := false } = false
#guard mustDepositToTrust { moneyForTravelOrCarrierRefund := false } = false
#guard mustDepositToTrust { paidByCreditCard := true, sellerDoesNotTouchCharge := true, chargeIncludesTransportation := true, carrierProcessesCharge := true } = false
#guard mustDepositToTrust { paidByCreditCard := true, sellerDoesNotTouchCharge := true, chargeIncludesTransportation := true, carrierProcessesCharge := false, serviceOnlyProviderProcesses := true } = true
#guard mustDepositToTrust { paidByCreditCard := true, sellerDoesNotTouchCharge := true, serviceOnlyProviderProcesses := true } = false
#guard mustDepositToTrust { paidByCreditCard := true, sellerDoesNotTouchCharge := false, serviceOnlyProviderProcesses := true } = true
#guard mustDepositToTrust { adequateBondMaintained := true, bondFiledBeforeAdvertising := true } = false
#guard mustDepositToTrust { adequateBondMaintained := true, bondFiledBeforeAdvertising := false } = true
#guard withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.other } = false
#guard withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.refundToPassenger } = true
#guard withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.sellerCompensationAfterDelivery } = false
#guard withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.sellerCompensationAfterDelivery, delivery := Delivery.firstClassMail } = true
#guard withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.sellerCommissionAfterFullPayment } = false
#guard withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.sellerCommissionAfterFullPayment, fullPaymentMadeToProviderOrOtherSeller := true } = true
#guard withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.interestEarned } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary payment must go to trust (P01 P02): seller of travel receiving travel money, no exemption
#guard (mustDepositToTrust {} == true)

-- not a seller of travel (P01): section applies only to sellers of travel
#guard (mustDepositToTrust { isSellerOfTravel := false } == false)

-- money not for travel (P02): P02 covers only travel sums and carrier refunds
#guard (mustDepositToTrust { moneyForTravelOrCarrierRefund := false } == false)

-- credit card, carrier processes transport charge (P27 P28 P29 P30): all credit-card exemption conditions met
#guard (mustDepositToTrust { paidByCreditCard := true, sellerDoesNotTouchCharge := true, chargeIncludesTransportation := true, carrierProcessesCharge := true } == false)

-- credit card, transport, carrier does not process (P27 P30): P30 condition fails
#guard (mustDepositToTrust { paidByCreditCard := true, sellerDoesNotTouchCharge := true, chargeIncludesTransportation := true, carrierProcessesCharge := false } == true)

-- credit card, seller touches charge (P27 P29): P29 condition fails
#guard (mustDepositToTrust { paidByCreditCard := true, sellerDoesNotTouchCharge := false, chargeIncludesTransportation := true, carrierProcessesCharge := true } == true)

-- not credit card (P27 P28): P28 condition fails
#guard (mustDepositToTrust { paidByCreditCard := false, sellerDoesNotTouchCharge := true, chargeIncludesTransportation := true, carrierProcessesCharge := true } == true)

-- credit card, services only, provider processes (P27 P31): all credit-card exemption conditions met for services
#guard (mustDepositToTrust { paidByCreditCard := true, sellerDoesNotTouchCharge := true, chargeIncludesTransportation := false, serviceOnlyProviderProcesses := true } == false)

-- credit card, services only, provider not processing (P27 P31): P31 condition fails
#guard (mustDepositToTrust { paidByCreditCard := true, sellerDoesNotTouchCharge := true, chargeIncludesTransportation := false, serviceOnlyProviderProcesses := false } == true)

-- adequate bond filed (P32 P33): bond in lieu of trust account
#guard (mustDepositToTrust { adequateBondMaintained := true, bondFiledBeforeAdvertising := true } == false)

-- withdraw to pay carrier (P05): payment to carrier or provider
#guard (withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.payCarrierOrProvider } == true)

-- withdraw to pay via ARC (P06): payment to Airlines Reporting Corporation
#guard (withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.payViaARC } == true)

-- compensation after personal delivery (P07 P08): personally delivered counts as delivered
#guard (withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.sellerCompensationAfterDelivery, delivery := Delivery.personal } == true)

-- compensation after third-party delivery (P07 P08): deemed delivered
#guard (withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.sellerCompensationAfterDelivery, delivery := Delivery.thirdPartyNextBusinessDay } == true)

-- compensation after first-class mail (P07 P08): deemed delivered
#guard (withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.sellerCompensationAfterDelivery, delivery := Delivery.firstClassMail } == true)

-- compensation without delivery (P04 P07): compensation only upon delivery
#guard (withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.sellerCompensationAfterDelivery, delivery := Delivery.notDelivered } == false)

-- commission after full payment (P09): commission upon full payment
#guard (withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.sellerCommissionAfterFullPayment, fullPaymentMadeToProviderOrOtherSeller := true } == true)

-- commission before full payment (P04 P09): full payment required first
#guard (withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.sellerCommissionAfterFullPayment, fullPaymentMadeToProviderOrOtherSeller := false } == false)

-- refund to passenger (P10): refunds allowed
#guard (withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.refundToPassenger } == true)

-- interest to seller (P11): interest may be paid to seller
#guard (withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.interestEarned } == true)

-- other purpose (P04): no withdrawal except as listed
#guard (withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.other } == false)

-- other purpose with delivery and full payment (P04): purpose not listed
#guard (withdrawalAllowed { withdrawalPurpose := WithdrawalPurpose.other, delivery := Delivery.personal, fullPaymentMadeToProviderOrOtherSeller := true } == false)

end CaliforniaLaw.BPC.S17550_15
