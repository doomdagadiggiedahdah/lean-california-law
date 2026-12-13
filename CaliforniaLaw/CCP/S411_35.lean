/-!
# Code of Civil Procedure § 411.35

Status: **passed**

## The law

Stats. 1999, Ch. 176, Sec. 1 (AB 540, 1999-00 session). In force from 2000-01-01.

**P01** (a) In every action, including a cross-complaint for damages or indemnity, arising out of the professional negligence of a person holding a valid architect’s certificate issued pursuant to Chapter 3 (commencing with Section 5500) of Division 3 of the Business and Professions Code, or of a person holding a valid registration as a professional engineer issued pursuant to Chapter 7 (commencing with Section 6700) of Division 3 of the Business and Professions Code, or a person holding a valid land surveyor’s license issued pursuant to Chapter
15 (commencing with Section 8700) of Division 3 of the Business and Professions Code on or before the date of service of the complaint or cross-complaint on any defendant or cross-defendant, the attorney for the plaintiff or cross-complainant shall file and serve the certificate specified by subdivision (b).

**P02** (b) A certificate shall be executed by the attorney for the plaintiff or cross-complainant declaring one of the following:

**P03** (1) That the attorney has reviewed the facts of the case, that the attorney has consulted with and received an opinion from at least one architect, professional engineer, or land surveyor who is licensed to practice and practices in this state or any other state, or who teaches at an accredited college or university and is licensed to practice in this state or any other state, in the same discipline as the defendant or cross-defendant and who the attorney
reasonably believes is knowledgeable in the relevant issues involved in the particular action, and that the attorney has concluded on the basis of this review and consultation that there is reasonable and meritorious cause for the filing of this action.

**P04** The person consulted may not be a party to the litigation.

**P05** The person consulted shall render his or her opinion that the named defendant or cross-defendant was negligent or was not negligent in the performance of the applicable professional services.

**P06** (2) That the attorney was unable to obtain the consultation required by paragraph (1) because a statute of limitations would impair the action and that the certificate required by paragraph (1) could not be obtained before the impairment of the action.

**P07** If a certificate is executed pursuant to this paragraph, the certificate required by paragraph (1) shall be filed within 60 days after filing the complaint.

**P08** (3) That the attorney was unable to obtain the consultation required by paragraph (1) because the attorney had made three separate good faith attempts with three separate architects, professional engineers, or land surveyors to obtain this consultation and none of those contacted would agree to the consultation.

**P09** (c) Where a certificate is required pursuant to this section, only one certificate shall be filed, notwithstanding that multiple defendants have been named in the complaint or may be named at a later time.

**P10** (d) Where the attorney intends to rely solely on the doctrine of “res ipsa loquitur,” as defined in Section 646 of the Evidence Code, or exclusively on a failure to inform of the consequences of a procedure, or both, this section shall be inapplicable.

**P11** The attorney shall certify upon filing of the complaint that
the attorney is solely relying on the doctrines of “res ipsa loquitur” or failure to inform of the consequences of a procedure or both, and for that reason is not filing a certificate required by this section.

**P12** (e) For purposes of this section, and subject to Section 912 of the Evidence Code, an attorney who submits a certificate as required by paragraph (1) or (2) of subdivision (b) has a privilege to refuse to disclose the identity of the architect, professional engineer, or land surveyor consulted and the contents of the consultation.

**P13** The privilege shall also be held by the architect, professional engineer, or land surveyor so consulted.

**P14** If, however, the attorney makes a claim under paragraph (3) of subdivision (b) that he or she was unable to obtain the required consultation with the architect, professional engineer, or land surveyor, the court may require the attorney to divulge the names of architects, professional engineers, or land
surveyors refusing the consultation.

**P15** (f) A violation of this section may constitute unprofessional conduct and be grounds for discipline against the attorney, except that the failure to file the certificate required by paragraph (1) of subdivision (b), within 60 days after filing the complaint and certificate provided for by paragraph (2) of subdivision (b), shall not be grounds for discipline against the attorney.

**P16** (g) The failure to file a certificate in accordance with this section shall be grounds for a demurrer pursuant to Section 430.10 or a motion to strike pursuant to Section 435.

