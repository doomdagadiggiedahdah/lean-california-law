/-!
# Civil Code § 1695.1

Status: **passed**

## The law

Stats. 1980, Ch. 423, Sec. 4. In force from 1980-07-11.

**P01** The following definitions apply to this chapter:

**P02** (a) “Equity purchaser” means any person who acquires title to any residence in foreclosure, except a person who acquires such title as follows:

**P03** (1) For the purpose of using such property as a personal residence.

**P04** (2) By a deed in lieu of foreclosure of any voluntary lien or encumbrance of record.

**P05** (3) By a deed from a
trustee acting under the power of sale contained in a deed of trust or mortgage at a foreclosure sale conducted pursuant to Article 1 (commencing with Section 2920) of Chapter 2 of Title 14 of Part 4 of Division 3.

**P06** (4) At any sale of property authorized by statute.

**P07** (5) By order or judgment of any court.

**P08** (6) From a spouse, blood relative, or blood relative of a spouse.

**P09** (b) “Residence in foreclosure” and “residential real property in foreclosure” means residential real property consisting of one- to four-family dwelling units, one of which the owner occupies as his or her principal place of residence, and against which there is an outstanding notice of default, recorded pursuant to Article 1 (commencing with Section 2920) of Chapter 2 of Title 14 of Part
4 of Division 3.

**P10** (c) “Equity seller” means any seller of a residence in foreclosure.

**P11** (d) “Business day” means any calendar day except Sunday, or the following business holidays:

**P12** New Year’s Day, Washington’s Birthday, Memorial Day, Independence Day, Labor Day, Columbus Day, Veterans’ Day, Thanksgiving Day, and Christmas Day.

**P13** (e) “Contract” means any offer or any contract, agreement, or arrangement, or any term thereof, between an equity purchaser and equity seller incident to the sale of a residence in foreclosure.

**P14** (f) “Property owner” means the record title owner of the residential real property in foreclosure at the time the notice of default was recorded.
-/

/-!
## Choices made where the text is open

- "any calendar day except Sunday, or the following business holidays" is read as excluding both Sundays and the listed holidays; the "or" could be read differently.
- Whether a holiday that falls on a Sunday is observed on Monday (and so Monday is not a business day) is not stated; not modelled.
- Whether the residence must be "in foreclosure" at the moment of acquisition or only afterwards is not stated; the rule tests the facts as given.
- The exception "(3) by a deed from a trustee" relies on a foreclosure sale; whether the notice of default still counts as outstanding after that sale is left to a court.
- "Equity seller", "contract" and "property owner" definitions (P10, P13, P14) have no header function and are not modelled.
- A property recorded with 0 dwelling units: incoherent with the owner occupying "one of" the units; left out.
-/

/-!
## Points a checker marked as unclear or missing

- Equity seller (P10), contract (P13) and property owner (P14) have no functions. A question about them cannot be answered from this code, but no modelled answer is wrong.
-/

namespace CaliforniaLaw.CIV.S1695_1

/-- Day of the week. -/
inductive Weekday where
  | monday | tuesday | wednesday | thursday | friday | saturday | sunday
  deriving DecidableEq, Repr

/-- Listed business holidays (P12). -/
inductive Holiday where
  | newYearsDay | washingtonsBirthday | memorialDay | independenceDay | laborDay
  | columbusDay | veteransDay | thanksgivingDay | christmasDay
  deriving DecidableEq, Repr

