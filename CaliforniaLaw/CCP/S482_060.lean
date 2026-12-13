/-!
# Code of Civil Procedure § 482.060

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 23. In force from 1983-07-01.

**P01** (a) Except as otherwise provided in subdivision (b), the judicial duties to be performed under this title are subordinate judicial duties within the meaning of Section 22 of Article VI of the California Constitution and may be performed by appointed officers such as court commissioners.

**P02** (b) The judicial duties to be performed in the determination of the following matters are not subordinate judicial duties:

**P03** (1) A contested claim of exemption.

**P04** (2) A contested motion for determination of the liability and damages for wrongful attachment.

**P05** (3) A contested third-party claim.

**P06** (4) A contested proceeding to enforce a third person’s liability.

**P07** (c) Nothing in subdivision (b) limits the power of a court to appoint a temporary judge pursuant to Section 21 of Article VI of the California Constitution.
-/

/-!
## Points a checker marked as unclear or missing

- P07 (temporary judges under art. VI section 21) is not modelled. It only preserves an existing power and does not change the subordinate-duty answer.
-/

namespace CaliforniaLaw.CCP.S482_060

/-- The matter to be determined (P02-P06). -/
inductive Matter where
  /-- A claim of exemption. -/
  | claimOfExemption
  /-- A motion for determination of liability and damages for wrongful attachment. -/
  | wrongfulAttachmentLiability
  /-- A third-party claim. -/
  | thirdPartyClaim
  /-- A proceeding to enforce a third person's liability. -/
  | enforceThirdPersonLiability
  /-- Any other matter under this title. -/
  | other
  deriving DecidableEq, Repr

/-- One judicial matter under this title (CCP 482.060). -/
structure Case where
  /-- P02-P06: the kind of matter. -/
  matter : Matter := Matter.other
  /-- P03-P06: the matter is contested. -/
  contested : Bool := false
  deriving DecidableEq, Repr

/-- True if the judicial duties are subordinate judicial duties that an appointed officer such as a court commissioner may perform (P01-P06). Does not cover temporary judges (P07). -/
/- P01: "Except as otherwise provided in subdivision (b), the judicial duties to be performed under this
title are subordinate judicial duties ... and may be performed by appointed officers such as court
commissioners."
P02-P06: "The judicial duties to be performed in the determination of the following matters are not
subordinate judicial duties: (1) A contested claim of exemption. (2) A contested motion for
determination of the liability and damages for wrongful attachment. (3) A contested third-party claim.
(4) A contested proceeding to enforce a third person's liability."
Reading: "contested" qualifies each of the four items; uncontested ones stay subordinate. -/
def isSubordinateDuty (c : Case) : Bool :=
  match c.matter with
  | Matter.other => true
  | Matter.claimOfExemption => !c.contested
  | Matter.wrongfulAttachmentLiability => !c.contested
  | Matter.thirdPartyClaim => !c.contested
  | Matter.enforceThirdPersonLiability => !c.contested

#guard isSubordinateDuty {} == true
#guard isSubordinateDuty { matter := Matter.other, contested := true } == true
#guard isSubordinateDuty { matter := Matter.claimOfExemption, contested := true } == false
#guard isSubordinateDuty { matter := Matter.claimOfExemption, contested := false } == true
#guard isSubordinateDuty { matter := Matter.wrongfulAttachmentLiability, contested := true } == false
#guard isSubordinateDuty { matter := Matter.wrongfulAttachmentLiability, contested := false } == true
#guard isSubordinateDuty { matter := Matter.thirdPartyClaim, contested := true } == false
#guard isSubordinateDuty { matter := Matter.thirdPartyClaim, contested := false } == true
#guard isSubordinateDuty { matter := Matter.enforceThirdPersonLiability, contested := true } == false
#guard isSubordinateDuty { matter := Matter.enforceThirdPersonLiability, contested := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other matter, uncontested (P01): general rule: subordinate judicial duties
#guard (isSubordinateDuty {matter := Matter.other, contested := false} == true)

-- other matter, contested (P01): not one of the listed matters
#guard (isSubordinateDuty {matter := Matter.other, contested := true} == true)

-- contested claim of exemption (P02 P03): listed in (b)(1)
#guard (isSubordinateDuty {matter := Matter.claimOfExemption, contested := true} == false)

-- uncontested claim of exemption (P01 P03): only contested claims are excluded
#guard (isSubordinateDuty {matter := Matter.claimOfExemption, contested := false} == true)

-- contested wrongful attachment motion (P02 P04): listed in (b)(2)
#guard (isSubordinateDuty {matter := Matter.wrongfulAttachmentLiability, contested := true} == false)

-- uncontested wrongful attachment motion (P01 P04): only contested motions excluded
#guard (isSubordinateDuty {matter := Matter.wrongfulAttachmentLiability, contested := false} == true)

-- contested third-party claim (P02 P05): listed in (b)(3)
#guard (isSubordinateDuty {matter := Matter.thirdPartyClaim, contested := true} == false)

-- uncontested third-party claim (P01 P05): only contested claims excluded
#guard (isSubordinateDuty {matter := Matter.thirdPartyClaim, contested := false} == true)

-- contested proceeding to enforce third person's liability (P02 P06): listed in (b)(4)
#guard (isSubordinateDuty {matter := Matter.enforceThirdPersonLiability, contested := true} == false)

-- uncontested proceeding to enforce third person's liability (P01 P06): only contested proceedings excluded
#guard (isSubordinateDuty {matter := Matter.enforceThirdPersonLiability, contested := false} == true)

-- default case (P01): other, uncontested matter is subordinate
#guard (isSubordinateDuty {} == true)

-- contested claim default flag only (P01): other matter, contested, still subordinate
#guard (isSubordinateDuty {contested := true} == true)

end CaliforniaLaw.CCP.S482_060
