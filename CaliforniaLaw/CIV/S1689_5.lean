/-!
# Civil Code § 1689.5

Status: **passed**

## The law

Stats. 2020, Ch. 158, Sec. 4 (AB 2471, 2019-20 session). In force from 2021-01-01.

**P01** As used in Sections 1689.6 to 1689.11, inclusive, and in Section 1689.14, all of the following definitions apply:

**P02** (a) “Home solicitation contract or offer” means any contract, whether single or multiple, or any offer which is subject to approval, for the sale, lease, or rental of goods or services or both, made at other than appropriate trade premises in an amount of twenty-five dollars ($25) or more, including any interest or service charges. “Home solicitation contract” does not include any contract under which the buyer has the right to rescind pursuant to Title 1, Chapter 2, Section 125 of the Federal Consumer Credit Protection Act (P.L. 90-321) and the regulations promulgated pursuant thereto.

**P03** (b) “Appropriate trade premises,” means premises where either the owner or seller normally carries on a business, or where goods are normally offered or exposed for sale in the course of a business carried on at those premises.

**P04** (c) “Goods” means tangible chattels bought for use primarily for personal, family, or household purposes, including certificates or coupons exchangeable for these goods, and including goods that, at the time of the sale or subsequently, are to be so affixed to real property as to become a part of the real property whether or not severable therefrom, but does not include any vehicle required to be registered under the Vehicle Code, nor any goods sold with this vehicle if sold under a contract governed by Section 2982, and does not include any mobilehome, as defined in Section 18008 of the Health and Safety Code, nor any goods sold with this mobilehome if either
are sold under a contract subject to Section 18036.5 of the Health and Safety Code.

**P05** (d) “Services” means work, labor and services, including, but not limited to, services furnished in connection with the repair, restoration, alteration, or improvement of residential premises, or services furnished in connection with the sale or repair of goods as defined in Section 1802.1, and courses of instruction, regardless of the purpose for which they are taken, but does not include the services of attorneys, real estate brokers and salesmen, securities dealers or investment counselors, physicians, optometrists, or dentists, nor financial services offered by banks, savings institutions, credit unions, industrial loan companies, personal property brokers, consumer finance lenders, or commercial finance lenders, organized pursuant to state or federal law, that are not connected with the sale of goods or services, as defined herein, nor the sale of insurance
that is not connected with the sale of goods or services as defined herein, nor services in connection with the sale or installation of mobilehomes or of goods sold with a mobilehome if either are sold or installed under a contract subject to Section 18036.5 of the Health and Safety Code, nor services for which the tariffs, rates, charges, costs, or expenses, including in each instance the time sale price, is required by law to be filed with and approved by the federal government or any official, department, division, commission, or agency of the United States or of the state.

**P06** (e) “Business day” means any calendar day except Sunday, or the following business holidays:

**P07** New Year’s Day, Washington’s Birthday, Memorial Day, Independence Day, Labor Day, Columbus Day, Veterans’ Day, Thanksgiving Day, and Christmas Day.

**P08** (f) “Senior citizen” means an individual who is 65 years of age or
older.
-/

/-!
## Choices made where the text is open

- P02: the federal rescission exclusion names only "Home solicitation contract", not "offer". I applied it to both. Should offers be left in?
- P02: "in an amount of twenty-five dollars ($25) or more" — I read it as the total price including interest and service charges, with exactly $25 included.
- P02/P03: "made at other than appropriate trade premises" — I treated premises as appropriate if either P03 condition holds (the "either ... or" reading).
- P05: the header has one flag per excluded service group. Whether a given service falls in a group (e.g. a bank service "connected with" a sale of goods) is decided outside this file.
- P07: whether a holiday falling on a Sunday shifts to another day is not addressed in the text. I did not shift it.
- Whether the federal-rescission exclusion (worded only for "home solicitation contract") also removes an "offer" from the definition; tests use it only without distinguishing.
-/

/-!
## Points a checker marked as unclear or missing

