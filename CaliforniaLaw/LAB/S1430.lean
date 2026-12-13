/-!
# Labor Code § 1430

Status: **passed**

## The law

Stats. 2022, Ch. 48, Sec. 63 (SB 189, 2021-22 session). In force from 2022-06-30.

**P01** The Division of Labor Standards Enforcement shall not register or renew the registration of an employer in any of the following circumstances:

**P02** (a) The employer has not fully satisfied any final judgment for unpaid wages due to an employee or former employee of a business for which the employer is required to register under this chapter.

**P03** (b) The employer has failed to remit the proper amount of contributions required by the Unemployment Insurance Code or the Employment Development Department has made an assessment for those unpaid contributions against the employer that has become final and the employer has not fully paid the amount of delinquency for those unpaid contributions.

**P04** (c) The employer has failed to remit the amount of Social Security and Medicare tax contributions required by the Federal Insurance Contributions Act (FICA) to the Internal Revenue Service and the employer has not fully paid the amount or delinquency for those unpaid contributions.

**P05** (d) The employer has not fully satisfied the terms of any administrative settlement pursuant to the Civil Rights Department processes or a final judicial decree agreed upon with an employee or former employee of a business for which the employer is required to register under this part for any final judgment for a violation of Section 12940 of the Government Code.

**P06** (e) The employer has not fully satisfied any final judgment for failing to secure valid workers’ compensation coverage as required by Section 3700.
-/

/-!
## Choices made where the text is open

- P03 (b): "failed to remit ... or [EDD] has made an assessment ... that has become final and the employer has not fully paid" can be read two ways: (failed OR final assessment) AND unpaid, or failed OR (final assessment AND unpaid). I chose the first, so a failure to remit that has since been fully paid does not block registration (matching (c)).
- P05 (d): the text is long and unclear about whether the settlement or decree must be tied to a final judgment under Government Code 12940; I used the single header flag.
- P04 (c): "the amount or delinquency" looks like a typo for "amount of delinquency"; I read it that way.
- (b) failed to remit UI contributions but delinquency fully paid and no final assessment: unclear whether "and the employer has not fully paid" qualifies only the assessment clause or both clauses.
-/

/-!
## Points a checker marked as unclear or missing

- P03 can be parsed as 'failed to remit' OR ('final EDD assessment' AND 'not fully paid'). That would make a failure to remit enough even if it was later paid. The code reads it as ('failed to remit' OR 'final assessment') AND 'not fully paid', which matches the parallel wording of (c). Both readings are plausible.
- in P05 the code treats any unsatisfied Civil Rights Department settlement or agreed decree tied to a Gov. Code 12940 judgment as a single fact. The garbled qualifier ('for any final judgment for a violation of Section 12940') isn't broken out.
-/

namespace CaliforniaLaw.LAB.S1430

/-- Facts about an employer applying to register or renew with the Division of Labor Standards Enforcement. -/
structure Case where
  /-- The employer has not fully satisfied a final judgment for unpaid wages due to an employee or former employee of a business it must register under this chapter (P02). -/
  unsatisfiedWageJudgment : Bool := false
  /-- The employer failed to remit the proper contributions required by the Unemployment Insurance Code (P03). -/
  failedToRemitUIContributions : Bool := false
  /-- The EDD made an assessment for unpaid contributions against the employer that has become final (P03). -/
  finalEDDAssessment : Bool := false
  /-- The employer has not fully paid the delinquency for those unpaid UI contributions (P03). -/
  uiDelinquencyUnpaid : Bool := false
  /-- The employer failed to remit FICA Social Security and Medicare contributions to the IRS (P04). -/
  failedToRemitFICA : Bool := false
  /-- The employer has not fully paid the FICA delinquency (P04). -/
  ficaDelinquencyUnpaid : Bool := false
  /-- The employer has not fully satisfied the terms of an administrative settlement (Civil Rights Department process) or final judicial decree agreed with an employee or former employee, for a final judgment for violation of Government Code 12940 (P05). -/
  unsatisfiedCivilRightsSettlementOrDecree : Bool := false
  /-- The employer has not fully satisfied a final judgment for failing to secure valid workers' compensation coverage under Section 3700 (P06). -/
  unsatisfiedWorkersCompJudgment : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the Division must refuse to register or renew the registration (any of (a)-(e) applies), else 0. Does NOT cover other grounds or the registration process. -/
