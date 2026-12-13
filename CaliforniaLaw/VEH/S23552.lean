/-!
# Vehicle Code § 23552

Status: **passed**

## The law

Stats. 2010, Ch. 301, Sec. 5 (AB 1601, 2009-10 session). In force from 2011-01-01.

**P01** (a) (1) If the court grants probation to a person punished under Section 23550, in addition to the provisions of Section 23600 and any other terms and conditions imposed by the court, the court shall impose as conditions of probation that the person be confined in a county jail for at least 180 days but not more than one year and pay a fine of at least three hundred ninety dollars
($390) but not more than one thousand dollars ($1,000).

**P02** (2) The person’s privilege to operate a motor vehicle shall be revoked by the department under paragraph (7) of subdivision (a) of Section 13352.

**P03** The court shall require the person to surrender the driver’s license to the court in accordance with Section 13550.

**P04** (b) In addition to subdivision (a), if the court grants probation to any person punished under Section 23550, the court may order as a condition of probation that the person participate, for at least 30 months subsequent to the underlying conviction and in a manner satisfactory to the court, in a driving-under-the-influence program licensed pursuant to Section 11836 of the Health and Safety Code.

**P05** In lieu of the minimum term of imprisonment in subdivision (a), the court shall impose as a condition of probation under this subdivision that the person be confined in the
county jail for at least 30 days but not more than one year.

**P06** The court shall not order the treatment prescribed by this subdivision unless the person makes a specific request and shows good cause for the order, whether or not the person has previously completed a treatment program pursuant to subdivision (b) of Section 23542 or paragraph (4) of subdivision (b) of Section 23562.

**P07** In order to enable all required persons to participate, each person shall pay the program costs commensurate with the person’s ability to pay as determined pursuant to Section 11837.4 of the Health and Safety Code.

**P08** No condition of probation required pursuant to this subdivision is a basis for reducing any other probation requirement in this section or Section 23600 or for avoiding the mandatory license revocation provisions of paragraph (7) of subdivision (a) of Section 13352.

**P09** (c) In addition to Section 23600 and subdivision (a), if the court grants probation to any
person punished under Section 23550 who has not previously completed a treatment program pursuant to subdivision (b) of Section 23542 or paragraph (4) of subdivision (b) of Section 23562, and unless the person is ordered to participate in, and complete, a program under subdivision (b), the court shall impose as a condition of probation that the person, subsequent to the date of the current violation, enroll in and participate, for at least 18 months and in a manner satisfactory to the court, in a driving-under-the-influence program licensed pursuant to Section 11836 of the Health and Safety Code, as designated by the court.

**P10** The person shall complete the entire program subsequent to, and shall not be given any credit for program activities completed prior to, the date of the current violation.

**P11** A person who has previously completed a 12-month or 18-month driving-under-the-influence program licensed pursuant to Section 11836 of the Health and Safety Code shall not be eligible for referral pursuant to this
subdivision unless a 30-month driving-under-the-influence program licensed pursuant to Section 11836 of the Health and Safety Code is not available for referral in the county of the person’s residence or employment.

**P12** A condition of probation required pursuant to this subdivision is not a basis for reducing any other probation requirement in this section or Section 23600 or for avoiding the mandatory license revocation provisions of paragraph (7) of subdivision (a) of Section 13352.

**P13** (d) The court shall advise the person at the time of sentencing that the driving privilege may not be restored until the person provides proof satisfactory to the department of successful completion of a driving-under-the-influence program of the length required under this code that is licensed pursuant to Section 11836 of the Health and Safety Code.
-/

/-!
## Choices made where the text is open

- A person who earlier completed a 12- or 18-month program and for whom a 30-month program is available is "not eligible for referral" under (c). Modelled as no (c) program (0 months). Does the court instead have to refer them to the 30-month program? A person must decide.
- If the court orders the (b) program without a specific request and good cause, modelled as not validly ordered (jail stays 180, program falls to (c)). Alternative: take the order at face value.
- P11 says "12-month or 18-month" completed program under Section 11836 generally, while P09 refers to treatment under 23542(b)/23562(b)(4). Header keeps them as two separate flags; both are used as written.
- The 18-month (c) program is modelled as 0 when previouslyCompletedTreatment is true; the text does not say what the court must do then beyond (a).
- The maximum jail term and fine range (P01), licence revocation (P02, P03), program costs (P07), no-credit rule (P10) and advisement (P13) are not modelled in the header.
- Court orders the (b) program without a specific request or good cause (contrary to P06): whether the 30-day jail minimum and 30-month program still follow.
-/

/-!
## Points a checker marked as unclear or missing

