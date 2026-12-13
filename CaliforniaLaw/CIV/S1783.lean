/-!
# Civil Code § 1783

Status: **passed**

## The law

Stats. 1970, Ch. 1550. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** Any action brought under the specific provisions of Section 1770 shall be commenced not more than three years from the date of the commission of such method, act, or practice.
-/

/-!
## Choices made where the text is open

- P01 "three years from the date of the commission": I counted calendar years, so an action filed on the third anniversary is timely and the day after is late. The text does not say whether the commission day is counted.
- For a commission date of 29 February, the third anniversary does not exist; I treated the deadline as (year+3, 2, 29), so 28 February is timely and 1 March is late. Please confirm.
- An action commenced before the commission date is treated as timely (not barred).
- Commission on February 29 of a leap year: whether three years later ends on February 28 or March 1.
- Commencement date earlier than the commission date: the section does not address it.
-/

/-!
## Points a checker marked as unclear or missing

- for a commission date of Feb 29, the code treats Feb 28 three years later as timely and Mar 1 as late, because comparing against the nonexistent Feb 29 lets Feb 28 pass. The section does not say how to count from a leap day. Either choice is a fair reading.
-/

namespace CaliforniaLaw.CIV.S1783

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2020. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an action under Section 1770 (P01). -/
structure Case where
  /-- Whether the action is brought under the provisions of Section 1770 (P01). -/
  underSection1770 : Bool := true
  /-- Date the method, act, or practice was committed (P01). -/
  commissionDate : Date := {}
  /-- Date the action was commenced (P01). -/
  commencedDate : Date := {}
  deriving DecidableEq, Repr

/-- Helper: a is on or before b (year, then month, then day). -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year)
    || (decide (a.year = b.year)
        && (decide (a.month < b.month)
            || (decide (a.month = b.month) && decide (a.day ≤ b.day))))

/-- True if the action is not barred by the three-year limit: it is commenced not more than three
calendar years after the commission date. Returns true if the action is not under Section 1770
(the limit does not apply). Does NOT cover tolling or other statutes. -/
-- "Any action brought under the specific provisions of Section 1770 shall be commenced not more than
-- three years from the date of the commission of such method, act, or practice."
-- Reading: the last timely day is the same month and day three years later (exactly 3 years is timely).
def actionTimely (c : Case) : Bool :=
  !c.underSection1770
    || dateLe c.commencedDate { c.commissionDate with year := c.commissionDate.year + 3 }

#guard actionTimely { commissionDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2023, month := 5, day := 10 } } == true
#guard actionTimely { commissionDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2023, month := 5, day := 11 } } == false
#guard actionTimely { commissionDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2023, month := 5, day := 9 } } == true
#guard actionTimely { commissionDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2024, month := 1, day := 1 } } == false
#guard actionTimely { commissionDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2019, month := 1, day := 1 } } == true
#guard actionTimely { underSection1770 := false, commissionDate := { year := 2000, month := 5, day := 10 }, commencedDate := { year := 2023, month := 5, day := 11 } } == true
#guard actionTimely { commissionDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2023, month := 6, day := 1 } } == false
#guard actionTimely { commissionDate := { year := 2020, month := 5, day := 10 }, commencedDate := { year := 2023, month := 4, day := 30 } } == true
#guard actionTimely { commissionDate := { year := 2020, month := 2, day := 29 }, commencedDate := { year := 2023, month := 2, day := 28 } } == true
#guard actionTimely { commissionDate := { year := 2020, month := 2, day := 29 }, commencedDate := { year := 2023, month := 3, day := 1 } } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly three years (P01): not more than three years
#guard (actionTimely {commissionDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2023, month := 3, day := 15}} == true)

-- three years and one day (P01): more than three years
#guard (actionTimely {commissionDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2023, month := 3, day := 16}} == false)

-- one day under three years (P01): within three years
#guard (actionTimely {commissionDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2023, month := 3, day := 14}} == true)

-- same day (P01): zero time elapsed
#guard (actionTimely {commissionDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2020, month := 3, day := 15}} == true)

-- nearly four years (P01): more than three years
#guard (actionTimely {commissionDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2024, month := 1, day := 1}} == false)

-- three years and a half month (P01): past the anniversary
#guard (actionTimely {commissionDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2023, month := 4, day := 1}} == false)

-- two weeks before anniversary (P01): before the anniversary
#guard (actionTimely {commissionDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2023, month := 2, day := 28}} == true)

-- year-end exactly three years (P01): exactly three years
#guard (actionTimely {commissionDate := {year := 2019, month := 12, day := 31}, commencedDate := {year := 2022, month := 12, day := 31}} == true)

-- year-end plus one day (P01): one day over
#guard (actionTimely {commissionDate := {year := 2019, month := 12, day := 31}, commencedDate := {year := 2023, month := 1, day := 1}} == false)

-- not under 1770, long delay (P01): limit only applies to actions under 1770
#guard (actionTimely {underSection1770 := false, commissionDate := {year := 2010, month := 1, day := 1}, commencedDate := {year := 2023, month := 1, day := 1}} == true)

-- not under 1770, one day over (P01): limit does not apply
#guard (actionTimely {underSection1770 := false, commissionDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2023, month := 3, day := 16}} == true)

-- under three years, later month earlier year (P01): under three years
#guard (actionTimely {commissionDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2022, month := 12, day := 31}} == true)

-- six years later (P01): well over three years
#guard (actionTimely {commissionDate := {year := 2020, month := 3, day := 15}, commencedDate := {year := 2026, month := 3, day := 15}} == false)

-- month-end exactly three years (P01): exactly three years
#guard (actionTimely {commissionDate := {year := 2020, month := 1, day := 31}, commencedDate := {year := 2023, month := 1, day := 31}} == true)

-- month-end plus one day (P01): one day over
#guard (actionTimely {commissionDate := {year := 2020, month := 1, day := 31}, commencedDate := {year := 2023, month := 2, day := 1}} == false)

end CaliforniaLaw.CIV.S1783
