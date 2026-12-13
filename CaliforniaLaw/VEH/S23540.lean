/-!
# Vehicle Code § 23540

Status: **passed**

## The law

Stats. 2004, Ch. 551, Sec. 17.5 (SB 1697, 2003-04 session). In force from 2005-09-20.

**P01** (a) If a person is convicted of a violation of Section 23152 and the offense occurred within 10 years of a separate violation of Section 23103, as specified in Section 23103.5, 23152, or 23153, that resulted in a conviction, that person shall be punished by imprisonment in the county jail for not less than 90 days nor more than one year and by a fine of not less than three hundred ninety dollars ($390) nor more than one thousand dollars ($1,000).

**P02** The person’s privilege to operate a motor vehicle shall be
suspended by the department pursuant to paragraph (3) of subdivision (a) of Section 13352.

**P03** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P04** (b) Whenever, when considering the circumstances taken as a whole, the court determines that the person punished under this section would present a traffic safety or public safety risk if authorized to operate a motor vehicle during the period of suspension imposed under paragraph (3) of subdivision (a) of Section 13352, the court may disallow the issuance of a restricted driver’s license required under Section 13352.5.

**P05** (c) This section shall become operative on September 20, 2005.
-/

/-!
## Choices made where the text is open

- "Within 10 years": I counted exactly 10 years as within, and required the prior violation to be on or before the offense date. Confirm.
- P05 says the section is operative on September 20, 2005; I applied it to the offense date (as the header says), not the conviction date. Confirm.
- "One year" maximum is taken as 365 days (also in a leap year).
- The header has one prior-conviction flag for the 23103, 23103.5, 23152 and 23153 priors; I did not check which Section the prior was under.
- P04 (court may disallow a restricted license) is a court judgment and is not modelled.
- Prior violation exactly 10 years (same month and day) before the current offense: whether "within 10 years" includes the anniversary day.
- Prior violation dated after the current offense: "separate violation" within 10 years does not clearly say it must be earlier.
- Whether the September 20, 2005 operative date (P05) is tested against the offense date or the date of sentencing/conviction.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says the offense occurred 'within 10 years of a separate violation' and does not say the other violation came first. The code requires the other violation to be on or before the current offense, so a later separate violation that already led to a conviction never counts.
- The code applies P05 (operative 2005-09-20) to the offense date. It could instead apply to the conviction or sentencing date.
- The code reads 'one year' as 365 days. Exactly 10 years counts as within. With a yyyymmdd key, a Feb 29 prior's anniversary in a non-leap year is handled by plain number comparison.
- Whether a prior 23103 violation counts 'as specified in Section 23103.5' is folded into one Bool, hasPriorConviction.
-/

namespace CaliforniaLaw.VEH.S23540

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Facts about one person being sentenced. -/
structure Case where
  /-- Convicted of a violation of Vehicle Code Section 23152 (P01). -/
  convictedOf23152 : Bool := false
  /-- Date the 23152 offense occurred (P01, P05: operative September 20, 2005). -/
  offenseDate : Date := {}
  /-- There is a separate violation of Section 23103 (as specified in 23103.5, 23152 or 23153) that resulted in a conviction (P01). -/
  hasPriorConviction : Bool := false
  /-- Date of that prior violation (P01: counted within 10 years of the current offense). -/
  priorViolationDate : Date := {}
  deriving DecidableEq, Repr

/-- Minimum county jail term in days under P01 (90). 0 if this section does not apply (no qualifying conviction, prior outside 10 years, or offense before September 20, 2005). Does NOT cover probation (Section 23542) or license suspension. -/
/- P01: "If a person is convicted of a violation of Section 23152 and the offense occurred within 10 years of a
   separate violation of Section 23103 ... that resulted in a conviction, that person shall be punished by
   imprisonment in the county jail for not less than 90 days nor more than one year"
   P05: "This section shall become operative on September 20, 2005." (applied to the offense date)
   Plainest reading: the prior is on or before the offense date, and the offense is on or before the
   prior's date plus 10 years (exactly 10 years counts as within). Dates are keyed as yyyymmdd. -/
def minJailDays (c : Case) : Nat :=
  let key := fun (d : Date) => d.year * 10000 + d.month * 100 + d.day
  let applies := c.convictedOf23152 && c.hasPriorConviction
    && decide (key c.priorViolationDate ≤ key c.offenseDate)
    && decide (key c.offenseDate ≤ key c.priorViolationDate + 100000)
    && decide (20050920 ≤ key c.offenseDate)
  if applies then 90 else 0

/-- Maximum county jail term in days under P01 (one year = 365). 0 if the section does not apply. -/
/- P01: "nor more than one year" (taken as 365 days). -/
def maxJailDays (c : Case) : Nat :=
  if minJailDays c = 0 then 0 else 365

/-- Minimum fine in cents under P01 ($390). 0 if the section does not apply. Excludes penalty assessments. -/
/- P01: "a fine of not less than three hundred ninety dollars ($390)" -/
def minFineCents (c : Case) : Nat :=
  if minJailDays c = 0 then 0 else 39000

/-- Maximum fine in cents under P01 ($1,000). 0 if the section does not apply. Excludes penalty assessments. -/
/- P01: "nor more than one thousand dollars ($1,000)" -/
def maxFineCents (c : Case) : Nat :=
  if minJailDays c = 0 then 0 else 100000

