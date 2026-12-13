/-!
# Labor Code § 238

Status: **passed**

## The law

Stats. 2015, Ch. 803, Sec. 4 (SB 588, 2015-16 session). In force from 2016-01-01.

**P01** (a) If a final judgment against an employer arising from the employer’s nonpayment of wages for work performed in this state remains unsatisfied after a period of 30 days after the time to appeal therefrom has expired and no appeal therefrom is pending, the employer shall not continue to conduct business in this state, including conducting business using the labor of another business, contractor, or subcontractor instead of the labor of an employee, unless the employer has obtained a bond from a surety company admitted to do business in this state and has filed a copy of that bond with the Labor Commissioner.

**P02** The bond shall be effective and maintained until satisfaction of all judgments for nonpayment of wages.

**P03** The principal sum of the bond shall not be less than the
following:

**P04** (1) Fifty thousand dollars ($50,000) if the unsatisfied portion of the judgment is no more than five thousand dollars ($5,000).

**P05** (2) One hundred thousand dollars ($100,000) if the unsatisfied portion of the judgment is more than five thousand dollars ($5,000) and no more than ten thousand dollars ($10,000).

**P06** (3) One hundred fifty thousand dollars ($150,000) if the unsatisfied portion of the judgment is more than ten thousand dollars ($10,000).

**P07** (b) In lieu of filing and maintaining the bond required by this section, the employer may provide the Labor Commissioner with a notarized copy of an accord reached with an individual holding an unsatisfied final judgment.

**P08** If the accord provides for the judgment to be paid in installments, and an
installment payment is not made, the employer is no longer excused from satisfying the bond requirement of this section.

**P09** (c) (1) The bond required by this section shall be in favor of, and payable to, the people of the State of California, and shall be for the benefit of any employee damaged by his or her employer’s failure to pay wages, including any interest, penalties, and attorney’s fees.

**P10** (2) This section shall not require a bond in favor of employees covered by a bona fide collective bargaining agreement, if the agreement expressly provides for wages, hours of work, working conditions, a process to resolve disputes concerning nonpayment of wages, and a waiver of the bond required by this section.

**P11** (3) Thirty days prior to the cancellation or termination of any bond required by this section,
the surety shall send written notice to both the employer and the Labor Commissioner, identifying the bond and the date of the cancellation or termination.

**P12** If the bond is terminated or canceled, the employer shall obtain a new surety bond and file a copy of that bond with the Labor Commissioner to remain in compliance with this section.

**P13** (d) For purposes of this section, a judgment also includes any final arbitration award where the time to file a petition for a trial de novo or a petition to vacate or correct the arbitration award has expired and no petition is pending.

**P14** (e) Subject to subdivision (f), an employer similar in operation and ownership to an employer with an unsatisfied final judgment for unpaid wages, upon receiving written notice of the unsatisfied judgment, shall be deemed the same employer for purposes of this
section if (1) the employees of the successor employer are engaged in substantially the same work in substantially the same working conditions under substantially the same supervisors or (2) if the new entity has substantially the same production process or operations, produces substantially the same products or offers substantially the same services, and has substantially the same body of customers.

**P15** (f) Any employer, or other person acting on behalf of an employer, that conducts business in violation of this section shall be subject to a civil penalty of two thousand five hundred dollars ($2,500).

**P16** Any employer that has previously been assessed and failed to pay a penalty pursuant to this section shall be subject to an additional penalty of one hundred dollars ($100) for each calendar day that the employer conducts business in violation of this section; however, this additional amount shall not exceed one hundred thousand dollars ($100,000).

**P17** These civil penalties may be assessed under a citation issued by the Labor Commissioner and the procedures for issuing, contesting, and enforcing judgments shall be the same as those set forth in Section 1197.1.

**P18** The Labor Commissioner shall not assess these civil penalties against an entity determined to be a successor employer pursuant to subdivision (e) within the first 30 days after notice of the judgment.
-/

/-!
## Choices made where the text is open

