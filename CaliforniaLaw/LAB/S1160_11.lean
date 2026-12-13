/-!
# Labor Code § 1160.11

Status: **passed**

## The law

Stats. 2023, Ch. 7, Sec. 15 (AB 113, 2023-24 session). In force from 2023-05-15.

**P01** (a) An employer who petitions for a writ of review of a final board order in the court of appeal or the California Supreme Court pursuant to Section 1160.8, or who otherwise appeals, petitions, or seeks to overturn or stay or modify any order of the board in which the board has ordered the payment of a monetary remedy shall first post a bond with the board in the amount of the entire economic value of the order as determined by the board as a condition to filing a petition for a writ of review or other court filing to ensure that employees receive the benefits of the order if the employer seeking review does not prevail.

**P02** The employer shall post the bond with the board within 30 days from the date of the issuance of the board’s order.

**P03** The court shall dismiss any petition for a writ of review or other
legal challenge where the petitioning employer did not timely comply with this section.

**P04** (b) The bond required under this section shall consist of an appeal bond issued by a licensed surety or a cash deposit with the board in the amount specified in subdivision (a) of this section.

**P05** The employer shall provide written notification to all of the parties of the posting of the bond and shall also provide notice to the court at the time of the filing of the petition for a writ of review or other court filing.

**P06** The bond shall be on the condition that, if the petition or other court filing is withdrawn, dismissed, or denied or if judgment is otherwise entered against the employer, the employer shall pay the amount owed pursuant to the board’s order, or the judgment of the court if in a different amount, unless the parties have executed a settlement agreement for payment of some other amount, in which case the employer shall pay the amount the employer is
obligated to pay under the terms of the settlement agreement.

**P07** If the employer fails to pay the amount owed within 10 days of finality of the review proceeding or the execution of a settlement agreement, a portion of the bond equal to the amount owed, or the entire bond if the amount owed exceeds the bond, is forfeited to the board for appropriate distribution.
-/

/-!
## Choices made where the text is open

- Must the bond equal the economic value exactly, or is a larger bond acceptable? I accepted any amount at or above the required amount.
- P01 says the bond must be posted "first", as a condition to filing, but P02 allows 30 days from issuance of the order. I used the 30-day limit only. Is a bond posted after the filing but within 30 days acceptable? I treated it as acceptable.
- Is day 30 (or day 10 for payment) inside "within 30 days" / "within 10 days"? I counted it as inside.
- Forfeiture: if the employer pays only part of the amount owed within 10 days, what is forfeited? The header has only one paid-after-days fact, so I treated payment as payment in full.
- The header has no fact for whether the amount owed was actually paid in full, or whether the employer did not prevail. Forfeiture is computed whenever no timely payment is recorded, even if no review was sought.
- A monetary order whose economic value the board determined as zero: whether a "bond" is required at all, and so whether dismissal can follow, is not settled.
- Forfeiture where the employer prevailed or no amount is owed (amount owed 0) is not addressed beyond the arithmetic.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats a bond larger than the economic value as compliant. That is a fair reading of 'in the amount of'.
- P01 requires the bond to be posted 'first', as a condition to filing. The facts do not say whether the petition was filed before the bond was posted, so a bond posted within 30 days but after filing cannot be told apart.
- P05 requires written notice to the parties and to the court. This is not modelled and has no effect on the dismissal answer.
- P07 forfeiture assumes any payment is a full payment. A partial payment within 10 days cannot be expressed.
-/

namespace CaliforniaLaw.LAB.S1160_11

/-- The kind of security the employer posted (P04). -/
inductive BondKind where
  /-- An appeal bond issued by a licensed surety. -/
  | suretyBond
  /-- A cash deposit with the board. -/
  | cashDeposit
  /-- Anything else, including a surety bond from an unlicensed surety. -/
  | other
  deriving DecidableEq, Repr

