/-!
# Code of Civil Procedure § 398

Status: **passed**

## The law

Stats. 2015, Ch. 303, Sec. 39 (AB 731, 2015-16 session). In force from 2016-01-01.

**P01** (a) If a court orders the transfer of an action or proceeding for a cause specified in subdivisions (b), (c), and (d) of Section 397, the action or proceeding shall be transferred to a court having jurisdiction of the subject matter of the action upon agreement of the parties by stipulation in writing, or in open court and entered in the minutes or docket.

**P02** If the parties do not so agree, the action or
proceeding shall be transferred to the nearest or most accessible court where the like objection or cause for making the order does not exist.

**P03** (b) If an action or proceeding is commenced in a court other than one designated as a proper court for the trial thereof by the provisions of this title, and the same is ordered transferred for that reason, the action or proceeding shall be transferred to a proper court upon agreement of the parties by stipulation in writing, or in open court and entered in the minutes or docket.

**P04** If the parties do not so agree, the action or proceeding shall be transferred to a proper court in the county in which the action or proceeding was commenced which the defendant may designate or, if there is no proper court in that county, to a proper court, in a proper county, designated by the defendant.

**P05** If the defendant does not designate the court as herein provided, or if the court orders the transfer of an action on its
own motion as provided in this title, the action or proceeding shall be transferred to the proper court as determined by the court in which the action or proceeding is pending.

**P06** (c) The designation of the court by the defendant as provided for in subdivision (b), may be made in the notice of motion for change of venue or in open court and entered in the minutes or docket at the time the order for transfer is made.
-/

/-!
## Choices made where the text is open

- P05: if the court orders transfer on its own motion and the parties also agree by stipulation, I let the agreement win. The text does not say which governs.
- P05: "on its own motion as provided in this title" appears only in subdivision (b). I applied own motion only to the improper-court ground, not to Section 397 causes in (a).
- P05: if the court acts on its own motion and the defendant also validly designated a court, I let the court decide, not the defendant.
- P04/P06: whether the defendant's designation is valid is one flag in the header (proper court, proper county, right time and place). It is not checked further.
- Transfer for a Section 397 cause ordered on the court's own motion without agreement: P05's own-motion rule sits in subdivision (b) but speaks of "an action" generally; unclear whether it displaces the nearest-court rule of (a). Left out.
- Improper-court transfer on the court's own motion where the parties also agree: unclear whether agreement (P03) or own-motion rule (P05) controls. Left out.
-/

/-!
## Points a checker marked as unclear or missing

- For a court's own-motion transfer under (b), the code lets a parties' agreement (P03) take priority over P05's 'as determined by the court'. The text does not rank the two.
- The in-county and proper-county limits on the defendant's designation (P04), and its form (P06), are folded into defendantDesignatedValidly. A non-compliant designation is treated as no designation, so the court determines the destination under P05.
- The code identifies which rule picks the court, but not the specific court.
-/

namespace CaliforniaLaw.CCP.S398

/-- Why the court ordered transfer. -/
inductive Ground where
  /-- No transfer ordered. -/
  | noTransfer
  /-- Transfer for a cause specified in subdivisions (b), (c) and (d) of Section 397 (P01). -/
  | section397Cause
  /-- Action commenced in a court not designated as proper by this title (P03). -/
  | improperCourt
  deriving DecidableEq, Repr

/-- Facts about one ordered transfer. -/
structure Case where
  /-- Ground on which the court ordered transfer (P01, P03). -/
  ground : Ground := .noTransfer
  /-- The parties agreed to the transfer by written stipulation, or in open court entered in the minutes or docket (P01, P03). -/
  partiesAgree : Bool := false
  /-- The court ordered the transfer on its own motion (P05). -/
  ownMotion : Bool := false
  /-- The defendant designated a proper court, in the notice of motion or in open court entered in the minutes or docket when the order was made, in a proper county as required (P04, P06). -/
  defendantDesignatedValidly : Bool := false
  deriving DecidableEq, Repr

/-- Who or what determines the court the action goes to. -/
inductive Destination where
  /-- No transfer, or not answerable under this section. -/
  | none
  /-- A court having subject matter jurisdiction, as agreed by stipulation (P01, P03). -/
  | agreedByParties
  /-- The nearest or most accessible court where the objection or cause does not exist (P02). -/
  | nearestAccessible
  /-- The proper court designated by the defendant (P04). -/
  | designatedByDefendant
  /-- The proper court determined by the court where the action is pending (P05). -/
  | determinedByCourt
  deriving DecidableEq, Repr

