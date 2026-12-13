/-!
# Labor Code § 752

Status: **passed**

## The law

Stats. 2003, Ch. 329, Sec. 5 (AB 276, 2003-04 session). In force from 2004-01-01.

**P01** (a) Any affected employee, or his or her representative, may file a complaint with the Labor Commissioner concerning the conduct of an election pursuant to subdivision (b) of Section 750.5 within 14 days following notice of the outcome of the election.

**P02** The Labor Commissioner shall investigate the complaint and shall invalidate the election if the commissioner finds that misconduct has occurred that could have affected the outcome of the election.

**P03** If the election is invalidated, the commissioner shall prohibit the employer from conducting a similar election for a period of 12 months.

**P04** (b) Any employer, or representative of an employer, that violates Section 750 or 751.8 shall be subject to a civil penalty as follows:

**P05** (1) For any initial violation that is intentionally committed, one hundred dollars ($100) for each affected employee for each violation for each pay period.

**P06** (2) For each subsequent violation for the same offense, two hundred dollars ($200) for each violation for each affected employee for each pay period, regardless of whether the initial violation is intentionally committed.

**P07** (c) If the Labor Commissioner determines that an employer has failed to comply with paragraph (6) of subdivision (b) of Section 750.5, the Labor Commissioner shall order the employer to comply.

**P08** The order, in appropriate cases, shall include provisions for reinstatement and backpay.

**P09** (d) An employer shall not retaliate in any way against an employee for exercising any right pursuant to this chapter.
-/

/-!
## Choices made where the text is open

- "within 14 days following notice": I read day 14 as still timely (<= 14). Confirm.
- A non-intentional initial violation: text gives no penalty in (1) or (2), so I used 0. Confirm that no penalty applies.
- P06 "for each violation for each affected employee for each pay period": I multiplied employees by pay periods per list entry.
- Header has no field for whether the commissioner actually investigated/decided; I treat the finding fact as the decision.
-/

/-!
## Points a checker marked as unclear or missing

- each Violation entry counts as one violation, and the per-violation multiplier is folded into the list. This matches '$100 for each affected employee for each violation for each pay period'.
- isSubsequent is defined as 'subsequent violation for the same offense'. Whether an earlier violation was for the same offense is left to the facts.
- the requirement that the complaint concern an election under 750.5(b), the compliance order (P07-P08) and anti-retaliation (P09) are not modeled.
-/

namespace CaliforniaLaw.LAB.S752

/-- One violation of Section 750 or 751.8 by an employer, entered as ONE list entry however many pay periods it runs (the count goes in payPeriods; never add one entry per pay period). Source: P04-P06. -/
structure Violation where
  /-- This is a subsequent violation for the same offense (false = initial violation). Source: P05, P06. -/
  isSubsequent : Bool := false
  /-- The violation was intentionally committed. Source: P05, P06. -/
  intentional : Bool := false
  /-- Number of affected employees. Source: P05, P06. -/
  affectedEmployees : Nat := 0
  /-- Number of pay periods the violation covers. Source: P05, P06. -/
  payPeriods : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about an election complaint and the employer's violations. -/
structure Case where
  /-- The employer's violations of Section 750 or 751.8. Source: P04. -/
  violations : List Violation := []
  /-- Whole days between the date notice of the outcome was given and the date the complaint was filed (NOT days up to today or the decision date). Source: P01. -/
  daysFromNoticeToComplaint : Nat := 0
  /-- The complaint was filed by an affected employee or their representative. Source: P01. -/
  filedByAffectedEmployeeOrRep : Bool := true
  /-- The commissioner finds misconduct occurred that could have affected the election outcome. Source: P02. -/
  misconductCouldHaveAffectedOutcome : Bool := false
  deriving DecidableEq, Repr

