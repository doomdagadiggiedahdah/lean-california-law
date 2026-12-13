/-!
# Vehicle Code § 22440

Status: **passed**

## The law

Stats. 2024, Ch. 631, Sec. 3 (SB 1297, 2023-24 session). In force from 2025-01-01.

**P01** The designated jurisdiction that used a speed safety system shall, on or before March 1 of the fifth year in which the system has been implemented, submit to its governing body and the transportation committees of the Legislature, consistent with Section 9795 of the Government Code, an evaluation of the speed safety system in their respective jurisdictions to determine the system’s impact on street safety and the system’s economic impact on the communities where the system is utilized.

**P02** The report shall be made available on the internet website of the jurisdiction and shall include all of the following information:

**P03** (a) Data, at least three months before and at least six months after
implementation of each system, on the number and proportion of vehicles speeding from 11 to 15 miles per hour over the legal speed limit, inclusive, from 16 to 25 miles per hour over the legal speed limit, inclusive, 26 miles per hour over the legal speed limit, and for every violator traveling at a speed of 100 miles per hour or greater.

**P04** Data shall also be collected on the average speed of vehicles and 85th percentile speed of vehicles.

**P05** To the extent feasible, the data should be collected at the same time of day, day of week, and location.

**P06** (b) The number of notices of violation issued under the program by month and year, the corridors or locations where violations occurred, and the number of vehicles with two or more violations in a monthly period and a yearly period.

**P07** (c) Data,
before and after implementation of the system, on the number of traffic collisions that occurred where speed safety systems are used, relative to citywide data, and the transportation mode of the parties involved.

**P08** The data on traffic collisions shall be categorized by collision type and injury severity, such as property damage only, complaint of pain, other visible injury, or severe or fatal injury.

**P09** (d) The number of violations paid, the number of delinquent violations, and the number of violations for which an initial review is requested.

**P10** For the violations in which an initial review was requested, the report shall indicate the number of violations that went to initial review, administrative hearing, and de novo hearing, the number of notices that were dismissed at each level of review, and the number of notices that were not dismissed after
each level of review.

**P11** (e) The costs associated with implementation and operation of the speed safety system and revenues collected by the jurisdiction.

**P12** (f) A racial and economic equity impact analysis, developed in collaboration with local racial justice and economic equity stakeholder groups.

**P13** The analysis shall include the number of notices of violations issued to indigent individuals, the number of notices of violations issued to individuals of up to 250 percent above the poverty line, and the number of violations issued to each ZIP Code.
-/

/-!
## Choices made where the text is open

- The list of facts has a field includesEquityAnalysis (P12) but no signature uses it. A required-content check may be missing from the header; I did not add one.
- Most of the required report contents (P04, P06-P11, P13) have no header facts and are not modelled.
- P01 "fifth year in which the system has been implemented": read as implementation year plus 4 (header fixes the first year as the implementation year).
- P03 "26 miles per hour over the legal speed limit": reads as exactly 26, though "26 and over" may be meant.
- P03 "each system": whether the minimum data periods apply per system or per report is not clear.
- P05 "should" and "to the extent feasible": treated as non-binding.
- P01 "designated jurisdiction" and "consistent with Section 9795 of the Government Code": not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The code counts the implementation year as year 1, so the report is due by March 1 of implementationYear + 4. An alternative reading is the fifth year after implementation (+5). The code's reading fits 'the fifth year in which the system has been implemented'.
- The model does not cover most required report contents: the P03 speed bands, P04 average and 85th-percentile speeds, P06 notices, P07–P08 collisions, P09–P10 review outcomes, P11 costs and revenues, and the P12 stakeholder collaboration and P13 equity counts. It also does not cover submission to the governing body and the legislative committees. includesEquityAnalysis exists as a field but no function uses it. A report missing these items cannot be judged noncompliant.
- P03 requires data for 'each system', but the model has a single before/after month count.
-/

namespace CaliforniaLaw.VEH.S22440

/-- Facts about one speed safety system and the report on it. -/
structure Case where
  /-- Calendar year in which the system was first implemented; that year counts as the first year in which it has been implemented (P01). -/
  implementationYear : Nat := 0
  /-- Months of data collected before implementation (P03). -/
  monthsDataBefore : Nat := 0
  /-- Months of data collected after implementation (P03). -/
  monthsDataAfter : Nat := 0
  /-- The report is published on the jurisdiction's internet website (P02). -/
  postedOnWebsite : Bool := false
  /-- The report includes an equity impact analysis (P12). -/
  includesEquityAnalysis : Bool := false
  deriving DecidableEq, Repr

