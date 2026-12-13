/-!
# Civil Code § 3353

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** In estimating damages, the value of property to a seller thereof is deemed to be the price which he could have obtained therefor in the market nearest to the place at which it should have been accepted by the buyer, and at such time after the breach of the contract as would have sufficed, with reasonable diligence, for the seller to effect a resale.
-/

/-!
## Choices made where the text is open

- Does "the market nearest to the place" get picked from all markets first, and then the price at the right time taken, or are only quotes at the right time considered? The rule keeps only quotes at exactly daysSufficientToResell and then picks the nearest. If the nearest market has no quote at that time, a farther one is used.
- If two quotes tie on distance, which wins? The rule takes the first in the list.
- Quotes must match daysSufficientToResell exactly. Should a quote made earlier or later count if none matches?
- Is a market identified by its distance? The header gives no market identity, so two quotes at the same distance are treated as different candidates.
- The nearest market has a quote only on another day while a farther market has a quote at the resale day: use the farther market's price, or no value.
- Two quotes at the same nearest distance and the resale day with different prices.
-/

/-!
## Points a checker marked as unclear or missing

- With two quotes at the same distance and day, the code takes the first. The words name one market price, so ties are not addressed.
- If the nearest market has no quote for the resale day, the result is none and there is no fallback to a farther market or a nearby day. The text gives no fallback, so this is fair.
- A market is identified only by its distance. Two different markets at the same minimum distance cannot be told apart, and the first matching quote is taken.
- Time is in whole days. A resale period shorter than a day, or a price that changes within a day, cannot be expressed.
-/

namespace CaliforniaLaw.CIV.S3353

/-- A price observed in some market for the property. (P01) -/
structure MarketQuote where
  /-- Distance in meters from this market to the place where the buyer should have accepted the property. (P01) -/
  distanceMeters : Nat := 0
  /-- Days after the breach at which this price could be obtained. (P01) -/
  daysAfterBreach : Nat := 0
  /-- Price obtainable by the seller, in cents. (P01) -/
  priceCents : Nat := 0
  deriving DecidableEq, Repr

/-- Facts for valuing property to a seller after a buyer's breach. -/
structure Case where
  /-- Days after the breach that would suffice, with reasonable diligence, for the seller to resell. (P01) -/
  daysSufficientToResell : Nat := 0
  /-- Known market prices, each with distance and timing. (P01) -/
  quotes : List MarketQuote := []
  deriving DecidableEq, Repr

/-- Value of the property to the seller in cents for estimating damages: the price in the market nearest to the place of acceptance, at the day sufficient for resale. None if no such quote exists. Does NOT compute the total damages. -/
/-
  P01: "the value of property to a seller thereof is deemed to be the price which he could have
  obtained therefor in the market nearest to the place at which it should have been accepted by the
  buyer, and at such time after the breach of the contract as would have sufficed, with reasonable
  diligence, for the seller to effect a resale."
  Reading: first fix the nearest market (smallest distance among all quotes; a market is identified
  by its distance). Then take that market's price at the day sufficient to resell. If the nearest
  market has no quote for that day the answer is none (no fallback to a farther market).
  If several quotes tie at the same distance and day, the first listed is used.
-/
def valueToSeller (c : Case) : Option Nat :=
  match c.quotes with
  | [] => none
  | q :: rest =>
    let minDist : Nat :=
      rest.foldl (fun m x => if x.distanceMeters < m then x.distanceMeters else m) q.distanceMeters
    match c.quotes.find? (fun x => x.distanceMeters == minDist && x.daysAfterBreach == c.daysSufficientToResell) with
    | some x => some x.priceCents
    | none => none

-- Tests
#guard valueToSeller {} = none
#guard valueToSeller { daysSufficientToResell := 5, quotes := [{ distanceMeters := 10, daysAfterBreach := 5, priceCents := 700 }] } = some 700
#guard valueToSeller { daysSufficientToResell := 5, quotes := [{ distanceMeters := 10, daysAfterBreach := 4, priceCents := 700 }, { distanceMeters := 100, daysAfterBreach := 5, priceCents := 900 }] } = none
#guard valueToSeller { daysSufficientToResell := 5, quotes := [{ distanceMeters := 100, daysAfterBreach := 5, priceCents := 900 }, { distanceMeters := 10, daysAfterBreach := 5, priceCents := 700 }] } = some 700
#guard valueToSeller { daysSufficientToResell := 5, quotes := [{ distanceMeters := 10, daysAfterBreach := 4, priceCents := 600 }, { distanceMeters := 10, daysAfterBreach := 5, priceCents := 700 }] } = some 700
#guard valueToSeller { daysSufficientToResell := 5, quotes := [{ distanceMeters := 10, daysAfterBreach := 6, priceCents := 700 }] } = none
#guard valueToSeller { daysSufficientToResell := 0, quotes := [{ distanceMeters := 0, daysAfterBreach := 0, priceCents := 0 }] } = some 0
#guard valueToSeller { daysSufficientToResell := 3, quotes := [{ distanceMeters := 11, daysAfterBreach := 3, priceCents := 100 }, { distanceMeters := 10, daysAfterBreach := 3, priceCents := 200 }] } = some 200

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no quotes (P01): no market price known
#guard (valueToSeller {daysSufficientToResell := 10} == (none : Option Nat))