- P01 "after a period of 30 days after the time to appeal has expired": I read it as strictly more than 30 days (day 31 on). Confirm.
- P18 "within the first 30 days after notice": I treat days 0 to 30 as protected (day 31 is penalised). Confirm.
- Several triggering judgments: I use the largest single tier, not a sum of the tiers. Confirm.
- P16 daily penalty: applied only to the employer, not to an agent, as the header says. The text of P16 says "any employer", so this is a reading.
- P18 protects "an entity determined to be a successor employer"; I apply it to the penalty of any subject (employer or agent) when the employer is not the judgment debtor.
- The $100 daily amount is counted for each day of violation including the first, and the cap is $100,000 of that additional amount only (not the $2,500).
- P10: the CBA waiver is applied per judgment (that judgment does not trigger), though the text speaks of "employees covered". Partial coverage of employees is not modelled.
- P02 (bond maintained until all judgments are satisfied) and P12 (new bond after cancellation) are only reflected through bondFiledAndInEffect; no timing of the 30-day surety notice is modelled.
- Header gap: no field says that the surety company is admitted in California separately; it is folded into bondFiledAndInEffect. Also no field says whether the successor's 30-day notice window runs for the judgments of the predecessor from "notice of the judgment" (P18) or from notice in P14; I use the one field.
- A judgment unsatisfied exactly 30 days after the appeal time expired: whether it "remains unsatisfied after a period of 30 days".
- A successor exactly 30 days after notice of the judgment: whether that day is "within the first 30 days".
- Whether the CBA bond waiver (P10) removes the bond requirement altogether or only the bond's coverage for those covered employees when other employees exist.
-/

/-!
## Points a checker marked as unclear or missing

- 'remains unsatisfied after a period of 30 days' is read as strictly more than 30 days (day 31). Fair.
- P18 'within the first 30 days after notice' is read as days 0-30 inclusive. Fair.
- With several triggering judgments the minimum bond is the highest single tier, not a tier based on the combined unsatisfied amount. P04-P06 speak of 'the judgment' in the singular, so this is a fair reading.
- With several unsatisfied judgments, P04-P06 refer to 'the unsatisfied portion of the judgment'. The code uses the highest tier for any single judgment, not the tier for the combined total. Summing the judgments is also a plausible reading.
- P18 bars penalties against 'an entity determined to be a successor employer' within the first 30 days. The code still charges $2,500 to an agent acting for a successor in that window. That is a literal reading, since the agent is not the successor entity.
- For arbitration awards (P13), the code applies the same 'more than 30 days after the time expired' wait, using the petition deadline in place of the appeal deadline. P13 does not say this expressly, but it is the natural fit.
- 'within the first 30 days after notice' is treated as days 0-30 inclusive.
- Duties of the surety (P11), the bond's beneficiary terms (P09) and the citation procedure (P17) are not modelled.
-/

namespace CaliforniaLaw.LAB.S238

/-- One judgment (or final arbitration award) against the employer for nonpayment of wages (LAB 238). -/
structure Judgment where
  /-- The judgment arises from nonpayment of wages for work performed in California (P01). -/
  forUnpaidWagesInState : Bool := true
  /-- It is a final arbitration award rather than a court judgment (P13). -/
  isArbitrationAward : Bool := false
  /-- The time to appeal has expired (for an award: the time to petition for trial de novo or to vacate or correct has expired) (P01, P13). -/
  appealTimeExpired : Bool := false
  /-- An appeal is pending (for an award: a petition is pending) (P01, P13). -/
  appealPending : Bool := false
  /-- Days since the appeal/petition time expired (P01). -/
  daysSinceAppealTimeExpired : Nat := 0
  /-- Unsatisfied portion of the judgment, in cents (P04-P06). 0 means satisfied. -/
  unsatisfiedCents : Nat := 0
  /-- The employees are covered by a bona fide collective bargaining agreement that expressly provides for wages, hours, working conditions, a dispute process for nonpayment of wages, and a waiver of this bond (P10). -/
  coveredByCbaWithBondWaiver : Bool := false
  /-- The employer gave the Labor Commissioner a notarized copy of an accord with the judgment holder (P07). -/
  notarizedAccordProvided : Bool := false
  /-- The accord provides installments and an installment payment was missed (P08). -/
  accordInstallmentMissed : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one employer, or one person acting for an employer (LAB 238). -/
