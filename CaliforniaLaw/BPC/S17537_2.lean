/-!
# Business and Professions Code § 17537.2

Status: **passed with doubts**

## The law

Stats. 2022, Ch. 452, Sec. 16 (SB 1498, 2021-22 session). In force from 2023-01-01.

**P01** The following, when used as part of an advertising plan or program defined in Section 17537.1, are deceptive and constitute unfair trade practices:

**P02** (a) When, in order to utilize the incentive, the recipient is requested to pay any money to any person or entity named or referred to in the offer, or to purchase, rent, or otherwise pay that person or entity for any product or service including a deposit, whether returnable or not, whether payment is for an item, a service, shipping, handling, insurance or payment for anything.

**P03** Notwithstanding the preceding paragraph, when the offered incentive is a certificate or coupon redeemable for transportation, accommodations, recreation, vacation, entertainment, or like services, the offer may place a
condition on the use of the incentive which requires the recipient to pay directly to the transportation company, the accommodation, recreation, vacation or entertainment facility, or similar direct provider of like services, a refundable deposit, not to exceed fifty dollars ($50), to reserve space availability or admission, only if the deposit shall be returned in United States dollars immediately upon the recipient’s arrival at the location of the provider to whom the recipient paid the deposit.

**P04** If the incentive is such a certificate or coupon, and if government-imposed taxes directly related to the service being provided are not included in the incentive, the offer itself, in close proximity to the description of the incentive which is evidenced by the certificate or coupon, shall disclose those government-imposed taxes which will be the recipient’s responsibility and the approximate dollar amount of those taxes.

**P05** A deposit from the recipient may be collected to cover the cost of those government-imposed
taxes.

**P06** (b) Stating or implying in the offer that the recipient is one of a selected group to receive a particular incentive or one or more of a group of incentives, without clearly and conspicuously disclosing in close proximity to the statement or implied statement of selection the total number of persons in that select group or the odds of receiving the incentive or incentives.

**P07** Statements of selection which require such disclosure include such phrases as “you are a finalist,” “we are sending this to a limited number of people,” “either you or another named person has won the major prize,” “if you do not respond, your incentive will be given to someone else.”

**P08** (c) Stating or implying in the offer that the recipient is likely to receive one or more of the offered incentives because other named people have already received other named incentives, unless the offer clearly and
conspicuously discloses in close proximity to the statement the recipient’s odds of receiving the identified incentive.

**P09** (d) When the solicitation states or implies that the recipient is likely to receive an incentive which has a normal retail price which is higher than that of another named incentive unless that statement is true.

**P10** For purposes of this section, a list of incentives implies that the incentives are in descending or ascending order of value unless the solicitation clearly and conspicuously negates the implication in close proximity to the list.

**P11** (e) Describing an incentive or incentives in an untrue or misleading manner.

**P12** Untrue or misleading descriptions include those which imply that the incentive being offered is of greater fair market value or of a different kind or nature than a recipient would be led to believe from a reasonable reading of the offer, or which
lists the recipient’s name in close proximity to a specific incentive unless the offer clearly and conspicuously discloses immediately next to or immediately under or above the recipient’s name the recipient’s odds of receiving the specific incentive.

**P13** (f) Subdivision (a) shall not apply to an incentive constituting an opportunity to stay at a hotel or other resort accommodations at a discount from the standard rate for the hotel or resort accommodations, if all of the following conditions are met:

**P14** (1) The fee to utilize the incentive and the requirement, if any, to attend a sales presentation are clearly and conspicuously disclosed in close proximity to the description of the offered incentive.

**P15** (2) A statement appears in close proximity to the description of the offered incentive and in substantially the following
form:

**P16** The recipient is responsible for payment of any government-imposed taxes directly related to the service being provided and any personal expenses incurred when utilizing this offer.

**P17** (3) The accommodations to be occupied by the recipient of the incentive are within a 20-mile radius of the property on which the accommodations offered for sale are located or, if not within that radius, the accommodations offered for sale are managed and operated by the same person as, an affiliate (as defined in Section 150 of the Corporations Code) of, or a franchisee (as defined in Section 20002) of, the manager and operator of the accommodations to be occupied, and the manager and operator of the accommodations offered for sale or the manager and operator of the accommodations to be occupied is an issuer or subsidiary of an issuer that has a security listed on a national securities exchange, and the exchange has been certified by rule or order of the
Commissioner of Financial Protection and Innovation under subdivision (o) of Section 25100 of the Corporations Code.

