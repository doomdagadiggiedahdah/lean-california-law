/-!
# Vehicle Code § 23542

Status: **passed**

## The law

Stats. 2004, Ch. 551, Sec. 18.5 (SB 1697, 2003-04 session). In force from 2005-09-20.

**P01** (a) (1) If the court grants probation to a person punished under Section 23540, in addition to the provisions of Section 23600 and any other terms and conditions imposed by the court, the court shall impose as conditions of probation that the person be confined in county jail and fined under either of the following:

**P02** (A) For at least 10 days, but not more than one year, and pay a fine of at least three hundred ninety dollars
($390), but not more than one thousand dollars ($1,000).

**P03** (B) For at least 96 hours, but not more than one year, and pay a fine of at least three hundred ninety dollars ($390), but not more than one thousand dollars ($1,000).

**P04** A sentence of 96 hours of confinement shall be served in two increments consisting of a continuous 48 hours each.

**P05** The two 48-hour increments may be served nonconsecutively.

**P06** (2) The person’s privilege to operate a motor vehicle shall be suspended by the department under paragraph (3) of subdivision (a) of Section 13352.

**P07** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P08** (b) In addition to the conditions specified in subdivision (a), the court shall require the person to do either of the following:

**P09** (1) Enroll and participate, for at least 18 months subsequent to the date of the underlying violation and in a manner satisfactory to the court, in a driving-under-the-influence program licensed pursuant to Section 11836 of the Health and Safety Code, as designated by the court.

**P10** The person shall complete the entire program subsequent to, and shall not be given any credit for any program activities completed prior to, the date of the current violation.

**P11** The program shall provide for persons who cannot afford the program fee pursuant to paragraph (2) of subdivision (b) of Section 11837.4 of the Health and Safety Code in order to enable those persons to participate.

**P12** (2) Enroll and participate, for at least 30 months subsequent to the date of the underlying violation and in a manner satisfactory to the court, in a driving-under-the-influence program licensed pursuant to Section 11836 of
the Health and Safety Code.

**P13** The person shall complete the entire program subsequent to, and shall not be given any credit for any program activities completed prior to, the date of the current violation.

**P14** (c) The court shall advise the person at the time of sentencing that the driving privilege shall not be restored until proof satisfactory to the Department of Motor Vehicles of successful completion of a driving-under-the-influence program of the length required under this code licensed pursuant to Section 11836 of the Health and Safety Code has been received in the department’s headquarters.

**P15** (d) Whenever, when considering the circumstances taken as a whole, the court determines that the person punished under this section would present a traffic safety or public safety risk if authorized to operate a motor vehicle during the period of suspension imposed under paragraph (3) of
subdivision (a) of Section 13352, the court may disallow the issuance of a restricted driver’s license required under Section 13352.5.

**P16** (e) This section shall become operative on September 20, 2005.
-/

/-!
## Choices made where the text is open

- P09 and P12 (18-month and 30-month programs) are both given as "either" choices; the text here does not say when each applies. I took the court's choice from the header.
- P16 operative date: applied to the violation date (as the header says), not to the sentencing date. Confirm.
- 10 days taken as exactly 240 hours (10 x 24).
- The maximum jail term (one year) is in the text but the header has no function for it; not modelled. Missing function.
- P10 and P13 (no credit for program work before the violation date), P04-P05 (how 96 hours is served), P06-P07, P11, P14 are not modelled because the header has no field or function for them.
- P15 (court may disallow a restricted license) is a court judgment and is not modelled.
- Whether the September 20, 2005 operative date (P16) is tested against the violation date or the date probation is granted.
-/

/-!
## Points a checker marked as unclear or missing

- The code applies P16 (operative 2005-09-20) to the violation date rather than to the date probation is granted.
- The model has no maximum jail term (one year), so it does not check P04/P05 (two 48-hour increments, which may be nonconsecutive). It also does not model P10/P13 (no credit for program activity before the current violation), P11 (fee waiver), or P14 (advisement).
-/

