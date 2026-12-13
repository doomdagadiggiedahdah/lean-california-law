/-!
# Civil Code § 1689.24

Status: **passed**

## The law

Stats. 2020, Ch. 158, Sec. 10 (AB 2471, 2019-20 session). In force from 2021-01-01.

**P01** As used in Sections 1689.20 to 1689.23, inclusive:

**P02** (a) “Seminar sales solicitation contract or offer” means any contract, whether single or multiple, or any offer which is subject to approval, for the sale, lease, or rental of goods or services or both, made using selling techniques in a seminar setting in an amount of twenty-five dollars ($25) or more, including any interest or service charges. “Seminar sales solicitation contract” does not include any contract under which the buyer has the right to rescind pursuant to Title 1, Chapter 2, Section 125 of the Federal Consumer Credit Protection Act (Public Law 90-321) and the regulations promulgated pursuant thereto or any contract which contains a written and dated statement signed by the
prospective buyer stating that the negotiation between the parties was initiated by the prospective buyer.

**P03** (b) “Seminar setting” means premises other than the residence of the buyer.

**P04** (c) “Goods” means tangible chattels bought for use primarily for personal, family, or household purposes, including certificates or coupons exchangeable for these goods, and including goods which, at the time of the sale or subsequently, are to be so affixed to real property as to become a part of the real property whether or not severable therefrom, but does not include any vehicle required to be registered under the Vehicle Code, nor any goods sold with a vehicle if sold under a contract governed by Section 2982, and does not include any mobilehome, as defined in Section 18008 of the Health and Safety Code, nor any goods sold with a mobilehome if either are sold under a contract subject to Section
18036.5 of the Health and Safety Code.

**P05** (d) “Services” means work, labor and services, including, but not limited to, services furnished in connection with the repair, alteration, or improvement of residential premises, or services furnished in connection with the sale or repair of goods as defined in Section 1802.1, and courses of instruction, regardless of the purpose for which they are taken, but does not include the services of attorneys, real estate brokers and salesmen, securities dealers or investment counselors, physicians, optometrists, or dentists, nor financial services offered by banks, savings institutions, credit unions, industrial loan companies, personal property brokers, consumer finance lenders, or commercial finance lenders, organized pursuant to state or federal law, which are not connected with the sale of goods or services, as defined herein, nor the sale of insurance which is not connected with the
sale of goods or services as defined herein, nor services in connection with the sale or installation of mobilehomes or of goods sold with a mobilehome if either are sold or installed under a contract subject to Section 18036.5 of the Health and Safety Code, nor services for which the tariffs, rates, charges, costs, or expenses, including in each instance the time sale price, is required by law to be filed with and approved by the federal government or any official, department, division, commission, or agency of the United States or of the State of California.

**P06** (e) “Business day” means any calendar day except Sunday, or the following business holidays:

**P07** New Year’s Day, Washington’s Birthday, Memorial Day, Independence Day, Labor Day, Columbus Day, Veterans’ Day, Thanksgiving Day, and Christmas Day.

**P08** (f) “Senior citizen” means an individual who is 65 years of age or
older.
-/

/-!
## Choices made where the text is open