**P18** A subsidiary of an issuer that qualifies under this paragraph does not itself qualify under this paragraph unless not less than 60 percent of the voting power of its shares is owned by the qualifying issuer or issuers.

**P19** (4) If the incentive is offered in conjunction with any additional incentive or incentives or as one or more of a group of incentives, the offer of that additional incentive or incentives shall comply with Section 17537.1 and the following:

**P20** (A) The additional incentive or incentives are typically and customarily included in a vacation package and may include, but not be limited to, transportation, dining, entertainment, or recreation.

**P21** (B) The fee and additional requirements, if any, to
use the additional incentive or incentives are clearly and conspicuously disclosed in close proximity to the description of the offer of them.
-/

/-!
## Doubts

- P05 allows a deposit to be collected from the recipient to cover the government-imposed taxes on a service certificate. No field records a tax deposit. paymentIsDepositToDirectProvider requires that the only payment be the reservation deposit, and depositCents has one amount capped at $50 by P03. For example: A vacation certificate requires a refundable $50 reservation deposit paid to the hotel and returned on arrival, plus a deposit for the room taxes, which are disclosed with their approximate amount. The section allows this. The facts must either set paymentIsDepositToDirectProvider false or put a deposit total over $50, so the offer comes out deceptive under (a).
-/

/-!
## Choices made where the text is open

- P05: "A deposit from the recipient may be collected to cover the cost of those government-imposed taxes." Unclear whether this allows a tax deposit on its own, or only alongside the refundable deposit in P03 (and whether it must go to the direct provider). Read as: a tax-only deposit (depositOnlyForTaxes) on a service certificate with taxes disclosed is allowed by itself.
- P04: the tax-disclosure duty is read as a condition of the P03 exception: if taxes are not included and not disclosed, the exception fails and (a) is violated. The text could instead be read as a separate duty with no effect on (a).
- P10 list-order negation: the header gives impliesHigherValueLikely (including list order) and a separate listOrderNegated flag. Read as: negation removes the (d) violation whenever set. If the implication came from an explicit statement rather than list order, negation should not help; header cannot tell them apart.
- (d) "unless that statement is true": read as no violation when higherValueStatementTrue.
- (e) "Untrue or misleading descriptions include those which...": both parts of P12 are covered by misleadingDescription and the name-near-incentive flag.
- (f)(3) is a long compound test (20-mile radius, or affiliation plus exchange-listed issuer plus certified exchange plus 60 percent subsidiary rule). Folded into within20Miles or affiliatedQualifyingIssuer; the "and" chain inside affiliatedQualifyingIssuer is the caller's job.
- (f) exempts only subdivision (a); (b) to (e) still apply to hotel offers.
- (f)(4) requires additional incentives to comply with Section 17537.1 and the listed conditions; folded into additionalIncentivesComply.
- "Close proximity" and "clearly and conspicuously" are yes/no fields; the standard is left to a court.
- A service certificate with an otherwise permitted deposit where government taxes are not included and not disclosed (P04): whether failing the P04 disclosure makes the offer deceptive under (a) or is a separate duty.
- A deposit collected to cover government-imposed taxes (P05): whether it must also meet the $50 cap and refund-on-arrival terms of P03, or is permitted on its own.
- A higher-value implication arising from a list order where the solicitation negates the order implication (P10): how listOrderNegated interacts with impliesHigherValueLikely when the implied statement is false.
- Hotel-discount (f) exemption when the incentive is also a service certificate with a deposit failing P03: whether (f) alone suffices (it seems to, but fields overlap).
-/

/-!
## Points a checker marked as unclear or missing

