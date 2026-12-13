/-!
# Business and Professions Code § 17536.5

Status: **passed**

## The law

Stats. 2024, Ch. 853, Sec. 4 (AB 3281, 2023-24 session). In force from 2025-01-01.

**P01** If a violation of this chapter is alleged or the application or construction of this chapter is in issue in any proceeding in the Supreme Court of California, a state court of appeal, or the appellate division of a superior court, each person filing any brief or petition with the court in that proceeding shall serve, within three days of filing with the court, a copy of that brief or petition on the Attorney General, directed to the attention of the Consumer Protection Section at a service address designated on the Attorney General’s official internet website for service of papers under this section or, if no service address is designated, at the Attorney General’s office in the City of San Francisco and on the district attorney of the county in which the lower court action or proceeding was originally filed.

**P02** Upon the Attorney General’s or district attorney’s request, each person who has filed any other document, including all or a portion of the appellate record, with the court in addition to a brief or petition shall provide a copy of that document without charge to the Attorney General or the district attorney within five days of the request.

**P03** The time for service may be extended by the Chief Justice or presiding justice or judge for good cause shown.

**P04** No judgment or relief, temporary or permanent, shall be granted or opinion issued until proof of service of the petition or brief on the Attorney General and district attorney is filed with the court.
-/

/-!
## Choices made where the text is open

