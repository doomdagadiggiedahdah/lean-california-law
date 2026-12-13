/-!
# Business and Professions Code § 16729

Status: **passed**

## The law

Stats. 2025, Ch. 338, Sec. 1 (AB 325, 2025-26 session). In force from 2026-01-01.

**P01** (a) It shall be unlawful for a person to use or distribute a common pricing algorithm as part of a contract, combination in the form of a trust, or conspiracy to restrain trade or commerce in violation of this chapter.

**P02** (b) It shall be unlawful for a person to use or distribute a common pricing algorithm if the person coerces another person to set or adopt a recommended price or commercial term recommended by the common pricing algorithm for the same or similar products or services in the jurisdiction of this state.

**P03** (c) Nothing in this section shall impair or limit the applicability of antitrust laws.

**P04** (d) For purposes of this section, the following definitions apply:

**P05** (1) “Antitrust laws” means the provisions of this part.

**P06** (2) “Commercial term” includes, without limitation, any of the following:

**P07** (A) Level of service.
(B) Availability.

**P08** (C) Output, including quantities of products produced or distributed or the amount or level of service provided.

**P09** (3) “Common pricing algorithm” means any
methodology, including a computer, software, or other technology, used by two or more persons, that uses competitor data to recommend, align, stabilize, set, or otherwise influence a price or commercial
term.

**P10** (4) “Distribute,” “distribution,” and “distributing” include selling, licensing, providing access to, or otherwise making available by any means, including through a subscription or the sale of a service.

**P11** (5) “Person” has the same meaning as defined in Section 16702 and does not include the end consumer of a product or service.

**P12** (6) “Price” means the amount of money or other thing of value, whether tangible or not, expected, required, or given in payment for any product or service, including compensation paid to an employee or independent contractor for services provided.
-/

/-!
## Choices made where the text is open

- P09 says "used by two or more persons". Must the actor be one of those persons, or can it be any two users? The header has one flag and I used it as given.
- P01 requires the conduct to be part of a restraint "in violation of this chapter". That is a legal conclusion left to a court; I use the header flag partOfRestraintOfTrade as given.
- P02 coercion: I treat coercesAdoption as covering "same or similar products or services in the jurisdiction of this state" without separate checks.
- P11 defines "person" by Section 16702, which is not in this text. The header flag isPerson is used as given.
-/

/-!
## Points a checker marked as unclear or missing

- P11 excludes end consumers from 'person'; whether end consumers are counted toward 'used by two or more persons' (P09) is left to whoever sets usedByTwoOrMorePersons.
- P02's limits (the coerced party is another person, the price/term is for the same or similar products or services, in this state) are folded into the single coercesAdoption Bool.
-/

namespace CaliforniaLaw.BPC.S16729

/-- A person's use or distribution of a pricing algorithm (BPC 16729). -/
structure Case where
  /-- The methodology is used by two or more persons (P09). -/
  usedByTwoOrMorePersons : Bool := false
  /-- It uses competitor data (P09). -/
  usesCompetitorData : Bool := false
  /-- It recommends, aligns, stabilizes, sets or otherwise influences a price or commercial term (P09). -/
  influencesPriceOrTerm : Bool := false
  /-- The actor used or distributed it (distribute includes selling, licensing, providing access) (P10). -/
  usedOrDistributed : Bool := false
  /-- The actor is a person; false for an end consumer (P11). -/
  isPerson : Bool := true
  /-- The use or distribution is part of a contract, combination or conspiracy to restrain trade in violation of the chapter (P01). -/
  partOfRestraintOfTrade : Bool := false
  /-- The actor coerces another person to adopt the recommended price or commercial term for same or similar products or services in California (P02). -/
  coercesAdoption : Bool := false
  deriving DecidableEq, Repr

/-- Whether the use or distribution is unlawful under subdivision (a) or (b). Does NOT cover other antitrust liability (P03) or penalties. -/
-- P09: "'Common pricing algorithm' means any methodology ... used by two or more persons, that uses competitor
-- data to recommend, align, stabilize, set, or otherwise influence a price or commercial term."
-- P01: "unlawful for a person to use or distribute a common pricing algorithm as part of a contract,
-- combination in the form of a trust, or conspiracy to restrain trade or commerce in violation of this chapter."
-- P02: "unlawful for a person to use or distribute a common pricing algorithm if the person coerces another
-- person to set or adopt a recommended price or commercial term..."
-- P11: a person does not include the end consumer.
def isUnlawful (c : Case) : Bool :=
  let algorithm := c.usedByTwoOrMorePersons && c.usesCompetitorData && c.influencesPriceOrTerm
  let actor := c.isPerson && c.usedOrDistributed
  (algorithm && actor) && (c.partOfRestraintOfTrade || c.coercesAdoption)

