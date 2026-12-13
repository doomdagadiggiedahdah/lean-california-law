/-!
# Code of Civil Procedure § 319

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** No cause of action, or defense to an action, arising out of the title to real property, or to rents or profits out of the same, can be effectual, unless it appear that the person prosecuting the action, or making the defense, or under whose title the action is prosecuted, or the defense is made, or the ancestor, predecessor, or grantor of such person was seized or possessed of the premises in question within five years before the commencement of the Act in respect to which such action is prosecuted or defense made.
-/

/-!
## Choices made where the text is open

- "Within five years before the commencement of the Act": I used the window the header states, from the same month and day five years before the Act's first day up to and including that first day (header-defined; no change).
- A holding that started after the Act commenced does not count; the text says "before the commencement".
- Header gap (not changed): there is no field linking each holding to who held it (claimant, person under whose title, ancestor, predecessor, grantor), so every listed holding is assumed to be of an eligible person.
- The section says "unless it appear" (the claimant must show it); who bears that burden is not modelled.
- An act commencing on February 29: the date "five years before" (Feb 28 or Mar 1) is not fixed by the words.
-/

/-!
## Points a checker marked as unclear or missing

- windowStart for an Act commencing on Feb 29 gives the nonexistent date Feb 29 five years earlier, which in effect means Mar 1. Whether 'five years before' Feb 29 is Feb 28 or Mar 1 is not settled by the text.
- Both ends of the window are inclusive ('within five years before'). A holding that ends exactly five years before counts. That is a fair reading.
-/

namespace CaliforniaLaw.CCP.S319

/-- A calendar date. -/
structure Date where
  /-- Calendar year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One continuous period during which the person prosecuting/defending, the person under whose title the action or defense is made, or an ancestor, predecessor or grantor of either, was seized or possessed of the premises in question (P01). -/
structure Holding where
  /-- First day of the seisin or possession. -/
  start : Date := {}
  /-- Last day of the seisin or possession; `none` if it is still continuing today. -/
  stop : Option Date := none
  deriving DecidableEq, Repr

structure Case where
  /-- True if the cause of action or defense arises out of the title to real property, or to rents or profits out of the same (P01). If false the section does not limit it. -/
  arisesFromTitleOrRents : Bool := false
  /-- The date on which the Act (the act in respect of which the action is prosecuted or the defense made) COMMENCED. If the Act lasted over a period, this is its first day, not its last (P01). -/
  actCommencementDate : Date := {}
  /-- Every period of seisin or possession of the premises by the person prosecuting or defending, the person under whose title they act, or any ancestor, predecessor or grantor of such a person. Empty if there was none. Periods may fall before, inside, or after the five-year window (P01). -/
  holdings : List Holding := []
  deriving DecidableEq, Repr

-- Helper: a is on or before b (year, then month, then day).
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (decide (a.year = b.year) &&
      (decide (a.month < b.month) || (decide (a.month = b.month) && decide (a.day ≤ b.day))))

-- Helper: first day of the window, the same month and day five years before the Act commenced.
def windowStart (d : Date) : Date := { d with year := d.year - 5 }

-- Helper: the holding overlaps the window [windowStart, actCommencementDate], both ends included.
-- It overlaps if it began on or before the Act's commencement and has not ended before the window began.
def holdingOverlaps (act : Date) (h : Holding) : Bool :=
  dateLe h.start act &&
    (match h.stop with
      | none => true
      | some s => dateLe (windowStart act) s)

/-- True if the cause of action or defense can be effectual under this section: it does not arise from title/rents, or at least one holding overlaps the window from five years before `actCommencementDate` up to `actCommencementDate` (both ends included) (P01). Does NOT cover any other limitation rule or other defects in the claim. -/
-- "No cause of action, or defense to an action, arising out of the title to real property, or to
-- rents or profits out of the same, can be effectual, unless it appear that the person prosecuting
-- the action, or making the defense, or under whose title the action is prosecuted, or the defense
-- is made, or the ancestor, predecessor, or grantor of such person was seized or possessed of the
-- premises in question within five years before the commencement of the Act ..."
def effectual (c : Case) : Bool :=
  (!c.arisesFromTitleOrRents) || c.holdings.any (holdingOverlaps c.actCommencementDate)

