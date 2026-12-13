/-!
# Labor Code § 861

Status: **passed**

## The law

Stats. 2016, Ch. 313, Sec. 2 (AB 1066, 2015-16 session). In force from 2017-01-01.

**P01** Except as set forth in Section 860 and subdivision (a) of Section 862, all other provisions of Chapter 1 (commencing with Section 500) regarding compensation for overtime work shall apply to workers in an agricultural occupation commencing January 1, 2017.
-/

/-!
## Choices made where the text is open

- "Commencing January 1, 2017" is read as work performed on or after that date, not pay periods starting then.
- "Except as set forth in Section 860 and 862(a)" is read as excluding matters governed by either one; the text of those sections is not available here to confirm scope.
-/

/-!
## Points a checker marked as unclear or missing

- whether a matter is 'governed by' Section 860 or 862(a) is an input flag. What those sections cover is outside this section.
-/

namespace CaliforniaLaw.LAB.S861

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2017. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about overtime compensation for a worker (LAB 861). -/
structure Case where
  /-- P01: the worker is in an agricultural occupation. -/
  inAgriculturalOccupation : Bool := false
  /-- P01: the date of the work whose overtime compensation is in question. -/
  workDate : Date := {}
  /-- P01: the overtime question is one governed by Section 860 (the agricultural daily/weekly overtime rules). -/
  governedBySection860 : Bool := false
  /-- P01: the overtime question is one governed by subdivision (a) of Section 862. -/
  governedBySection862a : Bool := false
  deriving DecidableEq, Repr

/-- Helper: date is on or after 2017-01-01 ("commencing January 1, 2017"). -/
def onOrAfter2017 (d : Date) : Bool :=
  d.year > 2017 || (d.year == 2017 && (d.month > 1 || (d.month == 1 && d.day >= 1)))

/-- True when the other overtime-compensation provisions of Chapter 1 (commencing with Section 500) apply to this worker for this work under this section: agricultural occupation, work on or after 2017-01-01, and not a matter governed by Section 860 or Section 862(a). Does NOT say what those Chapter 1 provisions require. -/
-- P01: "Except as set forth in Section 860 and subdivision (a) of Section 862, all other
-- provisions of Chapter 1 (commencing with Section 500) regarding compensation for overtime
-- work shall apply to workers in an agricultural occupation commencing January 1, 2017."
-- The exception covers both 860 and 862(a), so we exclude if either governs.
def chapter1OvertimeApplies (c : Case) : Bool :=
  c.inAgriculturalOccupation && onOrAfter2017 c.workDate
    && !c.governedBySection860 && !c.governedBySection862a

#guard chapter1OvertimeApplies { inAgriculturalOccupation := true, workDate := { year := 2017, month := 1, day := 1 } } == true
#guard chapter1OvertimeApplies { inAgriculturalOccupation := true, workDate := { year := 2016, month := 12, day := 31 } } == false
#guard chapter1OvertimeApplies { inAgriculturalOccupation := true, workDate := { year := 2018, month := 6, day := 15 } } == true
#guard chapter1OvertimeApplies { workDate := { year := 2018, month := 6, day := 15 } } == false
#guard chapter1OvertimeApplies { inAgriculturalOccupation := true, workDate := { year := 2018, month := 6, day := 15 }, governedBySection860 := true } == false
#guard chapter1OvertimeApplies { inAgriculturalOccupation := true, workDate := { year := 2018, month := 6, day := 15 }, governedBySection862a := true } == false
#guard chapter1OvertimeApplies { inAgriculturalOccupation := true, workDate := { year := 2017, month := 2, day := 1 } } == true
#guard chapter1OvertimeApplies { inAgriculturalOccupation := true, workDate := { year := 2016, month := 12, day := 31 }, governedBySection860 := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agricultural, 2017-01-01 (P01): commencing January 1, 2017
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := true, workDate := {year := 2017, month := 1, day := 1}} == true)

-- agricultural, 2016-12-31 (P01): one day before commencement
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := true, workDate := {year := 2016, month := 12, day := 31}} == false)

-- agricultural, 2017-01-02 (P01): after commencement
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := true, workDate := {year := 2017, month := 1, day := 2}} == true)

-- agricultural, 2016-06-15 (P01): before commencement
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := true, workDate := {year := 2016, month := 6, day := 15}} == false)

-- agricultural, 2016-12-01 (month comparison) (P01): year 2016 is before 2017 even with later month
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := true, workDate := {year := 2016, month := 12, day := 1}} == false)

-- agricultural, 2025-03-10 (P01): well after commencement
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := true, workDate := {year := 2025, month := 3, day := 10}} == true)

-- agricultural, 2018-01-01 (P01): after commencement
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := true, workDate := {year := 2018, month := 1, day := 1}} == true)

-- governed by 860 (P01): except as set forth in Section 860
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := true, workDate := {year := 2020, month := 5, day := 1}, governedBySection860 := true} == false)

-- governed by 862(a) (P01): except as set forth in subdivision (a) of Section 862
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := true, workDate := {year := 2020, month := 5, day := 1}, governedBySection862a := true} == false)

-- governed by both (P01): both exceptions
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := true, workDate := {year := 2020, month := 5, day := 1}, governedBySection860 := true, governedBySection862a := true} == false)

-- 860 on commencement day (P01): exception applies at boundary date
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := true, workDate := {year := 2017, month := 1, day := 1}, governedBySection860 := true} == false)

-- 862(a) before commencement (P01): before date and excepted
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := true, workDate := {year := 2016, month := 12, day := 31}, governedBySection862a := true} == false)

-- not agricultural, after date (P01): section applies only to agricultural workers
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := false, workDate := {year := 2020, month := 5, day := 1}} == false)

-- not agricultural, on date (P01): not agricultural occupation
#guard (chapter1OvertimeApplies {inAgriculturalOccupation := false, workDate := {year := 2017, month := 1, day := 1}} == false)

end CaliforniaLaw.LAB.S861