- Are the "three days" and "five days" calendar days or court days? Counted as plain days.
- P04 bars relief until proof of service of the "petition or brief" is filed. Applied whenever the court and chapter conditions are met, whatever the paper kind in the Case. Confirm.
- P04 needs proof of service on both the Attorney General and the district attorney; the header gives one combined fact.
- Does the extension in P03 also apply to the five-day copy period in P02? The text says "time for service", so it is applied only to P01.
- Does the extension apply when it is granted after the three days have passed? Not modelled; the extension is taken as given.
- The header has no fact for whether the Attorney General's service address was designated, so that is not modelled.
- `reliefMayBeGranted` when the case's paper is `otherDocument` and no proof of service is filed: P04 speaks of proof of service of "the petition or brief", so whether the bar depends on the kind of paper in this case record is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- the P03 extension of 'the time for service' is applied only to the 3-day brief service and not to the 5-day copy duty in P02. P02 says 'provide a copy', not 'serve', so this is a fair reading.
- extensionDays assumes good cause has been shown and an extension granted. The caller is responsible for that.
- whether the days in P01 and P02 are calendar days or court days is not stated. The code uses plain day counts.
- who must be served (the AG's Consumer Protection Section at the designated web address, or the San Francisco office if none, plus the DA of the original county) is not modelled. It does not change the deadline or the relief bar.
-/

namespace CaliforniaLaw.BPC.S17536_5

/-- Kind of court (P01). -/
inductive CourtKind where
  /-- California Supreme Court. -/
  | supremeCourt
  /-- A state court of appeal. -/
  | courtOfAppeal
  /-- Appellate division of a superior court. -/
  | appellateDivision
  /-- Any other court. -/
  | other
  deriving DecidableEq, Repr

/-- Kind of paper filed (P01, P02). -/
inductive PaperKind where
  /-- A brief or petition (P01). -/
  | briefOrPetition
  /-- Another document, including all or part of the appellate record (P02). -/
  | otherDocument
  deriving DecidableEq, Repr

/-- Facts about a filing in a proceeding. -/
structure Case where
  /-- The court in which the proceeding is pending (P01). -/
  court : CourtKind := CourtKind.other
  /-- A violation of this chapter is alleged or its application or construction is in issue (P01). -/
  chapterInIssue : Bool := false
  /-- Kind of paper filed (P01, P02). -/
  paper : PaperKind := PaperKind.briefOrPetition
  /-- Extra days of time for service granted by the Chief Justice or presiding justice/judge for good cause; 0 if none (P03). -/
  extensionDays : Nat := 0
  /-- For other documents: the Attorney General or district attorney has requested a copy (P02). -/
  copyRequested : Bool := false
  /-- Proof of service of the petition or brief on both the Attorney General and the district attorney has been filed with the court (P04). -/
  proofOfServiceFiled : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the section applies: one of the three appellate courts and the chapter is in issue. -/
-- "If a violation of this chapter is alleged or the application or construction of this chapter is in
-- issue in any proceeding in the Supreme Court of California, a state court of appeal, or the
-- appellate division of a superior court ..."
def sectionApplies (c : Case) : Bool :=
  c.chapterInIssue &&
    (c.court == CourtKind.supremeCourt || c.court == CourtKind.courtOfAppeal ||
      c.court == CourtKind.appellateDivision)

/-- Days after filing within which a brief or petition must be served on the Attorney General (Consumer Protection Section) and the district attorney: 3 plus any extension (P01, P03). None if no service duty applies (wrong court, chapter not in issue, or not a brief or petition). -/
-- "each person filing any brief or petition ... shall serve, within three days of filing ..."
-- "The time for service may be extended by the Chief Justice or presiding justice or judge for good cause shown."
-- Days are counted as plain days (calendar vs court days is unclear).
def serviceDeadlineDays (c : Case) : Option Nat :=
  if sectionApplies c && c.paper == PaperKind.briefOrPetition then some (3 + c.extensionDays) else none

/-- Days after the request within which a filer of another document must give a free copy to the Attorney General or district attorney: 5 (P02). None if no such duty applies. Does NOT include extensions (P03 speaks of service time). -/
-- "Upon the Attorney General's or district attorney's request, each person who has filed any other
-- document ... shall provide a copy of that document without charge ... within five days of the request."
def copyDeadlineDays (c : Case) : Option Nat :=
  if sectionApplies c && c.paper == PaperKind.otherDocument && c.copyRequested then some 5 else none

/-- True if this section does not bar judgment, relief, or opinion; false when it applies and proof of service has not been filed (P04). Does NOT decide the merits. -/
-- "No judgment or relief, temporary or permanent, shall be granted or opinion issued until proof of
-- service of the petition or brief on the Attorney General and district attorney is filed with the court."
-- Applied whenever the section applies, whatever paper kind the Case describes.
def reliefMayBeGranted (c : Case) : Bool :=
  !(sectionApplies c) || c.proofOfServiceFiled

#guard serviceDeadlineDays { court := CourtKind.supremeCourt, chapterInIssue := true } = some 3
#guard serviceDeadlineDays { court := CourtKind.courtOfAppeal, chapterInIssue := true, extensionDays := 2 } = some 5
#guard serviceDeadlineDays { court := CourtKind.appellateDivision, chapterInIssue := true } = some 3
#guard serviceDeadlineDays { court := CourtKind.other, chapterInIssue := true } = none
#guard serviceDeadlineDays { court := CourtKind.supremeCourt, chapterInIssue := false } = none
#guard serviceDeadlineDays { court := CourtKind.supremeCourt, chapterInIssue := true, paper := PaperKind.otherDocument } = none
#guard copyDeadlineDays { court := CourtKind.courtOfAppeal, chapterInIssue := true, paper := PaperKind.otherDocument, copyRequested := true } = some 5
#guard copyDeadlineDays { court := CourtKind.courtOfAppeal, chapterInIssue := true, paper := PaperKind.otherDocument, copyRequested := true, extensionDays := 4 } = some 5
#guard copyDeadlineDays { court := CourtKind.courtOfAppeal, chapterInIssue := true, paper := PaperKind.otherDocument } = none
#guard copyDeadlineDays { court := CourtKind.courtOfAppeal, chapterInIssue := true } = none
#guard reliefMayBeGranted { court := CourtKind.supremeCourt, chapterInIssue := true } = false
#guard reliefMayBeGranted { court := CourtKind.supremeCourt, chapterInIssue := true, proofOfServiceFiled := true } = true
#guard reliefMayBeGranted { court := CourtKind.other, chapterInIssue := true } = true
#guard reliefMayBeGranted { court := CourtKind.supremeCourt, chapterInIssue := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- supreme court brief, no extension (P01): within three days of filing
#guard (serviceDeadlineDays {court := CourtKind.supremeCourt, chapterInIssue := true, paper := PaperKind.briefOrPetition} == some 3)

-- court of appeal brief (P01): state court of appeal covered
#guard (serviceDeadlineDays {court := CourtKind.courtOfAppeal, chapterInIssue := true} == some 3)

-- appellate division brief (P01): appellate division covered
#guard (serviceDeadlineDays {court := CourtKind.appellateDivision, chapterInIssue := true} == some 3)

-- other court (P01): only listed courts
#guard (serviceDeadlineDays {court := CourtKind.other, chapterInIssue := true} == (none : Option Nat))

-- chapter not in issue (P01): chapter must be in issue
#guard (serviceDeadlineDays {court := CourtKind.supremeCourt, chapterInIssue := false} == (none : Option Nat))

-- other document has no service deadline (P01 P02): P01 applies to briefs or petitions
#guard (serviceDeadlineDays {court := CourtKind.supremeCourt, chapterInIssue := true, paper := PaperKind.otherDocument, copyRequested := true} == (none : Option Nat))

-- extension 1 day (P01 P03): 3 + 1
#guard (serviceDeadlineDays {court := CourtKind.courtOfAppeal, chapterInIssue := true, extensionDays := 1} == some 4)

-- extension 10 days (P01 P03): 3 + 10
#guard (serviceDeadlineDays {court := CourtKind.supremeCourt, chapterInIssue := true, extensionDays := 10} == some 13)

-- copy requested (P02): within five days of request
#guard (copyDeadlineDays {court := CourtKind.supremeCourt, chapterInIssue := true, paper := PaperKind.otherDocument, copyRequested := true} == some 5)

-- copy not requested (P02): duty only upon request
#guard (copyDeadlineDays {court := CourtKind.supremeCourt, chapterInIssue := true, paper := PaperKind.otherDocument, copyRequested := false} == (none : Option Nat))

-- copy duty ignores extension (P02 P03): P02 period is five days; header says no extension
#guard (copyDeadlineDays {court := CourtKind.appellateDivision, chapterInIssue := true, paper := PaperKind.otherDocument, copyRequested := true, extensionDays := 4} == some 5)

-- copy duty for brief is none (P02): P02 covers other documents
#guard (copyDeadlineDays {court := CourtKind.supremeCourt, chapterInIssue := true, paper := PaperKind.briefOrPetition, copyRequested := true} == (none : Option Nat))

-- copy duty, other court (P02): only listed appellate proceedings
#guard (copyDeadlineDays {court := CourtKind.other, chapterInIssue := true, paper := PaperKind.otherDocument, copyRequested := true} == (none : Option Nat))

-- copy duty, chapter not in issue (P02): chapter must be in issue
#guard (copyDeadlineDays {court := CourtKind.supremeCourt, chapterInIssue := false, paper := PaperKind.otherDocument, copyRequested := true} == (none : Option Nat))

-- relief barred without proof (P04): no relief until proof of service filed
#guard (reliefMayBeGranted {court := CourtKind.supremeCourt, chapterInIssue := true, paper := PaperKind.briefOrPetition, proofOfServiceFiled := false} == false)

-- relief allowed with proof (P04): proof filed
#guard (reliefMayBeGranted {court := CourtKind.courtOfAppeal, chapterInIssue := true, paper := PaperKind.briefOrPetition, proofOfServiceFiled := true} == true)

-- relief barred despite extension (P03 P04): extension does not lift P04 bar
#guard (reliefMayBeGranted {court := CourtKind.appellateDivision, chapterInIssue := true, extensionDays := 5, proofOfServiceFiled := false} == false)

-- relief, other court (P04): section does not apply
#guard (reliefMayBeGranted {court := CourtKind.other, chapterInIssue := true, proofOfServiceFiled := false} == true)

-- relief, chapter not in issue (P04): section does not apply
#guard (reliefMayBeGranted {court := CourtKind.supremeCourt, chapterInIssue := false, proofOfServiceFiled := false} == true)

end CaliforniaLaw.BPC.S17536_5
