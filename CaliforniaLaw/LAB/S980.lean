/-!
# Labor Code § 980

Status: **passed**

## The law

Stats. 2013, Ch. 76, Sec. 142 (AB 383, 2013-14 session). In force from 2014-01-01.

**P01** (a) As used in this chapter, “social media” means an electronic service or account, or electronic content, including, but not limited to, videos, still photographs, blogs, video blogs, podcasts, instant and text messages, email, online services or accounts, or Internet Web site profiles or locations.

**P02** (b) An employer shall not require or request an employee or applicant for employment to do any of the following:

**P03** (1) Disclose a username or password for the purpose of accessing personal social media.

**P04** (2) Access personal social media in the presence of the employer.

**P05** (3) Divulge
any personal social media, except as provided in subdivision (c).

**P06** (c) Nothing in this section shall affect an employer’s existing rights and obligations to request an employee to divulge personal social media reasonably believed to be relevant to an investigation of allegations of employee misconduct or employee violation of applicable laws and regulations, provided that the social media is used solely for purposes of that investigation or a related proceeding.

**P07** (d) Nothing in this section precludes an employer from requiring or requesting an employee to disclose a username, password, or other method for the purpose of accessing an employer-issued electronic device.

**P08** (e) An employer shall not discharge, discipline, threaten to discharge or discipline, or otherwise retaliate against an employee or applicant for not
complying with a request or demand by the employer that violates this section.

**P09** However, this section does not prohibit an employer from terminating or otherwise taking an adverse action against an employee or applicant if otherwise permitted by law.
-/

/-!
## Choices made where the text is open

- Subdivision (c) speaks only of "an employee", not an applicant, but the header has one combined flag isEmployeeOrApplicant. Modelled so the investigation exception applies to both; a person must decide whether applicants are excluded. The header may be missing a separate employee-versus-applicant fact.
- (c) says nothing "shall affect an employer's existing rights"; modelled as an exception needing both reasonable belief of relevance and sole use. Whether the sole-use condition is measured at the time of the request or afterwards is unclear.
- (c) mentions only "request", while (b)(3) says "require or request"; modelled as covering both.
- "Otherwise permitted by law" in P09 is left to other law and taken as a given fact; it is unclear whether it can excuse retaliation for refusing a prohibited demand.
- P01's definition of "social media" is broad and not modelled; the header's demand types are taken as already classified.
- Does a demand for credentials to personal social media that is also relevant to an investigation fall under (c)? (c) mentions only divulging; modelled as still prohibited.
- Whether the (c) investigation exception covers applicants (it speaks only of requesting an "employee"), and whether it covers "requiring" as well as "requesting".
-/

/-!
## Points a checker marked as unclear or missing

- P09 'otherwise permitted by law' is modeled as overriding P08 entirely when true; fair reading of the 'However' clause.
- employee and applicant are merged into one Bool (isEmployeeOrApplicant). The P06 investigation exception covers only a request to an 'employee', so the same request to an applicant should stay prohibited; the code cannot express this and would exempt it.
- 'require' and 'request' are not distinguished. P06 preserves only rights to 'request' divulging; a requirement under investigation circumstances cannot be expressed, so the code may exempt it.
-/

namespace CaliforniaLaw.LAB.S980

/-- What the employer required or requested. -/
inductive Demand where
  /-- Disclose a username or password to access personal social media (P03). -/
  | disclosePersonalCredentials
  /-- Access personal social media in the employer's presence (P04). -/
  | accessInPresence
  /-- Divulge any personal social media (P05). -/
  | divulgePersonalContent
  /-- Disclose credentials for an employer-issued electronic device (P07). -/
  | employerDeviceCredentials
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an employer's demand and any response to refusal (P02-P09). -/
structure Case where
  /-- What the employer required or requested (P02). -/
  demand : Demand := Demand.other
  /-- The person is an employee or applicant for employment (P02). -/
  isEmployeeOrApplicant : Bool := true
  /-- Only for divulging content: the social media is reasonably believed relevant to an investigation of employee misconduct or violation of laws or regulations (P06). -/
  relevantToInvestigation : Bool := false
  /-- Only for divulging content: the social media is used solely for that investigation or a related proceeding (P06). -/
  usedSolelyForInvestigation : Bool := false
  /-- The employer discharged, disciplined, threatened to, or otherwise retaliated against the person for not complying with the demand (P08). -/
  retaliated : Bool := false
  /-- The adverse action is otherwise permitted by law (P09). -/
  adverseActionOtherwisePermitted : Bool := false
  deriving DecidableEq, Repr

