/-!
# Vehicle Code § 23562

Status: **passed**

## The law

Stats. 2004, Ch. 551, Sec. 22 (SB 1697, 2003-04 session). In force from 2005-09-20.

**P01** If the court grants probation to a person punished under Section 23560, in addition to the provisions of Section 23600 and any other terms and conditions imposed by the court, the court shall impose as conditions of probation that the person be subject to either subdivision (a) or (b), as follows:

**P02** (a) Be confined in the county jail for at least 120 days and pay a fine of at
least three hundred ninety dollars ($390), but not more than five thousand dollars ($5,000).

**P03** The person’s privilege to operate a motor vehicle shall be revoked by the department under paragraph (4) of subdivision (a) of Section 13352.

**P04** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P05** (b) All of the following apply:

**P06** (1) Be confined in the county jail for at least 30 days, but not more than one year.

**P07** (2) Pay a fine of at least three hundred ninety dollars ($390), but not more than one thousand dollars ($1,000).

**P08** (3) The privilege to operate a motor vehicle shall be revoked by the department under paragraph (4) of subdivision (a) of Section 13352.

**P09** The court shall require the person to
surrender the driver’s license to the court in accordance with Section 13550.

**P10** (4) Either of the following:

**P11** (A) Enroll and participate, for at least 18 months subsequent to the date of the underlying violation and in a manner satisfactory to the court, in a driving-under-the-influence program licensed pursuant to Section 11836 of the Health and Safety Code, if available in the county of the person’s residence or employment, as designated by the court.

**P12** The person shall complete the entire program subsequent to, and shall not be given any credit for program activities completed prior to, the date of the current violation.

**P13** The program shall provide for persons who cannot afford the program fee pursuant to paragraph (2) of subdivision (b) of Section 11837.4 of the Health and Safety Code in order to enable those persons to participate.

**P14** (B) Enroll and participate, for at least 30 months subsequent to the date of the underlying violation and in a manner satisfactory to the court, in a driving-under-the-influence program licensed pursuant to Section 11836 of the Health and Safety Code, if available in the county of the person’s residence or employment.

**P15** The person shall complete the entire program subsequent to, and shall not be given any credit for program activities completed prior to, the date of the current violation.

**P16** (c) The court shall advise the person at the time of sentencing that the driving privilege shall not be restored until the person has provided proof satisfactory to the department of successful completion of a driving-under-the-influence program of the length required under this code that is licensed pursuant to Section 11836 of the Health and Safety Code.

**P17** (d) This section shall become
operative on September 20, 2005.
-/

/-!
## Choices made where the text is open

- Under (b)(4), if no licensed DUI program is available in the county of residence or employment, the text says nothing about what the court must do instead. I return 0 months; please confirm.
- (b)(4)(A) says "as designated by the court" and (B) does not; I treat the court's choice between 18 and 30 months as an input (programLength) for both. Please confirm.
- Under (a) there is no program requirement in this section; I return 0 months. Section 23600 or other law may add one, which this file does not cover.
- P03/P08 (license revocation) and P04/P09 (license surrender) are worded as conditions but need facts not in the header, so they are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- when no program is available, the code returns 0 months. 'If available' supports this, but it is not certain.
- the P17 operative date (2005-09-20), whether probation was granted, and whether the person was punished under 23560 cannot be expressed. The Case assumes all of them.
- the one-year jail maximum under (b)(1), revocation and surrender (P03, P04, P08, P09), and the P16 advisement are not modeled.
-/

namespace CaliforniaLaw.VEH.S23562

/-- Which probation condition set the court imposes (P01): `a` is subdivision (a) (P02-P04), `b` is subdivision (b) (P05-P15). -/
inductive ProbationOption where
  | a
  | b
  deriving DecidableEq, Repr

/-- Which DUI program length the court designates under subdivision (b)(4): 18 months (P11, (4)(A)) or 30 months (P14, (4)(B)). -/
inductive ProgramLength where
  | months18
  | months30
  deriving DecidableEq, Repr

/-- A person punished under Section 23560 whom the court has granted probation. -/
structure Case where
  /-- Which of subdivision (a) or (b) the court imposes as a probation condition (P01). -/
  optionImposed : ProbationOption := ProbationOption.a
  /-- Only matters under (b): which program length (18 or 30 months) the court designates (P11, P14). -/
  programLength : ProgramLength := ProgramLength.months18
  /-- Whether a licensed DUI program (Health and Safety Code 11836) is available in the county of the person's residence or employment (P11, P14). -/
  programAvailable : Bool := true
  deriving DecidableEq, Repr

/- (a) "Be confined in the county jail for at least 120 days ..."
   (b)(1) "Be confined in the county jail for at least 30 days, but not more than one year."
   Only the minimum is returned here. -/
/-- Minimum county jail confinement, in days, imposed as a probation condition: 120 under (a), 30 under (b) (P02, P06). Does not cover other terms under Section 23600 or elsewhere. -/
def minJailDays (c : Case) : Nat :=
  match c.optionImposed with
  | ProbationOption.a => 120
  | ProbationOption.b => 30

