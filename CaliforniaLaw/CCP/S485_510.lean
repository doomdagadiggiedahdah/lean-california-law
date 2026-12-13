/-!
# Code of Civil Procedure § 485.510

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** At any time after a right to attach order and writ of attachment have been issued under Article 2 (commencing with Section 485.210), the plaintiff may apply for an additional writ of attachment under this article by filing an application with the court in which the action is brought.
-/

/-!
## Choices made where the text is open

- The section sets no time limit after the first writ ("at any time"); nothing is modelled on that. Whether the first writ must still be in force is not stated; I did not require it.
- The exact day this section came into force is not in the files; it does not change the rule.
-/

/-!
## Points a checker marked as unclear or missing

- The right to attach order and the writ are merged into one flag (orderAndWritIssuedUnderArticle2). A case where only one has been issued has to be entered as false. That gives the right answer, but the two cannot be told apart.
-/

namespace CaliforniaLaw.CCP.S485_510

/-- Facts about a plaintiff seeking an additional writ of attachment (CCP 485.510). -/
structure Case where
  /-- A right to attach order and writ of attachment have already been issued under Article 2 (commencing with Section 485.210) (P01). -/
  orderAndWritIssuedUnderArticle2 : Bool := false
  /-- The plaintiff's application is filed with the court in which the action is brought (P01). -/
  filedInCourtOfAction : Bool := false
  deriving DecidableEq, Repr

/-- True if the plaintiff may apply for an additional writ of attachment under this article (P01). Does NOT cover whether the writ is granted. -/
-- "At any time after a right to attach order and writ of attachment have been issued under
-- Article 2 ..., the plaintiff may apply for an additional writ of attachment under this
-- article by filing an application with the court in which the action is brought."
def mayApplyForAdditionalWrit (c : Case) : Bool :=
  c.orderAndWritIssuedUnderArticle2 && c.filedInCourtOfAction

#guard mayApplyForAdditionalWrit {} == false
#guard mayApplyForAdditionalWrit { orderAndWritIssuedUnderArticle2 := true } == false
#guard mayApplyForAdditionalWrit { filedInCourtOfAction := true } == false
#guard mayApplyForAdditionalWrit { orderAndWritIssuedUnderArticle2 := true, filedInCourtOfAction := true } == true
#guard mayApplyForAdditionalWrit { orderAndWritIssuedUnderArticle2 := false, filedInCourtOfAction := true } == false
#guard mayApplyForAdditionalWrit { orderAndWritIssuedUnderArticle2 := true, filedInCourtOfAction := false } == false
#guard (mayApplyForAdditionalWrit { orderAndWritIssuedUnderArticle2 := true, filedInCourtOfAction := true }) != false
#guard (mayApplyForAdditionalWrit {}) != true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- order and writ issued, filed in court of action (P01): both conditions met
#guard (mayApplyForAdditionalWrit {orderAndWritIssuedUnderArticle2 := true, filedInCourtOfAction := true} == true)

-- not yet issued (P01): only after order and writ issued
#guard (mayApplyForAdditionalWrit {orderAndWritIssuedUnderArticle2 := false, filedInCourtOfAction := true} == false)

-- filed in wrong court (P01): must file with court in which action is brought
#guard (mayApplyForAdditionalWrit {orderAndWritIssuedUnderArticle2 := true, filedInCourtOfAction := false} == false)

-- neither (P01): no condition met
#guard (mayApplyForAdditionalWrit {} == false)

-- both, decide form (P01): both conditions met
#guard (decide (mayApplyForAdditionalWrit {orderAndWritIssuedUnderArticle2 := true, filedInCourtOfAction := true} = true))

-- not issued, decide form (P01): only after order and writ issued
#guard (decide (mayApplyForAdditionalWrit {filedInCourtOfAction := true} = false))

-- wrong court, decide form (P01): wrong court
#guard (decide (mayApplyForAdditionalWrit {orderAndWritIssuedUnderArticle2 := true} = false))

-- neither explicit false (P01): no condition met
#guard (mayApplyForAdditionalWrit {orderAndWritIssuedUnderArticle2 := false, filedInCourtOfAction := false} == false)

-- both, negation form (P01): both conditions met
#guard (!(mayApplyForAdditionalWrit {orderAndWritIssuedUnderArticle2 := true, filedInCourtOfAction := true} == false))

-- not issued, negation form (P01): only after order and writ issued
#guard (!(mayApplyForAdditionalWrit {orderAndWritIssuedUnderArticle2 := false, filedInCourtOfAction := true}))

-- wrong court, negation form (P01): wrong court
#guard (!(mayApplyForAdditionalWrit {orderAndWritIssuedUnderArticle2 := true, filedInCourtOfAction := false}))

-- neither, decide form (P01): no condition met
#guard (decide (mayApplyForAdditionalWrit {orderAndWritIssuedUnderArticle2 := false, filedInCourtOfAction := false} = false))

end CaliforniaLaw.CCP.S485_510
