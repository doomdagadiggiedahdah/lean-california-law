/-!
# Code of Civil Procedure § 367.8

Status: **passed**

## The law

Stats. 2026, Ch. 29, Sec. 3 (SB 174, 2025-26 session). In force from 2026-06-29.

**P01** (a) Each superior court shall report to the Judicial Council on or before October 1, 2023, and annually thereafter, and the Judicial Council shall report to the Legislature on or before December 31, 2023, and annually thereafter, to assess the impact of technology issues or problems affecting remote proceedings, as included under Sections 367.75 and 367.76 of this code, and Section 679.5 of the Welfare and Institutions Code, and all purchases and leases of technology or equipment to facilitate remote conferences, hearings, or proceedings.

**P02** The report by each superior court and the Judicial Council shall specify all of the following for each annual reporting period:

**P03** (1) The number of proceedings conducted with the use of remote technology.

**P04** (2) Any superior court in which technology issues or problems occurred.

**P05** (3) The superior courts in which remote technology was used.

**P06** (4) The types of trial court conferences, hearings, or proceedings in which remote technology was used.

**P07** (5) The cost of purchasing, leasing, or upgrading remote technology.

**P08** (6) The type of technology and equipment purchased or leased.

**P09** (7) Any other information necessary to evaluate the use of remote proceedings by the courts.

**P10** (b) Each superior court shall report to the Judicial Council on or before October 1, 2025, and annually
thereafter, and the Judicial Council shall report to the Legislature on or before December 31, 2025, and annually thereafter, the information identified in subdivision (a) to assess the impact of technology issues or problems affecting criminal remote proceedings, as included under Sections 977, 977.3, and 1043.5 of the Penal Code.

**P11** (c) (1) By October 1, 2025, and annually thereafter, the court executive officer of each superior court shall certify to the Judicial Council, in a form and manner determined by the Judicial Council, that each courtroom of the superior court in which the court is conducting a remote proceeding meets the minimum standards for courtroom technology required pursuant to subdivision (o) of Section 367.76 of this code, subdivision (j) of Section 977 of the Penal Code, or subdivision (n) of Section 679.5 of the Welfare and Institutions Code.

**P12** (2) By December 31, 2025, and annually thereafter, the Judicial Council shall report the information identified in paragraph (1) to the Legislature.

**P13** (d) A report to be submitted to the Legislature pursuant to this section shall be submitted in compliance with Section 9795 of the Government Code.

**P14** (e) This section shall remain in effect only until January 1, 2032, and as of that date is repealed.
-/

/-!
## Choices made where the text is open

- Repeal on January 1, 2032: reports due in 2031 are required, 2032 and later are not. Reports due Oct 1 or Dec 31, 2031 are before the repeal date.
- Subdivision (c)(1) says "by October 1, 2025" for certification, read like "on or before" for the due date.
- The section is in force from 2026-06-29 but states earlier due dates (2023, 2025); the rule applies the stated dates as written, not as a later amendment.
- Whether the dueYear for a report with a Dec 31 due date counts in the same calendar year as the court's Oct 1 report is assumed (same year).
- P09 "any other information necessary" is left to the reporting bodies; not modelled.
- Due years 2023–2025 come before this version took effect on 2026-06-29. This version's text and the header still treat those reports as required, but you could argue the earlier reports belong only to earlier versions of the section. My answers follow the header.
-/

/-!
## Points a checker marked as unclear or missing

- The code does not model report contents (P03-P09), certification scope (P11) or Gov. Code 9795 compliance (P13). It only covers whether a report is required and its due date.
-/

namespace CaliforniaLaw.CCP.S367_8

/-- Who reports (P01, P10, P11, P12). -/
inductive Reporter where
  /-- A superior court (or its court executive officer for certification). -/
  | superiorCourt
  /-- The Judicial Council. -/
  | judicialCouncil
  deriving DecidableEq, Repr

