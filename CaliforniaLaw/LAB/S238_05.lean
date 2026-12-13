/-!
# Labor Code § 238.05

Status: **passed**

## The law

Stats. 2025, Ch. 747, Sec. 3 (SB 261, 2025-26 session). In force from 2026-01-01.

**P01** (a) If a final judgment arising from nonpayment of wages for work performed in this state remains unsatisfied after a period of 180 days after the time to appeal therefrom has expired and no appeal therefrom is pending, the judgment debtor shall be subject to a civil penalty not to exceed three times the outstanding judgment amount, including postjudgment interest
then due, provided that a judgment debtor shall not be subject to a penalty under this subdivision if the judgment debtor reaches an accord described in subdivision (b) of Section 238 before the 180th day and then remains in full compliance with the accord until its full satisfaction.

**P02** The court may assess this penalty in any action brought to enforce the judgment or to otherwise induce compliance by or impose lawful consequences on a judgment debtor.

**P03** (b) In any action brought to
enforce the judgment or to otherwise induce compliance by or impose lawful consequences on a judgment debtor, the court shall assess against the judgment debtor the entire amount of the requested penalty except to the extent that the court finds that the judgment debtor has demonstrated by clear and convincing evidence good cause to reduce the amount of the penalty.

**P04** (c) Penalties assessed by a court pursuant to this section shall be distributed as follows:

**P05** (1) Fifty percent to the employee or employees in whose favor the judgment was rendered, shared proportionally according to the amount due to each employee in the judgment entered in superior court.

**P06** (2) Fifty percent to the Division of Labor Standards Enforcement for enforcement of labor laws, including the administration of this part, and for education of employers and employees about their rights and responsibilities under this code, upon appropriation, to supplement and not supplant the funding to the division for those purposes.

**P07** (d) A successor to a judgment debtor, as defined in subdivision (a) of Section 200.3 or by any other law, shall be jointly and severally liable for penalties assessed pursuant to this section.

**P08** (e) Penalties assessed pursuant to this section shall be in addition to any other penalties or fines permitted by law.
-/

/-!
## Choices made where the text is open

- "after a period of 180 days" (P01) versus "before the 180th day" (accord): I read the penalty as available only when MORE than 180 days have passed (181 or more). Confirm the boundary.
- The accord exception: I required both an accord before day 180 and full compliance until satisfaction.
- When the court reduces for good cause, I take the reduced amount from the input and cap it at the requested amount and the maximum.
- Penalty split rounds down for the employees' half; who gets the odd cent (the Division, presumably) is not stated.
- Successor liability (P07), other penalties (P08) and the split among individual employees are not modelled.
- Header gap: no field says whether the court actually assessed the penalty in an action; I assume an action is brought.
- Exactly 180 days after the time to appeal expired: whether the judgment has "remain[ed] unsatisfied after a period of 180 days" on that day depends on day-counting.
-/

/-!
## Points a checker marked as unclear or missing

- 'after a period of 180 days' is read as more than 180 days (day 181 onward); fair reading.
- a debtor who reached a timely accord and is currently in full compliance but has not yet fully satisfied it is treated as subject to penalty (fullyCompliedWithAccord false); the text's 'remains in full compliance until its full satisfaction' can only be judged at the end, so this is a fair reading.
- the proportional split among individual employees (P05) and successor liability (P07) are not modeled; the employees' share rounds down.
-/

namespace CaliforniaLaw.LAB.S238_05

