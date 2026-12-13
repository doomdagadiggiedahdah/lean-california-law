/-!
# Civil Code § 3354

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** In estimating damages, except as provided by Sections 3355 and 3356, the value of property, to a buyer or owner thereof, deprived of its possession, is deemed to be the price at which he might have bought an equivalent thing in the market nearest to the place where the property ought to have been put into his possession, and at such time after the breach of duty upon which his right to damages is founded as would suffice, with reasonable diligence, for him to make such a purchase.
-/

/-!
## Choices made where the text is open

- "At such time ... as would suffice": I treat only quotes at exactly the sufficient number of days as usable; should earlier or later quotes be allowed or the nearest by time chosen?
- If two markets are equally near with different prices, which governs? I take the first listed.
- "Nearest market" is assumed to be nearest among quotes at the right time, not nearest overall.
- Whether Sections 3355/3356 apply is taken as a given fact (otherSectionGoverns).
- The nearest market has a quote only on another day while a farther market has a quote at the right day: use the farther market's price, or no quote.
- Two quotes at the same nearest distance and right day with different prices.
-/

/-!
## Points a checker marked as unclear or missing

- Ties in distance (two equally near markets with different prices): code takes the first listed quote; the text gives no tie-break.
- when several quotes from the nearest distance match the sufficient day, the code takes the lowest price. The section does not say how to choose between several prices in the nearest market, or between two markets equally near. 'The price at which he might have bought' supports the lowest price.
- if the nearest market has no quote for the sufficient day, the code returns noQuote rather than using a farther market. This follows the words 'the market nearest', since the missing price is a matter of evidence.
- the section applies to a 'buyer or owner' who is 'deprived of its possession', but there are no fields for either condition. The caller must ensure they hold.
-/

namespace CaliforniaLaw.CIV.S3354

/-- A price observed in some market for an equivalent thing. (P01) -/
structure MarketQuote where
  /-- Distance in meters from this market to the place where the property ought to have been put into the owner's possession. (P01) -/
  distanceMeters : Nat := 0
  /-- Days after the breach of duty at which the equivalent could be bought. (P01) -/
  daysAfterBreach : Nat := 0
  /-- Price of an equivalent thing, in cents. (P01) -/
  priceCents : Nat := 0
  deriving DecidableEq, Repr

/-- Facts for valuing property to a buyer or owner deprived of possession. -/
structure Case where
  /-- Sections 3355 or 3356 provide a different rule for this case (a question left to those sections). (P01) -/
  otherSectionGoverns : Bool := false
  /-- Days after the breach of duty that would suffice, with reasonable diligence, to buy an equivalent. (P01) -/
  daysSufficientToBuy : Nat := 0
  /-- Known market prices, each with distance and timing. (P01) -/
  quotes : List MarketQuote := []
  deriving DecidableEq, Repr

/-- Result of the valuation. -/
inductive Value where
  /-- Value in cents under this section. -/
  | cents (n : Nat)
  /-- Section 3355 or 3356 governs instead. -/
  | otherSection
  /-- No matching market quote is available. -/
  | noQuote
  deriving DecidableEq, Repr

-- Helpers

/-- Quotes made at the time that would suffice, with reasonable diligence, to buy. -/
def matchingQuotes (c : Case) : List MarketQuote :=
  c.quotes.filter (fun q => q.daysAfterBreach == c.daysSufficientToBuy)

/-- Smallest distance among the quotes, if any. -/
def nearestDistance (qs : List MarketQuote) : Option Nat :=
  qs.foldl
    (fun acc q =>
      match acc with
      | none => some q.distanceMeters
      | some m => some (if q.distanceMeters < m then q.distanceMeters else m))
    none

/-- Lowest price among the quotes, if any (used only to break a tie of equal distance). -/
def lowestPrice (qs : List MarketQuote) : Option Nat :=
  qs.foldl
    (fun acc q =>
      match acc with
      | none => some q.priceCents
      | some m => some (if q.priceCents < m then q.priceCents else m))
    none

/-- Value of the property to the buyer or owner: the price of an equivalent in the market nearest to the place of required possession, at the day sufficient to buy. Does NOT compute total damages. -/
/- "In estimating damages, except as provided by Sections 3355 and 3356, the value of property, to a buyer or owner thereof, deprived of its possession, is deemed to be the price at which he might have bought an equivalent thing in the market nearest to the place where the property ought to have been put into his possession, and at such time after the breach of duty upon which his right to damages is founded as would suffice, with reasonable diligence, for him to make such a purchase."
   Reading: the section fixes the market (the nearest of all known quotes) and the time (the sufficient day). Take the nearest distance over ALL quotes, then use only quotes at that distance and at the sufficient day; if there is none, no quote (a farther market is never used). If several match, take the lowest price. -/
def valueToBuyer (c : Case) : Value :=
  if c.otherSectionGoverns then Value.otherSection
  else
    match nearestDistance c.quotes with
    | none => Value.noQuote
    | some m =>
        match lowestPrice ((matchingQuotes c).filter (fun q => q.distanceMeters == m)) with
        | none => Value.noQuote
        | some p => Value.cents p

-- Tests
def q (dist days price : Nat) : MarketQuote :=
  { distanceMeters := dist, daysAfterBreach := days, priceCents := price }

