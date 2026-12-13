/-!
# Commercial Code § 5109

Status: **passed**

## The law

Stats. 1996, Ch. 176, Sec. 7 (SB 1599, 1995-96 session). In force from 1997-01-01.

**P01** (a) If a presentation is made that appears on its face strictly to comply with the terms and conditions of the letter of credit, but a required document is forged or materially fraudulent, or honor of the presentation would facilitate a material fraud by the beneficiary on the issuer or applicant:

**P02** (1) the issuer shall honor the presentation, if honor is demanded by (i) a nominated person who has given value in good faith and without notice of forgery or material fraud, (ii) a confirmer who has honored its confirmation in good faith, (iii) a holder in due course of a draft drawn under the letter of credit which was taken after acceptance by the issuer or nominated person, or (iv) an assignee of the issuer’s or nominated person’s deferred obligation that was taken for value and without notice of forgery or material fraud after the obligation was incurred by the issuer or nominated person; and

**P03** (2) the issuer, acting
in good faith, may honor or dishonor the presentation in any other case.

**P04** (b) If an applicant claims that a required document is forged or materially fraudulent or that honor of the presentation would facilitate a material fraud by the beneficiary on the issuer or applicant, a court of competent jurisdiction may temporarily or permanently enjoin the issuer from honoring a presentation or grant similar relief against the issuer or other persons only if the court finds that:

**P05** (1) the relief is not prohibited under the law applicable to an accepted draft or deferred obligation incurred by the issuer;

**P06** (2) a beneficiary, issuer, or nominated person who may be adversely affected is adequately protected against loss that it may suffer because the relief is granted;

**P07** (3) all of the conditions to entitle a person to the relief under the law of this state have been met; and

**P08** (4) on the basis of the information submitted to the court, the applicant is more likely than not to succeed under its claim of forgery or material fraud and the person demanding honor does not qualify for protection under paragraph (1) of subdivision (a).
-/

/-!
## Choices made where the text is open

- P03 "the issuer, acting in good faith, may honor or dishonor ... in any other case": if the issuer is not acting in good faith, the text gives no permission and says nothing else. I return notCovered in that case; the alternative is mayHonorOrDishonor regardless. Please decide.
- P01 "forged or materially fraudulent, or honor ... would facilitate a material fraud": I read the trigger as facial compliance AND (forgery OR facilitated fraud).
- P02 the protected-person conditions (value, good faith, notice, "after acceptance", etc.) are supplied by the header as one yes/no each; I did not recheck them.
- P04 courtMayEnjoin is only a necessary-conditions test (the court "may ... only if"); whether the court then grants relief is discretionary.
- P07 "the law of this state" is taken as one header yes/no.
- Issuer not acting in good faith in the "any other case" of (a)(2): what its duty is.
- courtMayEnjoin when no forgery/fraud fact flags are set, or the presentation lacks facial compliance, but all court findings are made: (b) turns on the applicant's claim and the court's findings, not on (a)'s facts.
-/

/-!
## Points a checker marked as unclear or missing

- when the issuer is not in good faith and there is no protected demander, the code returns notCovered. P03 grants discretion only to an issuer 'acting in good faith' and says nothing else, so this is a fair reading.
-/

namespace CaliforniaLaw.COM.S5109

/-- Facts about a presentation under a letter of credit and any court request for an injunction. -/
structure Case where
  /-- P01: the presentation appears on its face strictly to comply with the letter of credit's terms and conditions. -/
  facialCompliance : Bool := true
  /-- P01: a required document is forged or materially fraudulent. -/
  documentForgedOrMateriallyFraudulent : Bool := false
  /-- P01: honor would facilitate a material fraud by the beneficiary on the issuer or applicant. -/
  honorFacilitatesMaterialFraud : Bool := false
  /-- P02(i): honor is demanded by a nominated person who gave value in good faith and without notice of forgery or material fraud. -/
  demanderNominatedPersonGaveValue : Bool := false
  /-- P02(ii): honor is demanded by a confirmer who honored its confirmation in good faith. -/
  demanderConfirmerHonoredInGoodFaith : Bool := false
  /-- P02(iii): honor is demanded by a holder in due course of a draft drawn under the letter, taken after acceptance by the issuer or nominated person. -/
  demanderHolderInDueCourse : Bool := false
  /-- P02(iv): honor is demanded by an assignee of the issuer's/nominated person's deferred obligation, taken for value, without notice of forgery or material fraud, after the obligation was incurred. -/
  demanderAssigneeOfDeferredObligation : Bool := false
  /-- P03: the issuer is acting in good faith. -/
  issuerActsInGoodFaith : Bool := true
  /-- P04: the applicant claims forgery, material fraud, or that honor would facilitate material fraud. -/
  applicantClaimsFraud : Bool := false
  /-- P05: the court finds the relief is not prohibited under the law applicable to an accepted draft or deferred obligation incurred by the issuer. -/
  reliefNotProhibitedByDraftLaw : Bool := false
  /-- P06: the court finds any beneficiary, issuer or nominated person who may be adversely affected is adequately protected against loss. -/
  adverselyAffectedAdequatelyProtected : Bool := false
  /-- P07: the court finds all conditions to entitle a person to the relief under California law have been met. -/
  otherStateLawConditionsMet : Bool := false
  /-- P08: on the information submitted, the applicant is more likely than not to succeed on its forgery or material-fraud claim. -/
  applicantMoreLikelyThanNotToSucceed : Bool := false
  deriving DecidableEq, Repr

