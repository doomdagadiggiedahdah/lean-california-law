/-!
# Commercial Code § 2713

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Subject to the provisions of this division with respect to proof of market price (Section 2723), the measure of damages for nondelivery or repudiation by the seller is the difference between the market price at the time when the buyer learned of the breach and the contract price together with any incidental and consequential damages provided in this division (Section 2715), but less expenses saved in consequence of the seller’s breach.

**P02** (2) Market price is to be determined as of the place for tender or, in cases of rejection after arrival or revocation of acceptance, as of the place of arrival.
-/

/-!
## Choices made where the text is open

- "The difference between the market price ... and the contract price together with any incidental and consequential damages": I read the incidental and consequential damages as added to the difference, not as part of the contract price. Please confirm.
- The header gives market prices at the time the buyer learned of the breach for both places. Proof of market price under Section 2723 is not modelled.
- When the market price is below the contract price, the result is negative, as the header allows. Please confirm that is intended.
- Market price below contract price: whether "the difference between the market price ... and the contract price" is a signed amount (negative), floored at zero, or absolute; left out.
- Expenses saved larger than all other components: whether the total may go below zero; left out.
-/

/-!
## Points a checker marked as unclear or missing

- P01 does not say whether a negative result (market below contract, or large saved expenses) is floored at 0. The code allows negative values, which tracks the literal 'difference'.
- the timing of the market price ('when the buyer learned of the breach') and proof of market price under Section 2723 are carried only in field documentation. Nothing distinguishes a market price taken at the wrong time.
-/

namespace CaliforniaLaw.COM.S2713

/-- Facts about a seller's nondelivery or repudiation. Money in cents (total for the goods contracted). -/
structure Case where
  /-- The seller failed to deliver or repudiated (P01). -/
  sellerNondeliveryOrRepudiation : Bool := true
  /-- The case is a rejection after arrival or revocation of acceptance (P02); otherwise market price is taken at the place for tender. -/
  rejectionAfterArrivalOrRevocation : Bool := false
  /-- Market price of the goods at the place for tender, at the time the buyer learned of the breach (P01, P02). -/
  marketPriceAtTender : Nat := 0
  /-- Market price of the goods at the place of arrival, at the time the buyer learned of the breach (P02). -/
  marketPriceAtArrival : Nat := 0
  /-- The contract price (P01). -/
  contractPrice : Nat := 0
  /-- Incidental damages under Section 2715 (P01). -/
  incidentalDamages : Nat := 0
  /-- Consequential damages under Section 2715 (P01). -/
  consequentialDamages : Nat := 0
  /-- Expenses saved in consequence of the seller's breach (P01). -/
  expensesSaved : Nat := 0
  deriving DecidableEq, Repr

/-- The buyer's damages in cents under (1): (market price per (2) minus contract price) plus incidental and consequential damages, minus expenses saved. May be negative. 0 if no nondelivery or repudiation. Does NOT cover proof of market price (Section 2723). -/
-- (1) "the measure of damages for nondelivery or repudiation by the seller is the difference between the market price at the time when the buyer learned of the breach and the contract price together with any incidental and consequential damages ... but less expenses saved in consequence of the seller's breach."
-- (2) "Market price is to be determined as of the place for tender or, in cases of rejection after arrival or revocation of acceptance, as of the place of arrival."
-- Reading: "together with" attaches to the whole difference; "less expenses saved" is subtracted from the total.
def buyerDamages (c : Case) : Int :=
  if c.sellerNondeliveryOrRepudiation then
    let market : Nat :=
      if c.rejectionAfterArrivalOrRevocation then c.marketPriceAtArrival else c.marketPriceAtTender
    ((market : Int) - (c.contractPrice : Int))
      + (c.incidentalDamages : Int) + (c.consequentialDamages : Int)
      - (c.expensesSaved : Int)
  else 0

