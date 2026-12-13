/-!
# Labor Code § 240

Status: **passed**

## The law

Stats. 2011, Ch. 655, Sec. 5 (AB 469, 2011-12 session). In force from 2012-01-01.

**P01** (a) If any employer has been convicted of a violation of any provision of this article, or if any judgment against an employer for nonpayment of wages remains unsatisfied for a period of 10 days after the time to appeal therefrom has expired, and no appeal therefrom is then pending, the Labor Commissioner may require the employer to deposit a bond in such sum as the Labor Commissioner may deem sufficient and adequate in the circumstances, to be approved by the Labor Commissioner.

**P02** The bond shall be payable to the Labor Commissioner and shall be conditioned that the employer shall, for a definite future period, not exceeding two years, pay the employees in accordance with the provisions of this article, and shall be further conditioned upon the
payment by the employer of any judgment which may be recovered against the employer pursuant to the provisions of this article.

**P03** (b) If an order to post a bond issued against an employer under this section remains unsatisfied for a period of 10 days after the time to appeal therefrom has expired, and no appeal from the order is then pending, the Labor Commissioner may require the employer to provide an accounting of assets of the employer, including a list of all bank accounts, accounts receivable, personal property, real property, automobiles or other vehicles, and any other assets, in a form and manner as prescribed by the Labor Commissioner.

**P04** An employer shall provide an amended accounting of assets, if ordered by the Labor Commissioner to do so.

**P05** If, within 10 days after a demand for an accounting of assets, made by certified or registered mail, the employer fails to provide an accounting, or if the employer fails to provide an amended
accounting after receiving a demand by the Labor Commissioner to do so, the Labor Commissioner may bring an action in the name and on behalf of the people of the State of California against such employer to compel the employer to furnish the accounting.

**P06** An employer who fails to provide an accounting as required by this subdivision shall be subject to a civil penalty not to exceed ten thousand dollars ($10,000).

**P07** (c) If, within 10 days after demand for the bond, which demand may be made by mail, the employer fails to deposit the bond, the Labor Commissioner may bring an action in the name and on behalf of the people of the State of California against the employer in a court of competent jurisdiction to compel the employer to furnish the bond or to cease doing business until the employer has done so.

**P08** The employer has the burden of proving either that the bond is unnecessary or that the amount demanded is excessive.

**P09** If the court finds that there is
just cause for requiring the bond, and that the bond is reasonably necessary or proper to secure prompt payment of the wages of the employees of the employer and the employer’s compliance with the provisions of this article, the court may enjoin the employer, whether an individual, partnership, corporation, company, trust, or association, and such other person or persons as may have been or may be concerned with or in any way participating in the failure to pay the wages resulting in the conviction or in the judgment, from doing business until the requirement is met, and make other and further orders appropriate to compel compliance with the requirement.
-/

/-!
## Choices made where the text is open

- In P05 and P07, "within 10 days after a demand ... fails" is read as: the Commissioner may sue once MORE than 10 days have passed (day 10 itself is still time to comply). In P01 and P03, "remains unsatisfied for a period of 10 days" is read as 10 or more days. Please confirm both boundaries.
- P06 penalty: "fails to provide an accounting as required by this subdivision" is read as the same failure that allows suit (certified or registered demand, more than 10 days, none provided). Is the penalty also owed on a failure to give an amended accounting, or when no mailed demand was made?
- P01: "and no appeal therefrom is then pending" is read as applying only to the judgment branch, not to conviction.
- The header has no field for whether the bond demand itself followed a valid bond order or the P01 conditions; maySueToCompel does not check that the Commissioner was entitled to demand the bond.
- Exactly 10 days after a bond or accounting demand without compliance: whether the employer has yet "failed within 10 days".
- Whether a suit to compel or the accounting penalty requires the bond/accounting to have been properly required first (P01/P03 grounds).
- Timing of when failure to provide an accounting triggers the P06 penalty (before or after the 10-day window).
-/

/-!
## Points a checker marked as unclear or missing

