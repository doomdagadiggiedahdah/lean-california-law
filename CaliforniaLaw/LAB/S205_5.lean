/-!
# Labor Code § 205.5

Status: **passed**

## The law

Stats. 1997, Ch. 92, Sec. 2 (SB 1071, 1997-98 session). In force from 1998-01-01.

**P01** All wages, other than those mentioned in Sections 201 and 202, earned by any agricultural employee, as defined in Section 1140.4, are due and payable twice during each calendar month, on days designated in advance by the agricultural employer as the regular paydays.

**P02** Labor performed between the 1st and the 15th days, inclusive, of any calendar month shall be paid between the 16th and the 22nd day of the month during which the labor was performed.

**P03** Labor performed between the 16th and the last day, inclusive, of any calendar month shall be paid between the first and the seventh day of the following month.

**P04** Agricultural employees, as used in this section, shall not include those employees who are covered by Section 205.
-/

/-!
## Choices made where the text is open

- P01 says wages are paid "on days designated in advance by the agricultural employer as the regular paydays"; how these designated paydays relate to the P02/P03 windows (must the designated day fall inside the window?) is not modelled.
- "Agricultural employee, as defined in Section 1140.4" and "covered by Section 205" are not in the file; taken as header yes/no facts.
- Day values outside 1 to 31 (for example 0) are treated as second-half or first-half by a simple `≤ 15` test; the header says days are 1 to 31.
- The "between the 16th and the 22nd day" window is read as inclusive of both ends.
- Day numbers outside 1 to 31 (e.g. 0 or 32) are not real days; left out.
-/

/-!
## Points a checker marked as unclear or missing

- dayLaborPerformed is not checked to be 1-31. Day 0 is treated as first-half labor. Such inputs are outside the facts the section describes.
- 'between the 16th and the 22nd' and 'between the first and the seventh' are read as inclusive. That is the natural reading.
- The requirement in P01 that paydays be designated in advance, and the twice-monthly requirement, are not modeled as separate checks; the code only gives the payment window for a labor day.
-/

namespace CaliforniaLaw.LAB.S205_5

/-- Wages earned by one worker for labor on one day. -/
structure Case where
  /-- The wages are earned by an agricultural employee as defined in Section 1140.4 (P01). -/
  isAgriculturalEmployee : Bool := true
  /-- The employee is covered by Section 205 (P04). -/
  coveredBySection205 : Bool := false
  /-- The wages are of the kind mentioned in Sections 201 or 202 (discharge or quit) (P01). -/
  wagesUnderSection201Or202 : Bool := false
  /-- Day of the calendar month on which the labor was performed, 1 to 31 (P02, P03). -/
  dayLaborPerformed : Nat := 1
  deriving DecidableEq, Repr

/-- Whether this section's semi-monthly payment rule applies (1 yes, 0 no): agricultural employee, not covered by Section 205, and not wages under 201 or 202 (P01, P04). -/
-- P01: "All wages, other than those mentioned in Sections 201 and 202, earned by any agricultural employee ..."
-- P04: "Agricultural employees, as used in this section, shall not include those employees who are covered by Section 205."
def ruleApplies (c : Case) : Nat :=
  if c.isAgriculturalEmployee && !c.coveredBySection205 && !c.wagesUnderSection201Or202 then 1 else 0

/-- Earliest day of the month on which the wages must be paid: 16 for labor on days 1 to 15, 1 for labor on days 16 to end of month (P02, P03). 0 if the rule does not apply. -/
-- P02: "Labor performed between the 1st and the 15th days, inclusive ... shall be paid between the 16th and the 22nd day"
-- P03: "Labor performed between the 16th and the last day ... shall be paid between the first and the seventh day of the following month."
def payWindowStartDay (c : Case) : Nat :=
  if ruleApplies c == 1 then (if c.dayLaborPerformed ≤ 15 then 16 else 1) else 0

/-- Latest day of the month on which the wages must be paid: 22 for labor on days 1 to 15, 7 for labor on days 16 to end of month (P02, P03). 0 if the rule does not apply. -/
-- Same quotation as above: 22nd day for the first half, seventh day for the second half.
def payWindowEndDay (c : Case) : Nat :=
  if ruleApplies c == 1 then (if c.dayLaborPerformed ≤ 15 then 22 else 7) else 0

