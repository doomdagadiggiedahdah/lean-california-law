/-!
# Vehicle Code § 21455.5

Status: **passed**

## The law

Stats. 2025, Ch. 782, Sec. 4 (SB 720, 2025-26 session). In force from 2026-01-01.

**P01** (a) The limit line, the intersection, or a place designated in Section 21455, where a driver is required to stop, may be equipped with an automated traffic enforcement system if the governmental agency utilizing the system meets both of the following requirements:

**P02** (1) Identifies the system by signs posted within 200 feet of an intersection where a system is operating that clearly indicate the system’s presence and are visible to traffic approaching from all directions in which the automated traffic enforcement system is being utilized to issue citations.

**P03** A governmental agency utilizing this type of system does not need to post signs visible to traffic approaching the intersection
from directions not subject to the automated traffic enforcement system.

**P04** (2) Locates the system at an intersection and ensures that the system meets the criteria specified in Section 21455.7.

**P05** (b) Before issuing citations under this section, a local jurisdiction utilizing an automated traffic enforcement system shall commence a program to issue only warning notices for 30 days.

**P06** The local jurisdiction shall also make a public announcement of the automated traffic enforcement system at least 30 days before commencing the enforcement program.

**P07** (c) Only a governmental agency, in cooperation with a law enforcement agency, may operate an automated traffic enforcement system.

**P08** A governmental agency that operates an automated traffic
enforcement system shall do both of the following:

**P09** (1) Develop uniform guidelines for screening and issuing violations, including a violation for a prohibited right turn at a steady circular red signal, which shall take into account the relative risk to traffic and pedestrian safety posed by right turns on red compared to proceeding through the intersection against a red signal, and for the processing and storage of confidential information, and establish procedures to ensure compliance with those guidelines.

**P10** (2) Perform administrative functions and day-to-day functions, including, but not limited to, all of the following:

**P11** (A) Establishing guidelines for the selection of a location.

**P12** Before installing an
automated traffic enforcement system, the governmental agency shall make and adopt a finding of fact establishing that the system is needed at a specific location for reasons related to safety.

**P13** (B) Ensuring that the equipment is regularly inspected.

**P14** (C) Certifying that the equipment is properly installed and calibrated, and is operating properly.

**P15** (D) Regularly inspecting and maintaining warning signs placed under paragraph (1) of subdivision (a).

**P16** (E) Overseeing the establishment or change of signal phases and the timing thereof.

**P17** (F) Maintaining controls necessary to ensure that only those citations
that have been reviewed and approved by law enforcement are delivered to violators.

**P18** (d) The activities listed in subdivision (c) that relate to the operation of the system may be contracted out by the governmental agency, if it maintains overall control and supervision of the system.

**P19** However, the activities listed in paragraph (1) of, and subparagraphs (A), (D), (E), and (F) of paragraph (2) of, subdivision (c) shall not be contracted out to the manufacturer or supplier of the automated traffic enforcement system.

**P20** (e) The printed representation of computer-generated information, video, or photographic images stored by an automated traffic enforcement system does not constitute an out-of-court hearsay statement by a declarant under Division 10 (commencing with Section 1200) of
the Evidence Code.

**P21** (f) (1) Notwithstanding Article 1 (commencing with Section 7922.500) and Article 2 (commencing with Section 7922.525) of Chapter 1 of Part 3 of Division 10 of Title 1 of the Government Code, or any other law, photographic records made by an automated traffic enforcement system shall be confidential, and shall be made available only to governmental agencies and law enforcement agencies and only for the purposes of this article.

**P22** (2) Confidential information obtained from the Department of Motor Vehicles for the administration or enforcement of this article shall be held confidential, and shall not be used for any other purpose.

**P23** (3) Except for court records described in Section 68152 of
the Government Code, the confidential records and information described in paragraphs (1) and (2) may be retained for up to six months from the date the information was first obtained, or until final disposition of the citation, whichever date is later, after which time the information shall be destroyed in a manner that shall preserve the confidentiality of a person included in the record or information.

**P24** (g) Notwithstanding subdivision (f), the registered owner or an individual identified by the registered owner as the driver of the vehicle at the time of the alleged violation shall be permitted to review the photographic evidence of the alleged violation.

