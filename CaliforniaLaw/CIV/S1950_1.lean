/-!
# Civil Code § 1950.1

Status: **passed**

## The law

Stats. 2022, Ch. 288, Sec. 1 (AB 2559, 2021-22 session). In force from 2023-01-01.

**P01** (a) A reusable tenant screening report shall include all of the following information regarding an applicant:

**P02** (1) Name.
(2) Contact information.

**P03** (3) Verification of employment.

**P04** (4) Last known address.
(5) Results of an eviction history check in a manner and for a period of time consistent with applicable law related to the consideration of eviction history in housing.

**P05** (b) A reusable tenant screening
report shall prominently state the date through which the information contained in the report is current.

**P06** (c) A landlord may elect to accept reusable tenant screening reports and may require an applicant to state that there has not been a material change to the information in the reusable tenant screening report.

**P07** (d) Notwithstanding Section 1950.6, if an applicant provides a reusable tenant screening report to a landlord that accepts reusable tenant screening reports, the landlord shall not charge the applicant either of the following:

**P08** (1) A fee for the landlord to access the report.

**P09** (2) An application screening fee.

**P10** (e) As used in this section:

**P11** (1) “Applicant” has the same meaning as defined in Section 1950.6.

**P12** (2) “Application screening fee” has the same meaning as defined in Section 1950.6.

**P13** (3) “Consumer
report” has the same meaning as defined in Section 1681a of Title 15 of the United States Code.

**P14** (4) “Consumer reporting agency” means a person which, for monetary fees, dues, or on a cooperative nonprofit basis, regularly engages in whole or in part in the practice of assembling or evaluating consumer credit information or other information on consumers for the purpose of furnishing consumer reports to third parties and that uses any means or facility of interstate commerce for the purpose of preparing or furnishing consumer reports.

**P15** (5) “Landlord” means an owner of residential rental property or the owner’s agent.

**P16** (6) “Reusable tenant screening report” means a consumer report that meets all of the following criteria:

**P17** (A) Was prepared within the previous 30 days by a consumer reporting agency at the request and expense of an applicant.

**P18** (B) Is made directly available to a landlord for use in the rental application process or is provided through a third-party website that regularly engages in the business of providing a reusable tenant screening report and complies with all state and federal laws pertaining to use and disclosure of information contained in a consumer report by a consumer reporting agency.

**P19** (C) Is available to the landlord at no cost to access or use.

**P20** (f) This section does not affect any other applicable law related to the consideration of criminal history
information in housing, including, but not limited to, Article 24 (commencing with Section 12264) of Subchapter 7 of Chapter 5 of Division 4.1 of Title 2 of the California Code of Regulations and local ordinances governing the information that landlords may review and consider when determining to whom they will rent.

**P21** (g) If an ordinance, resolution, regulation, administrative action, initiative, or other policy adopted by a city, county, or city and county conflicts with this section, the policy that provides greater protections to applicants shall apply.

**P22** (h) This section does not require a landlord to accept
reusable tenant screening reports.
-/

/-!
## Choices made where the text is open

- "Within the previous 30 days": I count a report aged exactly 30 days as qualifying. Please confirm.
- Does the fee ban in (d) depend on the report having all the content required by (a)-(b)? The definition of "reusable tenant screening report" in (e)(6) lists no content criteria, so I did not require it.
- In (e)(6)(B), "and complies with all state and federal laws" could attach to the whole sentence or only to the third-party website; I attach it to the website alternative only.
- "Results of an eviction history check ... consistent with applicable law" depends on other law; the header supplies one yes/no fact.
- Local policies giving applicants greater protection (P21) can override this section; not modelled, as the header says.
- Header gap: no fact for the landlord's request for a no-material-change statement (P06), and none for whether the person charging is a landlord or the landlord's agent (P15).
- Whether feesForbidden requires the report to meet the content requirements of (a)-(b) (P01-P05), or only the definition in (e)(6) (P16-P19); e.g. a reusable report missing the current-through date given to an accepting landlord.
-/

/-!
## Points a checker marked as unclear or missing

