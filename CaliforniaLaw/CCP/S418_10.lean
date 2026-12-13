/-!
# Code of Civil Procedure § 418.10

Status: **passed**

## The law

Stats. 2002, Ch. 69, Sec. 1 (SB 1325, 2001-02 session). In force from 2003-01-01.

**P01** (a) A defendant, on or before the last day of his or her time to plead or within any further time that the court may for good cause allow, may serve and file a notice of motion for one or more of the following purposes:

**P02** (1) To quash service of summons on the ground of lack of jurisdiction of the court over him or her.

**P03** (2) To stay or dismiss the action on the ground of inconvenient forum.

**P04** (3) To dismiss the action pursuant to the applicable provisions of Chapter 1.5 (commencing with Section 583.110) of Title 8.

**P05** (b) The notice shall designate, as the time for making the motion, a date not more than 30 days after filing of the notice.

**P06** The notice shall be served in the same manner, and at the same times, prescribed by subdivision (b) of Section 1005.

**P07** The service and filing of the notice shall extend the defendant’s time to plead until 15 days after service upon him or her of a written notice of entry of an order denying his or her motion, except that for good cause shown the court may extend the defendant’s time to plead for an additional period not exceeding 20 days.

**P08** (c) If the motion is denied by the trial court, the defendant, within 10 days after service upon him or her of a written notice of entry of
an order of the court denying his or her motion, or within any further time not exceeding 20 days that the trial court may for good cause allow, and before pleading, may petition an appropriate reviewing court for a writ of mandate to require the trial court to enter its order quashing the service of summons or staying or dismissing the action.

**P09** The defendant shall file or enter his or her responsive pleading in the trial court within the time prescribed by subdivision (b) unless, on or before the last day of the defendant’s time to plead, he or she serves upon the adverse party and files with the trial court a notice that he or she has petitioned for a writ of mandate.

**P10** The service and filing of the notice shall extend the defendant’s time to plead until 10 days after service upon him or her of a written notice of the final judgment in the mandate proceeding.

**P11** The time to plead may for good cause shown be extended by the trial court for an additional period not exceeding 20 days.

**P12** (d) No default may be entered against the defendant before expiration of his or her time to plead, and no motion under this section, or under Section 473 or 473.5 when joined with a motion under this section, or application to the court or stipulation of the parties for an extension of the time to plead, shall be deemed a general appearance by the defendant.

**P13** (e) A defendant or cross-defendant may make a motion under this section and simultaneously answer, demur, or move to strike the complaint or cross-complaint.

**P14** (1) Notwithstanding Section 1014, no act by a party who makes a motion under this section, including filing an answer, demurrer, or motion to strike constitutes an appearance, unless the court denies the motion made under this section.

**P15** If the court denies the motion made under this section, the defendant or
cross-defendant is not deemed to have generally appeared until entry of the order denying the motion.

**P16** (2) If the motion made under this section is denied and the defendant or cross-defendant petitions for a writ of mandate pursuant to subdivision (c), the defendant or cross-defendant is not deemed to have generally appeared until the proceedings on the writ petition have finally concluded.

**P17** (3) Failure to make a motion under this section at the time of filing a demurrer or motion to strike constitutes a waiver of the issues of lack of personal jurisdiction, inadequacy of process, inadequacy of service of process, inconvenient forum, and delay in prosecution.
-/

/-!
## Choices made where the text is open

- Do the extra days of P07 and P11 (up to 20) run after the 15 or 10 day period ends? Assumed yes, added on, capped at 20.
- Is the P11 extension a separate 20 days on top of the P07 extra days when a writ is filed? Assumed the writ date (10 days plus up to 20 extra) replaces the P07 date, so only one extra period applies.
- P09 says the pleading is due "within the time prescribed by subdivision (b)". Assumed this means the P07 date (15 days after denial notice plus any extra).
- Does the writ extension (P10) still apply if the writ petition was filed late (after the P08 deadline)? Not modelled; the writ notice flag alone triggers it.
- Default is modelled as allowed only on a day strictly after the last day to plead.
- The header has no flag for whether a court-ordered extension was granted before the motion. Not needed; it is inside originalLastDayToPlead.
- Whether the 10-day writ-based extension (P10) could ever end earlier than the P07 deadline, and which governs if so.
- Whether writNoticeFiled counts when the writ petition itself was filed after the P08 deadline.
- Extra good-cause days above 20 (the section caps them; how the function treats larger inputs is not set by the words).
-/