**P17** (h) Upon the favorable conclusion of the litigation with respect to any party for whom a certificate of merit was filed or for whom a certificate of merit should have been filed pursuant to this section, the trial court may, upon the
motion of a party or upon the court’s own motion, verify compliance with this section, by requiring the attorney for the plaintiff or cross-complainant who was required by subdivision (b) to execute the certificate to reveal the name, address, and telephone number of the person or persons consulted with pursuant to subdivision (b) that were relied upon by the attorney in preparation of the certificate of merit.

**P18** The name, address, and telephone number shall be disclosed to the trial judge in an in-camera proceeding at which the moving party shall not be present.

**P19** If the trial judge finds there has been a failure to comply with this section, the court may order a party, a party’s attorney, or both, to pay any reasonable expenses, including attorney’s fees, incurred by another party as a result of the failure to comply with this section.

**P20** (i) For purposes of this section, “action” includes a complaint or cross-complaint for equitable indemnity
arising out of the rendition of professional services whether or not the complaint or cross-complaint specifically asserts or utilizes the terms “professional negligence” or “negligence.”
-/

/-!
## Choices made where the text is open

- P15: a never-filed follow-up (none) is a "failure to file within 60 days" in plain words, but the header says "filed late", so I return false for none. Should a missing follow-up also be non-disciplinary?
- P15: filing on day 60 is on time (within 60 days); day 61 is late.
- P08: "three separate good faith attempts" is read as three or more; the "good faith" and "separate" qualities are assumed in the count field.
- P03: "reasonably believes is knowledgeable" and "same discipline" are taken as already decided in the field expertQualified.
- P11: a soleReliance certificate counts as sufficient only if the attorney actually relies solely on the excluded doctrines. The text does not say whether this certificate is a (b) certificate at all.
- P01: validity of the license "on or before the date of service" is folded into professionalNegligenceAction.
- P02/P09: whether a (b)(2) filing counts as the one certificate, with the follow-up as a second filing, is not clear; certificatesRequired returns 1 only.
- Whether a soleReliance certification (P11) counts as "satisfying subdivision (b)" for certificateSufficient.
- (b)(2) certificate where the follow-up (b)(1) certificate is never filed (none): whether that counts as a late follow-up.
- Late follow-up where the (b)(2) declaration was itself false: whether the late filing is still "the only violation".
-/

/-!
## Points a checker marked as unclear or missing

- lateFollowUpNotDisciplinary also requires limitationsWouldImpair. P15's exemption is not conditioned on the (b)(2) certificate being true, though a false (b)(2) certificate is its own violation. The docstring's 'only violation' framing makes this defensible.
- certificatesRequired returns 0 under sole reliance (P10), although P11 still requires the attorney to certify that reliance on filing. P11 calls this 'not filing a certificate required by this section', so 0 is fair.
- certificateSufficient treats a soleReliance certification as 'sufficient'. That is not one of the (b) certificates, but since P10 makes the section inapplicable in that case, the result is harmless.
- lateFollowUpNotDisciplinary requires the (b)(2) declaration to be true (limitationsWouldImpair). P15's exception is about the late follow-up alone. Returning false when the (b)(2) certificate itself was false matches the function's stated scope ('late filing alone is the failure').
- lateFollowUpNotDisciplinary treats a follow-up never filed as a failure 'to file within 60 days' (not disciplinary). That is a fair reading of P15.
- the privilege rules (P12-P14), demurrer/motion to strike (P16), and the post-litigation in-camera verification and expense award (P17-P19) are not modeled.
- the duty to also certify sole reliance on filing (P11) is not tied to certificatesRequired; when relyingSolelyOnExcludedDoctrines is true the model requires nothing, even though P11 still requires a certification of sole reliance.
- the P01 coverage conditions (valid license/registration held on or before service; cross-complaints; equitable indemnity per P20) are folded into one Bool, professionalNegligenceAction.
-/

namespace CaliforniaLaw.CCP.S411_35

/-- Which declaration the attorney's certificate makes (P02-P08, P10-P11). -/
inductive CertKind where
  /-- No certificate filed. -/
  | none
  /-- Subdivision (b)(1): reviewed facts, consulted an expert, concluded reasonable and meritorious cause (P03). -/
  | reviewedAndConsulted
  /-- Subdivision (b)(2): could not consult because a statute of limitations would impair the action (P06). -/
  | limitationsImpair
  /-- Subdivision (b)(3): three separate good faith attempts with three separate professionals all declined (P08). -/
  | threeAttempts
  /-- Subdivision (d): certifies sole reliance on res ipsa loquitur and/or failure to inform of consequences (P11). -/
  | soleReliance
  deriving DecidableEq, Repr

