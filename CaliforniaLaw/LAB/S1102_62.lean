/-!
# Labor Code § 1102.62

Status: **passed**

## The law

Stats. 2017, Ch. 460, Sec. 4 (SB 306, 2017-18 session). In force from 2018-01-01.

**P01** (a) Upon the filing of the petition for injunctive relief, the petitioner shall cause notice thereof to be served upon the person, and thereupon the court shall have jurisdiction to grant such temporary injunctive relief as the court deems just and proper.

**P02** (b) In addition to any harm resulting directly from the violation of Section 1102.5, the court shall consider the chilling effect on other employees asserting their rights under that section in determining whether temporary injunctive relief is just and proper.

**P03** (c) Appropriate injunctive relief shall be issued on a showing that reasonable cause exists to
believe a violation has occurred.

**P04** (d) The order authorizing temporary injunctive relief shall remain in effect until an administrative or judicial determination or citation has been issued or until the completion of a review pursuant to subdivision (b) of Section 98.74, whichever is longer, or at a time certain set by the court.

**P05** Thereafter, a preliminary or permanent injunction may be issued if it is shown to be just and proper.

**P06** Any temporary injunctive relief shall not prohibit an employer from disciplining or terminating an employee for conduct that is unrelated to the claim of the retaliation.

**P07** (e) Notwithstanding Section 916 of the Code of Civil Procedure, injunctive relief granted pursuant to this
section shall not be stayed pending appeal.
-/

/-!
## Choices made where the text is open

- (a) says the court "shall have jurisdiction to grant" relief it deems just and proper, while (c) says relief "shall be issued" on reasonable cause. Treated as: once petition filed, notice served and reasonable cause shown, relief must issue. A person should confirm.
- If the court sets a time certain, does it override a pending review or a later determination? The header says the time certain controls; used that way.
- "whichever is longer" read as the later of the two events, taken from the header's description.
- Is notice service a condition of the court's duty to issue relief under (c), or only of its jurisdiction under (a)? Treated as a condition.
- Does the court's consideration of chilling effect (P02) change anything in the must-issue rule? Left to the court.
- Time certain set by the court together with a determination or completed review: P04 joins them with "or" and does not say which governs when they differ.
- Completed review but no determination or citation yet: whether the order ends at the review day or continues until a determination issues ("whichever is longer").
-/

/-!
## Points a checker marked as unclear or missing

- In P04 the code lets a court-set time certain override the 'whichever is longer' rule entirely. Since the time certain is joined by 'or', reading it as an override is fair.
- P04 'whichever is longer, or at a time certain set by the court' — the code lets a court-set time certain override the determination/review end date entirely (even if earlier). The text does not say how the time certain interacts with the 'whichever is longer' rule; this is a fair reading.
- P01/P03 — the code requires petition filed AND notice served before relief must issue on reasonable cause; the text ties jurisdiction to notice ('thereupon'), so this is a fair reading.
- P02 (court must weigh chilling effect) and P07 (no stay pending appeal) are not modeled; they do not change the outputs computed.
-/

namespace CaliforniaLaw.LAB.S1102_62

/-- State of a review under Labor Code 98.74(b) (P04). -/
inductive ReviewStatus where
  /-- No such review was requested. -/
  | noReview
  /-- A review exists and is still pending. -/
  | pending
  /-- The review was completed on this day number. -/
  | completedOn (day : Nat)
  deriving DecidableEq, Repr

/-- When a temporary order ends. -/
inductive OrderEnd where
  /-- The order is still in effect and has no end day yet. -/
  | stillInEffect
  /-- The order ends on this day number (same numbering as the facts). -/
  | endsOnDay (day : Nat)
  deriving DecidableEq, Repr

/-- A petition for temporary injunctive relief under Labor Code 1102.61. Day numbers all use one shared numbering. -/
structure Case where
  /-- The petition was filed (P01). -/
  petitionFiled : Bool := false
  /-- The petitioner caused notice of the petition to be served on the person (P01). -/
  noticeServed : Bool := false
  /-- Reasonable cause exists to believe a violation has occurred (P03). -/
  reasonableCauseShown : Bool := false
  /-- Day number on which an administrative or judicial determination or citation was issued; none if not yet (P04). -/
  determinationDay : Option Nat := none
  /-- Status of a review under Labor Code 98.74(b): none, pending, or completed with its day (P04). -/
  review : ReviewStatus := ReviewStatus.noReview
  /-- Day number of a time certain set by the court for the order to end; none if not set (P04). -/
  courtTimeCertainDay : Option Nat := none
  /-- The conduct for which the employer disciplines or terminates the employee is unrelated to the retaliation claim (P06). -/
  conductUnrelatedToClaim : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the court must issue the temporary injunctive relief (petition filed, notice served, reasonable cause shown; P01, P03); else 0. Does NOT cover the court's discretion or later preliminary/permanent injunctions. -/
/- "Upon the filing of the petition ... the petitioner shall cause notice thereof to be served upon the person, and thereupon the court shall have jurisdiction ..." and "Appropriate injunctive relief shall be issued on a showing that reasonable cause exists to believe a violation has occurred." -/
def reliefMustIssue (c : Case) : Nat :=
  if c.petitionFiled && c.noticeServed && c.reasonableCauseShown then 1 else 0

