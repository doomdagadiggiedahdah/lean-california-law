/-!
# Business and Professions Code § 17538.3

Status: **passed**

## The law

Stats. 2002, Ch. 326, Sec. 2 (SB 1872, 2001-02 session). In force from 2003-01-01.

**P01** The provisions of Section 17538 do not apply to any of the following, except that subdivisions (d) and (e) of Section 17538 shall apply to subdivisions (a), (b), (c), and (d) of this section:

**P02** (a) To instances in which all advertising for goods or services contains a notice as to each item or service offered, which, in the case of printed advertising, shall be in a type size at least as large as that indicating the price, that a delay may be expected of a specified period.

**P03** In those cases, one of the
events described in Section 17538 must occur no later than the expiration of the period specified in the advertisement.

**P04** (b) To goods or services, such as quarterly magazines, which by their nature are not ready for use or consumption until a future date and for that reason cannot be stocked at the time of order.

**P05** (c) To installments other than the first of goods, such as magazine subscriptions, ordered for serial delivery.

**P06** (d) To any telecommunications goods and services sold by a telecommunications company, except those telecommunications goods and services purchased for use primarily for personal, family, or household purposes.

**P07** (e) To financial services offered in the ordinary course of business by a supervised bank, national banking association, bank
holding company, a state or federal savings and loan association, a state or federal credit union, or a subsidiary or affiliate thereof, or an authorized industrial loan company, a licensed personal property broker, a licensed consumer finance lender, a licensed commercial finance lender, or a person licensed pursuant to Division 4 (commencing with Section 10000).

**P08** (f) To any delay in delivery of goods or services caused by the United States Postal Service, an act of God, or a labor strike by the vendor’s employees.
-/

/-!
## Choices made where the text is open

- P03: "one of the events ... must occur no later than the expiration of the period". I made this a condition of the (a) exemption. If the event does not occur in time, the exemption fails. Or is it a separate duty, with the exemption still standing?
- P01: the "except that (d) and (e) of Section 17538 shall apply" clause lists (a) to (d) of this section. I made disclosureAndRefundRulesApply true when no exemption applies at all, since Section 17538 then applies in full. The header does not say what to return then.
- If a sale is exempt under both (e) or (f) and one of (a) to (d), I return true (the disclosure and refund rules apply).
- P02: "all advertising ... contains a notice as to each item" is a single yes/no field; whether the specified period is "specified" enough is not modelled.
- P06: "except those ... purchased for use primarily for personal, family, or household purposes" is read as removing the exemption for those purchases. Sold-by-a-telecommunications-company status is a single header fact.
- P08: a delay for one of the listed causes exempts the sale. The header has no field showing the delay was in fact caused only by that cause.
- Section 17538 itself is not in the files, so the core rules and the "events" are not modelled.
- Whether the (a) exemption is lost when no 17538 event occurred by the end of the advertised period (P03 could be a condition of the exemption or a separate duty).
- Whether 17538(d) and (e) apply when a sale qualifies under both one of (a)-(d) and one of (e)-(f).
-/

/-!
## Points a checker marked as unclear or missing

- P03 ('one of the events ... must occur no later than the expiration of the period') is treated as a condition of the (a) exemption. It could instead be a separate duty inside an exemption that applies anyway. The code's choice is fair.
- when a sale falls under (e) or (f) and also under one of (a)-(d), disclosureAndRefundRulesApply returns true. P01 says 17538(d)/(e) 'shall apply to' (a)-(d), and that supports the result.
- adIsPrinted is a single Bool. When advertising is mixed, the type-size rule should be checked for each printed ad, and the fields cannot express that.
-/

namespace CaliforniaLaw.BPC.S17538_3

/-- Type of institution offering financial services (P07). -/
inductive Institution where
  /-- Supervised bank, national bank, bank holding company, state or federal savings and loan, state or federal credit union, or a subsidiary or affiliate, or an authorized industrial loan company, licensed personal property broker, licensed consumer finance lender, licensed commercial finance lender, or person licensed under Division 4 (commencing with Section 10000). -/
  | listedInstitution
  /-- Any other seller. -/
  | other
  deriving DecidableEq, Repr

/-- Cause of a delay in delivery (P08). -/
inductive DelayCause where
  /-- No delay, or a delay for some other reason. -/
  | otherOrNone
  /-- United States Postal Service. -/
  | postalService
  /-- Act of God. -/
  | actOfGod
  /-- Strike by the vendor's own employees. -/
  | vendorEmployeeStrike
  deriving DecidableEq, Repr

