/-!
# Commercial Code § 1202

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 18 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) Subject to subdivision (f), a person has “notice” of a fact if the person:

**P02** (1) has actual knowledge of it;

**P03** (2) has received a notice or notification of it; or

**P04** (3) from all the facts and circumstances known to the person at the time in question, has reason to know that it exists.

**P05** (b) “Knowledge” means actual knowledge. “Knows” has a corresponding meaning.

**P06** (c) “Discover,” “learn,” or words of similar import refer to knowledge rather than to reason to know.

**P07** (d) A person “notifies” or “gives” a notice or notification to another person by taking such steps as may be reasonably required to inform the other person in ordinary course, whether or not the other person
actually comes to know of it.

**P08** (e) Subject to subdivision (f), a person “receives” a notice or notification when:

**P09** (1) it comes to that person’s attention; or

**P10** (2) it is duly delivered in a form reasonable under the circumstances at the place of business through which the contract was made or at another location held out by that person as the place for receipt of such communications.

**P11** (f) Notice, knowledge, or a notice or notification received by an organization is effective for a particular transaction from the time it is brought to the attention of the individual conducting that transaction and, in any event, from the time it would have been brought to the individual’s attention if the organization had exercised due diligence.

**P12** An organization exercises due diligence if it maintains reasonable routines for communicating significant information to the person conducting the transaction and there is
reasonable compliance with the routines.

**P13** Due diligence does not require an individual acting for the organization to communicate information unless the communication is part of the individual’s regular duties or the individual has reason to know of the transaction and that the transaction would be materially affected by the information.
-/

/-!
## Choices made where the text is open

- P11 "from the time": I treat notice as effective at that very minute (inclusive). Confirm.
- For an organization, "reason to know" (P04) is subject to the same timing rule as knowledge and receipt, since P01 says "subject to (f)" for the whole of (a). Confirm.
- An organization where neither the individual's actual receipt nor a due-diligence time exists has no notice (never effective), even if someone in it knows.
- Individuals (not organizations) ignore the timing fields and asOfMinute entirely; notice is immediate once any basis exists.
-/

/-!
## Points a checker marked as unclear or missing

- For an organization, if reachedIndividualAtMinute is set but no basis field is true, the code returns 0. Information brought to the attention of the individual conducting the transaction would itself seem to be a basis (attention/actual knowledge). These inputs are inconsistent, so this is not counted as a counterexample.
- The P12/P13 due-diligence content is folded into the precomputed dueDiligenceReachMinute; the code does not test it.
- P05-P07 (knows, discover/learn, notifies) are not modeled; the docstring excludes them.
-/

namespace CaliforniaLaw.COM.S1202

/-- Facts about whether a person (individual or organization) has notice of a fact (COM 1202).
For an organization, the basis fields (actualKnowledge, cameToAttention, dulyDelivered, reasonToKnow) describe the organization as a whole, meaning anyone in it; the timing fields then decide when that becomes effective for the transaction (P11). -/
structure Case where
  /-- The person has actual knowledge of the fact (P02, P05). For an organization: anyone in it does. -/
  actualKnowledge : Bool := false
  /-- The notice or notification came to the person's attention (P09). -/
  cameToAttention : Bool := false
  /-- The notice was duly delivered, in a form reasonable under the circumstances, at the place of business through which the contract was made or another location held out for receipt (P10). -/
  dulyDelivered : Bool := false
  /-- From all facts and circumstances known at the time, the person has reason to know the fact exists (P04). -/
  reasonToKnow : Bool := false
  /-- The person is an organization (not an individual) (P11). -/
  isOrganization : Bool := false
  /-- Minute (same clock as asOfMinute) when the information actually was brought to the attention of the individual conducting the transaction; none if never (P11). -/
  reachedIndividualAtMinute : Option Nat := none
  /-- Minute when the information would have reached the individual conducting the transaction had the organization exercised due diligence (reasonable routines for communicating significant information and reasonable compliance; an individual need only pass it on if part of regular duties or the individual has reason to know the transaction would be materially affected); none if due diligence would never have brought it to that individual (P11-P13). -/
  dueDiligenceReachMinute : Option Nat := none
  /-- The minute at which the question is asked (P11). -/
  asOfMinute : Nat := 0
  deriving DecidableEq, Repr

/-- 1 if the person has "notice" of the fact for the particular transaction at asOfMinute, else 0. Individuals: any of actual knowledge, receipt (attention or due delivery), or reason to know. Organizations: the same basis must exist and notice is effective from the earlier of actual arrival at the individual or the due-diligence arrival minute (none means never). Does NOT cover whether the person "knows", "discovers" or "learns" (P05, P06), whether someone "notifies" another (P07), or what the notice affects. (P01-P13) -/
-- "(a) Subject to subdivision (f), a person has "notice" of a fact if the person: (1) has actual knowledge of it;
-- (2) has received a notice or notification of it; or (3) ... has reason to know that it exists."
-- "(e) ... a person "receives" a notice or notification when: (1) it comes to that person's attention; or
-- (2) it is duly delivered in a form reasonable under the circumstances at the place of business ..."
-- "(f) Notice, knowledge, or a notice or notification received by an organization is effective for a particular
-- transaction from the time it is brought to the attention of the individual conducting that transaction and, in any
-- event, from the time it would have been brought to the individual's attention if the organization had exercised due diligence."
-- Reading: "from the time" is inclusive (effective at that very minute); the earlier of the two times governs.
def hasNotice (c : Case) : Nat :=
  let basis := c.actualKnowledge || c.cameToAttention || c.dulyDelivered || c.reasonToKnow
  if !basis then 0
  else if !c.isOrganization then 1
  else
    let eff : Option Nat :=
      match c.reachedIndividualAtMinute, c.dueDiligenceReachMinute with
      | some a, some b => some (min a b)
      | some a, none => some a
      | none, some b => some b
      | none, none => none
    match eff with
    | some m => if m ≤ c.asOfMinute then 1 else 0
    | none => 0

