/-!
# Business and Professions Code § 17525

Status: **passed**

## The law

Stats. 2021, Ch. 124, Sec. 2 (AB 938, 2021-22 session). In force from 2022-01-01.

**P01** (a) It is unlawful for a person, with a bad faith intent, to register, traffic in, or use a domain or subdomain name that is identical or confusingly similar to, because of, among other things, misspelling of the domain or subdomain name, either of the following:

**P02** (1) The personal name of another living person or deceased personality, without regard to the goods or services of the parties.

**P03** (2) The name of any of the following used to sell or resell, or offer to sell or resell, goods:

**P04** (A) A specific professional or collegiate sports team, professional or collegiate sports league, theme or amusement park, or venue where concerts, sports, or
other live entertainment events are held.

**P05** (B) A specific event, performance, or exhibition, including the name of a person, professional or collegiate team, performance, group, or entity scheduled to perform or appear at that event.

**P06** (b) This section does not apply in the case of a name registered as a domain name or subdomain name in either of the following circumstances:

**P07** (1) The personal name described in paragraph (1) of subdivision (a) is connected to a work of authorship, including, but not limited to, fictional or nonfictional entertainment, and dramatic, literary, audiovisual, or musical works.

**P08** (2) The person whose personal name is described in paragraph (1) of subdivision (a) or the authorized agent of an entity whose name is described by paragraph (2) of subdivision (a) consents to the registration, trafficking, or use of the name as a domain or subdomain name.

**P09** (c) A domain name registrar, a domain name registry, or any other domain name registration authority that takes any action described in subdivision (a) that affects a domain name shall not be liable to any person for that action, regardless of whether the domain name is finally determined to infringe or dilute a trademark or service mark.

**P10** (d) A party who has
suffered injury in fact and has lost money or property as a result of a violation of this section may bring a civil action for recovery of actual, consequential, and punitive damages, if warranted, and shall be awarded reasonable attorney’s fees if the action is resolved in that party’s favor.

**P11** (e) For purposes of this section, “goods” includes tickets to a concert, sporting event, or other live entertainment event. “Goods” also includes clothing and memorabilia bearing the name or trademark of an entity described in paragraph (2) of subdivision (a).

**P12** (f) A person who registers, traffics in, or uses a domain or subdomain name in violation of paragraph (1) or (2) of subdivision (a) without the consent described in paragraph (2) of subdivision (b) is presumed to have done so with a bad faith intent.

**P13** This presumption is a presumption affecting the burden of proof.

**P14** (g) The remedies provided by this section are cumulative and shall not be construed as restricting a remedy that is otherwise available, including, but not limited to, a remedy available under Chapter 2 (commencing with Section 14200) of Division 6, or Chapter 4 (commencing with Section 17000) of Part 2 of Division 7.
-/

/-!
## Choices made where the text is open

- "Goods" "includes" tickets and clothing/memorabilia (P11): I read this as non-exhaustive, so any goods sold satisfy (a)(2) and goodsIncludedInDefinition is ignored. Please confirm.
- Registrar shield (P09): I applied it whenever the actor is a registration authority, without checking that the action is one "described in subdivision (a)". Please confirm.
- Work-of-authorship exception (b)(1) is applied only to personal names, as its text says. Consent (b)(2) applies to both kinds of name.
- The presumption of bad faith (P12) is applied as: no consent and not rebutted. Whether "burden of proof" (P13) changes who must show what is left to the court.
- Whether a name used to sell goods must be the name of the seller's own goods or any goods is not stated; I took any goods.
- For a team/venue/event name used to sell items, whether `goodsIncludedInDefinition = false` defeats the claim: (e) says "goods" *includes* tickets and memorabilia, so other items may still be goods.
- Whether a registrar's own action is "unlawful" under `isUnlawful` (P09 only removes liability).
-/

/-!
## Points a checker marked as unclear or missing

- P11 says 'goods' 'includes' tickets, clothing and memorabilia. The code reads this as non-exhaustive, so any goods count. That is a fair reading.
- P02 requires the personal name of 'another' living person or deceased personality; there is no fact for the registrant using their own name, which would take the case outside (a)(1).
- P10 mandatory attorney's fees on a favorable resolution and P14 cumulative remedies are not modeled.
-/

namespace CaliforniaLaw.BPC.S17525

