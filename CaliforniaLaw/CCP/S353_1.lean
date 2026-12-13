/-!
# Code of Civil Procedure § 353.1

Status: **passed**

## The law

Stats. 1983, Ch. 254, Sec. 3. In force from between 1983-01-01 and 1985-01-01 (exact day not in files).

**P01** If a person entitled to bring an action or other proceeding, which action or other proceeding has not been filed or otherwise instituted, is represented by an attorney over whose practice a court of this state has assumed jurisdiction pursuant to Section 6180 or Section 6190 of the Business and Professions Code, and the application for the court to assume jurisdiction is filed prior to the expiration of the applicable statute of limitation or claim statute, the person shall have six months from the date of entry of the order assuming jurisdiction within which to file or otherwise institute the matter, if the applicable statute of limitation otherwise
would have expired.
-/

/-!
## Choices made where the text is open

- "Filed prior to the expiration" of the statute: I read an application filed on the last day to file as still timely. A person could read it as requiring filing before that day.
- "If the applicable statute of limitation otherwise would have expired": I read it as the statute expiring before the six-month date. It could instead mean expiring before the order was entered or before the six months ran.
- "Six months from the date of entry": I used the same day number six months later, cut back to the month's last day when needed (Aug 31 gives Feb 28/29). The section does not say.
- Whether the extra time is six months from the order even if that is later than the ordinary period is not stated; I give the extension only when the ordinary period ends before the six-month date.
- Application filed on the very last day of the limitation period (applicationFiledDate = limitationExpiryDate): whether that is "prior to the expiration" depends on whether expiration occurs at the end of that day.
- Limitation expiring exactly on the six-month date: whether the statute "otherwise would have expired" (some d vs none, same last day either way).
- Six months from an order entered on a day that does not exist six months later (e.g. Aug 31 -> Feb 31): the section does not say how to compute the date.
-/

/-!
## Points a checker marked as unclear or missing

- an application 'filed prior to the expiration' of the statute is read as filed on or before the last day to file. The comment's reasoning, that the statute runs through that day, is a fair reading. A strict 'before the last day' reading would differ only for filing on the last day.
- the person's entitlement to bring the action, and whether the statute is a 'claim statute' or a limitation statute, are not modeled. The expiry date comes in as an input.
-/

namespace CaliforniaLaw.CCP.S353_1

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A person's potential action and their attorney's situation. -/
structure Case where
  /-- The action or proceeding has not yet been filed or instituted (P01). -/
  notYetFiled : Bool := true
  /-- The person is represented by an attorney over whose practice a California court has assumed jurisdiction under Business and Professions Code 6180 or 6190 (P01). -/
  attorneyUnderCourtJurisdiction : Bool := false
  /-- Date the application for the court to assume jurisdiction was filed (P01). -/
  applicationFiledDate : Date := ⟨0, 1, 1⟩
  /-- Date the applicable statute of limitation or claim statute would otherwise expire (last day to file) (P01). -/
  limitationExpiryDate : Date := ⟨0, 1, 1⟩
  /-- Date of entry of the order assuming jurisdiction (P01). -/
  orderEntryDate : Date := ⟨0, 1, 1⟩
  deriving DecidableEq, Repr

/-- The last day on which the person may file or institute the matter under this section:
`some d` where d is six months after the order entry date, when the section grants the extra time
(all conditions met and the statute would otherwise have expired before that); `none` when the section gives no extension.
Does NOT decide the underlying limitation period itself. -/
/- "the person shall have six months from the date of entry of the order assuming jurisdiction within which
   to file or otherwise institute the matter, if the applicable statute of limitation otherwise would have
   expired." Conditions: not yet filed; attorney under court jurisdiction; the application "is filed prior
   to the expiration" (read: on or before the last day to file, since the statute runs through that day);
   and the statute would otherwise expire before the six-month date. Six months after = same day number
   six months later, cut back to the month's last day if needed (e.g. Aug 31 gives Feb 28/29). -/
