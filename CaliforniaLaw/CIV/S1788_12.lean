/-!
# Civil Code § 1788.12

Status: **passed**

## The law

Stats. 2024, Ch. 522, Sec. 5 (SB 1286, 2023-24 session). In force from 2025-01-01.

**P01** No debt collector shall collect or attempt to collect a covered debt or consumer debt, as specified, by means of the following practices:

**P02** (a) Communicating with the debtor’s employer regarding the debtor’s consumer debt unless such a communication is necessary to the collection of the consumer debt, or unless the debtor or their attorney has consented in writing to that communication.

**P03** A communication is necessary to the collection of the consumer debt only if it is made for the purposes of verifying the debtor’s employment, locating the debtor, or effecting garnishment, after
judgment, of the debtor’s wages, or in the case of a medical debt for the purpose of discovering the existence of medical insurance.

**P04** Any such communication, other than a communication in the case of a medical debt by a health care provider or its agent for the purpose of discovering the existence of medical insurance, shall be in writing unless that written communication receives no response within 15 days and shall be made only as many times as is necessary to the collection of the consumer debt.

**P05** Communications to a debtor’s employer regarding a consumer debt shall not contain language that would be improper if the communication were made to the debtor.

**P06** One communication solely for the purpose of verifying the debtor’s employment may be oral without prior written contact.

**P07** (b) Communicating information regarding a
consumer debt to any member of the debtor’s family, other than the debtor’s spouse or the parents or guardians of the debtor who is either a minor or who resides in the same household with that parent or guardian, prior to obtaining a judgment against the debtor, except where the purpose of the communication is to locate the debtor, or where the debtor or their attorney has consented in writing to that communication.

**P08** (c) Communicating to any person any list of debtors that discloses the nature or existence of a covered debt, commonly known as “deadbeat lists,” or advertising any covered debt for sale, by naming the debtor.

**P09** (d) Communicating with the debtor by means of a written communication that displays or conveys any information about the covered debt or the debtor other than
the name, address, and telephone number of the debtor and the debt collector and that is intended both to be seen by any other person and also to embarrass the debtor.

**P10** (e) Notwithstanding the foregoing provisions of this section, the disclosure, publication, or communication by a debt collector of information relating to a covered debt or the debtor to a consumer reporting agency or to any other person reasonably believed to have a legitimate business need for that information shall not be deemed to violate this title.
-/

/-!
## Choices made where the text is open

- (a) "Any such communication ... shall be in writing" and "only as many times as is necessary": does "such" mean only communications that are necessary, or also those made with written consent? I applied the writing, frequency and language rules to every employer contact.
- (a) The "written unless no response within 15 days" rule: I treat a communication as acceptable if it is in writing, or follows an earlier written one that got no response in 15 days, or is the one oral employment verification, or is the provider's medical-insurance contact.
- (a) The one-oral-verification exception (P06) is allowed only when the purpose is verifying employment; the "one" limit is taken from the oneOralVerificationOnly flag.
- (b) I read "other than the debtor's spouse or the parents or guardians of the debtor who is either a minor or who resides in the same household" as the header describes it (one flag, familyIsSpouseOrQualifyingParent).
- (c) The text bans communicating a list "to any person" and advertising a debt for sale "by naming the debtor"; I treat the one flag isDeadbeatListOrSaleAd as covering both and apply it to any recipient other than those in (e).
- (d) I treat showsExtraInfo as already meaning the communication is written (as the header says), and do not also check inWriting.
- (e) "Notwithstanding the foregoing" is read as exempting every kind of communication, (a)-(d), sent to a consumer reporting agency or a person with a legitimate business need. The header folds the two into one recipient value.
- The prefix says "covered debt or consumer debt, as specified"; I apply consumer debt to (a) and (b) and covered debt to (c) and (d), as the header says.
- Whether written consent under P02 also excuses the writing, frequency and language rules of P04-P05 (e.g. consented oral employer contact).
- Whether violating P04 (oral, too many times) or P05 (improper language) makes a communication prohibited under (a) when the debtor has consented in writing.
- Whether the P06 single oral verification still requires the purpose to be verification only when other flags are also set.
- Whether an employer contact counts under the (e) exception when the employer is reasonably believed to have a legitimate business need.
-/

/-!
## Points a checker marked as unclear or missing

