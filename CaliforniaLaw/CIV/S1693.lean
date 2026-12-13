/-!
# Civil Code § 1693

Status: **passed**

## The law

Stats. 1961, Ch. 589. In force from between 1961-01-01 and 1963-01-01 (exact day not in files).

**P01** When relief based upon rescission is claimed in an action or proceeding, such relief shall not be denied because of delay in giving notice of rescission unless such delay has been substantially prejudicial to the other party.

**P02** A party who has received benefits by reason of a contract that is subject to rescission and who in an action or proceeding seeks relief based upon rescission shall not be denied relief because of a delay in restoring or in tendering restoration of such benefits before judgment unless such delay has been substantially prejudicial to the other party; but the court may make a tender of restoration a condition of
its judgment.
-/

/-!
## Choices made where the text is open

- Whether a delay is "substantially prejudicial" is for the court; the rule takes it as a given yes/no fact.
- Where there is both a notice delay and a restoration delay, I read each as a separate ground: prejudice from either allows denial. Confirm that a non-prejudicial delay of one kind does not block denial on the other.
- The court's power to make tender of restoration a condition of judgment (end of P02) is not modelled.
- A "substantially prejudicial" flag set when the matching delay flag is false (e.g. noticeDelayed false, noticeDelaySubstantiallyPrejudicial true): there is no delay to be prejudicial, so the facts contradict each other.
-/

/-!
## Points a checker marked as unclear or missing

- P02's power to make tender of restoration a condition of the judgment is not modelled (disclaimed in the docstring).
-/

namespace CaliforniaLaw.CIV.S1693

/-- Facts about delay in an action seeking relief based on rescission (CIV 1693). -/
structure Case where
  /-- P01: there was delay in giving notice of rescission. -/
  noticeDelayed : Bool := false
  /-- P01: that delay was substantially prejudicial to the other party (a question left to the court; one yes/no). -/
  noticeDelaySubstantiallyPrejudicial : Bool := false
  /-- P02: the claimant received benefits under the contract and there was delay in restoring or tendering restoration of them before judgment. -/
  restorationDelayed : Bool := false
  /-- P02: that delay was substantially prejudicial to the other party (court's question; one yes/no). -/
  restorationDelaySubstantiallyPrejudicial : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court may deny rescission relief because of delay (true = may, false = may not). Delay in notice or restoration is a permitted ground only if it was substantially prejudicial (P01, P02). Does not cover other grounds for denying relief, and does not cover the court's separate power to make tender of restoration a condition of judgment. -/
/- P01: "such relief shall not be denied because of delay in giving notice of rescission unless such delay has been substantially prejudicial to the other party."
   P02: "shall not be denied relief because of a delay in restoring or in tendering restoration of such benefits before judgment unless such delay has been substantially prejudicial to the other party".
   Reading: denial for delay is allowed if either delay exists and that delay was substantially prejudicial. -/
def mayDenyReliefForDelay (c : Case) : Bool :=
  (c.noticeDelayed && c.noticeDelaySubstantiallyPrejudicial) ||
  (c.restorationDelayed && c.restorationDelaySubstantiallyPrejudicial)

#guard mayDenyReliefForDelay ({} : Case) == false
#guard mayDenyReliefForDelay ({ noticeDelayed := true } : Case) == false
#guard mayDenyReliefForDelay ({ noticeDelayed := true, noticeDelaySubstantiallyPrejudicial := true } : Case) == true
#guard mayDenyReliefForDelay ({ restorationDelayed := true } : Case) == false
#guard mayDenyReliefForDelay ({ restorationDelayed := true, restorationDelaySubstantiallyPrejudicial := true } : Case) == true
#guard mayDenyReliefForDelay ({ noticeDelaySubstantiallyPrejudicial := true } : Case) == false
#guard mayDenyReliefForDelay ({ restorationDelaySubstantiallyPrejudicial := true } : Case) == false
#guard mayDenyReliefForDelay ({ noticeDelayed := true, noticeDelaySubstantiallyPrejudicial := true, restorationDelayed := true } : Case) == true
#guard mayDenyReliefForDelay ({ noticeDelayed := true, restorationDelayed := true, restorationDelaySubstantiallyPrejudicial := true } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no delay (P01 P02): no delay to rely on
#guard (mayDenyReliefForDelay {} == false)

-- notice delay not prejudicial (P01): not denied unless substantially prejudicial
#guard (mayDenyReliefForDelay {noticeDelayed := true} == false)

-- notice delay prejudicial (P01): prejudicial delay is a permitted ground
#guard (mayDenyReliefForDelay {noticeDelayed := true, noticeDelaySubstantiallyPrejudicial := true} == true)

-- restoration delay not prejudicial (P02): not denied unless substantially prejudicial
#guard (mayDenyReliefForDelay {restorationDelayed := true} == false)

-- restoration delay prejudicial (P02): prejudicial restoration delay permits denial
#guard (mayDenyReliefForDelay {restorationDelayed := true, restorationDelaySubstantiallyPrejudicial := true} == true)

-- both delays, neither prejudicial (P01 P02): neither delay is prejudicial
#guard (mayDenyReliefForDelay {noticeDelayed := true, restorationDelayed := true} == false)

-- both delays, only notice prejudicial (P01 P02): notice delay alone suffices
#guard (mayDenyReliefForDelay {noticeDelayed := true, noticeDelaySubstantiallyPrejudicial := true, restorationDelayed := true} == true)

-- both delays, only restoration prejudicial (P01 P02): restoration delay alone suffices
#guard (mayDenyReliefForDelay {noticeDelayed := true, restorationDelayed := true, restorationDelaySubstantiallyPrejudicial := true} == true)

-- both delays, both prejudicial (P01 P02): both grounds available
#guard (mayDenyReliefForDelay {noticeDelayed := true, noticeDelaySubstantiallyPrejudicial := true, restorationDelayed := true, restorationDelaySubstantiallyPrejudicial := true} == true)

-- prejudicial notice delay, no restoration delay (P01): P01 ground present
#guard (mayDenyReliefForDelay {noticeDelayed := true, noticeDelaySubstantiallyPrejudicial := true, restorationDelayed := false} == true)

-- non-prejudicial notice delay, prejudicial restoration delay (P01 P02): P02 ground present
#guard (mayDenyReliefForDelay {noticeDelayed := true, noticeDelaySubstantiallyPrejudicial := false, restorationDelayed := true, restorationDelaySubstantiallyPrejudicial := true} == true)

-- restoration delay not prejudicial, no notice delay (P02): no prejudicial delay
#guard (mayDenyReliefForDelay {noticeDelayed := false, restorationDelayed := true, restorationDelaySubstantiallyPrejudicial := false} == false)

end CaliforniaLaw.CIV.S1693
