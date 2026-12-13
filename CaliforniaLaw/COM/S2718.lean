/-!
# Commercial Code § 2718

Status: **passed**

## The law

Stats. 1988, Ch. 1368, Sec. 10. In force from 1990-01-01.

**P01** (1) Damages for breach by either party may be liquidated in the agreement subject to and in compliance with Section 1671 of the Civil Code.

**P02** If the agreement provides for liquidation of damages, and such provision does not comply with Section 1671 of the Civil Code, remedy may be had as provided in this division.

**P03** (2) Where the seller justifiably withholds delivery of goods because of the buyer’s breach, the buyer is entitled to restitution of any amount by which the sum of his or her payments exceeds:

**P04** (a) The amount to which the seller is entitled by virtue of terms liquidating the seller’s damages in accordance with subdivision (1), or

**P05** (b) In the absence of such terms, 20 percent of the value of the total performance for which the buyer is obligated under the contract or five hundred dollars ($500), whichever is smaller.

**P06** (3) The buyer’s right to
restitution under subdivision (2) is subject to offset to the extent that the seller establishes:

**P07** (a) A right to recover damages under the provisions of this chapter other than subdivision (1), and

**P08** (b) The amount or value of any benefits received by the buyer directly or indirectly by reason of the contract.

**P09** (4) Where a seller has received payment in goods their reasonable value or the proceeds of their resale shall be treated as payments for the purposes of subdivision (2); but if the seller has notice of the buyer’s breach before reselling goods received in part performance, his or her resale is subject to the conditions laid down in this division on resale by an aggrieved seller (Section 2706).
-/

/-!
## Choices made where the text is open

- P02: if a liquidation term fails Civil Code 1671, it says "remedy may be had as provided in this division". It is read as: the term is ignored and the 20 percent / $500 default of P05 applies. A person should confirm.
- 20 percent of total performance value is rounded down to a whole cent; the law does not say how to round.
- The offsets in P07 and P08 are added together and both subtracted ("and"); the seller bears the burden of establishing them, which is outside the model.
- P09: the second half (resale subject to Section 2706 when the seller had notice of breach) is not modelled, as the header says.
- The restitution is computed only when the seller justifiably withholds; whether a seller who delivers part is covered is not decided here.
- Whether the $500 limit applies where the liquidation term is valid is read as no (the limit is only "in the absence of such terms").
- How to round 20 percent of a total performance value that is not a multiple of 5 cents.
-/

/-!
## Points a checker marked as unclear or missing

- 20 percent of total performance value is rounded down to a whole cent; the section gives no rounding rule.
- P07 and P08 are joined by 'and'. The code subtracts both offsets, each to the extent established. That is a fair reading.
- the P09 condition that a resale after notice of breach is subject to Section 2706 is not modelled; goodsPaymentValue takes whichever figure (value or resale proceeds) the user supplies, and nothing checks whether the resale met 2706.
- P01/P02 (a non-compliant liquidation clause means remedies under the division) is covered only by the single hasValidLiquidationTerm flag.
-/

namespace CaliforniaLaw.COM.S2718

/-- Facts about a buyer's restitution claim after the seller withholds delivery (COM 2718). All money is in cents. -/
structure Case where
  /-- The seller justifiably withholds delivery of goods because of the buyer's breach (P03). -/
  sellerJustifiablyWithholds : Bool := false
  /-- Cash and other money payments the buyer made, in cents (P03). -/
  cashPaid : Nat := 0
  /-- Reasonable value, in cents, of goods the seller received as payment, or the proceeds of their resale (P09). Count the resale proceeds in place of value when the seller resold. -/
  goodsPaymentValue : Nat := 0
  /-- The agreement has a liquidated-damages term that complies with Civil Code Section 1671 (P01, P04). One yes/no. -/
  hasValidLiquidationTerm : Bool := false
  /-- Amount in cents the seller is entitled to under that valid liquidation term (P04). Ignored if there is no valid term. -/
  liquidatedAmount : Nat := 0
  /-- Value in cents of the total performance the buyer is obligated to make under the contract (P05). -/
  totalPerformanceValue : Nat := 0
  /-- Damages in cents the seller establishes a right to recover under this chapter other than subdivision (1) (P07). -/
  sellerOffsetDamages : Nat := 0
  /-- Amount or value in cents of benefits the buyer received directly or indirectly by reason of the contract, as established by the seller (P08). -/
  buyerBenefits : Nat := 0
  deriving DecidableEq, Repr

-- P09: "Where a seller has received payment in goods their reasonable value or the proceeds of
-- their resale shall be treated as payments for the purposes of subdivision (2)".
def totalPayments (c : Case) : Nat := c.cashPaid + c.goodsPaymentValue

-- P05: "In the absence of such terms, 20 percent of the value of the total performance for which
-- the buyer is obligated under the contract or five hundred dollars ($500), whichever is smaller."
-- 20 percent is rounded down to a whole cent.
def defaultEntitlement (c : Case) : Nat := Nat.min (c.totalPerformanceValue * 20 / 100) 50000

-- P04: "(a) The amount to which the seller is entitled by virtue of terms liquidating the seller's
-- damages in accordance with subdivision (1), or (b) In the absence of such terms, ..."
def sellerEntitlement (c : Case) : Nat :=
  if c.hasValidLiquidationTerm then c.liquidatedAmount else defaultEntitlement c

