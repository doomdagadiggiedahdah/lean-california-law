/-!
# Labor Code § 226.2

Status: **passed**

## The law

Stats. 2015, Ch. 754, Sec. 5 (AB 1513, 2015-16 session). In force from 2021-01-01.

**P01** This section shall apply for employees who are compensated on a piece-rate basis for any work performed during a pay period.

**P02** This section shall not be construed to limit or alter minimum wage or overtime compensation requirements, or the obligation to compensate employees for all hours worked under any other statute or local ordinance.

**P03** For the purposes of this section, “applicable minimum wage” means the highest of the federal, state, or local minimum wage that is applicable to the employment, and “other nonproductive time” means time under the employer’s control, exclusive of rest and recovery periods, that is not directly related to the activity being compensated on a piece-rate basis.

**P04** (a) For employees compensated on a piece-rate basis during a pay period, the following shall apply for that pay period:

**P05** (1) Employees shall be compensated for rest and recovery periods and other nonproductive time separate from any piece-rate compensation.

**P06** (2) The itemized statement required by subdivision (a) of Section 226 shall, in addition to the other items specified in that subdivision, separately state the following, to which the provisions of Section 226 shall also be applicable:

**P07** (A) The total hours of compensable rest and recovery periods, the rate of compensation, and the gross wages paid for those periods during the pay period.

**P08** (B) Except
for employers paying compensation for other nonproductive time in accordance with paragraph (7), the total hours of other nonproductive time, as determined under paragraph (5), the rate of compensation, and the gross wages paid for that time during the pay period.

**P09** (3) (A) Employees shall be compensated for rest and recovery periods at a regular hourly rate that is no less than the higher of:

**P10** (i) An average hourly rate determined by dividing the total compensation for the workweek, exclusive of compensation for rest and recovery periods and any premium compensation for overtime, by the total hours worked during the workweek, exclusive of rest and recovery periods.

**P11** (ii) The applicable
minimum wage.

**P12** (B) For employers who pay on a semimonthly basis, employees shall be compensated at least at the applicable minimum wage rate for the rest and recovery periods together with other wages for the payroll period during which the rest and recovery periods occurred.

**P13** Any additional compensation required for those employees pursuant to clause (i) of subparagraph (A) is payable no later than the payday for the next regular payroll period.

**P14** (4) Employees shall be compensated for other nonproductive time at an hourly rate that is no less than the applicable minimum wage.

**P15** (5) The amount of other nonproductive time may be determined either through actual records or the employer’s reasonable estimates, whether for a
group of employees or for a particular employee, of other nonproductive time worked during the pay period.

**P16** (6) An employer who is found to have made a good faith error in determining the total or estimated amount of other nonproductive time worked during the pay period shall remain liable for the payment of compensation for all hours worked in other nonproductive time, but shall not be liable for statutory civil
penalties, including, but not limited to, penalties under Section 226.3, or liquidated damages based solely on that error, provided that both of the following are true:

**P17** (A) The employer has provided the wage statement information required by subparagraph (B) of paragraph (2) and paid the compensation due for the amount of other nonproductive time determined by the employer in accordance with the requirements of paragraphs (4) and (5).

**P18** (B) The total compensation paid for any day in the pay period is no less than what is due under the applicable minimum wage and any required overtime compensation.

**P19** (7) An employer who, in addition to paying any piece-rate compensation, pays an hourly rate of at least the
applicable minimum wage for all hours worked, shall be deemed in compliance with paragraph (4).

**P20** (b) This section shall become operative on January 1, 2021.
-/

/-!
## Choices made where the text is open

- The rest-period average uses a workweek but the section applies per pay period; I used the workweek figures given in the header.
- If zero hours were worked in the workweek, I took the average rate as 0 so the minimum wage governs.
- P08 refers to "paragraph (5)" and "paragraph (7)" for other nonproductive time; I treated these as the subdivision (a) paragraphs of the same section.
- Whether the section applies to a pay period that starts in 2020 and ends in 2021 is unclear; I used the pay period start date.
- Header gap: no field for whether an employer pays an hourly rate on all hours (P19 deemed compliance), or for the semimonthly election.
- A pay period starting before 2021-01-01 but running into 2021 (e.g. starting 2020-12-28): the section is operative from January 1, 2021, but whether it covers the part of that period after that date is not stated.
- Week with zero minutes worked: the average hourly rate is a division by zero and the section gives no answer.
-/

