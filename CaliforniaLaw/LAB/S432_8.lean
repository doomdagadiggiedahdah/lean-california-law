/-!
# Labor Code § 432.8

Status: **passed**

## The law

Stats. 1976, Ch. 952. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** The limitations on employers and the penalties provided for in Section 432.7 shall apply to a conviction for violation of subdivision (b) or (c) of Section 11357 of the Health and Safety Code or a statutory predecessor thereof, or subdivision (c) of Section 11360 of the Health and Safety Code, or Section 11364, 11365, or 11550 of the Health and Safety Code as they related to marijuana prior to January 1, 1976, or a statutory predecessor thereof, two years from the date of such a conviction.
-/

/-!
## Choices made where the text is open

- P01: does "as they related to marijuana prior to January 1, 1976" qualify only 11364, 11365 and 11550, or every listed section? I applied it to those three only, as the header does.
- P01: "two years from the date of such a conviction" is read as: limitations apply on and after the second anniversary of the conviction date. Could it mean the limits last two years, or start the day after?
- P01: the operative date of this 1976 statute is not known, so no earliest date is checked.
- Header may be missing: for 11357(b)/(c) and 11360(c) whether the conviction also has to concern marijuana (those sections are about marijuana anyway).
- Conviction on February 29: P01 does not say when "two years from the date" falls when that date does not exist two years later.
- Convictions on or after January 1, 1976: "prior to January 1, 1976" may limit which convictions qualify, or only describe how the sections read.
- Whether the marijuana qualifier also applies to 11357(b)/(c) and 11360(c) (header reads it as only for 11364/11365/11550; tests with relatedToMarijuana false for those offenses rely on the grammar).
-/

/-!
## Points a checker marked as unclear or missing

- 'as they related to marijuana prior to January 1, 1976' is attached only to 11364/11365/11550. 11357(b)/(c) and 11360(c) are not separately limited to marijuana. This is the natural grammatical reading.
- 'two years from the date of such a conviction' is read as applying on and after the second anniversary. For a Feb 29 conviction, the code treats Mar 1 as the anniversary (Feb 28 = false). This is a fair way to handle a date that does not exist.
- the Offense enum doc also counts statutory predecessors of 11360(c), which the text names only for 11357 and for 11364/11365/11550. Whether a conviction under a predecessor of 11360(c) is covered is ambiguous. The code cannot distinguish the two cases.
-/

namespace CaliforniaLaw.LAB.S432_8

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 1976
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- The offense of conviction (P01). -/
inductive Offense where
  /-- Health and Safety Code 11357(b) or (c), or a statutory predecessor. -/
  | hs11357bOrC
  /-- Health and Safety Code 11360(c), or a statutory predecessor. -/
  | hs11360c
  /-- Health and Safety Code 11364, 11365 or 11550, or a statutory predecessor. -/
  | hs11364_11365_11550
  /-- Any other offense. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one conviction. -/
structure Case where
  /-- The offense convicted of (P01). -/
  offense : Offense := Offense.other
  /-- For 11364, 11365, 11550 (and predecessors): the conviction related to marijuana as those sections read prior to January 1, 1976 (P01). -/
  relatedToMarijuana : Bool := false
  /-- Date of the conviction (P01). -/
  convictionDate : Date := {}
  /-- Date on which the question is asked (P01). -/
  asOfDate : Date := {}
  deriving DecidableEq, Repr

/-- True if the employer limitations and penalties of Section 432.7 apply to this conviction on asOfDate: the offense is one listed in P01 (for 11364/11365/11550, as related to marijuana) and asOfDate is at least two years after the conviction date. Does NOT say what Section 432.7 prohibits. -/
-- "The limitations on employers and the penalties provided for in Section 432.7 shall apply to a conviction for
--   violation of subdivision (b) or (c) of Section 11357 ..., or subdivision (c) of Section 11360 ..., or Section 11364,
--   11365, or 11550 ... as they related to marijuana prior to January 1, 1976, ... two years from the date of such a conviction."
-- Reading: "as they related to marijuana" attaches only to 11364, 11365, 11550. Applies once asOfDate is on or after
-- the second anniversary of the conviction date.
def limitationsApply (c : Case) : Bool :=
  let offenseOk :=
    match c.offense with
    | Offense.hs11357bOrC => true
    | Offense.hs11360c => true
    | Offense.hs11364_11365_11550 => c.relatedToMarijuana
    | Offense.other => false
  let conv := (c.convictionDate.year + 2) * 10000 + c.convictionDate.month * 100 + c.convictionDate.day
  let now := c.asOfDate.year * 10000 + c.asOfDate.month * 100 + c.asOfDate.day
  offenseOk && decide (conv ≤ now)