-- P06-P08: "subject to offset to the extent that the seller establishes: (a) A right to recover
-- damages ... and (b) The amount or value of any benefits received by the buyer". The "and" is
-- read as both offsets applying together.
def offsets (c : Case) : Nat := c.sellerOffsetDamages + c.buyerBenefits

/-- Cents of restitution the buyer is entitled to: total payments (cash plus goods value) minus the seller's entitlement (the valid liquidated amount, or else the smaller of 20 percent of total performance value and 50000 cents), then reduced by the offsets; never below 0. It is 0 if the seller did not justifiably withhold. Does NOT cover the seller's resale conditions under Section 2706. -/
-- "Where the seller justifiably withholds delivery of goods because of the buyer's breach, the
-- buyer is entitled to restitution of any amount by which the sum of his or her payments exceeds"
-- the seller's entitlement; "The buyer's right to restitution ... is subject to offset".
def restitutionCents (c : Case) : Nat :=
  if c.sellerJustifiablyWithholds then
    totalPayments c - sellerEntitlement c - offsets c
  else 0

def base : Case :=
  { sellerJustifiablyWithholds := true, cashPaid := 100000, totalPerformanceValue := 1000000 }

#guard restitutionCents { base with sellerJustifiablyWithholds := false } = 0
#guard restitutionCents base = 50000
#guard restitutionCents { base with totalPerformanceValue := 100000 } = 80000
#guard restitutionCents { base with cashPaid := 50000 } = 0
#guard restitutionCents { base with cashPaid := 50001 } = 1
#guard restitutionCents { base with cashPaid := 49999 } = 0
#guard restitutionCents { base with totalPerformanceValue := 250000, cashPaid := 50000 } = 0
#guard restitutionCents { base with totalPerformanceValue := 249999, cashPaid := 50000 } = 1
#guard restitutionCents { base with hasValidLiquidationTerm := true, liquidatedAmount := 30000 } = 70000
#guard restitutionCents { base with liquidatedAmount := 30000 } = 50000
#guard restitutionCents { base with sellerOffsetDamages := 10000, buyerBenefits := 5000 } = 35000
#guard restitutionCents { base with sellerOffsetDamages := 50000 } = 0
#guard restitutionCents { base with cashPaid := 40000, goodsPaymentValue := 20000 } = 10000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- seller not justifiably withholding (P03): subdivision (2) only applies where seller justifiably withholds
#guard (restitutionCents {sellerJustifiablyWithholds := false, cashPaid := 100000, totalPerformanceValue := 1000000} == 0)

-- 20 percent smaller than $500 (P03 P05): 20% of 100000 = 20000 < 50000; 50000-20000
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 50000, totalPerformanceValue := 100000} == 30000)

-- 20 percent exactly $500 (P03 P05): 20% of 250000 = 50000; 80000-50000
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 80000, totalPerformanceValue := 250000} == 30000)

-- 20 percent one cent over $500 (P03 P05): 20% = 50001, smaller is 50000
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 80000, totalPerformanceValue := 250005} == 30000)

-- 20 percent one cent under $500 (P03 P05): 20% = 49999 smaller; 80000-49999
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 80000, totalPerformanceValue := 249995} == 30001)

-- large contract, $500 cap (P03 P05): 20% = 200000, $500 smaller
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 80000, totalPerformanceValue := 1000000} == 30000)

-- valid liquidation term used (P01 P04): 80000-10000 liquidated amount
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 80000, hasValidLiquidationTerm := true, liquidatedAmount := 10000, totalPerformanceValue := 1000000} == 70000)

-- valid liquidation term above $500 (P01 P04): liquidated term governs, not the $500 figure: 80000-60000
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 80000, hasValidLiquidationTerm := true, liquidatedAmount := 60000, totalPerformanceValue := 1000000} == 20000)

-- invalid liquidation term ignored (P02 P05): no valid term so 20%/$500 rule: 80000-50000
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 80000, hasValidLiquidationTerm := false, liquidatedAmount := 10000, totalPerformanceValue := 1000000} == 30000)

-- payments below entitlement (P03 P05): payments do not exceed 50000
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 10000, totalPerformanceValue := 1000000} == 0)

-- payments equal entitlement (P03 P05): no excess
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 50000, totalPerformanceValue := 1000000} == 0)

-- payments one cent over entitlement (P03 P05): excess of 1
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 50001, totalPerformanceValue := 1000000} == 1)

-- goods payment counted (P03 P09): payments 80000 - 50000
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 30000, goodsPaymentValue := 50000, totalPerformanceValue := 1000000} == 30000)

-- seller damages offset (P06 P07): 30000-10000
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 80000, totalPerformanceValue := 1000000, sellerOffsetDamages := 10000} == 20000)

-- both offsets (P06 P07 P08): 30000-10000-5000
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 80000, totalPerformanceValue := 1000000, sellerOffsetDamages := 10000, buyerBenefits := 5000} == 15000)

-- benefits offset only (P06 P08): 30000-30000
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 80000, totalPerformanceValue := 1000000, buyerBenefits := 30000} == 0)

-- offsets exceed restitution (P06 P07): never below zero
#guard (restitutionCents {sellerJustifiablyWithholds := true, cashPaid := 80000, totalPerformanceValue := 1000000, sellerOffsetDamages := 40000} == 0)

end CaliforniaLaw.COM.S2718
