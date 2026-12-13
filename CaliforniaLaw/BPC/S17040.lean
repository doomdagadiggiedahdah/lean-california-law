/-!
# Business and Professions Code § 17040

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** It is unlawful for any person engaged in the production, manufacture, distribution or sale of any article or product of general use or consumption, with intent to destroy the competition of any regular established dealer in such article or product, or to prevent the competition of any person who in good faith, intends and attempts to become such dealer, to create locality discriminations.

**P02** Nothing in this section prohibits the meeting in good faith of a competitive price.
-/

/-!
## Choices made where the text is open

- The in-force date is only known to be between 1941-01-01 and 1943-01-01; the header has no date field, so no date check is modelled.
- P02: I read the good-faith competitive price exception as removing the act from the prohibition entirely, whatever the intent.
- P01: "locality discriminations" is left to a court; the header gives it as one yes/no fact.
- P01: "good faith" in the new-dealer branch is part of the header fact intentPreventNewDealer.
-/

/-!
## Points a checker marked as unclear or missing

- P02 says nothing in the section prohibits good-faith meeting of a competitive price; the code treats this as removing the act entirely even if the locality discrimination also exceeds what meeting the price required. Fair reading given a single Bool.
- intentPreventNewDealer folds in the requirement that the would-be dealer acts in good faith and both intends and attempts to become a dealer; the facts cannot separately express a would-be dealer who only intends, or acts in bad faith, so correctness depends on the user setting that one Bool correctly.
-/

namespace CaliforniaLaw.BPC.S17040

/-- Facts about a possible locality discrimination (BPC 17040). -/
structure Case where
  /-- P01: the person is engaged in the production, manufacture, distribution or sale of the article or product. -/
  engagedInTrade : Bool := false
  /-- P01: the article or product is one of general use or consumption. -/
  generalUseProduct : Bool := false
  /-- P01: the person created a locality discrimination. -/
  createdLocalityDiscrimination : Bool := false
  /-- P01: the person acted with intent to destroy the competition of a regular established dealer in the article or product. -/
  intentDestroyEstablishedDealer : Bool := false
  /-- P01: the person acted with intent to prevent the competition of someone who in good faith intends and attempts to become such a dealer. -/
  intentPreventNewDealer : Bool := false
  /-- P02: the person's act was the meeting in good faith of a competitive price. -/
  meetingCompetitivePriceInGoodFaith : Bool := false
  deriving DecidableEq, Repr

/-- Whether the act is unlawful under the section (P01, P02). Does NOT cover any penalty or remedy. -/
/- P01: "It is unlawful for any person engaged in the production, manufacture, distribution
   or sale of any article or product of general use or consumption, with intent to destroy
   the competition of any regular established dealer ... or to prevent the competition of
   any person who in good faith, intends and attempts to become such dealer, to create
   locality discriminations."
   P02: "Nothing in this section prohibits the meeting in good faith of a competitive price."
   The intent is either of the two (the "or"); P02 removes the act from the prohibition. -/
def isUnlawful (c : Case) : Bool :=
  c.engagedInTrade && c.generalUseProduct && c.createdLocalityDiscrimination &&
  (c.intentDestroyEstablishedDealer || c.intentPreventNewDealer) &&
  !c.meetingCompetitivePriceInGoodFaith

#guard isUnlawful { engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true, intentDestroyEstablishedDealer := true } == true
#guard isUnlawful { engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true, intentPreventNewDealer := true } == true
#guard isUnlawful { engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true, intentDestroyEstablishedDealer := true, intentPreventNewDealer := true } == true
#guard isUnlawful { engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true } == false
#guard isUnlawful { engagedInTrade := true, generalUseProduct := true, intentDestroyEstablishedDealer := true } == false
#guard isUnlawful { engagedInTrade := true, createdLocalityDiscrimination := true, intentDestroyEstablishedDealer := true } == false
#guard isUnlawful { generalUseProduct := true, createdLocalityDiscrimination := true, intentDestroyEstablishedDealer := true } == false
#guard isUnlawful { engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true, intentDestroyEstablishedDealer := true, meetingCompetitivePriceInGoodFaith := true } == false
#guard isUnlawful {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements, intent to destroy established dealer (P01): every P01 element met with first intent
#guard (isUnlawful {engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true, intentDestroyEstablishedDealer := true} == true)

-- all elements, intent to prevent new dealer (P01): second alternative intent suffices
#guard (isUnlawful {engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true, intentPreventNewDealer := true} == true)

-- both intents (P01): either intent suffices, both also
#guard (isUnlawful {engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true, intentDestroyEstablishedDealer := true, intentPreventNewDealer := true} == true)

-- no intent (P01): intent is required
#guard (isUnlawful {engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true} == false)

-- not engaged in trade (P01): only persons engaged in production, manufacture, distribution or sale
#guard (isUnlawful {generalUseProduct := true, createdLocalityDiscrimination := true, intentDestroyEstablishedDealer := true} == false)

-- not general use product (P01): product must be of general use or consumption
#guard (isUnlawful {engagedInTrade := true, createdLocalityDiscrimination := true, intentDestroyEstablishedDealer := true} == false)

-- no locality discrimination created (P01): the prohibited act is creating locality discriminations
#guard (isUnlawful {engagedInTrade := true, generalUseProduct := true, intentDestroyEstablishedDealer := true, intentPreventNewDealer := true} == false)

-- destroy intent but meeting competitive price in good faith (P01 P02): P02 exception
#guard (isUnlawful {engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true, intentDestroyEstablishedDealer := true, meetingCompetitivePriceInGoodFaith := true} == false)

-- prevent intent but meeting competitive price in good faith (P01 P02): P02 exception
#guard (isUnlawful {engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true, intentPreventNewDealer := true, meetingCompetitivePriceInGoodFaith := true} == false)

-- meeting price, no intent (P01 P02): no intent and exception both apply
#guard (isUnlawful {engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true, meetingCompetitivePriceInGoodFaith := true} == false)

-- all defaults (P01): no elements met
#guard (isUnlawful {} == false)

-- every field true (P01 P02): good-faith meeting of competitive price is not prohibited
#guard (isUnlawful {engagedInTrade := true, generalUseProduct := true, createdLocalityDiscrimination := true, intentDestroyEstablishedDealer := true, intentPreventNewDealer := true, meetingCompetitivePriceInGoodFaith := true} == false)

end CaliforniaLaw.BPC.S17040
