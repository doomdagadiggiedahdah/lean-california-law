/-!
# Code of Civil Procedure § 403

Status: **passed**

## The law

Stats. 2002, Ch. 784, Sec. 55 (SB 1316, 2001-02 session). In force from 2003-01-01.

**P01** A judge may, on motion, transfer an action or actions from another court to that judge’s court for coordination with an action involving a common question of fact or law within the meaning of Section 404.

**P02** The motion shall be supported by a declaration stating facts showing that the actions meet the standards specified in Section 404.1, are not complex as defined by the Judicial Council and that the moving party has made a good faith effort to obtain agreement to the transfer from all parties to each action.

**P03** Notice of the motion shall be served on all parties to
each action and on each court in which an action is pending.

**P04** Any party to that action may file papers opposing the motion within the time permitted by rule of the Judicial Council.

**P05** The court to which a case is transferred may order the cases consolidated for trial pursuant to Section 1048 without any further motion or hearing.

**P06** The Judicial Council may adopt rules to implement this section, including rules prescribing procedures for preventing duplicative or conflicting transfer orders issued by different courts.
-/

/-!
## Choices made where the text is open

- "Not complex as defined by the Judicial Council" depends on rules outside this section. I take the declaration fact as given.
- Whether "good faith effort" is met is for the court. I take the declaration fact as given.
- The header has no fact for whether the judge granted the motion. mayConsolidateWithoutFurtherMotion is true whenever transferred is true, whether or not motionRequirementsMet held.
- "all parties to each action" is read as every party in every action, as one yes/no fact.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says a judge 'may' transfer. motionRequirementsMet treats the P01-P03 prerequisites as necessary conditions and leaves the judge's discretion and any opposition (P04) out of the model. That is fair.
- P05 consolidation is modeled as available once the actions are transferred. That matches 'the court to which a case is transferred may order the cases consolidated'.
-/

namespace CaliforniaLaw.CCP.S403

/-- Facts about a motion to transfer an action to a judge's court for coordination. -/
structure Case where
  /-- The actions involve a common question of fact or law within the meaning of Section 404 (P01). -/
  commonQuestion : Bool := false
  /-- A supporting declaration was filed (P02). -/
  declarationFiled : Bool := false
  /-- The declaration shows the actions meet the standards of Section 404.1 (P02). -/
  declarationShowsSection4041Standards : Bool := false
  /-- The declaration shows the actions are not complex as defined by the Judicial Council (P02). -/
  declarationShowsNotComplex : Bool := false
  /-- The declaration shows the moving party made a good faith effort to obtain agreement from all parties to each action (P02). -/
  declarationShowsGoodFaithEffort : Bool := false
  /-- Notice of the motion was served on all parties to each action (P03). -/
  noticeServedOnParties : Bool := false
  /-- Notice of the motion was served on each court in which an action is pending (P03). -/
  noticeServedOnCourts : Bool := false
  /-- The actions have been transferred to the court (P05). -/
  transferred : Bool := false
  deriving DecidableEq, Repr

/-- True when the motion meets this section's requirements for a judge to be able to grant transfer (P01-P03):
common question, a declaration with all three showings, and notice to all parties and courts.
Does NOT cover whether the judge actually grants it or opposition (P04). -/
/- "A judge may, on motion, transfer an action ... involving a common question of fact or law";
   "The motion shall be supported by a declaration stating facts showing that the actions meet the standards
   specified in Section 404.1, are not complex ... and that the moving party has made a good faith effort";
   "Notice of the motion shall be served on all parties to each action and on each court in which an action is pending." -/
def motionRequirementsMet (c : Case) : Bool :=
  c.commonQuestion && c.declarationFiled
  && c.declarationShowsSection4041Standards && c.declarationShowsNotComplex && c.declarationShowsGoodFaithEffort
  && c.noticeServedOnParties && c.noticeServedOnCourts

/-- True when the receiving court may order the cases consolidated for trial under Section 1048 without further motion or hearing (P05). -/
/- "The court to which a case is transferred may order the cases consolidated for trial pursuant to Section 1048
   without any further motion or hearing." Read as: true once the actions have been transferred. -/
def mayConsolidateWithoutFurtherMotion (c : Case) : Bool :=
  c.transferred

def goodMotion : Case :=
  { commonQuestion := true, declarationFiled := true, declarationShowsSection4041Standards := true,
    declarationShowsNotComplex := true, declarationShowsGoodFaithEffort := true,
    noticeServedOnParties := true, noticeServedOnCourts := true }

