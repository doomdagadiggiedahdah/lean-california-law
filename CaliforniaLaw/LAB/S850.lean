/-!
# Labor Code § 850

Status: **passed**

## The law

Stats. 1955, Ch. 435. In force from between 1955-01-01 and 1957-01-01 (exact day not in files).

**P01** No person employed to sell at retail drugs and medicines or to compound physicians’ prescriptions shall perform any work in any store, dispensary, pharmacy, laboratory, or office for more than an average of nine hours per day, or for more than 108 hours in any two consecutive weeks or for more than 12 days in any two consecutive weeks, except that any registered pharmacist may be so employed and may perform such work for the full period of time permitted by this section.
-/

/-!
## Choices made where the text is open

- The pharmacist exception says pharmacists may work "the full period of time permitted by this section", which is circular. I read it as exempting registered pharmacists from all three limits. Is that right?
- "Average of nine hours per day": I take the average over the days actually worked, as the header says. Is that the intended basis?
- This section binds the employee, not the employer. Is the employee meant to be the one who commits the violation? I only report that a limit was exceeded.
- A registered pharmacist working over a limit (e.g. 13 days): the exception says a pharmacist "may perform such work for the full period of time permitted by this section", which can be read as removing pharmacists from the limits or as letting them work only up to the same limits.
-/

/-!
## Points a checker marked as unclear or missing

- The pharmacist clause literally grants the same 'full period of time permitted by this section'. The code treats registered pharmacists as fully exempt, which is a fair reading of the 'except'.
- averageMinutesPerDay is a whole number of minutes, so fractional averages cannot be represented. The period over which the average is taken is not specified.
-/

namespace CaliforniaLaw.LAB.S850

/-- One employee's work in a pharmacy-type setting over a two-consecutive-week period (P01). -/
structure Case where
  /-- The person is employed to sell drugs and medicines at retail or to compound physicians' prescriptions (P01). -/
  employedInDrugRetailOrCompounding : Bool := false
  /-- The person is a registered pharmacist (P01 exception). -/
  isRegisteredPharmacist : Bool := false
  /-- The work is performed in a store, dispensary, pharmacy, laboratory, or office (P01). -/
  workedInCoveredPlace : Bool := true
  /-- Average length of the work day, in minutes per day, over the days worked (P01 "average of nine hours per day"). -/
  averageMinutesPerDay : Nat := 0
  /-- Total minutes worked in the two consecutive weeks (P01 "108 hours in any two consecutive weeks"). -/
  totalMinutesInTwoWeeks : Nat := 0
  /-- Number of distinct days on which any work was performed in the two consecutive weeks (P01 "12 days"). -/
  daysWorkedInTwoWeeks : Nat := 0
  deriving DecidableEq, Repr

/-- True when the person performed work that exceeds a limit of P01 (average over 9 hours/day, over 108 hours
or over 12 days in two consecutive weeks) and is not excepted as a registered pharmacist.
Does NOT cover penalties, or what is the employer's liability (this section is about the person employed). -/
/- P01: "No person employed to sell at retail drugs and medicines or to compound physicians' prescriptions shall
   perform any work in any store, dispensary, pharmacy, laboratory, or office for more than an average of nine
   hours per day, or for more than 108 hours in any two consecutive weeks or for more than 12 days in any two
   consecutive weeks, except that any registered pharmacist may be so employed ...".
   9 hours = 540 minutes; 108 hours = 6480 minutes. The "except" removes registered pharmacists from all limits. -/
def workLimitExceeded (c : Case) : Bool :=
  c.employedInDrugRetailOrCompounding && !c.isRegisteredPharmacist && c.workedInCoveredPlace
    && (decide (540 < c.averageMinutesPerDay) || decide (6480 < c.totalMinutesInTwoWeeks)
        || decide (12 < c.daysWorkedInTwoWeeks))

#guard workLimitExceeded { employedInDrugRetailOrCompounding := true, averageMinutesPerDay := 540 } == false
#guard workLimitExceeded { employedInDrugRetailOrCompounding := true, averageMinutesPerDay := 541 } == true
#guard workLimitExceeded { employedInDrugRetailOrCompounding := true, totalMinutesInTwoWeeks := 6480 } == false
#guard workLimitExceeded { employedInDrugRetailOrCompounding := true, totalMinutesInTwoWeeks := 6481 } == true
#guard workLimitExceeded { employedInDrugRetailOrCompounding := true, daysWorkedInTwoWeeks := 12 } == false
#guard workLimitExceeded { employedInDrugRetailOrCompounding := true, daysWorkedInTwoWeeks := 13 } == true
#guard workLimitExceeded { employedInDrugRetailOrCompounding := true, isRegisteredPharmacist := true, daysWorkedInTwoWeeks := 13 } == false
#guard workLimitExceeded { daysWorkedInTwoWeeks := 13 } == false
#guard workLimitExceeded { employedInDrugRetailOrCompounding := true, workedInCoveredPlace := false, daysWorkedInTwoWeeks := 13 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- average exactly 9 hours (P01): 9h = 540 min; only more than 9 hours is barred
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := true, averageMinutesPerDay := 540} == false)

-- average 9 hours 1 minute (P01): over an average of nine hours per day
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := true, averageMinutesPerDay := 541} == true)

-- average 8 hours 59 minutes (P01): under limit
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := true, averageMinutesPerDay := 539} == false)

-- exactly 108 hours in two weeks (P01): 108 x 60 = 6480; not more than 108 hours
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := true, totalMinutesInTwoWeeks := 6480} == false)

-- 108 hours 1 minute (P01): more than 108 hours in two consecutive weeks
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := true, totalMinutesInTwoWeeks := 6481} == true)

-- 107 hours 59 minutes (P01): under limit
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := true, totalMinutesInTwoWeeks := 6479} == false)

-- exactly 12 days (P01): not more than 12 days
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := true, daysWorkedInTwoWeeks := 12} == false)

-- 13 days (P01): more than 12 days in two consecutive weeks
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := true, daysWorkedInTwoWeeks := 13} == true)

-- 11 days (P01): under limit
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := true, daysWorkedInTwoWeeks := 11} == false)

-- all at limits (P01): no limit exceeded
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := true, averageMinutesPerDay := 540, totalMinutesInTwoWeeks := 6480, daysWorkedInTwoWeeks := 12} == false)

-- not employed in drug retail or compounding (P01): section covers only persons employed to sell drugs at retail or compound prescriptions
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := false, averageMinutesPerDay := 600, totalMinutesInTwoWeeks := 7200, daysWorkedInTwoWeeks := 14} == false)

-- not in covered place (P01): limit is on work in a store, dispensary, pharmacy, laboratory, or office
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := true, workedInCoveredPlace := false, daysWorkedInTwoWeeks := 13} == false)

-- pharmacist within limits (P01): no limit exceeded
#guard (workLimitExceeded {employedInDrugRetailOrCompounding := true, isRegisteredPharmacist := true, averageMinutesPerDay := 480, totalMinutesInTwoWeeks := 4800, daysWorkedInTwoWeeks := 10} == false)

end CaliforniaLaw.LAB.S850
