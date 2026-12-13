/-!
# Code of Civil Procedure § 116.720

Status: **passed**

## The law

Stats. 1991, Ch. 915, Sec. 20 (SB 771, 1991-92 session). In force from 1992-01-01.

**P01** (a) A plaintiff who did not appear at the hearing in the small claims court may file a motion to vacate the judgment with the clerk of the small claims court.

**P02** The motion shall be filed within 30 days after the clerk has mailed notice of entry of the judgment to the parties.

**P03** (b) The clerk shall schedule the hearing on the motion to vacate for a date no earlier than 10 days after the clerk has mailed written notice of the date, time, and place of the hearing to the parties.

**P04** (c) Upon a showing of
good cause, the small claims court may grant the motion.

**P05** If the defendant is not present, the court shall hear the motion in the defendant’s absence.

**P06** (d) If the motion is granted, and if all parties are present and agree, the court may hear the case without rescheduling it.

**P07** If the defendant is not present, the judge or clerk shall reschedule the case and give notice in accordance with Section 116.330.
-/

/-!
## Choices made where the text is open

- P02: "within 30 days after the clerk has mailed notice" is read as inclusive: day 30 is in time, day 31 is late.
- P03: "no earlier than 10 days after" is read as 10 or more days; exactly 10 is allowed.
- P04: "may grant" is discretion; courtMayGrant is true when the motion is timely and good cause is shown, which permits but does not require a grant.
- P06: mayHearWithoutRescheduling requires that the motion was granted, all parties are present, and all agree. The text does not say whether the agreement must be to hearing the case at once; I assumed so, matching the header.
- Header: no fact says whether the clerk actually mailed the notice or the hearing notice; the day counts are assumed to run from a valid mailing.
- Whether mayHearWithoutRescheduling should also re-check timeliness or good cause when motionGranted is already true.
-/

/-!
## Points a checker marked as unclear or missing