/-- The calendar year in which the evaluation is due, by March 1 of that year: the fifth year in which the system has been implemented, counting the implementation year as the first (P01). Does NOT cover report contents. -/
-- "on or before March 1 of the fifth year in which the system has been implemented"
-- Implementation year is year 1, so the fifth year is implementationYear + 4.
def reportDueYear (c : Case) : Nat :=
  c.implementationYear + 4

/-- Whether the before/after data periods meet the minimum: at least 3 months before and at least 6 months after implementation (P03). Does NOT cover other content requirements. -/
-- "Data, at least three months before and at least six months after implementation of each system"
def dataPeriodsSufficient (c : Case) : Bool :=
  decide (c.monthsDataBefore ≥ 3) && decide (c.monthsDataAfter ≥ 6)

/-- Whether the report is made available on the jurisdiction's website (P02). -/
-- "The report shall be made available on the internet website of the jurisdiction"
def postedAsRequired (c : Case) : Bool :=
  c.postedOnWebsite

#guard reportDueYear { implementationYear := 2025 } = 2029
#guard reportDueYear { implementationYear := 2000 } = 2004
#guard dataPeriodsSufficient { monthsDataBefore := 3, monthsDataAfter := 6 } = true
#guard dataPeriodsSufficient { monthsDataBefore := 2, monthsDataAfter := 6 } = false
#guard dataPeriodsSufficient { monthsDataBefore := 3, monthsDataAfter := 5 } = false
#guard dataPeriodsSufficient { monthsDataBefore := 4, monthsDataAfter := 7 } = true
#guard dataPeriodsSufficient {} = false
#guard postedAsRequired { postedOnWebsite := true } = true
#guard postedAsRequired { postedOnWebsite := false } = false
#guard postedAsRequired {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- implemented 2025 (P01): 2025,26,27,28,29: fifth year is 2029
#guard (reportDueYear {implementationYear := 2025} == 2029)

-- implemented 2020 (P01): fifth year counting 2020 as first
#guard (reportDueYear {implementationYear := 2020} == 2024)

-- implemented 2026 other fields irrelevant (P01): fifth year
#guard (reportDueYear {implementationYear := 2026, monthsDataBefore := 12, postedOnWebsite := true} == 2030)

-- exactly 3 and 6 (P03): at least
#guard (dataPeriodsSufficient {monthsDataBefore := 3, monthsDataAfter := 6} == true)

-- 2 before (P03): under 3
#guard (dataPeriodsSufficient {monthsDataBefore := 2, monthsDataAfter := 6} == false)

-- 4 before (P03): over 3
#guard (dataPeriodsSufficient {monthsDataBefore := 4, monthsDataAfter := 6} == true)

-- 5 after (P03): under 6
#guard (dataPeriodsSufficient {monthsDataBefore := 3, monthsDataAfter := 5} == false)

-- 7 after (P03): over 6
#guard (dataPeriodsSufficient {monthsDataBefore := 3, monthsDataAfter := 7} == true)

-- both short (P03): both under
#guard (dataPeriodsSufficient {monthsDataBefore := 2, monthsDataAfter := 5} == false)

-- swapped 6 before 3 after (P03): after must be at least 6
#guard (dataPeriodsSufficient {monthsDataBefore := 6, monthsDataAfter := 3} == false)

-- none (P03): zero months
#guard (dataPeriodsSufficient {} == false)

-- long periods (P03): well over
#guard (dataPeriodsSufficient {monthsDataBefore := 12, monthsDataAfter := 24} == true)

-- posted (P02): made available on website
#guard (postedAsRequired {postedOnWebsite := true} == true)

-- not posted (P02): not on website
#guard (postedAsRequired {postedOnWebsite := false, includesEquityAnalysis := true} == false)

-- posted without equity analysis (P02): posting only concerns the website
#guard (postedAsRequired {postedOnWebsite := true, includesEquityAnalysis := false} == true)

end CaliforniaLaw.VEH.S22440
