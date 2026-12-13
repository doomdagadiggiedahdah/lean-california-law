/-!
# Civil Code § 1940

Status: **passed**

## The law

Stats. 1996, Ch. 1023, Sec. 28 (SB 1497, 1995-96 session). In force from 1996-09-29.

**P01** (a) Except as provided in subdivision (b), this chapter shall apply to all persons who hire dwelling units located within this state including tenants, lessees, boarders, lodgers, and others, however denominated.

**P02** (b) The term “persons who hire” shall not include a person who maintains either of the following:

**P03** (1) Transient occupancy in a hotel, motel, residence club, or other facility when the transient
occupancy is or would be subject to tax under Section 7280 of the Revenue and Taxation Code.

**P04** The term “persons who hire” shall not include a person to whom this paragraph pertains if the person has not made valid payment for all room and other related charges owing as of the last day on which his or her occupancy is or would be subject to tax under Section 7280 of the Revenue and Taxation Code.

**P05** (2) Occupancy at a hotel or motel where the innkeeper retains a right of access to and control of the dwelling unit and the hotel or motel provides or offers all of the following services to all of the residents:

**P06** (A) Facilities for the safeguarding of personal property pursuant to Section 1860.

**P07** (B) Central telephone service subject to tariffs covering the same filed with the California Public Utilities Commission.

**P08** (C) Maid, mail, and room services.

**P09** (D) Occupancy for periods of less than seven days.

**P10** (E) Food service provided by a food establishment, as defined in Section 113780 of the Health and Safety Code, located on or adjacent to the premises of the hotel or motel and owned or operated by the innkeeper or owned or operated by a person or entity pursuant to a lease or similar relationship with the innkeeper or person or entity affiliated with the innkeeper.

**P11** (c) “Dwelling unit” means a structure or the part of a structure that is used as a home, residence, or sleeping place by one person who maintains a household or by two or more persons who maintain a common household.

**P12** (d) Nothing in this section
shall be construed to limit the application of any provision of this chapter to tenancy in a dwelling unit unless the provision is so limited by its specific terms.
-/

/-!
## Choices made where the text is open

- P09: "occupancy for periods of less than seven days" is read as the plain yes/no field `offersOccupancyUnderSevenDays`. Please confirm that offering it is enough, and whether it means the same as other "seven days" wording in the chapter.
- P05: "all of the residents" is read through the header fields, which already say "to all residents". Confirm that offering to only some residents means the exclusion does not apply.
- P10: "owned or operated by the innkeeper or owned or operated by a person or entity pursuant to a lease or similar relationship with the innkeeper or person or entity affiliated with the innkeeper" is read as three alternatives: the innkeeper itself, a lessee of the innkeeper or its affiliate, or an affiliate in its own right. The header supplies a field for each. Confirm that the third (affiliate with no lease) is intended.
- P03/P04: the transient exclusion is read as applying only when `transientOccupancyInFacility` is true. P04 excludes a person who has not paid once the taxable period has ended. A person who has paid is not excluded. This follows the header's stated intended reading.
- P11: "one person who maintains a household or two or more persons who maintain a common household" is taken from the two header fields. A unit that is not used as a home is not a dwelling unit. The header has no field that tells apart a one-person household from a common household. I read the single field `usedByHouseholdOrCommonHousehold` as covering both.
- Header: the hotel/motel exclusion needs `transientOccupancyInFacility` to be false for P05 to matter. P05 does not mention transience, and I have not required it. No header change is needed.
- P10: food establishment owned or operated by a person or entity affiliated with the innkeeper, with no lease. The words can be read as "pursuant to a lease or similar relationship with [the innkeeper or an affiliate]" (lease still needed) or as a separate alternative "or [owned or operated by a] person or entity affiliated with the innkeeper" (no lease needed). Left out.
- P04: a stay that was taxable under 7280 earlier, is not taxable now, and has unpaid charges, but is not "transient occupancy in a hotel, motel, residence club, or other facility". It is unclear whether P04 ("a person to whom this paragraph pertains") reaches anyone outside the P03 transient-occupancy group. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says 'a person to whom this paragraph pertains'. The code reads this as transient occupants under paragraph (1), keeps transientOccupancyInFacility true after the taxable period ends, and excludes only unpaid occupants once taxation has ended. This is a fair reading of P03 and P04 together.
- 'transient' and 'is or would be subject to tax under 7280' are each a single external yes/no (subjectToTax7280Now, taxableUnder7280EarlierButNotNow). The section does not define them, so this is acceptable. The model assumes the two flags are never both true.
- audit 1 case 0: Reading 1: 'or person or entity affiliated with the innkeeper' is a second party to the lease ('a lease ... with the innkeeper or [an] affiliate'). On that reading an affiliate that owns the food establishment in its own right does not meet (E), the hotel exclusion fails, and the chapter applies (claim true). Reading 2: the phrase is a third kind of owner or operator, next to the innkeeper and the lessee. On that reading (E) is met, the person is excluded, and the claim is false. The missing article before 'person' fits Reading 1. But it would be odd to cover an affiliate's lessee and not the affiliate itself, so both readings can fairly be defended.
- P04's 'valid payment' of 'all room and other related charges owing' is one boolean. Partial payment, disputed charges, or what counts as 'valid' cannot be expressed. Any of these could change the result once the taxable period has ended.
- P12 (no limiting of chapter provisions to tenancy unless their terms say so) is not modelled. chapterApplies says nothing about whether a particular provision reaches non-tenancy hirings. The code's docstring acknowledges this, and it does not change the yes/no applicability answer.
-/

