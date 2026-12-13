/-!
# Civil Code § 1741

Status: **passed**

## The law

Stats. 1982, Ch. 1320, Sec. 2. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** This title shall apply to any fine art multiple when offered for sale or sold at wholesale or retail for one hundred dollars ($100) or more, exclusive of any frame.
-/

/-!
## Choices made where the text is open

- "One hundred dollars or more, exclusive of any frame": I take it that the price excluding the frame must be at least $100. It could also mean the frame is excluded only when sold separately; the header gives a separate frame price, so I subtract it.
- Wholesale versus retail: the same $100 test applies to both; the text has one amount.
- Whether "offered for sale" counts when no price is yet fixed is not stated; I use the stated price.
-/

namespace CaliforniaLaw.CIV.S1741

/-- Facts about one item. -/
structure Case where
  /-- The item is a fine art multiple (as defined elsewhere in the title; one yes/no field) (P01). -/
  isFineArtMultiple : Bool := false
  /-- The item is offered for sale or sold, at wholesale or retail (P01). -/
  offeredOrSold : Bool := false
  /-- Price at which it is offered or sold, in cents, including any frame (P01). -/
  priceCents : Nat := 0
  /-- Price of any frame included in the price, in cents; excluded from the $100 test (P01). -/
  frameCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether this title applies to the item: it is a fine art multiple offered or sold at $100 (10000 cents) or more, excluding any frame. Not covered: what the title requires of sellers. -/
-- "This title shall apply to any fine art multiple when offered for sale or sold at wholesale or retail for one hundred
-- dollars ($100) or more, exclusive of any frame."
-- Reading: the price less the frame must be at least 10000 cents (exactly $100 counts).
def titleApplies (c : Case) : Bool :=
  c.isFineArtMultiple && c.offeredOrSold && decide (10000 + c.frameCents ≤ c.priceCents)

-- Tests
def okCase : Case :=
  { isFineArtMultiple := true, offeredOrSold := true, priceCents := 10000 }

#guard titleApplies okCase == true
#guard titleApplies { okCase with priceCents := 9999 } == false
#guard titleApplies { okCase with priceCents := 10001 } == true
#guard titleApplies { okCase with isFineArtMultiple := false } == false
#guard titleApplies { okCase with offeredOrSold := false } == false
#guard titleApplies { okCase with priceCents := 12000, frameCents := 2000 } == true
#guard titleApplies { okCase with priceCents := 11999, frameCents := 2000 } == false
#guard titleApplies { okCase with priceCents := 12001, frameCents := 2000 } == true
#guard titleApplies { okCase with priceCents := 500, frameCents := 600 } == false
#guard titleApplies {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly $100 no frame (P01): $100 or more includes exactly $100
#guard (titleApplies {isFineArtMultiple := true, offeredOrSold := true, priceCents := 10000, frameCents := 0} == true)

-- $99.99 no frame (P01): one cent under $100
#guard (titleApplies {isFineArtMultiple := true, offeredOrSold := true, priceCents := 9999, frameCents := 0} == false)

-- $100.01 no frame (P01): over $100
#guard (titleApplies {isFineArtMultiple := true, offeredOrSold := true, priceCents := 10001, frameCents := 0} == true)

-- $120 with $20 frame (P01): exclusive of frame = exactly $100
#guard (titleApplies {isFineArtMultiple := true, offeredOrSold := true, priceCents := 12000, frameCents := 2000} == true)

-- $120 with $20.01 frame (P01): exclusive of frame = $99.99
#guard (titleApplies {isFineArtMultiple := true, offeredOrSold := true, priceCents := 12000, frameCents := 2001} == false)

-- $120 with $19.99 frame (P01): exclusive of frame = $100.01
#guard (titleApplies {isFineArtMultiple := true, offeredOrSold := true, priceCents := 12000, frameCents := 1999} == true)

-- $150 with $60 frame (P01): total over $100 but only $90 without frame
#guard (titleApplies {isFineArtMultiple := true, offeredOrSold := true, priceCents := 15000, frameCents := 6000} == false)

-- not a fine art multiple (P01): applies only to fine art multiples
#guard (titleApplies {isFineArtMultiple := false, offeredOrSold := true, priceCents := 50000, frameCents := 0} == false)

-- not offered or sold (P01): must be offered for sale or sold
#guard (titleApplies {isFineArtMultiple := true, offeredOrSold := false, priceCents := 50000, frameCents := 0} == false)

-- neither multiple nor offered (P01): both conditions missing
#guard (titleApplies {isFineArtMultiple := false, offeredOrSold := false, priceCents := 50000, frameCents := 0} == false)

-- large price multiple offered (P01): $9,950 exclusive of frame
#guard (titleApplies {isFineArtMultiple := true, offeredOrSold := true, priceCents := 1000000, frameCents := 5000} == true)

-- zero price (P01): under $100
#guard (titleApplies {isFineArtMultiple := true, offeredOrSold := true, priceCents := 0, frameCents := 0} == false)

end CaliforniaLaw.CIV.S1741
