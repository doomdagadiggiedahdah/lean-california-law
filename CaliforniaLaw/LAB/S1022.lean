/-!
# Labor Code § 1022

Status: **passed**

## The law

Stats. 1982, Ch. 761, Sec. 3. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** If upon inspection or investigation the Labor Commissioner determines that any person is employing workers in violation of Section 1021 or 1021.5, he or she may issue a citation to the person in violation.

**P02** The citation may be served personally or by registered mail in accordance with subdivision (c) of Section 11505 of the Government Code.

**P03** Each citation shall be in writing and shall describe the nature of the violation, including reference to the statutory provision alleged to have been violated.
-/

/-!
## Choices made where the text is open

- P02 "may be served personally or by registered mail": I read this as the only permitted methods (other service is invalid). Could be read as merely allowing these without excluding others.
- P01 "he or she may issue": modelled as permission when the determination exists; no further discretion modelled.
- Personal service where the Gov. Code 11505(c) flag is false: unclear whether "in accordance with subdivision (c)" qualifies personal service or only registered mail.
- Service by some other method (ServiceMethod.other): P02 says the citation "may" be served personally or by registered mail; unclear whether that is exclusive.
- citationValid when citationPrepared is false: the section says nothing about a citation that has not been prepared.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says 'personally or by registered mail in accordance with subdivision (c) of Section 11505'. The code requires serviceFollowsGovCode11505c for personal service too. If 'in accordance with' modifies only registered mail, a personal service with that flag false would be valid. Both readings are grammatically possible.
- P02 says 'may be served'. The code reads this as an exclusive list of methods (any other method makes the citation invalid). That is a fair reading but not the only one.
- The service requirement is folded into citationValid even though P03 is only about the citation's content. Service is a separate matter in the text.
-/

namespace CaliforniaLaw.LAB.S1022

/-- How a citation was served (P02). -/
inductive ServiceMethod where
  | personal
  | registeredMail
  | other
  deriving DecidableEq, Repr

/-- Facts about a possible citation by the Labor Commissioner. -/
structure Case where
  /-- Upon inspection or investigation, the Labor Commissioner determined that the person is employing workers in violation of Section 1021 or 1021.5 (P01). -/
  determinedViolation : Bool := false
  /-- A citation has been prepared; the next fields describe it (P03). -/
  citationPrepared : Bool := false
  /-- The citation is in writing (P03). -/
  inWriting : Bool := false
  /-- The citation describes the nature of the violation (P03). -/
  describesNature : Bool := false
  /-- The citation refers to the statutory provision alleged to have been violated (P03). -/
  citesProvision : Bool := false
  /-- How the citation was served (P02). -/
  service : ServiceMethod := ServiceMethod.other
  /-- Whether service followed Government Code 11505(c); one yes/no left to that other section (P02). -/
  serviceFollowsGovCode11505c : Bool := false
  deriving DecidableEq, Repr

/-- True if the Labor Commissioner may issue a citation to the person (P01). Does not cover whether the citation's form is valid or how it is served. -/
-- P01: "If upon inspection or investigation the Labor Commissioner determines that any
-- person is employing workers in violation of Section 1021 or 1021.5, he or she may
-- issue a citation to the person in violation."
def mayIssueCitation (c : Case) : Bool := c.determinedViolation

-- P02: "The citation may be served personally or by registered mail in accordance with
-- subdivision (c) of Section 11505 of the Government Code."
-- Plainest reading: only these two methods are allowed ("may" read as the permitted list).
def serviceOk (c : Case) : Bool :=
  match c.service with
  | ServiceMethod.personal => true
  | ServiceMethod.registeredMail => true
  | ServiceMethod.other => false

/-- True if the prepared citation meets the section's requirements: in writing, describes the nature of the violation and cites the provision (P03), and is served personally or by registered mail per Gov. Code 11505(c) (P02). Does not cover whether issuing it was authorised. -/
-- P03: "Each citation shall be in writing and shall describe the nature of the violation,
-- including reference to the statutory provision alleged to have been violated."
def citationValid (c : Case) : Bool :=
  c.citationPrepared && c.inWriting && c.describesNature && c.citesProvision
    && serviceOk c && c.serviceFollowsGovCode11505c

