/-!
# Civil Code § 1788.206

Status: **passed**

## The law

Stats. 2021, Ch. 559, Sec. 1 (AB 424, 2021-22 session). In force from 2022-07-01.

**P01** (a) In an action initiated by a private education lender or private education loan collector, no default or other judgment may be entered against a defendant unless documents are submitted by the plaintiff to the court to establish the facts required to be alleged by paragraphs (1) and (2) of subdivision (a) of Section 1788.205.

**P02** The documents shall be properly authenticated and each shall
be in a form that would be admissible as a business record under Section 1271 of the Evidence Code.

**P03** (b) In an action initiated by a private education lender or private education loan collector, no default or other judgment may be entered against a defendant unless copies of the documents described in subdivision (b) of Section 1788.205 have been submitted by the plaintiff to the court.

**P04** These documents shall be properly authenticated and each shall be in a form that would be admissible
as a business record under Section 1271 of the Evidence Code.

**P05** (c) In any action on a private education loan, if a plaintiff seeks a default judgment and has not complied with the requirements of this title, the court shall not enter a default judgment for the plaintiff and may, in its discretion, dismiss the action.

**P06** (d) Except as provided in this title, this section is not intended to modify or otherwise amend the procedures established in Section 585 of the Code of Civil Procedure.

**P07** (e) This section does not apply to a plaintiff that attaches to the complaint a declaration or affidavit pursuant to Section 2015.5 of the Code of Civil Procedure that is signed by a natural
person and states all of the following:

**P08** (1) That the plaintiff is an exempt entity.

**P09** (2) The category in subdivision (a) of Section 1420 of the Financial Code under which the plaintiff falls.

**P10** (3) The name and title of the signer.

**P11** (4) That the signer has been authorized by the entity to make the affidavit or declaration.
-/

/-!
## Choices made where the text is open

- Whether the submitted documents actually "establish the facts" in Section 1788.205(a)(1) and (2) is for the court. The rule only checks that they were submitted, authenticated and in business-record form.
- Does the exemption in (e) need the declaration to state the correct Financial Code 1420(a) category, or only to state one? I only check that a category is stated.
- Does the exemption in (e) lift only this section's document rules, or also the bar in P05 (which refers to the whole title)? I treated the whole section, P05 included, as not applying, as the header says.
- Whether the plaintiff "complied with the requirements of this title" is a single yes/no fact here. Those requirements are in other sections.
- P06 (no change to CCP 585 procedure) is not modelled.
- A lender's non-default ("other") judgment where both document sets were submitted but some are not properly authenticated or not in business-record form: P02/P04 say the documents "shall" be authenticated, but the express bar in P01/P03 is tied to submission, so whether the defect alone bars the judgment is not stated outright.
-/

/-!
## Points a checker marked as unclear or missing

- P07 — the exemption needs a complete declaration attached to the complaint. The code requires all six elements, which matches 'states all of the following'.
- P05 — 'has not complied with the requirements of this title' is one input, plaintiffComplied, that isn't tied to the P01-P04 document facts. A user can enter missing documents together with plaintiffComplied=true. Then courtMayDismiss returns 0, but judgmentBarred still returns 1 through the P01-P04 path.
- P06 (§585 procedures left unchanged) is not modeled. It has no effect on the outputs.
-/

namespace CaliforniaLaw.CIV.S1788_206

/-- Kind of judgment sought. -/
inductive JudgmentKind where
  /-- P05: a default judgment. -/
  | defaultJudgment
  /-- P01: any other judgment. -/
  | otherJudgment
  deriving DecidableEq, Repr