/-- Which rule picks the destination court of an ordered transfer (P01-P06). Does NOT name the specific court or decide whether transfer should be ordered. -/
/- (a) "...the action or proceeding shall be transferred to a court having jurisdiction of the subject matter of the action upon agreement of the parties by stipulation in writing, or in open court and entered in the minutes or docket. If the parties do not so agree, the action or proceeding shall be transferred to the nearest or most accessible court where the like objection or cause for making the order does not exist."
   (b) "...the action or proceeding shall be transferred to a proper court upon agreement of the parties by stipulation... If the parties do not so agree, the action or proceeding shall be transferred to a proper court in the county in which the action or proceeding was commenced which the defendant may designate or, if there is no proper court in that county, to a proper court, in a proper county, designated by the defendant. If the defendant does not designate the court as herein provided, or if the court orders the transfer of an action on its own motion as provided in this title, the action or proceeding shall be transferred to the proper court as determined by the court in which the action or proceeding is pending."
   (c) designation is made in the notice of motion or in open court entered in the minutes or docket (folded into defendantDesignatedValidly).
   Reading: agreement comes first; then own motion; then valid designation; otherwise the court decides. Own motion is applied only to the improper-court ground, where P05 sits. -/
def destination (c : Case) : Destination :=
  match c.ground with
  | Ground.noTransfer => Destination.none
  | Ground.section397Cause =>
    if c.partiesAgree then Destination.agreedByParties else Destination.nearestAccessible
  | Ground.improperCourt =>
    if c.partiesAgree then Destination.agreedByParties
    else if c.ownMotion then Destination.determinedByCourt
    else if c.defendantDesignatedValidly then Destination.designatedByDefendant
    else Destination.determinedByCourt

-- Tests
#guard destination {} == Destination.none
#guard destination { partiesAgree := true } == Destination.none
#guard destination { ground := Ground.section397Cause } == Destination.nearestAccessible
#guard destination { ground := Ground.section397Cause, partiesAgree := true } == Destination.agreedByParties
#guard destination { ground := Ground.section397Cause, defendantDesignatedValidly := true } == Destination.nearestAccessible
#guard destination { ground := Ground.improperCourt, partiesAgree := true } == Destination.agreedByParties
#guard destination { ground := Ground.improperCourt, defendantDesignatedValidly := true } == Destination.designatedByDefendant
#guard destination { ground := Ground.improperCourt } == Destination.determinedByCourt
#guard destination { ground := Ground.improperCourt, ownMotion := true, defendantDesignatedValidly := true } == Destination.determinedByCourt
#guard destination { ground := Ground.improperCourt, ownMotion := true, partiesAgree := true } == Destination.agreedByParties

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no transfer (P01 P03): no transfer ordered
#guard (decide (destination {} = Destination.none))

-- no transfer even if parties agree (P01 P03): section applies only to ordered transfers
#guard (decide (destination {ground := Ground.noTransfer, partiesAgree := true, defendantDesignatedValidly := true} = Destination.none))

-- 397 cause, parties agree (P01): transferred to court agreed by stipulation
#guard (decide (destination {ground := Ground.section397Cause, partiesAgree := true} = Destination.agreedByParties))

-- 397 cause, no agreement (P02): nearest or most accessible court
#guard (decide (destination {ground := Ground.section397Cause} = Destination.nearestAccessible))

-- 397 cause, no agreement, defendant designated (P02 P04): defendant designation is only in subdivision (b)
#guard (decide (destination {ground := Ground.section397Cause, defendantDesignatedValidly := true} = Destination.nearestAccessible))

-- 397 cause, agree and designated (P01): agreement governs
#guard (decide (destination {ground := Ground.section397Cause, partiesAgree := true, defendantDesignatedValidly := true} = Destination.agreedByParties))

-- improper court, parties agree (P03): transferred to proper court by stipulation
#guard (decide (destination {ground := Ground.improperCourt, partiesAgree := true} = Destination.agreedByParties))

-- improper court, agree and designated (P03 P04): designation applies only if parties do not agree
#guard (decide (destination {ground := Ground.improperCourt, partiesAgree := true, defendantDesignatedValidly := true} = Destination.agreedByParties))

-- improper court, defendant designates (P04 P06): no agreement, defendant designates proper court
#guard (decide (destination {ground := Ground.improperCourt, defendantDesignatedValidly := true} = Destination.designatedByDefendant))

-- improper court, no designation (P05): defendant does not designate, pending court determines
#guard (decide (destination {ground := Ground.improperCourt} = Destination.determinedByCourt))

-- improper court, own motion (P05): transfer on court's own motion, court determines
#guard (decide (destination {ground := Ground.improperCourt, ownMotion := true} = Destination.determinedByCourt))

-- improper court, own motion though defendant designated (P05): or if the court orders transfer on its own motion
#guard (decide (destination {ground := Ground.improperCourt, ownMotion := true, defendantDesignatedValidly := true} = Destination.determinedByCourt))

end CaliforniaLaw.CCP.S398
