/-!
# Penal Code § 496.6

Status: **passed**

## The law

Stats. 2024, Ch. 168, Sec. 3 (AB 2943, 2023-24 session). In force from 2025-01-01.

**P01** (a) Any person who possesses property unlawfully that was acquired through one or more acts of shoplifting, theft, or burglary from a retail business, whether or not the person committed the act of shoplifting, theft, or burglary, is guilty of the unlawful deprivation of a retail business opportunity when both of the following apply:

**P02** (1) The property is not possessed for personal use and the person has the intent to sell, exchange, or return the merchandise for value, or the intent to act in concert with one or more persons to sell, exchange, or return the merchandise for value.

**P03** (2) The value of the possessed property exceeds nine hundred fifty dollars ($950).

**P04** For purposes of
determining the value of the property, the property described in paragraph (1) can be considered in the aggregate with either of the following:

**P05** (A) Any other such property possessed by the person with such intent within the prior two years.

**P06** (B) Any property possessed by another person acting in concert with the first person to sell, exchange, or return the merchandise for value, when such property was acquired through one or more acts of shoplifting, theft, or burglary from a retail business, regardless of the identity of the person committing the act of shoplifting, theft, or burglary.

**P07** (b) For the purpose of determining in any proceeding whether the defendant has the intent to sell, exchange, or return the merchandise for value, the trier of fact may consider any competent evidence, including, but not limited to,
the following:

**P08** (1) Whether the defendant has in the prior two years sold, exchanged, or returned for value merchandise acquired through shoplifting, theft, or burglary from a retail business, or through any related offense, including any conduct that occurred in other jurisdictions, if relevant to demonstrate a fact other than the defendant’s disposition to commit the act, as provided by subdivision (b) of Section 1101 of the Evidence Code.

**P09** (2) The property involved in the offense is of a type or quantity that would not normally be purchased for personal use or consumption, including use or consumption by one’s immediate family.

**P10** (c) The criminal deprivation of a retail business opportunity is punishable by imprisonment in the county jail for up to one year or pursuant to subdivision (h) of Section
1170.
-/

/-!
## Choices made where the text is open

- Is the two-year look-back in P05 inclusive of exactly 730 days? I counted 730 days as inside and 731 as outside.
- Must property of a person acting in concert (P06) also be possessed unlawfully and held with intent? I required retail-crime origin and the intent flag, but not unlawful possession.
- Does the $950 threshold in P03 apply to the aggregate, or must the current property alone exceed it? I applied it to the aggregate, as P04 says the property "can be considered in the aggregate".
- Do prior-property items that are not the current property need to have been unlawfully possessed? I required it for the defendant's own items ("such property").
- Header gap: no field says whether the defendant knew the property was stolen; I assumed possessedUnlawfully covers that.
- Whether property possessed exactly 730 days (or 731 days) before counts as "within the prior two years" (leap years, inclusive/exclusive).
- Whether a concert partner's property counts if that lot is not itself flagged as held with intent to sell.
- Whether a concert partner's property is subject to any two-year limit (P06 states none).
- Whether the current property's value is included in aggregateValueCents when the current property is not held with intent to sell.
-/

/-!
## Points a checker marked as unclear or missing

- P04 'in the aggregate with either of the following' could mean (A) or (B) but not both; the code adds both together. Example: current $400 + prior $300 + in-concert $300 = $1000 is guilty under the code, but under the exclusive reading only $700 could be aggregated. The inclusive reading is fair.
- 'within the prior two years' is modeled as 730 days. Across a leap day two years is 731 days, so an item 731 days earlier can be within two years by calendar but is excluded. The facts carry day counts, not dates.
- P07-P10 (evidence of intent, punishment) not modeled; intent is an input fact.
-/

namespace CaliforniaLaw.PEN.S496_6

/-- One lot of property (PEN 496.6). -/
structure Item where
  /-- Value of the property, in cents (P03). -/
  valueCents : Nat := 0
  /-- Acquired through shoplifting, theft or burglary from a retail business, by anyone (P01, P06). -/
  acquiredFromRetailCrime : Bool := true
  /-- Possessed by the defendant (true) or by another person acting in concert with the defendant (false) (P06). -/
  possessedByDefendant : Bool := true
  /-- The holder possessed it unlawfully (P01). -/
  possessedUnlawfully : Bool := true
  /-- Not possessed for personal use, and the holder intends to sell, exchange or return it for value, or to act in concert with others to do so (P02). -/
  heldWithIntentToSell : Bool := false
  /-- This is the property the defendant currently possesses and is charged with (P01) as opposed to earlier or other property. -/
  isCurrentProperty : Bool := true
  /-- Days before the current possession that the defendant possessed it; 0 for current property (P05). -/
  daysBeforeCurrent : Nat := 0
  deriving DecidableEq, Repr