- The code treats a failure to make the P04 tax disclosure as deceptive only when the recipient must pay something (it defeats the (a) exception). It is not treated as an independent violation. This is a fair reading, since P04 sits inside subdivision (a).
- The code makes the P03 deposit allowance depend on the P04 tax disclosure, through taxesOk. A $50 refundable deposit with undisclosed, non-included taxes is therefore deceptive under (a). P04 sits inside (a) and says 'shall disclose', so treating a failure to disclose as an (a) violation is a fair reading.
- The deposit fields cannot express a recipient who pays both a refundable reservation deposit (P03) and a tax deposit (P05), because each field says the payment is the 'only' one. Such an offer would come out as a violation.
- P02 covers payments 'to any person or entity named or referred to in the offer'. recipientMustPay cannot separate those from payments to unrelated third parties.
- For (d), impliesHigherValueLikely covers both an explicit statement and an implication from list order. listOrderNegated (P10) can only cancel the list-order implication. Because the facts cannot tell an explicit untrue statement from a list-order one, the code lets the negation excuse both.
-/

namespace CaliforniaLaw.BPC.S17537_2

/-- Facts about one solicitation offering an incentive (BPC 17537.2). "Close proximity" and "clearly and conspicuously" are single yes/no fields. -/
structure Case where
  /-- P01: the offer is part of an advertising plan or program defined in Section 17537.1. -/
  inAdvertisingPlan : Bool := false
  /-- P02: to use the incentive, the recipient must pay any money or buy/rent/pay for anything, including deposits, shipping, handling, insurance. -/
  recipientMustPay : Bool := false
  /-- P03: the incentive is a certificate or coupon redeemable for transportation, accommodations, recreation, vacation, entertainment or like services. -/
  incentiveIsServiceCertificate : Bool := false
  /-- P03: the only payment is a deposit paid directly to the direct provider. -/
  onlyDepositToDirectProvider : Bool := false
  /-- P03: the deposit amount in cents. -/
  depositCents : Nat := 0
  /-- P03: the deposit is refundable in US dollars immediately upon arrival at the provider's location. -/
  depositReturnedOnArrival : Bool := false
  /-- P04: government-imposed taxes related to the service are not included in the incentive. -/
  taxesNotIncluded : Bool := false
  /-- P04: the offer discloses those taxes and their approximate amount in close proximity to the incentive description. -/
  taxesDisclosed : Bool := false
  /-- P05: any deposit collected is only to cover government-imposed taxes. -/
  depositOnlyForTaxes : Bool := false
  /-- P06-P07: the offer states or implies the recipient is in a selected group. -/
  statesSelectedGroup : Bool := false
  /-- P06: total number in the group or the odds are clearly and conspicuously disclosed in close proximity. -/
  groupSizeOrOddsDisclosed : Bool := false
  /-- P08: the offer states or implies likelihood because other named people received other named incentives. -/
  impliesLikelyBecauseOthersWon : Bool := false
  /-- P08: the recipient's odds are clearly and conspicuously disclosed in close proximity. -/
  oddsDisclosedForOthersWon : Bool := false
  /-- P09: the solicitation states or implies the recipient is likely to receive an incentive with a higher normal retail price than another named incentive (including by listing order). -/
  impliesHigherValueLikely : Bool := false
  /-- P09: that implied statement is true. -/
  higherValueStatementTrue : Bool := false
  /-- P10: the solicitation clearly and conspicuously negates an order-of-value implication of a list in close proximity. -/
  listOrderNegated : Bool := false
  /-- P11-P12: the incentive is described in an untrue or misleading manner (greater value, different kind). -/
  misleadingDescription : Bool := false
  /-- P12: the recipient's name is listed in close proximity to a specific incentive. -/
  namesRecipientNearIncentive : Bool := false
  /-- P12: odds of receiving that incentive are clearly and conspicuously disclosed immediately next to, under or above the name. -/
  oddsDisclosedNextToName : Bool := false
  /-- P13: the incentive is an opportunity to stay at a hotel or resort at a discount from the standard rate. -/
  hotelDiscountIncentive : Bool := false
  /-- P14: the fee and any sales presentation requirement are clearly and conspicuously disclosed in close proximity. -/
  feeAndSalesPresentationDisclosed : Bool := false
  /-- P15-P16: the required tax and personal-expense statement appears in close proximity in substantially the required form. -/
  requiredTaxStatementPresent : Bool := false
  /-- P17: the accommodations to be occupied are within 20 miles of the property offered for sale. -/
  within20Miles : Bool := false
  /-- P17: if not within 20 miles, the two properties share the same manager (or affiliate/franchisee relation) and a manager/operator is a qualifying exchange-listed issuer or qualifying subsidiary (at least 60 percent voting power owned). -/
  affiliatedQualifyingIssuer : Bool := false
  /-- P19: the incentive is offered with additional incentives. -/
  hasAdditionalIncentives : Bool := false
  /-- P19-P21: additional incentives comply with Section 17537.1, are typically included in a vacation package, and their fees and requirements are disclosed in close proximity. -/
  additionalIncentivesComply : Bool := false
  deriving DecidableEq, Repr