structure Case where
  /-- Judgments and awards against the employer, or against the predecessor if the employer is a successor (P01, P14). -/
  judgments : List Judgment := []
  /-- The employer is the judgment debtor itself (true) rather than a different, possibly successor, entity (P14). -/
  isJudgmentDebtorItself : Bool := true
  /-- Successor test, only if not the debtor: the employer is similar in operation and ownership to the debtor (P14). -/
  similarInOperationAndOwnership : Bool := false
  /-- Successor test: the employer received written notice of the unsatisfied judgment (P14). -/
  receivedWrittenNotice : Bool := false
  /-- Successor test (1): employees engaged in substantially the same work in substantially the same working conditions under substantially the same supervisors (P14). -/
  sameWorkConditionsSupervisors : Bool := false
  /-- Successor test (2), first part: substantially the same production process or operations (P14). -/
  sameProductionProcessOrOperations : Bool := false
  /-- Successor test (2), second part: produces substantially the same products or offers substantially the same services (P14). -/
  sameProductsOrServices : Bool := false
  /-- Successor test (2), third part: substantially the same body of customers (P14). -/
  sameCustomers : Bool := false
  /-- Days since the successor received written notice of the judgment (P18). -/
  daysSinceSuccessorNotice : Nat := 0
  /-- The employer conducts business in California, including through another business, contractor or subcontractor's labor (P01). -/
  conductsBusinessInState : Bool := false
  /-- A bond from a surety company admitted in California is filed with the Labor Commissioner and in effect (P01, P02, P11-P12). -/
  bondFiledAndInEffect : Bool := false
  /-- Principal sum of that bond, in cents (P03). -/
  bondPrincipalCents : Nat := 0
  /-- The person asked about is not the employer but another person acting on behalf of the employer (P15). -/
  subjectIsAgentOfEmployer : Bool := false
  /-- The employer previously was assessed a penalty under this section and failed to pay it (P16). -/
  priorPenaltyAssessedAndUnpaid : Bool := false
  /-- Number of calendar days the employer conducted business in violation (P16). -/
  daysConductedBusinessInViolation : Nat := 0
  deriving DecidableEq, Repr

/-- 1 if the employer must have a bond (or valid accord) because at least one judgment triggers the requirement: final, unsatisfied for more than 30 days after appeal time expired with no appeal pending, for wages in California, not covered by a CBA waiver, and not excused by a notarized accord with no missed installment. The employer is covered if it is the debtor or is deemed the same employer under subdivision (e) (similar operation and ownership, written notice, and test (1) or all three parts of test (2)). Does NOT say whether the employer complied. (P01, P07-P08, P10, P13, P14) -/
-- "If a final judgment against an employer arising from the employer's nonpayment of wages for work performed in this
-- state remains unsatisfied after a period of 30 days after the time to appeal therefrom has expired and no appeal
-- therefrom is pending, the employer shall not continue to conduct business in this state ... unless the employer has
-- obtained a bond ..."
-- "(b) In lieu of filing and maintaining the bond ..., the employer may provide ... a notarized copy of an accord ...
-- If the accord provides for the judgment to be paid in installments, and an installment payment is not made, the
-- employer is no longer excused ..."
-- "(c)(2) This section shall not require a bond in favor of employees covered by a bona fide collective bargaining agreement ..."
-- "(e) ... an employer similar in operation and ownership to an employer with an unsatisfied final judgment ..., upon
-- receiving written notice ..., shall be deemed the same employer ... if (1) ... or (2) ... [all three parts]"
-- Reading: "after a period of 30 days" means strictly more than 30 days.
def bondRequired (c : Case) : Nat :=
  if bondRequired.covered c && c.judgments.any bondRequired.triggering then 1 else 0
where
  triggering (j : Judgment) : Bool :=
    j.forUnpaidWagesInState && j.appealTimeExpired && !j.appealPending &&
    decide (30 < j.daysSinceAppealTimeExpired) && decide (0 < j.unsatisfiedCents) &&
    !j.coveredByCbaWithBondWaiver && !(j.notarizedAccordProvided && !j.accordInstallmentMissed)
  covered (c : Case) : Bool :=
    c.isJudgmentDebtorItself ||
    (c.similarInOperationAndOwnership && c.receivedWrittenNotice &&
      (c.sameWorkConditionsSupervisors ||
       (c.sameProductionProcessOrOperations && c.sameProductsOrServices && c.sameCustomers)))