- P02/P04 - the code applies the writing requirement (P04) to every employer communication, including ones excused only by written consent. So an oral, consented communication made for a purpose that is not 'necessary' counts as a violation. 'Any such communication' in P04 may refer only to the 'necessary' communications described in P03, and then consent alone would excuse the communication. Both readings are fair, and the code picked one.
- P02/P05 - the code treats a communication with improper language, or one repeated more times than necessary, as a violation even when there is written consent. P05 is worded to cover all employer communications, so this is a defensible reading.
- P07/P10 - recipient is a single enum, so you cannot say that a family member (or the employer) is also a person reasonably believed to have a legitimate business need. P10 would protect that disclosure, but the code can only apply (e) when the recipient is the reportingAgencyOrLegitimateNeed variant.
-/

namespace CaliforniaLaw.CIV.S1788_12

/-- Who a communication is sent to (P02, P07, P08, P09, P10). -/
inductive Recipient where
  /-- The debtor (P09). -/
  | debtor
  /-- The debtor's employer (P02). -/
  | employer
  /-- A member of the debtor's family, including spouse, parents or guardians (P07). -/
  | familyMember
  /-- A consumer reporting agency, or any person reasonably believed to have a legitimate business need for the information (P10). -/
  | reportingAgencyOrLegitimateNeed
  /-- Any other person (P08). -/
  | otherPerson
  deriving DecidableEq, Repr

/-- Why an employer was contacted (P03). -/
inductive EmployerPurpose where
  /-- Verifying the debtor's employment. -/
  | verifyEmployment
  /-- Locating the debtor. -/
  | locateDebtor
  /-- Effecting garnishment of wages after judgment. -/
  | garnishmentAfterJudgment
  /-- Medical debt only: discovering the existence of medical insurance. -/
  | discoverMedicalInsurance
  /-- Any other purpose. -/
  | other
  deriving DecidableEq, Repr

/-- One communication or practice by a debt collector. -/
structure Communication where
  /-- Who received it. -/
  recipient : Recipient := Recipient.debtor
  /-- The debt is a consumer debt (applies to (a) and (b), P02, P07). -/
  isConsumerDebt : Bool := false
  /-- The debt is a covered debt (applies to (c) and (d), P08, P09). -/
  isCoveredDebt : Bool := false
  /-- The debt is a medical debt (P03, P04). -/
  isMedicalDebt : Bool := false
  /-- Employer contact: purpose (P03). -/
  employerPurpose : EmployerPurpose := EmployerPurpose.other
  /-- The debtor or their attorney consented in writing to this communication (P02, P07). -/
  writtenConsent : Bool := false
  /-- The communication was in writing (P04). -/
  inWriting : Bool := false
  /-- An earlier written communication received no response within 15 days (P04). -/
  priorWrittenNoResponse15Days : Bool := false
  /-- Employer contact: this is the one oral communication solely to verify employment without prior written contact (P06). -/
  oneOralVerificationOnly : Bool := false
  /-- Employer contact: made by a health care provider or its agent to discover medical insurance on a medical debt (P04). -/
  byProviderForInsurance : Bool := false
  /-- Employer contact: number of times made exceeds what is necessary to collect (P04). -/
  moreThanNecessary : Bool := false
  /-- Employer contact: contains language that would be improper if sent to the debtor (P05). -/
  improperLanguage : Bool := false
  /-- Family contact: recipient is the debtor's spouse, or a parent or guardian of a debtor who is a minor or lives in the same household as that parent or guardian (P07). -/
  familyIsSpouseOrQualifyingParent : Bool := false
  /-- Family contact: a judgment against the debtor has been obtained (P07). -/
  judgmentObtained : Bool := false
  /-- Family contact: the purpose is to locate the debtor (P07). -/
  purposeLocateDebtor : Bool := false
  /-- Communicates a list of debtors disclosing the nature or existence of a covered debt, or advertises a covered debt for sale by naming the debtor (P08). -/
  isDeadbeatListOrSaleAd : Bool := false
  /-- Written communication to the debtor showing information about the debt or debtor beyond the name, address and phone number of debtor and collector (P09). -/
  showsExtraInfo : Bool := false
  /-- That written communication is intended to be seen by others and also to embarrass the debtor (P09). -/
  intendedSeenByOthersAndEmbarrass : Bool := false
  deriving DecidableEq, Repr

/-- A debt collector's communications about one debtor. -/
structure Case where
  /-- All communications and practices to evaluate. -/
  communications : List Communication := []
  deriving DecidableEq, Repr