/-- Taxes condition (P04): if taxes are not included they must be disclosed. -/
def taxesOk (c : Case) : Bool :=
  !c.taxesNotIncluded || c.taxesDisclosed

/-- P03: "the offer may place a condition on the use of the incentive which requires the recipient
to pay directly to the transportation company ... a refundable deposit, not to exceed fifty dollars
($50), ... only if the deposit shall be returned in United States dollars immediately upon the
recipient's arrival". With P04's tax disclosure. -/
def certificateDepositOk (c : Case) : Bool :=
  c.incentiveIsServiceCertificate && c.onlyDepositToDirectProvider
    && decide (c.depositCents ≤ 5000) && c.depositReturnedOnArrival && taxesOk c

/-- P05: "A deposit from the recipient may be collected to cover the cost of those
government-imposed taxes." "Those" taxes are the ones not included in the incentive and disclosed
under P04, so a tax deposit needs both taxesNotIncluded and taxesDisclosed. -/
def taxDepositOk (c : Case) : Bool :=
  c.incentiveIsServiceCertificate && c.depositOnlyForTaxes && c.taxesNotIncluded && c.taxesDisclosed

/-- (f) hotel exemption from (a): all of the conditions (1)-(4) must be met. -/
def hotelExempt (c : Case) : Bool :=
  c.hotelDiscountIncentive && c.feeAndSalesPresentationDisclosed && c.requiredTaxStatementPresent
    && (c.within20Miles || c.affiliatedQualifyingIssuer)
    && (!c.hasAdditionalIncentives || c.additionalIncentivesComply)

/-- (a) recipient asked to pay, unless an exception applies. -/
def paymentViolation (c : Case) : Bool :=
  c.recipientMustPay && !certificateDepositOk c && !taxDepositOk c && !hotelExempt c

/-- (b) "one of a selected group ... without clearly and conspicuously disclosing ... the total
number of persons in that select group or the odds". -/
def selectionViolation (c : Case) : Bool :=
  c.statesSelectedGroup && !c.groupSizeOrOddsDisclosed

/-- (c) "likely to receive ... because other named people have already received ... unless the
offer clearly and conspicuously discloses ... the recipient's odds". -/
def othersWonViolation (c : Case) : Bool :=
  c.impliesLikelyBecauseOthersWon && !c.oddsDisclosedForOthersWon

/-- (d) "likely to receive an incentive which has a normal retail price which is higher ... unless
that statement is true"; a list order implication is negated if the solicitation negates it (P10). -/
def higherValueViolation (c : Case) : Bool :=
  c.impliesHigherValueLikely && !c.higherValueStatementTrue && !c.listOrderNegated

/-- (e) untrue or misleading description, or recipient's name near a specific incentive without the
odds immediately next to it. -/
def descriptionViolation (c : Case) : Bool :=
  c.misleadingDescription || (c.namesRecipientNearIncentive && !c.oddsDisclosedNextToName)

/-- 1 if the solicitation is deceptive and an unfair trade practice under any of subdivisions (a)-(e) (taking the (f) hotel exemption from (a) into account), 0 otherwise. Does not cover remedies or penalties. -/
-- "The following, when used as part of an advertising plan or program defined in Section 17537.1,
-- are deceptive and constitute unfair trade practices: (a) ... (e)".
def isDeceptive (c : Case) : Nat :=
  if c.inAdvertisingPlan &&
      (paymentViolation c || selectionViolation c || othersWonViolation c
        || higherValueViolation c || descriptionViolation c)
  then 1 else 0