/-- One sale to which Section 17538 might apply, and facts about possible exemptions. -/
structure Case where
  /-- All the vendor's advertising for the goods/services contains, for each item or service, a notice that a delay of a specified period may be expected (P02). -/
  allAdsHaveDelayNotice : Bool := false
  /-- The advertising is printed (P02). -/
  adIsPrinted : Bool := false
  /-- For printed advertising, the notice is in type at least as large as that showing the price (P02). -/
  noticeTypeAtLeastPriceSize : Bool := false
  /-- One of the Section 17538 events (ship, refund, notice, substitute) occurred no later than the end of the period specified in the advertisement (P03). -/
  eventOccurredByAdvertisedPeriod : Bool := false
  /-- Goods/services by nature not ready for use until a future date and cannot be stocked at time of order, such as quarterly magazines (P04). -/
  notReadyUntilFutureDate : Bool := false
  /-- The goods are ordered for serial delivery, such as magazine subscriptions (P05). -/
  orderedForSerialDelivery : Bool := false
  /-- This delivery is the first installment of that serial order (P05). -/
  isFirstInstallment : Bool := false
  /-- Telecommunications goods or services sold by a telecommunications company (P06). -/
  telecomSoldByTelecomCompany : Bool := false
  /-- The telecommunications goods or services were purchased for use primarily for personal, family or household purposes (P06). -/
  telecomPrimarilyPersonalUse : Bool := false
  /-- The goods/services are financial services offered in the ordinary course of business (P07). -/
  isFinancialServiceInOrdinaryCourse : Bool := false
  /-- The kind of institution offering them (P07). -/
  institution : Institution := Institution.other
  /-- Cause of the delay in delivery, if the question is about a delay (P08). -/
  delayCause : DelayCause := DelayCause.otherOrNone
  deriving DecidableEq, Repr

-- (a): "all advertising ... contains a notice as to each item or service offered, which, in the case of printed advertising, shall be in a type size at least as large as that indicating the price, that a delay may be expected of a specified period. In those cases, one of the events described in Section 17538 must occur no later than the expiration of the period specified in the advertisement."
-- Reading chosen: the event requirement is a condition of the (a) exemption.
def exemptA (c : Case) : Bool :=
  c.allAdsHaveDelayNotice && (!c.adIsPrinted || c.noticeTypeAtLeastPriceSize) &&
  c.eventOccurredByAdvertisedPeriod

-- (b): "goods or services, such as quarterly magazines, which by their nature are not ready for use or consumption until a future date and for that reason cannot be stocked at the time of order."
def exemptB (c : Case) : Bool := c.notReadyUntilFutureDate

-- (c): "installments other than the first of goods, such as magazine subscriptions, ordered for serial delivery."
def exemptC (c : Case) : Bool := c.orderedForSerialDelivery && !c.isFirstInstallment

-- (d): "any telecommunications goods and services sold by a telecommunications company, except those ... purchased for use primarily for personal, family, or household purposes."
def exemptD (c : Case) : Bool := c.telecomSoldByTelecomCompany && !c.telecomPrimarilyPersonalUse

-- (e): "financial services offered in the ordinary course of business by" a listed institution.
def exemptE (c : Case) : Bool :=
  c.isFinancialServiceInOrdinaryCourse &&
  (match c.institution with
   | Institution.listedInstitution => true
   | Institution.other => false)

-- (f): "any delay in delivery ... caused by the United States Postal Service, an act of God, or a labor strike by the vendor's employees."
def exemptF (c : Case) : Bool :=
  match c.delayCause with
  | DelayCause.otherOrNone => false
  | DelayCause.postalService => true
  | DelayCause.actOfGod => true
  | DelayCause.vendorEmployeeStrike => true

/-- True if the sale is exempt from the core of Section 17538 (its delivery/refund timing rules in 17538(a)-(c)) under one of (a)-(f). Does NOT say whether 17538(d) and (e) still apply. -/
def exemptFromCoreRules (c : Case) : Bool :=
  exemptA c || exemptB c || exemptC c || exemptD c || exemptE c || exemptF c

/-- True if subdivisions (d) (online disclosures) and (e) (refund processing) of Section 17538 still apply to the sale: they apply where the exemption is under (a), (b), (c) or (d) of this section, and do not apply for exemptions under (e) or (f) (P01). -/
-- "except that subdivisions (d) and (e) of Section 17538 shall apply to subdivisions (a), (b), (c), and (d) of this section"
-- Reading chosen: true if any of (a)-(d) exempts the sale; false if only (e) or (f) exempts it;
-- true if there is no exemption at all (Section 17538 then applies in full).
def disclosureAndRefundRulesApply (c : Case) : Bool :=
  exemptA c || exemptB c || exemptC c || exemptD c || !exemptFromCoreRules c