/- (a) "A communication is necessary to the collection of the consumer debt only if it is made
   for the purposes of verifying the debtor's employment, locating the debtor, or effecting
   garnishment, after judgment, of the debtor's wages, or in the case of a medical debt for
   the purpose of discovering the existence of medical insurance." -/
def employerNecessary (m : Communication) : Bool :=
  match m.employerPurpose with
  | EmployerPurpose.verifyEmployment => true
  | EmployerPurpose.locateDebtor => true
  | EmployerPurpose.garnishmentAfterJudgment => true
  | EmployerPurpose.discoverMedicalInsurance => m.isMedicalDebt
  | EmployerPurpose.other => false

/- "Any such communication, other than a communication in the case of a medical debt by a
   health care provider or its agent for the purpose of discovering the existence of medical
   insurance, shall be in writing unless that written communication receives no response
   within 15 days ... One communication solely for the purpose of verifying the debtor's
   employment may be oral without prior written contact."
   Reading: applied to every employer contact (see the open points above). -/
def employerFormOk (m : Communication) : Bool :=
  let providerInsurance := m.byProviderForInsurance && m.isMedicalDebt
    && m.employerPurpose == EmployerPurpose.discoverMedicalInsurance
  let oralVerify := m.oneOralVerificationOnly
    && m.employerPurpose == EmployerPurpose.verifyEmployment
  m.inWriting || m.priorWrittenNoResponse15Days || oralVerify || providerInsurance

/- (a) "Communicating with the debtor's employer regarding the debtor's consumer debt unless
   such a communication is necessary to the collection of the consumer debt, or unless the
   debtor or their attorney has consented in writing to that communication. ... shall be made
   only as many times as is necessary ... Communications to a debtor's employer regarding a
   consumer debt shall not contain language that would be improper if the communication were
   made to the debtor." -/
def employerViolation (m : Communication) : Bool :=
  m.recipient == Recipient.employer && m.isConsumerDebt
    && (!(employerNecessary m || m.writtenConsent) || !employerFormOk m
        || m.moreThanNecessary || m.improperLanguage)

/- (b) "Communicating information regarding a consumer debt to any member of the debtor's
   family, other than the debtor's spouse or the parents or guardians of the debtor who is
   either a minor or who resides in the same household with that parent or guardian, prior to
   obtaining a judgment against the debtor, except where the purpose of the communication is
   to locate the debtor, or where the debtor or their attorney has consented in writing to
   that communication." -/
def familyViolation (m : Communication) : Bool :=
  m.recipient == Recipient.familyMember && m.isConsumerDebt
    && !m.familyIsSpouseOrQualifyingParent && !m.judgmentObtained
    && !m.purposeLocateDebtor && !m.writtenConsent

/- (c) "Communicating to any person any list of debtors that discloses the nature or existence
   of a covered debt, commonly known as 'deadbeat lists,' or advertising any covered debt for
   sale, by naming the debtor." -/
def listViolation (m : Communication) : Bool :=
  m.isCoveredDebt && m.isDeadbeatListOrSaleAd

/- (d) "Communicating with the debtor by means of a written communication that displays or
   conveys any information about the covered debt or the debtor other than the name, address,
   and telephone number of the debtor and the debt collector and that is intended both to be
   seen by any other person and also to embarrass the debtor." -/
def embarrassViolation (m : Communication) : Bool :=
  m.recipient == Recipient.debtor && m.isCoveredDebt && m.showsExtraInfo
    && m.intendedSeenByOthersAndEmbarrass

/- (e) "Notwithstanding the foregoing provisions of this section, the disclosure, publication,
   or communication by a debt collector of information relating to a covered debt or the
   debtor to a consumer reporting agency or to any other person reasonably believed to have a
   legitimate business need for that information shall not be deemed to violate this title." -/
def commProhibited (m : Communication) : Bool :=
  if m.recipient == Recipient.reportingAgencyOrLegitimateNeed then false
  else employerViolation m || familyViolation m || listViolation m || embarrassViolation m

/-- How many of the listed communications are prohibited by subdivisions (a)-(d), after the (e) exception (P10). Does not cover penalties or damages. -/
def prohibitedCount (c : Case) : Nat :=
  (c.communications.filter commProhibited).length

#guard prohibitedCount {} == 0
#guard prohibitedCount { communications := [
  { recipient := Recipient.employer, isConsumerDebt := true,
    employerPurpose := EmployerPurpose.verifyEmployment, inWriting := true }] } == 0
