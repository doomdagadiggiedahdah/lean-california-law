/-!
# Business and Professions Code § 16754.5

Status: **passed**

## The law

Stats. 1977, Ch. 540. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** In any civil action brought by the Attorney General or a district attorney under this chapter, the court may, in addition to granting such prohibitory injunctions and other restraints as it may deem expedient to deter the defendant from, and insure against, his committing a future violation of this chapter, grant such mandatory injunctions as may be reasonably necessary to restore and preserve fair competition in the trade or commerce affected by the violation.
-/

/-!
## Choices made where the text is open

- Does a mandatory injunction require a finding that the defendant violated the chapter? The text speaks of "the violation" but also of deterring a "future violation". I required a found violation.
- "Reasonably necessary" is a court decision; taken as a given yes/no fact.
- The court's power is discretionary ("may"); the function only says whether it is available.
- AG/DA action where the court finds a mandatory injunction reasonably necessary but no violation is found: the text speaks of "the trade or commerce affected by the violation" but does not expressly require a finding of violation before relief, so left out.
-/

/-!
## Points a checker marked as unclear or missing

- The code requires violationFound. P01 does not say 'found' outright, but 'the trade or commerce affected by the violation' assumes a violation, so this is a fair reading.
- Prohibitory injunctions and other restraints (also in P01) are not modeled.
- 'Civil action' and 'brought by AG or DA under this chapter' are one Boolean; a criminal proceeding cannot be shown separately.
-/

namespace CaliforniaLaw.BPC.S16754_5

/-- Facts about one civil action under this chapter. -/
structure Case where
  /-- The civil action is brought by the Attorney General or a district attorney under this chapter (P01). -/
  brought_by_AG_or_DA : Bool := true
  /-- The defendant is found to have violated this chapter (P01). -/
  violationFound : Bool := false
  /-- The court finds the mandatory injunction reasonably necessary to restore and preserve fair competition in the trade or commerce affected (P01). A court question, one yes/no field. -/
  reasonablyNecessaryToRestoreCompetition : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court may grant a mandatory injunction under this section (permission, not obligation). Does NOT cover prohibitory injunctions or other restraints. -/
-- "In any civil action brought by the Attorney General or a district attorney under this chapter, the court may ... grant such mandatory injunctions as may be reasonably necessary to restore and preserve fair competition in the trade or commerce affected by the violation."
-- Plainest reading: a violation must have been found; see the open points above.
def mandatoryInjunctionAvailable (c : Case) : Bool :=
  c.brought_by_AG_or_DA && c.violationFound && c.reasonablyNecessaryToRestoreCompetition

#guard mandatoryInjunctionAvailable {} == false
#guard mandatoryInjunctionAvailable { violationFound := true, reasonablyNecessaryToRestoreCompetition := true } == true
#guard mandatoryInjunctionAvailable { violationFound := true } == false
#guard mandatoryInjunctionAvailable { reasonablyNecessaryToRestoreCompetition := true } == false
#guard mandatoryInjunctionAvailable { brought_by_AG_or_DA := false, violationFound := true, reasonablyNecessaryToRestoreCompetition := true } == false
#guard mandatoryInjunctionAvailable { brought_by_AG_or_DA := false } == false
#guard mandatoryInjunctionAvailable { violationFound := false, reasonablyNecessaryToRestoreCompetition := false } == false
#guard mandatoryInjunctionAvailable { brought_by_AG_or_DA := true, violationFound := true, reasonablyNecessaryToRestoreCompetition := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- All conditions met (P01): AG/DA action, violation, reasonably necessary
#guard (mandatoryInjunctionAvailable {brought_by_AG_or_DA := true, violationFound := true, reasonablyNecessaryToRestoreCompetition := true} == true)

-- Not brought by AG or DA (P01): section applies only to AG/DA actions
#guard (mandatoryInjunctionAvailable {brought_by_AG_or_DA := false, violationFound := true, reasonablyNecessaryToRestoreCompetition := true} == false)

-- Not reasonably necessary (P01): only such injunctions as reasonably necessary
#guard (mandatoryInjunctionAvailable {brought_by_AG_or_DA := true, violationFound := true, reasonablyNecessaryToRestoreCompetition := false} == false)

-- Not brought by AG/DA, not necessary (P01): both conditions fail
#guard (mandatoryInjunctionAvailable {brought_by_AG_or_DA := false, violationFound := true, reasonablyNecessaryToRestoreCompetition := false} == false)

-- Defaults (P01): no violation, not necessary
#guard (mandatoryInjunctionAvailable {} == false)

-- Nothing holds (P01): no condition met
#guard (mandatoryInjunctionAvailable {brought_by_AG_or_DA := false, violationFound := false, reasonablyNecessaryToRestoreCompetition := false} == false)

-- Violation only (P01): not AG/DA, not necessary
#guard (mandatoryInjunctionAvailable {brought_by_AG_or_DA := false, violationFound := true} == false)

-- Necessary only, not AG/DA (P01): not AG/DA action
#guard (mandatoryInjunctionAvailable {brought_by_AG_or_DA := false, reasonablyNecessaryToRestoreCompetition := true} == false)

-- AG/DA, violation, default necessity (P01): necessity not found
#guard (mandatoryInjunctionAvailable {violationFound := true} == false)

-- AG/DA only (P01): no necessity finding
#guard (mandatoryInjunctionAvailable {brought_by_AG_or_DA := true} == false)

-- All met, defaults for AG/DA (P01): AG/DA is default true
#guard (mandatoryInjunctionAvailable {violationFound := true, reasonablyNecessaryToRestoreCompetition := true} == true)

-- Not AG/DA, nothing else (P01): not AG/DA action
#guard (mandatoryInjunctionAvailable {brought_by_AG_or_DA := false} == false)

end CaliforniaLaw.BPC.S16754_5
