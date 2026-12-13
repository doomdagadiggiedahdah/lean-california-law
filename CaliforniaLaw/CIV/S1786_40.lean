/-!
# Civil Code § 1786.40

Status: **passed**

## The law

Stats. 2002, Ch. 1030, Sec. 6 (AB 1068, 2001-02 session). In force from 2002-09-28.

**P01** (a) Whenever insurance for personal, family, or household purposes, employment, or the hiring of a dwelling unit involving a consumer is denied, or the charge for that insurance or the hiring of a dwelling unit is increased, under circumstances in which a report regarding the consumer was obtained from an investigative consumer reporting agency, the user of the investigative consumer report shall so advise the consumer against whom the adverse action has been taken and supply the name and address of the investigative consumer reporting
agency making the report.

**P02** (b) Whenever insurance for personal, family, or household purposes involving a consumer is denied or the charge for that insurance is increased, either wholly or in part because of information bearing upon the consumer’s general reputation, personal characteristics, or mode of living, that was obtained from a person other than an investigative consumer reporting agency, the consumer, or another person related to the consumer and acting on the consumer’s behalf, the user of the information shall, within a reasonable period of time, and upon the consumer’s written request for the reasons for the adverse action received within 60 days after learning of the adverse action, disclose the nature and substance of the information to the consumer.

**P03** The user of the information shall clearly and accurately disclose to the consumer his or her right to make this written request at the time the adverse action is communicated to the
consumer.
-/

/-!
## Choices made where the text is open

- In (a), "the charge for that insurance or the hiring of a dwelling unit is increased" is read as not covering a charge increase for employment. Is that right?
- The 60-day window is read as including day 60.
- Is the duty to disclose the right to request (P03) owed in every (b) situation, even if the consumer never requests? I assumed yes.
- The "reasonable period of time" for disclosure is not modelled (the header excludes it).
- The text of (b) does not say what happens when the source of the information is unknown; the Case always records a source.
- Employment with action "chargeIncreased": P01 speaks of increased charges only for insurance or dwelling hiring; the combination has no clear meaning.
- Whether the 60-day count includes the day of learning (day 0 vs day 1) at the very boundary beyond what "daysFromLearningToRequestReceived" states.
-/

/-!
## Points a checker marked as unclear or missing

- In P01, 'charge ... increased' is read as applying only to insurance and dwelling hiring, not employment. That follows the text ('the charge for that insurance or the hiring of a dwelling unit').
- The 'reasonable period of time' for the P02 disclosure is not modelled.
- For a request received after 60 days, daysFromLearningToRequestReceived cannot tell apart a request from the consumer and one from someone acting for them. The text only says 'the consumer's written request'.
-/

namespace CaliforniaLaw.CIV.S1786_40

/-- What the consumer sought (P01, P02). -/
inductive Subject where
  /-- Insurance for personal, family, or household purposes (P01, P02). -/
  | personalInsurance
  /-- Employment (P01). -/
  | employment
  /-- Hiring of a dwelling unit (P01). -/
  | dwellingHiring
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- The adverse action taken (P01, P02). -/
inductive AdverseAction where
  /-- The insurance, employment, or dwelling was denied. -/
  | denied
  /-- The charge for the insurance or dwelling was increased. -/
  | chargeIncreased
  /-- No adverse action. -/
  | none
  deriving DecidableEq, Repr

/-- Where the information used came from (P02). -/
inductive InfoSource where
  /-- An investigative consumer reporting agency. -/
  | investigativeAgency
  /-- The consumer. -/
  | consumer
  /-- Another person related to the consumer and acting on the consumer's behalf. -/
  | relatedPerson
  /-- Any other person. -/
  | otherPerson
  deriving DecidableEq, Repr

/-- Facts about one adverse action against a consumer (CIV 1786.40). -/
structure Case where
  /-- The person is a consumer (P01, P02). -/
  isConsumer : Bool := true
  /-- What the consumer sought (P01, P02). -/
  subject : Subject := Subject.other
  /-- The adverse action taken (P01, P02). -/
  action : AdverseAction := AdverseAction.none
  /-- A report on the consumer was obtained from an investigative consumer reporting agency, in circumstances connected with the adverse action (P01). -/
  reportFromInvestigativeAgency : Bool := false
  /-- The adverse action was based, wholly or in part, on information bearing on the consumer's general reputation, personal characteristics, or mode of living (P02). -/
  basedOnReputationPersonalInfo : Bool := false
  /-- The source of that information (P02). -/
  infoSource : InfoSource := InfoSource.otherPerson
  /-- The consumer (or someone for them) made a written request for the reasons for the adverse action (P02). -/
  writtenRequestMade : Bool := false
  /-- Days from when the consumer learned of the adverse action until the user received the written request; 0 if no request (P02). -/
  daysFromLearningToRequestReceived : Nat := 0
  deriving DecidableEq, Repr

