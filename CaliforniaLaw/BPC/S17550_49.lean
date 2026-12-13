/-!
# Business and Professions Code § 17550.49

Status: **passed**

## The law

Stats. 1997, Ch. 790, Sec. 12 (SB 1348, 1997-98 session). In force from 1998-01-01.

**P01** If the Travel Consumer Restitution Corporation directs that payment be made from the restitution fund in any amount in response to a claim against a participant, the corporation shall inform the office of the Attorney General and shall maintain a record of all claims paid from the fund.

**P02** A list of those sellers of travel on whose account payment has been made from the fund shall be provided upon written request.

**P03** The corporation shall have the authority and discretion to determine whether or not to seek recovery from a seller of travel of any amounts paid from
the fund.

**P04** The corporation may seek that recovery by any lawful means, including, but not limited to, debt collection or civil litigation.

**P05** If the corporation seeks recovery, it shall be entitled to collect from any seller of travel against which action is taken all reasonable expenses incurred in taking the action, including attorney’s fees.

**P06** The corporation shall also be entitled to interest at the rate of 9 percent per year on the amount paid from the fund, together with all expenses and costs incurred by the corporation in connection with the claim.
-/

/-!
## Choices made where the text is open

- Interest in P06 is read as simple interest, running from payment to the computation date, and owed only if the corporation seeks recovery. The text does not say when interest starts or whether it is simple.
- P06 says "all expenses and costs ... in connection with the claim", which may overlap with the P05 action expenses; I follow the header and add otherClaimExpensesCents separately.
- P05 action expenses are counted only when action is taken against the seller; P06 expenses are counted whenever recovery is sought.
- The Attorney General notice, record-keeping and list-on-request duties (P01, P02) and the means of recovery (P04) are not modelled.
- Whether the reasonable action expenses (P05) can be collected when the corporation seeks recovery but has not taken action against the seller (actionTakenAgainstSeller false while reasonableActionExpensesCents is not zero): P05 says "against which action is taken".
- Whether interest is simple or compound and how a partial cent is rounded: the section just says "9 percent per year". The answers use the header's convention (simple interest, days/365, rounded down).
-/

/-!
## Points a checker marked as unclear or missing

- P06 gives a 9 percent annual rate but no day-count or rounding convention; the code's simple interest on days/365, rounded down to the cent, is a fair reading.
- P06's interest and claim expenses are tied to the corporation seeking recovery ("also" follows P05). The code pays them only when recovery is sought, which is a fair reading.
-/

namespace CaliforniaLaw.BPC.S17550_49

/-- Facts about recovery from a seller of travel after a restitution fund payment, under BPC 17550.49. -/
structure Case where
  /-- The Travel Consumer Restitution Corporation directed payment from the restitution fund on a claim against a participant, on account of this seller of travel (P01, P02). -/
  paymentDirected : Bool := false
  /-- Amount paid from the fund on the claim, in cents (P06). -/
  amountPaidCents : Nat := 0
  /-- The corporation chose to seek recovery from the seller of travel (P03). -/
  corporationSeeksRecovery : Bool := false
  /-- The corporation took action against the seller of travel to recover (P05). -/
  actionTakenAgainstSeller : Bool := false
  /-- Reasonable expenses the corporation incurred in taking the action, including attorney's fees, in cents (P05). -/
  reasonableActionExpensesCents : Nat := 0
  /-- Other expenses and costs the corporation incurred in connection with the claim, in cents; do not count anything already in reasonableActionExpensesCents (P06). -/
  otherClaimExpensesCents : Nat := 0
  /-- Whole days from payment from the fund to the date for which the amount is computed (P06). -/
  daysSincePayment : Nat := 0
  deriving DecidableEq, Repr

/-- Total in cents the corporation is entitled to collect from the seller: amount paid, plus simple interest at 9 percent per year (days/365, rounded down to a whole cent), plus reasonable action expenses and other claim expenses. 0 if no payment was directed, or the corporation does not seek recovery. Does NOT cover the record-keeping, Attorney General notice or list-on-request duties. -/
/- P03: "The corporation shall have the authority and discretion to determine whether or not to seek recovery from a seller of travel of any amounts paid from the fund."
   P05: "If the corporation seeks recovery, it shall be entitled to collect from any seller of travel against which action is taken all reasonable expenses incurred in taking the action, including attorney's fees."
   P06: "The corporation shall also be entitled to interest at the rate of 9 percent per year on the amount paid from the fund, together with all expenses and costs incurred by the corporation in connection with the claim."
   Plainest reading: simple interest, entitlement only when recovery is sought; action expenses only when action is taken. -/
