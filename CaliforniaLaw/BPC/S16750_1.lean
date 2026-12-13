/-!
# Business and Professions Code § 16750.1

Status: **passed**

## The law

Stats. 1977, Ch. 541. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** Any civil action to enforce any cause of action for a violation of this chapter shall be commenced within four years after the cause of action accrued.

**P02** No cause of action barred under existing law on the effective date of the amendment of this section at the 1977–78 Regular Session of the Legislature shall be revived by such amendment.
-/

/-!
## Choices made where the text is open

- "Within four years after" read as the fourth anniversary of accrual being the last allowed day (per the header). For an accrual on 29 February I compare against the same month and day in year + 4, which can be a non-existent date; a person should decide how to treat that.
- Commencement before accrual is treated as timely; the section does not address it.
- The effective date of the 1977-78 amendment is not in the section text; P02 is taken from the barredUnderPriorLaw flag.
- Tolling and other limits are not modelled.
- Accrual on February 29: whether the fourth anniversary is February 29 (leap year four years later) is fine, but the treatment of commencement dates relative to non-existent anniversaries is not fixed by the words.
- Commencement before the accrual date.
-/

/-!
## Points a checker marked as unclear or missing

- the last allowed day is taken to be the fourth anniversary of accrual (same month and day). This is a fair reading of 'within four years after'.
- actionTimely returns false for an action that is not one for violation of this chapter. That marks it as not timely, although this section simply does not govern it. The doc comment states this choice.
-/

namespace CaliforniaLaw.BPC.S16750_1

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 1985. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A civil action to enforce a cause of action for violation of this chapter (BPC 16750.1). -/
structure Case where
  /-- P01: the action is a civil action to enforce a cause of action for a violation of this chapter. -/
  isActionForViolationOfChapter : Bool := true
  /-- P01: the date the cause of action accrued. -/
  accrualDate : Date := {}
  /-- P01: the date the civil action was (or is to be) commenced. -/
  commencementDate : Date := {}
  /-- P02: the cause of action was already barred under the law existing on the effective date of the 1977-78 amendment of this section. -/
  barredUnderPriorLaw : Bool := false
  deriving DecidableEq, Repr

-- Helper: a <= b in calendar order.
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
  || (decide (a.year = b.year)
      && (decide (a.month < b.month)
          || (decide (a.month = b.month) && decide (a.day ≤ b.day))))

/-- Whether the action is timely (not time-barred) under this section: commenced within four years after accrual (the last allowed day is the fourth anniversary of the accrual date), and not a cause of action already barred under prior law (P02, never revived). Returns false if the action is not one for violation of this chapter, since this section then does not apply. Does NOT cover tolling or any other limits. -/
-- P01: "Any civil action to enforce any cause of action for a violation of this chapter
--   shall be commenced within four years after the cause of action accrued."
-- P02: "No cause of action barred under existing law on the effective date of the amendment
--   ... shall be revived by such amendment."
-- Choice: the last allowed day is the fourth anniversary (same month and day, year + 4).
def actionTimely (c : Case) : Bool :=
  c.isActionForViolationOfChapter
  && !c.barredUnderPriorLaw
  && dateLe c.commencementDate
       { year := c.accrualDate.year + 4, month := c.accrualDate.month, day := c.accrualDate.day }

-- Tests
def acc : Date := { year := 2000, month := 6, day := 15 }
def tc (y m d : Nat) : Case := { accrualDate := acc, commencementDate := { year := y, month := m, day := d } }

#guard actionTimely (tc 2004 6 15) == true
#guard actionTimely (tc 2004 6 16) == false
#guard actionTimely (tc 2004 6 14) == true
#guard actionTimely (tc 2004 7 1) == false
#guard actionTimely (tc 2004 5 31) == true
#guard actionTimely (tc 2005 1 1) == false
#guard actionTimely (tc 2003 12 31) == true
#guard actionTimely (tc 2000 6 15) == true
#guard actionTimely { tc 2001 1 1 with barredUnderPriorLaw := true } == false
#guard actionTimely { tc 2001 1 1 with isActionForViolationOfChapter := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- on fourth anniversary (P01): last allowed day
#guard (actionTimely {accrualDate := {year := 2000, month := 3, day := 15}, commencementDate := {year := 2004, month := 3, day := 15}} == true)

-- day after fourth anniversary (P01): more than four years
#guard (actionTimely {accrualDate := {year := 2000, month := 3, day := 15}, commencementDate := {year := 2004, month := 3, day := 16}} == false)

-- day before fourth anniversary (P01): within four years
#guard (actionTimely {accrualDate := {year := 2000, month := 3, day := 15}, commencementDate := {year := 2004, month := 3, day := 14}} == true)

-- same day as accrual (P01): within four years
#guard (actionTimely {accrualDate := {year := 2000, month := 3, day := 15}, commencementDate := {year := 2000, month := 3, day := 15}} == true)

-- end of 2003 (P01): within four years
#guard (actionTimely {accrualDate := {year := 2000, month := 3, day := 15}, commencementDate := {year := 2003, month := 12, day := 31}} == true)

-- start of 2005 (P01): beyond four years
#guard (actionTimely {accrualDate := {year := 2000, month := 3, day := 15}, commencementDate := {year := 2005, month := 1, day := 1}} == false)

-- next month in fourth-anniversary year (P01): after anniversary
#guard (actionTimely {accrualDate := {year := 2000, month := 3, day := 15}, commencementDate := {year := 2004, month := 4, day := 1}} == false)

-- earlier month in fourth-anniversary year (P01): before anniversary
#guard (actionTimely {accrualDate := {year := 2000, month := 3, day := 15}, commencementDate := {year := 2004, month := 2, day := 28}} == true)

-- barred under prior law (P02): not revived
#guard (actionTimely {accrualDate := {year := 2000, month := 3, day := 15}, commencementDate := {year := 2001, month := 1, day := 1}, barredUnderPriorLaw := true} == false)

-- not an action under this chapter (P01): section does not apply
#guard (actionTimely {isActionForViolationOfChapter := false, accrualDate := {year := 2000, month := 3, day := 15}, commencementDate := {year := 2001, month := 1, day := 1}} == false)

-- ten years later (P01): beyond four years
#guard (actionTimely {accrualDate := {year := 2000, month := 3, day := 15}, commencementDate := {year := 2010, month := 1, day := 1}} == false)

-- year-end accrual, anniversary (P01): last allowed day
#guard (actionTimely {accrualDate := {year := 2000, month := 12, day := 31}, commencementDate := {year := 2004, month := 12, day := 31}} == true)

-- year-end accrual, next day (P01): one day late
#guard (actionTimely {accrualDate := {year := 2000, month := 12, day := 31}, commencementDate := {year := 2005, month := 1, day := 1}} == false)

-- June 30 accrual, July 1 four years on (P01): one day late
#guard (actionTimely {accrualDate := {year := 1999, month := 6, day := 30}, commencementDate := {year := 2003, month := 7, day := 1}} == false)

-- June 30 accrual, anniversary (P01): last allowed day
#guard (actionTimely {accrualDate := {year := 1999, month := 6, day := 30}, commencementDate := {year := 2003, month := 6, day := 30}} == true)

end CaliforniaLaw.BPC.S16750_1