/-!
## Points a checker marked as unclear or missing

- P08 says 'within 10 days ... or within any further time not exceeding 20 days'. That could mean up to 20 more days (30 in total) or 20 days in total. The code takes 10 plus up to 20.
- audit 1 case 0: Reading 1: once the writ notice is filed, P09's 'unless' takes the case out of the subdivision (b) deadline, so P10 alone governs and the last day is 103 + 10 = 113, making the claim false. Reading 2: P10 'extends' the time to plead, and an extension cannot cut short the 15-day deadline already running under (b), so the last day stays at 100 + 15 = 115, making the claim true. Both readings are defensible from the words.
- The facts cannot say whether the writ petition itself was filed within the P08 deadline, or before pleading. writNoticeFiled alone extends the deadline.
- The general-appearance rules (P12, P14-P16) and the motion hearing date limit (P05: no more than 30 days after filing) are not modeled.
-/

namespace CaliforniaLaw.CCP.S418_10

/-- A defendant's motion under this section and the pleading deadlines. Days are numbered on one common day count (a larger number is later). -/
structure Case where
  /-- Last day of the defendant's time to plead before any motion, including any further time the court allowed for good cause (P01). -/
  originalLastDayToPlead : Nat := 0
  /-- The defendant served and filed a notice of motion (to quash, stay/dismiss for inconvenient forum, or dismiss under Chapter 1.5) on or before that last day (P01). -/
  motionFiledInTime : Bool := false
  /-- Day on which written notice of entry of an order denying the motion was served on the defendant; none if no denial has been served yet (P07, P08). -/
  denialNoticeServedDay : Option Nat := none
  /-- Extra days the court granted for good cause to plead after denial, 0 to 20 (P07). -/
  extraDaysAfterDenial : Nat := 0
  /-- Extra days the court granted for good cause to file the writ petition, 0 to 20 (P08). -/
  extraDaysForWritPetition : Nat := 0
  /-- The defendant, on or before the last day to plead, served and filed notice that a writ of mandate was petitioned for (P09). -/
  writNoticeFiled : Bool := false
  /-- Day on which written notice of the final judgment in the mandate proceeding was served on the defendant; none if not yet (P10). -/
  writFinalJudgmentNoticeServedDay : Option Nat := none
  /-- Extra days the trial court granted for good cause after the writ extension, 0 to 20 (P11). -/
  extraDaysAfterWrit : Nat := 0
  /-- The current day (P12). -/
  today : Nat := 0
  /-- The defendant filed a demurrer or motion to strike (P17). -/
  demurrerOrStrikeFiled : Bool := false
  /-- A motion under this section was made at the time of that filing (P17). -/
  motionMadeWithDemurrerOrStrike : Bool := false
  deriving DecidableEq, Repr

/-- Last day of the defendant's time to plead. None if it cannot yet be known because the motion or writ outcome is still pending. Does not cover general appearance. -/
/- P01 "on or before the last day of his or her time to plead ... may serve and file a notice of motion"
   P07 "extend the defendant's time to plead until 15 days after service upon him or her of a written notice of entry of an order denying his or her motion, except that for good cause shown the court may extend ... for an additional period not exceeding 20 days."
   P09 "unless, on or before the last day of the defendant's time to plead, he or she serves ... a notice that he or she has petitioned for a writ of mandate."
   P10 "extend the defendant's time to plead until 10 days after service upon him or her of a written notice of the final judgment in the mandate proceeding."
   P11 "may for good cause shown be extended by the trial court for an additional period not exceeding 20 days."
   Reading: extra days are added after the 15 (or 10) days, capped at 20. The writ extension replaces the P07 date. -/
