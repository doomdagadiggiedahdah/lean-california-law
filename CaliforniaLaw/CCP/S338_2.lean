/-!
# Code of Civil Procedure § 338.2

Status: **passed**

## The law

Stats. 2024, Ch. 257, Sec. 3 (AB 2867, 2023-24 session). In force from 2024-09-16.

**P01** (a) A California resident, or an heir, trustee, assignee, or representative of the estate of a California resident, may bring an action for damages, other financial recovery, title, recovery, or ownership, of artwork or other personal property that was taken or otherwise lost as a result of political persecution.

**P02** (b) Notwithstanding any other law, actions brought pursuant to this section shall be commenced within six years of the actual discovery by the claimant or the claimant’s agent, of both of the following:

**P03** (1) The identity and the whereabouts of the artwork or other personal property.

**P04** Where there is
a possibility of misidentification of the object in question, the identity can be satisfied by the identification of facts sufficient to determine that the artwork or other personal property is likely to be the artwork or other personal property that was unlawfully taken or stolen.

**P05** (2) Information or facts that are sufficient to indicate that the claimant has a claim for a possessory interest in the artwork or other personal property that was unlawfully taken or stolen.

**P06** (c) If a claimant had actual knowledge of the facts described in subdivision (b) prior to the enactment of this section, any action brought pursuant to this section shall be commenced within of six years of actual discovery or two years from the enactment of this section, whichever is later.

**P07** (d) For purposes of this section the following definitions shall apply:

**P08** (1) “Artwork or other personal property” means any of the following:

**P09** (A) Pictures, paintings, and drawings.

**P10** (B) Statuary art and sculpture.

**P11** (C) Engravings, prints lithographs, and other works of graphic art.

**P12** (D) Applied art and original artistic assemblages and montages.

**P13** (E) Books, archives, musical instruments, musical objects, and manuscripts, including musical manuscripts and sheets, and sound, photographic,
and cinematographic archives and mediums.

**P14** (F) Sacred and ceremonial objects.

**P15** (G) Objects of cultural significance.

**P16** (2) “Political persecution” means persecution of a specific group of individuals based on their membership in a protected class under the state’s Unruh Civil Rights Act (Section 51 of the Civil Code).

**P17** (e) Notwithstanding any other provision of law or prior judicial decision, in any action brought pursuant to this section or in the Holocaust Expropriated Art Recovery Act of 2016 (HEAR) (Pub.

**P18** L. No. 114-308), California substantive law shall apply.

**P19** (f) In an action brought pursuant to this
section, where an item specified in subdivision (d) is taken or lost as a result of political persecution, clear title is not conveyed to any subsequent purchaser or owner.

**P20** Defenses that the defendant acquired the title in good faith, by acquisitive prescription, or by adverse possession, and the defense of laches do not apply to cases brought under this section.

**P21** (g) An action may be brought by a claimant who, prior to the enactment of this section, brought a claim to recover personal property that was stolen or lost due to political persecution, and the case was dismissed by a court based on any of the defenses listed in subdivision (f), or based on any procedural basis such as standing, personal jurisdiction, or subject matter jurisdiction.

**P22** Any such actions shall be commenced within two years of the effective date of this section or the
entry of a final judgment and the termination of all appeals, including any petition for a writ of certiorari, whichever is later.

**P23** (h) A prevailing plaintiff shall be entitled to reasonable attorney’s costs and fees.
-/

/-!
## Choices made where the text is open

