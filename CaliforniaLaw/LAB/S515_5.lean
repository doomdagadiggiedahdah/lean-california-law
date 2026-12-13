/-!
# Labor Code § 515.5

Status: **passed**

## The law

Stats. 2012, Ch. 46, Sec. 89 (SB 1038, 2011-12 session). In force from 2012-06-27.

**P01** (a) Except as provided in subdivision (b), an employee in the computer software field shall be exempt from the requirement that an overtime rate of compensation be paid pursuant to Section 510 if all of the following apply:

**P02** (1) The employee is primarily engaged in work that is intellectual or creative and that requires the exercise of discretion and independent judgment.

**P03** (2) The employee is primarily engaged in duties that consist of one or more of the following:

**P04** (A) The application of systems analysis techniques and procedures, including consulting with
users, to determine hardware, software, or system functional specifications.

**P05** (B) The design, development, documentation, analysis, creation, testing, or modification of computer systems or programs, including prototypes, based on and related to user or system design specifications.

**P06** (C) The documentation, testing, creation, or modification of computer programs related to the design of software or hardware for computer operating systems.

**P07** (3) The employee is highly skilled and is proficient in the theoretical and practical application of highly specialized information to computer systems analysis, programming, or software engineering.

**P08** A job title shall not be determinative of the applicability of this exemption.

**P09** (4) The employee’s hourly rate of pay is not
less than thirty-six dollars ($36.00) or, if the employee is paid on a salaried basis, the employee earns an annual salary of not less than seventy-five thousand dollars ($75,000) for full-time employment, which is paid at least once a month and in a monthly amount of not less than six thousand two hundred fifty dollars ($6,250).

**P10** The department shall adjust both the hourly pay rate and the salary level described in this paragraph on October 1 of each year to be effective on January 1 of the following year by an amount equal to the percentage increase in the California Consumer Price Index for Urban Wage Earners and Clerical Workers.

**P11** (b) The exemption provided in subdivision (a) does not apply to an employee if any of the following apply:

**P12** (1) The employee is a trainee or employee in an entry-level position who is learning to become proficient in the theoretical and practical
application of highly specialized information to computer systems analysis, programming, and software engineering.

**P13** (2) The employee is in a computer-related occupation but has not attained the level of skill and expertise necessary to work independently and without close supervision.

**P14** (3) The employee is engaged in the operation of computers or in the manufacture, repair, or maintenance of computer hardware and related equipment.

**P15** (4) The employee is an engineer, drafter, machinist, or other professional whose work is highly dependent upon or facilitated by the use of computers and computer software programs and who is skilled in computer-aided design software, including CAD/CAM, but who is not engaged in computer systems analysis, programming, or any other similarly skilled computer-related occupation.

**P16** (5) The employee is a writer engaged in writing material, including box labels, product descriptions, documentation, promotional material, setup and installation instructions, and other similar written information, either for print or for onscreen media or who writes or provides content material intended to be read by customers, subscribers, or visitors to computer-related media such as the World Wide Web or CD-ROMs.

**P17** (6) The employee is engaged in any of the activities set forth in subdivision (a) for the purpose of creating imagery for effects used in the motion picture, television, or theatrical industry.
-/

/-!
## Choices made where the text is open

- P09: "hourly rate ... or, if salaried, ..." read as: meeting the hourly minimum OR meeting all three salary tests (salaried, annual, monthly paid, monthly amount). It could mean salaried employees must use only the salary tests.
- P09: "annual salary ... for full-time employment" is taken from the header annual salary field; how part-time pay is annualized is not stated.
- P01/P02: "primarily engaged" has no numeric threshold in the text; taken as the header flags.
- P15: the (b)(4) exclusion is read as the header flag cadStyleProfessional, which already includes "not engaged in systems analysis, programming".
- P17: (b)(6) is read as excluding such employees even if all of (a) is met.
- P08: a job title is not determinative; there is no job-title fact so nothing is modelled.
- A salaried employee who fails the salary tests but whose hourly rate field is at or above the hourly minimum: whether the hourly alternative can still satisfy (a)(4).
-/

/-!
## Points a checker marked as unclear or missing

- P09 'hourly rate of pay is not less than $36 or, if the employee is paid on a salaried basis, ... annual salary ...'. The code applies the hourly test to every employee, including salaried ones, so a salaried employee with hourlyRateCents >= minimum but salary below $75,000 counts as exempt. The 'if salaried' clause can be read as making the salary test the only test for salaried employees. Both readings are fair.
- P01 '(2) duties consist of one or more of (A)-(C)' is collapsed into a single Bool primaryDutiesQualify. This is not wrong, but the individual alternatives cannot be checked separately.
- P10 CPI adjustments are inputs (minHourlyCents, minAnnualCents, minMonthlyCents), not computed for a given date.
-/