def extendedFilingDeadline (c : Case) : Option Date :=
  let le : Date → Date → Bool := fun a b =>
    decide (a.year < b.year) || (a.year == b.year &&
      (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))
  let o := c.orderEntryDate
  let m := o.month + 6
  let y := if m > 12 then o.year + 1 else o.year
  let m2 := if m > 12 then m - 12 else m
  let leap := (y % 4 == 0) && ((y % 100 != 0) || (y % 400 == 0))
  let dim :=
    if m2 == 2 then (if leap then 29 else 28)
    else if m2 == 4 || m2 == 6 || m2 == 9 || m2 == 11 then 30
    else 31
  let d : Date := { year := y, month := m2, day := min o.day dim }
  if c.notYetFiled && c.attorneyUnderCourtJurisdiction
      && le c.applicationFiledDate c.limitationExpiryDate
      && !(le d c.limitationExpiryDate) then
    some d
  else
    none

def okExt : Case :=
  { attorneyUnderCourtJurisdiction := true, applicationFiledDate := Date.mk 2020 1 1,
    limitationExpiryDate := Date.mk 2020 3 1, orderEntryDate := Date.mk 2020 2 1 }

#guard extendedFilingDeadline okExt == some (Date.mk 2020 8 1)
-- application filed on the last day: allowed; one day later: not
#guard extendedFilingDeadline { okExt with applicationFiledDate := Date.mk 2020 3 1 } == some (Date.mk 2020 8 1)
#guard extendedFilingDeadline { okExt with applicationFiledDate := Date.mk 2020 3 2 } == none
-- statute expires exactly on the six-month date: no extension; one day earlier: extension
#guard extendedFilingDeadline { okExt with limitationExpiryDate := Date.mk 2020 8 1 } == none
#guard extendedFilingDeadline { okExt with limitationExpiryDate := Date.mk 2020 7 31 } == some (Date.mk 2020 8 1)
-- month-end and year rollover
#guard extendedFilingDeadline { okExt with orderEntryDate := Date.mk 2020 8 31 } == some (Date.mk 2021 2 28)
#guard extendedFilingDeadline { okExt with limitationExpiryDate := Date.mk 2020 1 15, orderEntryDate := Date.mk 2019 8 31 } == some (Date.mk 2020 2 29)
#guard extendedFilingDeadline { okExt with orderEntryDate := Date.mk 2020 12 15 } == some (Date.mk 2021 6 15)
#guard extendedFilingDeadline { okExt with notYetFiled := false } == none
#guard extendedFilingDeadline { okExt with attorneyUnderCourtJurisdiction := false } == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic extension: expired while order pending (P01): all conditions met; six months from order entry 2024-03-15 is 2024-09-15
#guard (decide (extendedFilingDeadline ({notYetFiled := true, attorneyUnderCourtJurisdiction := true, applicationFiledDate := ⟨2024, 1, 10⟩, limitationExpiryDate := ⟨2024, 2, 1⟩, orderEntryDate := ⟨2024, 3, 15⟩} : Case) = some (⟨2024, 9, 15⟩ : Date)))

-- action already filed (P01): section covers only actions not yet filed
#guard (decide (extendedFilingDeadline ({notYetFiled := false, attorneyUnderCourtJurisdiction := true, applicationFiledDate := ⟨2024, 1, 10⟩, limitationExpiryDate := ⟨2024, 2, 1⟩, orderEntryDate := ⟨2024, 3, 15⟩} : Case) = (none : Option Date)))

-- attorney not under court jurisdiction (P01): requires attorney whose practice court assumed jurisdiction over
#guard (decide (extendedFilingDeadline ({notYetFiled := true, attorneyUnderCourtJurisdiction := false, applicationFiledDate := ⟨2024, 1, 10⟩, limitationExpiryDate := ⟨2024, 2, 1⟩, orderEntryDate := ⟨2024, 3, 15⟩} : Case) = (none : Option Date)))

-- filed and no attorney jurisdiction (P01): both conditions fail
#guard (decide (extendedFilingDeadline ({notYetFiled := false, attorneyUnderCourtJurisdiction := false, applicationFiledDate := ⟨2024, 1, 10⟩, limitationExpiryDate := ⟨2024, 2, 1⟩, orderEntryDate := ⟨2024, 3, 15⟩} : Case) = (none : Option Date)))