#guard motionRequirementsMet {} == false
#guard motionRequirementsMet goodMotion == true
#guard motionRequirementsMet { goodMotion with commonQuestion := false } == false
#guard motionRequirementsMet { goodMotion with declarationFiled := false } == false
#guard motionRequirementsMet { goodMotion with declarationShowsSection4041Standards := false } == false
#guard motionRequirementsMet { goodMotion with declarationShowsNotComplex := false } == false
#guard motionRequirementsMet { goodMotion with declarationShowsGoodFaithEffort := false } == false
#guard motionRequirementsMet { goodMotion with noticeServedOnParties := false } == false
#guard motionRequirementsMet { goodMotion with noticeServedOnCourts := false } == false
#guard mayConsolidateWithoutFurtherMotion {} == false
#guard mayConsolidateWithoutFurtherMotion { transferred := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all requirements met (P01 P02 P03): every element present
#guard (motionRequirementsMet {commonQuestion := true, declarationFiled := true, declarationShowsSection4041Standards := true, declarationShowsNotComplex := true, declarationShowsGoodFaithEffort := true, noticeServedOnParties := true, noticeServedOnCourts := true} == true)

-- no common question (P01): needs common question
#guard (motionRequirementsMet {commonQuestion := false, declarationFiled := true, declarationShowsSection4041Standards := true, declarationShowsNotComplex := true, declarationShowsGoodFaithEffort := true, noticeServedOnParties := true, noticeServedOnCourts := true} == false)

-- no declaration (P02): motion shall be supported by a declaration
#guard (motionRequirementsMet {commonQuestion := true, declarationFiled := false, declarationShowsSection4041Standards := true, declarationShowsNotComplex := true, declarationShowsGoodFaithEffort := true, noticeServedOnParties := true, noticeServedOnCourts := true} == false)

-- no 404.1 showing (P02): must show 404.1 standards
#guard (motionRequirementsMet {commonQuestion := true, declarationFiled := true, declarationShowsSection4041Standards := false, declarationShowsNotComplex := true, declarationShowsGoodFaithEffort := true, noticeServedOnParties := true, noticeServedOnCourts := true} == false)

-- no not-complex showing (P02): must show not complex
#guard (motionRequirementsMet {commonQuestion := true, declarationFiled := true, declarationShowsSection4041Standards := true, declarationShowsNotComplex := false, declarationShowsGoodFaithEffort := true, noticeServedOnParties := true, noticeServedOnCourts := true} == false)

-- no good faith showing (P02): must show good faith effort
#guard (motionRequirementsMet {commonQuestion := true, declarationFiled := true, declarationShowsSection4041Standards := true, declarationShowsNotComplex := true, declarationShowsGoodFaithEffort := false, noticeServedOnParties := true, noticeServedOnCourts := true} == false)

-- no notice to parties (P03): notice to all parties
#guard (motionRequirementsMet {commonQuestion := true, declarationFiled := true, declarationShowsSection4041Standards := true, declarationShowsNotComplex := true, declarationShowsGoodFaithEffort := true, noticeServedOnParties := false, noticeServedOnCourts := true} == false)

-- no notice to courts (P03): notice to each court
#guard (motionRequirementsMet {commonQuestion := true, declarationFiled := true, declarationShowsSection4041Standards := true, declarationShowsNotComplex := true, declarationShowsGoodFaithEffort := true, noticeServedOnParties := true, noticeServedOnCourts := false} == false)

-- all met plus transferred (P01 P02 P03): transfer status does not affect requirements
#guard (motionRequirementsMet {commonQuestion := true, declarationFiled := true, declarationShowsSection4041Standards := true, declarationShowsNotComplex := true, declarationShowsGoodFaithEffort := true, noticeServedOnParties := true, noticeServedOnCourts := true, transferred := true} == true)

-- all defaults motion (P01): nothing present
#guard (motionRequirementsMet {} == false)

-- transferred may consolidate (P05): transferee court may consolidate without further motion
#guard (mayConsolidateWithoutFurtherMotion {transferred := true} == true)

-- not transferred (P05): only the court to which a case is transferred
#guard (mayConsolidateWithoutFurtherMotion {transferred := false, commonQuestion := true, declarationFiled := true, declarationShowsSection4041Standards := true, declarationShowsNotComplex := true, declarationShowsGoodFaithEffort := true, noticeServedOnParties := true, noticeServedOnCourts := true} == false)

-- transferred with all requirements (P05): transferred
#guard (mayConsolidateWithoutFurtherMotion {transferred := true, commonQuestion := true, declarationFiled := true, declarationShowsSection4041Standards := true, declarationShowsNotComplex := true, declarationShowsGoodFaithEffort := true, noticeServedOnParties := true, noticeServedOnCourts := true} == true)

-- defaults consolidation (P05): not transferred
#guard (mayConsolidateWithoutFurtherMotion {} == false)

end CaliforniaLaw.CCP.S403