/-- Which report (P01, P10, P11). -/
inductive ReportKind where
  /-- Subdivision (a): technology impact on remote proceedings; first due 2023. -/
  | remoteProceedings
  /-- Subdivision (b): technology impact on criminal remote proceedings; first due 2025. -/
  | criminalRemote
  /-- Subdivision (c): certification that courtrooms meet minimum technology standards; first due 2025. -/
  | courtroomCertification
  deriving DecidableEq, Repr

/-- Facts about one annual report under CCP 367.8. -/
structure Case where
  /-- Who is reporting. For the certification, the court's certification goes to the Judicial Council and the Judicial Council reports it to the Legislature. -/
  reporter : Reporter := Reporter.superiorCourt
  /-- Which report. -/
  kind : ReportKind := ReportKind.remoteProceedings
  /-- Calendar year in which the report falls due. -/
  dueYear : Nat := 2026
  deriving DecidableEq, Repr

/-- Helper: first year the report is due. (a): Oct 1 / Dec 31, 2023. (b) and (c): 2025. -/
def firstDueYear (k : ReportKind) : Nat :=
  match k with
  | ReportKind.remoteProceedings => 2023
  | ReportKind.criminalRemote => 2025
  | ReportKind.courtroomCertification => 2025

/-- 1 if the report is required in that due year, else 0. A report is required from its first due year until the section is repealed on January 1, 2032 (P14), so due year 2032 or later is not required. It does NOT cover report contents. -/
-- "on or before October 1, 2023, and annually thereafter" (P01); 2025 for (b) (P10) and (c) (P11, P12);
-- "This section shall remain in effect only until January 1, 2032, and as of that date is repealed." (P14)
def isRequired (c : Case) : Nat :=
  if firstDueYear c.kind ≤ c.dueYear && c.dueYear < 2032 then 1 else 0

/-- Month (1-12) of the due date: 10 for superior courts, 12 for the Judicial Council; 0 if not required. -/
-- Superior court: October 1. Judicial Council: December 31.
def dueMonth (c : Case) : Nat :=
  if isRequired c == 1 then
    (match c.reporter with
     | Reporter.superiorCourt => 10
     | Reporter.judicialCouncil => 12)
  else 0

/-- Day of month of the due date: 1 for superior courts (October 1), 31 for the Judicial Council (December 31); 0 if not required. -/
def dueDay (c : Case) : Nat :=
  if isRequired c == 1 then
    (match c.reporter with
     | Reporter.superiorCourt => 1
     | Reporter.judicialCouncil => 31)
  else 0

#guard isRequired { kind := ReportKind.remoteProceedings, dueYear := 2023 } == 1
#guard isRequired { kind := ReportKind.remoteProceedings, dueYear := 2022 } == 0
#guard isRequired { kind := ReportKind.criminalRemote, dueYear := 2024 } == 0
#guard isRequired { kind := ReportKind.criminalRemote, dueYear := 2025 } == 1
#guard isRequired { kind := ReportKind.courtroomCertification, dueYear := 2025 } == 1
#guard isRequired { kind := ReportKind.courtroomCertification, dueYear := 2031 } == 1
#guard isRequired { kind := ReportKind.courtroomCertification, dueYear := 2032 } == 0
#guard dueMonth { reporter := Reporter.superiorCourt, dueYear := 2026 } == 10
#guard dueDay { reporter := Reporter.superiorCourt, dueYear := 2026 } == 1
#guard dueMonth { reporter := Reporter.judicialCouncil, dueYear := 2026 } == 12
#guard dueDay { reporter := Reporter.judicialCouncil, dueYear := 2026 } == 31
#guard dueMonth { reporter := Reporter.judicialCouncil, dueYear := 2032 } == 0
#guard dueDay { reporter := Reporter.superiorCourt, dueYear := 2022 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) court 2022 not required (P01): first due October 1, 2023
#guard (isRequired {reporter := Reporter.superiorCourt, kind := ReportKind.remoteProceedings, dueYear := 2022} == 0)

-- (a) court 2023 required (P01): on or before October 1, 2023
#guard (isRequired {reporter := Reporter.superiorCourt, kind := ReportKind.remoteProceedings, dueYear := 2023} == 1)

