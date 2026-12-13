/-!
# Code of Civil Procedure § 116.795

Status: **passed**

## The law

Stats. 1990, Ch. 1305, Sec. 3 (SB 2627, 1989-90 session). In force from 1991-01-01.

**P01** (a) The superior court may dismiss the appeal if the appealing party does not appear at the hearing or if the appeal is not heard within one year from the date of filing the notice of appeal with the clerk of the small claims court.

**P02** (b) Upon dismissal of an appeal by the superior court, the small claims court shall thereafter have the same jurisdiction as if no appeal had been filed.
-/

/-!
## Choices made where the text is open

- "Within one year from the date of filing": I count the filing anniversary as the last day. A hearing on that date is on time. A filing on 29 February has its anniversary on 28 February.
- If the appeal was heard after one year, I count it as "not heard within one year" and allow dismissal. A court could read this differently once the hearing has taken place.
- If the appellant failed to appear and a hearing was held, I allow dismissal. If the hearing was only set and no hearing occurred, I don't treat that as non-appearance.
- "or" in P01: I read the two grounds as independent alternatives.
- The court "may" dismiss. The rule only says it has the power, not that it must.
- Not heard as of exactly the anniversary of the notice filing (asOf = same month/day one year later), or heard exactly on that day: whether "within one year" includes the anniversary day.
- Hearing held at which the appellant did not appear, but the appeal is counted as "heard" (heardOn set): whether the case counts as heard depends on the meaning of hearingHeld/heardOn; only clear combinations used.
-/

/-!
## Points a checker marked as unclear or missing

- a hearing on the exact one-year anniversary is treated as 'within one year', so dismissal power arises only from the day after. A notice filed on 29 Feb has its anniversary on 28 Feb. Both are fair conventions.
- courtMayDismiss returns a power ('may'), not a decision. That matches P01.
- P02 (after dismissal the small claims court has jurisdiction as if no appeal had been filed) is not modelled. No function answers questions about jurisdiction after dismissal.
-/

namespace CaliforniaLaw.CCP.S116_795

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2024. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- A small claims appeal pending in superior court (P01). -/
structure Case where
  /-- Date the notice of appeal was filed with the clerk of the small claims court (P01). -/
  noticeFiled : Date := {}
  /-- The date on which the question is asked (today, for the "not heard within one year" test) (P01). -/
  asOf : Date := {}
  /-- Date the appeal was actually heard, if it has been heard; none if not yet heard (P01). -/
  heardOn : Option Date := none
  /-- True if a hearing of the appeal was held/set and took place at which appearances were due (P01). -/
  hearingHeld : Bool := false
  /-- True if the appealing party appeared at that hearing (P01). Irrelevant if no hearing was held. -/
  appellantAppeared : Bool := true
  deriving DecidableEq, Repr

/-- Helper: sortable key for a date. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Helper: key of the one-year anniversary of the notice filing date (29 Feb is treated as
28 Feb in the next year, since 29 Feb has no anniversary; see the open points above). -/
def anniversaryKey (c : Case) : Nat := dateKey c.noticeFiled + 10000

/-- Helper: the appeal was not heard within one year from the notice filing date. If it
was heard, compare the hearing date; if not, compare the date asked about. -/
def notHeardWithinYear (c : Case) : Bool :=
  match c.heardOn with
  | some h => decide (dateKey h > anniversaryKey c)
  | none => decide (dateKey c.asOf > anniversaryKey c)

/-- Whether the superior court has power ("may") to dismiss the appeal under P01:
true if a hearing was held and the appealing party did not appear, or if the appeal was not heard within one year from the notice-of-appeal filing date.
It does NOT say the court will dismiss, and does not cover the effect of dismissal on small claims jurisdiction (P02). -/
/- "The superior court may dismiss the appeal if the appealing party does not appear at the
hearing or if the appeal is not heard within one year from the date of filing the notice of
appeal with the clerk of the small claims court." -/
def courtMayDismiss (c : Case) : Bool :=
  (c.hearingHeld && !c.appellantAppeared) || notHeardWithinYear c