/-- A defendant's possession of retail-theft property (PEN 496.6). -/
structure Case where
  /-- All relevant lots of property. At least one must be the current property for guilt (P01, P04-P06). -/
  items : List Item := []
  deriving DecidableEq, Repr

/- Helper: the current property that makes up the offence.
   P01: "possesses property unlawfully that was acquired through one or more acts of shoplifting, theft, or burglary from a retail business"
   P02: "The property is not possessed for personal use and the person has the intent to sell, exchange, or return the merchandise for value, or the intent to act in concert ..." -/
def currentQualifies (i : Item) : Bool :=
  i.isCurrentProperty && i.possessedByDefendant && i.possessedUnlawfully &&
    i.acquiredFromRetailCrime && i.heldWithIntentToSell

/- Helper: property that may be counted in the aggregate.
   P05: "(A) Any other such property possessed by the person with such intent within the prior two years."
   P06: "(B) Any property possessed by another person acting in concert with the first person to sell, exchange, or return the merchandise for value, when such property was acquired through ... theft ... from a retail business"
   Two years = 730 days (inclusive). For the other person's property I do not require unlawful possession, since (B) does not say so. -/
def countsTowardAggregate (i : Item) : Bool :=
  i.acquiredFromRetailCrime && i.heldWithIntentToSell &&
    (if i.possessedByDefendant then
      i.possessedUnlawfully && (i.isCurrentProperty || decide (i.daysBeforeCurrent ≤ 730))
     else true)

/-- Total value in cents that may be counted: current property plus qualifying property possessed by the defendant with intent in the prior two years (730 days), plus qualifying property of a person acting in concert (P04-P06). Does not cover whether it exceeds the threshold. -/
/- P04: "For purposes of determining the value of the property, the property described in paragraph (1) can be considered in the aggregate with either of the following" (A) and (B). -/
def aggregateValueCents (c : Case) : Nat :=
  (c.items.filter countsTowardAggregate).foldl (fun a i => a + i.valueCents) 0

/-- True if the defendant is guilty of unlawful deprivation of a retail business opportunity: unlawful possession of retail-crime property not for personal use with intent to sell, and aggregate value over $950 (P01-P03). Does not cover punishment (P10). -/
/- P01: "is guilty of the unlawful deprivation of a retail business opportunity when both of the following apply"
   P03: "The value of the possessed property exceeds nine hundred fifty dollars ($950)." (95000 cents, strictly more) -/
def isGuilty (c : Case) : Bool :=
  c.items.any currentQualifies && decide (aggregateValueCents c > 95000)

#guard isGuilty { items := [{ valueCents := 95000, heldWithIntentToSell := true }] } = false
#guard isGuilty { items := [{ valueCents := 95001, heldWithIntentToSell := true }] } = true
#guard isGuilty { items := [{ valueCents := 100000 }] } = false
#guard isGuilty {} = false
#guard isGuilty { items := [{ valueCents := 50000, heldWithIntentToSell := true }, { valueCents := 50000, heldWithIntentToSell := true, isCurrentProperty := false, daysBeforeCurrent := 730 }] } = true
#guard isGuilty { items := [{ valueCents := 50000, heldWithIntentToSell := true }, { valueCents := 50000, heldWithIntentToSell := true, isCurrentProperty := false, daysBeforeCurrent := 731 }] } = false
#guard isGuilty { items := [{ valueCents := 50000, heldWithIntentToSell := true }, { valueCents := 50000, heldWithIntentToSell := true, possessedByDefendant := false, isCurrentProperty := false }] } = true
#guard isGuilty { items := [{ valueCents := 50000, heldWithIntentToSell := true }, { valueCents := 50000, heldWithIntentToSell := false, possessedByDefendant := false, isCurrentProperty := false }] } = false
#guard isGuilty { items := [{ valueCents := 100000, heldWithIntentToSell := true, isCurrentProperty := false, daysBeforeCurrent := 10 }] } = false
#guard isGuilty { items := [{ valueCents := 100000, heldWithIntentToSell := true, possessedUnlawfully := false }] } = false
#guard aggregateValueCents { items := [{ valueCents := 700, heldWithIntentToSell := true }, { valueCents := 300, heldWithIntentToSell := true, isCurrentProperty := false, daysBeforeCurrent := 5 }] } = 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- single current lot aggregate (P03 P04): only the current property
#guard (aggregateValueCents {items := [{valueCents := 95000, heldWithIntentToSell := true}]} == 95000)

