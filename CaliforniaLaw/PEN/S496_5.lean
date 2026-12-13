/-!
# Penal Code § 496.5

Status: **passed**

## The law

Stats. 2024, Ch. 170, Sec. 2 (SB 905, 2023-24 session). In force from 2025-01-01.

**P01** (a) A person who unlawfully possesses property that was acquired through one or more acts of theft from a vehicle, unlawful entry of a vehicle, burglary of a locked vehicle, or vehicle tampering as defined in Section 10852 of the Vehicle Code, whether or not the person committed the act of theft, burglary, or vehicle tampering, is guilty of automotive property theft for resale when both of the following apply:

**P02** (1) The property is not possessed for personal use and the person has the intent to sell or exchange the property for value, or the intent to act in concert with one or more persons to sell or exchange the property for value.

**P03** (2) The value of the possessed property exceeds
nine hundred fifty dollars ($950).

**P04** For purposes of determining the value of the property, the property described in paragraph (1) can be considered in the aggregate with any of the following:

**P05** (A) Any other such property possessed by the person with such intent within the last two years.

**P06** (B) Any property possessed by another person acting in concert with the first person to sell or exchange the property for value, when that property was acquired through one or more acts of theft from a vehicle, unlawful entry of a vehicle, burglary of a locked vehicle, or vehicle tampering as defined in Section 10852 of the Vehicle Code, regardless of the identity of the person committing the acts of theft, burglary, or vehicle tampering.

**P07** (b) For the purpose of determining, in any proceeding, whether the defendant had the intent to
sell or exchange the property for value, the trier of fact may consider any competent evidence, including, but not limited to, the following:

**P08** (1) Whether the defendant has in the past two years sold or exchanged for value any property acquired through theft from a vehicle, burglary of a locked vehicle, or vehicle tampering as defined in Section 10852 of the Vehicle Code, or through any related offenses, including any conduct that occurred in other jurisdictions, if relevant to demonstrate a fact other than the defendant’s disposition to commit the act, as provided by subdivision (b) of Section 1101 of the Evidence Code.

**P09** (2) Whether the property involved in the offense is of a type or quantity that would not normally be purchased for personal use or consumption, including use or consumption by one’s immediate family.

**P10** (c) A violation of subdivision (a) is punishable by imprisonment in the county jail for up to one year or pursuant to subdivision (h) of Section 1170.

**P11** (d) This section does not preclude or prohibit prosecution under any other law.
-/

/-!
## Choices made where the text is open

- P04 "can be considered in the aggregate": this is permissive ("can"). I always aggregate all qualifying property; a court or prosecutor could choose not to.
- P03/P04: the $950 test is applied to the aggregate value, not the property at issue alone. Plain reading of P04, but P03 on its face speaks of "the possessed property".
- P05 "Any other such property possessed by the person with such intent within the last two years": I require the item to be vehicle-crime property, possessed with intent, and within two years (header fields). Does "such property" also require that it be unlawfully possessed and not for personal use? Header has no fact for it.
- P06 does not require the other person's property to have been possessed within two years or the other person to be unlawfully possessing it; I followed the text.
- P02 "intent ... to act in concert": the header's single intent flag covers both forms of intent.
- P07-P09 are evidence factors for the trier of fact; they are not modelled.
- Header: the unlawful-possession element does not include knowledge that the property was stolen; the section does not say whether knowledge is needed (the text says "unlawfully possesses"). No header fact for it.
- Whether the property at issue counts toward the aggregate (and guilt can be found) when the property at issue itself was not acquired by a vehicle crime but the aggregable items were; left out beyond the plain element failing.
-/

/-!
## Points a checker marked as unclear or missing

- P04 says property 'can be considered' in the aggregate (permissive for the trier of fact); the code always aggregates qualifying items. Fair reading for a single yes/no model.
- P07-P09 evidentiary factors are folded into the intendsToSellOrExchange flag; P10 punishment and P11 not modeled.
-/

namespace CaliforniaLaw.PEN.S496_5

