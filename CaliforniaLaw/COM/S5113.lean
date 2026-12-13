/-!
# Commercial Code § 5113

Status: **passed**

## The law

Stats. 1996, Ch. 176, Sec. 7 (SB 1599, 1995-96 session). In force from 1997-01-01.

**P01** (a) A successor of a beneficiary may consent to amendments, sign and present documents, and receive payment or other items of value in the name of the beneficiary without disclosing its status as a successor.

**P02** (b) A successor of a beneficiary may consent to amendments, sign and present documents, and receive payment or other items of value in its own name as the disclosed successor of the beneficiary.

**P03** Except as otherwise provided in subdivision (e), an issuer shall recognize a disclosed successor of a beneficiary as beneficiary in full substitution for its predecessor upon compliance with the requirements for recognition by the issuer of a transfer of drawing rights by operation of law under the standard practice referred to in subdivision (e) of Section 5108 or, in the absence of such a practice, compliance with other reasonable procedures sufficient to protect the issuer.

**P04** (c) An issuer is not obliged to determine
whether a purported successor is a successor of a beneficiary or whether the signature of a purported successor is genuine or authorized.

**P05** (d) Honor of a purported successor’s apparently complying presentation under subdivision (a) or (b) has the consequences specified in subdivision (i) of Section 5108 even if the purported successor is not the successor of a beneficiary.

**P06** Documents signed in the name of the beneficiary or of a disclosed successor by a person who is neither the beneficiary nor the successor of the beneficiary are forged documents for the purposes of Section 5109.

**P07** (e) An issuer whose rights of reimbursement are not covered by subdivision (d) or substantially similar law and any confirmer or nominated person may decline to recognize a presentation under subdivision (b).

**P08** (f) A beneficiary whose name is changed after the issuance of a letter of credit has the same rights and obligations as a successor of a
beneficiary under this section.
-/

/-!
## Choices made where the text is open

- P03 says the issuer must recognize a "disclosed successor". Does the duty depend on the presenter really being a successor? I assumed yes, since P04 says the issuer need not investigate, but the duty arises only for an actual successor.
- Must a name-changed beneficiary (P08) also make a "disclosed" presentation to get recognition? I assumed yes.
- P03's exception refers to subdivision (e), which I read as the issuer-reimbursement carve-out: the issuer must recognize only when its reimbursement rights ARE covered by (d) or similar law. Is that right?
- "Substantially similar law" in P07 is folded into one fact, reimbursementCoveredBySubdivisionD. A court would decide whether other law is similar enough.
- P01: I did not model the permission to act undisclosed; no output function covers it.
- Whether the issuer must recognize a disclosed presenter who meets the recognition requirements but is not in fact a successor (P03 says "disclosed successor"; P04 says the issuer need not determine successor status).
- What mayDeclineDisclosedPresentation should return for a presentation made in the beneficiary's name (not under subdivision (b)); P07 only speaks to (b) presentations.
-/

/-!
## Points a checker marked as unclear or missing

- P03/P04 - mustRecognizeSuccessor requires the presenter to actually be a successor (or a name-changed beneficiary, P08). P04 says the issuer need not determine successor status, but P03's duty is phrased in terms of a 'disclosed successor', so limiting the duty to real successors is a fair reading.
- P03/P07 - an issuer whose reimbursement rights are not covered is treated as never obliged to recognize. P07 only says such an issuer 'may decline', so treating the duty as absent is a fair reading of 'Except as otherwise provided in subdivision (e)'.
-/

namespace CaliforniaLaw.COM.S5113

/-- The role of the party who received the presentation (P03, P07). -/
inductive Role where
  /-- The issuer of the letter of credit. -/
  | issuer
  /-- A confirmer. -/
  | confirmer
  /-- A nominated person. -/
  | nominatedPerson
  deriving DecidableEq, Repr

