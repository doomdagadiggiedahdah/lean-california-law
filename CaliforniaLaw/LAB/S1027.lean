/-!
# Labor Code § 1027

Status: **passed**

## The law

Stats. 1987, Ch. 506, Sec. 4. In force from between 1987-01-01 and 1989-01-01 (exact day not in files).

**P01** Nothing in this chapter shall be construed to require an employer to provide time off with pay, except that an employee may use sick leave to which he or she is entitled for the purpose of entering and participating in an alcohol or drug rehabilitation program.
-/

/-!
## Choices made where the text is open

- Employee entitled to sick leave but the time off is not for a rehab program: the section's exception does not reach it, but whether the function should say "may use sick leave" (under other law) or false is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- the main rule (no duty to provide paid time off) has no function. It is constant, so nothing is lost.
-/

namespace CaliforniaLaw.LAB.S1027

/-- Facts about one employee's request for time off (LAB 1027, P01). -/
structure Case where
  /-- The employee is entitled to sick leave under some other source of law or policy (P01). -/
  entitledToSickLeave : Bool := false
  /-- The employee wants the time off to enter and participate in an alcohol or drug rehabilitation program (P01). -/
  forRehabProgram : Bool := false
  deriving DecidableEq, Repr

/-- True if the employee may use the sick leave they are entitled to for this purpose (P01 exception).
Does NOT say whether the employer must provide any other paid time off (it need not under P01). -/
/- "Nothing in this chapter shall be construed to require an employer to provide time off with pay,
except that an employee may use sick leave to which he or she is entitled for the purpose of entering
and participating in an alcohol or drug rehabilitation program."
Both conditions are needed: the employee is entitled to sick leave AND the purpose is rehab. -/
def maySickLeaveForRehab (c : Case) : Bool :=
  c.entitledToSickLeave && c.forRehabProgram

#guard maySickLeaveForRehab { entitledToSickLeave := true, forRehabProgram := true } = true
#guard maySickLeaveForRehab { entitledToSickLeave := true, forRehabProgram := false } = false
#guard maySickLeaveForRehab { entitledToSickLeave := false, forRehabProgram := true } = false
#guard maySickLeaveForRehab { entitledToSickLeave := false, forRehabProgram := false } = false
#guard maySickLeaveForRehab {} = false
#guard maySickLeaveForRehab { forRehabProgram := true } = false
#guard maySickLeaveForRehab { entitledToSickLeave := true } = false
#guard (maySickLeaveForRehab { entitledToSickLeave := true, forRehabProgram := true } && true) = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- entitled, for rehab (P01): exception: employee may use sick leave entitled to for rehab
#guard (maySickLeaveForRehab {entitledToSickLeave := true, forRehabProgram := true} == true)

-- entitled, for rehab (decide) (P01): same as above
#guard (decide (maySickLeaveForRehab {entitledToSickLeave := true, forRehabProgram := true} = true))

-- entitled, for rehab (fields reordered) (P01): both conditions of exception met
#guard (maySickLeaveForRehab {forRehabProgram := true, entitledToSickLeave := true})

-- entitled, for rehab (anonymous ctor) (P01): both conditions of exception met
#guard (maySickLeaveForRehab (⟨true, true⟩ : Case) == true)

-- not entitled, for rehab (P01): only sick leave to which he or she is entitled may be used; employer need not provide paid time off
#guard (maySickLeaveForRehab {entitledToSickLeave := false, forRehabProgram := true} == false)

-- not entitled, for rehab (decide) (P01): no sick leave entitlement
#guard (decide (maySickLeaveForRehab {forRehabProgram := true} = false))

-- not entitled, for rehab (anonymous ctor) (P01): no sick leave entitlement
#guard (maySickLeaveForRehab (⟨false, true⟩ : Case) == false)

-- nothing (P01): not entitled and not for rehab
#guard (maySickLeaveForRehab {} == false)

-- nothing explicit (P01): not entitled
#guard (maySickLeaveForRehab {entitledToSickLeave := false, forRehabProgram := false} == false)

-- nothing (not) (P01): not entitled
#guard (!maySickLeaveForRehab {})

-- nothing (anonymous ctor) (P01): not entitled
#guard (maySickLeaveForRehab (⟨false, false⟩ : Case) == false)

-- not entitled, rehab, compare with entitled (P01): entitlement makes the difference
#guard (maySickLeaveForRehab {forRehabProgram := true} != maySickLeaveForRehab {entitledToSickLeave := true, forRehabProgram := true})

end CaliforniaLaw.LAB.S1027