#guard hasNotice { actualKnowledge := true } == 1
#guard hasNotice { cameToAttention := true } == 1
#guard hasNotice { dulyDelivered := true } == 1
#guard hasNotice { reasonToKnow := true } == 1
#guard hasNotice {} == 0
-- organization: arrival exactly at the asked minute
#guard hasNotice { actualKnowledge := true, isOrganization := true, reachedIndividualAtMinute := some 10, asOfMinute := 10 } == 1
-- one minute before arrival
#guard hasNotice { actualKnowledge := true, isOrganization := true, reachedIndividualAtMinute := some 10, asOfMinute := 9 } == 0
-- due diligence time earlier than actual arrival
#guard hasNotice { dulyDelivered := true, isOrganization := true, reachedIndividualAtMinute := some 50, dueDiligenceReachMinute := some 5, asOfMinute := 5 } == 1
-- due diligence time one minute away
#guard hasNotice { dulyDelivered := true, isOrganization := true, reachedIndividualAtMinute := some 50, dueDiligenceReachMinute := some 6, asOfMinute := 5 } == 0
-- organization with neither arrival
#guard hasNotice { actualKnowledge := true, isOrganization := true, asOfMinute := 1000 } == 0
-- organization with no basis even though times exist
#guard hasNotice { isOrganization := true, reachedIndividualAtMinute := some 0, asOfMinute := 5 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- individual, no basis (P01): none of the three grounds
#guard (hasNotice {} == 0)

-- individual with actual knowledge (P02): actual knowledge
#guard (hasNotice {actualKnowledge := true} == 1)

-- individual, notice came to attention (P03 P08 P09): received a notice
#guard (hasNotice {cameToAttention := true} == 1)

-- individual, notice duly delivered (P03 P08 P10): received by due delivery
#guard (hasNotice {dulyDelivered := true} == 1)

-- individual with reason to know (P04): reason to know
#guard (hasNotice {reasonToKnow := true} == 1)

-- individual, timing fields irrelevant (P02 P11): subdivision (f) timing is for organizations
#guard (hasNotice {actualKnowledge := true, asOfMinute := 5, reachedIndividualAtMinute := some 10} == 1)

-- organization, reached individual exactly at asked minute (P11): effective from the time brought to attention
#guard (hasNotice {isOrganization := true, actualKnowledge := true, reachedIndividualAtMinute := some 10, asOfMinute := 10} == 1)

-- organization, one minute before reaching individual (P11): not yet effective
#guard (hasNotice {isOrganization := true, actualKnowledge := true, reachedIndividualAtMinute := some 10, asOfMinute := 9} == 0)

-- organization, one minute after reaching individual (P11): effective
#guard (hasNotice {isOrganization := true, actualKnowledge := true, reachedIndividualAtMinute := some 10, asOfMinute := 11} == 1)

-- organization, due diligence time reached (P11 P12): in any event effective when it would have reached the individual with due diligence
#guard (hasNotice {isOrganization := true, dulyDelivered := true, dueDiligenceReachMinute := some 20, asOfMinute := 20} == 1)

-- organization, before due diligence time (P11): not yet effective
#guard (hasNotice {isOrganization := true, dulyDelivered := true, dueDiligenceReachMinute := some 20, asOfMinute := 19} == 0)

-- organization, due diligence earlier than actual (P11): earlier of the two times governs
#guard (hasNotice {isOrganization := true, reasonToKnow := true, reachedIndividualAtMinute := some 30, dueDiligenceReachMinute := some 20, asOfMinute := 25} == 1)

-- organization, actual earlier than due diligence (P11): effective when actually brought to attention
#guard (hasNotice {isOrganization := true, cameToAttention := true, reachedIndividualAtMinute := some 15, dueDiligenceReachMinute := some 40, asOfMinute := 15} == 1)

-- organization, both times after asked minute (P11): neither time reached
#guard (hasNotice {isOrganization := true, actualKnowledge := true, reachedIndividualAtMinute := some 30, dueDiligenceReachMinute := some 20, asOfMinute := 19} == 0)

-- organization, never reaches individual (P11 P13): never effective for the transaction
#guard (hasNotice {isOrganization := true, actualKnowledge := true, asOfMinute := 100} == 0)

-- organization, reaches individual but no basis (P01 P11): no knowledge, receipt or reason to know
#guard (hasNotice {isOrganization := true, reachedIndividualAtMinute := some 5, asOfMinute := 10} == 0)

end CaliforniaLaw.COM.S1202
