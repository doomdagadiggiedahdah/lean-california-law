/-!
# Civil Code § 1786.28

Status: **passed**

## The law

Stats. 2001, Ch. 354, Sec. 15 (AB 655, 2001-02 session). In force from 2002-01-01.

**P01** (a) Each investigative consumer reporting agency that collects, assembles, evaluates, compiles, reports, transmits, transfers, or communicates items of information concerning consumers which are matters of public record shall specify in any report containing public record information the source from which this information was obtained, including the particular court, if applicable, and the date that this information was initially reported or publicized.

**P02** (b) A consumer
reporting agency which furnishes a consumer report for employment purposes and which for that purpose compiles, collects, assembles, evaluates, reports, transmits, transfers, or communicates items of information on consumers which are matters of public record and are likely to have an adverse effect upon a consumer’s ability to obtain employment shall in addition maintain strict procedures designed to insure that whenever public record information which is likely to have an adverse effect on a consumer’s ability to obtain employment is reported it is complete and up to date.

**P03** For purposes of this paragraph, items of public record relating to arrests, indictments, convictions, suits, tax liens, and outstanding judgments shall be considered up to date if the current public record status of the item at the time of the report is reported.
-/

/-!
## Choices made where the text is open

- P03 says "For purposes of this paragraph": it is unclear whether this means the second paragraph of (b) only or all of section 1786.28. Modelled as the deeming rule applying to the (b) duty.
- P02 binds any "consumer reporting agency" while P01 binds only "investigative" agencies; the header's flags are used as given.
- P01 "collects ... or communicates" activity and "any report containing public record information" are both reduced to the two header flags.
- Whether deemedUpToDate requires the (b) employment-report context ("For purposes of this paragraph") when the item is listed and its current status is reported but the report is not for employment or not adverse.
-/

/-!
## Points a checker marked as unclear or missing

- there is no fact for whether the report actually states the source, the court (if applicable) and the initial report date, or whether the information is complete. The code covers only whether the duties apply.
-/

namespace CaliforniaLaw.CIV.S1786_28

/-- Facts about one report and agency (CIV 1786.28). -/
structure Case where
  /-- The agency is an investigative consumer reporting agency that collects or reports public record information about consumers (P01). -/
  isInvestigativeAgency : Bool := false
  /-- The report contains public record information (P01). -/
  reportHasPublicRecordInfo : Bool := false
  /-- The agency is a consumer reporting agency furnishing a consumer report for employment purposes (P02). -/
  isEmploymentPurposeReport : Bool := false
  /-- The report includes public record information likely to have an adverse effect on the consumer's ability to obtain employment (P02). -/
  infoLikelyAdverseToEmployment : Bool := false
  /-- The public record item relates to an arrest, indictment, conviction, suit, tax lien, or outstanding judgment (P03). -/
  itemIsArrestIndictmentConvictionSuitLienJudgment : Bool := false
  /-- The report states the item's current public record status as of the time of the report (P03). -/
  reportsCurrentStatusAtTimeOfReport : Bool := false
  deriving DecidableEq, Repr

/-- True if the agency must specify in the report the source of public record information (including the court if applicable and the date first reported or publicized) (P01). Does not cover whether the report actually does so. -/
-- "Each investigative consumer reporting agency that collects, assembles, ... items of
-- information concerning consumers which are matters of public record shall specify in any
-- report containing public record information the source from which this information was
-- obtained, including the particular court, if applicable, and the date that this information
-- was initially reported or publicized."
def mustSpecifySource (c : Case) : Bool :=
  c.isInvestigativeAgency && c.reportHasPublicRecordInfo

/-- True if the agency must maintain strict procedures to insure adverse public record information reported is complete and up to date (P02). Does not cover whether procedures are adequate. -/
-- "A consumer reporting agency which furnishes a consumer report for employment purposes and
-- which ... communicates items of information ... which are matters of public record and are
-- likely to have an adverse effect upon a consumer's ability to obtain employment shall in
-- addition maintain strict procedures designed to insure that ... it is complete and up to date."
def mustMaintainStrictProcedures (c : Case) : Bool :=
  c.isEmploymentPurposeReport && c.infoLikelyAdverseToEmployment