#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true } == 1
#guard isDeceptive { recipientMustPay := true } == 0
#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, onlyDepositToDirectProvider := true, depositCents := 5000, depositReturnedOnArrival := true } == 0
#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, onlyDepositToDirectProvider := true, depositCents := 5001, depositReturnedOnArrival := true } == 1
#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, onlyDepositToDirectProvider := true, depositCents := 4999, depositReturnedOnArrival := true } == 0
#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, onlyDepositToDirectProvider := true, depositCents := 5000, depositReturnedOnArrival := false } == 1
#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, onlyDepositToDirectProvider := true, depositCents := 5000, depositReturnedOnArrival := true, taxesNotIncluded := true } == 1
#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, onlyDepositToDirectProvider := true, depositCents := 5000, depositReturnedOnArrival := true, taxesNotIncluded := true, taxesDisclosed := true } == 0
#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, depositOnlyForTaxes := true } == 1
#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, depositOnlyForTaxes := true, taxesNotIncluded := true } == 1
#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, depositOnlyForTaxes := true, taxesNotIncluded := true, taxesDisclosed := true } == 0
#guard isDeceptive { inAdvertisingPlan := true, statesSelectedGroup := true } == 1
#guard isDeceptive { inAdvertisingPlan := true, statesSelectedGroup := true, groupSizeOrOddsDisclosed := true } == 0
#guard isDeceptive { inAdvertisingPlan := true, impliesLikelyBecauseOthersWon := true } == 1
#guard isDeceptive { inAdvertisingPlan := true, impliesHigherValueLikely := true } == 1
#guard isDeceptive { inAdvertisingPlan := true, impliesHigherValueLikely := true, higherValueStatementTrue := true } == 0
#guard isDeceptive { inAdvertisingPlan := true, impliesHigherValueLikely := true, listOrderNegated := true } == 0
#guard isDeceptive { inAdvertisingPlan := true, namesRecipientNearIncentive := true } == 1
#guard isDeceptive { inAdvertisingPlan := true, misleadingDescription := true } == 1
#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, hotelDiscountIncentive := true, feeAndSalesPresentationDisclosed := true, requiredTaxStatementPresent := true, within20Miles := true } == 0
#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, hotelDiscountIncentive := true, feeAndSalesPresentationDisclosed := true, requiredTaxStatementPresent := true, within20Miles := true, hasAdditionalIncentives := true } == 1
#guard isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, hotelDiscountIncentive := true, feeAndSalesPresentationDisclosed := true, requiredTaxStatementPresent := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- must pay to use incentive (P01 P02): (a) payment requirement
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true } == 1)

-- not part of advertising plan (P01): section reaches only advertising plans under 17537.1
#guard (isDeceptive { inAdvertisingPlan := false, recipientMustPay := true, statesSelectedGroup := true } == 0)

-- clean offer (P01): nothing deceptive
#guard (isDeceptive { inAdvertisingPlan := true } == 0)

-- service certificate, $50 refundable deposit (P02 P03): deposit not exceeding $50 allowed
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, onlyDepositToDirectProvider := true, depositCents := 5000, depositReturnedOnArrival := true } == 0)

-- service certificate, $50.01 deposit (P03): exceeds $50
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, onlyDepositToDirectProvider := true, depositCents := 5001, depositReturnedOnArrival := true } == 1)

-- service certificate, $49.99 deposit (P03): under $50
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, onlyDepositToDirectProvider := true, depositCents := 4999, depositReturnedOnArrival := true } == 0)

-- deposit not returned on arrival (P03): must be returned immediately on arrival
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, onlyDepositToDirectProvider := true, depositCents := 2000, depositReturnedOnArrival := false } == 1)

-- deposit not to direct provider (P03): must be paid directly to provider
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, onlyDepositToDirectProvider := false, depositCents := 2000, depositReturnedOnArrival := true } == 1)