#guard courtMayDismiss { noticeFiled := { year := 2020, month := 3, day := 1 }, asOf := { year := 2021, month := 3, day := 1 } } == false
#guard courtMayDismiss { noticeFiled := { year := 2020, month := 3, day := 1 }, asOf := { year := 2021, month := 3, day := 2 } } == true
#guard courtMayDismiss { noticeFiled := { year := 2020, month := 3, day := 1 }, asOf := { year := 2020, month := 12, day := 31 } } == false
#guard courtMayDismiss { noticeFiled := { year := 2020, month := 3, day := 1 }, asOf := { year := 2022, month := 1, day := 1 }, heardOn := some { year := 2021, month := 3, day := 1 } } == false
#guard courtMayDismiss { noticeFiled := { year := 2020, month := 3, day := 1 }, asOf := { year := 2022, month := 1, day := 1 }, heardOn := some { year := 2021, month := 3, day := 2 } } == true
#guard courtMayDismiss { noticeFiled := { year := 2020, month := 3, day := 1 }, asOf := { year := 2020, month := 5, day := 1 }, hearingHeld := true, appellantAppeared := false, heardOn := some { year := 2020, month := 5, day := 1 } } == true
#guard courtMayDismiss { noticeFiled := { year := 2020, month := 3, day := 1 }, asOf := { year := 2020, month := 5, day := 1 }, hearingHeld := true, appellantAppeared := true, heardOn := some { year := 2020, month := 5, day := 1 } } == false
#guard courtMayDismiss { noticeFiled := { year := 2020, month := 3, day := 1 }, asOf := { year := 2020, month := 5, day := 1 }, hearingHeld := false, appellantAppeared := false } == false
#guard courtMayDismiss { noticeFiled := { year := 2020, month := 2, day := 29 }, asOf := { year := 2021, month := 2, day := 28 } } == false
#guard courtMayDismiss { noticeFiled := { year := 2020, month := 2, day := 29 }, asOf := { year := 2021, month := 3, day := 1 } } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- hearing held, appellant absent (P01): appealing party did not appear
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2020, 6, 1⟩, heardOn := some ⟨2020, 6, 1⟩, hearingHeld := true, appellantAppeared := false} == true)

-- hearing held, appellant appeared, within year (P01): appeared and heard within one year
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2020, 6, 1⟩, heardOn := some ⟨2020, 6, 1⟩, hearingHeld := true, appellantAppeared := true} == false)

-- not heard, one day before anniversary (P01): one year has not yet run
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2021, 3, 9⟩} == false)

-- not heard, day after anniversary (P01): not heard within one year
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2021, 3, 11⟩} == true)

-- not heard, long after (P01): more than one year, not heard
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2022, 1, 1⟩} == true)

-- not heard, few months (P01): within one year, no failure to appear
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2020, 9, 1⟩} == false)

-- heard after the year (P01): not heard within one year
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2021, 4, 1⟩, heardOn := some ⟨2021, 3, 12⟩, hearingHeld := true, appellantAppeared := true} == true)

-- heard well within the year (P01): heard within one year, appellant appeared
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2021, 4, 1⟩, heardOn := some ⟨2021, 3, 1⟩, hearingHeld := true, appellantAppeared := true} == false)

-- heard day before anniversary (P01): heard within one year
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2021, 6, 1⟩, heardOn := some ⟨2021, 3, 9⟩, hearingHeld := true, appellantAppeared := true} == false)

-- both grounds (P01): absent and late
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2021, 6, 1⟩, heardOn := some ⟨2021, 5, 1⟩, hearingHeld := true, appellantAppeared := false} == true)

-- no hearing, appeared flag false, within year (P01): no hearing at which to fail to appear, and within year
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2020, 5, 1⟩, hearingHeld := false, appellantAppeared := false} == false)

-- no hearing, appeared flag false, after year (P01): not heard within one year
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2021, 5, 1⟩, hearingHeld := false, appellantAppeared := false} == true)

-- absent at hearing early (P01): failure to appear is enough alone
#guard (courtMayDismiss {noticeFiled := ⟨2020, 3, 10⟩, asOf := ⟨2020, 4, 1⟩, heardOn := some ⟨2020, 4, 1⟩, hearingHeld := true, appellantAppeared := false} == true)

end CaliforniaLaw.CCP.S116_795