-- (a) council 2024 required (P01): annually thereafter
#guard (isRequired {reporter := Reporter.judicialCouncil, kind := ReportKind.remoteProceedings, dueYear := 2024} == 1)

-- (b) court 2024 not required (P10): criminal report first due 2025
#guard (isRequired {reporter := Reporter.superiorCourt, kind := ReportKind.criminalRemote, dueYear := 2024} == 0)

-- (b) council 2025 required (P10): December 31, 2025
#guard (isRequired {reporter := Reporter.judicialCouncil, kind := ReportKind.criminalRemote, dueYear := 2025} == 1)

-- (c) court 2024 not required (P11): certification first due October 1, 2025
#guard (isRequired {reporter := Reporter.superiorCourt, kind := ReportKind.courtroomCertification, dueYear := 2024} == 0)

-- (c) court 2025 required (P11): by October 1, 2025
#guard (isRequired {reporter := Reporter.superiorCourt, kind := ReportKind.courtroomCertification, dueYear := 2025} == 1)

-- (a) court 2031 required (P01 P14): still in effect before January 1, 2032
#guard (isRequired {reporter := Reporter.superiorCourt, kind := ReportKind.remoteProceedings, dueYear := 2031} == 1)

-- (a) court 2032 not required (P14): repealed January 1, 2032
#guard (isRequired {reporter := Reporter.superiorCourt, kind := ReportKind.remoteProceedings, dueYear := 2032} == 0)

-- (b) council 2033 not required (P14): repealed
#guard (isRequired {reporter := Reporter.judicialCouncil, kind := ReportKind.criminalRemote, dueYear := 2033} == 0)

-- (c) council 2031 required (P12 P14): December 31, 2031 is before repeal
#guard (isRequired {reporter := Reporter.judicialCouncil, kind := ReportKind.courtroomCertification, dueYear := 2031} == 1)

-- court due month (P01): October 1
#guard (dueMonth {reporter := Reporter.superiorCourt, kind := ReportKind.remoteProceedings, dueYear := 2027} == 10)

-- court due day (P01): October 1
#guard (dueDay {reporter := Reporter.superiorCourt, kind := ReportKind.remoteProceedings, dueYear := 2027} == 1)

-- council due month (P01): December 31
#guard (dueMonth {reporter := Reporter.judicialCouncil, kind := ReportKind.remoteProceedings, dueYear := 2027} == 12)

-- council due day (P01): December 31
#guard (dueDay {reporter := Reporter.judicialCouncil, kind := ReportKind.remoteProceedings, dueYear := 2027} == 31)

-- certification court due date (P11): by October 1
#guard (dueMonth {reporter := Reporter.superiorCourt, kind := ReportKind.courtroomCertification, dueYear := 2026} == 10 && dueDay {reporter := Reporter.superiorCourt, kind := ReportKind.courtroomCertification, dueYear := 2026} == 1)

-- certification council due date (P12): by December 31
#guard (dueMonth {reporter := Reporter.judicialCouncil, kind := ReportKind.courtroomCertification, dueYear := 2026} == 12 && dueDay {reporter := Reporter.judicialCouncil, kind := ReportKind.courtroomCertification, dueYear := 2026} == 31)

-- criminal council due date (P10): December 31
#guard (dueMonth {reporter := Reporter.judicialCouncil, kind := ReportKind.criminalRemote, dueYear := 2028} == 12 && dueDay {reporter := Reporter.judicialCouncil, kind := ReportKind.criminalRemote, dueYear := 2028} == 31)

-- not required gives month 0 (P14): not required after repeal
#guard (dueMonth {reporter := Reporter.superiorCourt, kind := ReportKind.remoteProceedings, dueYear := 2032} == 0)

-- not required gives day 0 (P10): not yet required
#guard (dueDay {reporter := Reporter.judicialCouncil, kind := ReportKind.criminalRemote, dueYear := 2024} == 0)

end CaliforniaLaw.CCP.S367_8