- "goods or services or both": I treat the contract as covered if either the goods part or the services part qualifies; a mixed contract with an excluded goods part but ordinary services is covered. Please confirm.
- "Whether single or multiple" contracts: the header has one amount; whether multiple contracts are summed for the $25 threshold is not modelled.
- The "or" in P02 exclusions (federal rescission right OR buyer-initiated statement): either one removes the contract; modelled that way.
- "Selling techniques" and "seminar setting" (premises other than the buyer's residence) are taken as given facts; what counts as selling techniques is left to a court.
- Business holidays: when a listed holiday falls on a Sunday or is observed on another day, the header gives only a flag for the date; the observed-date rule is not in this section.
- The mobilehome-services and rate-regulated exclusions are represented by one ServiceKind value for the whole contract; mixed contracts are not modelled.
- A mobilehome itself sold other than under a contract subject to H&S 18036.5: "if either are sold under a contract subject to Section 18036.5" may or may not condition the mobilehome exclusion.
- A contract for both excluded goods (or excluded services) and qualifying goods/services: unclear whether the mixed contract qualifies.
-/

/-!
## Points a checker marked as unclear or missing

- P02's exclusions are worded as 'Seminar sales solicitation contract does not include any contract ...'. The code applies them to offers as well. That is a fair reading.
- serviceKind is a single enum, so a contract cannot hold both ordinary and excluded services, or several excluded kinds at once. The financial and insurance exclusions are already pre-filtered for 'not connected with the sale of goods or services'. This works for typical cases.
-/

namespace CaliforniaLaw.CIV.S1689_24

/-- Day of the week. -/
inductive Weekday where
  | monday | tuesday | wednesday | thursday | friday | saturday | sunday
  deriving DecidableEq, Repr

/-- Kind of provider or service that is excluded from "services" (P05). -/
inductive ServiceKind where
  /-- Ordinary work, labor or services, including repair/alteration/improvement of residential premises, services connected with sale or repair of goods, and courses of instruction (P05). -/
  | ordinary
  /-- Services of attorneys, real estate brokers/salesmen, securities dealers, investment counselors, physicians, optometrists, or dentists (P05). -/
  | excludedProfessional
  /-- Financial services of banks, savings institutions, credit unions, industrial loan companies, personal property brokers, consumer finance or commercial finance lenders, not connected with the sale of goods or services (P05). -/
  | unconnectedFinancial
  /-- Sale of insurance not connected with sale of goods or services (P05). -/
  | unconnectedInsurance
  /-- Services connected with sale or installation of mobilehomes (or goods sold with one) under a contract subject to H&S Code 18036.5 (P05). -/
  | mobilehomeServices
  /-- Services whose tariffs, rates, charges, costs or expenses (including time sale price) must by law be filed with and approved by a federal or California authority (P05). -/
  | rateRegulated
  deriving DecidableEq, Repr

/-- Facts about a contract or offer, and a date and person for the other definitions. -/
structure Case where
  /-- Whether it is a contract (single or multiple) or an offer subject to approval (P02). -/
  isContractOrOffer : Bool := true
  /-- Whether it is for sale, lease or rental of goods (P02). -/
  involvesGoods : Bool := false
  /-- Whether the goods are tangible chattels bought primarily for personal, family or household use, or certificates/coupons exchangeable for them, or goods to be affixed to real property (P04). -/
  goodsArePersonalUseChattels : Bool := false
  /-- Whether the goods are a vehicle required to be registered under the Vehicle Code (P04). -/
  goodsAreRegisteredVehicle : Bool := false
  /-- Whether the goods are sold with a vehicle under a contract governed by Section 2982 (P04). -/
  goodsSoldWithVehicleUnder2982 : Bool := false
  /-- Whether the goods are a mobilehome as defined in H&S Code 18008 (P04). -/
  goodsAreMobilehome : Bool := false
  /-- Whether the goods are sold with a mobilehome under a contract subject to H&S Code 18036.5 (P04). -/
  goodsSoldWithMobilehomeUnder18036_5 : Bool := false
  /-- Whether it is for sale, lease or rental of services (P02). -/
  involvesServices : Bool := false
  /-- Kind of services involved (P05). -/
  serviceKind : ServiceKind := ServiceKind.ordinary
  /-- Total amount in cents including any interest or service charges (P02; threshold $25 = 2500 cents). -/
  amountCents : Nat := 0
  /-- Whether the contract was made using selling techniques (P02). -/
  usesSellingTechniques : Bool := true
  /-- Whether the sale was made on premises other than the buyer's residence (P03). -/
  atPremisesOtherThanBuyerResidence : Bool := true
  /-- Whether the buyer has a right to rescind under Section 125 of the federal Consumer Credit Protection Act and its regulations (P02). -/
  buyerHasFederalRescissionRight : Bool := false
  /-- Whether the contract contains a written, dated statement signed by the prospective buyer stating the buyer initiated the negotiation (P02). -/
  hasBuyerInitiatedStatement : Bool := false
  /-- Day of the week of a date in question (P06). -/
  weekday : Weekday := Weekday.monday
  /-- Whether that date is New Year's Day, Washington's Birthday, Memorial Day, Independence Day, Labor Day, Columbus Day, Veterans' Day, Thanksgiving Day, or Christmas Day (P07). -/
  isListedBusinessHoliday : Bool := false
  /-- Age in whole years of an individual in question (P08). -/
  ageYears : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the goods count as "goods" under P04. -/
-- "'Goods' means tangible chattels bought for use primarily for personal, family, or household
-- purposes ... but does not include any vehicle required to be registered under the Vehicle Code,
-- nor any goods sold with a vehicle if sold under a contract governed by Section 2982, and does not
-- include any mobilehome ..., nor any goods sold with a mobilehome if either are sold under a
-- contract subject to Section 18036.5."
def goodsQualify (c : Case) : Bool :=
  c.involvesGoods && c.goodsArePersonalUseChattels && !c.goodsAreRegisteredVehicle &&
    !c.goodsSoldWithVehicleUnder2982 && !c.goodsAreMobilehome &&
    !c.goodsSoldWithMobilehomeUnder18036_5

/-- Whether the services count as "services" under P05. -/
-- "'Services' means work, labor and services ... but does not include [excluded professionals,
-- unconnected financial services, unconnected insurance, mobilehome services, rate-regulated services]."
def servicesQualify (c : Case) : Bool :=
  c.involvesServices && (match c.serviceKind with
    | ServiceKind.ordinary => true
    | _ => false)

