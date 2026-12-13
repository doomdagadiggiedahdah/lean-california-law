/-!
# Code of Civil Procedure § 391.8

Status: **passed**

## The law

Stats. 2011, Ch. 49, Sec. 2 (SB 731, 2011-12 session). In force from 2012-01-01.

**P01** (a) A vexatious litigant subject to a prefiling order under Section 391.7 may file an application to vacate the prefiling order and remove his or her name from the Judicial Council’s list of vexatious litigants subject to prefiling orders.

**P02** The application shall be filed in the court that entered the prefiling order, either in the action in which the prefiling order was entered or in conjunction with a request to the presiding justice or presiding judge to file new
litigation under Section 391.7.

**P03** The application shall be made before the justice or judge who entered the order, if that justice or judge is available.

**P04** If that justice or judge who entered the order is not available, the application shall be made before the presiding justice or presiding judge, or his or her designee.

**P05** (b) A vexatious litigant whose application under subdivision (a) was denied shall not be permitted to file another application on or before 12 months has elapsed after the date of the denial of the previous application.

**P06** (c) A court may vacate a prefiling order and order removal of a vexatious litigant’s name from the Judicial Council’s list of vexatious litigants subject to prefiling orders upon a showing of a material change in the facts upon which the order was granted and that the ends of justice would be served by vacating the order.
-/

/-!
## Choices made where the text is open

- P05: "on or before 12 months has elapsed" is awkward. I read it as: filing is barred through the same calendar date one year after the denial, and allowed from the next day. A person should confirm, including for a denial on Feb 29.
- P02: the application may be filed in the action or with a request to file new litigation; the header does not distinguish these, so both are allowed.
- P03/P04: "available" is taken as given by the header fact.
- P06: "may vacate" is permission only; the rule does not say the court must vacate.
- Denial on February 29 (or on a day that does not exist 12 months later): the date "12 months after" the denial is not fixed by the text.
- Whether courtMayVacate requires that the person is subject to a prefiling order or that the application was properly filed; P06 states only the two showings.
-/

/-!
## Points a checker marked as unclear or missing

- for a denial on February 29, plusTwelveMonths gives the non-existent date Feb 29 of the next year, so a filing on Feb 29-equivalent/Mar 1 is allowed from Mar 1. Whether 12 months 'has elapsed' on Feb 28 or Mar 1 is a calendar convention the section does not settle.
- P02 also requires filing either in the original action or together with a request to file new litigation under 391.7; filedInEnteringCourt covers only the court, not which proceeding. Dates are not validated (e.g. month 13).
-/

namespace CaliforniaLaw.CCP.S391_8

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Who must hear the application (P03, P04). -/
inductive Hearer where
  /-- The justice or judge who entered the prefiling order (P03). -/
  | enteringJudge
  /-- The presiding justice or presiding judge, or that person's designee (P04). -/
  | presidingOrDesignee
  deriving DecidableEq, Repr

/-- Facts about an application to vacate a prefiling order (CCP 391.8). -/
structure Case where
  /-- P01: the applicant is a vexatious litigant subject to a prefiling order under Section 391.7. -/
  subjectToPrefilingOrder : Bool := true
  /-- P02: the application is filed in the court that entered the prefiling order. -/
  filedInEnteringCourt : Bool := true
  /-- P05: date of denial of the applicant's previous application, if any. -/
  previousDenialDate : Option Date := none
  /-- P05: date the new application is filed. -/
  applicationDate : Date := {}
  /-- P03, P04: the justice or judge who entered the order is available. -/
  enteringJudgeAvailable : Bool := true
  /-- P06: there is a showing of a material change in the facts upon which the order was granted. -/
  materialChangeShown : Bool := false
  /-- P06: the ends of justice would be served by vacating the order. -/
  endsOfJusticeServed : Bool := false
  deriving DecidableEq, Repr

/-- Helper: a date as a comparable number. -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Helper: the date 12 months after a date (same month and day, next year). -/
def plusTwelveMonths (d : Date) : Date := { d with year := d.year + 1 }

/-- Whether the application may be filed (P01, P02, P05): the person is subject to a prefiling order, it is filed in the entering court, and if a previous application was denied, the filing date is later than the date 12 months after the denial date. Does NOT cover whether it will be granted. -/
/- P01: "A vexatious litigant subject to a prefiling order under Section 391.7 may file an
   application ..."
   P02: "The application shall be filed in the court that entered the prefiling order".
   P05: "shall not be permitted to file another application on or before 12 months has
   elapsed after the date of the denial of the previous application." -/
def mayFileApplication (c : Case) : Bool :=
  c.subjectToPrefilingOrder && c.filedInEnteringCourt &&
  (match c.previousDenialDate with
   | none => true
   | some d => decide (dateKey c.applicationDate > dateKey (plusTwelveMonths d)))

/-- Who must hear the application (P03, P04): the entering judge if available, else the presiding justice or judge or designee. -/
/- P03: "before the justice or judge who entered the order, if that justice or judge is
   available." P04: "If ... not available, ... before the presiding justice or presiding
   judge, or his or her designee." -/
def whoHears (c : Case) : Hearer :=
  if c.enteringJudgeAvailable then Hearer.enteringJudge else Hearer.presidingOrDesignee

