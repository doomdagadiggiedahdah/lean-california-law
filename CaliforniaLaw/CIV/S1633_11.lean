/-!
# Civil Code § 1633.11

Status: **passed**

## The law

Stats. 1999, Ch. 428, Sec. 1 (SB 820, 1999-00 session). In force from 2000-01-01.

**P01** (a) If a law requires that a signature be notarized, the requirement is satisfied with respect to an electronic signature if an electronic record includes, in addition to the electronic signature to be notarized, the electronic signature of a notary public together with all other information required to be included in a notarization by other applicable law.

**P02** (b) In a transaction, if a law requires that a statement be signed under penalty of perjury, the requirement is
satisfied with respect to an electronic signature, if an electronic record includes, in addition to the electronic signature, all of the information as to which the declaration pertains together with a declaration under penalty of perjury by the person who submits the electronic signature that the information is true and correct.
-/

/-!
## Choices made where the text is open

- The section says a requirement "is satisfied ... if" the record has the listed items. I treat the list as both necessary and sufficient under this section (other ways of satisfying a requirement are not considered). Confirm.
- When no notarization or perjury requirement exists, the functions return false; the text does not say what the answer should be then.
- "All other information required ... by other applicable law" is a fact supplied from outside law; not checked here.
- Whether the notary's electronic signature must be attached or logically associated with the record is not spelled out.
- What the functions return when no law requires notarization (or a perjury signature): the header says the result is not meaningful then, and the section is silent.
- What the functions return when the signature is not electronic: the section only says how the requirement is met "with respect to an electronic signature" and does not say a non-electronic signature fails.
-/

/-!
## Points a checker marked as unclear or missing

- when no requirement exists, the code returns false ('not satisfied') rather than 'not applicable'. The docstring says the result only means something when the requirement exists.
- 'in a transaction' (P02) has no field of its own; it is folded into perjurySignatureRequired.
-/

namespace CaliforniaLaw.CIV.S1633_11

/-- Facts about an electronic record and a legal requirement for notarization or a perjury declaration. -/
structure Case where
  /-- True if some law requires the signature be notarized (P01). -/
  notarizationRequired : Bool := false
  /-- True if the signature to be notarized is an electronic signature (P01). -/
  signatureIsElectronic : Bool := false
  /-- True if the electronic record includes the electronic signature of a notary public (P01). -/
  recordHasNotaryESignature : Bool := false
  /-- True if the record includes all other information that other applicable law requires in a notarization (P01). -/
  recordHasOtherRequiredNotarialInfo : Bool := false
  /-- True if this is in a transaction and a law requires a statement be signed under penalty of perjury (P02). -/
  perjurySignatureRequired : Bool := false
  /-- True if the signature in question is an electronic signature (P02). -/
  perjurySignatureIsElectronic : Bool := false
  /-- True if the record includes all the information to which the declaration pertains (P02). -/
  recordHasAllDeclaredInfo : Bool := false
  /-- True if the record includes a declaration under penalty of perjury that the information is true and correct (P02). -/
  recordHasPerjuryDeclaration : Bool := false
  /-- True if that declaration is made by the person who submits the electronic signature (P02). -/
  declarationBySubmitter : Bool := false
  deriving DecidableEq, Repr

/- P01: "If a law requires that a signature be notarized, the requirement is satisfied with respect to an electronic signature if an electronic record includes,
   in addition to the electronic signature to be notarized, the electronic signature of a notary public together with all other information required to be included in a notarization by other applicable law."
   The section only says "if"; I read it as the sufficient condition and, absent it, the section does not satisfy the requirement (false). -/
/-- Whether the legal requirement that a signature be notarized is satisfied by the electronic record (P01).
    False if no such requirement applies is not distinguished; only meaningful when notarization is required. -/
def notarizationSatisfied (c : Case) : Bool :=
  c.notarizationRequired && c.signatureIsElectronic && c.recordHasNotaryESignature && c.recordHasOtherRequiredNotarialInfo

/- P02: "In a transaction, if a law requires that a statement be signed under penalty of perjury, the requirement is satisfied with respect to an electronic signature,
   if an electronic record includes, in addition to the electronic signature, all of the information as to which the declaration pertains together with a declaration
   under penalty of perjury by the person who submits the electronic signature that the information is true and correct." -/
/-- Whether the legal requirement that a statement be signed under penalty of perjury is satisfied by the electronic signature and record (P02).
    Only meaningful when such a requirement exists. -/
def perjuryRequirementSatisfied (c : Case) : Bool :=
  c.perjurySignatureRequired && c.perjurySignatureIsElectronic && c.recordHasAllDeclaredInfo
    && c.recordHasPerjuryDeclaration && c.declarationBySubmitter

def n : Case := { notarizationRequired := true, signatureIsElectronic := true, recordHasNotaryESignature := true, recordHasOtherRequiredNotarialInfo := true }
def p : Case := { perjurySignatureRequired := true, perjurySignatureIsElectronic := true, recordHasAllDeclaredInfo := true, recordHasPerjuryDeclaration := true, declarationBySubmitter := true }

