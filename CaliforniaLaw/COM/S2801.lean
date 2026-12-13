/-!
# Commercial Code § 2801

Status: **passed**

## The law

Stats. 1970, Ch. 972. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** In any retail sale of goods, if the manufacturer or seller of the goods issues a written warranty or guarantee as to the condition or quality of all or part of the goods which requires the buyer to complete and return any form to the manufacturer or seller as proof of the purchase of the goods, such warranty or guarantee shall not be unenforceable solely because the buyer fails to complete or return the form.

**P02** This section does not relieve the buyer from proving the fact of purchase and the date thereof in any case in which such a fact is in issue.

**P03** The buyer must agree in writing to any waiver of this section for the waiver to be valid.

**P04** Any waiver by the buyer of the provisions of this section which is not in writing is contrary to public policy and shall be unenforceable and void.
-/

/-!
## Choices made where the text is open

- A written waiver is valid under P03 only if the buyer agreed in writing. P03 and P04 do not say whether other conditions (for example a knowing waiver) are needed. I treated a written agreement as enough.
- If the buyer did return the form, the warranty is not affected by this section. I return 0 ("section does not protect") in that case, which does not mean the warranty is unenforceable.
- Whether warrantyProtected is 1 or 0 when the buyer did complete and return the form (buyerFailedToReturnForm false): the section's protection is only needed on failure.
-/

/-!
## Points a checker marked as unclear or missing

- 'solely' (P01). The warranty may still be unenforceable on some other ground, and no field captures that. warrantyProtected only says this ground is removed.
- P02 (the buyer must still prove the fact and date of purchase) is not modeled.
-/

namespace CaliforniaLaw.COM.S2801

/-- A retail sale with a warranty (COM-2801). -/
structure Case where
  /-- The transaction is a retail sale of goods (P01). -/
  isRetailSaleOfGoods : Bool := true
  /-- The manufacturer or seller issued a written warranty or guarantee on condition or quality of all or part of the goods (P01). -/
  hasWrittenWarranty : Bool := true
  /-- The warranty requires the buyer to complete and return a form as proof of purchase (P01). -/
  requiresReturnForm : Bool := true
  /-- The buyer failed to complete or return the form (P01). -/
  buyerFailedToReturnForm : Bool := true
  /-- The buyer waived this section (P03, P04). -/
  buyerWaived : Bool := false
  /-- The buyer agreed to the waiver in writing (P03, P04). -/
  waiverInWriting : Bool := false
  deriving DecidableEq, Repr

-- "In any retail sale of goods, if the manufacturer or seller of the goods issues a written
-- warranty or guarantee as to the condition or quality of all or part of the goods which requires
-- the buyer to complete and return any form ... as proof of the purchase of the goods, such
-- warranty or guarantee shall not be unenforceable solely because the buyer fails to complete or
-- return the form."
def sectionApplies (c : Case) : Bool :=
  c.isRetailSaleOfGoods && c.hasWrittenWarranty && c.requiresReturnForm && c.buyerFailedToReturnForm

-- "The buyer must agree in writing to any waiver of this section for the waiver to be valid. Any
-- waiver by the buyer ... which is not in writing is contrary to public policy and shall be
-- unenforceable and void."
def validWaiver (c : Case) : Bool :=
  c.buyerWaived && c.waiverInWriting

/-- 1 if this section protects the warranty so it is not unenforceable solely because the form was not returned (section applies and no valid written waiver), else 0. Does not cover the buyer's burden to prove purchase and its date (P02). -/
-- Protected when the section applies and there is no valid (written) waiver.
def warrantyProtected (c : Case) : Nat :=
  if sectionApplies c && !validWaiver c then 1 else 0

#guard warrantyProtected {} = 1
#guard warrantyProtected { buyerWaived := true, waiverInWriting := true } = 0
#guard warrantyProtected { buyerWaived := true, waiverInWriting := false } = 1
#guard warrantyProtected { buyerWaived := false, waiverInWriting := true } = 1
#guard warrantyProtected { isRetailSaleOfGoods := false } = 0
#guard warrantyProtected { hasWrittenWarranty := false } = 0
#guard warrantyProtected { requiresReturnForm := false } = 0
#guard warrantyProtected { buyerFailedToReturnForm := false } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- basic protected (P01): retail sale, written warranty requiring form, form not returned, no waiver
#guard (warrantyProtected {} == 1)

-- not retail sale (P01): section applies only to retail sales of goods
#guard (warrantyProtected {isRetailSaleOfGoods := false} == 0)

-- no written warranty (P01): requires a written warranty or guarantee
#guard (warrantyProtected {hasWrittenWarranty := false} == 0)

-- no form requirement (P01): section addresses warranties requiring a return form
#guard (warrantyProtected {requiresReturnForm := false} == 0)

-- written waiver (P03): written waiver is valid
#guard (warrantyProtected {buyerWaived := true, waiverInWriting := true} == 0)

-- oral waiver (P03 P04): unwritten waiver is void
#guard (warrantyProtected {buyerWaived := true, waiverInWriting := false} == 1)

-- no waiver, writing flag stray (P03): no waiver occurred
#guard (warrantyProtected {buyerWaived := false, waiverInWriting := true} == 1)

-- oral waiver but not retail (P01 P04): section does not apply
#guard (warrantyProtected {isRetailSaleOfGoods := false, buyerWaived := true} == 0)

-- no warranty and no form (P01): section does not apply
#guard (warrantyProtected {hasWrittenWarranty := false, requiresReturnForm := false} == 0)

-- written waiver, not retail (P01 P03): section does not apply either way
#guard (warrantyProtected {isRetailSaleOfGoods := false, buyerWaived := true, waiverInWriting := true} == 0)

-- oral waiver, no written warranty (P01 P04): section does not apply
#guard (warrantyProtected {hasWrittenWarranty := false, buyerWaived := true} == 0)

-- written waiver, no form requirement (P01 P03): section does not apply
#guard (warrantyProtected {requiresReturnForm := false, buyerWaived := true, waiverInWriting := true} == 0)

end CaliforniaLaw.COM.S2801
