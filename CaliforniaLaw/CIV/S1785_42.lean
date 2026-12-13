/-!
# Civil Code § 1785.42

Status: **passed**

## The law

Stats. 1993, Ch. 285, Sec. 9 (AB 1340, 1993-94 session). In force from 1993-08-02.

**P01** (a) “Commercial credit report” means any report provided to a commercial enterprise for a legitimate business purpose, relating to the financial status or payment habits of a commercial enterprise which is the subject of the report.

**P02** It does not include a report subject to Title 1.6 (commencing with Section 1785.1), Title 1.6A (commencing with Section 1786), or a report prepared for commercial insurance underwriting, claims, or auditing purposes.

**P03** The term does not include (1) any report
containing information related to transactions or experiences between the subject and the person making the report; (2) any authorization or approval of a specific extension of credit directly or indirectly by the issuer of a credit card or similar device; or (3) any report in which a person who has been requested by a third party to make a specific extension of credit directly or indirectly to the subject conveys its decision with respect to that request.

**P04** (b) “Commercial credit reporting agency” means any person who, for monetary fees, dues, or on a cooperative nonprofit basis, provides commercial credit reports to third parties.

**P05** (c) “Subject” means the commercial enterprise about which a commercial credit report has been compiled.
-/

/-!
## Choices made where the text is open

- P03 lists three exclusions joined by "or" after "(1) ... ; (2) ... ; or (3)". I read them as separate, any one of which excludes the report.
- Is an agency defined by one report or by its business as a whole? I judge the agency from the report fields given, as the header says.
- The agency definition says "provides commercial credit reports to third parties". I require that the report in the Case is itself a commercial credit report. Is that the intent?
-/

/-!
## Points a checker marked as unclear or missing

- the agency test (P04) is decided from a single report's fields. A person who provides some qualifying reports and some excluded ones cannot be expressed. The agency answer then depends on which report the Case describes.
-/

namespace CaliforniaLaw.CIV.S1785_42

/-- A report and the person who provides it (CIV 1785.42). -/
structure Case where
  /-- P01: the report is provided to a commercial enterprise. -/
  providedToCommercialEnterprise : Bool := true
  /-- P01: it is provided for a legitimate business purpose. -/
  legitimatePurpose : Bool := true
  /-- P01, P05: the report is about the financial status or payment habits of a commercial enterprise (its subject). -/
  aboutCommercialEnterpriseFinances : Bool := true
  /-- P02: the report is subject to Title 1.6 (Section 1785.1 et seq.). -/
  subjectToTitle1_6 : Bool := false
  /-- P02: the report is subject to Title 1.6A (Section 1786 et seq.). -/
  subjectToTitle1_6A : Bool := false
  /-- P02: the report was prepared for commercial insurance underwriting, claims, or auditing purposes. -/
  forInsuranceUnderwritingClaimsAudit : Bool := false
  /-- P03(1): the report contains information related to transactions or experiences between the subject and the person making the report. -/
  ownTransactionsReport : Bool := false
  /-- P03(2): the report is an authorization or approval of a specific extension of credit by the issuer of a credit card or similar device. -/
  creditCardAuthorization : Bool := false
  /-- P03(3): the report is one where a person asked by a third party to extend specific credit to the subject conveys its decision on that request. -/
  decisionOnRequestedCredit : Bool := false
  /-- P04: the person provides commercial credit reports to third parties. -/
  providesReportsToThirdParties : Bool := false
  /-- P04: it does so for monetary fees, dues, or on a cooperative nonprofit basis. -/
  forFeesDuesOrCooperativeNonprofit : Bool := false
  deriving DecidableEq, Repr

/-- True if the report is a "commercial credit report" (P01-P03). -/
/-
  "(a) 'Commercial credit report' means any report provided to a commercial enterprise for a
  legitimate business purpose, relating to the financial status or payment habits of a
  commercial enterprise which is the subject of the report. It does not include a report
  subject to Title 1.6 ..., Title 1.6A ..., or a report prepared for commercial insurance
  underwriting, claims, or auditing purposes. The term does not include (1) ... (2) ... or (3)..."
  All three positive conditions hold and none of the exclusions applies.
-/
def isCommercialCreditReport (c : Case) : Bool :=
  c.providedToCommercialEnterprise && c.legitimatePurpose && c.aboutCommercialEnterpriseFinances &&
    !c.subjectToTitle1_6 && !c.subjectToTitle1_6A && !c.forInsuranceUnderwritingClaimsAudit &&
    !c.ownTransactionsReport && !c.creditCardAuthorization && !c.decisionOnRequestedCredit

