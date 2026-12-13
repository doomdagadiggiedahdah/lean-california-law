/-!
# Labor Code § 1429

Status: **passed**

## The law

Stats. 2022, Ch. 48, Sec. 61 (SB 189, 2021-22 session). In force from 2022-06-30.

**P01** The Division of Labor Standards Enforcement shall not approve the registration of any employer until all of the following conditions are satisfied:

**P02** (a) The employer has executed a written application, in a form prescribed by the commissioner and subscribed and sworn to by the employer, containing all of the following:

**P03** (1) The name of the business entity and, if applicable, its fictitious or “doing business as” name.

**P04** (2) The form of the business entity and, if a corporation, all of the following:

**P05** (A) The date of incorporation.

**P06** (B) The state in which incorporated.

**P07** (C) If a foreign corporation, the date the articles of incorporation were filed with the California Secretary of State.

**P08** (D) Whether the corporation is in good standing with the California Secretary of State.

**P09** (3) The federal employer identification number (FEIN) and the state employer identification number (SEIN) of the business.

**P10** (4) The address of the business and the telephone number and, if applicable, the addresses and telephone numbers of any branch locations, and the name of any subcontractor or franchise servicing the contracts.

**P11** (5) Whether the application is for a new or renewal registration and, if the application is for a renewal,
the prior registration number.

**P12** (6) The names, residential addresses, telephone numbers, and social security or taxpayer identification numbers of the following persons:

**P13** (A) All corporate officers, if the business entity is a corporation.

**P14** (B) All persons exercising management responsibility in the applicant’s office, regardless of form of business entity.

**P15** (C) All persons, except bona fide covered workers on regular salaries, who have a financial interest of 10 percent or more in the business, regardless of the form of business entity, and the actual percent owned by each of those persons.

**P16** (7) The policy number, effective date, expiration date, and name and address of the carrier of the
applicant business’ current workers’ compensation coverage for all applicants who employ one or more employees and are required to secure workers’ compensation insurance under Section 3700.

**P17** (8) (A) Whether the employer and any persons named in response to subparagraph (A), (B), or (C) of paragraph (6) presently:

**P18** (i) Owe any unpaid wages.

**P19** (ii) Have unpaid wage and hour final judgments outstanding or have not fully satisfied the terms of any administrative settlement pursuant to the
Civil Rights Department processes or a final judicial decree for any final judgment for a violation of the California Fair Employment and Housing Act.

**P20** (iii) Have any wage and hour liens or suits pending in court against them or pending California Fair Employment and Housing Act claims.

**P21** (iv) Owe any unpaid and outstanding payroll taxes, or personal, partnership, or corporate income taxes, Social Security taxes, or disability insurance.

**P22** (B) An applicant who answers affirmatively to any item described in subparagraph (A) shall provide, as part of the application, additional information on the unpaid amounts, including the name and address of the party owed, the amount owed, and any existing payment arrangements.

**P23** (9) (A) Whether the employer and any persons named in response to subparagraph (A), (B), or (C) of paragraph (6) have ever been cited or assessed any penalty for violating any provision of this code.

**P24** (B) An applicant who answers affirmatively to any item described in subparagraph (A) shall provide additional information, as part of the application, on the date, nature of citation, amount of penalties assessed for each citation, and the disposition of the citation, if any.

**P25** The application shall describe any appeal filed.

**P26** If the citation was not appealed, or if it was upheld on appeal, the applicant shall state whether the penalty assessment was paid.

**P27** (10) Effective January 1, 2020, all new applications for registration and renewal of registration shall demonstrate completion of the sexual violence and harassment prevention training requirements
prescribed by the division and developed pursuant to Section 1429.5 by providing written attestation to the commissioner that the training has been provided as required.

**P28** Effective January 1, 2022, the attestation shall include whether the training was provided by a peer trainer and an explanation as to why a peer trainer was not used if a peer trainer did not provide the required training.

**P29** (11) Such other information as the commissioner requires for the administration and enforcement of this part.

**P30** (b) The employer has paid a registration fee to the Division of Labor Standards Enforcement pursuant to Section 1427.

