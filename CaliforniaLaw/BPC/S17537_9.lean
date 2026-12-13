/-!
# Business and Professions Code § 17537.9

Status: **passed**

## The law

Stats. 2011, Ch. 269, Sec. 2 (AB 75, 2011-12 session). In force from 2012-01-01.

**P01** (a) It is unlawful for any person to make any untrue or misleading statements in any manner in connection with the offering or performance of an assessment reduction filing service.

**P02** For the purposes of this section, an “untrue or misleading statement” includes, but is not limited to, any representation that any of the following is true:

**P03** (1) The preparation of a request for review or an assessment
appeal application will result in a guaranteed reduction of property taxes.

**P04** (2) A fee is required in order for the county to process a reduction of a property’s assessed value where the county has no applicable fee.

**P05** (3) The offeror of the assessment reduction filing service will be physically present to represent the person to whom a solicitation is made before county assessor staff, an assessment appeals board, county board of equalization, or an assessment hearing officer, unless the fee includes this service.

**P06** (4) The offeror of the assessment reduction filing service will prepare or complete informal assessor review data or prepare or complete the application in full, with the exception of the property owner’s signature, on behalf of the person to whom a solicitation is made, unless the fee includes this
service.

**P07** (5) The offeror of the assessment reduction filing service has a file or record covering a person to whom a solicitation is made.

**P08** (6) The offeror of the assessment reduction filing service is, or is affiliated with, any governmental entity.

**P09** A violation of this paragraph includes, but is not limited to, the following:

**P10** (A) The misleading use of any governmental seal, emblem, or other similar symbol.

**P11** (B) The use of a business name including the word “appeal” or “tax” and the word “agency,” “assessor,” “board,” “bureau,” “commission,” “department,” “division,” “federal,” “state,” “county,” “city,” or “municipal,” or the name of any city, county, city and county, or any governmental entity.

**P12** (C) The use of an envelope that simulates an envelope containing a government check, tax bill, or government notice or an envelope that otherwise has the capacity to be confused with, or mistaken for, an envelope sent by a governmental entity.

**P13** (D) The use of an envelope or outside cover or wrapper in which a solicitation is mailed that does not bear on its face in capital letters and in conspicuous and legible type the following notice:
“THIS IS NOT A GOVERNMENT DOCUMENT.”

**P14** (7) A late fee is required if the person to whom the solicitation is sent fails to respond to the offeror of the assessment reduction filing service by a date stated in the solicitation.

**P15** (b) (1) It is unlawful to offer to perform an assessment reduction filing service without making the following disclosure:
“THIS ASSESSMENT REDUCTION FILING SERVICE IS NOT ASSOCIATED WITH ANY GOVERNMENT AGENCY.

**P16** IF YOU DISAGREE WITH THE ASSESSED VALUE OF YOUR PROPERTY, YOU HAVE THE RIGHT TO AN INFORMAL ASSESSMENT REVIEW, AT NO COST, BY CONTACTING THE ASSESSOR’S OFFICE DIRECTLY.

**P17** IF YOU AND THE ASSESSOR CANNOT AGREE TO THE VALUE OF THE PROPERTY OR IF YOU DO NOT WISH TO CONTACT THE ASSESSOR YOU CAN OBTAIN AND FILE AN APPLICATION FOR CHANGED ASSESSMENT WITH THE COUNTY BOARD OF EQUALIZATION OR ASSESSMENT APPEALS BOARD ON YOUR OWN BEHALF.

**P18** AN APPEALS BOARD HAS THE AUTHORITY TO RAISE PROPERTY VALUES (BUT IN NO CASE HIGHER THAN THE PROPOSITION 13 PROTECTED VALUE) AS WELL AS TO LOWER PROPERTY VALUES.”

**P19** (2) The disclosures specified in paragraph (1) shall be placed at the top of each page of every advertisement or promotional material disseminated by an offeror of an assessment reduction filing service and shall be printed in not less than 12-point boldface font type that is at least 2-point boldface font type sizes larger than the next largest print on the page and enclosed in a box formed by a heavy line.

**P20** (3) The disclosure specified in paragraph (1) shall be recited at the beginning of every oral solicitation and every broadcast advertisement and shall be delivered in printed form as prescribed by paragraph (2) before the time each person who responds to the oral solicitation or broadcast advertisement is obligated to pay for the service.

**P21** (c) (1) No offeror of an assessment reduction filing service shall charge, demand, or collect any money
in connection with a request for review until after the request is filed with the assessor.

**P22** (2) No offeror of an assessment reduction filing service shall charge, demand, or collect any money in connection with an assessment appeal application until after the application is filed with the clerk of the assessment appeals board.

**P23** (d) For the purposes of this section, the following definitions apply:

**P24** (1) “Assessment reduction filing service” means any service performed or offered to be performed for compensation in connection with the preparation or completion of an application or request of any kind for reduction in assessment of residential property or in connection with the assistance in any manner of another person to either (A) prepare or complete an application or request of any kind for reduction in assessment of
residential property or (B) provide comparable sales information in connection with an application or request for reduction in assessment of residential property.

**P25** (2) “Assessment appeal application” has the meaning described in Section 1603 of the Revenue and Taxation Code.

**P26** (e) (1) It is unlawful for an offeror of an assessment reduction filing service to file a request or application of any kind for reduction in assessment without first obtaining a written authorization from the property owner.

**P27** (2) A true and correct copy of the written authorization shall be submitted with any request or application for reduction in assessment.

**P28** The offeror shall maintain the original written authorization for a period of three years and shall make it available for inspection and copying within 24 hours of a
request without a warrant to law enforcement, the Attorney General, district attorney, or city attorney.
-/

/-!
## Choices made where the text is open

- P09 says "A violation of this paragraph" under paragraph (6) (government affiliation). Items (A)-(D) are listed as violations of it. I treat each as unlawful: the seal, business name and envelope items as well as the missing notice (P13).
- P13: the notice rule on mailed envelopes is treated as unlawful by itself, even if the envelope does not look governmental.
- P28: "keep the original for three years" is taken as a duty whether or not anything was filed. The text ties it to the authorization, which is only needed if a request is filed. Should a non-filer be exempt? The header field defaults to true.
- The 24-hour production duty applies to the named offices only. Requests from anyone else are not modelled.
- P11: the header decides the business-name test (appeal or tax, plus a governmental word). I take that field as given.
- The unlawfulness of disclosure (b)(1) is tied to "offer to perform", not to any statement. I treat missing disclosure as unlawful whenever the service is an assessment reduction filing service, with no separate "offer made" field. If no offer was ever made, the header default (disclosure false) would still say unlawful. Is a field needed?
- Whether a request "without a warrant" in P28 obliges production to a requester who does hold a warrant; not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P21/P22 say 'until after' filing. The fields say 'before it was filed', which could leave collection at the exact moment of filing ambiguous.
-/

namespace CaliforniaLaw.BPC.S17537_9

/-- Facts about an offeror of an assessment reduction filing service (BPC 17537.9). -/
structure Case where
  /-- P24: the service is performed or offered for compensation AND is any of: (A) preparing or completing an application or request of any kind for reduction in assessment of residential property; or assisting another person in any manner to prepare or complete such an application or request; or (B) providing comparable sales information in connection with such an application or request. Selling only comparable-sales information to homeowners who file their own appeals counts as true. False if the property is not residential. -/
  isAssessmentReductionService : Bool := true
  /-- P01: the offeror made some untrue or misleading statement, in any manner, in connection with offering or performing the service, that is NOT one of the specific kinds in the fields below (for example a false statistic about past results or a misstatement of a filing deadline). The P02 list is non-exhaustive. -/
  otherUntrueOrMisleadingStatement : Bool := false
  /-- P03: represented that preparing the request/application guarantees a reduction. -/
  claimsGuaranteedReduction : Bool := false
  /-- P04: represented that a fee is required for the county to process a reduction where the county has no such fee. -/
  claimsFalseCountyFee : Bool := false
  /-- P05: represented physical presence before assessor staff or boards, and the fee does not include this. -/
  claimsPresenceNotInFee : Bool := false
  /-- P06: represented it will prepare or complete the data or application in full, and the fee does not include this. -/
  claimsFullPreparationNotInFee : Bool := false
  /-- P07: represented it has a file or record on the solicited person. -/
  claimsHasFile : Bool := false
  /-- P08, P10: represented it is or is affiliated with a government entity, or misleadingly used a governmental seal, emblem or similar symbol. -/
  claimsGovernmentAffiliation : Bool := false
  /-- P11: the business name contains BOTH (the word "appeal" or "tax") AND (one of the listed governmental words, or the name of a city, county or governmental entity). A name with a city or county name but neither "appeal" nor "tax" is false. -/
  governmentLikeBusinessName : Bool := false
  /-- P12: used an envelope simulating a government check, tax bill or notice, or one that could be mistaken for a governmental envelope. -/
  governmentLikeEnvelope : Bool := false
  /-- P13: a solicitation was mailed in an envelope or cover lacking, on its face in capital letters and conspicuous type, "THIS IS NOT A GOVERNMENT DOCUMENT." -/
  envelopeMissingNotice : Bool := false
  /-- P14: represented a late fee is required if the person does not respond by a stated date. -/
  claimsLateFee : Bool := false
  /-- P15-P18: every offer of the service included the full required disclosure wording. False if any offer lacked it. -/
  requiredDisclosureMade : Bool := false
  /-- P19: the written disclosure on every advertisement AND every other promotional material meets the format rules (top of each page, at least 12-point boldface, 2 points larger than the next largest print, boxed with a heavy line). True if there is no written material. False if any such piece fails. -/
  writtenDisclosureFormatOk : Bool := true
  /-- P20: the disclosure was recited at the beginning of EVERY oral solicitation and broadcast advertisement. True if there were none. -/
  recitedAtStartOfOralAndBroadcast : Bool := true
  /-- P20: for each person who responded to an oral solicitation or broadcast ad, the disclosure was ALSO delivered in printed form in the P19 format before that person was obligated to pay. True if there were no such respondents. -/
  printedDeliveredBeforeObligation : Bool := true
  /-- P21: the offeror charged, demanded or collected money for a request for review before it was filed with the assessor. -/
  collectedBeforeRequestFiled : Bool := false
  /-- P22: the offeror charged, demanded or collected money for an assessment appeal application before it was filed with the clerk of the appeals board. -/
  collectedBeforeAppealFiled : Bool := false
  /-- P26: the offeror filed a request or application for reduction. -/
  filedRequest : Bool := false
  /-- P26: it first obtained written authorization from the property owner. -/
  hadWrittenAuthorization : Bool := false
  /-- P27: a true copy of the authorization was submitted with the request or application (true if nothing was filed). -/
  copySubmittedWithFiling : Bool := true
  /-- P28: the offeror kept the original written authorization for the full three years (true if three years have not yet passed and it still holds it). -/
  originalRetainedThreeYears : Bool := true
  /-- P28: the law enforcement office, Attorney General, district attorney or city attorney asked, without a warrant (no warrant is needed), to inspect and copy the original, and the offeror did NOT make it available within 24 hours. False if there was no such request or it was met in time. -/
  failedToProduceWithin24Hours : Bool := false
  deriving DecidableEq, Repr