/-- What the domain name is identical or confusingly similar to (P02-P05). -/
inductive NameKind where
  /-- Personal name of another living person or deceased personality (P02). -/
  | personalName
  /-- Name of a sports team or league, theme/amusement park, or concert/sports/live entertainment venue (P04). -/
  | teamLeagueParkVenue
  /-- Name of a specific event, performance or exhibition, or of a person, team, group or entity scheduled to appear there (P05). -/
  | eventOrPerformer
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- A domain or subdomain name situation. -/
structure Case where
  /-- The person registered, trafficked in, or used the domain or subdomain name (P01). -/
  registeredTraffickedOrUsed : Bool := false
  /-- The domain name is identical or confusingly similar (including by misspelling) to the name (P01). -/
  identicalOrConfusinglySimilar : Bool := false
  /-- Which kind of name it matches (P02-P05). -/
  nameKind : NameKind := NameKind.other
  /-- For team/venue/event names: the domain is used to sell, resell or offer goods (P03). -/
  usedToSellGoods : Bool := false
  /-- The goods are tickets to live events, or clothing/memorabilia bearing the entity's name or trademark, or other goods (P11). -/
  goodsIncludedInDefinition : Bool := false
  /-- Bad faith intent is shown by evidence other than the presumption (P01). -/
  badFaithIntentShown : Bool := false
  /-- The presumption of bad faith (P12) has been rebutted by evidence. -/
  presumptionRebutted : Bool := false
  /-- The personal name is connected to a work of authorship, such as fictional or nonfictional, dramatic, literary, audiovisual or musical works (P07). -/
  connectedToWorkOfAuthorship : Bool := false
  /-- The named person, or the authorized agent of the named entity, consented to the registration, trafficking or use (P08). -/
  consentGiven : Bool := false
  /-- The actor is a domain name registrar, registry or other registration authority taking action affecting a domain name (P09). -/
  actorIsRegistrationAuthority : Bool := false
  /-- A party suffered injury in fact (P10). -/
  injuryInFact : Bool := false
  /-- The party lost money or property as a result of the violation (P10). -/
  lostMoneyOrProperty : Bool := false
  deriving DecidableEq, Repr

/-- Helper: whether the name matched is one of the protected kinds. A personal name is covered without regard to goods; team, venue, event and performer names are covered only if the domain is used to sell or offer goods. "Goods" is defined with "includes", so any goods count and goodsIncludedInDefinition is not needed. -/
def nameCovered (c : Case) : Bool :=
  match c.nameKind with
  | NameKind.personalName => true
  | NameKind.teamLeagueParkVenue => c.usedToSellGoods
  | NameKind.eventOrPerformer => c.usedToSellGoods
  | NameKind.other => false

/-- Helper: bad faith intent, either shown, or presumed when there is no consent and the presumption was not rebutted. -/
/- "A person who registers, traffics in, or uses a domain or subdomain name in violation of paragraph (1) or (2) of subdivision (a) without the consent described in paragraph (2) of subdivision (b) is presumed to have done so with a bad faith intent." -/
def badFaithPresentOrPresumed (c : Case) : Bool :=
  c.badFaithIntentShown || (!c.consentGiven && !c.presumptionRebutted)

/-- Helper: the (b) exceptions: personal name connected to a work of authorship (only for personal names), or consent. -/
/- "This section does not apply in the case of a name registered as a domain name or subdomain name in either of the following circumstances: (1) The personal name ... is connected to a work of authorship ... (2) The person ... or the authorized agent of an entity ... consents ..." -/
def exceptionApplies (c : Case) : Bool :=
  (c.nameKind == NameKind.personalName && c.connectedToWorkOfAuthorship) || c.consentGiven

/-- Whether the conduct is unlawful under (a), not excused by (b) exceptions, with bad faith either shown or presumed (no consent, presumption not rebutted; P12). 1 = unlawful, 0 = not. Does NOT cover remedies. -/
/- "It is unlawful for a person, with a bad faith intent, to register, traffic in, or use a domain or subdomain name that is identical or confusingly similar to ... (1) The personal name of another living person or deceased personality, without regard to the goods or services of the parties. (2) The name of any of the following used to sell or resell, or offer to sell or resell, goods ..." -/
def isUnlawful (c : Case) : Nat :=
  if c.registeredTraffickedOrUsed && c.identicalOrConfusinglySimilar && nameCovered c
      && badFaithPresentOrPresumed c && !exceptionApplies c then 1 else 0

/-- Whether a party may bring a civil action for damages for a violation: the conduct is unlawful, injury in fact and loss of money or property (P10). 1 = may, 0 = may not. Does NOT cover amount. -/
/- "A party who has suffered injury in fact and has lost money or property as a result of a violation of this section may bring a civil action for recovery of actual, consequential, and punitive damages ..."
   Also (c): a registrar, registry or registration authority "shall not be liable to any person for that action", so no damages action lies against such an actor. -/
def mayBringCivilAction (c : Case) : Nat :=
  if isUnlawful c == 1 && c.injuryInFact && c.lostMoneyOrProperty && !c.actorIsRegistrationAuthority then 1 else 0

/-- Whether the actor is shielded from liability for its action under (c): a registrar, registry or registration authority taking the action (P09). 1 = shielded, 0 = not. -/
/- "A domain name registrar, a domain name registry, or any other domain name registration authority that takes any action described in subdivision (a) that affects a domain name shall not be liable to any person for that action, regardless of whether the domain name is finally determined to infringe or dilute a trademark or service mark." -/
def registrarShielded (c : Case) : Nat :=
  if c.actorIsRegistrationAuthority then 1 else 0

