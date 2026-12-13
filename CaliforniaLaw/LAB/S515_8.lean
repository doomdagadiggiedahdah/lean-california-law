/-!
# Labor Code § 515.8

Status: **passed**

## The law

Stats. 2017, Ch. 99, Sec. 1 (SB 621, 2017-18 session). In force from 2018-01-01.

**P01** (a) Section 510 does not apply to an individual employed as a teacher at a private elementary or secondary academic institution in which pupils are enrolled in kindergarten or any of grades 1 to 12, inclusive.

**P02** (b) For purposes of this section, “employed as a teacher” means that the employee meets all of the following requirements:

**P03** (1) The employee is primarily engaged in the duty of imparting knowledge to pupils by teaching, instructing, or lecturing.

**P04** (2) The employee customarily and regularly exercises discretion and independent judgment in performing the duties of a teacher.

**P05** (3) On and after July 1, 2017, the employee earns the
following amount:

**P06** (A) For a full-time employee, the greater of the following:

**P07** (i) No less than 100 percent of the lowest salary offered by any school district to a person who is in a position that requires the person to have a valid California teaching credential and is not employed in that position pursuant to an emergency permit, intern permit, or waiver.

**P08** (ii) The equivalent of no less than 70 percent of the lowest schedule salary offered by the school district or the county office of education in which the private elementary or secondary academic institution is located to a person who is in a position that requires the person to have a valid California teaching credential and is not employed in that position pursuant to an emergency permit, intern permit, or waiver.

**P09** (B) For a part-time employee, the proportional amount of the salary
identified in subparagraph (A) that is equal to the proportion of the full-time instructional schedule for which the part-time employee is employed.

**P10** (4) The employee has attained at least one of the following levels of professional advancement:

**P11** (A) A baccalaureate or higher degree from an accredited institution of higher education.

**P12** (B) Current compliance with the requirements established by the California Commission on Teacher Credentialing, or the equivalent certification authority in another state, for obtaining a preliminary or alternative teaching credential.

**P13** (c) When budgeting for a future school year, a private elementary or secondary
academic institution may determine the salary requirements in paragraph (3) of subdivision (b) by referring to school salary schedules in effect for up to 12 months prior to the start of the school year.

**P14** (d) This section does not apply to any tutor, teaching assistant, instructional aide, student teacher, day care provider, vocational instructor, or other similar employee.

**P15** (e) The exemption established in subdivision (a) is in addition to, and does not limit or supersede, any exemption from overtime established by a Wage Order of the Industrial Welfare Commission for persons employed in a professional capacity, and does not affect any exemption from overtime established by that commission pursuant to subdivision (a) of Section 515 for persons employed in an executive or administrative capacity.
-/

/-!
## Choices made where the text is open

- Before 2017-07-01 I apply no salary test (the text says the salary requirement runs "on and after July 1, 2017"), though the section itself is in force only from 2018-01-01. Confirm how earlier dates should be handled.
- "Or other similar employee" in subdivision (d) is left to the excludedRole input; a person must decide who is similar.
- The 12-month look-back for budgeting (subdivision (c)) is assumed already reflected in the salary figures given; it is not modelled.
- Part-time pay: I scale both parts of the "greater of" by the part-time percent, which gives the same result as scaling the greater amount.
- The "greater of" in (A) is read as the larger of (i) 100 percent of the lowest district salary and (ii) 70 percent of the lowest local schedule salary.
- Whether "(b)(3) earns" means salary only, or also other pay, is not stated; I use the salary input.
- Dates before 2017-07-01: the section says the salary requirement applies "on and after July 1, 2017" but does not say whether before then the salary test is waived or the exemption is unavailable.
- Part-time percentages that do not divide the salary evenly (rounding of the proportional amount) and the 70 percent figure when it is not a whole number of cents.
- Whether P13 (using schedules up to 12 months old when budgeting) changes the result; the facts give only one figure for each salary.
-/

/-!
## Points a checker marked as unclear or missing

- partTimePercent is a whole-number percent, so a proportion like 1/3 of the full-time schedule cannot be expressed exactly. This can change the threshold by a fraction.
- the P13 option to use salary schedules from up to 12 months before the school year is folded into the salary inputs and not checked.
-/