#guard mayIssueCitation { determinedViolation := true } == true
#guard mayIssueCitation {} == false
#guard citationValid { citationPrepared := true, inWriting := true, describesNature := true, citesProvision := true, service := ServiceMethod.personal, serviceFollowsGovCode11505c := true } == true
#guard citationValid { citationPrepared := true, inWriting := true, describesNature := true, citesProvision := true, service := ServiceMethod.registeredMail, serviceFollowsGovCode11505c := true } == true
#guard citationValid { citationPrepared := true, inWriting := true, describesNature := true, citesProvision := true, service := ServiceMethod.other, serviceFollowsGovCode11505c := true } == false
#guard citationValid { citationPrepared := true, inWriting := true, describesNature := true, citesProvision := false, service := ServiceMethod.personal, serviceFollowsGovCode11505c := true } == false
#guard citationValid { citationPrepared := true, inWriting := false, describesNature := true, citesProvision := true, service := ServiceMethod.personal, serviceFollowsGovCode11505c := true } == false
#guard citationValid { citationPrepared := true, inWriting := true, describesNature := true, citesProvision := true, service := ServiceMethod.personal, serviceFollowsGovCode11505c := false } == false
#guard citationValid { citationPrepared := false, inWriting := true, describesNature := true, citesProvision := true, service := ServiceMethod.personal, serviceFollowsGovCode11505c := true } == false
#guard citationValid { citationPrepared := true, inWriting := true, describesNature := false, citesProvision := true, service := ServiceMethod.personal, serviceFollowsGovCode11505c := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation determined (P01): commissioner determined violation of 1021/1021.5, may issue citation
#guard (mayIssueCitation {determinedViolation := true} == true)

-- no determination (P01): authority arises only upon such a determination
#guard (mayIssueCitation {determinedViolation := false} == false)

-- no determination though citation perfect (P01 P02 P03): a well-formed citation does not supply the determination
#guard (mayIssueCitation {determinedViolation := false, citationPrepared := true, inWriting := true, describesNature := true, citesProvision := true, service := ServiceMethod.personal, serviceFollowsGovCode11505c := true} == false)

-- determination with defective citation (P01): authority to issue does not depend on form
#guard (mayIssueCitation {determinedViolation := true, citationPrepared := true, inWriting := false} == true)

-- all elements personal service (P02 P03): written, describes nature, cites provision, served personally per 11505(c)
#guard (citationValid {determinedViolation := true, citationPrepared := true, inWriting := true, describesNature := true, citesProvision := true, service := ServiceMethod.personal, serviceFollowsGovCode11505c := true} == true)

-- all elements registered mail (P02 P03): registered mail in accordance with 11505(c)
#guard (citationValid {determinedViolation := true, citationPrepared := true, inWriting := true, describesNature := true, citesProvision := true, service := ServiceMethod.registeredMail, serviceFollowsGovCode11505c := true} == true)

-- not in writing (P03): each citation shall be in writing
#guard (citationValid {determinedViolation := true, citationPrepared := true, inWriting := false, describesNature := true, citesProvision := true, service := ServiceMethod.personal, serviceFollowsGovCode11505c := true} == false)

-- no nature described (P03): shall describe the nature of the violation
#guard (citationValid {determinedViolation := true, citationPrepared := true, inWriting := true, describesNature := false, citesProvision := true, service := ServiceMethod.personal, serviceFollowsGovCode11505c := true} == false)

-- no provision cited (P03): must include reference to statutory provision
#guard (citationValid {determinedViolation := true, citationPrepared := true, inWriting := true, describesNature := true, citesProvision := false, service := ServiceMethod.registeredMail, serviceFollowsGovCode11505c := true} == false)

-- registered mail not per 11505(c) (P02): registered mail must be in accordance with 11505(c)
#guard (citationValid {determinedViolation := true, citationPrepared := true, inWriting := true, describesNature := true, citesProvision := true, service := ServiceMethod.registeredMail, serviceFollowsGovCode11505c := false} == false)

-- valid form without determination (P02 P03): citationValid does not cover authorization
#guard (citationValid {determinedViolation := false, citationPrepared := true, inWriting := true, describesNature := true, citesProvision := true, service := ServiceMethod.personal, serviceFollowsGovCode11505c := true} == true)

-- only writing (P03): missing nature and provision
#guard (citationValid {determinedViolation := true, citationPrepared := true, inWriting := true, service := ServiceMethod.personal, serviceFollowsGovCode11505c := true} == false)

end CaliforniaLaw.LAB.S1022