/-- Facts about an unsatisfied wage judgment (Lab. Code 238.05). Money in cents, time in days. -/
structure Case where
  /-- The judgment is a final judgment arising from nonpayment of wages for work performed in California (P01). -/
  wageJudgmentForWorkInState : Bool := true
  /-- Days since the time to appeal the judgment expired (P01). -/
  daysSinceAppealTimeExpired : Nat := 0
  /-- An appeal from the judgment is pending (P01). -/
  appealPending : Bool := false
  /-- Outstanding unpaid judgment amount in cents, excluding postjudgment interest (P01). -/
  outstandingJudgmentCents : Nat := 0
  /-- Postjudgment interest then due, in cents (P01). -/
  postjudgmentInterestDueCents : Nat := 0
  /-- Judgment is still unsatisfied (P01). -/
  unsatisfied : Bool := true
  /-- The debtor reached an accord described in Lab. Code 238(b) before the 180th day (P01). -/
  accordBeforeDay180 : Bool := false
  /-- The debtor has remained in full compliance with the accord until its full satisfaction (P01). -/
  fullyCompliedWithAccord : Bool := false
  /-- Penalty amount requested in an action to enforce, in cents (P03). -/
  requestedPenaltyCents : Nat := 0
  /-- If the court found the debtor showed good cause by clear and convincing evidence, the reduced penalty amount in cents; none otherwise (P03). -/
  reducedPenaltyCents : Option Nat := none
  /-- Amount due to each employee under the judgment, in cents, one entry per employee (P05). -/
  employeeAmountsCents : List Nat := []
  deriving DecidableEq, Repr

/-- Maximum civil penalty in cents under P01: three times (outstanding judgment plus postjudgment interest then due); 0 if the debtor is not subject to a penalty (not unsatisfied, appeal pending, fewer than 181 days... i.e. 180 days not yet passed, or accord exception). Does not cover other penalties (P08). -/
/- P01: "If a final judgment arising from nonpayment of wages for work performed in this state remains unsatisfied after a period of 180 days after the time to appeal therefrom has expired and no appeal therefrom is pending, the judgment debtor shall be subject to a civil penalty not to exceed three times the outstanding judgment amount, including postjudgment interest then due, provided that a judgment debtor shall not be subject to a penalty under this subdivision if the judgment debtor reaches an accord described in subdivision (b) of Section 238 before the 180th day and then remains in full compliance with the accord until its full satisfaction."
   Plainest reading: "after a period of 180 days" = more than 180 days. The accord exception needs BOTH the accord and full compliance. -/
def maxPenaltyCents (c : Case) : Nat :=
  if c.wageJudgmentForWorkInState && c.unsatisfied
      && decide (c.daysSinceAppealTimeExpired > 180) && !c.appealPending
      && !(c.accordBeforeDay180 && c.fullyCompliedWithAccord)
  then 3 * (c.outstandingJudgmentCents + c.postjudgmentInterestDueCents)
  else 0

/-- Penalty in cents the court must assess under P03: the requested amount capped at the maximum, or the reduced amount if good cause was shown (also capped); 0 if no penalty is available. -/
/- P03: "the court shall assess against the judgment debtor the entire amount of the requested penalty except to the extent that the court finds that the judgment debtor has demonstrated by clear and convincing evidence good cause to reduce the amount of the penalty."
   If no penalty is available the maximum is 0, so the result is 0. -/
def assessedPenaltyCents (c : Case) : Nat :=
  let capped := min c.requestedPenaltyCents (maxPenaltyCents c)
  match c.reducedPenaltyCents with
  | some r => min r capped
  | none => capped

/-- Total cents of the assessed penalty owed to the employees as a group (fifty percent, P05); the other fifty percent goes to the Division of Labor Standards Enforcement (P06). Rounds down. Does not split among individual employees. -/
/- P05: "Fifty percent to the employee or employees in whose favor the judgment was rendered"
   P06: "Fifty percent to the Division of Labor Standards Enforcement" (the remainder). -/
def employeesShareCents (c : Case) : Nat :=
  assessedPenaltyCents c / 2

def testBase : Case :=
  { daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500 }

