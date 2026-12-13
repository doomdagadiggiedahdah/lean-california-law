/-!
# Code of Civil Procedure § 337.15

Status: **passed**

## The law

Stats. 1981, Ch. 88, Sec. 1. In force from between 1981-01-01 and 1983-01-01 (exact day not in files).

**P01** (a) No action may be brought to recover damages from any person, or the surety of a person, who develops real property or performs or furnishes the design, specifications, surveying, planning, supervision, testing, or observation of construction or construction of an improvement to real property more than 10 years after the substantial completion of the development or improvement for any of the following:

**P02** (1) Any latent deficiency in the design, specification, surveying, planning, supervision, or observation of construction or construction of an improvement to, or
survey of, real property.

**P03** (2) Injury to property, real or personal, arising out of any such latent deficiency.

**P04** (b) As used in this section, “latent deficiency” means a deficiency which is not apparent by reasonable inspection.

**P05** (c) As used in this section, “action” includes an action for indemnity brought against a person arising out of that person’s performance or furnishing of services or materials referred to in this section, except that a cross-complaint for indemnity may be filed pursuant to subdivision (b) of Section 428.10 in an action which has been brought within the time period set forth in subdivision (a) of this section.

**P06** (d) Nothing in this section shall be construed as extending the period prescribed by the laws of this state for bringing
any action.

**P07** (e) The limitation prescribed by this section shall not be asserted by way of defense by any person in actual possession or the control, as owner, tenant or otherwise, of such an improvement, at the time any deficiency in the improvement constitutes the proximate cause for which it is proposed to bring an action.

**P08** (f) This section shall not apply to actions based on willful misconduct or fraudulent concealment.

**P09** (g) The 10-year period specified in subdivision (a) shall commence upon substantial completion of the improvement, but not later than the date of one of the following, whichever first occurs:

**P10** (1) The date of final inspection by the applicable public agency.

**P11** (2) The date
of recordation of a valid notice of completion.

**P12** (3) The date of use or occupation of the improvement.

**P13** (4) One year after termination or cessation of work on the improvement.

**P14** The date of substantial completion shall relate specifically to the performance or furnishing design, specifications, surveying, planning, supervision, testing, observation of construction or construction services by each profession or trade rendering services to the improvement.
-/

/-!
## Choices made where the text is open

- What is "substantial completion" when the actual date is unknown but a P10-P13 event exists? I start the period at the earliest of all dates given (including the actual date).
- P02 lists latent deficiency in design etc. but omits "testing" while P01 includes it; I treat testing as covered through the defendant flag only.
- (e) bars only the defense for a defendant in possession or control; I treat that as "not barred" for that defendant. Is the possession measured at the time the deficiency became the proximate cause? I use the header flag as given.
- Does a cross-complaint need the main action to have been timely? I rely on the header flag `isTimelyCrossComplaint`.
- "More than 10 years" is read as strictly after the same month and day ten years later; a Feb 29 start is compared by month/day order.
- With no completion date at all, I treat the action as not barred.
- Does the "not later than" rule (g) cap the period's start even when the actual substantial completion is later? Yes, I assumed so.
- No substantial completion date and none of the P10-P13 dates known: the start of the period cannot be fixed.
- Start dates of February 29 counted forward 10 years.
-/

/-!
## Points a checker marked as unclear or missing

- addYears keeps month/day, so a Feb 29 start gives a nonexistent Feb 29 anniversary. In the lexicographic comparison it behaves like the end of February, which is a reasonable reading of '10 years'.
- with no completion-related date at all, the code says not barred. The section cannot start the period without one.
- isIndemnityAction is unused; an indemnity action is treated like any other action within (a), which matches P05's 'includes'. A cross-complaint for indemnity in a timely action has to be flagged by hand through isTimelyCrossComplaint.
- per-trade substantial completion (P14) is left to the inputs.
-/

namespace CaliforniaLaw.CCP.S337_15

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat
  /-- Month 1-12. -/
  month : Nat
  /-- Day of month. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Kind of claim. -/
