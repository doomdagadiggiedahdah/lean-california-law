/-!
# Code of Civil Procedure § 485.540

Status: **passed**

## The law

Stats. 1976, Ch. 437. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** The court shall examine the application and supporting affidavit and shall order a writ of attachment to be issued upon the filing of an undertaking as provided by Sections 489.210 and 489.220, if it finds all of the following:

**P02** (a) A right to attach order has been issued in the action pursuant to Article 2 (commencing with Section 485.210).

**P03** (b) The affidavit accompanying the application shows that the property sought to be attached, or the portion thereof to be specified in the writ, is not exempt from attachment.

**P04** (c) The plaintiff will suffer great or irreparable injury (within the meaning of Section 485.010) if issuance of the writ of attachment is delayed until the matter can be heard on notice.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says the court 'shall order a writ of attachment to be issued upon the filing of an undertaking'. This can mean the court orders a writ that issues once the undertaking is filed, so the order does not need the filing first. The code requires undertakingFiled before returning true. That is a fair reading if the output means 'the writ issues'.
-/

namespace CaliforniaLaw.CCP.S485_540

/-- An application for a writ of attachment (CCP 485.540). -/
structure Case where
  /-- A right to attach order has been issued in the action under Article 2 (Section 485.210 ff.) (P02). -/
  rightToAttachOrderIssued : Bool := false
  /-- The accompanying affidavit shows the property to be attached (or the portion specified in the writ) is not exempt from attachment (P03). -/
  affidavitShowsNotExempt : Bool := false
  /-- The court finds the plaintiff will suffer great or irreparable injury (Section 485.010) if issuance is delayed until a noticed hearing; one yes/no left to the court (P04). -/
  greatOrIrreparableInjuryIfDelayed : Bool := false
  /-- An undertaking as provided by Sections 489.210 and 489.220 has been filed (P01). -/
  undertakingFiled : Bool := false
  deriving DecidableEq, Repr

-- "The court shall ... order a writ of attachment to be issued upon the filing of an undertaking ..., if it finds all of the following:
-- (a) A right to attach order has been issued ... (b) The affidavit ... shows that the property ... is not exempt ...
-- (c) The plaintiff will suffer great or irreparable injury ..."
/-- Whether the court shall order the writ of attachment issued (true when all three findings are made and the undertaking is filed). Does NOT cover the undertaking amount. -/
def mustIssueWrit (c : Case) : Bool :=
  c.rightToAttachOrderIssued && c.affidavitShowsNotExempt && c.greatOrIrreparableInjuryIfDelayed && c.undertakingFiled

#guard mustIssueWrit { rightToAttachOrderIssued := true, affidavitShowsNotExempt := true, greatOrIrreparableInjuryIfDelayed := true, undertakingFiled := true } == true
#guard mustIssueWrit { rightToAttachOrderIssued := false, affidavitShowsNotExempt := true, greatOrIrreparableInjuryIfDelayed := true, undertakingFiled := true } == false
#guard mustIssueWrit { rightToAttachOrderIssued := true, affidavitShowsNotExempt := false, greatOrIrreparableInjuryIfDelayed := true, undertakingFiled := true } == false
#guard mustIssueWrit { rightToAttachOrderIssued := true, affidavitShowsNotExempt := true, greatOrIrreparableInjuryIfDelayed := false, undertakingFiled := true } == false
#guard mustIssueWrit { rightToAttachOrderIssued := true, affidavitShowsNotExempt := true, greatOrIrreparableInjuryIfDelayed := true, undertakingFiled := false } == false
#guard mustIssueWrit {} == false
#guard mustIssueWrit { undertakingFiled := true } == false
#guard mustIssueWrit { rightToAttachOrderIssued := true, affidavitShowsNotExempt := true, greatOrIrreparableInjuryIfDelayed := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all findings and undertaking (P01 P02 P03 P04): all conditions met
#guard (mustIssueWrit {rightToAttachOrderIssued := true, affidavitShowsNotExempt := true, greatOrIrreparableInjuryIfDelayed := true, undertakingFiled := true} == true)

-- no right to attach order (P02): finding (a) missing
#guard (mustIssueWrit {rightToAttachOrderIssued := false, affidavitShowsNotExempt := true, greatOrIrreparableInjuryIfDelayed := true, undertakingFiled := true} == false)

-- affidavit does not show not exempt (P03): finding (b) missing
#guard (mustIssueWrit {rightToAttachOrderIssued := true, affidavitShowsNotExempt := false, greatOrIrreparableInjuryIfDelayed := true, undertakingFiled := true} == false)

-- no great or irreparable injury (P04): finding (c) missing
#guard (mustIssueWrit {rightToAttachOrderIssued := true, affidavitShowsNotExempt := true, greatOrIrreparableInjuryIfDelayed := false, undertakingFiled := true} == false)

-- no undertaking (P01): writ issues upon filing of undertaking
#guard (mustIssueWrit {rightToAttachOrderIssued := true, affidavitShowsNotExempt := true, greatOrIrreparableInjuryIfDelayed := true, undertakingFiled := false} == false)

-- nothing (P01): no findings
#guard (mustIssueWrit {} == false)

-- only undertaking (P01): findings missing
#guard (mustIssueWrit {undertakingFiled := true} == false)

-- findings but neither order nor undertaking (P01 P02): two conditions missing
#guard (mustIssueWrit {affidavitShowsNotExempt := true, greatOrIrreparableInjuryIfDelayed := true} == false)

-- only order and affidavit (P02 P03 P04): injury and undertaking missing
#guard (mustIssueWrit {rightToAttachOrderIssued := true, affidavitShowsNotExempt := true} == false)

-- three findings no undertaking (P01): undertaking required
#guard (mustIssueWrit {rightToAttachOrderIssued := true, affidavitShowsNotExempt := true, greatOrIrreparableInjuryIfDelayed := true} == false)

-- order, injury, undertaking only (P03): non-exempt showing missing
#guard (mustIssueWrit {rightToAttachOrderIssued := true, greatOrIrreparableInjuryIfDelayed := true, undertakingFiled := true} == false)

-- affidavit, injury, undertaking only (P02): right to attach order missing
#guard (mustIssueWrit {affidavitShowsNotExempt := true, greatOrIrreparableInjuryIfDelayed := true, undertakingFiled := true} == false)

end CaliforniaLaw.CCP.S485_540
