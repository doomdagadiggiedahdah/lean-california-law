/-!
# Labor Code § 607

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** This chapter shall not apply in any case of casualty, unavoidable accident, or act of God; nor where the delay was the result of a cause not known to, and which could not have been foreseen by, the railroad corporation, or its officer or agent in charge of a trainman at the time the trainman left a terminal.

**P02** This chapter shall not apply to the crews of wrecking, or relief trains.
-/

/-!
## Choices made where the text is open

- P01: "not known to, and which could not have been foreseen by": I read this as needing both facts, so the exemption applies only if the cause was both unknown and unforeseeable. Please confirm.
- P01: "casualty, unavoidable accident, or act of God" is a single fact in the header. I did not separate the three.
-/

/-!
## Points a checker marked as unclear or missing

- One flag covers casualty, unavoidable accident, and act of God. Each one exempts on its own (P01), so merging them gives the same result.
- There is no fact for when the cause was unknown or unforeseeable (at the time the trainman left a terminal). The flags are taken as already judged at that time.
-/

namespace CaliforniaLaw.LAB.S607

/-- Facts about whether the railroad chapter applies (LAB 607). -/
structure Case where
  /-- P01: the matter is a casualty, unavoidable accident, or act of God. -/
  casualtyOrActOfGod : Bool := false
  /-- P01: the delay resulted from a cause not known to the railroad corporation or its officer or agent in charge of a trainman when the trainman left a terminal. -/
  causeUnknown : Bool := false
  /-- P01: that cause could not have been foreseen by them. -/
  causeUnforeseeable : Bool := false
  /-- P02: the persons concerned are crews of wrecking or relief trains. -/
  wreckingOrReliefCrew : Bool := false
  deriving DecidableEq, Repr

/-- Whether the chapter applies to this situation (P01, P02). Does NOT cover whether the chapter was violated. -/
-- P01: "This chapter shall not apply in any case of casualty, unavoidable accident, or
-- act of God; nor where the delay was the result of a cause not known to, and which could
-- not have been foreseen by, the railroad corporation ... at the time the trainman left
-- a terminal."  The cause exemption needs BOTH unknown AND unforeseeable.
-- P02: "This chapter shall not apply to the crews of wrecking, or relief trains."
def chapterApplies (c : Case) : Bool :=
  !(c.casualtyOrActOfGod || (c.causeUnknown && c.causeUnforeseeable) || c.wreckingOrReliefCrew)

#guard chapterApplies {} = true
#guard chapterApplies { casualtyOrActOfGod := true } = false
#guard chapterApplies { causeUnknown := true } = true
#guard chapterApplies { causeUnforeseeable := true } = true
#guard chapterApplies { causeUnknown := true, causeUnforeseeable := true } = false
#guard chapterApplies { wreckingOrReliefCrew := true } = false
#guard chapterApplies { wreckingOrReliefCrew := true, causeUnknown := true } = false
#guard chapterApplies { casualtyOrActOfGod := true, wreckingOrReliefCrew := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary case (P01 P02): no exception applies
#guard (chapterApplies {} == true)

-- casualty or act of God (P01): chapter does not apply to casualty, unavoidable accident, act of God
#guard (chapterApplies {casualtyOrActOfGod := true} == false)

-- cause unknown and unforeseeable (P01): delay from cause not known and not foreseeable
#guard (chapterApplies {causeUnknown := true, causeUnforeseeable := true} == false)

-- cause unknown but foreseeable (P01): both unknown and unforeseeable are required
#guard (chapterApplies {causeUnknown := true} == true)

-- cause known but unforeseeable (P01): both conditions required
#guard (chapterApplies {causeUnforeseeable := true} == true)

-- wrecking or relief crew (P02): does not apply to crews of wrecking or relief trains
#guard (chapterApplies {wreckingOrReliefCrew := true} == false)

-- relief crew and act of God (P01 P02): either exception excludes
#guard (chapterApplies {casualtyOrActOfGod := true, wreckingOrReliefCrew := true} == false)

-- relief crew, unknown foreseeable cause (P01 P02): crew exception alone suffices
#guard (chapterApplies {causeUnknown := true, wreckingOrReliefCrew := true} == false)

-- casualty with unknown cause only (P01): casualty exception suffices
#guard (chapterApplies {casualtyOrActOfGod := true, causeUnknown := true} == false)

-- all exceptions (P01 P02): excluded
#guard (chapterApplies {casualtyOrActOfGod := true, causeUnknown := true, causeUnforeseeable := true, wreckingOrReliefCrew := true} == false)

-- unknown and unforeseeable plus casualty (P01): excluded
#guard (chapterApplies {casualtyOrActOfGod := true, causeUnknown := true, causeUnforeseeable := true} == false)

-- unknown and unforeseeable plus relief crew (P01 P02): excluded
#guard (chapterApplies {causeUnknown := true, causeUnforeseeable := true, wreckingOrReliefCrew := true} == false)

end CaliforniaLaw.LAB.S607