/-- Facts for the definitions in CIV 1695.1. -/
structure Case where
  /-- The person acquired title to a residence in foreclosure (P02). -/
  acquiredTitle : Bool := false
  /-- Acquired to use the property as a personal residence (P03). -/
  forPersonalResidence : Bool := false
  /-- Acquired by deed in lieu of foreclosure of a voluntary lien or encumbrance of record (P04). -/
  byDeedInLieu : Bool := false
  /-- Acquired by trustee's deed at a foreclosure sale under Art. 1 (Sec. 2920 ff.) (P05). -/
  byTrusteeSaleDeed : Bool := false
  /-- Acquired at a sale of property authorized by statute (P06). -/
  atStatutorySale : Bool := false
  /-- Acquired by order or judgment of a court (P07). -/
  byCourtOrder : Bool := false
  /-- Acquired from a spouse, blood relative, or blood relative of a spouse (P08). -/
  fromSpouseOrRelative : Bool := false
  /-- Number of family dwelling units on the real property (P09); must be 1 to 4. -/
  dwellingUnits : Nat := 1
  /-- The property is residential real property (P09). -/
  isResidential : Bool := true
  /-- The owner occupies one of the units as principal residence (P09). -/
  ownerOccupiesAsPrincipalResidence : Bool := false
  /-- An outstanding notice of default, recorded under Art. 1 (Sec. 2920 ff.), exists against the property (P09). -/
  outstandingRecordedNoticeOfDefault : Bool := false
  /-- Day of the week of the day in question (P11). -/
  weekday : Weekday := Weekday.monday
  /-- The holiday the day in question is, if it is one of the listed holidays (P12). -/
  holiday : Option Holiday := none
  deriving DecidableEq, Repr

-- Helper: the P09 test, defined first because isEquityPurchaser uses it.
-- "residential real property consisting of one- to four-family dwelling units, one of which the owner
-- occupies as his or her principal place of residence, and against which there is an outstanding
-- notice of default, recorded pursuant to Article 1 ..."
def residenceInForeclosureCore (c : Case) : Bool :=
  c.isResidential && decide (1 ≤ c.dwellingUnits) && decide (c.dwellingUnits ≤ 4) &&
    c.ownerOccupiesAsPrincipalResidence && c.outstandingRecordedNoticeOfDefault

/-- True if the person is an "equity purchaser" (P02-P08): acquired title to a residence in foreclosure (as defined in P09) and none of the six exceptions applies. -/
-- "'Equity purchaser' means any person who acquires title to any residence in foreclosure, except a
-- person who acquires such title as follows: (1) personal residence use (2) deed in lieu (3) trustee's
-- deed at sale (4) sale authorized by statute (5) court order or judgment (6) from spouse or relative."
-- Any one exception removes the person. Residence-in-foreclosure status is tested on the facts given.
def isEquityPurchaser (c : Case) : Bool :=
  c.acquiredTitle && residenceInForeclosureCore c &&
    !(c.forPersonalResidence || c.byDeedInLieu || c.byTrusteeSaleDeed ||
      c.atStatutorySale || c.byCourtOrder || c.fromSpouseOrRelative)

/-- True if the property is a "residence in foreclosure" (P09). -/
def isResidenceInForeclosure (c : Case) : Bool :=
  residenceInForeclosureCore c

/-- True if the day is a "business day": any day except Sunday or a listed holiday (P11-P12). -/
-- "'Business day' means any calendar day except Sunday, or the following business holidays: ..."
-- Read as: excluded if Sunday, and excluded if a listed holiday.
def isBusinessDay (c : Case) : Bool :=
  decide (c.weekday ≠ Weekday.sunday) && c.holiday.isNone

#guard isResidenceInForeclosure { ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true } = true
#guard isResidenceInForeclosure { dwellingUnits := 4, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true } = true
#guard isResidenceInForeclosure { dwellingUnits := 5, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true } = false
#guard isResidenceInForeclosure { dwellingUnits := 0, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true } = false
#guard isResidenceInForeclosure { ownerOccupiesAsPrincipalResidence := true } = false
#guard isEquityPurchaser { acquiredTitle := true, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true } = true
#guard isEquityPurchaser { acquiredTitle := true, forPersonalResidence := true, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true } = false
#guard isEquityPurchaser { acquiredTitle := true, fromSpouseOrRelative := true, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true } = false
#guard isEquityPurchaser { acquiredTitle := false, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true } = false
#guard isEquityPurchaser { acquiredTitle := true, byCourtOrder := true, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true } = false
#guard isBusinessDay { weekday := Weekday.sunday } = false
#guard isBusinessDay { weekday := Weekday.saturday } = true
#guard isBusinessDay { weekday := Weekday.tuesday, holiday := some Holiday.christmasDay } = false
#guard isBusinessDay {} = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- residence in foreclosure, 1 unit (P09): all elements
#guard (isResidenceInForeclosure {dwellingUnits := 1, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true} == true)

