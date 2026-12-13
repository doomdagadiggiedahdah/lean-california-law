/-!
# Civil Code § 1786.20

Status: **passed**

## The law

Stats. 2010, Ch. 481, Sec. 2 (SB 909, 2009-10 session). In force from 2011-01-01.

**P01** (a) An investigative consumer reporting agency shall maintain reasonable procedures designed to avoid violations of Section 1786.18 and to limit furnishing of investigative consumer reports for the purposes listed under Section 1786.12.

**P02** These procedures shall require that prospective users of the information identify themselves, certify the purposes for which the information is sought and that the
information will be used for no other purposes, and make the certifications described in paragraph (4) of subdivision (a) of Section 1786.16.

**P03** From the effective date of this title, the investigative consumer reporting agency shall keep a record of the purposes for which information is sought, as stated by the user.

**P04** The investigative consumer reporting agency may assume that the purpose for which a user seeks information remains the same as that which a user has previously stated.

**P05** The investigative consumer reporting agency shall inform the user that the user is obligated to notify the agency of any change in the purpose for which information will be used.

**P06** An investigative consumer reporting agency shall make a reasonable effort to verify the identity of a new prospective user and the uses certified by the prospective user prior to furnishing the user any investigative consumer reports.

**P07** An investigative consumer reporting agency may not furnish an investigative consumer report to a person unless it has a
written agreement that the investigative consumer reports will be used by that person only for purposes listed in Section 1786.12.

**P08** (b) Whenever an investigative consumer reporting agency prepares an investigative consumer report, it shall follow reasonable procedures to assure maximum possible accuracy of the information concerning the individual about whom the report relates.

**P09** An investigative consumer reporting agency shall retain the investigative consumer report for two years after the report is provided.

**P10** (c) An investigative consumer reporting agency may not make an inquiry for the purpose of preparing an investigative consumer report on a consumer for employment purposes if the making of the inquiry by an employer or prospective employer of the consumer would violate applicable federal or state equal employment opportunity law or regulation.

**P11** (d) (1) An investigative consumer reporting agency doing business in this state shall conspicuously post, as defined in subdivision (b) of Section 22577 of the Business and Professions Code, on its primary Internet Web site information describing its privacy practices with respect to its preparation and processing of investigative consumer reports.

**P12** If the investigative consumer reporting agency does not have an Internet Web site, it shall, upon request, mail a written copy of the privacy statement to consumers.

**P13** The privacy statement shall conspicuously include, but not be limited to, both of the following:

**P14** (A) A statement entitled “Personal Information Disclosure:

**P15** United States or Overseas,” that indicates whether the personal information will be transferred to third parties outside the United States or its territories.

**P16** (B) A separate section that includes the name, mailing address, e-mail address, and telephone number of the investigative consumer reporting agency representatives who can assist a consumer with additional information regarding the investigative consumer reporting agency’s privacy practices or policies in the event of a compromise of his or her information.

**P17** (2) For purposes of this subdivision, “third party” shall include, but not be limited to, a contractor, foreign affiliate, wholly owned entity, or an employee of the investigative consumer reporting agency.

**P18** (e) An investigative consumer reporting agency shall be liable to a consumer who is the subject of a report if the consumer is harmed by any unauthorized access of the consumer’s personally identifiable information, act, or omission that occurs outside the United
States or its territories as a result of the investigative consumer reporting agency negligently preparing or processing an investigative consumer report, or portion thereof, outside of the United States or its territories.

**P19** Liability shall be in an amount equal to the sum of (1) any actual damages sustained by the consumer as a result of the unauthorized access, and (2) in the case of any successful action to enforce any liability under this section, the costs of the action together with reasonable attorney’s fees, as determined by the court.
-/

/-!
## Choices made where the text is open

