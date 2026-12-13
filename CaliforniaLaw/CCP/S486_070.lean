/-!
# Code of Civil Procedure § 486.070

Status: **passed**

## The law

Stats. 1976, Ch. 437. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** Except as otherwise provided by Section 486.110, a temporary protective order issued under this chapter binds only the defendant, whether or not any other person knows of or is served with a copy of the temporary protective order.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - 'Except as otherwise provided by Section 486.110' is modeled only as 486.110 extending the order to someone. If 486.110 provided otherwise as to the defendant, that can't be expressed.
- P01 - whether the order was 'issued under this chapter' is not a fact; it is assumed.
-/

namespace CaliforniaLaw.CCP.S486_070

/-- Facts about whether a temporary protective order binds a person (CCP 486.070). -/
structure Case where
  /-- P01: the person is the defendant in the action in which the order was issued. -/
  isDefendant : Bool := false
  /-- P01: Section 486.110 provides otherwise, so that the order binds this person. Left to that section; one yes/no. -/
  section486_110Binds : Bool := false
  /-- P01: the person knows of the order or was served with a copy. Does not change the answer. -/
  knowsOrServed : Bool := false
  deriving DecidableEq, Repr

/-- P01: 1 if the temporary protective order binds this person (defendant, or Section 486.110 provides otherwise); 0 otherwise. Does NOT cover penalties for violation. -/
/- "Except as otherwise provided by Section 486.110, a temporary protective order issued under this chapter
   binds only the defendant, whether or not any other person knows of or is served with a copy of the
   temporary protective order."
   Binds the defendant, or anyone Section 486.110 says it binds. Knowledge or service is irrelevant. -/
def orderBindsPerson (c : Case) : Nat :=
  if c.isDefendant || c.section486_110Binds then 1 else 0

#guard orderBindsPerson { isDefendant := true } = 1
#guard orderBindsPerson {} = 0
#guard orderBindsPerson { knowsOrServed := true } = 0
#guard orderBindsPerson { isDefendant := true, knowsOrServed := true } = 1
#guard orderBindsPerson { section486_110Binds := true } = 1
#guard orderBindsPerson { section486_110Binds := true, knowsOrServed := true } = 1
#guard orderBindsPerson { isDefendant := true, section486_110Binds := true } = 1
#guard orderBindsPerson { isDefendant := false, knowsOrServed := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- defendant, not served (P01): binds the defendant whether or not served
#guard (orderBindsPerson {isDefendant := true} == 1)

-- defendant, served (P01): binds the defendant
#guard (orderBindsPerson {isDefendant := true, knowsOrServed := true} == 1)

-- non-party, knows and served (P01): binds only the defendant whether or not other person knows or is served
#guard (orderBindsPerson {isDefendant := false, knowsOrServed := true} == 0)

-- non-party, not served (P01): binds only the defendant
#guard (orderBindsPerson {} == 0)

-- non-party, 486.110 applies (P01): except as otherwise provided by 486.110
#guard (orderBindsPerson {section486_110Binds := true} == 1)

-- non-party, 486.110 applies, served (P01): 486.110 exception
#guard (orderBindsPerson {section486_110Binds := true, knowsOrServed := true} == 1)

-- defendant and 486.110 (P01): defendant is bound
#guard (orderBindsPerson {isDefendant := true, section486_110Binds := true} == 1)

-- defendant, 486.110, served (P01): defendant is bound
#guard (orderBindsPerson {isDefendant := true, section486_110Binds := true, knowsOrServed := true} == 1)

-- non-party served, decide form (P01): knowledge or service does not bind a non-defendant
#guard (decide (orderBindsPerson {knowsOrServed := true} = 0))

-- defendant, decide form (P01): binds the defendant
#guard (decide (orderBindsPerson {isDefendant := true, knowsOrServed := false} = 1))

-- non-party explicit false (P01): not bound
#guard (orderBindsPerson {isDefendant := false, section486_110Binds := false, knowsOrServed := false} != 1)

-- service does not change defendant answer (P01): whether or not served
#guard (orderBindsPerson {isDefendant := true, knowsOrServed := true} == orderBindsPerson {isDefendant := true, knowsOrServed := false})

end CaliforniaLaw.CCP.S486_070
