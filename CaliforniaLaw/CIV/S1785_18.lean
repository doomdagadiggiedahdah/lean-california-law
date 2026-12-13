/-!
# Civil Code § 1785.18

Status: **passed**

## The law

Stats. 1991, Ch. 971, Sec. 1 (AB 1102, 1991-92 session). In force from 1992-01-01.

**P01** (a) Each consumer credit reporting agency which compiles and reports items of information concerning consumers which are matters of public record, shall specify in any report containing public record information the source from which that information was obtained, including the particular court, if there be such, and the date that the information was initially reported or publicized.

**P02** (b) A consumer credit reporting agency which furnishes a consumer credit report for employment purposes, and which for that purpose compiles and reports items of information on
consumers which are matters of public record and are likely to have an adverse effect upon a consumer’s ability to obtain employment shall, in addition, maintain strict procedures designed to ensure that whenever public record information which is likely to have an adverse effect on a consumer’s ability to obtain employment is reported it is complete and up to date.

**P03** For purposes of this paragraph, items of public record relating to arrests, indictments, convictions, suits, tax liens, and outstanding judgments shall be considered up to date if the current public record status of the item at the time of the report is reported.

**P04** (c) No consumer credit reporting agency which furnishes a consumer credit report for employment purposes shall report information on the age, marital status, race, color, or creed of any consumer.
-/

/-!
## Choices made where the text is open

- P03 says items "shall be considered up to date if" current status is reported. I read it as sufficient only; whether an item can be up to date in another way is left open. Non-listed items return false.
- P01 and P02 (source/date specification, strict procedures, "complete") have no facts in the header; please say if fields should be added.
- P04 bars reporting the five kinds only in employment reports; I assume no other restriction in this section.
- A listed public-record item whose current status is not reported: P03 says such items "shall be considered up to date if" the current status is reported, which is a sufficient condition; it does not expressly say they are not up to date otherwise.
- Items that are not in P03's list: P03 does not say whether they are up to date.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says listed items 'shall be considered up to date if' current status is reported; it is a sufficient condition for listed items only. itemIsUpToDate returns false for non-listed items, which the section doesn't decide (they may be up to date by other means). The text leaves this open.
- P01's source/court/date duty and P02's strict-procedures duty (limited to employment reports with likely adverse public record info) are not modeled.
-/

namespace CaliforniaLaw.CIV.S1785_18

/-- A kind of information about a consumer (P04). -/
inductive InfoKind where
  /-- Age. -/
  | age
  /-- Marital status. -/
  | maritalStatus
  /-- Race. -/
  | race
  /-- Color. -/
  | color
  /-- Creed. -/
  | creed
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an item in a consumer credit report. -/
structure Case where
  /-- P04: the report is furnished for employment purposes. -/
  forEmployment : Bool := false
  /-- P04: the kind of information in the item. -/
  kind : InfoKind := InfoKind.other
  /-- P03: the item is a public record of an arrest, indictment, conviction, suit, tax lien or outstanding judgment. -/
  isListedPublicRecordItem : Bool := false
  /-- P03: the report states the item's current public-record status at the time of the report. -/
  reportsCurrentStatus : Bool := false
  deriving DecidableEq, Repr

/-- Whether the agency is allowed to report this item (P04, subdivision (c)): false for age, marital status, race, color or creed in an employment report. Does NOT cover source-specification duties (P01) or procedures (P02). -/
-- P04: "No consumer credit reporting agency which furnishes a consumer credit report for
-- employment purposes shall report information on the age, marital status, race, color, or
-- creed of any consumer."
def mayReportItem (c : Case) : Bool :=
  !(c.forEmployment &&
    (match c.kind with
     | InfoKind.age => true
     | InfoKind.maritalStatus => true
     | InfoKind.race => true
     | InfoKind.color => true
     | InfoKind.creed => true
     | InfoKind.other => false))

/-- For a listed public-record item (arrest, indictment, conviction, suit, tax lien, outstanding judgment), whether it is considered up to date under P03. -/
-- P03: "items of public record relating to arrests, indictments, convictions, suits, tax
-- liens, and outstanding judgments shall be considered up to date if the current public record
-- status of the item at the time of the report is reported."
-- Plainest reading: "if" is a sufficient test; non-listed items are not covered, so false.
def itemIsUpToDate (c : Case) : Bool :=
  c.isListedPublicRecordItem && c.reportsCurrentStatus

#guard mayReportItem { forEmployment := true, kind := InfoKind.age } == false
#guard mayReportItem { forEmployment := true, kind := InfoKind.maritalStatus } == false
#guard mayReportItem { forEmployment := true, kind := InfoKind.race } == false
#guard mayReportItem { forEmployment := true, kind := InfoKind.color } == false
#guard mayReportItem { forEmployment := true, kind := InfoKind.creed } == false
#guard mayReportItem { forEmployment := true, kind := InfoKind.other } == true
#guard mayReportItem { forEmployment := false, kind := InfoKind.race } == true
#guard mayReportItem {} == true
#guard itemIsUpToDate { isListedPublicRecordItem := true, reportsCurrentStatus := true } == true
#guard itemIsUpToDate { isListedPublicRecordItem := true } == false
#guard itemIsUpToDate { reportsCurrentStatus := true } == false
#guard itemIsUpToDate {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employment report, age (P04): age barred in employment reports
#guard (mayReportItem { forEmployment := true, kind := InfoKind.age } == false)

-- employment report, marital status (P04): barred
#guard (mayReportItem { forEmployment := true, kind := InfoKind.maritalStatus } == false)

-- employment report, race (P04): barred
#guard (mayReportItem { forEmployment := true, kind := InfoKind.race } == false)

-- employment report, color (P04): barred
#guard (mayReportItem { forEmployment := true, kind := InfoKind.color } == false)

-- employment report, creed (P04): barred
#guard (mayReportItem { forEmployment := true, kind := InfoKind.creed } == false)

-- employment report, other info (P04): not a listed kind
#guard (mayReportItem { forEmployment := true, kind := InfoKind.other } == true)

-- non-employment report, age (P04): P04 only covers employment reports
#guard (mayReportItem { forEmployment := false, kind := InfoKind.age } == true)

-- non-employment report, race (P04): P04 only covers employment reports
#guard (mayReportItem { forEmployment := false, kind := InfoKind.race } == true)

-- non-employment report, creed (P04): P04 only covers employment reports
#guard (mayReportItem { forEmployment := false, kind := InfoKind.creed } == true)

-- non-employment report, other (P04): nothing bars it
#guard (mayReportItem { forEmployment := false, kind := InfoKind.other } == true)

-- listed item with current status (P03): P03: considered up to date
#guard (itemIsUpToDate { isListedPublicRecordItem := true, reportsCurrentStatus := true } == true)

-- listed item with current status in employment report (P02 P03): P03: considered up to date
#guard (itemIsUpToDate { forEmployment := true, isListedPublicRecordItem := true, reportsCurrentStatus := true } == true)

-- employment report, marital status, listed item flags set (P04): P04 bar is not affected by public-record status
#guard (mayReportItem { forEmployment := true, kind := InfoKind.maritalStatus, isListedPublicRecordItem := true, reportsCurrentStatus := true } == false)

end CaliforniaLaw.CIV.S1785_18
