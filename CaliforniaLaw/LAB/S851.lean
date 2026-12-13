/-!
# Labor Code § 851

Status: **passed**

## The law

Stats. 1955, Ch. 436. In force from between 1955-01-01 and 1957-01-01 (exact day not in files).

**P01** No person employing another person to sell at retail drugs and medicines or to compound physicians’ prescriptions shall require or permit such employee to perform any work in any store, dispensary, pharmacy, laboratory, or office for more than an average of nine hours per day, or for more than 108 hours in any two consecutive weeks or for more than 12 days in any two consecutive weeks, except that any registered pharmacist may be so employed and may perform such work for the full period of time permitted by this section.
-/

/-!
## Choices made where the text is open

- The pharmacist exception says pharmacists may work "the full period of time permitted by this section", which is circular. I read it as exempting registered pharmacists from all three limits. Is that right?
- "Average of nine hours per day": I take the average over the days actually worked, as the header says. Is that the intended basis?
- "Require or permit": I treat either one as enough to make the employer liable.
- Does the exception apply to the "12 days" limit and the "108 hours" limit as well as the daily average? I assumed yes.
-/

/-!
## Points a checker marked as unclear or missing

- The pharmacist clause says a pharmacist may work 'for the full period of time permitted by this section'. Read literally, that is the same limits. The code reads it as a full exemption from all three limits. That is a fair reading of an 'except' clause.
- averageMinutesPerDay is a whole number of minutes, so an average such as 540.5 minutes cannot be represented. The text also does not say over what period the 9-hour average is taken.
-/

namespace CaliforniaLaw.LAB.S851

/-- One employee of an employer in a pharmacy-type setting over a two-consecutive-week period (P01). -/
structure Case where
  /-- The employee is employed to sell drugs and medicines at retail or to compound physicians' prescriptions (P01). -/
  employedInDrugRetailOrCompounding : Bool := false
  /-- The employee is a registered pharmacist (P01 exception). -/
  isRegisteredPharmacist : Bool := false
  /-- The work is in a store, dispensary, pharmacy, laboratory, or office (P01). -/
  workedInCoveredPlace : Bool := true
  /-- The employer required the work (P01 "require"). -/
  employerRequired : Bool := false
  /-- The employer permitted the work (P01 "permit"). -/
  employerPermitted : Bool := false
  /-- Average length of the work day, in minutes per day, over the days worked (P01 "average of nine hours per day"). -/
  averageMinutesPerDay : Nat := 0
  /-- Total minutes worked in the two consecutive weeks (P01 "108 hours"). -/
  totalMinutesInTwoWeeks : Nat := 0
  /-- Number of distinct days worked in the two consecutive weeks (P01 "12 days"). -/
  daysWorkedInTwoWeeks : Nat := 0
  deriving DecidableEq, Repr

/-- True when the employer required or permitted work exceeding a P01 limit (average over 9 hours/day, over 108
hours or over 12 days in two consecutive weeks) by a covered, non-pharmacist employee.
Does NOT cover penalties or remedies. -/
/- P01: "No person employing another person to sell at retail drugs and medicines or to compound physicians'
   prescriptions shall require or permit such employee to perform any work in any store, dispensary, pharmacy,
   laboratory, or office for more than an average of nine hours per day, or for more than 108 hours in any two
   consecutive weeks or for more than 12 days in any two consecutive weeks, except that any registered
   pharmacist may be so employed ...".
   9 hours = 540 minutes; 108 hours = 6480 minutes. The "except" is read as removing registered pharmacists
   from all three limits. -/
def employerViolates (c : Case) : Bool :=
  c.employedInDrugRetailOrCompounding && !c.isRegisteredPharmacist && c.workedInCoveredPlace
    && (c.employerRequired || c.employerPermitted)
    && (decide (540 < c.averageMinutesPerDay) || decide (6480 < c.totalMinutesInTwoWeeks)
        || decide (12 < c.daysWorkedInTwoWeeks))

