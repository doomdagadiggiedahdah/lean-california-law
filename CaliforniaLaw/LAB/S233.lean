/-!
# Labor Code § 233

Status: **passed with doubts**

## The law

Stats. 2020, Ch. 211, Sec. 1 (AB 2017, 2019-20 session). In force from 2021-01-01.

**P01** (a) Any employer who provides sick leave for employees shall permit an employee to use in any calendar year the employee’s accrued and available sick leave entitlement, in an amount not less than the sick leave that would be accrued during six months at the employee’s then current rate of entitlement, for the reasons specified in subdivision (a) of Section 246.5.

**P02** The designation of sick leave taken for these reasons shall be made at the sole discretion of the employee.

**P03** This section does not extend the maximum period of leave to which an employee is entitled under Section 12945.2 of the Government Code or under the federal Family and Medical Leave Act of 1993 (29 U.S.C.

**P04** Sec. 2601 et seq.), regardless of whether the
employee receives sick leave compensation during that leave.

**P05** (b) As used in this section:

**P06** (1) “Employer” means any person employing another under any appointment or contract of hire and includes the state, political subdivisions of the state, and municipalities.

**P07** (2) “Family member” has the same meaning as defined in Section 245.5.

**P08** (3) (A) “Sick leave” means accrued increments of compensated leave provided by an employer to an employee as a benefit of the employment for use by the employee during an absence from the employment for any of the reasons specified in subdivision (a) of Section 246.5.

**P09** (B) “Sick leave” does not include any benefit provided under an employee
welfare benefit plan subject to the federal Employee Retirement Income Security Act of 1974 (Public Law 93-406, as amended) and does not include any insurance benefit, workers’ compensation benefit, unemployment compensation disability benefit, or benefit not payable from the employer’s general assets.

**P10** (c) An employer shall not deny an employee the right to use sick leave or discharge, threaten to discharge, demote, suspend, or in any manner discriminate against an employee for using, or attempting to exercise the right to use, sick leave to attend to an illness or the preventive care of a family member, or for any other reason specified in subdivision (a) of Section 246.5.

**P11** (d) Any employee aggrieved by a violation of this section shall be entitled to reinstatement and actual damages or one day’s pay, whichever is greater, and to appropriate equitable relief.

**P12** (e) Upon the filing of a complaint by an employee, the Labor Commissioner shall enforce this section in accordance with Chapter 4 (commencing with Section 79) of Division 1, including, but not limited to, Sections 92, 96.7, 98, and 98.1 to 98.8, inclusive.

**P13** Alternatively, an employee may bring a civil action for the remedies provided by this section in a court of competent jurisdiction.

**P14** If the employee prevails, the court may award reasonable attorney’s fees.

**P15** (f) The rights and remedies specified in this section are cumulative and nonexclusive and are in addition to any other rights or remedies afforded by contract or under other law.
-/

/-!
## Doubts

