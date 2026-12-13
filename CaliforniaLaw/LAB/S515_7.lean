/-!
# Labor Code § 515.7

Status: **passed**

## The law

Stats. 2024, Ch. 158, Sec. 1 (AB 3105, 2023-24 session). In force from 2025-01-01.

**P01** (a) If an employee is employed to provide instruction for a course or laboratory at an independent institution of higher education, the employee shall be classified as employed in a professional capacity under Wage Order No. 4-2001 of the Industrial Welfare Commission, or under Wage Order No. 5-2001 of the Industrial Welfare Commission, and shall be exempt from paragraphs (2), (3), and (9) of subdivision (a) of Section 226, and Sections 510 and 512, when all of the following apply:

**P02** (1) The employee is employed in a professional capacity.

**P03** For the purpose of this section, an employee shall be considered to be employed in a professional capacity under Wage Order No. 4-2001 or Wage Order No. 5-2001, notwithstanding clauses (a) and (d) of subparagraph (3) of paragraph

**P04** (A) of Section 1 of Wage Order 4 and clauses (a) and (d) of subparagraph (3) of paragraph (B) of Section 1 of Wage Order 5, if:

**P05** (A) The employee is primarily engaged in an occupation commonly recognized as a learned or artistic profession; and

**P06** (B) The employee customarily and regularly exercises discretion and independent judgment in the performance of duties set forth in subparagraph (A).

**P07** (C) For the purposes of this paragraph, “learned or artistic profession” means an employee who is primarily engaged in the performance of:

**P08** (i) Work requiring knowledge of an advanced type in a field or science or learning customarily acquired by a prolonged course of specialized intellectual instruction and study, as distinguished from a general academic education and
from an apprenticeship, and from training in the performance of routine mental, manual, or physical processes, or work that is an essential part of or necessarily incident to any of the above work; or

**P09** (ii) Work that is original and creative in character in a recognized field of artistic endeavor, as opposed to work which can be produced by a person endowed with general manual or intellectual ability and training, and the result of which depends primarily on the invention, imagination, or talent of the employee or work that is an essential part of or necessarily incident to any of the above work; and

**P10** (iii) Whose work is predominantly intellectual and varied in character, as opposed to routine mental, manual, mechanical, or physical work, and is of such character that the output produced or the result accomplished cannot be standardized in relation to a given period of time.

**P11** (2) The employee is paid on a salary basis, as defined by Section 541.602 of Title 29 of the Code of Federal Regulations, and receives one of the following minimum compensations:

**P12** (A) A monthly salary equivalent to no less than two times the state minimum wage for employment in which the employee is employed for at least 40 hours per week.

**P13** (B) When employed per course or laboratory, a salary for a course or laboratory that is calculated on the basis of classroom hours as set forth in subdivision (b).

**P14** (C) When employed under a collective bargaining agreement, payment pursuant to that collective bargaining agreement, if the classification of employment in a professional capacity is expressly included in the collective bargaining agreement in clear and
unambiguous terms.

**P15** The requirements of Section 514 that mandate provisions of a collective bargaining agreement shall not apply.

**P16** (b) The minimum salary required by subparagraph (B) of paragraph (2) of subdivision (a) shall be calculated using classroom hours as follows:

**P17** (1) The minimum payment that is calculated using classroom hours shall encompass payment for all classroom or laboratory time, preparation, grading, office hours, and other course- or laboratory-related work for that course or laboratory and no separate payment shall be required.

**P18** The following minimum rates shall be used in this calculation:

**P19** (A) For each classroom hour in 2020: one hundred seventeen dollars ($117).

**P20** (B) For each classroom hour in 2021: one hundred twenty-six dollars
($126).

**P21** (C) For each classroom hour in 2022: one hundred thirty-five dollars ($135).

**P22** (D) For each classroom hour in 2023 and each year thereafter: a percentage increase to the rate described in subparagraph (C) that is equal to the percentage increase to the state minimum wage calculated in accordance with subdivision (c) of Section 1182.12.

**P23** (2) Notwithstanding paragraph (1), if a laboratory, art studio course, clinical course, or other nonlecture course has more classroom hours than a lecture-based course with the same number of units at the institution, the minimum salary required by subparagraph (B) of paragraph (2) of subdivision (a) for the laboratory, art studio course, clinical course, or other nonlecture course shall be that of the lecture-based course with the same number of units.

