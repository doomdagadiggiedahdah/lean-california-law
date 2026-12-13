/-!
# Vehicle Code § 23568

Status: **passed**

## The law

Stats. 2010, Ch. 301, Sec. 7 (AB 1601, 2009-10 session). In force from 2011-01-01.

**P01** (a) If the court grants probation to a person punished under Section 23566, in addition to the provisions of Section 23600 and any other terms and conditions imposed by the court, the court shall impose as conditions of probation that the person be confined in the county jail for at least one year, that the person pay a fine of at least three hundred ninety dollars ($390) but not more than five thousand
dollars ($5,000), and that the person make restitution or reparation pursuant to Section 1203.1 of the Penal Code.

**P02** The person’s privilege to operate a motor vehicle shall be revoked by the department under paragraph (6) of subdivision (a) of Section 13352.

**P03** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P04** (b) In addition to Section 23600 and subdivision (a), if the court grants probation to a person punished under Section 23566, the court shall impose as a condition of probation that the person enroll in and complete, subsequent to the date of the underlying violation and in a manner satisfactory to the court, an 18-month driving-under-the-influence program licensed pursuant to Section 11836 of the Health and Safety Code or, if available in the county of the person’s residence or employment, a 30-month driving-under-the-influence program licensed pursuant to Section 11836 of the
Health and Safety Code, as designated by the court.

**P05** The person shall complete the entire program subsequent to, and shall not be given any credit for program activities completed prior to, the date of the current violation.

**P06** In lieu of the minimum term of imprisonment in subdivision (a), the court shall impose as a minimum condition of probation under this subdivision that the person be confined in the county jail for at least 30 days but not more than one year.

**P07** Except as provided in this subdivision, if the court grants probation under this section, the court shall order the treatment prescribed by this subdivision, whether or not the person has previously completed a treatment program pursuant to subdivision (b) of Section 23542 or paragraph (4) of subdivision (b) of Section 23562.

**P08** In order to enable all required persons to participate, each person shall pay the program costs commensurate with the person’s ability to pay as determined pursuant to Section 11837.4 of the Health and Safety Code.

**P09** No condition
of probation required pursuant to this subdivision is a basis for reducing any other probation requirement in this section or Section 23600 or for avoiding the mandatory license revocation provisions of paragraph (6) of subdivision (a) of Section 13352.

**P10** (c) The court shall advise the person at the time of sentencing that the driving privilege may not be restored until the person provides proof satisfactory to the department of successful completion of a driving-under-the-influence program of the length required under this code that is licensed pursuant to Section 11836 of the Health and Safety Code.
-/

/-!
## Choices made where the text is open

- P01 sets a one-year jail minimum, but P06 says 30 days "in lieu of" it. Plainest reading used: the minimum is 30 days whenever probation is granted (as the header states). Please confirm.
- P06 "at least 30 days but not more than one year": whether the one-year cap also applies to the P01 condition is not modelled.
- The 30-month program is used only if it is both available and designated by the court; if the court designates it but it is unavailable, 18 months is used.
- Whether the minimum fine of $390 includes penalty assessments is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The code uses a minimum of 30 days in jail, not one year. This is reasonable: P07 requires the (b) treatment whenever probation is granted, and P06 replaces the one-year minimum in (a) with 30 days.
- The one-year maximum jail term, restitution, revocation, license surrender, program-cost and credit rules (P05, P08, P09), and the advisement (P10) are not computed.
-/

namespace CaliforniaLaw.VEH.S23568

/-- Facts about probation granted to a person punished under Section 23566. -/
structure Case where
  /-- P01: the person was punished under Section 23566. -/
  punishedUnder23566 : Bool := true
  /-- P01: the court grants probation. -/
  probationGranted : Bool := true
  /-- P04: a 30-month licensed driving-under-the-influence program is available in the county of the person's residence or employment. -/
  thirtyMonthProgramAvailable : Bool := false
  /-- P04: the court designates the 30-month program rather than the 18-month program. -/
  courtDesignatesThirtyMonth : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the section applies (punished under 23566 and probation granted). -/
def applies (c : Case) : Bool := c.punishedUnder23566 && c.probationGranted

/-- Minimum county jail confinement, in days, the court must impose as a probation condition (P06: 30 days, which is in lieu of the one-year minimum in P01). 0 if probation is not granted or not under 23566. Does NOT cover the maximum (one year). -/
/- P06: "In lieu of the minimum term of imprisonment in subdivision (a), the court shall impose as a minimum
   condition of probation under this subdivision that the person be confined in the county jail for at least 30 days". -/
