/-!
# Vehicle Code § 23548

Status: **passed**

## The law

Stats. 2004, Ch. 551, Sec. 19 (SB 1697, 2003-04 session). In force from 2005-09-20.

**P01** (a) (1) If the court grants probation to any person punished under Section 23546, in addition to the provisions of Section 23600 and any other terms and conditions imposed by the court, the court shall impose as conditions of probation that the person be confined in the county jail for at least 120 days but not more than one year and pay a fine of at least three hundred ninety dollars ($390) but
not more than one thousand dollars ($1,000).

**P02** (2) The person’s privilege to operate a motor vehicle shall be revoked by the department under paragraph (5) of subdivision (a) of Section 13352.

**P03** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P04** (b) In addition to subdivision (a), if the court grants probation to any person punished under Section 23546, the court may order as a condition of probation that the person participate, for at least 30 months subsequent to the underlying conviction and in a manner satisfactory to the court, in a driving-under-the-influence program licensed pursuant to Section 11836 of the Health and Safety Code.

**P05** In lieu of the minimum term of imprisonment specified in subdivision (a), the court shall impose as a condition of probation under this subdivision that the person be confined in the
county jail for at least 30 days but not more than one year.

**P06** The court shall not order the treatment prescribed by this subdivision unless the person makes a specific request and shows good cause for the order, whether or not the person has previously completed a treatment program pursuant to paragraph (4) of subdivision (b) of Section 23542 or paragraph (4) of subdivision (b) of Section 23562.

**P07** In order to enable all required persons to participate, each person shall pay the program costs commensurate with the person’s ability to pay as determined pursuant to Section 11837.4 of the Health and Safety Code.

**P08** No condition of probation required pursuant to this subdivision is a basis for reducing any other probation requirement in this section or Section 23600 or for avoiding the mandatory license revocation provisions of paragraph (5) of subdivision (a) of Section 13352.

**P09** (c) In addition to the provisions of Section 23600 and subdivision (a), if the
court grants probation to any person punished under Section 23546 who has not previously completed a treatment program pursuant to paragraph (4) of subdivision (b) of Section 23542 or paragraph (4) of subdivision (b) of Section 23562, and unless the person is ordered to participate in and complete a driving-under-the-influence program under subdivision (b), the court shall impose as a condition of probation that the person, subsequent to the date of the current violation, enroll and participate, for at least 18 months and in a manner satisfactory to the court, in a driving-under-the-influence program licensed pursuant to Section 11836 of the Health and Safety Code, as designated by the court.

**P10** The person shall complete the entire program subsequent to, and shall not be given any credit for program activities completed prior to, the date of the current violation.

**P11** Any person who has previously completed a 12-month or 18-month program licensed pursuant to Section 11836 of the Health and Safety Code shall not be
eligible for referral pursuant to this subdivision unless a 30-month licensed driving-under-the-influence program is not available for referral in the county of the person’s residence or employment.

**P12** The program shall provide for persons who cannot afford the program fee pursuant to paragraph (2) of subdivision (b) of Section 11837.4 of the Health and Safety Code in order to enable those persons to participate.

**P13** No condition of probation required pursuant to this subdivision is a basis for reducing any other probation requirement in this section or Section 23600 or for avoiding the mandatory license revocation provisions of paragraph (5) of subdivision (a) of Section 13352.

**P14** (d) The court shall advise the person at the time of sentencing that the driving privilege may not be restored until the person provides proof satisfactory to the department of successful completion of a driving-under-the-influence program of the length required under this
code that is licensed pursuant to Section 11836 of the Health and Safety Code.

**P15** (e) This section shall become operative on September 20, 2005.
-/

/-!
## Choices made where the text is open

- The 30-month program under (b) is treated as in force only when the person requested it with good cause AND the court orders it; if the court orders it without a request and good cause, the order is ignored (120 days and 18 months apply).
- P11: a person who completed a 12-month or 18-month program is "not eligible for referral pursuant to this subdivision" unless no 30-month program is available. This is read as: the 18-month condition (c) is then not imposed (0 months). The text does not say whether the court must refer such a person to a 30-month program instead.
- Under (c), "has not previously completed a treatment program under 23542(b)(4) or 23562(b)(4)" is taken from previouslyCompletedTreatmentProgram; the P11 prior-12/18-month fact is treated as separate from it.
- When the 30-month program is ordered, the minimum program is 30 months and the "in lieu" jail minimum is 30 days; the 120-day minimum does not also apply.
- The maximums (one year jail, $1,000 fine) are not modelled.
- The court ordering the 30-month program without a specific request and good cause: P06 forbids it, so the facts are inconsistent and the result is not set.
-/

