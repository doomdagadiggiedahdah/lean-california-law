/-!
# Civil Code § 3334

Status: **passed**

## The law

Stats. 1992, Ch. 469, Sec. 1 (AB 2663, 1991-92 session). In force from 1993-01-01.

**P01** (a) The detriment caused by the wrongful occupation of real property, in cases not embraced in Section 3335 of this code, the Eminent Domain Law (Title 7 (commencing with Section 1230.010) of Part 3 of the Code of Civil Procedure), or Section 1174 of the Code of Civil Procedure, is deemed to include the value of the use of the property for the time of that wrongful occupation, not exceeding five years next preceding the commencement of the action or proceeding to enforce the right to damages, the reasonable cost of repair or restoration
of the property to its original condition, and the costs, if any, of recovering the possession.

**P02** (b) (1) Except as provided in paragraph (2), for purposes of subdivision (a), the value of the use of the property shall be the greater of the reasonable rental value of that property or the benefits obtained by the person wrongfully occupying the property by reason of that wrongful occupation.

**P03** (2) If a wrongful occupation of real property subject to this section is the result of a mistake of fact of the wrongful occupier, the value of the use of the property, for purposes of subdivision (a), shall be the reasonable rental value of the property.
-/

/-!
## Choices made where the text is open

- "Not exceeding five years next preceding the commencement of the action": I counted days from exactly five years before the commencement date through the commencement date, both ends inclusive. A court might count differently.
- If the commencement date is Feb 29, the window start is taken as Feb 28 five years earlier.
- Occupation after the commencement date is not counted ("preceding").
- Whether the five-year cap applies only to the value of use (as I read it) or also to repair and recovery costs: I applied it to the value of use only.
- "Greater of rental value or benefits" is applied per day, not over the total period; with constant daily rates this gives the same answer.
- The mistake-of-fact exception (P03) says "Except as provided in paragraph (2)"; I read a mistake as fully replacing the greater-of rule.
- The exact boundary of "five years next preceding the commencement": whether the day exactly five years before commencement counts, and how a February 29 anniversary is handled. Partial-overlap cases at the boundary are left out.
- Whether occupation days on or after the commencement date count toward the value of use.
- How the value of use is figured when an occupation partly overlaps the five-year window and the daily rental/benefit figures change over time (the header uses a single per-day rate).
-/

/-!
## Points a checker marked as unclear or missing

- Occupation after the action commenced is excluded. 'Next preceding the commencement' supports that, but the words could also be read as a cap on length only.
- 'Greater of' is applied per day, i.e. max(rent/day, benefits/day) * days. That equals the greater of the totals only if per-day values are constant, which the facts assume.
- Occupation days after the action was commenced are not counted, because the code uses only the window 'five years next preceding the commencement'. The words can also be read as a length cap only, which would count continuing occupation. The code's reading is fair.
- The five-year window is computed as the day after (commencement date minus 5 years) through the commencement date, inclusive. That is a fair day-count.
- Rental value and benefits are per-day constants, so varying values or lump-sum benefits cannot be expressed.
- 'Deemed to include' is not exhaustive. Other detriment is not represented, and the result is just the sum of the listed items.
-/

namespace CaliforniaLaw.CIV.S3334

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a wrongful occupation of real property (CIV 3334). -/
structure Case where
  /-- The case is one embraced in Section 3335, the Eminent Domain Law, or CCP Section 1174, so this section does not apply. P01 -/
  excludedByOtherLaw : Bool := false
  /-- First day of the wrongful occupation. P01 -/
  occupationStart : Date := {}
  /-- Last day of the wrongful occupation. P01 -/
  occupationEnd : Date := {}
  /-- Date the action or proceeding to enforce the damages right was commenced. P01 -/
  actionCommenced : Date := {}
  /-- Reasonable rental value of the property, in cents per day of occupation. P02 -/
  rentalValueCentsPerDay : Nat := 0
  /-- Benefits obtained by the wrongful occupier from the occupation, in cents per day of occupation. P02 -/
  benefitsCentsPerDay : Nat := 0
  /-- The wrongful occupation resulted from the occupier's mistake of fact. P03 -/
  mistakeOfFact : Bool := false
  /-- Reasonable cost of repair or restoration of the property to its original condition, in cents. P01 -/
  repairCostCents : Nat := 0
  /-- Costs, if any, of recovering possession, in cents. P01 -/
  recoveryCostsCents : Nat := 0
  deriving DecidableEq, Repr

