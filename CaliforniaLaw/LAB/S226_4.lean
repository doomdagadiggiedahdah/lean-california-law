/-!
# Labor Code § 226.4

Status: **passed**

## The law

Stats. 2017, Ch. 28, Sec. 10 (SB 96, 2017-18 session). In force from 2017-06-27.

**P01** If, upon inspection or investigation, the Labor Commissioner determines that an employer is in violation of subdivision (a) of Section 226, the Labor Commissioner may issue a citation to the person in violation.

**P02** The citation may be served personally, in the same manner as provided for service of a summons as described in Chapter 4 (commencing with Section 413.10) of Title 5 of Part 2 of the Code of Civil Procedure, by certified mail with return receipt requested, or by registered mail in accordance with subdivision (c) of Section 11505 of the Government Code.

**P03** Each citation shall be in writing and shall describe the nature of the violation, including reference to the statutory provision alleged to have been violated.
-/

/-!
## Choices made where the text is open

- P01 and P03: mayIssueCitation looks only at the Commissioner's determination. Whether a citation lacking the P03 content may still be issued is not decided; content is checked separately in contentValid.
-/

namespace CaliforniaLaw.LAB.S226_4

/-- How a citation was delivered (P02). -/
inductive ServiceMethod where
  /-- Served personally, as a summons is served under CCP Chapter 4 (commencing with 413.10). -/
  | personal
  /-- Certified mail with return receipt requested. -/
  | certifiedMailReturnReceipt
  /-- Registered mail in accordance with Government Code 11505(c). -/
  | registeredMail
  /-- Any other way. -/
  | other
  deriving DecidableEq, Repr

/-- A Labor Commissioner citation matter. -/
structure Case where
  /-- Upon inspection or investigation, the Labor Commissioner determines the employer is in violation of Labor Code 226(a) (P01). -/
  commissionerDeterminesViolation226a : Bool := false
  /-- How the citation was or will be served (P02). -/
  service : ServiceMethod := ServiceMethod.personal
  /-- The citation is in writing (P03). -/
  inWriting : Bool := true
  /-- The citation describes the nature of the violation (P03). -/
  describesNature : Bool := true
  /-- The citation refers to the statutory provision alleged to have been violated (P03). -/
  referencesStatute : Bool := true
  deriving DecidableEq, Repr

/-- True if the Labor Commissioner may issue a citation (P01). Does not cover penalties or appeals. -/
/- "If, upon inspection or investigation, the Labor Commissioner determines that an employer is in violation of subdivision (a) of Section 226, the Labor Commissioner may issue a citation to the person in violation." -/
def mayIssueCitation (c : Case) : Bool :=
  c.commissionerDeterminesViolation226a

/-- True if the citation was served by a method this section allows (P02). Does not cover proof of service or timing. -/
/- "The citation may be served personally ..., by certified mail with return receipt requested, or by registered mail in accordance with subdivision (c) of Section 11505 of the Government Code." -/
def serviceAllowed (c : Case) : Bool :=
  match c.service with
  | ServiceMethod.personal => true
  | ServiceMethod.certifiedMailReturnReceipt => true
  | ServiceMethod.registeredMail => true
  | ServiceMethod.other => false

/-- True if the citation meets this section's content requirements: in writing, describes the nature of the violation, and references the statutory provision (P03). -/
/- "Each citation shall be in writing and shall describe the nature of the violation, including reference to the statutory provision alleged to have been violated." -/
def contentValid (c : Case) : Bool :=
  c.inWriting && c.describesNature && c.referencesStatute

#guard mayIssueCitation ({} : Case) == false
#guard mayIssueCitation ({ commissionerDeterminesViolation226a := true } : Case) == true
#guard serviceAllowed ({} : Case) == true
#guard serviceAllowed ({ service := ServiceMethod.certifiedMailReturnReceipt } : Case) == true
#guard serviceAllowed ({ service := ServiceMethod.registeredMail } : Case) == true
#guard serviceAllowed ({ service := ServiceMethod.other } : Case) == false
#guard contentValid ({} : Case) == true
#guard contentValid ({ inWriting := false } : Case) == false
#guard contentValid ({ describesNature := false } : Case) == false
#guard contentValid ({ referencesStatute := false } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation determined (P01): may issue
#guard (mayIssueCitation {commissionerDeterminesViolation226a := true} == true)

-- no determination (P01): no determination
#guard (mayIssueCitation {} == false)

-- determined, other service (P01): issuing does not depend on service
#guard (mayIssueCitation {commissionerDeterminesViolation226a := true, service := ServiceMethod.other} == true)

-- personal service (P02): allowed
#guard (serviceAllowed {service := ServiceMethod.personal} == true)

-- certified mail (P02): allowed
#guard (serviceAllowed {service := ServiceMethod.certifiedMailReturnReceipt} == true)

-- registered mail (P02): allowed
#guard (serviceAllowed {service := ServiceMethod.registeredMail} == true)

-- other service (P02): not listed
#guard (serviceAllowed {service := ServiceMethod.other} == false)

-- content complete (P03): all three met
#guard (contentValid {} == true)

-- not in writing (P03): must be in writing
#guard (contentValid {inWriting := false} == false)

-- no nature described (P03): must describe nature
#guard (contentValid {describesNature := false} == false)

-- no statute reference (P03): must reference statute
#guard (contentValid {referencesStatute := false} == false)

-- nothing (P03): none met
#guard (contentValid {inWriting := false, describesNature := false, referencesStatute := false} == false)

-- content valid with other service (P03): content separate from service
#guard (contentValid {service := ServiceMethod.other} == true)

end CaliforniaLaw.LAB.S226_4
