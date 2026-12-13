/-!
# Labor Code § 1160.2

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Whenever it is charged that any person has engaged in or is engaging in any such unfair labor practice, the board, or any agent or agency designated by the board for such purposes, shall have power to issue and cause to be served upon such person a complaint stating the charges in that respect, and containing a notice of hearing before the board or a member thereof, or before a designated agency or agencies, at a place therein fixed, not less than five days after the serving of such complaint.

**P02** No complaint shall issue based upon any unfair labor practice occurring more than six months prior to the filing of the charge with the board and the service of a copy thereof upon the person against whom such charge is made, unless the person aggrieved thereby was prevented from filing such charge by reason of service in the armed forces, in which event the six-month period shall be computed from the day of his discharge.

**P03** Any such complaint may be amended by the member, agent, or agency conducting the hearing, or the board in its discretion, at any time prior to the issuance of an order based thereon.

**P04** The person so complained against shall have the right to file an answer to the original or amended complaint and to appear in person or otherwise and give testimony at the place and time fixed in the complaint.

**P05** In the discretion of the member, agent, or agency conducting the hearing or the board, any other person may be allowed to intervene in the proceeding and to present testimony.

**P06** Any such proceeding shall, so far as practicable, be conducted in accordance with the Evidence Code.

**P07** All proceedings shall be appropriately reported.
-/

/-!
## Choices made where the text is open

- P02: "more than six months prior to the filing ... and the service". I measured to the later of filing and service, as the header says, and let exactly six months pass. Confirm.
- Six months from a day such as the 31st: I compare the same day number and do not clamp to month length. Is a different convention wanted?
- P02: if the person was prevented by armed forces service, I allow the complaint when either the ordinary six months or the six months from discharge is met. Confirm the exception only extends time.
- P01: "not less than five days after the serving" is modelled as a fixed 5.
- Six months from a month-end day with no matching day (e.g. practice on August 31, charge on February 28 or March 1): how the six-month period is counted is not stated.
- An armed-forces case where the practice occurred after the discharge date: whether the period still runs from discharge is not settled.
-/

/-!
## Points a checker marked as unclear or missing

- P02 armed-forces exception is modelled as an added alternative (timely from the practice OR from discharge). Reading it as replacing the practice-date start entirely would only differ when the charge was timely from the practice but the discharge came later, which is a fair choice either way.
- P02 'six months' is computed as the same day-of-month six months later, without clamping (e.g. Aug 31 -> 'Feb 31'). Comparisons still come out right for real dates.
- P03-P07 (amendment before an order, right to answer and appear, discretionary intervention, Evidence Code, reporting) are not modelled. They are procedural and do not affect the computed outputs.
-/

namespace CaliforniaLaw.LAB.S1160_2

/-- A calendar date (Gregorian). -/
structure Date where
  /-- Four-digit year. -/
  year : Nat := 2000
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a charged unfair labor practice and whether a complaint may issue (P01, P02). -/
structure Case where
  /-- Date the alleged unfair labor practice occurred (P02). -/
  practiceDate : Date := {}
  /-- Date the charge was filed with the board (P02). -/
  chargeFiledDate : Date := {}
  /-- Date a copy of the charge was served on the person charged (P02). The six-month period is measured to the later of filing and service. -/
  chargeServedDate : Date := {}
  /-- True if the person aggrieved was prevented from filing the charge by reason of service in the armed forces (P02). -/
  preventedByArmedForces : Bool := false
  /-- Date of the aggrieved person's discharge from the armed forces; only meaningful if `preventedByArmedForces` (P02). The six months then run from this day. -/
  dischargeDate : Date := {}
  deriving DecidableEq, Repr

-- Sortable key for a date (day < 100, month < 100).
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

-- The same day-of-month six months later (not clamped to month length; a later
-- date in the target month still compares correctly).
def plusSixMonths (d : Date) : Date :=
  if 12 < d.month + 6 then { d with year := d.year + 1, month := d.month - 6 }
  else { d with month := d.month + 6 }

