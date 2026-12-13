/-!
# Commercial Code § 2512

Status: **passed**

## The law

Stats. 1996, Ch. 176, Sec. 5 (SB 1599, 1995-96 session). In force from 1997-01-01.

**P01** (1) Where the contract requires payment before inspection nonconformity of the goods does not excuse the buyer from so making payment unless (a) the nonconformity appears without inspection or (b) despite tender of the required documents the circumstances would justify injunction against honor under this code (subdivision (b) of Section 5109).

**P02** (2) Payment pursuant to subdivision (1) does not constitute an acceptance of goods or impair the buyer’s right to inspect or any of his
remedies.
-/

/-!
## Points a checker marked as unclear or missing

- nonconformityDoesNotExcusePayment returns false when goods conform; the section only addresses whether nonconformity excuses payment, so this is a fair scoping choice.
-/

namespace CaliforniaLaw.COM.S2512

/-- Facts about a sale of goods where the buyer may have to pay before inspection. -/
structure Case where
  /-- The contract requires payment before inspection (P01). -/
  paymentRequiredBeforeInspection : Bool := false
  /-- The goods are nonconforming (P01). -/
  goodsNonconforming : Bool := false
  /-- The nonconformity appears without inspection (P01(a)). -/
  nonconformityAppearsWithoutInspection : Bool := false
  /-- Despite tender of the required documents, circumstances would justify an injunction against honor under Section 5109(b); one yes/no field decided by that section (P01(b)). -/
  injunctionAgainstHonorJustified : Bool := false
  /-- The buyer actually made payment pursuant to subdivision (1) (P02). -/
  buyerPaidUnderSubdivision1 : Bool := false
  deriving DecidableEq, Repr

/-- True if the buyer is NOT excused from making the payment because of nonconformity: the contract requires payment before inspection, the goods are nonconforming, and neither exception (a) nor (b) applies (P01). False otherwise. Does NOT cover other grounds to withhold payment. -/
-- "Where the contract requires payment before inspection nonconformity of the goods
-- does not excuse the buyer from so making payment unless (a) the nonconformity
-- appears without inspection or (b) despite tender of the required documents the
-- circumstances would justify injunction against honor ..."
-- Either exception (a) or (b) alone is enough to excuse.
def nonconformityDoesNotExcusePayment (c : Case) : Bool :=
  c.paymentRequiredBeforeInspection && c.goodsNonconforming
    && !c.nonconformityAppearsWithoutInspection && !c.injunctionAgainstHonorJustified

/-- True if the buyer's payment under subdivision (1) counts as an acceptance of the goods or impairs the buyer's right to inspect or any remedy (P02): always false when the buyer paid under subdivision (1); false when no such payment was made too, since the section is silent there. Does NOT cover acceptance by other conduct. -/
-- "Payment pursuant to subdivision (1) does not constitute an acceptance of goods or
-- impair the buyer's right to inspect or any of his remedies."
def paymentImpairsBuyer (c : Case) : Bool := !c.buyerPaidUnderSubdivision1 && false

#guard nonconformityDoesNotExcusePayment ({ paymentRequiredBeforeInspection := true, goodsNonconforming := true } : Case) == true
#guard nonconformityDoesNotExcusePayment ({ paymentRequiredBeforeInspection := true, goodsNonconforming := true, nonconformityAppearsWithoutInspection := true } : Case) == false
#guard nonconformityDoesNotExcusePayment ({ paymentRequiredBeforeInspection := true, goodsNonconforming := true, injunctionAgainstHonorJustified := true } : Case) == false
#guard nonconformityDoesNotExcusePayment ({ paymentRequiredBeforeInspection := true, goodsNonconforming := true, nonconformityAppearsWithoutInspection := true, injunctionAgainstHonorJustified := true } : Case) == false
#guard nonconformityDoesNotExcusePayment ({ goodsNonconforming := true } : Case) == false
#guard nonconformityDoesNotExcusePayment ({ paymentRequiredBeforeInspection := true } : Case) == false
#guard nonconformityDoesNotExcusePayment ({} : Case) == false
#guard paymentImpairsBuyer ({ buyerPaidUnderSubdivision1 := true } : Case) == false
#guard paymentImpairsBuyer ({} : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- pay before inspection, hidden nonconformity (P01): neither exception applies
#guard (nonconformityDoesNotExcusePayment {paymentRequiredBeforeInspection := true, goodsNonconforming := true} == true)

-- nonconformity visible without inspection (P01): exception (a)
#guard (nonconformityDoesNotExcusePayment {paymentRequiredBeforeInspection := true, goodsNonconforming := true, nonconformityAppearsWithoutInspection := true} == false)

-- injunction against honor justified (P01): exception (b)
#guard (nonconformityDoesNotExcusePayment {paymentRequiredBeforeInspection := true, goodsNonconforming := true, injunctionAgainstHonorJustified := true} == false)

-- both exceptions (P01): either exception excuses
#guard (nonconformityDoesNotExcusePayment {paymentRequiredBeforeInspection := true, goodsNonconforming := true, nonconformityAppearsWithoutInspection := true, injunctionAgainstHonorJustified := true} == false)

-- no pay-before-inspection term (P01): rule only where contract requires payment before inspection
#guard (nonconformityDoesNotExcusePayment {paymentRequiredBeforeInspection := false, goodsNonconforming := true} == false)

-- goods conform (P01): no nonconformity per definition
#guard (nonconformityDoesNotExcusePayment {paymentRequiredBeforeInspection := true, goodsNonconforming := false} == false)

-- default (P01): nothing met
#guard (nonconformityDoesNotExcusePayment {} == false)

-- no pay-before term, visible defect (P01): rule does not apply
#guard (nonconformityDoesNotExcusePayment {paymentRequiredBeforeInspection := false, goodsNonconforming := true, nonconformityAppearsWithoutInspection := true} == false)

-- paid under (1), not acceptance (P02): payment not acceptance, no impairment
#guard (paymentImpairsBuyer {paymentRequiredBeforeInspection := true, goodsNonconforming := true, buyerPaidUnderSubdivision1 := true} == false)

-- paid under (1), conforming goods (P02): payment does not impair rights
#guard (paymentImpairsBuyer {paymentRequiredBeforeInspection := true, buyerPaidUnderSubdivision1 := true} == false)

-- no payment (P02): header: false when no payment
#guard (paymentImpairsBuyer {} == false)

-- paid, visible defect (P01 P02): payment never impairs remedies
#guard (paymentImpairsBuyer {paymentRequiredBeforeInspection := true, goodsNonconforming := true, nonconformityAppearsWithoutInspection := true, buyerPaidUnderSubdivision1 := true} == false)

-- paid and must pay together (P01 P02): must pay, but keeps remedies
#guard (nonconformityDoesNotExcusePayment {paymentRequiredBeforeInspection := true, goodsNonconforming := true, buyerPaidUnderSubdivision1 := true} == true && paymentImpairsBuyer {paymentRequiredBeforeInspection := true, goodsNonconforming := true, buyerPaidUnderSubdivision1 := true} == false)

end CaliforniaLaw.COM.S2512
