/-!
# Code of Civil Procedure § 438

Status: **passed**

## The law

Stats. 1994, Ch. 493, Sec. 2 (AB 651, 1993-94 session). In force from 1994-09-12.

**P01** (a) As used in this section:

**P02** (1) “Complaint” includes a cross-complaint.

**P03** (2) “Plaintiff” includes a cross-complainant.

**P04** (3) “Defendant” includes a cross-defendant.

**P05** (b) (1) A party may move for judgment on the pleadings.

**P06** (2) The court may upon its own motion grant a motion for judgment on the pleadings.

**P07** (c) (1) The motion provided for in this section may only be made on one of the following grounds:

**P08** (A) If the moving party is a plaintiff, that the complaint states facts sufficient to constitute a cause or causes of action against the defendant and the answer does not state facts sufficient to constitute a defense to the complaint.

**P09** (B) If the moving party is a defendant, that either of the following conditions exist:

**P10** (i) The court has no jurisdiction of the subject of the cause of action alleged in the complaint.

**P11** (ii) The
complaint does not state facts sufficient to constitute a cause of action against that defendant.

**P12** (2) The motion provided for in this section may be made as to either of the following:

**P13** (A) The entire complaint or cross-complaint or as to any of the causes of action stated therein.

**P14** (B) The entire answer or one or more of the affirmative defenses set forth in the answer.

**P15** (3) If the court on its own motion grants the motion for judgment on the pleadings, it shall be on one of the following bases:

**P16** (A) If the motion is granted in favor of the plaintiff, it shall be based on the grounds that the complaint states facts sufficient to constitute a cause or causes of action against the defendant and
the answer does not state facts sufficient to constitute a defense to the complaint.

**P17** (B) If the motion is granted in favor of the defendant, that either of the following conditions exist:

**P18** (i) The court has no jurisdiction of the subject of the cause of action alleged in the complaint.

**P19** (ii) The complaint does not state facts sufficient to constitute a cause of action against that defendant.

**P20** (d) The grounds for motion provided for in this section shall appear on the face of the challenged pleading or from any matter of which the court is required to take judicial notice.

**P21** Where the motion is based on a matter of which the court may take judicial notice pursuant to Section 452 or 453 of the Evidence Code, the matter shall be specified in the notice of
motion, or in the supporting points and authorities, except as the court may otherwise permit.

**P22** (e) No motion may be made pursuant to this section if a pretrial conference order has been entered pursuant to Section 575, or within 30 days of the date the action is initially set for trial, whichever is later, unless the court otherwise permits.

**P23** (f) The motion provided for in this section may be made only after one of the following conditions has occurred:

**P24** (1) If the moving party is a plaintiff, and the defendant has already filed his or her answer to the complaint and the time for the plaintiff to demur to the answer has expired.

**P25** (2) If the moving party is a defendant, and the defendant has already filed his or her answer to the complaint and the time for
the defendant to demur to the complaint has expired.

**P26** (g) The motion provided for in this section may be made even though either of the following conditions exist:

**P27** (1) The moving party has already demurred to the complaint or answer, as the case may be, on the same grounds as is the basis for the motion provided for in this section and the demurrer has been overruled, provided that there has been a material change in applicable case law or statute since the ruling on the demurrer.

**P28** (2) The moving party did not demur to the complaint or answer, as the case may be, on the same grounds as is the basis for the motion provided for in this section.

**P29** (h) (1) The motion provided for in this section may be granted with or without leave to file
an amended complaint or answer, as the case may be.

**P30** (2) Where a motion is granted pursuant to this section with leave to file an amended complaint or answer, as the case may be, then the court shall grant 30 days to the party against whom the motion was granted to file an amended complaint or answer, as the case may be.

**P31** (3) If the motion is granted with respect to the entire complaint or answer without leave to file an amended complaint or answer, as the case may be, then judgment shall be entered forthwith in accordance with the motion granting judgment to the moving party.

**P32** (4) If the motion is granted with leave to file an amended complaint or answer, as the case may be, then the following procedures shall be followed:

**P33** (A) If an amended complaint is
filed after the time to file an amended complaint has expired, then the court may strike the complaint pursuant to Section 436 and enter judgment in favor of that defendant against that plaintiff or a plaintiff.

