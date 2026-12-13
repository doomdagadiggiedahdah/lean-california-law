/-!
# Commercial Code § 2708

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Subject to subdivision (2) and to the provisions of this division with respect to proof of market price (Section 2723), the measure of damages for nonacceptance or repudiation by the buyer is the difference between the market price at the time and place for tender and the unpaid contract price together with any incidental damages provided in this division (Section 2710), but less expenses saved in consequence of the buyer’s breach.

**P02** (2) If the measure of damages provided in subdivision (1) is inadequate to put the seller in as good a position as performance would have done then the measure of damages is the profit (including reasonable overhead) which the seller would have made from full performance by the buyer, together with any incidental damages provided in this division (Section 2710), due allowance for costs reasonably incurred and due credit for payments or proceeds of resale.
-/

/-!
## Choices made where the text is open

- In subdivision (2), "due allowance for costs reasonably incurred" is read as adding costs to the profit, and "due credit for payments or proceeds of resale" as subtracting them. A court could read the allowance differently.
- If the market price is unproved under Section 2723 and subdivision (2) applies (measureInadequate), I still apply subdivision (2), because 2723 qualifies only subdivision (1). The header note says to return 0 when market price is unproved; a person should confirm which wins.
- Who decides "inadequate" in subdivision (2) is left to the court; the rule takes it as a given yes/no fact.
- Subdivision (1) says "difference" without direction; I use unpaid contract price minus market price, floored at zero, as the header says.
- Subdivision (2) with costs reasonably incurred: "due allowance for costs" could add the costs to the award or subtract them; sign not fixed by the words.
- Subdivision (2) when market price is unproved under Section 2723: header says unproved returns 0, but subdivision (2) does not depend on market price.
- Subdivision (2) with costs and credits together: the order of adding and subtracting (and where to floor at zero) is unclear.
-/

/-!
## Points a checker marked as unclear or missing

- when market price exceeds contract price, the difference is floored at 0 and incidental damages are still recovered. This is a fair reading of 'difference'.
- /UNCLEAR: when market price is not proved under 2723 and (2) does not apply, the code returns 0. The section only says (1) is 'subject to' 2723 and does not say damages are zero; incidental damages might still be recoverable.
-/

namespace CaliforniaLaw.COM.S2708

/-- Facts about a seller's damages for the buyer's nonacceptance or repudiation (COM 2708). All money in cents, for the whole sale. -/
structure Case where
  /-- Market price of the goods at the time and place for tender, in cents (P01). -/
  marketPrice : Nat := 0
  /-- Unpaid contract price, in cents (P01). -/
  unpaidContractPrice : Nat := 0
  /-- Incidental damages provided in Section 2710, in cents (P01, P02). -/
  incidentalDamages : Nat := 0
  /-- Expenses the seller saved because of the buyer's breach, in cents (P01). -/
  expensesSaved : Nat := 0
  /-- Market price is proved as Section 2723 requires (P01). -/
  marketPriceProvedUnder2723 : Bool := true
  /-- The measure in subdivision (1) is inadequate to put the seller in as good a position as performance would have; a yes/no question for the court (P02). -/
  measureInadequate : Bool := false
  /-- Profit including reasonable overhead the seller would have made from full performance, in cents (P02). -/
  lostProfitWithOverhead : Nat := 0
  /-- Costs reasonably incurred, to be allowed for, in cents (P02). -/
  costsReasonablyIncurred : Nat := 0
  /-- Payments received or resale proceeds, to be credited to the buyer, in cents (P02). -/
  paymentsOrResaleProceeds : Nat := 0
  deriving DecidableEq, Repr

/- "(1) ... the measure of damages for nonacceptance or repudiation by the buyer is the difference between
the market price at the time and place for tender and the unpaid contract price together with any incidental
damages ..., but less expenses saved in consequence of the buyer's breach."
Difference taken as unpaid contract price minus market price, floored at zero (per header note). -/
def damagesSub1 (c : Case) : Nat :=
  (c.unpaidContractPrice - c.marketPrice) + c.incidentalDamages - c.expensesSaved

/- "(2) ... the measure of damages is the profit (including reasonable overhead) which the seller would have
made from full performance by the buyer, together with any incidental damages ..., due allowance for costs
reasonably incurred and due credit for payments or proceeds of resale."
Reading: allowance for costs is ADDED, credit for payments is SUBTRACTED; result floored at zero. -/
def damagesSub2 (c : Case) : Nat :=
  c.lostProfitWithOverhead + c.incidentalDamages + c.costsReasonablyIncurred - c.paymentsOrResaleProceeds

/-- Seller's damages in cents: under subdivision (1) the difference between contract price and market price
(as a non-negative amount, zero if none) plus incidental damages minus expenses saved; if
`measureInadequate`, under subdivision (2) lost profit plus incidental damages, with allowance for costs and credit for payments/proceeds.
Does NOT cover the case where market price is unproved under Section 2723 (return 0), nor interest or fees. -/
/- "Subject to subdivision (2) and to the provisions of this division with respect to proof of market price
(Section 2723)": the 2723 proof limits subdivision (1) only, so when subdivision (2) applies it is used even if
the market price is unproved (see the open points above). -/
def sellerDamages (c : Case) : Nat :=
  if c.measureInadequate then damagesSub2 c
  else if c.marketPriceProvedUnder2723 then damagesSub1 c
  else 0

