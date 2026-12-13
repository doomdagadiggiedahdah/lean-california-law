/-!
# Vehicle Code § 23538

Status: **passed**

## The law

Stats. 2013, Ch. 22, Sec. 87 (AB 75, 2013-14 session). In force from 2013-07-01.

**P01** (a) (1) If the court grants probation to person punished under Section 23536, in addition to the provisions of Section 23600 and any other terms and conditions imposed by the court, the court shall impose as a condition of probation that the person pay a fine of at least three hundred ninety dollars ($390), but not more than one thousand dollars ($1,000).

**P02** The court may also impose,
as a condition of probation, that the person be confined in a county jail for at least 48 hours, but not more than six months.

**P03** (2) The person’s privilege to operate a motor vehicle shall be suspended by the department under paragraph (1) of subdivision (a) of Section 13352 or Section 13352.1.

**P04** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P05** (3) Whenever, when considering the circumstances taken as a whole, the court determines that the person punished under this section would present a traffic safety or public safety risk if authorized to operate a motor vehicle during the period of suspension imposed under paragraph (1) of subdivision (a) of Section 13352 or Section 13352.1, the court may disallow the issuance of a restricted driver’s license required under Section 13352.4.

**P06** (b) In any county where the board of supervisors has approved, and the State Department of Health Care Services has licensed, a program or programs described in Section 11837.3 of the Health and Safety Code, the court shall also impose as a condition of probation that the driver shall enroll and participate in, and successfully complete a driving-under-the-influence program, licensed pursuant to Section 11836 of the Health and Safety Code, in the driver’s county of residence or employment, as designated by the court.

**P07** For the purposes of this subdivision, enrollment in, participation in, and completion of an approved program shall be subsequent to the date of the current violation.

**P08** Credit may not be given for any program activities completed prior to the date of the current violation.

**P09** (1) The court shall refer a first offender whose blood-alcohol concentration was less than 0.20
percent, by weight, to participate for at least three months or longer, as ordered by the court, in a licensed program that consists of at least 30 hours of program activities, including those education, group counseling, and individual interview sessions described in Chapter 9 (commencing with Section 11836) of Part 2 of Division 10.5 of the Health and Safety Code.

**P10** (2) The court shall refer a first offender whose blood-alcohol concentration was 0.20 percent or more, by weight, or who refused to take a chemical test, to participate for at least nine months or longer, as ordered by the court, in a licensed program that consists of at least 60 hours of program activities, including those education, group counseling, and individual interview sessions described in Chapter 9 (commencing with Section 11836) of Part 2 of Division 10.5 of the Health and Safety Code.

**P11** (3) The court shall
advise the person at the time of sentencing that the driving privilege shall not be restored until proof satisfactory to the department of successful completion of a driving-under-the-influence program of the length required under this code that is licensed pursuant to Section 11836 of the Health and Safety Code has been received in the department’s headquarters.

**P12** (c) (1) The court shall revoke the person’s probation pursuant to Section 23602, except for good cause shown, for the failure to enroll in, participate in, or complete a program specified in subdivision (b).

**P13** (2) The court, in establishing reporting requirements, shall consult with the county alcohol program administrator.

**P14** The county alcohol program administrator shall coordinate the reporting requirements with the department and with the State Department of Health Care Services.

**P15** That reporting shall
ensure that all persons who, after being ordered to attend and complete a program, may be identified for either (A) failure to enroll in, or failure to successfully complete, the program, or (B) successful completion of the program as ordered.
-/

/-!
## Choices made where the text is open

- P09/P10 are read as applying only when probation is granted and the county has an approved program (per P06 "also impose"); is that right, or do they apply regardless of county?
- Fine is modelled in cents ($390 = 39000, $1,000 = 100000); fine bounds are inclusive.
- "at least three months or longer, as ordered by the court": the statutory minimum is modelled; the court may order more.
- Header has no fact for non-first offenders' programs; this section does not say what applies to them (0 returned).
- What counts as "good cause" in P12 and "traffic safety or public safety risk" in P05 is left to the court.
-/

