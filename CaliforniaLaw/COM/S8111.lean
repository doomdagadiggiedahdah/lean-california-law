/-!
# Commercial Code § 8111

Status: **passed**

## The law

Stats. 1996, Ch. 497, Sec. 9 (SB 1591, 1995-96 session). In force from 1997-01-01.

**P01** A rule adopted by a clearing corporation governing rights and obligations among the clearing corporation and its participants in the clearing corporation is effective even if the rule conflicts with this division and affects another party who does not consent to the rule.
-/

/-!
## Choices made where the text is open

- The section says the rule is effective even if it conflicts with the division and affects a non-consenting party. Read as: those two facts do not matter. Whether the section reaches a rule that also affects third parties' rights beyond what "affects another party" implies is left to a court.
- "Governing rights and obligations among the clearing corporation and its participants": a rule that governs participants but also reaches non-participants is treated as governing participants (the header has one yes/no field).
-/

/-!
## Points a checker marked as unclear or missing

- The code's false result means 'not made effective by this section', not 'invalid'. This matches the fact that the section says nothing about other rules.
-/

namespace CaliforniaLaw.COM.S8111

/-- Facts about a rule and the party it affects (P01). -/
structure Case where
  /-- The rule was adopted by a clearing corporation (P01). -/
  adoptedByClearingCorporation : Bool := false
  /-- The rule governs rights and obligations among the clearing corporation and its participants (P01). -/
  governsCorpAndParticipantRights : Bool := false
  /-- The rule conflicts with this division (Division 8 of the Commercial Code) (P01). -/
  conflictsWithDivision : Bool := false
  /-- The rule affects another party who has not consented to it (P01). -/
  affectsNonConsentingParty : Bool := false
  deriving DecidableEq, Repr

/-- True if the rule is effective under this section (P01), even if it conflicts with the division
and affects a non-consenting party. False means this section does not make it effective; it does NOT
say the rule is invalid, and it does not cover effectiveness under any other law. -/
-- P01: "A rule adopted by a clearing corporation governing rights and obligations among the clearing
-- corporation and its participants in the clearing corporation is effective even if the rule
-- conflicts with this division and affects another party who does not consent to the rule."
-- The "even if" clause removes conflict and non-consent as obstacles; only the two defining
-- conditions matter.
def ruleEffective (c : Case) : Bool :=
  c.adoptedByClearingCorporation && c.governsCorpAndParticipantRights

#guard ruleEffective {} = false
#guard ruleEffective { adoptedByClearingCorporation := true, governsCorpAndParticipantRights := true } = true
#guard ruleEffective { adoptedByClearingCorporation := true } = false
#guard ruleEffective { governsCorpAndParticipantRights := true } = false
#guard ruleEffective { adoptedByClearingCorporation := true, governsCorpAndParticipantRights := true,conflictsWithDivision := true } = true
#guard ruleEffective { adoptedByClearingCorporation := true, governsCorpAndParticipantRights := true,affectsNonConsentingParty := true } = true
#guard ruleEffective { adoptedByClearingCorporation := true, governsCorpAndParticipantRights := true,conflictsWithDivision := true, affectsNonConsentingParty := true } = true
#guard ruleEffective { adoptedByClearingCorporation := true, conflictsWithDivision := true,affectsNonConsentingParty := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all facts true (P01): effective even if it conflicts and affects a non-consenting party
#guard (ruleEffective { adoptedByClearingCorporation := true, governsCorpAndParticipantRights := true, conflictsWithDivision := true, affectsNonConsentingParty := true } == true)

-- no conflict, no outsider (P01): qualifying rule is effective
#guard (ruleEffective { adoptedByClearingCorporation := true, governsCorpAndParticipantRights := true } == true)

-- conflicts only (P01): effective even if it conflicts
#guard (ruleEffective { adoptedByClearingCorporation := true, governsCorpAndParticipantRights := true, conflictsWithDivision := true } == true)

-- affects non-consenting party only (P01): effective even if it affects a non-consenting party
#guard (ruleEffective { adoptedByClearingCorporation := true, governsCorpAndParticipantRights := true, affectsNonConsentingParty := true } == true)

-- not adopted by clearing corporation (P01): must be adopted by a clearing corporation
#guard (ruleEffective { adoptedByClearingCorporation := false, governsCorpAndParticipantRights := true } == false)

-- not adopted, conflicts and affects outsider (P01): must be adopted by a clearing corporation
#guard (ruleEffective { adoptedByClearingCorporation := false, governsCorpAndParticipantRights := true, conflictsWithDivision := true, affectsNonConsentingParty := true } == false)

-- does not govern corp/participant rights (P01): must govern rights among corporation and participants
#guard (ruleEffective { adoptedByClearingCorporation := true, governsCorpAndParticipantRights := false } == false)

-- does not govern, conflicts (P01): scope requirement fails
#guard (ruleEffective { adoptedByClearingCorporation := true, governsCorpAndParticipantRights := false, conflictsWithDivision := true } == false)

-- does not govern, all else true (P01): scope requirement fails
#guard (ruleEffective { adoptedByClearingCorporation := true, governsCorpAndParticipantRights := false, conflictsWithDivision := true, affectsNonConsentingParty := true } == false)

-- all false (P01): no qualifying rule
#guard (ruleEffective {} == false)

-- only conflict and outsider (P01): no clearing corporation rule
#guard (ruleEffective { conflictsWithDivision := true, affectsNonConsentingParty := true } == false)

-- neither adopted nor governing, no conflict (P01): no clearing corporation rule
#guard (ruleEffective { affectsNonConsentingParty := true } == false)

end CaliforniaLaw.COM.S8111