-- Tests
#guard isUnlawful { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName } == 1
#guard isUnlawful { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, consentGiven := true } == 0
#guard isUnlawful { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, presumptionRebutted := true } == 0
#guard isUnlawful { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, presumptionRebutted := true, badFaithIntentShown := true } == 1
#guard isUnlawful { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, connectedToWorkOfAuthorship := true } == 0
#guard isUnlawful { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.teamLeagueParkVenue, usedToSellGoods := false } == 0
#guard isUnlawful { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.teamLeagueParkVenue, usedToSellGoods := true } == 1
#guard isUnlawful { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.eventOrPerformer, usedToSellGoods := true, consentGiven := true } == 0
#guard isUnlawful { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.other, usedToSellGoods := true } == 0
#guard isUnlawful { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := false, nameKind := NameKind.personalName } == 0
#guard mayBringCivilAction { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, injuryInFact := true, lostMoneyOrProperty := true } == 1
#guard mayBringCivilAction { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, injuryInFact := true, lostMoneyOrProperty := false } == 0
#guard mayBringCivilAction { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, injuryInFact := true, lostMoneyOrProperty := true, actorIsRegistrationAuthority := true } == 0
#guard registrarShielded { actorIsRegistrationAuthority := true } == 1
#guard registrarShielded { actorIsRegistrationAuthority := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- personal name, presumed bad faith (P01 P02 P12): no consent so bad faith presumed; personal name regardless of goods
#guard (isUnlawful {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName} == 1)

-- not identical or confusingly similar (P01): domain must be identical or confusingly similar
#guard (isUnlawful {registeredTraffickedOrUsed := true, nameKind := NameKind.personalName, badFaithIntentShown := true} == 0)

-- not registered, trafficked or used (P01): no prohibited act
#guard (isUnlawful {identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, badFaithIntentShown := true} == 0)

-- personal name connected to work of authorship (P07): (b)(1) exception
#guard (isUnlawful {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, connectedToWorkOfAuthorship := true, badFaithIntentShown := true} == 0)

-- personal name with consent (P08): (b)(2) exception
#guard (isUnlawful {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, consentGiven := true, badFaithIntentShown := true} == 0)

-- presumption rebutted, no other bad faith (P01 P12 P13): no bad faith intent
#guard (isUnlawful {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, presumptionRebutted := true} == 0)

-- presumption rebutted but bad faith shown (P01 P12): bad faith proved directly
#guard (isUnlawful {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, presumptionRebutted := true, badFaithIntentShown := true} == 1)

-- team name used to sell tickets (P03 P04 P11 P12): (a)(2)(A) with goods, presumed bad faith
#guard (isUnlawful {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.teamLeagueParkVenue, usedToSellGoods := true, goodsIncludedInDefinition := true} == 1)

-- team name not used to sell goods (P03 P04): (a)(2) requires use to sell goods
#guard (isUnlawful {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.teamLeagueParkVenue, badFaithIntentShown := true} == 0)

-- event name used to sell goods (P03 P05 P11): (a)(2)(B)
#guard (isUnlawful {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.eventOrPerformer, usedToSellGoods := true, goodsIncludedInDefinition := true} == 1)

-- other kind of name (P01): not a protected name
#guard (isUnlawful {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.other, usedToSellGoods := true, goodsIncludedInDefinition := true, badFaithIntentShown := true} == 0)

-- team name with work of authorship still unlawful (P04 P07): (b)(1) applies only to personal names
#guard (isUnlawful {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.teamLeagueParkVenue, usedToSellGoods := true, goodsIncludedInDefinition := true, connectedToWorkOfAuthorship := true} == 1)

-- event name with agent consent (P05 P08): (b)(2) consent
#guard (isUnlawful {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.eventOrPerformer, usedToSellGoods := true, goodsIncludedInDefinition := true, consentGiven := true, badFaithIntentShown := true} == 0)

-- civil action with injury and loss (P10): violation, injury in fact, lost money
#guard (mayBringCivilAction {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, injuryInFact := true, lostMoneyOrProperty := true} == 1)

-- civil action injury but no loss (P10): must also lose money or property
#guard (mayBringCivilAction {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, injuryInFact := true} == 0)

-- civil action loss but no injury in fact (P10): must suffer injury in fact
#guard (mayBringCivilAction {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, lostMoneyOrProperty := true} == 0)

-- civil action where consent excused conduct (P08 P10): no violation
#guard (mayBringCivilAction {registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, consentGiven := true, injuryInFact := true, lostMoneyOrProperty := true} == 0)

-- registrar shielded (P09): registrar not liable
#guard (registrarShielded {actorIsRegistrationAuthority := true, registeredTraffickedOrUsed := true} == 1)

-- non-registrar not shielded (P09): only registration authorities
#guard (registrarShielded {registeredTraffickedOrUsed := true} == 0)

-- audit 1 case 0 (whole section): The actor is a registration authority that took an action described in (a). Subdivision (c) says it is not liable to any person for that action, so no damages action lies against it even though there was injury and loss of money. The other side could argue that (c) only blocks liability and not the right to sue under (d), but a damages action against a party that cannot be liable is not available, so the claim that the value is 0 holds.
#guard (mayBringCivilAction { registeredTraffickedOrUsed := true, identicalOrConfusinglySimilar := true, nameKind := NameKind.personalName, injuryInFact := true, lostMoneyOrProperty := true, actorIsRegistrationAuthority := true } == 0)

end CaliforniaLaw.BPC.S17525
