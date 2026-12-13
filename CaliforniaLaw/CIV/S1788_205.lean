/-!
# Civil Code § 1788.205

Status: **passed**

## The law

Stats. 2021, Ch. 559, Sec. 1 (AB 424, 2021-22 session). In force from 2022-07-01.

**P01** In an action brought by a private education lender or private education loan collector to collect a private education loan:

**P02** (a) The complaint shall allege all of the following:

**P03** (1) The information required by paragraphs (1) to (11), inclusive, of subdivision (a) of Section 1788.202.

**P04** (2) That the applicable statute of limitations has not expired.

**P05** (3) That the plaintiff has complied with Section 1788.202.

**P06** (b) Copies of the documents required
by paragraphs (12) to (14), inclusive, of subdivision (a) of Section 1788.202 shall be attached to the complaint.

**P07** (c) The requirements of this title shall not be deemed to require the disclosure in public records of personal, financial, or medical information, the confidentiality of which is protected by any state or federal law.

**P08** (d) This section does not apply to a plaintiff that attaches to the complaint a declaration or affidavit pursuant to Section 2015.5 of the Code of Civil Procedure that is signed by a natural person and states all of the following:

**P09** (1) That the plaintiff is
an exempt entity.

**P10** (2) The category in subdivision (a) of Section 1420 of the Financial Code under which the plaintiff falls.

**P11** (3) The name and title of the signer.

**P12** (4) That the signer has been authorized by the entity to make the affidavit or declaration.
-/

/-!
## Choices made where the text is open

- P08: I read "This section does not apply" as lifting all of (a) and (b), and only when the declaration is attached, signed by a natural person and states all four items.
- P07: whether the complaint can omit confidential information in the P03 or P06 documents is not modelled.
- Whether a declaration is truly "pursuant to Section 2015.5" and whether the plaintiff really is an exempt entity is taken from the header's yes/no facts.
-/

namespace CaliforniaLaw.CIV.S1788_205

/-- Facts about one court action and its complaint (CIV 1788.205). -/
structure Case where
  /-- P01: the action is brought by a private education lender or a private education loan collector (the plaintiff). -/
  plaintiffIsPrivateEducationLenderOrCollector : Bool := false
  /-- P01: the action is brought to collect a private education loan. -/
  actionIsToCollectPrivateEducationLoan : Bool := false
  /-- P03: the complaint alleges the information required by paragraphs (1) to (11) of subdivision (a) of Section 1788.202. -/
  allegesInfoParas1To11Of1788202 : Bool := false
  /-- P04: the complaint alleges that the applicable statute of limitations has not expired. -/
  allegesLimitationsNotExpired : Bool := false
  /-- P05: the complaint alleges that the plaintiff has complied with Section 1788.202. -/
  allegesComplianceWith1788202 : Bool := false
  /-- P06: copies of the documents required by paragraphs (12) to (14) of subdivision (a) of Section 1788.202 are attached to the complaint. -/
  attachedDocsParas12To14Of1788202 : Bool := false
  /-- P08: the plaintiff attached to the complaint a declaration or affidavit under CCP Section 2015.5. -/
  exemptDeclarationAttached : Bool := false
  /-- P08: that declaration or affidavit is signed by a natural person. -/
  exemptDeclarationSignedByNaturalPerson : Bool := false
  /-- P09: the declaration states that the plaintiff is an exempt entity. -/
  exemptDeclarationStatesExemptEntity : Bool := false
  /-- P10: the declaration states the category in subdivision (a) of Financial Code Section 1420 under which the plaintiff falls. -/
  exemptDeclarationStatesCategory : Bool := false
  /-- P11: the declaration states the name and title of the signer. -/
  exemptDeclarationStatesNameAndTitle : Bool := false
  /-- P12: the declaration states that the signer has been authorized by the entity to make it. -/
  exemptDeclarationStatesSignerAuthorized : Bool := false
  deriving DecidableEq, Repr

/-- 1 if this section's complaint requirements (P02-P06) apply to the action, i.e. it is a lender/collector action to collect a private education loan and the plaintiff has NOT attached a complete exemption declaration (P08-P12: attached, signed by a natural person, and stating all four items); 0 otherwise. Does not say whether the complaint complies. -/
/- "In an action brought by a private education lender or private education loan collector to collect a private education loan: ... (d) This section does not apply to a plaintiff that attaches to the complaint a declaration or affidavit pursuant to Section 2015.5 ... that is signed by a natural person and states all of the following: (1) That the plaintiff is an exempt entity. (2) The category ... (3) The name and title of the signer. (4) That the signer has been authorized ..." -/
def requirementsApply (c : Case) : Nat :=
  let exempt :=
    c.exemptDeclarationAttached && c.exemptDeclarationSignedByNaturalPerson
      && c.exemptDeclarationStatesExemptEntity && c.exemptDeclarationStatesCategory
      && c.exemptDeclarationStatesNameAndTitle && c.exemptDeclarationStatesSignerAuthorized
  if c.plaintiffIsPrivateEducationLenderOrCollector
      && c.actionIsToCollectPrivateEducationLoan && !exempt then 1 else 0