/-- True if the offeror did anything made unlawful or required by this section (P01-P22, P26-P28): untrue or misleading statements (listed or other), missing or badly formatted disclosure (including oral recital and printed delivery), collecting money too early, filing without authorization, no copy submitted, or the original not kept and produced. Always false when the service is not an assessment reduction filing service. Does NOT cover any penalty. -/
/-
  "(a) It is unlawful for any person to make any untrue or misleading statements ... includes,
  but is not limited to, any representation that ... (1) guaranteed reduction ... (7) late fee"
  "(b)(1) It is unlawful to offer to perform an assessment reduction filing service without
  making the following disclosure ... (2) ... format ... (3) ... recited at the beginning of
  every oral solicitation and every broadcast advertisement and shall be delivered in printed
  form ... before the time each person who responds ... is obligated to pay"
  "(c) No offeror ... shall charge, demand, or collect any money ... until after the request is
  filed" (both (1) and (2))
  "(e)(1) It is unlawful ... to file a request ... without first obtaining a written
  authorization ... (2) A true and correct copy ... shall be submitted ... The offeror shall
  maintain the original ... for three years and shall make it available ... within 24 hours"
  Any one violation makes the offeror unlawful. Applies only to an assessment reduction
  filing service (subdivision (d)(1)).
-/
def isUnlawful (c : Case) : Bool :=
  c.isAssessmentReductionService &&
    (c.otherUntrueOrMisleadingStatement || c.claimsGuaranteedReduction || c.claimsFalseCountyFee ||
     c.claimsPresenceNotInFee || c.claimsFullPreparationNotInFee || c.claimsHasFile ||
     c.claimsGovernmentAffiliation || c.governmentLikeBusinessName || c.governmentLikeEnvelope ||
     c.envelopeMissingNotice || c.claimsLateFee ||
     !c.requiredDisclosureMade || !c.writtenDisclosureFormatOk ||
     !c.recitedAtStartOfOralAndBroadcast || !c.printedDeliveredBeforeObligation ||
     c.collectedBeforeRequestFiled || c.collectedBeforeAppealFiled ||
     (c.filedRequest && !c.hadWrittenAuthorization) ||
     (c.filedRequest && !c.copySubmittedWithFiling) ||
     !c.originalRetainedThreeYears || c.failedToProduceWithin24Hours)

def cleanOfferor : Case := { requiredDisclosureMade := true }