**P34** (B) If an amended answer is filed after the time to file an amended answer has expired, then the court may strike the answer pursuant to Section 436 and proceed to enter judgment in favor of that plaintiff and against that defendant or a defendant.

**P35** (C) Except where subparagraphs (A) and (B) apply, if the motion is granted with respect to the entire complaint or answer with leave to file an amended complaint or answer, as the case may be, but an amended complaint or answer is not filed, then after the time to file an amended complaint or answer, as the case may be, has expired, judgment shall be entered forthwith in favor of the moving party.

**P36** (i) (1) Where a motion for judgment on the pleadings is granted with leave to amend, the court shall not enter a judgment in favor of a party until the following proceedings are had:

**P37** (A) If an amended pleading is filed and the moving party contends that pleading is filed after the time to file an amended pleading has expired or that the pleading is in violation of the court’s prior ruling on the motion, then that party shall move to strike the pleading and enter judgment in its favor.

**P38** (B) If no amended pleading is filed, then the party shall move for entry of judgment in its favor.

**P39** (2) All motions made pursuant to this subdivision shall be made pursuant to Section 1010.

**P40** (3) At the hearing on the motion provided for in this subdivision, the court shall determine whether to enter judgment in favor of a particular party.
-/

/-!
## Choices made where the text is open

- P22: "whichever is later" and "within 30 days of the date the action is initially set for trial" are unclear. I treated the motion as barred if a pretrial conference order has been entered OR the date is within 30 days of the initial trial setting, unless the court permits.
- P23-P25: the section says "the moving party", but I applied the answer-filed and demurrer-time-expired precondition to the court's own motion too. Should it?
- P20: I required the ground to appear on the face of the pleading or from noticeable matter in every case (the header flag). Confirm this is the intended reading.
- P29: whether leave to amend is granted is court discretion and is not modelled. amendDays only reports 30 once leave was granted.
- Header: no fact records whether the motion is for the entire pleading or only part (P12-P14), or the late-amendment consequences (P33-P35). I did not model them.
- P22 "whichever is later": if only one of (pretrial order entered) or (within 30 days of initial trial date) has occurred, it is unclear whether the bar already applies or only begins once the later of the two has occurred.
- Whether the timing bar (P22), answer/demurrer-time precondition (P23-P25) and demurrer rule (P27) apply when the court acts on its own motion (P06, P15).
- P27 when the moving party demurred on the same grounds and the demurrer was sustained (not overruled): the section does not say whether the motion may be made.
-/

/-!
## Points a checker marked as unclear or missing

- P23-P25 tie the timing precondition to 'the moving party'. The code also applies preconditionOk when the court acts on its own motion (P06/P15), which has no moving party.
- P26-P28 only say when the motion 'may be made even though' there was a prior demurrer. The code reads a prior overruled demurrer on the same grounds, with no material change in the law, as a bar. That is a fair inference but not explicit. A prior demurrer on the same grounds that was sustained is not addressed by the text.
- P21 contemplates motions based on matter the court may (not must) judicially notice under Evid. Code 452/453. noticeOk still requires groundOnFaceOrJudicialNotice, which is documented as covering only mandatory judicial notice (P20). The answer for a permissive-notice motion depends on how a user fills in that field.
- P22 when no pretrial order has been entered but the 30-day window has begun. The code bars the motion, which is a fair reading.
- P22 'whichever is later' is modelled as barring only when both the pretrial order has been entered and the date is within 30 days of trial. If no pretrial order is ever entered, the 30-day bar could be read to apply alone. The facts are booleans rather than dates, so the code picked a fair reading.
- The (e) timing bar, the (f) preconditions and the (d) face-of-pleading requirement are applied to the court's own motion as well. The text of (e)/(f) speaks of the motion being 'made', so this is arguable.
- P29-P40 (striking late amendments, judgment entry, and the motion procedure in (i)) are not modelled beyond the 30-day amendment period.
-/

namespace CaliforniaLaw.CCP.S438

/-- Which side the party making the motion is (P05, P08, P09). Cross-complainants count as plaintiffs and cross-defendants as defendants (P02-P04). -/
inductive Side where
  | plaintiff
  | defendant
  deriving DecidableEq, Repr