/-- An employer seeking court review of a board order (LAB 1160.11). Money in cents, time in days. -/
structure Case where
  /-- The employer petitions for a writ of review, appeals, or seeks to overturn, stay or modify a board order (P01). -/
  employerSeeksReview : Bool := false
  /-- The board order orders payment of a monetary remedy (P01). -/
  orderIsMonetary : Bool := false
  /-- The entire economic value of the order, as determined by the board, in cents (P01). -/
  economicValueCents : Nat := 0
  /-- Days from issuance of the board's order until the bond was posted with the board; none if never posted (P02). -/
  bondPostedAfterDays : Option Nat := none
  /-- The amount of the bond posted, in cents (P01, P04). -/
  bondAmountCents : Nat := 0
  /-- The kind of bond posted (P04). -/
  bondKind : BondKind := BondKind.other
  /-- The amount owed after the review proceeding or settlement, in cents: the board order amount, the court judgment if different, or the settlement amount (P06). -/
  amountOwedCents : Nat := 0
  /-- Days from finality of the review proceeding or execution of a settlement until the employer paid the amount owed; none if not paid (P07). -/
  paidAfterDays : Option Nat := none
  deriving DecidableEq, Repr

/-- The bond the employer must post, in cents: the economic value of the order if the employer seeks review of a monetary order, else 0 (P01). -/
-- P01: "An employer who petitions ... or who otherwise appeals, petitions, or seeks to overturn
-- or stay or modify any order of the board in which the board has ordered the payment of a
-- monetary remedy shall first post a bond with the board in the amount of the entire economic
-- value of the order as determined by the board"
def requiredBondCents (c : Case) : Nat :=
  if c.employerSeeksReview && c.orderIsMonetary then c.economicValueCents else 0

/-- Whether the court must dismiss the petition or challenge because the employer did not timely comply: a bond is required and no bond of the full required amount and a valid kind (surety bond or cash deposit) was posted within 30 days of issuance of the order (P01-P04). Does NOT cover the written-notice duty of P05. -/
-- P02: "The employer shall post the bond with the board within 30 days from the date of the
-- issuance of the board's order." P03: "The court shall dismiss any petition ... where the
-- petitioning employer did not timely comply with this section."
-- P04: "an appeal bond issued by a licensed surety or a cash deposit with the board in the
-- amount specified in subdivision (a)".
-- Reading: day 30 is still "within 30 days"; a bond larger than required counts as enough.
def bondValid (c : Case) : Bool :=
  match c.bondPostedAfterDays with
  | some d =>
    decide (d ≤ 30) && decide (requiredBondCents c ≤ c.bondAmountCents) &&
    (c.bondKind == BondKind.suretyBond || c.bondKind == BondKind.cashDeposit)
  | none => false

def mustDismiss (c : Case) : Bool :=
  (c.employerSeeksReview && c.orderIsMonetary) && !(bondValid c)

/-- Cents of the bond forfeited to the board: 0 if the amount owed was paid within 10 days of finality or settlement; otherwise the lesser of the amount owed and the bond posted (P07). Does NOT cover distribution of the forfeited amount. -/
-- P07: "If the employer fails to pay the amount owed within 10 days of finality ... a portion
-- of the bond equal to the amount owed, or the entire bond if the amount owed exceeds the
-- bond, is forfeited to the board"
-- Reading: payment on day 10 is within 10 days; the payment is taken to be the full amount.
def forfeitedCents (c : Case) : Nat :=
  match c.paidAfterDays with
  | some d =>
    if d ≤ 10 then 0 else Nat.min c.amountOwedCents c.bondAmountCents
  | none => Nat.min c.amountOwedCents c.bondAmountCents

def goodBond : Case :=
  { employerSeeksReview := true, orderIsMonetary := true, economicValueCents := 100000,
    bondPostedAfterDays := some 30, bondAmountCents := 100000, bondKind := BondKind.suretyBond }

#guard requiredBondCents goodBond = 100000
#guard requiredBondCents { goodBond with orderIsMonetary := false } = 0
#guard requiredBondCents { goodBond with employerSeeksReview := false } = 0
#guard mustDismiss goodBond = false
#guard mustDismiss { goodBond with bondPostedAfterDays := some 31 } = true
#guard mustDismiss { goodBond with bondPostedAfterDays := some 0 } = false
#guard mustDismiss { goodBond with bondPostedAfterDays := none } = true
#guard mustDismiss { goodBond with bondAmountCents := 99999 } = true
#guard mustDismiss { goodBond with bondAmountCents := 100001 } = false
#guard mustDismiss { goodBond with bondKind := BondKind.cashDeposit } = false
#guard mustDismiss { goodBond with bondKind := BondKind.other } = true
#guard mustDismiss { goodBond with orderIsMonetary := false, bondPostedAfterDays := none } = false
#guard forfeitedCents { amountOwedCents := 500, bondAmountCents := 1000, paidAfterDays := some 10 } = 0
#guard forfeitedCents { amountOwedCents := 500, bondAmountCents := 1000, paidAfterDays := some 11 } = 500
#guard forfeitedCents { amountOwedCents := 1500, bondAmountCents := 1000, paidAfterDays := none } = 1000
#guard forfeitedCents { amountOwedCents := 1000, bondAmountCents := 1000, paidAfterDays := none } = 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- bond for monetary order under review (P01): bond equals entire economic value of the order
#guard (requiredBondCents {employerSeeksReview := true, orderIsMonetary := true, economicValueCents := 500000} == 500000)