#guard !isUnlawful cleanOfferor
#guard isUnlawful {}
#guard isUnlawful { cleanOfferor with claimsGuaranteedReduction := true }
#guard isUnlawful { cleanOfferor with otherUntrueOrMisleadingStatement := true }
#guard isUnlawful { cleanOfferor with governmentLikeBusinessName := true }
#guard isUnlawful { cleanOfferor with envelopeMissingNotice := true }
#guard isUnlawful { cleanOfferor with claimsLateFee := true }
#guard isUnlawful { cleanOfferor with writtenDisclosureFormatOk := false }
#guard isUnlawful { cleanOfferor with recitedAtStartOfOralAndBroadcast := false }
#guard isUnlawful { cleanOfferor with printedDeliveredBeforeObligation := false }
#guard isUnlawful { cleanOfferor with collectedBeforeRequestFiled := true }
#guard isUnlawful { cleanOfferor with collectedBeforeAppealFiled := true }
#guard isUnlawful { cleanOfferor with filedRequest := true }
#guard !isUnlawful { cleanOfferor with filedRequest := true, hadWrittenAuthorization := true }
#guard isUnlawful { cleanOfferor with filedRequest := true, hadWrittenAuthorization := true, copySubmittedWithFiling := false }
#guard isUnlawful { cleanOfferor with originalRetainedThreeYears := false }
#guard isUnlawful { cleanOfferor with failedToProduceWithin24Hours := true }
#guard !isUnlawful { cleanOfferor with isAssessmentReductionService := false, claimsGuaranteedReduction := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- clean offeror (P01 P15): disclosure made, nothing wrong
#guard (isUnlawful {requiredDisclosureMade := true} == false)

-- no disclosure (P15): offering without the disclosure is unlawful
#guard (isUnlawful {} == true)

-- not a service (P24): section only reaches assessment reduction filing services
#guard (isUnlawful {isAssessmentReductionService := false, claimsGuaranteedReduction := true} == false)

-- not a service, no disclosure (P24 P15): not an assessment reduction filing service
#guard (isUnlawful {isAssessmentReductionService := false} == false)

-- other misleading statement (P01 P02): list is non-exhaustive
#guard (isUnlawful {requiredDisclosureMade := true, otherUntrueOrMisleadingStatement := true} == true)

-- guaranteed reduction (P03): listed misleading statement
#guard (isUnlawful {requiredDisclosureMade := true, claimsGuaranteedReduction := true} == true)

-- false county fee (P04): listed misleading statement
#guard (isUnlawful {requiredDisclosureMade := true, claimsFalseCountyFee := true} == true)

-- presence not in fee (P05): listed misleading statement
#guard (isUnlawful {requiredDisclosureMade := true, claimsPresenceNotInFee := true} == true)

-- has file (P07): listed misleading statement
#guard (isUnlawful {requiredDisclosureMade := true, claimsHasFile := true} == true)

-- government name (P11): violation of paragraph (6)
#guard (isUnlawful {requiredDisclosureMade := true, governmentLikeBusinessName := true} == true)

-- envelope missing notice (P13): violation of paragraph (6)
#guard (isUnlawful {requiredDisclosureMade := true, envelopeMissingNotice := true} == true)

-- late fee (P14): listed misleading statement
#guard (isUnlawful {requiredDisclosureMade := true, claimsLateFee := true} == true)

-- bad written format (P19): format rules not met
#guard (isUnlawful {requiredDisclosureMade := true, writtenDisclosureFormatOk := false} == true)

-- not recited orally (P20): must be recited at beginning
#guard (isUnlawful {requiredDisclosureMade := true, recitedAtStartOfOralAndBroadcast := false} == true)

-- printed not delivered (P20): printed form required before obligation to pay
#guard (isUnlawful {requiredDisclosureMade := true, printedDeliveredBeforeObligation := false} == true)

-- collected before request filed (P21): no money until after filing with assessor
#guard (isUnlawful {requiredDisclosureMade := true, collectedBeforeRequestFiled := true} == true)

-- collected before appeal filed (P22): no money until after filing with clerk
#guard (isUnlawful {requiredDisclosureMade := true, collectedBeforeAppealFiled := true} == true)

-- filed with authorization (P26 P27): authorization obtained, copy submitted
#guard (isUnlawful {requiredDisclosureMade := true, filedRequest := true, hadWrittenAuthorization := true} == false)

-- filed without authorization (P26): written authorization needed first
#guard (isUnlawful {requiredDisclosureMade := true, filedRequest := true} == true)

-- filed without copy (P27): copy must be submitted
#guard (isUnlawful {requiredDisclosureMade := true, filedRequest := true, hadWrittenAuthorization := true, copySubmittedWithFiling := false} == true)

-- original not retained (P28): keep original three years
#guard (isUnlawful {requiredDisclosureMade := true, filedRequest := true, hadWrittenAuthorization := true, originalRetainedThreeYears := false} == true)

-- not produced in 24 hours (P28): must make available within 24 hours
#guard (isUnlawful {requiredDisclosureMade := true, filedRequest := true, hadWrittenAuthorization := true, failedToProduceWithin24Hours := true} == true)

-- authorization without filing (P26): nothing wrong
#guard (isUnlawful {requiredDisclosureMade := true, hadWrittenAuthorization := true} == false)

end CaliforniaLaw.BPC.S17537_9