namespace CaliforniaLaw.LAB.S515_5

/-- An employee in the computer software field. -/
structure Case where
  /-- Employee is in the computer software field (P01). -/
  inSoftwareField : Bool := true
  /-- Primarily engaged in intellectual or creative work requiring discretion and independent judgment (P02). -/
  intellectualCreativeDiscretion : Bool := false
  /-- Primarily engaged in duties consisting of one or more of: systems analysis to determine specifications (P04); design, development, documentation, analysis, creation, testing or modification of computer systems/programs (P05); documentation, testing, creation or modification of programs related to software/hardware design for operating systems (P06). -/
  primaryDutiesQualify : Bool := false
  /-- Highly skilled and proficient in theoretical and practical application of highly specialized information to systems analysis, programming or software engineering. Job title is not determinative (P07, P08). -/
  highlySkilled : Bool := false
  /-- Paid on a salaried basis (P09). -/
  salaried : Bool := false
  /-- Hourly rate of pay in cents (P09). -/
  hourlyRateCents : Nat := 0
  /-- Annual salary in cents for full-time employment (P09). -/
  annualSalaryCents : Nat := 0
  /-- Salary is paid at least once a month (P09). -/
  paidAtLeastMonthly : Bool := false
  /-- Monthly salary amount in cents (P09). -/
  monthlyAmountCents : Nat := 0
  /-- Minimum hourly rate in cents currently in force, $36.00 = 3600 as adjusted each January 1 by CPI (P09, P10). -/
  minHourlyCents : Nat := 3600
  /-- Minimum annual salary in cents currently in force, $75,000 = 7500000 as adjusted (P09, P10). -/
  minAnnualCents : Nat := 7500000
  /-- Minimum monthly amount in cents currently in force, $6,250 = 625000 as adjusted (P09, P10). -/
  minMonthlyCents : Nat := 625000
  /-- Trainee or entry-level employee still learning to become proficient (P12). -/
  traineeEntryLevel : Bool := false
  /-- In a computer-related occupation but not yet able to work independently without close supervision (P13). -/
  needsCloseSupervision : Bool := false
  /-- Engaged in operation of computers or manufacture, repair or maintenance of computer hardware and equipment (P14). -/
  operatesOrRepairsHardware : Bool := false
  /-- Engineer, drafter, machinist or other professional whose work depends on computers/CAD-CAM but not engaged in systems analysis, programming or similar (P15). -/
  cadStyleProfessional : Bool := false
  /-- Writer of box labels, product descriptions, documentation, promotional material, instructions or web/CD-ROM content (P16). -/
  writer : Bool := false
  /-- Engaged in the subdivision (a) activities to create imagery for effects in motion picture, television or theatrical industry (P17). -/
  visualEffectsImagery : Bool := false
  deriving DecidableEq, Repr

/- (a)(4) "hourly rate of pay is not less than thirty-six dollars ($36.00) or, if the employee is paid on a salaried basis, the employee earns an annual salary of not less than seventy-five thousand dollars ($75,000) for full-time employment, which is paid at least once a month and in a monthly amount of not less than six thousand two hundred fifty dollars ($6,250)."
   Read as: the hourly test OR (salaried and all three salary tests). -/
def payTest (c : Case) : Bool :=
  decide (c.minHourlyCents ≤ c.hourlyRateCents)
    || (c.salaried && decide (c.minAnnualCents ≤ c.annualSalaryCents)
        && c.paidAtLeastMonthly && decide (c.minMonthlyCents ≤ c.monthlyAmountCents))

/-- Whether the employee is exempt from the Section 510 overtime-rate requirement under this section: all of subdivision (a) satisfied (pay test: hourly at or above minimum, or salaried with annual, monthly-payment and monthly amount tests met) and none of the (b) exclusions applies. Does NOT cover other exemptions. -/
/- (a) "an employee in the computer software field shall be exempt ... if all of the following apply: (1) primarily engaged in work that is intellectual or creative ... (2) primarily engaged in duties that consist of one or more of ... (3) highly skilled ... (4) hourly rate ... "
   (b) "The exemption provided in subdivision (a) does not apply to an employee if any of the following apply: (1) trainee ... (2) ... close supervision (3) operation of computers ... (4) engineer, drafter ... (5) writer ... (6) imagery for effects" -/
