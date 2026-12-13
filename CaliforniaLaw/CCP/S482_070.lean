/-!
# Code of Civil Procedure § 482.070

Status: **passed**

## The law

Stats. 2012, Ch. 484, Sec. 1 (AB 2364, 2011-12 session). In force from 2013-01-01.

**P01** (a) (1) Except as otherwise provided in this title, legal process required or permitted to be served under this title may be served personally or by mail.

**P02** (2) For purposes of this title, the term “legal process” shall refer to each and all of the writs, notices, orders, or other papers required or permitted to be
served pursuant to this title.

**P03** (b) Except as otherwise provided in this section, service of legal process under this title is governed by Article 1 (commencing with Section 684.010) and Article 2 (commencing with Section 684.110) of Chapter 4 of Division 1 of Title 9, including the provisions of Section 684.120 extending time when service is made by mail.

**P04** (c) For the purpose of subdivision (b), in Article 1 (commencing with Section 684.010) and Article 2 (commencing with Section 684.110) of Chapter 4 of Division 1 of Title 9:

**P05** (1) References to the “judgment debtor” shall be deemed references to the defendant.

**P06** (2) References to the “judgment creditor” shall be deemed references to the plaintiff.

**P07** (3) References to a “writ” shall be deemed references to a writ of attachment.

**P08** (4) References to a “notice of levy” shall be deemed references to a notice of attachment.

**P09** (d) If the defendant has not appeared in the action and legal process is required to be personally served on the defendant under this title, service shall be made in the same manner as a summons is served under Chapter 4 (commencing with Section 413.10) of Title 5.

**P10** (e) Except for service of a subpoena or other process to require the attendance of the defendant or service of a paper to bring the defendant into contempt, if the defendant has an attorney of record in the action, service shall be made on the attorney rather than on the defendant.

**P11** (f) Proof of service under this
title is governed by Article 3 (commencing with Section 684.210) of Chapter 4 of Division 1 of Title 9.
-/

/-!
## Choices made where the text is open

- If a defendant has an attorney of record but has not appeared, and personal service is required, P09 (summons manner) and P10 (serve the attorney) may both apply; the rules treat them independently. Which controls?
- Does "attorney of record" in P10 require that the defendant has appeared (P09)? Modelled as independent facts.
- Defendant has an attorney of record but has not appeared, and personal service is required on an ordinary paper: P09 (summons manner on the defendant) and P10 (serve the attorney) conflict, so it is unclear whom to serve and whether the summons manner applies.
-/

/-!
## Points a checker marked as unclear or missing

- when the defendant has an attorney of record but has not appeared and personal service is required, mustUseSummonsManner returns true even though serveOn returns attorney. The two functions answer separate questions, and the text does not say how P09 and P10 combine. Not a counterexample.
- the general service rules are not modeled: personal or mail service (P01), the Title 9 incorporation and the 684.120 mail time extension (P03-P08), and proof of service (P11).
-/

namespace CaliforniaLaw.CCP.S482_070

/-- Facts about serving legal process on a defendant under this title. -/
structure Case where
  /-- P10: the defendant has an attorney of record in the action. -/
  hasAttorneyOfRecord : Bool := false
  /-- P10: the paper is a subpoena or other process requiring the defendant's attendance, or a paper to bring the defendant into contempt. -/
  isAttendanceOrContemptProcess : Bool := false
  /-- P09: the defendant has appeared in the action. -/
  defendantAppeared : Bool := false
  /-- P09: this title requires the process to be personally served on the defendant. -/
  personalServiceRequired : Bool := false
  deriving DecidableEq, Repr

/-- Who is served. -/
inductive ServeOn where
  /-- Service is made on the attorney of record (P10). -/
  | attorney
  /-- Service is made on the defendant. -/
  | defendant
  deriving DecidableEq, Repr

