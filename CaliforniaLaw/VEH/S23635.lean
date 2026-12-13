/-!
# Vehicle Code § 23635

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** When an allegation of a violation of Section 23152 is dismissed by the court, an allegation of a different or lesser offense is substituted for an allegation of a violation of Section 23152, or an allegation of a separate conviction is dismissed or stricken, the court shall specify on the record its reason or reasons for the order.

**P02** The court shall also specify on the record whether the dismissal, substitution, or striking was requested by the prosecution and whether the prosecution concurred in or
opposed the dismissal, substitution, or striking.

**P03** When the prosecution makes a motion for a dismissal or substitution, or for the striking of a separate conviction, the prosecution shall submit a written statement which shall become part of the court record and which gives the reasons for the motion.

**P04** The reasons shall include, but need not be limited to, problems of proof, the interests of justice, why another offense is more properly charged, if applicable, and any other pertinent reasons.

**P05** If the reasons include the “interests of justice,” the written statement shall specify all of the factors which contributed to this conclusion.
-/

/-!
## Choices made where the text is open

- P03: "dismissal or substitution" in the prosecution-motion sentence is read as the same Section 23152 dismissal/substitution as in P01, not any dismissal.
- Prosecution moves for an action of kind `other` (P03): P03 says "a dismissal" without saying whether it must be of a Section 23152 allegation, so whether a written statement is required is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- in P03, 'a motion for a dismissal' is read as a dismissal of the kind in P01 (a Section 23152 allegation). The context supports this.
-/

namespace CaliforniaLaw.VEH.S23635

/-- Kind of court action affecting a Section 23152 case (P01). -/
inductive ActionKind where
  /-- An allegation of a violation of Section 23152 is dismissed (P01). -/
  | dismissal23152
  /-- A different or lesser offense is substituted for a Section 23152 allegation (P01). -/
  | substitution
  /-- An allegation of a separate conviction is dismissed or stricken (P01). -/
  | strikingSeparateConviction
  /-- Any other action (P01). -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a dismissal, substitution or striking. -/
structure Case where
  /-- Kind of action (P01). -/
  action : ActionKind := ActionKind.other
  /-- True if the prosecution made the motion for the dismissal, substitution or striking (P03). -/
  prosecutionMoved : Bool := false
  /-- True if the prosecution's stated reasons include "the interests of justice" (P05). -/
  reasonsIncludeInterestsOfJustice : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court must specify on the record its reasons, and whether the prosecution requested, concurred in or opposed the action (P01, P02). -/
/- "When an allegation of a violation of Section 23152 is dismissed by the court, an allegation of a
different or lesser offense is substituted ..., or an allegation of a separate conviction is
dismissed or stricken, the court shall specify on the record its reason or reasons for the order."
P02: "The court shall also specify on the record whether the dismissal, substitution, or striking
was requested by the prosecution ..." Same trigger. -/
def courtMustSpecifyOnRecord (c : Case) : Bool :=
  match c.action with
  | ActionKind.dismissal23152 => true
  | ActionKind.substitution => true
  | ActionKind.strikingSeparateConviction => true
  | ActionKind.other => false

/-- Whether the prosecution must submit a written statement of reasons that becomes part of the court record (P03, P04). -/
/- "When the prosecution makes a motion for a dismissal or substitution, or for the striking of a
separate conviction, the prosecution shall submit a written statement". -/
def prosecutionMustSubmitWrittenStatement (c : Case) : Bool :=
  courtMustSpecifyOnRecord c && c.prosecutionMoved

/-- Whether the written statement must specify all factors contributing to an "interests of justice" conclusion (P05). Requires a statement to be required and to rely on interests of justice. -/
/- "If the reasons include the 'interests of justice,' the written statement shall specify all of
the factors which contributed to this conclusion." -/
def mustSpecifyAllInterestsOfJusticeFactors (c : Case) : Bool :=
  prosecutionMustSubmitWrittenStatement c && c.reasonsIncludeInterestsOfJustice

