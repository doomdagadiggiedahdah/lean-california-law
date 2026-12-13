/-!
# Vehicle Code § 22445.5

Status: **passed**

## The law

Stats. 2025, Ch. 684, Sec. 3 (AB 289, 2025-26 session). In force from 2026-01-01.

**P01** (a) No later than two years after the commencement of the state highway work zone speed safety program, and annually thereafter, the department shall prepare and submit a report to the Legislature evaluating the state highway work zone speed safety program and its impact on state highway work zone safety.

**P02** The report shall be made available on the department’s internet website and shall include all of the following information:

**P03** (1) Data on the number and proportion of vehicles speeding in state highway work zones where speed safety systems were deployed from 11 to 15 miles per hour over the legal speed limit, inclusive, from 16 to 25 miles per hour over the legal
speed limit, inclusive, from 26 miles per hour over the legal speed limit, and
for every violator traveling at a speed of 100 miles per hour or greater.

**P04** Data shall also be collected on the average speed of vehicles and 85th percentile speed of vehicles in state highway work zones where speed safety systems were deployed.

**P05** (2) The number of notices of violation issued under the program by month and year, the state highway work zones where violations occurred, and the number of vehicles with two or more violations in the same location over a monthly period and a yearly period.

**P06** (3) Data on the number of traffic collisions that occurred in state highway work zones where speed safety systems were used, relative to data in all state highway work zones.

**P07** The data on traffic collisions shall be categorized by collision type and injury severity, such as
property damage only, complaint of pain, other visible injury, or severe or fatal injury.

**P08** (4) The number of violations paid, the number of delinquent violations, and the number of violations for which an initial review is requested.

**P09** For the violations in which an initial review was requested, the report shall indicate the number of violations that went to initial review, administrative hearing, and de novo hearing, the number of notices that were dismissed at each level of review, and the number of notices that were not dismissed after each level of review.

**P10** (5) The costs associated with implementation and operation of the speed safety systems, and revenues collected.

**P11** (6) The number of notices of violations issued to
indigent individuals, the number of notices of violations issued to individuals of up to 250 percent above the poverty line, and the number of violations issued to vehicles registered in each California ZIP Code.

**P12** (b) The report required by this section shall be submitted in compliance with Section 9795 of the Government Code.
-/

/-!
## Choices made where the text is open

- "Annually thereafter" is read as each anniversary of the first deadline date; it could instead mean once per calendar year.
- If the program commenced on Feb 29, the "same month and day two years later" may not exist; the rule treats such a deadline as falling on Feb 29 compared by month and day (so due by Mar 1 in non-leap years). A person should confirm.
- Reports submitted early are not modelled; the count is of reports required by the deadline.
- Report contents, website availability and Government Code 9795 compliance are not modelled.
- A program commencing on February 29: the "same month and day two years later" does not exist, so the first deadline (Feb 28 or Mar 1) is not fixed by the words.
-/

/-!
## Points a checker marked as unclear or missing

- The code puts the first deadline for a Feb 29 commencement on Mar 1 in non-leap years (lexicographic comparison), not Feb 28. 'Two years after' does not settle this.
- The facts cannot show whether a submitted report meets P02-P12. These cover posting on the website, the required contents (speed bands 11-15 / 16-25 / 26+ mph and 100+ mph violators, average and 85th-percentile speeds, notices by month/year, repeat violators, collisions by type and severity, payment and review outcomes, costs and revenues, indigent / 250% poverty / ZIP counts) and Gov. Code 9795. The code only counts reports due, so a report missing an item cannot be found non-compliant.
-/

namespace CaliforniaLaw.VEH.S22445_5

/-- A calendar date. -/
structure Date where
  /-- Four-digit year. -/
  year : Nat := 2026
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts for the Department's report on the state highway work zone speed safety program (VEH 22445.5). -/
structure Case where
  /-- Date the state highway work zone speed safety program commenced (P01). None if it has not commenced. -/
  commencement : Option Date := none
  /-- The date as of which the question is asked (inclusive). -/
  asOf : Date := {}
  deriving DecidableEq, Repr

/-- Number of reports to the Legislature that must have been submitted on or before `asOf` (inclusive):
the first is due no later than two years after commencement (the same month and day two years later), then one more each year thereafter (P01).
0 if the program has not commenced or the first deadline is not yet reached. Does NOT cover report contents (P02-P11) or Gov. Code 9795 (P12). -/
-- "No later than two years after the commencement of the state highway work zone speed safety
-- program, and annually thereafter, the department shall prepare and submit a report to the Legislature"
-- Deadlines: same month/day in year+2, year+3, ... "Annually thereafter" is read as each anniversary
-- of the first deadline. A Feb 29 start is compared lexicographically (due by Mar 1 in non-leap years).
def reportsDue (c : Case) : Nat :=
  match c.commencement with
  | none => 0
  | some s =>
    let a := c.asOf
    if a.year < s.year + 2 then 0
    else
      (a.year - (s.year + 2)) +
        (if decide (a.month > s.month) || (a.month == s.month && decide (a.day ≥ s.day)) then 1 else 0)