/-- Penalty in cents for one violation.
"(1) For any initial violation that is intentionally committed, one hundred dollars ($100) for each affected employee for each violation for each pay period."
"(2) For each subsequent violation for the same offense, two hundred dollars ($200) ... regardless of whether the initial violation is intentionally committed."
A non-intentional initial violation carries no penalty under (1)/(2). -/
def violationPenaltyCents (v : Violation) : Nat :=
  if v.isSubsequent then 20000 * v.affectedEmployees * v.payPeriods
  else if v.intentional then 10000 * v.affectedEmployees * v.payPeriods
  else 0

/-- Total civil penalty in cents: per violation, $100 (10000 cents) per affected employee per pay period for an intentional initial violation; $200 (20000 cents) for a subsequent violation whether or not intentional; 0 for a non-intentional initial violation. Does NOT cover other remedies (P07-P09). -/
def civilPenaltyCents (c : Case) : Nat :=
  c.violations.foldl (fun acc v => acc + violationPenaltyCents v) 0

/-- True if the election must be invalidated: timely complaint (within 14 days of notice) by a proper person and misconduct that could have affected the outcome.
"may file a complaint ... within 14 days following notice of the outcome" (P01);
"shall invalidate the election if the commissioner finds that misconduct has occurred that could have affected the outcome" (P02).
Reading: day 14 is still within 14 days. -/
def electionInvalidated (c : Case) : Bool :=
  c.filedByAffectedEmployeeOrRep && decide (c.daysFromNoticeToComplaint ≤ 14) && c.misconductCouldHaveAffectedOutcome

/-- Months the employer is prohibited from conducting a similar election: 12 if the election is invalidated, else 0.
"If the election is invalidated, the commissioner shall prohibit the employer from conducting a similar election for a period of 12 months." -/
def electionBanMonths (c : Case) : Nat :=
  if electionInvalidated c then 12 else 0

#guard civilPenaltyCents {} == 0
#guard civilPenaltyCents { violations := [{ intentional := true, affectedEmployees := 3, payPeriods := 2 }] } == 60000
#guard civilPenaltyCents { violations := [{ intentional := false, affectedEmployees := 3, payPeriods := 2 }] } == 0
#guard civilPenaltyCents { violations := [{ isSubsequent := true, affectedEmployees := 3, payPeriods := 2 }] } == 120000
#guard civilPenaltyCents { violations := [{ isSubsequent := true, intentional := true, affectedEmployees := 1, payPeriods := 1 }, { intentional := true, affectedEmployees := 1, payPeriods := 1 }] } == 30000
#guard electionInvalidated { daysFromNoticeToComplaint := 14, misconductCouldHaveAffectedOutcome := true } == true
#guard electionInvalidated { daysFromNoticeToComplaint := 15, misconductCouldHaveAffectedOutcome := true } == false
#guard electionInvalidated { daysFromNoticeToComplaint := 13, misconductCouldHaveAffectedOutcome := true } == true
#guard electionInvalidated { daysFromNoticeToComplaint := 0, misconductCouldHaveAffectedOutcome := false } == false
#guard electionInvalidated { filedByAffectedEmployeeOrRep := false, misconductCouldHaveAffectedOutcome := true } == false
#guard electionBanMonths { misconductCouldHaveAffectedOutcome := true } == 12
#guard electionBanMonths { daysFromNoticeToComplaint := 15, misconductCouldHaveAffectedOutcome := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no violations no penalty (P04): nothing violated
#guard (civilPenaltyCents {} == 0)

-- intentional initial 1 emp 1 period (P04 P05): $100 x 1 x 1
#guard (civilPenaltyCents { violations := [{ isSubsequent := false, intentional := true, affectedEmployees := 1, payPeriods := 1 }] } == 10000)

-- intentional initial 3 emp 2 periods (P05): $100 x 3 x 2 = $600
#guard (civilPenaltyCents { violations := [{ isSubsequent := false, intentional := true, affectedEmployees := 3, payPeriods := 2 }] } == 60000)

-- non-intentional initial (P05): P05 penalty only for intentional initial violation
#guard (civilPenaltyCents { violations := [{ isSubsequent := false, intentional := false, affectedEmployees := 5, payPeriods := 4 }] } == 0)

