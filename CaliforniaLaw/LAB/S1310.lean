/-!
# Labor Code § 1310

Status: **passed**

## The law

Stats. 2018, Ch. 261, Sec. 1 (AB 2388, 2017-18 session). In force from 2019-01-01.

**P01** This chapter and Chapter 3 (commencing with Section 1390) do not prohibit or prevent any of the following:

**P02** (a) The appearance of any minor in any church, public or religious school, or community entertainment.

**P03** (b) The appearance of any minor in any school entertainment or in any entertainment for charity or for children, for which an admission fee is not charged.

**P04** (c) The appearance of any minor in any radio or television broadcasting or digital exhibition, if the minor does not receive compensation directly or indirectly therefor, the engagement of
the minor is limited to a single appearance lasting not more than one hour, and an admission fee is not charged for the radio
or television broadcasting or digital exhibition.

**P05** (d) The appearance of any minor at any one event during a calendar year, occurring on a day on which school attendance is not required or on the day preceding such a day, lasting four hours or less, if a parent or guardian of the minor is present, for which the minor does not directly or indirectly receive any compensation.
-/

/-!
## Choices made where the text is open

- P03: does "for which an admission fee is not charged" attach to school entertainment too, or only to entertainment for charity or for children? I applied it to both.
- P04: "digital exhibition" and the no-admission-fee condition: I applied the fee condition to broadcasting and digital exhibition alike. The header has one fee flag.
- P05: "at any one event during a calendar year" could mean the exception covers only one event per year, or each event on its own. I read it as only one event per year (header counts events including this one; more than 1 fails).
- P05: "lasting four hours or less" taken as 240 minutes or fewer; P04 "not more than one hour" as 60 minutes or fewer.
- P05 does not say whether the school-attendance day is judged for this minor's school; I used the single header flag.
- A false result only means none of the exceptions applies; the appearance may still be allowed or banned under other provisions.
-/

/-!
## Points a checker marked as unclear or missing

- In P03, the code applies 'for which an admission fee is not charged' to school entertainment as well as to charity and children's entertainment. That is a fair reading.
- In P05, the code reads 'any one event during a calendar year' as at most one such event per year (eventsThisCalendarYear <= 1).
-/

namespace CaliforniaLaw.LAB.S1310

/-- Facts about one appearance of a minor (P01-P05). -/
structure Case where
  /-- Appearance is in a church, public or religious school, or community entertainment (P02). -/
  churchSchoolOrCommunity : Bool := false
  /-- Appearance is in a school entertainment or an entertainment for charity or for children (P03). -/
  schoolCharityOrChildrenEntertainment : Bool := false
  /-- An admission fee is charged (P03, P04). -/
  admissionFeeCharged : Bool := false
  /-- Appearance is in radio or television broadcasting or digital exhibition (P04). -/
  broadcastOrDigital : Bool := false
  /-- Minor receives compensation, directly or indirectly (P04, P05). -/
  compensated : Bool := false
  /-- The engagement is limited to a single appearance (P04). -/
  singleAppearance : Bool := false
  /-- Length of the appearance in minutes (P04: one hour; P05: four hours). -/
  durationMinutes : Nat := 0
  /-- Number of events in the calendar year at which the minor appears under P05, counting this one (P05). -/
  eventsThisCalendarYear : Nat := 1
  /-- Event is on a day on which school attendance is not required, or on the day before such a day (P05). -/
  nonSchoolDayOrDayBefore : Bool := false
  /-- A parent or guardian of the minor is present (P05). -/
  parentPresent : Bool := false
  deriving DecidableEq, Repr