def recoverableCents (c : Case) : Nat :=
  if c.paymentDirected && c.corporationSeeksRecovery then
    let interest := c.amountPaidCents * 9 * c.daysSincePayment / 36500
    let actionExp := if c.actionTakenAgainstSeller then c.reasonableActionExpensesCents else 0
    c.amountPaidCents + interest + actionExp + c.otherClaimExpensesCents
  else 0

#guard recoverableCents {} = 0
#guard recoverableCents { amountPaidCents := 100000, corporationSeeksRecovery := true } = 0
#guard recoverableCents { paymentDirected := true, amountPaidCents := 100000 } = 0
#guard recoverableCents { paymentDirected := true, corporationSeeksRecovery := true, amountPaidCents := 100000, daysSincePayment := 0 } = 100000
#guard recoverableCents { paymentDirected := true, corporationSeeksRecovery := true, amountPaidCents := 100000, daysSincePayment := 365 } = 109000
#guard recoverableCents { paymentDirected := true, corporationSeeksRecovery := true, amountPaidCents := 100000, daysSincePayment := 364 } = 108975
#guard recoverableCents { paymentDirected := true, corporationSeeksRecovery := true, amountPaidCents := 100000, daysSincePayment := 1 } = 100024
#guard recoverableCents { paymentDirected := true, corporationSeeksRecovery := true, amountPaidCents := 100000, reasonableActionExpensesCents := 5000 } = 100000
#guard recoverableCents { paymentDirected := true, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 100000, reasonableActionExpensesCents := 5000 } = 105000
#guard recoverableCents { paymentDirected := true, corporationSeeksRecovery := true, amountPaidCents := 100000, otherClaimExpensesCents := 700 } = 100700

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one year of interest (P03 P05 P06): 100000 + 9% of 100000 = 109000
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 100000, daysSincePayment := 365} == 109000)

-- zero days (P03 P06): no interest has accrued yet
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 100000, daysSincePayment := 0} == 100000)

-- one day (P06): 100000*9*1/36500 = 24.65, rounded down to 24
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 100000, daysSincePayment := 1} == 100024)

-- 364 days (P06): 100000*9*364/36500 = 8975.34, rounded down to 8975
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 100000, daysSincePayment := 364} == 108975)

-- 366 days (P06): 100000*9*366/36500 = 9024.66, rounded down to 9024
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 100000, daysSincePayment := 366} == 109024)

-- two years (P06): two years at 9 percent is 18000
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 100000, daysSincePayment := 730} == 118000)

-- no payment directed (P01 P03): nothing was paid from the fund, so there is nothing to recover
#guard (recoverableCents {paymentDirected := false, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 100000, daysSincePayment := 365, reasonableActionExpensesCents := 5000} == 0)

-- corporation does not seek recovery (P03 P05): whether to seek recovery is up to the corporation; if it doesn't, it collects nothing
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := false, amountPaidCents := 100000, daysSincePayment := 365, otherClaimExpensesCents := 2000} == 0)

-- with action and claim expenses (P05 P06): 109000 + 5000 action expenses incl. attorney's fees + 2000 claim costs
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 100000, daysSincePayment := 365, reasonableActionExpensesCents := 5000, otherClaimExpensesCents := 2000} == 116000)

-- 100 days on $100 (P06): 10000*9*100/36500 = 246.57, rounded down to 246
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 10000, daysSincePayment := 100} == 10246)

-- tiny amount rounds to zero interest (P06): 9% of 1 cent is 0.09, rounded down to 0
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 1, daysSincePayment := 365} == 1)

-- exact 10 days (P06): 36500*9*10/36500 = 90 exactly
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 36500, daysSincePayment := 10} == 36590)

-- expenses with no interest (P05 P06): 100 + 300 + 500
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := true, actionTakenAgainstSeller := true, amountPaidCents := 100, daysSincePayment := 0, reasonableActionExpensesCents := 300, otherClaimExpensesCents := 500} == 900)

-- not seeking, even with action expenses (P03 P05): the expenses are only collectable if the corporation seeks recovery
#guard (recoverableCents {paymentDirected := true, corporationSeeksRecovery := false, amountPaidCents := 5000, reasonableActionExpensesCents := 1000} == 0)

end CaliforniaLaw.BPC.S17550_49
