/-!
# Vehicle Code § 21100.1

Status: **passed**

## The law

Stats. 1980, Ch. 671, Sec. 3. In force from between 1980-01-01 and 1982-01-01 (exact day not in files).

**P01** Whenever any city or county, by ordinance or resolution, permits, restricts, or prohibits the use of public or private highways pursuant to this article, any traffic control device erected by it on or after January 1, 1981, shall conform to the uniform standards and specifications adopted by the Department of Transportation pursuant to Section 21400.
-/

/-!
## Choices made where the text is open

- The section is in force from some day in 1980-1981 (exact day not in files); the rule ignores the enactment date and applies only the January 1, 1981 erection cutoff. Confirm this is intended.
- Header has no fact for whether the ordinance or resolution is "pursuant to this article" beyond the boolean given; what "this article" covers is for a person to decide.
-/

/-!
## Points a checker marked as unclear or missing

- false is returned for non-covered devices; the section only imposes a duty on covered ones and says nothing either way about others. Reading false as 'no duty under this section' is fair.
-/

namespace CaliforniaLaw.VEH.S21100_1

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a traffic control device (P01). -/
structure Case where
  /-- The device was erected by a city or county (P01). -/
  erectedByCityOrCounty : Bool := true
  /-- The city or county, by ordinance or resolution, permits, restricts or prohibits use of public or private highways pursuant to this article (P01). -/
  actingPursuantToArticle : Bool := true
  /-- Date the device was erected (P01; the cutoff is January 1, 1981). -/
  erectedOn : Date := {}
  deriving DecidableEq, Repr

/-- Whether the device must conform to the uniform standards and specifications adopted by the Department of Transportation under Section 21400 (true = must conform). Does NOT say whether it actually conforms. -/
-- "Whenever any city or county, by ordinance or resolution, permits, restricts, or prohibits
-- the use of public or private highways pursuant to this article, any traffic control device
-- erected by it on or after January 1, 1981, shall conform to the uniform standards and
-- specifications adopted by the Department of Transportation pursuant to Section 21400."
-- "On or after" January 1, 1981 includes that day: year >= 1981 covers it exactly.
def mustConformToStandards (c : Case) : Bool :=
  c.erectedByCityOrCounty && c.actingPursuantToArticle && decide (c.erectedOn.year ≥ 1981)

#guard mustConformToStandards { erectedOn := { year := 1981, month := 1, day := 1 } } = true
#guard mustConformToStandards { erectedOn := { year := 1980, month := 12, day := 31 } } = false
#guard mustConformToStandards { erectedOn := { year := 1981, month := 1, day := 2 } } = true
#guard mustConformToStandards { erectedOn := { year := 2000, month := 6, day := 1 } } = true
#guard mustConformToStandards { erectedOn := { year := 1970, month := 6, day := 1 } } = false
#guard mustConformToStandards { erectedByCityOrCounty := false, erectedOn := { year := 1990 } } = false
#guard mustConformToStandards { actingPursuantToArticle := false, erectedOn := { year := 1990 } } = false
#guard mustConformToStandards { erectedOn := { year := 1990 } } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- erected exactly 1 Jan 1981 (P01): on or after January 1, 1981 includes the day itself
#guard (mustConformToStandards {erectedOn := {year := 1981, month := 1, day := 1}} == true)

-- erected 31 Dec 1980 (P01): one day before the cutoff
#guard (mustConformToStandards {erectedOn := {year := 1980, month := 12, day := 31}} == false)

-- erected 2 Jan 1981 (P01): one day after the cutoff
#guard (mustConformToStandards {erectedOn := {year := 1981, month := 1, day := 2}} == true)

-- erected 1 Dec 1980 (P01): before the cutoff
#guard (mustConformToStandards {erectedOn := {year := 1980, month := 12, day := 1}} == false)

-- erected 1 Feb 1981 (P01): after the cutoff
#guard (mustConformToStandards {erectedOn := {year := 1981, month := 2, day := 1}} == true)

-- erected mid 1990 (P01): well after the cutoff
#guard (mustConformToStandards {erectedOn := {year := 1990, month := 6, day := 15}} == true)

-- erected 1970 (P01): well before the cutoff
#guard (mustConformToStandards {erectedOn := {year := 1970, month := 6, day := 15}} == false)

-- late-month day in 1980 vs early in 1981 (P01): year 1980 is before 1981 regardless of month/day
#guard (mustConformToStandards {erectedOn := {year := 1980, month := 12, day := 30}} == false)

-- not erected by city or county (P01): only devices erected by the city or county are covered
#guard (mustConformToStandards {erectedByCityOrCounty := false, erectedOn := {year := 1985, month := 1, day := 1}} == false)

-- not acting pursuant to the article (P01): applies only when the city or county permits, restricts or prohibits use pursuant to this article
#guard (mustConformToStandards {actingPursuantToArticle := false, erectedOn := {year := 1985, month := 1, day := 1}} == false)

-- not city/county and before cutoff (P01): both conditions fail
#guard (mustConformToStandards {erectedByCityOrCounty := false, erectedOn := {year := 1980, month := 1, day := 1}} == false)

-- both flags true, on cutoff (P01): all conditions met
#guard (mustConformToStandards {erectedByCityOrCounty := true, actingPursuantToArticle := true, erectedOn := {year := 1981, month := 1, day := 1}} == true)

end CaliforniaLaw.VEH.S21100_1