- accruedAvailableMinutes is the current balance 'before counting this request' (already reduced by leave used earlier in the year), but minUsableMinutes treats min(balance, six months' accrual) as a yearly total and the violation test compares usedThisYear + requested against it. Leave already used is thus subtracted twice, so a lawful request can be classed as beyond the protected amount. For example: Six months' accrual is 24 h. The employee used 10 h for a qualifying reason earlier in the year and now has 20 h available, and requests 12 h to care for a sick child. The section requires the employer to permit it (12 h is available and 22 h is within the 24 h yearly floor), but the facts give min(20,24)=20 and 10+12=22 > 20, so the refusal is not a violation and damages are 0.
-/

/-!
## Choices made where the text is open

- P01: "in any calendar year" and "accrued and available" can be read as a cap on use, as a floor, or both. I read the balance as the cap and six months of accrual minus leave already used this year as the floor, following the header.
- P01: if the employee has already used more than the six-month amount this year, the rule gives 0; the text does not say whether the floor is lost or just reached.
- P11: "actual damages or one day's pay, whichever is greater" is modelled as a minimum; reinstatement and equitable relief are not.
- P01/P10: whether the reason is in Section 246.5(a) is taken as one yes/no fact from the header; that section is not in the files.
- Whether minUsableMinutes is 0 when reasonIsSection246_5a is false: the floor is stated as an amount usable for 246.5(a) reasons, not as depending on the reason of a particular absence.
- Whether minMonetaryRemedyCents depends on employerProvidesSickLeave or isQualifyingSickLeave when violationOccurred is true.
-/

/-!
## Points a checker marked as unclear or missing

- P01's 'in any calendar year ... not less than' six months' accrual is read as a yearly floor reduced by leave already used this year for these reasons; a fair reading.
- reinstatement, equitable relief, discretionary attorney's fees (P14, only if the employee prevails), the employee's sole discretion over designation (P02), and the FMLA/CFRA non-extension (P03-P04) are not modelled.
- violationOccurred is a single Bool; P10's list of prohibited acts (deny, discharge, threaten, demote, suspend, discriminate) and P11's 'aggrieved' requirement are folded into it.
-/

namespace CaliforniaLaw.LAB.S233

/-- Facts about an employee's sick leave use and any violation. -/
structure Case where
  /-- Employer provides sick leave for employees. Source: P01. -/
  employerProvidesSickLeave : Bool := false
  /-- The leave counts as "sick leave" under P08-P09 (accrued compensated leave given as an employment benefit; not an ERISA plan benefit, insurance, workers' comp, unemployment disability benefit, or benefit not payable from employer's general assets). Source: P08, P09. -/
  isQualifyingSickLeave : Bool := false
  /-- The reason for the absence is one specified in Section 246.5(a) (e.g. care of self or a family member), decided as one yes/no. Source: P01, P10. -/
  reasonIsSection246_5a : Bool := false
  /-- Employee's accrued and available sick leave balance right now, in minutes. This is already reduced by leave used earlier, so it is the balance remaining. Source: P01. -/
  accruedAvailableMinutes : Nat := 0
  /-- Sick leave that would accrue during six months at the employee's current accrual rate, in minutes. Source: P01. -/
  sixMonthAccrualMinutes : Nat := 0
  /-- Minutes of sick leave already used earlier this calendar year for Section 246.5(a) reasons; counts against the yearly six-month floor (separately from the balance, which already excludes it). Source: P01. -/
  alreadyUsedThisYearMinutes : Nat := 0
  /-- The employer violated this section (e.g. denied use of sick leave or retaliated). Source: P10, P11. -/
  violationOccurred : Bool := false
  /-- Employee's actual damages from the violation, in cents. Source: P11. -/
  actualDamagesCents : Nat := 0
  /-- One day's pay of the employee, in cents. Source: P11. -/
  oneDayPayCents : Nat := 0
  deriving DecidableEq, Repr

/-- Minimum further minutes the employee must be permitted to use now for qualifying reasons: min(current balance, six-month accrual minus minutes already used this year, floored at 0). Example: floor 24h, used 10h, balance 20h gives 14h. 0 if the section does not apply. Does NOT cover FMLA/CFRA maximum leave limits. -/
/- P01: "Any employer who provides sick leave for employees shall permit an employee to use
   in any calendar year the employee's accrued and available sick leave entitlement, in an
   amount not less than the sick leave that would be accrued during six months at the
   employee's then current rate of entitlement, for the reasons specified in subdivision (a)
   of Section 246.5."  The "accrued and available" cap is the balance; the floor is six
   months of accrual less what was already used this year (Nat subtraction floors at 0).
   P08-P09: only qualifying "sick leave" counts. -/
def minUsableMinutes (c : Case) : Nat :=
  if c.employerProvidesSickLeave && c.isQualifyingSickLeave && c.reasonIsSection246_5a then
    min c.accruedAvailableMinutes (c.sixMonthAccrualMinutes - c.alreadyUsedThisYearMinutes)
  else 0

/-- Minimum money, in cents, an aggrieved employee is entitled to for a violation: the greater of actual damages or one day's pay; 0 if no violation. Does NOT cover reinstatement, equitable relief or attorney's fees. -/
/- P11: "Any employee aggrieved by a violation of this section shall be entitled to
   reinstatement and actual damages or one day's pay, whichever is greater, and to
   appropriate equitable relief." -/
def minMonetaryRemedyCents (c : Case) : Nat :=
  if c.violationOccurred then max c.actualDamagesCents c.oneDayPayCents else 0

#guard minUsableMinutes { employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 1200, sixMonthAccrualMinutes := 1440, alreadyUsedThisYearMinutes := 600 } == 840
#guard minUsableMinutes { employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 100, sixMonthAccrualMinutes := 1440, alreadyUsedThisYearMinutes := 600 } == 100
#guard minUsableMinutes { employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 1000, sixMonthAccrualMinutes := 1440, alreadyUsedThisYearMinutes := 1440 } == 0
#guard minUsableMinutes { employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 1000, sixMonthAccrualMinutes := 1440, alreadyUsedThisYearMinutes := 2000 } == 0
#guard minUsableMinutes { employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 840, sixMonthAccrualMinutes := 1440, alreadyUsedThisYearMinutes := 600 } == 840
#guard minUsableMinutes { employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 841, sixMonthAccrualMinutes := 1440, alreadyUsedThisYearMinutes := 600 } == 840
#guard minUsableMinutes { employerProvidesSickLeave := false, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 1000, sixMonthAccrualMinutes := 1440 } == 0
#guard minUsableMinutes { employerProvidesSickLeave := true, isQualifyingSickLeave := false, reasonIsSection246_5a := true, accruedAvailableMinutes := 1000, sixMonthAccrualMinutes := 1440 } == 0
#guard minUsableMinutes { employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := false, accruedAvailableMinutes := 1000, sixMonthAccrualMinutes := 1440 } == 0
#guard minMonetaryRemedyCents { violationOccurred := true, actualDamagesCents := 5000, oneDayPayCents := 20000 } == 20000
#guard minMonetaryRemedyCents { violationOccurred := true, actualDamagesCents := 30000, oneDayPayCents := 20000 } == 30000
#guard minMonetaryRemedyCents { violationOccurred := true, actualDamagesCents := 20000, oneDayPayCents := 20000 } == 20000
#guard minMonetaryRemedyCents { violationOccurred := false, actualDamagesCents := 30000, oneDayPayCents := 20000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- header example (P01): min(1200, 1440-600=840)
#guard (minUsableMinutes {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 1200, sixMonthAccrualMinutes := 1440, alreadyUsedThisYearMinutes := 600} == 840)

-- balance equals six-month floor (P01): min(2400, 2400)
#guard (minUsableMinutes {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 2400, sixMonthAccrualMinutes := 2400} == 2400)

-- balance one under floor (P01): limited to accrued and available
#guard (minUsableMinutes {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 2399, sixMonthAccrualMinutes := 2400} == 2399)

-- balance one over floor (P01): floor is six months of accrual
#guard (minUsableMinutes {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 2401, sixMonthAccrualMinutes := 2400} == 2400)

-- used exactly the floor (P01): yearly floor exhausted
#guard (minUsableMinutes {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 5000, sixMonthAccrualMinutes := 2400, alreadyUsedThisYearMinutes := 2400} == 0)

-- used one under the floor (P01): 2400-2399=1
#guard (minUsableMinutes {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 5000, sixMonthAccrualMinutes := 2400, alreadyUsedThisYearMinutes := 2399} == 1)

-- used over the floor (P01): floored at 0
#guard (minUsableMinutes {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 5000, sixMonthAccrualMinutes := 2400, alreadyUsedThisYearMinutes := 2401} == 0)

-- zero balance (P01): nothing accrued and available
#guard (minUsableMinutes {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 0, sixMonthAccrualMinutes := 2400} == 0)

-- employer provides no sick leave (P01): applies only to employers who provide sick leave
#guard (minUsableMinutes {isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 2400, sixMonthAccrualMinutes := 2400} == 0)

-- leave is not sick leave (P01 P09): excluded benefits are not sick leave
#guard (minUsableMinutes {employerProvidesSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 2400, sixMonthAccrualMinutes := 2400} == 0)

-- balance and remaining floor both limit equally (P01): min(840, 840)
#guard (minUsableMinutes {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, accruedAvailableMinutes := 840, sixMonthAccrualMinutes := 1440, alreadyUsedThisYearMinutes := 600} == 840)

-- remedy damages greater (P11): greater of the two
#guard (minMonetaryRemedyCents {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, violationOccurred := true, actualDamagesCents := 30001, oneDayPayCents := 30000} == 30001)

-- remedy day's pay greater (P11): one day's pay greater
#guard (minMonetaryRemedyCents {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, violationOccurred := true, actualDamagesCents := 29999, oneDayPayCents := 30000} == 30000)

-- remedy equal (P11): equal amounts
#guard (minMonetaryRemedyCents {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, violationOccurred := true, actualDamagesCents := 30000, oneDayPayCents := 30000} == 30000)

-- remedy zero damages (P11): one day's pay floor
#guard (minMonetaryRemedyCents {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, violationOccurred := true, oneDayPayCents := 25000} == 25000)

-- no violation (P11): only aggrieved by a violation
#guard (minMonetaryRemedyCents {employerProvidesSickLeave := true, isQualifyingSickLeave := true, reasonIsSection246_5a := true, actualDamagesCents := 50000, oneDayPayCents := 30000} == 0)

end CaliforniaLaw.LAB.S233
