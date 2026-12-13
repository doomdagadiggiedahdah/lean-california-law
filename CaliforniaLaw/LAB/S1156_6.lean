/-!
# Labor Code § 1156.6

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** The board shall not direct an election in any bargaining unit which is represented by a labor organization that has been certified within the immediately preceding 12-month period or whose certification has been extended pursuant to subdivision (b) of Section 1155.2.
-/

/-!
## Choices made where the text is open

- Does the immediately preceding 12-month period include the first anniversary of certification? I treat a request on the anniversary as NOT barred and the certification day itself as barred.
- A certified organization with unknown certification date (certificationDate = none) and no extension: I treat as not barred. Should unknown be treated as barred?
- A request dated before the certification date is treated as not within the "preceding" period.
- Does "or whose certification has been extended" also require the unit to be represented by that organization? I read yes (both attach to the labor organization).
- The extension limb has no time limit in the text; I bar for any extended certification regardless of date.
- Certification exactly 12 months before the request date (e.g. 1975-06-01 vs 1976-06-01): whether "within the immediately preceding 12-month period" includes that day is not settled; left out.
- Represented by a certified organization but certification date unknown and not extended: whether the bar applies cannot be decided; left out.
- Certification date on the same day as or after the request date; left out.
- certificationExtended true but representedByCertifiedOrg false (contradictory facts); left out.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - 'within the immediately preceding 12-month period': the code treats the bar as ending on the day before the first anniversary of certification, so the election is not barred on the anniversary itself. Counting the period back from the request date could include a certification made exactly 12 months earlier. Both readings are fair.
- P01 - the code requires representedByCertifiedOrg for both branches, including the extension branch. That matches the text ('represented by a labor organization ... whose certification has been extended').
- P01 - when certificationDate is none (date unknown), the 12-month branch returns false. The facts cannot express 'certified recently but the date is unknown'.
-/

namespace CaliforniaLaw.LAB.S1156_6

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 1976
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a request that the board direct an election in one bargaining unit (LAB 1156.6). -/
structure Case where
  /-- Date on which the board would direct the election (P01). -/
  requestDate : Date := {}
  /-- True if the unit is represented by a labor organization that has been certified (P01). -/
  representedByCertifiedOrg : Bool := false
  /-- Date the representing organization was certified, if known (P01). -/
  certificationDate : Option Date := none
  /-- True if the certification has been extended pursuant to subdivision (b) of Section 1155.2 (P01). -/
  certificationExtended : Bool := false
  deriving DecidableEq, Repr

/-- True if date a is strictly earlier than date b. -/
def dateBefore (a b : Date) : Bool :=
  decide (a.year < b.year)
  || (a.year == b.year
      && (decide (a.month < b.month) || (a.month == b.month && decide (a.day < b.day))))

/-- Whether the request date falls within the 12 months starting on the certification date. -/
def certifiedWithinPrior12Months (c : Case) : Bool :=
  match c.certificationDate with
  | none => false
  | some d =>
    !(dateBefore c.requestDate d)
    && dateBefore c.requestDate { year := d.year + 1, month := d.month, day := d.day }

/-- Whether the board is barred (true) from directing an election in this unit: the unit is represented by an organization certified within the immediately preceding 12 months, or whose certification has been extended under Section 1155.2(b) (P01). Does NOT cover other reasons to refuse an election. -/
/- "The board shall not direct an election in any bargaining unit which is represented by a labor organization that has been certified within the immediately preceding 12-month period or whose certification has been extended pursuant to subdivision (b) of Section 1155.2."
   Reading: both "certified within 12 months" and "certification extended" describe the organization, so both need the unit to be represented. The 12 months run from the certification date up to, but not including, its first anniversary. -/
def electionBarred (c : Case) : Bool :=
  c.representedByCertifiedOrg && (certifiedWithinPrior12Months c || c.certificationExtended)

