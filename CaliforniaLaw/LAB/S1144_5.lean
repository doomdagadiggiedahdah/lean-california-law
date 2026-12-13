/-!
# Labor Code § 1144.5

Status: **passed**

## The law

Stats. 1995, Ch. 938, Sec. 73 (SB 523, 1995-96 session). In force from 1997-07-01.

**P01** (a) Notwithstanding Section 11425.10 of the Government Code, Chapter 4.5 (commencing with Section 11400) of Part 1 of Division 3 of Title 2 of the Government Code does not apply to a hearing by the board under this part, except a hearing to determine an unfair labor practice charge.

**P02** (b) Notwithstanding Sections 11425.30 and 11430.10 of the Government Code, in a hearing to determine an unfair labor practice charge, a person who has participated in a determination of probable cause, injunctive or other pre-hearing relief, or other equivalent preliminary determination in an adjudicative proceeding may serve as presiding officer or as a supervisor of the presiding officer or may assist or advise the presiding officer in the same proceeding.
-/

/-!
## Choices made where the text is open

- P02: for someone who did not participate in a preliminary determination, the section gives no express permission, but the Government Code bar would not apply to them anyway. priorParticipantMayServe returns true for them in an unfair labor practice hearing. Should it return false instead?
- P02: "in the same proceeding" is taken to be covered by the header flag participatedInPreliminaryDetermination, which already says same adjudicative proceeding.
- P01: the "Notwithstanding Section 11425.10" clause has no separate rule; the result is the same as the exception for unfair labor practice hearings.
- Whether priorParticipantMayServe is true or false in a ULP hearing for a listed role when the person did NOT participate in a preliminary determination (no bar to lift).
-/

/-!
## Points a checker marked as unclear or missing

- for notBoardHearingUnderThisPart, govCodeChapter45Applies returns false. The section is silent on such hearings, and the doc comment says it does not cover them.
- priorParticipantMayServe ignores participatedInPreliminaryDetermination and returns true for a person who did not participate. That person is outside P02, but nothing in this section bars them either.
-/

namespace CaliforniaLaw.LAB.S1144_5

/-- What the proceeding is (P01, P02). -/
inductive HearingKind where
  /-- A hearing by the board under this part to determine an unfair labor practice charge (P01, P02). -/
  | unfairLaborPracticeCharge
  /-- Any other hearing by the board under this part (P01). -/
  | otherBoardHearing
  /-- Not a hearing by the board under this part. -/
  | notBoardHearingUnderThisPart
  deriving DecidableEq, Repr

/-- The role someone would take in the hearing (P02). -/
inductive Role where
  /-- Serve as presiding officer. -/
  | presidingOfficer
  /-- Serve as a supervisor of the presiding officer. -/
  | supervisorOfPresidingOfficer
  /-- Assist or advise the presiding officer. -/
  | assistOrAdvise
  /-- Any other role. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one board hearing and one person's role in it. -/
structure Case where
  /-- Kind of hearing (P01, P02). -/
  hearing : HearingKind := HearingKind.otherBoardHearing
  /-- The role the person would take in the hearing (P02). -/
  role : Role := Role.other
  /-- The person earlier participated, in the same adjudicative proceeding, in a determination of probable cause, injunctive or other pre-hearing relief, or other equivalent preliminary determination (P02). -/
  participatedInPreliminaryDetermination : Bool := false
  deriving DecidableEq, Repr

/-- True if Government Code Chapter 4.5 (commencing with Section 11400) of Part 1 of Division 3 of Title 2 applies to the hearing. It applies only to a board hearing under this part that is an unfair labor practice hearing; true for that, false otherwise. Does not cover whether that chapter would apply for other reasons to a non-board hearing (P01). -/
/- "Chapter 4.5 ... does not apply to a hearing by the board under this part, except a hearing to determine an unfair labor practice charge." -/
def govCodeChapter45Applies (c : Case) : Bool :=
  c.hearing == HearingKind.unfairLaborPracticeCharge

/-- True if, in this hearing, a person with the given prior participation may take the given role without being barred by Government Code Sections 11425.30 and 11430.10 (P02). Only unfair labor practice hearings get this exception; false means this section gives no such permission (not that the role is forbidden by other law). Applies only to roles presiding officer, supervisor of presiding officer, or assistant/adviser. -/
/- "in a hearing to determine an unfair labor practice charge, a person who has participated in a determination of probable cause,
   injunctive or other pre-hearing relief, or other equivalent preliminary determination ... may serve as presiding officer or as a
   supervisor of the presiding officer or may assist or advise the presiding officer in the same proceeding."
   Reading: the permission needs an unfair labor practice hearing and one of the three roles. A person with no prior participation
   is not caught by the bar, so I also return true for them (see the open points above). -/
