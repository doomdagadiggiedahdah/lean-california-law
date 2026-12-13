/-!
# Commercial Code § 6106.4

Status: **passed**

## The law

Stats. 1991, Ch. 111, Sec. 1.5 (SB 972, 1991-92 session). In force from 1991-07-15.

**P01** In any case where the notice of a bulk sale subject to Section 6106.2 states that claims may be filed with an escrow agent, the intended buyer shall deposit with the escrow agent the full amount of the purchase price or consideration.

**P02** If, at the time the bulk sale is otherwise ready to be consummated, the amount of cash deposited or agreed to be deposited at or prior to consummation in the escrow is insufficient to pay in full all of the claims filed with the escrow agent, the escrow agent shall do each of the following:

**P03** (a) (1) Delay the distribution of the consideration and the passing of legal title for a period of not less than 25 days nor more than 30 days from the date the notice required in paragraph (2) is mailed.

**P04** (2) Within five business days after the time the bulk sale would otherwise have been consummated, send a written notice to each claimant who has filed a claim stating the total consideration
deposited or agreed to be deposited in the escrow, the name of each claimant who filed a claim against the escrow and the amount of each claim, the amount proposed to be paid to each claimant, the new date scheduled for the passing of legal title pursuant to paragraph (1) and the date on or before which distribution will be made to claimants which shall not be more than five days after the new date specified for the passing of legal title.

**P05** (3) If no written objection to the distribution described in the notice required by paragraph (2) is received by the escrow agent prior to the new date specified in the notice for the passing of legal title, the escrow agent shall not be liable to any person to whom the notice required by paragraph (2) was sent for any good faith error that may have been committed in allocating and distributing the consideration as stated in the notice.

**P06** (b) Distribute the consideration in the following order of priorities:

**P07** (1) All obligations owing to the United States, to the extent given priority by federal law.

**P08** (2) Secured claims, including statutory and judicial liens, to the extent of the consideration fairly attributable to the value of the properties securing the claims and in accordance with the priorities provided by law.

**P09** A secured creditor shall participate in the distribution pursuant to this subdivision only if a release of lien is deposited by the secured creditor conditioned only upon receiving an amount equal to the distribution.

**P10** (3) Escrow and professional charges and brokers’ fees attributable directly to the sale.

**P11** (4) Wage claims given priority by Section 1205 of the Code of Civil Procedure.

**P12** (5) All other tax claims.

**P13** (6) All other unsecured claims pro rata, including any deficiency claims of partially secured creditors.

**P14** (c) To the extent that an obligation of the buyer to pay cash in the future is a part of the consideration and the cash consideration is not sufficient to pay all claims filed in full, apply all principal and interest received on the obligation to the payment of claims in accordance with subdivision (b) until they are paid in full before making any payment to the seller.

**P15** In that case, the notice sent pursuant to subdivision (a) shall state the amount, terms, and due dates of the obligation and the portion of the claims expected to be paid thereby.

**P16** No funds may be drawn from the escrow, prior to the actual closing and completion of the escrow, for the payment, in whole or in part, of any commission, fee, or other consideration as compensation for a service that is contingent upon the performance of any act, condition, or instruction set forth in the escrow.
-/

/-!
## Choices made where the text is open

- P01 and P02 are read as the two conditions for the delay duty: the notice names escrow, and cash is less than the filed claims. I treated "insufficient" as strictly less (equal cash is sufficient).
- The delay is counted from the mailing date of the P04 notice, which must be sent within five business days after the sale would otherwise have closed. The header has no facts for that date, so it is not modelled.
- Where the buyer owes future cash (P14), is that obligation counted in "cash deposited or agreed to be deposited"? I used the `cashDeposited` number as given.
-/

/-!
## Points a checker marked as unclear or missing

- the notice timing and content (P04, P15), the safe harbor (P05), the distribution priorities (P07-P13), the future-obligation application (P14), and the bar on drawing contingent fees early (P16) are not modeled.
-/

namespace CaliforniaLaw.COM.S6106_4

/-- Facts about an escrow for a bulk sale (COM 6106.4). -/
structure Case where
  /-- P01: the notice of the bulk sale (subject to Section 6106.2) states that claims may be filed with an escrow agent. -/
  noticeSaysClaimsToEscrow : Bool := false
  /-- P02: cash deposited or agreed to be deposited at or before consummation, in cents. -/
  cashDeposited : Nat := 0
  /-- P02: total of all claims filed with the escrow agent, in cents. -/
  claimsFiledTotal : Nat := 0
  /-- P14: part of the consideration is the buyer's obligation to pay cash in the future. -/
  hasFutureCashObligation : Bool := false
  deriving DecidableEq, Repr

