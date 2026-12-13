/-!
# Labor Code § 1293.1

Status: **passed**

## The law

Stats. 1994, Ch. 1175, Sec. 7 (AB 1900, 1993-94 session). In force from 1995-01-01.

**P01** (a) Except as provided in subdivision (c) of Section 1394, no minor under the age of 12 years may be employed or permitted to work, or accompany or be permitted to accompany an employed parent or guardian, in an agricultural zone of danger.

**P02** As used in this section, “agricultural zone of danger” means any or all of the following:

**P03** (1) On or about moving equipment.

**P04** (2) In or about unprotected chemicals.

**P05** (3) In or about any unprotected water hazard.

**P06** The Department of Industrial Relations may, after hearing, determine other hazards that constitute an agricultural zone of danger.

**P07** (b) Except for employment described in subdivision (a) of Section 1394, no minor under the age of 12 years may be employed or permitted to work, or accompany an employed parent or guardian, in any of the occupations declared hazardous for employment of minors below 16 years of age in Section 570.71 of Title 29 of the Code of Federal Regulations, as that regulation may be amended from time to time.
-/

/-!
## Choices made where the text is open

- (a) says "in an agricultural zone of danger". I require BOTH an agricultural setting and at least one listed hazard (moving equipment, unprotected chemicals, unprotected water hazard, or a DIR-determined hazard). The definition could be read as the hazard alone being enough.
- "Any or all of the following" is read as any one hazard being enough.
- (a) says "permitted to accompany" an employed parent or guardian, but (b) says only "accompany". I treat both subdivisions the same way (employed, permitted to work, or accompanying). This may or may not be the intended meaning.
- The exception for 1394(c) is applied to all of (a); the exception for 1394(a) is applied only to (b), and is turned off by the given fact employmentDescribedIn1394a. Whether the (b) exception covers accompanying (not only employment) is unclear.
- "Under the age of 12" is read as ageYears < 12.
- Whether a DIR determination "after hearing" exists is taken as the given fact nearOtherDeterminedHazard. Header facts for 29 CFR 570.71 "as amended" are taken as given.
- A hazard listed in P03-P05 (e.g. moving equipment) outside an agricultural setting: the definition in P02-P05 does not itself say "agricultural", so whether (a) applies is unclear.
- A child accompanying a parent whose employment is described in 1394(a) in a hazardous federal occupation: whether the "employment described in 1394(a)" exception also covers accompaniment.
-/

/-!
## Points a checker marked as unclear or missing

- P02 defines 'agricultural zone of danger' as any of the listed hazards, with no separate agricultural-setting element. The code also requires inAgriculturalSetting. That is a defensible reading from the term itself, but the definition read literally does not require it.
- (b) says 'Except for employment described in 1394(a)'. The code applies that exception to accompanying a parent as well as to the minor's own employment. That is a fair reading.
- P01 includes 'permitted to accompany' but P07 says only 'accompany'. The code merges the two into one activity, which is harmless.
-/

namespace CaliforniaLaw.LAB.S1293_1

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- What the minor is doing (P01, P07). -/
inductive Activity where
  /-- Employed or permitted to work. -/
  | employedOrPermittedToWork
  /-- Accompanying (or permitted to accompany) an employed parent or guardian. -/
  | accompanyingEmployedParentOrGuardian
  /-- Neither. -/
  | neither
  deriving DecidableEq, Repr

/-- One minor's situation. -/
structure Case where
  /-- Date of the work/accompaniment. In force from 1995-01-01. -/
  date : Date := {}
  /-- Age of the minor in whole years. -/
  ageYears : Nat := 0
  /-- What the minor is doing. -/
  activity : Activity := Activity.neither
  /-- P03: on or about moving equipment. -/
  nearMovingEquipment : Bool := false
  /-- P04: in or about unprotected chemicals. -/
  nearUnprotectedChemicals : Bool := false
  /-- P05: in or about an unprotected water hazard. -/
  nearUnprotectedWaterHazard : Bool := false
  /-- P06: in or about another hazard the Department of Industrial Relations determined, after hearing, to be an agricultural zone of danger. -/
  nearOtherDeterminedHazard : Bool := false
  /-- P01: the work or accompaniment is in an agricultural setting (agricultural zone of danger). -/
  inAgriculturalSetting : Bool := false
  /-- P01: the exception of Labor Code Section 1394(c) applies (left to that section). -/
  exception1394c : Bool := false
  /-- P07: the employment is described in Labor Code Section 1394(a) (left to that section). -/
  employmentDescribedIn1394a : Bool := false
  /-- P07: the occupation is declared hazardous for minors under 16 by 29 CFR 570.71 (as amended). -/
  occupationHazardousUnder29CFR570_71 : Bool := false
  deriving DecidableEq, Repr