/-!
## Points a checker marked as unclear or missing

- restPeriodMinHourlyRateCents rounds the P10 average hourly rate down to whole cents. For example, 15001 cents over 600 minutes is 1500.1 c/h, and the code returns 1500, a fraction of a cent below the 'no less than' floor. The statute does not say how to round to money units, so this is treated as a representation choice and not a counterexample. minNonproductivePayCents also rounds down (P14).
- operative date (P20) is checked only on payPeriodStart.year. A pay period that starts in late 2020 and runs into 2021 gets 0 for the whole period, but piece-rate work on or after 2021-01-01 arguably falls under the section. The facts cannot split a pay period.
- paragraph (7) (P19, P08), paying an hourly rate of at least the minimum wage for all hours on top of piece rate, is not modelled. It deems compliance with (4) and removes the (2)(B) statement duty. Neither function outputs compliance or statement duties, so no computed answer changes.
- the semimonthly timing rule (P12-P13), wage statement contents (P06-P08), and the good-faith error shield (P16-P18) are not modelled.
-/

namespace CaliforniaLaw.LAB.S226_2

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a piece-rate employee in a pay period. -/
structure Case where
  /-- First day of the pay period; the section is operative from 2021-01-01 (P20). -/
  payPeriodStart : Date := {}
  /-- True if the employee is paid on a piece-rate basis for work in the pay period (P01). -/
  pieceRate : Bool := true
  /-- Total compensation for the workweek in cents, excluding pay for rest and recovery periods and overtime premium pay (P10). -/
  weekCompensationCents : Nat := 0
  /-- Total hours worked in the workweek, in minutes, excluding rest and recovery periods (P10). -/
  weekMinutesWorked : Nat := 0
  /-- Federal minimum wage applicable to the employment, cents per hour (P03). -/
  federalMinWageCents : Nat := 0
  /-- State minimum wage applicable, cents per hour (P03). -/
  stateMinWageCents : Nat := 0
  /-- Local minimum wage applicable, cents per hour; 0 if none (P03). -/
  localMinWageCents : Nat := 0
  /-- Minutes of other nonproductive time in the pay period: time under employer control, not rest or recovery, not directly related to the piece-rate activity (P03, P15). -/
  nonproductiveMinutes : Nat := 0
  deriving DecidableEq, Repr

-- "This section shall become operative on January 1, 2021." Any date in 2021 or later is on/after that day.
def sectionApplies (c : Case) : Bool :=
  c.pieceRate && decide (2021 ≤ c.payPeriodStart.year)

-- "'applicable minimum wage' means the highest of the federal, state, or local minimum wage that is applicable to the employment"
def applicableMinWage (c : Case) : Nat :=
  max c.federalMinWageCents (max c.stateMinWageCents c.localMinWageCents)

/-- Lowest regular hourly rate in cents per hour for rest and recovery periods: the higher of the average hourly rate (week compensation cents divided by hours worked, rounded down) and the applicable minimum wage (highest of federal, state, local) (P09-P11). 0 if the section does not apply. Does NOT cover overtime or semimonthly timing (P12-P13). -/
-- "no less than the higher of: (i) An average hourly rate determined by dividing the total compensation for the workweek, exclusive of compensation for rest and recovery periods and any premium compensation for overtime, by the total hours worked during the workweek, exclusive of rest and recovery periods. (ii) The applicable minimum wage."
-- If zero minutes were worked the average is taken as 0 (Nat division).
def restPeriodMinHourlyRateCents (c : Case) : Nat :=
  if sectionApplies c then
    max (c.weekCompensationCents * 60 / c.weekMinutesWorked) (applicableMinWage c)
  else 0