- Subdivision (b): the six years run from the later of the two discovery dates (both facts must be discovered). I read "of both of the following" that way; the text could be read as starting at the earlier date.
- Subdivision (c): "prior to the enactment" is read as strictly before 2024-09-16, and as applying only when both facts were known before then. If only one was, I use plain (b).
- Subdivision (c) contains the words "within of six years"; I read it as "within six years".
- Subdivision (g): "two years of the effective date ... or the entry of a final judgment and termination of all appeals, whichever is later". If appeals have not ended, I treat the deadline as not yet fixed, so filing is timely.
- Deadlines are anniversary days; a filing on the last day is in time.
- Retroactive revival of claims already barred under (f) and (g) may raise constitutional issues; not modelled.
- Whether the (g) path requires the prior claim to be about the same property and same claimant is left to the header Boolean.
- Whether "claimant's agent" discovery needs separate treatment is left to the header dates.
- Whether filing on the exact anniversary (six years after discovery, or two years after enactment/final judgment) is "within" the period; the section does not say how to count the last day.
- Whether (g) is an extra option for a previously dismissed claimant or the only limit for such actions, when the (b)/(c) six-year deadline would be later than the (g) deadline.
- Under (g), when the final judgment/appeals have not yet terminated (none): whether the period is still open or only the two-years-from-effective-date limb applies.
- Whether (c) applies when only one of the two facts was known before enactment and the other only afterward (the case is treated here as (b) only, as both facts were not known before; all tests used are consistent either way).
-/

/-!
## Points a checker marked as unclear or missing

- P06 measures from 'enactment' but P22 from the 'effective date'. The file gives only the in-force date 2024-09-16, and the code uses it for both. The true enactment (signing) date could be a few days earlier. That would move the P06 cutoff and the enactment+2y deadline slightly. Using the only date in the file is a fair choice.
- when (g) applies but the prior case's final judgment and appeals have not yet ended, the code treats the action as timely (no deadline yet). 'Whichever is later' with an unknown later date supports this reading.
- P17-P20 (California substantive law applies; no clear title passes; good-faith, prescription, adverse possession, and laches defenses are barred) and P23 (fees for a prevailing plaintiff) are not modeled. These are consequences, not conditions of the two functions.
-/

namespace CaliforniaLaw.CCP.S338_2

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2024. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month 1-31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Category of the item (P08-P15, subdivision (d)(1)). -/
inductive PropertyKind where
  /-- Pictures, paintings, drawings (A). -/
  | pictures
  /-- Statuary art and sculpture (B). -/
  | sculpture
  /-- Engravings, prints, lithographs, other graphic art (C). -/
  | graphicArt
  /-- Applied art, original artistic assemblages and montages (D). -/
  | appliedArt
  /-- Books, archives, musical instruments/objects, manuscripts, sound/photographic/cinematographic archives and mediums (E). -/
  | booksArchivesMusic
  /-- Sacred and ceremonial objects (F). -/
  | sacredCeremonial
  /-- Objects of cultural significance (G). -/
  | culturalSignificance
  /-- Any other kind of property, not within the definition. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one claim. The enactment/effective date of the section is 2024-09-16. -/
structure Case where
  /-- Claimant is a California resident (P01). -/
  claimantIsCaliforniaResident : Bool := false
  /-- Claimant is an heir, trustee, assignee, or representative of the estate of a California resident (P01). -/
  claimantIsHeirEtcOfResident : Bool := false
  /-- Kind of property (P08-P15). -/
  kind : PropertyKind := PropertyKind.other
  /-- The property was taken or lost as a result of political persecution, i.e. persecution of a specific group based on membership in a class protected under the Unruh Civil Rights Act (P01, P16). -/
  lostByPoliticalPersecution : Bool := false
  /-- Date the action is (or would be) commenced (P02). -/
  filingDate : Date := {}
  /-- Date the claimant or agent actually discovered both the identity and whereabouts of the property (identity may be satisfied by facts showing it is likely the property taken); none if not yet (P03, P04). -/
  identityWhereaboutsDiscovered : Option Date := none
  /-- Date the claimant or agent actually discovered information sufficient to indicate a possessory-interest claim; none if not yet (P05). -/
  possessoryClaimDiscovered : Option Date := none
  /-- Before the enactment, the claimant brought a claim for this property that a court dismissed on a subdivision (f) defense or procedural basis such as standing or jurisdiction (P21). -/
  priorClaimDismissed : Bool := false
  /-- For such a dismissed claim, the date the final judgment was entered and all appeals (including certiorari petitions) terminated; none if not yet terminated (P22). -/
  priorFinalJudgmentAndAppealsEnded : Option Date := none
  deriving DecidableEq, Repr

