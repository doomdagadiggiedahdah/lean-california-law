/-!
# Code of Civil Procedure § 116.810

Status: **passed**

## The law

Stats. 1991, Ch. 915, Sec. 28 (SB 771, 1991-92 session). In force from 1992-01-01.

**P01** (a) Enforcement of the judgment of a small claims court, including the issuance or recording of any abstract of the judgment, is automatically suspended, without the filing of a bond by the defendant, until the expiration of the time for appeal.

**P02** (b) If an appeal is filed as provided in Article 7 (commencing with Section 116.710), enforcement of the judgment of the small claims court is suspended unless (1) the appeal is dismissed by the superior court pursuant to Section 116.795, or (2) the superior court determines that the small claims court properly denied
the defendant’s motion to vacate filed under Section 116.730 or 116.740.

**P03** In either of those events, the judgment of the small claims court may be enforced.

**P04** (c) The scope of the suspension of enforcement under this section and, unless otherwise ordered, of any suspension of enforcement ordered by the court, shall include any enforcement procedure described in Title 9 (commencing with Section 680.010) of Part 2 and in Sections 674 and 1174.
-/

/-!
## Choices made where the text is open

- If an appeal is filed and then dismissed (or the denial is upheld) while the time for appeal has not yet expired, I let (b) govern, so enforcement is allowed at once. Should (a) still suspend until the appeal time ends?
- If an appeal is filed and time for appeal later expires with no dismissal, I treat the judgment as still suspended (pending appeal). Confirm.
- Dismissal or upheld-denial flags without an appealFiled flag are ignored, since (b) only applies where an appeal is filed.
- An appeal filed and then dismissed (or the denial of the motion to vacate upheld) while the time for appeal has not yet expired: subdivision (a) and subdivision (b)/P03 point in opposite directions.
-/

/-!
## Points a checker marked as unclear or missing

- P01 vs P02/P03: if an appeal is filed and then dismissed under 116.795 before the appeal time runs out, (a) would keep enforcement suspended until that time expires. P03 says the judgment 'may be enforced'. The code lets P03 control, which is a fair reading.
- P04: the scope of the suspension (Title 9, Sections 674 and 1174) and court-ordered suspensions are not modeled.
-/

namespace CaliforniaLaw.CCP.S116_810

/-- Facts about one small claims court judgment. -/
structure Case where
  /-- The time for appeal has expired (P01). -/
  timeForAppealExpired : Bool := false
  /-- An appeal was filed under Article 7 (Section 116.710 et seq.) (P02). -/
  appealFiled : Bool := false
  /-- The superior court dismissed the appeal under Section 116.795 (P02). -/
  appealDismissedUnder116795 : Bool := false
  /-- The superior court determined the small claims court properly denied the defendant's motion to vacate under Section 116.730 or 116.740 (P02). -/
  denialOfMotionToVacateUpheld : Bool := false
  deriving DecidableEq, Repr

/-- Whether enforcement of the judgment (including issuing or recording an abstract) is currently suspended (P01-P03). No bond is needed. Does NOT cover court-ordered suspensions or which enforcement procedures are included (P04). -/
/- P01: "Enforcement of the judgment of a small claims court ... is automatically suspended, without the filing of a bond by the defendant, until the expiration of the time for appeal."
   P02: "If an appeal is filed ..., enforcement of the judgment of the small claims court is suspended unless (1) the appeal is dismissed by the superior court pursuant to Section 116.795, or (2) the superior court determines that the small claims court properly denied the defendant's motion to vacate"
   P03: "In either of those events, the judgment of the small claims court may be enforced."
   Reading: when an appeal is filed, (b) governs; otherwise (a) governs. -/
def enforcementSuspended (c : Case) : Bool :=
  if c.appealFiled then
    !(c.appealDismissedUnder116795 || c.denialOfMotionToVacateUpheld)
  else
    !c.timeForAppealExpired

#guard enforcementSuspended {} = true
#guard enforcementSuspended { timeForAppealExpired := true } = false
#guard enforcementSuspended { appealFiled := true } = true
#guard enforcementSuspended { appealFiled := true, timeForAppealExpired := true } = true
#guard enforcementSuspended { appealFiled := true, appealDismissedUnder116795 := true } = false
#guard enforcementSuspended { appealFiled := true, denialOfMotionToVacateUpheld := true } = false
#guard enforcementSuspended { appealFiled := true, appealDismissedUnder116795 := true, denialOfMotionToVacateUpheld := true, timeForAppealExpired := true } = false
#guard enforcementSuspended { appealDismissedUnder116795 := true } = true
#guard enforcementSuspended { appealDismissedUnder116795 := true, timeForAppealExpired := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fresh judgment (P01): suspended until time for appeal expires
#guard (enforcementSuspended {} == true)

-- time expired, no appeal (P01): suspension ends
#guard (enforcementSuspended {timeForAppealExpired := true} == false)

-- appeal filed, time running (P01 P02): suspended
#guard (enforcementSuspended {appealFiled := true} == true)

-- appeal filed, time expired, pending (P02): appeal keeps enforcement suspended
#guard (enforcementSuspended {timeForAppealExpired := true, appealFiled := true} == true)

-- appeal dismissed (P02 P03): dismissal permits enforcement
#guard (enforcementSuspended {timeForAppealExpired := true, appealFiled := true, appealDismissedUnder116795 := true} == false)

-- denial of vacate upheld (P02 P03): may be enforced
#guard (enforcementSuspended {timeForAppealExpired := true, appealFiled := true, denialOfMotionToVacateUpheld := true} == false)

-- both events (P02 P03): either event allows enforcement
#guard (enforcementSuspended {timeForAppealExpired := true, appealFiled := true, appealDismissedUnder116795 := true, denialOfMotionToVacateUpheld := true} == false)

-- no appeal, expired, stray upheld flag (P01): time expired, no appeal
#guard (enforcementSuspended {timeForAppealExpired := true, denialOfMotionToVacateUpheld := true} == false)

-- no appeal, expired, stray dismissed flag (P01): time expired, no appeal
#guard (enforcementSuspended {timeForAppealExpired := true, appealDismissedUnder116795 := true} == false)

-- no appeal, time running, stray dismissed flag (P01): (a) suspension continues until expiration
#guard (enforcementSuspended {appealDismissedUnder116795 := true} == true)

-- no appeal, time running, stray upheld flag (P01): (a) suspension continues
#guard (enforcementSuspended {denialOfMotionToVacateUpheld := true} == true)

-- no appeal, time running, both stray flags (P01): (a) suspension continues
#guard (enforcementSuspended {appealDismissedUnder116795 := true, denialOfMotionToVacateUpheld := true} == true)

end CaliforniaLaw.CCP.S116_810
