/-!
# Code of Civil Procedure § 461

Status: **passed**

## The law

Stats. 1972, Ch. 594. In force from between 1972-01-01 and 1974-01-01 (exact day not in files).

**P01** In any action within Section 460 or 460.5, the defendant may, in his answer, allege both the truth of the matter charged as defamatory, and any mitigating circumstances, to reduce the amount of damages.

**P02** Whether he proves the justification or not, he may give in evidence the mitigating circumstances.
-/

/-!
## Choices made where the text is open

- P02 "he may give in evidence the mitigating circumstances": does this require that mitigation was alleged in the answer (P01)? I read "the mitigating circumstances" as those alleged, so yes. If evidence is allowed without pleading, mayGiveMitigationEvidence should drop the answerAllegesMitigation condition.
- P01 is a permission ("may"); I did not require that the answer actually alleges truth for the mitigation allegation to be allowed.
- Whether mitigation evidence is admitted still depends on ordinary evidence rules; not modelled.
- Mitigation evidence when the answer did not allege mitigating circumstances: whether "the mitigating circumstances" in P02 means only those alleged in the answer.
-/

/-!
## Points a checker marked as unclear or missing

- mayGiveMitigationEvidence requires that the answer alleged mitigation. The code reads P02's 'the mitigating circumstances' as referring back to those pleaded under P01. That is a fair reading of the definite article. Whether justification was proved is correctly irrelevant (P02).
-/

namespace CaliforniaLaw.CCP.S461

/-- Facts about a defamation action and the defendant's answer. -/
structure Case where
  /-- P01: the action is within Section 460 or 460.5. -/
  actionWithinSection460Or4605 : Bool := true
  /-- P01: the defendant's answer alleges mitigating circumstances. -/
  answerAllegesMitigation : Bool := false
  /-- P01: the defendant's answer alleges the truth of the matter charged as defamatory. -/
  answerAllegesTruth : Bool := false
  /-- P02: the defendant proves the justification (truth). -/
  justificationProved : Bool := false
  deriving DecidableEq, Repr

/-- True if the defendant may give mitigating circumstances in evidence to reduce damages (P01-P02), whether or not justification is proved. Does NOT cover the amount of damages. -/
-- "Whether he proves the justification or not, he may give in evidence the mitigating circumstances."
-- Reading: "the mitigating circumstances" are those alleged in the answer under P01, so the action must be
-- within 460/460.5 and the answer must allege mitigation. Truth alleged or proved is irrelevant.
def mayGiveMitigationEvidence (c : Case) : Bool :=
  c.actionWithinSection460Or4605 && c.answerAllegesMitigation

/-- True if the defendant may, in the answer, allege both the truth and the mitigating circumstances (P01). -/
-- "In any action within Section 460 or 460.5, the defendant may, in his answer, allege both the truth of
-- the matter charged as defamatory, and any mitigating circumstances, to reduce the amount of damages."
-- Reading: a permission that depends only on the action being within 460/460.5.
def mayAllegeTruthAndMitigation (c : Case) : Bool := c.actionWithinSection460Or4605

#guard mayGiveMitigationEvidence {} == false
#guard mayGiveMitigationEvidence { answerAllegesMitigation := true } == true
#guard mayGiveMitigationEvidence { answerAllegesMitigation := true, justificationProved := true } == true
#guard mayGiveMitigationEvidence { answerAllegesMitigation := true, answerAllegesTruth := true, justificationProved := false } == true
#guard mayGiveMitigationEvidence { answerAllegesMitigation := true, actionWithinSection460Or4605 := false } == false
#guard mayGiveMitigationEvidence { justificationProved := true } == false
#guard mayAllegeTruthAndMitigation {} == true
#guard mayAllegeTruthAndMitigation { actionWithinSection460Or4605 := false } == false
#guard mayAllegeTruthAndMitigation { answerAllegesTruth := true, answerAllegesMitigation := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- may allege truth and mitigation (P01): in any action within 460 or 460.5
#guard (mayAllegeTruthAndMitigation {} == true)

-- may allege, action outside 460 (P01): section only covers actions within 460 or 460.5
#guard (mayAllegeTruthAndMitigation {actionWithinSection460Or4605 := false} == false)

-- may allege, both alleged (P01): permission
#guard (mayAllegeTruthAndMitigation {answerAllegesTruth := true, answerAllegesMitigation := true} == true)

-- may allege, justification proved (P01): permission does not depend on proof
#guard (mayAllegeTruthAndMitigation {justificationProved := true} == true)

-- may allege, only truth alleged (P01): permission to allege both
#guard (mayAllegeTruthAndMitigation {answerAllegesTruth := true} == true)

-- may allege outside 460, flags set (P01): out of scope
#guard (mayAllegeTruthAndMitigation {actionWithinSection460Or4605 := false, answerAllegesTruth := true, answerAllegesMitigation := true} == false)

-- mitigation evidence, justification not proved (P01 P02): whether he proves justification or not
#guard (mayGiveMitigationEvidence {answerAllegesMitigation := true} == true)

-- mitigation evidence, justification proved (P01 P02): whether he proves justification or not
#guard (mayGiveMitigationEvidence {answerAllegesMitigation := true, justificationProved := true} == true)

-- both alleged, not proved (P01 P02): failure to prove justification does not bar mitigation evidence
#guard (mayGiveMitigationEvidence {answerAllegesMitigation := true, answerAllegesTruth := true} == true)

-- both alleged, proved (P01 P02): either way
#guard (mayGiveMitigationEvidence {answerAllegesMitigation := true, answerAllegesTruth := true, justificationProved := true} == true)

-- mitigation evidence outside 460 (P01 P02): out of scope
#guard (mayGiveMitigationEvidence {actionWithinSection460Or4605 := false, answerAllegesMitigation := true} == false)

-- mitigation evidence outside 460, all alleged and proved (P01 P02): out of scope
#guard (mayGiveMitigationEvidence {actionWithinSection460Or4605 := false, answerAllegesMitigation := true, answerAllegesTruth := true, justificationProved := true} == false)

end CaliforniaLaw.CCP.S461
