/-!
# Vehicle Code § 23536

Status: **passed**

## The law

Stats. 2006, Ch. 692, Sec. 5 (SB 1756, 2005-06 session). In force from 2007-01-01.

**P01** (a) If a person is convicted of a first violation of Section 23152, that person shall be punished by imprisonment in the county jail for not less than 96 hours, at least 48 hours of which shall be continuous, nor more than six months, and by a fine of not less than three hundred ninety dollars ($390), nor more than one thousand dollars ($1,000).

**P02** (b) The court shall order that a person punished under subdivision (a), who is to be punished by imprisonment in the county jail, be
imprisoned on days other than days of regular employment of the person, as determined by the court.

**P03** If the court determines that 48 hours of continuous imprisonment would interfere with the person’s work schedule, the court shall allow the person to serve the imprisonment whenever the person is normally scheduled for time off from work.

**P04** The court may make this determination based upon a representation from the defendant’s attorney or upon an affidavit or testimony from the defendant.

**P05** (c) The person’s privilege to operate a motor vehicle shall be suspended by the department under paragraph (1) of subdivision (a) of Section 13352 or Section 13352.1.

**P06** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P07** (d) Whenever, when considering the circumstances taken as a whole, the court determines that the person punished under
this section would present a traffic safety or public safety risk if authorized to operate a motor vehicle during the period of suspension imposed under paragraph (1) of subdivision (a) of Section 13352 or Section 13352.1, the court may disallow the issuance of a restricted driver’s license required under Section 13352.4.
-/

/-!
## Choices made where the text is open

- The six-month maximum jail term in P01 has no header function, so it is not modelled.
- P07 (court may disallow a restricted license on a safety risk) has no header function; the safetyRisk field is unused. A header function for it may be missing.
- P02 (jail on days other than regular employment) has no header function and is not modelled.
- "Not less than 96 hours, at least 48 of which continuous" and the work-interference exception: the continuous requirement is taken as dropped entirely (0) when the court finds interference, as the header says; the 96-hour total stays.
-/

/-!
## Points a checker marked as unclear or missing

- when the court finds work interference, the code drops the continuity requirement to 0 hours. P03 lets the person serve 'whenever the person is normally scheduled for time off', which reasonably displaces the 48-hour continuity rule.
- several parts aren't modeled at all: the 6-month jail maximum (P01), the order to serve on non-work days (P02), the license suspension and surrender (P05-P06), and the court's discretion to disallow a restricted license on a safety finding (P07). The safetyRisk field is never used. No function answers these questions.
-/

namespace CaliforniaLaw.VEH.S23536

/-- Facts about a person convicted under VEH 23536. -/
structure Case where
  /-- P01: the conviction is for a first violation of Section 23152. -/
  firstViolationOf23152 : Bool := false
  /-- P03: the court determines that 48 hours of continuous imprisonment would interfere with the person's work schedule. -/
  continuousInterferesWithWork : Bool := false
  /-- P07: the court determines, on the circumstances as a whole, that the person would present a traffic or public safety risk if authorized to drive during suspension. -/
  safetyRisk : Bool := false
  deriving DecidableEq, Repr

/-- Minimum county jail time in hours (96), or 0 if this is not a first violation conviction under this section. -/
-- "imprisonment in the county jail for not less than 96 hours"
def minJailHours (c : Case) : Nat :=
  if c.firstViolationOf23152 then 96 else 0

/-- Hours of the minimum jail term that must be served continuously: 48, or 0 if the court allows non-continuous service due to work interference, or if the section does not apply. -/
-- "at least 48 hours of which shall be continuous" and "If the court determines that 48 hours of
-- continuous imprisonment would interfere with the person's work schedule, the court shall allow the
-- person to serve the imprisonment whenever the person is normally scheduled for time off from work."
def continuousHoursRequired (c : Case) : Nat :=
  if c.firstViolationOf23152 && !c.continuousInterferesWithWork then 48 else 0

/-- Fine range in cents: the minimum fine (39000), or 0 if the section does not apply. -/
-- "a fine of not less than three hundred ninety dollars ($390)"
def minFineCents (c : Case) : Nat :=
  if c.firstViolationOf23152 then 39000 else 0

/-- Maximum fine in cents (100000), or 0 if the section does not apply. Does not cover penalty assessments or fees. -/
-- "nor more than one thousand dollars ($1,000)"
def maxFineCents (c : Case) : Nat :=
  if c.firstViolationOf23152 then 100000 else 0

#guard minJailHours { firstViolationOf23152 := true } = 96
#guard minJailHours {} = 0
#guard continuousHoursRequired { firstViolationOf23152 := true } = 48
#guard continuousHoursRequired { firstViolationOf23152 := true, continuousInterferesWithWork := true } = 0
#guard continuousHoursRequired { continuousInterferesWithWork := false } = 0
#guard minFineCents { firstViolationOf23152 := true } = 39000
#guard minFineCents {} = 0
#guard maxFineCents { firstViolationOf23152 := true } = 100000
#guard maxFineCents {} = 0
#guard minFineCents { firstViolationOf23152 := true, safetyRisk := true } = 39000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- first violation min jail (P01): not less than 96 hours
#guard (minJailHours {firstViolationOf23152 := true} == 96)

-- not first violation min jail (P01): section applies to first violations
#guard (minJailHours {firstViolationOf23152 := false} == 0)

-- continuous hours (P01): at least 48 hours continuous
#guard (continuousHoursRequired {firstViolationOf23152 := true} == 48)

-- work interference continuous (P03): court shall allow serving whenever normally off work
#guard (continuousHoursRequired {firstViolationOf23152 := true, continuousInterferesWithWork := true} == 0)

-- work interference total unchanged (P01 P03): P03 changes only scheduling, not total
#guard (minJailHours {firstViolationOf23152 := true, continuousInterferesWithWork := true} == 96)

-- not first continuous (P01): section does not apply
#guard (continuousHoursRequired {firstViolationOf23152 := false} == 0)

-- min fine (P01): not less than $390
#guard (minFineCents {firstViolationOf23152 := true} == 39000)

-- max fine (P01): not more than $1,000
#guard (maxFineCents {firstViolationOf23152 := true} == 100000)

-- not first min fine (P01): section does not apply
#guard (minFineCents {firstViolationOf23152 := false} == 0)

-- not first max fine (P01): section does not apply
#guard (maxFineCents {firstViolationOf23152 := false} == 0)

-- safety risk jail (P01 P07): P07 affects restricted license only
#guard (minJailHours {firstViolationOf23152 := true, safetyRisk := true} == 96)

-- safety risk and interference (P03 P07): work interference rule still applies
#guard (continuousHoursRequired {firstViolationOf23152 := true, continuousInterferesWithWork := true, safetyRisk := true} == 0)

-- safety risk continuous (P01 P07): safety risk does not affect continuity
#guard (continuousHoursRequired {firstViolationOf23152 := true, safetyRisk := true} == 48)

-- safety risk max fine (P01 P07): fine unchanged
#guard (maxFineCents {firstViolationOf23152 := true, safetyRisk := true} == 100000)

-- not first with interference (P01 P03): section does not apply
#guard (continuousHoursRequired {firstViolationOf23152 := false, continuousInterferesWithWork := true} == 0)

-- interference fine unchanged (P01 P03): fine unaffected by scheduling
#guard (minFineCents {firstViolationOf23152 := true, continuousInterferesWithWork := true} == 39000)

end CaliforniaLaw.VEH.S23536