**P25** (h) (1) A contract between a governmental agency and a manufacturer or supplier of automated traffic
enforcement equipment shall not include provision for the payment or compensation to the manufacturer or supplier based on the number of citations generated, or as a percentage of the revenue generated, as a result of the use of the equipment authorized under this section.

**P26** (2) Paragraph (1) does not apply to a contract that was entered into by a governmental agency and a manufacturer or supplier of automated traffic enforcement equipment before January 1, 2004, unless that contract is renewed, extended, or amended on or after January 1, 2004.

**P27** (3) A governmental agency that proposes to install or operate an automated traffic enforcement system shall not consider revenue generation, beyond recovering its actual costs of operating the system, as a factor when considering whether or
not to install or operate a system within its local jurisdiction.

**P28** (i) A manufacturer or supplier that operates an automated traffic enforcement system pursuant to this section shall, in cooperation with the governmental agency, submit an annual report to the Judicial Council that includes all of the following information if this information is in the possession of, or readily available to, the manufacturer or supplier:

**P29** (1) The number of alleged violations captured by the systems they operate.

**P30** (2) The number of citations issued by a law enforcement agency based on information collected from the automated traffic enforcement system.

**P31** (3) For citations
identified in paragraph (2), the number of violations that involved traveling straight through the intersection, turning right, and turning left.

**P32** (4) The number and percentage of citations that are dismissed by the court.

**P33** (5) The number of traffic collisions at each intersection that occurred before and after the installation of the automated traffic enforcement system.

**P34** (j) This section does not affect a local jurisdiction that utilizes an automated traffic enforcement system pursuant to Section 21455.9.

**P35** A local jurisdiction may utilize an automated traffic enforcement system pursuant to this section or Section 21455.9.
-/

/-!
## Choices made where the text is open

- "Commence a program to issue only warning notices for 30 days" and "at least 30 days before": I read both as 30 or more days. The first could mean exactly a 30-day program.
- (c)(1) says the guidelines "shall take into account the relative risk" of right turns on red compared to proceeding through; I only check that guidelines were adopted (one Boolean), not their content.
- (d): overall control is "maintained" only for contracted activities. I require `agencyKeepsOverallControl` always (it defaults to true), so if nothing is contracted out the field should be left true.
- (d) bars contracting guidelines (c)(1) and items (A), (D), (E), (F) to the supplier; the header has one Boolean for this, and it lists location guidelines, signs, signal timing and citation review. I use it as given.
- The (b) warning period and the safety finding in (c)(2)(A) are "before" events; I only check that they happened, not their order in time.
- (h)(2) says the contract exception applies unless renewed/extended/amended on or after 2004-01-01; I rely on the header's `contractPre2004Unchanged`.
- (f)(1): agencies and law enforcement may see the records "only for the purposes of this article". Whether the owner/driver in (g) can also see records not about their own violation: I say no.
- Header: it has no fact for whether the section is in force or for the (c)(2) lead-in "perform administrative functions" being separate from items (A)-(F); none was needed.
- `agencyKeepsOverallControl` false when nothing was contracted out: P18 conditions contracting out on keeping control, so whether this alone makes the system non-compliant is not settled.
- Owner or identified driver asking for evidence of their own violation for purposes outside the article: P24 says "notwithstanding subdivision (f)" without a purpose limit, so whether the purpose limit of (f)(1) also binds the owner is not settled (tested case uses purpose = true).
-/

/-!
## Points a checker marked as unclear or missing

- P18 — agencyKeepsOverallControl is required even when nothing is contracted out. Because the field is described as control 'of anything contracted out', it is vacuously true in that case and the default is true, so no outcome is wrong.
- P05 — '30 days' of warning notices is coded as at least 30. This is fair.
- P23 (retention and destruction), P28-P33 (annual report) and P20 (hearsay) are not modeled. The code says so for the first two.
-/

namespace CaliforniaLaw.VEH.S21455_5

/-- Who asks for photographic records. -/
inductive Requester where
  /-- A governmental agency. P21 -/
  | governmentAgency
  /-- A law enforcement agency. P21 -/
  | lawEnforcement
  /-- The registered owner or person the owner identified as driver at the time of the alleged violation. P24 -/
  | ownerOrIdentifiedDriver
  /-- Anyone else (e.g. public records request). P21 -/
  | other
  deriving DecidableEq, Repr