/-- True if the appearance falls within one of exceptions (a)-(d) (P02-P05), so this chapter and Chapter 3 do not prohibit it. False means these exceptions do not apply, not that it is prohibited. -/
/- P01: "This chapter and Chapter 3 ... do not prohibit or prevent any of the following:" - any one of (a)-(d) suffices.
   (a) P02: "The appearance of any minor in any church, public or religious school, or community entertainment."
   (b) P03: "any school entertainment or in any entertainment for charity or for children, for which an admission
       fee is not charged." Plainest reading: the no-fee condition applies to both kinds of entertainment.
   (c) P04: broadcasting or digital exhibition, "if the minor does not receive compensation directly or
       indirectly therefor, the engagement of the minor is limited to a single appearance lasting not more than
       one hour, and an admission fee is not charged" - all three conditions (60 minutes or less).
   (d) P05: "at any one event during a calendar year, occurring on a day on which school attendance is not
       required or on the day preceding such a day, lasting four hours or less, if a parent or guardian of the
       minor is present, for which the minor does not directly or indirectly receive any compensation."
       "Any one event" is read as at most one such event in the year (240 minutes or less). -/
def appearanceAllowed (c : Case) : Bool :=
  c.churchSchoolOrCommunity
  || (c.schoolCharityOrChildrenEntertainment && !c.admissionFeeCharged)
  || (c.broadcastOrDigital && !c.compensated && c.singleAppearance
      && decide (c.durationMinutes ≤ 60) && !c.admissionFeeCharged)
  || (c.nonSchoolDayOrDayBefore && decide (c.eventsThisCalendarYear ≤ 1)
      && decide (c.durationMinutes ≤ 240) && c.parentPresent && !c.compensated)

#guard appearanceAllowed {} = false
#guard appearanceAllowed { churchSchoolOrCommunity := true } = true
#guard appearanceAllowed { schoolCharityOrChildrenEntertainment := true } = true
#guard appearanceAllowed { schoolCharityOrChildrenEntertainment := true, admissionFeeCharged := true } = false
#guard appearanceAllowed { broadcastOrDigital := true, singleAppearance := true, durationMinutes := 60 } = true
#guard appearanceAllowed { broadcastOrDigital := true, singleAppearance := true, durationMinutes := 61 } = false
#guard appearanceAllowed { broadcastOrDigital := true, singleAppearance := true, durationMinutes := 59 } = true
#guard appearanceAllowed { broadcastOrDigital := true, singleAppearance := true, durationMinutes := 30, compensated := true } = false
#guard appearanceAllowed { broadcastOrDigital := true, singleAppearance := true, durationMinutes := 30, admissionFeeCharged := true } = false
#guard appearanceAllowed { broadcastOrDigital := true, singleAppearance := false, durationMinutes := 30 } = false
#guard appearanceAllowed { nonSchoolDayOrDayBefore := true, parentPresent := true, durationMinutes := 240 } = true
#guard appearanceAllowed { nonSchoolDayOrDayBefore := true, parentPresent := true, durationMinutes := 241 } = false
#guard appearanceAllowed { nonSchoolDayOrDayBefore := true, parentPresent := true, durationMinutes := 239 } = true
#guard appearanceAllowed { nonSchoolDayOrDayBefore := true, parentPresent := true, durationMinutes := 60, eventsThisCalendarYear := 2 } = false
#guard appearanceAllowed { nonSchoolDayOrDayBefore := true, parentPresent := false, durationMinutes := 60 } = false
#guard appearanceAllowed { nonSchoolDayOrDayBefore := true, parentPresent := true, durationMinutes := 60, compensated := true } = false
#guard appearanceAllowed { nonSchoolDayOrDayBefore := false, parentPresent := true, durationMinutes := 60 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing applies (P01): no exception met
#guard (appearanceAllowed {} == false)

-- church with fee and pay (P02): (a) has no fee, pay or time conditions
#guard (appearanceAllowed {churchSchoolOrCommunity := true, admissionFeeCharged := true, compensated := true, durationMinutes := 600} == true)

-- charity no fee (P03): (b) no admission fee
#guard (appearanceAllowed {schoolCharityOrChildrenEntertainment := true, admissionFeeCharged := false} == true)

-- charity with fee (P03): (b) requires no admission fee
#guard (appearanceAllowed {schoolCharityOrChildrenEntertainment := true, admissionFeeCharged := true} == false)