def lastDayToPlead (c : Case) : Option Nat :=
  if c.motionFiledInTime then
    match c.denialNoticeServedDay with
    | none => none
    | some d =>
      if c.writNoticeFiled then
        match c.writFinalJudgmentNoticeServedDay with
        | none => none
        | some j => some (j + 10 + min c.extraDaysAfterWrit 20)
      else some (d + 15 + min c.extraDaysAfterDenial 20)
  else some c.originalLastDayToPlead

/-- Last day to petition for a writ of mandate after denial: 10 days after service of the notice of entry of denial plus any extra days (up to 20). None if no denial notice has been served. -/
/- P08 "within 10 days after service upon him or her of a written notice of entry of an order of the court denying his or her motion, or within any further time not exceeding 20 days that the trial court may for good cause allow" -/
def lastDayToPetitionForWrit (c : Case) : Option Nat :=
  match c.denialNoticeServedDay with
  | none => none
  | some d => some (d + 10 + min c.extraDaysForWritPetition 20)

/-- True if a default may be entered against the defendant today (only after the time to plead has expired; false if that time cannot yet be known). Does not cover other requirements for default. -/
/- P12 "No default may be entered against the defendant before expiration of his or her time to plead" -/
def defaultMayBeEntered (c : Case) : Bool :=
  match lastDayToPlead c with
  | none => false
  | some l => decide (l < c.today)

/-- True if the issues of lack of personal jurisdiction, inadequacy of process or service, inconvenient forum, and delay in prosecution are waived by filing a demurrer or motion to strike without a motion under this section. -/
/- P17 "Failure to make a motion under this section at the time of filing a demurrer or motion to strike constitutes a waiver of the issues ..." -/
def issuesWaived (c : Case) : Bool :=
  c.demurrerOrStrikeFiled && !c.motionMadeWithDemurrerOrStrike

#guard lastDayToPlead ({ originalLastDayToPlead := 30 } : Case) == some 30
#guard lastDayToPlead ({ motionFiledInTime := true } : Case) == none
#guard lastDayToPlead ({ motionFiledInTime := true, denialNoticeServedDay := some 100 } : Case) == some 115
#guard lastDayToPlead ({ motionFiledInTime := true, denialNoticeServedDay := some 100, extraDaysAfterDenial := 20 } : Case) == some 135
#guard lastDayToPlead ({ motionFiledInTime := true, denialNoticeServedDay := some 100, extraDaysAfterDenial := 25 } : Case) == some 135
#guard lastDayToPlead ({ motionFiledInTime := true, denialNoticeServedDay := some 100, writNoticeFiled := true } : Case) == none
#guard lastDayToPlead ({ motionFiledInTime := true, denialNoticeServedDay := some 100, writNoticeFiled := true, writFinalJudgmentNoticeServedDay := some 200 } : Case) == some 210
#guard lastDayToPlead ({ motionFiledInTime := true, denialNoticeServedDay := some 100, writNoticeFiled := true, writFinalJudgmentNoticeServedDay := some 200, extraDaysAfterWrit := 20 } : Case) == some 230
#guard lastDayToPetitionForWrit ({ denialNoticeServedDay := some 100 } : Case) == some 110
#guard lastDayToPetitionForWrit ({ denialNoticeServedDay := some 100, extraDaysForWritPetition := 20 } : Case) == some 130
#guard lastDayToPetitionForWrit ({} : Case) == none
#guard defaultMayBeEntered ({ originalLastDayToPlead := 30, today := 31 } : Case) == true
#guard defaultMayBeEntered ({ originalLastDayToPlead := 30, today := 30 } : Case) == false
#guard defaultMayBeEntered ({ motionFiledInTime := true, today := 500 } : Case) == false
#guard issuesWaived ({ demurrerOrStrikeFiled := true } : Case) == true
#guard issuesWaived ({ demurrerOrStrikeFiled := true, motionMadeWithDemurrerOrStrike := true } : Case) == false
#guard issuesWaived ({} : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no motion (P01): no extension without motion
#guard (lastDayToPlead {originalLastDayToPlead := 30} == some 30)

