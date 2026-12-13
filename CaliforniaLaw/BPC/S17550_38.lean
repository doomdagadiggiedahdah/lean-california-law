/-!
# Business and Professions Code § 17550.38

Status: **passed**

## The law

Stats. 2006, Ch. 628, Sec. 10 (SB 263, 2005-06 session). In force from 2007-01-01.

**P01** (a) It is the purpose of the Travel Consumer Restitution Corporation to provide restitution to a person aggrieved, subject to the limitations set forth in this article.

**P02** The restitution is secondary only to any relief, compensation, or reimbursement to which a person aggrieved may be entitled under any of the following:

**P03** (1) A Consumer Protection Deposit Plan, as described in subdivision (b) of Section 17550.16.

**P04** (2) A Consumer Protection Escrow Plan, as described in subdivision (c) of Section 17550.16.

**P05** (3) Travel insurance.
(4) The successful assertion by the person aggrieved of that person’s rights under Section 1747.50 or 1747.90 of the Civil Code or under Section 226.12 or 226.13 of Title 12 of the Code of Federal Regulations.

**P06** (b) Nothing in this section shall be construed to require a person aggrieved to bring a civil action to obtain any relief, compensation, or reimbursement or to file a crime report with law enforcement in order to obtain payment from the restitution fund.

**P07** (c) The restitution shall be paid from the Travel Consumer Restitution Fund established by the Travel Consumer Restitution Corporation.

**P08** (d) The Travel Consumer Restitution Corporation may request legal counsel, representation, and advice from the office of the Attorney General.
-/

/-!
## Choices made where the text is open

- "Secondary only to any relief ... to which a person aggrieved may be entitled": I subtract the full amount of the four sources from the loss. Does "entitled to" mean amounts actually recoverable, and how are overlaps between sources handled? The header gives one amount per source, so I just add them.
- "Subject to the limitations set forth in this article": those limits are not in this section and are not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P01 makes restitution 'subject to the limitations set forth in this article'. Those limits are outside this section and are not modelled.
-/

namespace CaliforniaLaw.BPC.S17550_38

/-- Facts about a person aggrieved seeking restitution from the Travel Consumer Restitution Fund (BPC 17550.38). All amounts in cents. -/
structure Case where
  /-- Amount of the person's loss otherwise eligible for restitution under the article, in cents (P01). -/
  eligibleLossCents : Nat := 0
  /-- Relief received or entitled to under a Consumer Protection Deposit Plan, in cents (P03). -/
  depositPlanReliefCents : Nat := 0
  /-- Relief received or entitled to under a Consumer Protection Escrow Plan, in cents (P04). -/
  escrowPlanReliefCents : Nat := 0
  /-- Relief under travel insurance, in cents (P05). -/
  travelInsuranceReliefCents : Nat := 0
  /-- Relief from successfully asserting rights under Civil Code 1747.50 or 1747.90 or 12 CFR 226.12 or 226.13, in cents (P05). -/
  cardRightsReliefCents : Nat := 0
  /-- The person has brought a civil action or filed a crime report; not required (P06). -/
  filedCivilActionOrReport : Bool := false
  deriving DecidableEq, Repr

/-- Cents of the eligible loss still left for restitution after the four prior sources (P02-P05): loss minus their sum, not below zero. Bringing a civil action or crime report is not required (P06).
Does NOT cover other limits in the article or the fund's availability. -/
-- Law (P01-P02): "to provide restitution to a person aggrieved ... The restitution is secondary only to any relief,
-- compensation, or reimbursement to which a person aggrieved may be entitled under ... (1) deposit plan (2) escrow plan
-- (3) travel insurance (4) ... Section 1747.50 or 1747.90 ... or Section 226.12 or 226.13".
-- Law (P06): "Nothing in this section shall be construed to require a person aggrieved to bring a civil action ...
-- or to file a crime report" -- so filedCivilActionOrReport deliberately does not affect the result.
def restitutionRemainingCents (c : Case) : Nat :=
  c.eligibleLossCents -
    (c.depositPlanReliefCents + c.escrowPlanReliefCents +
      c.travelInsuranceReliefCents + c.cardRightsReliefCents)

#guard restitutionRemainingCents {} = 0
#guard restitutionRemainingCents { eligibleLossCents := 1000 } = 1000
#guard restitutionRemainingCents { eligibleLossCents := 1000, depositPlanReliefCents := 400 } = 600
#guard restitutionRemainingCents { eligibleLossCents := 1000, escrowPlanReliefCents := 400 } = 600
#guard restitutionRemainingCents { eligibleLossCents := 1000, travelInsuranceReliefCents := 400 } = 600
#guard restitutionRemainingCents { eligibleLossCents := 1000, cardRightsReliefCents := 400 } = 600
#guard restitutionRemainingCents { eligibleLossCents := 1000, depositPlanReliefCents := 250, escrowPlanReliefCents := 250, travelInsuranceReliefCents := 250, cardRightsReliefCents := 250 } = 0
#guard restitutionRemainingCents { eligibleLossCents := 1000, depositPlanReliefCents := 1001 } = 0
#guard restitutionRemainingCents { eligibleLossCents := 1000, depositPlanReliefCents := 999 } = 1
#guard restitutionRemainingCents { eligibleLossCents := 1000, filedCivilActionOrReport := true } = 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no prior relief (P01 P02): nothing to be secondary to
#guard (restitutionRemainingCents {eligibleLossCents := 100000} == 100000)

-- deposit plan relief (P03): 100000 - 30000
#guard (restitutionRemainingCents {eligibleLossCents := 100000, depositPlanReliefCents := 30000} == 70000)

-- escrow plan relief (P04): 100000 - 20000
#guard (restitutionRemainingCents {eligibleLossCents := 100000, escrowPlanReliefCents := 20000} == 80000)

-- travel insurance (P05): 100000 - 10000
#guard (restitutionRemainingCents {eligibleLossCents := 100000, travelInsuranceReliefCents := 10000} == 90000)

-- card rights relief (P05): 100000 - 5000
#guard (restitutionRemainingCents {eligibleLossCents := 100000, cardRightsReliefCents := 5000} == 95000)

-- all four sources (P02-P05): 100000 - 65000
#guard (restitutionRemainingCents {eligibleLossCents := 100000, depositPlanReliefCents := 30000, escrowPlanReliefCents := 20000, travelInsuranceReliefCents := 10000, cardRightsReliefCents := 5000} == 35000)

-- sources equal loss (P02-P05): fully covered
#guard (restitutionRemainingCents {eligibleLossCents := 100000, depositPlanReliefCents := 60000, travelInsuranceReliefCents := 40000} == 0)

-- sources one cent under loss (P02-P05): 100000 - 99999
#guard (restitutionRemainingCents {eligibleLossCents := 100000, depositPlanReliefCents := 60000, travelInsuranceReliefCents := 39999} == 1)

-- sources exceed loss (P02-P05): not below zero
#guard (restitutionRemainingCents {eligibleLossCents := 100000, escrowPlanReliefCents := 80000, cardRightsReliefCents := 30000} == 0)

-- no civil action or report (P06): not required
#guard (restitutionRemainingCents {eligibleLossCents := 100000, filedCivilActionOrReport := false} == 100000)

-- with civil action filed (P06): filing makes no difference
#guard (restitutionRemainingCents {eligibleLossCents := 100000, depositPlanReliefCents := 30000, filedCivilActionOrReport := true} == 70000)

-- zero loss (P01): nothing eligible
#guard (restitutionRemainingCents {eligibleLossCents := 0, travelInsuranceReliefCents := 5000} == 0)

end CaliforniaLaw.BPC.S17550_38