/-- True if the user of an investigative consumer report must advise the consumer of the adverse action and supply the agency's name and address (P01). Does NOT cover (b). -/
-- "Whenever insurance for personal, family, or household purposes, employment, or the hiring
-- of a dwelling unit involving a consumer is denied, or the charge for that insurance or the
-- hiring of a dwelling unit is increased, under circumstances in which a report regarding the
-- consumer was obtained from an investigative consumer reporting agency, the user ... shall so
-- advise the consumer ... and supply the name and address"
-- Reading: "increased" attaches only to insurance and dwelling hiring, not employment.
def mustNameInvestigativeAgency (c : Case) : Bool :=
  c.isConsumer && c.reportFromInvestigativeAgency &&
    (match c.subject, c.action with
     | Subject.other, _ => false
     | _, AdverseAction.none => false
     | Subject.employment, AdverseAction.chargeIncreased => false
     | _, _ => true)

-- Helper: the (b) situation: personal, family, or household insurance denied or increased,
-- wholly or in part because of reputation-type information from a source other than an
-- investigative agency, the consumer, or the consumer's related person.
def basisForInfoDisclosure (c : Case) : Bool :=
  c.isConsumer && c.subject == Subject.personalInsurance
    && (c.action == AdverseAction.denied || c.action == AdverseAction.chargeIncreased)
    && c.basedOnReputationPersonalInfo && c.infoSource == InfoSource.otherPerson

/-- True if the user of information from a source other than an investigative agency, the consumer, or the consumer's related person, must disclose the nature and substance of the information on written request (P02). Applies only to personal, family, or household insurance. Does NOT cover timing ("reasonable period") of the disclosure. -/
-- "upon the consumer's written request for the reasons for the adverse action received within
-- 60 days after learning of the adverse action, disclose the nature and substance of the
-- information to the consumer." Reading: day 60 is still in time.
def mustDiscloseInfoOnRequest (c : Case) : Bool :=
  basisForInfoDisclosure c && c.writtenRequestMade
    && decide (c.daysFromLearningToRequestReceived ≤ 60)

/-- True if the user must, when communicating the adverse action, clearly and accurately disclose the consumer's right to make a written request for reasons (P03). -/
-- "The user of the information shall clearly and accurately disclose to the consumer his or her
-- right to make this written request at the time the adverse action is communicated"
-- Reading: owed in every (b) situation, whether or not a request is later made.
def mustDiscloseRightToRequest (c : Case) : Bool :=
  basisForInfoDisclosure c

#guard mustNameInvestigativeAgency { subject := Subject.employment, action := AdverseAction.denied, reportFromInvestigativeAgency := true } == true
#guard mustNameInvestigativeAgency { subject := Subject.employment, action := AdverseAction.chargeIncreased, reportFromInvestigativeAgency := true } == false
#guard mustNameInvestigativeAgency { subject := Subject.dwellingHiring, action := AdverseAction.chargeIncreased, reportFromInvestigativeAgency := true } == true
#guard mustNameInvestigativeAgency { subject := Subject.personalInsurance, action := AdverseAction.denied } == false
#guard mustNameInvestigativeAgency { subject := Subject.other, action := AdverseAction.denied, reportFromInvestigativeAgency := true } == false
#guard mustNameInvestigativeAgency { subject := Subject.personalInsurance, reportFromInvestigativeAgency := true } == false
#guard mustDiscloseInfoOnRequest { subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, writtenRequestMade := true, daysFromLearningToRequestReceived := 60 } == true
#guard mustDiscloseInfoOnRequest { subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, writtenRequestMade := true, daysFromLearningToRequestReceived := 61 } == false
#guard mustDiscloseInfoOnRequest { subject := Subject.personalInsurance, action := AdverseAction.chargeIncreased, basedOnReputationPersonalInfo := true, writtenRequestMade := true, daysFromLearningToRequestReceived := 59 } == true
#guard mustDiscloseInfoOnRequest { subject := Subject.employment, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, writtenRequestMade := true } == false
#guard mustDiscloseInfoOnRequest { subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, infoSource := InfoSource.consumer, writtenRequestMade := true } == false
#guard mustDiscloseInfoOnRequest { subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true } == false
#guard mustDiscloseRightToRequest { subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true } == true
#guard mustDiscloseRightToRequest { subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, infoSource := InfoSource.relatedPerson } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- insurance denied, agency report (P01): insurance denied with agency report
#guard (mustNameInvestigativeAgency {subject := Subject.personalInsurance, action := AdverseAction.denied, reportFromInvestigativeAgency := true} == true)

-- employment denied, agency report (P01): employment denied
#guard (mustNameInvestigativeAgency {subject := Subject.employment, action := AdverseAction.denied, reportFromInvestigativeAgency := true} == true)

