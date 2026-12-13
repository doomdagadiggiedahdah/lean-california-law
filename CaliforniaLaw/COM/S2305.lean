/-!
# Commercial Code § 2305

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) The parties if they so intend can conclude a contract for sale even though the price is not settled.

**P02** In such a case the price is a reasonable price at the time for delivery if

**P03** (a) Nothing is said as to price; or

**P04** (b) The price is left to be agreed by the parties and they fail to agree; or

**P05** (c) The price is to be fixed in terms of some agreed market or other standard as set or recorded by a third person or agency and it is not so set or recorded.

**P06** (2) A price to be fixed by the seller or by the buyer means a price for him to fix in good faith.

**P07** (3) When a price left to be fixed otherwise than by agreement of the parties fails to be fixed through fault of one party the other may at his option treat the contract as canceled or himself fix a reasonable price.

**P08** (4) Where, however, the parties intend not
to be bound unless the price be fixed or agreed and it is not fixed or agreed there is no contract.

**P09** In such a case the buyer must return any goods already received or if unable so to do must pay their reasonable value at the time of delivery and the seller must return any portion of the price paid on account.
-/

/-!
## Choices made where the text is open

- When parties intend not to be bound unless the price is fixed (P08), I let it win over the fault rule (P07) when the price was not fixed. The header says P08 is "checked first", but the text does not say which prevails.
- A price to be fixed by one party that was not fixed, with no fault flag, gets the reasonable-price outcome. The text gives that result only for the three cases in P03-P05, and P07 needs fault.
- The fault rule (P07) is applied only when the price was not in fact fixed. If priceFixed is true and the fault flag is also true, the facts conflict and the fault flag is ignored.
- If a price is fixed by one party but not in good faith, I return priceNotValidlyFixed. The section does not say what follows.
- P09 does not compute the "reasonable value at the time of delivery". It is only part of the noContractBuyerReturnsGoods outcome.
- "Reasonable price at the time for delivery" is a question for a court and is not computed.
- Price to be fixed by one party that is simply not fixed, with no fault found: the section names no outcome.
- failedThroughFaultOfOneParty with priceTerm leftToAgree or silent: (3) only covers a price fixed "otherwise than by agreement of the parties", so whether the fault rule or the reasonable-price rule applies is unclear.
- Bad-faith fixing combined with intent not to be bound unless the price is fixed: whether the price counts as "fixed" for (4).
- An election recorded when there was no fault: whether it has any effect.
-/

/-!
## Points a checker marked as unclear or missing

- for priceTerm = oneParty, priceFixed = false, no fault and no intent clause, the code gives reasonablePriceAtDelivery. P03-P05 list only silence, left-to-agree and third-party standard, so the section does not clearly supply that result. However, it gives no other answer either.
- a one-party price fixed in bad faith while the parties intended not to be bound unless the price is fixed. The code gives priceNotValidlyFixed. Arguably the price is then 'not fixed' and P08 (no contract) applies.
- P07 applies only to prices left to be fixed 'otherwise than by agreement'. The code does not check priceTerm before applying the fault branch, but the field definition itself restricts it to such prices.
-/

namespace CaliforniaLaw.COM.S2305

/-- How the contract deals with price. Source: P02-P06. -/
inductive PriceTerm where
  /-- A price was agreed (settled) by the parties. -/
  | agreed
  /-- Nothing was said as to price (P03). -/
  | silent
  /-- Price left to be agreed by the parties later (P04). -/
  | leftToAgree
  /-- Price to be fixed by an agreed market or other standard set or recorded by a third person or agency (P05). -/
  | thirdPartyStandard
  /-- Price to be fixed by the seller or by the buyer (P06). -/
  | oneParty
  deriving DecidableEq, Repr

/-- What the innocent party has chosen when a price fails through the other's fault. Source: P07. -/
inductive Election where
  /-- Has not yet chosen. -/
  | notYet
  /-- Treated the contract as canceled. -/
  | cancelled
  /-- Fixed a reasonable price himself. -/
  | fixedReasonablePrice
  deriving DecidableEq, Repr

/-- Facts about a sale contract where the price may be unsettled. -/
structure Case where
  /-- The parties intend to conclude a contract for sale. If false, no contract under this section. Source: P01. -/
  partiesIntendContract : Bool := true
  /-- The parties intend not to be bound unless the price is fixed or agreed. Checked first when the price was not fixed. Source: P08. -/
  intendNotBoundUnlessPriceFixed : Bool := false
  /-- How the contract deals with price. Source: P02-P06. -/
  priceTerm : PriceTerm := PriceTerm.agreed
  /-- The price was in fact fixed as the term required (agreed, standard set/recorded, agreement reached, or the one party fixed it). Source: P01-P06, P08. -/
  priceFixed : Bool := true
  /-- For priceTerm = oneParty and a price fixed by that party: it was fixed in good faith. Source: P06. -/
  fixedInGoodFaith : Bool := true
  /-- A price left to be fixed otherwise than by agreement of the parties failed to be fixed through fault of one party. Takes precedence over the reasonable-price rule of P03-P05. Source: P07. -/
  failedThroughFaultOfOneParty : Bool := false
  /-- The other (innocent) party's choice in that case. Source: P07. -/
  election : Election := Election.notYet
  deriving DecidableEq, Repr

