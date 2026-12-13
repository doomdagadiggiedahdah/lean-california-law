/-!
# Business and Professions Code § 17048

Status: **passed**

## The law

Stats. 1941, Ch. 526. In force from between 1941-01-01 and 1943-01-01 (exact day not in files).

**P01** It is unlawful for any manufacturer, wholesaler, distributor, jobber, contractor, broker, retailer, or other vendor, or any agent of any such person, jointly to participate or collude with any other such person in the violation of this chapter.
-/

/-!
## Choices made where the text is open

- "in the violation of this chapter" is read as requiring an actual violation of the chapter (violationOfChapter), not merely an attempt. Confirm.
-/

/-!
## Points a checker marked as unclear or missing

- P01 — 'jointly to participate or collude' is one boolean (jointlyParticipated, documented as 'participated or colluded'), so either one suffices as the text requires.
- P01 — whether the chapter was violated is an input fact decided by other sections.
-/

namespace CaliforniaLaw.BPC.S17048

/-- Facts about a person's participation in a violation of the chapter (P01). -/
structure Case where
  /-- The person is a manufacturer, wholesaler, distributor, jobber, contractor, broker, retailer, or other vendor, or an agent of any such person (P01). -/
  isCoveredPerson : Bool := true
  /-- The other participant is also such a person or agent (P01, "any other such person"). -/
  otherIsCoveredPerson : Bool := true
  /-- The person jointly participated or colluded with the other in the conduct (P01). -/
  jointlyParticipated : Bool := false
  /-- The conduct is a violation of this chapter (determined by other sections; treated as one yes/no fact) (P01). -/
  violationOfChapter : Bool := false
  deriving DecidableEq, Repr

/-- Answer 1 if the person's conduct is unlawful under P01, else 0. It does NOT cover penalties or whether the underlying act violates the chapter beyond the given field. -/
-- "It is unlawful for any manufacturer, wholesaler, distributor, jobber, contractor, broker,
-- retailer, or other vendor, or any agent of any such person, jointly to participate or collude
-- with any other such person in the violation of this chapter."
def isUnlawful (c : Case) : Nat :=
  if c.isCoveredPerson && c.otherIsCoveredPerson && c.jointlyParticipated && c.violationOfChapter then 1 else 0

#guard isUnlawful { jointlyParticipated := true, violationOfChapter := true } == 1
#guard isUnlawful { jointlyParticipated := true, violationOfChapter := false } == 0
#guard isUnlawful { jointlyParticipated := false, violationOfChapter := true } == 0
#guard isUnlawful { isCoveredPerson := false, jointlyParticipated := true, violationOfChapter := true } == 0
#guard isUnlawful { otherIsCoveredPerson := false, jointlyParticipated := true, violationOfChapter := true } == 0
#guard isUnlawful {} == 0
#guard isUnlawful { isCoveredPerson := false, otherIsCoveredPerson := false } == 0
#guard isUnlawful { jointlyParticipated := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements met (P01): covered person jointly participates with other covered person in violation
#guard (isUnlawful {isCoveredPerson := true, otherIsCoveredPerson := true, jointlyParticipated := true, violationOfChapter := true} == 1)

-- defaults (P01): no participation, no violation
#guard (isUnlawful {} == 0)

-- person not covered (P01): only listed vendors or agents
#guard (isUnlawful {isCoveredPerson := false, jointlyParticipated := true, violationOfChapter := true} == 0)

-- other not covered (P01): must collude with any other such person
#guard (isUnlawful {otherIsCoveredPerson := false, jointlyParticipated := true, violationOfChapter := true} == 0)

-- no joint participation (P01): must jointly participate or collude
#guard (isUnlawful {jointlyParticipated := false, violationOfChapter := true} == 0)

-- no violation (P01): must be in violation of chapter
#guard (isUnlawful {jointlyParticipated := true, violationOfChapter := false} == 0)

-- neither party covered (P01): neither is such a person
#guard (isUnlawful {isCoveredPerson := false, otherIsCoveredPerson := false, jointlyParticipated := true, violationOfChapter := true} == 0)

-- all false (P01): nothing met
#guard (isUnlawful {isCoveredPerson := false, otherIsCoveredPerson := false, jointlyParticipated := false, violationOfChapter := false} == 0)

-- covered both, nothing done (P01): no conduct
#guard (isUnlawful {isCoveredPerson := true, otherIsCoveredPerson := true} == 0)

-- person not covered, other not covered, violation only (P01): no joint participation, not covered
#guard (isUnlawful {isCoveredPerson := false, otherIsCoveredPerson := false, violationOfChapter := true} == 0)

-- only person covered and joint, no violation (P01): missing violation and other covered
#guard (isUnlawful {otherIsCoveredPerson := false, jointlyParticipated := true} == 0)

-- defaults with violation and joint (P01): defaults make both covered
#guard (isUnlawful {jointlyParticipated := true, violationOfChapter := true} == 1)

end CaliforniaLaw.BPC.S17048
