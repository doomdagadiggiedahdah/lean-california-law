/-!
# Vehicle Code § 23556

Status: **passed**

## The law

Stats. 2013, Ch. 22, Sec. 88 (AB 75, 2013-14 session). In force from 2013-07-01.

**P01** (a) (1) If the court grants probation to any person punished under Section 23554, in addition to the provisions of Section 23600 and any other terms and conditions imposed by the court, the court shall impose as a condition of probation that the person be confined in the county jail for at least five days but not more than one year and pay a fine of at least three hundred ninety
dollars ($390) but not more than one thousand dollars ($1,000).

**P02** (2) The person’s privilege to operate a motor vehicle shall be suspended by the department under paragraph (2) of subdivision (a) of Section 13352.

**P03** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P04** (b) (1) In a county where the county alcohol program administrator has certified, and the board of supervisors has approved, a program or programs, the court shall also impose as a condition of probation that the driver shall participate in, and successfully complete, an alcohol and other drug education and counseling program, established pursuant to Section 11837.3 of the Health and Safety Code, as designated by the court.

**P05** (2) In any county where the board of supervisors
has approved and the State Department of Health Care Services has licensed an alcohol and other drug education and counseling program, the court shall also impose as a condition of probation that the driver enroll in, participate in, and successfully complete, a driving-under-the-influence program licensed pursuant to Section 11836 of the Health and Safety Code, in the driver’s county of residence or employment, as designated by the court.

**P06** For the purposes of this paragraph, enrollment in, participation in, and completion of, an approved program shall be subsequent to the date of the current violation.

**P07** Credit may not be given to any program activities completed prior to the date of the current violation.

**P08** (3) The court shall refer a first offender whose blood-alcohol concentration was less than 0.20 percent, by weight, to participate for three months or longer, as ordered by the court, in a licensed program that consists of at least 30 hours of
program activities, including those education, group counseling, and individual interview sessions described in Chapter 9 (commencing with Section 11836) of Part 2 of Division 10.5 of the Health and Safety Code.

**P09** (4) The court shall refer a first offender whose blood-alcohol concentration was 0.20 percent or more, by weight, or who refused to take a chemical test, to participate for nine months or longer, as ordered by the court, in a licensed program that consists of at least 60 hours of program activities, including those education, group counseling, and individual interview sessions described in Chapter 9 (commencing with Section 11836) of Part 2 of Division 10.5 of the Health and Safety Code.

**P10** (c) (1) The court shall revoke the person’s probation pursuant to Section 23602, except for good cause shown, for the failure to enroll in, participate in, or
complete a program specified in subdivision (b).

**P11** (2) The court, in establishing reporting requirements, shall consult with the county alcohol program administrator.

**P12** The county alcohol program administrator shall coordinate the reporting requirements with the department and with the State Department of Health Care Services.

**P13** That reporting shall ensure that all persons who, after being ordered to attend and complete a program, may be identified for either (A) failure to enroll in, or failure to successfully complete, the program, or (B) successful completion of the program as ordered.

**P14** (d) The court shall advise the person at the time of sentencing that the driving privilege shall not be restored until the person has provided proof satisfactory to the department of successful completion of a driving-under-the-influence program of the length required under this code that is licensed
pursuant to Section 11836 of the Health and Safety Code.

**P15** (e) This section shall become operative on September 20, 2005.
-/

/-!
## Choices made where the text is open

- P08 and P09 say "licensed program" without saying whether the county needs a P04 certified program or a P05 licensed program. I followed the header and used countyLicensedProgram (P05) only; countyCertifiedProgram is unused. Please confirm.
- Whether the P08/P09 referral applies to repeat offenders is not stated; I return 0 for them as the header says. Other law sets their program lengths.
- Header has no field for the P04 and P05 participation conditions, so they are not output anywhere. Say if you want a yes/no for them.
- "0.20 percent or more" is read as 20 or more hundredths of a percent; a refusal puts the person in the higher tier whatever the BAC.
- County where only one of the two program conditions (P04 certified/approved vs P05 approved/licensed) holds: unclear which one controls the P08/P09 referral.
- Person who refused the test but also has a recorded BAC under 0.20.
-/

/-!
## Points a checker marked as unclear or missing