/-- Minimum bond principal in cents for the employer: the largest minimum among triggering judgments by unsatisfied portion ($50,000 up to $5,000; $100,000 over $5,000 up to $10,000; $150,000 over $10,000), or 0 if no bond is required. Does NOT cover other bond terms. (P03-P06) -/
-- "The principal sum of the bond shall not be less than the following: (1) Fifty thousand dollars ($50,000) if the
-- unsatisfied portion of the judgment is no more than five thousand dollars ($5,000). (2) One hundred thousand dollars
-- ($100,000) if ... more than five thousand dollars ($5,000) and no more than ten thousand dollars ($10,000).
-- (3) One hundred fifty thousand dollars ($150,000) if ... more than ten thousand dollars ($10,000)."
-- Reading: with several judgments, the largest tier applies (not the sum).
def minimumBondCents (c : Case) : Nat :=
  if bondRequired c == 1 then
    ((c.judgments.filter bondRequired.triggering).map (fun j => minimumBondCents.tier j.unsatisfiedCents)).foldl max 0
  else 0
where
  tier (u : Nat) : Nat :=
    if u ≤ 500000 then 5000000 else if u ≤ 1000000 then 10000000 else 15000000

/-- Civil penalty in cents for the person asked about: 0 if no violation (bond required, but no bond in effect or principal below minimum, while conducting business) or if the employer is a successor within 30 days of notice; else $2,500, plus, only if the subject is the employer (not an agent) and a prior penalty was assessed and unpaid, $100 per calendar day of violation capped at $100,000. Does NOT cover assessment procedure. (P15-P18) -/
-- "(f) Any employer, or other person acting on behalf of an employer, that conducts business in violation of this section
-- shall be subject to a civil penalty of two thousand five hundred dollars ($2,500). Any employer that has previously
-- been assessed and failed to pay a penalty pursuant to this section shall be subject to an additional penalty of one
-- hundred dollars ($100) for each calendar day that the employer conducts business in violation of this section; however,
-- this additional amount shall not exceed one hundred thousand dollars ($100,000)."
-- "The Labor Commissioner shall not assess these civil penalties against an entity determined to be a successor employer
-- ... within the first 30 days after notice of the judgment."
-- Reading: days 0 to 30 after notice are inside the protected window. The bar covers only "an entity determined to be a
-- successor employer", not another person acting on its behalf, so an agent still owes the $2,500.
def civilPenaltyCents (c : Case) : Nat :=
  let violation := bondRequired c == 1 && c.conductsBusinessInState &&
    (!c.bondFiledAndInEffect || decide (c.bondPrincipalCents < minimumBondCents c))
  if !violation then 0
  else if !c.isJudgmentDebtorItself && !c.subjectIsAgentOfEmployer && decide (c.daysSinceSuccessorNotice ≤ 30) then 0
  else
    250000 +
      (if !c.subjectIsAgentOfEmployer && c.priorPenaltyAssessedAndUnpaid
       then min (10000 * c.daysConductedBusinessInViolation) 10000000 else 0)

def testJ (days unsat : Nat) : Judgment :=
  { appealTimeExpired := true, daysSinceAppealTimeExpired := days, unsatisfiedCents := unsat }

