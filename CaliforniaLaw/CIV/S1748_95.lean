/-!
# Civil Code § 1748.95

Status: **passed**

## The law

Stats. 2001, Ch. 493, Sec. 1 (SB 125, 2001-02 session). In force from 2002-01-01.

**P01** (a) (1) Upon the request of a person who has obtained a police report pursuant to Section 530.6 of the Penal Code, a credit card issuer shall provide to the person, or to a law enforcement officer specified by the person, copies of all application forms or application information containing the person’s name, address, or other identifying information pertaining to the application filed with the credit card issuer by an unauthorized person in violation of Section 530.5 of the Penal Code.

**P02** (2) Before providing copies pursuant to paragraph (1), the credit card issuer shall inform the requesting person of the categories of identifying information that the unauthorized person used to complete the application and shall require the requesting person to provide identifying information in those categories and a copy of the police report.

**P03** (3) The credit card issuer shall provide copies of all forms and information required by this section, without charge, within 10 business days of receipt of the person’s request and submission of the required copy of the police report and identifying information.

**P04** (b) (1) Before a credit card issuer provides copies to a law enforcement officer pursuant to paragraph (1) of subdivision (a), the credit card issuer may require the requesting person to provide
them with a signed and dated statement by which the person does all of the following:

**P05** (A) Authorizes disclosure for a stated period.

**P06** (B) Specifies the name of the agency or department to which the disclosure is authorized.

**P07** (C) Identifies the type of records that the person authorizes to be disclosed.

**P08** (2) The credit card issuer shall include in the statement to be signed by the requesting person a notice that the person has the right at any time to revoke the authorization.

**P09** (c) As used in this section, “law enforcement officer” means a peace officer as defined by Section 830.1 of the Penal Code.
-/

/-!
## Choices made where the text is open

- "Within 10 business days" is read as day 10 still on time, day 11 late. The section does not define "business day"; the header supplies the count.
- The statement in subdivision (b) is read as needed only if copies go to an officer and the issuer chose to require it; for copies to the requester it is never needed.
- The section says the issuer must tell the requester the categories of identifying information before asking for it (P02); this is not modelled separately and providedIdentifyingInfo is taken as given.
- If no police report was "obtained" the duty is read as not arising, even if a copy is later submitted.
- When the issuer requires a signed statement for an officer, whether the 10-business-day clock starts at the complete request (report and identifying info) or only once the statement is supplied.
-/

/-!
## Points a checker marked as unclear or missing

- When the issuer requires a P04 statement for officer delivery and it is missing, the code treats the duty as not arising, so the deadline cannot be missed. P03's clock runs from the request, report and identifying info, so a stricter reading could start the clock anyway. The code's choice is fair because P04 says 'Before ... provides copies'.
- The issuer's own P02 duty to tell the requester the categories, and the P08 revocation notice, are not modeled.
-/

namespace CaliforniaLaw.CIV.S1748_95

/-- Facts about one request to a credit card issuer for application records
(CIV 1748.95). -/
structure Case where
  /-- The requester obtained a police report under Penal Code 530.6 (P01). -/
  hasPoliceReport : Bool := false
  /-- An application was filed with the issuer by an unauthorized person in violation of
  Penal Code 530.5 (P01). Left to that section; one yes/no. -/
  unauthorizedApplicationExists : Bool := false
  /-- The requester asked that copies go to a law enforcement officer rather than to
  themself (P01). -/
  copiesToOfficer : Bool := false
  /-- That officer is a peace officer as defined in Penal Code 830.1 (P09). Only matters
  if `copiesToOfficer`. -/
  officerIsPeaceOfficer830_1 : Bool := false
  /-- The requester submitted a copy of the police report (P02, P03). -/
  submittedPoliceReportCopy : Bool := false
  /-- The requester provided identifying information in the categories the unauthorized
  person used, after the issuer told them those categories (P02, P03). -/
  providedIdentifyingInfo : Bool := false
  /-- The issuer actually required a signed, dated statement before giving copies to an
  officer (P04). If false, the issuer cannot withhold for lack of one. -/
  issuerRequiredStatement : Bool := false
  /-- The requester gave a signed and dated statement (P04). -/
  statementSignedAndDated : Bool := false
  /-- The statement authorizes disclosure for a stated period (P05). -/
  statementStatesPeriod : Bool := false
  /-- The statement names the agency or department receiving disclosure (P06). -/
  statementNamesAgency : Bool := false
  /-- The statement identifies the type of records to be disclosed (P07). -/
  statementIdentifiesRecords : Bool := false
  /-- Business days since the issuer received the request together with the police
  report and identifying information, as of the question date (P03). -/
  businessDaysSinceCompleteRequest : Nat := 0
  /-- Business days after that complete request at which copies were delivered; `none`
  if not yet delivered (P03). -/
  deliveredAtBusinessDay : Option Nat := none
  deriving DecidableEq, Repr

