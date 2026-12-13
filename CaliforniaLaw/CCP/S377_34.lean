/-!
# Code of Civil Procedure § 377.34

Status: **passed**

## The law

Stats. 2023, Ch. 131, Sec. 18 (AB 1754, 2023-24 session). In force from 2024-01-01.

**P01** (a) In an action or proceeding by a decedent’s personal representative or successor in interest on the decedent’s cause of action, the damages recoverable are limited to the loss or damage that the decedent sustained or incurred before death, including any penalties or punitive or exemplary damages that the decedent would have been entitled to recover had the decedent lived, and do not include damages for pain, suffering, or disfigurement.

**P02** (b) Notwithstanding subdivision (a), in an action or proceeding by a decedent’s personal representative or successor in interest on the decedent’s cause of action, the damages recoverable may include damages for pain, suffering, or disfigurement if the action or proceeding was granted a preference pursuant to Section 36 before
January 1, 2022, or was filed on or after January 1, 2022, and before January 1, 2026.

**P03** (c) A plaintiff who recovers damages pursuant to subdivision (b) between January 1, 2022, and January 1, 2025, inclusive, shall, within 60 days after obtaining a judgment, consent judgment, or court-approved settlement agreement entitling the plaintiff to the damages, submit to the Judicial Council a copy of the judgment, consent judgment, or court-approved settlement agreement, along with a cover sheet detailing all of the following information:

**P04** (1) The date the action was filed.

**P05** (2) The date of the final disposition of the action.

**P06** (3) The amount and type of damages awarded, including economic damages and damages for pain, suffering, or disfigurement.

**P07** (d) (1) On or before January 1, 2025, the Judicial Council shall transmit to the Legislature a report detailing the information received pursuant to subdivision (c) for all judgments, consent judgments, or court-approved settlement agreements rendered from January 1, 2022, to July 31, 2024, inclusive, in which damages were recovered pursuant to subdivision (b).

**P08** The report shall comply with Section 9795 of the Government Code.

**P09** (2) This subdivision shall become inoperative on January 1, 2029, pursuant to Section 10231.5 of the Government Code.

**P10** (e) Nothing in this section alters Section 3333.2 of the Civil Code.

**P11** (f) Nothing in this section affects claims brought pursuant to Chapter 11 (commencing with Section 15600) of Part 3 of Division
9 of the Welfare and Institutions Code.
-/

/-!
## Choices made where the text is open

- Does "before January 1, 2026" in (b) also limit the preference limb, or only the filing limb? I read it as limiting only the filing limb.
- Is the date of "recovery" in (c) the judgment/settlement date (judgmentOn)? I assumed yes.
- Does "recovers damages pursuant to subdivision (b)" require a positive pain/suffering amount? I assumed yes.
- Header may lack a fact: whether pain damages were actually awarded versus merely sought (the field is "sought or awarded"). Also no field for the date of final disposition or cover-sheet submission.
- Is the 60-day deadline something to model? The header offers no submission date, so it is not modelled.
- Whether a plaintiff in an eligible (b) action who recovers zero pain, suffering or disfigurement damages "recovers damages pursuant to subdivision (b)" and must submit to the Judicial Council.
- Whether the date of "recovery" in (c) is the judgment date or the date money is actually received.
-/

/-!
## Points a checker marked as unclear or missing

- P11 'Nothing in this section affects' elder-abuse claims. The code returns none, meaning the section gives no answer. That is a fair reading.
- P03 'recovers damages pursuant to subdivision (b)'. The code takes this as eligible plus a positive pain/suffering amount, with the recovery date taken as the judgment date. That is a fair reading.
- the 60-day submission deadline (P03), the cover-sheet contents (P04-P06), and the Judicial Council report and its 2029 sunset (P07-P09) are not modeled.
- P10 (Civ. Code 3333.2 not altered) is not modeled. A cap on pain/suffering damages from that section could change the amount, and the facts cannot express it.
-/

namespace CaliforniaLaw.CCP.S377_34

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2022. -/
  year : Nat := 0
  /-- Month, 1 to 12. -/
  month : Nat := 1
  /-- Day of month, 1 to 31. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- One action on a decedent's cause of action (CCP 377.34). -/
structure Case where
  /-- The action is brought by the decedent's personal representative or successor in interest on the decedent's cause of action (P01). -/
  byRepresentativeOrSuccessor : Bool := false
  /-- The claim is brought under Welfare and Institutions Code Division 9, Part 3, Chapter 11 (section 15600 ff.); this section does not affect such claims (P11). -/
  isElderAbuseClaim : Bool := false
  /-- Loss or damage the decedent sustained before death, in cents (P01). -/
  lossBeforeDeathCents : Nat := 0
  /-- Penalties or punitive or exemplary damages the decedent would have been entitled to recover had the decedent lived, in cents (P01). -/
  penaltiesPunitiveCents : Nat := 0
  /-- Damages for pain, suffering or disfigurement sought or awarded, in cents (P01, P02). -/
  painSufferingCents : Nat := 0
  /-- Date the action was granted a preference under Section 36, if ever (P02). -/
  preferenceGrantedOn : Option Date := none
  /-- Date the action was filed (P02, P04). -/
  filedOn : Date := {}
  /-- Date a judgment, consent judgment or court-approved settlement entitling the plaintiff to damages was obtained, if any (P03). -/
  judgmentOn : Option Date := none
  deriving DecidableEq, Repr