- P09 says '(c) applies unless the person is ordered to participate in ... a program under subdivision (b)'. If the court orders (b) without the request and good cause P06 requires, the code treats that as no (b) order. So (c) still gives 18 months and the jail minimum stays 180. This is a fair reading of an invalid order.
- The code applies the P11 ineligibility (a prior 12- or 18-month program, with a 30-month program available) as removing the (c) requirement entirely, giving 0. That follows the words.
- The model has no output for the fine ($390–$1,000), the one-year jail maximum, license revocation or surrender (P02, P03), program costs (P07) or the advisement (P13). None of these changes the jail or program minimums it does compute.
-/

namespace CaliforniaLaw.VEH.S23552

/-- Facts about a person punished under Section 23550. -/
structure Case where
  /-- The person is punished under Section 23550 (P01). -/
  punishedUnder23550 : Bool := true
  /-- The court grants probation (P01). -/
  probationGranted : Bool := true
  /-- The person made a specific request for the subdivision (b) 30-month program (P06). -/
  requestedSubdivisionB : Bool := false
  /-- The person showed good cause for the subdivision (b) order (P06). -/
  showedGoodCause : Bool := false
  /-- The court orders participation in the 30-month program under subdivision (b) (P04, P05). -/
  courtOrdersSubdivisionB : Bool := false
  /-- The person has previously completed a treatment program under Section 23542(b) or 23562(b)(4) (P09). -/
  previouslyCompletedTreatment : Bool := false
  /-- The person previously completed a 12-month or 18-month licensed DUI program (P11). -/
  previouslyCompleted12or18Month : Bool := false
  /-- A 30-month licensed DUI program is available for referral in the county of the person's residence or employment (P11). -/
  thirtyMonthAvailable : Bool := true
  deriving DecidableEq, Repr

/-- Whether the court may order the subdivision (b) 30-month program (true only if probation is granted, the person is punished under 23550, and the person made a specific request and showed good cause, P06). -/
-- "The court shall not order the treatment prescribed by this subdivision unless the person
-- makes a specific request and shows good cause for the order ..."
def maySubdivisionBOrder (c : Case) : Bool :=
  c.punishedUnder23550 && c.probationGranted && c.requestedSubdivisionB && c.showedGoodCause

-- Helper: a (b) program is validly ordered (ordered, and the court was allowed to).
def effectiveB (c : Case) : Bool :=
  c.courtOrdersSubdivisionB && maySubdivisionBOrder c

/-- Minimum days of county jail confinement the court must impose as a probation condition: 180, or 30 if a subdivision (b) program is ordered (P01, P05); 0 if the person is not punished under 23550 or probation is not granted. Maximum is one year in both cases. -/
-- "(a)(1) ... the court shall impose as conditions of probation that the person be confined in
-- a county jail for at least 180 days but not more than one year ..."
-- "(b) ... In lieu of the minimum term of imprisonment in subdivision (a), the court shall
-- impose as a condition of probation under this subdivision that the person be confined in the
-- county jail for at least 30 days but not more than one year."
-- Reading: a (b) order that the court was not allowed to make (no request or no good cause)
-- does not lower the minimum.
def minJailDays (c : Case) : Nat :=
  if c.punishedUnder23550 && c.probationGranted then
    (if effectiveB c then 30 else 180)
  else 0

/-- Minimum months of licensed DUI program the court must require as a probation condition: 30 under (b) if ordered (P04), else 18 under (c) if applicable (P09, P11), else 0. Months counted from the conviction for (b), from the current violation for (c). Does not cover jail, fine or license revocation. -/
-- "(b) ... participate, for at least 30 months subsequent to the underlying conviction ... in a
-- driving-under-the-influence program licensed pursuant to Section 11836 ..."
-- "(c) ... if the court grants probation to any person punished under Section 23550 who has not
-- previously completed a treatment program pursuant to subdivision (b) of Section 23542 or
-- paragraph (4) of subdivision (b) of Section 23562, and unless the person is ordered to
-- participate in, and complete, a program under subdivision (b), the court shall impose ... at
-- least 18 months ..."
-- "A person who has previously completed a 12-month or 18-month driving-under-the-influence
-- program ... shall not be eligible for referral pursuant to this subdivision unless a
-- 30-month ... program ... is not available for referral in the county ..."
-- Reading: such a person with a 30-month program available gets 0 from (c).
def minProgramMonths (c : Case) : Nat :=
  if c.punishedUnder23550 && c.probationGranted then
    (if effectiveB c then 30
     else if !c.previouslyCompletedTreatment &&
             !(c.previouslyCompleted12or18Month && c.thirtyMonthAvailable) then 18
     else 0)
  else 0