/-- Facts about one action and a judgment sought in it (CIV 1788.206). -/
structure Case where
  /-- P01: the judgment sought. -/
  judgment : JudgmentKind := JudgmentKind.defaultJudgment
  /-- P01, P03: the action was initiated by a private education lender or private education loan collector. -/
  initiatedByLenderOrCollector : Bool := false
  /-- P05: the action is on a private education loan. -/
  actionOnPrivateEducationLoan : Bool := false
  /-- P01: the plaintiff submitted documents to the court establishing the facts required by paragraphs (1) and (2) of Section 1788.205(a) (the 1788.202 information and that the statute of limitations has not expired). -/
  docsForAllegations1And2Submitted : Bool := false
  /-- P02: those documents are properly authenticated. -/
  docsForAllegations1And2Authenticated : Bool := false
  /-- P02: each of those documents is in a form admissible as a business record under Evidence Code 1271. -/
  docsForAllegations1And2BusinessRecordForm : Bool := false
  /-- P03: the plaintiff submitted copies of the documents described in Section 1788.205(b). -/
  docsUnder1788_205bSubmitted : Bool := false
  /-- P04: those documents are properly authenticated. -/
  docsUnder1788_205bAuthenticated : Bool := false
  /-- P04: each of those documents is in a form admissible as a business record under Evidence Code 1271. -/
  docsUnder1788_205bBusinessRecordForm : Bool := false
  /-- P05: the plaintiff has complied with the requirements of this title (one yes/no; the requirements are in other sections). -/
  plaintiffComplied : Bool := false
  /-- P07: the plaintiff attached to the complaint a declaration or affidavit under CCP 2015.5. -/
  exemptDeclarationAttached : Bool := false
  /-- P07: it is signed by a natural person. -/
  exemptDeclarationSignedByNaturalPerson : Bool := false
  /-- P08: it states the plaintiff is an exempt entity. -/
  exemptDeclarationStatesExemptEntity : Bool := false
  /-- P09: it states the category in Financial Code 1420(a) under which the plaintiff falls. -/
  exemptDeclarationStatesCategory : Bool := false
  /-- P10: it states the name and title of the signer. -/
  exemptDeclarationStatesNameAndTitle : Bool := false
  /-- P11: it states the signer is authorized by the entity to make it. -/
  exemptDeclarationStatesSignerAuthorized : Bool := false
  deriving DecidableEq, Repr

/-- 1 if this section bars entering the judgment sought, else 0. The section applies only if there is no complete exemption declaration (P07-P11: attached, signed by a natural person, and stating all four items). When it applies: (a) P01-P04 bar any default or other judgment in an action initiated by a lender or collector if either document set is missing, unauthenticated or not in business-record form; (b) P05 bars a default judgment in any action on a private education loan (whoever the plaintiff is) when plaintiffComplied is false. plaintiffComplied is ignored when the exemption applies. 0 does not mean the judgment must be entered. -/
-- P01/P03: "no default or other judgment may be entered against a defendant unless documents are
--   submitted by the plaintiff ..." P02/P04: "properly authenticated and each ... in a form that
--   would be admissible as a business record under Section 1271 of the Evidence Code."
-- P05: "if a plaintiff seeks a default judgment and has not complied with the requirements of
--   this title, the court shall not enter a default judgment for the plaintiff ..."
-- P07: "This section does not apply to a plaintiff that attaches to the complaint a declaration or
--   affidavit ... signed by a natural person and states all of the following: (1) exempt entity
--   (2) the category ... (3) name and title of the signer (4) signer has been authorized ..."
-- Reading chosen: the exemption needs all of the six facts together; otherwise the section applies.
def judgmentBarred (c : Case) : Nat :=
  let exempt : Bool :=
    c.exemptDeclarationAttached && c.exemptDeclarationSignedByNaturalPerson
      && c.exemptDeclarationStatesExemptEntity && c.exemptDeclarationStatesCategory
      && c.exemptDeclarationStatesNameAndTitle && c.exemptDeclarationStatesSignerAuthorized
  let docs1Ok : Bool :=
    c.docsForAllegations1And2Submitted && c.docsForAllegations1And2Authenticated
      && c.docsForAllegations1And2BusinessRecordForm
  let docs2Ok : Bool :=
    c.docsUnder1788_205bSubmitted && c.docsUnder1788_205bAuthenticated
      && c.docsUnder1788_205bBusinessRecordForm
  let barDocs : Bool := c.initiatedByLenderOrCollector && !(docs1Ok && docs2Ok)
  let barDefault : Bool :=
    decide (c.judgment = JudgmentKind.defaultJudgment)
      && c.actionOnPrivateEducationLoan && !c.plaintiffComplied
  if !exempt && (barDocs || barDefault) then 1 else 0