namespace CaliforniaLaw.LAB.S515_8

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 2017
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about an employee at a school (LAB 515.8). -/
structure Case where
  /-- Date on which the exemption question is asked (P05: salary test applies on and after 2017-07-01). -/
  asOf : Date := {}
  /-- Employer is a private elementary or secondary academic institution with pupils in kindergarten or any of grades 1-12 (P01). -/
  privateK12School : Bool := false
  /-- The employee is a tutor, teaching assistant, instructional aide, student teacher, day care provider, vocational instructor, or similar employee (P14). -/
  excludedRole : Bool := false
  /-- Employee is primarily engaged in imparting knowledge to pupils by teaching, instructing, or lecturing (P03). -/
  primarilyTeaching : Bool := false
  /-- Employee customarily and regularly exercises discretion and independent judgment as a teacher (P04). -/
  exercisesDiscretion : Bool := false
  /-- Employee is full-time (true) or part-time (false) (P06, P09). -/
  fullTime : Bool := true
  /-- For a part-time employee, the percent (0-100) of the full-time instructional schedule worked (P09). Ignored for full-time. -/
  partTimePercent : Nat := 100
  /-- The employee's salary, in cents per year (P05-P09). -/
  salaryCents : Nat := 0
  /-- The lowest annual salary, in cents, offered by any school district to a person in a position requiring a valid California teaching credential and not employed on an emergency permit, intern permit or waiver (P07). The institution may use schedules in effect up to 12 months before the school year when budgeting (P13). -/
  lowestDistrictSalaryCents : Nat := 0
  /-- The lowest annual schedule salary, in cents, offered by the school district or county office of education where the institution is located for such a credentialed position (P08). Same P13 allowance. -/
  lowestLocalScheduleSalaryCents : Nat := 0
  /-- Employee holds a baccalaureate or higher degree from an accredited institution of higher education (P11). -/
  hasDegree : Bool := false
  /-- Employee currently complies with the requirements of the California Commission on Teacher Credentialing (or equivalent out-of-state authority) for a preliminary or alternative teaching credential (P12). -/
  meetsCredentialRequirements : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the date is on or after July 1, 2017 (every day of July is on or after July 1). -/
/- (3) "On and after July 1, 2017, the employee earns the following amount" -/
def onOrAfterJuly2017 (d : Date) : Bool :=
  decide (d.year > 2017) || (decide (d.year = 2017) && decide (d.month ≥ 7))

/-- Helper: the percent of the full-time salary required: 100 for full-time, the schedule percent for part-time. -/
/- (B) "For a part-time employee, the proportional amount of the salary identified in subparagraph (A)
   that is equal to the proportion of the full-time instructional schedule for which the part-time
   employee is employed." -/
def salaryPercent (c : Case) : Nat :=
  if c.fullTime then 100 else c.partTimePercent

/-- Helper: the full-time required salary, multiplied by 100 so that 70 percent stays a whole number. -/
/- (A) "the greater of the following: (i) No less than 100 percent of the lowest salary offered by any
   school district ... (ii) The equivalent of no less than 70 percent of the lowest schedule salary
   offered by the school district or the county office of education in which the ... institution is located" -/
def requiredSalaryTimes100 (c : Case) : Nat :=
  Nat.max (c.lowestDistrictSalaryCents * 100) (c.lowestLocalScheduleSalaryCents * 70)

/-- Helper: the required salary scaled by 10000 (100 for the percent, 100 for the 70 percent). -/
def requiredSalaryTimes10000 (c : Case) : Nat :=
  requiredSalaryTimes100 c * salaryPercent c

/-- Helper: the salary test of paragraph (3) is met. -/
def salaryMeetsTest (c : Case) : Bool :=
  decide (c.salaryCents * 10000 ≥ requiredSalaryTimes10000 c)

/-- Helper: the salary test, which applies only on and after 2017-07-01. Before then no salary test is applied. -/
def salaryOk (c : Case) : Bool :=
  !onOrAfterJuly2017 c.asOf || salaryMeetsTest c

/-- True when Labor Code Section 510 (overtime) does not apply to this employee because of this section. It does NOT cover other overtime exemptions (wage-order professional, executive or administrative) which remain separate (P15); false only means this section does not exempt. -/
/- (a) "Section 510 does not apply to an individual employed as a teacher at a private elementary or
   secondary academic institution"
   (b) "“employed as a teacher” means that the employee meets all of the following requirements: (1)
   primarily engaged in ... teaching (2) ... discretion and independent judgment (3) ... earns the
   following amount (4) ... at least one of the following levels of professional advancement: (A) degree
   or (B) credential compliance"
   (d) "This section does not apply to any tutor, teaching assistant, instructional aide, student
   teacher, day care provider, vocational instructor, or other similar employee." -/
def exemptFromSection510 (c : Case) : Bool :=
  c.privateK12School && !c.excludedRole && c.primarilyTeaching && c.exercisesDiscretion &&
    salaryOk c && (c.hasDegree || c.meetsCredentialRequirements)

def testBase : Case :=
  { asOf := { year := 2018, month := 1, day := 1 }, privateK12School := true,
    primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true,
    salaryCents := 5000000, lowestDistrictSalaryCents := 5000000 }

