/-!
# Labor Code § 1160.5

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Whenever it is charged that any person has engaged in an unfair labor practice within the meaning of paragraph (4) of subdivision (d) of Section 1154, the board is empowered and directed to hear and determine the dispute out of which such unfair labor practice shall have arisen, unless within 10 days after notice that such charge has been filed, the parties to such dispute submit to the board satisfactory evidence that they have adjusted, or agreed upon methods for the voluntary adjustment of the dispute.

**P02** Upon compliance by the parties to the dispute with the decision of the board or upon such voluntary adjustment of the dispute, such charge shall be dismissed.
-/

/-!
## Choices made where the text is open

- Does "within 10 days after notice" include the tenth day? I counted day 10 as in time and day 11 as late.
- Who decides that evidence is "satisfactory"? The text does not say (presumably the board); I used the evidenceSatisfactory fact.
- Does the dismissal in P02 apply only to charges under Section 1154(d)(4) ("such charge")? I followed the list of facts and did not check that.
- Does "such voluntary adjustment" in P02 mean only the adjustment shown to the board within 10 days, or any voluntary adjustment at any time? I used any (the voluntarilyAdjusted fact).
- The exact in-force date of this section is not in the files.
- Whether the charge must be dismissed under P02 when the charge is not a Section 1154(d)(4) charge is not addressed; left out.
-/

/-!
## Points a checker marked as unclear or missing

- The code counts day 10 as 'within 10 days', which is a fair reading.
-/

namespace CaliforniaLaw.LAB.S1160_5

/-- Facts about an unfair labor practice charge (LAB 1160.5). -/
structure Case where
  /-- The charge is of an unfair labor practice within paragraph (4) of subdivision (d) of Section 1154 (P01). -/
  chargeIsSection1154d4 : Bool := true
  /-- Days after notice that the charge was filed by which the parties submitted evidence to the board; none if never submitted (P01). -/
  daysFromNoticeToEvidence : Option Nat := none
  /-- The board found the submitted evidence satisfactory that the parties adjusted the dispute, or agreed upon methods for voluntary adjustment of it (P01). -/
  evidenceSatisfactory : Bool := false
  /-- The parties have complied with the board's decision (P02). -/
  compliedWithBoardDecision : Bool := false
  /-- The dispute has been voluntarily adjusted (P02). -/
  voluntarilyAdjusted : Bool := false
  deriving DecidableEq, Repr

/-
"... the board is empowered and directed to hear and determine the dispute ..., unless within 10 days
after notice that such charge has been filed, the parties to such dispute submit to the board
satisfactory evidence that they have adjusted, or agreed upon methods for the voluntary adjustment
of the dispute."
Reading: "within 10 days" includes day 10 (days <= 10). Listed in the open points above.
-/
/-- True if the board is empowered and directed to hear and determine the dispute: the charge is a Section 1154(d)(4) charge and the parties did not, within 10 days after notice, submit satisfactory evidence of adjustment or agreed methods (P01). Does NOT cover the outcome of the hearing. -/
def boardMustHear (c : Case) : Bool :=
  let submittedInTime :=
    match c.daysFromNoticeToEvidence with
    | some d => decide (d ≤ 10) && c.evidenceSatisfactory
    | none => false
  c.chargeIsSection1154d4 && !submittedInTime

/-
"Upon compliance by the parties to the dispute with the decision of the board or upon such voluntary
adjustment of the dispute, such charge shall be dismissed."
-/
/-- True if the charge must be dismissed: the parties complied with the board's decision or the dispute was voluntarily adjusted (P02). -/
def chargeMustBeDismissed (c : Case) : Bool :=
  c.compliedWithBoardDecision || c.voluntarilyAdjusted

#guard boardMustHear {}
#guard !boardMustHear { daysFromNoticeToEvidence := some 10, evidenceSatisfactory := true }
#guard !boardMustHear { daysFromNoticeToEvidence := some 0, evidenceSatisfactory := true }
#guard boardMustHear { daysFromNoticeToEvidence := some 11, evidenceSatisfactory := true }
#guard boardMustHear { daysFromNoticeToEvidence := some 9, evidenceSatisfactory := false }
#guard boardMustHear { daysFromNoticeToEvidence := none, evidenceSatisfactory := true }
#guard !boardMustHear { chargeIsSection1154d4 := false }
#guard chargeMustBeDismissed { compliedWithBoardDecision := true }
#guard chargeMustBeDismissed { voluntarilyAdjusted := true }
#guard !chargeMustBeDismissed {}

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no evidence submitted (P01): no adjustment shown, board must hear
#guard (boardMustHear {} == true)

-- satisfactory evidence day 9 (P01): within 10 days
#guard (boardMustHear {daysFromNoticeToEvidence := some 9, evidenceSatisfactory := true} == false)

-- satisfactory evidence day 10 (P01): day 10 is within 10 days
#guard (boardMustHear {daysFromNoticeToEvidence := some 10, evidenceSatisfactory := true} == false)

-- satisfactory evidence day 11 (P01): too late
#guard (boardMustHear {daysFromNoticeToEvidence := some 11, evidenceSatisfactory := true} == true)

-- satisfactory evidence day 0 (P01): within 10 days
#guard (boardMustHear {daysFromNoticeToEvidence := some 0, evidenceSatisfactory := true} == false)

-- unsatisfactory evidence day 5 (P01): evidence must be satisfactory
#guard (boardMustHear {daysFromNoticeToEvidence := some 5, evidenceSatisfactory := false} == true)

-- unsatisfactory evidence day 10 (P01): evidence must be satisfactory
#guard (boardMustHear {daysFromNoticeToEvidence := some 10, evidenceSatisfactory := false} == true)

-- not a 1154(d)(4) charge (P01): power covers only 1154(d)(4) charges
#guard (boardMustHear {chargeIsSection1154d4 := false} == false)

-- not 1154(d)(4), late evidence (P01): power covers only 1154(d)(4) charges
#guard (boardMustHear {chargeIsSection1154d4 := false, daysFromNoticeToEvidence := some 20, evidenceSatisfactory := true} == false)

-- complied with decision (P02): compliance with decision
#guard (chargeMustBeDismissed {compliedWithBoardDecision := true} == true)

-- voluntarily adjusted (P02): voluntary adjustment
#guard (chargeMustBeDismissed {voluntarilyAdjusted := true} == true)

-- both complied and adjusted (P02): either suffices
#guard (chargeMustBeDismissed {compliedWithBoardDecision := true, voluntarilyAdjusted := true} == true)

-- neither (P02): no ground for dismissal
#guard (chargeMustBeDismissed {} == false)

end CaliforniaLaw.LAB.S1160_5
