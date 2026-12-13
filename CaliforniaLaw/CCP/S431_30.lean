/-!
# Code of Civil Procedure § 431.30

Status: **passed**

## The law

Stats. 2003, Ch. 149, Sec. 8 (SB 79, 2003-04 session). In force from 2004-01-01.

**P01** (a) As used in this section:

**P02** (1) “Complaint” includes a cross-complaint.

**P03** (2) “Defendant” includes a person filing an answer to a cross-complaint.

**P04** (b) The answer to a complaint shall contain:

**P05** (1) The general or specific denial of the material allegations of the complaint
controverted by the defendant.

**P06** (2) A statement of any new matter constituting a defense.

**P07** (c) Affirmative relief may not be claimed in the answer.

**P08** (d) If the complaint is subject to Article 2 (commencing with Section 90) of Chapter 5.1 of Title 1 of Part 1 or is not verified, a general denial is sufficient but only puts in issue the material allegations of the complaint.

**P09** If the complaint is verified, unless the complaint is subject to Article 2 (commencing with Section 90) of Chapter 5.1 of Title 1 of Part 1, the denial of the allegations shall be made positively or according to the information and belief of the defendant.

**P10** However, if the cause of action is a claim assigned to a third party for collection and the complaint is verified, the denial of the allegations shall be made positively or according to the
information and belief of the defendant, even if the complaint is subject to Article 2 (commencing with Section 90) of Chapter 5.1 of Title 1 of Part 1.

**P11** (e) If the defendant has no information or belief upon the subject sufficient to enable him or her to answer an allegation of the complaint, he or she may so state in his or her answer and place his or her denial on that ground.

**P12** (f) The denials of the allegations controverted may be stated by reference to specific paragraphs or parts of the complaint; or by express admission of certain allegations of the complaint with a general denial of all of the allegations not so admitted; or by denial of certain allegations upon information and belief, or for lack of sufficient information or belief, with a general denial of all allegations not so denied or expressly admitted.

**P13** (g) The defenses shall be separately stated, and the several defenses shall refer to the causes of action which they are intended to answer, in a manner by which they may be intelligibly distinguished.
-/

/-!
## Choices made where the text is open

- For an unverified complaint that is assigned for collection, the rule says a general denial is sufficient (the "However" clause is tied to a verified complaint). Confirm.
- Whether a positive or information-and-belief denial is satisfied, and whether lack-of-information denials (P11) and the forms in P12 are used correctly, needs facts the header does not have.
-/

/-!
## Points a checker marked as unclear or missing

- the P04-P06 required contents (the denial and the statement of new matter), P11 (lack of information) and P12 (forms of denial) are not modelled. answerFormDefective covers only P07 and P13, and its doc says so.
-/

namespace CaliforniaLaw.CCP.S431_30

/-- Facts about a complaint (or cross-complaint) and the denial in the answer. -/
structure Case where
  /-- The complaint is subject to Article 2 (commencing with Section 90) of Chapter 5.1 of Title 1 of Part 1 (limited civil case procedure) (P08). -/
  subjectToArticle2 : Bool := false
  /-- The complaint is verified (P08-P10). -/
  verified : Bool := false
  /-- The cause of action is a claim assigned to a third party for collection (P10). -/
  assignedForCollection : Bool := false
  /-- The answer claims affirmative relief (P07). -/
  claimsAffirmativeRelief : Bool := false
  /-- Defenses are stated separately and refer to the causes of action they answer (P13). -/
  defensesSeparatelyStated : Bool := true
  deriving DecidableEq, Repr

