/-!
# Code of Civil Procedure § 340.5

Status: **passed**

## The law

Stats. 1975, 2 Ex. Sess., Ch. 2. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** In an action for injury or death against a health care provider based upon such person’s alleged professional negligence, the time for the commencement of action shall be three years after the date of injury or one year after the plaintiff discovers, or through the use of reasonable diligence should have discovered, the injury, whichever occurs first.

**P02** In no event shall the time for commencement of legal action exceed three years unless tolled for any of the following: (1) upon proof of fraud, (2) intentional concealment, or (3) the presence of a foreign body, which has no therapeutic or diagnostic purpose or effect, in the person of the injured person.

**P03** Actions by a minor
shall be commenced within three years from the date of the alleged wrongful act except that actions by a minor under the full age of six years shall be commenced within three years or prior to his eighth birthday whichever provides a longer period.

**P04** Such time limitation shall be tolled for minors for any period during which parent or guardian and defendant’s insurer or health care provider have committed fraud or collusion in the failure to bring an action on behalf of the injured minor for professional negligence.

**P05** For the purposes of this section:

**P06** (1) “Health care provider” means any person licensed or certified pursuant to Division 2 (commencing with Section 500) of the Business and Professions Code, or licensed pursuant to the Osteopathic Initiative Act, or the Chiropractic Initiative Act, or licensed pursuant to Chapter 2.5 (commencing with Section 1440) of Division 2 of the Health and Safety Code;
and any clinic, health dispensary, or health facility, licensed pursuant to Division 2 (commencing with Section 1200) of the Health and Safety Code. “Health care provider” includes the legal representatives of a health care provider;

**P07** (2) “Professional negligence” means a negligent act or omission to act by a health care provider in the rendering of professional services, which act or omission is the proximate cause of a personal injury or wrongful death, provided that such services are within the scope of services for which the provider is licensed and which are not within any restriction imposed by the licensing agency or licensed hospital.
-/

/-!
## Choices made where the text is open

- P01 and P02 together: when the three-year cap is tolled, does the one-year-from-discovery period also run (so the earlier still governs), or does tolling lift the one-year period too? Modelled as: deadline is the earlier of (injury + 3 years + tolled days) and (discovery + 1 year); tolling does not extend the one-year period.
- P02 says "in no event ... exceed three years unless tolled". Do the fraud, concealment and foreign-body grounds also toll the minor periods in P03? Modelled as yes, together with the P04 ground.
- P03: do minors also get the one-year discovery rule of P01? Modelled as no; only the P03 periods apply to a minor.
- P03: "prior to his eighth birthday" is modelled as strictly before the 8th birthday, and "under the full age of six" as the act being strictly before the 6th birthday.
- tolledDays is counted only when a tolling ground flag is true (fraud, concealment, foreign body, or for a minor fraud or collusion).
- Last-day counting: "three years after the date of injury" ends on the anniversary date; a 29 February date is treated as 1 March in a non-leap year.
- The header does not say whether the P02 grounds can be proven separately from the tolled-days figure; the court's figure is trusted.
- Filing exactly on the third anniversary of injury (or exactly one year after discovery, or exactly on the eighth birthday): "three years after" / "within three years" / "prior to his eighth birthday" do not settle whether the anniversary day itself is timely.
- Whether the one-year-from-discovery rule of P01 also limits actions by minors, or P03 alone governs them.
- Whether P02 tolling (fraud, concealment, foreign body) extends the one-year-from-discovery period or only the three-year cap.
- Whether P02 tolling grounds apply to minors' actions, and whether P04 collusion tolling applies to an adult.
- Day-count arithmetic around February 29 when adding years or tolled days.
-/

/-!
## Points a checker marked as unclear or missing

- for minors the code applies only P03 (3 years from the act, or before the 8th birthday if the act was under age 6, whichever is longer) and not P01's one-year discovery rule. Reading P03 as a separate, displacing rule for minors is fair.
- P02 tolling (tolledDays) extends only the three-year leg, not the one-year discovery leg. P02 speaks of tolling the three-year outer limit, so this is a fair reading.
- 'Actions by a minor' is keyed to plaintiffWasMinor at the time of the wrongful act, and 'under the full age of six' is measured at the date of the act. Both are reasonable readings.
- for minors, P03 runs from 'the date of the alleged wrongful act', but the code reuses injuryDate for this. If the act and the injury fall on different dates, the facts cannot express both.
- the length of the tolling is an input (tolledDays). The section does not say how long tolling lasts, so this cannot be checked.
-/

