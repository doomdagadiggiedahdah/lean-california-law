/-!
# Commercial Code § 2709

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) When the buyer fails to pay the price as it becomes due the seller may recover, together with any incidental damages under the next section, the price

**P02** (a) Of goods accepted or of conforming goods lost or damaged within a commercially reasonable time after risk of their loss has passed to the buyer; and

**P03** (b) Of goods identified to the contract if the seller is unable after reasonable effort to resell them at a reasonable price or the circumstances reasonably indicate that such effort will be unavailing.

**P04** (2) Where the seller sues for the price he must hold for the buyer any goods which have been identified to the contract and are still in his control except that if resale becomes possible he may resell them at any time prior to the collection of the judgment.

**P05** The net proceeds of any such resale must be credited to the buyer and payment of the judgment entitles him to any goods not
resold.

**P06** (3) After the buyer has wrongfully rejected or revoked acceptance of the goods or has failed to make a payment due or has repudiated (Section 2610), a seller who is held not entitled to the price under this section shall nevertheless be awarded damages for nonacceptance under the preceding section.
-/

/-!
## Choices made where the text is open

- P04: the seller's duty to hold identified goods is not modelled. Resale proceeds of every lot are credited against the recoverable price, even for a lot that was not itself part of the price. Is that intended?
- P06: "held not entitled to the price" is read as the recoverable price being 0 on the given facts. A court holding is not a field in the header.
- P02(b): the buyer's payment default and the "identified goods" test in P03 are alternatives to P02(a); a lot counts if any applies. The "and" at the end of P02(a) is read as joining the two kinds of recoverable goods, not requiring both.
- P01: the header gives no field for incidental damages (next section); they are excluded.
- Whether resale proceeds from a lot whose price is not part of the price claim are credited against the price judgment.
- Whether nonacceptance damages under (3) require that the seller actually sued for the price, or only that the seller be held not entitled to it.
-/

/-!
## Points a checker marked as unclear or missing

- P05 credits 'net proceeds of any such resale'. The code subtracts resale proceeds of every lot, including lots whose price is not being recovered. The literal text ('any such resale' of identified goods held) supports this.
- P06 'held not entitled to the price'. The code awards nonacceptance damages only when the recoverable price is zero for every lot. If the price is recoverable for some lots but not others, it gives no damages for the rest. That is a fair reading of an all-or-nothing phrase.
- P06's 'failed to make a payment due' (buyerFailedPaymentDue) and P01's 'fails to pay the price as it becomes due' (buyerFailedToPayWhenDue) are separate facts that can contradict each other.
-/

namespace CaliforniaLaw.COM.S2709

/-- One lot of goods under the contract (COM 2709). -/
structure Goods where
  /-- P01: the contract price of this lot, in cents. -/
  priceCents : Nat := 0
  /-- P02: the buyer accepted these goods. -/
  accepted : Bool := false
  /-- P02: the goods conformed to the contract and were lost or damaged within a commercially reasonable time after risk of loss passed to the buyer. -/
  conformingLostOrDamagedAfterRiskPassed : Bool := false
  /-- P03: the goods were identified to the contract. -/
  identifiedToContract : Bool := false
  /-- P03: the seller is unable after reasonable effort to resell them at a reasonable price. -/
  unableToResellAfterReasonableEffort : Bool := false
  /-- P03: the circumstances reasonably indicate that effort to resell will be unavailing. -/
  resaleEffortWouldBeUnavailing : Bool := false
  /-- P04-P05: net proceeds in cents of a resale of these goods made before the judgment is collected; 0 if not resold. -/
  resaleNetProceedsCents : Nat := 0
  deriving DecidableEq, Repr

/-- Facts about a seller's action for the price (COM 2709). -/
structure Case where
  /-- P01: the buyer failed to pay the price as it became due. -/
  buyerFailedToPayWhenDue : Bool := false
  /-- P04: the seller sues for the price. -/
  sellerSuesForPrice : Bool := false
  /-- P06: the buyer wrongfully rejected the goods or revoked acceptance. -/
  buyerWrongfullyRejectedOrRevoked : Bool := false
  /-- P06: the buyer failed to make a payment due. -/
  buyerFailedPaymentDue : Bool := false
  /-- P06: the buyer repudiated the contract (Section 2610). -/
  buyerRepudiated : Bool := false
  /-- P01-P05: the lots of goods under the contract. -/
  goods : List Goods := []
  deriving DecidableEq, Repr

/- P02-P03: the price "(a) Of goods accepted or of conforming goods lost or damaged within a
   commercially reasonable time after risk of their loss has passed to the buyer; and
   (b) Of goods identified to the contract if the seller is unable after reasonable effort to resell
   them at a reasonable price or the circumstances reasonably indicate that such effort will be
   unavailing." Reading: (a) and (b) are alternatives, each lot counts if it falls in either. -/