/-- Whether it is a "seminar sales solicitation contract or offer" under P02-P05. Does not cover the rights in Sections 1689.20-1689.23. -/
-- "any contract, whether single or multiple, or any offer which is subject to approval, for the
-- sale, lease, or rental of goods or services or both, made using selling techniques in a seminar
-- setting in an amount of twenty-five dollars ($25) or more ... does not include any contract under
-- which the buyer has the right to rescind pursuant to ... Section 125 of the Federal Consumer
-- Credit Protection Act ... or any contract which contains a written and dated statement signed by
-- the prospective buyer stating that the negotiation ... was initiated by the prospective buyer."
-- "Seminar setting" means premises other than the residence of the buyer (P03).
def isSeminarSalesContract (c : Case) : Bool :=
  c.isContractOrOffer && (goodsQualify c || servicesQualify c) &&
    decide (c.amountCents ≥ 2500) && c.usesSellingTechniques &&
    c.atPremisesOtherThanBuyerResidence &&
    !c.buyerHasFederalRescissionRight && !c.hasBuyerInitiatedStatement

/-- Whether the date in question (weekday, holiday fields) is a "business day" (P06-P07). -/
-- "'Business day' means any calendar day except Sunday, or the following business holidays: ..."
def isBusinessDay (c : Case) : Bool :=
  !(decide (c.weekday = Weekday.sunday)) && !c.isListedBusinessHoliday

/-- Whether the individual (ageYears) is a "senior citizen" (P08). -/
-- "an individual who is 65 years of age or older."
def isSeniorCitizen (c : Case) : Bool :=
  decide (c.ageYears ≥ 65)

#guard isSeminarSalesContract { involvesServices := true, amountCents := 2500 } = true
#guard isSeminarSalesContract { involvesServices := true, amountCents := 2499 } = false
#guard isSeminarSalesContract { involvesServices := true, amountCents := 2501 } = true
#guard isSeminarSalesContract { involvesGoods := true, goodsArePersonalUseChattels := true, amountCents := 5000 } = true
#guard isSeminarSalesContract { involvesGoods := true, goodsArePersonalUseChattels := true, goodsAreRegisteredVehicle := true, amountCents := 5000 } = false
#guard isSeminarSalesContract { involvesGoods := true, goodsArePersonalUseChattels := true, goodsSoldWithMobilehomeUnder18036_5 := true, amountCents := 5000 } = false
#guard isSeminarSalesContract { involvesServices := true, serviceKind := ServiceKind.excludedProfessional, amountCents := 5000 } = false
#guard isSeminarSalesContract { involvesServices := true, serviceKind := ServiceKind.rateRegulated, amountCents := 5000 } = false
#guard isSeminarSalesContract { involvesServices := true, amountCents := 5000, atPremisesOtherThanBuyerResidence := false } = false
#guard isSeminarSalesContract { involvesServices := true, amountCents := 5000, buyerHasFederalRescissionRight := true } = false
#guard isSeminarSalesContract { involvesServices := true, amountCents := 5000, hasBuyerInitiatedStatement := true } = false
#guard isSeminarSalesContract { amountCents := 5000 } = false
#guard isBusinessDay { weekday := Weekday.sunday } = false
#guard isBusinessDay { weekday := Weekday.saturday } = true
#guard isBusinessDay { weekday := Weekday.monday, isListedBusinessHoliday := true } = false
#guard isBusinessDay { weekday := Weekday.monday } = true
#guard isSeniorCitizen { ageYears := 65 } = true
#guard isSeniorCitizen { ageYears := 64 } = false
#guard isSeniorCitizen { ageYears := 66 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- goods at exactly $25 (P02 P03 P04): $25 or more, seminar setting, selling techniques
#guard (isSeminarSalesContract {involvesGoods := true, goodsArePersonalUseChattels := true, amountCents := 2500} == true)