- the federal Section 125 rescission exclusion is worded only for 'home solicitation contract'. The code also applies it to offers.
- Subject is goods OR services. A contract for 'both' (P02), where one part is excluded and the other qualifies, cannot be expressed.
- goodsMobilehomeExcluded merges 'is a mobilehome' (excluded outright) with 'goods sold with a mobilehome under an 18036.5 contract'. The user must apply the condition themselves.
- serviceExcludedFinancialOrInsurance merges the financial-services and insurance exclusions, each with its 'not connected with the sale of goods or services' condition.
-/

namespace CaliforniaLaw.CIV.S1689_5

/-- Day of the week. -/
inductive Weekday where
  /-- Monday. -/
  | mon
  /-- Tuesday. -/
  | tue
  /-- Wednesday. -/
  | wed
  /-- Thursday. -/
  | thu
  /-- Friday. -/
  | fri
  /-- Saturday. -/
  | sat
  /-- Sunday. -/
  | sun
  deriving DecidableEq, Repr

/-- Whether the subject matter is goods or services. -/
inductive Subject where
  /-- Goods as defined (P04). -/
  | goods
  /-- Services as defined (P05). -/
  | services
  deriving DecidableEq, Repr

/-- A contract or offer and related definition questions (CIV-1689.5). -/
structure Case where
  /-- Subject matter of the contract (P02, P04, P05). -/
  subject : Subject := Subject.goods
  /-- A contract (single or multiple) or an offer subject to approval, for sale, lease or rental (P02). -/
  isContractOrOffer : Bool := true
  /-- Price in cents including interest or service charges (P02). -/
  amountCents : Nat := 0
  /-- The owner or seller normally carries on a business at the premises (P03). -/
  premisesNormalBusiness : Bool := false
  /-- Goods are normally offered or exposed for sale in a business there (P03). -/
  premisesGoodsNormallyOffered : Bool := false
  /-- Buyer has the right to rescind under the federal Consumer Credit Protection Act section 125 (P02). -/
  federalCreditRescissionRight : Bool := false
  /-- Goods are tangible chattels bought primarily for personal, family or household purposes, incl. exchangeable certificates and goods to be affixed to real property (P04). -/
  goodsPersonalUse : Bool := true
  /-- Goods are a vehicle required to be registered under the Vehicle Code, or goods sold with it under a Section 2982 contract (P04). -/
  goodsVehicleExcluded : Bool := false
  /-- Goods are a mobilehome, or sold with one under a Health and Safety Code 18036.5 contract (P04). -/
  goodsMobilehomeExcluded : Bool := false
  /-- Service is by an attorney, real estate broker/salesperson, securities dealer, investment counselor, physician, optometrist or dentist (P05). -/
  serviceExcludedProfessional : Bool := false
  /-- Service is a financial service or insurance by listed lenders/institutions not connected with sale of goods or services (P05). -/
  serviceExcludedFinancialOrInsurance : Bool := false
  /-- Service relates to sale or installation of a mobilehome (or goods sold with it) under a 18036.5 contract (P05). -/
  serviceExcludedMobilehome : Bool := false
  /-- Service whose rates must by law be filed with and approved by a federal or state government body (P05). -/
  serviceExcludedRegulatedRates : Bool := false
  /-- Day of week of the day asked about (P06). -/
  weekday : Weekday := Weekday.mon
  /-- The day is one of the listed holidays: New Year's, Washington's Birthday, Memorial, Independence, Labor, Columbus, Veterans', Thanksgiving, Christmas (P07). -/
  isListedHoliday : Bool := false
  /-- Age in whole years of the individual (P08). -/
  ageYears : Nat := 0
  deriving DecidableEq, Repr

-- "'Appropriate trade premises,' means premises where either the owner or seller normally carries
-- on a business, or where goods are normally offered or exposed for sale in the course of a
-- business carried on at those premises."
def appropriateTradePremises (c : Case) : Bool :=
  c.premisesNormalBusiness || c.premisesGoodsNormallyOffered