-- P01: "shall not register or renew the registration of an employer in any of the following circumstances"
-- (a) unsatisfied final wage judgment.
-- (b) "failed to remit the proper amount of contributions ... or the [EDD] has made an assessment ...
--      that has become final and the employer has not fully paid the amount of delinquency"
--      Reading: (failed to remit OR final assessment) AND delinquency unpaid.
-- (c) failed to remit FICA "and the employer has not fully paid".
-- (d) unsatisfied settlement or decree; (e) unsatisfied workers' compensation judgment.
def mustRefuseRegistration (c : Case) : Nat :=
  if c.unsatisfiedWageJudgment
      || ((c.failedToRemitUIContributions || c.finalEDDAssessment) && c.uiDelinquencyUnpaid)
      || (c.failedToRemitFICA && c.ficaDelinquencyUnpaid)
      || c.unsatisfiedCivilRightsSettlementOrDecree
      || c.unsatisfiedWorkersCompJudgment then 1 else 0

#guard mustRefuseRegistration {} = 0
#guard mustRefuseRegistration { unsatisfiedWageJudgment := true } = 1
#guard mustRefuseRegistration { failedToRemitUIContributions := true, uiDelinquencyUnpaid := true } = 1
#guard mustRefuseRegistration { finalEDDAssessment := true, uiDelinquencyUnpaid := true } = 1
#guard mustRefuseRegistration { failedToRemitUIContributions := true } = 0
#guard mustRefuseRegistration { finalEDDAssessment := true } = 0
#guard mustRefuseRegistration { uiDelinquencyUnpaid := true } = 0
#guard mustRefuseRegistration { failedToRemitFICA := true, ficaDelinquencyUnpaid := true } = 1
#guard mustRefuseRegistration { failedToRemitFICA := true } = 0
#guard mustRefuseRegistration { ficaDelinquencyUnpaid := true } = 0
#guard mustRefuseRegistration { unsatisfiedCivilRightsSettlementOrDecree := true } = 1
#guard mustRefuseRegistration { unsatisfiedWorkersCompJudgment := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- clean employer (P01): none of (a)-(e) applies
#guard (mustRefuseRegistration {} == 0)

-- unpaid wage judgment (P01 P02): (a) unsatisfied final wage judgment
#guard (mustRefuseRegistration {unsatisfiedWageJudgment := true} == 1)

-- UI failed to remit and unpaid (P01 P03): (b) applies on either reading
#guard (mustRefuseRegistration {failedToRemitUIContributions := true, uiDelinquencyUnpaid := true} == 1)

-- final EDD assessment unpaid (P01 P03): (b) final assessment and not fully paid
#guard (mustRefuseRegistration {finalEDDAssessment := true, uiDelinquencyUnpaid := true} == 1)

-- final EDD assessment paid (P01 P03): assessment fully paid, no failure to remit
#guard (mustRefuseRegistration {finalEDDAssessment := true} == 0)

-- UI unpaid flag alone (P01 P03): no failure to remit and no final assessment
#guard (mustRefuseRegistration {uiDelinquencyUnpaid := true} == 0)

-- FICA failed and unpaid (P01 P04): (c) both conditions met
#guard (mustRefuseRegistration {failedToRemitFICA := true, ficaDelinquencyUnpaid := true} == 1)

-- FICA failed but paid (P01 P04): (c) requires also not fully paid
#guard (mustRefuseRegistration {failedToRemitFICA := true} == 0)

-- FICA unpaid flag alone (P01 P04): (c) requires failure to remit
#guard (mustRefuseRegistration {ficaDelinquencyUnpaid := true} == 0)

-- civil rights settlement unsatisfied (P01 P05): (d)
#guard (mustRefuseRegistration {unsatisfiedCivilRightsSettlementOrDecree := true} == 1)

-- workers comp judgment unsatisfied (P01 P06): (e)
#guard (mustRefuseRegistration {unsatisfiedWorkersCompJudgment := true} == 1)

-- several grounds at once (P01 P02 P06): result is 1, not a count
#guard (mustRefuseRegistration {unsatisfiedWageJudgment := true, unsatisfiedWorkersCompJudgment := true} == 1)

end CaliforniaLaw.LAB.S1430
