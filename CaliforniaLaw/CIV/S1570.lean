/-!
# Civil Code § 1570

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Menace consists in a threat:
1.

**P02** Of such duress as is specified in Subdivisions 1 and 3 of the last section;
2.

**P03** Of unlawful and violent injury to the person or property of any such person as is specified in the last section; or,
3.

**P04** Of injury to the character of any such person.
-/

/-!
## Choices made where the text is open

- "Duress as is specified in Subdivisions 1 and 3": read as either subdivision is enough (each is a separate kind of duress). Confirm it does not require both.
- The list numbering "1. 2. or, 3." is read as three alternatives.
- Whether "any such person" in item 3 (character) is limited to the same persons as item 2 is read as yes; the header flag threatensInjuryToCharacter already assumes it.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'Subdivisions 1 and 3 of the last section' — the code reads this as duress of either kind (OR). A conjunctive reading (a threat must involve both) is grammatically possible but implausible; the code's reading is fair.
- P04's 'any such person' requirement is folded into the threatensInjuryToCharacter field (per its doc), while targetIsPersonSpecifiedInLastSection is only used for P03. Consistent as long as inputs follow the field docs.
- the contents of section 1569 (which duress, which persons) are looked up elsewhere.
-/

namespace CaliforniaLaw.CIV.S1570

/-- Facts about a threat. -/
structure Case where
  /-- The threat is of duress as in Subdivision 1 of the last section (Civil Code 1569), looked up elsewhere (P02). -/
  threatensDuressSubdivision1 : Bool := false
  /-- The threat is of duress as in Subdivision 3 of the last section, looked up elsewhere (P02). -/
  threatensDuressSubdivision3 : Bool := false
  /-- The threat is of unlawful and violent injury to a person or property (P03). -/
  threatensUnlawfulViolentInjury : Bool := false
  /-- The threatened injury is to the person or property of a person specified in the last section (P03). -/
  targetIsPersonSpecifiedInLastSection : Bool := false
  /-- The threat is of injury to the character of a person specified in the last section (P04). -/
  threatensInjuryToCharacter : Bool := false
  deriving DecidableEq, Repr

/-- Whether the threat is menace (true), by any of the three kinds (P01 to P04). Does not cover legal effect of menace. -/
-- "Menace consists in a threat: 1. Of such duress as is specified in Subdivisions 1 and 3 of the
-- last section; 2. Of unlawful and violent injury to the person or property of any such person
-- as is specified in the last section; or, 3. Of injury to the character of any such person."
-- Plain reading: "1 and 3" means either subdivision; any of the three kinds suffices.
def isMenace (c : Case) : Bool :=
  c.threatensDuressSubdivision1 || c.threatensDuressSubdivision3 ||
  (c.threatensUnlawfulViolentInjury && c.targetIsPersonSpecifiedInLastSection) ||
  c.threatensInjuryToCharacter

#guard isMenace ({} : Case) == false
#guard isMenace ({ threatensDuressSubdivision1 := true } : Case) == true
#guard isMenace ({ threatensDuressSubdivision3 := true } : Case) == true
#guard isMenace ({ threatensDuressSubdivision1 := true, threatensDuressSubdivision3 := true } : Case) == true
#guard isMenace ({ threatensUnlawfulViolentInjury := true } : Case) == false
#guard isMenace ({ targetIsPersonSpecifiedInLastSection := true } : Case) == false
#guard isMenace ({ threatensUnlawfulViolentInjury := true, targetIsPersonSpecifiedInLastSection := true } : Case) == true
#guard isMenace ({ threatensInjuryToCharacter := true } : Case) == true
#guard isMenace ({ threatensInjuryToCharacter := false, targetIsPersonSpecifiedInLastSection := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no threat facts (P01): none of the three kinds
#guard (isMenace {} == false)

-- duress subdivision 1 (P01 P02): threat of duress in subdivision 1
#guard (isMenace {threatensDuressSubdivision1 := true} == true)

-- duress subdivision 3 (P01 P02): threat of duress in subdivision 3
#guard (isMenace {threatensDuressSubdivision3 := true} == true)

-- violent injury to specified person (P01 P03): unlawful violent injury to person or property of a specified person
#guard (isMenace {threatensUnlawfulViolentInjury := true, targetIsPersonSpecifiedInLastSection := true} == true)

-- violent injury, target not specified (P01 P03): P03 requires a person specified in the last section
#guard (isMenace {threatensUnlawfulViolentInjury := true, targetIsPersonSpecifiedInLastSection := false} == false)

-- specified target but no violent injury (P01 P03): no threat of unlawful violent injury
#guard (isMenace {targetIsPersonSpecifiedInLastSection := true} == false)

-- injury to character (P01 P04): threat of injury to character of a specified person
#guard (isMenace {threatensInjuryToCharacter := true} == true)

-- character plus target flag (P01 P04): character threat suffices
#guard (isMenace {threatensInjuryToCharacter := true, targetIsPersonSpecifiedInLastSection := true} == true)

-- subdivision 1 and violent injury without target (P02 P03): duress kind alone is enough
#guard (isMenace {threatensDuressSubdivision1 := true, threatensUnlawfulViolentInjury := true} == true)

-- subdivision 3 and violent injury without target (P02 P03): duress kind alone is enough
#guard (isMenace {threatensDuressSubdivision3 := true, threatensUnlawfulViolentInjury := true, targetIsPersonSpecifiedInLastSection := false} == true)

-- character and violent injury without target (P03 P04): character kind alone is enough
#guard (isMenace {threatensInjuryToCharacter := true, threatensUnlawfulViolentInjury := true} == true)

-- all kinds (P01 P02 P03 P04): any kind is menace
#guard (isMenace {threatensDuressSubdivision1 := true, threatensDuressSubdivision3 := true, threatensUnlawfulViolentInjury := true, targetIsPersonSpecifiedInLastSection := true, threatensInjuryToCharacter := true} == true)

end CaliforniaLaw.CIV.S1570