namespace CaliforniaLaw.CIV.S1940

/-- Facts about one person (the occupant) and the unit they hire, for Civil Code 1940
(scope of the chapter on hiring of dwelling units). The section is in force from 1996-09-29; the
date of the hiring is deliberately NOT a field. Every case is assumed to fall on or after that
date and under this version of the text. -/
structure Case where
  /-- P01: the unit is located within California. -/
  unitInCalifornia : Bool := true
  /-- P01: the person hires the unit (as tenant, lessee, boarder, lodger or other, however named). -/
  personHires : Bool := true
  /-- P11: the structure or part of a structure is used as a home, residence, or sleeping place. -/
  usedAsHomeResidenceOrSleepingPlace : Bool := true
  /-- P11: that use is by one person who maintains a household, or by two or more persons who
  maintain a common household. -/
  usedByHouseholdOrCommonHousehold : Bool := true
  /-- P03: the occupancy is, or began as, transient occupancy in a hotel, motel, residence club, or
  other facility. The section does not define "transient"; this is one yes/no and stays true for a
  stay that has run past its taxable period. -/
  transientOccupancyInFacility : Bool := false
  /-- P03: as of the date the question is asked, the occupancy is or would be subject to tax under
  Revenue and Taxation Code 7280 (a legal question left to that section; one yes/no). This is the
  status NOW. A stay whose taxable period has ended is false here (and see
  `taxableUnder7280EarlierButNotNow`). -/
  subjectToTax7280Now : Bool := false
  /-- P04: the occupancy was subject to tax under 7280 earlier in the stay, but that taxable period
  has ended and it is not taxable now (so there is a "last day on which it was taxable"). False for
  a stay that is still taxable or was never taxable. -/
  taxableUnder7280EarlierButNotNow : Bool := false
  /-- P04: the person has made valid payment of all room and other related charges owing as of the
  last day on which the occupancy was or would be taxable under Section 7280. Only meaningful when
  `taxableUnder7280EarlierButNotNow` is true. Intended reading: P03 excludes while the occupancy is
  taxable now; once the taxable period has ended, the person who paid is not excluded by P03/P04,
  and the person who has not paid is excluded by P04. -/
  paidAllChargesByLastTaxableDay : Bool := true
  /-- P05: the occupancy is at a hotel or motel. -/
  occupancyAtHotelOrMotel : Bool := false
  /-- P05: the innkeeper retains a right of access to and control of the dwelling unit. -/
  innkeeperRetainsAccessAndControl : Bool := false
  /-- P06: the hotel or motel provides or offers to all residents facilities for safeguarding
  personal property pursuant to Section 1860. -/
  offersSafeguardingFacilities : Bool := false
  /-- P07: it provides or offers to all residents central telephone service subject to tariffs
  filed with the California Public Utilities Commission. -/
  offersCentralTelephoneUnderTariff : Bool := false
  /-- P08: it provides or offers to all residents maid service. -/
  offersMaidService : Bool := false
  /-- P08: it provides or offers to all residents mail service. -/
  offersMailService : Bool := false
  /-- P08: it provides or offers to all residents room service. -/
  offersRoomService : Bool := false
  /-- P09: it provides or offers to all residents occupancy for periods of less than seven days. -/
  offersOccupancyUnderSevenDays : Bool := false
  /-- P10: it provides or offers to all residents food service from a food establishment (as
  defined in Health and Safety Code 113780; a legal question left to that section) located on or
  adjacent to the premises. -/
  offersFoodServiceFromEstablishmentOnOrAdjacent : Bool := false
  /-- P10: that food establishment is owned or operated by the innkeeper itself. -/
  foodEstablishmentOwnedOrOperatedByInnkeeper : Bool := false
  /-- P10: that food establishment is owned or operated by a person or entity pursuant to a lease or
  similar relationship with the innkeeper, or with a person or entity affiliated with the innkeeper
  (the other party to the lease may be the innkeeper's affiliate). -/
  foodEstablishmentUnderLeaseOrSimilarWithInnkeeperOrAffiliate : Bool := false
  /-- P10: that food establishment is owned or operated by a person or entity affiliated with the
  innkeeper, in its own right (no lease needed). -/
  foodEstablishmentOwnedOrOperatedByAffiliate : Bool := false
  deriving DecidableEq, Repr

-- P03: "Transient occupancy in a hotel, motel, residence club, or other facility when the transient
-- occupancy is or would be subject to tax under Section 7280 of the Revenue and Taxation Code."
def transientTaxedNow (c : Case) : Bool :=
  c.transientOccupancyInFacility && c.subjectToTax7280Now

-- P04: "...shall not include a person to whom this paragraph pertains if the person has not made
-- valid payment for all room and other related charges owing as of the last day on which his or her
-- occupancy is or would be subject to tax under Section 7280..."
-- "This paragraph" is read as paragraph (1), i.e. transient occupancy.
def transientUnpaidAfterTaxPeriod (c : Case) : Bool :=
  c.transientOccupancyInFacility && c.taxableUnder7280EarlierButNotNow &&
    !c.paidAllChargesByLastTaxableDay

-- P02/P03/P04: "persons who hire" excludes a person who maintains transient occupancy (1).
def transientExcluded (c : Case) : Bool :=
  transientTaxedNow c || transientUnpaidAfterTaxPeriod c

-- P10: "Food service provided by a food establishment ... located on or adjacent to the premises of
-- the hotel or motel and owned or operated by the innkeeper or owned or operated by a person or
-- entity pursuant to a lease or similar relationship with the innkeeper or person or entity
-- affiliated with the innkeeper."
-- Plainest reading: three alternatives (innkeeper; lease with innkeeper or its affiliate; affiliate).
def foodServiceOk (c : Case) : Bool :=
  c.offersFoodServiceFromEstablishmentOnOrAdjacent &&
    (c.foodEstablishmentOwnedOrOperatedByInnkeeper ||
     c.foodEstablishmentUnderLeaseOrSimilarWithInnkeeperOrAffiliate ||
     c.foodEstablishmentOwnedOrOperatedByAffiliate)

-- P05-P09: "Occupancy at a hotel or motel where the innkeeper retains a right of access to and
-- control of the dwelling unit and the hotel or motel provides or offers all of the following
-- services to all of the residents: (A) safeguarding ... (B) central telephone ... (C) Maid, mail,
-- and room services. (D) Occupancy for periods of less than seven days. (E) Food service ..."
-- All of the conditions must hold (and). Maid, mail and room are all three required.
def hotelExcluded (c : Case) : Bool :=
  c.occupancyAtHotelOrMotel && c.innkeeperRetainsAccessAndControl &&
  c.offersSafeguardingFacilities && c.offersCentralTelephoneUnderTariff &&
  c.offersMaidService && c.offersMailService && c.offersRoomService &&
  c.offersOccupancyUnderSevenDays && foodServiceOk c

/-- True when the chapter applies to this occupant's hiring (P01, P02, P11, P12): the unit is a
dwelling unit in California hired by the person, and the person is not excluded from "persons who
hire" by the transient-occupancy exclusion (P03 while taxable now; P04 for an unpaid stay whose taxable period has ended) or the hotel/motel exclusion (P05-P10).
It does NOT say whether any particular provision of the chapter applies or is limited by its own
terms (P12), and gives no remedy, amount or time period. -/
-- P01: "this chapter shall apply to all persons who hire dwelling units located within this state"
-- P11: "'Dwelling unit' means a structure or the part of a structure that is used as a home,
-- residence, or sleeping place by one person who maintains a household or by two or more persons
-- who maintain a common household."
-- P02: "The term 'persons who hire' shall not include a person who maintains either of the following"
def chapterApplies (c : Case) : Bool :=
  c.unitInCalifornia && c.personHires &&
  c.usedAsHomeResidenceOrSleepingPlace && c.usedByHouseholdOrCommonHousehold &&
  !transientExcluded c && !hotelExcluded c

-- A fully qualifying hotel case used by tests.
def fullHotel : Case :=
  { occupancyAtHotelOrMotel := true, innkeeperRetainsAccessAndControl := true,
    offersSafeguardingFacilities := true, offersCentralTelephoneUnderTariff := true,
    offersMaidService := true, offersMailService := true, offersRoomService := true,
    offersOccupancyUnderSevenDays := true,
    offersFoodServiceFromEstablishmentOnOrAdjacent := true,
    foodEstablishmentOwnedOrOperatedByInnkeeper := true }

#guard chapterApplies {} == true
#guard chapterApplies { unitInCalifornia := false } == false
#guard chapterApplies { personHires := false } == false
#guard chapterApplies { usedAsHomeResidenceOrSleepingPlace := false } == false
#guard chapterApplies { usedByHouseholdOrCommonHousehold := false } == false
#guard chapterApplies { transientOccupancyInFacility := true, subjectToTax7280Now := true } == false
#guard chapterApplies { transientOccupancyInFacility := true } == true
def transientEnded : Case := { transientOccupancyInFacility := true, taxableUnder7280EarlierButNotNow := true }
#guard chapterApplies { transientEnded with paidAllChargesByLastTaxableDay := false } == false
#guard chapterApplies { transientEnded with paidAllChargesByLastTaxableDay := true } == true
#guard chapterApplies fullHotel == false
#guard chapterApplies { fullHotel with offersOccupancyUnderSevenDays := false } == true
#guard chapterApplies { fullHotel with offersRoomService := false } == true
#guard chapterApplies { fullHotel with innkeeperRetainsAccessAndControl := false } == true
#guard chapterApplies { fullHotel with foodEstablishmentOwnedOrOperatedByInnkeeper := false } == true
def hotelNoOwnFood : Case := { fullHotel with foodEstablishmentOwnedOrOperatedByInnkeeper := false }
#guard chapterApplies { hotelNoOwnFood with foodEstablishmentOwnedOrOperatedByAffiliate := true } == false
#guard chapterApplies { hotelNoOwnFood with foodEstablishmentUnderLeaseOrSimilarWithInnkeeperOrAffiliate := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain tenancy in California (P01 P11): dwelling unit in California hired by the person, no exclusion
#guard (chapterApplies {} == true)

-- unit outside California (P01): chapter applies to dwelling units located within this state
#guard (chapterApplies {unitInCalifornia := false} == false)

-- person does not hire (P01): chapter applies to persons who hire
#guard (chapterApplies {personHires := false} == false)

-- not used as home, residence or sleeping place (P01 P11): not a dwelling unit
#guard (chapterApplies {usedAsHomeResidenceOrSleepingPlace := false} == false)

-- no household or common household (P01 P11): dwelling unit needs a household or common household
#guard (chapterApplies {usedByHouseholdOrCommonHousehold := false} == false)

-- transient occupancy taxable now (P02 P03): transient occupancy subject to 7280 tax is excluded
#guard (chapterApplies {transientOccupancyInFacility := true, subjectToTax7280Now := true} == false)

-- transient occupancy taxable now, charges unpaid (P02 P03 P04): still excluded by P03 while taxable
#guard (chapterApplies {transientOccupancyInFacility := true, subjectToTax7280Now := true, paidAllChargesByLastTaxableDay := false} == false)

-- transient occupancy never taxable (P02 P03): P03 needs the occupancy to be or would be subject to 7280 tax
#guard (chapterApplies {transientOccupancyInFacility := true} == true)

-- taxable but not transient occupancy in a facility (P02 P03): P03 only covers transient occupancy in a hotel, motel, residence club or other facility
#guard (chapterApplies {subjectToTax7280Now := true} == true)

-- taxable period ended, all charges paid (P03 P04): no longer taxable and paid, so not excluded
#guard (chapterApplies {transientOccupancyInFacility := true, taxableUnder7280EarlierButNotNow := true, paidAllChargesByLastTaxableDay := true} == true)

-- taxable period ended, charges unpaid (P03 P04): P04 excludes a person who has not paid charges owing as of last taxable day
#guard (chapterApplies {transientOccupancyInFacility := true, taxableUnder7280EarlierButNotNow := true, paidAllChargesByLastTaxableDay := false} == false)

-- hotel with all services, food by innkeeper (P02 P05 P06 P07 P08 P09 P10): every condition of (b)(2) met
#guard (chapterApplies {occupancyAtHotelOrMotel := true, innkeeperRetainsAccessAndControl := true, offersSafeguardingFacilities := true, offersCentralTelephoneUnderTariff := true, offersMaidService := true, offersMailService := true, offersRoomService := true, offersOccupancyUnderSevenDays := true, offersFoodServiceFromEstablishmentOnOrAdjacent := true, foodEstablishmentOwnedOrOperatedByInnkeeper := true} == false)

-- hotel with all services, food under lease with innkeeper (P02 P05 P06 P07 P08 P09 P10): food establishment operated pursuant to a lease with the innkeeper qualifies
#guard (chapterApplies {occupancyAtHotelOrMotel := true, innkeeperRetainsAccessAndControl := true, offersSafeguardingFacilities := true, offersCentralTelephoneUnderTariff := true, offersMaidService := true, offersMailService := true, offersRoomService := true, offersOccupancyUnderSevenDays := true, offersFoodServiceFromEstablishmentOnOrAdjacent := true, foodEstablishmentUnderLeaseOrSimilarWithInnkeeperOrAffiliate := true} == false)

-- all services but not a hotel or motel (P05): (b)(2) only covers occupancy at a hotel or motel
#guard (chapterApplies {innkeeperRetainsAccessAndControl := true, offersSafeguardingFacilities := true, offersCentralTelephoneUnderTariff := true, offersMaidService := true, offersMailService := true, offersRoomService := true, offersOccupancyUnderSevenDays := true, offersFoodServiceFromEstablishmentOnOrAdjacent := true, foodEstablishmentOwnedOrOperatedByInnkeeper := true} == true)

-- hotel, innkeeper lacks access and control (P05): innkeeper must retain right of access and control
#guard (chapterApplies {occupancyAtHotelOrMotel := true, offersSafeguardingFacilities := true, offersCentralTelephoneUnderTariff := true, offersMaidService := true, offersMailService := true, offersRoomService := true, offersOccupancyUnderSevenDays := true, offersFoodServiceFromEstablishmentOnOrAdjacent := true, foodEstablishmentOwnedOrOperatedByInnkeeper := true} == true)

-- hotel missing safeguarding facilities (P05 P06): all of the services are required
#guard (chapterApplies {occupancyAtHotelOrMotel := true, innkeeperRetainsAccessAndControl := true, offersCentralTelephoneUnderTariff := true, offersMaidService := true, offersMailService := true, offersRoomService := true, offersOccupancyUnderSevenDays := true, offersFoodServiceFromEstablishmentOnOrAdjacent := true, foodEstablishmentOwnedOrOperatedByInnkeeper := true} == true)

-- hotel missing central telephone (P05 P07): all of the services are required
#guard (chapterApplies {occupancyAtHotelOrMotel := true, innkeeperRetainsAccessAndControl := true, offersSafeguardingFacilities := true, offersMaidService := true, offersMailService := true, offersRoomService := true, offersOccupancyUnderSevenDays := true, offersFoodServiceFromEstablishmentOnOrAdjacent := true, foodEstablishmentOwnedOrOperatedByInnkeeper := true} == true)

-- hotel missing maid service (P05 P08): maid, mail and room services all required
#guard (chapterApplies {occupancyAtHotelOrMotel := true, innkeeperRetainsAccessAndControl := true, offersSafeguardingFacilities := true, offersCentralTelephoneUnderTariff := true, offersMailService := true, offersRoomService := true, offersOccupancyUnderSevenDays := true, offersFoodServiceFromEstablishmentOnOrAdjacent := true, foodEstablishmentOwnedOrOperatedByInnkeeper := true} == true)

-- hotel missing mail service (P05 P08): maid, mail and room services all required
#guard (chapterApplies {occupancyAtHotelOrMotel := true, innkeeperRetainsAccessAndControl := true, offersSafeguardingFacilities := true, offersCentralTelephoneUnderTariff := true, offersMaidService := true, offersRoomService := true, offersOccupancyUnderSevenDays := true, offersFoodServiceFromEstablishmentOnOrAdjacent := true, foodEstablishmentOwnedOrOperatedByInnkeeper := true} == true)

-- hotel missing room service (P05 P08): maid, mail and room services all required
#guard (chapterApplies {occupancyAtHotelOrMotel := true, innkeeperRetainsAccessAndControl := true, offersSafeguardingFacilities := true, offersCentralTelephoneUnderTariff := true, offersMaidService := true, offersMailService := true, offersOccupancyUnderSevenDays := true, offersFoodServiceFromEstablishmentOnOrAdjacent := true, foodEstablishmentOwnedOrOperatedByInnkeeper := true} == true)

-- hotel not offering stays under seven days (P05 P09): occupancy for periods of less than seven days required
#guard (chapterApplies {occupancyAtHotelOrMotel := true, innkeeperRetainsAccessAndControl := true, offersSafeguardingFacilities := true, offersCentralTelephoneUnderTariff := true, offersMaidService := true, offersMailService := true, offersRoomService := true, offersFoodServiceFromEstablishmentOnOrAdjacent := true, foodEstablishmentOwnedOrOperatedByInnkeeper := true} == true)

-- hotel with no food service (P05 P10): food service required
#guard (chapterApplies {occupancyAtHotelOrMotel := true, innkeeperRetainsAccessAndControl := true, offersSafeguardingFacilities := true, offersCentralTelephoneUnderTariff := true, offersMaidService := true, offersMailService := true, offersRoomService := true, offersOccupancyUnderSevenDays := true, foodEstablishmentOwnedOrOperatedByInnkeeper := true} == true)

-- hotel food service by unrelated operator (P05 P10): food establishment must be owned or operated by innkeeper or under lease or similar relationship
#guard (chapterApplies {occupancyAtHotelOrMotel := true, innkeeperRetainsAccessAndControl := true, offersSafeguardingFacilities := true, offersCentralTelephoneUnderTariff := true, offersMaidService := true, offersMailService := true, offersRoomService := true, offersOccupancyUnderSevenDays := true, offersFoodServiceFromEstablishmentOnOrAdjacent := true} == true)

-- taxable period ended and paid, but full-service hotel (P04 P05 P06 P07 P08 P09 P10): escaping (b)(1) does not escape (b)(2)
#guard (chapterApplies {transientOccupancyInFacility := true, taxableUnder7280EarlierButNotNow := true, paidAllChargesByLastTaxableDay := true, occupancyAtHotelOrMotel := true, innkeeperRetainsAccessAndControl := true, offersSafeguardingFacilities := true, offersCentralTelephoneUnderTariff := true, offersMaidService := true, offersMailService := true, offersRoomService := true, offersOccupancyUnderSevenDays := true, offersFoodServiceFromEstablishmentOnOrAdjacent := true, foodEstablishmentOwnedOrOperatedByInnkeeper := true} == false)

end CaliforniaLaw.CIV.S1940