-- one quote at the right day (P01): the only market price at the resale time
#guard (valueToSeller {daysSufficientToResell := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 10, priceCents := 5000}]} == some 5000)

-- one quote a day late (P01): not at the time sufficient for resale
#guard (valueToSeller {daysSufficientToResell := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 11, priceCents := 5000}]} == (none : Option Nat))

-- one quote a day early (P01): not at the time sufficient for resale
#guard (valueToSeller {daysSufficientToResell := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 9, priceCents := 5000}]} == (none : Option Nat))

-- day zero quote at place (P01): resale immediately possible, market at the place
#guard (valueToSeller {daysSufficientToResell := 0, quotes := [{distanceMeters := 0, daysAfterBreach := 0, priceCents := 1234}]} == some 1234)

-- nearer market listed first (P01): market nearest to place of acceptance
#guard (valueToSeller {daysSufficientToResell := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 10, priceCents := 5000}, {distanceMeters := 200, daysAfterBreach := 10, priceCents := 7000}]} == some 5000)

-- nearer market listed second (P01): order of listing does not matter; nearest wins
#guard (valueToSeller {daysSufficientToResell := 10, quotes := [{distanceMeters := 200, daysAfterBreach := 10, priceCents := 7000}, {distanceMeters := 100, daysAfterBreach := 10, priceCents := 5000}]} == some 5000)

-- nearer market cheaper not chosen for price (P01): nearest by one meter, regardless of price
#guard (valueToSeller {daysSufficientToResell := 10, quotes := [{distanceMeters := 50, daysAfterBreach := 10, priceCents := 9000}, {distanceMeters := 51, daysAfterBreach := 10, priceCents := 100}]} == some 9000)

-- three markets (P01): nearest of three
#guard (valueToSeller {daysSufficientToResell := 3, quotes := [{distanceMeters := 300, daysAfterBreach := 3, priceCents := 300}, {distanceMeters := 10, daysAfterBreach := 3, priceCents := 10}, {distanceMeters := 20, daysAfterBreach := 3, priceCents := 20}]} == some 10)

-- same market, several days (P01): price at the time sufficient for resale
#guard (valueToSeller {daysSufficientToResell := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 9, priceCents := 500}, {distanceMeters := 100, daysAfterBreach := 10, priceCents := 600}, {distanceMeters := 100, daysAfterBreach := 11, priceCents := 700}]} == some 600)

-- all quotes wrong day (P01): no price at the resale time
#guard (valueToSeller {daysSufficientToResell := 10, quotes := [{distanceMeters := 100, daysAfterBreach := 9, priceCents := 500}, {distanceMeters := 200, daysAfterBreach := 11, priceCents := 700}]} == (none : Option Nat))

-- two markets, two days each (P01): nearest market at the resale day
#guard (valueToSeller {daysSufficientToResell := 5, quotes := [{distanceMeters := 100, daysAfterBreach := 4, priceCents := 1}, {distanceMeters := 100, daysAfterBreach := 5, priceCents := 2}, {distanceMeters := 200, daysAfterBreach := 4, priceCents := 3}, {distanceMeters := 200, daysAfterBreach := 5, priceCents := 4}]} == some 2)

-- audit 1 case 0 (whole section): The nearest market (10 m) has a price only for day 4, not for day 5, which is the day resale would have been possible. The 100 m quote is from a market that is not the nearest. The section fixes the market as the nearest one and does not say to fall back to the nearest market that has data, so no qualifying price exists.
#guard (valueToSeller { daysSufficientToResell := 5, quotes := [{ distanceMeters := 10, daysAfterBreach := 4, priceCents := 700 }, { distanceMeters := 100, daysAfterBreach := 5, priceCents := 900 }] } == none)

end CaliforniaLaw.CIV.S3353