/-- Facts about one motion for judgment on the pleadings (CCP 438). -/
structure Case where
  /-- Side of the moving party (P08, P09, P23). If the court acts on its own motion, this is the side the judgment would favor (P15-P19). -/
  side : Side := Side.plaintiff
  /-- True if the court is acting on its own motion rather than a party's motion (P06, P15). -/
  courtOwnMotion : Bool := false
  /-- Plaintiff ground: the complaint states facts sufficient to constitute a cause of action against the defendant (P08). -/
  complaintStatesCause : Bool := false
  /-- Plaintiff ground: the answer does NOT state facts sufficient to constitute a defense (P08). True means the answer is insufficient. -/
  answerInsufficientDefense : Bool := false
  /-- Defendant ground: the court has no jurisdiction of the subject of the cause of action alleged (P10). -/
  noSubjectJurisdiction : Bool := false
  /-- Defendant ground: the complaint does not state facts sufficient to constitute a cause of action against that defendant (P11). -/
  complaintInsufficientCause : Bool := false
  /-- True if the ground appears on the face of the challenged pleading or from a matter the court must judicially notice (P20). -/
  groundOnFaceOrJudicialNotice : Bool := false
  /-- True if the motion rests on judicially noticeable matter (Evid. Code 452/453) and that matter was NOT specified in the notice of motion or points and authorities (P21). -/
  noticeMatterNotSpecified : Bool := false
  /-- True if the court permits the motion despite a failure to specify the noticed matter (P21 "except as the court may otherwise permit"). -/
  courtPermitsUnspecifiedNotice : Bool := false
  /-- True if a pretrial conference order has been entered under Section 575 (P22). -/
  pretrialOrderEntered : Bool := false
  /-- True if the date is within 30 days of the date the action was initially set for trial (P22). Whichever of this and the pretrial order bar is later controls. -/
  withinThirtyDaysOfInitialTrialSetting : Bool := false
  /-- True if the court otherwise permits a motion that P22 would bar (P22). -/
  courtPermitsLate : Bool := false
  /-- True if the defendant has already filed an answer to the complaint (P24, P25). -/
  answerFiled : Bool := false
  /-- True if the time for the moving party to demur (plaintiff to the answer, defendant to the complaint) has expired (P24, P25). -/
  demurTimeExpired : Bool := false
  /-- True if the moving party already demurred on the same grounds (P27). -/
  previouslyDemurredSameGrounds : Bool := false
  /-- True if that demurrer was overruled (P27). -/
  demurrerOverruled : Bool := false
  /-- True if there has been a material change in applicable case law or statute since the demurrer ruling (P27). -/
  materialChangeInLaw : Bool := false
  /-- True if the motion was granted with leave to amend (P29, P30). -/
  grantedWithLeave : Bool := false
  deriving DecidableEq, Repr

-- "(c)(1) The motion ... may only be made on one of the following grounds: (A) If the moving party is a
-- plaintiff, that the complaint states facts sufficient ... and the answer does not state facts sufficient
-- to constitute a defense ... (B) If the moving party is a defendant, that either of the following
-- conditions exist: (i) no jurisdiction (ii) complaint does not state facts sufficient."
-- Plaintiff needs both parts ("and"); defendant needs either ("either"). Same for the court's own motion
-- by the side the judgment favors (P15-P19).
def groundsOk (c : Case) : Bool :=
  match c.side with
  | Side.plaintiff => c.complaintStatesCause && c.answerInsufficientDefense
  | Side.defendant => c.noSubjectJurisdiction || c.complaintInsufficientCause

-- "(e) No motion may be made ... if a pretrial conference order has been entered pursuant to Section 575,
-- or within 30 days of the date the action is initially set for trial, whichever is later, unless the court
-- otherwise permits."
-- Reading: the bar starts at the later of the two moments, so it applies only once both have occurred.
def lateBarred (c : Case) : Bool :=
  c.pretrialOrderEntered && c.withinThirtyDaysOfInitialTrialSetting && !c.courtPermitsLate

-- "(g)(1) ... demurred ... and the demurrer has been overruled, provided that there has been a material
-- change in applicable case law or statute since the ruling on the demurrer." (g)(2): no demurrer is fine.
def demurrerOk (c : Case) : Bool :=
  !(c.previouslyDemurredSameGrounds && c.demurrerOverruled && !c.materialChangeInLaw)