- 'within 10 days after a demand ... fails' is read as more than 10 days having passed (day 10 is still in time). This is a fair reading.
- maySueToCompel does not check that the bond or accounting demand was itself authorized (mayRequireBond / mayRequireAccounting). The text speaks only of 'a demand'.
- P05 has a second branch: failing to provide an AMENDED accounting after an LC demand. That branch carries neither the 10-day wait nor the certified/registered-mail requirement. The Case has no field for an amended-accounting demand, so an amended demand not sent by certified mail, or a suit within 10 days of an amended demand, cannot be expressed. The code would deny the suit in such cases.
- the P06 penalty is modeled only as failure after a certified-mail demand plus more than 10 days. Failing to provide an accounting the LC required under P03/P04 by other means cannot be expressed separately.
- the P02 bond conditions (term of at most 2 years) and the P08/P09 court findings are not modeled.
-/

namespace CaliforniaLaw.LAB.S240

/-- An employer and the Labor Commissioner's steps against it. -/
structure Case where
  /-- The employer has been convicted of a violation of a provision of this article (P01). -/
  convictedOfViolation : Bool := false
  /-- A judgment against the employer for nonpayment of wages exists and is unsatisfied (P01). -/
  unsatisfiedWageJudgment : Bool := false
  /-- Days the judgment has stayed unsatisfied counted from when the time to appeal expired (P01). -/
  daysJudgmentUnsatisfiedAfterAppealTime : Nat := 0
  /-- An appeal from the judgment is pending (P01). -/
  judgmentAppealPending : Bool := false
  /-- An order to post a bond has been issued against the employer (P03). -/
  bondOrderIssued : Bool := false
  /-- Days the bond order has stayed unsatisfied counted from when the time to appeal expired (P03). -/
  daysBondOrderUnsatisfiedAfterAppealTime : Nat := 0
  /-- An appeal from the bond order is pending (P03). -/
  bondOrderAppealPending : Bool := false
  /-- The Labor Commissioner demanded a bond (demand may be by mail) (P07). -/
  bondDemandMade : Bool := false
  /-- Days since the bond demand (P07). -/
  daysSinceBondDemand : Nat := 0
  /-- The employer deposited the bond (P07). -/
  bondDeposited : Bool := false
  /-- The Labor Commissioner demanded an accounting of assets or an amended accounting, by
      certified or registered mail (P03-P05). -/
  accountingDemandedByCertifiedOrRegisteredMail : Bool := false
  /-- Days since that demand (P05). -/
  daysSinceAccountingDemand : Nat := 0
  /-- The employer provided the demanded accounting (or amended accounting) (P03-P05). -/
  accountingProvided : Bool := false
  deriving DecidableEq, Repr