/-- Helper: a is on or after b. -/
def dateGe (a b : Date) : Bool :=
  a.year > b.year || (a.year == b.year && (a.month > b.month || (a.month == b.month && a.day >= b.day)))

/-- Helper: the minor is employed/permitted to work, or accompanying an employed parent or guardian. -/
def isCoveredActivity (a : Activity) : Bool :=
  match a with
  | Activity.employedOrPermittedToWork => true
  | Activity.accompanyingEmployedParentOrGuardian => true
  | Activity.neither => false

/- "'agricultural zone of danger' means any or all of the following: (1) moving equipment (2) unprotected chemicals (3) unprotected water hazard.
   The Department of Industrial Relations may, after hearing, determine other hazards" -/
def inZoneOfDanger (c : Case) : Bool :=
  c.nearMovingEquipment || c.nearUnprotectedChemicals || c.nearUnprotectedWaterHazard || c.nearOtherDeterminedHazard

/- (a) "Except as provided in subdivision (c) of Section 1394, no minor under the age of 12 years may be employed or permitted to work, or accompany ..., in an agricultural zone of danger."
   Reading: needs an agricultural setting AND a listed hazard. -/
def prohibitedByA (c : Case) : Bool :=
  c.ageYears < 12 && isCoveredActivity c.activity && c.inAgriculturalSetting && inZoneOfDanger c && !c.exception1394c

/- (b) "Except for employment described in subdivision (a) of Section 1394, no minor under the age of 12 years may be employed or permitted to work, or accompany an employed parent or guardian,
   in any of the occupations declared hazardous for employment of minors below 16 years of age in Section 570.71 of Title 29 of the Code of Federal Regulations" -/
def prohibitedByB (c : Case) : Bool :=
  c.ageYears < 12 && isCoveredActivity c.activity && c.occupationHazardousUnder29CFR570_71 && !c.employmentDescribedIn1394a

/-- True if the minor's employment or accompaniment is prohibited by (a) or (b). Does NOT cover penalties. -/
def isProhibited (c : Case) : Bool :=
  dateGe c.date { year := 1995, month := 1, day := 1 } && (prohibitedByA c || prohibitedByB c)

/-- Test helper: an 11-year-old working near moving equipment on a farm, in force. -/
def baseA : Case :=
  { date := { year := 1995, month := 1, day := 1 }, ageYears := 11,
    activity := Activity.employedOrPermittedToWork, nearMovingEquipment := true, inAgriculturalSetting := true }

#guard isProhibited baseA = true
#guard isProhibited { baseA with ageYears := 12 } = false
#guard isProhibited { baseA with ageYears := 0 } = true
#guard isProhibited { baseA with date := { year := 1994, month := 12, day := 31 } } = false
#guard isProhibited { baseA with exception1394c := true } = false
#guard isProhibited { baseA with activity := Activity.accompanyingEmployedParentOrGuardian } = true
#guard isProhibited { baseA with activity := Activity.neither } = false
#guard isProhibited { baseA with nearMovingEquipment := false } = false
#guard isProhibited { baseA with nearMovingEquipment := false, nearOtherDeterminedHazard := true } = true
#guard isProhibited { baseA with nearMovingEquipment := false, nearUnprotectedWaterHazard := true } = true
#guard isProhibited { baseA with nearMovingEquipment := false, occupationHazardousUnder29CFR570_71 := true } = true
#guard isProhibited { baseA with nearMovingEquipment := false, occupationHazardousUnder29CFR570_71 := true, employmentDescribedIn1394a := true } = false
#guard isProhibited { baseA with nearMovingEquipment := false, occupationHazardousUnder29CFR570_71 := true, ageYears := 12 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- age 11 working near moving equipment (P01 P03): under 12 in agricultural zone of danger
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 11, activity := Activity.employedOrPermittedToWork, inAgriculturalSetting := true, nearMovingEquipment := true} == true)

