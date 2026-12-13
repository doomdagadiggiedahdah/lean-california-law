/-!
# Code of Civil Procedure § 342

Status: **passed**

## The law

Stats. 1963, Ch. 1715. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** An action against a public entity upon a cause of action for which a claim is required to be presented in accordance with Chapter 1 (commencing with Section 900) and Chapter 2 (commencing with Section 910) of Part 3 of Division 3.6 of Title 1 of the Government Code must be commenced within the time provided in Section 945.6 of the Government Code.
-/

namespace CaliforniaLaw.CCP.S342

/-- Facts about one action (P01). -/
structure Case where
  /-- The action is against a public entity (P01). -/
  againstPublicEntity : Bool := true
  /-- The cause of action is one for which a claim must be presented under Chapter 1 (Gov. Code 900 ff.) and Chapter 2 (Gov. Code 910 ff.) of Part 3 of Division 3.6 of Title 1 of the Government Code. Decided by those other sections; one yes/no (P01). -/
  claimPresentationRequired : Bool := true
  /-- The action was commenced within the time provided in Government Code Section 945.6. Decided by that other section; one yes/no (P01). -/
  commencedWithin945_6Time : Bool := true
  deriving DecidableEq, Repr

/-- Whether the action must be commenced within the time provided in Government Code 945.6 (P01). Does NOT say what that time is. -/
/- "An action against a public entity upon a cause of action for which a claim is required to be presented in accordance with Chapter 1 ... and Chapter 2 ... must be commenced within the time provided in Section 945.6 of the Government Code." -/
def subjectTo945_6 (c : Case) : Bool :=
  c.againstPublicEntity && c.claimPresentationRequired

/-- Whether the action is timely under this section: none if the section sets no time limit for this action (not subject to 945.6); otherwise some true/false by whether it was commenced within the 945.6 time (P01). -/
def timelyUnderSection (c : Case) : Option Bool :=
  if subjectTo945_6 c then some c.commencedWithin945_6Time else none

#guard subjectTo945_6 ({} : Case) == true
#guard subjectTo945_6 ({ againstPublicEntity := false } : Case) == false
#guard subjectTo945_6 ({ claimPresentationRequired := false } : Case) == false
#guard subjectTo945_6 ({ againstPublicEntity := false, claimPresentationRequired := false } : Case) == false
#guard timelyUnderSection ({} : Case) == some true
#guard timelyUnderSection ({ commencedWithin945_6Time := false } : Case) == some false
#guard timelyUnderSection ({ againstPublicEntity := false, commencedWithin945_6Time := false } : Case) == none
#guard timelyUnderSection ({ claimPresentationRequired := false, commencedWithin945_6Time := false } : Case) == none
#guard timelyUnderSection ({ againstPublicEntity := false } : Case) == none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- public entity, claim required (P01): both conditions
#guard (subjectTo945_6 {} == true)

-- not public entity (P01): must be against public entity
#guard (subjectTo945_6 {againstPublicEntity := false} == false)

-- no claim required (P01): claim must be required
#guard (subjectTo945_6 {claimPresentationRequired := false} == false)

-- neither (P01): neither met
#guard (subjectTo945_6 {againstPublicEntity := false, claimPresentationRequired := false} == false)

-- subject, within time (P01): commenced within 945.6 time
#guard (timelyUnderSection {} == some true)

-- subject, outside time (P01): too late
#guard (timelyUnderSection {commencedWithin945_6Time := false} == some false)

-- not public entity, within (P01): section sets no limit
#guard (timelyUnderSection {againstPublicEntity := false} == (none : Option Bool))

-- not public entity, outside (P01): section sets no limit
#guard (timelyUnderSection {againstPublicEntity := false, commencedWithin945_6Time := false} == (none : Option Bool))

-- no claim required, within (P01): section sets no limit
#guard (timelyUnderSection {claimPresentationRequired := false} == (none : Option Bool))

-- no claim required, outside (P01): section sets no limit
#guard (timelyUnderSection {claimPresentationRequired := false, commencedWithin945_6Time := false} == (none : Option Bool))

-- neither, within (P01): section sets no limit
#guard (timelyUnderSection {againstPublicEntity := false, claimPresentationRequired := false} == (none : Option Bool))

-- neither, outside (P01): section sets no limit
#guard (timelyUnderSection {againstPublicEntity := false, claimPresentationRequired := false, commencedWithin945_6Time := false} == (none : Option Bool))

end CaliforniaLaw.CCP.S342
