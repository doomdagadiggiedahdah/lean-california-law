/-!
# Code of Civil Procedure § 430.50

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) A demurrer to a complaint or cross-complaint may be taken to the whole complaint or cross-complaint or to any of the causes of action stated therein.

**P02** (b) A demurrer to an answer may be taken to the whole answer or to any one or more of the several defenses set up in the answer.
-/

/-!
## Choices made where the text is open

- "Answer" is read to include an answer to a cross-complaint. The text does not say. Confirm.
- "May be taken" is read as permission only; whether a demurrer on other grounds or timing is proper is for other sections.
-/

namespace CaliforniaLaw.CCP.S430_50

/-- Which pleading the demurrer is aimed at (P01, P02). -/
inductive Pleading where
  /-- A complaint (P01). -/
  | complaint
  /-- A cross-complaint (P01). -/
  | crossComplaint
  /-- An answer (P02). -/
  | answer
  deriving DecidableEq, Repr

/-- How much of the pleading the demurrer targets (P01, P02). -/
inductive Scope where
  /-- The whole pleading. -/
  | whole
  /-- One or more of the causes of action stated in a complaint or cross-complaint (P01). -/
  | someCausesOfAction
  /-- One or more of the several defenses set up in an answer (P02). -/
  | someDefenses
  deriving DecidableEq, Repr

/-- A proposed demurrer. -/
structure Case where
  /-- The pleading demurred to (P01, P02). -/
  pleading : Pleading := Pleading.complaint
  /-- The part of that pleading the demurrer is taken to (P01, P02). -/
  scope : Scope := Scope.whole
  deriving DecidableEq, Repr

/-- True (permitted) when the demurrer described by the case is one the section allows:
a complaint or cross-complaint, whole or to any cause of action; an answer, whole or to
any one or more defenses. False when the scope does not fit the pleading. Does NOT cover
grounds, timing, or sufficiency (other sections). -/
-- (a) "A demurrer to a complaint or cross-complaint may be taken to the whole complaint or
-- cross-complaint or to any of the causes of action stated therein."
-- (b) "A demurrer to an answer may be taken to the whole answer or to any one or more of the
-- several defenses set up in the answer."
def demurrerAllowed (c : Case) : Bool :=
  match c.pleading, c.scope with
  | Pleading.complaint, Scope.whole => true
  | Pleading.complaint, Scope.someCausesOfAction => true
  | Pleading.crossComplaint, Scope.whole => true
  | Pleading.crossComplaint, Scope.someCausesOfAction => true
  | Pleading.answer, Scope.whole => true
  | Pleading.answer, Scope.someDefenses => true
  | _, _ => false

#guard demurrerAllowed {} = true
#guard demurrerAllowed { scope := Scope.someCausesOfAction } = true
#guard demurrerAllowed { scope := Scope.someDefenses } = false
#guard demurrerAllowed { pleading := Pleading.crossComplaint } = true
#guard demurrerAllowed { pleading := Pleading.crossComplaint, scope := Scope.someCausesOfAction } = true
#guard demurrerAllowed { pleading := Pleading.crossComplaint, scope := Scope.someDefenses } = false
#guard demurrerAllowed { pleading := Pleading.answer } = true
#guard demurrerAllowed { pleading := Pleading.answer, scope := Scope.someDefenses } = true
#guard demurrerAllowed { pleading := Pleading.answer, scope := Scope.someCausesOfAction } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- whole complaint (P01): whole complaint
#guard (demurrerAllowed {pleading := Pleading.complaint, scope := Scope.whole} == true)

-- complaint causes of action (P01): any cause of action
#guard (demurrerAllowed {pleading := Pleading.complaint, scope := Scope.someCausesOfAction} == true)

-- complaint 'defenses' (P01): defenses are in answers
#guard (demurrerAllowed {pleading := Pleading.complaint, scope := Scope.someDefenses} == false)

-- whole cross-complaint (P01): whole cross-complaint
#guard (demurrerAllowed {pleading := Pleading.crossComplaint, scope := Scope.whole} == true)

-- cross-complaint causes of action (P01): any cause of action
#guard (demurrerAllowed {pleading := Pleading.crossComplaint, scope := Scope.someCausesOfAction} == true)

-- cross-complaint 'defenses' (P01): scope does not fit
#guard (demurrerAllowed {pleading := Pleading.crossComplaint, scope := Scope.someDefenses} == false)

-- whole answer (P02): whole answer
#guard (demurrerAllowed {pleading := Pleading.answer, scope := Scope.whole} == true)

-- answer defenses (P02): one or more defenses
#guard (demurrerAllowed {pleading := Pleading.answer, scope := Scope.someDefenses} == true)

-- answer 'causes of action' (P02): scope does not fit
#guard (demurrerAllowed {pleading := Pleading.answer, scope := Scope.someCausesOfAction} == false)

-- default case (P01): whole complaint
#guard (demurrerAllowed {} == true)

-- answer with default scope (P02): whole answer
#guard (demurrerAllowed {pleading := Pleading.answer} == true)

-- default pleading with defenses scope (P01): complaint has no defenses
#guard (demurrerAllowed {scope := Scope.someDefenses} == false)

end CaliforniaLaw.CCP.S430_50