#guard maxPenaltyCents testBase == 31500
#guard maxPenaltyCents { testBase with daysSinceAppealTimeExpired := 180 } == 0
#guard maxPenaltyCents { testBase with daysSinceAppealTimeExpired := 179 } == 0
#guard maxPenaltyCents { testBase with appealPending := true } == 0
#guard maxPenaltyCents { testBase with unsatisfied := false } == 0
#guard maxPenaltyCents { testBase with accordBeforeDay180 := true, fullyCompliedWithAccord := true } == 0
#guard maxPenaltyCents { testBase with accordBeforeDay180 := true } == 31500
#guard assessedPenaltyCents { testBase with requestedPenaltyCents := 31500 } == 31500
#guard assessedPenaltyCents { testBase with requestedPenaltyCents := 31501 } == 31500
#guard assessedPenaltyCents { testBase with requestedPenaltyCents := 20000 } == 20000
#guard assessedPenaltyCents { testBase with requestedPenaltyCents := 20000, reducedPenaltyCents := some 1000 } == 1000
#guard assessedPenaltyCents { testBase with requestedPenaltyCents := 20000, daysSinceAppealTimeExpired := 100 } == 0
#guard employeesShareCents { testBase with requestedPenaltyCents := 31500 } == 15750
#guard employeesShareCents { testBase with requestedPenaltyCents := 3, outstandingJudgmentCents := 1, postjudgmentInterestDueCents := 0 } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 181 days, penalty cap (P01): 3 x (10000 + 500) = 31500
#guard (maxPenaltyCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500} == 31500)

-- 179 days no penalty (P01): 180-day period not passed
#guard (maxPenaltyCents {daysSinceAppealTimeExpired := 179, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500} == 0)

-- well past 180 days (P01): 3 x 20000
#guard (maxPenaltyCents {daysSinceAppealTimeExpired := 400, outstandingJudgmentCents := 20000, postjudgmentInterestDueCents := 0} == 60000)

-- appeal pending (P01): no appeal may be pending
#guard (maxPenaltyCents {daysSinceAppealTimeExpired := 181, appealPending := true, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500} == 0)

-- judgment satisfied (P01): must remain unsatisfied
#guard (maxPenaltyCents {daysSinceAppealTimeExpired := 181, unsatisfied := false, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500} == 0)

-- not a wage judgment for work in state (P01): section covers wage judgments for work in this state
#guard (maxPenaltyCents {wageJudgmentForWorkInState := false, daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500} == 0)

-- accord before day 180 and full compliance (P01): accord exception
#guard (maxPenaltyCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500, accordBeforeDay180 := true, fullyCompliedWithAccord := true} == 0)

-- accord but not complied (P01): exception requires full compliance
#guard (maxPenaltyCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500, accordBeforeDay180 := true} == 31500)

-- compliance but no timely accord (P01): exception requires accord before 180th day
#guard (maxPenaltyCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500, fullyCompliedWithAccord := true} == 31500)

-- assess requested below cap (P01 P03): court must assess entire requested amount
#guard (assessedPenaltyCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500, requestedPenaltyCents := 20000} == 20000)

-- assess requested exactly cap (P01 P03): at the cap
#guard (assessedPenaltyCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500, requestedPenaltyCents := 31500} == 31500)

-- assess requested over cap (P01 P03): penalty not to exceed three times
#guard (assessedPenaltyCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500, requestedPenaltyCents := 31501} == 31500)

-- good cause reduction (P03): court may reduce on clear and convincing good cause
#guard (assessedPenaltyCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500, requestedPenaltyCents := 20000, reducedPenaltyCents := some 5000} == 5000)

-- reduced amount above cap capped (P01 P03): never exceeds three times
#guard (assessedPenaltyCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500, requestedPenaltyCents := 60000, reducedPenaltyCents := some 50000} == 31500)

-- assessed zero when not subject (P01 P03): no penalty before 180 days
#guard (assessedPenaltyCents {daysSinceAppealTimeExpired := 100, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500, requestedPenaltyCents := 20000} == 0)

-- employees half (P05 P06): 50% of 20000
#guard (employeesShareCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500, requestedPenaltyCents := 20000} == 10000)

-- employees half of capped amount (P05 P06): 50% of 31500
#guard (employeesShareCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, postjudgmentInterestDueCents := 500, requestedPenaltyCents := 90000} == 15750)

-- employees half rounds down (P05): 3 / 2 rounded down
#guard (employeesShareCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 1, requestedPenaltyCents := 3} == 1)

-- employees zero when accord honored (P01 P05): no penalty, nothing to share
#guard (employeesShareCents {daysSinceAppealTimeExpired := 181, outstandingJudgmentCents := 10000, requestedPenaltyCents := 20000, accordBeforeDay180 := true, fullyCompliedWithAccord := true} == 0)

end CaliforniaLaw.LAB.S238_05
