/-!
# Labor Code § 1073

Status: **passed**

## The law

Stats. 2003, Ch. 103, Sec. 1 (SB 158, 2003-04 session). In force from 2004-01-01.

**P01** (a) An employee who was not offered employment or who has been discharged in violation of this chapter, or his or her agent, may bring an action against the successor contractor or subcontractor in any superior court having jurisdiction over the successor contractor or subcontractor.

**P02** Upon finding a violation of this chapter, the court shall order reinstatement to employment with the successor contractor or subcontractor and award backpay, including the value of benefits, for each day of violation.

**P03** A violation of this chapter continues for each day that the successor contractor or subcontractor fails to employ the employee, within the period agreed to pursuant to Section 1072.

**P04** (b) The court may preliminarily or permanently enjoin the continued violation of this chapter.

**P05** (c) If the employee prevails in an action brought under this chapter, the court shall award the employee reasonable attorney’s fees and costs as part of the costs recoverable.
-/

/-!
## Choices made where the text is open

- Reinstatement (P02) has no header function, so it is not modelled.
- Fees (P05) depend only on the employee prevailing; I do not also require violationFound.
- Backpay is the daily wage plus daily benefits times the violation days. The text does not say how the daily value is set when pay varies.
- Employee marked as prevailing while no violation is found (or violation found but not prevailing): the two fields conflict, and the section does not say which governs the fee award.
-/

/-!
## Points a checker marked as unclear or missing

- The mandatory reinstatement order (P02) and the discretionary injunction (P04) are not modeled. Standing (the employee or their agent, P01) and the forum are not modeled either.
- The facts take only days already restricted to the Section 1072 period (daysNotEmployedInPeriod), so the code cannot check the P03 'within the period agreed' limit itself. It trusts the input.
-/

namespace CaliforniaLaw.LAB.S1073

/-- Facts about one employee's action against a successor contractor or subcontractor (P01-P05). -/
structure Case where
  /-- The employee was not offered employment, or was discharged, in violation of this chapter (P01). Whether the court finds a violation is this one yes/no field. -/
  violationFound : Bool := false
  /-- Number of days, within the period agreed to pursuant to Section 1072, on which the successor contractor or subcontractor failed to employ the employee (P03). Days. -/
  daysNotEmployedInPeriod : Nat := 0
  /-- Value of the employee's pay for one day, in cents (P02). -/
  dailyWageCents : Nat := 0
  /-- Value of the employee's benefits for one day, in cents (P02). -/
  dailyBenefitsCents : Nat := 0
  /-- The employee prevailed in the action brought under this chapter (P05). -/
  employeePrevailed : Bool := false
  deriving DecidableEq, Repr

/-- Number of days of violation (P03). 0 if no violation is found. Does NOT cover the amount of money. -/
-- P03: "A violation of this chapter continues for each day that the successor contractor or
-- subcontractor fails to employ the employee, within the period agreed to pursuant to Section 1072."
def violationDays (c : Case) : Nat :=
  if c.violationFound then c.daysNotEmployedInPeriod else 0

/-- Mandatory backpay including the value of benefits, in cents, for every day of violation (P02). 0 if no violation found. Does NOT cover attorney's fees, costs or reinstatement. -/
-- P02: "the court shall order reinstatement ... and award backpay, including the value of benefits,
-- for each day of violation."
def backpayCents (c : Case) : Nat :=
  violationDays c * (c.dailyWageCents + c.dailyBenefitsCents)

/-- Whether the court must award the employee reasonable attorney's fees and costs (P05): 1 if yes, 0 if no. Does NOT cover the amount. -/
-- P05: "If the employee prevails in an action brought under this chapter, the court shall award the
-- employee reasonable attorney's fees and costs as part of the costs recoverable."
def mustAwardFees (c : Case) : Nat :=
  if c.employeePrevailed then 1 else 0

#guard violationDays ({ violationFound := true, daysNotEmployedInPeriod := 10 } : Case) == 10
#guard violationDays ({ violationFound := false, daysNotEmployedInPeriod := 10 } : Case) == 0
#guard violationDays ({ violationFound := true, daysNotEmployedInPeriod := 0 } : Case) == 0
#guard backpayCents ({ violationFound := true, daysNotEmployedInPeriod := 10, dailyWageCents := 10000, dailyBenefitsCents := 2500 } : Case) == 125000
#guard backpayCents ({ violationFound := true, daysNotEmployedInPeriod := 1, dailyWageCents := 10000, dailyBenefitsCents := 0 } : Case) == 10000
#guard backpayCents ({ violationFound := false, daysNotEmployedInPeriod := 10, dailyWageCents := 10000, dailyBenefitsCents := 2500 } : Case) == 0
#guard backpayCents ({ violationFound := true, daysNotEmployedInPeriod := 0, dailyWageCents := 10000, dailyBenefitsCents := 2500 } : Case) == 0
#guard mustAwardFees ({ employeePrevailed := true } : Case) == 1
#guard mustAwardFees ({ employeePrevailed := false } : Case) == 0
#guard mustAwardFees ({ employeePrevailed := true, violationFound := true } : Case) == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no violation found, days ignored (P02 P03): days of violation only count upon finding a violation
#guard (violationDays {violationFound := false, daysNotEmployedInPeriod := 10} == 0)

-- violation, 10 days not employed (P03): violation continues for each day the successor fails to employ within the period
#guard (violationDays {violationFound := true, daysNotEmployedInPeriod := 10} == 10)

-- violation, 1 day (P03): one day of failure to employ is one day of violation
#guard (violationDays {violationFound := true, daysNotEmployedInPeriod := 1} == 1)

-- violation, 0 days (P03): no days of failure to employ in the period
#guard (violationDays {violationFound := true, daysNotEmployedInPeriod := 0} == 0)

-- backpay 10 days wage plus benefits (P02 P03): 10 x (20000 + 5000) = 250000; backpay includes value of benefits for each day
#guard (backpayCents {violationFound := true, daysNotEmployedInPeriod := 10, dailyWageCents := 20000, dailyBenefitsCents := 5000} == 250000)

-- backpay 30 days (P02 P03): 30 x 12500 = 375000
#guard (backpayCents {violationFound := true, daysNotEmployedInPeriod := 30, dailyWageCents := 10000, dailyBenefitsCents := 2500} == 375000)

-- backpay benefits only (P02): backpay includes the value of benefits
#guard (backpayCents {violationFound := true, daysNotEmployedInPeriod := 1, dailyWageCents := 0, dailyBenefitsCents := 3000} == 3000)

-- backpay wage only (P02): one day of wages
#guard (backpayCents {violationFound := true, daysNotEmployedInPeriod := 1, dailyWageCents := 15000, dailyBenefitsCents := 0} == 15000)

-- backpay no violation (P02): backpay is ordered only upon finding a violation
#guard (backpayCents {violationFound := false, daysNotEmployedInPeriod := 10, dailyWageCents := 20000, dailyBenefitsCents := 5000} == 0)

-- backpay violation zero days (P02 P03): no days of violation, nothing per day
#guard (backpayCents {violationFound := true, daysNotEmployedInPeriod := 0, dailyWageCents := 20000, dailyBenefitsCents := 5000} == 0)

-- employee prevailed, fees mandatory (P05): court shall award fees and costs if employee prevails
#guard (mustAwardFees {violationFound := true, employeePrevailed := true, daysNotEmployedInPeriod := 5} == 1)

-- employee did not prevail (P05): fee award is mandatory only if the employee prevails
#guard (mustAwardFees {violationFound := false, employeePrevailed := false} == 0)

end CaliforniaLaw.LAB.S1073