- 'First offender' is not defined in the section. It is taken as an input.
- no program in county months: Reading 1 (claim false): paragraph (3) is an unconditional 'shall' with no county-approval condition, and P14 requires completion of a licensed program before the privilege is restored, so the 3-month referral applies anyway. Reading 2 (claim true): paragraph (3) sets the length of the program required by paragraph (2), which only applies 'In any county where the board of supervisors has approved and the State Department ... has licensed' a program, so with no such program there is no referral and the minimum is 0.
- no program in county hours: Reading 1 (claim false): paragraph (4) is unconditional on its face, so a first offender at 0.25 percent must be referred to a program of at least 60 hours whether or not the county has one. Reading 2 (claim true): paragraph (4) only sets the details of the program that paragraph (2) requires, and paragraph (2) applies only where the county has an approved, licensed program; with none, no referral is required and the minimum is 0.
- BAC is a whole number of hundredths. A value like 0.199 has to be truncated to 19, which gives the right tier; rounding it up to 20 would give the wrong one. The type does not enforce truncation.
- The P04/P05 county-program conditions, the P10 revocation for failure to complete (subject to good cause), and the P01 maximums (1 year, $1,000) are not modelled.
-/

namespace CaliforniaLaw.VEH.S23556

/-- A person punished under Vehicle Code Section 23554 who is granted probation (P01). -/
structure Case where
  /-- True if the person is punished under Section 23554 and the court grants probation (P01). -/
  probationGranted : Bool := false
  /-- True if the person is a first offender (P08, P09). -/
  firstOffender : Bool := true
  /-- Blood-alcohol concentration in hundredths of a percent by weight; 0.20 percent = 20 (P08, P09). Use 0 if unknown or no test. -/
  bacHundredthsPercent : Nat := 0
  /-- True if the person refused to take a chemical test (P09). -/
  refusedChemicalTest : Bool := false
  /-- True if the county alcohol program administrator has certified, and the board of supervisors approved, a program (P04). -/
  countyCertifiedProgram : Bool := false
  /-- True if the board of supervisors has approved and the State Department of Health Care Services has licensed an alcohol and other drug education and counseling program in the county (P05). -/
  countyLicensedProgram : Bool := false
  deriving DecidableEq, Repr

/-- Minimum days in county jail required as a condition of probation (P01). 0 if probation not granted. Does NOT cover the maximum (one year). -/
-- "the court shall impose as a condition of probation that the person be confined in the county jail for
-- at least five days but not more than one year"
def minJailDays (c : Case) : Nat :=
  if c.probationGranted then 5 else 0

/-- Minimum fine in cents required as a condition of probation (P01). 0 if probation not granted. Does NOT cover the maximum ($1,000) or penalty assessments. -/
-- "pay a fine of at least three hundred ninety dollars ($390) but not more than one thousand dollars ($1,000)"
def minFineCents (c : Case) : Nat :=
  if c.probationGranted then 39000 else 0

/-- Helper: a first offender on probation must be referred to a licensed program (P08, P09). Paragraphs (3) and (4) have no county-approval condition. -/
def referralRequired (c : Case) : Bool :=
  c.probationGranted && c.firstOffender

/-- Helper: the (b)(4) tier applies: BAC 0.20 percent or more, or refused the chemical test (P09). -/
def highTier (c : Case) : Bool :=
  decide (20 ≤ c.bacHundredthsPercent) || c.refusedChemicalTest

/-- Minimum months of licensed-program participation the court must order for a first offender (P08, P09). 0 if no referral is required (not a first offender, no probation, or no licensed program in the county). -/
-- (3) "a first offender whose blood-alcohol concentration was less than 0.20 percent ... three months or longer"
-- (4) "a first offender whose blood-alcohol concentration was 0.20 percent or more ... or who refused to
-- take a chemical test, to participate for nine months or longer"
-- Reading: (3) and (4) have no county condition, so countyLicensedProgram is not needed.
def minProgramMonths (c : Case) : Nat :=
  if referralRequired c then (if highTier c then 9 else 3) else 0

/-- Minimum hours of program activities in the licensed program for a first offender (P08, P09). 0 if no referral is required. -/
-- (3) "at least 30 hours of program activities"; (4) "at least 60 hours of program activities"
def minProgramHours (c : Case) : Nat :=
  if referralRequired c then (if highTier c then 60 else 30) else 0

