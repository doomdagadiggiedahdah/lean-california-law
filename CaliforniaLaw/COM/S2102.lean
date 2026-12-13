/-!
# Commercial Code § 2102

Status: **passed**

## The law

Stats. 2023, Ch. 210, Sec. 5 (SB 95, 2023-24 session). In force from 2024-01-01.

**P01** (a) Unless the context otherwise requires, and except as provided in subdivision (c), this division applies to transactions in
goods and, in the case of a hybrid transaction, it applies to the extent provided in subdivision (b).

**P02** (b) In a hybrid transaction:

**P03** (1) If the sale-of-goods aspects do not predominate, only the provisions of this division which relate primarily to the sale-of-goods aspects of the transaction apply, and the provisions that relate primarily to the transaction as a whole do not apply.

**P04** (2) If the sale-of-goods aspects predominate, this division applies to the transaction but does not preclude application in appropriate circumstances of other law to aspects of the transaction which do not relate to the sale of goods.

**P05** (c) This division does not:

**P06** (1) Apply to a transaction that, even though in the form of an unconditional contract to sell or present sale, operates only to create a security interest; or

**P07** (2) Impair or repeal a statute regulating sales to consumers, farmers, or other specified classes of buyers.
-/

/-!
## Choices made where the text is open

- "Unless the context otherwise requires" in (a): does it displace the whole division, or only particular provisions? Plainest reading used: whole division does not apply.
- Does the security-interest exclusion in (c)(1) also remove the sale-of-goods provisions of a hybrid transaction? Plainest reading used: yes, not applicable at all.
- Whether sale-of-goods aspects "predominate" is a court question; taken as a given flag.
- If the transaction is a hybrid but involvesGoods is false, the model says the division does not apply; the header may want hybrids to imply goods.
- isHybrid true but involvesGoods false: a hybrid transaction necessarily has goods aspects, so the flags conflict; result unclear.
-/

/-!
## Points a checker marked as unclear or missing

- 'Unless the context otherwise requires' is modelled as switching the division off entirely. The words could also allow a partial displacement. Treating it as a full switch-off is a fair reading.
- A hybrid transaction with involvesGoods = false (e.g. coverage {isHybrid := true, saleOfGoodsPredominates := true}) gives doesNotApply. A hybrid whose sale-of-goods aspects predominate necessarily involves goods, so that input contradicts itself, and the field doc tells users to set involvesGoods when there are sale-of-goods aspects. Not counted as a counterexample, but the code could derive involvesGoods from isHybrid.
-/

namespace CaliforniaLaw.COM.S2102

/-- How far Division 2 applies. -/
inductive Coverage where
  /-- The whole division applies. -/
  | wholeDivision
  /-- Only provisions relating primarily to the sale-of-goods aspects apply (P03). -/
  | saleOfGoodsProvisionsOnly
  /-- The division does not apply. -/
  | doesNotApply
  deriving DecidableEq, Repr

/-- Facts about a transaction (COM 2102). -/
structure Case where
  /-- P01: the transaction is a transaction in goods (or has sale-of-goods aspects). -/
  involvesGoods : Bool := false
  /-- P01, P02: the transaction is a hybrid transaction (goods combined with other things). -/
  isHybrid : Bool := false
  /-- P03, P04: in a hybrid transaction, the sale-of-goods aspects predominate. -/
  saleOfGoodsPredominates : Bool := false
  /-- P06: the transaction, though in the form of an unconditional contract to sell or present sale, operates only to create a security interest. -/
  operatesOnlyAsSecurityInterest : Bool := false
  /-- P01: the context otherwise requires that the division not apply. -/
  contextOtherwiseRequires : Bool := false
  deriving DecidableEq, Repr

/-- How far the division applies to the transaction. Does NOT cover application of other law to non-goods aspects (P04) or whether a consumer-sales statute is impaired (P07, which the division never does). -/
-- P01: "Unless the context otherwise requires, and except as provided in subdivision (c), this
-- division applies to transactions in goods and, in the case of a hybrid transaction, it applies
-- to the extent provided in subdivision (b)."
-- P03: "If the sale-of-goods aspects do not predominate, only the provisions of this division
-- which relate primarily to the sale-of-goods aspects of the transaction apply".
-- P04: "If the sale-of-goods aspects predominate, this division applies to the transaction".
-- P06: "This division does not ... Apply to a transaction that ... operates only to create a
-- security interest".
-- Reading: "unless the context otherwise requires" is taken to switch the division off entirely
-- (see the open points above). The security-interest exclusion applies to hybrids as well.
def coverage (c : Case) : Coverage :=
  if c.operatesOnlyAsSecurityInterest then Coverage.doesNotApply
  else if c.contextOtherwiseRequires then Coverage.doesNotApply
  else if !c.involvesGoods then Coverage.doesNotApply
  else if c.isHybrid then
    (if c.saleOfGoodsPredominates then Coverage.wholeDivision
     else Coverage.saleOfGoodsProvisionsOnly)
  else Coverage.wholeDivision