/-- 1 if the complaint is acceptable under this section: either the requirements do not apply (see requirementsApply), or the complaint makes all three allegations (P03-P05) and attaches the documents (P06); 0 if the requirements apply and at least one is missing. Does not cover the content of Section 1788.202 itself or confidentiality of records (P07). -/
/- "(a) The complaint shall allege all of the following: (1) The information required by paragraphs (1) to (11) ... (2) That the applicable statute of limitations has not expired. (3) That the plaintiff has complied with Section 1788.202. (b) Copies of the documents required by paragraphs (12) to (14) ... shall be attached to the complaint." -/
def complaintComplies (c : Case) : Nat :=
  if requirementsApply c == 0 then 1
  else if c.allegesInfoParas1To11Of1788202 && c.allegesLimitationsNotExpired
      && c.allegesComplianceWith1788202 && c.attachedDocsParas12To14Of1788202 then 1
  else 0

#guard requirementsApply {} == 0
#guard requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true } == 1
#guard requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := true } == 0
#guard requirementsApply { actionIsToCollectPrivateEducationLoan := true } == 0
#guard requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true } == 0
#guard requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true } == 1
#guard requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true } == 1
#guard complaintComplies {} == 1
#guard complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true } == 0
#guard complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, allegesInfoParas1To11Of1788202 := true, allegesLimitationsNotExpired := true, allegesComplianceWith1788202 := true, attachedDocsParas12To14Of1788202 := true } == 1
#guard complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, allegesInfoParas1To11Of1788202 := true, allegesLimitationsNotExpired := true, allegesComplianceWith1788202 := true } == 0
#guard complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, allegesInfoParas1To11Of1788202 := true, allegesComplianceWith1788202 := true, attachedDocsParas12To14Of1788202 := true } == 0
#guard complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, allegesLimitationsNotExpired := true, allegesComplianceWith1788202 := true, attachedDocsParas12To14Of1788202 := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- lender action, no declaration (P01 P08): covered action, no exemption
#guard (requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true } == 1)

-- lender, not collecting private education loan (P01): not an action to collect such a loan
#guard (requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := false } == 0)

-- other plaintiff collecting the loan (P01): plaintiff not a lender or collector
#guard (requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := false, actionIsToCollectPrivateEducationLoan := true } == 0)

-- complete exemption declaration (P08 P09 P10 P11 P12): section does not apply
#guard (requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true } == 0)

-- declaration not signed by natural person (P08): must be signed by natural person
#guard (requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := false, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true } == 1)

-- declaration lacks category (P10): must state all four
#guard (requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := false, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true } == 1)

-- declaration lacks signer authority (P12): must state all four
#guard (requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := false } == 1)

-- declaration complete but not attached (P08): must be attached to the complaint
#guard (requirementsApply { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, exemptDeclarationAttached := false, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true } == 1)

-- complies: all allegations and docs (P02 P03 P04 P05 P06): all requirements met
#guard (complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, allegesInfoParas1To11Of1788202 := true, allegesLimitationsNotExpired := true, allegesComplianceWith1788202 := true, attachedDocsParas12To14Of1788202 := true } == 1)

-- missing documents (P06): documents must be attached
#guard (complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, allegesInfoParas1To11Of1788202 := true, allegesLimitationsNotExpired := true, allegesComplianceWith1788202 := true, attachedDocsParas12To14Of1788202 := false } == 0)

-- missing limitations allegation (P04): (a)(2) required
#guard (complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, allegesInfoParas1To11Of1788202 := true, allegesLimitationsNotExpired := false, allegesComplianceWith1788202 := true, attachedDocsParas12To14Of1788202 := true } == 0)

-- missing compliance allegation (P05): (a)(3) required
#guard (complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, allegesInfoParas1To11Of1788202 := true, allegesLimitationsNotExpired := true, allegesComplianceWith1788202 := false, attachedDocsParas12To14Of1788202 := true } == 0)

-- missing info allegation (P03): (a)(1) required
#guard (complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, allegesInfoParas1To11Of1788202 := false, allegesLimitationsNotExpired := true, allegesComplianceWith1788202 := true, attachedDocsParas12To14Of1788202 := true } == 0)

-- not covered plaintiff, empty complaint (P01): requirements do not apply
#guard (complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := false, actionIsToCollectPrivateEducationLoan := true } == 1)

-- exempt declaration, empty complaint (P08-P12): section does not apply
#guard (complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := true, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true } == 1)

-- incomplete declaration, empty complaint (P08 P09): exemption fails, requirements apply and unmet
#guard (complaintComplies { plaintiffIsPrivateEducationLenderOrCollector := true, actionIsToCollectPrivateEducationLoan := true, exemptDeclarationAttached := true, exemptDeclarationSignedByNaturalPerson := true, exemptDeclarationStatesExemptEntity := false, exemptDeclarationStatesCategory := true, exemptDeclarationStatesNameAndTitle := true, exemptDeclarationStatesSignerAuthorized := true } == 0)

end CaliforniaLaw.CIV.S1788_205
