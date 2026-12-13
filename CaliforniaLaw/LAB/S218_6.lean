/-!
# Labor Code § 218.6

Status: **passed with doubts**

## The law

Stats. 2000, Ch. 876, Sec. 5 (AB 2509, 1999-00 session). In force from 2001-01-01.

**P01** In any action brought for the nonpayment of wages, the court shall award interest on all due and unpaid wages at the rate of interest specified in subdivision (b) of Section 3289 of the Civil Code, which shall accrue from the date that the wages were due and payable as provided in Part 1 (commencing with Section 200) of Division 2.
-/

/-!
## Doubts

- Interest accrues on each unpaid wage amount from the date that amount was due and payable. The facts allow only one total (unpaidWagesCents) and one accrual period (daysSinceDue), so unpaid wages from several pay periods with different due dates cannot be expressed. Any single date chosen gives the wrong interest. For example: An employee is owed $1,000 from a paycheck due 400 days ago and $1,000 from one due 30 days ago. At 10%, the section gives about $109.59 + $8.22 = $117.81. Using unpaidWagesCents = 200000 with either date gives $219.18 or $16.44. A suit for unpaid wages over several pay periods is the ordinary case this section was written for.
-/

/-!
## Choices made where the text is open

- Interest is read as simple interest, accruing from the due date, on all unpaid wages (as the header defines it). The text does not say simple or compound.
- The rate comes from Civil Code 3289(b), which is outside this section. It is taken as an input.
-/

/-!
## Points a checker marked as unclear or missing

- The section gives a rate but does not say simple vs. compound interest or how to round. The code uses simple interest on a 365-day year, rounded down to the cent. That is a fair reading.
- Case holds one unpaid-wage amount and one due date. Wages that fell due on different dates, or were paid in part over time, need one Case per installment. The section requires interest from each wage's own due date.
- The rate comes from Civil Code 3289(b) and is passed in as input, so the code can't check whether it is the right figure.
-/

namespace CaliforniaLaw.LAB.S218_6

/-- Facts of an action for nonpayment of wages. -/
structure Case where
  /-- The action is one brought for the nonpayment of wages (P01). -/
  isWageAction : Bool := false
  /-- Due and unpaid wages, in cents (P01). -/
  unpaidWagesCents : Nat := 0
  /-- Whole days from the date the wages were due and payable to the date interest is computed to (P01). -/
  daysSinceDue : Nat := 0
  /-- The annual interest rate in basis points (1% = 100) specified in Civil Code Section 3289(b), looked up elsewhere (P01). -/
  annualRateBasisPoints : Nat := 0
  deriving DecidableEq, Repr

/-- Interest in cents the court must award: simple interest, unpaid wages times annual rate times days over 365, rounded down; 0 if not a wage action (P01). Does not cover the wages or other penalties. -/
-- "In any action brought for the nonpayment of wages, the court shall award interest on
-- all due and unpaid wages at the rate ... specified in subdivision (b) of Section 3289 of
-- the Civil Code, which shall accrue from the date that the wages were due and payable".
-- Simple interest per the header; rate in basis points so divide by 10000, days by 365.
def interestCents (c : Case) : Nat :=
  if c.isWageAction then
    c.unpaidWagesCents * c.annualRateBasisPoints * c.daysSinceDue / (10000 * 365)
  else 0

#guard interestCents { isWageAction := true, unpaidWagesCents := 100000, daysSinceDue := 365, annualRateBasisPoints := 1000 } == 10000
#guard interestCents { isWageAction := true, unpaidWagesCents := 100000, daysSinceDue := 364, annualRateBasisPoints := 1000 } == 9972
#guard interestCents { isWageAction := true, unpaidWagesCents := 100000, daysSinceDue := 366, annualRateBasisPoints := 1000 } == 10027
#guard interestCents { isWageAction := true, unpaidWagesCents := 100000, daysSinceDue := 0, annualRateBasisPoints := 1000 } == 0
#guard interestCents { isWageAction := false, unpaidWagesCents := 100000, daysSinceDue := 365, annualRateBasisPoints := 1000 } == 0
#guard interestCents { isWageAction := true, unpaidWagesCents := 0, daysSinceDue := 365, annualRateBasisPoints := 1000 } == 0
#guard interestCents { isWageAction := true, unpaidWagesCents := 100000, daysSinceDue := 365, annualRateBasisPoints := 0 } == 0
#guard interestCents { isWageAction := true, unpaidWagesCents := 1, daysSinceDue := 1, annualRateBasisPoints := 1 } == 0
#guard interestCents { isWageAction := true, unpaidWagesCents := 3650000, daysSinceDue := 1, annualRateBasisPoints := 10000 } == 10000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one year at 10% (P01): 100000*1000*365/(10000*365) = 10000
#guard (interestCents {isWageAction := true, unpaidWagesCents := 100000, daysSinceDue := 365, annualRateBasisPoints := 1000} == 10000)

-- two years at 10% (P01): simple interest doubles over two years
#guard (interestCents {isWageAction := true, unpaidWagesCents := 100000, daysSinceDue := 730, annualRateBasisPoints := 1000} == 20000)

-- one day rounds down (P01): 100000000/3650000 = 27.39, floor 27
#guard (interestCents {isWageAction := true, unpaidWagesCents := 100000, daysSinceDue := 1, annualRateBasisPoints := 1000} == 27)

-- exactly 10 cents in one day (P01): 36500000/3650000 = 10 exactly
#guard (interestCents {isWageAction := true, unpaidWagesCents := 36500, daysSinceDue := 1, annualRateBasisPoints := 1000} == 10)

-- one cent under the boundary (P01): 36499000/3650000 = 9.9997, floor 9
#guard (interestCents {isWageAction := true, unpaidWagesCents := 36499, daysSinceDue := 1, annualRateBasisPoints := 1000} == 9)

-- one cent over the boundary (P01): 36501000/3650000 = 10.0003, floor 10
#guard (interestCents {isWageAction := true, unpaidWagesCents := 36501, daysSinceDue := 1, annualRateBasisPoints := 1000} == 10)

-- 30 days on $500 (P01): 1500000000/3650000 = 410.96, floor 410
#guard (interestCents {isWageAction := true, unpaidWagesCents := 50000, daysSinceDue := 30, annualRateBasisPoints := 1000} == 410)

-- zero days since due (P01): interest accrues from the due date; none yet
#guard (interestCents {isWageAction := true, unpaidWagesCents := 100000, daysSinceDue := 0, annualRateBasisPoints := 1000} == 0)

-- no unpaid wages (P01): interest is on due and unpaid wages only
#guard (interestCents {isWageAction := true, unpaidWagesCents := 0, daysSinceDue := 365, annualRateBasisPoints := 1000} == 0)

-- not a wage action (P01): applies only in an action for nonpayment of wages
#guard (interestCents {isWageAction := false, unpaidWagesCents := 100000, daysSinceDue := 365, annualRateBasisPoints := 1000} == 0)

-- 7% one year (P01): 200000*700/10000 = 14000
#guard (interestCents {isWageAction := true, unpaidWagesCents := 200000, daysSinceDue := 365, annualRateBasisPoints := 700} == 14000)

-- default case (P01): not a wage action
#guard (interestCents {} == 0)

end CaliforniaLaw.LAB.S218_6
