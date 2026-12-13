/-!
# Business and Professions Code § 16756

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** In any indictment, information or complaint for any offense named in this chapter, it is sufficient to state the purpose or effects of the trust or combination, and that the accused is a member of, acted with, or in pursuance of it, or aided or assisted in carrying out its purposes, without giving its name or description, or how, when and where it was created.
-/

/-!
## Choices made where the text is open

- "Sufficient to state the purpose or effects ... and that the accused is a member of, acted with ... or aided": I read it as needing the purpose or effects plus at least one accused-link. The text could also be read as allowing the purpose alone or a link alone. Please confirm.
- The section says a charge with these statements is "sufficient". I treated that as the only test for sufficiency here, apart from the offense being one named in the chapter.
-/

/-!
## Points a checker marked as unclear or missing

- false means only 'not shown sufficient by this section'. It does not mean the charge is insufficient on other grounds, and the docstring says so.
-/

namespace CaliforniaLaw.BPC.S16756

/-- Facts about a charging document (indictment, information or complaint) for a trust or combination offense (BPC 16756). -/
structure Case where
  /-- True if the charge is for an offense named in this chapter (P01). -/
  offenseNamedInChapter : Bool := false
  /-- True if the charging document states the purpose or effects of the trust or combination (P01). -/
  statesPurposeOrEffects : Bool := false
  /-- True if it states that the accused is a member of the trust or combination (P01). -/
  statesAccusedIsMember : Bool := false
  /-- True if it states that the accused acted with, or in pursuance of, the trust or combination (P01). -/
  statesAccusedActedWithOrInPursuance : Bool := false
  /-- True if it states that the accused aided or assisted in carrying out its purposes (P01). -/
  statesAccusedAidedOrAssisted : Bool := false
  deriving DecidableEq, Repr

/-- True if the charging document is sufficient under this section, even without giving the name or description of the trust or combination or how, when and where it was created. It does NOT cover other pleading requirements. -/
-- "In any indictment, information or complaint for any offense named in this chapter, it
-- is sufficient to state the purpose or effects of the trust or combination, and that the
-- accused is a member of, acted with, or in pursuance of it, or aided or assisted in
-- carrying out its purposes".  Purpose/effects AND at least one of the three links.
def chargeSufficient (c : Case) : Bool :=
  c.offenseNamedInChapter &&
    c.statesPurposeOrEffects &&
    (c.statesAccusedIsMember || c.statesAccusedActedWithOrInPursuance || c.statesAccusedAidedOrAssisted)

#guard chargeSufficient { offenseNamedInChapter := true, statesPurposeOrEffects := true, statesAccusedIsMember := true } = true
#guard chargeSufficient { offenseNamedInChapter := true, statesPurposeOrEffects := true, statesAccusedActedWithOrInPursuance := true } = true
#guard chargeSufficient { offenseNamedInChapter := true, statesPurposeOrEffects := true, statesAccusedAidedOrAssisted := true } = true
#guard chargeSufficient { offenseNamedInChapter := true, statesPurposeOrEffects := true } = false
#guard chargeSufficient { offenseNamedInChapter := true, statesAccusedIsMember := true } = false
#guard chargeSufficient { statesPurposeOrEffects := true, statesAccusedIsMember := true } = false
#guard chargeSufficient {} = false
#guard chargeSufficient { offenseNamedInChapter := true, statesPurposeOrEffects := true, statesAccusedIsMember := true, statesAccusedActedWithOrInPursuance := true, statesAccusedAidedOrAssisted := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- purpose and membership (P01): states purpose and that accused is a member
#guard (chargeSufficient {offenseNamedInChapter := true, statesPurposeOrEffects := true, statesAccusedIsMember := true} == true)

-- purpose and acted with (P01): acted with or in pursuance of it
#guard (chargeSufficient {offenseNamedInChapter := true, statesPurposeOrEffects := true, statesAccusedActedWithOrInPursuance := true} == true)

-- purpose and aided (P01): aided or assisted
#guard (chargeSufficient {offenseNamedInChapter := true, statesPurposeOrEffects := true, statesAccusedAidedOrAssisted := true} == true)

-- no purpose stated (P01): must state purpose or effects
#guard (chargeSufficient {offenseNamedInChapter := true, statesAccusedIsMember := true} == false)

-- purpose but no accused link (P01): must state accused's connection
#guard (chargeSufficient {offenseNamedInChapter := true, statesPurposeOrEffects := true} == false)

-- offense not in chapter (P01): section covers offenses named in this chapter
#guard (chargeSufficient {statesPurposeOrEffects := true, statesAccusedIsMember := true} == false)

-- all stated (P01): all elements
#guard (chargeSufficient {offenseNamedInChapter := true, statesPurposeOrEffects := true, statesAccusedIsMember := true, statesAccusedActedWithOrInPursuance := true, statesAccusedAidedOrAssisted := true} == true)

-- defaults (P01): nothing stated
#guard (chargeSufficient {} == false)

-- all links but no purpose (P01): purpose or effects required
#guard (chargeSufficient {offenseNamedInChapter := true, statesAccusedIsMember := true, statesAccusedActedWithOrInPursuance := true, statesAccusedAidedOrAssisted := true} == false)

-- acted and aided, purpose (P01): any connection suffices
#guard (chargeSufficient {offenseNamedInChapter := true, statesPurposeOrEffects := true, statesAccusedActedWithOrInPursuance := true, statesAccusedAidedOrAssisted := true} == true)

-- not chapter offense, all else (P01): only chapter offenses
#guard (chargeSufficient {statesPurposeOrEffects := true, statesAccusedIsMember := true, statesAccusedActedWithOrInPursuance := true, statesAccusedAidedOrAssisted := true} == false)

-- only aided stated (P01): purpose required
#guard (chargeSufficient {offenseNamedInChapter := true, statesAccusedAidedOrAssisted := true} == false)

end CaliforniaLaw.BPC.S16756
