/-!
# Code of Civil Procedure § 473.1

Status: **passed**

## The law

Stats. 1993, Ch. 589, Sec. 25 (AB 2211, 1993-94 session). In force from 1994-01-01.

**P01** The court may, upon such terms as may be just, relieve a party from a judgment, order, or other proceeding taken against him or her, including dismissal of an action pursuant to Section 581 or Chapter 1.5 (commencing with Section 583.110) of Title 8, where a court of this state has assumed jurisdiction, pursuant to Section 6180 or 6190 of the Business and Professions Code, over the law practice of the attorney for the party and the judgment, order or other proceeding was taken against the party after the application for the court to assume jurisdiction over the
practice was filed.

**P02** Application for this relief shall be made within a reasonable period of time, in no case exceeding six months, after the court takes jurisdiction over the practice.

**P03** However, in the case of a judgment, order, or other proceeding determining the ownership or right to possession of real or personal property, without extending the six-month period, when a notice in writing is personally served within the state both upon the party against whom the judgment, order, or other proceeding has been taken, and upon the attorney appointed pursuant to Section 6180.5 of the Business and Professions Code to act under the court’s direction, notifying the party and the appointed attorney that the order, judgment, or other proceeding was taken against him or her and that any rights the party has to apply for relief under the provisions of the section shall expire 90 days after service of notice, then application for relief must be made within 90 days after service of the notice upon the defaulting party or
the attorney appointed to act under the court’s direction pursuant to Section 6180.5 of the Business and Professions Code, whichever service is later.

**P04** No affidavit or declaration of merits shall be required of the moving party.
-/

/-!
## Choices made where the text is open

- "Upon such terms as may be just" and "may relieve" leave the grant and its terms to the court; the model only says whether the court may relieve, not that it will.
- "Reasonable period of time" is left to the court; the model uses the header fact withinReasonableTime.
- Six months is counted to the same day of the month six months later, or the last day of a shorter month (for example 31 August to 28 February). Please confirm.
- The 90-day notice limit is read as shortening the period only (the six-month cap still applies, "without extending the six-month period"), and it applies only if the proceeding decides ownership or possession of property and both service dates are given. If notice is said to be served on both but a date is missing, only the six-month limit is applied.
- Whether an application made before the court took jurisdiction is timely is not addressed; the model does not set a lower bound.
- Header may be missing a fact: whether the notice stated the 90-day expiry correctly (it is folded into noticeServedOnBoth).
- How "six months" is counted from a jurisdiction date at a month end (e.g. Aug 31 to Feb 28/29).
- Whether the separate "reasonable period" requirement still applies in the P03 90-day property case.
- Application dated before the court took jurisdiction.
-/

/-!
## Points a checker marked as unclear or missing

- 'six months' is computed calendar-wise with clamping to the last day of the month (e.g. Aug 31 -> Feb 28). That is a fair reading.
- if noticeServedOnBoth is true but a service date is missing, the 90-day limit is silently skipped. The facts allow this inconsistent state.
- the notice's required content and its personal, in-state service are folded into the single Boolean noticeServedOnBoth.
-/

namespace CaliforniaLaw.CCP.S473_1

/-- A calendar date (year, month 1-12, day 1-31). -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one party seeking relief from a judgment, order or proceeding (P01-P04). -/
structure Case where
  /-- A court of this state has assumed jurisdiction over the law practice of the party's attorney under B&P Section 6180 or 6190 (P01). -/
  courtAssumedJurisdiction : Bool := false
  /-- The judgment, order or other proceeding (including dismissal under Section 581 or Chapter 1.5 of Title 8) was taken against the party (P01). -/
  proceedingAgainstParty : Bool := false
  /-- The proceeding was taken after the application for the court to assume jurisdiction over the practice was filed (P01). -/
  takenAfterJurisdictionApplicationFiled : Bool := false
  /-- Date the court took jurisdiction over the practice (P02). -/
  jurisdictionDate : Date := {}
  /-- Date the party applies for relief (P02, P03). -/
  applicationDate : Date := {}
  /-- The application was made within a reasonable period of time (P02). Separate from the six-month cap. -/
  withinReasonableTime : Bool := true
  /-- The proceeding determined ownership or right to possession of real or personal property (P03). -/
  determinesPropertyOwnershipOrPossession : Bool := false
  /-- Written notice, stating that the proceeding was taken and that the relief right expires 90 days after service, was personally served within the state on BOTH the party and the attorney appointed under B&P Section 6180.5 (P03). -/
  noticeServedOnBoth : Bool := false
  /-- Date of personal service of that notice on the party (P03). -/
  noticeDateParty : Option Date := none
  /-- Date of personal service of that notice on the appointed attorney (P03). -/
  noticeDateAttorney : Option Date := none
  deriving DecidableEq, Repr