/-- 1 if the court may, in its discretion, dismiss the action (P05): the section applies (no complete exemption declaration, P07-P11), a default judgment is sought in an action on a private education loan, and plaintiffComplied is false; 0 otherwise (including whenever the exemption applies). Does not say the court must dismiss. -/
-- P05: "the court shall not enter a default judgment for the plaintiff and may, in its discretion,
--   dismiss the action."
def courtMayDismiss (c : Case) : Nat :=
  let exempt : Bool :=
    c.exemptDeclarationAttached && c.exemptDeclarationSignedByNaturalPerson
      && c.exemptDeclarationStatesExemptEntity && c.exemptDeclarationStatesCategory
      && c.exemptDeclarationStatesNameAndTitle && c.exemptDeclarationStatesSignerAuthorized
  if !exempt && decide (c.judgment = JudgmentKind.defaultJudgment)
      && c.actionOnPrivateEducationLoan && !c.plaintiffComplied then 1 else 0

#guard judgmentBarred { actionOnPrivateEducationLoan := true, plaintiffComplied := false } == 1
#guard judgmentBarred { actionOnPrivateEducationLoan := true, plaintiffComplied := true } == 0
#guard judgmentBarred { judgment := JudgmentKind.otherJudgment, actionOnPrivateEducationLoan := true, plaintiffComplied := false } == 0
#guard judgmentBarred { initiatedByLenderOrCollector := true, plaintiffComplied := true } == 1
#guard judgmentBarred { initiatedByLenderOrCollector := true, plaintiffComplied := true, docsForAllegations1And2Submitted := true, docsForAllegations1And2Authenticated := true, docsForAllegations1And2BusinessRecordForm := true, docsUnder1788_205bSubmitted := true, docsUnder1788_205bAuthenticated := true, docsUnder1788_205bBusinessRecordForm := true } == 0
#guard judgmentBarred { initiatedByLenderOrCollector := true, judgment := JudgmentKind.otherJudgment, docsForAllegations1And2Submitted := true, docsForAllegations1And2Authenticated := true, docsForAllegations1And2BusinessRecordForm := true, docsUnder1788_205bSubmitted := true, docsUnder1788_205bAuthenticated := false, docsUnder1788_205bBusinessRecordForm := true } == 1
#guard judgmentBarred { initiatedByLenderOrCollector := true, actionOnPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true } == 0
#guard judgmentBarred { initiatedByLenderOrCollector := true, actionOnPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := false } == 1
#guard courtMayDismiss { actionOnPrivateEducationLoan := true, plaintiffComplied := false } == 1
#guard courtMayDismiss { actionOnPrivateEducationLoan := true, plaintiffComplied := true } == 0
#guard courtMayDismiss { actionOnPrivateEducationLoan := false, plaintiffComplied := false } == 0
#guard courtMayDismiss { judgment := JudgmentKind.otherJudgment, actionOnPrivateEducationLoan := true } == 0
#guard courtMayDismiss { actionOnPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lender default, no documents (P01 P03): no judgment unless documents submitted
#guard (judgmentBarred {judgment := JudgmentKind.defaultJudgment, initiatedByLenderOrCollector := true} == 1)

-- lender default, all documents, complied (P01-P05): all requirements met
#guard (judgmentBarred {judgment := JudgmentKind.defaultJudgment, initiatedByLenderOrCollector := true, actionOnPrivateEducationLoan := true, docsForAllegations1And2Submitted := true, docsForAllegations1And2Authenticated := true, docsForAllegations1And2BusinessRecordForm := true, docsUnder1788_205bSubmitted := true, docsUnder1788_205bAuthenticated := true, docsUnder1788_205bBusinessRecordForm := true, plaintiffComplied := true} == 0)

-- lender other judgment, first set missing (P01): default or other judgment barred without (a) documents
#guard (judgmentBarred {judgment := JudgmentKind.otherJudgment, initiatedByLenderOrCollector := true, docsUnder1788_205bSubmitted := true, docsUnder1788_205bAuthenticated := true, docsUnder1788_205bBusinessRecordForm := true} == 1)

-- lender other judgment, second set missing (P03): default or other judgment barred without 1788.205(b) copies
#guard (judgmentBarred {judgment := JudgmentKind.otherJudgment, initiatedByLenderOrCollector := true, docsForAllegations1And2Submitted := true, docsForAllegations1And2Authenticated := true, docsForAllegations1And2BusinessRecordForm := true} == 1)

