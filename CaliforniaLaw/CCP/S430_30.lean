/-!
# Code of Civil Procedure § 430.30

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) When any ground for objection to a complaint, cross-complaint, or answer appears on the face thereof, or from any matter of which the court is required to or may take judicial notice, the objection on that ground may be taken by a demurrer to the pleading.

**P02** (b) When any ground for objection to a complaint or cross-complaint does not appear on the face of the pleading, the objection may be taken by answer.

**P03** (c) A party objecting to a complaint or cross-complaint may demur and answer at the same time.
-/

/-!
## Choices made where the text is open

- P02: if a ground does not appear on the face but does appear from judicial notice, both a demurrer (P01) and an answer (P02) are allowed in my rules. Should judicial notice count as "on the face" for P02?
- P01/P02 use "may": I read them as permissions only, not as exclusive. The text does not say that an objection on the face of a complaint cannot also be raised in an answer; I return false for the answer when the ground is on the face.
- P01 "required to or may take judicial notice": both are treated alike through groundFromJudicialNotice.
- P03: for an answer, I return false for demur-and-answer together because the text only gives the permission for complaints and cross-complaints.
-/

/-!
## Points a checker marked as unclear or missing

- A ground that does not appear on the face but does appear from a judicially noticeable matter can be raised both by demurrer (a) and by answer (b). The code allows both, which is consistent with (b) referring only to the face.
-/

namespace CaliforniaLaw.CCP.S430_30

/-- The kind of pleading to which an objection is directed (P01-P03). -/
inductive PleadingKind where
  | complaint
  | crossComplaint
  | answer
  deriving DecidableEq, Repr

/-- Facts about a ground of objection to a pleading (CCP 430.30). -/
structure Case where
  /-- Which pleading the objection is directed at (P01, P02). -/
  pleading : PleadingKind := PleadingKind.complaint
  /-- The ground for objection appears on the face of the pleading (P01, P02). -/
  groundOnFace : Bool := false
  /-- The ground appears from a matter of which the court is required to or may take judicial notice (P01). -/
  groundFromJudicialNotice : Bool := false
  deriving DecidableEq, Repr

/-- Whether the objector may take the objection by demurrer to the pleading (P01). -/
-- Law (a): "When any ground for objection to a complaint, cross-complaint, or answer appears on the face thereof, or from any matter of which the court is required to or may take judicial notice, the objection on that ground may be taken by a demurrer".
def mayDemur (c : Case) : Bool :=
  c.groundOnFace || c.groundFromJudicialNotice

/-- Whether the objection may be taken by answer because the ground is not on the face of a complaint
or cross-complaint (P02). Does NOT cover other uses of an answer. -/
-- Law (b): "When any ground for objection to a complaint or cross-complaint does not appear on the face of the pleading, the objection may be taken by answer."
-- Plainest reading: only the face matters here; judicial notice does not change it.
def mayObjectByAnswer (c : Case) : Bool :=
  (c.pleading == PleadingKind.complaint || c.pleading == PleadingKind.crossComplaint)
    && !c.groundOnFace

/-- Whether a party objecting to this pleading may demur and answer at the same time (P03). -/
-- Law (c): "A party objecting to a complaint or cross-complaint may demur and answer at the same time."
def mayDemurAndAnswerTogether (c : Case) : Bool :=
  c.pleading == PleadingKind.complaint || c.pleading == PleadingKind.crossComplaint

#guard mayDemur { groundOnFace := true }
#guard mayDemur { groundFromJudicialNotice := true }
#guard mayDemur { pleading := PleadingKind.answer, groundOnFace := true }
#guard !(mayDemur {})
#guard mayObjectByAnswer {}
#guard mayObjectByAnswer { pleading := PleadingKind.crossComplaint }
#guard !(mayObjectByAnswer { groundOnFace := true })
#guard !(mayObjectByAnswer { pleading := PleadingKind.answer })
#guard mayDemurAndAnswerTogether {}
#guard mayDemurAndAnswerTogether { pleading := PleadingKind.crossComplaint }
#guard !(mayDemurAndAnswerTogether { pleading := PleadingKind.answer })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- complaint, ground on face (P01): ground on face of complaint: demurrer
#guard (mayDemur {pleading := PleadingKind.complaint, groundOnFace := true} == true)

-- cross-complaint, ground on face (P01): ground on face of cross-complaint: demurrer
#guard (mayDemur {pleading := PleadingKind.crossComplaint, groundOnFace := true} == true)

-- answer, ground on face (P01): (a) includes answers
#guard (mayDemur {pleading := PleadingKind.answer, groundOnFace := true} == true)

-- complaint, judicial notice only (P01): ground from judicially noticeable matter suffices
#guard (mayDemur {pleading := PleadingKind.complaint, groundFromJudicialNotice := true} == true)

-- answer, judicial notice only (P01): ground from judicially noticeable matter suffices
#guard (mayDemur {pleading := PleadingKind.answer, groundFromJudicialNotice := true} == true)

-- complaint, ground nowhere (P01): neither on face nor judicial notice
#guard (mayDemur {pleading := PleadingKind.complaint} == false)

-- answer, ground nowhere (P01): neither on face nor judicial notice
#guard (mayDemur {pleading := PleadingKind.answer} == false)

-- complaint, ground not on face: answer (P02): (b) ground not on face of complaint
#guard (mayObjectByAnswer {pleading := PleadingKind.complaint} == true)

-- cross-complaint, ground not on face: answer (P02): (b) ground not on face of cross-complaint
#guard (mayObjectByAnswer {pleading := PleadingKind.crossComplaint} == true)

-- complaint, not on face but judicially noticeable (P01 P02): still does not appear on the face, so (b) applies
#guard (mayObjectByAnswer {pleading := PleadingKind.complaint, groundFromJudicialNotice := true} == true)

-- complaint, ground on face: not via (b) (P02): (b) only where ground does not appear on face
#guard (mayObjectByAnswer {pleading := PleadingKind.complaint, groundOnFace := true} == false)

-- objection to an answer by answer (P02): (b) covers only complaints and cross-complaints
#guard (mayObjectByAnswer {pleading := PleadingKind.answer} == false)

-- demur and answer together: complaint (P03): (c)
#guard (mayDemurAndAnswerTogether {pleading := PleadingKind.complaint} == true)

-- demur and answer together: cross-complaint (P03): (c)
#guard (mayDemurAndAnswerTogether {pleading := PleadingKind.crossComplaint} == true)

-- demur and answer together: complaint with ground on face (P03): (c) not conditioned on where ground appears
#guard (mayDemurAndAnswerTogether {pleading := PleadingKind.complaint, groundOnFace := true} == true)

-- demur and answer together: answer (P03): (c) only covers objections to complaint or cross-complaint
#guard (mayDemurAndAnswerTogether {pleading := PleadingKind.answer} == false)

end CaliforniaLaw.CCP.S430_30
