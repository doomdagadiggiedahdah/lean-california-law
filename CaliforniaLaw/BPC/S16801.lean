/-!
# Business and Professions Code § 16801

Status: **passed**

## The law

Stats. 1953, Ch. 67. In force from between 1953-01-01 and 1955-01-01 (exact day not in files).

**P01** It is unlawful for any corporation organized under the laws of this State, or the board of directors, trustees, stockholders, agents, or officers of any corporation, to pass or enforce any rule, by-law, or regulation whereby any officer, stockholder, member, shareholder, agent, servant thereof, or any other person in any way interested in or connected with such corporation shall in any respect be prohibited, prevented, or enjoined from buying livestock in any market in this State where livestock is brought to be sold.

**P02** Every such rule, regulation, or by-law is declared to be contrary to the public policy of this State, and is unlawful and void.

**P03** Any person who attempts, directly or indirectly, to enforce any such rule, regulation, or by-law, is guilty of a misdemeanor and subject to the penalties prescribed in this chapter.
-/

/-!
## Choices made where the text is open

- P01: "any corporation" in the second clause (board, officers etc.) is read as any corporation wherever organized, as the header says; whether that was intended for out-of-state corporations is unclear.
- P03: "any such rule" is read as a rule that is unlawful under P01; the text could also cover any rule of this kind regardless of who passed it.
-/

/-!
## Points a checker marked as unclear or missing

- P01 covers 'the board of directors, trustees, stockholders, agents, or officers of any corporation'. The code reads this literally, so it reaches corporations not organized in California. It could instead refer back to the California corporations named just before. The code's literal reading is fair.
- P03 'such rule' is read as a rule meeting the P01 description. The misdemeanor requires only an attempt to enforce, which the code models with someoneAttemptedEnforcement and no success requirement. That is consistent.
-/

namespace CaliforniaLaw.BPC.S16801

/-- A corporate rule, by-law or regulation about buying livestock (P01-P03). -/
structure Case where
  /-- The rule was passed or enforced by a corporation organized under the laws of this State (P01). -/
  corporationOrganizedInCalifornia : Bool := false
  /-- The rule was passed or enforced by the board of directors, trustees, stockholders, agents or officers of any corporation, wherever organized (P01). Independent of the previous field. -/
  passedOrEnforcedByCorporateBodyOrOfficers : Bool := false
  /-- The rule, by-law or regulation prohibits, prevents or enjoins an officer, stockholder, member, shareholder, agent, servant or other interested person from buying livestock in any market in this State where livestock is brought to be sold (P01). -/
  ruleBarsBuyingLivestockInStateMarket : Bool := false
  /-- A person attempted, directly or indirectly, to enforce the rule (P03). -/
  someoneAttemptedEnforcement : Bool := false
  deriving DecidableEq, Repr

/-- True if the rule is unlawful and void as contrary to public policy: it bars buying livestock in a State market and was passed or enforced by a California-organized corporation or by the board, officers etc. of any corporation (P01, P02). Does not cover penalties. -/
/- "It is unlawful for any corporation organized under the laws of this State, or the board of
   directors, trustees, stockholders, agents, or officers of any corporation, to pass or enforce any
   rule, by-law, or regulation whereby any ... person ... shall in any respect be prohibited,
   prevented, or enjoined from buying livestock in any market in this State ... Every such rule,
   regulation, or by-law ... is unlawful and void." -/
def ruleUnlawfulAndVoid (c : Case) : Bool :=
  c.ruleBarsBuyingLivestockInStateMarket
  && (c.corporationOrganizedInCalifornia || c.passedOrEnforcedByCorporateBodyOrOfficers)

/-- True if the person who attempted to enforce the rule is guilty of a misdemeanor (P03). The penalty amount is in another section and not covered. -/
/- "Any person who attempts, directly or indirectly, to enforce any such rule, regulation, or
   by-law, is guilty of a misdemeanor". "Such" read as a rule that is unlawful and void here. -/
def enforcerGuiltyOfMisdemeanor (c : Case) : Bool :=
  c.someoneAttemptedEnforcement && ruleUnlawfulAndVoid c