-- Helper. "In any case where the notice of a bulk sale ... states that claims may be filed with an
-- escrow agent ..." and "If ... the amount of cash deposited or agreed to be deposited at or prior
-- to consummation in the escrow is insufficient to pay in full all of the claims filed"
-- The delay duty applies when both hold; cash equal to the claims is sufficient.
def delayApplies (c : Case) : Bool :=
  c.noticeSaysClaimsToEscrow && decide (c.cashDeposited < c.claimsFiledTotal)

/-- Fewest days the escrow agent must delay distribution and passing of legal title, counted from the day the P04 notice is mailed (P03). Returns 0 if the delay duty does not apply (notice does not name escrow, or cash is enough to pay all filed claims). Does NOT cover other duties (notice content, priorities). -/
-- "Delay the distribution of the consideration and the passing of legal title for a period of
-- not less than 25 days nor more than 30 days from the date the notice ... is mailed."
def minDelayDays (c : Case) : Nat :=
  if delayApplies c then 25 else 0

/-- Most days the escrow agent may delay distribution and passing of legal title, counted from the day the P04 notice is mailed (P03). Returns 0 if the delay duty does not apply (notice does not name escrow, or cash is enough to pay all filed claims). Does NOT cover other duties. -/
-- Same text: "not less than 25 days nor more than 30 days".
def maxDelayDays (c : Case) : Nat :=
  if delayApplies c then 30 else 0

#guard minDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 99, claimsFiledTotal := 100 } == 25
#guard minDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 100, claimsFiledTotal := 100 } == 0
#guard minDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 101, claimsFiledTotal := 100 } == 0
#guard minDelayDays { noticeSaysClaimsToEscrow := false, cashDeposited := 0, claimsFiledTotal := 100 } == 0
#guard maxDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 99, claimsFiledTotal := 100 } == 30
#guard maxDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 100, claimsFiledTotal := 100 } == 0
#guard maxDelayDays { noticeSaysClaimsToEscrow := false, cashDeposited := 0, claimsFiledTotal := 100 } == 0
#guard minDelayDays { noticeSaysClaimsToEscrow := true } == 0
#guard maxDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 0, claimsFiledTotal := 1, hasFutureCashObligation := true } == 30

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cash one cent short: min (P01 P02 P03): insufficient cash; delay not less than 25 days
#guard (minDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 99, claimsFiledTotal := 100 } == 25)

-- cash one cent short: max (P01 P02 P03): insufficient cash; delay not more than 30 days
#guard (maxDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 99, claimsFiledTotal := 100 } == 30)

-- cash exactly equals claims: min (P02): cash sufficient to pay all claims in full
#guard (minDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 100, claimsFiledTotal := 100 } == 0)

-- cash exactly equals claims: max (P02): cash sufficient to pay all claims in full
#guard (maxDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 100, claimsFiledTotal := 100 } == 0)

-- cash one cent over: min (P02): cash sufficient
#guard (minDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 101, claimsFiledTotal := 100 } == 0)

-- cash one cent over: max (P02): cash sufficient
#guard (maxDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 101, claimsFiledTotal := 100 } == 0)

-- notice does not name escrow: min (P01): section applies only when notice says claims may be filed with escrow
#guard (minDelayDays { noticeSaysClaimsToEscrow := false, cashDeposited := 0, claimsFiledTotal := 100 } == 0)

-- notice does not name escrow: max (P01): section applies only when notice names escrow
#guard (maxDelayDays { noticeSaysClaimsToEscrow := false, cashDeposited := 0, claimsFiledTotal := 100 } == 0)

-- no cash, one cent of claims: min (P02 P03): insufficient cash
#guard (minDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 0, claimsFiledTotal := 1 } == 25)

-- no cash, one cent of claims: max (P02 P03): insufficient cash
#guard (maxDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 0, claimsFiledTotal := 1 } == 30)

-- no claims, no cash (P02): zero cash pays zero claims in full
#guard (maxDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 0, claimsFiledTotal := 0 } == 0)

-- future obligation, cash short: min (P02 P03 P14): cash deposited still insufficient; delay applies
#guard (minDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 50000, claimsFiledTotal := 100000, hasFutureCashObligation := true } == 25)

-- future obligation, cash short: max (P02 P03 P14): cash deposited still insufficient; delay applies
#guard (maxDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 50000, claimsFiledTotal := 100000, hasFutureCashObligation := true } == 30)

-- future obligation, cash sufficient (P02 P14): cash pays all claims in full
#guard (minDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 100000, claimsFiledTotal := 100000, hasFutureCashObligation := true } == 0)

-- no escrow notice, cash short, future obligation (P01): section does not apply without escrow notice
#guard (minDelayDays { noticeSaysClaimsToEscrow := false, cashDeposited := 10, claimsFiledTotal := 100, hasFutureCashObligation := true } == 0)

-- large shortfall (P02 P03): period is fixed regardless of shortfall size
#guard (decide (maxDelayDays { noticeSaysClaimsToEscrow := true, cashDeposited := 1, claimsFiledTotal := 1000000 } = 30))

end CaliforniaLaw.COM.S6106_4