#guard sellerDamages { marketPrice := 800, unpaidContractPrice := 1000, incidentalDamages := 50, expensesSaved := 20 } = 230
#guard sellerDamages { marketPrice := 1000, unpaidContractPrice := 1000, incidentalDamages := 50, expensesSaved := 20 } = 30
#guard sellerDamages { marketPrice := 1200, unpaidContractPrice := 1000, incidentalDamages := 50, expensesSaved := 20 } = 30
#guard sellerDamages { marketPrice := 1200, unpaidContractPrice := 1000, incidentalDamages := 10, expensesSaved := 20 } = 0
#guard sellerDamages { marketPrice := 999, unpaidContractPrice := 1000 } = 1
#guard sellerDamages { marketPrice := 800, unpaidContractPrice := 1000, marketPriceProvedUnder2723 := false } = 0
#guard sellerDamages { measureInadequate := true, lostProfitWithOverhead := 500, incidentalDamages := 50, costsReasonablyIncurred := 30, paymentsOrResaleProceeds := 100 } = 480
#guard sellerDamages { measureInadequate := true, lostProfitWithOverhead := 100, paymentsOrResaleProceeds := 100 } = 0
#guard sellerDamages { measureInadequate := true, lostProfitWithOverhead := 100, paymentsOrResaleProceeds := 101 } = 0
#guard sellerDamages { measureInadequate := true, marketPriceProvedUnder2723 := false, lostProfitWithOverhead := 500 } = 500
#guard sellerDamages {} = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sub(1) basic (P01): 10000-7000=3000; +500 = 3500; -200 = 3300
#guard (sellerDamages {marketPrice := 7000, unpaidContractPrice := 10000, incidentalDamages := 500, expensesSaved := 200} == 3300)

-- sub(1) no incidental, no savings (P01): difference only
#guard (sellerDamages {marketPrice := 7000, unpaidContractPrice := 10000} == 3000)

-- sub(1) market equals contract (P01): no difference
#guard (sellerDamages {marketPrice := 10000, unpaidContractPrice := 10000} == 0)

-- sub(1) market equals contract, incidental (P01): 0 + 400
#guard (sellerDamages {marketPrice := 10000, unpaidContractPrice := 10000, incidentalDamages := 400} == 400)

-- sub(1) market one cent under contract (P01): difference 1
#guard (sellerDamages {marketPrice := 9999, unpaidContractPrice := 10000} == 1)

-- sub(1) market above contract, incidental (P01): difference counted as zero (header); 0+300-100 = 200
#guard (sellerDamages {marketPrice := 10001, unpaidContractPrice := 10000, incidentalDamages := 300, expensesSaved := 100} == 200)

-- sub(1) savings exceed everything (P01): 1000 - 2000 below zero, result 0
#guard (sellerDamages {marketPrice := 9000, unpaidContractPrice := 10000, expensesSaved := 2000} == 0)

-- sub(1) savings exactly equal (P01): 1000+500-1500 = 0
#guard (sellerDamages {marketPrice := 9000, unpaidContractPrice := 10000, incidentalDamages := 500, expensesSaved := 1500} == 0)

-- sub(1) savings one under (P01): 1000+500-1499 = 1
#guard (sellerDamages {marketPrice := 9000, unpaidContractPrice := 10000, incidentalDamages := 500, expensesSaved := 1499} == 1)

-- sub(1) market unproved (P01): header: unproved market price returns 0
#guard (sellerDamages {marketPrice := 7000, unpaidContractPrice := 10000, incidentalDamages := 500, marketPriceProvedUnder2723 := false} == 0)

-- sub(1) ignores lost profit when adequate (P01): measure (1) adequate, so (2) fields unused
#guard (sellerDamages {marketPrice := 7000, unpaidContractPrice := 10000, lostProfitWithOverhead := 9000, paymentsOrResaleProceeds := 100} == 3000)

-- sub(2) basic (P02): 4000+200-1000 = 3200
#guard (sellerDamages {measureInadequate := true, lostProfitWithOverhead := 4000, incidentalDamages := 200, paymentsOrResaleProceeds := 1000} == 3200)

-- sub(2) profit only (P02): lost profit
#guard (sellerDamages {measureInadequate := true, lostProfitWithOverhead := 4000} == 4000)

-- sub(2) profit plus incidental (P02): 4000+250
#guard (sellerDamages {measureInadequate := true, lostProfitWithOverhead := 4000, incidentalDamages := 250} == 4250)

-- sub(2) ignores market difference (P02): measure becomes the profit, not the market difference
#guard (sellerDamages {measureInadequate := true, marketPrice := 7000, unpaidContractPrice := 10000, lostProfitWithOverhead := 5000} == 5000)

-- sub(2) credit exceeds profit (P02): 1100-5000 below zero, result 0
#guard (sellerDamages {measureInadequate := true, lostProfitWithOverhead := 1000, incidentalDamages := 100, paymentsOrResaleProceeds := 5000} == 0)

-- sub(2) credit exactly equal (P02): 1100-1100 = 0
#guard (sellerDamages {measureInadequate := true, lostProfitWithOverhead := 1000, incidentalDamages := 100, paymentsOrResaleProceeds := 1100} == 0)

-- sub(2) credit one under (P02): 1100-1099 = 1
#guard (sellerDamages {measureInadequate := true, lostProfitWithOverhead := 1000, incidentalDamages := 100, paymentsOrResaleProceeds := 1099} == 1)

-- sub(2) expenses saved not deducted (P02): subdivision (2) does not deduct expenses saved
#guard (sellerDamages {measureInadequate := true, lostProfitWithOverhead := 4000, expensesSaved := 1000} == 4000)

-- nothing (P01): all zero
#guard (sellerDamages {} == 0)

end CaliforniaLaw.COM.S2708