#guard electionBarred { representedByCertifiedOrg := true, certificationDate := some { year := 1976, month := 3, day := 15 }, requestDate := { year := 1977, month := 3, day := 14 } } == true
#guard electionBarred { representedByCertifiedOrg := true, certificationDate := some { year := 1976, month := 3, day := 15 }, requestDate := { year := 1977, month := 3, day := 15 } } == false
#guard electionBarred { representedByCertifiedOrg := true, certificationDate := some { year := 1976, month := 3, day := 15 }, requestDate := { year := 1977, month := 3, day := 16 } } == false
#guard electionBarred { representedByCertifiedOrg := true, certificationDate := some { year := 1976, month := 3, day := 15 }, requestDate := { year := 1976, month := 3, day := 15 } } == true
#guard electionBarred { representedByCertifiedOrg := true, certificationDate := some { year := 1976, month := 3, day := 15 }, requestDate := { year := 1976, month := 3, day := 14 } } == false
#guard electionBarred { representedByCertifiedOrg := false, certificationDate := some { year := 1976, month := 3, day := 15 }, requestDate := { year := 1976, month := 6, day := 1 } } == false
#guard electionBarred { representedByCertifiedOrg := true, certificationDate := none } == false
#guard electionBarred { representedByCertifiedOrg := true, certificationExtended := true, certificationDate := some { year := 1970, month := 1, day := 1 } } == true
#guard electionBarred { representedByCertifiedOrg := false, certificationExtended := true } == false
#guard electionBarred { representedByCertifiedOrg := true, certificationDate := some { year := 1975, month := 12, day := 31 }, requestDate := { year := 1976, month := 12, day := 30 } } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not represented (P01): no certified representative
#guard (electionBarred {requestDate := ⟨1976, 6, 1⟩, representedByCertifiedOrg := false} == false)

-- certified 5 months earlier (P01): certified within preceding 12 months
#guard (electionBarred {requestDate := ⟨1976, 6, 1⟩, representedByCertifiedOrg := true, certificationDate := some ⟨1976, 1, 1⟩} == true)

-- certified one day under 12 months earlier (P01): still within 12 months
#guard (electionBarred {requestDate := ⟨1976, 6, 1⟩, representedByCertifiedOrg := true, certificationDate := some ⟨1975, 6, 2⟩} == true)

-- certified one day over 12 months earlier (P01): more than 12 months ago, not extended
#guard (electionBarred {requestDate := ⟨1976, 6, 1⟩, representedByCertifiedOrg := true, certificationDate := some ⟨1975, 5, 31⟩} == false)

-- certified over two years earlier (P01): outside 12 months, not extended
#guard (electionBarred {requestDate := ⟨1976, 6, 1⟩, representedByCertifiedOrg := true, certificationDate := some ⟨1974, 1, 1⟩} == false)

-- old certification extended (P01): certification extended under 1155.2(b)
#guard (electionBarred {requestDate := ⟨1976, 6, 1⟩, representedByCertifiedOrg := true, certificationDate := some ⟨1974, 1, 1⟩, certificationExtended := true} == true)

-- recent and extended (P01): both grounds
#guard (electionBarred {requestDate := ⟨1976, 6, 1⟩, representedByCertifiedOrg := true, certificationDate := some ⟨1976, 3, 1⟩, certificationExtended := true} == true)

-- extended, date unknown (P01): extension alone bars
#guard (electionBarred {requestDate := ⟨1976, 6, 1⟩, representedByCertifiedOrg := true, certificationDate := none, certificationExtended := true} == true)

-- certified 11 months earlier across year (P01): 11 months is within 12
#guard (electionBarred {requestDate := ⟨1977, 2, 15⟩, representedByCertifiedOrg := true, certificationDate := some ⟨1976, 3, 15⟩} == true)

-- certified 13 months earlier across year (P01): 13 months is outside 12
#guard (electionBarred {requestDate := ⟨1977, 2, 15⟩, representedByCertifiedOrg := true, certificationDate := some ⟨1976, 1, 15⟩} == false)

-- certified the day before (P01): one day earlier is within 12 months
#guard (electionBarred {requestDate := ⟨1976, 6, 1⟩, representedByCertifiedOrg := true, certificationDate := some ⟨1976, 5, 31⟩} == true)

-- one day under 12 months, end of year (P01): within 12 months
#guard (electionBarred {requestDate := ⟨1977, 1, 1⟩, representedByCertifiedOrg := true, certificationDate := some ⟨1976, 1, 2⟩} == true)

end CaliforniaLaw.LAB.S1156_6
