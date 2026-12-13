/-!
# Vehicle Code § 22445.3

Status: **passed with doubts**

## The law

Stats. 2025, Ch. 684, Sec. 3 (AB 289, 2025-26 session). In force from 2026-01-01.

**P01** (a) Within 30 days after personal delivery or mailing of the final decision described in subdivision (c) of Section 22445.2, the contestant may seek review by filing an appeal to the superior court, where the case shall be heard de novo, except that the contents of the department’s file in the case on appeal shall be lodged by the department at its expense and be received into evidence.

**P02** A copy of the notice of violation shall be admitted into evidence as prima facie evidence of the facts stated in the notice.

**P03** A copy of the notice of appeal shall be served in person or by certified first-class mail with return receipt upon the department by the appellant.

**P04** For purposes of computing the 30-day period, Section 1013 of the Code
of Civil Procedure shall be applicable.

**P05** A proceeding under this subdivision is a limited civil case.

**P06** (b) The fee for filing the notice of appeal shall be as provided in Section 70615 of the Government Code.

**P07** Upon receipt of the notice of appeal, the department shall lodge its administrative record for the case with the court within 15 calendar days.

**P08** The court shall notify the appellant of the appearance date by mail or personal delivery.

**P09** The court shall retain the fee under Section 70615 of the Government Code regardless of the outcome of the appeal.

**P10** If the appellant prevails, this fee and any payment of the civil penalty shall be promptly refunded by the department in accordance with the judgment of the court.

**P11** (c) The conduct of the hearing on appeal under this section is a
subordinate judicial duty that may be performed by a commissioner or other subordinate judicial officer at the direction of the presiding judge of the court.

**P12** (d) If a notice of appeal of the examiner’s decision is not filed within the period set forth in subdivision (a), the decision shall be deemed final.

**P13** (e) If the civil penalty has not been paid and the final decision is adverse to the appellant, the department may, promptly after the decision becomes final, proceed to collect the civil penalty under Section 22445.1.
-/

/-!
## Doubts

- mayCollectPenalty asks whether the department may collect now, but there is no field for how many days have passed since the final decision was delivered or mailed when no appeal has been filed. daysFromServiceToFiling only measures time up to a filing. Under P12 the decision becomes final only after the 30-day period (plus CCP 1013 days) has run with no appeal. Outcome.noAppeal ('No appeal was filed in time or at all') does not separate 'period still open' from 'period expired'. For example: The final decision was mailed 10 days ago, no appeal has been filed yet and the penalty is unpaid. The decision is not yet final, so the department may not collect. A filler would naturally set appealFiled=false and outcome=noAppeal, and the facts would then say collection is allowed. Nothing in the facts can say the window is still open.
-/

/-!
## Choices made where the text is open

- Is day 30 (plus any CCP 1013 extra days) still "within 30 days"? I assumed yes.
- A decision that becomes final because no timely appeal was filed is treated as "adverse to the appellant" for collection (P12/P13). Confirm.
- Header lacks a fact for whether notice of appeal was served on the department (P03) and whether the fee was paid; these are not modelled.
- Does the 15-day record-lodging period (P07) run from receipt of the notice of appeal? Modelled as a constant 15 only.
- Whether an appeal filed on day 0 (same day as delivery or mailing) counts as "within 30 days" — left out.
- Whether the decision is "adverse to the appellant" when no appeal was ever filed (the header says to treat it as final and adverse; the section says only "final decision is adverse to the appellant") — only cases consistent with the header are used.
-/

/-!
## Points a checker marked as unclear or missing

- P12-P13 - when the decision becomes final because no appeal was filed in time, the code treats it as 'adverse to the appellant'. The decision being contested was against the contestant, so this is a fair reading.
- P13 - after a timely appeal is decided against the appellant, the code allows collection immediately. The facts cannot say whether that superior-court judgment has itself 'become final'.
- P04 - the number of days CCP 1013 adds is an input (extraDaysUnderCCP1013). The section does not give it.
- P10 - the refund of the fee and the penalty when the appellant prevails is not modelled. P03, P07 and P08 are not checked either.
-/

namespace CaliforniaLaw.VEH.S22445_3

