/-!
# Labor Code § 516

Status: **passed**

## The law

Stats. 2015, Ch. 506, Sec. 2 (SB 327, 2015-16 session). In force from 2015-10-05.

**P01** (a) Except as provided in Section 512, the Industrial Welfare Commission may adopt or amend working condition orders with respect to break periods, meal periods, and days of rest for any workers in California consistent with the health and welfare of those workers.

**P02** (b) Notwithstanding subdivision (a), or any other law, including Section 512, the health care employee meal period waiver provisions in Section 11(D) of Industrial Welfare Commission Wage Orders 4 and 5 were valid and enforceable on and after October 1, 2000, and continue to be valid and enforceable.

**P03** This subdivision is declarative of, and clarifies, existing
law.
-/

/-!
## Choices made where the text is open

- A waiver dated before 2000-10-01 is treated as not made valid by this section. Does other law cover it? Not decided here.
- The waiver date in the header is "made or relied on"; if a waiver was made before Oct 1 2000 but relied on after, which date counts? I used the single header date.
- Is the waiver's validity also subject to the wage order's own conditions (for example the length of the shift)? The section says "notwithstanding any other law", so I added no further conditions.
- P03 says the subdivision "clarifies existing law". I treated it as having no separate rule; whether it makes the rule reach back before Oct 2000 is left to a court.
-/

/-!
## Points a checker marked as unclear or missing

- Before 2000-10-01 the code returns false; the section is silent about earlier dates, and the docstring says false means 'this section does not make it valid', which is fair.
- P01 (IWC authority to adopt or amend break/meal/rest orders, except as provided in Section 512, consistent with health and welfare) is not modeled at all; only P02 waiver validity is computed.
-/

namespace CaliforniaLaw.LAB.S516

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Which Industrial Welfare Commission wage order applies to the employment (P02). -/
inductive WageOrder where
  /-- Wage Order 4. -/
  | order4
  /-- Wage Order 5. -/
  | order5
  /-- Any other wage order. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a meal period waiver (LAB 516). -/
structure Case where
  /-- The wage order covering the employee (P02). -/
  wageOrder : WageOrder := WageOrder.other
  /-- The worker is a health care employee (P02). -/
  healthCareEmployee : Bool := false
  /-- The waiver is a meal period waiver of the kind provided in Section 11(D) of the wage order (P02). -/
  waiverUnderSection11D : Bool := false
  /-- Date the waiver was made or relied on (P02: valid on and after 2000-10-01). -/
  waiverDate : Date := {}
  deriving DecidableEq, Repr

/-- True when the date is on or after October 1, 2000 (dates assumed valid). -/
def onOrAfter2000Oct1 (d : Date) : Bool :=
  decide (d.year * 10000 + d.month * 100 + d.day ≥ 20001001)

/- "the health care employee meal period waiver provisions in Section 11(D) of Industrial Welfare
Commission Wage Orders 4 and 5 were valid and enforceable on and after October 1, 2000, and continue to
be valid and enforceable." Reading: valid only for a health care employee, a Section 11(D) waiver,
under Order 4 or 5, dated on or after 2000-10-01. -/
/-- Whether the health care employee meal period waiver is valid and enforceable under this section (P02). True only if it meets P02's conditions; false means this section does not make it valid (other law is not covered). -/
def waiverValid (c : Case) : Bool :=
  c.healthCareEmployee && c.waiverUnderSection11D &&
    (c.wageOrder == WageOrder.order4 || c.wageOrder == WageOrder.order5) &&
    onOrAfter2000Oct1 c.waiverDate

def okCase : Case :=
  { wageOrder := WageOrder.order4, healthCareEmployee := true, waiverUnderSection11D := true,
    waiverDate := { year := 2000, month := 10, day := 1 } }

-- Tests
#guard waiverValid okCase == true
#guard waiverValid { okCase with waiverDate := { year := 2000, month := 9, day := 30 } } == false
#guard waiverValid { okCase with waiverDate := { year := 2000, month := 10, day := 2 } } == true
#guard waiverValid { okCase with waiverDate := { year := 1999, month := 12, day := 31 } } == false
#guard waiverValid { okCase with waiverDate := { year := 2015, month := 1, day := 1 } } == true
#guard waiverValid { okCase with wageOrder := WageOrder.order5 } == true
#guard waiverValid { okCase with wageOrder := WageOrder.other } == false
#guard waiverValid { okCase with healthCareEmployee := false } == false
#guard waiverValid { okCase with waiverUnderSection11D := false } == false
#guard waiverValid {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- order 4, exactly 2000-10-01 (P02): on the start date
#guard (waiverValid {wageOrder := WageOrder.order4, healthCareEmployee := true, waiverUnderSection11D := true, waiverDate := {year := 2000, month := 10, day := 1}} == true)

-- order 4, 2000-09-30 (P02): one day before
#guard (waiverValid {wageOrder := WageOrder.order4, healthCareEmployee := true, waiverUnderSection11D := true, waiverDate := {year := 2000, month := 9, day := 30}} == false)

-- order 4, 2000-10-02 (P02): one day after
#guard (waiverValid {wageOrder := WageOrder.order4, healthCareEmployee := true, waiverUnderSection11D := true, waiverDate := {year := 2000, month := 10, day := 2}} == true)

-- order 5, 2010 (P02): continues to be valid
#guard (waiverValid {wageOrder := WageOrder.order5, healthCareEmployee := true, waiverUnderSection11D := true, waiverDate := {year := 2010, month := 6, day := 15}} == true)

-- order 5, 1999-12-31 (P02): before 2000-10-01
#guard (waiverValid {wageOrder := WageOrder.order5, healthCareEmployee := true, waiverUnderSection11D := true, waiverDate := {year := 1999, month := 12, day := 31}} == false)

-- order 5, 2000-11-01 (P02): after start, later month, day 1
#guard (waiverValid {wageOrder := WageOrder.order5, healthCareEmployee := true, waiverUnderSection11D := true, waiverDate := {year := 2000, month := 11, day := 1}} == true)

-- order 4, 2001-01-01 (P02): next year, earlier month number
#guard (waiverValid {wageOrder := WageOrder.order4, healthCareEmployee := true, waiverUnderSection11D := true, waiverDate := {year := 2001, month := 1, day := 1}} == true)

-- order 4, 2000-01-15 (P02): same year, earlier month
#guard (waiverValid {wageOrder := WageOrder.order4, healthCareEmployee := true, waiverUnderSection11D := true, waiverDate := {year := 2000, month := 1, day := 15}} == false)

-- other wage order (P02): only orders 4 and 5
#guard (waiverValid {wageOrder := WageOrder.other, healthCareEmployee := true, waiverUnderSection11D := true, waiverDate := {year := 2010, month := 1, day := 1}} == false)

-- not health care employee (P02): health care employee waivers only
#guard (waiverValid {wageOrder := WageOrder.order4, healthCareEmployee := false, waiverUnderSection11D := true, waiverDate := {year := 2010, month := 1, day := 1}} == false)

-- not section 11(D) waiver (P02): only Section 11(D) waivers
#guard (waiverValid {wageOrder := WageOrder.order5, healthCareEmployee := true, waiverUnderSection11D := false, waiverDate := {year := 2010, month := 1, day := 1}} == false)

-- default case (P02): none of the conditions
#guard (waiverValid {} == false)

-- other order and too early (P02): fails two conditions
#guard (waiverValid {wageOrder := WageOrder.other, healthCareEmployee := true, waiverUnderSection11D := true, waiverDate := {year := 1999, month := 1, day := 1}} == false)

end CaliforniaLaw.LAB.S516
