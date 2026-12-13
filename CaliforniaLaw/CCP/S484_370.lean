/-!
# Code of Civil Procedure § 484.370

Status: **passed**

## The law

Stats. 1976, Ch. 437. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** The hearing shall be conducted in the manner prescribed in Section 484.090 and the court shall order a writ of attachment to be issued upon the filing of an undertaking as provided by Sections 489.210 and 489.220, if it finds both of the following:

**P02** (a) A right to attach order has been issued in the action pursuant to Article 1 (commencing with Section 484.010) or the court has found pursuant to Section 485.240 that the plaintiff is entitled to a right to attach order.

**P03** (b) The defendant has failed to prove that the property sought to be
attached, or the portion thereof to be described in the writ, is exempt from attachment.
-/

/-!
## Choices made where the text is open

- P01: "shall order a writ ... to be issued upon the filing of an undertaking" could mean the order is made at once and issues later on filing, or that no order is made until filing. I modelled noWrit until an undertaking is filed.
- P03: if the defendant proves part of the property exempt, I model a writ for the rest; the section does not say this expressly ("or the portion thereof to be described in the writ").
- P03: the burden is on the defendant; if the defendant offers no proof, the writ covers all property sought.
- P01: the amount or sufficiency of the undertaking is left to Sections 489.210 and 489.220 and is only a yes/no fact here.
- (a) and (b) met but no undertaking filed: "shall order a writ to be issued upon the filing of an undertaking" may mean the court still orders the writ (to issue when filed) or that no writ is ordered.
-/

/-!
## Points a checker marked as unclear or missing

- the code makes the undertaking a condition for ordering the writ. The text could also be read as: the court orders the writ, and it issues once the undertaking is filed. Either reading is fair.
-/

namespace CaliforniaLaw.CCP.S484_370

/-- Result of the hearing on issuing a writ of attachment (P01). -/
inductive WritOutcome where
  /-- The court orders no writ. -/
  | noWrit
  /-- The court orders a writ for all the property sought. -/
  | writForAll
  /-- The court orders a writ only for the portion not proved exempt. -/
  | writForNonExemptPortion
  deriving DecidableEq, Repr

/-- Facts at a hearing on a writ of attachment (P01-P03). -/
structure Case where
  /-- A right to attach order has been issued in the action under Article 1 (commencing with Section 484.010) (P02). -/
  rightToAttachOrderIssued : Bool := false
  /-- The court has found under Section 485.240 that the plaintiff is entitled to a right to attach order (P02). -/
  courtFoundEntitledUnder485_240 : Bool := false
  /-- The defendant proved that all the property sought to be attached is exempt (P03). -/
  defendantProvedAllExempt : Bool := false
  /-- The defendant proved that a portion of the property is exempt (P03). -/
  defendantProvedPortionExempt : Bool := false
  /-- The plaintiff filed an undertaking as provided by Sections 489.210 and 489.220 (P01). -/
  undertakingFiled : Bool := false
  deriving DecidableEq, Repr

/-- What the court shall order about the writ (P01-P03). Does not cover the hearing procedure of Section 484.090. -/
/- P01: "...the court shall order a writ of attachment to be issued upon the filing of an undertaking as provided by
   Sections 489.210 and 489.220, if it finds both of the following:"
   P02: "(a) A right to attach order has been issued in the action pursuant to Article 1 ... or the court has found
   pursuant to Section 485.240 that the plaintiff is entitled to a right to attach order."
   P03: "(b) The defendant has failed to prove that the property sought to be attached, or the portion thereof to be
   described in the writ, is exempt from attachment."
   Both findings are needed; (a) is satisfied by either alternative. Plainest reading: the writ is ordered only once the
   undertaking is filed. If the defendant proved only a portion exempt, the writ describes the rest. -/
def writOutcome (c : Case) : WritOutcome :=
  if (c.rightToAttachOrderIssued || c.courtFoundEntitledUnder485_240)
      && c.undertakingFiled && !c.defendantProvedAllExempt then
    if c.defendantProvedPortionExempt then WritOutcome.writForNonExemptPortion else WritOutcome.writForAll
  else WritOutcome.noWrit

#guard writOutcome {} == WritOutcome.noWrit
#guard writOutcome { rightToAttachOrderIssued := true, undertakingFiled := true } == WritOutcome.writForAll
#guard writOutcome { courtFoundEntitledUnder485_240 := true, undertakingFiled := true } == WritOutcome.writForAll
#guard writOutcome { rightToAttachOrderIssued := true } == WritOutcome.noWrit
#guard writOutcome { undertakingFiled := true } == WritOutcome.noWrit
#guard writOutcome { rightToAttachOrderIssued := true, undertakingFiled := true, defendantProvedAllExempt := true } == WritOutcome.noWrit
#guard writOutcome { rightToAttachOrderIssued := true, undertakingFiled := true, defendantProvedPortionExempt := true } == WritOutcome.writForNonExemptPortion
#guard writOutcome { rightToAttachOrderIssued := true, undertakingFiled := true, defendantProvedAllExempt := true, defendantProvedPortionExempt := true } == WritOutcome.noWrit

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing shown (P01 P02): no right to attach order
#guard (writOutcome {} == WritOutcome.noWrit)

-- order issued, undertaking, no exemption (P01 P02 P03): both findings
#guard (writOutcome {rightToAttachOrderIssued := true, undertakingFiled := true} == WritOutcome.writForAll)

-- 485.240 finding, undertaking (P01 P02 P03): alternative in (a)
#guard (writOutcome {courtFoundEntitledUnder485_240 := true, undertakingFiled := true} == WritOutcome.writForAll)

-- both (a) routes (P02): (a) met
#guard (writOutcome {rightToAttachOrderIssued := true, courtFoundEntitledUnder485_240 := true, undertakingFiled := true} == WritOutcome.writForAll)

-- no (a), undertaking filed (P02): (a) fails
#guard (writOutcome {undertakingFiled := true} == WritOutcome.noWrit)

-- no (a), portion exempt (P02 P03): (a) fails
#guard (writOutcome {undertakingFiled := true, defendantProvedPortionExempt := true} == WritOutcome.noWrit)

-- all exempt (P03): (b) fails
#guard (writOutcome {rightToAttachOrderIssued := true, undertakingFiled := true, defendantProvedAllExempt := true} == WritOutcome.noWrit)

-- all exempt, 485.240 (P03): (b) fails
#guard (writOutcome {courtFoundEntitledUnder485_240 := true, undertakingFiled := true, defendantProvedAllExempt := true} == WritOutcome.noWrit)

-- portion exempt (P03): writ for portion not proved exempt
#guard (writOutcome {rightToAttachOrderIssued := true, undertakingFiled := true, defendantProvedPortionExempt := true} == WritOutcome.writForNonExemptPortion)

-- portion exempt, 485.240 (P02 P03): writ for remaining portion
#guard (writOutcome {courtFoundEntitledUnder485_240 := true, undertakingFiled := true, defendantProvedPortionExempt := true} == WritOutcome.writForNonExemptPortion)

-- all and portion exempt (P03): everything exempt
#guard (writOutcome {rightToAttachOrderIssued := true, undertakingFiled := true, defendantProvedAllExempt := true, defendantProvedPortionExempt := true} == WritOutcome.noWrit)

-- no (a), no undertaking (P01 P02): nothing supports a writ
#guard (writOutcome {defendantProvedAllExempt := true} == WritOutcome.noWrit)

end CaliforniaLaw.CCP.S484_370