#guard employerViolates { employedInDrugRetailOrCompounding := true, employerRequired := true, averageMinutesPerDay := 540 } == false
#guard employerViolates { employedInDrugRetailOrCompounding := true, employerRequired := true, averageMinutesPerDay := 541 } == true
#guard employerViolates { employedInDrugRetailOrCompounding := true, employerPermitted := true, totalMinutesInTwoWeeks := 6480 } == false
#guard employerViolates { employedInDrugRetailOrCompounding := true, employerPermitted := true, totalMinutesInTwoWeeks := 6481 } == true
#guard employerViolates { employedInDrugRetailOrCompounding := true, employerRequired := true, daysWorkedInTwoWeeks := 12 } == false
#guard employerViolates { employedInDrugRetailOrCompounding := true, employerRequired := true, daysWorkedInTwoWeeks := 13 } == true
#guard employerViolates { employedInDrugRetailOrCompounding := true, isRegisteredPharmacist := true, employerRequired := true, daysWorkedInTwoWeeks := 13 } == false
#guard employerViolates { employedInDrugRetailOrCompounding := true, daysWorkedInTwoWeeks := 13 } == false
#guard employerViolates { employerRequired := true, daysWorkedInTwoWeeks := 13 } == false
#guard employerViolates { employedInDrugRetailOrCompounding := true, employerRequired := true, workedInCoveredPlace := false, daysWorkedInTwoWeeks := 13 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- average exactly 9 hours (P01): not more than nine hours
#guard (employerViolates {employedInDrugRetailOrCompounding := true, employerRequired := true, averageMinutesPerDay := 540} == false)

-- average 9h1m (P01): more than nine hours
#guard (employerViolates {employedInDrugRetailOrCompounding := true, employerRequired := true, averageMinutesPerDay := 541} == true)

-- average 8h59m (P01): under limit
#guard (employerViolates {employedInDrugRetailOrCompounding := true, employerRequired := true, averageMinutesPerDay := 539} == false)

-- exactly 108 hours (P01): 108 x 60 = 6480, not more
#guard (employerViolates {employedInDrugRetailOrCompounding := true, employerRequired := true, totalMinutesInTwoWeeks := 6480} == false)

-- 108 hours 1 minute (P01): more than 108 hours
#guard (employerViolates {employedInDrugRetailOrCompounding := true, employerRequired := true, totalMinutesInTwoWeeks := 6481} == true)

-- 107h59m (P01): under limit
#guard (employerViolates {employedInDrugRetailOrCompounding := true, employerRequired := true, totalMinutesInTwoWeeks := 6479} == false)

-- exactly 12 days (P01): not more than 12
#guard (employerViolates {employedInDrugRetailOrCompounding := true, employerRequired := true, daysWorkedInTwoWeeks := 12} == false)

-- 13 days (P01): more than 12 days
#guard (employerViolates {employedInDrugRetailOrCompounding := true, employerRequired := true, daysWorkedInTwoWeeks := 13} == true)

-- 11 days (P01): under limit
#guard (employerViolates {employedInDrugRetailOrCompounding := true, employerRequired := true, daysWorkedInTwoWeeks := 11} == false)

-- all at limits (P01): none exceeded
#guard (employerViolates {employedInDrugRetailOrCompounding := true, employerRequired := true, averageMinutesPerDay := 540, totalMinutesInTwoWeeks := 6480, daysWorkedInTwoWeeks := 12} == false)

-- registered pharmacist over (P01): pharmacist exception
#guard (employerViolates {employedInDrugRetailOrCompounding := true, isRegisteredPharmacist := true, employerRequired := true, averageMinutesPerDay := 600, totalMinutesInTwoWeeks := 7200, daysWorkedInTwoWeeks := 14} == false)

-- permitted only (P01): require or permit
#guard (employerViolates {employedInDrugRetailOrCompounding := true, employerPermitted := true, daysWorkedInTwoWeeks := 13} == true)

-- neither required nor permitted (P01): employer must require or permit
#guard (employerViolates {employedInDrugRetailOrCompounding := true, daysWorkedInTwoWeeks := 13} == false)

-- not a covered employee (P01): only employees selling drugs or compounding
#guard (employerViolates {employedInDrugRetailOrCompounding := false, employerRequired := true, daysWorkedInTwoWeeks := 13} == false)

-- not a covered place (P01): store, dispensary, pharmacy, laboratory, or office only
#guard (employerViolates {employedInDrugRetailOrCompounding := true, workedInCoveredPlace := false, employerRequired := true, daysWorkedInTwoWeeks := 13} == false)

-- two limits exceeded (P01): over two limits
#guard (employerViolates {employedInDrugRetailOrCompounding := true, employerRequired := true, averageMinutesPerDay := 541, totalMinutesInTwoWeeks := 6481} == true)

end CaliforniaLaw.LAB.S851
