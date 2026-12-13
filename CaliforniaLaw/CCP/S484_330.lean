/-!
# Code of Civil Procedure § 484.330

Status: **passed**

## The law

Stats. 1991, Ch. 1090, Sec. 2 (AB 1484, 1991-92 session). In force from 1992-01-01.

**P01** No writ of attachment shall be issued under this article except after a hearing.

**P02** At least 15 days prior to the hearing, the defendant shall be served with both of the following:

**P03** (a) A notice of application and hearing.

**P04** (b) A copy of the application.
-/

/-!
## Points a checker marked as unclear or missing

- 'at least 15 days prior' is treated as 15 or more whole days counted back from the hearing date; the method for counting days is not stated in the section.
-/

namespace CaliforniaLaw.CCP.S484_330

/-- A request to issue a writ of attachment. -/
structure Case where
  /-- A hearing on the application has been held (P01). -/
  hearingHeld : Bool := false
  /-- Days before the hearing on which the notice of application and hearing was served on the defendant; none if never served (P02, P03). -/
  noticeServedDaysBefore : Option Nat := none
  /-- Days before the hearing on which a copy of the application was served on the defendant; none if never served (P02, P04). -/
  applicationServedDaysBefore : Option Nat := none
  deriving DecidableEq, Repr

/-- Whether this section allows the writ to be issued: true only if a hearing was held and both papers were served at least 15 days before it. Does NOT cover whether the plaintiff is entitled to the writ on the merits. -/
-- P01: "No writ of attachment shall be issued under this article except after a hearing."
-- P02: "At least 15 days prior to the hearing, the defendant shall be served with both of the
-- following: (a) A notice of application and hearing. (b) A copy of the application."
def writMayIssue (c : Case) : Bool :=
  match c.noticeServedDaysBefore, c.applicationServedDaysBefore with
  | some a, some b => c.hearingHeld && decide (15 ≤ a) && decide (15 ≤ b)
  | _, _ => false

#guard writMayIssue { hearingHeld := true, noticeServedDaysBefore := some 15, applicationServedDaysBefore := some 15 } = true
#guard writMayIssue { hearingHeld := true, noticeServedDaysBefore := some 14, applicationServedDaysBefore := some 15 } = false
#guard writMayIssue { hearingHeld := true, noticeServedDaysBefore := some 15, applicationServedDaysBefore := some 14 } = false
#guard writMayIssue { hearingHeld := true, noticeServedDaysBefore := some 16, applicationServedDaysBefore := some 30 } = true
#guard writMayIssue { hearingHeld := false, noticeServedDaysBefore := some 20, applicationServedDaysBefore := some 20 } = false
#guard writMayIssue { hearingHeld := true, noticeServedDaysBefore := none, applicationServedDaysBefore := some 20 } = false
#guard writMayIssue { hearingHeld := true, noticeServedDaysBefore := some 20, applicationServedDaysBefore := none } = false
#guard writMayIssue { hearingHeld := true, noticeServedDaysBefore := some 0, applicationServedDaysBefore := some 0 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- both served exactly 15 days before, hearing held (P01 P02 P03 P04): at least 15 days includes 15
#guard (writMayIssue {hearingHeld := true, noticeServedDaysBefore := some 15, applicationServedDaysBefore := some 15} == true)

-- both served 16 days before (P01 P02): more than 15 days
#guard (writMayIssue {hearingHeld := true, noticeServedDaysBefore := some 16, applicationServedDaysBefore := some 16} == true)

-- notice served 14 days before (P02 P03): one day short for notice
#guard (writMayIssue {hearingHeld := true, noticeServedDaysBefore := some 14, applicationServedDaysBefore := some 20} == false)

-- application served 14 days before (P02 P04): one day short for application copy
#guard (writMayIssue {hearingHeld := true, noticeServedDaysBefore := some 20, applicationServedDaysBefore := some 14} == false)

-- notice never served (P02 P03): both papers required
#guard (writMayIssue {hearingHeld := true, noticeServedDaysBefore := none, applicationServedDaysBefore := some 20} == false)

-- application never served (P02 P04): both papers required
#guard (writMayIssue {hearingHeld := true, noticeServedDaysBefore := some 20, applicationServedDaysBefore := none} == false)

-- no hearing held though papers served (P01): no writ except after a hearing
#guard (writMayIssue {hearingHeld := false, noticeServedDaysBefore := some 30, applicationServedDaysBefore := some 30} == false)

-- nothing at all (P01 P02): no hearing, nothing served
#guard (writMayIssue {} == false)

-- hearing held, nothing served (P02): service required
#guard (writMayIssue {hearingHeld := true} == false)

-- both 14 days (P02): both short
#guard (writMayIssue {hearingHeld := true, noticeServedDaysBefore := some 14, applicationServedDaysBefore := some 14} == false)

-- served 0 days before (day of hearing) (P02): far short of 15
#guard (writMayIssue {hearingHeld := true, noticeServedDaysBefore := some 0, applicationServedDaysBefore := some 0} == false)

-- notice 15, application 100 (P02 P03 P04): both at least 15
#guard (writMayIssue {hearingHeld := true, noticeServedDaysBefore := some 15, applicationServedDaysBefore := some 100} == true)

end CaliforniaLaw.CCP.S484_330
