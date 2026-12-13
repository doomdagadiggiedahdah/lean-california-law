/-!
# Labor Code § 216

Status: **passed**

## The law

Stats. 1959, Ch. 1358. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** In addition to any other penalty imposed by this article, any person, or an agent, manager, superintendent, or officer thereof is guilty of a misdemeanor, who:

**P02** (a) Having the ability to pay, willfully refuses to pay wages due and payable after demand has been made.

**P03** (b) Falsely denies the amount or validity thereof, or that the same is due, with intent to secure for himself, his employer or other person, any discount upon such indebtedness, or with intent to annoy, harass, oppress, hinder, delay, or defraud, the person to whom such indebtedness is due.
-/

/-!
## Choices made where the text is open

- Does (b) (false denial) require that wages are actually due and payable, or that a demand was made? The text says neither, so I required neither.
- Are (a) and (b) alternatives or both required? The intro "who:" is followed by two separate items; I read them as alternatives (the header says "either").
- In (b), do the two intents ("discount" or "annoy, harass...") work as alternatives? I read them as joined by "or".
- (b) false denial with required intent where `wagesDueAndPayable` is false: whether (b) requires the wages to be currently due and payable (vs. an indebtedness existing whose due-ness is falsely denied) is not settled by the words.
-/

/-!
## Points a checker marked as unclear or missing

- P03 — the code does not separately require wagesDueAndPayable for (b). A false denial that the wages are due, or of their amount or validity, already assumes a wage debt exists, so this is a fair reading.
- P01 — 'person, or an agent, manager, superintendent, or officer thereof' is merged into isCoveredPerson. This does not change any answer.
-/

namespace CaliforniaLaw.LAB.S216

/-- Facts about one person's conduct about unpaid wages. -/
structure Case where
  /-- The person is a person, or an agent, manager, superintendent or officer of one, who owes the wages. P01 -/
  isCoveredPerson : Bool := false
  /-- Wages are due and payable. P02 -/
  wagesDueAndPayable : Bool := false
  /-- A demand for the wages has been made. P02 -/
  demandMade : Bool := false
  /-- The person has the ability to pay. P02 -/
  hasAbilityToPay : Bool := false
  /-- The person willfully refuses to pay. P02 -/
  willfullyRefuses : Bool := false
  /-- The person falsely denies the amount or validity of the indebtedness, or that it is due. P03 -/
  falselyDeniesAmountValidityOrDue : Bool := false
  /-- The denial was made with intent to secure for the person, their employer or another person a discount on the indebtedness. P03 -/
  intentToSecureDiscount : Bool := false
  /-- The denial was made with intent to annoy, harass, oppress, hinder, delay or defraud the person owed. P03 -/
  intentToAnnoyHarassOppressHinderDelayOrDefraud : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is guilty of a misdemeanor under this section (either (a) or (b)). Does NOT cover other penalties of the article. -/
-- "any person, or an agent, manager, superintendent, or officer thereof is guilty of a
-- misdemeanor, who: (a) Having the ability to pay, willfully refuses to pay wages due and
-- payable after demand has been made. (b) Falsely denies the amount or validity thereof, or
-- that the same is due, with intent to secure for himself, his employer or other person, any
-- discount upon such indebtedness, or with intent to annoy, harass, oppress, hinder, delay,
-- or defraud, the person to whom such indebtedness is due."
-- Reading: (a) and (b) are alternatives. (b) needs a false denial plus either intent; it
-- does not need a demand, and I do not separately require wagesDueAndPayable for it.
def isGuiltyOfMisdemeanor (c : Case) : Bool :=
  let partA := c.wagesDueAndPayable && c.demandMade && c.hasAbilityToPay && c.willfullyRefuses
  let partB := c.falselyDeniesAmountValidityOrDue &&
    (c.intentToSecureDiscount || c.intentToAnnoyHarassOppressHinderDelayOrDefraud)
  c.isCoveredPerson && (partA || partB)

/-- Test helper: a full (a) case. -/
def tA : Case :=
  { isCoveredPerson := true, wagesDueAndPayable := true, demandMade := true,
    hasAbilityToPay := true, willfullyRefuses := true }

