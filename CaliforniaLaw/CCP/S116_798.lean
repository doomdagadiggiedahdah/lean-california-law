/-!
# Code of Civil Procedure § 116.798

Status: **passed**

## The law

Stats. 2012, Ch. 470, Sec. 3 (AB 1529, 2011-12 session). In force from 2013-01-01.

**P01** (a) (1) A petition that seeks a writ of review, a writ of mandate, or a writ of prohibition relating to an act of the small claims division, other than a postjudgment enforcement order, may be heard by a judge who is assigned to the appellate division of the superior court.

**P02** (2) A petition described by paragraph (1) may also be heard by the court of appeal or by the Supreme
Court.

**P03** (3) Where a judge described in paragraph (1) grants a writ directed to the small claims division, the small claims division is an inferior tribunal for purposes of Title 1 (commencing with Section 1067) of Part 3.

**P04** (4) The fee for filing a writ petition in the superior court under paragraph (1) is the same as the fee for filing a notice of appeal under Section 116.760.

**P05** (5) The Judicial Council shall promulgate procedural rules for a writ proceeding under paragraph (1).

**P06** (6) An appeal shall not be taken from a judgment granting or denying a petition under paragraph (1) for issuance of a writ.

**P07** An appellate court may, in its discretion, upon petition for extraordinary writ, review the judgment.

**P08** (b) A petition that seeks a writ of review, a writ of mandate, or a writ of prohibition relating to an act of a superior court in a small claims appeal may be heard by the court of appeal or by the Supreme Court.

**P09** (c) A petition that seeks a writ of review, a writ of mandate, or a writ of prohibition relating to a postjudgment enforcement order of the small claims division may be heard by the appellate division of the superior court, by the court of appeal, or by the Supreme Court.
-/

/-!
## Choices made where the text is open

- P07 "the judgment" is read as the judgment in P06; appealAllowed only models that no appeal lies, not the discretionary writ review.
- P08: the appellate division is not listed, so it is read as unable to hear those petitions (plainest reading, not an express bar).
- Fee under (a)(1) is applied only when the target is a small claims division act (not a postjudgment enforcement order) and the petition is filed in the appellate division; confirm that a petition filed under (c) in the appellate division carries no fee under this section.
- appealAllowed when the judgment is not on an (a)(1) petition: the section does not grant an appeal in other cases; it only bars one for (a)(1) judgments.
- writFilingFeeCents for a postjudgment enforcement order petition filed in the appellate division under (c): it is filed in superior court but not under (a)(1); P04 sets no fee for it.
-/

/-!
## Points a checker marked as unclear or missing

- P04 sets the fee only for a petition 'under paragraph (1)', which excludes postjudgment enforcement orders; the code returns 0 for a P09 petition filed in the appellate division. This is a fair reading, since this section sets no fee for P09 petitions.
-/

namespace CaliforniaLaw.CCP.S116_798

/-- What the writ petition is about (P01, P08, P09). -/
inductive Target where
  /-- An act of the small claims division other than a postjudgment enforcement order (P01). -/
  | smallClaimsDivisionAct
  /-- A postjudgment enforcement order of the small claims division (P09). -/
  | postjudgmentEnforcementOrder
  /-- An act of a superior court in a small claims appeal (P08). -/
  | superiorCourtSmallClaimsAppeal
  deriving DecidableEq, Repr

/-- The court that would hear the petition (P01, P02). -/
inductive CourtKind where
  /-- A judge assigned to the appellate division of the superior court. -/
  | appellateDivision
  /-- The court of appeal. -/
  | courtOfAppeal
  /-- The Supreme Court. -/
  | supremeCourt
  deriving DecidableEq, Repr

/-- One petition for a writ of review, mandate or prohibition (CCP 116.798). Money in cents. -/
structure Case where
  /-- What the petition relates to (P01, P08, P09). -/
  target : Target := Target.smallClaimsDivisionAct
  /-- The court asked to hear it (P01, P02, P08, P09). -/
  court : CourtKind := CourtKind.appellateDivision
  /-- The fee for filing a notice of appeal under Section 116.760, in cents (P04). -/
  noticeOfAppealFeeCents : Nat := 0
  /-- The thing to be appealed is a judgment granting or denying a petition under paragraph (a)(1) (P06). -/
  isJudgmentOnPetitionUnder1 : Bool := false
  deriving DecidableEq, Repr

/-- Whether the named court may hear this petition (P01, P02, P08, P09). -/
/- P01: "may be heard by a judge who is assigned to the appellate division of the superior court."
   P02: "may also be heard by the court of appeal or by the Supreme Court."
   P08: "relating to an act of a superior court in a small claims appeal may be heard by the court of appeal or by the Supreme Court."
   P09: "relating to a postjudgment enforcement order ... may be heard by the appellate division of the superior court, by the court of appeal, or by the Supreme Court."
   Reading: for P08 the appellate division is not listed, so it may not hear. -/
def courtMayHear (c : Case) : Bool :=
  match c.target with
  | Target.superiorCourtSmallClaimsAppeal => c.court != CourtKind.appellateDivision
  | _ => true