def lotRecoverable (g : Goods) : Bool :=
  g.accepted || g.conformingLostOrDamagedAfterRiskPassed ||
  (g.identifiedToContract && (g.unableToResellAfterReasonableEffort || g.resaleEffortWouldBeUnavailing))

/-- Total price in cents the seller may recover under subdivision (1) (P01-P03): the sum of the prices of lots that were accepted, or conforming and lost or damaged after risk passed (P02), or identified to the contract and the seller cannot resell or resale would be unavailing (P03). 0 if the buyer did not fail to pay when due. Before any credit for resale proceeds; excludes incidental damages. -/
/- P01: "When the buyer fails to pay the price as it becomes due the seller may recover ... the price" -/
def priceRecoverableCents (c : Case) : Nat :=
  if c.buyerFailedToPayWhenDue then
    c.goods.foldl (fun acc g => if lotRecoverable g then acc + g.priceCents else acc) 0
  else 0

/-- Amount in cents of the price judgment after crediting the buyer with the net proceeds of any resale (P04-P05): the recoverable price less total resale proceeds, never below 0. Excludes incidental damages and the judgment's other items. -/
/- P04-P05: "if resale becomes possible he may resell them at any time prior to the collection of the
   judgment. The net proceeds of any such resale must be credited to the buyer" -/
def priceJudgmentNetCents (c : Case) : Nat :=
  priceRecoverableCents c - c.goods.foldl (fun acc g => acc + g.resaleNetProceedsCents) 0

/-- True if the seller is to be awarded damages for nonacceptance under the preceding section (P06): the seller sues for the price, the buyer wrongfully rejected or revoked acceptance, failed a payment due, or repudiated, and the seller is not entitled to any price under this section (recoverable price is 0). Does NOT compute the amount of those damages. -/
/- P06: "After the buyer has wrongfully rejected or revoked acceptance of the goods or has failed to
   make a payment due or has repudiated ..., a seller who is held not entitled to the price under
   this section shall nevertheless be awarded damages for nonacceptance" -/
def nonacceptanceDamagesAwarded (c : Case) : Bool :=
  c.sellerSuesForPrice &&
  (c.buyerWrongfullyRejectedOrRevoked || c.buyerFailedPaymentDue || c.buyerRepudiated) &&
  decide (priceRecoverableCents c = 0)

#guard priceRecoverableCents { buyerFailedToPayWhenDue := true, goods := [{ priceCents := 100, accepted := true }, { priceCents := 50, identifiedToContract := true, unableToResellAfterReasonableEffort := true }, { priceCents := 30 }] } = 150
#guard priceRecoverableCents { goods := [{ priceCents := 100, accepted := true }] } = 0
#guard priceRecoverableCents { buyerFailedToPayWhenDue := true, goods := [{ priceCents := 50, identifiedToContract := true }] } = 0
#guard priceRecoverableCents { buyerFailedToPayWhenDue := true, goods := [{ priceCents := 50, identifiedToContract := true, resaleEffortWouldBeUnavailing := true }] } = 50
#guard priceRecoverableCents { buyerFailedToPayWhenDue := true, goods := [{ priceCents := 70, conformingLostOrDamagedAfterRiskPassed := true }] } = 70
#guard priceRecoverableCents { buyerFailedToPayWhenDue := true, goods := [{ priceCents := 50, unableToResellAfterReasonableEffort := true }] } = 0
#guard priceJudgmentNetCents { buyerFailedToPayWhenDue := true, goods := [{ priceCents := 100, accepted := true }, { priceCents := 50, identifiedToContract := true, unableToResellAfterReasonableEffort := true, resaleNetProceedsCents := 40 }] } = 110
#guard priceJudgmentNetCents { buyerFailedToPayWhenDue := true, goods := [{ priceCents := 50, identifiedToContract := true, unableToResellAfterReasonableEffort := true, resaleNetProceedsCents := 50 }] } = 0
#guard priceJudgmentNetCents { buyerFailedToPayWhenDue := true, goods := [{ priceCents := 50, identifiedToContract := true, unableToResellAfterReasonableEffort := true, resaleNetProceedsCents := 80 }] } = 0
#guard nonacceptanceDamagesAwarded { sellerSuesForPrice := true, buyerWrongfullyRejectedOrRevoked := true }
#guard nonacceptanceDamagesAwarded { sellerSuesForPrice := true, buyerRepudiated := true }
#guard nonacceptanceDamagesAwarded { sellerSuesForPrice := true, buyerFailedPaymentDue := true }
#guard !nonacceptanceDamagesAwarded { buyerRepudiated := true }
#guard !nonacceptanceDamagesAwarded { sellerSuesForPrice := true }
#guard !nonacceptanceDamagesAwarded { sellerSuesForPrice := true, buyerRepudiated := true, buyerFailedToPayWhenDue := true, goods := [{ priceCents := 100, accepted := true }] }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- accepted goods, buyer did not pay (P01 P02): price of goods accepted
#guard (priceRecoverableCents {buyerFailedToPayWhenDue := true, goods := [{priceCents := 1000, accepted := true}]} == 1000)