-- P04-P07: a signed and dated statement that states a period, names the agency, and
-- identifies the type of records ("does all of the following").
def statementComplete (c : Case) : Bool :=
  c.statementSignedAndDated && c.statementStatesPeriod && c.statementNamesAgency
    && c.statementIdentifiesRecords

/-- True if the issuer must provide copies of the application forms and information to
the requester or the specified officer: unauthorized application exists, police report
obtained and submitted, identifying information provided, and, for an officer, a peace
officer under 830.1 and, if the issuer required it, a complete signed statement. It does
NOT cover timing or the contents of the statement notice. -/
-- "Upon the request of a person who has obtained a police report ..., a credit card issuer
-- shall provide to the person, or to a law enforcement officer specified by the person,
-- copies of all application forms ..."; "shall require the requesting person to provide
-- identifying information ... and a copy of the police report"; "the credit card issuer
-- may require the requesting person to provide them with a signed and dated statement";
-- "'law enforcement officer' means a peace officer as defined by Section 830.1".
def issuerMustProvideCopies (c : Case) : Bool :=
  c.unauthorizedApplicationExists && c.hasPoliceReport && c.submittedPoliceReportCopy
    && c.providedIdentifyingInfo
    && (!c.copiesToOfficer ||
        (c.officerIsPeaceOfficer830_1 && (!c.issuerRequiredStatement || statementComplete c)))

/-- True if the issuer has missed the 10-business-day deadline to provide copies free of
charge: copies were due and either delivered after business day 10 or not delivered and
more than 10 business days have passed. False if no duty exists or the deadline was met
or is not yet passed. -/
-- "within 10 business days of receipt of the person's request and submission of the
-- required copy of the police report and identifying information."
def deliveryDeadlineMissed (c : Case) : Bool :=
  issuerMustProvideCopies c &&
    (match c.deliveredAtBusinessDay with
      | some d => decide (10 < d)
      | none => decide (10 < c.businessDaysSinceCompleteRequest))

def okReq : Case :=
  { hasPoliceReport := true, unauthorizedApplicationExists := true,
    submittedPoliceReportCopy := true, providedIdentifyingInfo := true }

def officerReq : Case :=
  { okReq with copiesToOfficer := true, officerIsPeaceOfficer830_1 := true }

#guard issuerMustProvideCopies okReq = true
#guard issuerMustProvideCopies { okReq with hasPoliceReport := false } = false
#guard issuerMustProvideCopies { okReq with unauthorizedApplicationExists := false } = false
#guard issuerMustProvideCopies { okReq with submittedPoliceReportCopy := false } = false
#guard issuerMustProvideCopies { okReq with providedIdentifyingInfo := false } = false
#guard issuerMustProvideCopies officerReq = true
#guard issuerMustProvideCopies { officerReq with officerIsPeaceOfficer830_1 := false } = false
#guard issuerMustProvideCopies { officerReq with issuerRequiredStatement := true } = false
#guard issuerMustProvideCopies { officerReq with issuerRequiredStatement := true, statementSignedAndDated := true, statementStatesPeriod := true, statementNamesAgency := true, statementIdentifiesRecords := true } = true
#guard issuerMustProvideCopies { officerReq with issuerRequiredStatement := true, statementSignedAndDated := true, statementStatesPeriod := true, statementNamesAgency := true } = false
#guard issuerMustProvideCopies { okReq with officerIsPeaceOfficer830_1 := false, issuerRequiredStatement := true } = true
#guard deliveryDeadlineMissed { okReq with deliveredAtBusinessDay := some 10 } = false
#guard deliveryDeadlineMissed { okReq with deliveredAtBusinessDay := some 11 } = true
#guard deliveryDeadlineMissed { okReq with deliveredAtBusinessDay := some 9 } = false
#guard deliveryDeadlineMissed { okReq with businessDaysSinceCompleteRequest := 10 } = false
#guard deliveryDeadlineMissed { okReq with businessDaysSinceCompleteRequest := 11 } = true
#guard deliveryDeadlineMissed { okReq with hasPoliceReport := false, businessDaysSinceCompleteRequest := 20 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- copies to self, all conditions (P01 P02): police report, unauthorized application, ID info and report copy given
#guard (issuerMustProvideCopies { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true } == true)

-- no police report obtained (P01): request must be by a person who obtained a 530.6 police report
#guard (issuerMustProvideCopies { unauthorizedApplicationExists := true, hasPoliceReport := false, submittedPoliceReportCopy := true, providedIdentifyingInfo := true } == false)

-- police report copy not submitted (P02): issuer shall require a copy of the police report before providing
#guard (issuerMustProvideCopies { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := false, providedIdentifyingInfo := true } == false)

