/-!
# Code of Civil Procedure § 482.040

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The facts stated in each affidavit filed pursuant to this title shall be set forth with particularity.

**P02** Except where matters are specifically permitted by this title to be shown by information and belief, each affidavit shall show affirmatively that the affiant, if sworn as a witness, can testify competently to the facts stated therein.

**P03** As to matters shown by information and belief, the affidavit shall state the facts on which the affiant’s belief is based, showing the nature of his information and the reliability of his informant.

**P04** The affiant may be any person, whether or not a party to the action, who has knowledge of the facts.

**P05** A verified complaint that satisfies the
requirements of this section may be used in lieu of or in addition to an affidavit.
-/

/-!
## Choices made where the text is open

- P04 ("may be any person ... who has knowledge of the facts"): I read it as a requirement that the affiant has knowledge. This sits awkwardly with information-and-belief matters where the affiant lacks direct knowledge. Confirm.
- P02 "except where matters are specifically permitted ... by information and belief": I read it as excusing only the competence showing, not particularity or the P03 basis statement.
- If a matter is shown on information and belief but is not one the title permits, I still require the P03 basis statement and also the competence showing.
- P05 says a verified complaint "that satisfies the requirements of this section" may be used; I apply the same tests and do not model the "in lieu of or in addition to" choice.
- Header note: the section's in-force date is only known to be between 1974-01-01 and 1976-01-01; no effect on the rule.
- Matter permitted on information and belief but shown on personal knowledge without showing competence: whether the P02 exception still excuses the competence showing.
- Matter shown on information and belief though not permitted by the title to be so shown: whether stating the basis and reliability can cure it, and whether such a showing can count as competence.
- Whether an affiant who swears only on information and belief must still have "knowledge of the facts" under P04.
-/

/-!
## Points a checker marked as unclear or missing

- P04 ('may be any person ... who has knowledge of the facts') is permissive wording, but the code treats it as a requirement, so an affiant who swears only to permitted information-and-belief matters (with basis stated) but lacks personal knowledge fails. This is arguable either way.
- A verified complaint is treated exactly like an affidavit (P05 'that satisfies the requirements of this section'); this matches the words.
-/

namespace CaliforniaLaw.CCP.S482_040

/-- Facts about one affidavit or verified complaint (CCP 482.040). -/
structure Case where
  /-- P05: the document is a verified complaint rather than an affidavit. -/
  isVerifiedComplaint : Bool := false
  /-- P01: facts are stated with particularity. -/
  factsWithParticularity : Bool := true
  /-- P02: the matter is one this title specifically permits to be shown by information and belief. -/
  matterPermittedOnInformationAndBelief : Bool := false
  /-- P02: the affidavit shows affirmatively that the affiant, if sworn as a witness, can testify competently to the facts. -/
  showsCompetentToTestify : Bool := true
  /-- P03: the facts are shown by information and belief. -/
  shownOnInformationAndBelief : Bool := false
  /-- P03: for information-and-belief matters, the affidavit states the facts on which the belief is based, showing the nature of the information and the informant's reliability. -/
  statesBasisAndReliability : Bool := false
  /-- P04: the affiant has knowledge of the facts (any person, party or not). -/
  affiantHasKnowledge : Bool := true
  deriving DecidableEq, Repr

/-- True if the document satisfies this section's requirements. Does not cover other filing requirements. -/
-- P01 "The facts stated in each affidavit ... shall be set forth with particularity."
-- P02 "Except where matters are specifically permitted by this title to be shown by information
--     and belief, each affidavit shall show affirmatively that the affiant ... can testify
--     competently" -> the "except" attaches to the competence requirement only.
-- P03 "As to matters shown by information and belief, the affidavit shall state the facts on
--     which the affiant's belief is based, showing the nature of his information and the
--     reliability of his informant."
-- P04 "The affiant may be any person ... who has knowledge of the facts." (read as a requirement)
-- P05 a verified complaint must meet the same requirements, so isVerifiedComplaint changes nothing.
def satisfiesSection (c : Case) : Bool :=
  c.factsWithParticularity
  && (c.matterPermittedOnInformationAndBelief || c.showsCompetentToTestify)
  && (!c.shownOnInformationAndBelief || c.statesBasisAndReliability)
  && c.affiantHasKnowledge

#guard satisfiesSection {} == true
#guard satisfiesSection { isVerifiedComplaint := true } == true
#guard satisfiesSection { factsWithParticularity := false } == false
#guard satisfiesSection { showsCompetentToTestify := false } == false
#guard satisfiesSection { showsCompetentToTestify := false, matterPermittedOnInformationAndBelief := true } == true
#guard satisfiesSection { shownOnInformationAndBelief := true } == false
#guard satisfiesSection { shownOnInformationAndBelief := true, statesBasisAndReliability := true } == true
#guard satisfiesSection { affiantHasKnowledge := false } == false
#guard satisfiesSection { isVerifiedComplaint := true, factsWithParticularity := false } == false
#guard satisfiesSection { shownOnInformationAndBelief := true, matterPermittedOnInformationAndBelief := true, showsCompetentToTestify := false, statesBasisAndReliability := true } == true
#guard satisfiesSection { shownOnInformationAndBelief := true, matterPermittedOnInformationAndBelief := true, showsCompetentToTestify := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- affidavit, all requirements met (P01 P02 P04): particular, competence shown, knowledge
#guard (satisfiesSection {} == true)

-- no particularity (P01): P01
#guard (satisfiesSection {factsWithParticularity := false} == false)

-- competence not shown (P02): P02
#guard (satisfiesSection {showsCompetentToTestify := false} == false)

-- affiant lacks knowledge (P04): affiant must have knowledge
#guard (satisfiesSection {affiantHasKnowledge := false} == false)

-- permitted info and belief, basis stated, no competence (P02 P03): exception in P02; P03 met
#guard (satisfiesSection {matterPermittedOnInformationAndBelief := true, shownOnInformationAndBelief := true, statesBasisAndReliability := true, showsCompetentToTestify := false} == true)

-- permitted info and belief, basis stated, competence too (P02 P03): P03 met
#guard (satisfiesSection {matterPermittedOnInformationAndBelief := true, shownOnInformationAndBelief := true, statesBasisAndReliability := true, showsCompetentToTestify := true} == true)

-- permitted info and belief, no basis (P03): P03 not met
#guard (satisfiesSection {matterPermittedOnInformationAndBelief := true, shownOnInformationAndBelief := true, statesBasisAndReliability := false, showsCompetentToTestify := false} == false)

-- permitted info and belief, basis, no particularity (P01 P03): P01 always applies
#guard (satisfiesSection {matterPermittedOnInformationAndBelief := true, shownOnInformationAndBelief := true, statesBasisAndReliability := true, factsWithParticularity := false} == false)

-- verified complaint meeting requirements (P05): usable in lieu of affidavit
#guard (satisfiesSection {isVerifiedComplaint := true} == true)

-- verified complaint without particularity (P01 P05): must satisfy section requirements
#guard (satisfiesSection {isVerifiedComplaint := true, factsWithParticularity := false} == false)

-- verified complaint without competence (P02 P05): must satisfy section requirements
#guard (satisfiesSection {isVerifiedComplaint := true, showsCompetentToTestify := false} == false)

-- verified complaint on permitted information and belief with basis (P03 P05): P03 met
#guard (satisfiesSection {isVerifiedComplaint := true, matterPermittedOnInformationAndBelief := true, shownOnInformationAndBelief := true, statesBasisAndReliability := true, showsCompetentToTestify := false} == true)

end CaliforniaLaw.CCP.S482_040