/-- The issuer's duty regarding a presentation. -/
inductive HonorDuty where
  /-- The issuer shall honor (P02). -/
  | mustHonor
  /-- The issuer, acting in good faith, may honor or dishonor (P03). -/
  | mayHonorOrDishonor
  /-- Section 5109(a) does not apply (no facial compliance, or no forgery/fraud). -/
  | notCovered
  deriving DecidableEq, Repr

/-- Helper: the demander is one of the four protected persons in (a)(1)(i)-(iv). -/
-- "(i) a nominated person ..., (ii) a confirmer ..., (iii) a holder in due course ..., or (iv) an
-- assignee ..." -- any one of the four suffices.
def demanderProtected (c : Case) : Bool :=
  c.demanderNominatedPersonGaveValue
    || c.demanderConfirmerHonoredInGoodFaith
    || c.demanderHolderInDueCourse
    || c.demanderAssigneeOfDeferredObligation

/-- The issuer's duty under subdivision (a) when forgery/material fraud is present. Does NOT cover whether a court enjoins. -/
-- "(a) If a presentation is made that appears on its face strictly to comply ..., but a required document
-- is forged or materially fraudulent, or honor of the presentation would facilitate a material fraud ...:
-- (1) the issuer shall honor the presentation, if honor is demanded by (i) ... (iv) ...; and (2) the
-- issuer, acting in good faith, may honor or dishonor the presentation in any other case."
-- Reading: the trigger is facial compliance AND (forgery OR facilitated fraud). Then protected demander
-- -> must honor; otherwise may honor or dishonor, but only if the issuer acts in good faith. If the
-- issuer is not in good faith in an "other case", (a)(2) gives no permission, so notCovered (the open points above).
def issuerDuty (c : Case) : HonorDuty :=
  if c.facialCompliance && (c.documentForgedOrMateriallyFraudulent || c.honorFacilitatesMaterialFraud) then
    if demanderProtected c then HonorDuty.mustHonor
    else if c.issuerActsInGoodFaith then HonorDuty.mayHonorOrDishonor
    else HonorDuty.notCovered
  else HonorDuty.notCovered

/-- True if a court may enjoin the issuer from honoring or grant similar relief under subdivision (b): all of P05-P08 findings are made, where P08 also requires the demander not be a protected person under P02, and the applicant has made the claim in P04. -/
-- "(b) If an applicant claims that ... a court ... may temporarily or permanently enjoin the issuer ...
-- only if the court finds that: (1) ... (2) ... (3) ... and (4) ... the applicant is more likely than not
-- to succeed under its claim ... and the person demanding honor does not qualify for protection under
-- paragraph (1) of subdivision (a)."
-- Reading: the claim and all four findings are necessary (all required, not sufficient for the court to act).
def courtMayEnjoin (c : Case) : Bool :=
  c.applicantClaimsFraud
    && c.reliefNotProhibitedByDraftLaw
    && c.adverselyAffectedAdequatelyProtected
    && c.otherStateLawConditionsMet
    && c.applicantMoreLikelyThanNotToSucceed
    && !demanderProtected c

#guard issuerDuty {} == HonorDuty.notCovered
#guard issuerDuty { documentForgedOrMateriallyFraudulent := true } == HonorDuty.mayHonorOrDishonor
#guard issuerDuty { honorFacilitatesMaterialFraud := true } == HonorDuty.mayHonorOrDishonor
#guard issuerDuty { documentForgedOrMateriallyFraudulent := true, demanderNominatedPersonGaveValue := true } == HonorDuty.mustHonor
#guard issuerDuty { documentForgedOrMateriallyFraudulent := true, demanderConfirmerHonoredInGoodFaith := true } == HonorDuty.mustHonor
#guard issuerDuty { documentForgedOrMateriallyFraudulent := true, demanderHolderInDueCourse := true } == HonorDuty.mustHonor
#guard issuerDuty { documentForgedOrMateriallyFraudulent := true, demanderAssigneeOfDeferredObligation := true } == HonorDuty.mustHonor
#guard issuerDuty { documentForgedOrMateriallyFraudulent := true, facialCompliance := false } == HonorDuty.notCovered
#guard issuerDuty { documentForgedOrMateriallyFraudulent := true, issuerActsInGoodFaith := false } == HonorDuty.notCovered
#guard issuerDuty { documentForgedOrMateriallyFraudulent := true, demanderNominatedPersonGaveValue := true, issuerActsInGoodFaith := false } == HonorDuty.mustHonor
#guard courtMayEnjoin { applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true } == true
#guard courtMayEnjoin {} == false
#guard courtMayEnjoin { reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true } == false
#guard courtMayEnjoin { applicantClaimsFraud := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true } == false
#guard courtMayEnjoin { applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true } == false
#guard courtMayEnjoin { applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, applicantMoreLikelyThanNotToSucceed := true } == false
#guard courtMayEnjoin { applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true } == false
#guard courtMayEnjoin { applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true, demanderHolderInDueCourse := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no fraud: not covered (P01): no forgery or material fraud
#guard (issuerDuty {} == HonorDuty.notCovered)