#guard exemptFromSection510 testBase = true
#guard exemptFromSection510 { testBase with salaryCents := 4999999 } = false
#guard exemptFromSection510 { testBase with lowestLocalScheduleSalaryCents := 10000000, salaryCents := 7000000 } = true
#guard exemptFromSection510 { testBase with lowestLocalScheduleSalaryCents := 10000000, salaryCents := 6999999 } = false
#guard exemptFromSection510 { testBase with fullTime := false, partTimePercent := 50, salaryCents := 2500000 } = true
#guard exemptFromSection510 { testBase with fullTime := false, partTimePercent := 50, salaryCents := 2499999 } = false
#guard exemptFromSection510 { testBase with asOf := { year := 2017, month := 6, day := 30 }, salaryCents := 0 } = true
#guard exemptFromSection510 { testBase with asOf := { year := 2017, month := 7, day := 1 }, salaryCents := 4999999 } = false
#guard exemptFromSection510 { testBase with asOf := { year := 2017, month := 7, day := 1 } } = true
#guard exemptFromSection510 { testBase with excludedRole := true } = false
#guard exemptFromSection510 { testBase with hasDegree := false } = false
#guard exemptFromSection510 { testBase with hasDegree := false, meetsCredentialRequirements := true } = true
#guard exemptFromSection510 { testBase with privateK12School := false } = false
#guard exemptFromSection510 { testBase with exercisesDiscretion := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- full-time exactly at district minimum (P01 P03 P04 P06 P07 P08 P11): greater of 5,000,000 and 70% of 6,000,000 = 4,200,000 is 5,000,000; salary equals it
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 5000000} == true)

-- full-time one cent under district minimum (P06 P07): below 100 percent of lowest district salary
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 4999999} == false)

-- full-time one cent over district minimum (P06 P07): above the greater amount
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 5000001} == true)

-- local 70% governs, exactly at (P06 P08): 70% of 10,000,000 = 7,000,000 exceeds 5,000,000; salary equals it
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 10000000, salaryCents := 7000000} == true)

-- local 70% governs, one under (P06 P08): below the greater of the two amounts
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 10000000, salaryCents := 6999999} == false)

-- local 70% governs, one over (P06 P08): above 7,000,000
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 10000000, salaryCents := 7000001} == true)

-- meets district figure but not higher local figure (P06 P07 P08): must meet the greater, 7,000,000
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 10000000, salaryCents := 5000000} == false)

-- part-time 50% exactly at (P09): 50% of 5,000,000 = 2,500,000
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, fullTime := false, partTimePercent := 50, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 2500000} == true)

-- part-time 50% one under (P09): below proportional amount
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, fullTime := false, partTimePercent := 50, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 2499999} == false)

-- part-time 50% local governs, at (P08 P09): 50% of greater 7,000,000 = 3,500,000
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, fullTime := false, partTimePercent := 50, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 10000000, salaryCents := 3500000} == true)

-- part-time 50% local governs, one under (P08 P09): below 3,500,000
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, fullTime := false, partTimePercent := 50, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 10000000, salaryCents := 3499999} == false)

-- part-time 100% schedule (P09): 100% proportion requires full 5,000,000
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, fullTime := false, partTimePercent := 100, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 4999999} == false)

-- full-time ignores part-time percent (P06): full-time must meet full amount
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, fullTime := true, partTimePercent := 50, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 4999999} == false)

-- excluded role (e.g. teaching assistant) (P14): section does not apply to tutors, aides etc.
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, excludedRole := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 6000000} == false)

-- not a private K-12 school (P01): exemption limited to private elementary or secondary institutions
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := false, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 6000000} == false)

-- not primarily teaching (P03): requirement (1) unmet
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := false, exercisesDiscretion := true, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 6000000} == false)

-- no discretion (P04): requirement (2) unmet
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := false, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 6000000} == false)

-- credential compliance without degree (P10 P12): at least one level of advancement suffices
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := false, meetsCredentialRequirements := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 6000000} == true)

-- neither degree nor credential (P10): requirement (4) unmet
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := false, meetsCredentialRequirements := false, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 6000000} == false)

-- both degree and credential (P10 P11 P12): all requirements met
#guard (exemptFromSection510 {asOf := ⟨2024, 1, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, meetsCredentialRequirements := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 6000000} == true)

-- on 2017-07-01, salary one under (P05 P06): salary test applies on and after July 1, 2017
#guard (exemptFromSection510 {asOf := ⟨2017, 7, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 4999999} == false)

-- on 2017-07-01, salary at minimum (P05 P06): salary test met on its first day
#guard (exemptFromSection510 {asOf := ⟨2017, 7, 1⟩, privateK12School := true, primarilyTeaching := true, exercisesDiscretion := true, hasDegree := true, lowestDistrictSalaryCents := 5000000, lowestLocalScheduleSalaryCents := 6000000, salaryCents := 5000000} == true)

end CaliforniaLaw.LAB.S515_8
