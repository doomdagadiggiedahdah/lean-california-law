/-!
# Labor Code § 1184

Status: **passed**

## The law

Stats. 1998, Ch. 150, Sec. 5 (AB 1307, 1997-98 session). In force from 1999-01-01.

**P01** Any action taken by the commission pursuant to Section 1182 shall be effective on the first day of the succeeding January or July and not less than 60 days from the date of publication pursuant to Section 1182.1.
-/

/-!
## Choices made where the text is open

- "Not less than 60 days from the date of publication" was read as the Jan 1 or Jul 1 being 60 or more days after the publication date (publication day not counted).
- "The succeeding January or July" was read as the first Jan 1 or Jul 1 that also satisfies the 60-day minimum, not merely the next one after publication.
- Whether the action may take effect on an earlier date set in the action itself is not addressed; the rule gives the date the section fixes.
-/

/-!
## Points a checker marked as unclear or missing

- 'not less than 60 days' — code treats exactly 60 days as enough, which matches the words.
- the date the commission took the action is not modeled; 'succeeding' could be measured from the action rather than from publication. That only matters if publication came before the action, which is unlikely.
-/

namespace CaliforniaLaw.LAB.S1184

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 1999. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one commission action under Section 1182 (LAB 1184). -/
structure Case where
  /-- P01: the date the commission's action was published under Section 1182.1. -/
  publicationDate : Date := {}
  deriving DecidableEq, Repr

/-- Whether a year is a leap year (helper). -/
def isLeapYear (y : Nat) : Bool :=
  (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Days in the year before the first day of a month (helper). -/
def daysBeforeMonth (y m : Nat) : Nat :=
  let base :=
    match m with
    | 1 => 0 | 2 => 31 | 3 => 59 | 4 => 90 | 5 => 120 | 6 => 151
    | 7 => 181 | 8 => 212 | 9 => 243 | 10 => 273 | 11 => 304 | _ => 334
  if m > 2 && isLeapYear y then base + 1 else base

/-- A day number that increases by one per calendar day (helper). -/
def dayNumber (d : Date) : Nat :=
  365 * d.year + (d.year + 3) / 4 - (d.year + 99) / 100 + (d.year + 399) / 400
    + daysBeforeMonth d.year d.month + d.day

/-- The earliest date the commission action is effective (P01): the first day (day 1) of a January or July that is the first such date at least 60 days after the publication date. Returned as a Date. Does NOT cover whether the action itself is valid. -/
/- P01: "Any action taken by the commission pursuant to Section 1182 shall be effective on the first day of the succeeding January or July and not less than 60 days from the date of publication pursuant to Section 1182.1."
   Reading: the earliest Jan 1 or Jul 1 that is at least 60 days after publication (exactly 60 days is enough). -/
def effectiveDate (c : Case) : Date :=
  let p := c.publicationDate
  let limit := dayNumber p + 60
  let y := p.year
  let c1 : Date := { year := y, month := 7, day := 1 }
  let c2 : Date := { year := y + 1, month := 1, day := 1 }
  let c3 : Date := { year := y + 1, month := 7, day := 1 }
  if dayNumber c1 ≥ limit then c1
  else if dayNumber c2 ≥ limit then c2
  else c3

#guard effectiveDate { publicationDate := { year := 1999, month := 5, day := 2 } } = { year := 1999, month := 7, day := 1 }
#guard effectiveDate { publicationDate := { year := 1999, month := 5, day := 3 } } = { year := 2000, month := 1, day := 1 }
#guard effectiveDate { publicationDate := { year := 1999, month := 5, day := 1 } } = { year := 1999, month := 7, day := 1 }
#guard effectiveDate { publicationDate := { year := 1999, month := 11, day := 2 } } = { year := 2000, month := 1, day := 1 }
#guard effectiveDate { publicationDate := { year := 1999, month := 11, day := 3 } } = { year := 2000, month := 7, day := 1 }
#guard effectiveDate { publicationDate := { year := 1999, month := 1, day := 1 } } = { year := 1999, month := 7, day := 1 }
#guard effectiveDate { publicationDate := { year := 1999, month := 12, day := 31 } } = { year := 2000, month := 7, day := 1 }
#guard effectiveDate { publicationDate := { year := 2000, month := 5, day := 1 } } = { year := 2000, month := 7, day := 1 }
#guard effectiveDate { publicationDate := { year := 2000, month := 5, day := 2 } } = { year := 2000, month := 7, day := 1 }
#guard effectiveDate { publicationDate := { year := 2000, month := 5, day := 3 } } = { year := 2001, month := 1, day := 1 }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- published May 1 (P01): 61 days to July 1
#guard (effectiveDate {publicationDate := ⟨2001, 5, 1⟩} == (⟨2001, 7, 1⟩ : Date))

-- published May 2 (P01): exactly 60 days to July 1
#guard (effectiveDate {publicationDate := ⟨2001, 5, 2⟩} == (⟨2001, 7, 1⟩ : Date))

-- published May 3 (P01): 59 days to July 1; next is January 1
#guard (effectiveDate {publicationDate := ⟨2001, 5, 3⟩} == (⟨2002, 1, 1⟩ : Date))

-- published Nov 1 (P01): 61 days to January 1
#guard (effectiveDate {publicationDate := ⟨2001, 11, 1⟩} == (⟨2002, 1, 1⟩ : Date))

-- published Nov 2 (P01): exactly 60 days to January 1
#guard (effectiveDate {publicationDate := ⟨2001, 11, 2⟩} == (⟨2002, 1, 1⟩ : Date))

-- published Nov 3 (P01): 59 days to January 1; next is July 1
#guard (effectiveDate {publicationDate := ⟨2001, 11, 3⟩} == (⟨2002, 7, 1⟩ : Date))

-- published Jan 1 (P01): same day not 60 days; July 1 is 182 days later
#guard (effectiveDate {publicationDate := ⟨2000, 1, 1⟩} == (⟨2000, 7, 1⟩ : Date))

-- published Jul 1 (P01): next January 1 is 184 days later
#guard (effectiveDate {publicationDate := ⟨2001, 7, 1⟩} == (⟨2002, 1, 1⟩ : Date))

-- published Jun 30 (P01): July 1 only 1 day later
#guard (effectiveDate {publicationDate := ⟨2001, 6, 30⟩} == (⟨2002, 1, 1⟩ : Date))

-- published Dec 31 (P01): January 1 only 1 day later
#guard (effectiveDate {publicationDate := ⟨2000, 12, 31⟩} == (⟨2001, 7, 1⟩ : Date))

-- published Mar 1 (P01): 122 days to July 1
#guard (effectiveDate {publicationDate := ⟨2001, 3, 1⟩} == (⟨2001, 7, 1⟩ : Date))

-- published Aug 15 (P01): 139 days to January 1
#guard (effectiveDate {publicationDate := ⟨2010, 8, 15⟩} == (⟨2011, 1, 1⟩ : Date))

-- published May 2 leap year (P01): exactly 60 days, no February in between
#guard (effectiveDate {publicationDate := ⟨2004, 5, 2⟩} == (⟨2004, 7, 1⟩ : Date))

-- published Nov 2 before leap year (P01): exactly 60 days
#guard (effectiveDate {publicationDate := ⟨2003, 11, 2⟩} == (⟨2004, 1, 1⟩ : Date))

end CaliforniaLaw.LAB.S1184