def exemptFromOvertime (c : Case) : Bool :=
  c.inSoftwareField && c.intellectualCreativeDiscretion && c.primaryDutiesQualify
    && c.highlySkilled && payTest c
    && !c.traineeEntryLevel && !c.needsCloseSupervision && !c.operatesOrRepairsHardware
    && !c.cadStyleProfessional && !c.writer && !c.visualEffectsImagery

def base : Case :=
  { intellectualCreativeDiscretion := true, primaryDutiesQualify := true,
    highlySkilled := true, hourlyRateCents := 3600 }

def salBase : Case :=
  { base with hourlyRateCents := 0, salaried := true, annualSalaryCents := 7500000, paidAtLeastMonthly := true, monthlyAmountCents := 625000 }

#guard exemptFromOvertime base == true
#guard exemptFromOvertime { base with hourlyRateCents := 3599 } == false
#guard exemptFromOvertime salBase == true
#guard exemptFromOvertime { salBase with monthlyAmountCents := 624999 } == false
#guard exemptFromOvertime { salBase with annualSalaryCents := 7499999 } == false
#guard exemptFromOvertime { salBase with paidAtLeastMonthly := false } == false
#guard exemptFromOvertime { salBase with salaried := false } == false
#guard exemptFromOvertime { base with traineeEntryLevel := true } == false
#guard exemptFromOvertime { base with needsCloseSupervision := true } == false
#guard exemptFromOvertime { base with operatesOrRepairsHardware := true } == false
#guard exemptFromOvertime { base with cadStyleProfessional := true } == false
#guard exemptFromOvertime { base with writer := true } == false
#guard exemptFromOvertime { base with visualEffectsImagery := true } == false
#guard exemptFromOvertime { base with inSoftwareField := false } == false
#guard exemptFromOvertime { base with highlySkilled := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- hourly at $36.00 (P01 P02 P03 P07 P09): not less than $36
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 3600} == true)

-- hourly at $35.99 (P09): less than $36
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 3599} == false)

-- hourly at $36.01 (P09): above $36
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 3601} == true)

-- adjusted hourly one short (P09 P10): below adjusted rate
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 3999, minHourlyCents := 4000} == false)

-- adjusted hourly exact (P09 P10): equal to adjusted rate
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 4000, minHourlyCents := 4000} == true)

-- salaried at minimums (P09): $75,000 yearly, $6,250 monthly, paid monthly
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, salaried := true, annualSalaryCents := 7500000, paidAtLeastMonthly := true, monthlyAmountCents := 625000} == true)

-- salaried annual one cent short (P09): annual below $75,000
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, salaried := true, annualSalaryCents := 7499999, paidAtLeastMonthly := true, monthlyAmountCents := 625000} == false)

-- salaried monthly one cent short (P09): monthly below $6,250
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, salaried := true, annualSalaryCents := 7500000, paidAtLeastMonthly := true, monthlyAmountCents := 624999} == false)

-- salaried not paid monthly (P09): must be paid at least once a month
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, salaried := true, annualSalaryCents := 9000000, paidAtLeastMonthly := false, monthlyAmountCents := 750000} == false)

-- salaried above minimums (P09): over both
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, salaried := true, annualSalaryCents := 7500001, paidAtLeastMonthly := true, monthlyAmountCents := 625001} == true)

-- not intellectual (P02): all of (a) required
#guard (exemptFromOvertime {intellectualCreativeDiscretion := false, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 5000} == false)

-- duties not qualifying (P03): all of (a) required
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := false, highlySkilled := true, hourlyRateCents := 5000} == false)

-- not highly skilled (P07): all of (a) required
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := false, hourlyRateCents := 5000} == false)

-- not software field (P01): employee in computer software field
#guard (exemptFromOvertime {inSoftwareField := false, intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 5000} == false)

-- trainee (P12): (b)(1)
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 5000, traineeEntryLevel := true} == false)

-- close supervision (P13): (b)(2)
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 5000, needsCloseSupervision := true} == false)

-- hardware (P14): (b)(3)
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 5000, operatesOrRepairsHardware := true} == false)

-- CAD professional (P15): (b)(4)
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 5000, cadStyleProfessional := true} == false)

-- writer (P16): (b)(5)
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 5000, writer := true} == false)

-- visual effects (P17): (b)(6)
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, hourlyRateCents := 5000, visualEffectsImagery := true} == false)

-- salaried meets but writer (P09 P16): exclusion overrides pay
#guard (exemptFromOvertime {intellectualCreativeDiscretion := true, primaryDutiesQualify := true, highlySkilled := true, salaried := true, annualSalaryCents := 9000000, paidAtLeastMonthly := true, monthlyAmountCents := 750000, writer := true} == false)

end CaliforniaLaw.LAB.S515_5