-- age 12 near moving equipment (P01 P03): not under 12
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 12, activity := Activity.employedOrPermittedToWork, inAgriculturalSetting := true, nearMovingEquipment := true} == false)

-- age 13 near moving equipment (P01 P03): not under 12
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 13, activity := Activity.employedOrPermittedToWork, inAgriculturalSetting := true, nearMovingEquipment := true} == false)

-- age 11 accompanying parent near chemicals (P01 P04): accompanying a parent is covered
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 11, activity := Activity.accompanyingEmployedParentOrGuardian, inAgriculturalSetting := true, nearUnprotectedChemicals := true} == true)

-- age 8 working near water hazard (P01 P05): water hazard is a zone of danger
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 8, activity := Activity.employedOrPermittedToWork, inAgriculturalSetting := true, nearUnprotectedWaterHazard := true} == true)

-- department-determined hazard (P01 P06): hazard determined after hearing
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 10, activity := Activity.employedOrPermittedToWork, inAgriculturalSetting := true, nearOtherDeterminedHazard := true} == true)

-- neither working nor accompanying (P01 P05): neither employed nor accompanying
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 8, activity := Activity.neither, inAgriculturalSetting := true, nearUnprotectedWaterHazard := true} == false)

-- agricultural work with no hazard (P01 P02): no zone of danger, no hazardous occupation
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 11, activity := Activity.employedOrPermittedToWork, inAgriculturalSetting := true} == false)

-- 1394(c) exception (P01 P03): (a) excepts 1394(c)
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 11, activity := Activity.employedOrPermittedToWork, inAgriculturalSetting := true, nearMovingEquipment := true, exception1394c := true} == false)

-- hazardous federal occupation, age 11 (P07): (b) prohibits
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 11, activity := Activity.employedOrPermittedToWork, occupationHazardousUnder29CFR570_71 := true} == true)

-- hazardous federal occupation, age 12 (P07): not under 12
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 12, activity := Activity.employedOrPermittedToWork, occupationHazardousUnder29CFR570_71 := true} == false)

-- hazardous occupation, 1394(a) employment (P07): (b) excepts 1394(a) employment
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 11, activity := Activity.employedOrPermittedToWork, occupationHazardousUnder29CFR570_71 := true, employmentDescribedIn1394a := true} == false)

-- accompanying parent in hazardous occupation (P07): (b) covers accompanying
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 11, activity := Activity.accompanyingEmployedParentOrGuardian, occupationHazardousUnder29CFR570_71 := true} == true)

-- 1394(c) exception does not excuse (b) (P01 P07): (b) is independent and has only the 1394(a) exception
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 11, activity := Activity.employedOrPermittedToWork, inAgriculturalSetting := true, nearMovingEquipment := true, exception1394c := true, occupationHazardousUnder29CFR570_71 := true} == true)

-- 1394(a) does not excuse (a) (P01 P03 P07): (a) excepts only 1394(c)
#guard (isProhibited {date := {year := 2000, month := 6, day := 1}, ageYears := 11, activity := Activity.employedOrPermittedToWork, inAgriculturalSetting := true, nearMovingEquipment := true, employmentDescribedIn1394a := true} == true)

-- day before in force (P01 P03): in force from 1995-01-01
#guard (isProhibited {date := {year := 1994, month := 12, day := 31}, ageYears := 11, activity := Activity.employedOrPermittedToWork, inAgriculturalSetting := true, nearMovingEquipment := true} == false)

-- first day in force (P01 P03): in force
#guard (isProhibited {date := {year := 1995, month := 1, day := 1}, ageYears := 11, activity := Activity.employedOrPermittedToWork, inAgriculturalSetting := true, nearMovingEquipment := true} == true)

end CaliforniaLaw.LAB.S1293_1