/-- Helper: a date as a comparable number (year, month, day). -/
def dateNum (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Helper: subdivision (b) eligibility for pain, suffering or disfigurement damages.
"if the action or proceeding was granted a preference pursuant to Section 36 before
January 1, 2022, or was filed on or after January 1, 2022, and before January 1, 2026."
Reading: "and before January 1, 2026" limits the filing limb only. -/
def painEligible (c : Case) : Bool :=
  (match c.preferenceGrantedOn with
    | some d => dateNum d < 20220101
    | none => false)
  || (dateNum c.filedOn >= 20220101 && dateNum c.filedOn < 20260101)

/-- "the damages recoverable are limited to the loss or damage that the decedent sustained or
incurred before death, including any penalties or punitive or exemplary damages ... and do not
include damages for pain, suffering, or disfigurement." (a)
"Notwithstanding subdivision (a) ... the damages recoverable may include damages for pain,
suffering, or disfigurement if ..." (b)
"Nothing in this section affects claims brought pursuant to Chapter 11 ..." (f) -> none. -/
def recoverableDamagesCents (c : Case) : Option Nat :=
  if c.byRepresentativeOrSuccessor && !c.isElderAbuseClaim then
    some (c.lossBeforeDeathCents + c.penaltiesPunitiveCents
      + (if painEligible c then c.painSufferingCents else 0))
  else none

/-- "A plaintiff who recovers damages pursuant to subdivision (b) between January 1, 2022, and
January 1, 2025, inclusive, shall, within 60 days after obtaining a judgment ... submit ..."
Reading: recovery date = judgment date; "recovers damages under (b)" = eligible and positive
pain amount. -/
def mustSubmitToJudicialCouncil (c : Case) : Bool :=
  c.byRepresentativeOrSuccessor && !c.isElderAbuseClaim && painEligible c
  && c.painSufferingCents > 0
  && (match c.judgmentOn with
      | some d => dateNum d >= 20220101 && dateNum d <= 20250101
      | none => false)

#guard recoverableDamagesCents {} == none
#guard recoverableDamagesCents { byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 100, penaltiesPunitiveCents := 50, painSufferingCents := 20, filedOn := { year := 2021, month := 12, day := 31 } } == some 150
#guard recoverableDamagesCents { byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 100, painSufferingCents := 20, filedOn := { year := 2022, month := 1, day := 1 } } == some 120
#guard recoverableDamagesCents { byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 100, painSufferingCents := 20, filedOn := { year := 2025, month := 12, day := 31 } } == some 120
#guard recoverableDamagesCents { byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 100, painSufferingCents := 20, filedOn := { year := 2026, month := 1, day := 1 } } == some 100
#guard recoverableDamagesCents { byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 100, painSufferingCents := 20, filedOn := { year := 2020, month := 5, day := 1 }, preferenceGrantedOn := some { year := 2021, month := 12, day := 31 } } == some 120
#guard recoverableDamagesCents { byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 100, painSufferingCents := 20, filedOn := { year := 2020, month := 5, day := 1 }, preferenceGrantedOn := some { year := 2022, month := 1, day := 1 } } == some 100
#guard recoverableDamagesCents { byRepresentativeOrSuccessor := true, isElderAbuseClaim := true, lossBeforeDeathCents := 100 } == none
#guard mustSubmitToJudicialCouncil { byRepresentativeOrSuccessor := true, painSufferingCents := 20, filedOn := { year := 2022, month := 3, day := 1 }, judgmentOn := some { year := 2025, month := 1, day := 1 } } == true
#guard mustSubmitToJudicialCouncil { byRepresentativeOrSuccessor := true, painSufferingCents := 20, filedOn := { year := 2022, month := 3, day := 1 }, judgmentOn := some { year := 2025, month := 1, day := 2 } } == false
#guard mustSubmitToJudicialCouncil { byRepresentativeOrSuccessor := true, painSufferingCents := 20, filedOn := { year := 2022, month := 3, day := 1 }, judgmentOn := some { year := 2022, month := 1, day := 1 } } == true
#guard mustSubmitToJudicialCouncil { byRepresentativeOrSuccessor := true, painSufferingCents := 20, filedOn := { year := 2021, month := 3, day := 1 }, judgmentOn := some { year := 2021, month := 12, day := 31 } } == false
#guard mustSubmitToJudicialCouncil { byRepresentativeOrSuccessor := true, painSufferingCents := 0, filedOn := { year := 2022, month := 3, day := 1 }, judgmentOn := some { year := 2023, month := 1, day := 1 } } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- filed 2021-12-31 no preference (P01 P02): 1000 + 500; pain excluded
#guard (recoverableDamagesCents {byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 1000, penaltiesPunitiveCents := 500, painSufferingCents := 2000, filedOn := (⟨2021, 12, 31⟩ : Date)} == some 1500)

-- filed 2022-01-01 (P02): on or after 2022-01-01; 1000+500+2000
#guard (recoverableDamagesCents {byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 1000, penaltiesPunitiveCents := 500, painSufferingCents := 2000, filedOn := (⟨2022, 1, 1⟩ : Date)} == some 3500)

-- filed 2025-12-31 (P02): before 2026-01-01
#guard (recoverableDamagesCents {byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 1000, penaltiesPunitiveCents := 500, painSufferingCents := 2000, filedOn := (⟨2025, 12, 31⟩ : Date)} == some 3500)

-- filed 2026-01-01 (P01 P02): not before 2026
#guard (recoverableDamagesCents {byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 1000, penaltiesPunitiveCents := 500, painSufferingCents := 2000, filedOn := (⟨2026, 1, 1⟩ : Date)} == some 1500)

-- preference 2021-12-31, filed 2020 (P02): preference before 2022
#guard (recoverableDamagesCents {byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 1000, penaltiesPunitiveCents := 500, painSufferingCents := 2000, filedOn := (⟨2020, 5, 1⟩ : Date), preferenceGrantedOn := some (⟨2021, 12, 31⟩ : Date)} == some 3500)

-- preference 2022-01-01, filed 2020 (P01 P02): preference not before 2022, filed before 2022
#guard (recoverableDamagesCents {byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 1000, penaltiesPunitiveCents := 500, painSufferingCents := 2000, filedOn := (⟨2020, 5, 1⟩ : Date), preferenceGrantedOn := some (⟨2022, 1, 1⟩ : Date)} == some 1500)

-- not representative or successor (P01): section does not govern
#guard (recoverableDamagesCents {byRepresentativeOrSuccessor := false, lossBeforeDeathCents := 1000, filedOn := (⟨2023, 1, 1⟩ : Date)} == (none : Option Nat))

-- elder abuse claim (P11): section does not affect such claims
#guard (recoverableDamagesCents {byRepresentativeOrSuccessor := true, isElderAbuseClaim := true, lossBeforeDeathCents := 1000, filedOn := (⟨2023, 1, 1⟩ : Date)} == (none : Option Nat))

-- no pain, filed 2019 (P01): loss plus penalties
#guard (recoverableDamagesCents {byRepresentativeOrSuccessor := true, lossBeforeDeathCents := 7000, penaltiesPunitiveCents := 3000, filedOn := (⟨2019, 6, 1⟩ : Date)} == some 10000)

-- submit: judgment 2025-01-01 (P02 P03): inclusive end date
#guard (mustSubmitToJudicialCouncil {byRepresentativeOrSuccessor := true, painSufferingCents := 2000, filedOn := (⟨2022, 3, 1⟩ : Date), judgmentOn := some (⟨2025, 1, 1⟩ : Date)} == true)

-- submit: judgment 2025-01-02 (P03): after window
#guard (mustSubmitToJudicialCouncil {byRepresentativeOrSuccessor := true, painSufferingCents := 2000, filedOn := (⟨2022, 3, 1⟩ : Date), judgmentOn := some (⟨2025, 1, 2⟩ : Date)} == false)

-- submit: judgment 2024-12-31 (P03): within window
#guard (mustSubmitToJudicialCouncil {byRepresentativeOrSuccessor := true, painSufferingCents := 2000, filedOn := (⟨2022, 3, 1⟩ : Date), judgmentOn := some (⟨2024, 12, 31⟩ : Date)} == true)

-- submit: preference case judgment 2022-01-01 (P02 P03): inclusive start
#guard (mustSubmitToJudicialCouncil {byRepresentativeOrSuccessor := true, painSufferingCents := 2000, filedOn := (⟨2019, 3, 1⟩ : Date), preferenceGrantedOn := some (⟨2021, 6, 1⟩ : Date), judgmentOn := some (⟨2022, 1, 1⟩ : Date)} == true)

-- submit: preference case judgment 2021-12-31 (P03): before window
#guard (mustSubmitToJudicialCouncil {byRepresentativeOrSuccessor := true, painSufferingCents := 2000, filedOn := (⟨2019, 3, 1⟩ : Date), preferenceGrantedOn := some (⟨2021, 6, 1⟩ : Date), judgmentOn := some (⟨2021, 12, 31⟩ : Date)} == false)

-- submit: no judgment (P03): nothing obtained
#guard (mustSubmitToJudicialCouncil {byRepresentativeOrSuccessor := true, painSufferingCents := 2000, filedOn := (⟨2022, 3, 1⟩ : Date)} == false)

-- submit: not eligible under (b) (P02 P03): no pain damages recovered under (b)
#guard (mustSubmitToJudicialCouncil {byRepresentativeOrSuccessor := true, painSufferingCents := 2000, filedOn := (⟨2021, 6, 1⟩ : Date), judgmentOn := some (⟨2023, 1, 1⟩ : Date)} == false)

end CaliforniaLaw.CCP.S377_34