namespace CaliforniaLaw.VEH.S23542

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Which jail-and-fine condition the court imposes (P01-P03). -/
inductive JailOption where
  /-- Option (A): at least 10 days (P02). -/
  | tenDays
  /-- Option (B): at least 96 hours, served as two continuous 48-hour increments (P03-P05). -/
  | ninetySixHours
  deriving DecidableEq, Repr

/-- Which treatment program the court requires (P08-P12). -/
inductive ProgramOption where
  /-- Program of at least 18 months after the violation date (P09). -/
  | months18
  /-- Program of at least 30 months after the violation date (P12). -/
  | months30
  deriving DecidableEq, Repr

/-- Facts about one probation sentence. -/
structure Case where
  /-- Court granted probation to a person punished under Section 23540 (P01). -/
  probationGranted : Bool := false
  /-- Date of the underlying violation (P09, P12, P16: operative September 20, 2005). -/
  violationDate : Date := {}
  /-- Jail-and-fine option the court chose (P01-P03). -/
  jailOption : JailOption := JailOption.tenDays
  /-- Program option the court chose (P08-P12). -/
  programOption : ProgramOption := ProgramOption.months18
  deriving DecidableEq, Repr

/-- Minimum county jail confinement in hours imposed as a condition of probation (P02: 10 days = 240 hours; P03: 96 hours). `none` if the section does not apply (no probation under 23540, or violation before September 20, 2005). -/
/- P01: "If the court grants probation to a person punished under Section 23540 ... the court shall impose as
   conditions of probation that the person be confined in county jail and fined under either of the following:"
   (A) P02: "For at least 10 days" (240 hours); (B) P03: "For at least 96 hours".
   P16: "This section shall become operative on September 20, 2005." (applied to the violation date) -/
def minJailHours (c : Case) : Option Nat :=
  let key := fun (d : Date) => d.year * 10000 + d.month * 100 + d.day
  if c.probationGranted && decide (20050920 ≤ key c.violationDate) then
    some (match c.jailOption with
          | JailOption.tenDays => 240
          | JailOption.ninetySixHours => 96)
  else none

/-- Minimum fine in cents as a condition of probation (P02, P03: $390). `none` if the section does not apply. Excludes penalty assessments. -/
/- P02, P03: "pay a fine of at least three hundred ninety dollars ($390)" -/
def minFineCents (c : Case) : Option Nat :=
  (minJailHours c).map (fun _ => 39000)

/-- Maximum fine in cents as a condition of probation (P02, P03: $1,000). `none` if the section does not apply. -/
/- P02, P03: "but not more than one thousand dollars ($1,000)" -/
def maxFineCents (c : Case) : Option Nat :=
  (minJailHours c).map (fun _ => 100000)

/-- Minimum months of program enrollment, counted from the date of the underlying violation (P09: 18; P12: 30). `none` if the section does not apply. -/
/- P09: "for at least 18 months subsequent to the date of the underlying violation"
   P12: "for at least 30 months subsequent to the date of the underlying violation"
   The text says the court requires "either" one; the option is taken from the case. -/
def minProgramMonths (c : Case) : Option Nat :=
  (minJailHours c).map (fun _ =>
    match c.programOption with
    | ProgramOption.months18 => 18
    | ProgramOption.months30 => 30)

/-- helper for tests -/
def sample : Case :=
  { probationGranted := true, violationDate := { year := 2006, month := 1, day := 1 } }

#guard minJailHours sample = some 240
#guard minJailHours { sample with jailOption := JailOption.ninetySixHours } = some 96
#guard minJailHours {} = none
#guard minJailHours { sample with probationGranted := false } = none
#guard minJailHours { sample with violationDate := { year := 2005, month := 9, day := 20 } } = some 240
#guard minJailHours { sample with violationDate := { year := 2005, month := 9, day := 19 } } = none
#guard minFineCents sample = some 39000
#guard maxFineCents sample = some 100000
#guard minFineCents {} = none
#guard maxFineCents {} = none
#guard minProgramMonths sample = some 18
#guard minProgramMonths { sample with programOption := ProgramOption.months30 } = some 30
#guard minProgramMonths { sample with violationDate := { year := 2005, month := 9, day := 19 } } = none

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ten day option hours (P01 P02): 10 days = 240 hours
#guard (minJailHours {probationGranted := true, violationDate := {year := 2010, month := 1, day := 1}, jailOption := JailOption.tenDays} == some 240)