**P31** (c) Notwithstanding any other law, violation of this section shall not be a crime.
-/

/-!
## Choices made where the text is open

- P25 ("The application shall describe any appeal filed") is read as required only when the citation answer is affirmative (P23-P24). Confirm.
- P26 is read as required only for an affirmative citation answer (header field is true when no citation needs it).
- P27/P28 dates are applied to the application date even though the section is in force only from 2022-06-30. Confirm that earlier dates are meant to bind.
- P27 says "all new applications ... and renewal": read as every application from 2020-01-01, new or renewal.
- P29 ("other information as the commissioner requires") is left to the commissioner and only modelled as a flag.
- Header gap: one flag (includesRequiredPersonsInfo) covers P12-P15 and the P17-P21 questions cover the persons in P13-P15; there is no separate fact for each person, so a partly complete list cannot be shown.
- Header gap: no fact says whether the details in P22 and P24 are given for each item, only one flag for each.
- P17(A) refers to persons named under P12 subparagraphs (A)-(C) (P13-P15); "persons" for P15 is limited to non-salaried-worker 10 percent owners. Not separately modelled.
- P01 says the Division shall not approve until conditions are met; it does not say it must approve once they are. The function returns only whether the bar is lifted.
- No affirmative citation answer and the application does not "describe any appeal filed" (P25) or state penalty payment (P26): whether these are needed when there are no citations is not settled by the words.
- An affirmative citation answer where no appeal was filed and describesAppeals is false: whether P25 is satisfied vacuously is not settled.
- A non-corporation that omits its fictitious name, or whether branch/subcontractor information is "applicable": not modeled separately, not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P25 (describe any appeal) and P26 (whether the penalty was paid) are required only when a citation answer is affirmative; without citations there are no appeals, so the result is the same.
- the default applicationDate (year 0) falls before 2020, so the attestation is not required by default; this is a default value, not a rule.
- P12-P15 persons information, including the 10 percent threshold and the salaried-worker exclusion, is folded into one Bool, so the threshold cannot be tested.
- P31 (a violation is not a crime) is not modelled.
-/

