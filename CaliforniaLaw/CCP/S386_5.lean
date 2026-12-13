/-!
# Code of Civil Procedure § 386.5

Status: **passed**

## The law

Stats. 1953, Ch. 328. In force from between 1953-01-01 and 1955-01-01 (exact day not in files).

**P01** Where the only relief sought against one of the defendants is the payment of a stated amount of money alleged to be wrongfully withheld, such defendant may, upon affidavit that he is a mere stakeholder with no interest in the amount or any portion thereof and that conflicting demands have been made upon him for the amount by parties to the action, upon notice to such parties, apply to the court for an order discharging him from liability and dismissing him from the action on his depositing with the clerk of the court the amount in dispute and the court may, in its discretion, make such order.
-/

/-!
## Choices made where the text is open

- Does a deposit larger than the amount in dispute satisfy "depositing ... the amount in dispute"? Rule accepts deposit >= amount.
- Is a zero amount in dispute with a zero deposit enough? The rule treats it as met.
- The list of facts has no fact for whether the defendant applied to the court, or whether the affidavit is truthful. The rule assumes an application is made.
- Deposit larger than the amount in dispute: "depositing ... the amount in dispute" does not say whether depositing more qualifies.
-/

/-!
## Points a checker marked as unclear or missing

- the code counts a deposit greater than the amount in dispute. The text says 'depositing ... the amount in dispute'. Treating an over-deposit as compliant is a fair reading.
- the stakeholder affidavit has two parts ('no interest in the amount or any portion' AND that conflicting demands were made). The code splits them as affidavit plus the fact of conflicting demands, and does not check that the affidavit itself swears to the demands.
-/

namespace CaliforniaLaw.CCP.S386_5

/-- What the section lets happen on the stakeholder's application. -/
inductive Result where
  /-- The conditions are not met; the section gives no right to apply for discharge. -/
  | notAvailable
  /-- The conditions are met; the court may, in its discretion, discharge and dismiss the defendant. The court is not required to. -/
  | courtDiscretion
  deriving DecidableEq, Repr

/-- Facts about one defendant applying to be discharged as a stakeholder. -/
structure Case where
  /-- True if the only relief sought against this defendant is payment of a stated amount of money alleged to be wrongfully withheld (P01). -/
  onlyReliefIsStatedMoney : Bool := false
  /-- True if the defendant filed an affidavit that he is a mere stakeholder with no interest in the amount or any portion of it (P01). -/
  stakeholderAffidavit : Bool := false
  /-- True if conflicting demands for the amount have been made on the defendant by parties to the action (P01). -/
  conflictingDemandsByParties : Bool := false
  /-- True if notice of the application was given to those parties (P01). -/
  noticeGiven : Bool := false
  /-- Amount in dispute, in cents (P01). -/
  amountInDisputeCents : Nat := 0
  /-- Amount the defendant deposited with the clerk of the court, in cents (P01). -/
  depositedCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the defendant may be discharged from liability and dismissed from the action (P01).
    `courtDiscretion` when all conditions are met (including a deposit of the full amount in dispute); otherwise `notAvailable`.
    Does NOT cover costs or attorney fees. -/
-- "Where the only relief sought against one of the defendants is the payment of a stated amount
-- of money alleged to be wrongfully withheld, such defendant may, upon affidavit that he is a
-- mere stakeholder ... and that conflicting demands have been made upon him ..., upon notice to
-- such parties, apply to the court for an order discharging him ... on his depositing with the
-- clerk of the court the amount in dispute and the court may, in its discretion, make such order."
-- Reading: a deposit of at least the amount in dispute counts (an over-deposit is not excluded).
def dischargeResult (c : Case) : Result :=
  if c.onlyReliefIsStatedMoney && c.stakeholderAffidavit && c.conflictingDemandsByParties
      && c.noticeGiven && decide (c.amountInDisputeCents ≤ c.depositedCents) then
    Result.courtDiscretion
  else
    Result.notAvailable

def okCase : Case :=
  { onlyReliefIsStatedMoney := true, stakeholderAffidavit := true,
    conflictingDemandsByParties := true, noticeGiven := true,
    amountInDisputeCents := 10000, depositedCents := 10000 }

