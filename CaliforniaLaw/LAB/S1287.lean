/-!
# Labor Code § 1287

Status: **passed**

## The law

Stats. 2017, Ch. 28, Sec. 13 (SB 96, 2017-18 session). In force from 2017-06-27.

**P01** If upon inspection or investigation the director determines that a person is in violation of any statutory provision or rule or regulation relating to the employment of minors, he or she may issue a citation to the person in violation.

**P02** The citation may be served personally, in the same manner as provided for service of a summons as described in Chapter 4 (commencing with Section 413.10) of Title 5 of Part 2 of the Code of Civil Procedure, by certified mail with return receipt requested, or by registered mail in accordance with subdivision (c) of Section 11505 of the Government Code.

**P03** Each citation shall be in writing and shall describe the nature of the violation, including reference to the statutory provisions, rule, or regulation alleged to have been violated.
-/

/-!
## Choices made where the text is open

- Are the three service methods in P02 the only valid ones, or are they only examples? I read them as the only ones.
- "Relating to the employment of minors" is taken as a fact; whether a given provision relates to minors' employment is left to a person.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says the citation 'may be served' by the listed methods. The code treats the list as exclusive, so any other method fails. Reading the list as non-exclusive is also possible.
- 'upon inspection or investigation' is folded into directorDeterminedViolation. A determination made without an inspection or investigation cannot be expressed separately.
-/

namespace CaliforniaLaw.LAB.S1287

/-- How a citation was served (P02). -/
inductive ServiceMethod where
  /-- Served personally, in the manner of service of a summons (CCP Chapter 4). -/
  | personal
  /-- Certified mail with return receipt requested. -/
  | certifiedMailReturnReceipt
  /-- Registered mail in accordance with Gov. Code 11505(c). -/
  | registeredMail
  /-- Any other method, or none. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one citation for a violation relating to employment of minors. -/
structure Case where
  /-- P01: the director determined, upon inspection or investigation, that the person violated a statute, rule or regulation. -/
  directorDeterminedViolation : Bool := false
  /-- P01: the violated provision relates to the employment of minors. -/
  relatesToEmploymentOfMinors : Bool := false
  /-- P03: the citation is in writing. -/
  citationInWriting : Bool := false
  /-- P03: the citation describes the nature of the violation. -/
  describesNature : Bool := false
  /-- P03: the citation references the statutory provisions, rule or regulation alleged violated. -/
  referencesProvisions : Bool := false
  /-- P02: how the citation was served. -/
  service : ServiceMethod := ServiceMethod.other
  deriving DecidableEq, Repr

/-- True when the director may issue the citation (P01) AND it is a proper citation: in writing, describing the violation with references (P03), and served by a method listed in P02. Does NOT cover penalties or appeals. -/
-- P01 "If upon inspection or investigation the director determines that a person is in violation of any statutory provision or rule or regulation relating to the employment of minors, he or she may issue a citation".
-- P02 "The citation may be served personally ..., by certified mail with return receipt requested, or by registered mail ..." (read as the only permitted methods).
-- P03 "Each citation shall be in writing and shall describe the nature of the violation, including reference to the statutory provisions, rule, or regulation alleged to have been violated."
def citationProper (c : Case) : Bool :=
  c.directorDeterminedViolation && c.relatesToEmploymentOfMinors &&
  c.citationInWriting && c.describesNature && c.referencesProvisions &&
  c.service != ServiceMethod.other

private def goodCitation : Case :=
  { directorDeterminedViolation := true, relatesToEmploymentOfMinors := true,
    citationInWriting := true, describesNature := true, referencesProvisions := true,
    service := ServiceMethod.personal }

#guard citationProper {} = false
#guard citationProper goodCitation = true
#guard citationProper { goodCitation with service := ServiceMethod.certifiedMailReturnReceipt } = true
#guard citationProper { goodCitation with service := ServiceMethod.registeredMail } = true
#guard citationProper { goodCitation with service := ServiceMethod.other } = false
#guard citationProper { goodCitation with directorDeterminedViolation := false } = false
#guard citationProper { goodCitation with relatesToEmploymentOfMinors := false } = false
#guard citationProper { goodCitation with citationInWriting := false } = false
#guard citationProper { goodCitation with describesNature := false } = false
#guard citationProper { goodCitation with referencesProvisions := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- proper, personal service (P01 P02 P03): all met
#guard (citationProper {directorDeterminedViolation := true, relatesToEmploymentOfMinors := true, citationInWriting := true, describesNature := true, referencesProvisions := true, service := ServiceMethod.personal} == true)

-- proper, certified mail (P02): listed method
#guard (citationProper {directorDeterminedViolation := true, relatesToEmploymentOfMinors := true, citationInWriting := true, describesNature := true, referencesProvisions := true, service := ServiceMethod.certifiedMailReturnReceipt} == true)

-- proper, registered mail (P02): listed method
#guard (citationProper {directorDeterminedViolation := true, relatesToEmploymentOfMinors := true, citationInWriting := true, describesNature := true, referencesProvisions := true, service := ServiceMethod.registeredMail} == true)

-- other service (P02): not a listed method
#guard (citationProper {directorDeterminedViolation := true, relatesToEmploymentOfMinors := true, citationInWriting := true, describesNature := true, referencesProvisions := true, service := ServiceMethod.other} == false)

-- no determination (P01): requires director's determination
#guard (citationProper {directorDeterminedViolation := false, relatesToEmploymentOfMinors := true, citationInWriting := true, describesNature := true, referencesProvisions := true, service := ServiceMethod.personal} == false)

-- not about minors (P01): must relate to employment of minors
#guard (citationProper {directorDeterminedViolation := true, relatesToEmploymentOfMinors := false, citationInWriting := true, describesNature := true, referencesProvisions := true, service := ServiceMethod.personal} == false)

-- not in writing (P03): shall be in writing
#guard (citationProper {directorDeterminedViolation := true, relatesToEmploymentOfMinors := true, citationInWriting := false, describesNature := true, referencesProvisions := true, service := ServiceMethod.personal} == false)

-- no description (P03): must describe nature
#guard (citationProper {directorDeterminedViolation := true, relatesToEmploymentOfMinors := true, citationInWriting := true, describesNature := false, referencesProvisions := true, service := ServiceMethod.personal} == false)

-- no reference to provisions (P03): must include reference
#guard (citationProper {directorDeterminedViolation := true, relatesToEmploymentOfMinors := true, citationInWriting := true, describesNature := true, referencesProvisions := false, service := ServiceMethod.certifiedMailReturnReceipt} == false)

-- nothing (P01): nothing met
#guard (citationProper {} == false)

-- not about minors, other service (P01 P02): two failures
#guard (citationProper {directorDeterminedViolation := true, relatesToEmploymentOfMinors := false, citationInWriting := true, describesNature := true, referencesProvisions := true, service := ServiceMethod.other} == false)

-- registered mail but not in writing (P02 P03): must be in writing
#guard (citationProper {directorDeterminedViolation := true, relatesToEmploymentOfMinors := true, citationInWriting := false, describesNature := true, referencesProvisions := true, service := ServiceMethod.registeredMail} == false)

end CaliforniaLaw.LAB.S1287