/-- Other property possessed by the same person earlier (P05). -/
structure EarlierItem where
  /-- Value of this item in cents. -/
  valueCents : Nat := 0
  /-- Item was acquired through theft from a vehicle, unlawful entry of a vehicle, burglary of a locked vehicle, or vehicle tampering (Veh. Code 10852) (P01, P05). -/
  acquiredByVehicleCrime : Bool := false
  /-- The person possessed this item with intent to sell or exchange it for value, or to act in concert to do so (P05). -/
  possessedWithIntentToSell : Bool := false
  /-- The person possessed it within the last two years (P05). -/
  withinLastTwoYears : Bool := false
  deriving DecidableEq, Repr

/-- Property possessed by ANOTHER person acting in concert with the defendant to sell or exchange it (P06). -/
structure ConcertItem where
  /-- Value in cents. -/
  valueCents : Nat := 0
  /-- Acquired through theft from a vehicle, unlawful entry of a vehicle, burglary of a locked vehicle, or vehicle tampering, by anyone (P06). -/
  acquiredByVehicleCrime : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one defendant and the property at issue. -/
structure Case where
  /-- The person unlawfully possesses the property at issue (P01). -/
  unlawfullyPossesses : Bool := false
  /-- The property at issue was acquired by vehicle theft, unlawful entry, burglary of a locked vehicle, or vehicle tampering; whether or not the defendant did it (P01). -/
  acquiredByVehicleCrime : Bool := false
  /-- The property is possessed for personal use (P02). -/
  possessedForPersonalUse : Bool := false
  /-- The person intends to sell or exchange the property for value, or to act in concert with others to do so, as found by the trier of fact (P02, P07). -/
  intendsToSellOrExchange : Bool := false
  /-- Value of the property at issue, in cents (P03). -/
  valueCents : Nat := 0
  /-- Other property the person possessed (P05). -/
  otherOwnItems : List EarlierItem := []
  /-- Property possessed by others acting in concert with the person (P06). -/
  concertItems : List ConcertItem := []
  deriving DecidableEq, Repr

/-- Helper (P05): value of the person's own other items that qualify. -/
def ownItemsValue (l : List EarlierItem) : Nat :=
  l.foldl (fun acc i =>
    if i.acquiredByVehicleCrime && i.possessedWithIntentToSell && i.withinLastTwoYears
    then acc + i.valueCents else acc) 0

/-- Helper (P06): value of concert items acquired by vehicle crime. -/
def concertItemsValue (l : List ConcertItem) : Nat :=
  l.foldl (fun acc i => if i.acquiredByVehicleCrime then acc + i.valueCents else acc) 0

/-- Total value in cents of the property at issue plus all aggregable property (own qualifying property possessed with intent within two years, P05; qualifying property of others in concert, P06). Does not cover punishment. -/
/- P04 "For purposes of determining the value of the property, the property described in paragraph (1) can be considered in the aggregate with any of the following:
   (A) Any other such property possessed by the person with such intent within the last two years.
   (B) Any property possessed by another person acting in concert with the first person to sell or exchange the property for value, when that property was acquired through one or more acts of theft from a vehicle, unlawful entry of a vehicle, burglary of a locked vehicle, or vehicle tampering ..., regardless of the identity of the person committing the acts" -/
def aggregateValueCents (c : Case) : Nat :=
  c.valueCents + ownItemsValue c.otherOwnItems + concertItemsValue c.concertItems

/-- Whether the person is guilty of automotive property theft for resale under (a): all elements met and aggregate value exceeds $950 (95000 cents). Does NOT cover punishment (P10) or other prosecutions (P11). -/
/- P01 "A person who unlawfully possesses property that was acquired through ... theft from a vehicle, unlawful entry of a vehicle, burglary of a locked vehicle, or vehicle tampering ..., whether or not the person committed the act ..., is guilty ... when both of the following apply:"
   P02 "(1) The property is not possessed for personal use and the person has the intent to sell or exchange the property for value, or the intent to act in concert ..."
   P03 "(2) The value of the possessed property exceeds nine hundred fifty dollars ($950)." (read as the aggregate under P04) -/