**P24** (3) The minimum rate of pay for per course or laboratory compensation is for course-related work only.

**P25** Employees shall be compensated separately for other non-course-related work on behalf of the employer, which shall not affect the employee’s classification as an exempt employee.

**P26** (c) For purposes of this section, the following definitions apply:

**P27** (1) “Classroom hour” means the time spent in the primary forum of the course or laboratory, regardless of whether the forum is inperson or virtual.

**P28** (2) “Independent institution of higher education” means a nonpublic, higher education institution that grants undergraduate degrees, graduate degrees, or both, and that is formed as a nonprofit corporation before January 1, 2023, and is accredited by an agency
recognized by the United States Department of Education.
-/

/-!
## Choices made where the text is open

- P12: how "two times the state minimum wage for ... at least 40 hours per week" becomes a monthly figure. Read as 2 x wage x 40 x 52 / 12 (the common 52/12 conversion); the text does not say.
- P09: the definition of "learned or artistic profession" (i) or (ii); and (iii). Unclear whether (iii) applies to both (i) and (ii). The rule takes the whole definition as the header's single fact primarilyLearnedOrArtistic.
- P22: rounding of the compounded yearly rate. The rule rounds down to a whole cent each year. If the list of yearly increases is shorter than needed, missing years are treated as no increase.
- Years before 2020 have no rate in the text; the rule gives a minimum of 0.
- P23: when a lecture course has fewer hours, the rule uses the smaller of the two hour counts.
- P15: Section 514 collective bargaining requirements are not modelled.
- Whether the monthly route (P12) and the per-course route (P13) are both open to any employee, or the per-course route only to those employed per course. The rule uses the header's single pay field.
- Header may lack a fact: whether the salary basis fact must hold on the collective bargaining route; the rule requires it on every route (P11 says "and").
- The exact monthly minimum in P12 ("monthly salary equivalent to no less than two times the state minimum wage ... 40 hours per week"): the weeks-per-month conversion (52/12, 365/7/12, 4) and rounding are not stated, so a salary at or within a few dollars of the boundary is left out.
- Year 2023 or later with no (or too few) minimum-wage increase figures supplied: P22 does not say what rate applies.
- Years before 2020: P19-P22 give no rate.
- Rounding of the compounded P22 rate when the percentage increase does not produce whole cents (per year vs. at the end, down vs. nearest).
-/

/-!
## Points a checker marked as unclear or missing

- years before 2020 give a rate of 0, so any per-course pay passes. The section states no rate for those years.
- the 2023+ rate compounds each year's minimum-wage percentage increase and rounds down to the cent each year. The text says 'a percentage increase to the rate described in subparagraph (C)', and this is one fair reading.
- P12(A) applies to 'employment in which the employee is employed for at least 40 hours per week'. The Case has no hours-per-week field, so a monthly-paid instructor working under 40 hours a week is tested against (A) anyway.
- the definition of learned/artistic profession, ((i) or (ii)) and (iii) in P07-P10, is folded into one Bool, so its internal structure cannot be tested.
-/

namespace CaliforniaLaw.LAB.S515_7

/-- How the employee is compensated (P11-P14). -/
inductive Pay where
  /-- Paid a monthly salary (P11, P12). -/
  | monthly
  /-- Paid per course or laboratory (P13). -/
  | perCourse
  /-- Paid under a collective bargaining agreement (P14). -/
  | cba
  deriving DecidableEq, Repr