/-- helper for tests -/
def sample : Case :=
  { convictedOf23152 := true, hasPriorConviction := true,
    offenseDate := { year := 2006, month := 6, day := 15 },
    priorViolationDate := { year := 2000, month := 1, day := 1 } }

#guard minJailDays sample = 90
#guard maxJailDays sample = 365
#guard minFineCents sample = 39000
#guard maxFineCents sample = 100000
#guard minJailDays {} = 0
#guard minJailDays { sample with convictedOf23152 := false } = 0
#guard minJailDays { sample with hasPriorConviction := false } = 0
-- exactly 10 years
#guard minJailDays { sample with priorViolationDate := { year := 1996, month := 6, day := 15 } } = 90
-- one day over 10 years
#guard minJailDays { sample with priorViolationDate := { year := 1996, month := 6, day := 14 } } = 0
-- one day under 10 years
#guard minJailDays { sample with priorViolationDate := { year := 1996, month := 6, day := 16 } } = 90
-- operative date
#guard minJailDays { sample with offenseDate := { year := 2005, month := 9, day := 20 }, priorViolationDate := { year := 2005, month := 1, day := 1 } } = 90
#guard minJailDays { sample with offenseDate := { year := 2005, month := 9, day := 19 }, priorViolationDate := { year := 2005, month := 1, day := 1 } } = 0
#guard maxFineCents {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- base min jail (P01): prior within 10 years: not less than 90 days
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2010, month := 6, day := 15}, hasPriorConviction := true, priorViolationDate := {year := 2008, month := 3, day := 1}} == 90)

-- base max jail (P01): nor more than one year
#guard (maxJailDays {convictedOf23152 := true, offenseDate := {year := 2010, month := 6, day := 15}, hasPriorConviction := true, priorViolationDate := {year := 2008, month := 3, day := 1}} == 365)

-- base min fine (P01): fine not less than $390
#guard (minFineCents {convictedOf23152 := true, offenseDate := {year := 2010, month := 6, day := 15}, hasPriorConviction := true, priorViolationDate := {year := 2008, month := 3, day := 1}} == 39000)

-- base max fine (P01): fine not more than $1,000
#guard (maxFineCents {convictedOf23152 := true, offenseDate := {year := 2010, month := 6, day := 15}, hasPriorConviction := true, priorViolationDate := {year := 2008, month := 3, day := 1}} == 100000)

-- not convicted of 23152 (P01): requires conviction of 23152
#guard (minJailDays {convictedOf23152 := false, offenseDate := {year := 2010, month := 6, day := 15}, hasPriorConviction := true, priorViolationDate := {year := 2008, month := 3, day := 1}} == 0)

-- not convicted max fine (P01): requires conviction of 23152
#guard (maxFineCents {convictedOf23152 := false, offenseDate := {year := 2010, month := 6, day := 15}, hasPriorConviction := true, priorViolationDate := {year := 2008, month := 3, day := 1}} == 0)

-- no prior conviction (P01): separate violation must have resulted in conviction
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2010, month := 6, day := 15}, hasPriorConviction := false, priorViolationDate := {year := 2008, month := 3, day := 1}} == 0)

-- no prior max jail (P01): no prior conviction
#guard (maxJailDays {convictedOf23152 := true, offenseDate := {year := 2010, month := 6, day := 15}, hasPriorConviction := false} == 0)

-- prior one day inside 10 years (P01): 9 years 364 days: within 10 years
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2015, month := 6, day := 15}, hasPriorConviction := true, priorViolationDate := {year := 2005, month := 6, day := 16}} == 90)

-- prior one day outside 10 years (P01): 10 years 1 day: not within 10 years
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2015, month := 6, day := 15}, hasPriorConviction := true, priorViolationDate := {year := 2005, month := 6, day := 14}} == 0)

-- prior one day outside 10 years fine (P01): not within 10 years
#guard (minFineCents {convictedOf23152 := true, offenseDate := {year := 2015, month := 6, day := 15}, hasPriorConviction := true, priorViolationDate := {year := 2005, month := 6, day := 14}} == 0)

-- prior 11 years earlier (P01): outside 10 years
#guard (maxJailDays {convictedOf23152 := true, offenseDate := {year := 2016, month := 1, day := 10}, hasPriorConviction := true, priorViolationDate := {year := 2005, month := 1, day := 10}} == 0)

-- offense on operative date (P01 P05): operative September 20, 2005
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2005, month := 9, day := 20}, hasPriorConviction := true, priorViolationDate := {year := 2000, month := 1, day := 1}} == 90)

-- offense on operative date max fine (P01 P05): operative September 20, 2005
#guard (maxFineCents {convictedOf23152 := true, offenseDate := {year := 2005, month := 9, day := 20}, hasPriorConviction := true, priorViolationDate := {year := 2000, month := 1, day := 1}} == 100000)

-- offense day before operative (P05): before operative date the section does not apply
#guard (minJailDays {convictedOf23152 := true, offenseDate := {year := 2005, month := 9, day := 19}, hasPriorConviction := true, priorViolationDate := {year := 2000, month := 1, day := 1}} == 0)

-- offense day after operative (P01 P05): after operative date
#guard (maxJailDays {convictedOf23152 := true, offenseDate := {year := 2005, month := 9, day := 21}, hasPriorConviction := true, priorViolationDate := {year := 2000, month := 1, day := 1}} == 365)

end CaliforniaLaw.VEH.S23540
