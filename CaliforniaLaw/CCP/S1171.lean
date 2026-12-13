/-!
# Code of Civil Procedure § 1171

Status: **passed**

## The law

Stats. 1998, Ch. 931, Sec. 120 (SB 2139, 1997-98 session). In force from 1998-09-28.

**P01** Whenever an issue of fact is presented by the pleadings, it must be tried by a jury, unless such jury be waived as in other cases.

**P02** The jury shall be formed in the same manner as other trial juries in an action of the same jurisdictional classification in the Court in which the action is pending.
-/

namespace CaliforniaLaw.CCP.S1171

/-- A civil action's pleadings state. -/
structure Case where
  /-- The pleadings present an issue of fact (P01). -/
  issueOfFactPresented : Bool := false
  /-- Jury trial has been waived as in other cases (P01). -/
  juryWaived : Bool := false
  deriving DecidableEq, Repr

/-- Whether the issue of fact must be tried by a jury. Does NOT cover how the jury is formed (P02). -/
/- "Whenever an issue of fact is presented by the pleadings, it must be tried by a jury, unless such jury be waived as in other cases." -/
def mustBeTriedByJury (c : Case) : Bool :=
  c.issueOfFactPresented && !c.juryWaived

-- Tests
#guard mustBeTriedByJury { issueOfFactPresented := true } == true
#guard mustBeTriedByJury { issueOfFactPresented := true, juryWaived := true } == false
#guard mustBeTriedByJury { issueOfFactPresented := false } == false
#guard mustBeTriedByJury { issueOfFactPresented := false, juryWaived := true } == false
#guard mustBeTriedByJury {} == false
#guard mustBeTriedByJury { juryWaived := true } == false
#guard mustBeTriedByJury { issueOfFactPresented := true, juryWaived := false } == true
#guard mustBeTriedByJury { issueOfFactPresented := true, juryWaived := true } != true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- issue of fact, not waived (P01): must be tried by a jury
#guard (mustBeTriedByJury { issueOfFactPresented := true, juryWaived := false } == true)

-- issue of fact, waived (P01): jury waived
#guard (mustBeTriedByJury { issueOfFactPresented := true, juryWaived := true } == false)

-- no issue of fact (P01): no issue of fact to try
#guard (mustBeTriedByJury { issueOfFactPresented := false, juryWaived := false } == false)

-- no issue of fact, waived (P01): no issue and waived
#guard (mustBeTriedByJury { issueOfFactPresented := false, juryWaived := true } == false)

-- default case (P01): no issue of fact presented
#guard (mustBeTriedByJury {} == false)

-- issue only set (P01): waiver defaults to false
#guard (mustBeTriedByJury { issueOfFactPresented := true } == true)

-- waiver only set (P01): no issue of fact
#guard (mustBeTriedByJury { juryWaived := true } == false)

-- issue not waived, decide form (P01): jury required
#guard (decide (mustBeTriedByJury { issueOfFactPresented := true, juryWaived := false } = true))

-- issue waived, decide form (P01): waived as in other cases
#guard (decide (mustBeTriedByJury { issueOfFactPresented := true, juryWaived := true } = false))

-- no issue, decide form (P01): nothing to try
#guard (decide (mustBeTriedByJury { issueOfFactPresented := false } = false))

-- waiver flips result (P01): waiver removes jury requirement
#guard (mustBeTriedByJury { issueOfFactPresented := true, juryWaived := false } != mustBeTriedByJury { issueOfFactPresented := true, juryWaived := true })

-- issue presence flips result (P01): only an issue of fact requires a jury
#guard (mustBeTriedByJury { issueOfFactPresented := true } != mustBeTriedByJury { issueOfFactPresented := false })

end CaliforniaLaw.CCP.S1171
