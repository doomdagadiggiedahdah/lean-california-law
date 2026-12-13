/-!
# Code of Civil Procedure § 377.30

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** A cause of action that survives the death of the person entitled to commence an action or proceeding passes to the decedent’s successor in interest, subject to Chapter 1 (commencing with Section 7000) of Part 1 of Division 7 of the Probate Code, and an action may be commenced by the decedent’s personal representative or, if none, by the decedent’s successor in interest.
-/

/-!
## Choices made where the text is open

- "Subject to Chapter 1 (commencing with Section 7000) of Part 1 of Division 7 of the Probate Code" is not modelled; it may limit passing of the cause of action or who may sue during administration.
- If the cause survives but there is no successor in interest, the text does not say where it goes; passesToSuccessor returns false.
- If there is a personal representative, the successor in interest cannot commence the action under this section ("or, if none"); whether a successor may sue anyway when the representative is unwilling or absent in practice is for a court.
- "Successor in interest" is not defined in this section; it is taken as the given fact.
- Whether passesToSuccessor is true when the cause survives but the decedent has no successor in interest.
-/

/-!
## Points a checker marked as unclear or missing

- the Probate Code Div. 7 Ch. 1 limits that the passing is 'subject to' are not modeled.
-/

namespace CaliforniaLaw.CCP.S377_30

/-- Who may commence the action (P01). -/
inductive Plaintiff where
  /-- The decedent's personal representative. -/
  | personalRepresentative
  /-- The decedent's successor in interest. -/
  | successorInInterest
  /-- No one is given power by this section. -/
  | nobody
  deriving DecidableEq, Repr

/-- Facts about a cause of action of a deceased person (CCP 377.30). -/
structure Case where
  /-- The cause of action survives the death of the person entitled to commence it (decided by other law) (P01). -/
  survivesDeath : Bool := false
  /-- The decedent has a personal representative (P01). -/
  hasPersonalRepresentative : Bool := false
  /-- The decedent has a successor in interest (P01). -/
  hasSuccessorInInterest : Bool := false
  deriving DecidableEq, Repr

/-- Whether the cause of action passes to the decedent's successor in interest (P01). Does NOT cover the Probate Code Division 7 Chapter 1 limits. -/
-- P01: "A cause of action that survives the death of the person entitled to commence an action or
-- proceeding passes to the decedent's successor in interest, subject to Chapter 1 ... of the Probate Code ..."
-- It passes only if it survives and there is a successor to pass it to. The Probate Code limits are not modelled.
def passesToSuccessor (c : Case) : Bool :=
  c.survivesDeath && c.hasSuccessorInInterest

/-- Who may commence the action (P01): the personal representative if there is one; if none, the successor in interest; nobody if the cause does not survive or neither exists. -/
-- P01: "... and an action may be commenced by the decedent's personal representative or, if none,
-- by the decedent's successor in interest."
-- "or, if none" ranks the representative first; the successor acts only when there is no representative.
def whoMayCommence (c : Case) : Plaintiff :=
  if !c.survivesDeath then Plaintiff.nobody
  else if c.hasPersonalRepresentative then Plaintiff.personalRepresentative
  else if c.hasSuccessorInInterest then Plaintiff.successorInInterest
  else Plaintiff.nobody

#guard passesToSuccessor { survivesDeath := true, hasSuccessorInInterest := true } == true
#guard passesToSuccessor { survivesDeath := true } == false
#guard passesToSuccessor { hasSuccessorInInterest := true } == false
#guard passesToSuccessor {} == false
#guard whoMayCommence { survivesDeath := true, hasPersonalRepresentative := true, hasSuccessorInInterest := true } == Plaintiff.personalRepresentative
#guard whoMayCommence { survivesDeath := true, hasPersonalRepresentative := true } == Plaintiff.personalRepresentative
#guard whoMayCommence { survivesDeath := true, hasSuccessorInInterest := true } == Plaintiff.successorInInterest
#guard whoMayCommence { survivesDeath := true } == Plaintiff.nobody
#guard whoMayCommence { hasPersonalRepresentative := true, hasSuccessorInInterest := true } == Plaintiff.nobody

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- survives, successor exists: passes (P01): surviving cause passes to successor
#guard (passesToSuccessor {survivesDeath := true, hasSuccessorInInterest := true} == true)

-- survives, both exist: passes (P01): passes to successor even if representative exists
#guard (passesToSuccessor {survivesDeath := true, hasPersonalRepresentative := true, hasSuccessorInInterest := true} == true)

-- does not survive: no pass (P01): only a surviving cause
#guard (passesToSuccessor {survivesDeath := false, hasSuccessorInInterest := true} == false)

-- representative exists (P01): representative first
#guard (whoMayCommence {survivesDeath := true, hasPersonalRepresentative := true, hasSuccessorInInterest := true} == Plaintiff.personalRepresentative)

-- representative only (P01): representative may commence
#guard (whoMayCommence {survivesDeath := true, hasPersonalRepresentative := true} == Plaintiff.personalRepresentative)

-- no representative, successor (P01): if none, successor
#guard (whoMayCommence {survivesDeath := true, hasSuccessorInInterest := true} == Plaintiff.successorInInterest)

-- neither (P01): no one available
#guard (whoMayCommence {survivesDeath := true} == Plaintiff.nobody)

-- not surviving with representative (P01): only surviving causes
#guard (whoMayCommence {survivesDeath := false, hasPersonalRepresentative := true, hasSuccessorInInterest := true} == Plaintiff.nobody)

-- not surviving with successor (P01): only surviving causes
#guard (whoMayCommence {survivesDeath := false, hasSuccessorInInterest := true} == Plaintiff.nobody)

-- all defaults (P01): does not survive
#guard (passesToSuccessor ({} : Case) == false)

-- all defaults commence (P01): does not survive
#guard (whoMayCommence ({} : Case) == Plaintiff.nobody)

-- representative only, not surviving pass (P01): does not survive
#guard (passesToSuccessor {survivesDeath := false, hasPersonalRepresentative := true} == false)

end CaliforniaLaw.CCP.S377_30
