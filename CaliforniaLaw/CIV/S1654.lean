/-!
# Civil Code § 1654

Status: **passed**

## The law

Stats. 1982, Ch. 1120, Sec. 1. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** In cases of uncertainty not removed by the preceding rules, the language of a contract should be interpreted most strongly against the party who caused the uncertainty to exist.
-/

/-!
## Choices made where the text is open

- If both parties caused the uncertainty, or the causer cannot be determined, the section gives no direction; I returned noDirection. Please confirm.
- Which "preceding rules" count, and whether they removed the uncertainty, is left to a court; it is taken as the yes/no field notRemovedByPrecedingRules.
-/

/-!
## Points a checker marked as unclear or missing

- when both parties caused the uncertainty, or the causer is unknown, the code returns noDirection. The section names 'the party who caused' in the singular and gives no rule for joint causation; this is a fair reading.
- the Case defaults languageUncertain and notRemovedByPrecedingRules to true; this only affects defaults, not the logic.
-/

namespace CaliforniaLaw.CIV.S1654

/-- Which party caused an uncertainty in contract language. -/
inductive Causer where
  /-- Party A caused the uncertainty. -/
  | partyA
  /-- Party B caused the uncertainty. -/
  | partyB
  /-- Both parties caused it, or it cannot be determined who did. -/
  | bothOrUnknown
  deriving DecidableEq, Repr

/-- Facts about an uncertain contract term. -/
structure Case where
  /-- The contract language is uncertain (P01). -/
  languageUncertain : Bool := true
  /-- The uncertainty was not removed by the preceding rules of interpretation (P01). -/
  notRemovedByPrecedingRules : Bool := true
  /-- The party who caused the uncertainty to exist (P01). -/
  causer : Causer := Causer.bothOrUnknown
  deriving DecidableEq, Repr

/-- Against whom the language is interpreted. -/
inductive Against where
  /-- Interpreted most strongly against party A. -/
  | partyA
  /-- Interpreted most strongly against party B. -/
  | partyB
  /-- This rule gives no direction. -/
  | noDirection
  deriving DecidableEq, Repr

/-- Against which party the uncertain language should be interpreted most strongly (P01): the causer, if the language is uncertain, preceding rules did not remove the uncertainty, and a single causer is known; otherwise noDirection. Does NOT cover the resulting meaning. -/
-- "In cases of uncertainty not removed by the preceding rules, the language of a
-- contract should be interpreted most strongly against the party who caused the
-- uncertainty to exist."
-- Reading: if both parties caused it or the causer is unknown, the text gives no
-- direction (plainest reading).
def interpretedAgainst (c : Case) : Against :=
  if c.languageUncertain && c.notRemovedByPrecedingRules then
    match c.causer with
    | Causer.partyA => Against.partyA
    | Causer.partyB => Against.partyB
    | Causer.bothOrUnknown => Against.noDirection
  else Against.noDirection

#guard interpretedAgainst ({ causer := Causer.partyA } : Case) == Against.partyA
#guard interpretedAgainst ({ causer := Causer.partyB } : Case) == Against.partyB
#guard interpretedAgainst ({ causer := Causer.bothOrUnknown } : Case) == Against.noDirection
#guard interpretedAgainst ({ languageUncertain := false, causer := Causer.partyA } : Case) == Against.noDirection
#guard interpretedAgainst ({ notRemovedByPrecedingRules := false, causer := Causer.partyB } : Case) == Against.noDirection
#guard interpretedAgainst ({} : Case) == Against.noDirection
#guard interpretedAgainst ({ languageUncertain := false, notRemovedByPrecedingRules := false, causer := Causer.partyA } : Case) == Against.noDirection
#guard interpretedAgainst ({ causer := Causer.partyB, languageUncertain := true, notRemovedByPrecedingRules := true } : Case) == Against.partyB

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- A caused uncertainty (P01): against party who caused it
#guard (interpretedAgainst {causer := Causer.partyA} == Against.partyA)

-- B caused uncertainty (P01): against party who caused it
#guard (interpretedAgainst {causer := Causer.partyB} == Against.partyB)

-- causer unknown (P01): no single causer
#guard (interpretedAgainst {causer := Causer.bothOrUnknown} == Against.noDirection)

-- default (P01): default causer unknown
#guard (interpretedAgainst {} == Against.noDirection)

-- not uncertain, A caused (P01): only in cases of uncertainty
#guard (interpretedAgainst {languageUncertain := false, causer := Causer.partyA} == Against.noDirection)

-- removed by preceding rules, A (P01): only uncertainty not removed by preceding rules
#guard (interpretedAgainst {notRemovedByPrecedingRules := false, causer := Causer.partyA} == Against.noDirection)

-- removed by preceding rules, B (P01): preceding rules resolved it
#guard (interpretedAgainst {notRemovedByPrecedingRules := false, causer := Causer.partyB} == Against.noDirection)

-- not uncertain, B (P01): no uncertainty
#guard (interpretedAgainst {languageUncertain := false, causer := Causer.partyB} == Against.noDirection)

-- neither condition, A (P01): no uncertainty
#guard (interpretedAgainst {languageUncertain := false, notRemovedByPrecedingRules := false, causer := Causer.partyA} == Against.noDirection)

-- A caused, not against B (P01): against causer, not the other party
#guard (interpretedAgainst {causer := Causer.partyA} != Against.partyB)

-- B caused, explicit flags (P01): all conditions met
#guard (interpretedAgainst {languageUncertain := true, notRemovedByPrecedingRules := true, causer := Causer.partyB} == Against.partyB)

-- unknown, explicit flags (P01): no single causer
#guard (interpretedAgainst {languageUncertain := true, notRemovedByPrecedingRules := true, causer := Causer.bothOrUnknown} == Against.noDirection)

end CaliforniaLaw.CIV.S1654