/-- Whether the claimant may bring an action under subdivision (a): claimant is a California resident or an heir/trustee/assignee/representative of the estate of one, the property is within a listed category (not `other`), and it was taken or lost through political persecution. Not covered: timeliness, merits, fees. -/
/- P01: "A California resident, or an heir, trustee, assignee, or representative of the estate of a
   California resident, may bring an action for damages, other financial recovery, title, recovery,
   or ownership, of artwork or other personal property that was taken or otherwise lost as a result
   of political persecution."
   P08-P15: the listed categories (A) to (G). P16: political persecution is based on a protected class. -/
def mayBringAction (c : Case) : Bool :=
  (c.claimantIsCaliforniaResident || c.claimantIsHeirEtcOfResident) &&
  c.kind != PropertyKind.other && c.lostByPoliticalPersecution

/-- Numeric key for comparing dates (helper). -/
def dateKey (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- First date is on or before the second (helper). -/
def dateLe (a b : Date) : Bool := decide (dateKey a ≤ dateKey b)

/-- Add whole years (helper). -/
def addYears (d : Date) (n : Nat) : Date := { d with year := d.year + n }

/-- Later of two dates (helper). -/
def laterDate (a b : Date) : Date := if dateLe a b then b else a

/-- Effective date of the section (helper). -/
def enactmentDate : Date := { year := 2024, month := 9, day := 16 }

/-- Timeliness under (b) and (c) (helper). Incomplete discovery means the clock has not started. -/
/- P02: "actions brought pursuant to this section shall be commenced within six years of the actual
   discovery by the claimant or the claimant's agent, of both of the following" (P03 identity and
   whereabouts; P05 facts indicating a possessory claim).
   P06: "If a claimant had actual knowledge of the facts described in subdivision (b) prior to the
   enactment of this section, any action ... shall be commenced within of six years of actual
   discovery or two years from the enactment of this section, whichever is later."
   Reading: the six years run from the later of the two discoveries; "prior to the enactment" means
   both discoveries were before 2024-09-16; filing on the deadline day is timely. -/
def timelyUnderBC (c : Case) : Bool :=
  match c.identityWhereaboutsDiscovered, c.possessoryClaimDiscovered with
  | some a, some b =>
    let later := laterDate a b
    let base := addYears later 6
    let deadline :=
      if dateKey later < dateKey enactmentDate then laterDate base (addYears enactmentDate 2)
      else base
    dateLe c.filingDate deadline
  | _, _ => true

/-- Timeliness under (g) (helper). -/
/- P21: "An action may be brought by a claimant who, prior to the enactment of this section, brought a
   claim ... and the case was dismissed by a court based on any of the defenses listed in subdivision
   (f), or based on any procedural basis ..."
   P22: "Any such actions shall be commenced within two years of the effective date of this section or
   the entry of a final judgment and the termination of all appeals ..., whichever is later."
   Reading: two years from the later of the effective date and the end of appeals; if appeals have
   not ended there is no deadline yet. -/
def timelyUnderG (c : Case) : Bool :=
  c.priorClaimDismissed &&
  (match c.priorFinalJudgmentAndAppealsEnded with
   | some d => dateLe c.filingDate (addYears (laterDate enactmentDate d) 2)
   | none => true)