#guard valueToBuyer {} == Value.noQuote
#guard valueToBuyer { otherSectionGoverns := true } == Value.otherSection
#guard valueToBuyer { otherSectionGoverns := true, quotes := [q 0 0 100] } == Value.otherSection
#guard valueToBuyer { quotes := [q 0 0 100] } == Value.cents 100
-- timing boundary: one day before and one day after the sufficient day
#guard valueToBuyer { daysSufficientToBuy := 5, quotes := [q 0 4 100] } == Value.noQuote
#guard valueToBuyer { daysSufficientToBuy := 5, quotes := [q 0 6 100] } == Value.noQuote
#guard valueToBuyer { daysSufficientToBuy := 5, quotes := [q 0 5 100] } == Value.cents 100
-- nearest market wins
#guard valueToBuyer { daysSufficientToBuy := 5, quotes := [q 2000 5 50, q 1000 5 90, q 3000 5 10] } == Value.cents 90
#guard valueToBuyer { daysSufficientToBuy := 5, quotes := [q 1000 5 90, q 1001 5 10] } == Value.cents 90
#guard valueToBuyer { daysSufficientToBuy := 5, quotes := [q 1001 5 10, q 1000 5 90] } == Value.cents 90
-- nearest market has no quote at the right time: a farther market is not used
#guard valueToBuyer { daysSufficientToBuy := 5, quotes := [q 1 4 100, q 10 5 700] } == Value.noQuote
#guard valueToBuyer { daysSufficientToBuy := 5, quotes := [q 1 4 100, q 1 5 120, q 10 5 700] } == Value.cents 120
-- tie on distance: lowest price
#guard valueToBuyer { daysSufficientToBuy := 5, quotes := [q 1000 5 90, q 1000 5 80] } == Value.cents 80

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no quotes (P01): no market price known
#guard (valueToBuyer {daysSufficientToBuy := 10} == Value.noQuote)

-- other section governs (P01): except as provided by 3355 and 3356
#guard (valueToBuyer {otherSectionGoverns := true} == Value.otherSection)

-- other section governs despite matching quote (P01): exception takes priority
#guard (valueToBuyer {otherSectionGoverns := true, daysSufficientToBuy := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 10, priceCents := 5000}]} == Value.otherSection)

-- one quote at the right day (P01): price of equivalent at time sufficient to buy
#guard (valueToBuyer {daysSufficientToBuy := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 10, priceCents := 5000}]} == Value.cents 5000)

-- one quote a day late (P01): not at the right time
#guard (valueToBuyer {daysSufficientToBuy := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 11, priceCents := 5000}]} == Value.noQuote)

-- one quote a day early (P01): not at the right time
#guard (valueToBuyer {daysSufficientToBuy := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 9, priceCents := 5000}]} == Value.noQuote)

-- day zero at place (P01): immediate purchase at the place
#guard (valueToBuyer {daysSufficientToBuy := 0, quotes := [{distanceMeters := 0, daysAfterBreach := 0, priceCents := 777}]} == Value.cents 777)

-- nearer market first (P01): nearest market
#guard (valueToBuyer {daysSufficientToBuy := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 10, priceCents := 5000}, {distanceMeters := 200, daysAfterBreach := 10, priceCents := 7000}]} == Value.cents 5000)

-- nearer market second (P01): nearest regardless of order
#guard (valueToBuyer {daysSufficientToBuy := 10, quotes := [{distanceMeters := 200, daysAfterBreach := 10, priceCents := 7000}, {distanceMeters := 100, daysAfterBreach := 10, priceCents := 5000}]} == Value.cents 5000)

-- nearest by one meter (P01): nearest, not cheapest
#guard (valueToBuyer {daysSufficientToBuy := 4, quotes := [{distanceMeters := 51, daysAfterBreach := 4, priceCents := 100}, {distanceMeters := 50, daysAfterBreach := 4, priceCents := 9000}]} == Value.cents 9000)

-- same market several days (P01): price at the time sufficient to buy
#guard (valueToBuyer {daysSufficientToBuy := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 9, priceCents := 500}, {distanceMeters := 100, daysAfterBreach := 10, priceCents := 600}, {distanceMeters := 100, daysAfterBreach := 11, priceCents := 700}]} == Value.cents 600)

-- all quotes wrong day (P01): no price at right time
#guard (valueToBuyer {daysSufficientToBuy := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 9, priceCents := 500}, {distanceMeters := 200, daysAfterBreach := 11, priceCents := 700}]} == Value.noQuote)

-- two markets two days (P01): nearest market at the right day
#guard (valueToBuyer {daysSufficientToBuy := 5, quotes := [{distanceMeters := 100, daysAfterBreach := 4, priceCents := 1}, {distanceMeters := 100, daysAfterBreach := 5, priceCents := 2}, {distanceMeters := 200, daysAfterBreach := 4, priceCents := 3}, {distanceMeters := 200, daysAfterBreach := 5, priceCents := 4}]} == Value.cents 2)

-- other section governs with no quotes (P01): exception applies whatever the quotes
#guard (valueToBuyer {otherSectionGoverns := true, quotes := []} == Value.otherSection)

-- audit 1 case 0 (whole section): The section fixes both the market (the nearest one, here 1 m away) and the time (day 5). The 700 price comes from a market 10 m away, which is not the nearest, so it cannot be the value. The other side would say the 'nearest market' means the nearest one with a price at the right time. That reading is weak: the 1 m market exists, and the facts only lack its day-5 price, so the value is not 700.
#guard (valueToBuyer { daysSufficientToBuy := 5, quotes := [{ distanceMeters := 1, daysAfterBreach := 4, priceCents := 100 }, { distanceMeters := 10, daysAfterBreach := 5, priceCents := 700 }] } != Value.cents 700)

end CaliforniaLaw.CIV.S3354
