/-!
# Labor Code § 1030

Status: **passed**

## The law

Stats. 2019, Ch. 720, Sec. 1 (SB 142, 2019-20 session). In force from 2020-01-01.

**P01** Every employer, including the state and any political subdivision, shall provide a reasonable amount of break time to accommodate an employee desiring to express breast milk for the employee’s infant child each time the employee has need to express milk.

**P02** The break time shall, if possible, run concurrently with any break time already provided to the employee.

**P03** Break time for an employee that does not run concurrently with the rest time authorized for the employee by the applicable wage order of the Industrial Welfare Commission shall be unpaid.
-/

/-!
## Choices made where the text is open

- P03 says break time that does not run concurrently "shall be unpaid". I only call it unpaid when a lactation break is actually required (employer, and a need to express milk). Is that right?
- P02 says the break "shall, if possible" run concurrently. Whether concurrency was possible is not in the header, so a duty to arrange it is not modelled.
- "Reasonable amount of break time" is left to judgment.
- breakIsUnpaid when the employee has no need to express milk or the party is not an employer (no break exists under the section).
-/

/-!
## Points a checker marked as unclear or missing

- breakIsUnpaid requires that a lactation break exists (mustProvideBreak). That is a fair reading, because P03 governs only 'break time' under this section.
- P02 says break time runs concurrently with existing breaks 'if possible'. Whether that is possible is not a fact in the code, and the code does not model this duty.
- The code does not cover how long a 'reasonable amount' of break time is, and says so.
-/

namespace CaliforniaLaw.LAB.S1030

/-- Facts about one employee's request for lactation break time (LAB 1030). -/
structure Case where
  /-- P01: the employer is any employer, including the state or a political subdivision. -/
  isEmployer : Bool := true
  /-- P01: the employee desires to express breast milk for the employee's infant child and has need to express milk at this time. -/
  needsToExpressMilk : Bool := false
  /-- P02-P03: the break time runs concurrently with rest time already authorized for the employee by the applicable Industrial Welfare Commission wage order. -/
  runsConcurrentlyWithRestTime : Bool := false
  deriving DecidableEq, Repr

/-- True if the employer must provide a reasonable amount of break time for this need (P01). Does NOT cover how long is reasonable. -/
-- "Every employer, including the state and any political subdivision, shall provide a
-- reasonable amount of break time to accommodate an employee desiring to express breast milk
-- for the employee's infant child each time the employee has need to express milk."
def mustProvideBreak (c : Case) : Bool := c.isEmployer && c.needsToExpressMilk

/-- True if the break time is unpaid under this section (P03: break time not running concurrently with authorized rest time). False means this section does not make it unpaid. -/
-- "Break time for an employee that does not run concurrently with the rest time authorized
-- for the employee by the applicable wage order of the Industrial Welfare Commission shall be unpaid."
-- Plainest reading: there must be lactation break time (mustProvideBreak) for it to be unpaid.
def breakIsUnpaid (c : Case) : Bool := mustProvideBreak c && !c.runsConcurrentlyWithRestTime

#guard mustProvideBreak { needsToExpressMilk := true } == true
#guard mustProvideBreak {} == false
#guard mustProvideBreak { isEmployer := false, needsToExpressMilk := true } == false
#guard mustProvideBreak { needsToExpressMilk := true, runsConcurrentlyWithRestTime := true } == true
#guard breakIsUnpaid { needsToExpressMilk := true } == true
#guard breakIsUnpaid { needsToExpressMilk := true, runsConcurrentlyWithRestTime := true } == false
#guard breakIsUnpaid {} == false
#guard breakIsUnpaid { isEmployer := false, needsToExpressMilk := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employee needs to express (P01): every employer must provide break each time employee has need
#guard (mustProvideBreak {needsToExpressMilk := true} == true)

-- no need (P01): duty arises only when employee has need to express
#guard (mustProvideBreak {needsToExpressMilk := false} == false)

-- not an employer (P01): duty is on employers
#guard (mustProvideBreak {isEmployer := false, needsToExpressMilk := true} == false)

-- not employer and no need (P01): neither condition
#guard (mustProvideBreak {isEmployer := false, needsToExpressMilk := false} == false)

-- need, break concurrent with rest time (P01 P02): concurrency does not remove duty
#guard (mustProvideBreak {needsToExpressMilk := true, runsConcurrentlyWithRestTime := true} == true)

-- need, break not concurrent (P01 P02): duty applies even if not concurrent
#guard (mustProvideBreak {needsToExpressMilk := true, runsConcurrentlyWithRestTime := false} == true)

-- state employer (P01): employer including the state
#guard (mustProvideBreak {isEmployer := true, needsToExpressMilk := true} == true)

-- non-concurrent break unpaid (P03): break not concurrent with authorized rest time is unpaid
#guard (breakIsUnpaid {needsToExpressMilk := true, runsConcurrentlyWithRestTime := false} == true)

-- concurrent break not made unpaid (P03): P03 only makes non-concurrent time unpaid
#guard (breakIsUnpaid {needsToExpressMilk := true, runsConcurrentlyWithRestTime := true} == false)

-- concurrent break, explicit employer (P03): runs during rest time
#guard (breakIsUnpaid {isEmployer := true, needsToExpressMilk := true, runsConcurrentlyWithRestTime := true} == false)

-- required and unpaid together (P01 P03): must provide, and non-concurrent default makes it unpaid
#guard ((mustProvideBreak {needsToExpressMilk := true} && breakIsUnpaid {needsToExpressMilk := true}) == true)

-- required and paid together (P01 P02 P03): must provide; concurrent so not unpaid under P03
#guard ((mustProvideBreak {needsToExpressMilk := true, runsConcurrentlyWithRestTime := true} && !breakIsUnpaid {needsToExpressMilk := true, runsConcurrentlyWithRestTime := true}) == true)

end CaliforniaLaw.LAB.S1030