/-- Whether the action is timely: six years from the later of the two actual discovery dates (b); if both facts were actually known before 2024-09-16, the later of six years from discovery or 2024-09-16 plus two years (c); a claimant with a prior dismissed claim may alternatively file within two years of the effective date or of final judgment and termination of appeals, whichever is later (g). False if discovery of both facts has not occurred and no (g) path applies is NOT assumed: if discovery is incomplete the six-year clock has not started, so true. Not covered: eligibility. -/
/- P02, P06, P21, P22 as quoted above: timely if either the (b)/(c) path or the (g) path is met. -/
def actionIsTimely (c : Case) : Bool :=
  timelyUnderBC c || timelyUnderG c

#guard mayBringAction { claimantIsCaliforniaResident := true, kind := .pictures, lostByPoliticalPersecution := true } == true
#guard mayBringAction { claimantIsHeirEtcOfResident := true, kind := .culturalSignificance, lostByPoliticalPersecution := true } == true
#guard mayBringAction { claimantIsCaliforniaResident := true, kind := .other, lostByPoliticalPersecution := true } == false
#guard mayBringAction { claimantIsCaliforniaResident := true, kind := .sculpture, lostByPoliticalPersecution := false } == false
#guard mayBringAction { kind := .sculpture, lostByPoliticalPersecution := true } == false
#guard actionIsTimely { filingDate := { year := 2026, month := 9, day := 16 }, identityWhereaboutsDiscovered := some { year := 2020 }, possessoryClaimDiscovered := some { year := 2020 } } == true
#guard actionIsTimely { filingDate := { year := 2026, month := 9, day := 17 }, identityWhereaboutsDiscovered := some { year := 2020 }, possessoryClaimDiscovered := some { year := 2020 } } == false
#guard actionIsTimely { filingDate := { year := 2030, month := 10, day := 1 }, identityWhereaboutsDiscovered := some { year := 2024, month := 10, day := 1 }, possessoryClaimDiscovered := some { year := 2024, month := 10, day := 1 } } == true
#guard actionIsTimely { filingDate := { year := 2030, month := 10, day := 2 }, identityWhereaboutsDiscovered := some { year := 2024, month := 10, day := 1 }, possessoryClaimDiscovered := some { year := 2024, month := 10, day := 1 } } == false
#guard actionIsTimely { filingDate := { year := 2030, month := 10, day := 2 }, identityWhereaboutsDiscovered := some { year := 2018 }, possessoryClaimDiscovered := some { year := 2024, month := 10, day := 1 } } == false
#guard actionIsTimely { filingDate := { year := 2040 }, identityWhereaboutsDiscovered := some { year := 2000 }, possessoryClaimDiscovered := none } == true
#guard actionIsTimely { filingDate := { year := 2040 } } == true
#guard actionIsTimely { filingDate := { year := 2027 }, identityWhereaboutsDiscovered := some { year := 2000 }, possessoryClaimDiscovered := some { year := 2000 }, priorClaimDismissed := true, priorFinalJudgmentAndAppealsEnded := some { year := 2025 } } == true
#guard actionIsTimely { filingDate := { year := 2027, day := 2 }, identityWhereaboutsDiscovered := some { year := 2000 }, possessoryClaimDiscovered := some { year := 2000 }, priorClaimDismissed := true, priorFinalJudgmentAndAppealsEnded := some { year := 2025 } } == false
#guard actionIsTimely { filingDate := { year := 2027 }, identityWhereaboutsDiscovered := some { year := 2000 }, possessoryClaimDiscovered := some { year := 2000 }, priorClaimDismissed := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- resident, painting, persecution (P01 P09 P16): all conditions of (a) met
#guard (mayBringAction {claimantIsCaliforniaResident := true, kind := PropertyKind.pictures, lostByPoliticalPersecution := true} == true)

-- heir of resident, sculpture (P01 P10): heir of a California resident may sue
#guard (mayBringAction {claimantIsHeirEtcOfResident := true, kind := PropertyKind.sculpture, lostByPoliticalPersecution := true} == true)

-- neither resident nor heir (P01): claimant must be resident or heir etc. of one
#guard (mayBringAction {kind := PropertyKind.pictures, lostByPoliticalPersecution := true} == false)

