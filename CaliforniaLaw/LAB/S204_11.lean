/-!
# Labor Code § 204.11

Status: **passed**

## The law

Stats. 2017, Ch. 831, Sec. 1 (SB 490, 2017-18 session). In force from 2018-01-01.

**P01** Commission wages paid to any employee who is licensed pursuant to the Barbering and Cosmetology Act (Chapter 10 (commencing with Section 7301) of Division 3 of the Business and Professions Code) are due and payable at least twice during each calendar month on a day designated in advance by the employer as the regular payday.

**P02** For any employee who is licensed pursuant to the Barbering and Cosmetology Act (Chapter 10 (commencing with Section 7301) of Division 3 of the Business and Professions Code), wages that are paid to that employee for providing services for which such a license is required, when paid as a percentage or a flat sum portion of the sums paid to the employer by the client recipient of such service,
and for selling goods, constitute commissions, provided that the employee is paid, in every pay period in which hours are worked, a regular base hourly rate of at least two times the state minimum wage rate for all hours worked in addition to commissions paid.

**P03** The employee and employer may agree to a commission in addition to the base hourly rate.

**P04** An employee may be compensated for rest and recovery periods at a rate of pay not less than the employee’s regular base hourly rate.

**P05** Nothing in this section shall be interpreted
to limit any rights or remedies otherwise available under state or federal law, including the right to overtime compensation.
-/

/-!
## Choices made where the text is open

- If no hours were worked in the pay period, the base-rate proviso is read as not triggered, so the wages can still be commissions. A person may prefer to require the base rate in every case.
- Does the "percentage or flat sum portion of client payment" test apply to wages for selling goods too, or only to services? I apply it to both, as the header's fields suggest.
- Commissions of a licensed employee that fail the P02 definition (for example base rate under twice the minimum): I treat them as not "commission wages" for the twice-monthly payday rule, so the function returns 0. Confirm.
- "Two times the state minimum wage" is compared with the base rate as "at least" (equal passes).
- Pay period with no hours worked: the 2x base-rate proviso applies "in every pay period in which hours are worked", so with no hours it may be vacuously met (commission) or the wages may not qualify.
- minPaydaysPerMonth for a licensed employee whose pay does not qualify as commission under P02 (e.g. base rate below 2x, or not a portion of client payments): P01 speaks of "commission wages" without saying whether only P02 commissions count.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'when paid as a percentage or a flat sum portion of the sums paid to the employer by the client recipient of such service' sits inside the services clause; it is arguable that wages 'for selling goods' are commissions without that condition. The code merges services and sales into one flag and requires the portion test for both — a fair but not the only reading.
- whether P01 'commission wages' means only wages that are commissions under P02 (code: yes, so a below-2x base rate also removes the twice-monthly rule).
-/

namespace CaliforniaLaw.LAB.S204_11

/-- Facts about one employee in one pay period. -/
structure Case where
  /-- P01, P02: the employee is licensed under the Barbering and Cosmetology Act. -/
  isLicensed : Bool := false
  /-- P02: the wages are for services requiring that license, or for selling goods. -/
  wagesForLicensedServicesOrSales : Bool := false
  /-- P02: the wages are paid as a percentage or flat-sum portion of the sums paid to the employer by the client. -/
  paidAsPortionOfClientPayment : Bool := false
  /-- P02: hours were worked in this pay period. -/
  hoursWorkedInPeriod : Bool := false
  /-- P02: regular base hourly rate paid, in cents, for all hours worked. -/
  baseHourlyRateCents : Nat := 0
  /-- P02: state minimum wage rate per hour, in cents. -/
  stateMinWageCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the wages count as commissions under P02 (true = commissions). -/
/- "For any employee who is licensed ..., wages that are paid to that employee for providing services for
   which such a license is required, when paid as a percentage or a flat sum portion of the sums paid to
   the employer by the client recipient of such service, and for selling goods, constitute commissions,
   provided that the employee is paid, in every pay period in which hours are worked, a regular base
   hourly rate of at least two times the state minimum wage rate for all hours worked in addition to
   commissions paid."
   Reading: the proviso bites only in periods where hours are worked; in a period with no hours worked
   it is not triggered. The portion-of-client-payment test applies to the whole wage test (header). -/
def wagesAreCommission (c : Case) : Bool :=
  c.isLicensed && c.wagesForLicensedServicesOrSales && c.paidAsPortionOfClientPayment &&
    (!c.hoursWorkedInPeriod || decide (c.baseHourlyRateCents ≥ 2 * c.stateMinWageCents))