namespace CaliforniaLaw.CCP.S340_5

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about a medical negligence claim (CCP 340.5). -/
structure Case where
  /-- P06: the defendant is a health care provider (licensed/certified person, clinic, facility, or legal representative, as defined). -/
  defendantIsHealthCareProvider : Bool := false
  /-- P07: the injury or death was caused by professional negligence as defined (negligent act in rendering professional services within licensed scope). -/
  isProfessionalNegligence : Bool := false
  /-- P01: date of injury (date of the wrongful act for minors, P03). -/
  injuryDate : Date := {}
  /-- P01: date the plaintiff discovered, or through reasonable diligence should have discovered, the injury. -/
  discoveryDate : Date := {}
  /-- P01: date the action was or will be commenced. -/
  filingDate : Date := {}
  /-- P03: the plaintiff was a minor when the wrongful act occurred. -/
  plaintiffWasMinor : Bool := false
  /-- P03: the plaintiff's date of birth (used for minors). -/
  plaintiffBirthDate : Date := {}
  /-- P02: tolling by proven fraud. -/
  fraudProven : Bool := false
  /-- P02: tolling by intentional concealment. -/
  intentionalConcealment : Bool := false
  /-- P02: a foreign body with no therapeutic or diagnostic purpose is in the injured person. -/
  foreignBodyPresent : Bool := false
  /-- P04: for a minor, parent or guardian and the defendant's insurer or provider committed fraud or collusion in failing to bring the action. -/
  minorFraudOrCollusion : Bool := false
  /-- P02, P04: number of days the period was extended by a tolling ground that applies, as determined by the court; 0 if none applies. -/
  tolledDays : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the action is filed on time under this section (true = timely). For an adult: filed within the earlier of three years after injury or one year after discovery (or constructive discovery); the three-year cap may be extended only by an applicable tolling ground (tolledDays). For a minor: within three years of the act, or if under six at the time, within three years or before the eighth birthday, whichever is longer, plus tolling. Not applicable (not a provider or not professional negligence) means this section sets no limit; return true. Does NOT cover other limitation periods. -/
/- Helpers: a day number for a date (Feb 29 of a non-leap year counts as Mar 1), adding years, tolling. -/
def isLeapYear (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

def cumDays (m : Nat) : Nat :=
  match m with
  | 1 => 0
  | 2 => 31
  | 3 => 59
  | 4 => 90
  | 5 => 120
  | 6 => 151
  | 7 => 181
  | 8 => 212
  | 9 => 243
  | 10 => 273
  | 11 => 304
  | _ => 334

def ordinal (d : Date) : Nat :=
  365 * d.year + ((d.year - 1) / 4 - (d.year - 1) / 100 + (d.year - 1) / 400) + cumDays d.month
    + (if isLeapYear d.year = true ∧ d.month > 2 then 1 else 0) + d.day

def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/- P02 grounds (fraud, concealment, foreign body) and P04 (minor, fraud or collusion). tolledDays counts
only when a ground actually applies. -/
def tollingActive (c : Case) : Bool :=
  c.fraudProven || c.intentionalConcealment || c.foreignBodyPresent
    || (c.plaintiffWasMinor && c.minorFraudOrCollusion)

/- P01: "the time for the commencement of action shall be three years after the date of injury or one
year after the plaintiff discovers, or through the use of reasonable diligence should have discovered,
the injury, whichever occurs first." P02: "In no event shall the time for commencement of legal action
exceed three years unless tolled for any of the following: (1) upon proof of fraud, (2) intentional
concealment, or (3) the presence of a foreign body". Adult deadline = the earlier of (injury + 3 years +
tolled days) and (discovery + 1 year).
P03: "Actions by a minor shall be commenced within three years from the date of the alleged wrongful act
except that actions by a minor under the full age of six years shall be commenced within three years or
prior to his eighth birthday whichever provides a longer period." Minor: filing no later than injury + 3
years, or (if the act was before the sixth birthday) before the eighth birthday; tolling extends both.
P04: "Such time limitation shall be tolled for minors for any period during which parent or guardian and
defendant's insurer or health care provider have committed fraud or collusion".
P06/P07: the section applies only to a health care provider and professional negligence. -/
def filedWithinLimit (c : Case) : Bool :=
  if c.defendantIsHealthCareProvider && c.isProfessionalNegligence then
    let f := ordinal c.filingDate
    let t := if tollingActive c then c.tolledDays else 0
    let threeYears := ordinal (addYears c.injuryDate 3) + t
    if c.plaintiffWasMinor then
      let underSix := decide (ordinal c.injuryDate < ordinal (addYears c.plaintiffBirthDate 6))
      let eighth := ordinal (addYears c.plaintiffBirthDate 8) + t
      decide (f ≤ threeYears) || (underSix && decide (f < eighth))
    else
      decide (f ≤ Nat.min threeYears (ordinal (addYears c.discoveryDate 1)))
  else true