namespace CaliforniaLaw.LAB.S1429

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2022. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one employer's registration application. "Includes X" fields mean the sworn application states X. -/
structure Case where
  /-- Date the application is submitted; decides whether the P27 attestation (from 2020-01-01) and P28 peer-trainer content (from 2022-01-01) are required. -/
  applicationDate : Date := {}
  /-- The employer executed a written application in the form prescribed by the commissioner, subscribed and sworn (P02). -/
  executedSwornPrescribedApplication : Bool := false
  /-- Includes the business entity name and, if applicable, fictitious name (P03). -/
  includesEntityName : Bool := false
  /-- Includes the form of the business entity (P04). -/
  includesEntityForm : Bool := false
  /-- The entity is a corporation (P04). -/
  isCorporation : Bool := false
  /-- Includes date of incorporation (P05); needed only for a corporation. -/
  includesIncorporationDate : Bool := false
  /-- Includes state of incorporation (P06); needed only for a corporation. -/
  includesIncorporationState : Bool := false
  /-- The corporation is a foreign corporation (P07). -/
  isForeignCorporation : Bool := false
  /-- Includes date articles were filed with the California Secretary of State (P07); needed only for a foreign corporation. -/
  includesArticlesFilingDate : Bool := false
  /-- Includes whether the corporation is in good standing with the California Secretary of State (P08); needed only for a corporation. -/
  includesGoodStanding : Bool := false
  /-- Includes the FEIN and SEIN (P09). -/
  includesFeinSein : Bool := false
  /-- Includes business address and telephone, branch addresses/phones if any, and names of any subcontractor or franchise (P10). -/
  includesAddressesAndPhones : Bool := false
  /-- Includes whether the application is for new or renewal registration (P11). -/
  includesNewOrRenewal : Bool := false
  /-- The application is for a renewal (P11). -/
  isRenewal : Bool := false
  /-- Includes the prior registration number (P11); needed only for a renewal. -/
  includesPriorRegistrationNumber : Bool := false
  /-- Includes names, residential addresses, phones, and SSN/taxpayer IDs of all corporate officers (if a corporation), all persons exercising management responsibility, and all non-salaried-worker persons with 10 percent or more financial interest, with percent owned (P12-P15). -/
  includesRequiredPersonsInfo : Bool := false
  /-- The employer employs one or more employees and is required to secure workers' compensation under Section 3700 (P16). -/
  requiredToHaveWorkersComp : Bool := false
  /-- Includes workers' compensation policy number, dates, carrier name and address (P16); needed only if required. -/
  includesWorkersCompInfo : Bool := false
  /-- Answers the unpaid wages / judgments / liens-suits / unpaid taxes questions for the employer and the persons in P13-P15 (P17-P21). -/
  answersUnpaidObligationQuestions : Bool := false
  /-- Any answer to those P17-P21 questions is affirmative (P22). -/
  anyAffirmativeUnpaidObligation : Bool := false
  /-- Includes the additional information on unpaid amounts: party owed name and address, amount, payment arrangements (P22). -/
  includesUnpaidDetails : Bool := false
  /-- Answers whether the employer and those persons were ever cited or assessed penalties under this code (P23). -/
  answersCitationQuestion : Bool := false
  /-- The answer to that question is affirmative (P24). -/
  anyAffirmativeCitation : Bool := false
  /-- Includes date, nature, penalty amount, and disposition of each citation (P24). -/
  includesCitationDetails : Bool := false
  /-- Describes any appeal filed (P25). -/
  describesAppeals : Bool := false
  /-- States whether the penalty was paid for each citation that was not appealed or was upheld on appeal (P26); true also if no citation needs it. -/
  statesPenaltyPaidWhereRequired : Bool := false
  /-- Provides written attestation to the commissioner that the sexual violence and harassment prevention training was provided as required (P27). -/
  includesTrainingAttestation : Bool := false
  /-- The attestation states whether a peer trainer provided the training and, if not, explains why (P28). -/
  attestationHasPeerTrainerInfo : Bool := false
  /-- Includes other information the commissioner requires (P29). -/
  includesOtherRequiredInfo : Bool := false
  /-- The employer paid the registration fee under Section 1427 (P30). -/
  paidRegistrationFee : Bool := false
  deriving DecidableEq, Repr

/-- Helper: date `a` is on or after date `b`. -/
def dateGeq (a b : Date) : Bool :=
  decide (a.year * 10000 + a.month * 100 + a.day ≥ b.year * 10000 + b.month * 100 + b.day)

/-- Whether all conditions of P01 are met, so the Division is no longer barred from approving the registration (true = all satisfied; the Division is not required to approve). Includes the application content (P02-P29) as applicable and the fee (P30). Does not cover whether violation is a crime (P31 says it is not). -/
-- "shall not approve the registration of any employer until all of the following conditions are satisfied:
-- (a) The employer has executed a written application ... subscribed and sworn ... containing all of the following: ..."
-- "(b) The employer has paid a registration fee ..."
-- Details required only when the triggering answer is affirmative (P22, P24); appeal description (P25) and
-- penalty-paid statement (P26) read as required only when a citation answer is affirmative (see the open points above).
-- "Effective January 1, 2020, all new applications ... shall demonstrate completion ... by providing written attestation"
-- "Effective January 1, 2022, the attestation shall include whether the training was provided by a peer trainer ..."
def conditionsSatisfied (c : Case) : Bool :=
  c.executedSwornPrescribedApplication &&
  c.includesEntityName &&
  c.includesEntityForm &&
  (!c.isCorporation ||
    (c.includesIncorporationDate && c.includesIncorporationState && c.includesGoodStanding &&
      (!c.isForeignCorporation || c.includesArticlesFilingDate))) &&
  c.includesFeinSein &&
  c.includesAddressesAndPhones &&
  c.includesNewOrRenewal &&
  (!c.isRenewal || c.includesPriorRegistrationNumber) &&
  c.includesRequiredPersonsInfo &&
  (!c.requiredToHaveWorkersComp || c.includesWorkersCompInfo) &&
  c.answersUnpaidObligationQuestions &&
  (!c.anyAffirmativeUnpaidObligation || c.includesUnpaidDetails) &&
  c.answersCitationQuestion &&
  (!c.anyAffirmativeCitation ||
    (c.includesCitationDetails && c.describesAppeals && c.statesPenaltyPaidWhereRequired)) &&
  (!dateGeq c.applicationDate (Date.mk 2020 1 1) ||
    (c.includesTrainingAttestation &&
      (!dateGeq c.applicationDate (Date.mk 2022 1 1) || c.attestationHasPeerTrainerInfo))) &&
  c.includesOtherRequiredInfo &&
  c.paidRegistrationFee