- P02 says prospective users must identify and certify; I required this only for new users (as the header describes). Should it apply to every user?
- P01 and P08 "reasonable procedures" are left to a court and are not modelled.
- P19: I allowed costs and fees only in a successful action, and added them to actual damages even when actual damages are 0. Is that right?
- P18: I treated the three harm/negligence facts as all required, with the harm and the negligent processing both outside the US.
- The list of facts has no facts for the duties in P03, P04, P05, P09 (records, retention, notices) or the privacy statement in P11-P17, so they are not modelled.
- An existing (not new) user with a written agreement who did not identify itself and certify purposes: P02 sets this as a procedure requirement, and P04 lets the agency assume a previously stated purpose stays the same, so it is not clear whether furnishing is barred.
- Liability when the consumer is harmed but actual damages are 0 and a successful action is brought: it is not clear whether costs and fees alone are owed.
-/

/-!
## Points a checker marked as unclear or missing

- P02 requires that the procedures make prospective users identify themselves and certify purposes, and it does not limit this to new users. The code checks userIdentifiedAndCertified only when newUser is true. P04 lets the agency assume a returning user's earlier stated purpose still holds, which supports the code's reading. Under that reading a returning user's earlier certification carries forward.
- mayFurnishReport has no fact for whether the user made the 1786.16(a)(4) certifications (P02). It folds that into userIdentifiedAndCertified, whose doc does not mention it.
- The code does not model the duties in P03, P05, P08, P09 (keep the report two years), or P11-P17 (privacy statement contents, mailing it when there is no website, the meaning of third party). No function answers questions about them, so they cannot produce wrong outputs, but they are not covered.
-/

namespace CaliforniaLaw.CIV.S1786_20

/-- Facts about an investigative consumer reporting agency (the agency) and one report or inquiry. -/
structure Case where
  /-- The agency has a written agreement with the person that reports will be used only for purposes listed in Section 1786.12 (P07). -/
  hasWrittenAgreement : Bool := false
  /-- The person is a new prospective user (P06). -/
  newUser : Bool := false
  /-- The agency made a reasonable effort to verify the new user's identity and certified uses before furnishing (P06). -/
  verifiedIdentityAndUses : Bool := false
  /-- The user identified itself and certified purposes and no other use (P02). -/
  userIdentifiedAndCertified : Bool := false
  /-- The inquiry/report is for employment purposes (P10). -/
  employmentPurpose : Bool := false
  /-- The inquiry by an employer or prospective employer would violate federal or state equal employment opportunity law or regulation (P10). -/
  inquiryWouldViolateEEO : Bool := false
  /-- The person claiming is the consumer who is the subject of the report (P18). -/
  consumerIsSubject : Bool := false
  /-- The consumer was harmed by unauthorized access to personally identifiable information, or an act or omission, occurring outside the United States or its territories (P18). -/
  harmOutsideUS : Bool := false
  /-- The harm resulted from the agency negligently preparing or processing the report (or part) outside the United States or its territories (P18). -/
  negligentProcessingOutsideUS : Bool := false
  /-- Actual damages sustained by the consumer from the unauthorized access, in cents (P19). -/
  actualDamagesCents : Nat := 0
  /-- A successful action to enforce liability was brought (P19). -/
  successfulAction : Bool := false
  /-- Costs of the action in cents (P19). -/
  costsCents : Nat := 0
  /-- Reasonable attorney's fees as determined by the court, in cents (P19). -/
  attorneyFeesCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if the agency may furnish an investigative consumer report to the person: requires a written agreement (P07), and for a new user, verification (P06) and identification/certification (P02). Does not cover Section 1786.12 purposes beyond the agreement. -/
-- P07: "may not furnish an investigative consumer report to a person unless it has a written agreement
-- that the investigative consumer reports will be used by that person only for purposes listed in Section 1786.12."
-- P06: "shall make a reasonable effort to verify the identity of a new prospective user and the uses certified
-- by the prospective user prior to furnishing the user any investigative consumer reports."
-- P02: "prospective users of the information identify themselves, certify the purposes ..."
-- Reading chosen: identification/certification is required only for new users (as the header says).
def mayFurnishReport (c : Case) : Bool :=
  c.hasWrittenAgreement && (!c.newUser || (c.verifiedIdentityAndUses && c.userIdentifiedAndCertified))