/-!
## Points a checker marked as unclear or missing

- P06 requires a DUI program for any driver granted probation in a county with a program, not only first offenders. The code returns 0 months and 0 hours for non-first offenders. That is defensible, since P09 and P10 set minimums only for first offenders. But 0 should not be read as 'no program required'.
- BAC is a whole number of hundredths. A value such as 0.199 must be truncated to 19 by the caller; rounding up to 20 would wrongly move it into the P10 tier.
- Not modelled: optional jail of 48 hours to 6 months (P02), licence surrender and suspension (P03-P04), refusal of a restricted licence (P05), no credit for pre-violation activities (P07-P08), and probation revocation without good cause (P12).
-/

namespace CaliforniaLaw.VEH.S23538

/-- Facts about a person punished under Section 23536 and granted probation. -/
structure Case where
  /-- The court granted probation to the person punished under Section 23536 (P01). -/
  probationGranted : Bool := false
  /-- The person is a first offender (P09, P10). -/
  isFirstOffender : Bool := false
  /-- Blood-alcohol concentration by weight, in hundredths of a percent (0.20 percent = 20) (P09, P10). -/
  bacHundredthsPercent : Nat := 0
  /-- The person refused to take a chemical test (P10). -/
  refusedChemicalTest : Bool := false
  /-- The county board of supervisors has approved, and the State Department of Health Care Services has
  licensed, a program described in Health and Safety Code 11837.3 (P06). -/
  countyHasApprovedProgram : Bool := false
  deriving DecidableEq, Repr

/-- Minimum fine in cents the court must impose as a condition of probation (P01); 0 if probation not granted. -/
-- "the court shall impose as a condition of probation that the person pay a fine of at least three hundred ninety dollars ($390)"
def minFineCents (c : Case) : Nat :=
  if c.probationGranted then 39000 else 0

/-- Maximum fine in cents the court may impose as a condition of probation (P01); 0 if probation not granted. -/
-- "but not more than one thousand dollars ($1,000)."
def maxFineCents (c : Case) : Nat :=
  if c.probationGranted then 100000 else 0

/-- Helper: a program referral is required (P06, P09, P10).
Reading: the referral in (b)(1)/(2) applies only where probation is granted and the county has an approved program. -/
def programRequired (c : Case) : Bool :=
  c.probationGranted && c.countyHasApprovedProgram && c.isFirstOffender

/-- Helper: the severe tier: BAC 0.20 or more, or refused a chemical test (P10). -/
def severeTier (c : Case) : Bool :=
  c.bacHundredthsPercent >= 20 || c.refusedChemicalTest

/-- Minimum length in months of the licensed DUI program the court must order for a first offender (P09, P10);
0 if no program is required under the facts (including non-first offenders, which this section does not address). -/
-- P09: "first offender whose blood-alcohol concentration was less than 0.20 percent ... at least three months"
-- P10: "0.20 percent or more, ... or who refused to take a chemical test, ... at least nine months"
def minProgramMonths (c : Case) : Nat :=
  if programRequired c then (if severeTier c then 9 else 3) else 0

/-- Minimum hours of program activities of the licensed DUI program required (P09, P10); 0 if none required. -/
-- P09: "at least 30 hours"; P10: "at least 60 hours"
def minProgramHours (c : Case) : Nat :=
  if programRequired c then (if severeTier c then 60 else 30) else 0