-- application one day after expiry (P01): application must be filed prior to expiration of the statute
#guard (decide (extendedFilingDeadline ({notYetFiled := true, attorneyUnderCourtJurisdiction := true, applicationFiledDate := ⟨2024, 2, 2⟩, limitationExpiryDate := ⟨2024, 2, 1⟩, orderEntryDate := ⟨2024, 3, 15⟩} : Case) = (none : Option Date)))

-- application one day before expiry (P01): filed prior to expiration
#guard (decide (extendedFilingDeadline ({notYetFiled := true, attorneyUnderCourtJurisdiction := true, applicationFiledDate := ⟨2024, 1, 31⟩, limitationExpiryDate := ⟨2024, 2, 1⟩, orderEntryDate := ⟨2024, 3, 15⟩} : Case) = some (⟨2024, 9, 15⟩ : Date)))

-- application in prior year before expiry (P01): 2023-12-31 is before 2024-01-01
#guard (decide (extendedFilingDeadline ({notYetFiled := true, attorneyUnderCourtJurisdiction := true, applicationFiledDate := ⟨2023, 12, 31⟩, limitationExpiryDate := ⟨2024, 1, 1⟩, orderEntryDate := ⟨2024, 3, 15⟩} : Case) = some (⟨2024, 9, 15⟩ : Date)))

-- application next year after expiry (P01): application after expiration (year later despite smaller month/day)
#guard (decide (extendedFilingDeadline ({notYetFiled := true, attorneyUnderCourtJurisdiction := true, applicationFiledDate := ⟨2024, 1, 1⟩, limitationExpiryDate := ⟨2023, 12, 31⟩, orderEntryDate := ⟨2024, 3, 15⟩} : Case) = (none : Option Date)))

-- six months crosses year end (P01): 2024-09-10 plus six months is 2025-03-10
#guard (decide (extendedFilingDeadline ({notYetFiled := true, attorneyUnderCourtJurisdiction := true, applicationFiledDate := ⟨2024, 7, 1⟩, limitationExpiryDate := ⟨2024, 8, 1⟩, orderEntryDate := ⟨2024, 9, 10⟩} : Case) = some (⟨2025, 3, 10⟩ : Date)))

-- expires after order but within six months (P01): statute would otherwise have expired before the six-month date
#guard (decide (extendedFilingDeadline ({notYetFiled := true, attorneyUnderCourtJurisdiction := true, applicationFiledDate := ⟨2024, 3, 1⟩, limitationExpiryDate := ⟨2024, 5, 1⟩, orderEntryDate := ⟨2024, 3, 15⟩} : Case) = some (⟨2024, 9, 15⟩ : Date)))

-- expires one day before six-month date (P01): statute would have expired before 2024-09-15, so extension gives later date
#guard (decide (extendedFilingDeadline ({notYetFiled := true, attorneyUnderCourtJurisdiction := true, applicationFiledDate := ⟨2024, 3, 1⟩, limitationExpiryDate := ⟨2024, 9, 14⟩, orderEntryDate := ⟨2024, 3, 15⟩} : Case) = some (⟨2024, 9, 15⟩ : Date)))

-- expires one day after six-month date (P01): statute would not otherwise have expired within the six months; no extension
#guard (decide (extendedFilingDeadline ({notYetFiled := true, attorneyUnderCourtJurisdiction := true, applicationFiledDate := ⟨2024, 3, 1⟩, limitationExpiryDate := ⟨2024, 9, 16⟩, orderEntryDate := ⟨2024, 3, 15⟩} : Case) = (none : Option Date)))

-- expires years later (P01): statute would not otherwise have expired
#guard (decide (extendedFilingDeadline ({notYetFiled := true, attorneyUnderCourtJurisdiction := true, applicationFiledDate := ⟨2024, 3, 1⟩, limitationExpiryDate := ⟨2026, 1, 1⟩, orderEntryDate := ⟨2024, 3, 15⟩} : Case) = (none : Option Date)))

end CaliforniaLaw.CCP.S353_1