/-- Helper: Gregorian leap year. -/
def isLeapYear (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

/-- Helper: days in a month of a year. -/
def monthLength (y m : Nat) : Nat :=
  if m == 2 then (if isLeapYear y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30
  else 31

/-- Helper: a running day number, so that dates can be compared and 90 days added. -/
def dayNumber (d : Date) : Nat :=
  let y := d.year - 1
  365 * y + y / 4 - y / 100 + y / 400
    + (List.range (d.month - 1)).foldl (fun acc i => acc + monthLength d.year (i + 1)) 0
    + d.day

/- P02: "in no case exceeding six months, after the court takes jurisdiction over the practice."
   Reading: the last day is the same day of the month six months later, or the last day of that
   month if it has no such day. -/
def sixMonthsAfter (d : Date) : Date :=
  let m := d.month + 6
  let y := if m > 12 then d.year + 1 else d.year
  let m' := if m > 12 then m - 12 else m
  { year := y, month := m', day := min d.day (monthLength y m') }

/- P02: "Application for this relief shall be made ... in no case exceeding six months, after the court
   takes jurisdiction over the practice." -/
def withinSixMonths (c : Case) : Bool :=
  decide (dayNumber c.applicationDate ≤ dayNumber (sixMonthsAfter c.jurisdictionDate))

/- P03: "in the case of a judgment, order, or other proceeding determining the ownership or right to
   possession of real or personal property, without extending the six-month period, when a notice in
   writing is personally served ... both upon the party ... and upon the attorney appointed ... then
   application for relief must be made within 90 days after service of the notice upon the defaulting
   party or the attorney ..., whichever service is later."
   Reading: the 90 days only shortens the period (the six months still applies). If the notice is
   claimed but a service date is missing, the 90-day limit is not applied. -/
def withinNinetyDays (c : Case) : Bool :=
  if c.determinesPropertyOwnershipOrPossession && c.noticeServedOnBoth then
    match c.noticeDateParty, c.noticeDateAttorney with
    | some p, some a =>
      decide (dayNumber c.applicationDate ≤ max (dayNumber p) (dayNumber a) + 90)
    | _, _ => true
  else true

/-- True when the court may relieve the party under this section: the conditions of P01 hold and the application is timely (reasonable time, no more than six months after jurisdiction, or, in the property case with the P03 notice, within 90 days after the later service). Relief is discretionary and on just terms; this does not say it will be granted. -/
/- P01: "The court may, upon such terms as may be just, relieve a party from a judgment, order, or other
   proceeding taken against him or her ... where a court of this state has assumed jurisdiction ... over the
   law practice of the attorney for the party and the judgment, order or other proceeding was taken against
   the party after the application for the court to assume jurisdiction over the practice was filed."
   P02: "within a reasonable period of time, in no case exceeding six months". -/
def courtMayRelieve (c : Case) : Bool :=
  c.courtAssumedJurisdiction && c.proceedingAgainstParty &&
    c.takenAfterJurisdictionApplicationFiled && c.withinReasonableTime &&
    withinSixMonths c && withinNinetyDays c

/-- True when an affidavit or declaration of merits is required of the moving party (P04). -/
/- P04: "No affidavit or declaration of merits shall be required of the moving party." -/
def meritsAffidavitRequired (c : Case) : Bool := false

/-- Test helper: a case meeting the P01 conditions. -/
def testBase : Case :=
  { courtAssumedJurisdiction := true, proceedingAgainstParty := true,
    takenAfterJurisdictionApplicationFiled := true,
    jurisdictionDate := { year := 2020, month := 1, day := 15 },
    applicationDate := { year := 2020, month := 7, day := 15 } }

#guard courtMayRelieve testBase == true
#guard courtMayRelieve { testBase with applicationDate := { year := 2020, month := 7, day := 16 } } == false
#guard courtMayRelieve { testBase with applicationDate := { year := 2020, month := 7, day := 14 } } == true
#guard courtMayRelieve { testBase with withinReasonableTime := false } == false
#guard courtMayRelieve { testBase with courtAssumedJurisdiction := false } == false
#guard courtMayRelieve { testBase with proceedingAgainstParty := false } == false
#guard courtMayRelieve { testBase with takenAfterJurisdictionApplicationFiled := false } == false
#guard courtMayRelieve { testBase with
    determinesPropertyOwnershipOrPossession := true, noticeServedOnBoth := true,
    noticeDateParty := some { year := 2020, month := 2, day := 1 },
    noticeDateAttorney := some { year := 2020, month := 2, day := 1 },
    applicationDate := { year := 2020, month := 5, day := 1 } } == true
#guard courtMayRelieve { testBase with
    determinesPropertyOwnershipOrPossession := true, noticeServedOnBoth := true,
    noticeDateParty := some { year := 2020, month := 2, day := 1 },
    noticeDateAttorney := some { year := 2020, month := 2, day := 1 },
    applicationDate := { year := 2020, month := 5, day := 2 } } == false
#guard courtMayRelieve { testBase with
    determinesPropertyOwnershipOrPossession := true, noticeServedOnBoth := true,
    noticeDateParty := some { year := 2020, month := 2, day := 1 },
    noticeDateAttorney := some { year := 2020, month := 2, day := 10 },
    applicationDate := { year := 2020, month := 5, day := 10 } } == true
