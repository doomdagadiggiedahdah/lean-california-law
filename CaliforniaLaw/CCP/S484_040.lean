/-!
# Code of Civil Procedure § 484.040

Status: **passed**

## The law

Stats. 1989, Ch. 693, Sec. 2 (SB 859, 1989-90 session). In force from 1990-01-01.

**P01** No order or writ shall be issued under this article except after a hearing.

**P02** At the times prescribed by subdivision (b) of Section 1005, the defendant shall be served with all of the following:

**P03** (a) A copy of the summons and complaint.

**P04** (b) A notice of application and hearing.

**P05** (c) A copy of the application and of any affidavit in support of the application.
-/

/-!
## Choices made where the text is open

- P02 "at the times prescribed by subdivision (b) of Section 1005": the times are in another section. I take the single header flag servedAtTimesPrescribed as covering all three items.
- P01 requires a hearing but says nothing about when it must happen relative to service; I only require that it was held.
- P05 "any affidavit": if there is no supporting affidavit, I treat service of the application alone as enough (header field servedApplicationAndAffidavit).
-/

/-!
## Points a checker marked as unclear or missing

- P01 makes only the hearing an express bar to issuing the order or writ. P02 states the service duty separately. The code folds proper service into mayIssueOrder. That is a reasonable reading, because service of notice is what makes the hearing valid, but the text does not say it outright.
- servedApplicationAndAffidavit is one flag. If no supporting affidavit exists, the user must set it true when the application alone is served. 'Any affidavit' imposes no duty when there are none.
-/

namespace CaliforniaLaw.CCP.S484_040

/-- Facts about an attachment order or writ (CCP 484.040). -/
structure Case where
  /-- A hearing has been held before the order or writ is issued (P01). -/
  hearingHeld : Bool := false
  /-- The defendant was served with a copy of the summons and complaint (P03). -/
  servedSummonsAndComplaint : Bool := false
  /-- The defendant was served with a notice of application and hearing (P04). -/
  servedNoticeOfApplicationAndHearing : Bool := false
  /-- The defendant was served with a copy of the application and any supporting affidavit (P05). -/
  servedApplicationAndAffidavit : Bool := false
  /-- All of the above service was made at the times prescribed by Section 1005(b) (P02). -/
  servedAtTimesPrescribed : Bool := false
  deriving DecidableEq, Repr

-- P01: "No order or writ shall be issued under this article except after a hearing."
-- P02: "At the times prescribed by subdivision (b) of Section 1005, the defendant shall be served
-- with all of the following: (a) A copy of the summons and complaint. (b) A notice of application
-- and hearing. (c) A copy of the application and of any affidavit in support of the application."
/-- Whether an order or writ under this article may be issued: a hearing was held and the defendant was served with all three items at the prescribed times (P01-P05). Does NOT cover other requirements for issuing the order. -/
def mayIssueOrder (c : Case) : Bool :=
  c.hearingHeld && c.servedSummonsAndComplaint && c.servedNoticeOfApplicationAndHearing
    && c.servedApplicationAndAffidavit && c.servedAtTimesPrescribed

def allDone : Case :=
  { hearingHeld := true, servedSummonsAndComplaint := true,
    servedNoticeOfApplicationAndHearing := true, servedApplicationAndAffidavit := true,
    servedAtTimesPrescribed := true }

#guard mayIssueOrder allDone = true
#guard mayIssueOrder {} = false
#guard mayIssueOrder { allDone with hearingHeld := false } = false
#guard mayIssueOrder { allDone with servedSummonsAndComplaint := false } = false
#guard mayIssueOrder { allDone with servedNoticeOfApplicationAndHearing := false } = false
#guard mayIssueOrder { allDone with servedApplicationAndAffidavit := false } = false
#guard mayIssueOrder { allDone with servedAtTimesPrescribed := false } = false
#guard mayIssueOrder { hearingHeld := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met (P01 P02 P03 P04 P05): hearing held and all three items served on time
#guard (mayIssueOrder {hearingHeld := true, servedSummonsAndComplaint := true, servedNoticeOfApplicationAndHearing := true, servedApplicationAndAffidavit := true, servedAtTimesPrescribed := true} == true)

-- no hearing (P01): no order except after a hearing
#guard (mayIssueOrder {hearingHeld := false, servedSummonsAndComplaint := true, servedNoticeOfApplicationAndHearing := true, servedApplicationAndAffidavit := true, servedAtTimesPrescribed := true} == false)

-- no summons and complaint (P02 P03): summons and complaint required
#guard (mayIssueOrder {hearingHeld := true, servedSummonsAndComplaint := false, servedNoticeOfApplicationAndHearing := true, servedApplicationAndAffidavit := true, servedAtTimesPrescribed := true} == false)

-- no notice of hearing (P02 P04): notice of application and hearing required
#guard (mayIssueOrder {hearingHeld := true, servedSummonsAndComplaint := true, servedNoticeOfApplicationAndHearing := false, servedApplicationAndAffidavit := true, servedAtTimesPrescribed := true} == false)

-- no application copy (P02 P05): application and affidavits required
#guard (mayIssueOrder {hearingHeld := true, servedSummonsAndComplaint := true, servedNoticeOfApplicationAndHearing := true, servedApplicationAndAffidavit := false, servedAtTimesPrescribed := true} == false)

-- served late (P02): service must be at 1005(b) times
#guard (mayIssueOrder {hearingHeld := true, servedSummonsAndComplaint := true, servedNoticeOfApplicationAndHearing := true, servedApplicationAndAffidavit := true, servedAtTimesPrescribed := false} == false)

-- nothing (P01 P02): nothing done
#guard (mayIssueOrder {} == false)

-- hearing only (P01 P02): no service
#guard (mayIssueOrder {hearingHeld := true} == false)

-- service only, no hearing (P01 P02): hearing required
#guard (mayIssueOrder {servedSummonsAndComplaint := true, servedNoticeOfApplicationAndHearing := true, servedApplicationAndAffidavit := true, servedAtTimesPrescribed := true} == false)

-- hearing and timely but only summons (P02 P04 P05): must serve all of the items
#guard (mayIssueOrder {hearingHeld := true, servedSummonsAndComplaint := true, servedAtTimesPrescribed := true} == false)

-- hearing, timely flag, nothing served (P02): none of the items served
#guard (mayIssueOrder {hearingHeld := true, servedAtTimesPrescribed := true} == false)

-- two items missing (P03 P05): summons and application missing
#guard (mayIssueOrder {hearingHeld := true, servedNoticeOfApplicationAndHearing := true, servedAtTimesPrescribed := true} == false)

-- all served but late and no hearing (P01 P02): no hearing and not timely
#guard (mayIssueOrder {servedSummonsAndComplaint := true, servedNoticeOfApplicationAndHearing := true, servedApplicationAndAffidavit := true} == false)

end CaliforniaLaw.CCP.S484_040