/-- When the temporary order ends (P04): at the court's time certain if set; otherwise at the later of the determination/citation day and the completed review day, whichever exist; stillInEffect if a review is pending, or if no determination, completed review or time certain exists yet. -/
/- "shall remain in effect until an administrative or judicial determination or citation has been issued or until the completion of a review pursuant to subdivision (b) of Section 98.74, whichever is longer, or at a time certain set by the court."
   Reading: if a time certain is set, the order ends then. Otherwise "whichever is longer" means the order lasts until the later of the two events, so when a review was requested the order runs until BOTH the determination has issued and the review has completed. A completed review with no determination yet means the order is still in effect. If no review was requested, only the determination matters. A pending review means still in effect. -/
def orderEnd (c : Case) : OrderEnd :=
  match c.courtTimeCertainDay with
  | some d => OrderEnd.endsOnDay d
  | none =>
    match c.determinationDay, c.review with
    | some d, ReviewStatus.noReview => OrderEnd.endsOnDay d
    | some d, ReviewStatus.completedOn r => OrderEnd.endsOnDay (max d r)
    | _, _ => OrderEnd.stillInEffect

/-- 1 if the temporary relief does not prohibit the employer from disciplining or terminating the employee for the conduct (conduct unrelated to the retaliation claim, P06); else 0. -/
/- "Any temporary injunctive relief shall not prohibit an employer from disciplining or terminating an employee for conduct that is unrelated to the claim of the retaliation." -/
def employerMayDiscipline (c : Case) : Nat :=
  if c.conductUnrelatedToClaim then 1 else 0

-- Tests
#guard reliefMustIssue { petitionFiled := true, noticeServed := true, reasonableCauseShown := true } == 1
#guard reliefMustIssue { petitionFiled := true, noticeServed := false, reasonableCauseShown := true } == 0
#guard reliefMustIssue { petitionFiled := true, noticeServed := true, reasonableCauseShown := false } == 0
#guard reliefMustIssue { petitionFiled := false, noticeServed := true, reasonableCauseShown := true } == 0
#guard orderEnd { review := ReviewStatus.completedOn 7, determinationDay := none } == OrderEnd.stillInEffect
#guard orderEnd { review := ReviewStatus.completedOn 7, determinationDay := some 5 } == OrderEnd.endsOnDay 7
#guard orderEnd { review := ReviewStatus.completedOn 7, determinationDay := some 9 } == OrderEnd.endsOnDay 9
#guard orderEnd { review := ReviewStatus.completedOn 7, determinationDay := some 7 } == OrderEnd.endsOnDay 7
#guard orderEnd { review := ReviewStatus.pending, determinationDay := some 5 } == OrderEnd.stillInEffect
#guard orderEnd { determinationDay := some 5 } == OrderEnd.endsOnDay 5
#guard orderEnd {} == OrderEnd.stillInEffect
#guard orderEnd { courtTimeCertainDay := some 3, review := ReviewStatus.pending } == OrderEnd.endsOnDay 3
#guard employerMayDiscipline { conductUnrelatedToClaim := true } == 1
#guard employerMayDiscipline { conductUnrelatedToClaim := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all shown (P01 P03): shall be issued on reasonable cause
#guard (reliefMustIssue {petitionFiled := true, noticeServed := true, reasonableCauseShown := true} == 1)

-- no reasonable cause (P03): reasonable cause required
#guard (reliefMustIssue {petitionFiled := true, noticeServed := true, reasonableCauseShown := false} == 0)

-- no petition (P01): no petition filed
#guard (reliefMustIssue {petitionFiled := false, noticeServed := true, reasonableCauseShown := true} == 0)

-- notice not served (P01): jurisdiction arises on service of notice
#guard (reliefMustIssue {petitionFiled := true, noticeServed := false, reasonableCauseShown := true} == 0)

-- determination only (P04): until determination
#guard (orderEnd {determinationDay := some 30} == OrderEnd.endsOnDay 30)

-- review later (P04): whichever is longer
#guard (orderEnd {determinationDay := some 30, review := ReviewStatus.completedOn 40} == OrderEnd.endsOnDay 40)

-- review earlier (P04): whichever is longer
#guard (orderEnd {determinationDay := some 30, review := ReviewStatus.completedOn 20} == OrderEnd.endsOnDay 30)

-- same day (P04): both end day 30
#guard (orderEnd {determinationDay := some 30, review := ReviewStatus.completedOn 30} == OrderEnd.endsOnDay 30)

-- review one day later (P04): longer one
#guard (orderEnd {determinationDay := some 30, review := ReviewStatus.completedOn 31} == OrderEnd.endsOnDay 31)

-- review pending (P04): longer period not yet ended
#guard (orderEnd {determinationDay := some 30, review := ReviewStatus.pending} == OrderEnd.stillInEffect)

-- nothing yet (P04): no determination yet
#guard (orderEnd {} == OrderEnd.stillInEffect)

-- time certain only (P04): time certain set by the court
#guard (orderEnd {courtTimeCertainDay := some 50} == OrderEnd.endsOnDay 50)

-- unrelated conduct (P06): unrelated conduct not protected
#guard (employerMayDiscipline {conductUnrelatedToClaim := true} == 1)

-- related conduct (P06): exception only for unrelated conduct
#guard (employerMayDiscipline {conductUnrelatedToClaim := false} == 0)

-- audit 1 case 0 (whole section): The order lasts until the later of two events: the determination or citation, and the completion of the review. No determination or citation has been issued, so the longer of the two periods is still running and the order stays in effect even though the review finished on day 7. The other side would say the order ends on day 7 because the review is the only event that has happened. But 'whichever is longer' measures against the event that has not yet occurred, so that reading does not fit the words. No time certain was set.
#guard (orderEnd { review := ReviewStatus.completedOn 7, determinationDay := none } == OrderEnd.stillInEffect)

end CaliforniaLaw.LAB.S1102_62
