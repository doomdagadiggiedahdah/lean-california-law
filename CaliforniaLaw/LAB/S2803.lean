/-!
# Labor Code § 2803

Status: **passed**

## The law

Stats. 1976, Ch. 1171. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** When death, whether instantaneously or otherwise, results from an injury to an employee caused by the want of ordinary or reasonable care of an employer or of any officer, agent, a servant of the employer, the personal representative of such employee shall have a right of action therefor against such employer, and may recover damages in respect thereof, for and on behalf of the surviving spouse, children, dependent parents, and dependent brothers and sisters, in order of precedence as stated, but no more than one action shall be brought for such recovery.
-/

/-!
## Choices made where the text is open

- "in order of precedence as stated" is read as: only the first class with a survivor recovers (spouse, then children, then dependent parents, then dependent siblings). It could instead mean the classes share but are ranked. Confirm.
- The right of action is not made conditional on any survivor existing; mayBringAction does not check this. Confirm whether an action with no surviving beneficiary is allowed.
- "dependent" is read as modifying both parents and brothers and sisters only (not spouse or children), as in the header facts.
- "no more than one action shall be brought" is modelled by the given fact actionAlreadyBrought; it is not stated who may bring a second action if the first fails or is dismissed.
- "an employer or of any officer, agent, a servant of the employer": the text has a grammatical gap ("agent, a servant"); read as officer, agent or servant.
- Whether the personal representative has a right of action when no spouse, children, dependent parents or dependent siblings survive (recovery is "for and on behalf of" them).
- Whether recoveringClass should be none when there is no right of action (no death from injury, no want of care, or action already brought).
-/

/-!
## Points a checker marked as unclear or missing

- mayBringAction does not require any survivor in the listed classes; the text grants the right of action to the personal representative but recovery is 'for and on behalf of' those classes, so with no survivors the action may be pointless. The code's reading is fair.
- 'in order of precedence as stated' is read as the first class with a survivor taking exclusively; a fair reading.
-/

namespace CaliforniaLaw.LAB.S2803

/-- Class of survivors who may recover, in order of precedence (P01). -/
inductive Beneficiary where
  | spouse
  | children
  | dependentParents
  | dependentSiblings
  deriving DecidableEq, Repr

/-- Facts about an employee's death (P01). -/
structure Case where
  /-- Employee died, instantaneously or otherwise, as a result of an injury (P01). -/
  deathResultedFromInjury : Bool := false
  /-- The injury was caused by the want of ordinary or reasonable care of the employer or an officer, agent, or servant of the employer (P01). -/
  causedByWantOfCare : Bool := false
  /-- A surviving spouse exists (P01). -/
  spouseSurvives : Bool := false
  /-- Surviving children exist (P01). -/
  childrenSurvive : Bool := false
  /-- Dependent parents survive (P01). -/
  dependentParentsSurvive : Bool := false
  /-- Dependent brothers or sisters survive (P01). -/
  dependentSiblingsSurvive : Bool := false
  /-- An action for this death has already been brought (P01: no more than one). -/
  actionAlreadyBrought : Bool := false
  deriving DecidableEq, Repr

/-- True if the employee's personal representative has a right to bring the action against the employer (P01). Does not cover amount of damages. -/
/- "When death, whether instantaneously or otherwise, results from an injury to an employee caused by the want of ordinary or reasonable care of an employer or of any officer, agent, a servant of the employer, the personal representative of such employee shall have a right of action therefor against such employer ... but no more than one action shall be brought for such recovery."
   Right exists when death resulted from an injury caused by want of care and no action has been brought yet. Existence of a survivor is not required by the text (listed in the open points above). -/
def mayBringAction (c : Case) : Bool :=
  c.deathResultedFromInjury && c.causedByWantOfCare && !c.actionAlreadyBrought

/-- The first surviving class in the order spouse, children, dependent parents, dependent siblings on whose behalf recovery is made; none if no such survivor (P01). -/
/- "... for and on behalf of the surviving spouse, children, dependent parents, and dependent brothers and sisters, in order of precedence as stated"
   Read as: the first class in the stated order that has a survivor takes. -/
