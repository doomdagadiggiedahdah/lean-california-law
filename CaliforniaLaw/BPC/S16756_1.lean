/-!
# Business and Professions Code § 16756.1

Status: **passed**

## The law

Stats. 2025, Ch. 338, Sec. 2 (AB 325, 2025-26 session). In force from 2026-01-01.

**P01** Notwithstanding any other law, in a complaint for any violation of this chapter, it is sufficient to contain factual allegations demonstrating that the existence of a contract, combination in the form of a trust, or conspiracy to restrain trade or commerce is plausible, and the complaint shall not be required to allege facts tending to exclude the possibility of independent action.
-/

/-!
## Choices made where the text is open

- The text says plausible allegations are "sufficient"; it does not say they are necessary. When the allegations are not plausible I return notSufficient, as the header's Result suggests. Other law, not this section, decides that case.
- "Plausible" is a court judgment; the flag is taken as given.
- A complaint for this chapter that does not plead plausibility but does allege facts tending to exclude independent action: the section says only what is sufficient, not that such a complaint is insufficient.
-/

/-!
## Points a checker marked as unclear or missing

- When the allegations do not make the restraint plausible, the code returns notSufficient. The section only states a sufficient condition and does not itself declare other complaints insufficient. A fair simplification, but it goes beyond the text.
-/

namespace CaliforniaLaw.BPC.S16756_1

/-- A complaint and how it pleads a restraint of trade (BPC 16756.1). -/
structure Case where
  /-- The complaint is for a violation of this chapter (the chapter containing this section) (P01). -/
  complaintIsForViolationOfThisChapter : Bool := true
  /-- The complaint contains factual allegations demonstrating that the existence of a contract, combination in the form of a trust, or conspiracy to restrain trade or commerce is plausible (P01). -/
  allegesFactsMakingConspiracyPlausible : Bool := false
  /-- The complaint also alleges facts tending to exclude the possibility of independent action (P01). Not required. -/
  allegesFactsExcludingIndependentAction : Bool := false
  deriving DecidableEq, Repr

/-- Result of the pleading test. -/
inductive Result where
  /-- The complaint's factual allegations are sufficient on the existence of a contract, combination or conspiracy (P01). -/
  | sufficient
  /-- The allegations do not make the existence of a contract, combination or conspiracy plausible, so they are not sufficient on that point. -/
  | notSufficient
  /-- The complaint is not for a violation of this chapter, so the section says nothing. -/
  | sectionDoesNotApply
  deriving DecidableEq, Repr

/-- Whether the complaint is sufficient on the existence of a contract, combination or conspiracy to restrain trade. Does NOT cover any other element of the claim or any other pleading requirement. (P01) -/
-- "in a complaint for any violation of this chapter, it is sufficient to contain factual allegations
-- demonstrating that the existence of a contract, combination in the form of a trust, or conspiracy to
-- restrain trade or commerce is plausible, and the complaint shall not be required to allege facts tending
-- to exclude the possibility of independent action."
-- Plainest reading: plausible allegations suffice; excluding-independent-action facts are never needed, so
-- that field does not change the result. Without plausible allegations I return notSufficient.
def pleadingSufficient (c : Case) : Result :=
  if !c.complaintIsForViolationOfThisChapter then Result.sectionDoesNotApply
  else if c.allegesFactsMakingConspiracyPlausible then Result.sufficient
  else Result.notSufficient

#guard pleadingSufficient { allegesFactsMakingConspiracyPlausible := true } = Result.sufficient
#guard pleadingSufficient { allegesFactsMakingConspiracyPlausible := true, allegesFactsExcludingIndependentAction := true } = Result.sufficient
#guard pleadingSufficient { allegesFactsMakingConspiracyPlausible := true, allegesFactsExcludingIndependentAction := false } = Result.sufficient
#guard pleadingSufficient {} = Result.notSufficient
#guard pleadingSufficient { allegesFactsExcludingIndependentAction := true } = Result.notSufficient
#guard pleadingSufficient { complaintIsForViolationOfThisChapter := false } = Result.sectionDoesNotApply
#guard pleadingSufficient { complaintIsForViolationOfThisChapter := false, allegesFactsMakingConspiracyPlausible := true } = Result.sectionDoesNotApply
#guard pleadingSufficient { complaintIsForViolationOfThisChapter := false, allegesFactsExcludingIndependentAction := true } = Result.sectionDoesNotApply

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plausible allegations (P01): plausibility is sufficient
#guard (pleadingSufficient {allegesFactsMakingConspiracyPlausible := true} == Result.sufficient)

-- plausible, no facts excluding independent action (P01): need not allege facts excluding independent action
#guard (pleadingSufficient {allegesFactsMakingConspiracyPlausible := true, allegesFactsExcludingIndependentAction := false} == Result.sufficient)

-- plausible plus excluding facts (P01): plausibility is sufficient
#guard (pleadingSufficient {allegesFactsMakingConspiracyPlausible := true, allegesFactsExcludingIndependentAction := true} == Result.sufficient)

-- not plausible (P01): allegations do not make existence plausible
#guard (pleadingSufficient {allegesFactsMakingConspiracyPlausible := false} == Result.notSufficient)

-- default complaint (P01): no plausible allegations
#guard (pleadingSufficient {} == Result.notSufficient)

-- not this chapter, plausible (P01): section covers only complaints for violation of this chapter
#guard (pleadingSufficient {complaintIsForViolationOfThisChapter := false, allegesFactsMakingConspiracyPlausible := true} == Result.sectionDoesNotApply)

-- not this chapter, nothing alleged (P01): section does not apply
#guard (pleadingSufficient {complaintIsForViolationOfThisChapter := false} == Result.sectionDoesNotApply)

-- not this chapter, both alleged (P01): section does not apply
#guard (pleadingSufficient {complaintIsForViolationOfThisChapter := false, allegesFactsMakingConspiracyPlausible := true, allegesFactsExcludingIndependentAction := true} == Result.sectionDoesNotApply)

-- not this chapter, only excluding facts (P01): section does not apply
#guard (pleadingSufficient {complaintIsForViolationOfThisChapter := false, allegesFactsExcludingIndependentAction := true} == Result.sectionDoesNotApply)

-- plausible is not notSufficient (P01): plausibility suffices without excluding independent action
#guard (pleadingSufficient {allegesFactsMakingConspiracyPlausible := true} != Result.notSufficient)

-- plausible, decide form (P01): plausibility is sufficient
#guard (decide (pleadingSufficient {complaintIsForViolationOfThisChapter := true, allegesFactsMakingConspiracyPlausible := true, allegesFactsExcludingIndependentAction := false} = Result.sufficient))

-- not this chapter is not sufficient result (P01): section says nothing outside this chapter
#guard (pleadingSufficient {complaintIsForViolationOfThisChapter := false, allegesFactsMakingConspiracyPlausible := true} != Result.sufficient)

end CaliforniaLaw.BPC.S16756_1
