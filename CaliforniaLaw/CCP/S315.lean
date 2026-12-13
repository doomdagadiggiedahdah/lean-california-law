/-!
# Code of Civil Procedure § 315

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** The people of this State will not sue any person for or in respect to any real property, or the issues or profits thereof, by reason of the right or title of the people to the same, unless:
1.

**P02** Such right or title shall have accrued within ten years before any action or other proceeding for the same is commenced; or,
2.

**P03** The people, or those from whom they claim, shall have received the rents and profits of such real property, or of some part thereof, within the space of ten years.
-/

/-!
## Choices made where the text is open

- Is a date exactly ten years before commencement "within ten years"? I treated it as inside (inclusive).
- P03 does not say ten years before what. I measured back from the commencement date, as in P02. Rents received after commencement count as outside.
- When commencement is Feb 29, a date ten years earlier on Feb 28 is treated as just over the limit, and Feb 29 of the earlier year as exactly at it (compared by month and day only). Is that right?
- Does "received the rents and profits" need only the last receipt date, as in the list of facts? I assumed the latest receipt is enough. If it is after commencement and an earlier receipt was inside the window, the header's single date can't show that.
- The section's enactment date is unknown (1872-1874), and nothing here says whether it applies to accruals before enactment. I ignored this.
- Accrual exactly ten years before commencement (same calendar day, e.g. 1990-06-15 vs 2000-06-15): whether "within ten years" includes the exact anniversary is not stated.
- Accrual on the same day as commencement, or after it: "within ten years before" does not say whether a zero-day gap or a later date counts.
- P03 "within the space of ten years" does not say ten years measured from what (before commencement, or after accrual). Cases where the two readings differ were left out; included rent cases give the same answer under both.
- Rents received exactly ten years before commencement (same calendar day): same anniversary question as for accrual.
- Rents received after the action was commenced: not addressed.
- Anniversary date when the earlier date is 29 February: how ten years are counted is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P02/P03 boundary. The code counts a date exactly ten years before commencement (same month/day) as inside the window. That is a fair reading of 'within ten years'; the text doesn't decide it.
- Feb 29. When the right accrued, or rents were received, on Feb 29, the code puts the ten-year end date on a nonexistent Feb 29. So commencement on Mar 1 of a non-leap year falls outside the window and Feb 28 falls inside. Treating the anniversary as Mar 1 would be just as defensible. The text is silent.
- P03 says only 'within the space of ten years' and doesn't say what the ten years end on. The code measures the ten years ending at commencement, the same as P02. That is the natural parallel reading.
- P03 is satisfied by ANY receipt of rents within the window, but the facts record only the LAST receipt. If the last receipt came after commencement, the facts can't show whether there was also a receipt within the ten years before commencement. The code then returns false (unless P02 holds), which may be wrong. The schema can't express a set of receipts or 'received rents during the window'.
- P01's three parts (plaintiff is the people, the suit concerns real property or its issues/profits, the suit is based on the people's title) are folded into one Bool, peopleSueOnTitle. That is adequate but leaves each part unchecked.
-/

namespace CaliforniaLaw.CCP.S315

/-- A calendar date (Gregorian). Month is 1-12, day is 1-31. -/
structure Date where
  /-- Four-digit year. -/
  year : Nat
  /-- Month of the year, 1 to 12. -/
  month : Nat
  /-- Day of the month, 1 to 31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Facts about one action by the people of California concerning real property (P01). -/
structure Case where
  /-- True if the action or proceeding is brought by the people of this State, for or in respect to real property or its issues or profits, based on the people's right or title to it (P01). False means this section does not apply. -/
  peopleSueOnTitle : Bool := true
  /-- Date on which the people's right or title to the property accrued (P02). -/
  accrued : Date
  /-- Date on which the action or other proceeding was commenced (P02, P03). -/
  commenced : Date
  /-- Date on which the people, or those from whom they claim, last received the rents and profits of the property or of some part of it. None means they never received any (P03). -/
  lastRentsReceived : Option Date := none
  deriving DecidableEq, Repr