#guard exemptFromCoreRules { allAdsHaveDelayNotice := true, eventOccurredByAdvertisedPeriod := true } = true
#guard exemptFromCoreRules { allAdsHaveDelayNotice := true, eventOccurredByAdvertisedPeriod := false } = false
#guard exemptFromCoreRules { allAdsHaveDelayNotice := true, adIsPrinted := true, noticeTypeAtLeastPriceSize := false, eventOccurredByAdvertisedPeriod := true } = false
#guard exemptFromCoreRules { allAdsHaveDelayNotice := true, adIsPrinted := true, noticeTypeAtLeastPriceSize := true, eventOccurredByAdvertisedPeriod := true } = true
#guard exemptFromCoreRules { notReadyUntilFutureDate := true } = true
#guard exemptFromCoreRules { orderedForSerialDelivery := true, isFirstInstallment := true } = false
#guard exemptFromCoreRules { orderedForSerialDelivery := true, isFirstInstallment := false } = true
#guard exemptFromCoreRules { telecomSoldByTelecomCompany := true } = true
#guard exemptFromCoreRules { telecomSoldByTelecomCompany := true, telecomPrimarilyPersonalUse := true } = false
#guard exemptFromCoreRules { isFinancialServiceInOrdinaryCourse := true, institution := Institution.listedInstitution } = true
#guard exemptFromCoreRules { isFinancialServiceInOrdinaryCourse := true, institution := Institution.other } = false
#guard exemptFromCoreRules { delayCause := DelayCause.actOfGod } = true
#guard exemptFromCoreRules {} = false
#guard disclosureAndRefundRulesApply { notReadyUntilFutureDate := true } = true
#guard disclosureAndRefundRulesApply { delayCause := DelayCause.postalService } = false
#guard disclosureAndRefundRulesApply { isFinancialServiceInOrdinaryCourse := true, institution := Institution.listedInstitution } = false
#guard disclosureAndRefundRulesApply { telecomSoldByTelecomCompany := true, delayCause := DelayCause.actOfGod } = true
#guard disclosureAndRefundRulesApply {} = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- non-printed ads with delay notice (P02 P03): (a) notice in all advertising
#guard (exemptFromCoreRules {allAdsHaveDelayNotice := true, eventOccurredByAdvertisedPeriod := true} == true)

-- printed, notice type large enough (P02 P03): type at least as large as price
#guard (exemptFromCoreRules {allAdsHaveDelayNotice := true, adIsPrinted := true, noticeTypeAtLeastPriceSize := true, eventOccurredByAdvertisedPeriod := true} == true)

-- printed, notice type too small (P02): printed notice must be at least price type size
#guard (exemptFromCoreRules {allAdsHaveDelayNotice := true, adIsPrinted := true, eventOccurredByAdvertisedPeriod := true} == false)

-- no exemption facts (P01): none of (a)-(f)
#guard (exemptFromCoreRules {} == false)

-- quarterly magazine (P04): (b)
#guard (exemptFromCoreRules {notReadyUntilFutureDate := true} == true)

-- first installment of subscription (P05): (c) only installments other than first
#guard (exemptFromCoreRules {orderedForSerialDelivery := true, isFirstInstallment := true} == false)

-- later installment (P05): (c)
#guard (exemptFromCoreRules {orderedForSerialDelivery := true} == true)

-- business telecom (P06): (d)
#guard (exemptFromCoreRules {telecomSoldByTelecomCompany := true} == true)

-- household telecom (P06): (d) excepts personal/family/household use
#guard (exemptFromCoreRules {telecomSoldByTelecomCompany := true, telecomPrimarilyPersonalUse := true} == false)

-- bank financial services (P07): (e)
#guard (exemptFromCoreRules {isFinancialServiceInOrdinaryCourse := true, institution := Institution.listedInstitution} == true)

-- financial services by other seller (P07): (e) needs listed institution
#guard (exemptFromCoreRules {isFinancialServiceInOrdinaryCourse := true} == false)

-- bank selling non-financial goods (P07): (e) only financial services in ordinary course
#guard (exemptFromCoreRules {institution := Institution.listedInstitution} == false)

-- postal delay (P08): (f)
#guard (exemptFromCoreRules {delayCause := DelayCause.postalService} == true)

-- act of God (P08): (f)
#guard (exemptFromCoreRules {delayCause := DelayCause.actOfGod} == true)

-- vendor strike (P08): (f)
#guard (exemptFromCoreRules {delayCause := DelayCause.vendorEmployeeStrike} == true)

-- (d)(e) apply: ad notice exemption (P01 P02): exemption (a): 17538(d),(e) still apply
#guard (disclosureAndRefundRulesApply {allAdsHaveDelayNotice := true, eventOccurredByAdvertisedPeriod := true} == true)

-- (d)(e) apply: quarterly (P01 P04): exemption (b)
#guard (disclosureAndRefundRulesApply {notReadyUntilFutureDate := true} == true)

-- (d)(e) apply: later installment (P01 P05): exemption (c)
#guard (disclosureAndRefundRulesApply {orderedForSerialDelivery := true} == true)

-- (d)(e) apply: business telecom (P01 P06): exemption (d)
#guard (disclosureAndRefundRulesApply {telecomSoldByTelecomCompany := true} == true)

-- (d)(e) not: bank (P01 P07): exemption (e) removes all of 17538
#guard (disclosureAndRefundRulesApply {isFinancialServiceInOrdinaryCourse := true, institution := Institution.listedInstitution} == false)

-- (d)(e) not: postal delay (P01 P08): exemption (f) removes all of 17538
#guard (disclosureAndRefundRulesApply {delayCause := DelayCause.postalService} == false)

-- (d)(e) apply: no exemption (P01): not exempt, 17538 applies in full
#guard (disclosureAndRefundRulesApply {} == true)

end CaliforniaLaw.BPC.S17538_3
