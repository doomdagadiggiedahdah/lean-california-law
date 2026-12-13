/-!
# Civil Code § 1786.2

Status: **passed**

## The law

Stats. 2013, Ch. 444, Sec. 6 (SB 138, 2013-14 session). In force from 2014-01-01.

**P01** The following terms as used in this title have the meaning expressed in this section:

**P02** (a) The term “person” means any individual, partnership, corporation, limited liability company, trust, estate, cooperative, association, government or governmental subdivision or agency, or other entity.

**P03** The term “person” as used in this title shall not be construed to
require duplicative reporting by any individual, corporation, trust, estate, cooperative, association, government, or governmental subdivision or agency, or other entity involved in the same transaction.

**P04** (b) The term “consumer” means a natural individual who has made application to a person for employment purposes, for insurance for personal, family, or household purposes, or the hiring of a dwelling unit, as defined in subdivision (c) of Section 1940.

**P05** (c) The term “investigative consumer report” means a consumer report in which information on a consumer’s character, general reputation, personal characteristics, or mode of living is obtained through any means.

**P06** The term does not include a consumer report or other compilation of information that is limited to specific factual information relating to a consumer’s credit record or manner of obtaining credit obtained directly from a
creditor of the consumer or from a consumer reporting agency when that information was obtained directly from a potential or existing creditor of the consumer or from the consumer.

**P07** Notwithstanding the foregoing, for transactions between investigative consumer reporting agencies and insurance institutions, agents, or insurance-support organizations subject to Article 6.6 (commencing with Section 791) of Chapter 1 of Part 2 of Division 1 of the Insurance Code, the term “investigative consumer report” shall have the meaning set forth in Section 791.02 of the Insurance Code.

**P08** (d) The term “investigative consumer reporting agency” means any person who, for monetary fees or dues, engages in whole or in part in the practice of collecting, assembling, evaluating, compiling, reporting, transmitting, transferring, or communicating information concerning consumers for the purposes of furnishing investigative consumer reports to third parties, but does not
include any governmental agency whose records are maintained primarily for traffic safety, law enforcement, or licensing purposes, or any licensed insurance agent, insurance broker, or solicitor, insurer, or life insurance agent.

**P09** (e) The term “file,” when used in connection with information on any consumer, means all of the information on that consumer recorded and retained by an investigative consumer reporting agency regardless of how the information is stored.

**P10** (f) The term “employment purposes,” when used in connection with an investigative consumer report, means a report used for the purpose of evaluating a consumer for employment, promotion, reassignment, or retention as an employee.

**P11** (g) The term “medical information” means information on a person’s medical history or condition obtained directly or indirectly
from a licensed physician, medical practitioner, hospital, clinic, or other medical or medically related facility.
-/

/-!
## Choices made where the text is open

- P07: in insurance transactions I let the Insurance Code Section 791.02 meaning replace the P05-P06 test entirely. Section 791.02 is not in the text given, so I used the header flag.
- P03: whether "person" can require duplicative reporting is not modelled, because the header has no fact for it.
- P04: "dwelling unit as defined in Section 1940(c)" is taken as given by the header flag.
- P09, P10 and P11 (file, employment purposes, medical information) are definitions with no header fact, so they are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The conditions on the source of the information in P06 are folded into the limitedToCreditFacts flag: directly from a creditor, or from a consumer reporting agency that got it from a creditor or the consumer.
- The definitions of file (P09), employment purposes (P10) and medical information (P11), and the duplicative-reporting rule in P03, are not modelled.
-/

namespace CaliforniaLaw.CIV.S1786_2

