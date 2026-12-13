/-!
# Labor Code § 209

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** In the event of any strike, the unpaid wages earned by striking employees shall become due and payable on the next regular pay day, and the payment or settlement thereof shall include all amounts due the striking employees without abatement or reduction.

**P02** The employer shall return to each striking employee any deposit, money, or other guaranty required by him from the employee for the faithful performance of the duties of the employment.
-/

/-!
## Choices made where the text is open

- "Next regular pay day" is taken as the day number given in the header. If the strike starts on a pay day, which pay day is "next" is left to whoever fills in the facts.
- P02 says "any deposit, money, or other guaranty". It has no stated time for return. The model gives only the amount, with no due day.
- The header has no field for amounts the employer may lawfully offset. I read "without abatement or reduction" as meaning no offset.
-/

/-!
## Points a checker marked as unclear or missing

- P02 sets no time for returning the deposit; the code gives only an amount, which is consistent.
-/

namespace CaliforniaLaw.LAB.S209

/-- Facts about one striking employee under LAB 209. -/
structure Case where
  /-- P01: the employee is on strike (a strike has occurred). -/
  onStrike : Bool := false
  /-- P01: unpaid wages earned by the employee, in cents. -/
  unpaidWagesCents : Nat := 0
  /-- P01: the employer's next regular pay day, as a day number (days from any fixed epoch; same scale for all dates). -/
  nextRegularPayDay : Nat := 0
  /-- P02: deposit, money or other guaranty the employer required from the employee for faithful performance, in cents (0 if none). -/
  guarantyDepositCents : Nat := 0
  deriving DecidableEq, Repr

/-- Day number by which striking employee's unpaid wages are due: the next regular pay day (P01); none if no strike. -/
/- "In the event of any strike, the unpaid wages earned by striking employees shall become due and payable on the next regular pay day" -/
def wagesDueDay (c : Case) : Option Nat :=
  if c.onStrike then some c.nextRegularPayDay else none

/-- Cents of wages payable, including all amounts due without abatement or reduction (P01); 0 if no strike. -/
/- "the payment or settlement thereof shall include all amounts due the striking employees without abatement or reduction." -/
def wagesPayableCents (c : Case) : Nat :=
  if c.onStrike then c.unpaidWagesCents else 0

/-- Cents of deposit or guaranty the employer must return to the striking employee (P02); 0 if no strike. -/
/- "The employer shall return to each striking employee any deposit, money, or other guaranty required by him from the employee for the faithful performance of the duties of the employment." -/
def depositReturnCents (c : Case) : Nat :=
  if c.onStrike then c.guarantyDepositCents else 0

#guard wagesDueDay { onStrike := true, nextRegularPayDay := 100 } = some 100
#guard wagesDueDay { onStrike := true, nextRegularPayDay := 0 } = some 0
#guard wagesDueDay { onStrike := false, nextRegularPayDay := 100 } = none
#guard wagesPayableCents { onStrike := true, unpaidWagesCents := 123456 } = 123456
#guard wagesPayableCents { onStrike := true, unpaidWagesCents := 0 } = 0
#guard wagesPayableCents { onStrike := false, unpaidWagesCents := 123456 } = 0
#guard depositReturnCents { onStrike := true, guarantyDepositCents := 5000 } = 5000
#guard depositReturnCents { onStrike := true, guarantyDepositCents := 0 } = 0
#guard depositReturnCents { onStrike := false, guarantyDepositCents := 5000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- strike, due on next pay day (P01): due on the next regular pay day
#guard (wagesDueDay {onStrike := true, unpaidWagesCents := 50000, nextRegularPayDay := 120} == (some 120 : Option Nat))

-- strike, pay day 0 (P01): due on next regular pay day whatever its number
#guard (wagesDueDay {onStrike := true, nextRegularPayDay := 0} == (some 0 : Option Nat))

-- no strike, no due day (P01): section applies only in event of strike
#guard (wagesDueDay {onStrike := false, unpaidWagesCents := 50000, nextRegularPayDay := 120} == (none : Option Nat))

-- strike, full wages without reduction (P01): all amounts due without abatement or reduction
#guard (wagesPayableCents {onStrike := true, unpaidWagesCents := 123456, nextRegularPayDay := 10} == 123456)

-- strike, one cent (P01): no reduction
#guard (wagesPayableCents {onStrike := true, unpaidWagesCents := 1} == 1)

-- strike, no unpaid wages (P01): nothing owed
#guard (wagesPayableCents {onStrike := true, unpaidWagesCents := 0} == 0)

-- no strike, wages payable 0 (P01): header: 0 if no strike
#guard (wagesPayableCents {onStrike := false, unpaidWagesCents := 123456} == 0)

-- strike, deposit returned in full (P02): return any deposit required for faithful performance
#guard (depositReturnCents {onStrike := true, guarantyDepositCents := 25000} == 25000)

-- strike, no deposit (P02): nothing to return
#guard (depositReturnCents {onStrike := true, guarantyDepositCents := 0} == 0)

-- no strike, no deposit return (P02): applies to striking employees only
#guard (depositReturnCents {onStrike := false, guarantyDepositCents := 25000} == 0)

-- strike, wages and deposit together (P01 P02): both obligations, separately
#guard (wagesPayableCents {onStrike := true, unpaidWagesCents := 80000, guarantyDepositCents := 10000} == 80000 && depositReturnCents {onStrike := true, unpaidWagesCents := 80000, guarantyDepositCents := 10000} == 10000)

-- strike with deposit still due on pay day (P01): deposit does not change wage due date
#guard (wagesDueDay {onStrike := true, unpaidWagesCents := 80000, nextRegularPayDay := 45, guarantyDepositCents := 10000} == (some 45 : Option Nat))

end CaliforniaLaw.LAB.S209
