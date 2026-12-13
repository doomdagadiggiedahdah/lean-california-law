/-!
# Civil Code § 1786.29

Status: **passed**

## The law

Stats. 2002, Ch. 1030, Sec. 5 (AB 1068, 2001-02 session). In force from 2002-09-28.

**P01** An investigative consumer reporting agency shall provide the following notices on the first page of an investigative consumer report:

**P02** (a) A notice in at least 12-point boldface type setting forth that the report does not guarantee the accuracy or truthfulness of the information as to the subject of the investigation, but only that it is accurately copied from public records, and information generated as a result of identity theft, including evidence of criminal activity, may be inaccurately
associated with the consumer who is the subject of the report.

**P03** (b) An investigative consumer reporting agency shall provide a consumer seeking to obtain a copy of a report or making a request to review a file, a written notice in simple, plain English and Spanish setting forth the terms and conditions of his or her right to receive all disclosures, as provided in Section 1786.26.
-/

/-!
## Choices made where the text is open

- P02: the 12-point minimum and boldface are given only as a number; boldface itself is not modelled.
- P03: the notice content (terms of the right under Section 1786.26) and the English/Spanish requirement are not modelled beyond the duty to give it.
- P03: timing of the written notice is not stated; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The boldface requirement and the required notice content in P02, and the English plus Spanish requirement in P03, are not modeled as facts, so a defective notice cannot be checked.
-/

namespace CaliforniaLaw.CIV.S1786_29

/-- Facts about one agency and one situation (CIV 1786.29). -/
structure Case where
  /-- The agency is an investigative consumer reporting agency (P01). -/
  isInvestigativeAgency : Bool := false
  /-- An investigative consumer report is being issued (P01). -/
  issuingInvestigativeReport : Bool := false
  /-- A consumer seeks to obtain a copy of a report or requests to review a file (P03). -/
  consumerRequestsCopyOrReview : Bool := false
  deriving DecidableEq, Repr

/-- True if the agency must put the P02 notice (not a guarantee of accuracy, only copied from public records, identity theft may cause misassociation) on the first page of the report (P01, P02). Does not cover type quality. -/
-- "An investigative consumer reporting agency shall provide the following notices on the first page of
-- an investigative consumer report: (a) A notice ... setting forth that the report does not guarantee
-- the accuracy or truthfulness of the information ..."
def mustGiveFirstPageNotice (c : Case) : Bool :=
  c.isInvestigativeAgency && c.issuingInvestigativeReport

/-- Minimum type size in points for the first-page notice, which must also be boldface (P02). -/
-- "A notice in at least 12-point boldface type"
def firstPageNoticeMinPoints (c : Case) : Nat :=
  12

/-- True if the agency must give the consumer a written notice in plain English and Spanish of the terms of the right to receive disclosures under Section 1786.26 (P03). -/
-- (b) "An investigative consumer reporting agency shall provide a consumer seeking to obtain a copy of
-- a report or making a request to review a file, a written notice in simple, plain English and Spanish
-- setting forth the terms and conditions of his or her right to receive all disclosures"
def mustGiveWrittenRightsNotice (c : Case) : Bool :=
  c.isInvestigativeAgency && c.consumerRequestsCopyOrReview

-- Tests
#guard mustGiveFirstPageNotice { isInvestigativeAgency := true, issuingInvestigativeReport := true }
#guard !(mustGiveFirstPageNotice { isInvestigativeAgency := true })
#guard !(mustGiveFirstPageNotice { issuingInvestigativeReport := true })
#guard !(mustGiveFirstPageNotice {})
#guard firstPageNoticeMinPoints {} == 12
#guard firstPageNoticeMinPoints { isInvestigativeAgency := true, issuingInvestigativeReport := true } == 12
#guard mustGiveWrittenRightsNotice { isInvestigativeAgency := true, consumerRequestsCopyOrReview := true }
#guard !(mustGiveWrittenRightsNotice { isInvestigativeAgency := true })
#guard !(mustGiveWrittenRightsNotice { consumerRequestsCopyOrReview := true })
#guard !(mustGiveWrittenRightsNotice {})

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agency issuing a report (P01 P02): notice required on first page of the report
#guard (mustGiveFirstPageNotice {isInvestigativeAgency := true, issuingInvestigativeReport := true} == true)

-- agency not issuing a report (P01): no report, no first page
#guard (mustGiveFirstPageNotice {isInvestigativeAgency := true, issuingInvestigativeReport := false} == false)

-- non-agency issuing a report (P01): duty is on investigative consumer reporting agencies
#guard (mustGiveFirstPageNotice {isInvestigativeAgency := false, issuingInvestigativeReport := true} == false)

-- nothing true (P01): no agency, no report
#guard (mustGiveFirstPageNotice {} == false)

-- type size default (P02): at least 12-point type
#guard (firstPageNoticeMinPoints {} == 12)

-- type size when issuing (P02): at least 12-point type
#guard (firstPageNoticeMinPoints {isInvestigativeAgency := true, issuingInvestigativeReport := true} == 12)

-- rights notice: agency and consumer request (P03): consumer seeking copy or review must get written notice
#guard (mustGiveWrittenRightsNotice {isInvestigativeAgency := true, consumerRequestsCopyOrReview := true} == true)

-- rights notice: no request (P03): duty is triggered by consumer seeking a copy or review
#guard (mustGiveWrittenRightsNotice {isInvestigativeAgency := true, consumerRequestsCopyOrReview := false} == false)

-- rights notice: not an agency (P03): duty is on investigative consumer reporting agencies
#guard (mustGiveWrittenRightsNotice {isInvestigativeAgency := false, consumerRequestsCopyOrReview := true} == false)

-- rights notice without issuing report (P03): P03 does not depend on issuing a report
#guard (mustGiveWrittenRightsNotice {isInvestigativeAgency := true, issuingInvestigativeReport := false, consumerRequestsCopyOrReview := true} == true)

-- issuing report, no request: rights notice not required (P01 P03): no consumer request
#guard (mustGiveWrittenRightsNotice {isInvestigativeAgency := true, issuingInvestigativeReport := true, consumerRequestsCopyOrReview := false} == false)

-- issuing report, no request: first page notice still required (P01 P02): first-page notice does not depend on a consumer request
#guard (mustGiveFirstPageNotice {isInvestigativeAgency := true, issuingInvestigativeReport := true, consumerRequestsCopyOrReview := false} == true)

-- all true: both notices (P01 P02 P03): both duties apply
#guard ((mustGiveFirstPageNotice {isInvestigativeAgency := true, issuingInvestigativeReport := true, consumerRequestsCopyOrReview := true} && mustGiveWrittenRightsNotice {isInvestigativeAgency := true, issuingInvestigativeReport := true, consumerRequestsCopyOrReview := true}) == true)

end CaliforniaLaw.CIV.S1786_29