/-- True if a general denial is sufficient (it then puts in issue only the material allegations): the complaint is subject to Article 2 or is not verified, unless it is verified and the claim is assigned to a third party for collection, in which case denial must be positive or on information and belief (P08-P10). False means a positive or information-and-belief denial is required. Does NOT cover denial for lack of information (P11). -/
-- (d) "If the complaint is subject to Article 2 ... or is not verified, a general denial is
-- sufficient ... If the complaint is verified, unless the complaint is subject to Article 2 ...,
-- the denial ... shall be made positively or according to the information and belief ...
-- However, if the cause of action is a claim assigned to a third party for collection and the
-- complaint is verified, the denial ... shall be made positively or according to the information
-- and belief of the defendant, even if the complaint is subject to Article 2".
-- Unverified complaint: general denial always sufficient. Verified: only if Article 2 and not
-- assigned for collection.
def generalDenialSufficient (c : Case) : Bool :=
  if c.verified then c.subjectToArticle2 && !c.assignedForCollection else true

/-- True if the answer is defective on the points in this section that the facts cover: it claims affirmative relief (P07) or its defenses are not separately stated (P13). Does NOT cover the denial form. -/
-- (c) "Affirmative relief may not be claimed in the answer."
-- (g) "The defenses shall be separately stated, and the several defenses shall refer to the
-- causes of action which they are intended to answer ..."
def answerFormDefective (c : Case) : Bool :=
  c.claimsAffirmativeRelief || !c.defensesSeparatelyStated

#guard generalDenialSufficient {} = true
#guard generalDenialSufficient { verified := true } = false
#guard generalDenialSufficient { verified := true, subjectToArticle2 := true } = true
#guard generalDenialSufficient { verified := true, subjectToArticle2 := true, assignedForCollection := true } = false
#guard generalDenialSufficient { verified := true, assignedForCollection := true } = false
#guard generalDenialSufficient { assignedForCollection := true } = true
#guard generalDenialSufficient { subjectToArticle2 := true } = true
#guard answerFormDefective {} = false
#guard answerFormDefective { claimsAffirmativeRelief := true } = true
#guard answerFormDefective { defensesSeparatelyStated := false } = true
#guard answerFormDefective { claimsAffirmativeRelief := true, defensesSeparatelyStated := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unverified complaint (P08): not verified: general denial sufficient
#guard (generalDenialSufficient {} == true)

-- unverified, assigned for collection (P08 P10): P10 needs the complaint to be verified
#guard (generalDenialSufficient {assignedForCollection := true} == true)

-- unverified, Article 2, assigned (P08 P10): not verified, so P10 does not apply
#guard (generalDenialSufficient {subjectToArticle2 := true, assignedForCollection := true} == true)

-- verified, not Article 2 (P09): verified complaint needs positive or information-and-belief denial
#guard (generalDenialSufficient {verified := true} == false)

-- verified, Article 2 (P08 P09): Article 2 complaint: general denial sufficient even if verified
#guard (generalDenialSufficient {verified := true, subjectToArticle2 := true} == true)

-- verified, Article 2, assigned for collection (P10): assigned claim, verified: positive denial even if Article 2
#guard (generalDenialSufficient {verified := true, subjectToArticle2 := true, assignedForCollection := true} == false)

-- verified, not Article 2, assigned (P09 P10): verified, not Article 2
#guard (generalDenialSufficient {verified := true, assignedForCollection := true} == false)

-- Article 2, unverified (P08): both grounds for general denial
#guard (generalDenialSufficient {subjectToArticle2 := true} == true)

-- relief does not change denial rule (P07 P08): denial form depends only on P08-P10
#guard (generalDenialSufficient {verified := true, subjectToArticle2 := true, claimsAffirmativeRelief := true} == true)

-- proper answer (P07 P13): no affirmative relief, defenses separately stated
#guard (answerFormDefective {} == false)

-- claims affirmative relief (P07): affirmative relief may not be claimed in the answer
#guard (answerFormDefective {claimsAffirmativeRelief := true} == true)

-- defenses not separately stated (P13): defenses shall be separately stated
#guard (answerFormDefective {defensesSeparatelyStated := false} == true)

-- both defects (P07 P13): both defects
#guard (answerFormDefective {claimsAffirmativeRelief := true, defensesSeparatelyStated := false} == true)

-- verified complaint, proper answer form (P07 P09 P13): form defect does not depend on verification
#guard (answerFormDefective {verified := true, assignedForCollection := true} == false)

end CaliforniaLaw.CCP.S431_30
