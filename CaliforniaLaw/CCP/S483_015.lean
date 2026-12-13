/-!
# Code of Civil Procedure § 483.015

Status: **passed**

## The law

Stats. 1997, Ch. 222, Sec. 4 (AB 1258, 1997-98 session). In force from 1998-01-01.

**P01** (a) Subject to subdivision (b) and to Section 483.020, the amount to be secured by an attachment is the sum of the following:

**P02** (1) The amount of the defendant’s indebtedness claimed by the plaintiff.

**P03** (2) Any additional amount included by the court under Section 482.110.

**P04** (b) The amount described in subdivision (a) shall be reduced by the sum of the
following:

**P05** (1) The amount of any money judgment in favor of the defendant and against the plaintiff that remains unsatisfied and is enforceable.

**P06** (2) The amount of any indebtedness of the plaintiff that the defendant has claimed in a cross-complaint filed in the action if the defendant’s claim is one upon which an attachment could be issued.

**P07** (3) The amount of any claim of the defendant asserted as a defense in the answer pursuant to Section 431.70 if the defendant’s claim is one upon which an attachment could be issued had an action been brought on the claim when it was not barred by the statute of limitations.

**P08** (4) The value of any security interest in the property of the defendant held by the plaintiff to secure the defendant’s indebtedness claimed by
the plaintiff, together with the amount by which the value of the security interest has decreased due to the act of the plaintiff or a prior holder of the security interest.
-/

/-!
## Choices made where the text is open

- P08(4): "the value of any security interest ... together with the amount by which the value ... has decreased". I add the two amounts. Could it mean the decrease is only a restoration of value already counted, so the two overlap?
- The section is "subject to Section 483.020", which is not in the text I have, so its limits are not applied.
- If the reductions exceed the gross amount, I return 0. The text does not say what happens then.
- The header has no field for whether the security interest was held "to secure the defendant's indebtedness claimed by the plaintiff". I assume that is already true of the value given.
- A decrease in security-interest value when the security interest's current value is zero or absent: unclear whether the decrease still reduces the amount.
-/

/-!
## Points a checker marked as unclear or missing

- The statute does not say whether the amount can go below zero. Nat subtraction floors it at 0, which is a fair reading.
- P01 makes the amount 'subject to ... Section 483.020'; the code does not model 483.020, so any limit it imposes can change the answer.
-/

namespace CaliforniaLaw.CCP.S483_015

/-- Facts for the amount to be secured by an attachment (CCP 483.015). All amounts in cents. -/
structure Case where
  /-- Amount of the defendant's indebtedness claimed by the plaintiff (P02). -/
  claimedIndebtednessCents : Nat := 0
  /-- Additional amount included by the court under Section 482.110 (P03). -/
  additionalCourtAmountCents : Nat := 0
  /-- Amount of any money judgment in the defendant's favor against the plaintiff that remains unsatisfied and is enforceable (P05). -/
  unsatisfiedJudgmentCents : Nat := 0
  /-- Amount of plaintiff's indebtedness the defendant claimed in a cross-complaint filed in the action (P06). -/
  crossComplaintCents : Nat := 0
  /-- That cross-complaint claim is one upon which an attachment could be issued (P06). -/
  crossComplaintAttachable : Bool := false
  /-- Amount of the defendant's claim asserted as a defense in the answer under Section 431.70 (P07). -/
  defenseClaimCents : Nat := 0
  /-- That defense claim is one on which an attachment could be issued had an action been brought when it was not time-barred (P07). -/
  defenseClaimAttachable : Bool := false
  /-- Value of any security interest in the defendant's property held by the plaintiff to secure the claimed indebtedness (P08). -/
  securityInterestValueCents : Nat := 0
  /-- Amount by which that security interest's value decreased due to the act of the plaintiff or a prior holder (P08). -/
  securityDecreaseCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount in cents to be secured by the attachment: claimed indebtedness plus court-added amount, reduced by the (b) items that apply; not below zero.
Does NOT apply the Section 483.020 limits (the section is "subject to" it). -/
-- Law (P01-P08): "the amount to be secured by an attachment is the sum of ... (1) The amount of the defendant's
-- indebtedness claimed by the plaintiff. (2) Any additional amount included by the court under Section 482.110."
-- "shall be reduced by the sum of the following: (1) ... unsatisfied and is enforceable judgment; (2) ... cross-complaint
-- ... if the defendant's claim is one upon which an attachment could be issued; (3) ... defense ... if ... attachment
-- could be issued; (4) The value of any security interest ..., together with the amount by which the value of the
-- security interest has decreased due to the act of the plaintiff or a prior holder."
-- Reading: the security reduction is value plus the decrease (the "together with" adds them).
def attachmentAmountCents (c : Case) : Nat :=
  let gross := c.claimedIndebtednessCents + c.additionalCourtAmountCents
  let cross := if c.crossComplaintAttachable then c.crossComplaintCents else 0
  let defense := if c.defenseClaimAttachable then c.defenseClaimCents else 0
  let security := c.securityInterestValueCents + c.securityDecreaseCents
  gross - (c.unsatisfiedJudgmentCents + cross + defense + security)

