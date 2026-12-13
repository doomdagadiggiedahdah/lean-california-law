/-!
# Labor Code § 1195.5

Status: **passed**

## The law

Stats. 1976, Ch. 1184. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** The Division of Labor Standards Enforcement shall determine, upon request, whether the wages of employees, which exceed the minimum wages fixed by the commission, have been correctly computed and paid.

**P02** For this purpose, the division may examine the books, reports, contracts, payrolls and other documents of the employer relative to the employment of employees.

**P03** The division shall enforce the payment of any sums found, upon examination, to be due and unpaid to the employees.
-/

/-!
## Choices made where the text is open

- Who may make the "request" in P01 (the employee, a representative, anyone)? The header only has a yes/no fact; taken as given.
- Does "wages ... exceed the minimum wages" mean the rate, or total pay in the period? Taken as the header's yes/no fact.
- Overpayment (paid more than due) is treated as 0 to enforce.
-/

/-!
## Points a checker marked as unclear or missing

- The division's discretionary power to examine records (P02) is not modeled. wagesDueCents is assumed to be the amount 'found upon examination'.
-/

namespace CaliforniaLaw.LAB.S1195_5

/-- Facts about one employee's wage-enforcement request to the Division of Labor Standards Enforcement. -/
structure Case where
  /-- A request was made to the Division to determine whether wages were correctly computed and paid (P01). -/
  requestMade : Bool := false
  /-- The employee's wages exceed the minimum wages fixed by the commission (P01). -/
  wagesExceedCommissionMinimum : Bool := false
  /-- Total wages in cents that, upon the Division's examination of the employer's books and records, were found due to the employee (P02, P03). -/
  wagesDueCents : Nat := 0
  /-- Wages in cents actually paid (P03). -/
  wagesPaidCents : Nat := 0
  deriving DecidableEq, Repr

/-- Amount in cents of due and unpaid wages the Division must enforce payment of (P03): due minus paid if the request was made and wages exceed the commission minimum, else 0. Does NOT cover interest, penalties, or minimum-wage claims. -/
-- P01: "shall determine, upon request, whether the wages of employees, which exceed the minimum
-- wages fixed by the commission, have been correctly computed and paid."
-- P03: "shall enforce the payment of any sums found, upon examination, to be due and unpaid".
def amountToEnforceCents (c : Case) : Nat :=
  if c.requestMade && c.wagesExceedCommissionMinimum then c.wagesDueCents - c.wagesPaidCents else 0

#guard (amountToEnforceCents { requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 1000, wagesPaidCents := 400 }) == 600
#guard (amountToEnforceCents { requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 1000, wagesPaidCents := 1000 }) == 0
#guard (amountToEnforceCents { requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 1000, wagesPaidCents := 999 }) == 1
#guard (amountToEnforceCents { requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 1000, wagesPaidCents := 1001 }) == 0
#guard (amountToEnforceCents { requestMade := false, wagesExceedCommissionMinimum := true, wagesDueCents := 1000, wagesPaidCents := 0 }) == 0
#guard (amountToEnforceCents { requestMade := true, wagesExceedCommissionMinimum := false, wagesDueCents := 1000, wagesPaidCents := 0 }) == 0
#guard (amountToEnforceCents { requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 0, wagesPaidCents := 0 }) == 0
#guard (amountToEnforceCents {}) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- underpaid by 40000 (P01 P03): due minus paid
#guard (amountToEnforceCents {requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 100000, wagesPaidCents := 60000} == 40000)

-- paid in full (P03): nothing unpaid
#guard (amountToEnforceCents {requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 100000, wagesPaidCents := 100000} == 0)

-- underpaid by 1 cent (P03): one cent unpaid
#guard (amountToEnforceCents {requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 100000, wagesPaidCents := 99999} == 1)

-- overpaid by 1 cent (P03): nothing due and unpaid
#guard (amountToEnforceCents {requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 100000, wagesPaidCents := 100001} == 0)

-- nothing paid (P03): all due is unpaid
#guard (amountToEnforceCents {requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 250000, wagesPaidCents := 0} == 250000)

-- no request (P01): determination upon request
#guard (amountToEnforceCents {requestMade := false, wagesExceedCommissionMinimum := true, wagesDueCents := 100000, wagesPaidCents := 60000} == 0)

-- wages not above minimum (P01): section covers wages exceeding the minimum
#guard (amountToEnforceCents {requestMade := true, wagesExceedCommissionMinimum := false, wagesDueCents := 100000, wagesPaidCents := 60000} == 0)

-- neither request nor above minimum (P01): both conditions fail
#guard (amountToEnforceCents {wagesDueCents := 100000, wagesPaidCents := 60000} == 0)

-- nothing due (P03): nothing due
#guard (amountToEnforceCents {requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 0, wagesPaidCents := 0} == 0)

-- due 1, paid 0 (P03): one cent unpaid
#guard (amountToEnforceCents {requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 1, wagesPaidCents := 0} == 1)

-- paid far more than due (P03): nothing unpaid
#guard (amountToEnforceCents {requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 5000, wagesPaidCents := 90000} == 0)

-- large underpayment (P03): 1234567 - 234567 = 1000000
#guard (amountToEnforceCents {requestMade := true, wagesExceedCommissionMinimum := true, wagesDueCents := 1234567, wagesPaidCents := 234567} == 1000000)

end CaliforniaLaw.LAB.S1195_5
