/-!
# Code of Civil Procedure § 484.520

Status: **passed**

## The law

Stats. 1976, Ch. 437. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** The court shall examine the application and supporting affidavit and shall order a writ of attachment to be issued upon the filing of an undertaking as provided by Sections 489.210 and 489.220, if it finds both of the following:

**P02** (a) A right to attach order has been issued in the action pursuant to Article 1 (commencing with Section 484.010) or the court has found pursuant to Section 485.240 that the plaintiff is entitled to a right to attach order.

**P03** (b) The affidavit accompanying the application shows that the property sought to be attached,
or the portion thereof to be described in the writ, is not exempt from attachment.
-/

/-!
## Points a checker marked as unclear or missing

- the undertaking is one Bool. Whether it meets 489.210/489.220 cannot be expressed separately.
-/

namespace CaliforniaLaw.CCP.S484_520

/-- Facts about an application for a writ of attachment. -/
structure Case where
  /-- P02: a right to attach order has been issued in the action under Article 1 (Section 484.010 et seq.). -/
  rightToAttachOrderIssued : Bool := false
  /-- P02: the court has found under Section 485.240 that the plaintiff is entitled to a right to attach order. -/
  foundEntitledUnder485_240 : Bool := false
  /-- P03: the accompanying affidavit shows the property to be attached (or the portion described in the writ) is not exempt from attachment. -/
  affidavitShowsNotExempt : Bool := false
  /-- P01: the undertaking required by Sections 489.210 and 489.220 has been filed. -/
  undertakingFiled : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court shall order the writ of attachment issued (P01-P03): both findings made and undertaking filed. -/
-- "The court shall ... order a writ of attachment to be issued upon the filing of an
-- undertaking ..., if it finds both of the following: (a) A right to attach order has been
-- issued ... or the court has found pursuant to Section 485.240 that the plaintiff is
-- entitled to a right to attach order. (b) The affidavit ... shows that the property ...
-- is not exempt from attachment."
-- The "or" in (a) joins the two ways of satisfying (a); (a) and (b) are both required.
def mustIssueWrit (c : Case) : Bool :=
  (c.rightToAttachOrderIssued || c.foundEntitledUnder485_240)
    && c.affidavitShowsNotExempt && c.undertakingFiled

#guard mustIssueWrit { rightToAttachOrderIssued := true, affidavitShowsNotExempt := true, undertakingFiled := true } = true
#guard mustIssueWrit { foundEntitledUnder485_240 := true, affidavitShowsNotExempt := true, undertakingFiled := true } = true
#guard mustIssueWrit { rightToAttachOrderIssued := true, foundEntitledUnder485_240 := true, affidavitShowsNotExempt := true, undertakingFiled := true } = true
#guard mustIssueWrit { affidavitShowsNotExempt := true, undertakingFiled := true } = false
#guard mustIssueWrit { rightToAttachOrderIssued := true, undertakingFiled := true } = false
#guard mustIssueWrit { rightToAttachOrderIssued := true, affidavitShowsNotExempt := true } = false
#guard mustIssueWrit {} = false
#guard mustIssueWrit { foundEntitledUnder485_240 := true, undertakingFiled := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- order issued, not exempt, undertaking (P01 P02 P03): all met
#guard (mustIssueWrit { rightToAttachOrderIssued := true, affidavitShowsNotExempt := true, undertakingFiled := true } == true)

-- 485.240 finding, not exempt, undertaking (P01 P02 P03): either alternative in P02
#guard (mustIssueWrit { foundEntitledUnder485_240 := true, affidavitShowsNotExempt := true, undertakingFiled := true } == true)

-- both P02 alternatives (P02): all met
#guard (mustIssueWrit { rightToAttachOrderIssued := true, foundEntitledUnder485_240 := true, affidavitShowsNotExempt := true, undertakingFiled := true } == true)

-- neither P02 alternative (P02): P02 not found
#guard (mustIssueWrit { affidavitShowsNotExempt := true, undertakingFiled := true } == false)

-- order issued, no undertaking (P01): undertaking required
#guard (mustIssueWrit { rightToAttachOrderIssued := true, affidavitShowsNotExempt := true } == false)

-- order issued, affidavit not showing non-exempt (P03): P03 not found
#guard (mustIssueWrit { rightToAttachOrderIssued := true, undertakingFiled := true } == false)

-- nothing (P01): nothing met
#guard (mustIssueWrit { } == false)

-- 485.240 finding, no undertaking (P01): undertaking required
#guard (mustIssueWrit { foundEntitledUnder485_240 := true, affidavitShowsNotExempt := true } == false)

-- 485.240 finding, no non-exempt showing (P03): P03 required
#guard (mustIssueWrit { foundEntitledUnder485_240 := true, undertakingFiled := true } == false)

-- both alternatives, no non-exempt showing (P03): P03 required
#guard (mustIssueWrit { rightToAttachOrderIssued := true, foundEntitledUnder485_240 := true, undertakingFiled := true } == false)

-- both alternatives, no undertaking (P01): undertaking required
#guard (mustIssueWrit { rightToAttachOrderIssued := true, foundEntitledUnder485_240 := true, affidavitShowsNotExempt := true } == false)

-- only undertaking (P01): findings missing
#guard (mustIssueWrit { undertakingFiled := true } == false)

-- only non-exempt showing (P03): P02 and undertaking missing
#guard (mustIssueWrit { affidavitShowsNotExempt := true } == false)

end CaliforniaLaw.CCP.S484_520
