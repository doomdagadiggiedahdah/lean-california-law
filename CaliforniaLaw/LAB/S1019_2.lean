/-!
# Labor Code § 1019.2

Status: **passed**

## The law

Stats. 2019, Ch. 364, Sec. 10 (SB 112, 2019-20 session). In force from 2019-09-27.

**P01** (a) Except as otherwise required by federal law, a public or private employer, or a person acting on behalf of a public or private employer, shall not reverify the employment eligibility of a current employee at a time or in a manner not required by Section 1324a(b) of Title 8 of the United States Code.

**P02** (b) (1) Except as provided in paragraph (2), an employer who violates subdivision (a) shall be subject to a civil penalty of up to ten thousand dollars ($10,000).

**P03** The penalty shall be recoverable by the Labor Commissioner.

**P04** (2) The actions of an employer that violate subdivision (a) and result in a
civil penalty under paragraph (1) shall not also form the basis for liability or penalty under Section 1019.1.

**P05** (c) Subdivision (a) shall be interpreted and applied consistent with federal law and regulations.

**P06** This section does not prohibit an employer from doing any of the following:

**P07** (1) Reverifying an employees’ employment authorization in a time and manner consistent with Section 274a.2(b)(1)(vii) of Title 8 of the Code of Federal Regulations.

**P08** (2) Taking any lawful action to review the employment authorization of an employee upon knowing that the employee is, or has become, unauthorized to be employed in the United States, consistent with Section 1324a(a)(2) of Title 8 of the United States Code, including in response to
specific and detailed information from any agency within the United States Department of Homeland Security indicating that an employee is not authorized to be employed in the United States.

**P09** (3) Reminding an employee, at least 90 days before the date reverification is required, that the employee will be required to present a document identified in List A or a combination of one document from List B and one document from List C, as required by the I-9 Employment Eligibility Verification Form, showing continued employment authorization on the date that their current employment authorization will expire or on the date that their current documentation will expire, whichever date is sooner.

**P10** (4) Taking any lawful action to correct errors or omissions in a missing or incomplete I-9
Employment Eligibility Verification Form.

**P11** (d) In accordance with state and federal law, nothing in this chapter shall be interpreted, construed, or applied to restrict or limit an employer’s compliance with a memorandum of understanding governing the use of the federal E-Verify system.

**P12** (e) For purposes of this section, the term “knowing” is defined as set forth in Section 274a.1(l) of Title 8 of the Code of Federal Regulations and as interpreted by applicable federal rules, regulations, and controlling federal case law.

**P13** The term “knowing” includes not only actual knowledge, but also knowledge that may fairly be inferred through notice of certain facts and circumstances that would lead a person, through the exercise of reasonable care, to know about a certain condition.

**P14** Constructive knowledge may be found under the circumstances described in Section 274a.1(l)(2) of Title 8 of the Code of Federal Regulations and may not be inferred from an employee’s foreign appearance or accent.
-/

/-!
## Choices made where the text is open

- P05 says (a) must be read consistently with federal law. I did not add any rule for this. A court would decide how it changes the result.
- P11 (E-Verify) begins "nothing in this chapter", but sits in this section. I treated E-Verify MOU compliance as an exception to (a). Is that the intended reach?
- P08 and P12-P14 ("knowing", including constructive knowledge and the bar on foreign appearance or accent): the header gives one fact (actedOnKnowledgeOfUnauthorized). The test for knowledge is decided outside the model.
- P08: the exception covers "lawful action to review" authorization on knowing. Whether a full reverification counts as such an action is not clear. I let it count.
- P04: the bar on also basing liability under Section 1019.1 on the same acts is not modelled, as the header function returns only a number.
- P02 "up to $10,000": the penalty is a maximum. The actual penalty is not modelled.
- P01 "Except as otherwise required by federal law": I used both requiredBy1324a and requiredByFederalLaw as separate exceptions, as the header gives.
- Whether a "reminder" given fewer than 90 days before reverification is due, alone, is a reverification in violation of (a) — the flag only models a timely reminder, so the untimely case is not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P11 (E-Verify MOU compliance) is treated as removing the violation. P11 says only that the chapter must not be applied to restrict that compliance. Treating it as a full exception is a fair reading.
- P04 (no liability under Section 1019.1 for the same acts once a (b)(1) penalty results) is not computed by any function.
- P09's 'at least 90 days before the sooner of the authorization-expiry and document-expiry dates' is packed into onlyTimelyReminder. No dates are modeled, so the 90-day limit and the 'whichever is sooner' choice cannot be tested.
- P01 also binds 'a person acting on behalf of' an employer, while the P02 penalty is stated for 'an employer'. The model does not distinguish the two.
-/

namespace CaliforniaLaw.LAB.S1019_2