/-- Which records are requested. -/
inductive RecordKind where
  /-- The photographic evidence of the alleged violation by that owner's/driver's vehicle. P24 -/
  | evidenceOfOwnAllegedViolation
  /-- Any other photographic records made by the system (e.g. other vehicles). P21 -/
  | otherPhotographicRecords
  deriving DecidableEq, Repr

/-- Result of judging a system against this section. -/
inductive Verdict where
  /-- All modeled requirements are met. -/
  | compliant
  /-- At least one modeled requirement is not met. -/
  | notCompliant
  /-- The jurisdiction operates under Section 21455.9, which this section does not affect (P34), so it is not judged here. -/
  | notGoverned
  deriving DecidableEq, Repr

/-- Facts about one automated traffic enforcement system (VEH 21455.5). -/
structure Case where
  /-- The jurisdiction operates the system under Section 21455.9 rather than this section. P34, P35 -/
  operatedUnder21455_9 : Bool := false
  /-- Signs clearly indicating the system are posted within 200 feet of the intersection. P02 -/
  signsWithin200Feet : Bool := false
  /-- Signs are visible to traffic from all directions in which citations are issued. P02, P03 -/
  signsVisibleAllEnforcedDirections : Bool := false
  /-- The system is located at an intersection and meets the criteria of Section 21455.7 (yes/no, decided by that section). P04 -/
  meetsIntersectionAnd21455_7 : Bool := false
  /-- Days of warning-notices-only program completed before issuing citations. P05 -/
  warningOnlyDays : Nat := 0
  /-- Days before the enforcement program began that a public announcement was made. P06 -/
  announcementDaysBefore : Nat := 0
  /-- Operated by a governmental agency in cooperation with a law enforcement agency. P07 -/
  operatedByAgencyWithLawEnforcement : Bool := false
  /-- Agency developed uniform guidelines (including for right turns on red) and procedures for screening/issuing violations and handling confidential information. P09 -/
  guidelinesAdopted : Bool := false
  /-- Agency established guidelines for selecting locations. P11 -/
  locationGuidelinesEstablished : Bool := false
  /-- Agency adopted, before installation, a finding of fact that the system is needed at the specific location for safety reasons. P12 -/
  safetyFindingAdopted : Bool := false
  /-- Agency ensures the equipment is regularly inspected. P13 -/
  equipmentRegularlyInspected : Bool := false
  /-- Agency certifies that the equipment is properly installed and calibrated and operating properly. P14 -/
  equipmentCertified : Bool := false
  /-- Agency regularly inspects and maintains the warning signs. P15 -/
  signsInspectedAndMaintained : Bool := false
  /-- Agency oversees the establishment or change of signal phases and timing. P16 -/
  signalTimingOverseen : Bool := false
  /-- Only citations reviewed and approved by law enforcement are delivered. P17 -/
  onlyApprovedCitationsDelivered : Bool := false
  /-- Agency maintains overall control and supervision of anything contracted out. P18 -/
  agencyKeepsOverallControl : Bool := true
  /-- The guidelines (P09), location guidelines (P11), signs (P15), signal timing (P16) or citation-review (P17) activities were contracted to the manufacturer or supplier. P19 -/
  restrictedActivitiesContractedToSupplier : Bool := false
  /-- The supplier contract pays based on number of citations or a percentage of revenue. P25 -/
  paymentTiedToCitations : Bool := false
  /-- That contract was entered before 2004-01-01 and has not been renewed, extended or amended on or after 2004-01-01. P26 -/
  contractPre2004Unchanged : Bool := false
  /-- The agency considered revenue beyond recovering actual operating costs as a factor in deciding to install or operate. P27 -/
  consideredRevenueBeyondCosts : Bool := false
  /-- Who requests photographic records. P21, P24 -/
  requester : Requester := .other
  /-- Which records are requested. P21, P24 -/
  recordKind : RecordKind := .otherPhotographicRecords
  /-- The records are requested only for the purposes of this article. P21 -/
  forPurposesOfArticle : Bool := false
  deriving DecidableEq, Repr