inductive ClaimKind where
  /-- Damages for a latent deficiency in design, specs, surveying, planning, supervision, observation of construction, or construction (P02). -/
  | latentDeficiency
  /-- Damages for injury to real or personal property arising out of such a latent deficiency (P03). -/
  | propertyInjury
  /-- Any other kind of claim. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a suit against one defendant. Dates relating to completion are those for the defendant's own profession or trade (P14). -/
structure Case where
  /-- Defendant (or its surety) developed the real property or performed/furnished design, specs, surveying, planning, supervision, testing, observation or construction of the improvement (P01). -/
  defendantCovered : Bool := true
  /-- Kind of claim (P02, P03). -/
  claim : ClaimKind := ClaimKind.latentDeficiency
  /-- The deficiency was not apparent by reasonable inspection (P04). -/
  notApparentByReasonableInspection : Bool := true
  /-- The action is for indemnity (P05). -/
  isIndemnityAction : Bool := false
  /-- It is a cross-complaint for indemnity under Section 428.10(b) in an action brought within the 10-year period (P05). -/
  isTimelyCrossComplaint : Bool := false
  /-- Defendant is asserting this limit while in actual possession or control, as owner, tenant or otherwise, of the improvement when the deficiency became the proximate cause (P07). -/
  defendantInPossessionOrControl : Bool := false
  /-- The action is based on willful misconduct or fraudulent concealment (P08). -/
  willfulOrFraud : Bool := false
  /-- Actual date of substantial completion of the defendant's work/improvement, if known (P01, P09, P14). -/
  substantialCompletion : Option Date := none
  /-- Date of final inspection by the public agency, if any (P10). -/
  finalInspection : Option Date := none
  /-- Date of recordation of a valid notice of completion, if any (P11). -/
  noticeOfCompletion : Option Date := none
  /-- Date of use or occupation of the improvement, if any (P12). -/
  useOrOccupation : Option Date := none
  /-- Date work on the improvement terminated or ceased, if any (P13); the cutoff is one year after this. -/
  workCeased : Option Date := none
  /-- Date the action is (or would be) brought. -/
  actionDate : Date := { year := 0, month := 1, day := 1 }
  deriving DecidableEq, Repr

-- Date helpers (lexicographic comparison; adding years keeps month and day, so Feb 29 needs no special case).
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (a.year == b.year && (decide (a.month < b.month) || (a.month == b.month && decide (a.day ≤ b.day))))

def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

-- "(g) The 10-year period ... shall commence upon substantial completion of the improvement, but not later than the date of one of the following, whichever first occurs: (1) final inspection (2) recordation of notice of completion (3) use or occupation (4) one year after termination or cessation of work"
-- The start date is the earliest of the actual substantial completion and the P10-P13 dates that exist.
def completionCandidates (c : Case) : List Date :=
  List.filterMap id
    [c.substantialCompletion, c.finalInspection, c.noticeOfCompletion, c.useOrOccupation,
     c.workCeased.map (fun d => addYears d 1)]

def periodStart (c : Case) : Option Date :=
  match completionCandidates c with
  | [] => none
  | d :: ds => some (ds.foldl (fun a b => if dateLe a b then a else b) d)

/-- True if this section bars the action as untimely: more than 10 years after substantial completion (the period starts no later than the earliest of P10-P13 events). False if an exception applies or not within the section. Does NOT cover other statutes of limitation. -/
-- "No action may be brought ... more than 10 years after the substantial completion ... for [a latent deficiency or injury arising from it]."
-- "(b) 'latent deficiency' means a deficiency which is not apparent by reasonable inspection."
-- Exceptions: (c) timely cross-complaint for indemnity; (e) defendant in possession or control; (f) willful misconduct or fraudulent concealment.
-- With no completion date at all the period cannot be started, so not barred.
def actionBarred (c : Case) : Bool :=
  if !c.defendantCovered || c.willfulOrFraud || c.defendantInPossessionOrControl
      || c.isTimelyCrossComplaint || !c.notApparentByReasonableInspection then false
  else match c.claim with
    | ClaimKind.other => false
    | _ =>
      match periodStart c with
      | none => false
      | some s => !(dateLe c.actionDate (addYears s 10))