-- exactly 30 days: not yet triggered; 31: triggered
#guard bondRequired { judgments := [testJ 30 100] } == 0
#guard bondRequired { judgments := [testJ 31 100] } == 1
-- satisfied judgment
#guard bondRequired { judgments := [testJ 31 0] } == 0
-- appeal pending
#guard bondRequired { judgments := [{ testJ 31 100 with appealPending := true }] } == 0
-- accord excuses, missed installment ends the excuse
#guard bondRequired { judgments := [{ testJ 31 100 with notarizedAccordProvided := true }] } == 0
#guard bondRequired { judgments := [{ testJ 31 100 with notarizedAccordProvided := true, accordInstallmentMissed := true }] } == 1
-- CBA waiver
#guard bondRequired { judgments := [{ testJ 31 100 with coveredByCbaWithBondWaiver := true }] } == 0
-- tiers
#guard minimumBondCents { judgments := [testJ 31 500000] } == 5000000
#guard minimumBondCents { judgments := [testJ 31 500001] } == 10000000
#guard minimumBondCents { judgments := [testJ 31 1000000] } == 10000000
#guard minimumBondCents { judgments := [testJ 31 1000001] } == 15000000
#guard minimumBondCents { judgments := [testJ 31 500000, testJ 31 1000001] } == 15000000
#guard minimumBondCents {} == 0
-- successor needs notice and one test
#guard bondRequired { judgments := [testJ 31 100], isJudgmentDebtorItself := false, similarInOperationAndOwnership := true, receivedWrittenNotice := true, sameWorkConditionsSupervisors := true } == 1
#guard bondRequired { judgments := [testJ 31 100], isJudgmentDebtorItself := false, similarInOperationAndOwnership := true, receivedWrittenNotice := true, sameProductionProcessOrOperations := true, sameProductsOrServices := true } == 0
-- penalties
#guard civilPenaltyCents { judgments := [testJ 31 500000], conductsBusinessInState := true } == 250000
#guard civilPenaltyCents { judgments := [testJ 31 500000], conductsBusinessInState := true, bondFiledAndInEffect := true, bondPrincipalCents := 5000000 } == 0
#guard civilPenaltyCents { judgments := [testJ 31 500000], conductsBusinessInState := true, bondFiledAndInEffect := true, bondPrincipalCents := 4999999 } == 250000
#guard civilPenaltyCents { judgments := [testJ 31 500000], conductsBusinessInState := true, priorPenaltyAssessedAndUnpaid := true, daysConductedBusinessInViolation := 3 } == 280000
#guard civilPenaltyCents { judgments := [testJ 31 500000], conductsBusinessInState := true, priorPenaltyAssessedAndUnpaid := true, daysConductedBusinessInViolation := 1000 } == 10250000
#guard civilPenaltyCents { judgments := [testJ 31 500000], conductsBusinessInState := true, priorPenaltyAssessedAndUnpaid := true, daysConductedBusinessInViolation := 3, subjectIsAgentOfEmployer := true } == 250000
-- successor within 30 days of notice
#guard civilPenaltyCents { judgments := [testJ 31 500000], conductsBusinessInState := true, isJudgmentDebtorItself := false, similarInOperationAndOwnership := true, receivedWrittenNotice := true, sameWorkConditionsSupervisors := true, daysSinceSuccessorNotice := 30 } == 0
#guard civilPenaltyCents { judgments := [testJ 31 500000], conductsBusinessInState := true, isJudgmentDebtorItself := false, similarInOperationAndOwnership := true, receivedWrittenNotice := true, sameWorkConditionsSupervisors := true, daysSinceSuccessorNotice := 31 } == 250000
#guard civilPenaltyCents { judgments := [testJ 31 500000], conductsBusinessInState := true, isJudgmentDebtorItself := false, similarInOperationAndOwnership := true, receivedWrittenNotice := true, sameWorkConditionsSupervisors := true, daysSinceSuccessorNotice := 10, subjectIsAgentOfEmployer := true } == 250000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- final judgment unsatisfied 31 days after appeal time (P01): unsatisfied after 30 days, no appeal pending
#guard (bondRequired {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}]} == 1)

-- only 29 days after appeal time (P01): 30-day period has not run
#guard (bondRequired {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 29, unsatisfiedCents := 500000}]} == 0)

-- appeal pending (P01): requires no appeal pending
#guard (bondRequired {judgments := [{appealTimeExpired := true, appealPending := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}]} == 0)

-- judgment satisfied (P01): judgment must remain unsatisfied
#guard (bondRequired {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 0}]} == 0)

-- collective bargaining waiver (P10): no bond in favor of employees under qualifying CBA
#guard (bondRequired {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000, coveredByCbaWithBondWaiver := true}]} == 0)

-- notarized accord provided (P07): accord in lieu of bond
#guard (bondRequired {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000, notarizedAccordProvided := true}]} == 0)

-- accord with missed installment (P07 P08): no longer excused once an installment is missed
#guard (bondRequired {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000, notarizedAccordProvided := true, accordInstallmentMissed := true}]} == 1)

-- final arbitration award (P13): judgment includes final arbitration award
#guard (bondRequired {judgments := [{isArbitrationAward := true, appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}]} == 1)

-- successor under test (1) (P14): deemed the same employer
#guard (bondRequired {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}], isJudgmentDebtorItself := false, similarInOperationAndOwnership := true, receivedWrittenNotice := true, sameWorkConditionsSupervisors := true} == 1)

-- successor under test (2) (P14): all parts of test (2) met
#guard (bondRequired {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}], isJudgmentDebtorItself := false, similarInOperationAndOwnership := true, receivedWrittenNotice := true, sameProductionProcessOrOperations := true, sameProductsOrServices := true, sameCustomers := true} == 1)