/-- True if the person is a "commercial credit reporting agency" (P04): provides commercial credit reports (as decided by the report fields) to third parties for fees, dues, or on a cooperative nonprofit basis. -/
/- "(b) 'Commercial credit reporting agency' means any person who, for monetary fees, dues, or on
   a cooperative nonprofit basis, provides commercial credit reports to third parties." -/
def isCommercialCreditReportingAgency (c : Case) : Bool :=
  isCommercialCreditReport c && c.providesReportsToThirdParties && c.forFeesDuesOrCooperativeNonprofit

#guard isCommercialCreditReport {}
#guard !isCommercialCreditReport { providedToCommercialEnterprise := false }
#guard !isCommercialCreditReport { legitimatePurpose := false }
#guard !isCommercialCreditReport { aboutCommercialEnterpriseFinances := false }
#guard !isCommercialCreditReport { subjectToTitle1_6 := true }
#guard !isCommercialCreditReport { subjectToTitle1_6A := true }
#guard !isCommercialCreditReport { forInsuranceUnderwritingClaimsAudit := true }
#guard !isCommercialCreditReport { ownTransactionsReport := true }
#guard !isCommercialCreditReport { creditCardAuthorization := true }
#guard !isCommercialCreditReport { decisionOnRequestedCredit := true }
#guard isCommercialCreditReportingAgency { providesReportsToThirdParties := true, forFeesDuesOrCooperativeNonprofit := true }
#guard !isCommercialCreditReportingAgency { providesReportsToThirdParties := true }
#guard !isCommercialCreditReportingAgency { forFeesDuesOrCooperativeNonprofit := true }
#guard !isCommercialCreditReportingAgency { providesReportsToThirdParties := true, forFeesDuesOrCooperativeNonprofit := true, ownTransactionsReport := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain commercial credit report (P01): all P01 elements, no exclusion
#guard (isCommercialCreditReport {} == true)

-- not provided to commercial enterprise (P01): must be provided to a commercial enterprise
#guard (isCommercialCreditReport {providedToCommercialEnterprise := false} == false)

-- no legitimate purpose (P01): must be for legitimate business purpose
#guard (isCommercialCreditReport {legitimatePurpose := false} == false)

-- not about enterprise finances (P01): must relate to financial status or payment habits
#guard (isCommercialCreditReport {aboutCommercialEnterpriseFinances := false} == false)

-- Title 1.6 report (P02): excluded
#guard (isCommercialCreditReport {subjectToTitle1_6 := true} == false)

-- Title 1.6A report (P02): excluded
#guard (isCommercialCreditReport {subjectToTitle1_6A := true} == false)

-- insurance underwriting report (P02): excluded
#guard (isCommercialCreditReport {forInsuranceUnderwritingClaimsAudit := true} == false)

-- own transactions report (P03): exclusion (1)
#guard (isCommercialCreditReport {ownTransactionsReport := true} == false)

-- credit card authorization (P03): exclusion (2)
#guard (isCommercialCreditReport {creditCardAuthorization := true} == false)

-- decision on requested credit (P03): exclusion (3)
#guard (isCommercialCreditReport {decisionOnRequestedCredit := true} == false)

-- agency for fees (P04): provides commercial credit reports to third parties for fees
#guard (isCommercialCreditReportingAgency {providesReportsToThirdParties := true, forFeesDuesOrCooperativeNonprofit := true} == true)

-- provides but not for fees (P04): needs fees, dues or cooperative nonprofit basis
#guard (isCommercialCreditReportingAgency {providesReportsToThirdParties := true} == false)

-- fees but no third parties (P04): must provide to third parties
#guard (isCommercialCreditReportingAgency {forFeesDuesOrCooperativeNonprofit := true} == false)

-- agency of excluded reports (P03 P04): reports provided are not commercial credit reports
#guard (isCommercialCreditReportingAgency {ownTransactionsReport := true, providesReportsToThirdParties := true, forFeesDuesOrCooperativeNonprofit := true} == false)

-- agency of insurance reports (P02 P04): reports provided are not commercial credit reports
#guard (isCommercialCreditReportingAgency {forInsuranceUnderwritingClaimsAudit := true, providesReportsToThirdParties := true, forFeesDuesOrCooperativeNonprofit := true} == false)

-- default not agency (P04): does not provide to third parties for fees
#guard (isCommercialCreditReportingAgency {} == false)

end CaliforniaLaw.CIV.S1785_42