#guard ruleUnlawfulAndVoid { ruleBarsBuyingLivestockInStateMarket := true, corporationOrganizedInCalifornia := true } = true
#guard ruleUnlawfulAndVoid { ruleBarsBuyingLivestockInStateMarket := true, passedOrEnforcedByCorporateBodyOrOfficers := true } = true
#guard ruleUnlawfulAndVoid { ruleBarsBuyingLivestockInStateMarket := true } = false
#guard ruleUnlawfulAndVoid { corporationOrganizedInCalifornia := true } = false
#guard ruleUnlawfulAndVoid {} = false
#guard enforcerGuiltyOfMisdemeanor { ruleBarsBuyingLivestockInStateMarket := true, corporationOrganizedInCalifornia := true, someoneAttemptedEnforcement := true } = true
#guard enforcerGuiltyOfMisdemeanor { ruleBarsBuyingLivestockInStateMarket := true, corporationOrganizedInCalifornia := true } = false
#guard enforcerGuiltyOfMisdemeanor { someoneAttemptedEnforcement := true } = false
#guard enforcerGuiltyOfMisdemeanor { ruleBarsBuyingLivestockInStateMarket := true, someoneAttemptedEnforcement := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- California corporation bars livestock buying (P01 P02): prohibited rule by CA corporation
#guard (ruleUnlawfulAndVoid { corporationOrganizedInCalifornia := true, ruleBarsBuyingLivestockInStateMarket := true } == true)

-- Officers of any corporation pass barring rule (P01 P02): board or officers of any corporation
#guard (ruleUnlawfulAndVoid { passedOrEnforcedByCorporateBodyOrOfficers := true, ruleBarsBuyingLivestockInStateMarket := true } == true)

-- Both actors (P01 P02): either actor suffices
#guard (ruleUnlawfulAndVoid { corporationOrganizedInCalifornia := true, passedOrEnforcedByCorporateBodyOrOfficers := true, ruleBarsBuyingLivestockInStateMarket := true } == true)

-- Barring rule by no covered actor (P01): no corporation or corporate body passed it
#guard (ruleUnlawfulAndVoid { ruleBarsBuyingLivestockInStateMarket := true } == false)

-- CA corporation, rule does not bar buying (P01): rule must bar buying livestock in State market
#guard (ruleUnlawfulAndVoid { corporationOrganizedInCalifornia := true } == false)

-- Officers, rule does not bar buying (P01): rule must bar buying livestock
#guard (ruleUnlawfulAndVoid { passedOrEnforcedByCorporateBodyOrOfficers := true, someoneAttemptedEnforcement := true } == false)

-- Nothing (P01): no rule of the kind
#guard (ruleUnlawfulAndVoid {} == false)

-- Enforcing unlawful rule of CA corporation (P03): attempt to enforce such rule is a misdemeanor
#guard (enforcerGuiltyOfMisdemeanor { corporationOrganizedInCalifornia := true, ruleBarsBuyingLivestockInStateMarket := true, someoneAttemptedEnforcement := true } == true)

-- Enforcing unlawful rule passed by officers (P03): attempt to enforce such rule
#guard (enforcerGuiltyOfMisdemeanor { passedOrEnforcedByCorporateBodyOrOfficers := true, ruleBarsBuyingLivestockInStateMarket := true, someoneAttemptedEnforcement := true } == true)

-- Unlawful rule, no enforcement attempt (P03): no attempt to enforce
#guard (enforcerGuiltyOfMisdemeanor { corporationOrganizedInCalifornia := true, ruleBarsBuyingLivestockInStateMarket := true } == false)

-- Enforcing a rule that does not bar buying (P03): not 'any such rule'
#guard (enforcerGuiltyOfMisdemeanor { corporationOrganizedInCalifornia := true, someoneAttemptedEnforcement := true } == false)

-- Enforcing barring rule of no covered actor (P03): not a rule described in P01
#guard (enforcerGuiltyOfMisdemeanor { ruleBarsBuyingLivestockInStateMarket := true, someoneAttemptedEnforcement := true } == false)

end CaliforniaLaw.BPC.S16801
