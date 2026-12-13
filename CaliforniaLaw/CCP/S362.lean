/-!
# Code of Civil Procedure § 362

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** This Title does not extend to actions already commenced, nor to cases where the time prescribed in any existing statute for acquiring a right or barring a remedy has fully run, but the laws now in force are applicable to such actions and cases, and are repealed subject to the provisions of this section.
-/

/-!
## Points a checker marked as unclear or missing

- The code does not output which law governs excluded actions (the laws then in force). It only reports whether the Title applies.
-/

namespace CaliforniaLaw.CCP.S362

/-- One action or case and the Title that took effect with this section. -/
structure Case where
  /-- The action was already commenced before the Title took effect (P01). -/
  actionCommencedBeforeTitleEffective : Bool := false
  /-- The time prescribed in an existing statute for acquiring a right or barring a remedy had
      fully run before the Title took effect (P01). -/
  priorTimeFullyRunBeforeTitleEffective : Bool := false
  deriving DecidableEq, Repr

/-- True if the Title extends to (governs) this action or case; false if it is excluded because the
    action was already commenced or the prior time had fully run (P01). It does NOT say which old
    laws then apply or what the Title requires. -/
/- P01: "This Title does not extend to actions already commenced, nor to cases where the time
   prescribed in any existing statute for acquiring a right or barring a remedy has fully run".
   Either exclusion alone removes the action from the Title ("nor"), so the Title applies only when
   neither holds. -/
def titleApplies (c : Case) : Bool :=
  !c.actionCommencedBeforeTitleEffective && !c.priorTimeFullyRunBeforeTitleEffective

#guard titleApplies {} = true
#guard titleApplies { actionCommencedBeforeTitleEffective := true } = false
#guard titleApplies { priorTimeFullyRunBeforeTitleEffective := true } = false
#guard titleApplies { actionCommencedBeforeTitleEffective := true, priorTimeFullyRunBeforeTitleEffective := true } = false
#guard titleApplies { actionCommencedBeforeTitleEffective := false, priorTimeFullyRunBeforeTitleEffective := false } = true
#guard titleApplies { actionCommencedBeforeTitleEffective := false, priorTimeFullyRunBeforeTitleEffective := true } = false
#guard titleApplies { actionCommencedBeforeTitleEffective := true, priorTimeFullyRunBeforeTitleEffective := false } = false
#guard (titleApplies { priorTimeFullyRunBeforeTitleEffective := false }) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- new action, no time run (P01): neither exclusion
#guard (titleApplies {actionCommencedBeforeTitleEffective := false, priorTimeFullyRunBeforeTitleEffective := false} == true)

-- default case (P01): neither exclusion
#guard (titleApplies {} == true)

-- action already commenced (P01): does not extend to actions already commenced
#guard (titleApplies {actionCommencedBeforeTitleEffective := true, priorTimeFullyRunBeforeTitleEffective := false} == false)

-- action already commenced, other field omitted (P01): does not extend to actions already commenced
#guard (titleApplies {actionCommencedBeforeTitleEffective := true} == false)

-- time fully run (P01): does not extend to cases where time has fully run
#guard (titleApplies {actionCommencedBeforeTitleEffective := false, priorTimeFullyRunBeforeTitleEffective := true} == false)

-- time fully run, other field omitted (P01): does not extend to cases where time has fully run
#guard (titleApplies {priorTimeFullyRunBeforeTitleEffective := true} == false)

-- both exclusions (P01): either excludes
#guard (titleApplies {actionCommencedBeforeTitleEffective := true, priorTimeFullyRunBeforeTitleEffective := true} == false)

-- commenced vs not commenced differ (P01): commencement alone changes the result when time has not run
#guard (titleApplies {actionCommencedBeforeTitleEffective := true} != titleApplies {actionCommencedBeforeTitleEffective := false})

-- time run vs not run differ (P01): running of time alone changes the result when no action commenced
#guard (titleApplies {priorTimeFullyRunBeforeTitleEffective := true} != titleApplies {priorTimeFullyRunBeforeTitleEffective := false})

-- both vs commenced only same (P01): both excluded
#guard (titleApplies {actionCommencedBeforeTitleEffective := true, priorTimeFullyRunBeforeTitleEffective := true} == titleApplies {actionCommencedBeforeTitleEffective := true})

-- both vs time-run only same (P01): both excluded
#guard (titleApplies {actionCommencedBeforeTitleEffective := true, priorTimeFullyRunBeforeTitleEffective := true} == titleApplies {priorTimeFullyRunBeforeTitleEffective := true})

-- applies only when neither (P01): new case covered, commenced case not
#guard (decide (titleApplies {} = true ∧ titleApplies {actionCommencedBeforeTitleEffective := true} = false))

end CaliforniaLaw.CCP.S362