def isGuilty (c : Case) : Bool :=
  c.unlawfullyPossesses &&
  c.acquiredByVehicleCrime &&
  !c.possessedForPersonalUse &&
  c.intendsToSellOrExchange &&
  decide (aggregateValueCents c > 95000)

/-- Test helper: a fully qualifying case of the given value. -/
def guiltyBase (v : Nat) : Case :=
  { unlawfullyPossesses := true, acquiredByVehicleCrime := true, intendsToSellOrExchange := true, valueCents := v }

#guard isGuilty (guiltyBase 95001)
#guard !isGuilty (guiltyBase 95000)
#guard !isGuilty (guiltyBase 94999)
#guard !isGuilty { guiltyBase 95001 with possessedForPersonalUse := true }
#guard !isGuilty { guiltyBase 95001 with intendsToSellOrExchange := false }
#guard !isGuilty { guiltyBase 95001 with unlawfullyPossesses := false }
#guard !isGuilty { guiltyBase 95001 with acquiredByVehicleCrime := false }
#guard aggregateValueCents { guiltyBase 50000 with otherOwnItems := [{ valueCents := 45001, acquiredByVehicleCrime := true, possessedWithIntentToSell := true, withinLastTwoYears := true }] } == 95001
#guard isGuilty { guiltyBase 50000 with otherOwnItems := [{ valueCents := 45001, acquiredByVehicleCrime := true, possessedWithIntentToSell := true, withinLastTwoYears := true }] }
#guard !isGuilty { guiltyBase 50000 with otherOwnItems := [{ valueCents := 45000, acquiredByVehicleCrime := true, possessedWithIntentToSell := true, withinLastTwoYears := true }] }
#guard !isGuilty { guiltyBase 50000 with otherOwnItems := [{ valueCents := 99999, acquiredByVehicleCrime := true, possessedWithIntentToSell := true, withinLastTwoYears := false }] }
#guard !isGuilty { guiltyBase 50000 with otherOwnItems := [{ valueCents := 99999, acquiredByVehicleCrime := true, possessedWithIntentToSell := false, withinLastTwoYears := true }] }
#guard !isGuilty { guiltyBase 50000 with otherOwnItems := [{ valueCents := 99999, acquiredByVehicleCrime := false, possessedWithIntentToSell := true, withinLastTwoYears := true }] }
#guard isGuilty { guiltyBase 50000 with concertItems := [{ valueCents := 45001, acquiredByVehicleCrime := true }] }
#guard !isGuilty { guiltyBase 50000 with concertItems := [{ valueCents := 99999, acquiredByVehicleCrime := false }] }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- value alone (P03): nothing to aggregate
#guard (aggregateValueCents { valueCents := 50000 } == 50000)

-- aggregate qualifying own item (P04 P05): 50000 + 45001
#guard (aggregateValueCents { valueCents := 50000, otherOwnItems := [{ valueCents := 45001, acquiredByVehicleCrime := true, possessedWithIntentToSell := true, withinLastTwoYears := true }] } == 95001)

-- own item older than two years (P05): not within the last two years
#guard (aggregateValueCents { valueCents := 50000, otherOwnItems := [{ valueCents := 45001, acquiredByVehicleCrime := true, possessedWithIntentToSell := true, withinLastTwoYears := false }] } == 50000)

-- own item without intent (P05): not possessed with such intent
#guard (aggregateValueCents { valueCents := 50000, otherOwnItems := [{ valueCents := 45001, acquiredByVehicleCrime := true, possessedWithIntentToSell := false, withinLastTwoYears := true }] } == 50000)

-- own item not from vehicle crime (P05): not 'such property'
#guard (aggregateValueCents { valueCents := 50000, otherOwnItems := [{ valueCents := 45001, acquiredByVehicleCrime := false, possessedWithIntentToSell := true, withinLastTwoYears := true }] } == 50000)