-- successor test (2) missing customers (P14): test (2) needs all three parts
#guard (bondRequired {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}], isJudgmentDebtorItself := false, similarInOperationAndOwnership := true, receivedWrittenNotice := true, sameProductionProcessOrOperations := true, sameProductsOrServices := true, sameCustomers := false} == 0)

-- minimum bond, $5,000 unsatisfied (P04): no more than $5,000 -> $50,000
#guard (minimumBondCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}]} == 5000000)

-- minimum bond, $5,000.01 unsatisfied (P05): more than $5,000 -> $100,000
#guard (minimumBondCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500001}]} == 10000000)

-- minimum bond, $10,000 unsatisfied (P05): no more than $10,000 -> $100,000
#guard (minimumBondCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 1000000}]} == 10000000)

-- minimum bond, $10,000.01 unsatisfied (P06): more than $10,000 -> $150,000
#guard (minimumBondCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 1000001}]} == 15000000)

-- minimum bond ignores non-triggering judgment (P01 P04): second judgment not yet past 30 days
#guard (minimumBondCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 300000}, {appealTimeExpired := true, daysSinceAppealTimeExpired := 10, unsatisfiedCents := 2000000}]} == 5000000)

-- penalty, conducting business with no bond (P01 P15): $2,500 civil penalty
#guard (civilPenaltyCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}], conductsBusinessInState := true} == 250000)

-- penalty, bond at the minimum (P01 P04 P15): compliant bond
#guard (civilPenaltyCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}], conductsBusinessInState := true, bondFiledAndInEffect := true, bondPrincipalCents := 5000000} == 0)

-- penalty, bond one cent below minimum (P03 P04 P15): bond principal less than required
#guard (civilPenaltyCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}], conductsBusinessInState := true, bondFiledAndInEffect := true, bondPrincipalCents := 4999999} == 250000)

-- prior unpaid penalty, 999 days (P15 P16): $2,500 + 999 x $100 = $102,400
#guard (civilPenaltyCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}], conductsBusinessInState := true, priorPenaltyAssessedAndUnpaid := true, daysConductedBusinessInViolation := 999} == 10240000)

-- prior unpaid penalty, 1000 days hits cap (P15 P16): $2,500 + $100,000
#guard (civilPenaltyCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}], conductsBusinessInState := true, priorPenaltyAssessedAndUnpaid := true, daysConductedBusinessInViolation := 1000} == 10250000)

-- prior unpaid penalty, 1001 days capped (P16): additional amount capped at $100,000
#guard (civilPenaltyCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}], conductsBusinessInState := true, priorPenaltyAssessedAndUnpaid := true, daysConductedBusinessInViolation := 1001} == 10250000)

-- agent of employer, prior unpaid (P15 P16): daily add-on applies to the employer only
#guard (civilPenaltyCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}], conductsBusinessInState := true, subjectIsAgentOfEmployer := true, priorPenaltyAssessedAndUnpaid := true, daysConductedBusinessInViolation := 10} == 250000)

-- successor 10 days after notice (P14 P18): no penalty within first 30 days after notice
#guard (civilPenaltyCents {judgments := [{appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000}], isJudgmentDebtorItself := false, similarInOperationAndOwnership := true, receivedWrittenNotice := true, sameWorkConditionsSupervisors := true, daysSinceSuccessorNotice := 10, conductsBusinessInState := true} == 0)

-- audit 1 case 0 (whole section): The judgment has been unsatisfied for more than 30 days after the appeal time expired, and the successor has notice and meets test (1), so it is deemed the same employer and is conducting business without a bond. The 30-day grace in P18 protects only 'an entity determined to be a successor employer', not another person acting on its behalf, so the agent owes $2,500. The other side would say an agent should not be penalized while the principal is shielded, but P18 limits the bar on assessment to the successor entity and does not say that no violation occurs.
#guard (civilPenaltyCents { judgments := [{ appealTimeExpired := true, daysSinceAppealTimeExpired := 31, unsatisfiedCents := 500000 }], conductsBusinessInState := true, isJudgmentDebtorItself := false, similarInOperationAndOwnership := true, receivedWrittenNotice := true, sameWorkConditionsSupervisors := true, daysSinceSuccessorNotice := 10, subjectIsAgentOfEmployer := true } == 250000)

end CaliforniaLaw.LAB.S238