-- subsequent intentional (P06): $200 x 2 x 3 = $1200
#guard (civilPenaltyCents { violations := [{ isSubsequent := true, intentional := true, affectedEmployees := 2, payPeriods := 3 }] } == 120000)

-- subsequent non-intentional (P06): $200 x 4 x 5 = $4000 regardless of intent
#guard (civilPenaltyCents { violations := [{ isSubsequent := true, intentional := false, affectedEmployees := 4, payPeriods := 5 }] } == 400000)

-- zero employees (P05): per affected employee, none affected
#guard (civilPenaltyCents { violations := [{ isSubsequent := false, intentional := true, affectedEmployees := 0, payPeriods := 5 }] } == 0)

-- zero pay periods (P06): per pay period, none
#guard (civilPenaltyCents { violations := [{ isSubsequent := true, intentional := true, affectedEmployees := 5, payPeriods := 0 }] } == 0)

-- initial plus subsequent summed (P05 P06): $200 + $400 for each violation
#guard (civilPenaltyCents { violations := [{ isSubsequent := false, intentional := true, affectedEmployees := 2, payPeriods := 1 }, { isSubsequent := true, intentional := false, affectedEmployees := 2, payPeriods := 1 }] } == 60000)

-- two intentional initials summed (P05): $100 + $1000 for each violation
#guard (civilPenaltyCents { violations := [{ isSubsequent := false, intentional := true, affectedEmployees := 1, payPeriods := 1 }, { isSubsequent := false, intentional := true, affectedEmployees := 10, payPeriods := 1 }] } == 110000)

-- complaint day 14 with misconduct (P01 P02): within 14 days, at limit
#guard (electionInvalidated { daysFromNoticeToComplaint := 14, misconductCouldHaveAffectedOutcome := true } == true)

-- complaint day 13 with misconduct (P01 P02): within 14 days
#guard (electionInvalidated { daysFromNoticeToComplaint := 13, misconductCouldHaveAffectedOutcome := true } == true)

-- complaint day 15 with misconduct (P01 P02): beyond 14 days
#guard (electionInvalidated { daysFromNoticeToComplaint := 15, misconductCouldHaveAffectedOutcome := true } == false)

-- complaint day 0 with misconduct (P01 P02): same day is within 14 days
#guard (electionInvalidated { daysFromNoticeToComplaint := 0, misconductCouldHaveAffectedOutcome := true } == true)

-- timely no misconduct (P02): no finding of misconduct
#guard (electionInvalidated { daysFromNoticeToComplaint := 5, misconductCouldHaveAffectedOutcome := false } == false)

-- not filed by proper person (P01 P02): only affected employee or representative may file
#guard (electionInvalidated { daysFromNoticeToComplaint := 5, filedByAffectedEmployeeOrRep := false, misconductCouldHaveAffectedOutcome := true } == false)

-- ban 12 months when invalidated (P03): invalidated -> 12 months
#guard (electionBanMonths { daysFromNoticeToComplaint := 14, misconductCouldHaveAffectedOutcome := true } == 12)

-- no ban when late (P01 P03): not invalidated
#guard (electionBanMonths { daysFromNoticeToComplaint := 15, misconductCouldHaveAffectedOutcome := true } == 0)

-- no ban when no misconduct (P02 P03): not invalidated
#guard (electionBanMonths { daysFromNoticeToComplaint := 1, misconductCouldHaveAffectedOutcome := false } == 0)

-- no ban when wrong filer (P01 P03): not invalidated
#guard (electionBanMonths { daysFromNoticeToComplaint := 1, filedByAffectedEmployeeOrRep := false, misconductCouldHaveAffectedOutcome := true } == 0)

-- penalty unaffected by election facts (P04 P06): penalty independent of complaint
#guard (civilPenaltyCents { daysFromNoticeToComplaint := 30, misconductCouldHaveAffectedOutcome := true, violations := [{ isSubsequent := true, affectedEmployees := 1, payPeriods := 1 }] } == 20000)

end CaliforniaLaw.LAB.S752