#guard actionBarred { substantialCompletion := some { year := 2000, month := 1, day := 1 }, actionDate := { year := 2010, month := 1, day := 1 } } == false
#guard actionBarred { substantialCompletion := some { year := 2000, month := 1, day := 1 }, actionDate := { year := 2010, month := 1, day := 2 } } == true
#guard actionBarred { substantialCompletion := some { year := 2000, month := 1, day := 1 }, actionDate := { year := 2009, month := 12, day := 31 } } == false
#guard actionBarred { substantialCompletion := some { year := 2000, month := 1, day := 1 }, actionDate := { year := 2010, month := 1, day := 2 }, willfulOrFraud := true } == false
#guard actionBarred { substantialCompletion := some { year := 2000, month := 1, day := 1 }, actionDate := { year := 2010, month := 1, day := 2 }, defendantInPossessionOrControl := true } == false
#guard actionBarred { substantialCompletion := some { year := 2000, month := 1, day := 1 }, actionDate := { year := 2010, month := 1, day := 2 }, isTimelyCrossComplaint := true } == false
#guard actionBarred { substantialCompletion := some { year := 2000, month := 1, day := 1 }, actionDate := { year := 2010, month := 1, day := 2 }, claim := ClaimKind.other } == false
#guard actionBarred { substantialCompletion := some { year := 2000, month := 1, day := 1 }, actionDate := { year := 2010, month := 1, day := 2 }, notApparentByReasonableInspection := false } == false
#guard actionBarred { substantialCompletion := some { year := 2000, month := 1, day := 1 }, actionDate := { year := 2010, month := 1, day := 2 }, defendantCovered := false } == false
#guard actionBarred { substantialCompletion := some { year := 2000, month := 1, day := 1 }, actionDate := { year := 2010, month := 1, day := 2 }, claim := ClaimKind.propertyInjury } == true
#guard actionBarred { substantialCompletion := some { year := 2000, month := 1, day := 1 }, finalInspection := some { year := 1995, month := 6, day := 1 }, actionDate := { year := 2005, month := 6, day := 2 } } == true
#guard actionBarred { substantialCompletion := some { year := 2000, month := 1, day := 1 }, finalInspection := some { year := 1995, month := 6, day := 1 }, actionDate := { year := 2005, month := 6, day := 1 } } == false
#guard actionBarred { workCeased := some { year := 1998, month := 3, day := 1 }, actionDate := { year := 2009, month := 3, day := 2 } } == true
#guard actionBarred { workCeased := some { year := 1998, month := 3, day := 1 }, actionDate := { year := 2009, month := 3, day := 1 } } == false
#guard actionBarred { actionDate := { year := 2050, month := 1, day := 1 } } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one day before 10 years (P01): within 10 years
#guard (actionBarred {substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2010, 6, 14⟩} == false)

-- exactly 10 years (P01): not more than 10 years
#guard (actionBarred {substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2010, 6, 15⟩} == false)

-- 10 years and one day (P01): more than 10 years
#guard (actionBarred {substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2010, 6, 16⟩} == true)

-- 15 years later (P01 P02): more than 10 years
#guard (actionBarred {substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2015, 1, 1⟩} == true)

-- other claim (P01): only listed claims
#guard (actionBarred {claim := ClaimKind.other, substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2015, 1, 1⟩} == false)

-- apparent deficiency (P02 P04): not latent
#guard (actionBarred {notApparentByReasonableInspection := false, substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2015, 1, 1⟩} == false)

-- property injury (P03): injury from latent deficiency
#guard (actionBarred {claim := ClaimKind.propertyInjury, substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2015, 1, 1⟩} == true)