#guard prohibitedCount { communications := [
  { recipient := Recipient.employer, isConsumerDebt := true, inWriting := true }] } == 1
#guard prohibitedCount { communications := [
  { recipient := Recipient.employer, isConsumerDebt := true, inWriting := true,
    writtenConsent := true }] } == 0
#guard prohibitedCount { communications := [
  { recipient := Recipient.employer, isConsumerDebt := true,
    employerPurpose := EmployerPurpose.verifyEmployment, oneOralVerificationOnly := true }] } == 0
#guard prohibitedCount { communications := [
  { recipient := Recipient.employer, isConsumerDebt := true,
    employerPurpose := EmployerPurpose.locateDebtor }] } == 1
#guard prohibitedCount { communications := [
  { recipient := Recipient.employer, isConsumerDebt := true,
    employerPurpose := EmployerPurpose.locateDebtor, priorWrittenNoResponse15Days := true }] } == 0
#guard prohibitedCount { communications := [
  { recipient := Recipient.employer, isConsumerDebt := true, isMedicalDebt := true,
    employerPurpose := EmployerPurpose.discoverMedicalInsurance,
    byProviderForInsurance := true }] } == 0
#guard prohibitedCount { communications := [
  { recipient := Recipient.employer, isConsumerDebt := true,
    employerPurpose := EmployerPurpose.discoverMedicalInsurance, inWriting := true }] } == 1
#guard prohibitedCount { communications := [
  { recipient := Recipient.employer, isConsumerDebt := true,
    employerPurpose := EmployerPurpose.locateDebtor, inWriting := true,
    improperLanguage := true }] } == 1
#guard prohibitedCount { communications := [
  { recipient := Recipient.employer, isConsumerDebt := true,
    employerPurpose := EmployerPurpose.locateDebtor, inWriting := true,
    moreThanNecessary := true }] } == 1
#guard prohibitedCount { communications := [
  { recipient := Recipient.familyMember, isConsumerDebt := true }] } == 1
#guard prohibitedCount { communications := [
  { recipient := Recipient.familyMember, isConsumerDebt := true, judgmentObtained := true }] } == 0
#guard prohibitedCount { communications := [
  { recipient := Recipient.familyMember, isConsumerDebt := true,
    familyIsSpouseOrQualifyingParent := true }] } == 0
#guard prohibitedCount { communications := [
  { recipient := Recipient.otherPerson, isCoveredDebt := true, isDeadbeatListOrSaleAd := true }] } == 1
#guard prohibitedCount { communications := [
  { recipient := Recipient.reportingAgencyOrLegitimateNeed, isCoveredDebt := true,
    isDeadbeatListOrSaleAd := true }] } == 0
#guard prohibitedCount { communications := [
  { recipient := Recipient.debtor, isCoveredDebt := true, showsExtraInfo := true,
    intendedSeenByOthersAndEmbarrass := true }] } == 1
#guard prohibitedCount { communications := [
  { recipient := Recipient.debtor, isCoveredDebt := true, showsExtraInfo := true }] } == 0
#guard prohibitedCount { communications := [
  { recipient := Recipient.familyMember, isConsumerDebt := true },
  { recipient := Recipient.otherPerson, isCoveredDebt := true, isDeadbeatListOrSaleAd := true },
  { recipient := Recipient.debtor }] } == 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no communications (P01): nothing to count
#guard (prohibitedCount {communications := []} == 0)

-- employer, other purpose, no consent (P02): not necessary and no written consent
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isConsumerDebt := true, inWriting := true}]} == 1)

-- employer, other purpose, written consent (P02): debtor consented in writing
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isConsumerDebt := true, inWriting := true, writtenConsent := true}]} == 0)

-- employer, not consumer debt (P02): (a) concerns consumer debt only
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isCoveredDebt := true, inWriting := true}]} == 0)

-- employer, written employment verification (P02 P03 P04): necessary and in writing
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isConsumerDebt := true, employerPurpose := EmployerPurpose.verifyEmployment, inWriting := true}]} == 0)

-- employer, oral locate with no prior writing (P03 P04): must be in writing absent 15-day non-response
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isConsumerDebt := true, employerPurpose := EmployerPurpose.locateDebtor}]} == 1)

-- employer, oral locate after 15 days no response (P03 P04): written communication got no response in 15 days
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isConsumerDebt := true, employerPurpose := EmployerPurpose.locateDebtor, priorWrittenNoResponse15Days := true}]} == 0)