-- no bond for non-monetary order (P01): only orders of monetary remedy
#guard (requiredBondCents {employerSeeksReview := true, economicValueCents := 500000} == 0)

-- no bond if no review sought (P01): duty arises on seeking review
#guard (requiredBondCents {orderIsMonetary := true, economicValueCents := 500000} == 0)

-- surety bond full amount on day 30 (P02 P03 P04): posted within 30 days
#guard (mustDismiss {employerSeeksReview := true, orderIsMonetary := true, economicValueCents := 100000, bondPostedAfterDays := some 30, bondAmountCents := 100000, bondKind := BondKind.suretyBond} == false)

-- bond posted day 31 (P02 P03): late: not within 30 days
#guard (mustDismiss {employerSeeksReview := true, orderIsMonetary := true, economicValueCents := 100000, bondPostedAfterDays := some 31, bondAmountCents := 100000, bondKind := BondKind.suretyBond} == true)

-- cash deposit day 29 (P02 P04): cash deposit is a valid bond, timely
#guard (mustDismiss {employerSeeksReview := true, orderIsMonetary := true, economicValueCents := 100000, bondPostedAfterDays := some 29, bondAmountCents := 100000, bondKind := BondKind.cashDeposit} == false)

-- never posted (P01 P03): no bond posted
#guard (mustDismiss {employerSeeksReview := true, orderIsMonetary := true, economicValueCents := 100000} == true)

-- bond one cent short (P01 P03): must be the entire economic value
#guard (mustDismiss {employerSeeksReview := true, orderIsMonetary := true, economicValueCents := 100000, bondPostedAfterDays := some 10, bondAmountCents := 99999, bondKind := BondKind.suretyBond} == true)

-- bond one cent over (P01 P03): at least the full amount
#guard (mustDismiss {employerSeeksReview := true, orderIsMonetary := true, economicValueCents := 100000, bondPostedAfterDays := some 10, bondAmountCents := 100001, bondKind := BondKind.suretyBond} == false)

-- other kind of security (P04): must be licensed surety bond or cash deposit
#guard (mustDismiss {employerSeeksReview := true, orderIsMonetary := true, economicValueCents := 100000, bondPostedAfterDays := some 10, bondAmountCents := 100000, bondKind := BondKind.other} == true)

-- non-monetary order, no bond (P01 P03): no bond required
#guard (mustDismiss {employerSeeksReview := true, economicValueCents := 100000} == false)

-- unpaid, owed less than bond (P07): portion equal to amount owed
#guard (forfeitedCents {bondAmountCents := 100000, amountOwedCents := 50000} == 50000)

-- unpaid, owed more than bond (P07): entire bond if amount owed exceeds bond
#guard (forfeitedCents {bondAmountCents := 100000, amountOwedCents := 150000} == 100000)

-- unpaid, owed equals bond (P07): portion equal to amount owed = whole bond
#guard (forfeitedCents {bondAmountCents := 100000, amountOwedCents := 100000} == 100000)

-- paid on day 10 (P07): paid within 10 days
#guard (forfeitedCents {bondAmountCents := 100000, amountOwedCents := 50000, paidAfterDays := some 10} == 0)

-- paid on day 9 (P07): paid within 10 days
#guard (forfeitedCents {bondAmountCents := 100000, amountOwedCents := 50000, paidAfterDays := some 9} == 0)

-- paid on day 11 (P07): failed to pay within 10 days
#guard (forfeitedCents {bondAmountCents := 100000, amountOwedCents := 50000, paidAfterDays := some 11} == 50000)

end CaliforniaLaw.LAB.S1160_11