#guard courtMustSpecifyOnRecord { action := ActionKind.dismissal23152 } = true
#guard courtMustSpecifyOnRecord { action := ActionKind.substitution } = true
#guard courtMustSpecifyOnRecord { action := ActionKind.strikingSeparateConviction } = true
#guard courtMustSpecifyOnRecord { action := ActionKind.other } = false
#guard prosecutionMustSubmitWrittenStatement { action := ActionKind.substitution, prosecutionMoved := true } = true
#guard prosecutionMustSubmitWrittenStatement { action := ActionKind.substitution, prosecutionMoved := false } = false
#guard prosecutionMustSubmitWrittenStatement { action := ActionKind.other, prosecutionMoved := true } = false
#guard mustSpecifyAllInterestsOfJusticeFactors { action := ActionKind.dismissal23152, prosecutionMoved := true, reasonsIncludeInterestsOfJustice := true } = true
#guard mustSpecifyAllInterestsOfJusticeFactors { action := ActionKind.dismissal23152, prosecutionMoved := true, reasonsIncludeInterestsOfJustice := false } = false
#guard mustSpecifyAllInterestsOfJusticeFactors { action := ActionKind.dismissal23152, prosecutionMoved := false, reasonsIncludeInterestsOfJustice := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- court: dismissal (P01 P02): 23152 allegation dismissed
#guard (courtMustSpecifyOnRecord {action := ActionKind.dismissal23152} == true)

-- court: substitution (P01): lesser offense substituted
#guard (courtMustSpecifyOnRecord {action := ActionKind.substitution} == true)

-- court: striking (P01): separate conviction stricken
#guard (courtMustSpecifyOnRecord {action := ActionKind.strikingSeparateConviction} == true)

-- court: other action (P01): none of the listed actions
#guard (courtMustSpecifyOnRecord {action := ActionKind.other} == false)

-- court: prosecution-moved dismissal (P01 P02): court duty applies regardless of who moved
#guard (courtMustSpecifyOnRecord {action := ActionKind.dismissal23152, prosecutionMoved := true, reasonsIncludeInterestsOfJustice := true} == true)

-- statement: prosecution moves dismissal (P03): prosecution motion for dismissal
#guard (prosecutionMustSubmitWrittenStatement {action := ActionKind.dismissal23152, prosecutionMoved := true} == true)

-- statement: prosecution moves substitution (P03): motion for substitution
#guard (prosecutionMustSubmitWrittenStatement {action := ActionKind.substitution, prosecutionMoved := true} == true)

-- statement: prosecution moves striking (P03): motion to strike separate conviction
#guard (prosecutionMustSubmitWrittenStatement {action := ActionKind.strikingSeparateConviction, prosecutionMoved := true} == true)

-- statement: court's own dismissal (P03): prosecution did not move
#guard (prosecutionMustSubmitWrittenStatement {action := ActionKind.dismissal23152, prosecutionMoved := false} == false)

-- statement: substitution not moved by prosecution (P03): prosecution did not move
#guard (prosecutionMustSubmitWrittenStatement {action := ActionKind.substitution, prosecutionMoved := false} == false)

-- statement: other, not moved (P03): no prosecution motion
#guard (prosecutionMustSubmitWrittenStatement {action := ActionKind.other} == false)

-- IoJ factors: moved, IoJ (P03 P05): statement required and relies on interests of justice
#guard (mustSpecifyAllInterestsOfJusticeFactors {action := ActionKind.dismissal23152, prosecutionMoved := true, reasonsIncludeInterestsOfJustice := true} == true)

-- IoJ factors: moved, no IoJ (P05): reasons do not include interests of justice
#guard (mustSpecifyAllInterestsOfJusticeFactors {action := ActionKind.dismissal23152, prosecutionMoved := true, reasonsIncludeInterestsOfJustice := false} == false)

-- IoJ factors: not moved (P03 P05): no written statement required
#guard (mustSpecifyAllInterestsOfJusticeFactors {action := ActionKind.dismissal23152, prosecutionMoved := false, reasonsIncludeInterestsOfJustice := true} == false)

-- IoJ factors: substitution moved IoJ (P03 P05): statement required and relies on IoJ
#guard (mustSpecifyAllInterestsOfJusticeFactors {action := ActionKind.substitution, prosecutionMoved := true, reasonsIncludeInterestsOfJustice := true} == true)

-- IoJ factors: striking moved IoJ (P03 P05): statement required and relies on IoJ
#guard (mustSpecifyAllInterestsOfJusticeFactors {action := ActionKind.strikingSeparateConviction, prosecutionMoved := true, reasonsIncludeInterestsOfJustice := true} == true)

end CaliforniaLaw.VEH.S23635
