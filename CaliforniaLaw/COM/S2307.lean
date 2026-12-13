/-!
# Commercial Code § 2307

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** Unless otherwise agreed all goods called for by a contract for sale must be tendered in a single delivery and payment is due only on such tender but where the circumstances give either party the right to make or demand delivery in lots the price if it can be apportioned may be demanded for each lot.
-/

/-!
## Choices made where the text is open

- "may be demanded for each lot": read as due for each tendered lot (the "payment is due only on such tender" idea applied per lot). Whether a lot's price is due before that lot is tendered is not decided; read as no.
- If lots are allowed but the price cannot be apportioned, I read the single-delivery rule as applying: nothing due until allGoodsTendered. The text does not say this.
- When every lot has been tendered one by one, allGoodsTendered is not inferred from the lots; in the lots case the sum of tendered lot prices is used and may differ from totalPriceCents.
- "Unless otherwise agreed" is taken to cover the whole section, so when agreed otherwise the result is none even if lots are allowed.
- The list of facts has no field for a partial agreement (e.g. agreed on delivery but not on payment); assumed to be one flag.
- Whether, with a right to deliver in lots and an apportionable price, the price of a lot not yet tendered may be demanded; the section says the price "may be demanded for each lot" without saying tender of that lot is required.
- What is due when there is a right to deliver in lots but the price cannot be apportioned.
- What is due with a lot right and apportionable price but an empty list of lots.
-/

/-!
## Points a checker marked as unclear or missing

- with the lot right but an unapportionable price, the code requires tender of all goods before any payment is due. That is a fair reading of 'the price if it can be apportioned'.
- if there is a lot right but the price cannot be apportioned, and every lot has been tendered over separate deliveries, allGoodsTendered ('in a single delivery') is false and the code returns 0. The section does not clearly say when the whole price falls due in that case.
- nothing checks that the lot prices add up to totalPriceCents.
-/

namespace CaliforniaLaw.COM.S2307

/-- One lot of goods under a contract for sale (P01). -/
structure Lot where
  /-- Price allocated to this lot, in cents (P01). -/
  priceCents : Nat := 0
  /-- This lot has been tendered (P01). -/
  tendered : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a contract for sale of goods (P01). -/
structure Case where
  /-- Total contract price in cents (P01). -/
  totalPriceCents : Nat := 0
  /-- The parties agreed otherwise than the single-delivery / payment-on-tender rule (P01). -/
  agreedOtherwise : Bool := false
  /-- The circumstances give either party the right to make or demand delivery in lots (P01). -/
  lotRight : Bool := false
  /-- The price can be apportioned among the lots (P01). -/
  priceApportionable : Bool := false
  /-- All the goods called for by the contract have been tendered in a single delivery (P01). -/
  allGoodsTendered : Bool := false
  /-- The lots, with their apportioned prices and tender status; used only when lots are allowed (P01). -/
  lots : List Lot := []
  deriving DecidableEq, Repr

-- Sum of the prices of the lots that have been tendered.
def lotsTenderedTotal (ls : List Lot) : Nat :=
  ls.foldl (fun acc l => if l.tendered then acc + l.priceCents else acc) 0

/-- Amount of the price, in cents, that the seller may currently demand as due. `none` if the parties agreed otherwise (the section does not decide). Does not cover interest, remedies or buyer's rights. -/
-- "Unless otherwise agreed all goods called for by a contract for sale must be tendered in a
-- single delivery and payment is due only on such tender but where the circumstances give either
-- party the right to make or demand delivery in lots the price if it can be apportioned may be
-- demanded for each lot."
-- Reading: once all goods are tendered the whole price is due. Otherwise, if lots are allowed and
-- the price can be apportioned, the price of each tendered lot is due. Otherwise nothing is due.
def paymentDueCents (c : Case) : Option Nat :=
  if c.agreedOtherwise then none
  else if c.allGoodsTendered then some c.totalPriceCents
  else if c.lotRight && c.priceApportionable then some (lotsTenderedTotal c.lots)
  else some 0