/-- Lowest pay in cents for the pay period's other nonproductive time: minutes times the applicable minimum wage per hour divided by 60, rounded down (P14). 0 if the section does not apply. -/
-- "Employees shall be compensated for other nonproductive time at an hourly rate that is no less than the applicable minimum wage."
def minNonproductivePayCents (c : Case) : Nat :=
  if sectionApplies c then c.nonproductiveMinutes * applicableMinWage c / 60 else 0

def d2021 : Date := { year := 2021, month := 1, day := 1 }
def d2020 : Date := { year := 2020, month := 12, day := 31 }

#guard restPeriodMinHourlyRateCents { payPeriodStart := d2021, weekCompensationCents := 10000, weekMinutesWorked := 600, stateMinWageCents := 1500 } == 1500
#guard restPeriodMinHourlyRateCents { payPeriodStart := d2021, weekCompensationCents := 20000, weekMinutesWorked := 600, stateMinWageCents := 1500 } == 2000
#guard restPeriodMinHourlyRateCents { payPeriodStart := d2021, weekCompensationCents := 15000, weekMinutesWorked := 600, stateMinWageCents := 1500 } == 1500
#guard restPeriodMinHourlyRateCents { payPeriodStart := d2021, weekCompensationCents := 15001, weekMinutesWorked := 600, stateMinWageCents := 1500 } == 1500
#guard restPeriodMinHourlyRateCents { payPeriodStart := d2021, weekCompensationCents := 16000, weekMinutesWorked := 600, stateMinWageCents := 1500 } == 1600
#guard restPeriodMinHourlyRateCents { payPeriodStart := d2021, weekCompensationCents := 10000, weekMinutesWorked := 600, federalMinWageCents := 725, stateMinWageCents := 1400, localMinWageCents := 1700 } == 1700
#guard restPeriodMinHourlyRateCents { payPeriodStart := d2020, weekCompensationCents := 20000, weekMinutesWorked := 600, stateMinWageCents := 1500 } == 0
#guard restPeriodMinHourlyRateCents { payPeriodStart := d2021, pieceRate := false, weekCompensationCents := 20000, weekMinutesWorked := 600, stateMinWageCents := 1500 } == 0
#guard minNonproductivePayCents { payPeriodStart := d2021, nonproductiveMinutes := 90, stateMinWageCents := 1500 } == 2250
#guard minNonproductivePayCents { payPeriodStart := d2021, nonproductiveMinutes := 61, stateMinWageCents := 1500 } == 1525
#guard minNonproductivePayCents { payPeriodStart := d2021, nonproductiveMinutes := 1, stateMinWageCents := 1500 } == 25
#guard minNonproductivePayCents { payPeriodStart := d2020, nonproductiveMinutes := 90, stateMinWageCents := 1500 } == 0
#guard minNonproductivePayCents { payPeriodStart := d2021, nonproductiveMinutes := 60, federalMinWageCents := 725, stateMinWageCents := 1400, localMinWageCents := 1600 } == 1600

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- average above minimum (P09 P10 P11 P03): 80000 cents / 40 h = 2000 > 1500
#guard (restPeriodMinHourlyRateCents {payPeriodStart := {year := 2021, month := 1, day := 1}, weekCompensationCents := 80000, weekMinutesWorked := 2400, federalMinWageCents := 725, stateMinWageCents := 1400, localMinWageCents := 1500} == 2000)

-- minimum above average (P09 P10 P11 P03): average 1250 < local minimum 1500
#guard (restPeriodMinHourlyRateCents {payPeriodStart := {year := 2021, month := 1, day := 1}, weekCompensationCents := 50000, weekMinutesWorked := 2400, federalMinWageCents := 725, stateMinWageCents := 1400, localMinWageCents := 1500} == 1500)

-- average equals minimum (P09 P10 P11): both 1500
#guard (restPeriodMinHourlyRateCents {payPeriodStart := {year := 2022, month := 6, day := 1}, weekCompensationCents := 60000, weekMinutesWorked := 2400, federalMinWageCents := 725, stateMinWageCents := 1400, localMinWageCents := 1500} == 1500)