-- 96 hour option (P01 P03): at least 96 hours
#guard (minJailHours {probationGranted := true, violationDate := {year := 2010, month := 1, day := 1}, jailOption := JailOption.ninetySixHours} == some 96)

-- min fine ten day option (P02): at least $390
#guard (minFineCents {probationGranted := true, violationDate := {year := 2010, month := 1, day := 1}, jailOption := JailOption.tenDays} == some 39000)

-- min fine 96 hour option (P03): at least $390
#guard (minFineCents {probationGranted := true, violationDate := {year := 2010, month := 1, day := 1}, jailOption := JailOption.ninetySixHours} == some 39000)

-- max fine ten day option (P02): not more than $1,000
#guard (maxFineCents {probationGranted := true, violationDate := {year := 2010, month := 1, day := 1}, jailOption := JailOption.tenDays} == some 100000)

-- max fine 96 hour option (P03): not more than $1,000
#guard (maxFineCents {probationGranted := true, violationDate := {year := 2010, month := 1, day := 1}, jailOption := JailOption.ninetySixHours} == some 100000)

-- 18 month program (P09): at least 18 months
#guard (minProgramMonths {probationGranted := true, violationDate := {year := 2010, month := 1, day := 1}, programOption := ProgramOption.months18} == some 18)

-- 30 month program (P12): at least 30 months
#guard (minProgramMonths {probationGranted := true, violationDate := {year := 2010, month := 1, day := 1}, programOption := ProgramOption.months30} == some 30)

-- 96 hours with 30 month program (P03 P12): jail and program choices independent
#guard (minProgramMonths {probationGranted := true, violationDate := {year := 2010, month := 1, day := 1}, jailOption := JailOption.ninetySixHours, programOption := ProgramOption.months30} == some 30)

-- no probation jail (P01): applies only if probation granted
#guard (minJailHours {probationGranted := false, violationDate := {year := 2010, month := 1, day := 1}} == (none : Option Nat))

-- no probation min fine (P01): applies only if probation granted
#guard (minFineCents {probationGranted := false, violationDate := {year := 2010, month := 1, day := 1}} == (none : Option Nat))

-- no probation max fine (P01): applies only if probation granted
#guard (maxFineCents {probationGranted := false, violationDate := {year := 2010, month := 1, day := 1}} == (none : Option Nat))

-- no probation program (P08): applies only if probation granted
#guard (minProgramMonths {probationGranted := false, violationDate := {year := 2010, month := 1, day := 1}, programOption := ProgramOption.months30} == (none : Option Nat))

-- operative date (P16): operative September 20, 2005
#guard (minJailHours {probationGranted := true, violationDate := {year := 2005, month := 9, day := 20}, jailOption := JailOption.tenDays} == some 240)

-- day before operative (P16): before operative date
#guard (minJailHours {probationGranted := true, violationDate := {year := 2005, month := 9, day := 19}, jailOption := JailOption.tenDays} == (none : Option Nat))

-- day before operative program (P16): before operative date
#guard (minProgramMonths {probationGranted := true, violationDate := {year := 2005, month := 9, day := 19}} == (none : Option Nat))

-- day after operative fine (P16): after operative date
#guard (maxFineCents {probationGranted := true, violationDate := {year := 2005, month := 9, day := 21}} == some 100000)

-- earlier year (P16): before operative date
#guard (minFineCents {probationGranted := true, violationDate := {year := 2004, month := 12, day := 31}} == (none : Option Nat))

end CaliforniaLaw.VEH.S23542