/-- Facts about one presentation under a letter of credit by someone claiming to be a beneficiary's successor. -/
structure Case where
  /-- Role of the party deciding whether to recognize the presentation (P03, P07). -/
  role : Role := Role.issuer
  /-- The presenter discloses its status as successor and acts in its own name as disclosed successor (P02, subdivision (b)). False means it acts in the beneficiary's name without disclosing (P01). -/
  presenterDisclosesSuccessor : Bool := false
  /-- The presenter really is a successor of the beneficiary (P01-P05). -/
  presenterIsActualSuccessor : Bool := false
  /-- The presenter is the beneficiary itself whose name was changed after issuance of the letter of credit; it has the rights of a successor (P08). -/
  presenterIsNameChangedBeneficiary : Bool := false
  /-- The presenter has met the requirements for recognition of a transfer of drawing rights by operation of law under the standard practice (Section 5108(e)), or, if there is no such practice, other reasonable procedures sufficient to protect the issuer (P03). -/
  meetsRecognitionRequirements : Bool := false
  /-- The issuer's rights of reimbursement are covered by subdivision (d) (P05) or substantially similar law (P07). -/
  reimbursementCoveredBySubdivisionD : Bool := false
  /-- The documents were signed in the name of the beneficiary or of a disclosed successor (P06). -/
  signedInNameOfBeneficiaryOrDisclosedSuccessor : Bool := false
  /-- The person who signed is the beneficiary or the successor of the beneficiary (P06). -/
  signerIsBeneficiaryOrSuccessor : Bool := false
  deriving DecidableEq, Repr

/-- True if the issuer is required to recognize the presenter as beneficiary in full substitution for its predecessor (P03), taking into account the exception in P07. Only the issuer is bound; false for a confirmer or nominated person. Does not cover honor consequences or Section 5108(i). -/
-- P03: "Except as otherwise provided in subdivision (e), an issuer shall recognize a disclosed
-- successor of a beneficiary as beneficiary in full substitution for its predecessor upon
-- compliance with the requirements for recognition ..."
-- P07: "An issuer whose rights of reimbursement are not covered by subdivision (d) or substantially
-- similar law ... may decline to recognize a presentation under subdivision (b)."
-- P08: a name-changed beneficiary "has the same rights and obligations as a successor"; treated as
-- a successor here, and still required to make a disclosed presentation.
def mustRecognizeSuccessor (c : Case) : Bool :=
  c.role == Role.issuer
    && c.presenterDisclosesSuccessor
    && (c.presenterIsActualSuccessor || c.presenterIsNameChangedBeneficiary)
    && c.meetsRecognitionRequirements
    && c.reimbursementCoveredBySubdivisionD

/-- True if the party may decline to recognize a presentation made by a disclosed successor under subdivision (b) (P07): an issuer whose reimbursement rights are not covered, or any confirmer or nominated person. Does not cover presentations in the beneficiary's name. -/
-- P07: "An issuer whose rights of reimbursement are not covered by subdivision (d) or substantially
-- similar law and any confirmer or nominated person may decline to recognize a presentation under
-- subdivision (b)."
def mayDeclineDisclosedPresentation (c : Case) : Bool :=
  c.presenterDisclosesSuccessor
    && (c.role != Role.issuer || !c.reimbursementCoveredBySubdivisionD)

/-- True if the documents are treated as forged documents for purposes of Section 5109 (P06). Does not cover any other consequence. -/
-- P06: "Documents signed in the name of the beneficiary or of a disclosed successor by a person who
-- is neither the beneficiary nor the successor of the beneficiary are forged documents ..."
def documentsAreForged (c : Case) : Bool :=
  c.signedInNameOfBeneficiaryOrDisclosedSuccessor && !c.signerIsBeneficiaryOrSuccessor

#guard mustRecognizeSuccessor { presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := true } = true
#guard mustRecognizeSuccessor { presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := false } = false
#guard mustRecognizeSuccessor { presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, meetsRecognitionRequirements := false, reimbursementCoveredBySubdivisionD := true } = false
#guard mustRecognizeSuccessor { presenterDisclosesSuccessor := true, presenterIsActualSuccessor := false, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := true } = false
#guard mustRecognizeSuccessor { presenterDisclosesSuccessor := true, presenterIsNameChangedBeneficiary := true, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := true } = true
#guard mustRecognizeSuccessor { role := Role.confirmer, presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := true } = false
#guard mayDeclineDisclosedPresentation { presenterDisclosesSuccessor := true } = true
#guard mayDeclineDisclosedPresentation { presenterDisclosesSuccessor := true, reimbursementCoveredBySubdivisionD := true } = false
#guard mayDeclineDisclosedPresentation { role := Role.nominatedPerson, presenterDisclosesSuccessor := true, reimbursementCoveredBySubdivisionD := true } = true
#guard mayDeclineDisclosedPresentation { presenterDisclosesSuccessor := false } = false
#guard documentsAreForged { signedInNameOfBeneficiaryOrDisclosedSuccessor := true, signerIsBeneficiaryOrSuccessor := false } = true
#guard documentsAreForged { signedInNameOfBeneficiaryOrDisclosedSuccessor := true, signerIsBeneficiaryOrSuccessor := true } = false
#guard documentsAreForged { signedInNameOfBeneficiaryOrDisclosedSuccessor := false, signerIsBeneficiaryOrSuccessor := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- issuer, disclosed actual successor, requirements met, reimbursement covered (P02 P03): P03: issuer shall recognize a disclosed successor upon compliance with recognition requirements; P07 exception does not apply since reimbursement is covered
#guard (mustRecognizeSuccessor {role := Role.issuer, presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := true} == true)