#guard minJailDays { probationGranted := true } = 5
#guard minJailDays {} = 0
#guard minFineCents { probationGranted := true } = 39000
#guard minFineCents {} = 0
#guard minProgramMonths { probationGranted := true, countyLicensedProgram := true, bacHundredthsPercent := 19 } = 3
#guard minProgramMonths { probationGranted := true, countyLicensedProgram := true, bacHundredthsPercent := 20 } = 9
#guard minProgramMonths { probationGranted := true, countyLicensedProgram := true, bacHundredthsPercent := 21 } = 9
#guard minProgramMonths { probationGranted := true, countyLicensedProgram := true, refusedChemicalTest := true } = 9
#guard minProgramMonths { probationGranted := true, countyLicensedProgram := true } = 3
#guard minProgramMonths { probationGranted := true, countyLicensedProgram := true, firstOffender := false } = 0
#guard minProgramMonths { probationGranted := true, bacHundredthsPercent := 10 } = 3
#guard minProgramMonths { countyLicensedProgram := true } = 0
#guard minProgramHours { probationGranted := true, refusedChemicalTest := true } = 60
#guard minProgramHours { probationGranted := true, countyLicensedProgram := true, bacHundredthsPercent := 19 } = 30
#guard minProgramHours { probationGranted := true, countyLicensedProgram := true, bacHundredthsPercent := 20 } = 60
#guard minProgramHours { probationGranted := true, countyLicensedProgram := true, refusedChemicalTest := true } = 60
#guard minProgramHours { probationGranted := true } = 30

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- jail with probation (P01): at least five days
#guard (minJailDays {probationGranted := true} == 5)

-- jail no probation (P01): no probation
#guard (minJailDays {probationGranted := false} == 0)

-- fine with probation (P01): at least $390
#guard (minFineCents {probationGranted := true} == 39000)

-- fine no probation (P01): no probation
#guard (minFineCents {probationGranted := false} == 0)

-- BAC 0.19 months (P08): less than 0.20: three months
#guard (minProgramMonths {probationGranted := true, bacHundredthsPercent := 19, countyCertifiedProgram := true, countyLicensedProgram := true} == 3)

-- BAC 0.19 hours (P08): less than 0.20: 30 hours
#guard (minProgramHours {probationGranted := true, bacHundredthsPercent := 19, countyCertifiedProgram := true, countyLicensedProgram := true} == 30)

-- BAC 0.20 months (P09): 0.20 or more: nine months
#guard (minProgramMonths {probationGranted := true, bacHundredthsPercent := 20, countyCertifiedProgram := true, countyLicensedProgram := true} == 9)

-- BAC 0.20 hours (P09): 0.20 or more: 60 hours
#guard (minProgramHours {probationGranted := true, bacHundredthsPercent := 20, countyCertifiedProgram := true, countyLicensedProgram := true} == 60)

-- BAC 0.21 months (P09): over 0.20
#guard (minProgramMonths {probationGranted := true, bacHundredthsPercent := 21, countyCertifiedProgram := true, countyLicensedProgram := true} == 9)

-- BAC 0.21 hours (P09): over 0.20
#guard (minProgramHours {probationGranted := true, bacHundredthsPercent := 21, countyCertifiedProgram := true, countyLicensedProgram := true} == 60)

-- refused test months (P09): refusal: nine months
#guard (minProgramMonths {probationGranted := true, refusedChemicalTest := true, countyCertifiedProgram := true, countyLicensedProgram := true} == 9)

-- refused test hours (P09): refusal: 60 hours
#guard (minProgramHours {probationGranted := true, refusedChemicalTest := true, countyCertifiedProgram := true, countyLicensedProgram := true} == 60)

-- not first offender (P08 P09): referrals are for first offenders
#guard (minProgramMonths {probationGranted := true, firstOffender := false, bacHundredthsPercent := 25, countyCertifiedProgram := true, countyLicensedProgram := true} == 0)

-- no probation months (P08): no probation
#guard (minProgramMonths {probationGranted := false, bacHundredthsPercent := 10, countyCertifiedProgram := true, countyLicensedProgram := true} == 0)

-- audit 1 case 0 (whole section): Unlike (b)(1) and (b)(2), paragraph (3) has no county-approval condition. P14 also says the driving privilege is not restored until a licensed program is completed, so the court must still refer this first offender (BAC 0.10) for at least three months. The other side's argument that (3) only fills in (2)'s county-conditioned duty is not supported by the text.
#guard (minProgramMonths { probationGranted := true, firstOffender := true, bacHundredthsPercent := 10, countyLicensedProgram := false } == 3)

-- audit 1 case 1 (whole section): Paragraph (4) applies to any first offender who refused a chemical test and has no county-approval condition. So a 60-hour minimum applies even where no county program is licensed.
#guard (minProgramHours { probationGranted := true, firstOffender := true, refusedChemicalTest := true, countyLicensedProgram := false } == 60)

end CaliforniaLaw.VEH.S23556
