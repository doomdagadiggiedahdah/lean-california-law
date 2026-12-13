/-!
# Labor Code § 1194.5

Status: **passed**

## The law

Stats. 1972, Ch. 1122. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** In any case in which a person employing an employee has willfully violated any of the laws, regulations, or orders governing the wages, hours of work, or working conditions of such employee, the division may seek, in a court of competent jurisdiction, and the court may grant, an injunction against any further violations of any such laws, regulations, or orders by such person.
-/

/-!
## Choices made where the text is open

- What does "willfully" require (knowledge, intent, reckless disregard)? The header collapses it into one yes/no fact, `willfulViolation`.
- The header has no field showing the violated law concerns wages, hours or working conditions, or that the plaintiff is "the division". It treats those as already true. Should they be separate facts?
- "May seek" and "may grant" are permissive. The rule only says the injunction is available, not that it will be granted.
-/

/-!
## Points a checker marked as unclear or missing

- These are all folded into the one willfulViolation flag: an employer of an employee, willfulness, and a violation that concerns wages, hours or working conditions. The model cannot express a willful violation of some other kind of law, or a non-willful violation, separately. The flag's meaning covers this, so no answer changes when it is set correctly.
-/

namespace CaliforniaLaw.LAB.S1194_5

/-- A possible injunction request against an employer (P01). -/
structure Case where
  /-- The person employing an employee has willfully violated laws, regulations or orders
  governing the employee's wages, hours of work or working conditions (P01). -/
  willfulViolation : Bool := false
  deriving DecidableEq, Repr

/-- Whether the division may seek, and a court may grant, an injunction against further
violations (P01). Whether the court actually grants it is discretionary and not covered. -/
/- "In any case in which a person employing an employee has willfully violated any of the
laws, regulations, or orders governing the wages, hours of work, or working conditions of
such employee, the division may seek, in a court of competent jurisdiction, and the court
may grant, an injunction against any further violations". -/
def injunctionAvailable (c : Case) : Bool := c.willfulViolation

#guard injunctionAvailable { willfulViolation := true } == true
#guard injunctionAvailable { willfulViolation := false } == false
#guard injunctionAvailable {} == false
#guard !injunctionAvailable {}
#guard injunctionAvailable ({ willfulViolation := true } : Case)
#guard (injunctionAvailable { willfulViolation := true } && !injunctionAvailable {}) == true
#guard (injunctionAvailable {} || injunctionAvailable { willfulViolation := true }) == true
#guard (injunctionAvailable {} || injunctionAvailable { willfulViolation := false }) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- willful violation (P01): willful violation of wage/hour/condition laws lets division seek injunction
#guard (injunctionAvailable {willfulViolation := true} == true)

-- no willful violation (P01): section requires a willful violation
#guard (injunctionAvailable {willfulViolation := false} == false)

-- default case (P01): default has no willful violation
#guard (injunctionAvailable {} == false)

-- anonymous constructor true (P01): willful violation
#guard (injunctionAvailable ⟨true⟩ == true)

-- anonymous constructor false (P01): no willful violation
#guard (injunctionAvailable ⟨false⟩ == false)

-- decide true (P01): willful violation
#guard (decide (injunctionAvailable {willfulViolation := true} = true))

-- decide false (P01): no willful violation
#guard (decide (injunctionAvailable {willfulViolation := false} = false))

-- negation of non-willful (P01): not available without willfulness
#guard (!(injunctionAvailable {willfulViolation := false}))

-- results differ (P01): willfulness is the deciding condition
#guard (injunctionAvailable {willfulViolation := true} != injunctionAvailable {willfulViolation := false})

-- willful implies available (P01): willful yes, default no
#guard (injunctionAvailable {willfulViolation := true} && !(injunctionAvailable {}))

-- equals willful flag (true) (P01): willful violation
#guard (injunctionAvailable {willfulViolation := true} == (true : Bool))

-- equals willful flag (false) (P01): no willful violation
#guard (injunctionAvailable {willfulViolation := false} == (false : Bool))

end CaliforniaLaw.LAB.S1194_5