-- dwelling charge increased, agency report (P01): charge for hiring dwelling increased
#guard (mustNameInvestigativeAgency {subject := Subject.dwellingHiring, action := AdverseAction.chargeIncreased, reportFromInvestigativeAgency := true} == true)

-- insurance denied, no agency report (P01): no investigative report
#guard (mustNameInvestigativeAgency {subject := Subject.personalInsurance, action := AdverseAction.denied} == false)

-- other subject denied (P01): not insurance, employment or dwelling
#guard (mustNameInvestigativeAgency {subject := Subject.other, action := AdverseAction.denied, reportFromInvestigativeAgency := true} == false)

-- no adverse action (P01): nothing denied or increased
#guard (mustNameInvestigativeAgency {subject := Subject.employment, action := AdverseAction.none, reportFromInvestigativeAgency := true} == false)

-- not a consumer (P01): must involve a consumer
#guard (mustNameInvestigativeAgency {isConsumer := false, subject := Subject.employment, action := AdverseAction.denied, reportFromInvestigativeAgency := true} == false)

-- request on day 60 (P02): received within 60 days
#guard (mustDiscloseInfoOnRequest {subject := Subject.personalInsurance, action := AdverseAction.chargeIncreased, basedOnReputationPersonalInfo := true, infoSource := InfoSource.otherPerson, writtenRequestMade := true, daysFromLearningToRequestReceived := 60} == true)

-- request on day 61 (P02): more than 60 days
#guard (mustDiscloseInfoOnRequest {subject := Subject.personalInsurance, action := AdverseAction.chargeIncreased, basedOnReputationPersonalInfo := true, infoSource := InfoSource.otherPerson, writtenRequestMade := true, daysFromLearningToRequestReceived := 61} == false)

-- request on day 59 (P02): within 60 days
#guard (mustDiscloseInfoOnRequest {subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, infoSource := InfoSource.otherPerson, writtenRequestMade := true, daysFromLearningToRequestReceived := 59} == true)

-- no written request (P02): duty is upon written request
#guard (mustDiscloseInfoOnRequest {subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, infoSource := InfoSource.otherPerson} == false)

-- employment, other-person info (P02): (b) covers personal insurance only
#guard (mustDiscloseInfoOnRequest {subject := Subject.employment, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, infoSource := InfoSource.otherPerson, writtenRequestMade := true, daysFromLearningToRequestReceived := 10} == false)

-- info from investigative agency (P02): source excluded
#guard (mustDiscloseInfoOnRequest {subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, infoSource := InfoSource.investigativeAgency, writtenRequestMade := true, daysFromLearningToRequestReceived := 10} == false)

-- info from consumer (P02): source excluded
#guard (mustDiscloseInfoOnRequest {subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, infoSource := InfoSource.consumer, writtenRequestMade := true, daysFromLearningToRequestReceived := 10} == false)

-- info from related person (P02): source excluded
#guard (mustDiscloseInfoOnRequest {subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, infoSource := InfoSource.relatedPerson, writtenRequestMade := true, daysFromLearningToRequestReceived := 10} == false)

-- not based on reputation info (P02): must be because of such information
#guard (mustDiscloseInfoOnRequest {subject := Subject.personalInsurance, action := AdverseAction.denied, infoSource := InfoSource.otherPerson, writtenRequestMade := true, daysFromLearningToRequestReceived := 10} == false)

-- right-to-request notice, no request yet (P02 P03): disclose right when action communicated
#guard (mustDiscloseRightToRequest {subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, infoSource := InfoSource.otherPerson} == true)

-- right-to-request notice, request late (P03): notice duty does not depend on the request
#guard (mustDiscloseRightToRequest {subject := Subject.personalInsurance, action := AdverseAction.chargeIncreased, basedOnReputationPersonalInfo := true, infoSource := InfoSource.otherPerson, writtenRequestMade := true, daysFromLearningToRequestReceived := 90} == true)

-- right-to-request notice, agency source (P02 P03): not a user of information under (b)
#guard (mustDiscloseRightToRequest {subject := Subject.personalInsurance, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, infoSource := InfoSource.investigativeAgency} == false)

-- right-to-request notice, dwelling (P02 P03): (b) covers personal insurance only
#guard (mustDiscloseRightToRequest {subject := Subject.dwellingHiring, action := AdverseAction.denied, basedOnReputationPersonalInfo := true, infoSource := InfoSource.otherPerson} == false)

-- right-to-request notice, no action (P02 P03): no adverse action
#guard (mustDiscloseRightToRequest {subject := Subject.personalInsurance, action := AdverseAction.none, basedOnReputationPersonalInfo := true, infoSource := InfoSource.otherPerson} == false)

end CaliforniaLaw.CIV.S1786_40