/-- Whether the board may issue a complaint on this charge, considering only the six-month limit of P02 (true = not time-barred).
Does NOT cover whether an unfair labor practice actually occurred, or hearing procedure. -/
-- "No complaint shall issue based upon any unfair labor practice occurring more than six months prior to
-- the filing of the charge with the board and the service of a copy thereof upon the person against whom
-- such charge is made, unless the person aggrieved thereby was prevented from filing such charge by reason
-- of service in the armed forces, in which event the six-month period shall be computed from the day of
-- his discharge."
-- Reading: the later of filing and service must be no more than six months after the practice
-- (exactly six months is allowed); if prevented by armed forces service, it must be no more than six
-- months after discharge. The exception only adds a way to qualify.
def complaintMayIssue (c : Case) : Bool :=
  let ref := max (dateKey c.chargeFiledDate) (dateKey c.chargeServedDate)
  decide (ref ≤ dateKey (plusSixMonths c.practiceDate))
  || (c.preventedByArmedForces && decide (ref ≤ dateKey (plusSixMonths c.dischargeDate)))

/-- Minimum number of days, after service of the complaint, at which the hearing may be set (P01). Does NOT cover anything else. -/
-- "a notice of hearing ... not less than five days after the serving of such complaint."
def minHearingNoticeDays (c : Case) : Nat :=
  let _ := c
  5

#guard complaintMayIssue { practiceDate := ⟨2020, 3, 15⟩, chargeFiledDate := ⟨2020, 9, 15⟩, chargeServedDate := ⟨2020, 9, 15⟩ } == true
#guard complaintMayIssue { practiceDate := ⟨2020, 3, 15⟩, chargeFiledDate := ⟨2020, 9, 16⟩, chargeServedDate := ⟨2020, 9, 16⟩ } == false
#guard complaintMayIssue { practiceDate := ⟨2020, 3, 15⟩, chargeFiledDate := ⟨2020, 9, 14⟩, chargeServedDate := ⟨2020, 9, 14⟩ } == true
-- service later than filing controls
#guard complaintMayIssue { practiceDate := ⟨2020, 3, 15⟩, chargeFiledDate := ⟨2020, 9, 15⟩, chargeServedDate := ⟨2020, 9, 16⟩ } == false
-- year wrap
#guard complaintMayIssue { practiceDate := ⟨2020, 8, 10⟩, chargeFiledDate := ⟨2021, 2, 10⟩, chargeServedDate := ⟨2021, 2, 10⟩ } == true
#guard complaintMayIssue { practiceDate := ⟨2020, 8, 10⟩, chargeFiledDate := ⟨2021, 2, 11⟩, chargeServedDate := ⟨2021, 2, 11⟩ } == false
-- armed forces: six months from discharge
#guard complaintMayIssue { practiceDate := ⟨2019, 1, 1⟩, chargeFiledDate := ⟨2020, 9, 15⟩, chargeServedDate := ⟨2020, 9, 15⟩, preventedByArmedForces := true, dischargeDate := ⟨2020, 3, 15⟩ } == true
#guard complaintMayIssue { practiceDate := ⟨2019, 1, 1⟩, chargeFiledDate := ⟨2020, 9, 16⟩, chargeServedDate := ⟨2020, 9, 16⟩, preventedByArmedForces := true, dischargeDate := ⟨2020, 3, 15⟩ } == false
-- discharge date ignored when not prevented
#guard complaintMayIssue { practiceDate := ⟨2019, 1, 1⟩, chargeFiledDate := ⟨2020, 9, 15⟩, chargeServedDate := ⟨2020, 9, 15⟩, dischargeDate := ⟨2020, 3, 15⟩ } == false
#guard minHearingNoticeDays {} == 5

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly six months (P02): not more than six months prior
#guard (complaintMayIssue {practiceDate := {year := 2020, month := 1, day := 15}, chargeFiledDate := {year := 2020, month := 7, day := 15}, chargeServedDate := {year := 2020, month := 7, day := 15}} == true)