/-- True if the agency may make an inquiry to prepare a report for employment purposes: false when employment purpose and the employer's inquiry would violate EEO law (P10). -/
-- P10: "may not make an inquiry for the purpose of preparing an investigative consumer report on a consumer
-- for employment purposes if the making of the inquiry by an employer or prospective employer of the consumer
-- would violate applicable federal or state equal employment opportunity law or regulation."
def mayMakeEmploymentInquiry (c : Case) : Bool :=
  !(c.employmentPurpose && c.inquiryWouldViolateEEO)

/-- Agency's liability to the consumer, in cents: actual damages plus, if a successful action, costs and attorney's fees (P18-P19); 0 if not liable. Does not cover other remedies. -/
-- P18: "shall be liable to a consumer who is the subject of a report if the consumer is harmed by any
-- unauthorized access ... that occurs outside the United States or its territories as a result of the
-- investigative consumer reporting agency negligently preparing or processing ... outside of the United States"
-- P19: "the sum of (1) any actual damages ..., and (2) in the case of any successful action ..., the costs of
-- the action together with reasonable attorney's fees, as determined by the court."
def liabilityCents (c : Case) : Nat :=
  if c.consumerIsSubject && c.harmOutsideUS && c.negligentProcessingOutsideUS then
    c.actualDamagesCents + (if c.successfulAction then c.costsCents + c.attorneyFeesCents else 0)
  else 0

#guard mayFurnishReport { hasWrittenAgreement := true } == true
#guard mayFurnishReport {} == false
#guard mayFurnishReport { hasWrittenAgreement := true, newUser := true } == false
#guard mayFurnishReport { hasWrittenAgreement := true, newUser := true, verifiedIdentityAndUses := true } == false
#guard mayFurnishReport { hasWrittenAgreement := true, newUser := true, verifiedIdentityAndUses := true, userIdentifiedAndCertified := true } == true
#guard mayFurnishReport { newUser := true, verifiedIdentityAndUses := true, userIdentifiedAndCertified := true } == false
#guard mayMakeEmploymentInquiry { employmentPurpose := true, inquiryWouldViolateEEO := true } == false
#guard mayMakeEmploymentInquiry { employmentPurpose := true } == true
#guard mayMakeEmploymentInquiry { inquiryWouldViolateEEO := true } == true
#guard liabilityCents { consumerIsSubject := true, harmOutsideUS := true, negligentProcessingOutsideUS := true, actualDamagesCents := 1000 } == 1000
#guard liabilityCents { consumerIsSubject := true, harmOutsideUS := true, negligentProcessingOutsideUS := true, actualDamagesCents := 1000, successfulAction := true, costsCents := 200, attorneyFeesCents := 300 } == 1500
#guard liabilityCents { consumerIsSubject := true, harmOutsideUS := true, negligentProcessingOutsideUS := true, actualDamagesCents := 1000, costsCents := 200, attorneyFeesCents := 300 } == 1000
#guard liabilityCents { consumerIsSubject := true, harmOutsideUS := true, actualDamagesCents := 1000 } == 0
#guard liabilityCents { harmOutsideUS := true, negligentProcessingOutsideUS := true, actualDamagesCents := 1000 } == 0
#guard liabilityCents { consumerIsSubject := true, harmOutsideUS := true, negligentProcessingOutsideUS := true, successfulAction := true, costsCents := 200 } == 200

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no written agreement, nothing else (P07): may not furnish unless it has a written agreement
#guard (mayFurnishReport {} == false)

-- new user, all steps done, no written agreement (P02 P06 P07): written agreement is required in every case
#guard (mayFurnishReport { newUser := true, verifiedIdentityAndUses := true, userIdentifiedAndCertified := true } == false)

