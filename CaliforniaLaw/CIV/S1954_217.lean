/-!
# Civil Code § 1954.217

Status: **passed**

## The law

Stats. 2016, Ch. 623, Sec. 2 (SB 7, 2015-16 session). In force from 2018-01-01.

**P01** A submetering system that measures only a portion of a dwelling unit’s water usage, including, but not limited to, a system that measures only hot water usage, shall not be subject to this chapter if the system was first put in service before January 1, 2018.
-/

/-!
## Choices made where the text is open

- "First put in service" is read as the date the system first began operating, with no later replacement or modification restarting the date. The text does not say.
-/

namespace CaliforniaLaw.CIV.S1954_217

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one submetering system (CIV 1954.217). -/
structure Case where
  /-- Whether the system measures only a portion of a dwelling unit's water usage, such as only hot water (P01). -/
  measuresOnlyPortion : Bool := false
  /-- Date the system was first put in service (P01). -/
  firstInService : Date := {}
  deriving DecidableEq, Repr

/-- Whether the system is exempt from (not subject to) this chapter: partial-measuring system first put in service before January 1, 2018 (P01). Does NOT cover other exemptions. -/
/- "A submetering system that measures only a portion of a dwelling unit's water usage, including, but not limited to, a system that measures only hot water usage, shall not be subject to this chapter if the system was first put in service before January 1, 2018."
   Before January 1, 2018 means the year is less than 2018 (any month/day in 2017 or earlier). -/
def exemptFromChapter (c : Case) : Bool :=
  c.measuresOnlyPortion && decide (c.firstInService.year < 2018)

#guard exemptFromChapter { measuresOnlyPortion := true, firstInService := { year := 2017, month := 12, day := 31 } } = true
#guard exemptFromChapter { measuresOnlyPortion := true, firstInService := { year := 2018, month := 1, day := 1 } } = false
#guard exemptFromChapter { measuresOnlyPortion := true, firstInService := { year := 2018, month := 6, day := 15 } } = false
#guard exemptFromChapter { measuresOnlyPortion := true, firstInService := { year := 2017, month := 1, day := 1 } } = true
#guard exemptFromChapter { measuresOnlyPortion := false, firstInService := { year := 2017, month := 12, day := 31 } } = false
#guard exemptFromChapter { measuresOnlyPortion := false, firstInService := { year := 2020, month := 1, day := 1 } } = false
#guard exemptFromChapter { measuresOnlyPortion := true, firstInService := { year := 2000, month := 5, day := 5 } } = true
#guard exemptFromChapter { measuresOnlyPortion := true, firstInService := { year := 2019, month := 12, day := 31 } } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- partial, in service 2017-12-31 (P01): one day before Jan 1 2018
#guard (exemptFromChapter {measuresOnlyPortion := true, firstInService := {year := 2017, month := 12, day := 31}} == true)

-- partial, in service 2018-01-01 (P01): not before Jan 1 2018
#guard (exemptFromChapter {measuresOnlyPortion := true, firstInService := {year := 2018, month := 1, day := 1}} == false)

-- partial, in service 2018-01-02 (P01): after the cutoff
#guard (exemptFromChapter {measuresOnlyPortion := true, firstInService := {year := 2018, month := 1, day := 2}} == false)

-- whole-unit, in service 2017 (P01): exemption only for partial-measuring systems
#guard (exemptFromChapter {measuresOnlyPortion := false, firstInService := {year := 2017, month := 6, day := 1}} == false)

-- whole-unit, in service 2019 (P01): neither condition
#guard (exemptFromChapter {measuresOnlyPortion := false, firstInService := {year := 2019, month := 3, day := 10}} == false)

-- hot-water only, 2010 (P01): partial and well before cutoff
#guard (exemptFromChapter {measuresOnlyPortion := true, firstInService := {year := 2010, month := 6, day := 15}} == true)

-- partial, 2017-12-01 (P01): before cutoff
#guard (exemptFromChapter {measuresOnlyPortion := true, firstInService := {year := 2017, month := 12, day := 1}} == true)

-- partial, 2017-01-31 (P01): before cutoff
#guard (exemptFromChapter {measuresOnlyPortion := true, firstInService := {year := 2017, month := 1, day := 31}} == true)

-- partial, 2018-02-01 (P01): after cutoff
#guard (exemptFromChapter {measuresOnlyPortion := true, firstInService := {year := 2018, month := 2, day := 1}} == false)

-- partial, 2019-01-01 (P01): after cutoff
#guard (exemptFromChapter {measuresOnlyPortion := true, firstInService := {year := 2019, month := 1, day := 1}} == false)

-- partial, 2016-12-31 (P01): before cutoff
#guard (exemptFromChapter {measuresOnlyPortion := true, firstInService := {year := 2016, month := 12, day := 31}} == true)

-- partial, 2017-11-30 (P01): before cutoff
#guard (exemptFromChapter {measuresOnlyPortion := true, firstInService := {year := 2017, month := 11, day := 30}} == true)

-- whole-unit, 2018-01-01 (P01): neither condition
#guard (exemptFromChapter {measuresOnlyPortion := false, firstInService := {year := 2018, month := 1, day := 1}} == false)

-- partial, 2018-12-31 (P01): late in 2018 is after cutoff (month/day larger but year later)
#guard (exemptFromChapter {measuresOnlyPortion := true, firstInService := {year := 2018, month := 12, day := 31}} == false)

end CaliforniaLaw.CIV.S1954_217
