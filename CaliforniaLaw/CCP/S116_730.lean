/-!
# Code of Civil Procedure § 116.730

Status: **passed**

## The law

Stats. 1991, Ch. 915, Sec. 21 (SB 771, 1991-92 session). In force from 1992-01-01.

**P01** (a) A defendant who did not appear at the hearing in the small claims court may file a motion to vacate the judgment with the clerk of the small claims court.

**P02** The motion shall be filed within 30 days after the clerk has mailed notice of entry of the judgment to the parties.

**P03** (b) The defendant shall appear at any hearing on the motion, or submit written justification for not appearing together with a declaration in support of the motion.

**P04** (c) Upon a showing of good cause, the court may grant the
motion to vacate the judgment.

**P05** If the plaintiff is not present, the court shall hear the motion in the plaintiff’s absence.

**P06** (d) If the motion is granted, and if all parties are present and agree, the court may hear the case without rescheduling it.

**P07** If the plaintiff is not present, the judge or clerk shall reschedule the case and give notice in accordance with Section 116.330.

**P08** (e) If the motion is denied, the defendant may appeal to the superior court only on the denial of the motion to vacate the judgment.

**P09** The defendant shall file the notice of appeal with the clerk of the small claims court within 10 days after the small claims court has mailed or delivered notice of the court’s denial of the motion to vacate the judgment.

**P10** (f) If the superior court determines that the defendant’s motion to vacate the judgment
should have been granted, the superior court may hear the claims of all parties without rescheduling the matter, provided that all parties are present and the defendant has previously complied with this article, or may order the case transferred to the small claims court for a hearing.
-/

/-!
## Choices made where the text is open

- Is a motion filed before the clerk mailed notice "within 30 days after" mailing? Modelled as not timely.
- Is the 30th day (and the 10th day for appeal) the last timely day? Modelled as yes (inclusive).
- Does the right to appeal require that the denied motion was itself valid and timely? Modelled as only requiring that the motion was denied.
- Which date counts for the appeal period when notice of denial was mailed and delivered on different days? The header gives one day.
- Good cause, hearing procedure and the superior court's powers are not modelled.
- Whether an appeal is allowed when the denied motion was itself untimely or filed by a defendant who appeared. P08 only requires denial, but the function may also check those things.
- A motion or appeal filed before the notice day: it is unclear whether that counts as "within" the period.
-/

/-!
## Points a checker marked as unclear or missing