-- goods at $24.99 (P02): under $25
#guard (isSeminarSalesContract {involvesGoods := true, goodsArePersonalUseChattels := true, amountCents := 2499} == false)

-- goods at $25.01 (P02): over $25
#guard (isSeminarSalesContract {involvesGoods := true, goodsArePersonalUseChattels := true, amountCents := 2501} == true)

-- ordinary services (P02 P05): work, labor and services
#guard (isSeminarSalesContract {involvesServices := true, serviceKind := ServiceKind.ordinary, amountCents := 2500} == true)

-- attorney services (P05): professional services excluded
#guard (isSeminarSalesContract {involvesServices := true, serviceKind := ServiceKind.excludedProfessional, amountCents := 10000} == false)

-- unconnected bank services (P05): financial services excluded
#guard (isSeminarSalesContract {involvesServices := true, serviceKind := ServiceKind.unconnectedFinancial, amountCents := 10000} == false)

-- unconnected insurance (P05): insurance excluded
#guard (isSeminarSalesContract {involvesServices := true, serviceKind := ServiceKind.unconnectedInsurance, amountCents := 10000} == false)

-- rate-regulated services (P05): filed-tariff services excluded
#guard (isSeminarSalesContract {involvesServices := true, serviceKind := ServiceKind.rateRegulated, amountCents := 10000} == false)

-- goods not for personal use (P04): goods must be personal, family or household
#guard (isSeminarSalesContract {involvesGoods := true, goodsArePersonalUseChattels := false, amountCents := 10000} == false)

-- registered vehicle (P04): vehicles excluded
#guard (isSeminarSalesContract {involvesGoods := true, goodsArePersonalUseChattels := true, goodsAreRegisteredVehicle := true, amountCents := 10000} == false)

-- goods with vehicle under 2982 (P04): excluded
#guard (isSeminarSalesContract {involvesGoods := true, goodsArePersonalUseChattels := true, goodsSoldWithVehicleUnder2982 := true, amountCents := 10000} == false)

-- goods with mobilehome under 18036.5 (P04): excluded
#guard (isSeminarSalesContract {involvesGoods := true, goodsArePersonalUseChattels := true, goodsSoldWithMobilehomeUnder18036_5 := true, amountCents := 10000} == false)

-- at buyer's residence (P02 P03): not a seminar setting
#guard (isSeminarSalesContract {involvesGoods := true, goodsArePersonalUseChattels := true, amountCents := 10000, atPremisesOtherThanBuyerResidence := false} == false)

-- no selling techniques (P02): must use selling techniques
#guard (isSeminarSalesContract {involvesGoods := true, goodsArePersonalUseChattels := true, amountCents := 10000, usesSellingTechniques := false} == false)

-- federal rescission right (P02): excluded
#guard (isSeminarSalesContract {involvesGoods := true, goodsArePersonalUseChattels := true, amountCents := 10000, buyerHasFederalRescissionRight := true} == false)

-- buyer-initiated statement (P02): excluded
#guard (isSeminarSalesContract {involvesGoods := true, goodsArePersonalUseChattels := true, amountCents := 10000, hasBuyerInitiatedStatement := true} == false)

-- not a contract or offer (P02): must be a contract or offer
#guard (isSeminarSalesContract {isContractOrOffer := false, involvesGoods := true, goodsArePersonalUseChattels := true, amountCents := 10000} == false)

-- Saturday (P06): only Sunday excluded
#guard (isBusinessDay {weekday := Weekday.saturday} == true)

-- Sunday (P06): Sunday excluded
#guard (isBusinessDay {weekday := Weekday.sunday} == false)

-- Monday holiday (P06 P07): listed holiday
#guard (isBusinessDay {weekday := Weekday.monday, isListedBusinessHoliday := true} == false)

-- age 65 (P08): 65 or older
#guard (isSeniorCitizen {ageYears := 65} == true)

-- age 64 (P08): under 65
#guard (isSeniorCitizen {ageYears := 64} == false)

-- age 66 (P08): over 65
#guard (isSeniorCitizen {ageYears := 66} == true)

end CaliforniaLaw.CIV.S1689_24