/- (a) "... pay a fine of at least three hundred ninety dollars ($390), but not more than five
   thousand dollars ($5,000)."
   (b)(2) "Pay a fine of at least three hundred ninety dollars ($390), but not more than one
   thousand dollars ($1,000)." -/
/-- Minimum fine in cents ($390 = 39000) under the chosen option (P02, P07). Does not cover penalty assessments or fees. -/
def minFineCents (c : Case) : Nat :=
  match c.optionImposed with
  | ProbationOption.a => 39000
  | ProbationOption.b => 39000

/-- Maximum fine in cents under the chosen option: $5,000 under (a) (P02), $1,000 under (b) (P07). -/
def maxFineCents (c : Case) : Nat :=
  match c.optionImposed with
  | ProbationOption.a => 500000
  | ProbationOption.b => 100000

/- (b)(4)(A) "Enroll and participate, for at least 18 months subsequent to the date of the
   underlying violation ... in a driving-under-the-influence program ..., if available in the
   county of the person's residence or employment, as designated by the court."
   (B) "Enroll and participate, for at least 30 months ... if available in the county of the
   person's residence or employment."
   Under (a) there is no program requirement. If no program is available, no minimum is
   returned (0); see the open points above. -/
/-- Minimum months of DUI program participation, counted from the date of the underlying violation: 0 under (a) or when no program is available; otherwise 18 or 30 under (b)(4) (P11, P14). -/
def minProgramMonths (c : Case) : Nat :=
  match c.optionImposed with
  | ProbationOption.a => 0
  | ProbationOption.b =>
    if c.programAvailable then
      (match c.programLength with
       | ProgramLength.months18 => 18
       | ProgramLength.months30 => 30)
    else 0

#guard minJailDays {} == 120
#guard minJailDays { optionImposed := ProbationOption.b } == 30
#guard minFineCents {} == 39000
#guard minFineCents { optionImposed := ProbationOption.b } == 39000
#guard maxFineCents {} == 500000
#guard maxFineCents { optionImposed := ProbationOption.b } == 100000
#guard minProgramMonths {} == 0
#guard minProgramMonths { optionImposed := ProbationOption.a, programLength := ProgramLength.months30 } == 0
#guard minProgramMonths { optionImposed := ProbationOption.b } == 18
#guard minProgramMonths { optionImposed := ProbationOption.b, programLength := ProgramLength.months30 } == 30
#guard minProgramMonths { optionImposed := ProbationOption.b, programAvailable := false } == 0
#guard minProgramMonths { optionImposed := ProbationOption.b, programLength := ProgramLength.months30, programAvailable := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) min jail (P02): at least 120 days
#guard (minJailDays {optionImposed := ProbationOption.a} == 120)

-- (b) min jail (P06): at least 30 days
#guard (minJailDays {optionImposed := ProbationOption.b} == 30)

-- (b) min jail not affected by program length (P06 P14): jail minimum independent of program
#guard (minJailDays {optionImposed := ProbationOption.b, programLength := ProgramLength.months30} == 30)

-- (a) min fine (P02): $390
#guard (minFineCents {optionImposed := ProbationOption.a} == 39000)

-- (b) min fine (P07): $390
#guard (minFineCents {optionImposed := ProbationOption.b} == 39000)

-- (a) max fine (P02): $5,000
#guard (maxFineCents {optionImposed := ProbationOption.a} == 500000)

-- (b) max fine (P07): $1,000
#guard (maxFineCents {optionImposed := ProbationOption.b} == 100000)

-- (b) max fine not 5000 (P07): $1,000 regardless of program length
#guard (decide (maxFineCents {optionImposed := ProbationOption.b, programLength := ProgramLength.months30} = 100000))

-- (a) program months (P02 P05): (a) has no program condition
#guard (minProgramMonths {optionImposed := ProbationOption.a} == 0)

-- (a) program months even if 30 designated (P02): program length only matters under (b)
#guard (minProgramMonths {optionImposed := ProbationOption.a, programLength := ProgramLength.months30} == 0)

-- (b) 18-month program (P11): at least 18 months
#guard (minProgramMonths {optionImposed := ProbationOption.b, programLength := ProgramLength.months18} == 18)

-- (b) 30-month program (P14): at least 30 months
#guard (minProgramMonths {optionImposed := ProbationOption.b, programLength := ProgramLength.months30} == 30)

-- (b) 18-month, no program available (P11): only if available in county
#guard (minProgramMonths {optionImposed := ProbationOption.b, programLength := ProgramLength.months18, programAvailable := false} == 0)

-- (b) 30-month, no program available (P14): only if available in county
#guard (minProgramMonths {optionImposed := ProbationOption.b, programLength := ProgramLength.months30, programAvailable := false} == 0)

end CaliforniaLaw.VEH.S23562