/-- A fully compliant baseline case (non-corporation, new, filed 2022-01-01). -/
def fullCase : Case :=
  { applicationDate := Date.mk 2022 1 1
    executedSwornPrescribedApplication := true
    includesEntityName := true
    includesEntityForm := true
    includesFeinSein := true
    includesAddressesAndPhones := true
    includesNewOrRenewal := true
    includesRequiredPersonsInfo := true
    answersUnpaidObligationQuestions := true
    answersCitationQuestion := true
    includesTrainingAttestation := true
    attestationHasPeerTrainerInfo := true
    includesOtherRequiredInfo := true
    paidRegistrationFee := true }

#guard conditionsSatisfied fullCase = true
#guard conditionsSatisfied { fullCase with paidRegistrationFee := false } = false
-- attestation boundary 2020-01-01
#guard conditionsSatisfied { fullCase with applicationDate := Date.mk 2019 12 31, includesTrainingAttestation := false, attestationHasPeerTrainerInfo := false } = true
#guard conditionsSatisfied { fullCase with applicationDate := Date.mk 2020 1 1, includesTrainingAttestation := false, attestationHasPeerTrainerInfo := false } = false
-- peer trainer boundary 2022-01-01
#guard conditionsSatisfied { fullCase with applicationDate := Date.mk 2021 12 31, attestationHasPeerTrainerInfo := false } = true
#guard conditionsSatisfied { fullCase with applicationDate := Date.mk 2022 1 1, attestationHasPeerTrainerInfo := false } = false
-- corporation and foreign corporation
#guard conditionsSatisfied { fullCase with isCorporation := true } = false
#guard conditionsSatisfied { fullCase with isCorporation := true, includesIncorporationDate := true, includesIncorporationState := true, includesGoodStanding := true } = true
#guard conditionsSatisfied { fullCase with isCorporation := true, isForeignCorporation := true, includesIncorporationDate := true, includesIncorporationState := true, includesGoodStanding := true } = false
-- renewal
#guard conditionsSatisfied { fullCase with isRenewal := true } = false
#guard conditionsSatisfied { fullCase with isRenewal := true, includesPriorRegistrationNumber := true } = true
-- workers' comp
#guard conditionsSatisfied { fullCase with requiredToHaveWorkersComp := true } = false
-- affirmative answers need details
#guard conditionsSatisfied { fullCase with anyAffirmativeUnpaidObligation := true } = false
#guard conditionsSatisfied { fullCase with anyAffirmativeUnpaidObligation := true, includesUnpaidDetails := true } = true
#guard conditionsSatisfied { fullCase with anyAffirmativeCitation := true, includesCitationDetails := true, describesAppeals := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complete non-corporate new application, fee paid (P01 P02 P03 P04 P09 P10 P11 P12 P17 P23 P27 P28 P29 P30): all applicable items and the fee
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == true)

-- fee not paid (P30): registration fee required
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := false} == false)

-- not sworn (P02): application must be executed, subscribed and sworn
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := false, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == false)

-- missing FEIN/SEIN (P09): FEIN and SEIN required
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := false, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == false)

-- domestic corporation complete (P04 P05 P06 P08): articles filing date needed only for foreign corporation
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, isCorporation := true, includesIncorporationDate := true, includesIncorporationState := true, includesGoodStanding := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == true)

-- corporation missing good standing (P04 P08): good standing required for a corporation
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, isCorporation := true, includesIncorporationDate := true, includesIncorporationState := true, includesGoodStanding := false, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == false)

-- corporation missing incorporation date (P04 P05): date of incorporation required
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, isCorporation := true, includesIncorporationDate := false, includesIncorporationState := true, includesGoodStanding := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == false)

