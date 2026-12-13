/-!
# Code of Civil Procedure § 484.010

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** Upon the filing of the complaint or at any time thereafter, the plaintiff may apply pursuant to this article for a right to attach order and a writ of attachment by filing an application for the order and writ with the court in which the action is brought.
-/

/-!
## Choices made where the text is open

- "Pursuant to this article" refers to other sections not given here, so other conditions on applying are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- There is no fact for whether the applicant is the plaintiff, or whether the application covers both the order and the writ. Other requirements of the article are outside this section.
-/

namespace CaliforniaLaw.CCP.S484_010

/-- Facts for applying for a right to attach order and writ of attachment (CCP 484.010). -/
structure Case where
  /-- True if the complaint has been filed (P01: "upon the filing of the complaint or at any time thereafter"). -/
  complaintFiled : Bool := false
  /-- True if the application is filed with the court in which the action is brought (P01). -/
  filedInCourtOfAction : Bool := false
  deriving DecidableEq, Repr

/-- True if the plaintiff may apply now under this section. Does NOT cover whether the order or writ is granted. -/
-- Law (P01): "Upon the filing of the complaint or at any time thereafter, the plaintiff may apply ... by filing an
-- application for the order and writ with the court in which the action is brought."
def mayApply (c : Case) : Bool :=
  c.complaintFiled && c.filedInCourtOfAction

#guard mayApply {} = false
#guard mayApply { complaintFiled := true } = false
#guard mayApply { filedInCourtOfAction := true } = false
#guard mayApply { complaintFiled := true, filedInCourtOfAction := true } = true
#guard mayApply { complaintFiled := false, filedInCourtOfAction := false } = false
#guard mayApply { complaintFiled := true, filedInCourtOfAction := false } = false
#guard mayApply { complaintFiled := false, filedInCourtOfAction := true } = false
#guard mayApply { filedInCourtOfAction := true, complaintFiled := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- filed complaint, proper court (P01): after complaint, with the court of the action
#guard (mayApply {complaintFiled := true, filedInCourtOfAction := true} == true)

-- no complaint yet (P01): only upon filing of complaint or thereafter
#guard (mayApply {complaintFiled := false, filedInCourtOfAction := true} == false)

-- wrong court (P01): must file with court in which action is brought
#guard (mayApply {complaintFiled := true, filedInCourtOfAction := false} == false)

-- neither (P01): both conditions fail
#guard (mayApply {complaintFiled := false, filedInCourtOfAction := false} == false)

-- defaults (P01): no complaint filed
#guard (mayApply {} == false)

-- filed complaint, proper court (decide) (P01): same as first case
#guard (decide (mayApply {complaintFiled := true, filedInCourtOfAction := true} = true))

-- no complaint (negation) (P01): before complaint not allowed
#guard (!mayApply {complaintFiled := false, filedInCourtOfAction := true})

-- wrong court (negation) (P01): wrong court
#guard (!mayApply {complaintFiled := true, filedInCourtOfAction := false})

-- only complaint flag set (P01): court of action not used
#guard (mayApply {complaintFiled := true} == false)

-- only court flag set (P01): complaint not filed
#guard (mayApply {filedInCourtOfAction := true} == false)

-- neither (decide) (P01): both fail
#guard (decide (mayApply {complaintFiled := false, filedInCourtOfAction := false} = false))

-- proper filing (bare) (P01): 'at any time thereafter' allowed
#guard (mayApply {complaintFiled := true, filedInCourtOfAction := true})

end CaliforniaLaw.CCP.S484_010