- a motion filed before the clerk mailed notice of entry of judgment (P02), or an appeal filed before notice of denial was mailed/delivered (P09), is treated as untimely. 'Within N days after' could also be read as only a deadline, which would make early filing allowed.
- P03 (defendant must appear or submit written justification plus a declaration), P04-P07 (good cause, hearing in plaintiff's absence, rescheduling) and P10 (superior court options) are not modeled.
-/

namespace CaliforniaLaw.CCP.S116_730

/-- Facts about a small claims motion to vacate and appeal of its denial. Days are counted as a day number on one continuous calendar. -/
structure Case where
  /-- True if the defendant appeared at the small claims hearing (P01). -/
  defendantAppeared : Bool := false
  /-- Day the clerk mailed notice of entry of judgment to the parties (P02). -/
  judgmentNoticeMailedDay : Nat := 0
  /-- Day the defendant filed the motion to vacate with the small claims clerk (P01, P02). -/
  motionFiledDay : Nat := 0
  /-- True if the motion to vacate was denied (P08). -/
  motionDenied : Bool := false
  /-- Day the court mailed or delivered notice of denial (P09). -/
  denialNoticeDay : Nat := 0
  /-- Day the defendant filed the notice of appeal with the small claims clerk (P09). -/
  appealFiledDay : Nat := 0
  deriving DecidableEq, Repr

/-- True if the defendant may file a motion to vacate and did so in time: did not appear at the hearing and filed within 30 days after the clerk mailed notice of entry of judgment. Does NOT decide good cause. -/
-- "A defendant who did not appear at the hearing in the small claims court may file a motion to vacate the judgment ...
-- The motion shall be filed within 30 days after the clerk has mailed notice of entry of the judgment to the parties."
-- Reading: filing on the mailing day through mailing day + 30 is timely; filing before mailing is not.
def motionTimelyAndAllowed (c : Case) : Bool :=
  !c.defendantAppeared && c.judgmentNoticeMailedDay ≤ c.motionFiledDay && c.motionFiledDay ≤ c.judgmentNoticeMailedDay + 30

/-- True if the defendant may appeal to the superior court (only on denial of the motion to vacate) and filed notice of appeal within 10 days after the notice of denial was mailed or delivered. -/
-- "If the motion is denied, the defendant may appeal to the superior court only on the denial of the motion to vacate the
-- judgment. The defendant shall file the notice of appeal ... within 10 days after the small claims court has mailed or
-- delivered notice of the court's denial"
-- Reading: only denial is required, not re-checking the motion's own timeliness.
def appealTimelyAndAllowed (c : Case) : Bool :=
  c.motionDenied && c.denialNoticeDay ≤ c.appealFiledDay && c.appealFiledDay ≤ c.denialNoticeDay + 10

#guard motionTimelyAndAllowed { judgmentNoticeMailedDay := 100, motionFiledDay := 130 } == true
#guard motionTimelyAndAllowed { judgmentNoticeMailedDay := 100, motionFiledDay := 131 } == false
#guard motionTimelyAndAllowed { judgmentNoticeMailedDay := 100, motionFiledDay := 129 } == true
#guard motionTimelyAndAllowed { judgmentNoticeMailedDay := 100, motionFiledDay := 100 } == true
#guard motionTimelyAndAllowed { judgmentNoticeMailedDay := 100, motionFiledDay := 99 } == false
#guard motionTimelyAndAllowed { defendantAppeared := true, judgmentNoticeMailedDay := 100, motionFiledDay := 110 } == false
#guard appealTimelyAndAllowed { motionDenied := true, denialNoticeDay := 50, appealFiledDay := 60 } == true
#guard appealTimelyAndAllowed { motionDenied := true, denialNoticeDay := 50, appealFiledDay := 61 } == false
#guard appealTimelyAndAllowed { motionDenied := true, denialNoticeDay := 50, appealFiledDay := 59 } == true
#guard appealTimelyAndAllowed { motionDenied := false, denialNoticeDay := 50, appealFiledDay := 55 } == false
#guard appealTimelyAndAllowed { motionDenied := true, denialNoticeDay := 50, appealFiledDay := 49 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- motion day 30 (P01 P02): within 30 days
#guard (motionTimelyAndAllowed { judgmentNoticeMailedDay := 100, motionFiledDay := 130 } == true)

-- motion day 31 (P02): late
#guard (motionTimelyAndAllowed { judgmentNoticeMailedDay := 100, motionFiledDay := 131 } == false)

-- motion day 29 (P02): in time
#guard (motionTimelyAndAllowed { judgmentNoticeMailedDay := 100, motionFiledDay := 129 } == true)

-- motion same day as mailing (P02): within 30 days
#guard (motionTimelyAndAllowed { judgmentNoticeMailedDay := 100, motionFiledDay := 100 } == true)

-- defendant appeared (P01): only non-appearing defendant
#guard (motionTimelyAndAllowed { defendantAppeared := true, judgmentNoticeMailedDay := 100, motionFiledDay := 110 } == false)

-- appeared and late (P01 P02): both fail
#guard (motionTimelyAndAllowed { defendantAppeared := true, judgmentNoticeMailedDay := 0, motionFiledDay := 31 } == false)

-- from day 0, day 30 (P02): limit
#guard (motionTimelyAndAllowed { judgmentNoticeMailedDay := 0, motionFiledDay := 30 } == true)

-- from day 0, day 31 (P02): over limit
#guard (motionTimelyAndAllowed { judgmentNoticeMailedDay := 0, motionFiledDay := 31 } == false)

-- appeal day 10 (P08 P09): within 10 days
#guard (appealTimelyAndAllowed { motionDenied := true, denialNoticeDay := 200, appealFiledDay := 210 } == true)

-- appeal day 11 (P09): late
#guard (appealTimelyAndAllowed { motionDenied := true, denialNoticeDay := 200, appealFiledDay := 211 } == false)

-- appeal day 9 (P09): in time
#guard (appealTimelyAndAllowed { motionDenied := true, denialNoticeDay := 200, appealFiledDay := 209 } == true)

-- motion not denied (P08): appeal only on denial
#guard (appealTimelyAndAllowed { motionDenied := false, denialNoticeDay := 200, appealFiledDay := 205 } == false)

-- appeal far too late (P09): late
#guard (appealTimelyAndAllowed { motionDenied := true, denialNoticeDay := 200, appealFiledDay := 300 } == false)

-- not denied and late (P08 P09): both fail
#guard (appealTimelyAndAllowed { motionDenied := false, denialNoticeDay := 200, appealFiledDay := 250 } == false)

end CaliforniaLaw.CCP.S116_730