#guard dischargeResult okCase == Result.courtDiscretion
#guard dischargeResult {} == Result.notAvailable
#guard dischargeResult { okCase with depositedCents := 9999 } == Result.notAvailable
#guard dischargeResult { okCase with depositedCents := 10001 } == Result.courtDiscretion
#guard dischargeResult { okCase with onlyReliefIsStatedMoney := false } == Result.notAvailable
#guard dischargeResult { okCase with stakeholderAffidavit := false } == Result.notAvailable
#guard dischargeResult { okCase with conflictingDemandsByParties := false } == Result.notAvailable
#guard dischargeResult { okCase with noticeGiven := false } == Result.notAvailable
#guard dischargeResult { okCase with amountInDisputeCents := 0, depositedCents := 0 } == Result.courtDiscretion

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, exact deposit (P01): court may, in its discretion, make the order
#guard (dischargeResult {onlyReliefIsStatedMoney := true, stakeholderAffidavit := true, conflictingDemandsByParties := true, noticeGiven := true, amountInDisputeCents := 10000, depositedCents := 10000} == Result.courtDiscretion)

-- deposit one cent short (P01): must deposit the amount in dispute
#guard (dischargeResult {onlyReliefIsStatedMoney := true, stakeholderAffidavit := true, conflictingDemandsByParties := true, noticeGiven := true, amountInDisputeCents := 10000, depositedCents := 9999} == Result.notAvailable)

-- no deposit (P01): no deposit
#guard (dischargeResult {onlyReliefIsStatedMoney := true, stakeholderAffidavit := true, conflictingDemandsByParties := true, noticeGiven := true, amountInDisputeCents := 10000} == Result.notAvailable)

-- other relief sought (P01): money must be the only relief sought
#guard (dischargeResult {onlyReliefIsStatedMoney := false, stakeholderAffidavit := true, conflictingDemandsByParties := true, noticeGiven := true, amountInDisputeCents := 10000, depositedCents := 10000} == Result.notAvailable)

-- no affidavit (P01): affidavit required
#guard (dischargeResult {onlyReliefIsStatedMoney := true, conflictingDemandsByParties := true, noticeGiven := true, amountInDisputeCents := 10000, depositedCents := 10000} == Result.notAvailable)

-- no conflicting demands (P01): conflicting demands by parties required
#guard (dischargeResult {onlyReliefIsStatedMoney := true, stakeholderAffidavit := true, noticeGiven := true, amountInDisputeCents := 10000, depositedCents := 10000} == Result.notAvailable)

-- no notice (P01): notice to parties required
#guard (dischargeResult {onlyReliefIsStatedMoney := true, stakeholderAffidavit := true, conflictingDemandsByParties := true, amountInDisputeCents := 10000, depositedCents := 10000} == Result.notAvailable)

-- nothing (P01): no conditions met
#guard (dischargeResult {} == Result.notAvailable)

-- two conditions missing (P01): no conflicting demands, no notice
#guard (dischargeResult {onlyReliefIsStatedMoney := true, stakeholderAffidavit := true, amountInDisputeCents := 5000, depositedCents := 5000} == Result.notAvailable)

-- exact deposit, odd amount (P01): amount deposited equals amount in dispute
#guard (dischargeResult {onlyReliefIsStatedMoney := true, stakeholderAffidavit := true, conflictingDemandsByParties := true, noticeGiven := true, amountInDisputeCents := 123457, depositedCents := 123457} == Result.courtDiscretion)

-- never mandatory (P01): conditions met makes discharge available, at court's discretion
#guard (dischargeResult {onlyReliefIsStatedMoney := true, stakeholderAffidavit := true, conflictingDemandsByParties := true, noticeGiven := true, amountInDisputeCents := 10000, depositedCents := 10000} != Result.notAvailable)

-- deposit short with every other condition except notice (P01): two failures
#guard (dischargeResult {onlyReliefIsStatedMoney := true, stakeholderAffidavit := true, conflictingDemandsByParties := true, amountInDisputeCents := 10000, depositedCents := 1} == Result.notAvailable)

end CaliforniaLaw.CCP.S386_5