/-- Facts about one action and the plaintiff's (or cross-complainant's) attorney. -/
structure Case where
  /-- The action (including a cross-complaint for damages or indemnity, or equitable indemnity) arises out of the professional negligence of a person holding a valid architect's certificate, professional engineer registration, or land surveyor's license on or before the date of service (P01, P20). -/
  professionalNegligenceAction : Bool := false
  /-- The attorney intends to rely solely on res ipsa loquitur, or exclusively on failure to inform of the consequences of a procedure, or both (P10). -/
  relyingSolelyOnExcludedDoctrines : Bool := false
  /-- Number of defendants and cross-defendants named or later named (P09). -/
  defendantCount : Nat := 1
  /-- The kind of certificate the attorney executed (P02-P08, P11). -/
  certKind : CertKind := CertKind.none
  /-- For (b)(1): the attorney reviewed the facts of the case (P03). -/
  attorneyReviewed : Bool := false
  /-- For (b)(1): the person consulted is licensed to practice (or teaches at an accredited college and is licensed) in this or any state, in the same discipline as the defendant, and reasonably believed knowledgeable in the issues (P03). -/
  expertQualified : Bool := false
  /-- For (b)(1): the person consulted is a party to the litigation (P04). -/
  expertIsParty : Bool := false
  /-- For (b)(1): the person consulted gave an opinion that the defendant was or was not negligent (P05). -/
  expertGaveOpinion : Bool := false
  /-- For (b)(1): attorney concluded there is reasonable and meritorious cause (P03). -/
  attorneyConcludedMeritorious : Bool := false
  /-- For (b)(2): a statute of limitations would impair the action and the (b)(1) certificate could not be obtained before then (P06). -/
  limitationsWouldImpair : Bool := false
  /-- For (b)(3): number of separate good faith attempts with separate architects, engineers or surveyors, none of whom agreed (P08). -/
  separateRefusedAttempts : Nat := 0
  /-- If a (b)(2) certificate was filed: days after filing the complaint at which the (b)(1) certificate was filed; none if not filed (P07, P15). -/
  followUpFiledDaysAfterComplaint : Option Nat := none
  deriving DecidableEq, Repr

/-- Number of certificates the attorney must file with the complaint: 1 if the action is covered and not excluded by subdivision (d); else 0. Never more than one regardless of the number of defendants (P01, P09, P10). -/
-- "the attorney for the plaintiff or cross-complainant shall file and serve the certificate"
-- "only one certificate shall be filed, notwithstanding that multiple defendants have been named"
-- "Where the attorney intends to rely solely on the doctrine of 'res ipsa loquitur' ... or
-- exclusively on a failure to inform of the consequences of a procedure, or both, this section
-- shall be inapplicable."
def certificatesRequired (c : Case) : Nat :=
  if c.professionalNegligenceAction && !c.relyingSolelyOnExcludedDoctrines then 1 else 0

/-- Whether the executed certificate satisfies subdivision (b) (P02-P08): true if its declaration is true on the facts. Does NOT cover timing of the follow-up certificate. -/
-- (b)(1) "the attorney has reviewed the facts ..., consulted with and received an opinion from at
-- least one architect, professional engineer, or land surveyor ... in the same discipline ... who
-- the attorney reasonably believes is knowledgeable ..., and ... concluded ... that there is
-- reasonable and meritorious cause. The person consulted may not be a party to the litigation.
-- The person consulted shall render his or her opinion that the named defendant ... was negligent
-- or was not negligent"
-- (b)(2) "unable to obtain the consultation ... because a statute of limitations would impair the action"
-- (b)(3) "three separate good faith attempts with three separate ... and none ... would agree"
def certificateSufficient (c : Case) : Bool :=
  match c.certKind with
  | CertKind.none => false
  | CertKind.reviewedAndConsulted =>
      c.attorneyReviewed && c.expertQualified && !c.expertIsParty
        && c.expertGaveOpinion && c.attorneyConcludedMeritorious
  | CertKind.limitationsImpair => c.limitationsWouldImpair
  | CertKind.threeAttempts => decide (3 ≤ c.separateRefusedAttempts)
  | CertKind.soleReliance => c.relyingSolelyOnExcludedDoctrines

