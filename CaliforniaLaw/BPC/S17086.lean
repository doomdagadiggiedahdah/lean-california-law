/-!
# Business and Professions Code § 17086

Status: **passed**

## The law

Stats. 2006, Ch. 538, Sec. 22 (SB 1852, 2005-06 session). In force from 2007-01-01.

**P01** No information obtained under this article, or under Title 4 (commencing with Section 2016.010) of Part 4 of the Code of Civil Procedure, may be used against any party, or any witness, as a basis for a misdemeanor or felony prosecution in any court of this state.
-/

namespace CaliforniaLaw.BPC.S17086

/-- Facts about a use of information in a prosecution. -/
structure Case where
  /-- The information was obtained under this article (BPC Division 7, Part 2, Chapter 4 article) of the Business and Professions Code. Source: P01. -/
  obtainedUnderThisArticle : Bool := false
  /-- The information was obtained under Title 4 (Section 2016.010 onward) of Part 4 of the Code of Civil Procedure (discovery). Source: P01. -/
  obtainedUnderCCPDiscovery : Bool := false
  /-- The proposed use is as a basis for a misdemeanor or felony prosecution (not an infraction or civil matter). Source: P01. -/
  usedForMisdemeanorOrFelonyProsecution : Bool := false
  /-- The prosecution is in a court of this state (California). Source: P01. -/
  courtOfThisState : Bool := true
  /-- The use is against a party or a witness. Source: P01. -/
  usedAgainstPartyOrWitness : Bool := true
  deriving DecidableEq, Repr

/-- True if the information may NOT be used in this way (the use is barred by this section). False means this section does not bar it. Does NOT cover other legal limits on use. -/
-- "No information obtained under this article, or under Title 4 (commencing with Section
-- 2016.010) of Part 4 of the Code of Civil Procedure, may be used against any party, or any
-- witness, as a basis for a misdemeanor or felony prosecution in any court of this state."
def useBarred (c : Case) : Bool :=
  (c.obtainedUnderThisArticle || c.obtainedUnderCCPDiscovery) &&
    c.usedForMisdemeanorOrFelonyProsecution &&
    c.courtOfThisState &&
    c.usedAgainstPartyOrWitness

#guard useBarred { obtainedUnderThisArticle := true, usedForMisdemeanorOrFelonyProsecution := true } == true
#guard useBarred { obtainedUnderCCPDiscovery := true, usedForMisdemeanorOrFelonyProsecution := true } == true
#guard useBarred { usedForMisdemeanorOrFelonyProsecution := true } == false
#guard useBarred { obtainedUnderThisArticle := true } == false
#guard useBarred { obtainedUnderThisArticle := true, usedForMisdemeanorOrFelonyProsecution := true, courtOfThisState := false } == false
#guard useBarred { obtainedUnderThisArticle := true, usedForMisdemeanorOrFelonyProsecution := true, usedAgainstPartyOrWitness := false } == false
#guard useBarred { obtainedUnderThisArticle := true, obtainedUnderCCPDiscovery := true, usedForMisdemeanorOrFelonyProsecution := true } == true
#guard useBarred {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- article info, prosecution against party (P01): barred
#guard (useBarred {obtainedUnderThisArticle := true, usedForMisdemeanorOrFelonyProsecution := true} == true)

-- CCP discovery info, prosecution (P01): barred
#guard (useBarred {obtainedUnderCCPDiscovery := true, usedForMisdemeanorOrFelonyProsecution := true} == true)

-- both sources (P01): barred
#guard (useBarred {obtainedUnderThisArticle := true, obtainedUnderCCPDiscovery := true, usedForMisdemeanorOrFelonyProsecution := true} == true)

-- neither source (P01): section covers only those sources
#guard (useBarred {usedForMisdemeanorOrFelonyProsecution := true} == false)

-- not a misdemeanor/felony prosecution (P01): only criminal prosecution use barred
#guard (useBarred {obtainedUnderThisArticle := true, usedForMisdemeanorOrFelonyProsecution := false} == false)

-- court outside state (P01): any court of this state
#guard (useBarred {obtainedUnderThisArticle := true, usedForMisdemeanorOrFelonyProsecution := true, courtOfThisState := false} == false)

-- not against party or witness (P01): against any party or witness
#guard (useBarred {obtainedUnderThisArticle := true, usedForMisdemeanorOrFelonyProsecution := true, usedAgainstPartyOrWitness := false} == false)

-- CCP, non-state court (P01): state courts only
#guard (useBarred {obtainedUnderCCPDiscovery := true, usedForMisdemeanorOrFelonyProsecution := true, courtOfThisState := false} == false)

-- CCP, civil use (P01): not prosecution
#guard (useBarred {obtainedUnderCCPDiscovery := true} == false)

-- defaults (P01): nothing
#guard (useBarred {} == false)

-- CCP, not against party/witness (P01): against party or witness only
#guard (useBarred {obtainedUnderCCPDiscovery := true, usedForMisdemeanorOrFelonyProsecution := true, usedAgainstPartyOrWitness := false} == false)

-- explicit all true (P01): barred
#guard (useBarred {obtainedUnderThisArticle := true, usedForMisdemeanorOrFelonyProsecution := true, courtOfThisState := true, usedAgainstPartyOrWitness := true} == true)

end CaliforniaLaw.BPC.S17086
