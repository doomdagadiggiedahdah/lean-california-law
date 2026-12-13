/-!
# Business and Professions Code § 17209

Status: **passed**

## The law

Stats. 2024, Ch. 853, Sec. 1 (AB 3281, 2023-24 session). In force from 2025-01-01.

**P01** If a violation of this chapter is alleged or the application or construction of this chapter is in issue in any proceeding in the Supreme Court of California, a state court of appeal, or the appellate division of a superior court, each person filing any brief or petition with the court in that proceeding shall serve, within three days of filing with the court, a copy of that brief or petition on the Attorney General, directed to the attention of the Consumer Protection Section at a service address designated on the Attorney General’s official internet website for service of papers under this section or, if no service address is designated, at the Attorney General’s office in the City of San Francisco and on the district attorney of the county in which the lower court action or proceeding was originally filed.

**P02** Upon the Attorney General’s or district attorney’s request, each person who has filed any other document, including all or a portion of the appellate record, with the court in addition to a brief or petition shall provide a copy of that document without charge to the Attorney General or the district attorney within five days of the request.

**P03** The time for service may be extended by the Chief Justice or presiding justice or judge for good cause shown.

**P04** No judgment or relief, temporary or permanent, shall be granted or opinion issued until proof of service of the brief or petition on the Attorney General and district attorney is filed with the court.
-/

/-!
## Choices made where the text is open

- P04 is not limited in words to the courts and cases of P01. I applied it only where P01 applies; a person should confirm.
- "Three days" is taken as a plain count of days (calendar vs court days not stated).
- P03 extension: I read it as days added to the three; the text could also mean a new deadline date.
- P04 requires proof of service on both the Attorney General and the district attorney; the header gives one fact for both. If service on only one is possible, the header lacks a fact.
- P02 (5-day copy duty on request) has no header fact for the request or its date, so it is not modelled.
- Whether P04's bar applies in a proceeding where no brief or petition has yet been filed (no proof of service possible); not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P04's bar on relief or opinion is applied only where P01's trigger applies (one of the named courts and the chapter in issue). That is a fair reading of 'the brief or petition'.
- P02 is not modeled: the duty, on AG or DA request, to provide copies of other documents free of charge within 5 days.
- The service address rule (the Consumer Protection Section at the address designated on the website, else the San Francisco office) and the separate service on the DA of the county of original filing are not modeled. Only one combined proofOfServiceFiled flag exists.
- extensionDays assumes the good-cause extension was granted by the proper judicial officer. Whether good cause exists cannot be expressed.
-/

namespace CaliforniaLaw.BPC.S17209

/-- Which court the proceeding is in (P01). -/
inductive CourtKind where
  /-- Supreme Court of California. -/
  | supreme
  /-- A state court of appeal. -/
  | courtOfAppeal
  /-- Appellate division of a superior court. -/
  | appellateDivision
  /-- Any other court (trial courts etc.). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about service on the Attorney General and district attorney (BPC 17209). -/
structure Case where
  /-- The court the proceeding is in (P01). -/
  court : CourtKind := CourtKind.other
  /-- A violation of this chapter is alleged or its application or construction is in issue in the proceeding (P01). -/
  chapterInIssue : Bool := false
  /-- Extra days, beyond the three days, granted by the Chief Justice or presiding justice or judge for good cause (P03); 0 if none. -/
  extensionDays : Nat := 0
  /-- Proof of service of the brief or petition on both the Attorney General and the district attorney has been filed with the court (P04). -/
  proofOfServiceFiled : Bool := false
  deriving DecidableEq, Repr

/-- Whether the service requirement applies: chapter in issue in one of the three named appellate courts. -/
def serviceApplies (c : Case) : Bool :=
  c.chapterInIssue &&
    (match c.court with
     | CourtKind.other => false
     | _ => true)

/-- Number of days after filing within which a brief or petition must be served on the Attorney General and district attorney (P01, P03): none if the service requirement does not apply (wrong court or chapter not in issue); otherwise 3 plus any extension. Does NOT cover the 5-day document-copy duty on request. -/
-- P01: "If a violation of this chapter is alleged or the application or construction of this chapter is in issue in any proceeding in the Supreme Court ..., a state court of appeal, or the appellate division of a superior court, each person filing any brief or petition ... shall serve, within three days of filing"
-- P03: "The time for service may be extended by the Chief Justice or presiding justice or judge for good cause shown."
-- Reading: extension days are added to the three days; days are counted as given.
def serviceDueDays (c : Case) : Option Nat :=
  if serviceApplies c then some (3 + c.extensionDays) else none