-- broadcast exactly 60 (P04): not more than one hour
#guard (appearanceAllowed {broadcastOrDigital := true, compensated := false, singleAppearance := true, durationMinutes := 60, admissionFeeCharged := false} == true)

-- broadcast 59 (P04): under one hour
#guard (appearanceAllowed {broadcastOrDigital := true, compensated := false, singleAppearance := true, durationMinutes := 59, admissionFeeCharged := false} == true)

-- broadcast 61 (P04): over one hour
#guard (appearanceAllowed {broadcastOrDigital := true, compensated := false, singleAppearance := true, durationMinutes := 61, admissionFeeCharged := false} == false)

-- broadcast compensated (P04): minor must not receive compensation
#guard (appearanceAllowed {broadcastOrDigital := true, compensated := true, singleAppearance := true, durationMinutes := 30, admissionFeeCharged := false} == false)

-- broadcast not single (P04): must be single appearance
#guard (appearanceAllowed {broadcastOrDigital := true, compensated := false, singleAppearance := false, durationMinutes := 30, admissionFeeCharged := false} == false)

-- broadcast with fee (P04): no admission fee allowed
#guard (appearanceAllowed {broadcastOrDigital := true, compensated := false, singleAppearance := true, durationMinutes := 30, admissionFeeCharged := true} == false)

-- event exactly 4 hours (P05): four hours or less
#guard (appearanceAllowed {durationMinutes := 240, eventsThisCalendarYear := 1, nonSchoolDayOrDayBefore := true, parentPresent := true, compensated := false} == true)

-- event 239 minutes (P05): under four hours
#guard (appearanceAllowed {durationMinutes := 239, eventsThisCalendarYear := 1, nonSchoolDayOrDayBefore := true, parentPresent := true, compensated := false} == true)

-- event 241 minutes (P05): over four hours
#guard (appearanceAllowed {durationMinutes := 241, eventsThisCalendarYear := 1, nonSchoolDayOrDayBefore := true, parentPresent := true, compensated := false} == false)

-- second event in year (P05): any one event during a calendar year
#guard (appearanceAllowed {durationMinutes := 120, eventsThisCalendarYear := 2, nonSchoolDayOrDayBefore := true, parentPresent := true, compensated := false} == false)

-- event no parent (P05): parent or guardian must be present
#guard (appearanceAllowed {durationMinutes := 120, eventsThisCalendarYear := 1, nonSchoolDayOrDayBefore := true, parentPresent := false, compensated := false} == false)

-- event compensated (P05): no compensation
#guard (appearanceAllowed {durationMinutes := 120, eventsThisCalendarYear := 1, nonSchoolDayOrDayBefore := true, parentPresent := true, compensated := true} == false)

-- event on school day (P05): must be non-school day or day before
#guard (appearanceAllowed {durationMinutes := 120, eventsThisCalendarYear := 1, nonSchoolDayOrDayBefore := false, parentPresent := true, compensated := false} == false)

-- broadcast 90 min saved by (d) (P04 P05): fails (c) on length but meets (d)
#guard (appearanceAllowed {broadcastOrDigital := true, singleAppearance := true, durationMinutes := 90, eventsThisCalendarYear := 1, nonSchoolDayOrDayBefore := true, parentPresent := true, compensated := false} == true)

-- charity with fee saved by (d) (P03 P05): fails (b) on fee but meets (d), which has no fee condition
#guard (appearanceAllowed {schoolCharityOrChildrenEntertainment := true, admissionFeeCharged := true, durationMinutes := 180, eventsThisCalendarYear := 1, nonSchoolDayOrDayBefore := true, parentPresent := true, compensated := false} == true)

-- broadcast 90 min school day (P04 P05): fails (c) on length and (d) on day
#guard (appearanceAllowed {broadcastOrDigital := true, singleAppearance := true, durationMinutes := 90, eventsThisCalendarYear := 1, nonSchoolDayOrDayBefore := false, parentPresent := true, compensated := false} == false)

end CaliforniaLaw.LAB.S1310
