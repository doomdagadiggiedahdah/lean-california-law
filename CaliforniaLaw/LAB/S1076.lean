/-!
# Labor Code § 1076

Status: **passed**

## The law

Stats. 2016, Ch. 874, Sec. 6 (AB 1669, 2015-16 session). In force from 2017-01-01.

**P01** The amendments and additions to this chapter made by the act adding this section shall not apply to contracts awarded before January 1, 2017, or to contracts for which the bid process has been completed before January 1, 2017.
-/

/-!
## Choices made where the text is open

- "awarded before ... or ... bid process completed before": read as either condition alone excludes the contract.
- A contract with no completed bid process is judged on its award date alone.
- "contracts awarded" and "bid process has been completed" are taken as given dates; what counts as award or completion is not defined here.
-/

/-!
## Points a checker marked as unclear or missing

- Whether a contract falls under 'this chapter', and what the amendments require, are outside the model.
-/

namespace CaliforniaLaw.LAB.S1076

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2016. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one public-works contract (P01). -/
structure Case where
  /-- The date the contract was awarded (P01). -/
  awardDate : Date := {}
  /-- The date the bid process for the contract was completed (P01). `none` if there was no bid process or it was never completed. -/
  bidProcessCompletedDate : Option Date := none
  deriving DecidableEq, Repr

-- Helper: strictly before January 1, 2017 (any date in 2017 or later is not before).
def beforeJan2017 (d : Date) : Bool :=
  decide (d.year < 2017)

/-- True if the 2017 amendments and additions to the chapter (act adding this section, effective 2017-01-01) apply to the contract (P01). It is false if the contract was awarded before 2017-01-01, or if its bid process was completed before 2017-01-01; true otherwise. Does NOT say what the amendments require. -/
-- "shall not apply to contracts awarded before January 1, 2017, or to contracts for which the bid process has been completed before January 1, 2017."
-- Either condition alone excludes the contract.
def amendmentsApply (c : Case) : Bool :=
  let bidBefore :=
    match c.bidProcessCompletedDate with
    | none => false
    | some d => beforeJan2017 d
  !(beforeJan2017 c.awardDate || bidBefore)

#guard amendmentsApply { awardDate := { year := 2016, month := 12, day := 31 } } = false
#guard amendmentsApply { awardDate := { year := 2017, month := 1, day := 1 } } = true
#guard amendmentsApply { awardDate := { year := 2018, month := 3, day := 4 } } = true
#guard amendmentsApply { awardDate := { year := 2017, month := 1, day := 1 }, bidProcessCompletedDate := some { year := 2016, month := 12, day := 31 } } = false
#guard amendmentsApply { awardDate := { year := 2017, month := 1, day := 1 }, bidProcessCompletedDate := some { year := 2017, month := 1, day := 1 } } = true
#guard amendmentsApply { awardDate := { year := 2016, month := 6, day := 1 }, bidProcessCompletedDate := some { year := 2017, month := 2, day := 1 } } = false
#guard amendmentsApply { awardDate := { year := 2016, month := 6, day := 1 }, bidProcessCompletedDate := some { year := 2016, month := 2, day := 1 } } = false
#guard amendmentsApply { awardDate := { year := 2017, month := 6, day := 1 }, bidProcessCompletedDate := none } = true
#guard amendmentsApply { awardDate := { year := 2016, month := 6, day := 1 }, bidProcessCompletedDate := none } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- awarded 2016-12-31 (P01): awarded before 2017-01-01
#guard (amendmentsApply {awardDate := {year := 2016, month := 12, day := 31}} == false)

-- awarded 2017-01-01 no bid (P01): not before
#guard (amendmentsApply {awardDate := {year := 2017, month := 1, day := 1}} == true)

-- awarded 2017-01-02 (P01): after
#guard (amendmentsApply {awardDate := {year := 2017, month := 1, day := 2}} == true)

-- awarded mid 2016 (P01): before
#guard (amendmentsApply {awardDate := {year := 2016, month := 6, day := 15}} == false)

-- awarded 2017, bid done 2016-12-31 (P01): bid completed before 2017
#guard (amendmentsApply {awardDate := {year := 2017, month := 1, day := 1}, bidProcessCompletedDate := some ({year := 2016, month := 12, day := 31} : Date)} == false)

-- awarded 2017, bid done 2017-01-01 (P01): neither before
#guard (amendmentsApply {awardDate := {year := 2017, month := 3, day := 1}, bidProcessCompletedDate := some ({year := 2017, month := 1, day := 1} : Date)} == true)

-- awarded 2018, bid done 2016-06 (P01): bid completed before 2017
#guard (amendmentsApply {awardDate := {year := 2018, month := 2, day := 1}, bidProcessCompletedDate := some ({year := 2016, month := 6, day := 1} : Date)} == false)

-- awarded 2017-02, bid done 2017-01-02 (P01): neither before
#guard (amendmentsApply {awardDate := {year := 2017, month := 2, day := 1}, bidProcessCompletedDate := some ({year := 2017, month := 1, day := 2} : Date)} == true)

-- awarded 2016, bid done 2016 (P01): both before
#guard (amendmentsApply {awardDate := {year := 2016, month := 12, day := 1}, bidProcessCompletedDate := some ({year := 2016, month := 11, day := 1} : Date)} == false)

-- awarded 2020 no bid (P01): after
#guard (amendmentsApply {awardDate := {year := 2020, month := 1, day := 1}, bidProcessCompletedDate := (none : Option Date)} == true)

-- awarded Dec 2016 day 1 (P01): before
#guard (amendmentsApply {awardDate := {year := 2016, month := 12, day := 1}} == false)

-- awarded Feb 2017 (P01): after
#guard (amendmentsApply {awardDate := {year := 2017, month := 2, day := 1}} == true)

end CaliforniaLaw.LAB.S1076
