/-!
# Code of Civil Procedure § 377.31

Status: **passed**

## The law

Stats. 1992, Ch. 178, Sec. 20 (SB 1496, 1991-92 session). In force from 1993-01-01.

**P01** On motion after the death of a person who commenced an action or proceeding, the court shall allow a pending action or proceeding that does not abate to be continued by the decedent’s personal representative or, if none, by the decedent’s successor in interest.
-/

/-!
## Choices made where the text is open

- Whether an action abates is decided by other law and is taken as an input fact.
- "Personal representative, or if none, successor in interest": read as the personal representative always taking priority when one exists, even if the successor in interest is the one who moved. Confirm.
-/

/-!
## Points a checker marked as unclear or missing

- with neither a personal representative nor a successor, the code returns notAllowed; the text names no one else, so this is reasonable.
-/

namespace CaliforniaLaw.CCP.S377_31

/-- Who may continue a pending action after a party's death (CCP 377.31). -/
inductive Continuer where
  /-- The court may not (under this section) allow the action to be continued. -/
  | notAllowed
  /-- The decedent's personal representative continues it. -/
  | personalRepresentative
  /-- The decedent's successor in interest continues it. -/
  | successorInInterest
  deriving DecidableEq, Repr

/-- A pending action after the death of the person who commenced it. -/
structure Case where
  /-- P01: the decedent commenced the action or proceeding. -/
  decedentCommencedAction : Bool := true
  /-- P01: the decedent has died. -/
  decedentDied : Bool := true
  /-- P01: the action or proceeding is still pending (not finally dismissed or concluded by final judgment). -/
  actionPending : Bool := true
  /-- P01: the action or proceeding abates on the death (decided by other law; true means it does abate). -/
  actionAbates : Bool := false
  /-- P01: a motion to continue the action has been made. -/
  motionMade : Bool := false
  /-- P01: the decedent has a personal representative. -/
  hasPersonalRepresentative : Bool := false
  /-- P01: the decedent has a successor in interest. -/
  hasSuccessorInInterest : Bool := false
  deriving DecidableEq, Repr

/-- Who the court shall allow to continue the action on the motion (P01): the personal representative if there is one, otherwise the successor in interest; notAllowed if there is no motion, the action is not pending, the action abates, the decedent did not commence it or has not died, or there is neither. Does NOT cover how the person is chosen or any other procedure. -/
/- "On motion after the death of a person who commenced an action or proceeding, the court shall allow a pending action or proceeding that does not abate to be continued by the decedent's personal representative or, if none, by the decedent's successor in interest." -/
def whoContinues (c : Case) : Continuer :=
  if c.motionMade && c.decedentDied && c.decedentCommencedAction && c.actionPending && !c.actionAbates then
    if c.hasPersonalRepresentative then Continuer.personalRepresentative
    else if c.hasSuccessorInInterest then Continuer.successorInInterest
    else Continuer.notAllowed
  else Continuer.notAllowed

#guard whoContinues { motionMade := true, hasPersonalRepresentative := true } == Continuer.personalRepresentative
#guard whoContinues { motionMade := true, hasSuccessorInInterest := true } == Continuer.successorInInterest
#guard whoContinues { motionMade := true, hasPersonalRepresentative := true, hasSuccessorInInterest := true } == Continuer.personalRepresentative
#guard whoContinues { motionMade := true } == Continuer.notAllowed
#guard whoContinues { hasPersonalRepresentative := true } == Continuer.notAllowed
#guard whoContinues { motionMade := true, hasPersonalRepresentative := true, actionAbates := true } == Continuer.notAllowed
#guard whoContinues { motionMade := true, hasPersonalRepresentative := true, actionPending := false } == Continuer.notAllowed
#guard whoContinues { motionMade := true, hasPersonalRepresentative := true, decedentDied := false } == Continuer.notAllowed
#guard whoContinues { motionMade := true, hasSuccessorInInterest := true, decedentCommencedAction := false } == Continuer.notAllowed

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- motion, personal representative exists (P01): personal representative continues
#guard (whoContinues ({motionMade := true, hasPersonalRepresentative := true} : Case) == Continuer.personalRepresentative)

-- motion, both exist (P01): successor only if no personal representative
#guard (whoContinues ({motionMade := true, hasPersonalRepresentative := true, hasSuccessorInInterest := true} : Case) == Continuer.personalRepresentative)

-- motion, only successor (P01): if none, successor in interest
#guard (whoContinues ({motionMade := true, hasSuccessorInInterest := true} : Case) == Continuer.successorInInterest)

-- motion, neither (P01): nobody to continue
#guard (whoContinues ({motionMade := true} : Case) == Continuer.notAllowed)

-- no motion (P01): on motion only
#guard (whoContinues ({motionMade := false, hasPersonalRepresentative := true, hasSuccessorInInterest := true} : Case) == Continuer.notAllowed)

-- action abates (P01): only actions that do not abate
#guard (whoContinues ({motionMade := true, actionAbates := true, hasPersonalRepresentative := true} : Case) == Continuer.notAllowed)

-- action not pending (P01): must be a pending action
#guard (whoContinues ({motionMade := true, actionPending := false, hasPersonalRepresentative := true} : Case) == Continuer.notAllowed)

-- decedent did not commence (P01): person who commenced the action
#guard (whoContinues ({motionMade := true, decedentCommencedAction := false, hasSuccessorInInterest := true} : Case) == Continuer.notAllowed)

-- person has not died (P01): after the death
#guard (whoContinues ({motionMade := true, decedentDied := false, hasPersonalRepresentative := true} : Case) == Continuer.notAllowed)

-- abates with only successor (P01): abating action cannot continue
#guard (whoContinues ({motionMade := true, actionAbates := true, hasSuccessorInInterest := true} : Case) == Continuer.notAllowed)

-- defaults (P01): no motion by default
#guard (whoContinues ({} : Case) == Continuer.notAllowed)

-- no motion, only successor (P01): on motion only
#guard (whoContinues ({hasSuccessorInInterest := true} : Case) == Continuer.notAllowed)

end CaliforniaLaw.CCP.S377_31
