/-!
# Labor Code § 1024.6

Status: **passed**

## The law

Stats. 2014, Ch. 79, Sec. 3 (AB 2751, 2013-14 session). In force from 2015-01-01.

**P01** An employer may not discharge an employee or in any manner discriminate, retaliate, or take any adverse action against an employee because the employee updates or attempts to update his or her personal information based on a lawful change of name, social security number, or federal employment authorization document.

**P02** An employer’s compliance with this section shall not serve as the basis for a claim of discrimination, including any disparate treatment claim.
-/

/-!
## Choices made where the text is open

- P02 (compliance is not a basis for a discrimination claim) is not modelled; the header has no fact for it.
- "Because" is taken as the fact `becauseOfUpdate`; the causation standard is for a court.
-/

/-!
## Points a checker marked as unclear or missing

- P02 (the employer's compliance can't be the basis for a discrimination claim) is not modeled.
-/

namespace CaliforniaLaw.LAB.S1024_6

/-- Facts about an employer's action against an employee. -/
structure Case where
  /-- The employer discharged, discriminated, retaliated against, or took any adverse action against the employee (P01). -/
  adverseAction : Bool := false
  /-- The action was taken because the employee updated or attempted to update personal information (P01). -/
  becauseOfUpdate : Bool := false
  /-- The update was based on a lawful change of name (P01). -/
  lawfulNameChange : Bool := false
  /-- The update was based on a lawful change of social security number (P01). -/
  lawfulSSNChange : Bool := false
  /-- The update was based on a lawful change of federal employment authorization document (P01). -/
  lawfulEADChange : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the employer's action is prohibited by this section, 0 otherwise (P01). Does NOT cover remedies or other laws. -/
-- "An employer may not discharge an employee or in any manner discriminate, retaliate, or take any adverse action against an employee because the employee updates or attempts to update his or her personal information based on a lawful change of name, social security number, or federal employment authorization document."
-- Reading chosen: any one of the three kinds of change is enough.
def actionProhibited (c : Case) : Nat :=
  if c.adverseAction && c.becauseOfUpdate
     && (c.lawfulNameChange || c.lawfulSSNChange || c.lawfulEADChange) then 1 else 0

#guard actionProhibited {} = 0
#guard actionProhibited { adverseAction := true, becauseOfUpdate := true, lawfulNameChange := true } = 1
#guard actionProhibited { adverseAction := true, becauseOfUpdate := true, lawfulSSNChange := true } = 1
#guard actionProhibited { adverseAction := true, becauseOfUpdate := true, lawfulEADChange := true } = 1
#guard actionProhibited { adverseAction := true, becauseOfUpdate := true } = 0
#guard actionProhibited { adverseAction := false, becauseOfUpdate := true, lawfulNameChange := true } = 0
#guard actionProhibited { adverseAction := true, becauseOfUpdate := false, lawfulNameChange := true } = 0
#guard actionProhibited { becauseOfUpdate := true, lawfulNameChange := true, lawfulSSNChange := true, lawfulEADChange := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- name change (P01): lawful change of name
#guard (actionProhibited {adverseAction := true, becauseOfUpdate := true, lawfulNameChange := true} == 1)

-- SSN change (P01): lawful change of SSN
#guard (actionProhibited {adverseAction := true, becauseOfUpdate := true, lawfulSSNChange := true} == 1)

-- EAD change (P01): lawful change of employment authorization document
#guard (actionProhibited {adverseAction := true, becauseOfUpdate := true, lawfulEADChange := true} == 1)

-- all three changes (P01): any lawful change
#guard (actionProhibited {adverseAction := true, becauseOfUpdate := true, lawfulNameChange := true, lawfulSSNChange := true, lawfulEADChange := true} == 1)

-- no lawful change (P01): update not based on a listed lawful change
#guard (actionProhibited {adverseAction := true, becauseOfUpdate := true} == 0)

-- not because of update (P01): action must be because of update
#guard (actionProhibited {adverseAction := true, becauseOfUpdate := false, lawfulNameChange := true} == 0)

-- no adverse action (P01): no action taken
#guard (actionProhibited {adverseAction := false, becauseOfUpdate := true, lawfulNameChange := true} == 0)

-- defaults (P01): nothing
#guard (actionProhibited ({} : Case) == 0)

-- adverse only (P01): no causal link
#guard (actionProhibited {adverseAction := true} == 0)

-- no adverse SSN (P01): no action taken
#guard (actionProhibited {adverseAction := false, becauseOfUpdate := true, lawfulSSNChange := true} == 0)

-- not because, EAD (P01): no causal link
#guard (actionProhibited {adverseAction := true, becauseOfUpdate := false, lawfulEADChange := true} == 0)

-- name and SSN (P01): lawful change
#guard (actionProhibited {adverseAction := true, becauseOfUpdate := true, lawfulNameChange := true, lawfulSSNChange := true} == 1)

end CaliforniaLaw.LAB.S1024_6