-- concert item from vehicle crime (P06): 50000 + 30000
#guard (aggregateValueCents { valueCents := 50000, concertItems := [{ valueCents := 30000, acquiredByVehicleCrime := true }] } == 80000)

-- concert item not from vehicle crime (P06): not acquired through listed acts
#guard (aggregateValueCents { valueCents := 50000, concertItems := [{ valueCents := 30000, acquiredByVehicleCrime := false }] } == 50000)

-- mixed aggregation (P05 P06): 10000 + 20000 + 40000
#guard (aggregateValueCents { valueCents := 10000, otherOwnItems := [{ valueCents := 20000, acquiredByVehicleCrime := true, possessedWithIntentToSell := true, withinLastTwoYears := true }, { valueCents := 7000 }], concertItems := [{ valueCents := 40000, acquiredByVehicleCrime := true }, { valueCents := 900 }] } == 70000)

-- exactly $950 (P01 P02 P03): must exceed $950
#guard (isGuilty { unlawfullyPossesses := true, acquiredByVehicleCrime := true, intendsToSellOrExchange := true, valueCents := 95000 } == false)

-- $950.01 (P01 P02 P03): exceeds $950
#guard (isGuilty { unlawfullyPossesses := true, acquiredByVehicleCrime := true, intendsToSellOrExchange := true, valueCents := 95001 } == true)

-- $949.99 (P03): below $950
#guard (isGuilty { unlawfullyPossesses := true, acquiredByVehicleCrime := true, intendsToSellOrExchange := true, valueCents := 94999 } == false)

-- over $950 by aggregating own item (P03 P05): aggregate 95001
#guard (isGuilty { unlawfullyPossesses := true, acquiredByVehicleCrime := true, intendsToSellOrExchange := true, valueCents := 50000, otherOwnItems := [{ valueCents := 45001, acquiredByVehicleCrime := true, possessedWithIntentToSell := true, withinLastTwoYears := true }] } == true)

-- aggregate exactly $950 with concert item (P03 P06): aggregate 95000 does not exceed
#guard (isGuilty { unlawfullyPossesses := true, acquiredByVehicleCrime := true, intendsToSellOrExchange := true, valueCents := 50000, concertItems := [{ valueCents := 45000, acquiredByVehicleCrime := true }] } == false)

-- aggregate over with concert item (P03 P06): aggregate 95001
#guard (isGuilty { unlawfullyPossesses := true, acquiredByVehicleCrime := true, intendsToSellOrExchange := true, valueCents := 50000, concertItems := [{ valueCents := 45001, acquiredByVehicleCrime := true }] } == true)

-- old own item does not push over (P05): only 50000 counts
#guard (isGuilty { unlawfullyPossesses := true, acquiredByVehicleCrime := true, intendsToSellOrExchange := true, valueCents := 50000, otherOwnItems := [{ valueCents := 100000, acquiredByVehicleCrime := true, possessedWithIntentToSell := true, withinLastTwoYears := false }] } == false)

-- personal use (P02): must not be possessed for personal use
#guard (isGuilty { unlawfullyPossesses := true, acquiredByVehicleCrime := true, possessedForPersonalUse := true, intendsToSellOrExchange := true, valueCents := 200000 } == false)

-- no intent to sell (P02): intent required
#guard (isGuilty { unlawfullyPossesses := true, acquiredByVehicleCrime := true, intendsToSellOrExchange := false, valueCents := 200000 } == false)

-- not unlawfully possessed (P01): must unlawfully possess
#guard (isGuilty { unlawfullyPossesses := false, acquiredByVehicleCrime := true, intendsToSellOrExchange := true, valueCents := 200000 } == false)

-- not from vehicle crime (P01): property must be acquired through listed acts
#guard (isGuilty { unlawfullyPossesses := true, acquiredByVehicleCrime := false, intendsToSellOrExchange := true, valueCents := 200000 } == false)

end CaliforniaLaw.PEN.S496_5