/-- Whether the follow-up (b)(1) certificate after a (b)(2) certificate is due and was filed late: the number of days of the deadline (60) is fixed; this returns true only if the late filing alone is the failure, and so is NOT grounds for attorney discipline (P07, P15). Returns true when the late follow-up is the only violation. -/
-- "If a certificate is executed pursuant to this paragraph, the certificate required by paragraph
-- (1) shall be filed within 60 days after filing the complaint."
-- "except that the failure to file the certificate required by paragraph (1) of subdivision (b),
-- within 60 days after filing the complaint and certificate provided for by paragraph (2) of
-- subdivision (b), shall not be grounds for discipline against the attorney."
-- Reading: a follow-up filed on day 61 or later, or never filed, is a "failure to file ... within
-- 60 days" and is not disciplinary; see the open points above.
def lateFollowUpNotDisciplinary (c : Case) : Bool :=
  c.certKind == CertKind.limitationsImpair && c.limitationsWouldImpair
    && (match c.followUpFiledDaysAfterComplaint with
        | some d => decide (60 < d)
        | none => true)

-- Tests
#guard certificatesRequired { professionalNegligenceAction := true } == 1
#guard certificatesRequired { professionalNegligenceAction := true, defendantCount := 5 } == 1
#guard certificatesRequired { professionalNegligenceAction := true, relyingSolelyOnExcludedDoctrines := true } == 0
#guard certificatesRequired {} == 0
#guard certificateSufficient { certKind := CertKind.none } == false
#guard certificateSufficient { certKind := CertKind.reviewedAndConsulted, attorneyReviewed := true, expertQualified := true, expertGaveOpinion := true, attorneyConcludedMeritorious := true } == true
#guard certificateSufficient { certKind := CertKind.reviewedAndConsulted, attorneyReviewed := true, expertQualified := true, expertIsParty := true, expertGaveOpinion := true, attorneyConcludedMeritorious := true } == false
#guard certificateSufficient { certKind := CertKind.reviewedAndConsulted, attorneyReviewed := true, expertQualified := true, attorneyConcludedMeritorious := true } == false
#guard certificateSufficient { certKind := CertKind.limitationsImpair, limitationsWouldImpair := true } == true
#guard certificateSufficient { certKind := CertKind.limitationsImpair } == false
#guard certificateSufficient { certKind := CertKind.threeAttempts, separateRefusedAttempts := 3 } == true
#guard certificateSufficient { certKind := CertKind.threeAttempts, separateRefusedAttempts := 2 } == false
#guard certificateSufficient { certKind := CertKind.threeAttempts, separateRefusedAttempts := 4 } == true
#guard certificateSufficient { certKind := CertKind.soleReliance, relyingSolelyOnExcludedDoctrines := true } == true
#guard lateFollowUpNotDisciplinary { professionalNegligenceAction := true, certKind := CertKind.limitationsImpair, limitationsWouldImpair := true, followUpFiledDaysAfterComplaint := some 61 } == true
#guard lateFollowUpNotDisciplinary { professionalNegligenceAction := true, certKind := CertKind.limitationsImpair, limitationsWouldImpair := true, followUpFiledDaysAfterComplaint := some 60 } == false
#guard lateFollowUpNotDisciplinary { professionalNegligenceAction := true, certKind := CertKind.limitationsImpair, limitationsWouldImpair := true, followUpFiledDaysAfterComplaint := some 59 } == false
#guard lateFollowUpNotDisciplinary { professionalNegligenceAction := true, certKind := CertKind.limitationsImpair, limitationsWouldImpair := true } == true
#guard lateFollowUpNotDisciplinary { certKind := CertKind.limitationsImpair, limitationsWouldImpair := true, followUpFiledDaysAfterComplaint := none } == true
#guard lateFollowUpNotDisciplinary { professionalNegligenceAction := true, certKind := CertKind.limitationsImpair, followUpFiledDaysAfterComplaint := some 90 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- covered action, one defendant (P01): attorney shall file the certificate
#guard (certificatesRequired {professionalNegligenceAction := true, defendantCount := 1} == 1)

-- covered action, five defendants (P09): only one certificate notwithstanding multiple defendants
#guard (certificatesRequired {professionalNegligenceAction := true, defendantCount := 5} == 1)

-- covered but sole reliance on res ipsa (P10): section inapplicable
#guard (certificatesRequired {professionalNegligenceAction := true, relyingSolelyOnExcludedDoctrines := true} == 0)