def ymd (y m d : Nat) : Date := { year := y, month := m, day := d }

def adultBase : Case :=
  { defendantIsHealthCareProvider := true, isProfessionalNegligence := true,
    injuryDate := ymd 2020 1 1, discoveryDate := ymd 2020 6 1, filingDate := ymd 2021 6 1 }

def minorBase : Case :=
  { defendantIsHealthCareProvider := true, isProfessionalNegligence := true, plaintiffWasMinor := true,
    plaintiffBirthDate := ymd 2020 1 1, injuryDate := ymd 2021 1 1, filingDate := ymd 2027 12 31 }

#guard filedWithinLimit { filingDate := ymd 2090 1 1 } == true
#guard filedWithinLimit { adultBase with defendantIsHealthCareProvider := false, filingDate := ymd 2090 1 1 } == true
#guard filedWithinLimit { adultBase with isProfessionalNegligence := false, filingDate := ymd 2090 1 1 } == true
#guard filedWithinLimit adultBase == true
#guard filedWithinLimit { adultBase with filingDate := ymd 2021 6 2 } == false
#guard filedWithinLimit { adultBase with discoveryDate := ymd 2022 12 1, filingDate := ymd 2023 1 1 } == true
#guard filedWithinLimit { adultBase with discoveryDate := ymd 2022 12 1, filingDate := ymd 2023 1 2 } == false
#guard filedWithinLimit { adultBase with discoveryDate := ymd 2022 12 1, fraudProven := true, tolledDays := 30, filingDate := ymd 2023 1 31 } == true
#guard filedWithinLimit { adultBase with discoveryDate := ymd 2022 12 1, fraudProven := true, tolledDays := 30, filingDate := ymd 2023 2 1 } == false
#guard filedWithinLimit { adultBase with discoveryDate := ymd 2022 12 1, tolledDays := 30, filingDate := ymd 2023 1 31 } == false
#guard filedWithinLimit minorBase == true
#guard filedWithinLimit { minorBase with filingDate := ymd 2028 1 1 } == false
#guard filedWithinLimit { minorBase with plaintiffBirthDate := ymd 2010 1 1, injuryDate := ymd 2020 1 1, filingDate := ymd 2023 1 1 } == true
#guard filedWithinLimit { minorBase with plaintiffBirthDate := ymd 2010 1 1, injuryDate := ymd 2020 1 1, filingDate := ymd 2023 1 2 } == false
#guard filedWithinLimit { minorBase with injuryDate := ymd 2025 12 31, filingDate := ymd 2028 12 31 } == true
#guard filedWithinLimit { minorBase with injuryDate := ymd 2025 12 31, filingDate := ymd 2029 1 1 } == false
#guard filedWithinLimit { minorBase with injuryDate := ymd 2026 1 1, filingDate := ymd 2029 1 1 } == true
#guard filedWithinLimit { minorBase with injuryDate := ymd 2026 1 1, filingDate := ymd 2029 1 2 } == false
#guard filedWithinLimit { minorBase with plaintiffBirthDate := ymd 2010 1 1, injuryDate := ymd 2020 1 1, minorFraudOrCollusion := true, tolledDays := 100, filingDate := ymd 2023 4 11 } == true
#guard filedWithinLimit { minorBase with plaintiffBirthDate := ymd 2010 1 1, injuryDate := ymd 2020 1 1, minorFraudOrCollusion := true, tolledDays := 100, filingDate := ymd 2023 4 12 } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- adult, filed 9 months after injury/discovery (P01): within one year of discovery and three years of injury
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2000, month := 3, day := 1}, filingDate := {year := 2000, month := 12, day := 1}} == true)

-- adult, filed 15 months after discovery (P01): one year after discovery (2001-03-01) occurs first and has passed
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2000, month := 3, day := 1}, filingDate := {year := 2001, month := 6, day := 1}} == false)

-- adult, late discovery, inside both periods (P01): before 2003-03-01 (3 yrs) and before 2003-06-01 (1 yr from discovery)
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2002, month := 6, day := 1}, filingDate := {year := 2003, month := 1, day := 15}} == true)

-- adult, late discovery, one day before 3 years (P01): still before the three-year date 2003-03-01
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2002, month := 6, day := 1}, filingDate := {year := 2003, month := 2, day := 28}} == true)

-- adult, late discovery, one day after 3 years (P01 P02): three years after injury occurs first; no tolling
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2002, month := 6, day := 1}, filingDate := {year := 2003, month := 3, day := 2}} == false)

-- adult, 3 yrs passed, within 1 yr of discovery, no tolling (P01 P02): in no event exceed three years unless tolled
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2002, month := 6, day := 1}, filingDate := {year := 2003, month := 5, day := 1}} == false)