def priorParticipantMayServe (c : Case) : Bool :=
  c.hearing == HearingKind.unfairLaborPracticeCharge &&
    (c.role == Role.presidingOfficer || c.role == Role.supervisorOfPresidingOfficer || c.role == Role.assistOrAdvise)

#guard govCodeChapter45Applies ({ hearing := .unfairLaborPracticeCharge } : Case) == true
#guard govCodeChapter45Applies ({ hearing := .otherBoardHearing } : Case) == false
#guard govCodeChapter45Applies ({ hearing := .notBoardHearingUnderThisPart } : Case) == false
#guard priorParticipantMayServe ({ hearing := .unfairLaborPracticeCharge, role := .presidingOfficer, participatedInPreliminaryDetermination := true } : Case) == true
#guard priorParticipantMayServe ({ hearing := .unfairLaborPracticeCharge, role := .supervisorOfPresidingOfficer, participatedInPreliminaryDetermination := true } : Case) == true
#guard priorParticipantMayServe ({ hearing := .unfairLaborPracticeCharge, role := .assistOrAdvise, participatedInPreliminaryDetermination := true } : Case) == true
#guard priorParticipantMayServe ({ hearing := .unfairLaborPracticeCharge, role := .other, participatedInPreliminaryDetermination := true } : Case) == false
#guard priorParticipantMayServe ({ hearing := .otherBoardHearing, role := .presidingOfficer, participatedInPreliminaryDetermination := true } : Case) == false
#guard priorParticipantMayServe ({ hearing := .notBoardHearingUnderThisPart, role := .assistOrAdvise, participatedInPreliminaryDetermination := true } : Case) == false
#guard priorParticipantMayServe ({ hearing := .unfairLaborPracticeCharge, role := .presidingOfficer } : Case) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ULP hearing: chapter 4.5 applies (P01): exception for ULP hearings
#guard (govCodeChapter45Applies {hearing := HearingKind.unfairLaborPracticeCharge} == true)

-- other board hearing: chapter 4.5 does not apply (P01): does not apply to board hearings
#guard (govCodeChapter45Applies {hearing := HearingKind.otherBoardHearing} == false)

-- non-board hearing (P01): per definition in header
#guard (govCodeChapter45Applies {hearing := HearingKind.notBoardHearingUnderThisPart} == false)

-- ULP role irrelevant to chapter 4.5 (P01): applies to ULP hearing
#guard (govCodeChapter45Applies {hearing := HearingKind.unfairLaborPracticeCharge, role := Role.presidingOfficer, participatedInPreliminaryDetermination := true} == true)

-- ULP, prior participant as presiding officer (P02): may serve as presiding officer
#guard (priorParticipantMayServe {hearing := HearingKind.unfairLaborPracticeCharge, role := Role.presidingOfficer, participatedInPreliminaryDetermination := true} == true)

-- ULP, prior participant as supervisor (P02): may serve as supervisor
#guard (priorParticipantMayServe {hearing := HearingKind.unfairLaborPracticeCharge, role := Role.supervisorOfPresidingOfficer, participatedInPreliminaryDetermination := true} == true)

-- ULP, prior participant assisting (P02): may assist or advise
#guard (priorParticipantMayServe {hearing := HearingKind.unfairLaborPracticeCharge, role := Role.assistOrAdvise, participatedInPreliminaryDetermination := true} == true)

-- ULP, other role (P02): only listed roles
#guard (priorParticipantMayServe {hearing := HearingKind.unfairLaborPracticeCharge, role := Role.other, participatedInPreliminaryDetermination := true} == false)

-- other board hearing, presiding (P02): only ULP hearings
#guard (priorParticipantMayServe {hearing := HearingKind.otherBoardHearing, role := Role.presidingOfficer, participatedInPreliminaryDetermination := true} == false)

-- non-board hearing, presiding (P02): only ULP hearings
#guard (priorParticipantMayServe {hearing := HearingKind.notBoardHearingUnderThisPart, role := Role.presidingOfficer, participatedInPreliminaryDetermination := true} == false)

-- other board hearing, assist (P02): only ULP hearings
#guard (priorParticipantMayServe {hearing := HearingKind.otherBoardHearing, role := Role.assistOrAdvise, participatedInPreliminaryDetermination := true} == false)

-- other board hearing, supervisor (P02): only ULP hearings
#guard (priorParticipantMayServe {hearing := HearingKind.otherBoardHearing, role := Role.supervisorOfPresidingOfficer, participatedInPreliminaryDetermination := true} == false)

end CaliforniaLaw.LAB.S1144_5