#guard minFineCents { probationGranted := true } == 39000
#guard minFineCents {} == 0
#guard maxFineCents { probationGranted := true } == 100000
#guard maxFineCents {} == 0
#guard minProgramMonths { probationGranted := true, isFirstOffender := true, countyHasApprovedProgram := true, bacHundredthsPercent := 19 } == 3
#guard minProgramMonths { probationGranted := true, isFirstOffender := true, countyHasApprovedProgram := true, bacHundredthsPercent := 20 } == 9
#guard minProgramMonths { probationGranted := true, isFirstOffender := true, countyHasApprovedProgram := true, bacHundredthsPercent := 5, refusedChemicalTest := true } == 9
#guard minProgramHours { probationGranted := true, isFirstOffender := true, countyHasApprovedProgram := true, bacHundredthsPercent := 19 } == 30
#guard minProgramHours { probationGranted := true, isFirstOffender := true, countyHasApprovedProgram := true, bacHundredthsPercent := 21 } == 60
#guard minProgramHours { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 21 } == 0
#guard minProgramMonths { probationGranted := true, countyHasApprovedProgram := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- minimum fine on probation (P01): at least $390
#guard (minFineCents { probationGranted := true } == 39000)

-- maximum fine on probation (P01): not more than $1,000
#guard (maxFineCents { probationGranted := true } == 100000)

-- no probation, min fine (P01): condition of probation only
#guard (minFineCents { probationGranted := false } == 0)

-- no probation, max fine (P01): condition of probation only
#guard (maxFineCents { probationGranted := false } == 0)

-- first offender BAC 0.19, months (P06 P09): less than 0.20: at least three months
#guard (minProgramMonths { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 19, countyHasApprovedProgram := true } == 3)

-- first offender BAC 0.19, hours (P06 P09): at least 30 hours
#guard (minProgramHours { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 19, countyHasApprovedProgram := true } == 30)

-- first offender BAC 0.20, months (P06 P10): 0.20 or more: nine months
#guard (minProgramMonths { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 20, countyHasApprovedProgram := true } == 9)

-- first offender BAC 0.20, hours (P06 P10): 60 hours
#guard (minProgramHours { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 20, countyHasApprovedProgram := true } == 60)

-- first offender BAC 0.21, months (P10): over 0.20
#guard (minProgramMonths { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 21, countyHasApprovedProgram := true } == 9)

-- first offender BAC 0.21, hours (P10): over 0.20
#guard (minProgramHours { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 21, countyHasApprovedProgram := true } == 60)

-- first offender BAC 0.08, months (P09): under 0.20
#guard (minProgramMonths { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 8, countyHasApprovedProgram := true } == 3)

-- refused test, months (P10): refusal: nine months
#guard (minProgramMonths { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 0, refusedChemicalTest := true, countyHasApprovedProgram := true } == 9)

-- refused test, hours (P10): refusal: 60 hours
#guard (minProgramHours { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 0, refusedChemicalTest := true, countyHasApprovedProgram := true } == 60)

-- refused test with BAC 0.19 recorded (P10): refusal alone triggers (2)
#guard (minProgramMonths { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 19, refusedChemicalTest := true, countyHasApprovedProgram := true } == 9)

-- not first offender, months (P09 P10): section addresses first offenders only
#guard (minProgramMonths { probationGranted := true, isFirstOffender := false, bacHundredthsPercent := 25, countyHasApprovedProgram := true } == 0)

-- not first offender, hours (P09 P10): section addresses first offenders only
#guard (minProgramHours { probationGranted := true, isFirstOffender := false, bacHundredthsPercent := 25, countyHasApprovedProgram := true } == 0)

-- no approved county program, months (P06): (b) applies only in counties with an approved program
#guard (minProgramMonths { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 10, countyHasApprovedProgram := false } == 0)

-- no approved county program, hours (P06): (b) applies only in counties with an approved program
#guard (minProgramHours { probationGranted := true, isFirstOffender := true, bacHundredthsPercent := 25, countyHasApprovedProgram := false } == 0)

-- no probation, program months (P06): program is a condition of probation
#guard (minProgramMonths { probationGranted := false, isFirstOffender := true, bacHundredthsPercent := 10, countyHasApprovedProgram := true } == 0)

end CaliforniaLaw.VEH.S23538