#guard coverage { involvesGoods := true } = Coverage.wholeDivision
#guard coverage {} = Coverage.doesNotApply
#guard coverage { involvesGoods := true, isHybrid := true, saleOfGoodsPredominates := true } = Coverage.wholeDivision
#guard coverage { involvesGoods := true, isHybrid := true, saleOfGoodsPredominates := false } = Coverage.saleOfGoodsProvisionsOnly
#guard coverage { involvesGoods := true, operatesOnlyAsSecurityInterest := true } = Coverage.doesNotApply
#guard coverage { involvesGoods := true, isHybrid := true, saleOfGoodsPredominates := true, operatesOnlyAsSecurityInterest := true } = Coverage.doesNotApply
#guard coverage { involvesGoods := true, contextOtherwiseRequires := true } = Coverage.doesNotApply
#guard coverage { involvesGoods := true, isHybrid := true, contextOtherwiseRequires := true } = Coverage.doesNotApply
#guard coverage { isHybrid := true, saleOfGoodsPredominates := true } = Coverage.doesNotApply
#guard coverage { involvesGoods := true, saleOfGoodsPredominates := false } = Coverage.wholeDivision

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plain goods transaction (P01): division applies to transactions in goods
#guard (coverage {involvesGoods := true} == Coverage.wholeDivision)

-- not goods (P01): not a transaction in goods
#guard (coverage {} == Coverage.doesNotApply)

-- hybrid, goods predominate (P02 P04): division applies to the transaction
#guard (coverage {involvesGoods := true, isHybrid := true, saleOfGoodsPredominates := true} == Coverage.wholeDivision)

-- hybrid, goods do not predominate (P02 P03): only sale-of-goods provisions apply
#guard (coverage {involvesGoods := true, isHybrid := true} == Coverage.saleOfGoodsProvisionsOnly)

-- security interest only (P05 P06): (c)(1) exclusion
#guard (coverage {involvesGoods := true, operatesOnlyAsSecurityInterest := true} == Coverage.doesNotApply)

-- hybrid not predominate but security interest (P01 P03 P06): (a) is subject to (c)
#guard (coverage {involvesGoods := true, isHybrid := true, operatesOnlyAsSecurityInterest := true} == Coverage.doesNotApply)

-- hybrid predominate but security interest (P01 P04 P06): (c) exclusion overrides
#guard (coverage {involvesGoods := true, isHybrid := true, saleOfGoodsPredominates := true, operatesOnlyAsSecurityInterest := true} == Coverage.doesNotApply)

-- context otherwise requires (P01): unless the context otherwise requires
#guard (coverage {involvesGoods := true, contextOtherwiseRequires := true} == Coverage.doesNotApply)

-- hybrid not predominate, context requires (P01 P03): context qualifier governs all of (a)
#guard (coverage {involvesGoods := true, isHybrid := true, contextOtherwiseRequires := true} == Coverage.doesNotApply)

-- hybrid predominate, context requires (P01 P04): context qualifier governs all of (a)
#guard (coverage {involvesGoods := true, isHybrid := true, saleOfGoodsPredominates := true, contextOtherwiseRequires := true} == Coverage.doesNotApply)

-- predominates flag on non-hybrid (P01): not hybrid, plain goods transaction
#guard (coverage {involvesGoods := true, saleOfGoodsPredominates := true} == Coverage.wholeDivision)

-- no goods, security interest (P01 P06): neither goods nor outside exclusion
#guard (coverage {operatesOnlyAsSecurityInterest := true} == Coverage.doesNotApply)

-- plain goods is not partial (P01 P03): P03 limited to hybrids
#guard (coverage {involvesGoods := true} != Coverage.saleOfGoodsProvisionsOnly)

end CaliforniaLaw.COM.S2102