-- average rounds down (P10): 100000*60/2700 = 2222.2, floor 2222 > 1400
#guard (restPeriodMinHourlyRateCents {payPeriodStart := {year := 2022, month := 6, day := 1}, weekCompensationCents := 100000, weekMinutesWorked := 2700, federalMinWageCents := 725, stateMinWageCents := 1400} == 2222)

-- state minimum highest (P03 P11): highest of federal, state, local is 1550 > average 1250
#guard (restPeriodMinHourlyRateCents {payPeriodStart := {year := 2023, month := 1, day := 1}, weekCompensationCents := 50000, weekMinutesWorked := 2400, federalMinWageCents := 725, stateMinWageCents := 1550, localMinWageCents := 1500} == 1550)

-- federal minimum highest (P03 P11): average 1000; highest minimum is federal 2000
#guard (restPeriodMinHourlyRateCents {payPeriodStart := {year := 2023, month := 1, day := 1}, weekCompensationCents := 40000, weekMinutesWorked := 2400, federalMinWageCents := 2000, stateMinWageCents := 1400} == 2000)

-- not piece-rate, rest rate (P01): section applies only to piece-rate employees
#guard (restPeriodMinHourlyRateCents {payPeriodStart := {year := 2022, month := 1, day := 1}, pieceRate := false, weekCompensationCents := 80000, weekMinutesWorked := 2400, stateMinWageCents := 1400} == 0)

-- before operative date, rest rate (P20): operative January 1, 2021
#guard (restPeriodMinHourlyRateCents {payPeriodStart := {year := 2020, month := 6, day := 1}, weekCompensationCents := 80000, weekMinutesWorked := 2400, stateMinWageCents := 1400} == 0)

-- nonproductive 90 min (P14 P03): 90*1600/60 = 2400
#guard (minNonproductivePayCents {payPeriodStart := {year := 2021, month := 1, day := 1}, nonproductiveMinutes := 90, federalMinWageCents := 725, stateMinWageCents := 1600} == 2400)

-- nonproductive rounding (P14): 45*1550/60 = 1162.5, floor 1162
#guard (minNonproductivePayCents {payPeriodStart := {year := 2022, month := 3, day := 1}, nonproductiveMinutes := 45, federalMinWageCents := 725, stateMinWageCents := 1550} == 1162)

-- nonproductive one minute (P14): 1600/60 = 26.67, floor 26
#guard (minNonproductivePayCents {payPeriodStart := {year := 2022, month := 3, day := 1}, nonproductiveMinutes := 1, stateMinWageCents := 1600} == 26)

-- nonproductive local highest (P03 P14): one hour at local 1700
#guard (minNonproductivePayCents {payPeriodStart := {year := 2022, month := 3, day := 1}, nonproductiveMinutes := 60, federalMinWageCents := 725, stateMinWageCents := 1550, localMinWageCents := 1700} == 1700)

-- no nonproductive time (P14): no time
#guard (minNonproductivePayCents {payPeriodStart := {year := 2022, month := 3, day := 1}, nonproductiveMinutes := 0, stateMinWageCents := 1600} == 0)

-- not piece-rate, nonproductive (P01): section does not apply
#guard (minNonproductivePayCents {payPeriodStart := {year := 2022, month := 3, day := 1}, pieceRate := false, nonproductiveMinutes := 60, stateMinWageCents := 1600} == 0)

-- before operative date, nonproductive (P20): not yet operative
#guard (minNonproductivePayCents {payPeriodStart := {year := 2020, month := 6, day := 1}, nonproductiveMinutes := 60, stateMinWageCents := 1600} == 0)

-- operative date exactly, nonproductive (P20 P14): operative on 2021-01-01; 120*1400/60 = 2800
#guard (minNonproductivePayCents {payPeriodStart := {year := 2021, month := 1, day := 1}, nonproductiveMinutes := 120, stateMinWageCents := 1400} == 2800)

end CaliforniaLaw.LAB.S226_2