/-- Facts about a person, applicant, report or agency (P02-P11). -/
structure Case where
  /-- Natural individual who made application to a person (P04). -/
  isNaturalIndividual : Bool := false
  /-- Applied for employment purposes (P04). -/
  appliedForEmployment : Bool := false
  /-- Applied for insurance for personal, family, or household purposes (P04). -/
  appliedForPersonalInsurance : Bool := false
  /-- Applied for the hiring of a dwelling unit as defined in Section 1940(c) (P04). -/
  appliedForDwelling : Bool := false
  /-- A consumer report in which information on character, general reputation, personal characteristics, or mode of living is obtained through any means (P05). -/
  reportHasCharacterInfo : Bool := false
  /-- The report is limited to specific factual credit-record/manner-of-obtaining-credit information obtained directly from a creditor, or from a consumer reporting agency which got it directly from a creditor or the consumer (P06). -/
  limitedToCreditFacts : Bool := false
  /-- Transaction is between an investigative agency and an insurance institution, agent, or insurance-support organization subject to Insurance Code Article 6.6 (P07). -/
  insuranceCodeTransaction : Bool := false
  /-- In that insurance transaction, the report is an investigative consumer report under Insurance Code Section 791.02 (P07). Only used when insuranceCodeTransaction. -/
  isReportUnderInsCode791_02 : Bool := false
  /-- The entity is a person (individual, partnership, corporation, LLC, trust, estate, cooperative, association, government or agency, or other entity) (P02). -/
  isPerson : Bool := false
  /-- The person, for monetary fees or dues, collects, assembles, evaluates, compiles, reports, transmits, or communicates consumer information to furnish investigative consumer reports to third parties, in whole or in part (P08). -/
  doesReportingForFees : Bool := false
  /-- A governmental agency whose records are maintained primarily for traffic safety, law enforcement, or licensing (P08). -/
  isExcludedGovernmentAgency : Bool := false
  /-- A licensed insurance agent, broker, solicitor, insurer, or life insurance agent (P08). -/
  isLicensedInsuranceProfessional : Bool := false
  deriving DecidableEq, Repr

/-- True if the applicant is a "consumer" (P04). -/
-- P04: "The term 'consumer' means a natural individual who has made application to a person for employment
-- purposes, for insurance for personal, family, or household purposes, or the hiring of a dwelling unit"
def isConsumer (c : Case) : Bool :=
  c.isNaturalIndividual && (c.appliedForEmployment || c.appliedForPersonalInsurance || c.appliedForDwelling)

/-- True if the report is an "investigative consumer report" (P05-P07). -/
-- P05: "a consumer report in which information on a consumer's character, general reputation, personal
-- characteristics, or mode of living is obtained through any means."
-- P06: "The term does not include a consumer report or other compilation of information that is limited to
-- specific factual information relating to a consumer's credit record or manner of obtaining credit ..."
-- P07: "Notwithstanding the foregoing, for transactions between investigative consumer reporting agencies and
-- insurance institutions ... the term 'investigative consumer report' shall have the meaning set forth in
-- Section 791.02 of the Insurance Code." In such transactions only the Insurance Code meaning decides.
def isInvestigativeConsumerReport (c : Case) : Bool :=
  if c.insuranceCodeTransaction then c.isReportUnderInsCode791_02
  else c.reportHasCharacterInfo && !c.limitedToCreditFacts

/-- True if the entity is an "investigative consumer reporting agency" (P02, P08). Does not cover file, employment purposes, or medical information definitions. -/
-- P08: "any person who, for monetary fees or dues, engages in whole or in part in the practice of collecting ...
-- information concerning consumers for the purposes of furnishing investigative consumer reports to third
-- parties, but does not include any governmental agency whose records are maintained primarily for traffic
-- safety, law enforcement, or licensing purposes, or any licensed insurance agent, insurance broker, or
-- solicitor, insurer, or life insurance agent." Either exclusion removes the entity.
def isInvestigativeAgency (c : Case) : Bool :=
  c.isPerson && c.doesReportingForFees && !c.isExcludedGovernmentAgency && !c.isLicensedInsuranceProfessional