-- current lot $950.01 (P01 P02 P03): exceeds $950
#guard (isGuilty {items := [{valueCents := 95001, heldWithIntentToSell := true}]} == true)

-- current lot exactly $950 (P03): must exceed $950
#guard (isGuilty {items := [{valueCents := 95000, heldWithIntentToSell := true}]} == false)

-- current lot $949.99 (P03): under $950
#guard (isGuilty {items := [{valueCents := 94999, heldWithIntentToSell := true}]} == false)

-- no intent to sell (P02): requires not personal use and intent to sell
#guard (isGuilty {items := [{valueCents := 200000, heldWithIntentToSell := false}]} == false)

-- possessed lawfully (P01): must possess unlawfully
#guard (isGuilty {items := [{valueCents := 200000, heldWithIntentToSell := true, possessedUnlawfully := false}]} == false)

-- not from retail crime (P01): must be acquired through retail shoplifting/theft/burglary
#guard (isGuilty {items := [{valueCents := 200000, heldWithIntentToSell := true, acquiredFromRetailCrime := false}]} == false)

-- prior lot 700 days ago aggregates (P04 P05): other such property with intent within prior two years
#guard (aggregateValueCents {items := [{valueCents := 50000, heldWithIntentToSell := true}, {valueCents := 50000, heldWithIntentToSell := true, isCurrentProperty := false, daysBeforeCurrent := 700}]} == 100000)

-- prior lot 700 days ago makes guilty (P03 P04 P05): aggregate $1000 exceeds $950
#guard (isGuilty {items := [{valueCents := 50000, heldWithIntentToSell := true}, {valueCents := 50000, heldWithIntentToSell := true, isCurrentProperty := false, daysBeforeCurrent := 700}]} == true)

-- prior lot 800 days ago excluded (P04 P05): outside prior two years
#guard (aggregateValueCents {items := [{valueCents := 50000, heldWithIntentToSell := true}, {valueCents := 50000, heldWithIntentToSell := true, isCurrentProperty := false, daysBeforeCurrent := 800}]} == 50000)

-- prior lot 800 days ago not guilty (P03 P05): only $500 counts
#guard (isGuilty {items := [{valueCents := 50000, heldWithIntentToSell := true}, {valueCents := 50000, heldWithIntentToSell := true, isCurrentProperty := false, daysBeforeCurrent := 800}]} == false)

-- prior lot without intent excluded (P05): prior property must be possessed with such intent
#guard (aggregateValueCents {items := [{valueCents := 50000, heldWithIntentToSell := true}, {valueCents := 50000, heldWithIntentToSell := false, isCurrentProperty := false, daysBeforeCurrent := 100}]} == 50000)

-- prior lot not from retail crime excluded (P05): must be 'such property'
#guard (aggregateValueCents {items := [{valueCents := 50000, heldWithIntentToSell := true}, {valueCents := 50000, heldWithIntentToSell := true, acquiredFromRetailCrime := false, isCurrentProperty := false, daysBeforeCurrent := 100}]} == 50000)

-- concert partner lot aggregates (P04 P06): property held by another acting in concert counts
#guard (aggregateValueCents {items := [{valueCents := 50000, heldWithIntentToSell := true}, {valueCents := 45001, heldWithIntentToSell := true, possessedByDefendant := false, isCurrentProperty := false}]} == 95001)

-- concert partner pushes over (P03 P06): $950.01 exceeds $950
#guard (isGuilty {items := [{valueCents := 50000, heldWithIntentToSell := true}, {valueCents := 45001, heldWithIntentToSell := true, possessedByDefendant := false, isCurrentProperty := false}]} == true)

-- concert partner to exactly $950 (P03 P06): $950 does not exceed $950
#guard (isGuilty {items := [{valueCents := 50000, heldWithIntentToSell := true}, {valueCents := 45000, heldWithIntentToSell := true, possessedByDefendant := false, isCurrentProperty := false}]} == false)

-- concert partner lot not from retail crime (P06): partner property must be acquired through retail crime
#guard (aggregateValueCents {items := [{valueCents := 50000, heldWithIntentToSell := true}, {valueCents := 50000, heldWithIntentToSell := true, acquiredFromRetailCrime := false, possessedByDefendant := false, isCurrentProperty := false}]} == 50000)

-- no items (P01): nothing possessed
#guard (aggregateValueCents {} == 0 && isGuilty {} == false)

-- only prior property (P01 P05): needs current property possessed
#guard (isGuilty {items := [{valueCents := 200000, heldWithIntentToSell := true, isCurrentProperty := false, daysBeforeCurrent := 100}]} == false)

end CaliforniaLaw.PEN.S496_6
