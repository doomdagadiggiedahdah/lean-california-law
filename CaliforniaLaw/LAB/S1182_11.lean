/-!
# Labor Code § 1182.11

Status: **passed**

## The law

Added November 5, 1996, by initiative Proposition 210, Sec. 2. Note: Prop. 210 is titled the Living Wage Act of 1996.. In force from between 1996-11-05 and 1996-12-25 (exact day not in files).

**P01** Notwithstanding any other provision of this part, on and after March 1, 1997, the minimum wage for all industries shall not be less than five dollars ($5.00) per hour; on and after March 1, 1998, the minimum wage for all industries shall not be less than five dollars and seventy-five cents ($5.75) per hour.

**P02** The Industrial Welfare Commission shall, at a public meeting, adopt minimum wage orders consistent with this section without convening wage boards, which wage orders shall be final and conclusive for all purposes.
-/

/-!
## Choices made where the text is open

- The section sets a floor ("not less than"). After 1998-03-01 it gives no end date, so I return 575 for all later dates, though later laws may raise it.
- Dates before 1997-03-01 return none, meaning this section sets no floor.
-/

namespace CaliforniaLaw.LAB.S1182_11

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 1997
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts: the date for which the minimum wage floor is asked (LAB 1182.11). -/
structure Case where
  /-- The date on which hourly work is performed. P01 -/
  date : Date := {}
  deriving DecidableEq, Repr

/-- Minimum hourly wage floor in cents set by this section for all industries on that date: 500 on and after 1997-03-01, 575 on and after 1998-03-01; none if before 1997-03-01 (this section sets no floor). Does NOT cover later laws raising the wage. -/
/-
"on and after March 1, 1997, the minimum wage for all industries shall not be less than five dollars ($5.00) per hour; on and after March 1, 1998, ... not less than five dollars and seventy-five cents ($5.75) per hour."
-/
def minimumWageCentsPerHour (c : Case) : Option Nat :=
  let d := c.date
  if d.year > 1998 || (d.year == 1998 && d.month >= 3) then some 575
  else if d.year > 1997 || (d.year == 1997 && d.month >= 3) then some 500
  else none

#guard minimumWageCentsPerHour { date := { year := 1997, month := 2, day := 28 } } = none
#guard minimumWageCentsPerHour { date := { year := 1997, month := 3, day := 1 } } = some 500
#guard minimumWageCentsPerHour { date := { year := 1997, month := 12, day := 31 } } = some 500
#guard minimumWageCentsPerHour { date := { year := 1998, month := 1, day := 1 } } = some 500
#guard minimumWageCentsPerHour { date := { year := 1998, month := 2, day := 28 } } = some 500
#guard minimumWageCentsPerHour { date := { year := 1998, month := 3, day := 1 } } = some 575
#guard minimumWageCentsPerHour { date := { year := 1999, month := 1, day := 1 } } = some 575
#guard minimumWageCentsPerHour { date := { year := 1996, month := 12, day := 31 } } = none
#guard minimumWageCentsPerHour { date := { year := 1997, month := 4, day := 15 } } = some 500

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 1996-12-31 no floor (P01): before March 1, 1997 the section sets no floor
#guard (minimumWageCentsPerHour {date := {year := 1996, month := 12, day := 31}} == (none : Option Nat))

-- 1997-01-15 no floor (P01): before March 1, 1997
#guard (minimumWageCentsPerHour {date := {year := 1997, month := 1, day := 15}} == (none : Option Nat))

-- 1997-02-28 one day under (P01): day before March 1, 1997
#guard (minimumWageCentsPerHour {date := {year := 1997, month := 2, day := 28}} == (none : Option Nat))

-- 1997-03-01 exactly (P01): on and after March 1, 1997: $5.00
#guard (minimumWageCentsPerHour {date := {year := 1997, month := 3, day := 1}} == some 500)

-- 1997-03-02 one day over (P01): after March 1, 1997, before March 1, 1998
#guard (minimumWageCentsPerHour {date := {year := 1997, month := 3, day := 2}} == some 500)

-- 1997-12-31 (P01): between the two steps
#guard (minimumWageCentsPerHour {date := {year := 1997, month := 12, day := 31}} == some 500)

-- 1998-01-01 (P01): still before March 1, 1998
#guard (minimumWageCentsPerHour {date := {year := 1998, month := 1, day := 1}} == some 500)

-- 1998-02-28 one day under second step (P01): day before March 1, 1998
#guard (minimumWageCentsPerHour {date := {year := 1998, month := 2, day := 28}} == some 500)

-- 1998-03-01 exactly second step (P01): on and after March 1, 1998: $5.75
#guard (minimumWageCentsPerHour {date := {year := 1998, month := 3, day := 1}} == some 575)

-- 1998-03-02 one day over second step (P01): after March 1, 1998
#guard (minimumWageCentsPerHour {date := {year := 1998, month := 3, day := 2}} == some 575)

-- 1998-12-31 (P01): after March 1, 1998
#guard (minimumWageCentsPerHour {date := {year := 1998, month := 12, day := 31}} == some 575)

-- 2005-06-15 (P01): section floor stays $5.75; later laws not covered
#guard (minimumWageCentsPerHour {date := {year := 2005, month := 6, day := 15}} == some 575)

-- 1997-04-01 month boundary (P01): after March 1, 1997, before 1998 step
#guard (minimumWageCentsPerHour {date := {year := 1997, month := 4, day := 1}} == some 500)

-- 1998-02-01 earlier day of month (P01): before March 1, 1998
#guard (minimumWageCentsPerHour {date := {year := 1998, month := 2, day := 1}} == some 500)

end CaliforniaLaw.LAB.S1182_11