/-- What the superior court has done with a timely appeal (P01, P10, P13). -/
inductive CourtDecision where
  /-- No court decision yet, or no appeal went to court. -/
  | undecided
  /-- The superior court decided against the appellant. -/
  | againstAppellant
  /-- The superior court decided for the appellant. -/
  | forAppellant
  deriving DecidableEq, Repr

/-- Facts about an appeal from a final decision under Section 22445.2(c) (P01-P13). -/
structure Case where
  /-- Days elapsed from personal delivery or mailing of the final decision to the date the facts are checked (P01, P12). -/
  daysSinceService : Nat := 0
  /-- Days from delivery or mailing to the day the notice of appeal was filed; none if no appeal has been filed (P01). If filed late, enter the actual day count. -/
  filingDay : Option Nat := none
  /-- Extra days added to the 30-day period by Code of Civil Procedure Section 1013 for this service method (0 if none) (P04). -/
  extraDaysUnderCCP1013 : Nat := 0
  /-- The civil penalty has already been paid (P13). -/
  penaltyPaid : Bool := false
  /-- Court decision on a timely appeal (P01, P10, P13). Leave as undecided if no appeal was filed or the appeal was filed late. -/
  courtDecision : CourtDecision := CourtDecision.undecided
  deriving DecidableEq, Repr

/-- Whether a notice of appeal was filed within 30 days plus any Section 1013 extra days after service (P01, P04). False if none was filed. Does NOT cover service on the department or fees. -/
-- "Within 30 days after personal delivery or mailing of the final decision ..."
-- "For purposes of computing the 30-day period, Section 1013 of the Code of Civil Procedure shall be applicable."
-- Reading: day 30 (plus extra days) is still within the period.
def appealTimely (c : Case) : Bool :=
  match c.filingDay with
  | none => false
  | some d => decide (d ≤ 30 + c.extraDaysUnderCCP1013)

/-- Whether the department may now proceed to collect the civil penalty under Section 22445.1 (P12, P13): the penalty is unpaid and the decision is final and adverse. It is final if no timely appeal was filed and the 30-day period plus extra days has run (daysSinceService past it) or an appeal was filed late; or if a timely appeal ended with the court deciding against the appellant. Does NOT cover amount or how collection works. -/
-- "If a notice of appeal ... is not filed within the period set forth in subdivision (a), the decision shall be deemed final."
-- "If the civil penalty has not been paid and the final decision is adverse to the appellant, the department may, promptly after the decision becomes final, proceed to collect..."
-- Reading: a decision that became final by lapse of time is treated as adverse.
def mayCollectPenalty (c : Case) : Bool :=
  let periodRun := decide (c.daysSinceService > 30 + c.extraDaysUnderCCP1013)
  let lateOrNone :=
    match c.filingDay with
    | none => periodRun
    | some _ => !appealTimely c
  let lostInCourt :=
    appealTimely c && decide (c.courtDecision = CourtDecision.againstAppellant)
  !c.penaltyPaid && (lateOrNone || lostInCourt)

/-- Number of calendar days the department has to lodge its administrative record after receiving the notice of appeal (P07). -/
-- "...the department shall lodge its administrative record for the case with the court within 15 calendar days."
def recordLodgingDays (c : Case) : Nat := 15

#guard appealTimely { filingDay := some 30 } = true
#guard appealTimely { filingDay := some 31 } = false
#guard appealTimely { filingDay := some 29 } = true
#guard appealTimely { filingDay := some 35, extraDaysUnderCCP1013 := 5 } = true
#guard appealTimely { filingDay := some 36, extraDaysUnderCCP1013 := 5 } = false
#guard appealTimely {} = false
#guard mayCollectPenalty { daysSinceService := 31 } = true
#guard mayCollectPenalty { daysSinceService := 30 } = false
#guard mayCollectPenalty { daysSinceService := 31, extraDaysUnderCCP1013 := 5 } = false
#guard mayCollectPenalty { daysSinceService := 31, penaltyPaid := true } = false
#guard mayCollectPenalty { daysSinceService := 40, filingDay := some 40 } = true
#guard mayCollectPenalty { daysSinceService := 40, filingDay := some 10 } = false
#guard mayCollectPenalty { daysSinceService := 40, filingDay := some 10, courtDecision := CourtDecision.againstAppellant } = true
#guard mayCollectPenalty { daysSinceService := 40, filingDay := some 10, courtDecision := CourtDecision.forAppellant } = false
#guard recordLodgingDays {} = 15

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no appeal filed (P01): no notice of appeal filed, so not timely
#guard (appealTimely {daysSinceService := 40} == false)

