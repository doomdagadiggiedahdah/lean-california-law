/-!
# Labor Code § 1033

Status: **passed**

## The law

Stats. 2019, Ch. 720, Sec. 3 (SB 142, 2019-20 session). In force from 2020-01-01.

**P01** (a) The denial of reasonable break time or adequate space to express milk in accordance with this chapter shall be deemed a failure to comply for purposes of Section 226.7.

**P02** An aggrieved employee may file a complaint under this subdivision with the Labor Commissioner pursuant to Section 98.

**P03** (b) An employer shall not discharge, or in any other manner discriminate or retaliate against, an employee for exercising or attempting to exercise any right protected under this chapter.

**P04** This subdivision is not intended to limit or expand an employee’s rights pursuant to Section 98.6.

**P05** An aggrieved employee may file a complaint under this subdivision with the Labor
Commissioner pursuant to Section 98.7.

**P06** (c) An employee may report a violation of this chapter to the Labor Commissioner’s field enforcement unit.

**P07** If, upon inspection or investigation, the Labor Commissioner determines that a violation of this chapter has occurred, the Labor Commissioner may issue a citation and may impose a civil penalty in the amount of one hundred dollars ($100) for each day that an employee is denied reasonable break time or adequate space to express milk in violation of this chapter.

**P08** The procedures for issuing, contesting, and enforcing judgments for citations or civil penalties issued by the Labor Commissioner for violations of this chapter shall be the same as those set forth in Section 1197.1.

**P09** (d) Notwithstanding any other provision of this code,
violations
of this chapter shall not be misdemeanors under this code.
-/

/-!
## Points a checker marked as unclear or missing

- P07 says the Commissioner 'may impose' a $100 per day penalty. The code returns it as the maximum, which fits the discretionary 'may'.
- The penalty is $100 'for each day that an employee is denied'. With several employees denied on the same day, the penalty should probably count employee-days, but there is only one daysDenied field. Total employee-days must be entered to get the right figure.
- P01-P06, P08 and P09 (Section 226.7 treatment, retaliation ban, complaint routes, procedures, no misdemeanor) are not modeled.
-/

namespace CaliforniaLaw.LAB.S1033

/-- Facts about a lactation accommodation violation. -/
structure Case where
  /-- Upon inspection or investigation the Labor Commissioner determined a violation of this chapter occurred (P07). -/
  commissionerDeterminedViolation : Bool := false
  /-- Number of days the employee was denied reasonable break time or adequate space to express milk (P07). -/
  daysDenied : Nat := 0
  deriving DecidableEq, Repr

/-- Maximum civil penalty in cents the Labor Commissioner may impose ($100 per day of denial, P07); 0 if no violation was determined. Does NOT cover Sec. 226.7 pay, retaliation remedies, or whether the Commissioner chooses to cite. -/
-- "If, upon inspection or investigation, the Labor Commissioner determines that a violation of
-- this chapter has occurred, the Labor Commissioner may issue a citation and may impose a civil
-- penalty in the amount of one hundred dollars ($100) for each day that an employee is denied
-- reasonable break time or adequate space to express milk in violation of this chapter."
def maxCivilPenaltyCents (c : Case) : Nat :=
  if c.commissionerDeterminedViolation then 10000 * c.daysDenied else 0

#guard maxCivilPenaltyCents {} = 0
#guard maxCivilPenaltyCents { commissionerDeterminedViolation := true, daysDenied := 1 } = 10000
#guard maxCivilPenaltyCents { commissionerDeterminedViolation := true, daysDenied := 0 } = 0
#guard maxCivilPenaltyCents { commissionerDeterminedViolation := true, daysDenied := 5 } = 50000
#guard maxCivilPenaltyCents { commissionerDeterminedViolation := false, daysDenied := 5 } = 0
#guard maxCivilPenaltyCents { commissionerDeterminedViolation := true, daysDenied := 30 } = 300000
#guard maxCivilPenaltyCents { commissionerDeterminedViolation := true, daysDenied := 2 } = 20000
#guard maxCivilPenaltyCents { daysDenied := 100 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- defaults (P07): no determination
#guard (maxCivilPenaltyCents {} == 0)

-- determined, 0 days (P07): $100 x 0
#guard (maxCivilPenaltyCents {commissionerDeterminedViolation := true, daysDenied := 0} == 0)

-- determined, 1 day (P07): $100
#guard (maxCivilPenaltyCents {commissionerDeterminedViolation := true, daysDenied := 1} == 10000)

-- determined, 2 days (P07): $200
#guard (maxCivilPenaltyCents {commissionerDeterminedViolation := true, daysDenied := 2} == 20000)

-- determined, 7 days (P07): $700
#guard (maxCivilPenaltyCents {commissionerDeterminedViolation := true, daysDenied := 7} == 70000)

-- determined, 10 days (P07): $1,000
#guard (maxCivilPenaltyCents {commissionerDeterminedViolation := true, daysDenied := 10} == 100000)

-- determined, 30 days (P07): $3,000
#guard (maxCivilPenaltyCents {commissionerDeterminedViolation := true, daysDenied := 30} == 300000)

-- determined, 100 days (P07): $10,000
#guard (maxCivilPenaltyCents {commissionerDeterminedViolation := true, daysDenied := 100} == 1000000)

-- determined, 365 days (P07): $36,500
#guard (maxCivilPenaltyCents {commissionerDeterminedViolation := true, daysDenied := 365} == 3650000)

-- not determined, 5 days (P07): requires determination
#guard (maxCivilPenaltyCents {commissionerDeterminedViolation := false, daysDenied := 5} == 0)

-- not determined, 1 day (P07): requires determination
#guard (maxCivilPenaltyCents {commissionerDeterminedViolation := false, daysDenied := 1} == 0)

-- not determined, 365 days (P07): requires determination
#guard (decide (maxCivilPenaltyCents {commissionerDeterminedViolation := false, daysDenied := 365} = 0))

end CaliforniaLaw.LAB.S1033