/-- Facts about one instructor and one course or laboratory. -/
structure Case where
  /-- P01: the employee is employed to provide instruction for a course or laboratory at the institution. -/
  teachesCourseOrLab : Bool := false
  /-- P28: the institution is nonpublic, grants undergraduate and/or graduate degrees, was formed as a nonprofit corporation before January 1, 2023, and is accredited by an agency recognized by the U.S. Department of Education (all together). -/
  institutionIsIndependent : Bool := false
  /-- P05: the employee is primarily engaged in an occupation commonly recognized as a learned or artistic profession (P07-P10 definition, including predominantly intellectual and varied work whose output cannot be standardized by time). -/
  primarilyLearnedOrArtistic : Bool := false
  /-- P06: the employee customarily and regularly exercises discretion and independent judgment in those duties. -/
  exercisesDiscretion : Bool := false
  /-- P11: the employee is paid on a salary basis as defined by 29 CFR 541.602. -/
  salaryBasis : Bool := false
  /-- P11-P14: which compensation basis applies. -/
  pay : Pay := Pay.monthly
  /-- P12: monthly salary, in cents. -/
  monthlySalaryCents : Nat := 0
  /-- P12: state minimum wage per hour, in cents, in the year asked about. The monthly minimum is the monthly equivalent of two times this wage for 40 hours per week. -/
  stateMinWageCents : Nat := 0
  /-- P13, P17: total pay for the course or laboratory, in cents. -/
  coursePayCents : Nat := 0
  /-- P16, P27: classroom hours of the course or laboratory (time in the primary forum, in person or virtual). -/
  classroomHours : Nat := 0
  /-- P19-P22: the year for which the rate applies. -/
  year : Nat := 2020
  /-- P22: for each year after 2022 in order (2023, 2024, ...), the percentage increase in the state minimum wage under Section 1182.12(c), in basis points (1% = 100), compounded on the previous year's rate starting from the 2022 rate. -/
  minWageIncreaseBasisPoints : List Nat := []
  /-- P23: for a laboratory, art studio, clinical or other nonlecture course with more classroom hours than a lecture course of the same units, the classroom hours of that lecture-based course; none otherwise. -/
  lectureCourseSameUnitsHours : Option Nat := none
  /-- P14: a collective bargaining agreement expressly includes the professional-capacity classification in clear and unambiguous terms and payment follows it. -/
  cbaExpressAndPaid : Bool := false
  deriving DecidableEq, Repr

-- Helpers (rates and course minimum), defined before their first use.
-- P22: "For each classroom hour in 2023 and each year thereafter: a percentage increase to the rate described in subparagraph (C) that is equal to the percentage increase to the state minimum wage ..."
-- Apply the yearly increases in order, compounding, rounding down each year. Missing data means no increase.
def applyIncreases : Nat → List Nat → Nat → Nat
  | r, _, 0 => r
  | r, [], _ + 1 => r
  | r, b :: bs, n + 1 => applyIncreases (r * (10000 + b) / 10000) bs n

-- P19: "(A) For each classroom hour in 2020: one hundred seventeen dollars ($117)."
-- P20: "(B) ... in 2021: one hundred twenty-six dollars ($126)."
-- P21: "(C) ... in 2022: one hundred thirty-five dollars ($135)."
-- Years before 2020 have no rate in the text; 0 is returned (see the open points above).
def classroomRateCents (year : Nat) (bps : List Nat) : Nat :=
  if year == 2020 then 11700
  else if year == 2021 then 12600
  else if year == 2022 then 13500
  else if year ≥ 2023 then applyIncreases 13500 bps (year - 2022)
  else 0

-- P16: "The minimum salary required by subparagraph (B) ... shall be calculated using classroom hours"
-- P23: "if a laboratory, art studio course, clinical course, or other nonlecture course has more classroom hours than a lecture-based course with the same number of units ..., the minimum salary ... shall be that of the lecture-based course with the same number of units."
def courseMinPay (c : Case) : Nat :=
  let hours : Nat := (match c.lectureCourseSameUnitsHours with
    | some h => min c.classroomHours h
    | none => c.classroomHours)
  hours * classroomRateCents c.year c.minWageIncreaseBasisPoints