-- other kind of property (P01 P08): not within the definition of artwork or other personal property
#guard (mayBringAction {claimantIsCaliforniaResident := true, kind := PropertyKind.other, lostByPoliticalPersecution := true} == false)

-- not lost by persecution (P01 P16): must be taken or lost as a result of political persecution
#guard (mayBringAction {claimantIsCaliforniaResident := true, kind := PropertyKind.pictures, lostByPoliticalPersecution := false} == false)

-- objects of cultural significance (P01 P15): category (G)
#guard (mayBringAction {claimantIsCaliforniaResident := true, kind := PropertyKind.culturalSignificance, lostByPoliticalPersecution := true} == true)

-- sacred objects, heir and resident (P01 P14): category (F)
#guard (mayBringAction {claimantIsCaliforniaResident := true, claimantIsHeirEtcOfResident := true, kind := PropertyKind.sacredCeremonial, lostByPoliticalPersecution := true} == true)

-- no discovery yet (P02): six-year clock not started
#guard (actionIsTimely {filingDate := (⟨2099, 1, 1⟩ : Date)} == true)

-- only one fact discovered (P02 P03 P05): discovery of both is required to start clock
#guard (actionIsTimely {filingDate := (⟨2099, 1, 1⟩ : Date), identityWhereaboutsDiscovered := some (⟨2000, 1, 1⟩ : Date)} == true)

-- old discovery, filed day before enactment+2y (P06): known before enactment: later of 2016-01-01 and 2026-09-16
#guard (actionIsTimely {filingDate := (⟨2026, 9, 15⟩ : Date), identityWhereaboutsDiscovered := some (⟨2010, 1, 1⟩ : Date), possessoryClaimDiscovered := some (⟨2010, 1, 1⟩ : Date)} == true)

-- old discovery, filed day after enactment+2y (P06): past 2026-09-16 and past 2016-01-01
#guard (actionIsTimely {filingDate := (⟨2026, 9, 17⟩ : Date), identityWhereaboutsDiscovered := some (⟨2010, 1, 1⟩ : Date), possessoryClaimDiscovered := some (⟨2010, 1, 1⟩ : Date)} == false)

-- both pre-enactment, later 2021, within six years (P02 P06): later discovery 2021-01-01 + 6y = 2027-01-01, later than 2026-09-16
#guard (actionIsTimely {filingDate := (⟨2026, 12, 31⟩ : Date), identityWhereaboutsDiscovered := some (⟨2010, 1, 1⟩ : Date), possessoryClaimDiscovered := some (⟨2021, 1, 1⟩ : Date)} == true)

-- both pre-enactment, later 2021, past six years (P02 P06): after 2027-01-01
#guard (actionIsTimely {filingDate := (⟨2027, 1, 2⟩ : Date), identityWhereaboutsDiscovered := some (⟨2010, 1, 1⟩ : Date), possessoryClaimDiscovered := some (⟨2021, 1, 1⟩ : Date)} == false)

-- one fact after enactment, within six years (P02): both discovered 2025-01-01; deadline 2031-01-01
#guard (actionIsTimely {filingDate := (⟨2030, 12, 31⟩ : Date), identityWhereaboutsDiscovered := some (⟨2010, 1, 1⟩ : Date), possessoryClaimDiscovered := some (⟨2025, 1, 1⟩ : Date)} == true)

-- one fact after enactment, past six years (P02): past 2031-01-01
#guard (actionIsTimely {filingDate := (⟨2031, 1, 2⟩ : Date), identityWhereaboutsDiscovered := some (⟨2025, 1, 1⟩ : Date), possessoryClaimDiscovered := some (⟨2010, 1, 1⟩ : Date)} == false)