#guard isConsumer { isNaturalIndividual := true, appliedForEmployment := true } == true
#guard isConsumer { isNaturalIndividual := true, appliedForPersonalInsurance := true } == true
#guard isConsumer { isNaturalIndividual := true, appliedForDwelling := true } == true
#guard isConsumer { isNaturalIndividual := true } == false
#guard isConsumer { appliedForEmployment := true } == false
#guard isInvestigativeConsumerReport { reportHasCharacterInfo := true } == true
#guard isInvestigativeConsumerReport { reportHasCharacterInfo := true, limitedToCreditFacts := true } == false
#guard isInvestigativeConsumerReport {} == false
#guard isInvestigativeConsumerReport { insuranceCodeTransaction := true, isReportUnderInsCode791_02 := true } == true
#guard isInvestigativeConsumerReport { insuranceCodeTransaction := true, reportHasCharacterInfo := true } == false
#guard isInvestigativeAgency { isPerson := true, doesReportingForFees := true } == true
#guard isInvestigativeAgency { isPerson := true, doesReportingForFees := true, isExcludedGovernmentAgency := true } == false
#guard isInvestigativeAgency { isPerson := true, doesReportingForFees := true, isLicensedInsuranceProfessional := true } == false
#guard isInvestigativeAgency { isPerson := true } == false
#guard isInvestigativeAgency { doesReportingForFees := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- individual applying for employment (P04): natural individual, employment purposes
#guard (isConsumer { isNaturalIndividual := true, appliedForEmployment := true } == true)

-- individual applying for personal insurance (P04): insurance for personal, family, household purposes
#guard (isConsumer { isNaturalIndividual := true, appliedForPersonalInsurance := true } == true)

-- individual applying for dwelling (P04): hiring of a dwelling unit
#guard (isConsumer { isNaturalIndividual := true, appliedForDwelling := true } == true)

-- individual, no listed application (P04): must have applied for a listed purpose
#guard (isConsumer { isNaturalIndividual := true } == false)

-- not natural individual, employment (P04): must be a natural individual
#guard (isConsumer { appliedForEmployment := true, appliedForDwelling := true } == false)

-- character report (P05): character information obtained through any means
#guard (isInvestigativeConsumerReport { reportHasCharacterInfo := true } == true)

-- no character info (P05): not within the definition
#guard (isInvestigativeConsumerReport {} == false)

-- limited to credit facts (P06): term does not include credit-fact-only reports
#guard (isInvestigativeConsumerReport { reportHasCharacterInfo := true, limitedToCreditFacts := true } == false)

-- insurance transaction, report under 791.02 (P07): notwithstanding the foregoing, Insurance Code meaning applies
#guard (isInvestigativeConsumerReport { insuranceCodeTransaction := true, isReportUnderInsCode791_02 := true } == true)

-- insurance transaction, not under 791.02, character info (P07): Insurance Code meaning governs
#guard (isInvestigativeConsumerReport { insuranceCodeTransaction := true, reportHasCharacterInfo := true } == false)

-- insurance transaction, 791.02, limited to credit facts (P06 P07): notwithstanding the foregoing exclusion
#guard (isInvestigativeConsumerReport { insuranceCodeTransaction := true, isReportUnderInsCode791_02 := true, limitedToCreditFacts := true } == true)

-- 791.02 flag without insurance transaction (P05 P07): flag only used in insurance transactions; no character info
#guard (isInvestigativeConsumerReport { isReportUnderInsCode791_02 := true } == false)

-- person reporting for fees (P02 P08): within definition
#guard (isInvestigativeAgency { isPerson := true, doesReportingForFees := true } == true)

-- not a person (P02 P08): must be a person
#guard (isInvestigativeAgency { doesReportingForFees := true } == false)

-- person not reporting for fees (P08): must engage in practice for fees or dues
#guard (isInvestigativeAgency { isPerson := true } == false)

-- excluded government agency (P08): does not include traffic/law-enforcement/licensing agencies
#guard (isInvestigativeAgency { isPerson := true, doesReportingForFees := true, isExcludedGovernmentAgency := true } == false)

-- licensed insurance professional (P08): does not include licensed insurance agents, insurers etc.
#guard (isInvestigativeAgency { isPerson := true, doesReportingForFees := true, isLicensedInsuranceProfessional := true } == false)

-- nothing (P04): not a natural individual
#guard (isConsumer {} == false)

end CaliforniaLaw.CIV.S1786_2