-- not covered (P01): not an action out of professional negligence of a licensee
#guard (certificatesRequired {professionalNegligenceAction := false} == 0)

-- (b)(1) all elements (P03 P04 P05): all elements of (b)(1) true
#guard (certificateSufficient {certKind := CertKind.reviewedAndConsulted, attorneyReviewed := true, expertQualified := true, expertIsParty := false, expertGaveOpinion := true, attorneyConcludedMeritorious := true} == true)

-- (b)(1) expert is a party (P04): person consulted may not be a party
#guard (certificateSufficient {certKind := CertKind.reviewedAndConsulted, attorneyReviewed := true, expertQualified := true, expertIsParty := true, expertGaveOpinion := true, attorneyConcludedMeritorious := true} == false)

-- (b)(1) no opinion (P05): consultant shall render an opinion
#guard (certificateSufficient {certKind := CertKind.reviewedAndConsulted, attorneyReviewed := true, expertQualified := true, expertGaveOpinion := false, attorneyConcludedMeritorious := true} == false)

-- (b)(1) not reviewed (P03): attorney must have reviewed facts
#guard (certificateSufficient {certKind := CertKind.reviewedAndConsulted, attorneyReviewed := false, expertQualified := true, expertGaveOpinion := true, attorneyConcludedMeritorious := true} == false)

-- (b)(1) unqualified expert (P03): expert must be licensed, same discipline, knowledgeable
#guard (certificateSufficient {certKind := CertKind.reviewedAndConsulted, attorneyReviewed := true, expertQualified := false, expertGaveOpinion := true, attorneyConcludedMeritorious := true} == false)

-- (b)(2) limitations would impair (P06): declaration true
#guard (certificateSufficient {certKind := CertKind.limitationsImpair, limitationsWouldImpair := true} == true)

-- (b)(2) limitations would not impair (P06): declaration false
#guard (certificateSufficient {certKind := CertKind.limitationsImpair, limitationsWouldImpair := false} == false)

-- (b)(3) three refusals (P08): three separate attempts, none agreed
#guard (certificateSufficient {certKind := CertKind.threeAttempts, separateRefusedAttempts := 3} == true)

-- (b)(3) two refusals (P08): fewer than three
#guard (certificateSufficient {certKind := CertKind.threeAttempts, separateRefusedAttempts := 2} == false)

-- (b)(3) four refusals (P08): at least three made
#guard (certificateSufficient {certKind := CertKind.threeAttempts, separateRefusedAttempts := 4} == true)

-- no certificate (P02): no declaration executed
#guard (certificateSufficient {certKind := CertKind.none, professionalNegligenceAction := true} == false)

-- follow-up at day 61 (P07 P15): late follow-up is not grounds for discipline
#guard (lateFollowUpNotDisciplinary {professionalNegligenceAction := true, certKind := CertKind.limitationsImpair, limitationsWouldImpair := true, followUpFiledDaysAfterComplaint := some 61} == true)

-- follow-up at day 60 (P07): filed within 60 days, not late
#guard (lateFollowUpNotDisciplinary {professionalNegligenceAction := true, certKind := CertKind.limitationsImpair, limitationsWouldImpair := true, followUpFiledDaysAfterComplaint := some 60} == false)

-- follow-up at day 30 (P07): timely
#guard (lateFollowUpNotDisciplinary {professionalNegligenceAction := true, certKind := CertKind.limitationsImpair, limitationsWouldImpair := true, followUpFiledDaysAfterComplaint := some 30} == false)

-- late filing but no (b)(2) certificate (P15): exception only for follow-up after a (b)(2) certificate
#guard (lateFollowUpNotDisciplinary {professionalNegligenceAction := true, certKind := CertKind.reviewedAndConsulted, followUpFiledDaysAfterComplaint := some 61} == false)

-- audit 1 case 0 (whole section): The attorney properly filed a (b)(2) certificate and never filed the (b)(1) follow-up. Never filing it is a failure to file it within 60 days. P15 says that failure is not grounds for discipline. The other side could argue that the exception only covers a late filing and not a complete failure to file. But the statute's words, 'failure to file ... within 60 days', plainly cover never filing at all.
#guard (lateFollowUpNotDisciplinary ({ certKind := CertKind.limitationsImpair, limitationsWouldImpair := true, followUpFiledDaysAfterComplaint := none } : Case) == true)

end CaliforniaLaw.CCP.S411_35