-- Tests
#guard limitationsApply { offense := Offense.hs11357bOrC, asOfDate := { year := 1978 } } = true
#guard limitationsApply { offense := Offense.hs11357bOrC, asOfDate := { year := 1977, month := 12, day := 31 } } = false
#guard limitationsApply { offense := Offense.hs11357bOrC, asOfDate := { year := 1990 } } = true
#guard limitationsApply { offense := Offense.hs11357bOrC, asOfDate := { year := 1976, month := 6, day := 1 } } = false
#guard limitationsApply { offense := Offense.hs11360c, asOfDate := { year := 1978 } } = true
#guard limitationsApply { offense := Offense.hs11364_11365_11550, relatedToMarijuana := true, asOfDate := { year := 1978 } } = true
#guard limitationsApply { offense := Offense.hs11364_11365_11550, relatedToMarijuana := false, asOfDate := { year := 1978 } } = false
#guard limitationsApply { offense := Offense.other, asOfDate := { year := 1990 } } = false
#guard limitationsApply { offense := Offense.hs11360c, convictionDate := { year := 1976, month := 2, day := 29 }, asOfDate := { year := 1978, month := 2, day := 28 } } = false
#guard limitationsApply { offense := Offense.hs11360c, convictionDate := { year := 1976, month := 2, day := 29 }, asOfDate := { year := 1978, month := 3, day := 1 } } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 11357(b)/(c), exactly two years (P01): two years from the conviction date
#guard (limitationsApply { offense := Offense.hs11357bOrC, convictionDate := { year := 1975, month := 3, day := 15 }, asOfDate := { year := 1977, month := 3, day := 15 } } == true)

-- 11357(b)/(c), one day short (P01): less than two years
#guard (limitationsApply { offense := Offense.hs11357bOrC, convictionDate := { year := 1975, month := 3, day := 15 }, asOfDate := { year := 1977, month := 3, day := 14 } } == false)

-- 11357(b)/(c), one day over (P01): more than two years
#guard (limitationsApply { offense := Offense.hs11357bOrC, convictionDate := { year := 1975, month := 3, day := 15 }, asOfDate := { year := 1977, month := 3, day := 16 } } == true)

-- 11357, one year later (P01): only one year
#guard (limitationsApply { offense := Offense.hs11357bOrC, convictionDate := { year := 1975, month := 3, day := 15 }, asOfDate := { year := 1976, month := 3, day := 15 } } == false)

-- year boundary, one day short (P01): one day before two years
#guard (limitationsApply { offense := Offense.hs11360c, convictionDate := { year := 1974, month := 12, day := 31 }, asOfDate := { year := 1976, month := 12, day := 30 } } == false)

-- year boundary, exact (P01): two years from the conviction
#guard (limitationsApply { offense := Offense.hs11360c, convictionDate := { year := 1974, month := 12, day := 31 }, asOfDate := { year := 1976, month := 12, day := 31 } } == true)

-- next month, earlier day (P01): more than two years
#guard (limitationsApply { offense := Offense.hs11360c, convictionDate := { year := 1975, month := 6, day := 20 }, asOfDate := { year := 1977, month := 7, day := 1 } } == true)

-- 11360(c) without marijuana flag (P01): marijuana qualifier attaches to 11364, 11365, 11550
#guard (limitationsApply { offense := Offense.hs11360c, relatedToMarijuana := false, convictionDate := { year := 1975, month := 1, day := 10 }, asOfDate := { year := 1980, month := 1, day := 1 } } == true)

-- 11364 related to marijuana (P01): listed as related to marijuana
#guard (limitationsApply { offense := Offense.hs11364_11365_11550, relatedToMarijuana := true, convictionDate := { year := 1975, month := 1, day := 10 }, asOfDate := { year := 1980, month := 1, day := 1 } } == true)

-- 11364 not related to marijuana (P01): only as related to marijuana
#guard (limitationsApply { offense := Offense.hs11364_11365_11550, relatedToMarijuana := false, convictionDate := { year := 1975, month := 1, day := 10 }, asOfDate := { year := 1980, month := 1, day := 1 } } == false)

-- 11364 marijuana, under two years (P01): one day short of two years
#guard (limitationsApply { offense := Offense.hs11364_11365_11550, relatedToMarijuana := true, convictionDate := { year := 1975, month := 1, day := 10 }, asOfDate := { year := 1977, month := 1, day := 9 } } == false)

-- other offense (P01): not a listed offense
#guard (limitationsApply { offense := Offense.other, relatedToMarijuana := true, convictionDate := { year := 1970, month := 1, day := 10 }, asOfDate := { year := 1980, month := 1, day := 1 } } == false)

-- asOf before conviction (P01): not two years after
#guard (limitationsApply { offense := Offense.hs11357bOrC, convictionDate := { year := 1975, month := 5, day := 1 }, asOfDate := { year := 1974, month := 5, day := 1 } } == false)

end CaliforniaLaw.LAB.S432_8