/-- True if the Labor Commissioner may require the employer to deposit a bond: a conviction, or a
    wage judgment unsatisfied 10 days after appeal time expired with no appeal pending (P01). It does
    NOT cover the amount (the Commissioner's discretion) or its term (at most two years, P02). -/
-- "If any employer has been convicted of a violation of any provision of this article, or if any
-- judgment against an employer for nonpayment of wages remains unsatisfied for a period of 10 days
-- after the time to appeal therefrom has expired, and no appeal therefrom is then pending, the
-- Labor Commissioner may require the employer to deposit a bond"
-- Reading: "and no appeal ... pending" attaches only to the judgment branch; a conviction alone suffices.
-- "for a period of 10 days": 10 or more days.
def mayRequireBond (c : Case) : Bool :=
  c.convictedOfViolation
    || (c.unsatisfiedWageJudgment && decide (c.daysJudgmentUnsatisfiedAfterAppealTime ≥ 10)
        && !c.judgmentAppealPending)

/-- True if the Labor Commissioner may require an accounting of assets: a bond order unsatisfied 10
    days after appeal time expired with no appeal pending (P03). -/
-- "If an order to post a bond issued against an employer under this section remains unsatisfied
-- for a period of 10 days after the time to appeal therefrom has expired, and no appeal from the
-- order is then pending, the Labor Commissioner may require the employer to provide an accounting
-- of assets"
def mayRequireAccounting (c : Case) : Bool :=
  c.bondOrderIssued && decide (c.daysBondOrderUnsatisfiedAfterAppealTime ≥ 10)
    && !c.bondOrderAppealPending

/-- True if the Labor Commissioner may bring a court action to compel the employer to furnish the
    accounting (mailed demand by certified or registered mail, none provided within 10 days, P05) or
    the bond (demand made, none deposited within 10 days, P07). Whether the court grants relief is NOT
    covered. -/
-- "If, within 10 days after a demand for an accounting of assets, made by certified or registered
-- mail, the employer fails to provide an accounting ... the Labor Commissioner may bring an action"
-- "If, within 10 days after demand for the bond, which demand may be made by mail, the employer
-- fails to deposit the bond, the Labor Commissioner may bring an action"
-- Reading: the employer can still comply on day 10, so failure means more than 10 days have passed.
def maySueToCompel (c : Case) : Bool :=
  (c.accountingDemandedByCertifiedOrRegisteredMail && decide (c.daysSinceAccountingDemand > 10)
      && !c.accountingProvided)
    || (c.bondDemandMade && decide (c.daysSinceBondDemand > 10) && !c.bondDeposited)

/-- Maximum civil penalty in cents for an employer that failed to provide a required accounting:
    1000000 ($10,000) if so, else 0 (P06). -/
-- "An employer who fails to provide an accounting as required by this subdivision shall be subject
-- to a civil penalty not to exceed ten thousand dollars ($10,000)."
-- Reading: failure means a certified/registered demand, more than 10 days, and no accounting.
def maxAccountingPenaltyCents (c : Case) : Nat :=
  if c.accountingDemandedByCertifiedOrRegisteredMail && decide (c.daysSinceAccountingDemand > 10)
      && !c.accountingProvided then 1000000 else 0

#guard mayRequireBond { convictedOfViolation := true }
#guard mayRequireBond { unsatisfiedWageJudgment := true, daysJudgmentUnsatisfiedAfterAppealTime := 10 }
#guard !(mayRequireBond { unsatisfiedWageJudgment := true, daysJudgmentUnsatisfiedAfterAppealTime := 9 })
#guard !(mayRequireBond { unsatisfiedWageJudgment := true, daysJudgmentUnsatisfiedAfterAppealTime := 30, judgmentAppealPending := true })
#guard !(mayRequireBond { daysJudgmentUnsatisfiedAfterAppealTime := 30 })
#guard mayRequireBond { convictedOfViolation := true, judgmentAppealPending := true }
#guard mayRequireAccounting { bondOrderIssued := true, daysBondOrderUnsatisfiedAfterAppealTime := 10 }
#guard !(mayRequireAccounting { bondOrderIssued := true, daysBondOrderUnsatisfiedAfterAppealTime := 9 })
#guard !(mayRequireAccounting { bondOrderIssued := true, daysBondOrderUnsatisfiedAfterAppealTime := 10, bondOrderAppealPending := true })
#guard !(mayRequireAccounting { daysBondOrderUnsatisfiedAfterAppealTime := 10 })
#guard maySueToCompel { accountingDemandedByCertifiedOrRegisteredMail := true, daysSinceAccountingDemand := 11 }
#guard !(maySueToCompel { accountingDemandedByCertifiedOrRegisteredMail := true, daysSinceAccountingDemand := 10 })
#guard !(maySueToCompel { accountingDemandedByCertifiedOrRegisteredMail := true, daysSinceAccountingDemand := 11, accountingProvided := true })
#guard !(maySueToCompel { daysSinceAccountingDemand := 11 })
#guard maySueToCompel { bondDemandMade := true, daysSinceBondDemand := 11 }
#guard !(maySueToCompel { bondDemandMade := true, daysSinceBondDemand := 10 })
#guard !(maySueToCompel { bondDemandMade := true, daysSinceBondDemand := 11, bondDeposited := true })
#guard maxAccountingPenaltyCents { accountingDemandedByCertifiedOrRegisteredMail := true, daysSinceAccountingDemand := 11 } == 1000000
#guard maxAccountingPenaltyCents { accountingDemandedByCertifiedOrRegisteredMail := true, daysSinceAccountingDemand := 11, accountingProvided := true } == 0
#guard maxAccountingPenaltyCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- convicted (P01): conviction suffices
#guard (mayRequireBond { convictedOfViolation := true } == true)

-- judgment 10 days (P01): unsatisfied for 10 days
#guard (mayRequireBond { unsatisfiedWageJudgment := true, daysJudgmentUnsatisfiedAfterAppealTime := 10 } == true)

-- judgment 9 days (P01): under 10 days
#guard (mayRequireBond { unsatisfiedWageJudgment := true, daysJudgmentUnsatisfiedAfterAppealTime := 9 } == false)

-- judgment 11 days (P01): over 10 days
#guard (mayRequireBond { unsatisfiedWageJudgment := true, daysJudgmentUnsatisfiedAfterAppealTime := 11 } == true)

-- judgment appeal pending (P01): appeal pending
#guard (mayRequireBond { unsatisfiedWageJudgment := true, daysJudgmentUnsatisfiedAfterAppealTime := 30, judgmentAppealPending := true } == false)

-- nothing (P01): no ground
#guard (mayRequireBond {} == false)

-- bond order 10 days (P03): unsatisfied 10 days
#guard (mayRequireAccounting { bondOrderIssued := true, daysBondOrderUnsatisfiedAfterAppealTime := 10 } == true)

-- bond order 9 days (P03): under 10 days
#guard (mayRequireAccounting { bondOrderIssued := true, daysBondOrderUnsatisfiedAfterAppealTime := 9 } == false)

-- bond order 11 days (P03): over 10
#guard (mayRequireAccounting { bondOrderIssued := true, daysBondOrderUnsatisfiedAfterAppealTime := 11 } == true)

-- bond order appeal pending (P03): appeal pending
#guard (mayRequireAccounting { bondOrderIssued := true, daysBondOrderUnsatisfiedAfterAppealTime := 20, bondOrderAppealPending := true } == false)

-- no bond order (P03): no order
#guard (mayRequireAccounting { bondOrderIssued := false, daysBondOrderUnsatisfiedAfterAppealTime := 20 } == false)

-- bond demand 11 days not deposited (P07): failed within 10 days
#guard (maySueToCompel { convictedOfViolation := true, bondDemandMade := true, daysSinceBondDemand := 11 } == true)

-- bond demand 9 days (P07): 10 days not yet passed
#guard (maySueToCompel { convictedOfViolation := true, bondDemandMade := true, daysSinceBondDemand := 9 } == false)

-- bond deposited (P07): bond deposited
#guard (maySueToCompel { convictedOfViolation := true, bondDemandMade := true, daysSinceBondDemand := 30, bondDeposited := true } == false)

-- accounting demand 11 days unanswered (P05): no accounting within 10 days
#guard (maySueToCompel { bondOrderIssued := true, daysBondOrderUnsatisfiedAfterAppealTime := 20, accountingDemandedByCertifiedOrRegisteredMail := true, daysSinceAccountingDemand := 11 } == true)

-- accounting demand 9 days (P05): 10 days not passed
#guard (maySueToCompel { bondOrderIssued := true, daysBondOrderUnsatisfiedAfterAppealTime := 20, accountingDemandedByCertifiedOrRegisteredMail := true, daysSinceAccountingDemand := 9 } == false)

-- accounting provided (P05): accounting given
#guard (maySueToCompel { bondOrderIssued := true, daysBondOrderUnsatisfiedAfterAppealTime := 20, accountingDemandedByCertifiedOrRegisteredMail := true, daysSinceAccountingDemand := 30, accountingProvided := true } == false)

-- no demands (P05 P07): no demand made
#guard (maySueToCompel { convictedOfViolation := true } == false)

-- penalty for failed accounting (P06): not to exceed $10,000
#guard (maxAccountingPenaltyCents { bondOrderIssued := true, daysBondOrderUnsatisfiedAfterAppealTime := 20, accountingDemandedByCertifiedOrRegisteredMail := true, daysSinceAccountingDemand := 30 } == 1000000)

-- no penalty if provided (P06): accounting provided
#guard (maxAccountingPenaltyCents { bondOrderIssued := true, daysBondOrderUnsatisfiedAfterAppealTime := 20, accountingDemandedByCertifiedOrRegisteredMail := true, daysSinceAccountingDemand := 30, accountingProvided := true } == 0)

-- no penalty without demand (P06): no accounting required
#guard (maxAccountingPenaltyCents {} == 0)

end CaliforniaLaw.LAB.S240