-- adult, fraud tolling 200 days (P01 P02): 3-year cap extended ~200 days past 2003-03-01; still within 1 yr of discovery
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2002, month := 6, day := 1}, filingDate := {year := 2003, month := 5, day := 1}, fraudProven := true, tolledDays := 200} == true)

-- adult, concealment tolling 200 days (P02): intentional concealment tolls the three-year cap
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2002, month := 6, day := 1}, filingDate := {year := 2003, month := 5, day := 1}, intentionalConcealment := true, tolledDays := 200} == true)

-- adult, foreign body tolling 200 days (P02): foreign body tolls the three-year cap
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2002, month := 6, day := 1}, filingDate := {year := 2003, month := 5, day := 1}, foreignBodyPresent := true, tolledDays := 200} == true)

-- adult, tolled but filed long after both (P01 P02): beyond 3 yrs + 200 days (~2003-09-17) and beyond 1 yr of discovery
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2002, month := 6, day := 1}, filingDate := {year := 2004, month := 6, day := 1}, fraudProven := true, tolledDays := 200} == false)

-- not a health care provider (P01 P06): section applies only to actions against health care providers
#guard (filedWithinLimit {defendantIsHealthCareProvider := false, isProfessionalNegligence := true, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2000, month := 3, day := 1}, filingDate := {year := 2010, month := 1, day := 1}} == true)

-- not professional negligence (P01 P07): section applies only to professional negligence
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := false, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2000, month := 3, day := 1}, filingDate := {year := 2010, month := 1, day := 1}} == true)

-- minor aged 9, within 3 years of act (P03): before 2003-03-01, three years from the act
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, plaintiffWasMinor := true, plaintiffBirthDate := {year := 1990, month := 5, day := 1}, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2002, month := 12, day := 1}, filingDate := {year := 2003, month := 2, day := 1}} == true)

-- minor aged 9, after 3 years of act (P03): over six at act, so three years from act (2003-03-01) controls
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, plaintiffWasMinor := true, plaintiffBirthDate := {year := 1990, month := 5, day := 1}, injuryDate := {year := 2000, month := 3, day := 1}, discoveryDate := {year := 2002, month := 12, day := 1}, filingDate := {year := 2003, month := 4, day := 1}} == false)

-- minor aged 1, before 8th birthday (P03): under six; 8th birthday 2003-05-01 is longer than 3 yrs (2000-03-01)
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, plaintiffWasMinor := true, plaintiffBirthDate := {year := 1995, month := 5, day := 1}, injuryDate := {year := 1997, month := 3, day := 1}, discoveryDate := {year := 2003, month := 1, day := 1}, filingDate := {year := 2003, month := 4, day := 1}} == true)

-- minor aged 1, after 8th birthday (P03): after both 8th birthday and 3 years; no tolling
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, plaintiffWasMinor := true, plaintiffBirthDate := {year := 1995, month := 5, day := 1}, injuryDate := {year := 1997, month := 3, day := 1}, discoveryDate := {year := 2003, month := 1, day := 1}, filingDate := {year := 2003, month := 6, day := 1}} == false)

-- minor aged 5, after 8th birthday but within 3 years (P03): 3 yrs (1998-06-01) is longer than 8th birthday (1998-05-01)
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, plaintiffWasMinor := true, plaintiffBirthDate := {year := 1990, month := 5, day := 1}, injuryDate := {year := 1995, month := 6, day := 1}, discoveryDate := {year := 1998, month := 1, day := 1}, filingDate := {year := 1998, month := 5, day := 15}} == true)

-- minor aged 5, after 3 years (P03): after both 1998-06-01 and 8th birthday 1998-05-01
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, plaintiffWasMinor := true, plaintiffBirthDate := {year := 1990, month := 5, day := 1}, injuryDate := {year := 1995, month := 6, day := 1}, discoveryDate := {year := 1998, month := 1, day := 1}, filingDate := {year := 1998, month := 7, day := 1}} == false)

-- minor aged 1, after 8th birthday, collusion tolling 400 days (P03 P04): limit tolled during parent/insurer collusion; 2003-05-01 + 400 days is mid-2004
#guard (filedWithinLimit {defendantIsHealthCareProvider := true, isProfessionalNegligence := true, plaintiffWasMinor := true, plaintiffBirthDate := {year := 1995, month := 5, day := 1}, injuryDate := {year := 1997, month := 3, day := 1}, discoveryDate := {year := 2003, month := 1, day := 1}, filingDate := {year := 2003, month := 6, day := 1}, minorFraudOrCollusion := true, tolledDays := 400} == true)

end CaliforniaLaw.CCP.S340_5