-- foreign corporation missing articles date (P04 P07): foreign corporation must give articles filing date
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, isCorporation := true, isForeignCorporation := true, includesIncorporationDate := true, includesIncorporationState := true, includesGoodStanding := true, includesArticlesFilingDate := false, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == false)

-- foreign corporation complete (P04 P05 P06 P07 P08): all corporate items present
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, isCorporation := true, isForeignCorporation := true, includesIncorporationDate := true, includesIncorporationState := true, includesGoodStanding := true, includesArticlesFilingDate := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == true)

-- renewal without prior number (P11): renewal requires prior registration number
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, isRenewal := true, includesPriorRegistrationNumber := false, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == false)

-- renewal with prior number (P11): renewal items present
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, isRenewal := true, includesPriorRegistrationNumber := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == true)

-- workers comp required, missing (P16): workers comp info required for employers who must carry it
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, requiredToHaveWorkersComp := true, includesWorkersCompInfo := false, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == false)

-- workers comp required, given (P16): info provided
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, requiredToHaveWorkersComp := true, includesWorkersCompInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == true)

-- affirmative unpaid obligation, no details (P17 P22): affirmative answer requires details
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, anyAffirmativeUnpaidObligation := true, includesUnpaidDetails := false, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == false)

-- affirmative unpaid obligation, with details (P17 P22): affirmative answer does not bar approval if details given
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, anyAffirmativeUnpaidObligation := true, includesUnpaidDetails := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == true)

-- affirmative citation, no details (P23 P24): citation details required
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, anyAffirmativeCitation := true, includesCitationDetails := false, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == false)

-- affirmative citation, penalty payment not stated (P24 P26): must state whether penalty was paid
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, anyAffirmativeCitation := true, includesCitationDetails := true, describesAppeals := true, statesPenaltyPaidWhereRequired := false, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == false)

-- affirmative citation, all details (P23 P24 P25 P26): all citation details given
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, anyAffirmativeCitation := true, includesCitationDetails := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == true)

-- 2020-01-01 without attestation (P27): attestation required effective January 1, 2020
#guard (conditionsSatisfied {applicationDate := ⟨2020, 1, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := false, attestationHasPeerTrainerInfo := false, includesOtherRequiredInfo := true, paidRegistrationFee := true} == false)

-- 2019-12-31 without attestation (P27): day before attestation requirement
#guard (conditionsSatisfied {applicationDate := ⟨2019, 12, 31⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := false, attestationHasPeerTrainerInfo := false, includesOtherRequiredInfo := true, paidRegistrationFee := true} == true)

-- 2021-12-31 attestation without peer info (P27 P28): peer trainer content required only from January 1, 2022
#guard (conditionsSatisfied {applicationDate := ⟨2021, 12, 31⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := false, includesOtherRequiredInfo := true, paidRegistrationFee := true} == true)

-- 2022-01-01 attestation without peer info (P28): peer trainer content required from January 1, 2022
#guard (conditionsSatisfied {applicationDate := ⟨2022, 1, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := false, includesOtherRequiredInfo := true, paidRegistrationFee := true} == false)

-- 2022-01-02 attestation with peer info (P27 P28): attestation and peer info provided
#guard (conditionsSatisfied {applicationDate := ⟨2022, 1, 2⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := true, paidRegistrationFee := true} == true)

-- missing other commissioner info (P29): other info the commissioner requires
#guard (conditionsSatisfied {applicationDate := ⟨2023, 6, 1⟩, executedSwornPrescribedApplication := true, includesEntityName := true, includesEntityForm := true, includesFeinSein := true, includesAddressesAndPhones := true, includesNewOrRenewal := true, includesRequiredPersonsInfo := true, answersUnpaidObligationQuestions := true, answersCitationQuestion := true, describesAppeals := true, statesPenaltyPaidWhereRequired := true, includesTrainingAttestation := true, attestationHasPeerTrainerInfo := true, includesOtherRequiredInfo := false, paidRegistrationFee := true} == false)

end CaliforniaLaw.LAB.S1429