-- "(b) An employer shall not require or request an employee or applicant for employment to ...
-- (1) Disclose a username or password for the purpose of accessing personal social media.
-- (2) Access personal social media in the presence of the employer.
-- (3) Divulge any personal social media, except as provided in subdivision (c)."
-- "(c) Nothing in this section shall affect an employer's existing rights ... to request an employee
-- to divulge personal social media reasonably believed to be relevant to an investigation ...,
-- provided that the social media is used solely for purposes of that investigation or a related proceeding."
-- Exception needs BOTH relevance and sole-use. (d) employer-device credentials are not prohibited.
/-- True if the employer's demand itself is prohibited by P02-P07. Does NOT cover retaliation. -/
def demandProhibited (c : Case) : Bool :=
  c.isEmployeeOrApplicant &&
    (match c.demand with
     | .disclosePersonalCredentials => true
     | .accessInPresence => true
     | .divulgePersonalContent => !(c.relevantToInvestigation && c.usedSolelyForInvestigation)
     | .employerDeviceCredentials => false
     | .other => false)

-- "(e) An employer shall not discharge, discipline, threaten ..., or otherwise retaliate against an
-- employee or applicant for not complying with a request or demand by the employer that violates this
-- section. However, this section does not prohibit an employer from terminating or otherwise taking an
-- adverse action ... if otherwise permitted by law."
/-- True if the retaliation is prohibited by P08 (the demand must be one that violates the section; P09 exception applies).
Does NOT cover remedies. -/
def retaliationProhibited (c : Case) : Bool :=
  demandProhibited c && c.retaliated && !c.adverseActionOtherwisePermitted

#guard demandProhibited { demand := .disclosePersonalCredentials } = true
#guard demandProhibited { demand := .accessInPresence } = true
#guard demandProhibited { demand := .divulgePersonalContent } = true
#guard demandProhibited { demand := .divulgePersonalContent, relevantToInvestigation := true } = true
#guard demandProhibited { demand := .divulgePersonalContent, usedSolelyForInvestigation := true } = true
#guard demandProhibited { demand := .divulgePersonalContent, relevantToInvestigation := true, usedSolelyForInvestigation := true } = false
#guard demandProhibited { demand := .employerDeviceCredentials } = false
#guard demandProhibited { demand := .other } = false
#guard demandProhibited { demand := .accessInPresence, isEmployeeOrApplicant := false } = false
#guard retaliationProhibited { demand := .accessInPresence, retaliated := true } = true
#guard retaliationProhibited { demand := .accessInPresence, retaliated := true, adverseActionOtherwisePermitted := true } = false
#guard retaliationProhibited { demand := .accessInPresence, retaliated := false } = false
#guard retaliationProhibited { demand := .employerDeviceCredentials, retaliated := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- demand personal credentials (P02 P03): (b)(1)
#guard (demandProhibited { demand := .disclosePersonalCredentials } == true)

-- access in presence (P02 P04): (b)(2)
#guard (demandProhibited { demand := .accessInPresence } == true)

-- divulge content, no investigation (P02 P05): (b)(3)
#guard (demandProhibited { demand := .divulgePersonalContent } == true)

-- divulge content for investigation used solely for it (P05 P06): (c) exception
#guard (demandProhibited { demand := .divulgePersonalContent, relevantToInvestigation := true, usedSolelyForInvestigation := true } == false)

-- relevant but not used solely (P05 P06): proviso not met
#guard (demandProhibited { demand := .divulgePersonalContent, relevantToInvestigation := true, usedSolelyForInvestigation := false } == true)

-- used solely but not relevant (P05 P06): not reasonably believed relevant
#guard (demandProhibited { demand := .divulgePersonalContent, relevantToInvestigation := false, usedSolelyForInvestigation := true } == true)

-- investigation flags do not save credentials demand (P03 P06): (c) applies only to divulging
#guard (demandProhibited { demand := .disclosePersonalCredentials, relevantToInvestigation := true, usedSolelyForInvestigation := true } == true)

-- employer device credentials (P07): (d)
#guard (demandProhibited { demand := .employerDeviceCredentials } == false)

-- other demand (P02): not listed
#guard (demandProhibited { demand := .other } == false)

-- not employee or applicant (P02): applies to employee or applicant
#guard (demandProhibited { demand := .disclosePersonalCredentials, isEmployeeOrApplicant := false } == false)

-- retaliation for refusing credentials (P08): (e)
#guard (retaliationProhibited { demand := .disclosePersonalCredentials, retaliated := true } == true)

-- retaliation otherwise permitted by law (P08 P09): P09
#guard (retaliationProhibited { demand := .disclosePersonalCredentials, retaliated := true, adverseActionOtherwisePermitted := true } == false)

-- retaliation over device credentials (P07 P08): request does not violate section
#guard (retaliationProhibited { demand := .employerDeviceCredentials, retaliated := true } == false)

-- no retaliation (P08): nothing done
#guard (retaliationProhibited { demand := .accessInPresence, retaliated := false } == false)

-- retaliation over investigation request (P06 P08): request does not violate section
#guard (retaliationProhibited { demand := .divulgePersonalContent, relevantToInvestigation := true, usedSolelyForInvestigation := true, retaliated := true } == false)

-- retaliation over non-solely-used divulge (P05 P06 P08): request violates section
#guard (retaliationProhibited { demand := .divulgePersonalContent, relevantToInvestigation := true, retaliated := true } == true)

-- retaliation over other demand (P08): request does not violate section
#guard (retaliationProhibited { demand := .other, retaliated := true } == false)

end CaliforniaLaw.LAB.S980