-- existing user, identified, no written agreement (P07): written agreement is required
#guard (mayFurnishReport { userIdentifiedAndCertified := true } == false)

-- new user with agreement, verified and certified (P02 P06 P07): all requirements met
#guard (mayFurnishReport { hasWrittenAgreement := true, newUser := true, verifiedIdentityAndUses := true, userIdentifiedAndCertified := true } == true)

-- new user with agreement and certification, not verified (P06): verification of new user must come before furnishing any report
#guard (mayFurnishReport { hasWrittenAgreement := true, newUser := true, userIdentifiedAndCertified := true } == false)

-- new user with agreement, verified, not identified/certified (P02): prospective users must identify themselves and certify purposes
#guard (mayFurnishReport { hasWrittenAgreement := true, newUser := true, verifiedIdentityAndUses := true } == false)

-- existing user with agreement and certification, no verification (P06 P07): verification duty in P06 is only for a new prospective user
#guard (mayFurnishReport { hasWrittenAgreement := true, userIdentifiedAndCertified := true } == true)

-- existing user with agreement, certification and verification (P07): all requirements met
#guard (mayFurnishReport { hasWrittenAgreement := true, verifiedIdentityAndUses := true, userIdentifiedAndCertified := true } == true)

-- no facts: inquiry allowed (P10): no employment purpose, no EEO bar
#guard (mayMakeEmploymentInquiry {} == true)

-- employment purpose, no EEO violation (P10): bar applies only if employer's inquiry would violate EEO law
#guard (mayMakeEmploymentInquiry { employmentPurpose := true } == true)

-- employment purpose, inquiry would violate EEO (P10): may not make the inquiry
#guard (mayMakeEmploymentInquiry { employmentPurpose := true, inquiryWouldViolateEEO := true } == false)

-- not employment purpose, EEO flag set (P10): P10 only restricts inquiries for employment purposes
#guard (mayMakeEmploymentInquiry { inquiryWouldViolateEEO := true } == true)

-- liable, damages only, no successful action (P18 P19): costs and fees only in a successful action
#guard (liabilityCents { consumerIsSubject := true, harmOutsideUS := true, negligentProcessingOutsideUS := true, actualDamagesCents := 10000, costsCents := 500, attorneyFeesCents := 700 } == 10000)

-- liable, successful action (P18 P19): 10000 + 500 + 700 = 11200
#guard (liabilityCents { consumerIsSubject := true, harmOutsideUS := true, negligentProcessingOutsideUS := true, actualDamagesCents := 10000, successfulAction := true, costsCents := 500, attorneyFeesCents := 700 } == 11200)

-- no negligent processing outside US (P18): liability requires negligent preparing or processing outside the US
#guard (liabilityCents { consumerIsSubject := true, harmOutsideUS := true, actualDamagesCents := 10000, successfulAction := true, costsCents := 500, attorneyFeesCents := 700 } == 0)

-- harm not outside US (P18): the access, act or omission must occur outside the US
#guard (liabilityCents { consumerIsSubject := true, negligentProcessingOutsideUS := true, actualDamagesCents := 10000, successfulAction := true, costsCents := 500, attorneyFeesCents := 700 } == 0)

-- claimant not subject of report (P18): liable only to the consumer who is the subject of the report
#guard (liabilityCents { harmOutsideUS := true, negligentProcessingOutsideUS := true, actualDamagesCents := 10000, successfulAction := true, costsCents := 500, attorneyFeesCents := 700 } == 0)

-- liable, successful action, different amounts (P19): 1 + 20 + 300 = 321
#guard (liabilityCents { consumerIsSubject := true, harmOutsideUS := true, negligentProcessingOutsideUS := true, actualDamagesCents := 1, successfulAction := true, costsCents := 20, attorneyFeesCents := 300 } == 321)

-- nothing at all (P18): no liability conditions met
#guard (liabilityCents {} == 0)

end CaliforniaLaw.CIV.S1786_20