#guard courtMayRelieve { testBase with
    noticeServedOnBoth := true,
    noticeDateParty := some { year := 2020, month := 2, day := 1 },
    noticeDateAttorney := some { year := 2020, month := 2, day := 1 },
    applicationDate := { year := 2020, month := 5, day := 2 } } == true
#guard courtMayRelieve { testBase with
    jurisdictionDate := { year := 2020, month := 8, day := 31 },
    applicationDate := { year := 2021, month := 2, day := 28 } } == true
#guard courtMayRelieve { testBase with
    jurisdictionDate := { year := 2020, month := 8, day := 31 },
    applicationDate := { year := 2021, month := 3, day := 1 } } == false
#guard meritsAffidavitRequired testBase == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic timely application (P01 P02): all P01 conditions, within six months
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 3, day := 1}} == true)

-- no jurisdiction assumed (P01): court must have assumed jurisdiction
#guard (courtMayRelieve {courtAssumedJurisdiction := false, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 3, day := 1}} == false)

-- no proceeding against party (P01): relief is from a proceeding taken against the party
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := false, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 3, day := 1}} == false)

-- taken before application filed (P01): must be taken after the application was filed
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := false, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 3, day := 1}} == false)

-- not reasonable time (P02): must be within a reasonable time
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 3, day := 1}, withinReasonableTime := false} == false)

-- exactly six months (P02): not exceeding six months
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 7, day := 15}} == true)

-- one day under six months (P02): within six months
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 7, day := 14}} == true)

-- one day over six months (P02): exceeds six months
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 7, day := 16}} == false)

-- property notice, day 90 after later service (P03): Feb 10 + 90 days (2020 leap year) = May 10
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 5, day := 10}, determinesPropertyOwnershipOrPossession := true, noticeServedOnBoth := true, noticeDateParty := some {year := 2020, month := 2, day := 1}, noticeDateAttorney := some {year := 2020, month := 2, day := 10}} == true)

-- property notice, day 89 (P03): within 90 days
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 5, day := 9}, determinesPropertyOwnershipOrPossession := true, noticeServedOnBoth := true, noticeDateParty := some {year := 2020, month := 2, day := 1}, noticeDateAttorney := some {year := 2020, month := 2, day := 10}} == true)

-- property notice, day 91 (P03): past 90 days though within six months
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 5, day := 11}, determinesPropertyOwnershipOrPossession := true, noticeServedOnBoth := true, noticeDateParty := some {year := 2020, month := 2, day := 1}, noticeDateAttorney := some {year := 2020, month := 2, day := 10}} == false)

-- later service controls (P03): 94 days after party service but 85 after attorney service; later service counts
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 5, day := 5}, determinesPropertyOwnershipOrPossession := true, noticeServedOnBoth := true, noticeDateParty := some {year := 2020, month := 2, day := 1}, noticeDateAttorney := some {year := 2020, month := 2, day := 10}} == true)

-- later service controls, attorney first (P03): later service is to the party, Feb 10
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 5, day := 5}, determinesPropertyOwnershipOrPossession := true, noticeServedOnBoth := true, noticeDateParty := some {year := 2020, month := 2, day := 10}, noticeDateAttorney := some {year := 2020, month := 2, day := 1}} == true)

-- 90 days does not extend six months (P03): within 90 days of service but past six months
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 7, day := 20}, determinesPropertyOwnershipOrPossession := true, noticeServedOnBoth := true, noticeDateParty := some {year := 2020, month := 6, day := 1}, noticeDateAttorney := some {year := 2020, month := 6, day := 1}} == false)

-- late service, within both limits (P03): within 90 days and six months
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 7, day := 10}, determinesPropertyOwnershipOrPossession := true, noticeServedOnBoth := true, noticeDateParty := some {year := 2020, month := 6, day := 1}, noticeDateAttorney := some {year := 2020, month := 6, day := 1}} == true)

-- not property case, notice irrelevant (P02 P03): 90-day rule only for property proceedings
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 5, day := 11}, determinesPropertyOwnershipOrPossession := false, noticeServedOnBoth := true, noticeDateParty := some {year := 2020, month := 2, day := 1}, noticeDateAttorney := some {year := 2020, month := 2, day := 10}} == true)

-- property, notice not served on both (P02 P03): 90-day rule needs service on both; six-month limit governs
#guard (courtMayRelieve {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, jurisdictionDate := {year := 2020, month := 1, day := 15}, applicationDate := {year := 2020, month := 5, day := 11}, determinesPropertyOwnershipOrPossession := true, noticeServedOnBoth := false, noticeDateParty := some {year := 2020, month := 2, day := 1}} == true)

-- merits affidavit not required (P04): no affidavit of merits required
#guard (meritsAffidavitRequired {} == false)

-- merits affidavit not required, property case (P04): never required
#guard (meritsAffidavitRequired {courtAssumedJurisdiction := true, proceedingAgainstParty := true, takenAfterJurisdictionApplicationFiled := true, determinesPropertyOwnershipOrPossession := true} == false)

end CaliforniaLaw.CCP.S473_1