/-- Leap year test (helper). -/
def isLeapYear (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Days in the year before the first of month m (non-leap) (helper). -/
def daysBeforeMonth (m : Nat) : Nat :=
  match m with
  | 1 => 0
  | 2 => 31
  | 3 => 59
  | 4 => 90
  | 5 => 120
  | 6 => 151
  | 7 => 181
  | 8 => 212
  | 9 => 243
  | 10 => 273
  | 11 => 304
  | 12 => 334
  | _ => 0

/-- A running day number for a date (helper). Feb 29 in a non-leap year lands on Mar 1. -/
def dayNumber (d : Date) : Nat :=
  365 * d.year + (d.year + 3) / 4 - (d.year + 99) / 100 + (d.year + 399) / 400
    + daysBeforeMonth d.month + (if isLeapYear d.year && d.month > 2 then 1 else 0) + d.day

/-- Total detriment in cents under subdivision (a): value of use for occupation time within the five years before the action commenced, plus repair cost and recovery costs. `none` if the section does not apply (excluded). It does NOT cover other damages, interest, or attorney fees. -/
/- P01: "The detriment caused by the wrongful occupation of real property, in cases not embraced in
   Section 3335 ..., is deemed to include the value of the use of the property for the time of that
   wrongful occupation, not exceeding five years next preceding the commencement of the action ...,
   the reasonable cost of repair or restoration of the property to its original condition, and the
   costs, if any, of recovering the possession."
   P02: "the value of the use of the property shall be the greater of the reasonable rental value of
   that property or the benefits obtained by the person wrongfully occupying the property".
   P03: "If a wrongful occupation ... is the result of a mistake of fact of the wrongful occupier,
   the value of the use of the property ... shall be the reasonable rental value".
   Reading: the five-year cap limits only the value of use, not repair or recovery costs. The
   counted days are those after (date of commencement minus five years) up to and including the
   commencement date, both ends of the occupation counted inclusively. -/
def detrimentCents (c : Case) : Option Nat :=
  if c.excludedByOtherLaw then none
  else
    let windowStart := dayNumber { c.actionCommenced with year := c.actionCommenced.year - 5 }
    let lo := max (dayNumber c.occupationStart) (windowStart + 1)
    let hi := min (dayNumber c.occupationEnd) (dayNumber c.actionCommenced)
    let days := if lo ≤ hi then hi - lo + 1 else 0
    let rate := if c.mistakeOfFact then c.rentalValueCentsPerDay
                else max c.rentalValueCentsPerDay c.benefitsCentsPerDay
    some (days * rate + c.repairCostCents + c.recoveryCostsCents)

#guard detrimentCents { occupationStart := { year := 2000 }, occupationEnd := { year := 2010 }, actionCommenced := { year := 2010 }, rentalValueCentsPerDay := 100 } == some 182600
#guard detrimentCents { occupationStart := { year := 2005, day := 3 }, occupationEnd := { year := 2010 }, actionCommenced := { year := 2010 }, rentalValueCentsPerDay := 100 } == some 182500
#guard detrimentCents { occupationStart := { year := 2005, day := 2 }, occupationEnd := { year := 2010 }, actionCommenced := { year := 2010 }, rentalValueCentsPerDay := 100 } == some 182600
#guard detrimentCents { occupationStart := { year := 2005 }, occupationEnd := { year := 2010 }, actionCommenced := { year := 2010 }, rentalValueCentsPerDay := 100 } == some 182600
#guard detrimentCents { excludedByOtherLaw := true, rentalValueCentsPerDay := 100 } == none
#guard detrimentCents { occupationStart := { year := 2010 }, occupationEnd := { year := 2010 }, actionCommenced := { year := 2010 }, rentalValueCentsPerDay := 100, repairCostCents := 5000, recoveryCostsCents := 700 } == some 5800
#guard detrimentCents { occupationStart := { year := 2010 }, occupationEnd := { year := 2010 }, actionCommenced := { year := 2010 }, rentalValueCentsPerDay := 100, benefitsCentsPerDay := 500 } == some 500
#guard detrimentCents { occupationStart := { year := 2010 }, occupationEnd := { year := 2010 }, actionCommenced := { year := 2010 }, rentalValueCentsPerDay := 100, benefitsCentsPerDay := 500, mistakeOfFact := true } == some 100
#guard detrimentCents { occupationStart := { year := 2010 }, occupationEnd := { year := 2010 }, actionCommenced := { year := 2010 }, rentalValueCentsPerDay := 500, benefitsCentsPerDay := 100 } == some 500
#guard detrimentCents { occupationStart := { year := 2000 }, occupationEnd := { year := 2004, month := 12, day := 31 }, actionCommenced := { year := 2010 }, rentalValueCentsPerDay := 100 } == some 0
#guard detrimentCents { occupationStart := { year := 2011 }, occupationEnd := { year := 2012 }, actionCommenced := { year := 2010 }, rentalValueCentsPerDay := 100 } == some 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- excluded by other law (P01): cases embraced in 3335/Eminent Domain/CCP 1174 excluded
#guard (detrimentCents {excludedByOtherLaw := true, occupationStart := {year := 2020, month := 1, day := 1}, occupationEnd := {year := 2020, month := 1, day := 10}, actionCommenced := {year := 2021, month := 6, day := 1}, rentalValueCentsPerDay := 100, repairCostCents := 500} == (none : Option Nat))

-- rental greater, 10 days (P01 P02): 10 days x 100 + 500 + 200
#guard (detrimentCents {occupationStart := {year := 2020, month := 1, day := 1}, occupationEnd := {year := 2020, month := 1, day := 10}, actionCommenced := {year := 2021, month := 6, day := 1}, rentalValueCentsPerDay := 100, benefitsCentsPerDay := 50, repairCostCents := 500, recoveryCostsCents := 200} == (some 1700 : Option Nat))

-- benefits greater, 10 days (P01 P02): greater of rental or benefits: 10 x 300 + 700
#guard (detrimentCents {occupationStart := {year := 2020, month := 1, day := 1}, occupationEnd := {year := 2020, month := 1, day := 10}, actionCommenced := {year := 2021, month := 6, day := 1}, rentalValueCentsPerDay := 100, benefitsCentsPerDay := 300, repairCostCents := 500, recoveryCostsCents := 200} == (some 3700 : Option Nat))

-- mistake of fact uses rental (P03): mistake of fact: rental value only, 10 x 100 + 700
#guard (detrimentCents {occupationStart := {year := 2020, month := 1, day := 1}, occupationEnd := {year := 2020, month := 1, day := 10}, actionCommenced := {year := 2021, month := 6, day := 1}, rentalValueCentsPerDay := 100, benefitsCentsPerDay := 300, repairCostCents := 500, recoveryCostsCents := 200, mistakeOfFact := true} == (some 1700 : Option Nat))

-- mistake of fact, rental already greater (P03): 10 x 400
#guard (detrimentCents {occupationStart := {year := 2020, month := 1, day := 1}, occupationEnd := {year := 2020, month := 1, day := 10}, actionCommenced := {year := 2021, month := 6, day := 1}, rentalValueCentsPerDay := 400, benefitsCentsPerDay := 300, mistakeOfFact := true} == (some 4000 : Option Nat))

-- equal rental and benefits (P02): 10 x 250
#guard (detrimentCents {occupationStart := {year := 2020, month := 1, day := 1}, occupationEnd := {year := 2020, month := 1, day := 10}, actionCommenced := {year := 2021, month := 6, day := 1}, rentalValueCentsPerDay := 250, benefitsCentsPerDay := 250} == (some 2500 : Option Nat))

-- single day (P01 P02): first and last day same: one day
#guard (detrimentCents {occupationStart := {year := 2020, month := 5, day := 5}, occupationEnd := {year := 2020, month := 5, day := 5}, actionCommenced := {year := 2021, month := 6, day := 1}, rentalValueCentsPerDay := 100} == (some 100 : Option Nat))

-- across leap February 2020 (P01 P02): Feb 25-29 (5) + Mar 1-5 (5) = 10 days
#guard (detrimentCents {occupationStart := {year := 2020, month := 2, day := 25}, occupationEnd := {year := 2020, month := 3, day := 5}, actionCommenced := {year := 2021, month := 1, day := 1}, rentalValueCentsPerDay := 100} == (some 1000 : Option Nat))

-- across non-leap February 2021 (P01 P02): Feb 25-28 (4) + Mar 1-5 (5) = 9 days
#guard (detrimentCents {occupationStart := {year := 2021, month := 2, day := 25}, occupationEnd := {year := 2021, month := 3, day := 5}, actionCommenced := {year := 2022, month := 1, day := 1}, rentalValueCentsPerDay := 100} == (some 900 : Option Nat))

-- across year end (P01 P02): Dec 30, 31, Jan 1, 2 = 4 days x 100 + 50
#guard (detrimentCents {occupationStart := {year := 2019, month := 12, day := 30}, occupationEnd := {year := 2020, month := 1, day := 2}, actionCommenced := {year := 2021, month := 1, day := 1}, rentalValueCentsPerDay := 100, repairCostCents := 50} == (some 450 : Option Nat))

-- occupation entirely over five years before (P01): use value limited to five years preceding action; only repair and recovery
#guard (detrimentCents {occupationStart := {year := 2000, month := 1, day := 1}, occupationEnd := {year := 2000, month := 1, day := 10}, actionCommenced := {year := 2010, month := 1, day := 1}, rentalValueCentsPerDay := 100, repairCostCents := 500, recoveryCostsCents := 200} == (some 700 : Option Nat))

-- no use value, only costs (P01): 0 use value + 1234 + 66
#guard (detrimentCents {occupationStart := {year := 2020, month := 1, day := 1}, occupationEnd := {year := 2020, month := 1, day := 10}, actionCommenced := {year := 2021, month := 6, day := 1}, repairCostCents := 1234, recoveryCostsCents := 66} == (some 1300 : Option Nat))

-- about 4 years before, full count (P01 P02): 31 days within five years x 20
#guard (detrimentCents {occupationStart := {year := 2016, month := 3, day := 1}, occupationEnd := {year := 2016, month := 3, day := 31}, actionCommenced := {year := 2020, month := 6, day := 1}, rentalValueCentsPerDay := 10, benefitsCentsPerDay := 20} == (some 620 : Option Nat))

-- audit 1 case 0 (whole section): The value of use is capped at five years before commencement on 2020-06-15. Five years from 2015-06-15 to 2020-06-15 is 1827 days (it includes two leap days), so at 100 cents a day the maximum is 182,700. Repair and recovery costs are zero, so the total cannot exceed 182,700, even if someone counts both end days inclusively.
#guard ((detrimentCents { occupationStart := { year := 2015, month := 6, day := 15 }, occupationEnd := { year := 2020, month := 6, day := 15 }, actionCommenced := { year := 2020, month := 6, day := 15 }, rentalValueCentsPerDay := 100 }).getD 0 ≤ 182700)

end CaliforniaLaw.CIV.S3334