def recoveringClass (c : Case) : Option Beneficiary :=
  if c.spouseSurvives then some Beneficiary.spouse
  else if c.childrenSurvive then some Beneficiary.children
  else if c.dependentParentsSurvive then some Beneficiary.dependentParents
  else if c.dependentSiblingsSurvive then some Beneficiary.dependentSiblings
  else none

#guard mayBringAction { deathResultedFromInjury := true, causedByWantOfCare := true } == true
#guard mayBringAction { deathResultedFromInjury := true, causedByWantOfCare := true, actionAlreadyBrought := true } == false
#guard mayBringAction { deathResultedFromInjury := false, causedByWantOfCare := true } == false
#guard mayBringAction { deathResultedFromInjury := true, causedByWantOfCare := false } == false
#guard mayBringAction {} == false
#guard recoveringClass {} == none
#guard recoveringClass { spouseSurvives := true, childrenSurvive := true } == some Beneficiary.spouse
#guard recoveringClass { childrenSurvive := true, dependentParentsSurvive := true } == some Beneficiary.children
#guard recoveringClass { dependentParentsSurvive := true, dependentSiblingsSurvive := true } == some Beneficiary.dependentParents
#guard recoveringClass { dependentSiblingsSurvive := true } == some Beneficiary.dependentSiblings

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- death from negligence, spouse survives (P01): all elements present
#guard (mayBringAction {deathResultedFromInjury := true, causedByWantOfCare := true, spouseSurvives := true} == true)

-- no death (P01): death must result from injury
#guard (mayBringAction {deathResultedFromInjury := false, causedByWantOfCare := true, spouseSurvives := true} == false)

-- no want of care (P01): injury must be caused by want of care
#guard (mayBringAction {deathResultedFromInjury := true, causedByWantOfCare := false, spouseSurvives := true} == false)

-- action already brought (P01): no more than one action
#guard (mayBringAction {deathResultedFromInjury := true, causedByWantOfCare := true, spouseSurvives := true, actionAlreadyBrought := true} == false)

-- only dependent siblings survive (P01): siblings are a listed class
#guard (mayBringAction {deathResultedFromInjury := true, causedByWantOfCare := true, dependentSiblingsSurvive := true} == true)

-- only children survive (P01): children are a listed class
#guard (mayBringAction {deathResultedFromInjury := true, causedByWantOfCare := true, childrenSurvive := true} == true)

-- all classes survive (P01): spouse first in precedence
#guard (recoveringClass {deathResultedFromInjury := true, causedByWantOfCare := true, spouseSurvives := true, childrenSurvive := true, dependentParentsSurvive := true, dependentSiblingsSurvive := true} == some Beneficiary.spouse)

-- no spouse, others survive (P01): children second
#guard (recoveringClass {deathResultedFromInjury := true, causedByWantOfCare := true, childrenSurvive := true, dependentParentsSurvive := true, dependentSiblingsSurvive := true} == some Beneficiary.children)

-- parents and siblings (P01): parents before siblings
#guard (recoveringClass {deathResultedFromInjury := true, causedByWantOfCare := true, dependentParentsSurvive := true, dependentSiblingsSurvive := true} == some Beneficiary.dependentParents)

-- siblings only (P01): only class present
#guard (recoveringClass {deathResultedFromInjury := true, causedByWantOfCare := true, dependentSiblingsSurvive := true} == some Beneficiary.dependentSiblings)

-- no survivors (P01): no listed survivor
#guard (recoveringClass {deathResultedFromInjury := true, causedByWantOfCare := true} == (none : Option Beneficiary))

-- spouse and siblings (P01): spouse first
#guard (recoveringClass {deathResultedFromInjury := true, causedByWantOfCare := true, spouseSurvives := true, dependentSiblingsSurvive := true} == some Beneficiary.spouse)

-- children only (P01): only class present
#guard (recoveringClass {deathResultedFromInjury := true, causedByWantOfCare := true, childrenSurvive := true} == some Beneficiary.children)

-- children and siblings (P01): children before siblings
#guard (recoveringClass {deathResultedFromInjury := true, causedByWantOfCare := true, childrenSurvive := true, dependentSiblingsSurvive := true} == some Beneficiary.children)

end CaliforniaLaw.LAB.S2803