#guard reportsDue {} = 0
#guard reportsDue { commencement := some { year := 2024, month := 3, day := 15 }, asOf := { year := 2026, month := 3, day := 15 } } = 1
#guard reportsDue { commencement := some { year := 2024, month := 3, day := 15 }, asOf := { year := 2026, month := 3, day := 14 } } = 0
#guard reportsDue { commencement := some { year := 2024, month := 3, day := 15 }, asOf := { year := 2025, month := 12, day := 31 } } = 0
#guard reportsDue { commencement := some { year := 2024, month := 3, day := 15 }, asOf := { year := 2027, month := 3, day := 14 } } = 1
#guard reportsDue { commencement := some { year := 2024, month := 3, day := 15 }, asOf := { year := 2027, month := 3, day := 15 } } = 2
#guard reportsDue { commencement := some { year := 2024, month := 3, day := 15 }, asOf := { year := 2026, month := 4, day := 1 } } = 1
#guard reportsDue { commencement := some { year := 2024, month := 3, day := 15 }, asOf := { year := 2026, month := 2, day := 28 } } = 0
#guard reportsDue { commencement := none, asOf := { year := 2030, month := 1, day := 1 } } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not commenced (P01): no program, no report due
#guard (reportsDue {commencement := (none : Option Date), asOf := ({year := 2030, month := 6, day := 1} : Date)} == 0)

-- before commencement (P01): first deadline far off
#guard (reportsDue {commencement := some ({year := 2026, month := 3, day := 15} : Date), asOf := ({year := 2026, month := 1, day := 1} : Date)} == 0)

-- one year after (P01): first report due two years after
#guard (reportsDue {commencement := some ({year := 2026, month := 3, day := 15} : Date), asOf := ({year := 2027, month := 3, day := 15} : Date)} == 0)

-- day before first deadline (P01): deadline 2028-03-15 not reached
#guard (reportsDue {commencement := some ({year := 2026, month := 3, day := 15} : Date), asOf := ({year := 2028, month := 3, day := 14} : Date)} == 0)

-- exactly first deadline (P01): no later than two years after; asOf inclusive
#guard (reportsDue {commencement := some ({year := 2026, month := 3, day := 15} : Date), asOf := ({year := 2028, month := 3, day := 15} : Date)} == 1)

-- day after first deadline (P01): only first report due
#guard (reportsDue {commencement := some ({year := 2026, month := 3, day := 15} : Date), asOf := ({year := 2028, month := 3, day := 16} : Date)} == 1)

-- earlier month later day (P01): February 28 is before March 15
#guard (reportsDue {commencement := some ({year := 2026, month := 3, day := 15} : Date), asOf := ({year := 2028, month := 2, day := 28} : Date)} == 0)

-- later month earlier day (P01): April 1 is after March 15
#guard (reportsDue {commencement := some ({year := 2026, month := 3, day := 15} : Date), asOf := ({year := 2028, month := 4, day := 1} : Date)} == 1)

-- day before second (P01): second (annual) report due 2029-03-15
#guard (reportsDue {commencement := some ({year := 2026, month := 3, day := 15} : Date), asOf := ({year := 2029, month := 3, day := 14} : Date)} == 1)

-- exactly second (P01): annually thereafter
#guard (reportsDue {commencement := some ({year := 2026, month := 3, day := 15} : Date), asOf := ({year := 2029, month := 3, day := 15} : Date)} == 2)

-- day after second (P01): 2028 and 2029 reports
#guard (reportsDue {commencement := some ({year := 2026, month := 3, day := 15} : Date), asOf := ({year := 2029, month := 3, day := 16} : Date)} == 2)

-- end of 2030 (P01): 2028, 2029, 2030
#guard (reportsDue {commencement := some ({year := 2026, month := 3, day := 15} : Date), asOf := ({year := 2030, month := 12, day := 31} : Date)} == 3)

-- fourth deadline (P01): 2028, 2029, 2030, 2031
#guard (reportsDue {commencement := some ({year := 2026, month := 3, day := 15} : Date), asOf := ({year := 2031, month := 3, day := 15} : Date)} == 4)

-- Dec 31 start, day before (P01): deadline 2028-12-31
#guard (reportsDue {commencement := some ({year := 2026, month := 12, day := 31} : Date), asOf := ({year := 2028, month := 12, day := 30} : Date)} == 0)

-- Dec 31 start, at deadline (P01): deadline reached
#guard (reportsDue {commencement := some ({year := 2026, month := 12, day := 31} : Date), asOf := ({year := 2028, month := 12, day := 31} : Date)} == 1)

-- Dec 31 start, new year (P01): next due 2029-12-31
#guard (reportsDue {commencement := some ({year := 2026, month := 12, day := 31} : Date), asOf := ({year := 2029, month := 1, day := 1} : Date)} == 1)

end CaliforniaLaw.VEH.S22445_5