/-- Result about the contract and its price. -/
inductive Outcome where
  /-- Parties did not intend a contract; none arises under this section. -/
  | noContractIntended
  /-- No contract because price not fixed and parties intended not to be bound; buyer returns goods (or pays reasonable value at delivery), seller returns price paid (P08). -/
  | noContractBuyerReturnsGoods
  /-- Contract at the agreed or validly fixed price. -/
  | pricedAsFixed
  /-- Contract at a reasonable price at time for delivery (P02-P05). -/
  | reasonablePriceAtDelivery
  /-- Fault case: innocent party has not yet elected to cancel or fix a reasonable price (P07). -/
  | innocentPartyMayElect
  /-- Fault case: contract treated as canceled (P07). -/
  | cancelledByInnocentParty
  /-- Fault case: innocent party fixed a reasonable price (P07). -/
  | priceFixedByInnocentParty
  /-- One party's price was not fixed in good faith, so it is not a valid price under P06; the section does not say more. -/
  | priceNotValidlyFixed
  deriving DecidableEq, Repr

/-- Which result applies to the contract and its price. Does NOT compute the actual reasonable price amount. -/
-- (1) "The parties if they so intend can conclude a contract for sale even though the price is not settled."
-- "In such a case the price is a reasonable price at the time for delivery if (a) Nothing is said as to price; or (b) The price is left to be agreed by the parties and they fail to agree; or (c) The price is to be fixed in terms of some agreed market or other standard ... and it is not so set or recorded."
-- (2) "A price to be fixed by the seller or by the buyer means a price for him to fix in good faith."
-- (3) "When a price left to be fixed otherwise than by agreement of the parties fails to be fixed through fault of one party the other may at his option treat the contract as canceled or himself fix a reasonable price."
-- (4) "Where, however, the parties intend not to be bound unless the price be fixed or agreed and it is not fixed or agreed there is no contract. In such a case the buyer must return any goods already received or if unable so to do must pay their reasonable value at the time of delivery and the seller must return any portion of the price paid on account."
-- Order: no intent -> (4) -> (3) fault (only when the price was not fixed) -> reasonable price / fixed price.
def priceOutcome (c : Case) : Outcome :=
  if !c.partiesIntendContract then Outcome.noContractIntended
  else if !c.priceFixed && c.intendNotBoundUnlessPriceFixed then Outcome.noContractBuyerReturnsGoods
  else if !c.priceFixed && c.failedThroughFaultOfOneParty then
    (match c.election with
     | Election.notYet => Outcome.innocentPartyMayElect
     | Election.cancelled => Outcome.cancelledByInnocentParty
     | Election.fixedReasonablePrice => Outcome.priceFixedByInnocentParty)
  else if !c.priceFixed then Outcome.reasonablePriceAtDelivery
  else if c.priceTerm == PriceTerm.oneParty && !c.fixedInGoodFaith then Outcome.priceNotValidlyFixed
  else Outcome.pricedAsFixed

#guard priceOutcome {} == Outcome.pricedAsFixed
#guard priceOutcome { partiesIntendContract := false } == Outcome.noContractIntended
#guard priceOutcome { priceTerm := PriceTerm.silent, priceFixed := false } == Outcome.reasonablePriceAtDelivery
#guard priceOutcome { priceTerm := PriceTerm.leftToAgree, priceFixed := false } == Outcome.reasonablePriceAtDelivery
#guard priceOutcome { priceTerm := PriceTerm.thirdPartyStandard, priceFixed := false } == Outcome.reasonablePriceAtDelivery
#guard priceOutcome { priceTerm := PriceTerm.leftToAgree, priceFixed := false, intendNotBoundUnlessPriceFixed := true } == Outcome.noContractBuyerReturnsGoods
#guard priceOutcome { priceTerm := PriceTerm.leftToAgree, priceFixed := true, intendNotBoundUnlessPriceFixed := true } == Outcome.pricedAsFixed
#guard priceOutcome { priceTerm := PriceTerm.oneParty, priceFixed := true, fixedInGoodFaith := false } == Outcome.priceNotValidlyFixed
#guard priceOutcome { priceTerm := PriceTerm.oneParty, priceFixed := true, fixedInGoodFaith := true } == Outcome.pricedAsFixed
#guard priceOutcome { priceTerm := PriceTerm.thirdPartyStandard, priceFixed := false, failedThroughFaultOfOneParty := true } == Outcome.innocentPartyMayElect
#guard priceOutcome { priceTerm := PriceTerm.thirdPartyStandard, priceFixed := false, failedThroughFaultOfOneParty := true, election := Election.cancelled } == Outcome.cancelledByInnocentParty
#guard priceOutcome { priceTerm := PriceTerm.thirdPartyStandard, priceFixed := false, failedThroughFaultOfOneParty := true, election := Election.fixedReasonablePrice } == Outcome.priceFixedByInnocentParty
#guard priceOutcome { priceTerm := PriceTerm.oneParty, priceFixed := false, failedThroughFaultOfOneParty := true, intendNotBoundUnlessPriceFixed := true } == Outcome.noContractBuyerReturnsGoods

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agreed price (P01): price settled
#guard (decide (priceOutcome {} = Outcome.pricedAsFixed))