#guard isGuiltyOfMisdemeanor tA
#guard !isGuiltyOfMisdemeanor { tA with isCoveredPerson := false }
#guard !isGuiltyOfMisdemeanor { tA with wagesDueAndPayable := false }
#guard !isGuiltyOfMisdemeanor { tA with demandMade := false }
#guard !isGuiltyOfMisdemeanor { tA with hasAbilityToPay := false }
#guard !isGuiltyOfMisdemeanor { tA with willfullyRefuses := false }
#guard isGuiltyOfMisdemeanor { isCoveredPerson := true, falselyDeniesAmountValidityOrDue := true, intentToSecureDiscount := true }
#guard isGuiltyOfMisdemeanor { isCoveredPerson := true, falselyDeniesAmountValidityOrDue := true, intentToAnnoyHarassOppressHinderDelayOrDefraud := true }
#guard !isGuiltyOfMisdemeanor { isCoveredPerson := true, falselyDeniesAmountValidityOrDue := true }
#guard !isGuiltyOfMisdemeanor { isCoveredPerson := true, intentToSecureDiscount := true }
#guard !isGuiltyOfMisdemeanor { falselyDeniesAmountValidityOrDue := true, intentToSecureDiscount := true }
#guard !isGuiltyOfMisdemeanor {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) all elements (P01 P02): able, willful refusal after demand
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := true, wagesDueAndPayable := true, demandMade := true, hasAbilityToPay := true, willfullyRefuses := true} == true)

-- (a) no demand (P01 P02): refusal must be after demand
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := true, wagesDueAndPayable := true, demandMade := false, hasAbilityToPay := true, willfullyRefuses := true} == false)

-- (a) no ability to pay (P01 P02): having the ability to pay required
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := true, wagesDueAndPayable := true, demandMade := true, hasAbilityToPay := false, willfullyRefuses := true} == false)

-- (a) not willful (P01 P02): refusal must be willful
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := true, wagesDueAndPayable := true, demandMade := true, hasAbilityToPay := true, willfullyRefuses := false} == false)

-- (a) wages not due (P01 P02): wages must be due and payable
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := true, wagesDueAndPayable := false, demandMade := true, hasAbilityToPay := true, willfullyRefuses := true} == false)

-- (a) not covered person (P01 P02): must be person or its agent/officer
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := false, wagesDueAndPayable := true, demandMade := true, hasAbilityToPay := true, willfullyRefuses := true} == false)

-- (b) false denial for discount (P01 P03): false denial with intent to secure discount
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := true, wagesDueAndPayable := true, falselyDeniesAmountValidityOrDue := true, intentToSecureDiscount := true} == true)

-- (b) false denial to harass (P01 P03): false denial with intent to annoy etc.
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := true, wagesDueAndPayable := true, falselyDeniesAmountValidityOrDue := true, intentToAnnoyHarassOppressHinderDelayOrDefraud := true} == true)

-- (b) false denial, no intent (P01 P03): intent element missing
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := true, wagesDueAndPayable := true, falselyDeniesAmountValidityOrDue := true} == false)

-- (b) intent but no false denial (P01 P03): no false denial
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := true, wagesDueAndPayable := true, intentToSecureDiscount := true, intentToAnnoyHarassOppressHinderDelayOrDefraud := true} == false)

-- (b) not covered person (P01 P03): must be covered person
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := false, wagesDueAndPayable := true, falselyDeniesAmountValidityOrDue := true, intentToSecureDiscount := true} == false)

-- (b) no demand and no ability needed (P01 P03): (b) has no demand or ability element
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := true, wagesDueAndPayable := true, demandMade := false, hasAbilityToPay := false, falselyDeniesAmountValidityOrDue := true, intentToAnnoyHarassOppressHinderDelayOrDefraud := true} == true)

-- both (a) and (b) (P01 P02 P03): either branch suffices
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := true, wagesDueAndPayable := true, demandMade := true, hasAbilityToPay := true, willfullyRefuses := true, falselyDeniesAmountValidityOrDue := true, intentToSecureDiscount := true} == true)

-- (a) fails, (b) holds (P01 P02 P03): (b) independent of ability
#guard (isGuiltyOfMisdemeanor {isCoveredPerson := true, wagesDueAndPayable := true, demandMade := true, hasAbilityToPay := false, willfullyRefuses := true, falselyDeniesAmountValidityOrDue := true, intentToSecureDiscount := true} == true)

-- all defaults (P01): nothing
#guard (isGuiltyOfMisdemeanor {} == false)

end CaliforniaLaw.LAB.S216