-- "'Goods' means tangible chattels bought for use primarily for personal, family, or household
-- purposes ... but does not include any vehicle required to be registered under the Vehicle Code
-- ... and does not include any mobilehome ..."
-- "'Services' means work, labor and services ... but does not include the services of attorneys,
-- real estate brokers and salesmen, ... nor financial services ... nor services in connection
-- with the sale or installation of mobilehomes ... nor services for which the tariffs, rates ...
-- [must] be filed with and approved by the federal government or ... the state."
def subjectQualifies (c : Case) : Bool :=
  match c.subject with
  | Subject.goods => c.goodsPersonalUse && !c.goodsVehicleExcluded && !c.goodsMobilehomeExcluded
  | Subject.services =>
      !(c.serviceExcludedProfessional || c.serviceExcludedFinancialOrInsurance
        || c.serviceExcludedMobilehome || c.serviceExcludedRegulatedRates)

/-- 1 if this is a "home solicitation contract or offer" (P02-P05), else 0. -/
-- "'Home solicitation contract or offer' means any contract, whether single or multiple, or any
-- offer which is subject to approval, for the sale, lease, or rental of goods or services or
-- both, made at other than appropriate trade premises in an amount of twenty-five dollars ($25)
-- or more, including any interest or service charges. 'Home solicitation contract' does not
-- include any contract under which the buyer has the right to rescind pursuant to ... Section 125
-- of the Federal Consumer Credit Protection Act ..."
-- Reading: the federal-rescission exclusion is applied to offers too (plainest single test).
-- $25 = 2500 cents; exactly $25 qualifies.
def isHomeSolicitation (c : Case) : Nat :=
  if c.isContractOrOffer && !appropriateTradePremises c && decide (c.amountCents >= 2500)
      && !c.federalCreditRescissionRight && subjectQualifies c then 1 else 0

/-- 1 if the day asked about is a "business day" (P06, P07), else 0. -/
-- "'Business day' means any calendar day except Sunday, or the following business holidays: New
-- Year's Day, Washington's Birthday, Memorial Day, Independence Day, Labor Day, Columbus Day,
-- Veterans' Day, Thanksgiving Day, and Christmas Day."
def isBusinessDay (c : Case) : Nat :=
  if c.weekday != Weekday.sun && !c.isListedHoliday then 1 else 0

/-- 1 if the individual is a "senior citizen" (65 or older) (P08), else 0. -/
-- "'Senior citizen' means an individual who is 65 years of age or older."
def isSeniorCitizen (c : Case) : Nat :=
  if decide (c.ageYears >= 65) then 1 else 0

#guard isHomeSolicitation { amountCents := 2500 } = 1
#guard isHomeSolicitation { amountCents := 2499 } = 0
#guard isHomeSolicitation { amountCents := 2501 } = 1
#guard isHomeSolicitation { amountCents := 10000, premisesNormalBusiness := true } = 0
#guard isHomeSolicitation { amountCents := 10000, premisesGoodsNormallyOffered := true } = 0
#guard isHomeSolicitation { amountCents := 10000, federalCreditRescissionRight := true } = 0
#guard isHomeSolicitation { amountCents := 10000, goodsVehicleExcluded := true } = 0
#guard isHomeSolicitation { amountCents := 10000, subject := Subject.services } = 1
#guard isHomeSolicitation { amountCents := 10000, subject := Subject.services, serviceExcludedProfessional := true } = 0
#guard isHomeSolicitation { amountCents := 10000, isContractOrOffer := false } = 0
#guard isBusinessDay { weekday := Weekday.sun } = 0
#guard isBusinessDay { weekday := Weekday.sat } = 1
#guard isBusinessDay { weekday := Weekday.mon, isListedHoliday := true } = 0
#guard isSeniorCitizen { ageYears := 65 } = 1
#guard isSeniorCitizen { ageYears := 64 } = 0
#guard isSeniorCitizen { ageYears := 66 } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- goods exactly $25 at home (P02 P04): $25 or more, not at trade premises, personal-use goods
#guard (isHomeSolicitation {amountCents := 2500} == 1)

