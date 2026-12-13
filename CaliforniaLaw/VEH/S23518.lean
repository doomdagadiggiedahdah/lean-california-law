/-!
# Vehicle Code § 23518

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** (a) The program may include a personal conference after the visitations described in Section 23517 between the sentencing judge or judicial officer or the person responsible for coordinating the program for the judicial district and the probationer, his or her counsel, and, if available, the probationer’s parents to discuss the experiences of the visitation and how those experiences may impact the probationer’s future conduct.

**P02** (b) If a personal conference described in subdivision (a) is not practicable, because of the probationer’s absence from the jurisdiction, conflicting time schedules, or other reasons, the program should provide for a written report or letter by the probationer to the court discussing the experiences and their impact on the probationer.
-/

/-!
## Choices made where the text is open

- If the program includes no conference at all, should it still provide a written report? I said no (the text refers to "a personal conference described in subdivision (a)").
- Must the visitations be completed before the written report is called for? I required it, as the report discusses the experiences.
- "Should" is treated as a recommendation that the rule reports as true, not a mandatory duty.
- Conference not practicable but the program does not include a conference at all: P02 refers to "a personal conference described in subdivision (a)", which may or may not presuppose the program includes one.
- Conference not practicable but visitations not completed: the report discusses "the experiences", which may presuppose completed visitations.
-/

/-!
## Points a checker marked as unclear or missing

- P02 'If a personal conference described in subdivision (a) is not practicable' — the code requires that the program include a conference. One could argue the written report also applies when the program has no conference at all, but treating the report as a stand-in for a planned conference is a fair reading.
-/

namespace CaliforniaLaw.VEH.S23518

/-- Facts about the follow-up to supervised visitations under Section 23517 (VEH 23518). -/
structure Case where
  /-- The probationer has completed visitations described in Section 23517 (P01). -/
  visitationsCompleted : Bool := false
  /-- The program includes a personal conference after the visitations with the judge or program coordinator, the probationer, counsel, and if available the parents (P01). -/
  programIncludesConference : Bool := false
  /-- The personal conference is not practicable, because of the probationer's absence from the jurisdiction, conflicting time schedules, or other reasons (P02). -/
  conferenceNotPracticable : Bool := false
  deriving DecidableEq, Repr

/-- True if the program should provide for a written report or letter by the probationer to the court on the experiences and their impact (P02). Does NOT cover the conference's content. -/
/- "If a personal conference described in subdivision (a) is not practicable, because of the
   probationer's absence from the jurisdiction, conflicting time schedules, or other reasons, the
   program should provide for a written report or letter by the probationer to the court".
   Reading: the conference must be one the program includes, and visitations must have occurred. -/
def writtenReportShouldBeProvided (c : Case) : Bool :=
  c.visitationsCompleted && c.programIncludesConference && c.conferenceNotPracticable

#guard writtenReportShouldBeProvided { visitationsCompleted := true, programIncludesConference := true, conferenceNotPracticable := true } = true
#guard writtenReportShouldBeProvided { visitationsCompleted := true, programIncludesConference := true, conferenceNotPracticable := false } = false
#guard writtenReportShouldBeProvided { visitationsCompleted := true, programIncludesConference := false, conferenceNotPracticable := true } = false
#guard writtenReportShouldBeProvided { visitationsCompleted := false, programIncludesConference := true, conferenceNotPracticable := true } = false
#guard writtenReportShouldBeProvided {} = false
#guard writtenReportShouldBeProvided { programIncludesConference := true } = false
#guard writtenReportShouldBeProvided { conferenceNotPracticable := true } = false
#guard writtenReportShouldBeProvided { visitationsCompleted := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- conference impracticable after visitations (P01 P02): P02 fallback applies
#guard (writtenReportShouldBeProvided {visitationsCompleted := true, programIncludesConference := true, conferenceNotPracticable := true} == true)

-- conference practicable (P02): conference is practicable, no fallback
#guard (writtenReportShouldBeProvided {visitationsCompleted := true, programIncludesConference := true, conferenceNotPracticable := false} == false)

-- practicable, no conference in program (P02): trigger is impracticability
#guard (writtenReportShouldBeProvided {visitationsCompleted := true, programIncludesConference := false, conferenceNotPracticable := false} == false)

-- practicable, visitations not done (P02): no impracticability
#guard (writtenReportShouldBeProvided {visitationsCompleted := false, programIncludesConference := true, conferenceNotPracticable := false} == false)

-- all defaults (P02): no impracticability
#guard (writtenReportShouldBeProvided {} == false)

-- all false explicit (P02): no impracticability
#guard (writtenReportShouldBeProvided {visitationsCompleted := false, programIncludesConference := false, conferenceNotPracticable := false} == false)

-- impracticable via decide (P02): absence, schedules or other reasons make conference impracticable
#guard (decide (writtenReportShouldBeProvided {visitationsCompleted := true, programIncludesConference := true, conferenceNotPracticable := true} = true))

-- practicable via decide (P02): conference can be held
#guard (decide (writtenReportShouldBeProvided {visitationsCompleted := true, programIncludesConference := true, conferenceNotPracticable := false} = false))

-- practicable, nothing else (P02): no impracticability
#guard (writtenReportShouldBeProvided {conferenceNotPracticable := false, visitationsCompleted := true} == false)

-- practicable, conference only (P02): no impracticability
#guard (writtenReportShouldBeProvided {conferenceNotPracticable := false, programIncludesConference := true} == false)

-- impracticable, negated check (P02): report should be provided
#guard (!(writtenReportShouldBeProvided {visitationsCompleted := true, programIncludesConference := true, conferenceNotPracticable := true}) == false)

-- practicable, negated check (P02): no impracticability
#guard (!(writtenReportShouldBeProvided {visitationsCompleted := true, programIncludesConference := false, conferenceNotPracticable := false}) == true)

end CaliforniaLaw.VEH.S23518