-- issuer, reimbursement not covered (P03 P07): P03 is subject to (e); P07 lets such an issuer decline, so it is not required to recognize
#guard (mustRecognizeSuccessor {role := Role.issuer, presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := false} == false)

-- issuer, recognition requirements not met (P03): P03 duty arises only upon compliance with the recognition requirements
#guard (mustRecognizeSuccessor {role := Role.issuer, presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, meetsRecognitionRequirements := false, reimbursementCoveredBySubdivisionD := true} == false)

-- confirmer is not bound (P03 P07): P03 binds only the issuer; P07 lets any confirmer decline
#guard (mustRecognizeSuccessor {role := Role.confirmer, presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := true} == false)

-- nominated person is not bound (P03 P07): P03 binds only the issuer; P07 lets any nominated person decline
#guard (mustRecognizeSuccessor {role := Role.nominatedPerson, presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := true} == false)

-- undisclosed successor acting in beneficiary's name (P01 P03): P03's recognition in full substitution is for a disclosed successor only
#guard (mustRecognizeSuccessor {role := Role.issuer, presenterDisclosesSuccessor := false, presenterIsActualSuccessor := true, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := true} == false)

-- name-changed beneficiary, disclosed, requirements met (P03 P08): P08 gives a name-changed beneficiary the same rights as a successor, so P03 applies
#guard (mustRecognizeSuccessor {role := Role.issuer, presenterDisclosesSuccessor := true, presenterIsNameChangedBeneficiary := true, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := true} == true)

-- issuer covered may not decline (P07): P07 only lets an issuer decline if its reimbursement rights are not covered
#guard (mayDeclineDisclosedPresentation {role := Role.issuer, presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, reimbursementCoveredBySubdivisionD := true} == false)

-- issuer not covered may decline (P07): P07: issuer whose reimbursement rights are not covered may decline a (b) presentation
#guard (mayDeclineDisclosedPresentation {role := Role.issuer, presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, reimbursementCoveredBySubdivisionD := false} == true)

-- confirmer may decline even if covered (P07): P07: any confirmer may decline
#guard (mayDeclineDisclosedPresentation {role := Role.confirmer, presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := true} == true)

-- nominated person may decline (P07): P07: any nominated person may decline
#guard (mayDeclineDisclosedPresentation {role := Role.nominatedPerson, presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, reimbursementCoveredBySubdivisionD := true} == true)

-- nominated person, not covered (P07): P07: any nominated person may decline regardless of coverage
#guard (mayDeclineDisclosedPresentation {role := Role.nominatedPerson, presenterDisclosesSuccessor := true, presenterIsActualSuccessor := true, reimbursementCoveredBySubdivisionD := false} == true)

-- signed in beneficiary's name by a stranger (P06): P06: signed in the name of beneficiary by someone who is neither beneficiary nor successor are forged
#guard (documentsAreForged {signedInNameOfBeneficiaryOrDisclosedSuccessor := true, signerIsBeneficiaryOrSuccessor := false} == true)

-- signed in beneficiary's name by the successor (P06): P06 only covers signers who are neither beneficiary nor successor
#guard (documentsAreForged {signedInNameOfBeneficiaryOrDisclosedSuccessor := true, signerIsBeneficiaryOrSuccessor := true} == false)

-- not signed in beneficiary's or successor's name (P06): P06 only covers documents signed in the name of the beneficiary or a disclosed successor
#guard (documentsAreForged {signedInNameOfBeneficiaryOrDisclosedSuccessor := false, signerIsBeneficiaryOrSuccessor := false} == false)

-- forged even where issuer must otherwise recognize (P06): P06 depends only on name signed and identity of signer
#guard (documentsAreForged {role := Role.issuer, presenterDisclosesSuccessor := true, meetsRecognitionRequirements := true, reimbursementCoveredBySubdivisionD := true, signedInNameOfBeneficiaryOrDisclosedSuccessor := true, signerIsBeneficiaryOrSuccessor := false} == true)

end CaliforniaLaw.COM.S5113
