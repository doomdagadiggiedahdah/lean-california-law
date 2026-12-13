/-!
# Labor Code § 226.6

Status: **passed**

## The law

Stats. 2010, Ch. 328, Sec. 150.5 (SB 1330, 2009-10 session). In force from 2011-01-01.

**P01** Any employer who knowingly and intentionally violates the provisions of Section 226, or any officer, agent, employee, fiduciary, or other person who has the control, receipt, custody, or disposal of, or pays, the wages due any employee, and who knowingly and intentionally participates or aids in the violation of any provision of Section 226 is guilty of a misdemeanor and, upon conviction thereof, shall be fined not more than one thousand dollars ($1,000) or be imprisoned not to exceed one year, or both, at the discretion of the court.

**P02** That fine or imprisonment, or both, shall be in addition to any other penalty provided by law.
-/

/-!
## Choices made where the text is open

- Should the maximum fine and imprisonment require that the person has actually been convicted (the `convicted` flag)? I read the header ("upon conviction ... 0 if the person cannot be convicted") as not requiring it.
- Does "not to exceed one year" mean exactly 12 months? I used 12.
- Whether the maximums should be 0 when `convicted` is false (penalties are "upon conviction", but the function describes the maximum upon conviction).
-/

/-!
## Points a checker marked as unclear or missing

- the convicted field is unused. The functions return the statutory maximum applicable 'upon conviction' whenever the elements of the offense are met. That is a fair reading of what the outputs mean.
- knowingAndIntentional is a single flag for both the employer's violation and the wage controller's participation or aid. That matches the two routes in P01.
- P02 (the penalty is in addition to any other penalty provided by law) is not modelled. It doesn't change the maximums under this section.
-/

namespace CaliforniaLaw.LAB.S226_6

/-- The person's role (LAB 226.6 P01). -/
inductive Role where
  /-- The employer. -/
  | employer
  /-- An officer, agent, employee, fiduciary or other person who has control, receipt, custody or disposal of, or pays, the wages due an employee. -/
  | wageController
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one person accused under LAB 226.6. -/
structure Case where
  /-- The person's role (P01). -/
  role : Role := Role.other
  /-- A violation of Section 226 occurred (P01). -/
  violationOf226Occurred : Bool := false
  /-- The person knowingly and intentionally violated Section 226 (employer) or knowingly and intentionally participated or aided in the violation (wage controller) (P01). -/
  knowingAndIntentional : Bool := false
  /-- The person has been convicted of the misdemeanor (P01). -/
  convicted : Bool := false
  deriving DecidableEq, Repr

-- "Any employer who knowingly and intentionally violates the provisions of Section 226, or any
--  officer, agent, employee, fiduciary, or other person who has the control, receipt, custody, or
--  disposal of, or pays, the wages due any employee, and who knowingly and intentionally
--  participates or aids in the violation of any provision of Section 226 is guilty of a misdemeanor"
-- Helper: the person can be convicted under this section.
-- Reading: the `convicted` flag is not needed, because the functions give the maximum "upon conviction".
def liable (c : Case) : Bool :=
  (match c.role with
    | Role.employer => true
    | Role.wageController => true
    | Role.other => false)
  && c.violationOf226Occurred && c.knowingAndIntentional

/-- Maximum fine in cents upon conviction under this section (P01); 0 if the person cannot be convicted under it. Does NOT cover other penalties provided by law (P02). -/
-- "shall be fined not more than one thousand dollars ($1,000)"
def maxFineCents (c : Case) : Nat :=
  if liable c then 100000 else 0

/-- Maximum imprisonment in months upon conviction under this section (P01); 0 if the person cannot be convicted under it. Does NOT cover other penalties. -/
-- "or be imprisoned not to exceed one year, or both, at the discretion of the court."
def maxImprisonmentMonths (c : Case) : Nat :=
  if liable c then 12 else 0

#guard maxFineCents { role := Role.employer, violationOf226Occurred := true, knowingAndIntentional := true } == 100000
#guard maxFineCents { role := Role.wageController, violationOf226Occurred := true, knowingAndIntentional := true } == 100000
#guard maxFineCents { role := Role.other, violationOf226Occurred := true, knowingAndIntentional := true } == 0
#guard maxFineCents { role := Role.employer, violationOf226Occurred := true, knowingAndIntentional := false } == 0
#guard maxFineCents { role := Role.employer, violationOf226Occurred := false, knowingAndIntentional := true } == 0
#guard maxImprisonmentMonths { role := Role.employer, violationOf226Occurred := true, knowingAndIntentional := true } == 12
#guard maxImprisonmentMonths { role := Role.wageController, violationOf226Occurred := true, knowingAndIntentional := true, convicted := true } == 12
#guard maxImprisonmentMonths { role := Role.other, violationOf226Occurred := true, knowingAndIntentional := true } == 0
#guard maxImprisonmentMonths {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employer fine (P01): not more than $1,000
#guard (maxFineCents { role := Role.employer, violationOf226Occurred := true, knowingAndIntentional := true, convicted := true } == 100000)

-- employer jail (P01): not to exceed one year
#guard (maxImprisonmentMonths { role := Role.employer, violationOf226Occurred := true, knowingAndIntentional := true, convicted := true } == 12)

-- wage controller fine (P01): participant who controls wages
#guard (maxFineCents { role := Role.wageController, violationOf226Occurred := true, knowingAndIntentional := true, convicted := true } == 100000)

-- wage controller jail (P01): one year
#guard (maxImprisonmentMonths { role := Role.wageController, violationOf226Occurred := true, knowingAndIntentional := true, convicted := true } == 12)

-- other person fine (P01): not a covered person
#guard (maxFineCents { role := Role.other, violationOf226Occurred := true, knowingAndIntentional := true, convicted := true } == 0)

-- other person jail (P01): not a covered person
#guard (maxImprisonmentMonths { role := Role.other, violationOf226Occurred := true, knowingAndIntentional := true, convicted := true } == 0)

-- employer not knowing (P01): must be knowing and intentional
#guard (maxFineCents { role := Role.employer, violationOf226Occurred := true, knowingAndIntentional := false, convicted := true } == 0)

-- controller not knowing jail (P01): must knowingly and intentionally participate
#guard (maxImprisonmentMonths { role := Role.wageController, violationOf226Occurred := true, knowingAndIntentional := false, convicted := true } == 0)

-- no violation (P01): no violation of 226
#guard (maxFineCents { role := Role.employer, violationOf226Occurred := false, knowingAndIntentional := true, convicted := true } == 0)

-- no violation jail (P01): no violation of 226
#guard (maxImprisonmentMonths { role := Role.wageController, violationOf226Occurred := false, knowingAndIntentional := true, convicted := true } == 0)

-- employer no violation jail (P01): no violation of 226
#guard (maxImprisonmentMonths { role := Role.employer, violationOf226Occurred := false, knowingAndIntentional := true, convicted := true } == 0)

-- fine not 1001 dollars (P01): cap is exactly $1,000
#guard (maxFineCents { role := Role.employer, violationOf226Occurred := true, knowingAndIntentional := true, convicted := true } != 100100)

end CaliforniaLaw.LAB.S226_6