-- 4 units (P09): one- to four-family
#guard (isResidenceInForeclosure {dwellingUnits := 4, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true} == true)

-- 5 units (P09): more than four
#guard (isResidenceInForeclosure {dwellingUnits := 5, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true} == false)

-- not owner occupied (P09): owner must occupy one unit
#guard (isResidenceInForeclosure {dwellingUnits := 2, ownerOccupiesAsPrincipalResidence := false, outstandingRecordedNoticeOfDefault := true} == false)

-- no notice of default (P09): needs outstanding recorded notice of default
#guard (isResidenceInForeclosure {dwellingUnits := 2, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := false} == false)

-- not residential (P09): must be residential real property
#guard (isResidenceInForeclosure {isResidential := false, dwellingUnits := 1, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true} == false)

-- equity purchaser (P02 P09): acquired title, no exception
#guard (isEquityPurchaser {acquiredTitle := true, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true} == true)

-- no title acquired (P02): must acquire title
#guard (isEquityPurchaser {acquiredTitle := false, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true} == false)

-- property not in foreclosure (P02 P09): not a residence in foreclosure
#guard (isEquityPurchaser {acquiredTitle := true, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := false} == false)

-- 5 unit property (P02 P09): not a residence in foreclosure
#guard (isEquityPurchaser {acquiredTitle := true, dwellingUnits := 5, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true} == false)

-- personal residence exception (P03): exception (1)
#guard (isEquityPurchaser {acquiredTitle := true, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true, forPersonalResidence := true} == false)

-- deed in lieu exception (P04): exception (2)
#guard (isEquityPurchaser {acquiredTitle := true, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true, byDeedInLieu := true} == false)

-- trustee sale exception (P05): exception (3)
#guard (isEquityPurchaser {acquiredTitle := true, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true, byTrusteeSaleDeed := true} == false)

-- statutory sale exception (P06): exception (4)
#guard (isEquityPurchaser {acquiredTitle := true, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true, atStatutorySale := true} == false)

-- court order exception (P07): exception (5)
#guard (isEquityPurchaser {acquiredTitle := true, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true, byCourtOrder := true} == false)

-- relative exception (P08): exception (6)
#guard (isEquityPurchaser {acquiredTitle := true, ownerOccupiesAsPrincipalResidence := true, outstandingRecordedNoticeOfDefault := true, fromSpouseOrRelative := true} == false)

-- Monday business day (P11): ordinary weekday
#guard (isBusinessDay {weekday := Weekday.monday} == true)

-- Saturday business day (P11): only Sunday excluded
#guard (isBusinessDay {weekday := Weekday.saturday} == true)

-- Sunday (P11): Sunday excluded
#guard (isBusinessDay {weekday := Weekday.sunday} == false)

-- Labor Day Monday (P11 P12): listed holiday
#guard (isBusinessDay {weekday := Weekday.monday, holiday := some Holiday.laborDay} == false)

-- Christmas on Saturday (P11 P12): listed holiday
#guard (isBusinessDay {weekday := Weekday.saturday, holiday := some Holiday.christmasDay} == false)

-- Columbus Day (P12): listed holiday
#guard (isBusinessDay {weekday := Weekday.monday, holiday := some Holiday.columbusDay} == false)

-- New Year on Sunday (P11 P12): Sunday and holiday
#guard (isBusinessDay {weekday := Weekday.sunday, holiday := some Holiday.newYearsDay} == false)

end CaliforniaLaw.CIV.S1695_1