/-- Whom the process must be served on (P10). Does NOT cover the manner of service, time extensions, or proof of service. -/
-- "Except for service of a subpoena or other process to require the attendance of the
-- defendant or service of a paper to bring the defendant into contempt, if the defendant
-- has an attorney of record in the action, service shall be made on the attorney rather
-- than on the defendant."
-- The "except" attaches to the whole attorney rule: for attendance/contempt papers the
-- defendant is served.
def serveOn (c : Case) : ServeOn :=
  if c.hasAttorneyOfRecord && !c.isAttendanceOrContemptProcess then ServeOn.attorney
  else ServeOn.defendant

/-- Whether service on the defendant must be made in the manner a summons is served under Chapter 4 (commencing with Section 413.10) of Title 5 (P09): defendant has not appeared and personal service is required. -/
-- "If the defendant has not appeared in the action and legal process is required to be
-- personally served on the defendant under this title, service shall be made in the same
-- manner as a summons is served under Chapter 4 ..."
def mustUseSummonsManner (c : Case) : Bool :=
  !c.defendantAppeared && c.personalServiceRequired

#guard serveOn { hasAttorneyOfRecord := true } = ServeOn.attorney
#guard serveOn { hasAttorneyOfRecord := false } = ServeOn.defendant
#guard serveOn { hasAttorneyOfRecord := true, isAttendanceOrContemptProcess := true } = ServeOn.defendant
#guard serveOn { isAttendanceOrContemptProcess := true } = ServeOn.defendant
#guard serveOn {} = ServeOn.defendant
#guard mustUseSummonsManner { personalServiceRequired := true } = true
#guard mustUseSummonsManner { personalServiceRequired := true, defendantAppeared := true } = false
#guard mustUseSummonsManner { personalServiceRequired := false } = false
#guard mustUseSummonsManner {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- attorney of record, ordinary paper (P10): served on attorney
#guard (serveOn { hasAttorneyOfRecord := true, defendantAppeared := true } == ServeOn.attorney)

-- attorney of record, attendance/contempt paper (P10): excepted from P10
#guard (serveOn { hasAttorneyOfRecord := true, isAttendanceOrContemptProcess := true, defendantAppeared := true } == ServeOn.defendant)

-- no attorney (P10): no attorney to serve
#guard (serveOn { hasAttorneyOfRecord := false, defendantAppeared := true } == ServeOn.defendant)

-- no attorney, attendance paper (P10): no attorney
#guard (serveOn { hasAttorneyOfRecord := false, isAttendanceOrContemptProcess := true } == ServeOn.defendant)

-- attorney, appeared, personal service required (P10): P10 applies; P09 not triggered since defendant appeared
#guard (serveOn { hasAttorneyOfRecord := true, defendantAppeared := true, personalServiceRequired := true } == ServeOn.attorney)

-- no attorney, not appeared (P10): no attorney
#guard (serveOn { } == ServeOn.defendant)

-- not appeared, personal service required (P09): P09
#guard (mustUseSummonsManner { defendantAppeared := false, personalServiceRequired := true } == true)

-- appeared, personal service required (P09): defendant appeared
#guard (mustUseSummonsManner { defendantAppeared := true, personalServiceRequired := true } == false)

-- not appeared, personal service not required (P09): personal service not required
#guard (mustUseSummonsManner { defendantAppeared := false, personalServiceRequired := false } == false)

-- appeared, not required (P09): neither
#guard (mustUseSummonsManner { defendantAppeared := true, personalServiceRequired := false } == false)

-- not appeared, personal, attendance paper (P09): P09 conditions met
#guard (mustUseSummonsManner { defendantAppeared := false, personalServiceRequired := true, isAttendanceOrContemptProcess := true } == true)

-- attorney, attendance paper, not appeared, personal (P09 P10): attendance paper excepted from P10
#guard (serveOn { hasAttorneyOfRecord := true, isAttendanceOrContemptProcess := true, defendantAppeared := false, personalServiceRequired := true } == ServeOn.defendant)

end CaliforniaLaw.CCP.S482_070