/-- Whether the section allows the people to bring this action: true if the people's right or title accrued within ten years before the action was commenced (P02), or the people or those from whom they claim received the rents and profits of the property or some part of it within ten years (P03). Returns true also when `peopleSueOnTitle` is false (the section's bar does not apply). It does NOT cover any other limitation, defense or merits of the claim. -/
-- Helper: date order, year then month then day.
def dateLe (a b : Date) : Bool :=
  a.year < b.year ||
  (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

-- "within ten years before any action or other proceeding ... is commenced" (P02);
-- "within the space of ten years" (P03).
-- Plainest reading (listed in the open points above): the window is the ten years ending on the
-- commencement date; a date exactly ten years earlier (same month and day) is inside;
-- a date after commencement is outside. Feb 29 is compared by month/day order only.
def withinTenYears (d now : Date) : Bool :=
  dateLe d now && dateLe now { d with year := d.year + 10 }

-- "The people of this State will not sue ... unless: Such right or title shall have
-- accrued within ten years before any action ... is commenced; or, The people, or those
-- from whom they claim, shall have received the rents and profits ... within the space
-- of ten years."  The two conditions are alternatives (either one lets the people sue).
def peopleMaySue (c : Case) : Bool :=
  if c.peopleSueOnTitle then
    withinTenYears c.accrued c.commenced ||
    (match c.lastRentsReceived with
     | none => false
     | some r => withinTenYears r c.commenced)
  else true

-- Tests (commenced 2000-06-15 unless noted)
#guard peopleMaySue { accrued := ⟨1990, 6, 15⟩, commenced := ⟨2000, 6, 15⟩ } == true   -- exactly ten years
#guard peopleMaySue { accrued := ⟨1990, 6, 14⟩, commenced := ⟨2000, 6, 15⟩ } == false  -- one day over
#guard peopleMaySue { accrued := ⟨1990, 6, 16⟩, commenced := ⟨2000, 6, 15⟩ } == true   -- one day under
#guard peopleMaySue { accrued := ⟨2000, 6, 15⟩, commenced := ⟨2000, 6, 15⟩ } == true   -- same day
#guard peopleMaySue { accrued := ⟨2000, 6, 16⟩, commenced := ⟨2000, 6, 15⟩ } == false  -- accrued after commencement
#guard peopleMaySue { accrued := ⟨1950, 1, 1⟩, commenced := ⟨2000, 6, 15⟩ } == false   -- old, no rents
#guard peopleMaySue { accrued := ⟨1950, 1, 1⟩, commenced := ⟨2000, 6, 15⟩, lastRentsReceived := some ⟨1990, 6, 15⟩ } == true   -- rents exactly ten years
#guard peopleMaySue { accrued := ⟨1950, 1, 1⟩, commenced := ⟨2000, 6, 15⟩, lastRentsReceived := some ⟨1990, 6, 14⟩ } == false  -- rents one day over
#guard peopleMaySue { accrued := ⟨1950, 1, 1⟩, commenced := ⟨2000, 6, 15⟩, peopleSueOnTitle := false } == true  -- section does not apply
#guard peopleMaySue { accrued := ⟨1990, 2, 28⟩, commenced := ⟨2000, 2, 29⟩ } == false  -- leap-day commencement, accrued one day over

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not a people's title action, old accrual (P01): section only restricts suits by the people on their title; header says true when not applicable
#guard (peopleMaySue { peopleSueOnTitle := false, accrued := ⟨1900, 1, 1⟩, commenced := ⟨2000, 6, 15⟩ } == true)

-- not a people's title action, old accrual and old rents (P01): bar does not apply
#guard (peopleMaySue { peopleSueOnTitle := false, accrued := ⟨1900, 1, 1⟩, commenced := ⟨2000, 6, 15⟩, lastRentsReceived := some ⟨1910, 1, 1⟩ } == true)

-- accrued 5 years before, no rents (P01 P02): accrued within ten years before commencement
#guard (peopleMaySue { accrued := ⟨1995, 6, 15⟩, commenced := ⟨2000, 6, 15⟩ } == true)

-- accrued one day before commencement (P01 P02): one day is within ten years before
#guard (peopleMaySue { accrued := ⟨2000, 6, 14⟩, commenced := ⟨2000, 6, 15⟩ } == true)

-- accrued 9 years 364 days before (P01 P02): one day under ten years
#guard (peopleMaySue { accrued := ⟨1990, 6, 16⟩, commenced := ⟨2000, 6, 15⟩ } == true)

-- accrued 10 years 1 day before, no rents (P01 P02): one day over ten years and no rents received
#guard (peopleMaySue { accrued := ⟨1990, 6, 14⟩, commenced := ⟨2000, 6, 15⟩ } == false)

-- accrued 50 years before, no rents (P01 P02 P03): neither exception holds
#guard (peopleMaySue { accrued := ⟨1950, 6, 15⟩, commenced := ⟨2000, 6, 15⟩ } == false)

-- month boundary: accrued just under 10 years (P01 P02): 1990-03-02 is after 1990-03-01, so under ten years
#guard (peopleMaySue { accrued := ⟨1990, 3, 2⟩, commenced := ⟨2000, 3, 1⟩ } == true)

-- month boundary: accrued just over 10 years (P01 P02): 1990-02-28 is one day before 1990-03-01, so over ten years; no rents
#guard (peopleMaySue { accrued := ⟨1990, 2, 28⟩, commenced := ⟨2000, 3, 1⟩ } == false)

-- year boundary: accrued just under 10 years (P01 P02): one day under ten years
#guard (peopleMaySue { accrued := ⟨1991, 1, 2⟩, commenced := ⟨2001, 1, 1⟩ } == true)

-- year boundary: accrued just over 10 years (P01 P02): one day over ten years; no rents
#guard (peopleMaySue { accrued := ⟨1990, 12, 31⟩, commenced := ⟨2001, 1, 1⟩ } == false)

-- old accrual, rents received 5 years before (P01 P02 P03): P02 fails (12 years) but rents received within ten years
#guard (peopleMaySue { accrued := ⟨1988, 6, 15⟩, commenced := ⟨2000, 6, 15⟩, lastRentsReceived := some ⟨1995, 6, 15⟩ } == true)

-- old accrual, rents 9 years 364 days before (P01 P02 P03): rents one day under ten years
#guard (peopleMaySue { accrued := ⟨1985, 6, 15⟩, commenced := ⟨2000, 6, 15⟩, lastRentsReceived := some ⟨1990, 6, 16⟩ } == true)

-- old accrual, rents 10 years 1 day before (P01 P02 P03): rents one day over ten years, accrual 30 years before
#guard (peopleMaySue { accrued := ⟨1970, 1, 1⟩, commenced := ⟨2000, 6, 15⟩, lastRentsReceived := some ⟨1990, 6, 14⟩ } == false)

-- old accrual, rents long ago (P01 P02 P03): neither accrual nor rents within ten years
#guard (peopleMaySue { accrued := ⟨1950, 1, 1⟩, commenced := ⟨2000, 6, 15⟩, lastRentsReceived := some ⟨1965, 1, 1⟩ } == false)

-- both exceptions hold (P01 P02 P03): accrual and rents both within ten years
#guard (peopleMaySue { accrued := ⟨1995, 1, 1⟩, commenced := ⟨2000, 6, 15⟩, lastRentsReceived := some ⟨1998, 1, 1⟩ } == true)

-- recent accrual, old rents (P01 P02 P03): P02 alone is enough ('or')
#guard (peopleMaySue { accrued := ⟨1995, 1, 1⟩, commenced := ⟨2000, 6, 15⟩, lastRentsReceived := some ⟨1980, 1, 1⟩ } == true)

-- rents one day before commencement, old accrual (P01 P03): accrual over ten years but rents received the day before
#guard (peopleMaySue { accrued := ⟨1992, 1, 1⟩, commenced := ⟨2000, 6, 15⟩, lastRentsReceived := some ⟨2000, 6, 14⟩ } == true)

end CaliforniaLaw.CCP.S315