-- six months and one day (P02): more than six months prior
#guard (complaintMayIssue {practiceDate := {year := 2020, month := 1, day := 15}, chargeFiledDate := {year := 2020, month := 7, day := 16}, chargeServedDate := {year := 2020, month := 7, day := 16}} == false)

-- six months less one day (P02): within six months
#guard (complaintMayIssue {practiceDate := {year := 2020, month := 1, day := 15}, chargeFiledDate := {year := 2020, month := 7, day := 14}, chargeServedDate := {year := 2020, month := 7, day := 14}} == true)

-- filed in time, served late (P02): both filing and service must be within six months
#guard (complaintMayIssue {practiceDate := {year := 2020, month := 1, day := 15}, chargeFiledDate := {year := 2020, month := 7, day := 10}, chargeServedDate := {year := 2020, month := 7, day := 16}} == false)

-- served in time, filed late (P02): both filing and service must be within six months
#guard (complaintMayIssue {practiceDate := {year := 2020, month := 1, day := 15}, chargeFiledDate := {year := 2020, month := 7, day := 16}, chargeServedDate := {year := 2020, month := 7, day := 10}} == false)

-- prompt charge (P02): well within six months
#guard (complaintMayIssue {practiceDate := {year := 2020, month := 1, day := 15}, chargeFiledDate := {year := 2020, month := 3, day := 1}, chargeServedDate := {year := 2020, month := 3, day := 5}} == true)

-- across year end, exactly six months (P02): not more than six months
#guard (complaintMayIssue {practiceDate := {year := 2020, month := 9, day := 10}, chargeFiledDate := {year := 2021, month := 3, day := 10}, chargeServedDate := {year := 2021, month := 3, day := 10}} == true)

-- across year end, one day over (P02): more than six months
#guard (complaintMayIssue {practiceDate := {year := 2020, month := 9, day := 10}, chargeFiledDate := {year := 2021, month := 3, day := 11}, chargeServedDate := {year := 2021, month := 3, day := 11}} == false)

-- armed forces, six months from discharge (P02): period computed from day of discharge
#guard (complaintMayIssue {practiceDate := {year := 2019, month := 1, day := 1}, chargeFiledDate := {year := 2021, month := 9, day := 10}, chargeServedDate := {year := 2021, month := 9, day := 10}, preventedByArmedForces := true, dischargeDate := {year := 2021, month := 3, day := 10}} == true)

-- armed forces, one day over (P02): more than six months after discharge
#guard (complaintMayIssue {practiceDate := {year := 2019, month := 1, day := 1}, chargeFiledDate := {year := 2021, month := 9, day := 11}, chargeServedDate := {year := 2021, month := 9, day := 11}, preventedByArmedForces := true, dischargeDate := {year := 2021, month := 3, day := 10}} == false)

-- armed forces, one day under (P02): within six months of discharge
#guard (complaintMayIssue {practiceDate := {year := 2019, month := 1, day := 1}, chargeFiledDate := {year := 2021, month := 9, day := 9}, chargeServedDate := {year := 2021, month := 9, day := 9}, preventedByArmedForces := true, dischargeDate := {year := 2021, month := 3, day := 10}} == true)

-- discharge date but not prevented (P02): extension only if prevented by armed forces service
#guard (complaintMayIssue {practiceDate := {year := 2019, month := 1, day := 1}, chargeFiledDate := {year := 2021, month := 9, day := 1}, chargeServedDate := {year := 2021, month := 9, day := 1}, dischargeDate := {year := 2021, month := 3, day := 10}} == false)

-- hearing notice (P01): not less than five days after service
#guard (minHearingNoticeDays {} == 5)

-- hearing notice, armed forces case (P01): five days regardless
#guard (minHearingNoticeDays {preventedByArmedForces := true} == 5)

end CaliforniaLaw.LAB.S1160_2