/-- Fee in cents for filing the petition in the superior court (the same as the notice-of-appeal fee); 0 when the petition is not filed in the superior court under (a)(1). Does NOT cover other fees (P04). -/
/- P04: "The fee for filing a writ petition in the superior court under paragraph (1) is the same as the fee for filing a notice of appeal under Section 116.760." -/
def writFilingFeeCents (c : Case) : Nat :=
  if c.target = Target.smallClaimsDivisionAct ∧ c.court = CourtKind.appellateDivision then
    c.noticeOfAppealFeeCents
  else 0

/-- Whether an appeal may be taken from the judgment: false for a judgment granting or denying a petition under (a)(1) (an appellate court may still review by extraordinary writ petition in its discretion) (P06, P07). -/
/- P06: "An appeal shall not be taken from a judgment granting or denying a petition under paragraph (1) for issuance of a writ."
   P07: "An appellate court may, in its discretion, upon petition for extraordinary writ, review the judgment." -/
def appealAllowed (c : Case) : Bool :=
  !c.isJudgmentOnPetitionUnder1

#guard courtMayHear {} = true
#guard courtMayHear { court := CourtKind.supremeCourt } = true
#guard courtMayHear { court := CourtKind.courtOfAppeal } = true
#guard courtMayHear { target := Target.superiorCourtSmallClaimsAppeal } = false
#guard courtMayHear { target := Target.superiorCourtSmallClaimsAppeal, court := CourtKind.courtOfAppeal } = true
#guard courtMayHear { target := Target.postjudgmentEnforcementOrder } = true
#guard writFilingFeeCents { noticeOfAppealFeeCents := 7500 } = 7500
#guard writFilingFeeCents { noticeOfAppealFeeCents := 7500, court := CourtKind.courtOfAppeal } = 0
#guard writFilingFeeCents { noticeOfAppealFeeCents := 7500, target := Target.postjudgmentEnforcementOrder } = 0
#guard appealAllowed { isJudgmentOnPetitionUnder1 := true } = false
#guard appealAllowed {} = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- small claims act, appellate division (P01): (a)(1)
#guard (courtMayHear {target := Target.smallClaimsDivisionAct, court := CourtKind.appellateDivision} == true)

-- small claims act, court of appeal (P02): (a)(2)
#guard (courtMayHear {target := Target.smallClaimsDivisionAct, court := CourtKind.courtOfAppeal} == true)

-- small claims act, Supreme Court (P02): (a)(2)
#guard (courtMayHear {target := Target.smallClaimsDivisionAct, court := CourtKind.supremeCourt} == true)

-- superior court in appeal, appellate division (P08): only court of appeal or Supreme Court
#guard (courtMayHear {target := Target.superiorCourtSmallClaimsAppeal, court := CourtKind.appellateDivision} == false)

-- superior court in appeal, court of appeal (P08): (b)
#guard (courtMayHear {target := Target.superiorCourtSmallClaimsAppeal, court := CourtKind.courtOfAppeal} == true)

-- superior court in appeal, Supreme Court (P08): (b)
#guard (courtMayHear {target := Target.superiorCourtSmallClaimsAppeal, court := CourtKind.supremeCourt} == true)

-- postjudgment order, appellate division (P09): (c)
#guard (courtMayHear {target := Target.postjudgmentEnforcementOrder, court := CourtKind.appellateDivision} == true)

-- postjudgment order, court of appeal (P09): (c)
#guard (courtMayHear {target := Target.postjudgmentEnforcementOrder, court := CourtKind.courtOfAppeal} == true)

-- postjudgment order, Supreme Court (P09): (c)
#guard (courtMayHear {target := Target.postjudgmentEnforcementOrder, court := CourtKind.supremeCourt} == true)

-- fee under (a)(1) (P04): same as notice-of-appeal fee
#guard (writFilingFeeCents {target := Target.smallClaimsDivisionAct, court := CourtKind.appellateDivision, noticeOfAppealFeeCents := 7500} == 7500)

-- fee under (a)(1), other amount (P04): same as notice-of-appeal fee
#guard (writFilingFeeCents {target := Target.smallClaimsDivisionAct, court := CourtKind.appellateDivision, noticeOfAppealFeeCents := 12345} == 12345)

-- fee, court of appeal (P04): not filed in superior court
#guard (writFilingFeeCents {target := Target.smallClaimsDivisionAct, court := CourtKind.courtOfAppeal, noticeOfAppealFeeCents := 7500} == 0)

-- fee, Supreme Court (P04): not filed in superior court under (a)(1)
#guard (writFilingFeeCents {target := Target.superiorCourtSmallClaimsAppeal, court := CourtKind.supremeCourt, noticeOfAppealFeeCents := 7500} == 0)

-- no appeal from judgment on (a)(1) petition (P06): appeal shall not be taken
#guard (appealAllowed {isJudgmentOnPetitionUnder1 := true} == false)

-- no appeal, with other fields (P06 P07): writ review only, not appeal
#guard (appealAllowed {target := Target.smallClaimsDivisionAct, court := CourtKind.appellateDivision, noticeOfAppealFeeCents := 7500, isJudgmentOnPetitionUnder1 := true} == false)

end CaliforniaLaw.CCP.S116_798