def minJailDays (c : Case) : Nat :=
  if applies c then 30 else 0

/-- Minimum fine in cents the court must impose as a probation condition (P01). 0 if probation is not granted or not under 23566. Does NOT cover penalty assessments or restitution. -/
/- P01: "a fine of at least three hundred ninety dollars ($390)". -/
def minFineCents (c : Case) : Nat :=
  if applies c then 39000 else 0

/-- Maximum fine in cents the court may impose as a probation condition (P01). 0 if probation is not granted or not under 23566. -/
/- P01: "but not more than five thousand dollars ($5,000)". -/
def maxFineCents (c : Case) : Nat :=
  if applies c then 500000 else 0

/-- Length in months of the driving-under-the-influence program the court must require (P04): 30 if the court designates it and it is available, else 18. 0 if probation is not granted or not under 23566. -/
/- P04: "an 18-month driving-under-the-influence program ... or, if available in the county of the person's
   residence or employment, a 30-month ... program, as designated by the court." -/
def programMonths (c : Case) : Nat :=
  if applies c then
    (if c.thirtyMonthProgramAvailable && c.courtDesignatesThirtyMonth then 30 else 18)
  else 0

#guard minJailDays {} == 30
#guard minJailDays { probationGranted := false } == 0
#guard minJailDays { punishedUnder23566 := false } == 0
#guard minFineCents {} == 39000
#guard minFineCents { probationGranted := false } == 0
#guard maxFineCents {} == 500000
#guard maxFineCents { punishedUnder23566 := false } == 0
#guard programMonths {} == 18
#guard programMonths { thirtyMonthProgramAvailable := true, courtDesignatesThirtyMonth := true } == 30
#guard programMonths { thirtyMonthProgramAvailable := true } == 18
#guard programMonths { courtDesignatesThirtyMonth := true } == 18
#guard programMonths { probationGranted := false, thirtyMonthProgramAvailable := true, courtDesignatesThirtyMonth := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- probation: minimum jail 30 days (P01 P06): (b) 30 days in lieu of one-year minimum
#guard (minJailDays {} == 30)

-- no probation: jail 0 (P01): conditions only when probation granted
#guard (minJailDays {probationGranted := false} == 0)

-- not under 23566: jail 0 (P01): section applies to persons punished under 23566
#guard (minJailDays {punishedUnder23566 := false} == 0)

-- 30-month program still 30 jail days (P04 P06): minimum is 30 days regardless of program length
#guard (minJailDays {thirtyMonthProgramAvailable := true, courtDesignatesThirtyMonth := true} == 30)

-- minimum fine $390 (P01): at least $390 = 39000 cents
#guard (minFineCents {} == 39000)

-- maximum fine $5000 (P01): not more than $5000 = 500000 cents
#guard (maxFineCents {} == 500000)

-- no probation: min fine 0 (P01): no probation conditions
#guard (minFineCents {probationGranted := false} == 0)

-- not under 23566: max fine 0 (P01): section does not apply
#guard (maxFineCents {punishedUnder23566 := false} == 0)

-- no probation: max fine 0 (P01): no probation conditions
#guard (maxFineCents {probationGranted := false} == 0)

-- default program 18 months (P04): 18-month program unless 30-month available and designated
#guard (programMonths {} == 18)

-- 30-month available and designated (P04): court designated the available 30-month program
#guard (programMonths {thirtyMonthProgramAvailable := true, courtDesignatesThirtyMonth := true} == 30)

-- 30-month available, not designated (P04): court designates which program
#guard (programMonths {thirtyMonthProgramAvailable := true, courtDesignatesThirtyMonth := false} == 18)

-- 30-month designated but not available (P04): 30-month only if available in county
#guard (programMonths {thirtyMonthProgramAvailable := false, courtDesignatesThirtyMonth := true} == 18)

-- no probation: program 0 (P04): no probation conditions
#guard (programMonths {probationGranted := false, thirtyMonthProgramAvailable := true, courtDesignatesThirtyMonth := true} == 0)

-- not under 23566: program 0 (P04): section does not apply
#guard (programMonths {punishedUnder23566 := false} == 0)

end CaliforniaLaw.VEH.S23568