/-- Whether the instructor is classified as professional and exempt from Section 226(a)(2),(3),(9) and Sections 510 and 512 under this section (true = exempt). It does not cover other exemptions. -/
-- P01: "...shall be exempt from ... Sections 510 and 512, when all of the following apply:" (1) professional capacity, and (2) salary basis plus one of the minimum compensations.
-- P05/P06: "(A) The employee is primarily engaged in an occupation commonly recognized as a learned or artistic profession; and (B) The employee customarily and regularly exercises discretion and independent judgment"
-- P11: "(2) The employee is paid on a salary basis ... and receives one of the following minimum compensations:" (A) monthly, (B) per course, (C) collective bargaining agreement - these are alternatives.
-- P12: "(A) A monthly salary equivalent to no less than two times the state minimum wage for employment in which the employee is employed for at least 40 hours per week." Read as 2 x wage x 40 x 52 / 12, compared without division.
-- P13: "(B) When employed per course or laboratory, a salary ... calculated on the basis of classroom hours as set forth in subdivision (b)."
-- P14: "(C) When employed under a collective bargaining agreement, payment pursuant to that collective bargaining agreement, if the classification ... is expressly included ... in clear and unambiguous terms."
-- P28: independent institution (all together).
def isExempt (c : Case) : Bool :=
  let payOk : Bool := (match c.pay with
    | Pay.monthly => decide (c.stateMinWageCents * 4160 ≤ c.monthlySalaryCents * 12)
    | Pay.perCourse => decide (courseMinPay c ≤ c.coursePayCents)
    | Pay.cba => c.cbaExpressAndPaid)
  c.teachesCourseOrLab && c.institutionIsIndependent && c.primarilyLearnedOrArtistic
    && c.exercisesDiscretion && c.salaryBasis && payOk

/-- The minimum per-course or per-lab salary under subdivision (b), in cents: classroom hours (limited by P23 if it applies) times the rate for the year (P19-P22). It covers only course-related work, not other work (P24-P25). -/
-- P17: "The minimum payment that is calculated using classroom hours shall encompass payment for all classroom or laboratory time, preparation, grading, office hours, and other course- or laboratory-related work ... and no separate payment shall be required."
-- P27: "'Classroom hour' means the time spent in the primary forum of the course or laboratory, regardless of whether the forum is inperson or virtual."
def minCoursePayCents (c : Case) : Nat :=
  courseMinPay c

-- Test facts: an instructor who meets every condition except pay.
#guard isExempt { teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.monthly, stateMinWageCents := 1600, monthlySalaryCents := 554667 } == true
#guard isExempt { teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.monthly, stateMinWageCents := 1600, monthlySalaryCents := 554666 } == false
#guard isExempt { teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.perCourse, classroomHours := 3, year := 2020, coursePayCents := 35100 } == true
#guard isExempt { teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.perCourse, classroomHours := 3, year := 2020, coursePayCents := 35099 } == false
#guard isExempt { teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.cba, cbaExpressAndPaid := true } == true
#guard isExempt { teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.cba, cbaExpressAndPaid := false } == false
#guard isExempt { teachesCourseOrLab := true, institutionIsIndependent := false, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.cba, cbaExpressAndPaid := true } == false
#guard isExempt { teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := false, salaryBasis := true, pay := Pay.cba, cbaExpressAndPaid := true } == false
#guard isExempt { teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := false, pay := Pay.cba, cbaExpressAndPaid := true } == false
#guard isExempt {} == false
#guard minCoursePayCents { classroomHours := 3, year := 2020 } == 35100
#guard minCoursePayCents { classroomHours := 3, year := 2021 } == 37800
#guard minCoursePayCents { classroomHours := 1, year := 2022 } == 13500
#guard minCoursePayCents { classroomHours := 1, year := 2023, minWageIncreaseBasisPoints := [500] } == 14175
#guard minCoursePayCents { classroomHours := 1, year := 2024, minWageIncreaseBasisPoints := [1000, 0] } == 14850
#guard minCoursePayCents { classroomHours := 1, year := 2023 } == 13500
#guard minCoursePayCents { classroomHours := 5, lectureCourseSameUnitsHours := some 3, year := 2021 } == 37800
#guard minCoursePayCents { classroomHours := 3, year := 2019 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- rate 2020, 10 hours (P16 P19): 10 x $117 = $1,170
#guard (minCoursePayCents {classroomHours := 10, year := 2020} == 117000)

-- rate 2021, 10 hours (P16 P20): 10 x $126 = $1,260
#guard (minCoursePayCents {classroomHours := 10, year := 2021} == 126000)

-- rate 2022, 10 hours (P16 P21): 10 x $135 = $1,350
#guard (minCoursePayCents {classroomHours := 10, year := 2022} == 135000)

-- rate 2023 with 10% increase (P22): $135 x 1.10 = $148.50; x10 = $1,485
#guard (minCoursePayCents {classroomHours := 10, year := 2023, minWageIncreaseBasisPoints := [1000]} == 148500)