-- employer, single oral verification (P03 P06): one oral verification allowed without prior written contact
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isConsumerDebt := true, employerPurpose := EmployerPurpose.verifyEmployment, oneOralVerificationOnly := true}]} == 0)

-- employer, insurance purpose, not medical debt (P03): insurance purpose is necessary only for medical debt
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isConsumerDebt := true, employerPurpose := EmployerPurpose.discoverMedicalInsurance, inWriting := true}]} == 1)

-- employer, provider oral insurance inquiry on medical debt (P03 P04): provider insurance inquiry exempt from writing requirement
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isConsumerDebt := true, isMedicalDebt := true, employerPurpose := EmployerPurpose.discoverMedicalInsurance, byProviderForInsurance := true}]} == 0)

-- employer, non-provider oral insurance inquiry (P03 P04): non-provider must write first
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isConsumerDebt := true, isMedicalDebt := true, employerPurpose := EmployerPurpose.discoverMedicalInsurance}]} == 1)

-- employer, non-provider written insurance inquiry (P03 P04): necessary and in writing
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isConsumerDebt := true, isMedicalDebt := true, employerPurpose := EmployerPurpose.discoverMedicalInsurance, inWriting := true}]} == 0)

-- employer, garnishment too many times (P03 P04): only as many times as necessary
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isConsumerDebt := true, employerPurpose := EmployerPurpose.garnishmentAfterJudgment, inWriting := true, moreThanNecessary := true}]} == 1)

-- employer, improper language (P05): language improper if made to debtor
#guard (prohibitedCount {communications := [{recipient := Recipient.employer, isConsumerDebt := true, employerPurpose := EmployerPurpose.locateDebtor, inWriting := true, improperLanguage := true}]} == 1)

-- family member, nothing excusing (P07): family member before judgment, no exception
#guard (prohibitedCount {communications := [{recipient := Recipient.familyMember, isConsumerDebt := true}]} == 1)

-- spouse or qualifying parent (P07): spouse/parent excluded
#guard (prohibitedCount {communications := [{recipient := Recipient.familyMember, isConsumerDebt := true, familyIsSpouseOrQualifyingParent := true}]} == 0)

-- family after judgment (P07): only prior to judgment
#guard (prohibitedCount {communications := [{recipient := Recipient.familyMember, isConsumerDebt := true, judgmentObtained := true}]} == 0)

-- family to locate debtor (P07): locate exception
#guard (prohibitedCount {communications := [{recipient := Recipient.familyMember, isConsumerDebt := true, purposeLocateDebtor := true}]} == 0)

-- family with written consent (P07): written consent exception
#guard (prohibitedCount {communications := [{recipient := Recipient.familyMember, isConsumerDebt := true, writtenConsent := true}]} == 0)

-- deadbeat list to other person (P08): deadbeat list
#guard (prohibitedCount {communications := [{recipient := Recipient.otherPerson, isCoveredDebt := true, isDeadbeatListOrSaleAd := true}]} == 1)

-- list to consumer reporting agency (P08 P10): (e) disclosure to reporting agency not a violation
#guard (prohibitedCount {communications := [{recipient := Recipient.reportingAgencyOrLegitimateNeed, isCoveredDebt := true, isDeadbeatListOrSaleAd := true}]} == 0)

-- embarrassing written notice to debtor (P09): extra info intended to be seen and embarrass
#guard (prohibitedCount {communications := [{recipient := Recipient.debtor, isCoveredDebt := true, inWriting := true, showsExtraInfo := true, intendedSeenByOthersAndEmbarrass := true}]} == 1)

-- extra info without intent (P09): both intents required
#guard (prohibitedCount {communications := [{recipient := Recipient.debtor, isCoveredDebt := true, inWriting := true, showsExtraInfo := true}]} == 0)

-- mixed list (P02 P07 P08 P09): family and deadbeat list prohibited; other two not
#guard (prohibitedCount {communications := [{recipient := Recipient.familyMember, isConsumerDebt := true}, {recipient := Recipient.otherPerson, isCoveredDebt := true, isDeadbeatListOrSaleAd := true}, {recipient := Recipient.debtor, isCoveredDebt := true, inWriting := true, showsExtraInfo := true}, {recipient := Recipient.employer, isConsumerDebt := true, employerPurpose := EmployerPurpose.verifyEmployment, inWriting := true}]} == 2)

end CaliforniaLaw.CIV.S1788_12