/-- Whether a motion for judgment on the pleadings may be made/granted now under CCP 438: grounds, face-of-pleading, timing bars (P22), the post-answer and demurrer-time precondition (P24-P25), and the demurrer-overruled rule (P27). True means permitted. Does NOT cover whether the motion should be won on the merits, or what the court finally rules. -/
-- "(d) The grounds ... shall appear on the face of the challenged pleading or from any matter of which the
-- court is required to take judicial notice." "(f) The motion ... may be made only after ... the defendant
-- has already filed his or her answer ... and the time ... to demur ... has expired."
-- (f) is applied to the court's own motion too, by the side the judgment favors.
def motionPermitted (c : Case) : Bool :=
  groundsOk c
  && c.groundOnFaceOrJudicialNotice
  && (!c.noticeMatterNotSpecified || c.courtPermitsUnspecifiedNotice)
  && !lateBarred c
  && c.answerFiled && c.demurTimeExpired
  && demurrerOk c

/-- Number of days the court must give the losing party to file an amended complaint or answer, in days. 30 if the motion was granted with leave to amend (P30), otherwise 0. Does NOT cover consequences of late filing. -/
-- "the court shall grant 30 days to the party against whom the motion was granted to file an amended
-- complaint or answer"
def amendDays (c : Case) : Nat :=
  if c.grantedWithLeave then 30 else 0

def plaintiffOk : Case :=
  { side := Side.plaintiff, complaintStatesCause := true, answerInsufficientDefense := true,
    groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true }

def defendantOk : Case :=
  { side := Side.defendant, noSubjectJurisdiction := true,
    groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true }

#guard motionPermitted plaintiffOk == true
#guard motionPermitted { plaintiffOk with answerInsufficientDefense := false } == false
#guard motionPermitted { plaintiffOk with complaintStatesCause := false } == false
#guard motionPermitted { plaintiffOk with answerFiled := false } == false
#guard motionPermitted { plaintiffOk with demurTimeExpired := false } == false
#guard motionPermitted { plaintiffOk with groundOnFaceOrJudicialNotice := false } == false
#guard motionPermitted defendantOk == true
#guard motionPermitted { defendantOk with noSubjectJurisdiction := false, complaintInsufficientCause := true } == true
#guard motionPermitted { defendantOk with noSubjectJurisdiction := false } == false
-- timing bar: later of the two events, so only both together bar it
#guard motionPermitted { plaintiffOk with pretrialOrderEntered := true } == true
#guard motionPermitted { plaintiffOk with withinThirtyDaysOfInitialTrialSetting := true } == true
#guard motionPermitted { plaintiffOk with pretrialOrderEntered := true, withinThirtyDaysOfInitialTrialSetting := true } == false
#guard motionPermitted { plaintiffOk with pretrialOrderEntered := true, withinThirtyDaysOfInitialTrialSetting := true, courtPermitsLate := true } == true
#guard motionPermitted { plaintiffOk with noticeMatterNotSpecified := true } == false
#guard motionPermitted { plaintiffOk with noticeMatterNotSpecified := true, courtPermitsUnspecifiedNotice := true } == true
#guard motionPermitted { plaintiffOk with previouslyDemurredSameGrounds := true, demurrerOverruled := true } == false
#guard motionPermitted { plaintiffOk with previouslyDemurredSameGrounds := true, demurrerOverruled := true, materialChangeInLaw := true } == true
#guard amendDays { grantedWithLeave := true } == 30
#guard amendDays {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- plaintiff all conditions met (P05 P08 P20 P24): plaintiff ground, on face, answer filed, demur time expired
#guard (motionPermitted {side := Side.plaintiff, complaintStatesCause := true, answerInsufficientDefense := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true} == true)

-- plaintiff answer states a defense (P08): plaintiff ground needs both parts
#guard (motionPermitted {side := Side.plaintiff, complaintStatesCause := true, answerInsufficientDefense := false, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true} == false)

-- plaintiff complaint insufficient (P08): complaint must state a cause of action
#guard (motionPermitted {side := Side.plaintiff, complaintStatesCause := false, answerInsufficientDefense := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true} == false)

-- plaintiff using only defendant ground (P07 P08): plaintiff may only use the P08 ground
#guard (motionPermitted {side := Side.plaintiff, noSubjectJurisdiction := true, complaintInsufficientCause := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true} == false)