/-- Helper: all requirements of (a)-(d) and (h) are met. -/
def requirementsMet (c : Case) : Bool :=
  -- (a)(1), (a)(2)
  (c.signsWithin200Feet && c.signsVisibleAllEnforcedDirections) &&
  c.meetsIntersectionAnd21455_7 &&
  -- (b)
  decide (30 ≤ c.warningOnlyDays) && decide (30 ≤ c.announcementDaysBefore) &&
  -- (c) lead-in, (c)(1), (c)(2)(A)-(F)
  c.operatedByAgencyWithLawEnforcement && c.guidelinesAdopted &&
  c.locationGuidelinesEstablished && c.safetyFindingAdopted &&
  c.equipmentRegularlyInspected && c.equipmentCertified && c.signsInspectedAndMaintained &&
  c.signalTimingOverseen && c.onlyApprovedCitationsDelivered &&
  -- (d)
  c.agencyKeepsOverallControl && !c.restrictedActivitiesContractedToSupplier &&
  -- (h)(1), (h)(2), (h)(3)
  (!c.paymentTiedToCitations || c.contractPre2004Unchanged) && !c.consideredRevenueBeyondCosts

/-- Whether the system meets all requirements of this section to equip the location and issue citations: subdivisions (a), (b), (c) including all of (c)(1) and (c)(2)(A)-(F), (d) and (h). Returns notGoverned if the system runs under Section 21455.9. Does NOT cover the annual report of (i) or record retention. -/
-- (a) "may be equipped with an automated traffic enforcement system if the governmental agency ... meets both of the
-- following requirements: (1) Identifies the system by signs posted within 200 feet of an intersection ... visible to
-- traffic approaching from all directions in which the [system] is being utilized to issue citations. ... (2) Locates the
-- system at an intersection and ensures that the system meets the criteria specified in Section 21455.7."
-- (b) "shall commence a program to issue only warning notices for 30 days. ... a public announcement ... at least 30 days
-- before commencing the enforcement program."
-- (c) "Only a governmental agency, in cooperation with a law enforcement agency, may operate ... shall do both of the
-- following: (1) Develop uniform guidelines ... (2) Perform administrative functions ... (A)-(F)"
-- (d) "may be contracted out ... if it maintains overall control and supervision ... However, the activities listed in
-- paragraph (1) of, and subparagraphs (A), (D), (E), and (F) of paragraph (2) of, subdivision (c) shall not be contracted
-- out to the manufacturer or supplier"
-- (h)(1) "shall not include provision for the payment ... based on the number of citations generated" (2) not for contracts
-- before 2004 unless renewed, extended or amended. (3) "shall not consider revenue generation, beyond recovering its actual
-- costs"
-- (j) "This section does not affect a local jurisdiction that utilizes [a system] pursuant to Section 21455.9."
-- Readings: "30 days" means at least 30; all of the listed duties are conditions; overall control is required always.
def systemLawfullyOperated (c : Case) : Verdict :=
  if c.operatedUnder21455_9 then Verdict.notGoverned
  else if requirementsMet c then Verdict.compliant
  else Verdict.notCompliant

/-- True if the requester may see the photographic records under subdivisions (f)(1) and (g): agencies and law enforcement only for the article's purposes; the owner or identified driver only for the photographic evidence of their own alleged violation; nobody else. -/
-- (f)(1) "photographic records made by an automated traffic enforcement system shall be confidential, and shall be made
-- available only to governmental agencies and law enforcement agencies and only for the purposes of this article."
-- (g) "Notwithstanding subdivision (f), the registered owner or an individual identified by the registered owner as the
-- driver ... shall be permitted to review the photographic evidence of the alleged violation."
def mayAccessPhotoRecords (c : Case) : Bool :=
  match c.requester with
  | .governmentAgency => c.forPurposesOfArticle
  | .lawEnforcement => c.forPurposesOfArticle
  | .ownerOrIdentifiedDriver => decide (c.recordKind = RecordKind.evidenceOfOwnAllegedViolation)
  | .other => false

-- Tests
def okCase : Case :=
  { signsWithin200Feet := true
    signsVisibleAllEnforcedDirections := true
    meetsIntersectionAnd21455_7 := true
    warningOnlyDays := 30
    announcementDaysBefore := 30
    operatedByAgencyWithLawEnforcement := true
    guidelinesAdopted := true
    locationGuidelinesEstablished := true
    safetyFindingAdopted := true
    equipmentRegularlyInspected := true
    equipmentCertified := true
    signsInspectedAndMaintained := true
    signalTimingOverseen := true
    onlyApprovedCitationsDelivered := true }