/-- Whether the court may vacate the prefiling order and remove the name from the list (P06): a material change in facts is shown and the ends of justice would be served. "May" means permitted, not required. -/
/- P06: "upon a showing of a material change in the facts upon which the order was granted
   and that the ends of justice would be served by vacating the order." Both are needed. -/
def courtMayVacate (c : Case) : Bool :=
  c.materialChangeShown && c.endsOfJusticeServed

#guard mayFileApplication {} == true
#guard mayFileApplication { subjectToPrefilingOrder := false } == false
#guard mayFileApplication { filedInEnteringCourt := false } == false
#guard mayFileApplication { previousDenialDate := some { year := 2020, month := 3, day := 15 }, applicationDate := { year := 2021, month := 3, day := 15 } } == false
#guard mayFileApplication { previousDenialDate := some { year := 2020, month := 3, day := 15 }, applicationDate := { year := 2021, month := 3, day := 16 } } == true
#guard mayFileApplication { previousDenialDate := some { year := 2020, month := 3, day := 15 }, applicationDate := { year := 2021, month := 3, day := 14 } } == false
#guard mayFileApplication { previousDenialDate := some { year := 2020, month := 12, day := 31 }, applicationDate := { year := 2022, month := 1, day := 1 } } == true
#guard whoHears { enteringJudgeAvailable := true } == Hearer.enteringJudge
#guard whoHears { enteringJudgeAvailable := false } == Hearer.presidingOrDesignee
#guard courtMayVacate { materialChangeShown := true, endsOfJusticeServed := true } == true
#guard courtMayVacate { materialChangeShown := true, endsOfJusticeServed := false } == false
#guard courtMayVacate { materialChangeShown := false, endsOfJusticeServed := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- first application, all proper (P01 P02): subject to order, filed in entering court, no prior denial
#guard (mayFileApplication {applicationDate := {year := 2021, month := 5, day := 1}} == true)

-- not subject to prefiling order (P01): only a vexatious litigant subject to a prefiling order may apply
#guard (mayFileApplication {subjectToPrefilingOrder := false, applicationDate := {year := 2021, month := 5, day := 1}} == false)

-- filed in wrong court (P02): must be filed in the court that entered the order
#guard (mayFileApplication {filedInEnteringCourt := false, applicationDate := {year := 2021, month := 5, day := 1}} == false)

-- exactly 12 months after denial (P05): barred on or before 12 months has elapsed
#guard (mayFileApplication {previousDenialDate := some {year := 2020, month := 3, day := 15}, applicationDate := {year := 2021, month := 3, day := 15}} == false)

-- one day before 12 months (P05): before 12 months elapsed
#guard (mayFileApplication {previousDenialDate := some {year := 2020, month := 3, day := 15}, applicationDate := {year := 2021, month := 3, day := 14}} == false)

-- one day after 12 months (P05): after 12 months has elapsed
#guard (mayFileApplication {previousDenialDate := some {year := 2020, month := 3, day := 15}, applicationDate := {year := 2021, month := 3, day := 16}} == true)

-- one month after denial (P05): well within 12 months
#guard (mayFileApplication {previousDenialDate := some {year := 2020, month := 3, day := 15}, applicationDate := {year := 2020, month := 4, day := 15}} == false)

-- two years after denial (P05): more than 12 months
#guard (mayFileApplication {previousDenialDate := some {year := 2020, month := 3, day := 15}, applicationDate := {year := 2022, month := 3, day := 15}} == true)

-- after 12 months but wrong court (P02 P05): court requirement still applies
#guard (mayFileApplication {filedInEnteringCourt := false, previousDenialDate := some {year := 2020, month := 3, day := 15}, applicationDate := {year := 2021, month := 3, day := 16}} == false)

-- after 12 months but not subject to order (P01 P05): must be subject to order
#guard (mayFileApplication {subjectToPrefilingOrder := false, previousDenialDate := some {year := 2020, month := 3, day := 15}, applicationDate := {year := 2021, month := 3, day := 16}} == false)

-- year boundary, exactly 12 months (P05): on the 12-month date is barred
#guard (mayFileApplication {previousDenialDate := some {year := 2020, month := 12, day := 31}, applicationDate := {year := 2021, month := 12, day := 31}} == false)

-- year boundary, day after 12 months (P05): after 12 months
#guard (mayFileApplication {previousDenialDate := some {year := 2020, month := 12, day := 31}, applicationDate := {year := 2022, month := 1, day := 1}} == true)

-- entering judge available (P03): before the judge who entered the order if available
#guard (decide (whoHears {} = Hearer.enteringJudge))

-- entering judge unavailable (P04): presiding judge or designee
#guard (decide (whoHears {enteringJudgeAvailable := false} = Hearer.presidingOrDesignee))

-- available, with vacate showings (P03 P06): availability decides
#guard (decide (whoHears {materialChangeShown := true, endsOfJusticeServed := true} = Hearer.enteringJudge))

-- both showings (P06): both conditions met
#guard (courtMayVacate {materialChangeShown := true, endsOfJusticeServed := true} == true)

-- material change only (P06): ends of justice also required
#guard (courtMayVacate {materialChangeShown := true} == false)

-- ends of justice only (P06): material change also required
#guard (courtMayVacate {endsOfJusticeServed := true} == false)

-- neither showing (P06): no showing
#guard (courtMayVacate {} == false)

end CaliforniaLaw.CCP.S391_8