-- accepted goods, buyer paid (P01): action only when buyer fails to pay as due
#guard (priceRecoverableCents {buyerFailedToPayWhenDue := false, goods := [{priceCents := 1000, accepted := true}]} == 0)

-- conforming goods lost after risk passed (P02): (1)(a) second branch
#guard (priceRecoverableCents {buyerFailedToPayWhenDue := true, goods := [{priceCents := 2500, conformingLostOrDamagedAfterRiskPassed := true}]} == 2500)

-- identified, unable to resell (P03): (1)(b)
#guard (priceRecoverableCents {buyerFailedToPayWhenDue := true, goods := [{priceCents := 800, identifiedToContract := true, unableToResellAfterReasonableEffort := true}]} == 800)

-- identified, resale would be unavailing (P03): (1)(b) alternative
#guard (priceRecoverableCents {buyerFailedToPayWhenDue := true, goods := [{priceCents := 800, identifiedToContract := true, resaleEffortWouldBeUnavailing := true}]} == 800)

-- identified only, resellable (P03): no inability to resell
#guard (priceRecoverableCents {buyerFailedToPayWhenDue := true, goods := [{priceCents := 800, identifiedToContract := true}]} == 0)

-- unable to resell but not identified (P03): (1)(b) requires goods identified to the contract
#guard (priceRecoverableCents {buyerFailedToPayWhenDue := true, goods := [{priceCents := 800, unableToResellAfterReasonableEffort := true}]} == 0)

-- mixed lots (P02 P03): 1000 + 300; the 500 lot qualifies under neither
#guard (priceRecoverableCents {buyerFailedToPayWhenDue := true, goods := [{priceCents := 1000, accepted := true}, {priceCents := 500, identifiedToContract := true}, {priceCents := 300, identifiedToContract := true, resaleEffortWouldBeUnavailing := true}]} == 1300)

-- net after resale proceeds (P04 P05): 1000 - 300 credited to buyer
#guard (priceJudgmentNetCents {buyerFailedToPayWhenDue := true, sellerSuesForPrice := true, goods := [{priceCents := 1000, identifiedToContract := true, unableToResellAfterReasonableEffort := true, resaleNetProceedsCents := 300}]} == 700)

-- net with no resale (P04 P05): nothing to credit
#guard (priceJudgmentNetCents {buyerFailedToPayWhenDue := true, sellerSuesForPrice := true, goods := [{priceCents := 1000, accepted := true}]} == 1000)

-- net with proceeds equal to price (P05): 1000 - 1000
#guard (priceJudgmentNetCents {buyerFailedToPayWhenDue := true, sellerSuesForPrice := true, goods := [{priceCents := 1000, identifiedToContract := true, unableToResellAfterReasonableEffort := true, resaleNetProceedsCents := 1000}]} == 0)

-- net when buyer paid (P01 P05): no recoverable price
#guard (priceJudgmentNetCents {buyerFailedToPayWhenDue := false, sellerSuesForPrice := true, goods := [{priceCents := 1000, accepted := true}]} == 0)

-- nonacceptance: wrongful rejection, price not recoverable (P06): seller not entitled to price, buyer wrongfully rejected
#guard (nonacceptanceDamagesAwarded {buyerFailedToPayWhenDue := true, sellerSuesForPrice := true, buyerWrongfullyRejectedOrRevoked := true, goods := [{priceCents := 1000, identifiedToContract := true}]} == true)

-- nonacceptance: repudiation, no goods (P06): repudiation and no price under this section
#guard (nonacceptanceDamagesAwarded {sellerSuesForPrice := true, buyerRepudiated := true} == true)

-- nonacceptance: price recoverable (P06): seller is entitled to the price
#guard (nonacceptanceDamagesAwarded {buyerFailedToPayWhenDue := true, sellerSuesForPrice := true, buyerFailedPaymentDue := true, goods := [{priceCents := 1000, accepted := true}]} == false)

-- nonacceptance: no buyer breach (P06): needs rejection, revocation, nonpayment or repudiation
#guard (nonacceptanceDamagesAwarded {sellerSuesForPrice := true, goods := [{priceCents := 1000, identifiedToContract := true}]} == false)

end CaliforniaLaw.COM.S2709