/-!
## Points a checker marked as unclear or missing

- P11 - a person made ineligible for referral under (c) by a prior 12/18-month program gets 0 required program months. The section does not say what replaces the referral, so the code's reading is fair.
- P02-P03, P07-P08, P10, P12-P14 - license revocation, surrender, cost payment, no-credit rule and advisement are not modeled.
-/

namespace CaliforniaLaw.VEH.S23548

/-- Facts about a person punished under Vehicle Code 23546 and sentenced on probation (VEH 23548). -/
structure Case where
  /-- P01: the court grants probation to the person punished under Section 23546. If false, this section imposes nothing. -/
  grantedProbation : Bool := true
  /-- P04/P06: the person made a specific request for the 30-month driving-under-the-influence program under subdivision (b) AND showed good cause. -/
  requestedWithGoodCause : Bool := false
  /-- P04: the court actually orders the 30-month program under subdivision (b) (the court may order it only if requestedWithGoodCause). -/
  courtOrdersThirtyMonthProgram : Bool := false
  /-- P09: the person has previously completed a treatment program under 23542(b)(4) or 23562(b)(4). -/
  previouslyCompletedTreatmentProgram : Bool := false
  /-- P11: the person has previously completed a 12-month or 18-month licensed program. -/
  previouslyCompleted12Or18MonthProgram : Bool := false
  /-- P11: a 30-month licensed program is available for referral in the county of the person's residence or employment. -/
  thirtyMonthProgramAvailable : Bool := true
  deriving DecidableEq, Repr

/-- P01/P05: the minimum county jail days the court must impose as a condition of probation: 120 normally, 30 if the 30-month program is ordered under subdivision (b). 0 if probation is not granted. The maximum is one year (not asked). Does NOT cover credit for time served. -/
/- "(a)(1) If the court grants probation to any person punished under Section 23546 ... the court shall impose as conditions of probation that the person be confined in the county jail for at least 120 days but not more than one year ...
   (b) ... In lieu of the minimum term of imprisonment specified in subdivision (a), the court shall impose as a condition of probation under this subdivision that the person be confined in the county jail for at least 30 days but not more than one year.
   The court shall not order the treatment prescribed by this subdivision unless the person makes a specific request and shows good cause for the order" -/
def minJailDays (c : Case) : Nat :=
  if !c.grantedProbation then 0
  else if c.courtOrdersThirtyMonthProgram && c.requestedWithGoodCause then 30
  else 120

/-- P01: the minimum fine in cents the court must impose as a condition of probation ($390 = 39000 cents); 0 if probation is not granted. The maximum is $1,000. Does NOT cover penalty assessments. -/
/- "pay a fine of at least three hundred ninety dollars ($390) but not more than one thousand dollars ($1,000)" -/
def minFineCents (c : Case) : Nat :=
  if c.grantedProbation then 39000 else 0

/-- P04/P09/P11: the minimum months of licensed driving-under-the-influence program the court must impose as a condition of probation: 30 if ordered under (b); otherwise 18 under (c) when the person has not previously completed a treatment program (and, per P11, is not made ineligible by a prior 12/18-month program unless no 30-month program is available); otherwise 0. Does NOT cover license revocation. -/
/- "(b) ... the court may order as a condition of probation that the person participate, for at least 30 months ... in a driving-under-the-influence program ...
   (c) ... if the court grants probation to any person punished under Section 23546 who has not previously completed a treatment program pursuant to paragraph (4) of subdivision (b) of Section 23542 or paragraph (4) of subdivision (b) of Section 23562, and unless the person is ordered to participate in and complete a driving-under-the-influence program under subdivision (b), the court shall impose as a condition of probation that the person ... enroll and participate, for at least 18 months ...
   Any person who has previously completed a 12-month or 18-month program ... shall not be eligible for referral pursuant to this subdivision unless a 30-month licensed driving-under-the-influence program is not available for referral in the county" -/
