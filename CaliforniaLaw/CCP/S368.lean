/-!
# Code of Civil Procedure § 368

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** In the case of an assignment of a thing in action, the action by the assignee is without prejudice to any set-off, or other defense existing at the time of, or before, notice of the assignment; but this section does not apply to a negotiable promissory note or bill of exchange, transferred in good faith, and upon good consideration, before maturity.
-/

/-!
## Choices made where the text is open

- "This section does not apply" to a qualifying negotiable note or bill: the section then says nothing about defenses, so the rule returns 0 (no defense granted by this section). Other law may still allow defenses against a holder.
- "Transferred in good faith, and upon good consideration, before maturity" is read as all three being required for the exception.
- "Existing at the time of, or before, notice" is read as a defense that arose on or before the notice; a defense arising later returns 0.
-/

/-!
## Points a checker marked as unclear or missing

- when the exception applies the code returns 0 ('this section gives no defense'). The section only says it 'does not apply'; whether the defense survives by other law is outside it. The output doc limits itself to this section, so this is a fair reading.
-/

namespace CaliforniaLaw.CCP.S368

/-- Facts about an action by an assignee of a thing in action (CCP 368). -/
structure Case where
  /-- The instrument assigned is a negotiable promissory note or bill of exchange (P01). -/
  isNegotiableNoteOrBill : Bool := false
  /-- It was transferred in good faith (P01). -/
  transferredInGoodFaith : Bool := false
  /-- It was transferred upon good consideration (P01). -/
  transferredForGoodConsideration : Bool := false
  /-- It was transferred before maturity (P01). -/
  transferredBeforeMaturity : Bool := false
  /-- The set-off or other defense existed at the time of, or before, notice of the assignment (P01). -/
  defenseExistedAtOrBeforeNotice : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the defendant may assert the set-off or defense against the assignee; 0 if not. Does NOT cover whether the defense succeeds. (P01) -/
-- "In the case of an assignment of a thing in action, the action by the assignee is without
-- prejudice to any set-off, or other defense existing at the time of, or before, notice of the
-- assignment; but this section does not apply to a negotiable promissory note or bill of
-- exchange, transferred in good faith, and upon good consideration, before maturity."
-- Plain reading: the exception needs all of: negotiable note/bill, good faith, good
-- consideration, before maturity. When it applies, this section gives no defense (0).
def defenseAvailableAgainstAssignee (c : Case) : Nat :=
  let exempt := c.isNegotiableNoteOrBill && c.transferredInGoodFaith &&
    c.transferredForGoodConsideration && c.transferredBeforeMaturity
  if c.defenseExistedAtOrBeforeNotice && !exempt then 1 else 0

#guard defenseAvailableAgainstAssignee ({} : Case) == 0
#guard defenseAvailableAgainstAssignee ({ defenseExistedAtOrBeforeNotice := true } : Case) == 1
#guard defenseAvailableAgainstAssignee ({ defenseExistedAtOrBeforeNotice := true, isNegotiableNoteOrBill := true, transferredInGoodFaith := true, transferredForGoodConsideration := true, transferredBeforeMaturity := true } : Case) == 0
#guard defenseAvailableAgainstAssignee ({ defenseExistedAtOrBeforeNotice := true, isNegotiableNoteOrBill := true, transferredInGoodFaith := false, transferredForGoodConsideration := true, transferredBeforeMaturity := true } : Case) == 1
#guard defenseAvailableAgainstAssignee ({ defenseExistedAtOrBeforeNotice := true, isNegotiableNoteOrBill := true, transferredInGoodFaith := true, transferredForGoodConsideration := false, transferredBeforeMaturity := true } : Case) == 1
#guard defenseAvailableAgainstAssignee ({ defenseExistedAtOrBeforeNotice := true, isNegotiableNoteOrBill := true, transferredInGoodFaith := true, transferredForGoodConsideration := true, transferredBeforeMaturity := false } : Case) == 1
#guard defenseAvailableAgainstAssignee ({ defenseExistedAtOrBeforeNotice := true, transferredInGoodFaith := true, transferredForGoodConsideration := true, transferredBeforeMaturity := true } : Case) == 1
#guard defenseAvailableAgainstAssignee ({ isNegotiableNoteOrBill := true, transferredInGoodFaith := true, transferredForGoodConsideration := true, transferredBeforeMaturity := true } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary assignment, defense before notice (P01): without prejudice to defenses existing before notice
#guard (defenseAvailableAgainstAssignee {defenseExistedAtOrBeforeNotice := true} == 1)

-- holder-type negotiable note (P01): section does not apply to such a note
#guard (defenseAvailableAgainstAssignee {defenseExistedAtOrBeforeNotice := true, isNegotiableNoteOrBill := true, transferredInGoodFaith := true, transferredForGoodConsideration := true, transferredBeforeMaturity := true} == 0)

-- negotiable, no good faith (P01): exception requires good faith
#guard (defenseAvailableAgainstAssignee {defenseExistedAtOrBeforeNotice := true, isNegotiableNoteOrBill := true, transferredForGoodConsideration := true, transferredBeforeMaturity := true} == 1)

-- negotiable, no good consideration (P01): exception requires good consideration
#guard (defenseAvailableAgainstAssignee {defenseExistedAtOrBeforeNotice := true, isNegotiableNoteOrBill := true, transferredInGoodFaith := true, transferredBeforeMaturity := true} == 1)

-- negotiable, after maturity (P01): exception requires transfer before maturity
#guard (defenseAvailableAgainstAssignee {defenseExistedAtOrBeforeNotice := true, isNegotiableNoteOrBill := true, transferredInGoodFaith := true, transferredForGoodConsideration := true} == 1)

-- non-negotiable, all transfer conditions met (P01): exception only for negotiable note or bill
#guard (defenseAvailableAgainstAssignee {defenseExistedAtOrBeforeNotice := true, transferredInGoodFaith := true, transferredForGoodConsideration := true, transferredBeforeMaturity := true} == 1)

-- negotiable only (P01): no good faith, consideration or before maturity
#guard (defenseAvailableAgainstAssignee {defenseExistedAtOrBeforeNotice := true, isNegotiableNoteOrBill := true} == 1)

-- negotiable, good faith only (P01): missing consideration and maturity
#guard (defenseAvailableAgainstAssignee {defenseExistedAtOrBeforeNotice := true, isNegotiableNoteOrBill := true, transferredInGoodFaith := true} == 1)

-- defense arose after notice (P01): only defenses existing at or before notice preserved
#guard (defenseAvailableAgainstAssignee {defenseExistedAtOrBeforeNotice := false} == 0)

-- after notice, exempt note (P01): neither preserved nor applicable
#guard (defenseAvailableAgainstAssignee {isNegotiableNoteOrBill := true, transferredInGoodFaith := true, transferredForGoodConsideration := true, transferredBeforeMaturity := true} == 0)

-- after notice, negotiable after maturity (P01): defense did not exist at or before notice
#guard (defenseAvailableAgainstAssignee {isNegotiableNoteOrBill := true, transferredInGoodFaith := true, transferredForGoodConsideration := true} == 0)

-- defaults (P01): no pre-notice defense
#guard (defenseAvailableAgainstAssignee {} == 0)

end CaliforniaLaw.CCP.S368