/-- The minimum number of paydays per calendar month on which commission wages must be paid (P01: at least twice, on a day designated in advance); 0 if this section's commission rule does not apply. It does not cover overtime or other remedies (P05). -/
/- "Commission wages paid to any employee who is licensed pursuant to the Barbering and Cosmetology Act
   ... are due and payable at least twice during each calendar month on a day designated in advance by
   the employer as the regular payday." -/
def minPaydaysPerMonth (c : Case) : Nat :=
  if c.isLicensed && wagesAreCommission c then 2 else 0

def commissionBase : Case :=
  { isLicensed := true, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true,
    hoursWorkedInPeriod := true, baseHourlyRateCents := 3000, stateMinWageCents := 1500 }

#guard wagesAreCommission commissionBase = true
#guard wagesAreCommission { commissionBase with baseHourlyRateCents := 2999 } = false
#guard wagesAreCommission { commissionBase with baseHourlyRateCents := 3001 } = true
#guard wagesAreCommission { commissionBase with isLicensed := false } = false
#guard wagesAreCommission { commissionBase with wagesForLicensedServicesOrSales := false } = false
#guard wagesAreCommission { commissionBase with paidAsPortionOfClientPayment := false } = false
#guard wagesAreCommission { commissionBase with hoursWorkedInPeriod := false, baseHourlyRateCents := 0 } = true
#guard minPaydaysPerMonth commissionBase = 2
#guard minPaydaysPerMonth { commissionBase with baseHourlyRateCents := 2999 } = 0
#guard minPaydaysPerMonth { commissionBase with isLicensed := false } = 0
#guard minPaydaysPerMonth {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- base rate exactly 2x minimum (P02): at least two times 1600 = 3200
#guard (wagesAreCommission {isLicensed := true, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1600, baseHourlyRateCents := 3200} == true)

-- base rate one cent under 2x (P02): 3199 < 3200
#guard (wagesAreCommission {isLicensed := true, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1600, baseHourlyRateCents := 3199} == false)

-- base rate one cent over 2x (P02): 3201 >= 3200
#guard (wagesAreCommission {isLicensed := true, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1600, baseHourlyRateCents := 3201} == true)

-- other minimum wage, at 2x (P02): 2 x 1650 = 3300
#guard (wagesAreCommission {isLicensed := true, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1650, baseHourlyRateCents := 3300} == true)

-- other minimum wage, one under (P02): 3299 < 3300
#guard (wagesAreCommission {isLicensed := true, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1650, baseHourlyRateCents := 3299} == false)

-- no base rate at all (P02): no base hourly rate paid in a period with hours
#guard (wagesAreCommission {isLicensed := true, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1600, baseHourlyRateCents := 0} == false)

-- base rate equal to minimum wage only (P02): must be two times, not one times
#guard (wagesAreCommission {isLicensed := true, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1600, baseHourlyRateCents := 1600} == false)

-- not licensed (P02): applies only to Barbering and Cosmetology Act licensees
#guard (wagesAreCommission {isLicensed := false, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1600, baseHourlyRateCents := 4000} == false)

-- wages not for licensed services or sales (P02): only wages for licensed services or selling goods
#guard (wagesAreCommission {isLicensed := true, wagesForLicensedServicesOrSales := false, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1600, baseHourlyRateCents := 4000} == false)

-- not paid as portion of client payment (P02): must be a percentage or flat-sum portion of client payments
#guard (wagesAreCommission {isLicensed := true, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := false, hoursWorkedInPeriod := true, stateMinWageCents := 1600, baseHourlyRateCents := 4000} == false)

-- well above 2x (P02 P03): all conditions met
#guard (wagesAreCommission {isLicensed := true, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1600, baseHourlyRateCents := 4000} == true)

-- paydays for licensed commission employee (P01 P02): commission wages due at least twice each calendar month
#guard (minPaydaysPerMonth {isLicensed := true, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1600, baseHourlyRateCents := 3200} == 2)

-- paydays, rate well above (P01): twice per month
#guard (minPaydaysPerMonth {isLicensed := true, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1600, baseHourlyRateCents := 4000} == 2)

-- paydays, unlicensed employee (P01): P01 covers only licensed employees
#guard (minPaydaysPerMonth {isLicensed := false, wagesForLicensedServicesOrSales := true, paidAsPortionOfClientPayment := true, hoursWorkedInPeriod := true, stateMinWageCents := 1600, baseHourlyRateCents := 4000} == 0)

-- paydays, nothing (P01): not licensed, rule does not apply
#guard (minPaydaysPerMonth {} == 0)

end CaliforniaLaw.LAB.S204_11