#guard notarizationSatisfied n = true
#guard notarizationSatisfied { n with notarizationRequired := false } = false
#guard notarizationSatisfied { n with signatureIsElectronic := false } = false
#guard notarizationSatisfied { n with recordHasNotaryESignature := false } = false
#guard notarizationSatisfied { n with recordHasOtherRequiredNotarialInfo := false } = false
#guard perjuryRequirementSatisfied p = true
#guard perjuryRequirementSatisfied { p with perjurySignatureRequired := false } = false
#guard perjuryRequirementSatisfied { p with perjurySignatureIsElectronic := false } = false
#guard perjuryRequirementSatisfied { p with recordHasAllDeclaredInfo := false } = false
#guard perjuryRequirementSatisfied { p with recordHasPerjuryDeclaration := false } = false
#guard perjuryRequirementSatisfied { p with declarationBySubmitter := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- notary: all elements present (P01): record has notary e-signature plus all other required info
#guard (notarizationSatisfied {notarizationRequired := true, signatureIsElectronic := true, recordHasNotaryESignature := true, recordHasOtherRequiredNotarialInfo := true} == true)

-- notary: missing notary e-signature (P01): notary's electronic signature is required
#guard (notarizationSatisfied {notarizationRequired := true, signatureIsElectronic := true, recordHasNotaryESignature := false, recordHasOtherRequiredNotarialInfo := true} == false)

-- notary: missing other info (P01): all other information required by other law must be included
#guard (notarizationSatisfied {notarizationRequired := true, signatureIsElectronic := true, recordHasNotaryESignature := true, recordHasOtherRequiredNotarialInfo := false} == false)

-- notary: missing both (P01): neither element present
#guard (notarizationSatisfied {notarizationRequired := true, signatureIsElectronic := true} == false)

-- notary: perjury facts don't help notarization (P01 P02): a perjury declaration is not a notary signature
#guard (notarizationSatisfied {notarizationRequired := true, signatureIsElectronic := true, perjurySignatureRequired := true, perjurySignatureIsElectronic := true, recordHasAllDeclaredInfo := true, recordHasPerjuryDeclaration := true, declarationBySubmitter := true} == false)

-- notary: satisfied regardless of perjury facts (P01): P01 conditions met; P02 facts irrelevant
#guard (notarizationSatisfied {notarizationRequired := true, signatureIsElectronic := true, recordHasNotaryESignature := true, recordHasOtherRequiredNotarialInfo := true, perjurySignatureRequired := true} == true)

-- perjury: all elements present (P02): info plus declaration by submitter
#guard (perjuryRequirementSatisfied {perjurySignatureRequired := true, perjurySignatureIsElectronic := true, recordHasAllDeclaredInfo := true, recordHasPerjuryDeclaration := true, declarationBySubmitter := true} == true)

-- perjury: missing declared info (P02): record must include all info the declaration pertains to
#guard (perjuryRequirementSatisfied {perjurySignatureRequired := true, perjurySignatureIsElectronic := true, recordHasAllDeclaredInfo := false, recordHasPerjuryDeclaration := true, declarationBySubmitter := true} == false)

-- perjury: missing declaration (P02): declaration under penalty of perjury required
#guard (perjuryRequirementSatisfied {perjurySignatureRequired := true, perjurySignatureIsElectronic := true, recordHasAllDeclaredInfo := true, recordHasPerjuryDeclaration := false, declarationBySubmitter := true} == false)

-- perjury: declaration by someone else (P02): declaration must be by the person who submits the e-signature
#guard (perjuryRequirementSatisfied {perjurySignatureRequired := true, perjurySignatureIsElectronic := true, recordHasAllDeclaredInfo := true, recordHasPerjuryDeclaration := true, declarationBySubmitter := false} == false)

-- perjury: only info present (P02): no declaration
#guard (perjuryRequirementSatisfied {perjurySignatureRequired := true, perjurySignatureIsElectronic := true, recordHasAllDeclaredInfo := true} == false)

-- perjury: notary facts don't help (P01 P02): notarization elements are not a perjury declaration
#guard (perjuryRequirementSatisfied {perjurySignatureRequired := true, perjurySignatureIsElectronic := true, recordHasNotaryESignature := true, recordHasOtherRequiredNotarialInfo := true} == false)

-- perjury: satisfied alongside notary facts (P01 P02): P02 elements all met
#guard (perjuryRequirementSatisfied {notarizationRequired := true, signatureIsElectronic := true, recordHasNotaryESignature := true, perjurySignatureRequired := true, perjurySignatureIsElectronic := true, recordHasAllDeclaredInfo := true, recordHasPerjuryDeclaration := true, declarationBySubmitter := true} == true)

end CaliforniaLaw.CIV.S1633_11