-- motion pending (P07): extends until after denial notice, unknown yet
#guard (lastDayToPlead {originalLastDayToPlead := 30, motionFiledInTime := true} == (none : Option Nat))

-- denial served day 100 (P07): 100 + 15
#guard (lastDayToPlead {originalLastDayToPlead := 30, motionFiledInTime := true, denialNoticeServedDay := some 100} == some 115)

-- denial plus 20 good cause (P07): 100 + 15 + 20
#guard (lastDayToPlead {originalLastDayToPlead := 30, motionFiledInTime := true, denialNoticeServedDay := some 100, extraDaysAfterDenial := 20} == some 135)

-- writ pending (P09 P10): extended until writ judgment notice
#guard (lastDayToPlead {originalLastDayToPlead := 30, motionFiledInTime := true, denialNoticeServedDay := some 100, writNoticeFiled := true} == (none : Option Nat))

-- writ judgment served day 200 (P10): 200 + 10
#guard (lastDayToPlead {originalLastDayToPlead := 30, motionFiledInTime := true, denialNoticeServedDay := some 100, writNoticeFiled := true, writFinalJudgmentNoticeServedDay := some 200} == some 210)

-- writ judgment plus 20 (P10 P11): 200 + 10 + 20
#guard (lastDayToPlead {originalLastDayToPlead := 30, motionFiledInTime := true, denialNoticeServedDay := some 100, writNoticeFiled := true, writFinalJudgmentNoticeServedDay := some 200, extraDaysAfterWrit := 20} == some 230)

-- writ petition deadline (P08): 100 + 10
#guard (lastDayToPetitionForWrit {motionFiledInTime := true, denialNoticeServedDay := some 100} == some 110)

-- writ petition deadline plus 20 (P08): 100 + 10 + 20
#guard (lastDayToPetitionForWrit {motionFiledInTime := true, denialNoticeServedDay := some 100, extraDaysForWritPetition := 20} == some 130)

-- writ petition deadline no denial (P08): no denial notice served
#guard (lastDayToPetitionForWrit {motionFiledInTime := true} == (none : Option Nat))

-- default on last day (P12): time not yet expired
#guard (defaultMayBeEntered {originalLastDayToPlead := 30, today := 30} == false)

-- default day before (P12): time not expired
#guard (defaultMayBeEntered {originalLastDayToPlead := 30, today := 29} == false)

-- default day after (P12): time expired
#guard (defaultMayBeEntered {originalLastDayToPlead := 30, today := 31} == true)

-- default while motion pending (P07 P12): time to plead extended, not expired
#guard (defaultMayBeEntered {originalLastDayToPlead := 30, motionFiledInTime := true, today := 1000} == false)

-- default after denial, at deadline (P07 P12): day 115 is last day
#guard (defaultMayBeEntered {originalLastDayToPlead := 30, motionFiledInTime := true, denialNoticeServedDay := some 100, today := 115} == false)

-- default after denial, day after (P07 P12): expired
#guard (defaultMayBeEntered {originalLastDayToPlead := 30, motionFiledInTime := true, denialNoticeServedDay := some 100, today := 116} == true)

-- default during writ (P10 P12): time extended pending writ
#guard (defaultMayBeEntered {originalLastDayToPlead := 30, motionFiledInTime := true, denialNoticeServedDay := some 100, writNoticeFiled := true, today := 500} == false)

-- waiver: demurrer without motion (P17): failure to make motion at time of demurrer
#guard (issuesWaived {demurrerOrStrikeFiled := true, motionMadeWithDemurrerOrStrike := false} == true)

-- no waiver: demurrer with motion (P13 P17): motion made simultaneously
#guard (issuesWaived {demurrerOrStrikeFiled := true, motionMadeWithDemurrerOrStrike := true} == false)

-- no waiver: no demurrer (P17): no demurrer or motion to strike filed
#guard (issuesWaived {demurrerOrStrikeFiled := false} == false)

end CaliforniaLaw.CCP.S418_10