#guard systemLawfullyOperated okCase == Verdict.compliant
#guard systemLawfullyOperated { okCase with warningOnlyDays := 29 } == Verdict.notCompliant
#guard systemLawfullyOperated { okCase with warningOnlyDays := 31 } == Verdict.compliant
#guard systemLawfullyOperated { okCase with announcementDaysBefore := 29 } == Verdict.notCompliant
#guard systemLawfullyOperated { okCase with signsWithin200Feet := false } == Verdict.notCompliant
#guard systemLawfullyOperated { okCase with signsVisibleAllEnforcedDirections := false } == Verdict.notCompliant
#guard systemLawfullyOperated { okCase with meetsIntersectionAnd21455_7 := false } == Verdict.notCompliant
#guard systemLawfullyOperated { okCase with safetyFindingAdopted := false } == Verdict.notCompliant
#guard systemLawfullyOperated { okCase with restrictedActivitiesContractedToSupplier := true } == Verdict.notCompliant
#guard systemLawfullyOperated { okCase with agencyKeepsOverallControl := false } == Verdict.notCompliant
#guard systemLawfullyOperated { okCase with paymentTiedToCitations := true } == Verdict.notCompliant
#guard systemLawfullyOperated { okCase with paymentTiedToCitations := true, contractPre2004Unchanged := true } == Verdict.compliant
#guard systemLawfullyOperated { okCase with consideredRevenueBeyondCosts := true } == Verdict.notCompliant
#guard systemLawfullyOperated { okCase with operatedUnder21455_9 := true, warningOnlyDays := 0 } == Verdict.notGoverned
#guard mayAccessPhotoRecords { requester := .governmentAgency, forPurposesOfArticle := true } == true
#guard mayAccessPhotoRecords { requester := .lawEnforcement, forPurposesOfArticle := false } == false
#guard mayAccessPhotoRecords { requester := .ownerOrIdentifiedDriver, recordKind := .evidenceOfOwnAllegedViolation } == true
#guard mayAccessPhotoRecords { requester := .ownerOrIdentifiedDriver, recordKind := .otherPhotographicRecords } == false
#guard mayAccessPhotoRecords { requester := .other, recordKind := .evidenceOfOwnAllegedViolation, forPurposesOfArticle := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all requirements met, 30/30 days (P01 P02 P04 P05 P06 P07 P09 P11 P12 P13 P14 P15 P16 P17): every requirement met at the limits
#guard (systemLawfullyOperated {signsWithin200Feet := true, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 30, announcementDaysBefore := 30, operatedByAgencyWithLawEnforcement := true, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := true, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := true, agencyKeepsOverallControl := true} == Verdict.compliant)

-- operated under 21455.9 (P34 P35): section does not affect 21455.9 systems
#guard (systemLawfullyOperated {operatedUnder21455_9 := true, signsWithin200Feet := true, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 30, announcementDaysBefore := 30, operatedByAgencyWithLawEnforcement := true, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := true, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := true, agencyKeepsOverallControl := true} == Verdict.notGoverned)

-- 21455.9 with nothing met (P34): not judged here
#guard (systemLawfullyOperated {operatedUnder21455_9 := true} == Verdict.notGoverned)

-- warning period 29 days (P05): warnings only for 30 days
#guard (systemLawfullyOperated {signsWithin200Feet := true, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 29, announcementDaysBefore := 30, operatedByAgencyWithLawEnforcement := true, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := true, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := true, agencyKeepsOverallControl := true} == Verdict.notCompliant)

-- warning 31, announcement 31 (P05 P06): over minimums
#guard (systemLawfullyOperated {signsWithin200Feet := true, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 31, announcementDaysBefore := 31, operatedByAgencyWithLawEnforcement := true, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := true, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := true, agencyKeepsOverallControl := true} == Verdict.compliant)

-- announcement 29 days before (P06): at least 30 days
#guard (systemLawfullyOperated {signsWithin200Feet := true, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 30, announcementDaysBefore := 29, operatedByAgencyWithLawEnforcement := true, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := true, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := true, agencyKeepsOverallControl := true} == Verdict.notCompliant)

-- signs not within 200 feet (P02): sign requirement
#guard (systemLawfullyOperated {signsWithin200Feet := false, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 30, announcementDaysBefore := 30, operatedByAgencyWithLawEnforcement := true, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := true, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := true, agencyKeepsOverallControl := true} == Verdict.notCompliant)