/-- Whether the payment window falls in the month after the labor month (1 yes, 0 no): 1 for labor on days 16 to end of month, 0 for days 1 to 15 or if the rule does not apply (P02, P03). -/
-- P03: "... of the following month."
def payInFollowingMonth (c : Case) : Nat :=
  if ruleApplies c == 1 then (if c.dayLaborPerformed ≤ 15 then 0 else 1) else 0

#guard ruleApplies {} = 1
#guard ruleApplies { isAgriculturalEmployee := false } = 0
#guard ruleApplies { coveredBySection205 := true } = 0
#guard ruleApplies { wagesUnderSection201Or202 := true } = 0
#guard payWindowStartDay { dayLaborPerformed := 1 } = 16
#guard payWindowEndDay { dayLaborPerformed := 1 } = 22
#guard payWindowStartDay { dayLaborPerformed := 15 } = 16
#guard payWindowEndDay { dayLaborPerformed := 15 } = 22
#guard payInFollowingMonth { dayLaborPerformed := 15 } = 0
#guard payWindowStartDay { dayLaborPerformed := 16 } = 1
#guard payWindowEndDay { dayLaborPerformed := 16 } = 7
#guard payInFollowingMonth { dayLaborPerformed := 16 } = 1
#guard payWindowStartDay { dayLaborPerformed := 31 } = 1
#guard payInFollowingMonth { dayLaborPerformed := 31 } = 1
#guard payWindowStartDay { dayLaborPerformed := 10, coveredBySection205 := true } = 0
#guard payWindowEndDay { dayLaborPerformed := 20, wagesUnderSection201Or202 := true } = 0
#guard payInFollowingMonth { dayLaborPerformed := 20, isAgriculturalEmployee := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default ag employee applies (P01): agricultural employee, ordinary wages
#guard (ruleApplies {dayLaborPerformed := 5} == 1)

-- not agricultural (P01): only agricultural employees
#guard (ruleApplies {isAgriculturalEmployee := false, dayLaborPerformed := 5} == 0)

-- covered by 205 (P04): 205-covered employees excluded
#guard (ruleApplies {coveredBySection205 := true, dayLaborPerformed := 5} == 0)

-- 201/202 wages (P01): wages other than those in 201 and 202
#guard (ruleApplies {wagesUnderSection201Or202 := true, dayLaborPerformed := 5} == 0)

-- day 1 start (P02): 1st-15th paid 16th-22nd
#guard (payWindowStartDay {dayLaborPerformed := 1} == 16)

-- day 15 start (P02): 15th inclusive in first half
#guard (payWindowStartDay {dayLaborPerformed := 15} == 16)

-- day 15 end (P02): paid by the 22nd
#guard (payWindowEndDay {dayLaborPerformed := 15} == 22)

-- day 14 end (P02): first half
#guard (payWindowEndDay {dayLaborPerformed := 14} == 22)

-- day 15 same month (P02): paid in month labor performed
#guard (payInFollowingMonth {dayLaborPerformed := 15} == 0)

-- day 16 start (P03): 16th-last paid 1st-7th following month
#guard (payWindowStartDay {dayLaborPerformed := 16} == 1)

-- day 16 end (P03): paid by the 7th
#guard (payWindowEndDay {dayLaborPerformed := 16} == 7)

-- day 16 following month (P03): following month
#guard (payInFollowingMonth {dayLaborPerformed := 16} == 1)

-- day 17 end (P03): second half
#guard (payWindowEndDay {dayLaborPerformed := 17} == 7)

-- day 31 (P03): last day inclusive in second half
#guard (payWindowStartDay {dayLaborPerformed := 31} == 1 && payWindowEndDay {dayLaborPerformed := 31} == 7 && payInFollowingMonth {dayLaborPerformed := 31} == 1)

-- not ag: windows 0 (P01 P02): rule does not apply
#guard (payWindowStartDay {isAgriculturalEmployee := false, dayLaborPerformed := 10} == 0 && payWindowEndDay {isAgriculturalEmployee := false, dayLaborPerformed := 10} == 0)

-- 205 covered, second half: 0 (P03 P04): rule does not apply
#guard (payWindowStartDay {coveredBySection205 := true, dayLaborPerformed := 20} == 0 && payWindowEndDay {coveredBySection205 := true, dayLaborPerformed := 20} == 0 && payInFollowingMonth {coveredBySection205 := true, dayLaborPerformed := 20} == 0)

-- 201 wages second half: 0 (P01 P03): rule does not apply
#guard (payInFollowingMonth {wagesUnderSection201Or202 := true, dayLaborPerformed := 20} == 0)

end CaliforniaLaw.LAB.S205_5
