/-!
# Code of Civil Procedure § 484.310

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** At any time after a right to attach order has been issued under Article 1 (commencing with Section 484.010) or after the court has found pursuant to Section 485.240 that the plaintiff is entitled to a right to attach order, the plaintiff may apply for a writ of attachment under this article by filing an application with the court in which the action is brought.
-/

namespace CaliforniaLaw.CCP.S484_310

structure Case where
  /-- A right to attach order has been issued under Article 1 (commencing with Section 484.010) (P01). -/
  rightToAttachOrderIssued : Bool := false
  /-- The court has found under Section 485.240 that the plaintiff is entitled to a right to attach order (P01). -/
  courtFoundEntitledUnder485_240 : Bool := false
  /-- The plaintiff files the application with the court in which the action is brought (P01). -/
  filedInCourtOfAction : Bool := true
  deriving DecidableEq, Repr

/-- True if the plaintiff may apply for a writ of attachment under this article by filing now. Does not cover whether the writ is granted. -/
/- P01: "At any time after a right to attach order has been issued under Article 1 ... or after the court has found pursuant to Section 485.240 that the plaintiff is entitled to a right to attach order, the plaintiff may apply for a writ of attachment under this article by filing an application with the court in which the action is brought."
   Either trigger suffices ("or"); the filing must be in the court of the action ("and"). -/
def mayApplyForWrit (c : Case) : Bool :=
  (c.rightToAttachOrderIssued || c.courtFoundEntitledUnder485_240) && c.filedInCourtOfAction

#guard mayApplyForWrit {} = false
#guard mayApplyForWrit { rightToAttachOrderIssued := true } = true
#guard mayApplyForWrit { courtFoundEntitledUnder485_240 := true } = true
#guard mayApplyForWrit { rightToAttachOrderIssued := true, courtFoundEntitledUnder485_240 := true } = true
#guard mayApplyForWrit { rightToAttachOrderIssued := true, filedInCourtOfAction := false } = false
#guard mayApplyForWrit { courtFoundEntitledUnder485_240 := true, filedInCourtOfAction := false } = false
#guard mayApplyForWrit { filedInCourtOfAction := true } = false
#guard mayApplyForWrit { filedInCourtOfAction := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- order issued (P01): applies any time after the order issued
#guard (mayApplyForWrit {rightToAttachOrderIssued := true} == true)

-- court found entitled under 485.240 (P01): the other way in
#guard (mayApplyForWrit {courtFoundEntitledUnder485_240 := true} == true)

-- both (P01): either condition is enough
#guard (mayApplyForWrit {rightToAttachOrderIssued := true, courtFoundEntitledUnder485_240 := true} == true)

-- neither (P01): no order and no finding
#guard (mayApplyForWrit {rightToAttachOrderIssued := false, courtFoundEntitledUnder485_240 := false} == false)

-- default (P01): no order and no finding
#guard (mayApplyForWrit {} == false)

-- order but wrong court (P01): must file with the court in which the action is brought
#guard (mayApplyForWrit {rightToAttachOrderIssued := true, filedInCourtOfAction := false} == false)

-- finding but wrong court (P01): must file with the court in which the action is brought
#guard (mayApplyForWrit {courtFoundEntitledUnder485_240 := true, filedInCourtOfAction := false} == false)

-- both but wrong court (P01): wrong court
#guard (mayApplyForWrit {rightToAttachOrderIssued := true, courtFoundEntitledUnder485_240 := true, filedInCourtOfAction := false} == false)

-- neither, wrong court (P01): nothing is satisfied
#guard (mayApplyForWrit {filedInCourtOfAction := false} == false)

-- order, right court, stated explicitly (P01): an order was issued and the right court was used
#guard (mayApplyForWrit {rightToAttachOrderIssued := true, courtFoundEntitledUnder485_240 := false, filedInCourtOfAction := true} == true)

-- finding, right court, stated explicitly (P01): found entitled, right court
#guard (mayApplyForWrit {rightToAttachOrderIssued := false, courtFoundEntitledUnder485_240 := true, filedInCourtOfAction := true} == true)

-- right court alone not enough (P01): needs an order or a finding
#guard (mayApplyForWrit {filedInCourtOfAction := true} == false)

end CaliforniaLaw.CCP.S484_310