-- discovered day before enactment, inside six years (P02 P06): later of 2030-09-15 and 2026-09-16
#guard (actionIsTimely {filingDate := (⟨2030, 9, 14⟩ : Date), identityWhereaboutsDiscovered := some (⟨2024, 9, 15⟩ : Date), possessoryClaimDiscovered := some (⟨2024, 9, 15⟩ : Date)} == true)

-- discovered day before enactment, past six years (P02 P06): past 2030-09-15
#guard (actionIsTimely {filingDate := (⟨2030, 9, 17⟩ : Date), identityWhereaboutsDiscovered := some (⟨2024, 9, 15⟩ : Date), possessoryClaimDiscovered := some (⟨2024, 9, 15⟩ : Date)} == false)

-- discovered on enactment day, filed 2028 (P02): within six years of 2024-09-16
#guard (actionIsTimely {filingDate := (⟨2028, 1, 1⟩ : Date), identityWhereaboutsDiscovered := some (⟨2024, 9, 16⟩ : Date), possessoryClaimDiscovered := some (⟨2024, 9, 16⟩ : Date)} == true)

-- prior dismissal, within 2y of final judgment (P21 P22): The section took effect on 2024-09-16, and appeals on the dismissed claim ended on 2025-06-01. The later of the two is 2025-06-01, so the deadline is 2027-06-01. The filing on 2027-05-31 is within that window, so the action is timely under (g), even though it is too late under (c).
#guard (actionIsTimely {filingDate := (⟨2027, 5, 31⟩ : Date), identityWhereaboutsDiscovered := some (⟨2000, 1, 1⟩ : Date), possessoryClaimDiscovered := some (⟨2000, 1, 1⟩ : Date), priorClaimDismissed := true, priorFinalJudgmentAndAppealsEnded := some (⟨2025, 6, 1⟩ : Date)} == true)

-- prior dismissal, past 2y of final judgment (P21 P22 P06): past 2027-06-01; (c) deadline 2026-09-16 also passed
#guard (actionIsTimely {filingDate := (⟨2027, 6, 2⟩ : Date), identityWhereaboutsDiscovered := some (⟨2000, 1, 1⟩ : Date), possessoryClaimDiscovered := some (⟨2000, 1, 1⟩ : Date), priorClaimDismissed := true, priorFinalJudgmentAndAppealsEnded := some (⟨2025, 6, 1⟩ : Date)} == false)

-- same filing without prior dismissal (P06 P21): (g) needs a prior dismissed claim; (c) deadline 2026-09-16 passed
#guard (actionIsTimely {filingDate := (⟨2027, 5, 31⟩ : Date), identityWhereaboutsDiscovered := some (⟨2000, 1, 1⟩ : Date), possessoryClaimDiscovered := some (⟨2000, 1, 1⟩ : Date), priorFinalJudgmentAndAppealsEnded := some (⟨2025, 6, 1⟩ : Date)} == false)

-- prior dismissal, old judgment, before effective+2y (P22 P06): later of 2026-09-16 and 2017-01-01
#guard (actionIsTimely {filingDate := (⟨2026, 9, 15⟩ : Date), identityWhereaboutsDiscovered := some (⟨2000, 1, 1⟩ : Date), possessoryClaimDiscovered := some (⟨2000, 1, 1⟩ : Date), priorClaimDismissed := true, priorFinalJudgmentAndAppealsEnded := some (⟨2015, 1, 1⟩ : Date)} == true)

-- prior dismissal, old judgment, after effective+2y (P22 P06): past 2026-09-16
#guard (actionIsTimely {filingDate := (⟨2026, 9, 17⟩ : Date), identityWhereaboutsDiscovered := some (⟨2000, 1, 1⟩ : Date), possessoryClaimDiscovered := some (⟨2000, 1, 1⟩ : Date), priorClaimDismissed := true, priorFinalJudgmentAndAppealsEnded := some (⟨2015, 1, 1⟩ : Date)} == false)

end CaliforniaLaw.CCP.S338_2
