/-!
# Code of Civil Procedure § 116.620

Status: **passed**

## The law

Stats. 1990, Ch. 1305, Sec. 3 (SB 2627, 1989-90 session). In force from 1991-01-01.

**P01** (a) The judgment debtor shall pay the amount of the judgment either immediately or at the time and upon the terms and conditions, including payment by installments, which the court may order.

**P02** (b) The court may at any time, for good cause, upon motion by a party and notice by the clerk to all affected parties at their last known address, amend the terms and conditions for payment of the judgment to provide for payment by installment.

**P03** The determination shall be made without regard to the
nature of the underlying debt and without regard to whether the moving party appeared before entry of the judgment.

**P04** (c) In determining the terms and conditions of payment, the court may consider any factors which would be relevant to a claim of exemption under Chapter 4 (commencing with Section 703.010) of Division 2 of Title 9 of Part 2.
-/

/-!
## Choices made where the text is open

- "Good cause" is left to the court; I take the goodCause flag as the court's finding.
- Whether the motion must be by a party other than the court itself and whether clerk notice must precede the order are read as: notice given and motion made are both required conditions.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says 'may', so the function shows whether the court has authority to amend, not whether it must. The docstring says so. P01 (immediate payment by default) and P04 (exemption factors) are not modeled. Neither changes this Bool.
-/

namespace CaliforniaLaw.CCP.S116_620

/-- Facts for a motion to amend the payment terms of a judgment (CCP 116.620). -/
structure Case where
  /-- P02: a party to the case has made a motion asking the court to amend the payment terms to provide for installments. -/
  motionByParty : Bool := false
  /-- P02: the clerk gave notice of the motion to all affected parties at their last known address. -/
  clerkNoticeToAllAffected : Bool := false
  /-- P02: the court finds good cause to amend the terms (left to the court; one yes/no). -/
  goodCause : Bool := false
  /-- P03: the underlying debt is of any nature (this does not change the answer). -/
  underlyingDebtIsAnyKind : Bool := true
  /-- P03: the moving party appeared before entry of the judgment (this does not change the answer). -/
  movingPartyAppearedBeforeJudgment : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court may, at this time, amend the judgment's payment terms to provide for payment by installment (P02, P03).
It does NOT say whether the court will do so, what the installments are (P04 factors), or the immediate-payment rule of P01. -/
/- Law (P02): "The court may at any time, for good cause, upon motion by a party and notice by the clerk to
   all affected parties at their last known address, amend the terms and conditions for payment of the
   judgment to provide for payment by installment."
   (P03) "The determination shall be made without regard to the nature of the underlying debt and without
   regard to whether the moving party appeared before entry of the judgment." So those two facts are
   deliberately not used. "At any time" means no timing condition. -/
def courtMayAmendToInstallments (c : Case) : Bool :=
  c.motionByParty && c.clerkNoticeToAllAffected && c.goodCause

-- Tests
#guard courtMayAmendToInstallments { motionByParty := true, clerkNoticeToAllAffected := true, goodCause := true }
#guard !courtMayAmendToInstallments { clerkNoticeToAllAffected := true, goodCause := true }
#guard !courtMayAmendToInstallments { motionByParty := true, goodCause := true }
#guard !courtMayAmendToInstallments { motionByParty := true, clerkNoticeToAllAffected := true }
#guard !courtMayAmendToInstallments {}
#guard courtMayAmendToInstallments { motionByParty := true, clerkNoticeToAllAffected := true, goodCause := true, movingPartyAppearedBeforeJudgment := true }
#guard courtMayAmendToInstallments { motionByParty := true, clerkNoticeToAllAffected := true, goodCause := true, underlyingDebtIsAnyKind := false }
#guard courtMayAmendToInstallments { motionByParty := true, clerkNoticeToAllAffected := true, goodCause := true, underlyingDebtIsAnyKind := false, movingPartyAppearedBeforeJudgment := true }
#guard !courtMayAmendToInstallments { motionByParty := true, clerkNoticeToAllAffected := true, movingPartyAppearedBeforeJudgment := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- motion, notice, good cause (P02): all P02 conditions met
#guard (courtMayAmendToInstallments {motionByParty := true, clerkNoticeToAllAffected := true, goodCause := true} == true)

-- no motion (P02): requires motion by a party
#guard (courtMayAmendToInstallments {motionByParty := false, clerkNoticeToAllAffected := true, goodCause := true} == false)

-- no clerk notice (P02): requires notice by clerk to all affected parties
#guard (courtMayAmendToInstallments {motionByParty := true, clerkNoticeToAllAffected := false, goodCause := true} == false)

-- no good cause (P02): requires good cause
#guard (courtMayAmendToInstallments {motionByParty := true, clerkNoticeToAllAffected := true, goodCause := false} == false)

-- nothing (P02): no conditions met
#guard (courtMayAmendToInstallments {} == false)

-- motion only (P02): missing notice and good cause
#guard (courtMayAmendToInstallments {motionByParty := true} == false)

-- good cause only (P02): missing motion and notice
#guard (courtMayAmendToInstallments {goodCause := true} == false)

-- moving party did not appear (P02 P03): appearance before judgment irrelevant
#guard (courtMayAmendToInstallments {motionByParty := true, clerkNoticeToAllAffected := true, goodCause := true, movingPartyAppearedBeforeJudgment := false} == true)

-- moving party appeared (P02 P03): appearance before judgment irrelevant
#guard (courtMayAmendToInstallments {motionByParty := true, clerkNoticeToAllAffected := true, goodCause := true, movingPartyAppearedBeforeJudgment := true} == true)

-- debt nature flag false (P02 P03): nature of underlying debt irrelevant
#guard (courtMayAmendToInstallments {motionByParty := true, clerkNoticeToAllAffected := true, goodCause := true, underlyingDebtIsAnyKind := false} == true)

-- both irrelevant flags varied (P02 P03): neither changes the answer
#guard (courtMayAmendToInstallments {motionByParty := true, clerkNoticeToAllAffected := true, goodCause := true, underlyingDebtIsAnyKind := false, movingPartyAppearedBeforeJudgment := true} == true)

-- irrelevant flags do not rescue missing notice (P02 P03): notice still required
#guard (courtMayAmendToInstallments {motionByParty := true, clerkNoticeToAllAffected := false, goodCause := true, movingPartyAppearedBeforeJudgment := true} == false)

end CaliforniaLaw.CCP.S116_620