#guard paymentDueCents { agreedOtherwise := true, totalPriceCents := 1000, allGoodsTendered := true } == none
#guard paymentDueCents { totalPriceCents := 1000, allGoodsTendered := true } == some 1000
#guard paymentDueCents { totalPriceCents := 1000 } == some 0
#guard paymentDueCents { totalPriceCents := 1000, lotRight := true, priceApportionable := true, allGoodsTendered := true } == some 1000
def lotA (t : Bool) : Lot := { priceCents := 400, tendered := t }
def lotB (t : Bool) : Lot := { priceCents := 600, tendered := t }
#guard paymentDueCents { totalPriceCents := 1000, lotRight := true, priceApportionable := true, lots := [lotA true, lotB false] } == some 400
#guard paymentDueCents { totalPriceCents := 1000, lotRight := true, priceApportionable := true, lots := [lotA true, lotB true] } == some 1000
#guard paymentDueCents { totalPriceCents := 1000, lotRight := true, priceApportionable := true, lots := [lotA false, lotB false] } == some 0
#guard paymentDueCents { totalPriceCents := 1000, lotRight := true, priceApportionable := false, lots := [lotA true] } == some 0
#guard paymentDueCents { totalPriceCents := 1000, lotRight := false, priceApportionable := true, lots := [lotA true] } == some 0
#guard paymentDueCents { totalPriceCents := 0, allGoodsTendered := true } == some 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- agreed otherwise (P01): unless otherwise agreed; section does not decide
#guard (paymentDueCents {totalPriceCents := 100000, agreedOtherwise := true} == (none : Option Nat))

-- agreed otherwise with lot right (P01): agreement governs
#guard (paymentDueCents {totalPriceCents := 100000, agreedOtherwise := true, lotRight := true, priceApportionable := true, lots := [⟨100000, true⟩]} == (none : Option Nat))

-- agreed otherwise with full tender (P01): agreement governs
#guard (paymentDueCents {totalPriceCents := 100000, agreedOtherwise := true, allGoodsTendered := true} == (none : Option Nat))

-- single delivery tendered (P01): payment due on tender of all goods
#guard (paymentDueCents {totalPriceCents := 100000, allGoodsTendered := true} == some 100000)

-- single delivery not tendered (P01): payment due only on tender
#guard (paymentDueCents {totalPriceCents := 100000} == some 0)

-- single delivery tendered, 1 cent (P01): full price on tender
#guard (paymentDueCents {totalPriceCents := 1, allGoodsTendered := true} == some 1)

-- lots all tendered, two lots (P01): price demandable for each lot: 30000 + 70000
#guard (paymentDueCents {totalPriceCents := 100000, lotRight := true, priceApportionable := true, lots := [⟨30000, true⟩, ⟨70000, true⟩]} == some 100000)

-- lots all tendered, one lot (P01): price of the lot
#guard (paymentDueCents {totalPriceCents := 25000, lotRight := true, priceApportionable := true, lots := [⟨25000, true⟩]} == some 25000)

-- lots all tendered, three lots (P01): 10000 + 20000 + 30000
#guard (paymentDueCents {totalPriceCents := 60000, lotRight := true, priceApportionable := true, lots := [⟨10000, true⟩, ⟨20000, true⟩, ⟨30000, true⟩]} == some 60000)

-- no lot right, lots listed, not tendered (P01): single delivery rule; nothing tendered as a whole
#guard (paymentDueCents {totalPriceCents := 100000, priceApportionable := true, lots := [⟨30000, true⟩, ⟨70000, false⟩]} == some 0)

-- no lot right, apportionable, all tendered (P01): single delivery rule applies
#guard (paymentDueCents {totalPriceCents := 100000, priceApportionable := true, allGoodsTendered := true} == some 100000)

-- no lot right, apportionable, not tendered (P01): payment due only on tender
#guard (paymentDueCents {totalPriceCents := 80000, priceApportionable := true} == some 0)

-- lot right but full single tender ignored when all lots tendered (P01): 20000 + 30000
#guard (paymentDueCents {totalPriceCents := 50000, lotRight := true, priceApportionable := true, lots := [⟨20000, true⟩, ⟨30000, true⟩]} == some 50000)

-- audit 1 case 0 (whole section): All the goods have been tendered, so the whole price is due on that tender. The lot clause only allows payment lot by lot; it does not lower what is due once everything has been tendered, so 1000 is due.
#guard (paymentDueCents { totalPriceCents := 1000, lotRight := true, priceApportionable := true, allGoodsTendered := true } == some 1000)

end CaliforniaLaw.COM.S2307