#guard buyerDamages { marketPriceAtTender := 1500, contractPrice := 1000 } = 500
#guard buyerDamages { marketPriceAtTender := 1000, contractPrice := 1000 } = 0
#guard buyerDamages { marketPriceAtTender := 999, contractPrice := 1000 } = -1
#guard buyerDamages { marketPriceAtTender := 1500, marketPriceAtArrival := 1800, contractPrice := 1000, rejectionAfterArrivalOrRevocation := true } = 800
#guard buyerDamages { marketPriceAtTender := 1500, marketPriceAtArrival := 1800, contractPrice := 1000 } = 500
#guard buyerDamages { marketPriceAtTender := 1500, contractPrice := 1000, incidentalDamages := 50, consequentialDamages := 70 } = 620
#guard buyerDamages { marketPriceAtTender := 1500, contractPrice := 1000, expensesSaved := 200 } = 300
#guard buyerDamages { marketPriceAtTender := 1000, contractPrice := 1000, expensesSaved := 1 } = -1
#guard buyerDamages { sellerNondeliveryOrRepudiation := false, marketPriceAtTender := 1500, contractPrice := 1000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic nondelivery with all components (P01 P02): (1000-800)+50+30-20 = 260
#guard (buyerDamages {marketPriceAtTender := 1000, contractPrice := 800, incidentalDamages := 50, consequentialDamages := 30, expensesSaved := 20} == (260 : Int))

-- rejection after arrival uses place of arrival (P02): 1500-1200 = 300
#guard (buyerDamages {rejectionAfterArrivalOrRevocation := true, marketPriceAtTender := 1000, marketPriceAtArrival := 1500, contractPrice := 1200} == (300 : Int))

-- ordinary case uses place for tender, not arrival (P02): 1500-1200 = 300
#guard (buyerDamages {marketPriceAtTender := 1500, marketPriceAtArrival := 1000, contractPrice := 1200} == (300 : Int))

-- rejection with arrival price equal to contract (P02): 0 + 10 = 10; tender price ignored
#guard (buyerDamages {rejectionAfterArrivalOrRevocation := true, marketPriceAtTender := 5000, marketPriceAtArrival := 1200, contractPrice := 1200, incidentalDamages := 10} == (10 : Int))

-- revocation with all components (P01 P02): 1000+100+200-300 = 1000
#guard (buyerDamages {rejectionAfterArrivalOrRevocation := true, marketPriceAtArrival := 2000, contractPrice := 1000, incidentalDamages := 100, consequentialDamages := 200, expensesSaved := 300} == (1000 : Int))

-- no nondelivery or repudiation (P01): measure applies only to nondelivery or repudiation
#guard (buyerDamages {sellerNondeliveryOrRepudiation := false, marketPriceAtTender := 1000, contractPrice := 800, incidentalDamages := 50} == (0 : Int))

-- no breach, large figures (P01): no breach by seller
#guard (buyerDamages {sellerNondeliveryOrRepudiation := false, rejectionAfterArrivalOrRevocation := true, marketPriceAtArrival := 900000, contractPrice := 100000} == (0 : Int))

-- market equals contract, incidental only (P01): 0 + 100
#guard (buyerDamages {marketPriceAtTender := 1000, contractPrice := 1000, incidentalDamages := 100} == (100 : Int))

-- consequential less savings (P01): 0 + 250 - 50 = 200
#guard (buyerDamages {marketPriceAtTender := 1000, contractPrice := 1000, consequentialDamages := 250, expensesSaved := 50} == (200 : Int))

-- large amounts (P01): 50000+1000+2000-500 = 52500
#guard (buyerDamages {marketPriceAtTender := 500000, contractPrice := 450000, incidentalDamages := 1000, consequentialDamages := 2000, expensesSaved := 500} == (52500 : Int))

-- savings exactly cancel the difference (P01): 100 - 100 = 0
#guard (buyerDamages {marketPriceAtTender := 1100, contractPrice := 1000, expensesSaved := 100} == (0 : Int))

-- price difference only (P01): 1001 - 1000 = 1
#guard (buyerDamages {marketPriceAtTender := 1001, contractPrice := 1000} == (1 : Int))

-- incidental and consequential both added (P01): 500+120+380 = 1000
#guard (buyerDamages {marketPriceAtTender := 3000, contractPrice := 2500, incidentalDamages := 120, consequentialDamages := 380} == (1000 : Int))

end CaliforniaLaw.COM.S2713