/-- True if the item is considered up to date under P03 (an arrest, indictment, conviction, suit, tax lien or outstanding judgment whose current status at report time is reported). False means the deeming rule does not apply, not that the item is out of date. -/
-- "items of public record relating to arrests, indictments, convictions, suits, tax liens, and
-- outstanding judgments shall be considered up to date if the current public record status of
-- the item at the time of the report is reported."
def deemedUpToDate (c : Case) : Bool :=
  c.itemIsArrestIndictmentConvictionSuitLienJudgment && c.reportsCurrentStatusAtTimeOfReport

#guard mustSpecifySource { isInvestigativeAgency := true, reportHasPublicRecordInfo := true } = true
#guard mustSpecifySource { isInvestigativeAgency := true } = false
#guard mustSpecifySource { reportHasPublicRecordInfo := true } = false
#guard mustSpecifySource {} = false
#guard mustMaintainStrictProcedures { isEmploymentPurposeReport := true, infoLikelyAdverseToEmployment := true } = true
#guard mustMaintainStrictProcedures { isEmploymentPurposeReport := true } = false
#guard mustMaintainStrictProcedures { infoLikelyAdverseToEmployment := true } = false
#guard mustMaintainStrictProcedures {} = false
#guard deemedUpToDate { itemIsArrestIndictmentConvictionSuitLienJudgment := true, reportsCurrentStatusAtTimeOfReport := true } = true
#guard deemedUpToDate { itemIsArrestIndictmentConvictionSuitLienJudgment := true } = false
#guard deemedUpToDate { reportsCurrentStatusAtTimeOfReport := true } = false
#guard deemedUpToDate {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- investigative agency, report has public record (P01): shall specify source in any report containing public record information
#guard (mustSpecifySource {isInvestigativeAgency := true, reportHasPublicRecordInfo := true} == true)

-- investigative agency, no public record in report (P01): duty attaches to reports containing public record info
#guard (mustSpecifySource {isInvestigativeAgency := true, reportHasPublicRecordInfo := false} == false)

-- not investigative agency (P01): (a) applies to investigative agencies
#guard (mustSpecifySource {isInvestigativeAgency := false, reportHasPublicRecordInfo := true} == false)

-- employment report, adverse info (P02): (b) duty
#guard (mustMaintainStrictProcedures {isEmploymentPurposeReport := true, infoLikelyAdverseToEmployment := true} == true)

-- employment report, not adverse (P02): requires adverse public record info
#guard (mustMaintainStrictProcedures {isEmploymentPurposeReport := true, infoLikelyAdverseToEmployment := false} == false)

-- not employment report, adverse info (P02): requires employment purpose
#guard (mustMaintainStrictProcedures {isEmploymentPurposeReport := false, infoLikelyAdverseToEmployment := true} == false)

-- employment adverse, also investigative with public record (P01 P02): in addition to (a)
#guard (mustMaintainStrictProcedures {isInvestigativeAgency := true, reportHasPublicRecordInfo := true, isEmploymentPurposeReport := true, infoLikelyAdverseToEmployment := true} == true)

-- both duties together (P01 P02): (a) still applies
#guard (mustSpecifySource {isInvestigativeAgency := true, reportHasPublicRecordInfo := true, isEmploymentPurposeReport := true, infoLikelyAdverseToEmployment := true} == true)

-- listed item with current status, employment context (P02 P03): considered up to date
#guard (deemedUpToDate {isEmploymentPurposeReport := true, infoLikelyAdverseToEmployment := true, itemIsArrestIndictmentConvictionSuitLienJudgment := true, reportsCurrentStatusAtTimeOfReport := true} == true)

-- listed item without current status (P03): status must be reported
#guard (deemedUpToDate {isEmploymentPurposeReport := true, infoLikelyAdverseToEmployment := true, itemIsArrestIndictmentConvictionSuitLienJudgment := true, reportsCurrentStatusAtTimeOfReport := false} == false)

-- unlisted item with current status (P03): deeming rule only for listed items
#guard (deemedUpToDate {isEmploymentPurposeReport := true, infoLikelyAdverseToEmployment := true, itemIsArrestIndictmentConvictionSuitLienJudgment := false, reportsCurrentStatusAtTimeOfReport := true} == false)

-- neither (P03): rule does not apply
#guard (deemedUpToDate {isEmploymentPurposeReport := true, infoLikelyAdverseToEmployment := true} == false)

end CaliforniaLaw.CIV.S1786_28
