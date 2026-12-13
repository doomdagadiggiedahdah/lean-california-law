/-!
# Code of Civil Procedure § 428.70

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** (a) As used in this section:

**P02** (1) “Third-party plaintiff” means a person against whom a cause of action has been asserted in a complaint or cross-complaint, who claims the right to recover all or part of any amounts for which he may be held liable on such cause of action from a third person, and who files a cross-complaint stating such claim as a cause of action against the third person.

**P03** (2) “Third-party defendant” means the person who is alleged in a cross-complaint filed by a third-party plaintiff to be liable to the
third-party plaintiff if the third-party plaintiff is held liable on the claim against him.

**P04** (b) In addition to the other rights and duties a third-party defendant has under this article, he may, at the time he files his answer to the cross-complaint, file as a separate document a special answer alleging against the person who asserted the cause of action against the third-party plaintiff any defenses which the third-party plaintiff has to such cause of action.

**P05** The special answer shall be served on the third-party plaintiff and on the person who asserted the cause of action against the third-party plaintiff.
-/

/-!
## Choices made where the text is open

- "At the time he files his answer" is read as requiring the special answer to be filed with the answer, though as a separate document.
- The text says the third-party defendant "may" file; I treat a special answer as permitted only when all five header facts hold, and treat the section as saying nothing when one fails.
- The time limit for serving the special answer is not stated, so none is modelled.
-/

/-!
## Points a checker marked as unclear or missing

- the three P02 elements (being sued, claiming recovery over, filing a cross-complaint) are collapsed into one Bool, crossComplaintFiledByThirdPartyPlaintiff. A cross-complaint by someone who was not themselves sued cannot be distinguished, except through how the caller sets that field.
-/

namespace CaliforniaLaw.CCP.S428_70

/-- Facts about a person who may file a special answer (P02-P05). -/
structure Case where
  /-- The person was sued by a cause of action in a complaint or cross-complaint, and filed a cross-complaint against this person claiming the right to recover amounts for which that person may be liable (P02, P03). -/
  crossComplaintFiledByThirdPartyPlaintiff : Bool := true
  /-- The person is alleged in that cross-complaint to be liable to the third-party plaintiff if the latter is held liable (P03). -/
  allegedLiableInCrossComplaint : Bool := true
  /-- The special answer is filed at the same time as the answer to the cross-complaint (P04). -/
  filedWithAnswerToCrossComplaint : Bool := true
  /-- The special answer is a separate document (P04). -/
  filedAsSeparateDocument : Bool := true
  /-- The special answer alleges defenses the third-party plaintiff has to the original cause of action (P04). -/
  allegesThirdPartyPlaintiffsDefenses : Bool := true
  deriving DecidableEq, Repr

/-- Whether the special answer is permitted under subdivision (b): 1 if permitted, 0 if not (P04).
Does not cover the merits of any defense or other rights under the article. -/
/- P02/P03: a "third-party defendant" is the person alleged in a cross-complaint filed by a third-party
plaintiff to be liable to the third-party plaintiff if the latter is held liable.
P04: "he may, at the time he files his answer to the cross-complaint, file as a separate document a special
answer alleging against the person who asserted the cause of action against the third-party plaintiff any
defenses which the third-party plaintiff has to such cause of action." -/
def specialAnswerAllowed (c : Case) : Nat :=
  if c.crossComplaintFiledByThirdPartyPlaintiff && c.allegedLiableInCrossComplaint
      && c.filedWithAnswerToCrossComplaint && c.filedAsSeparateDocument
      && c.allegesThirdPartyPlaintiffsDefenses then 1 else 0

/-- Number of different persons on whom a permitted special answer must be served (P05): the
third-party plaintiff and the person who asserted the original cause of action (2), or 0 if no
special answer is permitted. -/
/- P05: "The special answer shall be served on the third-party plaintiff and on the person who asserted the
cause of action against the third-party plaintiff." -/
def specialAnswerServiceCount (c : Case) : Nat :=
  if specialAnswerAllowed c == 1 then 2 else 0

#guard specialAnswerAllowed {} == 1
#guard specialAnswerAllowed { crossComplaintFiledByThirdPartyPlaintiff := false } == 0
#guard specialAnswerAllowed { allegedLiableInCrossComplaint := false } == 0
#guard specialAnswerAllowed { filedWithAnswerToCrossComplaint := false } == 0
#guard specialAnswerAllowed { filedAsSeparateDocument := false } == 0
#guard specialAnswerAllowed { allegesThirdPartyPlaintiffsDefenses := false } == 0
#guard specialAnswerServiceCount {} == 2
#guard specialAnswerServiceCount { filedAsSeparateDocument := false } == 0
#guard specialAnswerServiceCount { allegedLiableInCrossComplaint := false } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P02 P03 P04): third-party defendant files separate special answer with answer
#guard (specialAnswerAllowed {} == 1)

-- no cross-complaint by third-party plaintiff (P02 P04): not a third-party defendant
#guard (specialAnswerAllowed {crossComplaintFiledByThirdPartyPlaintiff := false} == 0)

-- not alleged liable (P03 P04): not a third-party defendant
#guard (specialAnswerAllowed {allegedLiableInCrossComplaint := false} == 0)

-- not filed with answer (P04): must be at the time he files his answer
#guard (specialAnswerAllowed {filedWithAnswerToCrossComplaint := false} == 0)

-- not a separate document (P04): must be a separate document
#guard (specialAnswerAllowed {filedAsSeparateDocument := false} == 0)

-- does not allege third-party plaintiff's defenses (P04): special answer alleges those defenses
#guard (specialAnswerAllowed {allegesThirdPartyPlaintiffsDefenses := false} == 0)

-- two defects (P04): both requirements missing
#guard (specialAnswerAllowed {filedWithAnswerToCrossComplaint := false, filedAsSeparateDocument := false} == 0)

-- explicit all true (P02 P03 P04): all met
#guard (specialAnswerAllowed {crossComplaintFiledByThirdPartyPlaintiff := true, allegedLiableInCrossComplaint := true, filedWithAnswerToCrossComplaint := true, filedAsSeparateDocument := true, allegesThirdPartyPlaintiffsDefenses := true} == 1)

-- service count when permitted (P05): third-party plaintiff and original claimant
#guard (specialAnswerServiceCount {} == 2)

-- service count, not separate (P04 P05): no permitted special answer
#guard (specialAnswerServiceCount {filedAsSeparateDocument := false} == 0)

-- service count, not third-party defendant (P03 P05): no permitted special answer
#guard (specialAnswerServiceCount {allegedLiableInCrossComplaint := false} == 0)

-- service count, late filing (P04 P05): no permitted special answer
#guard (specialAnswerServiceCount {filedWithAnswerToCrossComplaint := false} == 0)

-- service count, no cross-complaint (P02 P05): no permitted special answer
#guard (specialAnswerServiceCount {crossComplaintFiledByThirdPartyPlaintiff := false} == 0)

end CaliforniaLaw.CCP.S428_70