-- filed day 30 (P01): within 30 days includes day 30
#guard (appealTimely {daysSinceService := 30, filingDay := some 30} == true)

-- filed day 29 (P01): under 30 days
#guard (appealTimely {daysSinceService := 29, filingDay := some 29} == true)

-- filed day 31 (P01): after the 30 days
#guard (appealTimely {daysSinceService := 31, filingDay := some 31} == false)

-- filed day 35 with 5 extra days (P01 P04): 30 + 5 = 35, exactly at the extended limit
#guard (appealTimely {daysSinceService := 35, filingDay := some 35, extraDaysUnderCCP1013 := 5} == true)

-- filed day 36 with 5 extra days (P01 P04): one day past 30 + 5
#guard (appealTimely {daysSinceService := 36, filingDay := some 36, extraDaysUnderCCP1013 := 5} == false)

-- filed day 34 with 5 extra days (P01 P04): one under 35
#guard (appealTimely {daysSinceService := 34, filingDay := some 34, extraDaysUnderCCP1013 := 5} == true)

-- no appeal, day 31, unpaid (P12 P13): period has run, decision final, penalty unpaid
#guard (mayCollectPenalty {daysSinceService := 31} == true)

-- no appeal, day 30, unpaid (P01 P12 P13): still within the 30 days, not yet final
#guard (mayCollectPenalty {daysSinceService := 30} == false)

-- no appeal, day 31, paid (P12 P13): penalty already paid
#guard (mayCollectPenalty {daysSinceService := 31, penaltyPaid := true} == false)

-- no appeal, 5 extra days, day 35 (P04 P12 P13): 35 is the last day of the extended period
#guard (mayCollectPenalty {daysSinceService := 35, extraDaysUnderCCP1013 := 5} == false)

-- no appeal, 5 extra days, day 36 (P04 P12 P13): extended period of 35 has run
#guard (mayCollectPenalty {daysSinceService := 36, extraDaysUnderCCP1013 := 5} == true)

-- late appeal, unpaid (P12 P13): late appeal does not stop finality
#guard (mayCollectPenalty {daysSinceService := 40, filingDay := some 31} == true)

-- late appeal, paid (P12 P13): penalty already paid
#guard (mayCollectPenalty {daysSinceService := 40, filingDay := some 31, penaltyPaid := true} == false)

-- timely appeal pending (P12 P13): timely appeal undecided, decision not final
#guard (mayCollectPenalty {daysSinceService := 100, filingDay := some 10} == false)

-- timely appeal lost, unpaid (P13): final decision adverse and penalty unpaid
#guard (mayCollectPenalty {daysSinceService := 100, filingDay := some 10, courtDecision := CourtDecision.againstAppellant} == true)

-- timely appeal lost, paid (P13): penalty already paid
#guard (mayCollectPenalty {daysSinceService := 100, filingDay := some 10, courtDecision := CourtDecision.againstAppellant, penaltyPaid := true} == false)

-- timely appeal won (P10 P13): decision not adverse to appellant
#guard (mayCollectPenalty {daysSinceService := 100, filingDay := some 10, courtDecision := CourtDecision.forAppellant} == false)

-- appeal on day 30 lost (P01 P13): timely appeal at the limit, then lost
#guard (mayCollectPenalty {daysSinceService := 100, filingDay := some 30, courtDecision := CourtDecision.againstAppellant} == true)

-- record lodging days (P07): within 15 calendar days
#guard (recordLodgingDays {} == 15)

-- record lodging days with appeal (P07): fixed 15 days regardless of other facts
#guard (recordLodgingDays {daysSinceService := 20, filingDay := some 20, extraDaysUnderCCP1013 := 5} == 15)

end CaliforniaLaw.VEH.S22445_3