-- restricted activities contracted to supplier (P19): shall not be contracted to manufacturer
#guard (systemLawfullyOperated {signsWithin200Feet := true, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 30, announcementDaysBefore := 30, operatedByAgencyWithLawEnforcement := true, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := true, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := true, agencyKeepsOverallControl := true, restrictedActivitiesContractedToSupplier := true} == Verdict.notCompliant)

-- payment per citation, new contract (P25): per-citation pay prohibited
#guard (systemLawfullyOperated {signsWithin200Feet := true, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 30, announcementDaysBefore := 30, operatedByAgencyWithLawEnforcement := true, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := true, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := true, agencyKeepsOverallControl := true, paymentTiedToCitations := true} == Verdict.notCompliant)

-- payment per citation, unchanged pre-2004 contract (P25 P26): grandfathered contract
#guard (systemLawfullyOperated {signsWithin200Feet := true, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 30, announcementDaysBefore := 30, operatedByAgencyWithLawEnforcement := true, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := true, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := true, agencyKeepsOverallControl := true, paymentTiedToCitations := true, contractPre2004Unchanged := true} == Verdict.compliant)

-- considered revenue beyond costs (P27): shall not consider revenue
#guard (systemLawfullyOperated {signsWithin200Feet := true, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 30, announcementDaysBefore := 30, operatedByAgencyWithLawEnforcement := true, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := true, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := true, agencyKeepsOverallControl := true, consideredRevenueBeyondCosts := true} == Verdict.notCompliant)

-- no safety finding (P12): finding of fact required
#guard (systemLawfullyOperated {signsWithin200Feet := true, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 30, announcementDaysBefore := 30, operatedByAgencyWithLawEnforcement := true, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := false, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := true, agencyKeepsOverallControl := true} == Verdict.notCompliant)

-- not operated with law enforcement (P07): only agency with law enforcement
#guard (systemLawfullyOperated {signsWithin200Feet := true, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 30, announcementDaysBefore := 30, operatedByAgencyWithLawEnforcement := false, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := true, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := true, agencyKeepsOverallControl := true} == Verdict.notCompliant)

-- unapproved citations delivered (P17): only approved citations
#guard (systemLawfullyOperated {signsWithin200Feet := true, signsVisibleAllEnforcedDirections := true, meetsIntersectionAnd21455_7 := true, warningOnlyDays := 30, announcementDaysBefore := 30, operatedByAgencyWithLawEnforcement := true, guidelinesAdopted := true, locationGuidelinesEstablished := true, safetyFindingAdopted := true, equipmentRegularlyInspected := true, equipmentCertified := true, signsInspectedAndMaintained := true, signalTimingOverseen := true, onlyApprovedCitationsDelivered := false, agencyKeepsOverallControl := true} == Verdict.notCompliant)

-- all defaults (P01): nothing met
#guard (systemLawfullyOperated {} == Verdict.notCompliant)

-- access: government agency for article (P21): agencies for article purposes
#guard (mayAccessPhotoRecords {requester := .governmentAgency, recordKind := .otherPhotographicRecords, forPurposesOfArticle := true} == true)

-- access: government agency other purpose (P21): only for article purposes
#guard (mayAccessPhotoRecords {requester := .governmentAgency, recordKind := .otherPhotographicRecords, forPurposesOfArticle := false} == false)

-- access: law enforcement for article (P21): law enforcement allowed
#guard (mayAccessPhotoRecords {requester := .lawEnforcement, recordKind := .otherPhotographicRecords, forPurposesOfArticle := true} == true)

-- access: owner own violation evidence (P24): owner may review own evidence
#guard (mayAccessPhotoRecords {requester := .ownerOrIdentifiedDriver, recordKind := .evidenceOfOwnAllegedViolation, forPurposesOfArticle := true} == true)

-- access: owner other records (P21 P24): only own evidence
#guard (mayAccessPhotoRecords {requester := .ownerOrIdentifiedDriver, recordKind := .otherPhotographicRecords, forPurposesOfArticle := true} == false)

-- access: public (P21): confidential
#guard (mayAccessPhotoRecords {requester := .other, recordKind := .evidenceOfOwnAllegedViolation, forPurposesOfArticle := true} == false)

end CaliforniaLaw.VEH.S21455_5