- P01-P05 content requirements ('shall include', 'shall prominently state') are modeled as a separate check, not as a condition of being a reusable report or of the fee bar; the definition in P16 lists only (A)-(C), so this is a fair reading.
- P18 'and complies with all state and federal laws' is attached only to the third-party-website alternative; it could arguably qualify both alternatives.
- P15 'landlord' (owner of residential rental property or agent) is not a fact; a non-residential owner would be treated as covered.
- P21 local policies giving greater protection to applicants are not modeled and could change whether fees are forbidden.
-/

namespace CaliforniaLaw.CIV.S1950_1

/-- Facts about a tenant screening report and rental application. -/
structure Case where
  /-- P13, P16: the report is a consumer report (15 U.S.C. 1681a). -/
  isConsumerReport : Bool := true
  /-- P17: age of the report in days when provided (must have been prepared within the previous 30 days). -/
  reportAgeDays : Nat := 0
  /-- P17: prepared by a consumer reporting agency (P14). -/
  preparedByConsumerReportingAgency : Bool := false
  /-- P17: prepared at the request of the applicant. -/
  requestedByApplicant : Bool := false
  /-- P17: prepared at the expense of the applicant. -/
  paidForByApplicant : Bool := false
  /-- P18: made directly available to a landlord for the rental application process. -/
  madeDirectlyAvailableToLandlord : Bool := false
  /-- P18: provided through a third-party website that regularly engages in the business of providing reusable tenant screening reports. -/
  viaThirdPartyWebsiteRegularlyInBusiness : Bool := false
  /-- P18: that third-party website complies with all state and federal laws on use and disclosure of consumer report information. -/
  thirdPartyWebsiteComplies : Bool := false
  /-- P19: the report is available to the landlord at no cost to access or use. -/
  freeToLandlord : Bool := false
  /-- P02: report includes the applicant's name. -/
  hasName : Bool := false
  /-- P02: report includes contact information. -/
  hasContactInfo : Bool := false
  /-- P03: report includes verification of employment. -/
  hasEmploymentVerification : Bool := false
  /-- P04: report includes the last known address. -/
  hasLastKnownAddress : Bool := false
  /-- P04: report includes results of an eviction history check consistent with applicable law. -/
  hasEvictionHistoryResults : Bool := false
  /-- P05: report prominently states the date through which its information is current. -/
  statesCurrentThroughDate : Bool := false
  /-- P07: the landlord accepts reusable tenant screening reports (P06, P22: landlord is not required to). -/
  landlordAcceptsReports : Bool := false
  /-- P07: the applicant provided a reusable tenant screening report to the landlord. -/
  applicantProvidedReport : Bool := false
  deriving DecidableEq, Repr

/- (e)(6) "'Reusable tenant screening report' means a consumer report that meets all of the following
   criteria: (A) Was prepared within the previous 30 days by a consumer reporting agency at the request
   and expense of an applicant. (B) Is made directly available to a landlord ... or is provided through
   a third-party website that regularly engages in the business ... and complies with all state and
   federal laws ... (C) Is available to the landlord at no cost to access or use."
   Reading: "within the previous 30 days" includes age 30 days; in (B) "and complies" attaches to the
   third-party website alternative only. -/
/-- Whether the report qualifies as a "reusable tenant screening report" (P16-P19). -/
def isReusableReport (c : Case) : Bool :=
  c.isConsumerReport
    && decide (c.reportAgeDays ≤ 30)
    && c.preparedByConsumerReportingAgency && c.requestedByApplicant && c.paidForByApplicant
    && (c.madeDirectlyAvailableToLandlord
        || (c.viaThirdPartyWebsiteRegularlyInBusiness && c.thirdPartyWebsiteComplies))
    && c.freeToLandlord

/- (a) "A reusable tenant screening report shall include all of the following information regarding an
   applicant: (1) Name. (2) Contact information. (3) Verification of employment. (4) Last known address.
   (5) Results of an eviction history check ..." and (b) "shall prominently state the date through which
   the information contained in the report is current." -/