#guard minJailDays { } = 180
#guard minJailDays { courtOrdersSubdivisionB := true, requestedSubdivisionB := true, showedGoodCause := true } = 30
#guard minJailDays { courtOrdersSubdivisionB := true, requestedSubdivisionB := true } = 180
#guard minJailDays { courtOrdersSubdivisionB := true } = 180
#guard minJailDays { probationGranted := false } = 0
#guard minJailDays { punishedUnder23550 := false } = 0
#guard minProgramMonths { } = 18
#guard minProgramMonths { courtOrdersSubdivisionB := true, requestedSubdivisionB := true, showedGoodCause := true } = 30
#guard minProgramMonths { courtOrdersSubdivisionB := true } = 18
#guard minProgramMonths { previouslyCompletedTreatment := true } = 0
#guard minProgramMonths { previouslyCompleted12or18Month := true, thirtyMonthAvailable := true } = 0
#guard minProgramMonths { previouslyCompleted12or18Month := true, thirtyMonthAvailable := false } = 18
#guard minProgramMonths { probationGranted := false } = 0
#guard maySubdivisionBOrder { requestedSubdivisionB := true, showedGoodCause := true } = true
#guard maySubdivisionBOrder { requestedSubdivisionB := true } = false
#guard maySubdivisionBOrder { showedGoodCause := true } = false
#guard maySubdivisionBOrder { requestedSubdivisionB := true, showedGoodCause := true, probationGranted := false } = false
#guard maySubdivisionBOrder { requestedSubdivisionB := true, showedGoodCause := true, punishedUnder23550 := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- default jail 180 (P01): at least 180 days
#guard (minJailDays {} == 180)

-- subdivision b ordered jail 30 (P05): in lieu of minimum, at least 30 days
#guard (minJailDays {requestedSubdivisionB := true, showedGoodCause := true, courtOrdersSubdivisionB := true} == 30)

-- no probation jail (P01): conditions only when probation granted
#guard (minJailDays {probationGranted := false} == 0)

-- not punished under 23550 jail (P01): applies only to persons punished under 23550
#guard (minJailDays {punishedUnder23550 := false} == 0)

-- default program 18 (P09): (c) requires at least 18 months
#guard (minProgramMonths {} == 18)

-- subdivision b ordered program 30 (P04): (b) program at least 30 months
#guard (minProgramMonths {requestedSubdivisionB := true, showedGoodCause := true, courtOrdersSubdivisionB := true} == 30)

-- previous treatment program (P09): (c) only for those who have not previously completed treatment
#guard (minProgramMonths {previouslyCompletedTreatment := true} == 0)

-- prior 12/18 month, 30-month available (P11): not eligible for (c) referral
#guard (minProgramMonths {previouslyCompleted12or18Month := true, thirtyMonthAvailable := true} == 0)

-- prior 12/18 month, 30-month unavailable (P11): eligible since 30-month not available
#guard (minProgramMonths {previouslyCompleted12or18Month := true, thirtyMonthAvailable := false} == 18)

-- no probation program (P09): no probation
#guard (minProgramMonths {probationGranted := false} == 0)

-- prior treatment, b ordered (P04 P06): (b) available whether or not prior treatment
#guard (minProgramMonths {previouslyCompletedTreatment := true, requestedSubdivisionB := true, showedGoodCause := true, courtOrdersSubdivisionB := true} == 30)

-- may order b: request and good cause (P06): both conditions met
#guard (maySubdivisionBOrder {requestedSubdivisionB := true, showedGoodCause := true} == true)

-- may order b: request only (P06): good cause required
#guard (maySubdivisionBOrder {requestedSubdivisionB := true, showedGoodCause := false} == false)

-- may order b: good cause only (P06): specific request required
#guard (maySubdivisionBOrder {requestedSubdivisionB := false, showedGoodCause := true} == false)

-- may order b: no probation (P04 P06): only if probation granted
#guard (maySubdivisionBOrder {probationGranted := false, requestedSubdivisionB := true, showedGoodCause := true} == false)

-- may order b: prior treatment (P06): whether or not previously completed treatment
#guard (maySubdivisionBOrder {previouslyCompletedTreatment := true, requestedSubdivisionB := true, showedGoodCause := true} == true)

-- may order b: not punished under 23550 (P04): only persons punished under 23550
#guard (maySubdivisionBOrder {punishedUnder23550 := false, requestedSubdivisionB := true, showedGoodCause := true} == false)

end CaliforniaLaw.VEH.S23552