/-- Whether the court may grant judgment or relief (temporary or permanent) or issue an opinion (P04): false when the requirement applies and proof of service has not been filed; true otherwise as far as this section goes. -/
-- P04: "No judgment or relief, temporary or permanent, shall be granted or opinion issued until proof of service of the brief or petition on the Attorney General and district attorney is filed with the court."
-- Reading: P04 applies only where the P01 requirement applies.
def mayGrantReliefOrOpinion (c : Case) : Bool :=
  !(serviceApplies c) || c.proofOfServiceFiled

#guard serviceDueDays { court := CourtKind.supreme, chapterInIssue := true } == some 3
#guard serviceDueDays { court := CourtKind.courtOfAppeal, chapterInIssue := true } == some 3
#guard serviceDueDays { court := CourtKind.appellateDivision, chapterInIssue := true, extensionDays := 2 } == some 5
#guard serviceDueDays { court := CourtKind.supreme, chapterInIssue := false } == none
#guard serviceDueDays { court := CourtKind.other, chapterInIssue := true } == none
#guard mayGrantReliefOrOpinion { court := CourtKind.supreme, chapterInIssue := true } == false
#guard mayGrantReliefOrOpinion { court := CourtKind.supreme, chapterInIssue := true, proofOfServiceFiled := true } == true
#guard mayGrantReliefOrOpinion { court := CourtKind.other, chapterInIssue := true } == true
#guard mayGrantReliefOrOpinion { court := CourtKind.courtOfAppeal, chapterInIssue := false } == true
#guard mayGrantReliefOrOpinion { court := CourtKind.appellateDivision, chapterInIssue := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Supreme Court, in issue (P01): serve within three days
#guard (serviceDueDays {court := CourtKind.supreme, chapterInIssue := true} == (some 3 : Option Nat))

-- court of appeal, in issue (P01): serve within three days
#guard (serviceDueDays {court := CourtKind.courtOfAppeal, chapterInIssue := true} == (some 3 : Option Nat))

-- appellate division, in issue (P01): serve within three days
#guard (serviceDueDays {court := CourtKind.appellateDivision, chapterInIssue := true} == (some 3 : Option Nat))

-- trial court (P01): only the three listed courts
#guard (serviceDueDays {court := CourtKind.other, chapterInIssue := true} == (none : Option Nat))

-- chapter not in issue (P01): requires violation alleged or chapter in issue
#guard (serviceDueDays {court := CourtKind.supreme, chapterInIssue := false} == (none : Option Nat))

-- one day extension (P01 P03): 3 + 1 = 4
#guard (serviceDueDays {court := CourtKind.courtOfAppeal, chapterInIssue := true, extensionDays := 1} == (some 4 : Option Nat))

-- four day extension (P01 P03): 3 + 4 = 7
#guard (serviceDueDays {court := CourtKind.appellateDivision, chapterInIssue := true, extensionDays := 4} == (some 7 : Option Nat))

-- extension in trial court (P01 P03): requirement does not apply
#guard (serviceDueDays {court := CourtKind.other, chapterInIssue := true, extensionDays := 5} == (none : Option Nat))

-- no proof, Supreme Court (P04): no relief or opinion until proof of service filed
#guard (mayGrantReliefOrOpinion {court := CourtKind.supreme, chapterInIssue := true, proofOfServiceFiled := false} == false)

-- proof filed (P04): proof of service filed
#guard (mayGrantReliefOrOpinion {court := CourtKind.supreme, chapterInIssue := true, proofOfServiceFiled := true} == true)

-- no proof, appellate division (P04): no relief until proof filed
#guard (mayGrantReliefOrOpinion {court := CourtKind.appellateDivision, chapterInIssue := true} == false)

-- proof filed, court of appeal (P04): proof filed
#guard (mayGrantReliefOrOpinion {court := CourtKind.courtOfAppeal, chapterInIssue := true, proofOfServiceFiled := true} == true)

-- no proof, extension granted (P03 P04): extension does not lift the P04 bar
#guard (mayGrantReliefOrOpinion {court := CourtKind.courtOfAppeal, chapterInIssue := true, extensionDays := 10} == false)

-- trial court, no proof (P01 P04): requirement does not apply
#guard (mayGrantReliefOrOpinion {court := CourtKind.other, chapterInIssue := true} == true)

-- chapter not in issue, no proof (P01 P04): requirement does not apply
#guard (mayGrantReliefOrOpinion {court := CourtKind.supreme, chapterInIssue := false} == true)

end CaliforniaLaw.BPC.S17209
