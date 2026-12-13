/-!
# Code of Civil Procedure § 377.62

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** (a) An action under Section 377.30 may be joined with an action under Section 377.60 arising out of the same wrongful act or neglect.

**P02** (b) An action under Section 377.60 and an action under Section 377.31 arising out of the same wrongful act or neglect may be consolidated for trial as provided in Section 1048.
-/

/-!
## Points a checker marked as unclear or missing

- The Section 1048 consolidation standards are not modeled; mayConsolidate only gives the threshold permission.
-/

namespace CaliforniaLaw.CCP.S377_62

structure Case where
  /-- The actions arise out of the same wrongful act or neglect (P01, P02). -/
  sameWrongfulAct : Bool := false
  /-- The action is under Section 377.30 (survival action by decedent's successor) (P01). -/
  actionUnder37730 : Bool := false
  /-- The action is under Section 377.60 (wrongful death) (P01, P02). -/
  actionUnder37760 : Bool := false
  /-- The action is under Section 377.31 (commencement of action by personal representative/successor) (P02). -/
  actionUnder37731 : Bool := false
  deriving DecidableEq, Repr

/-- Whether an action under 377.30 may be joined with an action under 377.60 (P01). True only if both exist and arise from the same wrongful act or neglect. Does NOT cover whether the court actually orders it. -/
-- "(a) An action under Section 377.30 may be joined with an action under Section 377.60 arising out of the same wrongful act or neglect."
def mayJoin (c : Case) : Bool :=
  c.sameWrongfulAct && c.actionUnder37730 && c.actionUnder37760

/-- Whether an action under 377.60 and an action under 377.31 may be consolidated for trial under Section 1048 (P02). True only if both exist and arise from the same wrongful act or neglect. Does NOT cover the Section 1048 standards. -/
-- "(b) An action under Section 377.60 and an action under Section 377.31 arising out of the same wrongful act or neglect may be consolidated for trial as provided in Section 1048."
def mayConsolidate (c : Case) : Bool :=
  c.sameWrongfulAct && c.actionUnder37760 && c.actionUnder37731

#guard mayJoin { sameWrongfulAct := true, actionUnder37730 := true, actionUnder37760 := true } == true
#guard mayJoin { actionUnder37730 := true, actionUnder37760 := true } == false
#guard mayJoin { sameWrongfulAct := true, actionUnder37760 := true } == false
#guard mayJoin { sameWrongfulAct := true, actionUnder37730 := true } == false
#guard mayJoin {} == false
#guard mayConsolidate { sameWrongfulAct := true, actionUnder37731 := true, actionUnder37760 := true } == true
#guard mayConsolidate { actionUnder37731 := true, actionUnder37760 := true } == false
#guard mayConsolidate { sameWrongfulAct := true, actionUnder37760 := true } == false
#guard mayConsolidate { sameWrongfulAct := true, actionUnder37731 := true } == false
#guard mayConsolidate { sameWrongfulAct := true, actionUnder37730 := true, actionUnder37760 := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- join: 377.30 and 377.60, same act (P01): may be joined
#guard (mayJoin {sameWrongfulAct := true, actionUnder37730 := true, actionUnder37760 := true} == true)

-- join: different acts (P01): must arise from same wrongful act
#guard (mayJoin {sameWrongfulAct := false, actionUnder37730 := true, actionUnder37760 := true} == false)

-- join: no 377.60 action (P01): needs a 377.60 action
#guard (mayJoin {sameWrongfulAct := true, actionUnder37730 := true, actionUnder37731 := true} == false)

-- join: no 377.30 action (P01): needs a 377.30 action
#guard (mayJoin {sameWrongfulAct := true, actionUnder37760 := true, actionUnder37731 := true} == false)

-- join: all three actions, same act (P01): 377.30 and 377.60 both present
#guard (mayJoin {sameWrongfulAct := true, actionUnder37730 := true, actionUnder37760 := true, actionUnder37731 := true} == true)

-- join: nothing (P01): no actions
#guard (mayJoin {} == false)

-- consolidate: 377.60 and 377.31, same act (P02): may be consolidated for trial
#guard (mayConsolidate {sameWrongfulAct := true, actionUnder37760 := true, actionUnder37731 := true} == true)

-- consolidate: different acts (P02): must arise from same wrongful act
#guard (mayConsolidate {sameWrongfulAct := false, actionUnder37760 := true, actionUnder37731 := true} == false)

-- consolidate: no 377.31 action (P02): needs a 377.31 action
#guard (mayConsolidate {sameWrongfulAct := true, actionUnder37730 := true, actionUnder37760 := true} == false)

-- consolidate: no 377.60 action (P02): needs a 377.60 action
#guard (mayConsolidate {sameWrongfulAct := true, actionUnder37730 := true, actionUnder37731 := true} == false)

-- consolidate: all three, same act (P02): 377.60 and 377.31 both present
#guard (mayConsolidate {sameWrongfulAct := true, actionUnder37730 := true, actionUnder37760 := true, actionUnder37731 := true} == true)

-- consolidate: all three, different acts (P02): not same wrongful act
#guard (mayConsolidate {sameWrongfulAct := false, actionUnder37730 := true, actionUnder37760 := true, actionUnder37731 := true} == false)

end CaliforniaLaw.CCP.S377_62