-- no intent to contract (P01): contract only if they so intend
#guard (decide (priceOutcome {partiesIntendContract := false} = Outcome.noContractIntended))

-- no intent, silent price (P01): contract only if they so intend
#guard (decide (priceOutcome {partiesIntendContract := false, priceTerm := PriceTerm.silent, priceFixed := false} = Outcome.noContractIntended))

-- silent on price (P02 P03): (1)(a)
#guard (decide (priceOutcome {priceTerm := PriceTerm.silent, priceFixed := false} = Outcome.reasonablePriceAtDelivery))

-- left to agree, no agreement (P02 P04): (1)(b)
#guard (decide (priceOutcome {priceTerm := PriceTerm.leftToAgree, priceFixed := false} = Outcome.reasonablePriceAtDelivery))

-- left to agree, agreement reached (P04): they did agree
#guard (decide (priceOutcome {priceTerm := PriceTerm.leftToAgree, priceFixed := true} = Outcome.pricedAsFixed))

-- third-party standard not set (P02 P05): (1)(c)
#guard (decide (priceOutcome {priceTerm := PriceTerm.thirdPartyStandard, priceFixed := false} = Outcome.reasonablePriceAtDelivery))

-- third-party standard set (P05): standard was set
#guard (decide (priceOutcome {priceTerm := PriceTerm.thirdPartyStandard, priceFixed := true} = Outcome.pricedAsFixed))

-- intend not bound, left to agree fails (P08 P09): (4) no contract
#guard (decide (priceOutcome {priceTerm := PriceTerm.leftToAgree, priceFixed := false, intendNotBoundUnlessPriceFixed := true} = Outcome.noContractBuyerReturnsGoods))

-- intend not bound, standard not set (P08 P09): (4) no contract
#guard (decide (priceOutcome {priceTerm := PriceTerm.thirdPartyStandard, priceFixed := false, intendNotBoundUnlessPriceFixed := true} = Outcome.noContractBuyerReturnsGoods))

-- intend not bound but price agreed (P08): (4) applies only if not fixed or agreed
#guard (decide (priceOutcome {priceTerm := PriceTerm.leftToAgree, priceFixed := true, intendNotBoundUnlessPriceFixed := true} = Outcome.pricedAsFixed))

-- seller fixes in good faith (P06): valid fixing
#guard (decide (priceOutcome {priceTerm := PriceTerm.oneParty, priceFixed := true, fixedInGoodFaith := true} = Outcome.pricedAsFixed))

-- seller fixes in bad faith (P06): must fix in good faith
#guard (decide (priceOutcome {priceTerm := PriceTerm.oneParty, priceFixed := true, fixedInGoodFaith := false} = Outcome.priceNotValidlyFixed))

-- one-party price fails through fault, not elected (P07): other may at option cancel or fix
#guard (decide (priceOutcome {priceTerm := PriceTerm.oneParty, priceFixed := false, failedThroughFaultOfOneParty := true} = Outcome.innocentPartyMayElect))

-- one-party price fails through fault, cancelled (P07): elected to cancel
#guard (decide (priceOutcome {priceTerm := PriceTerm.oneParty, priceFixed := false, failedThroughFaultOfOneParty := true, election := Election.cancelled} = Outcome.cancelledByInnocentParty))

-- one-party price fails through fault, innocent fixes (P07): elected to fix
#guard (decide (priceOutcome {priceTerm := PriceTerm.oneParty, priceFixed := false, failedThroughFaultOfOneParty := true, election := Election.fixedReasonablePrice} = Outcome.priceFixedByInnocentParty))

-- standard fails through fault, innocent fixes (P05 P07): (3) for price fixed otherwise than by agreement
#guard (decide (priceOutcome {priceTerm := PriceTerm.thirdPartyStandard, priceFixed := false, failedThroughFaultOfOneParty := true, election := Election.fixedReasonablePrice} = Outcome.priceFixedByInnocentParty))

-- standard fails through fault, not elected (P05 P07): fault rule takes precedence
#guard (decide (priceOutcome {priceTerm := PriceTerm.thirdPartyStandard, priceFixed := false, failedThroughFaultOfOneParty := true} = Outcome.innocentPartyMayElect))

-- standard fails through fault, cancelled (P07): elected to cancel
#guard (decide (priceOutcome {priceTerm := PriceTerm.thirdPartyStandard, priceFixed := false, failedThroughFaultOfOneParty := true, election := Election.cancelled} = Outcome.cancelledByInnocentParty))

-- fault but parties intended not to be bound (P07 P08): (4) 'however' overrides; no contract
#guard (decide (priceOutcome {priceTerm := PriceTerm.thirdPartyStandard, priceFixed := false, failedThroughFaultOfOneParty := true, intendNotBoundUnlessPriceFixed := true} = Outcome.noContractBuyerReturnsGoods))

end CaliforniaLaw.COM.S2305