def minProgramMonths (c : Case) : Nat :=
  if !c.grantedProbation then 0
  else if c.courtOrdersThirtyMonthProgram && c.requestedWithGoodCause then 30
  else if !c.previouslyCompletedTreatmentProgram
      && (!c.previouslyCompleted12Or18MonthProgram || !c.thirtyMonthProgramAvailable) then 18
  else 0

-- Tests
#guard minJailDays {} == 120
#guard minJailDays { grantedProbation := false } == 0
#guard minJailDays { courtOrdersThirtyMonthProgram := true, requestedWithGoodCause := true } == 30
#guard minJailDays { courtOrdersThirtyMonthProgram := true, requestedWithGoodCause := false } == 120
#guard minJailDays { courtOrdersThirtyMonthProgram := false, requestedWithGoodCause := true } == 120
#guard minFineCents {} == 39000
#guard minFineCents { grantedProbation := false } == 0
#guard minProgramMonths {} == 18
#guard minProgramMonths { grantedProbation := false } == 0
#guard minProgramMonths { courtOrdersThirtyMonthProgram := true, requestedWithGoodCause := true } == 30
#guard minProgramMonths { courtOrdersThirtyMonthProgram := true, requestedWithGoodCause := false } == 18
#guard minProgramMonths { previouslyCompletedTreatmentProgram := true } == 0
#guard minProgramMonths { previouslyCompleted12Or18MonthProgram := true } == 0
#guard minProgramMonths { previouslyCompleted12Or18MonthProgram := true, thirtyMonthProgramAvailable := false } == 18
#guard minProgramMonths { previouslyCompletedTreatmentProgram := true, previouslyCompleted12Or18MonthProgram := true, thirtyMonthProgramAvailable := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- probation, no program ordered - jail (P01): at least 120 days
#guard (minJailDays {} == 120)

-- probation - fine (P01): at least $390
#guard (minFineCents {} == 39000)

-- no probation - jail (P01): section imposes nothing without probation
#guard (minJailDays {grantedProbation := false} == 0)

-- no probation - fine (P01): section imposes nothing without probation
#guard (minFineCents {grantedProbation := false} == 0)

-- no probation - program (P04 P09): section imposes nothing without probation
#guard (minProgramMonths {grantedProbation := false} == 0)

-- 30-month program ordered - jail (P04 P05): in lieu of 120, at least 30 days
#guard (minJailDays {requestedWithGoodCause := true, courtOrdersThirtyMonthProgram := true} == 30)

-- 30-month program ordered - fine unchanged (P01 P08): fine not reduced
#guard (minFineCents {requestedWithGoodCause := true, courtOrdersThirtyMonthProgram := true} == 39000)

-- 30-month program ordered - program (P04): at least 30 months
#guard (minProgramMonths {requestedWithGoodCause := true, courtOrdersThirtyMonthProgram := true} == 30)

-- requested but not ordered (P04 P09): court may decline; then (a) and (c) apply
#guard (minJailDays {requestedWithGoodCause := true, courtOrdersThirtyMonthProgram := false} == 120 && minProgramMonths {requestedWithGoodCause := true, courtOrdersThirtyMonthProgram := false} == 18)

-- no prior treatment - 18 months (P09): (c) at least 18 months
#guard (minProgramMonths {} == 18)

-- previously completed treatment program (P09): (c) only for those not previously completed
#guard (minProgramMonths {previouslyCompletedTreatmentProgram := true} == 0)

-- prior 12/18-month program, 30-month available (P11): not eligible for referral under (c)
#guard (minProgramMonths {previouslyCompleted12Or18MonthProgram := true, thirtyMonthProgramAvailable := true} == 0)

-- prior 12/18-month program, no 30-month available (P11): eligible when 30-month program unavailable
#guard (minProgramMonths {previouslyCompleted12Or18MonthProgram := true, thirtyMonthProgramAvailable := false} == 18)

-- ordered 30-month despite prior treatment (P04 P06): (b) whether or not previously completed
#guard (minProgramMonths {requestedWithGoodCause := true, courtOrdersThirtyMonthProgram := true, previouslyCompletedTreatmentProgram := true} == 30 && minJailDays {requestedWithGoodCause := true, courtOrdersThirtyMonthProgram := true, previouslyCompletedTreatmentProgram := true} == 30)

end CaliforniaLaw.VEH.S23548