#guard attachmentAmountCents {} = 0
#guard attachmentAmountCents { claimedIndebtednessCents := 1000 } = 1000
#guard attachmentAmountCents { claimedIndebtednessCents := 1000, additionalCourtAmountCents := 500 } = 1500
#guard attachmentAmountCents { claimedIndebtednessCents := 1000, additionalCourtAmountCents := 500, unsatisfiedJudgmentCents := 400 } = 1100
#guard attachmentAmountCents { claimedIndebtednessCents := 1500, crossComplaintCents := 300 } = 1500
#guard attachmentAmountCents { claimedIndebtednessCents := 1500, crossComplaintCents := 300, crossComplaintAttachable := true } = 1200
#guard attachmentAmountCents { claimedIndebtednessCents := 1500, defenseClaimCents := 300 } = 1500
#guard attachmentAmountCents { claimedIndebtednessCents := 1500, defenseClaimCents := 300, defenseClaimAttachable := true } = 1200
#guard attachmentAmountCents { claimedIndebtednessCents := 1500, securityInterestValueCents := 200, securityDecreaseCents := 50 } = 1250
#guard attachmentAmountCents { claimedIndebtednessCents := 1000, unsatisfiedJudgmentCents := 1000 } = 0
#guard attachmentAmountCents { claimedIndebtednessCents := 1000, unsatisfiedJudgmentCents := 1001 } = 0
#guard attachmentAmountCents { claimedIndebtednessCents := 1000, unsatisfiedJudgmentCents := 999 } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- claim only (P01 P02): no additions or reductions
#guard (attachmentAmountCents {claimedIndebtednessCents := 1000000} == 1000000)

-- claim plus court addition (P01 P03): sum of (a)(1) and (a)(2)
#guard (attachmentAmountCents {claimedIndebtednessCents := 1000000, additionalCourtAmountCents := 50000} == 1050000)

-- unsatisfied judgment (P04 P05): 1000000 - 200000
#guard (attachmentAmountCents {claimedIndebtednessCents := 1000000, unsatisfiedJudgmentCents := 200000} == 800000)

-- attachable cross-complaint (P06): reduce by attachable cross-claim
#guard (attachmentAmountCents {claimedIndebtednessCents := 1000000, crossComplaintCents := 300000, crossComplaintAttachable := true} == 700000)

-- non-attachable cross-complaint (P06): only if attachment could be issued on it
#guard (attachmentAmountCents {claimedIndebtednessCents := 1000000, crossComplaintCents := 300000, crossComplaintAttachable := false} == 1000000)

-- attachable defense claim (P07): reduce by attachable 431.70 defense
#guard (attachmentAmountCents {claimedIndebtednessCents := 1000000, defenseClaimCents := 100000, defenseClaimAttachable := true} == 900000)

-- non-attachable defense claim (P07): condition not met
#guard (attachmentAmountCents {claimedIndebtednessCents := 1000000, defenseClaimCents := 100000, defenseClaimAttachable := false} == 1000000)

-- security interest and decrease (P08): 1000000 - 400000 - 50000
#guard (attachmentAmountCents {claimedIndebtednessCents := 1000000, securityInterestValueCents := 400000, securityDecreaseCents := 50000} == 550000)

-- reductions exceed claim (P04 P05): not below zero
#guard (attachmentAmountCents {claimedIndebtednessCents := 100000, unsatisfiedJudgmentCents := 150000} == 0)

-- reductions equal claim (P04 P05): exact offset
#guard (attachmentAmountCents {claimedIndebtednessCents := 100000, unsatisfiedJudgmentCents := 100000} == 0)

-- reductions one cent under claim (P04 P05): 100000 - 99999
#guard (attachmentAmountCents {claimedIndebtednessCents := 100000, unsatisfiedJudgmentCents := 99999} == 1)

-- all items combined (P01-P08): 1100000 - (100000+200000+50000+300000+25000=675000)
#guard (attachmentAmountCents {claimedIndebtednessCents := 1000000, additionalCourtAmountCents := 100000, unsatisfiedJudgmentCents := 100000, crossComplaintCents := 200000, crossComplaintAttachable := true, defenseClaimCents := 50000, defenseClaimAttachable := true, securityInterestValueCents := 300000, securityDecreaseCents := 25000} == 425000)

-- combined with non-attachable cross (P01-P08): 1100000 - 475000
#guard (attachmentAmountCents {claimedIndebtednessCents := 1000000, additionalCourtAmountCents := 100000, unsatisfiedJudgmentCents := 100000, crossComplaintCents := 200000, crossComplaintAttachable := false, defenseClaimCents := 50000, defenseClaimAttachable := true, securityInterestValueCents := 300000, securityDecreaseCents := 25000} == 625000)

-- court addition offsets reduction (P03 P04 P05): reduction applies to whole (a) sum: 150000 - 120000
#guard (attachmentAmountCents {claimedIndebtednessCents := 100000, additionalCourtAmountCents := 50000, unsatisfiedJudgmentCents := 120000} == 30000)

end CaliforniaLaw.CCP.S483_015