-- identifying info not provided (P02): issuer shall require identifying information first
#guard (issuerMustProvideCopies { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := false } == false)

-- no unauthorized application (P01): copies are of applications filed by an unauthorized person
#guard (issuerMustProvideCopies { unauthorizedApplicationExists := false, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true } == false)

-- to peace officer, no statement required (P01 P04 P09): statement is optional (may); not required here
#guard (issuerMustProvideCopies { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, copiesToOfficer := true, officerIsPeaceOfficer830_1 := true } == true)

-- to officer who is not 830.1 peace officer (P01 P09): law enforcement officer means an 830.1 peace officer
#guard (issuerMustProvideCopies { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, copiesToOfficer := true, officerIsPeaceOfficer830_1 := false } == false)

-- to officer, complete statement required and given (P04 P05 P06 P07): required statement complete
#guard (issuerMustProvideCopies { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, copiesToOfficer := true, officerIsPeaceOfficer830_1 := true, issuerRequiredStatement := true, statementSignedAndDated := true, statementStatesPeriod := true, statementNamesAgency := true, statementIdentifiesRecords := true } == true)

-- required statement lacks agency (P04 P06): statement must specify the agency
#guard (issuerMustProvideCopies { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, copiesToOfficer := true, officerIsPeaceOfficer830_1 := true, issuerRequiredStatement := true, statementSignedAndDated := true, statementStatesPeriod := true, statementNamesAgency := false, statementIdentifiesRecords := true } == false)

-- required statement lacks period (P04 P05): statement must authorize for a stated period
#guard (issuerMustProvideCopies { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, copiesToOfficer := true, officerIsPeaceOfficer830_1 := true, issuerRequiredStatement := true, statementSignedAndDated := true, statementStatesPeriod := false, statementNamesAgency := true, statementIdentifiesRecords := true } == false)

-- required statement not signed (P04): must be signed and dated
#guard (issuerMustProvideCopies { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, copiesToOfficer := true, officerIsPeaceOfficer830_1 := true, issuerRequiredStatement := true, statementSignedAndDated := false, statementStatesPeriod := true, statementNamesAgency := true, statementIdentifiesRecords := true } == false)

-- copies to self, issuer demands statement anyway (P01 P04): statement option applies only before giving copies to an officer
#guard (issuerMustProvideCopies { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, issuerRequiredStatement := true } == true)

-- delivered on business day 10 (P03): within 10 business days
#guard (deliveryDeadlineMissed { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, businessDaysSinceCompleteRequest := 20, deliveredAtBusinessDay := some 10 } == false)

-- delivered on business day 11 (P03): past 10 business days
#guard (deliveryDeadlineMissed { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, businessDaysSinceCompleteRequest := 20, deliveredAtBusinessDay := some 11 } == true)

-- delivered on business day 9 (P03): within 10 business days
#guard (deliveryDeadlineMissed { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, businessDaysSinceCompleteRequest := 20, deliveredAtBusinessDay := some 9 } == false)

-- not delivered, 10 days passed (P03): still within 10 business days
#guard (deliveryDeadlineMissed { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, businessDaysSinceCompleteRequest := 10, deliveredAtBusinessDay := none } == false)

-- not delivered, 11 days passed (P03): more than 10 business days without delivery
#guard (deliveryDeadlineMissed { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, businessDaysSinceCompleteRequest := 11, deliveredAtBusinessDay := none } == true)

-- not delivered, 9 days passed (P03): deadline not yet passed
#guard (deliveryDeadlineMissed { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, businessDaysSinceCompleteRequest := 9, deliveredAtBusinessDay := none } == false)

-- no duty, long delay (P01 P03): no duty to provide copies at all
#guard (deliveryDeadlineMissed { unauthorizedApplicationExists := true, hasPoliceReport := false, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, businessDaysSinceCompleteRequest := 30, deliveredAtBusinessDay := none } == false)

-- officer not peace officer, long delay (P03 P09): no duty to send to a non-830.1 officer
#guard (deliveryDeadlineMissed { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, copiesToOfficer := true, officerIsPeaceOfficer830_1 := false, businessDaysSinceCompleteRequest := 30, deliveredAtBusinessDay := none } == false)

-- to peace officer, not delivered, 11 days (P01 P03): duty exists and more than 10 business days passed
#guard (deliveryDeadlineMissed { unauthorizedApplicationExists := true, hasPoliceReport := true, submittedPoliceReportCopy := true, providedIdentifyingInfo := true, copiesToOfficer := true, officerIsPeaceOfficer830_1 := true, businessDaysSinceCompleteRequest := 11, deliveredAtBusinessDay := none } == true)

end CaliforniaLaw.CIV.S1748_95
