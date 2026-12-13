/-!
# Business and Professions Code § 17550.50

Status: **passed**

## The law

Stats. 1994, Ch. 1123, Sec. 3 (AB 918, 1993-94 session). In force from 1995-01-01.

**P01** There shall be no personal liability on the part of and no cause of action of any nature shall arise against the Travel Consumer Restitution Corporation or the directors, officers, employees, or agents of the Travel Consumer Restitution Corporation on any decision to deny a claim for payment from the restitution fund.
-/

/-!
## Choices made where the text is open

- "No cause of action of any nature" is read literally, so it also bars a court challenge to a denial decision, such as mandamus. Please confirm.
- Is a director, officer, employee or agent protected only for acts within their role? The header has no fact for that, so all are protected for denial decisions.
-/

namespace CaliforniaLaw.BPC.S17550_50

/-- Who is being sued or held liable (P01). -/
inductive Defendant where
  /-- The Travel Consumer Restitution Corporation itself. -/
  | corporation
  /-- A director of the corporation. -/
  | director
  /-- An officer of the corporation. -/
  | officer
  /-- An employee of the corporation. -/
  | employee
  /-- An agent of the corporation. -/
  | agent
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

structure Case where
  /-- The person or entity against whom liability or a cause of action is asserted (P01). -/
  target : Defendant := Defendant.corporation
  /-- The liability or claim arises from a decision to deny a claim for payment from the restitution fund (P01). -/
  basedOnDenialDecision : Bool := true
  deriving DecidableEq, Repr

-- Helper: the target is the corporation or one of its directors, officers, employees or agents.
def protectedParty (d : Defendant) : Bool :=
  match d with
  | Defendant.other => false
  | _ => true

/-- True if personal liability or a cause of action of any nature may exist against the target for the asserted matter under this section's rule (that is, the section does not bar it). Does not cover liability from other sources or other kinds of decisions beyond what this section bars. -/
-- "There shall be no personal liability on the part of and no cause of action of any nature
-- shall arise against the ... Corporation or the directors, officers, employees, or agents
-- ... on any decision to deny a claim for payment from the restitution fund."
def liabilityPossible (c : Case) : Bool :=
  !(protectedParty c.target && c.basedOnDenialDecision)

#guard liabilityPossible {} == false
#guard liabilityPossible { target := Defendant.director } == false
#guard liabilityPossible { target := Defendant.officer } == false
#guard liabilityPossible { target := Defendant.employee } == false
#guard liabilityPossible { target := Defendant.agent } == false
#guard liabilityPossible { target := Defendant.other } == true
#guard liabilityPossible { target := Defendant.corporation, basedOnDenialDecision := false } == true
#guard liabilityPossible { target := Defendant.agent, basedOnDenialDecision := false } == true
#guard liabilityPossible { target := Defendant.other, basedOnDenialDecision := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- corporation, denial (P01): no cause of action against corporation on denial
#guard (liabilityPossible {target := Defendant.corporation, basedOnDenialDecision := true} == false)

-- director, denial (P01): directors covered
#guard (liabilityPossible {target := Defendant.director, basedOnDenialDecision := true} == false)

-- officer, denial (P01): officers covered
#guard (liabilityPossible {target := Defendant.officer, basedOnDenialDecision := true} == false)

-- employee, denial (P01): employees covered
#guard (liabilityPossible {target := Defendant.employee, basedOnDenialDecision := true} == false)

-- agent, denial (P01): agents covered
#guard (liabilityPossible {target := Defendant.agent, basedOnDenialDecision := true} == false)

-- other person, denial (P01): not a listed party
#guard (liabilityPossible {target := Defendant.other, basedOnDenialDecision := true} == true)

-- corporation, not denial (P01): bar only covers denial decisions
#guard (liabilityPossible {target := Defendant.corporation, basedOnDenialDecision := false} == true)

-- director, not denial (P01): bar only covers denial decisions
#guard (liabilityPossible {target := Defendant.director, basedOnDenialDecision := false} == true)

-- officer, not denial (P01): bar only covers denial decisions
#guard (liabilityPossible {target := Defendant.officer, basedOnDenialDecision := false} == true)

-- employee, not denial (P01): bar only covers denial decisions
#guard (liabilityPossible {target := Defendant.employee, basedOnDenialDecision := false} == true)

-- agent, not denial (P01): bar only covers denial decisions
#guard (liabilityPossible {target := Defendant.agent, basedOnDenialDecision := false} == true)

-- other, not denial (P01): nothing barred
#guard (liabilityPossible {target := Defendant.other, basedOnDenialDecision := false} == true)

-- default case (P01): corporation, denial decision
#guard (liabilityPossible {} == false)

end CaliforniaLaw.BPC.S17550_50
