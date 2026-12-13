/-!
# Commercial Code § 2613

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Where the contract requires for its performance goods identified when the contract is made, and the goods suffer casualty without fault of either party before the risk of loss passes to the buyer, or in a proper case under a “no arrival, no sale” term (Section 2324) then

**P02** (a) If the loss is total the contract is avoided; and

**P03** (b) If the loss is partial or the goods have so deteriorated as no longer to conform to the contract the buyer may nevertheless demand inspection and at his option either treat the contract as avoided or accept the goods with due allowance from the contract price for
the deterioration or the deficiency in quantity but without further right against the seller.
-/

/-!
## Choices made where the text is open

- P01 "without fault of either party before the risk of loss passes ..., or in a proper case under a 'no arrival, no sale' term": I applied "without fault" to both alternatives. The "or" could be read as a fully separate branch not needing absence of fault.
- P01 whether the casualty must happen before risk passes in the no-arrival case is left to the caller via noArrivalNoSaleProperCase.
- P03 "no further right against the seller" applies only to the accept-with-allowance option; the Outcome type does not separate it, so it is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- Whether 'without fault of either party' also governs the no-arrival-no-sale alternative. The code applies it to both alternatives, which is the natural grammatical reading.
- The Loss type has no value for deterioration that still leaves the goods conforming. With casualty=true, such a case must be coded as total or partialOrNonconforming, although the section gives no option in that case. The user has to choose the facts correctly.
-/

namespace CaliforniaLaw.COM.S2613

/-- Extent of the loss to the goods (P02, P03). -/
inductive Loss where
  /-- The loss is total (P02). -/
  | total
  /-- The loss is partial, or the goods deteriorated so as no longer to conform to the contract (P03). -/
  | partialOrNonconforming
  deriving DecidableEq, Repr

/-- Result under the section. -/
inductive Outcome where
  /-- The section does not apply. -/
  | notCovered
  /-- The contract is avoided (P02). -/
  | avoided
  /-- The buyer may demand inspection and choose either to treat the contract as avoided or to accept the goods with a price allowance, with no further right against the seller (P03). -/
  | buyerOption
  deriving DecidableEq, Repr

/-- Facts about goods damaged before delivery (P01-P03). -/
structure Case where
  /-- The contract requires for performance goods identified when the contract was made (P01). -/
  goodsIdentifiedAtContract : Bool := false
  /-- The goods suffered casualty (P01). -/
  casualty : Bool := false
  /-- The casualty was without fault of either party (P01). -/
  withoutFaultOfEither : Bool := false
  /-- Risk of loss had not yet passed to the buyer when the casualty happened (P01). -/
  riskNotYetPassed : Bool := false
  /-- It is a proper case under a "no arrival, no sale" term (Section 2324), an alternative to the risk-not-passed condition (P01). -/
  noArrivalNoSaleProperCase : Bool := false
  /-- Extent of the loss (P02, P03). -/
  loss : Loss := Loss.total
  deriving DecidableEq, Repr

/-- The legal effect on the contract of the casualty. Does not cover price allowance amounts or remedies outside this section. -/
-- P01: "Where the contract requires for its performance goods identified when the contract
-- is made, and the goods suffer casualty without fault of either party before the risk of
-- loss passes to the buyer, or in a proper case under a 'no arrival, no sale' term
-- (Section 2324) then"
-- P02: "(a) If the loss is total the contract is avoided; and"
-- P03: "(b) If the loss is partial or the goods have so deteriorated as no longer to
-- conform to the contract the buyer may nevertheless demand inspection and at his option
-- either treat the contract as avoided or accept the goods with due allowance ..."
-- Reading: "without fault" applies to both alternatives (risk not passed / no-arrival case).
def effect (c : Case) : Outcome :=
  if c.goodsIdentifiedAtContract && c.casualty && c.withoutFaultOfEither
      && (c.riskNotYetPassed || c.noArrivalNoSaleProperCase) then
    (match c.loss with
     | Loss.total => Outcome.avoided
     | Loss.partialOrNonconforming => Outcome.buyerOption)
  else Outcome.notCovered

#guard effect {} == Outcome.notCovered
#guard effect { goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := true, riskNotYetPassed := true } == Outcome.avoided
#guard effect { goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := true, riskNotYetPassed := true, loss := Loss.partialOrNonconforming } == Outcome.buyerOption
#guard effect { goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := true, riskNotYetPassed := false } == Outcome.notCovered
#guard effect { goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := true, noArrivalNoSaleProperCase := true } == Outcome.avoided
#guard effect { goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := false, riskNotYetPassed := true } == Outcome.notCovered
#guard effect { goodsIdentifiedAtContract := true, casualty := false, withoutFaultOfEither := true, riskNotYetPassed := true } == Outcome.notCovered
#guard effect { goodsIdentifiedAtContract := false, casualty := true, withoutFaultOfEither := true, riskNotYetPassed := true } == Outcome.notCovered
#guard effect { goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := true, noArrivalNoSaleProperCase := true, loss := Loss.partialOrNonconforming } == Outcome.buyerOption

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- total loss risk not passed (P01 P02): total loss, contract avoided
#guard (effect {goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := true, riskNotYetPassed := true, loss := Loss.total} == Outcome.avoided)

-- partial loss risk not passed (P01 P03): partial loss, buyer option
#guard (effect {goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := true, riskNotYetPassed := true, loss := Loss.partialOrNonconforming} == Outcome.buyerOption)

-- total loss no-arrival term (P01 P02): no arrival, no sale alternative
#guard (effect {goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := true, noArrivalNoSaleProperCase := true, loss := Loss.total} == Outcome.avoided)

-- partial loss no-arrival term (P01 P03): alternative condition, partial
#guard (effect {goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := true, noArrivalNoSaleProperCase := true, loss := Loss.partialOrNonconforming} == Outcome.buyerOption)

-- both alternatives total (P01 P02): either alternative suffices
#guard (effect {goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := true, riskNotYetPassed := true, noArrivalNoSaleProperCase := true, loss := Loss.total} == Outcome.avoided)

-- risk passed, no term (P01): risk already passed and no no-arrival term
#guard (effect {goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := true, loss := Loss.total} == Outcome.notCovered)

-- not identified at contract (P01): goods must be identified when contract made
#guard (effect {goodsIdentifiedAtContract := false, casualty := true, withoutFaultOfEither := true, riskNotYetPassed := true, loss := Loss.total} == Outcome.notCovered)

-- no casualty (P01): goods must suffer casualty
#guard (effect {goodsIdentifiedAtContract := true, casualty := false, withoutFaultOfEither := true, riskNotYetPassed := true, loss := Loss.total} == Outcome.notCovered)

-- fault of a party (P01): must be without fault of either party
#guard (effect {goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := false, riskNotYetPassed := true, loss := Loss.total} == Outcome.notCovered)

-- fault, partial, no-arrival (P01): fault excludes section
#guard (effect {goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := false, noArrivalNoSaleProperCase := true, loss := Loss.partialOrNonconforming} == Outcome.notCovered)

-- not identified, partial (P01): identification required
#guard (effect {goodsIdentifiedAtContract := false, casualty := true, withoutFaultOfEither := true, riskNotYetPassed := true, loss := Loss.partialOrNonconforming} == Outcome.notCovered)

-- risk passed partial (P01): neither alternative met
#guard (effect {goodsIdentifiedAtContract := true, casualty := true, withoutFaultOfEither := true, loss := Loss.partialOrNonconforming} == Outcome.notCovered)

-- all false (P01): nothing met
#guard (effect {} == Outcome.notCovered)

end CaliforniaLaw.COM.S2613