-- Tests
#guard effectual {} == true
#guard effectual { arisesFromTitleOrRents := true } == false
#guard effectual { arisesFromTitleOrRents := true, actCommencementDate := ⟨2020, 6, 15⟩, holdings := [{ start := ⟨2000, 1, 1⟩, stop := some ⟨2015, 6, 15⟩ }] } == true
#guard effectual { arisesFromTitleOrRents := true, actCommencementDate := ⟨2020, 6, 15⟩, holdings := [{ start := ⟨2000, 1, 1⟩, stop := some ⟨2015, 6, 14⟩ }] } == false
#guard effectual { arisesFromTitleOrRents := true, actCommencementDate := ⟨2020, 6, 15⟩, holdings := [{ start := ⟨2020, 6, 15⟩, stop := none }] } == true
#guard effectual { arisesFromTitleOrRents := true, actCommencementDate := ⟨2020, 6, 15⟩, holdings := [{ start := ⟨2020, 6, 16⟩, stop := none }] } == false
#guard effectual { arisesFromTitleOrRents := true, actCommencementDate := ⟨2020, 6, 15⟩, holdings := [{ start := ⟨2000, 1, 1⟩, stop := none }] } == true
#guard effectual { arisesFromTitleOrRents := true, actCommencementDate := ⟨2020, 6, 15⟩, holdings := [{ start := ⟨1990, 1, 1⟩, stop := some ⟨2000, 1, 1⟩ }, { start := ⟨2018, 1, 1⟩, stop := some ⟨2019, 1, 1⟩ }] } == true
#guard effectual { arisesFromTitleOrRents := false, actCommencementDate := ⟨2020, 6, 15⟩, holdings := [] } == true
#guard effectual { arisesFromTitleOrRents := true, actCommencementDate := ⟨2020, 6, 15⟩, holdings := [{ start := ⟨2010, 1, 1⟩, stop := some ⟨2012, 1, 1⟩ }] } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not about title (P01): section limits only title/rents claims
#guard (effectual {arisesFromTitleOrRents := false, actCommencementDate := {year := 2020, month := 6, day := 15}, holdings := []} == true)

-- title, no holdings (P01): no seisin or possession
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 6, day := 15}, holdings := []} == false)

-- holding ends exactly five years before (P01): window start included
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 6, day := 15}, holdings := [{start := {year := 2010, month := 1, day := 1}, stop := some ({year := 2015, month := 6, day := 15} : Date)}]} == true)

-- holding ends one day before window (P01): more than five years before
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 6, day := 15}, holdings := [{start := {year := 2010, month := 1, day := 1}, stop := some ({year := 2015, month := 6, day := 14} : Date)}]} == false)

-- holding ends one day inside window (P01): within five years
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 6, day := 15}, holdings := [{start := {year := 2010, month := 1, day := 1}, stop := some ({year := 2015, month := 6, day := 16} : Date)}]} == true)

-- holding starts on act date (P01): act date included
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 6, day := 15}, holdings := [{start := {year := 2020, month := 6, day := 15}, stop := none}]} == true)

-- holding starts day after act (P01): possession only after the act
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 6, day := 15}, holdings := [{start := {year := 2020, month := 6, day := 16}, stop := none}]} == false)

-- holding starts day before act (P01): one-day holding inside window
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 6, day := 15}, holdings := [{start := {year := 2020, month := 6, day := 14}, stop := some ({year := 2020, month := 6, day := 14} : Date)}]} == true)

-- continuing long holding (P01): possession covers the window
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 6, day := 15}, holdings := [{start := {year := 1990, month := 3, day := 1}, stop := none}]} == true)

-- holding spanning whole window (P01): overlaps window
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 6, day := 15}, holdings := [{start := {year := 2014, month := 1, day := 1}, stop := some ({year := 2021, month := 1, day := 1} : Date)}]} == true)

-- two holdings, one overlapping (P01): second holding within five years
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 6, day := 15}, holdings := [{start := {year := 2000, month := 1, day := 1}, stop := some ({year := 2005, month := 1, day := 1} : Date)}, {start := {year := 2018, month := 2, day := 1}, stop := some ({year := 2019, month := 2, day := 1} : Date)}]} == true)

-- two holdings, none overlapping (P01): one before window, one after act
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 6, day := 15}, holdings := [{start := {year := 2000, month := 1, day := 1}, stop := some ({year := 2015, month := 5, day := 31} : Date)}, {start := {year := 2021, month := 1, day := 1}, stop := none}]} == false)

-- year boundary: ends Dec 31 five years earlier (P01): window starts 2015-01-01
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 1, day := 1}, holdings := [{start := {year := 2010, month := 1, day := 1}, stop := some ({year := 2014, month := 12, day := 31} : Date)}]} == false)

-- year boundary: ends Jan 1 five years earlier (P01): window start included
#guard (effectual {arisesFromTitleOrRents := true, actCommencementDate := {year := 2020, month := 1, day := 1}, holdings := [{start := {year := 2010, month := 1, day := 1}, stop := some ({year := 2015, month := 1, day := 1} : Date)}]} == true)

end CaliforniaLaw.CCP.S319