-- forged doc, no protected demander (P01 P03): any other case: may honor or dishonor
#guard (issuerDuty {documentForgedOrMateriallyFraudulent := true} == HonorDuty.mayHonorOrDishonor)

-- facilitates fraud, no protected demander (P01 P03): any other case
#guard (issuerDuty {honorFacilitatesMaterialFraud := true} == HonorDuty.mayHonorOrDishonor)

-- forged but no facial compliance (P01): (a) requires facial compliance
#guard (issuerDuty {facialCompliance := false, documentForgedOrMateriallyFraudulent := true} == HonorDuty.notCovered)

-- forged, nominated person gave value (P02): (i)
#guard (issuerDuty {documentForgedOrMateriallyFraudulent := true, demanderNominatedPersonGaveValue := true} == HonorDuty.mustHonor)

-- forged, confirmer (P02): (ii)
#guard (issuerDuty {documentForgedOrMateriallyFraudulent := true, demanderConfirmerHonoredInGoodFaith := true} == HonorDuty.mustHonor)

-- facilitates fraud, holder in due course (P02): (iii)
#guard (issuerDuty {honorFacilitatesMaterialFraud := true, demanderHolderInDueCourse := true} == HonorDuty.mustHonor)

-- forged, assignee of deferred obligation (P02): (iv)
#guard (issuerDuty {documentForgedOrMateriallyFraudulent := true, demanderAssigneeOfDeferredObligation := true} == HonorDuty.mustHonor)

-- no facial compliance, nominated person (P01): (a) does not apply
#guard (issuerDuty {facialCompliance := false, documentForgedOrMateriallyFraudulent := true, demanderNominatedPersonGaveValue := true} == HonorDuty.notCovered)

-- no fraud, nominated person (P01): (a) does not apply
#guard (issuerDuty {demanderNominatedPersonGaveValue := true} == HonorDuty.notCovered)

-- all court findings, claim made (P04 P05 P06 P07 P08): all four findings
#guard (courtMayEnjoin {documentForgedOrMateriallyFraudulent := true, applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true} == true)

-- no applicant claim (P04): (b) requires the applicant's claim
#guard (courtMayEnjoin {documentForgedOrMateriallyFraudulent := true, applicantClaimsFraud := false, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true} == false)

-- missing P05 finding (P05): only if all findings
#guard (courtMayEnjoin {documentForgedOrMateriallyFraudulent := true, applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := false, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true} == false)

-- missing P06 finding (P06): only if all findings
#guard (courtMayEnjoin {documentForgedOrMateriallyFraudulent := true, applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := false, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true} == false)

-- missing P07 finding (P07): only if all findings
#guard (courtMayEnjoin {documentForgedOrMateriallyFraudulent := true, applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := false, applicantMoreLikelyThanNotToSucceed := true} == false)

-- missing likelihood finding (P08): only if all findings
#guard (courtMayEnjoin {documentForgedOrMateriallyFraudulent := true, applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := false} == false)

-- demander is good-faith confirmer (P02 P08): demander qualifies for (a)(1) protection
#guard (courtMayEnjoin {documentForgedOrMateriallyFraudulent := true, demanderConfirmerHonoredInGoodFaith := true, applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true} == false)

-- demander is nominated person who gave value (P02 P08): protected demander
#guard (courtMayEnjoin {documentForgedOrMateriallyFraudulent := true, demanderNominatedPersonGaveValue := true, applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true} == false)

-- demander is holder in due course (P02 P08): protected demander
#guard (courtMayEnjoin {documentForgedOrMateriallyFraudulent := true, demanderHolderInDueCourse := true, applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true} == false)

-- demander is assignee (P02 P08): protected demander
#guard (courtMayEnjoin {documentForgedOrMateriallyFraudulent := true, demanderAssigneeOfDeferredObligation := true, applicantClaimsFraud := true, reliefNotProhibitedByDraftLaw := true, adverselyAffectedAdequatelyProtected := true, otherStateLawConditionsMet := true, applicantMoreLikelyThanNotToSucceed := true} == false)

end CaliforniaLaw.COM.S5109