-- property injury from apparent deficiency (P03 P04): must arise from latent deficiency
#guard (actionBarred {claim := ClaimKind.propertyInjury, notApparentByReasonableInspection := false, substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2015, 1, 1⟩} == false)

-- defendant not covered (P01): only developers/design/construction
#guard (actionBarred {defendantCovered := false, substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2015, 1, 1⟩} == false)

-- willful or fraud (P08): section does not apply
#guard (actionBarred {willfulOrFraud := true, substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2015, 1, 1⟩} == false)

-- defendant in possession (P07): may not assert limit
#guard (actionBarred {defendantInPossessionOrControl := true, substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2015, 1, 1⟩} == false)

-- late indemnity action (P05): action includes indemnity
#guard (actionBarred {isIndemnityAction := true, substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2015, 1, 1⟩} == true)

-- timely cross-complaint for indemnity (P05): cross-complaint exception
#guard (actionBarred {isIndemnityAction := true, isTimelyCrossComplaint := true, substantialCompletion := some ⟨2000, 6, 15⟩, actionDate := ⟨2015, 1, 1⟩} == false)

-- final inspection earlier caps start (P09 P10): starts no later than inspection
#guard (actionBarred {substantialCompletion := some ⟨2005, 1, 1⟩, finalInspection := some ⟨2000, 6, 15⟩, actionDate := ⟨2010, 6, 16⟩} == true)

-- final inspection cap, exactly 10 years (P09 P10): not more than 10 years
#guard (actionBarred {substantialCompletion := some ⟨2005, 1, 1⟩, finalInspection := some ⟨2000, 6, 15⟩, actionDate := ⟨2010, 6, 15⟩} == false)

-- use date only (P09 P12): starts no later than use
#guard (actionBarred {useOrOccupation := some ⟨2000, 6, 15⟩, actionDate := ⟨2010, 6, 16⟩} == true)

-- work ceased plus one year (P09 P13): start capped at 2000-06-15
#guard (actionBarred {substantialCompletion := some ⟨2003, 1, 1⟩, workCeased := some ⟨1999, 6, 15⟩, actionDate := ⟨2010, 6, 16⟩} == true)

-- work ceased plus one year, exactly 10 (P09 P13): not more than 10 years
#guard (actionBarred {substantialCompletion := some ⟨2003, 1, 1⟩, workCeased := some ⟨1999, 6, 15⟩, actionDate := ⟨2010, 6, 15⟩} == false)

-- work ceased, day before the one-year cap (P09 P13): start 2001-06-15, exactly 10 years
#guard (actionBarred {substantialCompletion := some ⟨2005, 1, 1⟩, workCeased := some ⟨2000, 6, 15⟩, actionDate := ⟨2011, 6, 15⟩} == false)

-- notice of completion (P09 P11): start capped at notice
#guard (actionBarred {substantialCompletion := some ⟨2005, 1, 1⟩, noticeOfCompletion := some ⟨2001, 3, 10⟩, actionDate := ⟨2011, 3, 11⟩} == true)

-- completion earlier than inspection (P09): starts at substantial completion
#guard (actionBarred {substantialCompletion := some ⟨2000, 6, 15⟩, finalInspection := some ⟨2003, 1, 1⟩, actionDate := ⟨2011, 1, 1⟩} == true)

-- several caps, earliest (P09 P10 P12): whichever first occurs
#guard (actionBarred {substantialCompletion := some ⟨2008, 1, 1⟩, finalInspection := some ⟨2004, 5, 1⟩, useOrOccupation := some ⟨2002, 5, 1⟩, actionDate := ⟨2012, 5, 2⟩} == true)

-- several caps, exactly 10 (P09 P10 P12): not more than 10 years
#guard (actionBarred {substantialCompletion := some ⟨2008, 1, 1⟩, finalInspection := some ⟨2004, 5, 1⟩, useOrOccupation := some ⟨2002, 5, 1⟩, actionDate := ⟨2012, 5, 1⟩} == false)

end CaliforniaLaw.CCP.S337_15