/-- Whether the report includes all the content required of a reusable tenant screening report (P01-P05). Does NOT cover whether it qualifies as reusable. -/
def contentComplete (c : Case) : Bool :=
  c.hasName && c.hasContactInfo && c.hasEmploymentVerification
    && c.hasLastKnownAddress && c.hasEvictionHistoryResults && c.statesCurrentThroughDate

/- (d) "if an applicant provides a reusable tenant screening report to a landlord that accepts
   reusable tenant screening reports, the landlord shall not charge the applicant either of the
   following: (1) A fee for the landlord to access the report. (2) An application screening fee."
   Reading: "either" means both fees are forbidden; content completeness is not a condition. -/
/-- Whether the landlord is prohibited from charging the applicant a fee to access the report or an application screening fee (P07-P09). True means charging is forbidden. Does NOT cover local policies with greater protection. -/
def feesForbidden (c : Case) : Bool :=
  c.landlordAcceptsReports && c.applicantProvidedReport && isReusableReport c

def okReport : Case :=
  { preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true,
    madeDirectlyAvailableToLandlord := true, freeToLandlord := true }

def fullReport : Case :=
  { preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true,
    madeDirectlyAvailableToLandlord := true, freeToLandlord := true,
    hasName := true, hasContactInfo := true, hasEmploymentVerification := true,
    hasLastKnownAddress := true, hasEvictionHistoryResults := true, statesCurrentThroughDate := true }

#guard isReusableReport okReport == true
#guard isReusableReport { okReport with reportAgeDays := 30 } == true
#guard isReusableReport { okReport with reportAgeDays := 31 } == false
#guard isReusableReport { okReport with isConsumerReport := false } == false
#guard isReusableReport { okReport with paidForByApplicant := false } == false
#guard isReusableReport { okReport with freeToLandlord := false } == false
#guard isReusableReport { okReport with madeDirectlyAvailableToLandlord := false } == false
#guard isReusableReport { okReport with madeDirectlyAvailableToLandlord := false, viaThirdPartyWebsiteRegularlyInBusiness := true } == false
#guard isReusableReport { okReport with madeDirectlyAvailableToLandlord := false, viaThirdPartyWebsiteRegularlyInBusiness := true, thirdPartyWebsiteComplies := true } == true
#guard contentComplete fullReport == true
#guard contentComplete { fullReport with hasName := false } == false
#guard contentComplete { fullReport with statesCurrentThroughDate := false } == false
#guard contentComplete okReport == false
#guard feesForbidden { okReport with landlordAcceptsReports := true, applicantProvidedReport := true } == true
#guard feesForbidden { okReport with landlordAcceptsReports := false, applicantProvidedReport := true } == false
#guard feesForbidden { okReport with landlordAcceptsReports := true, applicantProvidedReport := false } == false
#guard feesForbidden { okReport with landlordAcceptsReports := true, applicantProvidedReport := true, reportAgeDays := 31 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- qualifying report (P16 P17 P18 P19): all criteria met
#guard (isReusableReport {reportAgeDays := 5, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := true} == true)

-- age 30 days (P17): within the previous 30 days
#guard (isReusableReport {reportAgeDays := 30, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := true} == true)

-- age 31 days (P17): older than 30 days
#guard (isReusableReport {reportAgeDays := 31, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := true} == false)

-- age 29 days (P17): within 30 days
#guard (isReusableReport {reportAgeDays := 29, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := true} == true)

-- not by CRA (P17): must be prepared by consumer reporting agency
#guard (isReusableReport {reportAgeDays := 5, preparedByConsumerReportingAgency := false, requestedByApplicant := true, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := true} == false)

-- not requested by applicant (P17): at the request of applicant
#guard (isReusableReport {reportAgeDays := 5, preparedByConsumerReportingAgency := true, requestedByApplicant := false, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := true} == false)

-- not paid by applicant (P17): at the expense of applicant
#guard (isReusableReport {reportAgeDays := 5, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := false, madeDirectlyAvailableToLandlord := true, freeToLandlord := true} == false)

-- not free to landlord (P19): must be no cost to landlord
#guard (isReusableReport {reportAgeDays := 5, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := false} == false)

-- not consumer report (P16): must be a consumer report
#guard (isReusableReport {isConsumerReport := false, reportAgeDays := 5, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := true} == false)