- P05 (hearing in the defendant's absence) and P07 (rescheduling with notice under 116.330 when the defendant is absent) are not modeled.
-/

namespace CaliforniaLaw.CCP.S116_720

/-- Facts about a small claims judgment and a motion to vacate it. -/
structure Case where
  /-- P01: the moving party is a plaintiff who did not appear at the small claims hearing. -/
  plaintiffDidNotAppear : Bool := false
  /-- P02: whole days from the clerk mailing notice of entry of judgment to the parties until the motion was filed with the clerk. -/
  daysFromNoticeToFiling : Nat := 0
  /-- P03: whole days from the clerk mailing written notice of the motion hearing (date, time, place) to the scheduled hearing date. -/
  daysFromHearingNoticeToHearing : Nat := 0
  /-- P04: the court finds a showing of good cause. -/
  goodCauseShown : Bool := false
  /-- P06: the motion was granted. -/
  motionGranted : Bool := false
  /-- P06: all parties are present at the time. -/
  allPartiesPresent : Bool := false
  /-- P06: all parties agree to hear the case without rescheduling. -/
  allPartiesAgree : Bool := false
  deriving DecidableEq, Repr

/-- True when the plaintiff may file a motion to vacate on time (P01, P02): plaintiff did not appear and filed within 30 days of the mailing. Does not cover the merits. -/
/- P01: "A plaintiff who did not appear at the hearing in the small claims court may file a motion to
   vacate the judgment".
   P02: "The motion shall be filed within 30 days after the clerk has mailed notice of entry of the
   judgment to the parties." -/
def motionTimely (c : Case) : Bool :=
  c.plaintiffDidNotAppear && decide (c.daysFromNoticeToFiling ≤ 30)

/-- True when the clerk's hearing date for the motion is allowed (P03): at least 10 days after mailing notice. -/
/- P03: "The clerk shall schedule the hearing on the motion to vacate for a date no earlier than 10 days
   after the clerk has mailed written notice of the date, time, and place of the hearing". -/
def hearingDateValid (c : Case) : Bool :=
  decide (10 ≤ c.daysFromHearingNoticeToHearing)

/-- True when the court may grant the motion (P04): timely motion and good cause shown. Court discretion; true means permitted, not required. -/
/- P04: "Upon a showing of good cause, the small claims court may grant the motion." -/
def courtMayGrant (c : Case) : Bool :=
  motionTimely c && c.goodCauseShown

/-- True when, after a granted motion, the court may hear the case without rescheduling (P06). Does not cover the rescheduling notice under Section 116.330. -/
/- P06: "If the motion is granted, and if all parties are present and agree, the court may hear the case
   without rescheduling it." -/
def mayHearWithoutRescheduling (c : Case) : Bool :=
  c.motionGranted && c.allPartiesPresent && c.allPartiesAgree

#guard motionTimely { plaintiffDidNotAppear := true, daysFromNoticeToFiling := 30 } == true
#guard motionTimely { plaintiffDidNotAppear := true, daysFromNoticeToFiling := 31 } == false
#guard motionTimely { plaintiffDidNotAppear := true, daysFromNoticeToFiling := 29 } == true
#guard motionTimely { plaintiffDidNotAppear := false, daysFromNoticeToFiling := 5 } == false
#guard hearingDateValid { daysFromHearingNoticeToHearing := 10 } == true
#guard hearingDateValid { daysFromHearingNoticeToHearing := 9 } == false
#guard hearingDateValid { daysFromHearingNoticeToHearing := 11 } == true
#guard courtMayGrant { plaintiffDidNotAppear := true, daysFromNoticeToFiling := 30, goodCauseShown := true } == true
#guard courtMayGrant { plaintiffDidNotAppear := true, daysFromNoticeToFiling := 30, goodCauseShown := false } == false
#guard courtMayGrant { plaintiffDidNotAppear := true, daysFromNoticeToFiling := 31, goodCauseShown := true } == false
#guard mayHearWithoutRescheduling { motionGranted := true, allPartiesPresent := true, allPartiesAgree := true } == true
#guard mayHearWithoutRescheduling { motionGranted := true, allPartiesPresent := true, allPartiesAgree := false } == false
#guard mayHearWithoutRescheduling { motionGranted := true, allPartiesPresent := false, allPartiesAgree := true } == false
#guard mayHearWithoutRescheduling { motionGranted := false, allPartiesPresent := true, allPartiesAgree := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- filed day 30 (P01 P02): within 30 days
#guard (motionTimely {plaintiffDidNotAppear := true, daysFromNoticeToFiling := 30} == true)

-- filed day 31 (P02): late
#guard (motionTimely {plaintiffDidNotAppear := true, daysFromNoticeToFiling := 31} == false)

-- filed day 29 (P02): within 30 days
#guard (motionTimely {plaintiffDidNotAppear := true, daysFromNoticeToFiling := 29} == true)

-- filed day 0 (P02): within 30 days
#guard (motionTimely {plaintiffDidNotAppear := true, daysFromNoticeToFiling := 0} == true)

-- plaintiff appeared (P01): only a non-appearing plaintiff
#guard (motionTimely {plaintiffDidNotAppear := false, daysFromNoticeToFiling := 10} == false)

-- hearing 10 days after notice (P03): no earlier than 10 days
#guard (hearingDateValid {daysFromHearingNoticeToHearing := 10} == true)

-- hearing 9 days (P03): too early
#guard (hearingDateValid {daysFromHearingNoticeToHearing := 9} == false)

-- hearing 11 days (P03): after 10 days
#guard (hearingDateValid {daysFromHearingNoticeToHearing := 11} == true)

-- may grant with good cause (P04): timely and good cause
#guard (courtMayGrant {plaintiffDidNotAppear := true, daysFromNoticeToFiling := 20, goodCauseShown := true} == true)

-- no good cause (P04): needs good cause
#guard (courtMayGrant {plaintiffDidNotAppear := true, daysFromNoticeToFiling := 20, goodCauseShown := false} == false)

-- late with good cause (P02 P04): motion untimely
#guard (courtMayGrant {plaintiffDidNotAppear := true, daysFromNoticeToFiling := 31, goodCauseShown := true} == false)

-- day 30 with good cause (P02 P04): timely, good cause
#guard (courtMayGrant {plaintiffDidNotAppear := true, daysFromNoticeToFiling := 30, goodCauseShown := true} == true)

-- hear now, all present and agree (P06): granted, present, agree
#guard (mayHearWithoutRescheduling {plaintiffDidNotAppear := true, daysFromNoticeToFiling := 20, goodCauseShown := true, motionGranted := true, allPartiesPresent := true, allPartiesAgree := true} == true)

-- not all agree (P06): all must agree
#guard (mayHearWithoutRescheduling {plaintiffDidNotAppear := true, daysFromNoticeToFiling := 20, goodCauseShown := true, motionGranted := true, allPartiesPresent := true, allPartiesAgree := false} == false)

-- not all present (P06 P07): all must be present
#guard (mayHearWithoutRescheduling {plaintiffDidNotAppear := true, daysFromNoticeToFiling := 20, goodCauseShown := true, motionGranted := true, allPartiesPresent := false, allPartiesAgree := true} == false)

-- motion not granted (P06): only if granted
#guard (mayHearWithoutRescheduling {plaintiffDidNotAppear := true, daysFromNoticeToFiling := 20, goodCauseShown := true, motionGranted := false, allPartiesPresent := true, allPartiesAgree := true} == false)

end CaliforniaLaw.CCP.S116_720