-- defendant no jurisdiction (P09 P10 P25): either defendant ground suffices
#guard (motionPermitted {side := Side.defendant, noSubjectJurisdiction := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true} == true)

-- defendant complaint insufficient (P09 P11 P25): either defendant ground suffices
#guard (motionPermitted {side := Side.defendant, complaintInsufficientCause := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true} == true)

-- defendant with only plaintiff ground facts (P07 P09): no defendant ground exists
#guard (motionPermitted {side := Side.defendant, complaintStatesCause := true, answerInsufficientDefense := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true} == false)

-- ground not on face (P20): grounds shall appear on face or by required judicial notice
#guard (motionPermitted {side := Side.defendant, complaintInsufficientCause := true, groundOnFaceOrJudicialNotice := false, answerFiled := true, demurTimeExpired := true} == false)

-- noticed matter not specified, no permission (P21): matter shall be specified
#guard (motionPermitted {side := Side.defendant, complaintInsufficientCause := true, groundOnFaceOrJudicialNotice := true, noticeMatterNotSpecified := true, answerFiled := true, demurTimeExpired := true} == false)

-- noticed matter not specified, court permits (P21): except as court otherwise permits
#guard (motionPermitted {side := Side.defendant, complaintInsufficientCause := true, groundOnFaceOrJudicialNotice := true, noticeMatterNotSpecified := true, courtPermitsUnspecifiedNotice := true, answerFiled := true, demurTimeExpired := true} == true)

-- pretrial order and within 30 days, no permission (P22): both bars have occurred, so the later one has too
#guard (motionPermitted {side := Side.plaintiff, complaintStatesCause := true, answerInsufficientDefense := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true, pretrialOrderEntered := true, withinThirtyDaysOfInitialTrialSetting := true} == false)

-- pretrial order and within 30 days, court permits (P22): unless the court otherwise permits
#guard (motionPermitted {side := Side.plaintiff, complaintStatesCause := true, answerInsufficientDefense := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true, pretrialOrderEntered := true, withinThirtyDaysOfInitialTrialSetting := true, courtPermitsLate := true} == true)

-- no answer filed (P23 P25): answer must already be filed
#guard (motionPermitted {side := Side.defendant, complaintInsufficientCause := true, groundOnFaceOrJudicialNotice := true, answerFiled := false, demurTimeExpired := true} == false)

-- demur time not expired (P23 P24): time to demur must have expired
#guard (motionPermitted {side := Side.plaintiff, complaintStatesCause := true, answerInsufficientDefense := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := false} == false)

-- demurrer overruled, no change in law (P27): proviso requires material change
#guard (motionPermitted {side := Side.defendant, complaintInsufficientCause := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true, previouslyDemurredSameGrounds := true, demurrerOverruled := true, materialChangeInLaw := false} == false)

-- demurrer overruled, material change (P27): material change since ruling
#guard (motionPermitted {side := Side.defendant, complaintInsufficientCause := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true, previouslyDemurredSameGrounds := true, demurrerOverruled := true, materialChangeInLaw := true} == true)

-- never demurred (P28): may be made though no demurrer was filed
#guard (motionPermitted {side := Side.defendant, noSubjectJurisdiction := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true, previouslyDemurredSameGrounds := false} == true)

-- granted with leave (P30): court shall grant 30 days
#guard (amendDays {grantedWithLeave := true} == 30)

-- granted with leave, defendant side (P30): 30 days regardless of side
#guard (amendDays {side := Side.defendant, grantedWithLeave := true} == 30)

-- granted without leave (P29 P30): no leave, no amendment period
#guard (amendDays {grantedWithLeave := false} == 0)

-- audit 1 case 0 (whole section): 'Whichever is later' makes the cutoff the later of the two events. A pretrial order has been entered, but the 30-day window before trial has not started yet, so the bar does not apply. The plaintiff's grounds, the answer and the expired demurrer time are all met, so the motion is permitted.
#guard (motionPermitted { complaintStatesCause := true, answerInsufficientDefense := true, groundOnFaceOrJudicialNotice := true, answerFiled := true, demurTimeExpired := true, pretrialOrderEntered := true, withinThirtyDaysOfInitialTrialSetting := false } == true)

end CaliforniaLaw.CCP.S438
