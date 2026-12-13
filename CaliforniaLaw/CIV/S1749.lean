/-!
# Civil Code § 1749

Status: **passed**

## The law

Stats. 1975, Ch. 825. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Any retail seller which permits consumers to lay away consumer goods shall provide to any consumer entering into a layaway agreement with the seller a written statement of the terms and conditions of the agreement, including the following information:

**P02** (1) The amount of the deposit received.

**P03** (2) The length of time the goods will be held on layaway which may be expressed as a period of time or as a date when final payment for the goods is due.

**P04** (3) A specific description of the
goods.

**P05** (4) The total purchase price of the goods including a separate listing of any handling or processing charges.

**P06** (5) Any other terms and conditions of the layaway agreement.

**P07** (6) That the seller will refund any layaway deposit and subsequent payments, if any, when, before the end of the stated layaway period, the goods have for any reason become no longer available in the same condition as at the time of the sale to the consumer.
-/

/-!
## Choices made where the text is open

- P01 does not say when the statement must be given (at signing, or later). The rule only checks whether a statement was given and what it contains.
- P01 says "including the following information": the list is taken as the six required items; any further content is not checked.
- P06 "any other terms and conditions": counted as stated (true) when there are none, per the header.
- The section has no penalty; none is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- the alternatives in P03 (period or due date) and P05 (separate listing only if charges exist) are folded into single flags. P06 'true if there are none' is likewise folded.
- 'retail seller' and 'consumer goods' are folded into permitsLayaway. A non-retail seller cannot be expressed separately.
-/

namespace CaliforniaLaw.CIV.S1749

/-- Facts about a layaway agreement and the written statement given (CIV 1749). -/
structure Case where
  /-- P01: the seller is a retail seller that permits consumers to lay away consumer goods. -/
  permitsLayaway : Bool := false
  /-- P01: a consumer entered into a layaway agreement with the seller. -/
  agreementEntered : Bool := false
  /-- P01: the seller gave the consumer a written statement of the terms and conditions. -/
  gaveWrittenStatement : Bool := false
  /-- P02: the statement states the amount of the deposit received. -/
  statesDeposit : Bool := false
  /-- P03: the statement states the length of time the goods are held, as a period or a final payment due date. -/
  statesHoldPeriod : Bool := false
  /-- P04: the statement gives a specific description of the goods. -/
  statesGoodsDescription : Bool := false
  /-- P05: the statement gives the total purchase price including a separate listing of any handling or processing charges. -/
  statesTotalPriceWithCharges : Bool := false
  /-- P06: the statement gives any other terms and conditions of the agreement. True if there are none. -/
  statesOtherTerms : Bool := false
  /-- P07: the statement says the seller will refund any layaway deposit and subsequent payments if, before the end of the layaway period, the goods become unavailable in the same condition as at sale. -/
  statesRefundTerm : Bool := false
  deriving DecidableEq, Repr

/-- Number of the six required items (P02-P07) missing from the statement; 6 if no written statement was given; 0 if the duty does not arise (no layaway permitted or no agreement entered). Does NOT cover penalties or remedies. -/
/- P01: "Any retail seller which permits consumers to lay away consumer goods shall provide to any consumer entering into a layaway agreement with the seller a written statement of the terms and conditions of the agreement, including the following information:"
   P02-P07: (1) deposit amount; (2) length of time held or final payment date; (3) specific description of goods; (4) total price with separate listing of handling or processing charges;
   (5) any other terms and conditions; (6) that the seller will refund any deposit and payments if the goods become unavailable in the same condition. -/
def missingItems (c : Case) : Nat :=
  if !(c.permitsLayaway && c.agreementEntered) then 0
  else if !c.gaveWrittenStatement then 6
  else
    (if c.statesDeposit then 0 else 1)
    + (if c.statesHoldPeriod then 0 else 1)
    + (if c.statesGoodsDescription then 0 else 1)
    + (if c.statesTotalPriceWithCharges then 0 else 1)
    + (if c.statesOtherTerms then 0 else 1)
    + (if c.statesRefundTerm then 0 else 1)