/-- An employer's reverification of a current employee's work eligibility (P01-P14). -/
structure Case where
  /-- The employer (or a person acting for it) reverified the employment eligibility of a current employee (P01). -/
  reverified : Bool := false
  /-- The reverification was at a time and in a manner required by 8 USC 1324a(b) (P01). -/
  requiredBy1324a : Bool := false
  /-- Federal law otherwise required the reverification (P01). -/
  requiredByFederalLaw : Bool := false
  /-- The reverification was at a time and in a manner consistent with 8 CFR 274a.2(b)(1)(vii) (P07). -/
  consistentWith274a2 : Bool := false
  /-- The employer knew the employee is or became unauthorized to work, including constructive knowledge as in 8 CFR 274a.1(l) (not inferred from foreign appearance or accent), and took lawful action to review authorization (P08, P12-P14). -/
  actedOnKnowledgeOfUnauthorized : Bool := false
  /-- The employer only reminded the employee, at least 90 days before reverification was due, of the documents needed to show continued authorization (P09). -/
  onlyTimelyReminder : Bool := false
  /-- The action was lawful action to correct errors or omissions in a missing or incomplete Form I-9 (P10). -/
  correctedI9Errors : Bool := false
  /-- The action was in compliance with an E-Verify memorandum of understanding (P11). -/
  eVerifyMOUCompliance : Bool := false
  deriving DecidableEq, Repr

/-- Helper. True if the employer violated subdivision (a).
"(a) Except as otherwise required by federal law, ... an employer ... shall not reverify the employment eligibility of a current employee at a time or in a manner not required by Section 1324a(b) ..."
"This section does not prohibit an employer from doing any of the following: (1) Reverifying ... consistent with Section 274a.2(b)(1)(vii) ... (2) Taking any lawful action to review ... upon knowing ... (3) Reminding an employee ... (4) Taking any lawful action to correct errors or omissions in ... I-9 ..."
"(d) ... nothing in this chapter shall be interpreted ... to restrict or limit an employer's compliance with a memorandum of understanding governing the use of the federal E-Verify system."
Plainest reading: each exception removes the violation (any one is enough). -/
def violatesSubdivisionA (c : Case) : Bool :=
  c.reverified && !c.requiredBy1324a && !c.requiredByFederalLaw &&
    !c.consistentWith274a2 && !c.actedOnKnowledgeOfUnauthorized &&
    !c.onlyTimelyReminder && !c.correctedI9Errors && !c.eVerifyMOUCompliance

/-- Maximum civil penalty, in cents, recoverable by the Labor Commissioner against the employer under subdivision (b)(1): 1,000,000 (i.e. $10,000) if the employer violated subdivision (a), otherwise 0. The same acts cannot also be the basis of liability or penalty under Section 1019.1 (P04). Does NOT cover the amount actually imposed.
"an employer who violates subdivision (a) shall be subject to a civil penalty of up to ten thousand dollars ($10,000)." -/
def maxPenaltyCents (c : Case) : Nat :=
  if violatesSubdivisionA c then 1000000 else 0

#guard maxPenaltyCents { reverified := true } = 1000000
#guard maxPenaltyCents {} = 0
#guard maxPenaltyCents { reverified := true, requiredBy1324a := true } = 0
#guard maxPenaltyCents { reverified := true, requiredByFederalLaw := true } = 0
#guard maxPenaltyCents { reverified := true, consistentWith274a2 := true } = 0
#guard maxPenaltyCents { reverified := true, actedOnKnowledgeOfUnauthorized := true } = 0
#guard maxPenaltyCents { reverified := true, onlyTimelyReminder := true } = 0
#guard maxPenaltyCents { reverified := true, correctedI9Errors := true } = 0
#guard maxPenaltyCents { reverified := true, eVerifyMOUCompliance := true } = 0
#guard violatesSubdivisionA { reverified := true } = true
#guard violatesSubdivisionA { onlyTimelyReminder := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unauthorized reverification (P01 P02): violation of (a): penalty up to $10,000 = 1,000,000 cents
#guard (maxPenaltyCents {reverified := true} == 1000000)

-- no reverification (P01 P02): no violation
#guard (maxPenaltyCents {} == 0)

-- required by 1324a(b) (P01): only prohibited when not required by 1324a(b)
#guard (maxPenaltyCents {reverified := true, requiredBy1324a := true} == 0)

-- otherwise required by federal law (P01): except as otherwise required by federal law
#guard (maxPenaltyCents {reverified := true, requiredByFederalLaw := true} == 0)

-- consistent with 274a.2(b)(1)(vii) (P06 P07): not prohibited
#guard (maxPenaltyCents {reverified := true, consistentWith274a2 := true} == 0)

-- acted on knowledge of unauthorized status (P06 P08): not prohibited
#guard (maxPenaltyCents {reverified := true, actedOnKnowledgeOfUnauthorized := true} == 0)

-- only a timely reminder (P06 P09): reminder at least 90 days before is not prohibited
#guard (maxPenaltyCents {reverified := true, onlyTimelyReminder := true} == 0)

-- correcting I-9 errors (P06 P10): not prohibited
#guard (maxPenaltyCents {reverified := true, correctedI9Errors := true} == 0)

-- E-Verify MOU compliance (P11): chapter not applied to restrict compliance with E-Verify MOU
#guard (maxPenaltyCents {reverified := true, eVerifyMOUCompliance := true} == 0)

-- exception flags without reverification (P01): no reverification, no violation
#guard (maxPenaltyCents {reverified := false, consistentWith274a2 := true, correctedI9Errors := true} == 0)

-- multiple exceptions together (P01 P07 P08): permitted
#guard (maxPenaltyCents {reverified := true, requiredBy1324a := true, consistentWith274a2 := true, actedOnKnowledgeOfUnauthorized := true} == 0)

-- violation amount is not 10000 cents (P02): $10,000 is 1,000,000 cents, not 10,000
#guard (maxPenaltyCents {reverified := true} != 10000)

end CaliforniaLaw.LAB.S1019_2
