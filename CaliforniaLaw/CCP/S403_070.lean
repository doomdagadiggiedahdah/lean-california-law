/-!
# Code of Civil Procedure § 403.070

Status: **passed**

## The law

Stats. 1999, Ch. 344, Sec. 11 (SB 210, 1999-00 session). In force from 1999-09-07.

**P01** (a) An action or proceeding that is reclassified shall be deemed to have been commenced at the time the complaint or petition was initially filed, not at the time of reclassification.

**P02** (b) The court shall have and exercise over the reclassified action or proceeding the same authority as if the action or proceeding had been originally commenced as reclassified, all prior proceedings being saved.

**P03** The court may allow or require whatever amendment of the pleadings, filing and
service of amended, additional, or supplemental pleadings, or giving of notice, or other appropriate action, as may be necessary for the proper presentation and determination of the action or proceeding as reclassified.
-/

/-!
## Choices made where the text is open

- For an action that was not reclassified the section says nothing; the initial filing date is returned there too (the ordinary commencement date). Confirm.
- An action that was not reclassified: the section says only when a reclassified action is deemed commenced, so the result for `reclassified := false` is not set by its words.
- A reclassification date earlier than the initial filing date makes no sense as a fact pattern, so it is left out.
-/

/-!
## Points a checker marked as unclear or missing

- for actions that were not reclassified, the code still returns initialFilingDate. The section says nothing about such actions, so this is a fair default.
- P02 (same authority, prior proceedings saved) and P03 (discretionary amendments) are not modelled.
-/

namespace CaliforniaLaw.CCP.S403_070

/-- A calendar date (P01). -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- An action or proceeding (P01). -/
structure Case where
  /-- True if the action or proceeding was reclassified (P01). -/
  reclassified : Bool := false
  /-- Date the complaint or petition was initially filed (P01). -/
  initialFilingDate : Date := {}
  /-- Date of reclassification (P01). -/
  reclassificationDate : Date := {}
  deriving DecidableEq, Repr

/-- The date on which the action or proceeding is deemed commenced.
Does NOT cover amendments, pleadings or the court's authority (P02, P03). -/
/- P01: "An action or proceeding that is reclassified shall be deemed to have been commenced at the time the
   complaint or petition was initially filed, not at the time of reclassification." -/
def deemedCommencementDate (c : Case) : Date :=
  c.initialFilingDate

#guard deemedCommencementDate { reclassified := true, initialFilingDate := ({ year := 2000, month := 3, day := 4 } : Date), reclassificationDate := ({ year := 2001, month := 5, day := 6 } : Date) } = ({ year := 2000, month := 3, day := 4 } : Date)
#guard deemedCommencementDate { reclassified := false, initialFilingDate := ({ year := 2000, month := 3, day := 4 } : Date) } = ({ year := 2000, month := 3, day := 4 } : Date)
#guard deemedCommencementDate { reclassified := true, initialFilingDate := ({ year := 2000, month := 3, day := 4 } : Date), reclassificationDate := ({ year := 2000, month := 3, day := 4 } : Date) } = ({ year := 2000, month := 3, day := 4 } : Date)
#guard deemedCommencementDate { reclassified := true, initialFilingDate := ({ year := 2000, month := 12, day := 31 } : Date), reclassificationDate := ({ year := 2001, month := 1, day := 1 } : Date) } = ({ year := 2000, month := 12, day := 31 } : Date)
#guard deemedCommencementDate { reclassified := true, initialFilingDate := ({ year := 2000, month := 12, day := 31 } : Date), reclassificationDate := ({ year := 2001, month := 1, day := 1 } : Date) } ≠ ({ year := 2001, month := 1, day := 1 } : Date)
#guard deemedCommencementDate {} = ({} : Date)
#guard (deemedCommencementDate { reclassified := true, initialFilingDate := ({ year := 1999, month := 9, day := 7 } : Date) }).year = 1999
#guard (deemedCommencementDate { reclassified := true, initialFilingDate := ({ year := 1999, month := 9, day := 7 } : Date) }).day = 7

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- reclassified a year later (P01): commenced at initial filing
#guard (deemedCommencementDate {reclassified := true, initialFilingDate := {year := 2000, month := 3, day := 15}, reclassificationDate := {year := 2001, month := 6, day := 1}} == ({year := 2000, month := 3, day := 15} : Date))

-- not the reclassification date (P01): not at the time of reclassification
#guard (deemedCommencementDate {reclassified := true, initialFilingDate := {year := 2000, month := 3, day := 15}, reclassificationDate := {year := 2001, month := 6, day := 1}} != ({year := 2001, month := 6, day := 1} : Date))

-- same day (P01): initial filing date
#guard (deemedCommencementDate {reclassified := true, initialFilingDate := {year := 2005, month := 1, day := 1}, reclassificationDate := {year := 2005, month := 1, day := 1}} == ({year := 2005, month := 1, day := 1} : Date))

-- reclassified next day across year (P01): initial filing date
#guard (deemedCommencementDate {reclassified := true, initialFilingDate := {year := 1999, month := 12, day := 31}, reclassificationDate := {year := 2000, month := 1, day := 1}} == ({year := 1999, month := 12, day := 31} : Date))

-- end of February (P01): initial filing date
#guard (deemedCommencementDate {reclassified := true, initialFilingDate := {year := 2010, month := 2, day := 28}, reclassificationDate := {year := 2010, month := 3, day := 1}} == ({year := 2010, month := 2, day := 28} : Date))

-- leap day filing (P01): initial filing date
#guard (deemedCommencementDate {reclassified := true, initialFilingDate := {year := 2012, month := 2, day := 29}, reclassificationDate := {year := 2013, month := 2, day := 28}} == ({year := 2012, month := 2, day := 29} : Date))

-- long delay (P01): initial filing date
#guard (deemedCommencementDate {reclassified := true, initialFilingDate := {year := 2003, month := 7, day := 4}, reclassificationDate := {year := 2020, month := 11, day := 30}} == ({year := 2003, month := 7, day := 4} : Date))

-- long delay not reclass date (P01): not at time of reclassification
#guard (deemedCommencementDate {reclassified := true, initialFilingDate := {year := 2003, month := 7, day := 4}, reclassificationDate := {year := 2020, month := 11, day := 30}} != ({year := 2020, month := 11, day := 30} : Date))

-- mid-month (P01): initial filing date
#guard (deemedCommencementDate {reclassified := true, initialFilingDate := {year := 2015, month := 9, day := 10}, reclassificationDate := {year := 2015, month := 9, day := 20}} == ({year := 2015, month := 9, day := 10} : Date))

-- equals field (P01): initial filing date
#guard (deemedCommencementDate {reclassified := true, initialFilingDate := {year := 2018, month := 4, day := 30}, reclassificationDate := {year := 2019, month := 1, day := 15}} == ({year := 2018, month := 4, day := 30} : Date))

-- December filing (P01): initial filing date
#guard (deemedCommencementDate {reclassified := true, initialFilingDate := {year := 2001, month := 12, day := 1}, reclassificationDate := {year := 2002, month := 6, day := 30}} == ({year := 2001, month := 12, day := 1} : Date))

-- month differs only (P01): initial filing date
#guard (deemedCommencementDate {reclassified := true, initialFilingDate := {year := 2022, month := 5, day := 17}, reclassificationDate := {year := 2022, month := 8, day := 17}} == ({year := 2022, month := 5, day := 17} : Date))

end CaliforniaLaw.CCP.S403_070