-- Tests
#guard missingItems {} = 0
#guard missingItems { permitsLayaway := true } = 0
#guard missingItems { agreementEntered := true } = 0
#guard missingItems { permitsLayaway := true, agreementEntered := true } = 6
#guard missingItems { permitsLayaway := true, agreementEntered := true, gaveWrittenStatement := true } = 6
#guard missingItems { permitsLayaway := true, agreementEntered := true, gaveWrittenStatement := true, statesDeposit := true, statesHoldPeriod := true, statesGoodsDescription := true, statesTotalPriceWithCharges := true, statesOtherTerms := true, statesRefundTerm := true } = 0
#guard missingItems { permitsLayaway := true, agreementEntered := true, gaveWrittenStatement := true, statesDeposit := true, statesHoldPeriod := true, statesGoodsDescription := true, statesTotalPriceWithCharges := true, statesOtherTerms := true } = 1
#guard missingItems { permitsLayaway := true, agreementEntered := true, gaveWrittenStatement := true, statesDeposit := true, statesHoldPeriod := true } = 4
#guard missingItems { permitsLayaway := false, agreementEntered := true, gaveWrittenStatement := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no layaway, no agreement (P01): duty does not arise
#guard (missingItems ({} : Case) == 0)

-- permits layaway, no agreement (P01): no consumer entering agreement
#guard (missingItems ({ permitsLayaway := true } : Case) == 0)

-- agreement but seller not layaway retailer (P01): duty applies to sellers permitting layaway
#guard (missingItems ({ agreementEntered := true } : Case) == 0)

-- no written statement (P01): nothing provided
#guard (missingItems ({ permitsLayaway := true, agreementEntered := true } : Case) == 6)

-- no written statement, item flags set (P01): no written statement given
#guard (missingItems ({ permitsLayaway := true, agreementEntered := true, statesDeposit := true, statesHoldPeriod := true, statesGoodsDescription := true, statesTotalPriceWithCharges := true, statesOtherTerms := true, statesRefundTerm := true } : Case) == 6)

-- complete statement (P01 P02 P03 P04 P05 P06 P07): all six items
#guard (missingItems ({ permitsLayaway := true, agreementEntered := true, gaveWrittenStatement := true, statesDeposit := true, statesHoldPeriod := true, statesGoodsDescription := true, statesTotalPriceWithCharges := true, statesOtherTerms := true, statesRefundTerm := true } : Case) == 0)

-- empty statement (P01 P02 P03 P04 P05 P06 P07): none of the six
#guard (missingItems ({ permitsLayaway := true, agreementEntered := true, gaveWrittenStatement := true } : Case) == 6)

-- missing refund term (P07): item (6) missing
#guard (missingItems ({ permitsLayaway := true, agreementEntered := true, gaveWrittenStatement := true, statesDeposit := true, statesHoldPeriod := true, statesGoodsDescription := true, statesTotalPriceWithCharges := true, statesOtherTerms := true } : Case) == 1)

-- missing deposit and price (P02 P05): items (1) and (4) missing
#guard (missingItems ({ permitsLayaway := true, agreementEntered := true, gaveWrittenStatement := true, statesHoldPeriod := true, statesGoodsDescription := true, statesOtherTerms := true, statesRefundTerm := true } : Case) == 2)

-- missing hold period (P03): item (2) missing
#guard (missingItems ({ permitsLayaway := true, agreementEntered := true, gaveWrittenStatement := true, statesDeposit := true, statesGoodsDescription := true, statesTotalPriceWithCharges := true, statesOtherTerms := true, statesRefundTerm := true } : Case) == 1)

-- missing description and other terms (P04 P06): items (3) and (5) missing
#guard (missingItems ({ permitsLayaway := true, agreementEntered := true, gaveWrittenStatement := true, statesDeposit := true, statesHoldPeriod := true, statesTotalPriceWithCharges := true, statesRefundTerm := true } : Case) == 2)

-- missing other terms only (P06): item (5) missing
#guard (missingItems ({ permitsLayaway := true, agreementEntered := true, gaveWrittenStatement := true, statesDeposit := true, statesHoldPeriod := true, statesGoodsDescription := true, statesTotalPriceWithCharges := true, statesRefundTerm := true } : Case) == 1)

-- only deposit stated (P02 P03 P04 P05 P06 P07): five of six missing
#guard (missingItems ({ permitsLayaway := true, agreementEntered := true, gaveWrittenStatement := true, statesDeposit := true } : Case) == 5)

end CaliforniaLaw.CIV.S1749