def algo : Case :=
  { usedByTwoOrMorePersons := true, usesCompetitorData := true, influencesPriceOrTerm := true,
    usedOrDistributed := true }

#guard isUnlawful {} = false
#guard isUnlawful algo = false
#guard isUnlawful { algo with partOfRestraintOfTrade := true } = true
#guard isUnlawful { algo with coercesAdoption := true } = true
#guard isUnlawful { algo with partOfRestraintOfTrade := true, coercesAdoption := true } = true
#guard isUnlawful { algo with partOfRestraintOfTrade := true, usedByTwoOrMorePersons := false } = false
#guard isUnlawful { algo with partOfRestraintOfTrade := true, usesCompetitorData := false } = false
#guard isUnlawful { algo with coercesAdoption := true, influencesPriceOrTerm := false } = false
#guard isUnlawful { algo with coercesAdoption := true, usedOrDistributed := false } = false
#guard isUnlawful { algo with coercesAdoption := true, isPerson := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- common algorithm in restraint of trade (P01 P09): subdivision (a)
#guard (isUnlawful {usedByTwoOrMorePersons := true, usesCompetitorData := true, influencesPriceOrTerm := true, usedOrDistributed := true, isPerson := true, partOfRestraintOfTrade := true} == true)

-- common algorithm with coercion (P02 P09): subdivision (b)
#guard (isUnlawful {usedByTwoOrMorePersons := true, usesCompetitorData := true, influencesPriceOrTerm := true, usedOrDistributed := true, isPerson := true, coercesAdoption := true} == true)

-- both restraint and coercion (P01 P02): both subdivisions
#guard (isUnlawful {usedByTwoOrMorePersons := true, usesCompetitorData := true, influencesPriceOrTerm := true, usedOrDistributed := true, isPerson := true, partOfRestraintOfTrade := true, coercesAdoption := true} == true)

-- common algorithm, no restraint, no coercion (P01 P02): mere use is not made unlawful by (a) or (b)
#guard (isUnlawful {usedByTwoOrMorePersons := true, usesCompetitorData := true, influencesPriceOrTerm := true, usedOrDistributed := true, isPerson := true} == false)

-- used by only one person (P09): not a common pricing algorithm
#guard (isUnlawful {usedByTwoOrMorePersons := false, usesCompetitorData := true, influencesPriceOrTerm := true, usedOrDistributed := true, isPerson := true, partOfRestraintOfTrade := true, coercesAdoption := true} == false)

-- no competitor data (P09): not a common pricing algorithm
#guard (isUnlawful {usedByTwoOrMorePersons := true, usesCompetitorData := false, influencesPriceOrTerm := true, usedOrDistributed := true, isPerson := true, partOfRestraintOfTrade := true, coercesAdoption := true} == false)

-- does not influence price or term (P09): not a common pricing algorithm
#guard (isUnlawful {usedByTwoOrMorePersons := true, usesCompetitorData := true, influencesPriceOrTerm := false, usedOrDistributed := true, isPerson := true, partOfRestraintOfTrade := true, coercesAdoption := true} == false)

-- not used or distributed (P01 P02 P10): must use or distribute
#guard (isUnlawful {usedByTwoOrMorePersons := true, usesCompetitorData := true, influencesPriceOrTerm := true, usedOrDistributed := false, isPerson := true, partOfRestraintOfTrade := true, coercesAdoption := true} == false)

-- end consumer (P11): person does not include end consumer
#guard (isUnlawful {usedByTwoOrMorePersons := true, usesCompetitorData := true, influencesPriceOrTerm := true, usedOrDistributed := true, isPerson := false, partOfRestraintOfTrade := true, coercesAdoption := true} == false)

-- end consumer, restraint only (P01 P11): not a person
#guard (isUnlawful {usedByTwoOrMorePersons := true, usesCompetitorData := true, influencesPriceOrTerm := true, usedOrDistributed := true, isPerson := false, partOfRestraintOfTrade := true} == false)

-- one-person algorithm with coercion only (P02 P09): not common
#guard (isUnlawful {usedByTwoOrMorePersons := false, usesCompetitorData := true, influencesPriceOrTerm := true, usedOrDistributed := true, isPerson := true, coercesAdoption := true} == false)

-- no competitor data, restraint only (P01 P09): not common
#guard (isUnlawful {usedByTwoOrMorePersons := true, usesCompetitorData := false, influencesPriceOrTerm := true, usedOrDistributed := true, isPerson := true, partOfRestraintOfTrade := true} == false)

-- defaults (P01 P02): nothing used
#guard (isUnlawful {} == false)

end CaliforniaLaw.BPC.S16729