-- goods $24.99 (P02): under $25
#guard (isHomeSolicitation {amountCents := 2499} == 0)

-- goods $25.01 (P02): over $25
#guard (isHomeSolicitation {amountCents := 2501} == 1)

-- seller's normal business premises (P02 P03): made at appropriate trade premises
#guard (isHomeSolicitation {amountCents := 5000, premisesNormalBusiness := true} == 0)

-- goods normally offered there (P02 P03): appropriate trade premises
#guard (isHomeSolicitation {amountCents := 5000, premisesGoodsNormallyOffered := true} == 0)

-- federal rescission right (P02): excluded when buyer may rescind under federal CCPA section 125
#guard (isHomeSolicitation {amountCents := 5000, federalCreditRescissionRight := true} == 0)

-- goods not personal use (P04): goods must be bought primarily for personal, family, household purposes
#guard (isHomeSolicitation {amountCents := 5000, goodsPersonalUse := false} == 0)

-- registered vehicle (P04): vehicles required to be registered are not goods
#guard (isHomeSolicitation {amountCents := 500000, goodsVehicleExcluded := true} == 0)

-- mobilehome (P04): mobilehome under 18036.5 contract not goods
#guard (isHomeSolicitation {amountCents := 500000, goodsMobilehomeExcluded := true} == 0)

-- services at home (P02 P05): services of $25 or more away from trade premises
#guard (isHomeSolicitation {subject := Subject.services, amountCents := 5000} == 1)

-- services, purpose irrelevant (P05): services definition has no personal-purpose requirement
#guard (isHomeSolicitation {subject := Subject.services, amountCents := 5000, goodsPersonalUse := false} == 1)

-- services $24.99 (P02 P05): under $25
#guard (isHomeSolicitation {subject := Subject.services, amountCents := 2499} == 0)

-- professional services (P05): attorneys, physicians etc. excluded
#guard (isHomeSolicitation {subject := Subject.services, amountCents := 5000, serviceExcludedProfessional := true} == 0)

-- financial services (P05): unconnected financial services/insurance excluded
#guard (isHomeSolicitation {subject := Subject.services, amountCents := 5000, serviceExcludedFinancialOrInsurance := true} == 0)

-- mobilehome services (P05): mobilehome installation under 18036.5 excluded
#guard (isHomeSolicitation {subject := Subject.services, amountCents := 5000, serviceExcludedMobilehome := true} == 0)

-- regulated-rate services (P05): services with rates filed and approved by government excluded
#guard (isHomeSolicitation {subject := Subject.services, amountCents := 5000, serviceExcludedRegulatedRates := true} == 0)

-- not a contract or offer (P02): must be a contract or offer for sale, lease or rental
#guard (isHomeSolicitation {amountCents := 5000, isContractOrOffer := false} == 0)

-- Saturday (P06): every calendar day except Sunday
#guard (isBusinessDay {weekday := Weekday.sat} == 1)

-- Sunday (P06): Sunday excluded
#guard (isBusinessDay {weekday := Weekday.sun} == 0)

-- Monday holiday (P06 P07): listed holiday excluded
#guard (isBusinessDay {weekday := Weekday.mon, isListedHoliday := true} == 0)

-- ordinary Wednesday (P06): not Sunday, not holiday
#guard (isBusinessDay {weekday := Weekday.wed, isListedHoliday := false} == 1)

-- age 65 (P08): 65 or older
#guard (isSeniorCitizen {ageYears := 65} == 1)

-- age 64 (P08): under 65
#guard (isSeniorCitizen {ageYears := 64} == 0)

-- age 66 (P08): over 65
#guard (isSeniorCitizen {ageYears := 66} == 1)

end CaliforniaLaw.CIV.S1689_5
