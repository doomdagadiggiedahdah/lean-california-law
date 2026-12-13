/-!
# Civil Code § 1581

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Consent can be communicated with effect, only by some act or omission of the party contracting, by which he intends to communicate it, or which necessarily tends to such communication.
-/

/-!
## Choices made where the text is open

- The "or" is read as: intended to communicate OR necessarily tends to communicate (either suffices), both needing an act or omission. The text could be read as "intends" being the main rule and "necessarily tends" a fallback; the result is the same.
- "Only by" is read as requiring an act or omission. Whether silence with no act counts as an "omission" is for a court.
-/

/-!
## Points a checker marked as unclear or missing

- 'only by' literally states a necessary condition, not a sufficient one. The code treats the conditions as sufficient too, returning true when they are met. That is the natural reading of a definitional provision, and the doc comment limits the result to communication of consent, not contract formation.
- 'partyActedOrOmitted' combines whether there was an act or omission with whether the actor was the party contracting. An act by a third party has to be encoded as false. There is no separate field, so it relies on the user encoding it correctly.
-/

namespace CaliforniaLaw.CIV.S1581

/-- Facts about one attempt by a contracting party to communicate consent (CIV 1581). -/
structure Case where
  /-- The party contracting did some act or omission (P01). -/
  partyActedOrOmitted : Bool := false
  /-- By that act or omission the party intends to communicate consent (P01). -/
  intendsToCommunicate : Bool := false
  /-- The act or omission necessarily tends to such communication (P01). -/
  necessarilyTendsToCommunicate : Bool := false
  deriving DecidableEq, Repr

/-- True if consent is communicated with effect: there is an act or omission of the
contracting party that either is intended to communicate it or necessarily tends to
communicate it. It does NOT say whether a contract is formed or valid. -/
-- "Consent can be communicated with effect, only by some act or omission of the party
-- contracting, by which he intends to communicate it, or which necessarily tends to such
-- communication."
-- Reading: an act or omission is required, and it must satisfy intent OR necessary tendency.
def consentCommunicatedWithEffect (c : Case) : Bool :=
  c.partyActedOrOmitted && (c.intendsToCommunicate || c.necessarilyTendsToCommunicate)

#guard consentCommunicatedWithEffect { partyActedOrOmitted := true, intendsToCommunicate := true } == true
#guard consentCommunicatedWithEffect { partyActedOrOmitted := true, necessarilyTendsToCommunicate := true } == true
#guard consentCommunicatedWithEffect
  { partyActedOrOmitted := true, intendsToCommunicate := true, necessarilyTendsToCommunicate := true } == true
#guard consentCommunicatedWithEffect { partyActedOrOmitted := true } == false
#guard consentCommunicatedWithEffect { intendsToCommunicate := true } == false
#guard consentCommunicatedWithEffect { necessarilyTendsToCommunicate := true } == false
#guard consentCommunicatedWithEffect
  { intendsToCommunicate := true, necessarilyTendsToCommunicate := true } == false
#guard consentCommunicatedWithEffect {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- act intended and tending (P01): both alternatives met
#guard (consentCommunicatedWithEffect { partyActedOrOmitted := true, intendsToCommunicate := true, necessarilyTendsToCommunicate := true } == true)

-- act intended only (P01): act by which he intends to communicate it
#guard (consentCommunicatedWithEffect { partyActedOrOmitted := true, intendsToCommunicate := true, necessarilyTendsToCommunicate := false } == true)

-- act necessarily tends only (P01): or which necessarily tends to such communication
#guard (consentCommunicatedWithEffect { partyActedOrOmitted := true, intendsToCommunicate := false, necessarilyTendsToCommunicate := true } == true)

-- act with neither (P01): neither intent nor necessary tendency
#guard (consentCommunicatedWithEffect { partyActedOrOmitted := true, intendsToCommunicate := false, necessarilyTendsToCommunicate := false } == false)

-- no act, intent and tendency (P01): only by some act or omission
#guard (consentCommunicatedWithEffect { partyActedOrOmitted := false, intendsToCommunicate := true, necessarilyTendsToCommunicate := true } == false)

-- no act, intent only (P01): intent alone does not communicate
#guard (consentCommunicatedWithEffect { partyActedOrOmitted := false, intendsToCommunicate := true, necessarilyTendsToCommunicate := false } == false)

-- no act, tendency only (P01): needs an act or omission
#guard (consentCommunicatedWithEffect { partyActedOrOmitted := false, intendsToCommunicate := false, necessarilyTendsToCommunicate := true } == false)

-- nothing (P01): nothing
#guard (consentCommunicatedWithEffect { partyActedOrOmitted := false, intendsToCommunicate := false, necessarilyTendsToCommunicate := false } == false)

-- default record (P01): no act
#guard (consentCommunicatedWithEffect {} == false)

-- intended act via decide (P01): intended act suffices
#guard (decide (consentCommunicatedWithEffect { partyActedOrOmitted := true, intendsToCommunicate := true } = true))

-- tending act via decide (P01): act that necessarily tends suffices
#guard (decide (consentCommunicatedWithEffect { partyActedOrOmitted := true, necessarilyTendsToCommunicate := true } = true))

-- bare act via decide (P01): act with neither intent nor tendency
#guard (decide (consentCommunicatedWithEffect { partyActedOrOmitted := true } = false))

end CaliforniaLaw.CIV.S1581