-- via compliant third-party website (P18): alternative delivery route
#guard (isReusableReport {reportAgeDays := 5, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, viaThirdPartyWebsiteRegularlyInBusiness := true, thirdPartyWebsiteComplies := true, freeToLandlord := true} == true)

-- via non-compliant website (P18): website must comply with laws
#guard (isReusableReport {reportAgeDays := 5, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, viaThirdPartyWebsiteRegularlyInBusiness := true, thirdPartyWebsiteComplies := false, freeToLandlord := true} == false)

-- no delivery route (P18): neither direct nor via website
#guard (isReusableReport {reportAgeDays := 5, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, freeToLandlord := true} == false)

-- content complete (P01 P02 P03 P04 P05): all items present
#guard (contentComplete {hasName := true, hasContactInfo := true, hasEmploymentVerification := true, hasLastKnownAddress := true, hasEvictionHistoryResults := true, statesCurrentThroughDate := true} == true)

-- missing name (P02): name required
#guard (contentComplete {hasName := false, hasContactInfo := true, hasEmploymentVerification := true, hasLastKnownAddress := true, hasEvictionHistoryResults := true, statesCurrentThroughDate := true} == false)

-- missing eviction history (P04): eviction results required
#guard (contentComplete {hasName := true, hasContactInfo := true, hasEmploymentVerification := true, hasLastKnownAddress := true, hasEvictionHistoryResults := false, statesCurrentThroughDate := true} == false)

-- missing current-through date (P05): must state current-through date
#guard (contentComplete {hasName := true, hasContactInfo := true, hasEmploymentVerification := true, hasLastKnownAddress := true, hasEvictionHistoryResults := true, statesCurrentThroughDate := false} == false)

-- missing employment verification (P03): employment verification required
#guard (contentComplete {hasName := true, hasContactInfo := true, hasEmploymentVerification := false, hasLastKnownAddress := true, hasEvictionHistoryResults := true, statesCurrentThroughDate := true} == false)

-- fees forbidden (P07 P08 P09): reusable report given to accepting landlord
#guard (feesForbidden {reportAgeDays := 5, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := true, hasName := true, hasContactInfo := true, hasEmploymentVerification := true, hasLastKnownAddress := true, hasEvictionHistoryResults := true, statesCurrentThroughDate := true, landlordAcceptsReports := true, applicantProvidedReport := true} == true)

-- landlord does not accept (P07 P22): only landlords that accept reports
#guard (feesForbidden {reportAgeDays := 5, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := true, hasName := true, hasContactInfo := true, hasEmploymentVerification := true, hasLastKnownAddress := true, hasEvictionHistoryResults := true, statesCurrentThroughDate := true, landlordAcceptsReports := false, applicantProvidedReport := true} == false)

-- report not provided (P07): applicant must provide report
#guard (feesForbidden {reportAgeDays := 5, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := true, hasName := true, hasContactInfo := true, hasEmploymentVerification := true, hasLastKnownAddress := true, hasEvictionHistoryResults := true, statesCurrentThroughDate := true, landlordAcceptsReports := true, applicantProvidedReport := false} == false)

-- stale report 31 days (P07 P17): not a reusable report
#guard (feesForbidden {reportAgeDays := 31, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := true, hasName := true, hasContactInfo := true, hasEmploymentVerification := true, hasLastKnownAddress := true, hasEvictionHistoryResults := true, statesCurrentThroughDate := true, landlordAcceptsReports := true, applicantProvidedReport := true} == false)

-- report costs landlord (P07 P19): not reusable
#guard (feesForbidden {reportAgeDays := 5, preparedByConsumerReportingAgency := true, requestedByApplicant := true, paidForByApplicant := true, madeDirectlyAvailableToLandlord := true, freeToLandlord := false, hasName := true, hasContactInfo := true, hasEmploymentVerification := true, hasLastKnownAddress := true, hasEvictionHistoryResults := true, statesCurrentThroughDate := true, landlordAcceptsReports := true, applicantProvidedReport := true} == false)

end CaliforniaLaw.CIV.S1950_1