-- deposit but not a service certificate (P02 P03): P03 exception only for service certificates
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := false, onlyDepositToDirectProvider := true, depositCents := 2000, depositReturnedOnArrival := true } == 1)

-- hotel discount, all (f) conditions (P13 P14 P15 P16 P17): (f) exempts from (a)
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, hotelDiscountIncentive := true, feeAndSalesPresentationDisclosed := true, requiredTaxStatementPresent := true, within20Miles := true } == 0)

-- hotel discount, fee not disclosed (P13 P14): all conditions required
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, hotelDiscountIncentive := true, feeAndSalesPresentationDisclosed := false, requiredTaxStatementPresent := true, within20Miles := true } == 1)

-- hotel discount, no tax statement (P15 P16): statement required
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, hotelDiscountIncentive := true, feeAndSalesPresentationDisclosed := true, requiredTaxStatementPresent := false, within20Miles := true } == 1)

-- hotel discount, far but affiliated listed issuer (P17 P18): alternative to 20-mile radius
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, hotelDiscountIncentive := true, feeAndSalesPresentationDisclosed := true, requiredTaxStatementPresent := true, within20Miles := false, affiliatedQualifyingIssuer := true } == 0)

-- hotel discount, far and unaffiliated (P17): (3) not met
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, hotelDiscountIncentive := true, feeAndSalesPresentationDisclosed := true, requiredTaxStatementPresent := true, within20Miles := false, affiliatedQualifyingIssuer := false } == 1)

-- hotel discount, noncompliant extras (P19 P20 P21): (4) not met
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, hotelDiscountIncentive := true, feeAndSalesPresentationDisclosed := true, requiredTaxStatementPresent := true, within20Miles := true, hasAdditionalIncentives := true, additionalIncentivesComply := false } == 1)

-- hotel discount, compliant extras (P19 P20 P21): all (f) conditions met
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, hotelDiscountIncentive := true, feeAndSalesPresentationDisclosed := true, requiredTaxStatementPresent := true, within20Miles := true, hasAdditionalIncentives := true, additionalIncentivesComply := true } == 0)

-- selected group without disclosure (P06 P07): (b)
#guard (isDeceptive { inAdvertisingPlan := true, statesSelectedGroup := true, groupSizeOrOddsDisclosed := false } == 1)

-- selected group with disclosure (P06): disclosure cures (b)
#guard (isDeceptive { inAdvertisingPlan := true, statesSelectedGroup := true, groupSizeOrOddsDisclosed := true } == 0)

-- others won, odds not disclosed (P08): (c)
#guard (isDeceptive { inAdvertisingPlan := true, impliesLikelyBecauseOthersWon := true, oddsDisclosedForOthersWon := false } == 1)

-- others won, odds disclosed (P08): disclosure cures (c)
#guard (isDeceptive { inAdvertisingPlan := true, impliesLikelyBecauseOthersWon := true, oddsDisclosedForOthersWon := true } == 0)

-- false higher-value implication (P09): (d) unless true
#guard (isDeceptive { inAdvertisingPlan := true, impliesHigherValueLikely := true, higherValueStatementTrue := false } == 1)

-- true higher-value statement (P09): statement true
#guard (isDeceptive { inAdvertisingPlan := true, impliesHigherValueLikely := true, higherValueStatementTrue := true } == 0)

-- misleading description (P11 P12): (e)
#guard (isDeceptive { inAdvertisingPlan := true, misleadingDescription := true } == 1)

-- name next to incentive, no odds (P12): (e) name listed near incentive without odds
#guard (isDeceptive { inAdvertisingPlan := true, namesRecipientNearIncentive := true, oddsDisclosedNextToName := false } == 1)

-- audit 1 case 0 (whole section): The recipient must pay, which falls under (a). P05 allows a deposit only for "those" taxes, meaning taxes not included in the incentive and disclosed under P04. Here the taxes are not excluded from the incentive and nothing is disclosed. The P03 direct-provider deposit exception is not met either, so the offer is deceptive.
#guard (isDeceptive { inAdvertisingPlan := true, recipientMustPay := true, incentiveIsServiceCertificate := true, depositOnlyForTaxes := true } == 1)

end CaliforniaLaw.BPC.S17537_2