-- rate 2024 compounded 10% twice (P22): $148.50 x 1.10 = $163.35; x10 = $1,633.50
#guard (minCoursePayCents {classroomHours := 10, year := 2024, minWageIncreaseBasisPoints := [1000, 1000]} == 163350)

-- rate 2023 with 5% increase, 3 hours (P22): $135 x 1.05 = $141.75; x3 = $425.25
#guard (minCoursePayCents {classroomHours := 3, year := 2023, minWageIncreaseBasisPoints := [500]} == 42525)

-- rate 2024 with 0% then 5% (P22): $135 unchanged in 2023, then x1.05 = $141.75
#guard (minCoursePayCents {classroomHours := 1, year := 2024, minWageIncreaseBasisPoints := [0, 500]} == 14175)

-- nonlecture course limited to lecture hours (P23): minimum is that of the lecture course: 45 x $135 = $6,075
#guard (minCoursePayCents {classroomHours := 60, year := 2022, lectureCourseSameUnitsHours := some 45} == 607500)

-- exempt monthly well above minimum (P01 P02 P05 P06 P11 P12): $6,000/month exceeds twice $16.50 x 40 h/week monthly equivalent (about $5,720)
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.monthly, monthlySalaryCents := 600000, stateMinWageCents := 1650} == true)

-- monthly well below minimum (P11 P12): $5,000/month is below twice the minimum wage monthly equivalent under any month conversion
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.monthly, monthlySalaryCents := 500000, stateMinWageCents := 1650} == false)

-- not teaching a course (P01): must be employed to provide instruction
#guard (isExempt {teachesCourseOrLab := false, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.monthly, monthlySalaryCents := 600000, stateMinWageCents := 1650} == false)

-- not independent institution (P01 P28): must be independent institution of higher education
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := false, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.monthly, monthlySalaryCents := 600000, stateMinWageCents := 1650} == false)

-- not learned or artistic (P05): professional capacity requires learned or artistic profession
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := false, exercisesDiscretion := true, salaryBasis := true, pay := Pay.monthly, monthlySalaryCents := 600000, stateMinWageCents := 1650} == false)

-- no discretion (P06): requires discretion and independent judgment
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := false, salaryBasis := true, pay := Pay.monthly, monthlySalaryCents := 600000, stateMinWageCents := 1650} == false)

-- not salary basis (P11): must be paid on a salary basis
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := false, pay := Pay.monthly, monthlySalaryCents := 600000, stateMinWageCents := 1650} == false)

-- per course exactly minimum (P13 P16 P21): 40 x $135 = $5,400; minimum met exactly
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.perCourse, classroomHours := 40, year := 2022, coursePayCents := 540000} == true)

-- per course one cent under (P13 P16 P21): below the $5,400 minimum
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.perCourse, classroomHours := 40, year := 2022, coursePayCents := 539999} == false)

-- per course one cent over (P13 P16 P21): above the minimum
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.perCourse, classroomHours := 40, year := 2022, coursePayCents := 540001} == true)

-- per course lab paid at lecture minimum (P13 P23): lab minimum is lecture course minimum 45 x $135 = $6,075
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.perCourse, classroomHours := 60, year := 2022, lectureCourseSameUnitsHours := some 45, coursePayCents := 607500} == true)

-- per course lab under lecture minimum (P13 P23): one cent under $6,075
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.perCourse, classroomHours := 60, year := 2022, lectureCourseSameUnitsHours := some 45, coursePayCents := 607499} == false)

-- CBA express and paid (P14 P15): CBA payment with clear express classification suffices; no monthly or per-course amount needed
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.cba, cbaExpressAndPaid := true} == true)

-- CBA not express (P14): CBA must expressly include the classification
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := true, salaryBasis := true, pay := Pay.cba, cbaExpressAndPaid := false} == false)

-- CBA ok but no discretion (P06 P14): both paragraphs (1) and (2) must apply
#guard (isExempt {teachesCourseOrLab := true, institutionIsIndependent := true, primarilyLearnedOrArtistic := true, exercisesDiscretion := false, salaryBasis := true, pay := Pay.cba, cbaExpressAndPaid := true} == false)

end CaliforniaLaw.LAB.S515_7