-- lender other judgment, all documents (P01-P04): documents complete; P05 applies only to default judgments
#guard (judgmentBarred {judgment := JudgmentKind.otherJudgment, initiatedByLenderOrCollector := true, docsForAllegations1And2Submitted := true, docsForAllegations1And2Authenticated := true, docsForAllegations1And2BusinessRecordForm := true, docsUnder1788_205bSubmitted := true, docsUnder1788_205bAuthenticated := true, docsUnder1788_205bBusinessRecordForm := true} == 0)

-- other plaintiff, loan action, default, not complied (P05): court shall not enter default judgment
#guard (judgmentBarred {judgment := JudgmentKind.defaultJudgment, actionOnPrivateEducationLoan := true, plaintiffComplied := false} == 1)

-- other plaintiff, loan action, default, complied (P05): complied; P01/P03 only for lender actions
#guard (judgmentBarred {judgment := JudgmentKind.defaultJudgment, actionOnPrivateEducationLoan := true, plaintiffComplied := true} == 0)

-- not loan action, not lender (P01 P05): no part of the section applies
#guard (judgmentBarred {judgment := JudgmentKind.defaultJudgment, plaintiffComplied := false} == 0)

-- loan action, other judgment, not complied (P05): P05 only bars default judgments; not a lender action
#guard (judgmentBarred {judgment := JudgmentKind.otherJudgment, actionOnPrivateEducationLoan := true, plaintiffComplied := false} == 0)

-- lender no documents, full exemption (P07-P11): section does not apply
#guard (judgmentBarred {judgment := JudgmentKind.defaultJudgment, initiatedByLenderOrCollector := true, actionOnPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true} == 0)

-- exemption lacks category (P07 P09): declaration must state all items
#guard (judgmentBarred {judgment := JudgmentKind.defaultJudgment, initiatedByLenderOrCollector := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := false, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true} == 1)

-- exemption not signed by natural person (P07): must be signed by a natural person
#guard (judgmentBarred {judgment := JudgmentKind.defaultJudgment, initiatedByLenderOrCollector := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := false, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true} == 1)

-- exemption not attached (P07): must be attached to complaint
#guard (judgmentBarred {judgment := JudgmentKind.defaultJudgment, initiatedByLenderOrCollector := true, exemptDeclarationAttached := false, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true} == 1)

-- loan default not complied, full exemption (P05 P07-P11): section does not apply
#guard (judgmentBarred {judgment := JudgmentKind.defaultJudgment, actionOnPrivateEducationLoan := true, plaintiffComplied := false, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true} == 0)

-- dismiss: loan default not complied (P05): may in its discretion dismiss
#guard (courtMayDismiss {judgment := JudgmentKind.defaultJudgment, actionOnPrivateEducationLoan := true, plaintiffComplied := false} == 1)

-- dismiss: complied (P05): condition of non-compliance not met
#guard (courtMayDismiss {judgment := JudgmentKind.defaultJudgment, actionOnPrivateEducationLoan := true, plaintiffComplied := true} == 0)

-- dismiss: other judgment (P05): only when default judgment sought
#guard (courtMayDismiss {judgment := JudgmentKind.otherJudgment, actionOnPrivateEducationLoan := true, plaintiffComplied := false} == 0)

-- dismiss: not a loan action (P05): only in an action on a private education loan
#guard (courtMayDismiss {judgment := JudgmentKind.defaultJudgment, initiatedByLenderOrCollector := true, actionOnPrivateEducationLoan := false, plaintiffComplied := false} == 0)

-- dismiss: full exemption (P05 P07-P11): section does not apply
#guard (courtMayDismiss {judgment := JudgmentKind.defaultJudgment, actionOnPrivateEducationLoan := true, plaintiffComplied := false, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true} == 0)

-- dismiss: exemption lacks signer authorization (P05 P11): incomplete declaration; section applies
#guard (courtMayDismiss {judgment := JudgmentKind.defaultJudgment, actionOnPrivateEducationLoan := true, plaintiffComplied := false, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := false} == 1)

end CaliforniaLaw.CIV.S1788_206
