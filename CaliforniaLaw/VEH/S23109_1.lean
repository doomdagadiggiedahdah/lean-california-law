/-!
# Vehicle Code § 23109.1

Status: **passed**

## The law

Stats. 2011, Ch. 15, Sec. 612 (AB 109, 2011-12 session). In force from 2011-10-01.

**P01** (a) A person convicted of engaging in a motor vehicle speed contest in violation of subdivision (a) of Section 23109 that proximately causes one or more of the injuries specified in subdivision (b) to a person other than the driver, shall be punished by imprisonment pursuant to subdivision (h) of Section 1170 of the Penal Code, or by imprisonment in a county jail for not less than 30 days nor more than six months, or by a fine of not less than five hundred dollars ($500) nor more than one thousand dollars ($1,000), or by both that fine and imprisonment.

**P02** (b) This section applies to all of the following injuries:

**P03** (1) A
loss of consciousness.

**P04** (2) A concussion.
(3) A bone fracture.

**P05** (4) A protracted loss or impairment of function of a bodily member or organ.

**P06** (5) A wound requiring extensive suturing.

**P07** (6) A serious disfigurement.

**P08** (7) Brain injury.
(8) Paralysis.

**P09** (c) This section does not preclude or prohibit prosecution under any other provision of law.
-/

/-!
## Choices made where the text is open

- P01: punishments are alternatives ("or ... or ... or both"), so the 30-day minimum is a floor only if county jail is the penalty chosen; it is reported whenever the section applies. Please confirm.
- P01: the Penal Code 1170(h) imprisonment alternative is not modelled.
- Whether "protracted", "extensive" and "serious" (P05-P07) are met is for a court; the Injury type already carries that finding.
- P09: other prosecutions remain possible; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- the code has no output for the 1170(h) imprisonment option or the six-month jail maximum. It does not get either wrong.
-/

namespace CaliforniaLaw.VEH.S23109_1

/-- Kinds of injury (P02-P08). `other` is any injury not listed. -/
inductive Injury where
  /-- Loss of consciousness (P03). -/
  | lossOfConsciousness
  /-- Concussion (P04). -/
  | concussion
  /-- Bone fracture (P04). -/
  | boneFracture
  /-- Protracted loss or impairment of function of a bodily member or organ (P05). -/
  | protractedLossOfFunction
  /-- Wound requiring extensive suturing (P06). -/
  | woundExtensiveSuturing
  /-- Serious disfigurement (P07). -/
  | seriousDisfigurement
  /-- Brain injury (P08). -/
  | brainInjury
  /-- Paralysis (P08). -/
  | paralysis
  /-- Any other injury, not listed in subdivision (b). -/
  | other
  deriving DecidableEq, Repr

/-- A person convicted in a speed contest matter (Vehicle Code 23109.1). -/
structure Case where
  /-- The person was convicted of engaging in a motor vehicle speed contest in violation of Vehicle Code 23109(a) (P01). -/
  convictedOfSpeedContest : Bool := false
  /-- Injuries proximately caused by the speed contest to a person other than the driver (P01). Injuries to the driver are not listed here. -/
  injuriesToOthers : List Injury := []
  deriving DecidableEq, Repr

-- (b) "This section applies to all of the following injuries: loss of consciousness; concussion;
-- bone fracture; protracted loss or impairment of function of a bodily member or organ; wound
-- requiring extensive suturing; serious disfigurement; brain injury; paralysis."
def isListedInjury (i : Injury) : Bool :=
  match i with
  | Injury.other => false
  | _ => true

/-- True when this section's punishment applies: conviction plus at least one listed injury proximately caused to a person other than the driver (P01-P02). Does NOT cover other prosecutions, which remain possible (P09). -/
-- (a) "A person convicted of engaging in a motor vehicle speed contest ... that proximately
-- causes one or more of the injuries specified in subdivision (b) to a person other than the driver"
def sectionApplies (c : Case) : Bool :=
  c.convictedOfSpeedContest && c.injuriesToOthers.any isListedInjury

/-- Maximum fine in cents under this section (P01), $1,000 = 100000; 0 if the section does not apply. Does NOT cover jail terms. -/
-- "nor more than one thousand dollars ($1,000)"
def maxFineCents (c : Case) : Nat :=
  if sectionApplies c then 100000 else 0

/-- Minimum fine in cents under this section (P01), $500 = 50000; 0 if the section does not apply. Does NOT cover jail terms. -/
-- "a fine of not less than five hundred dollars ($500)"
def minFineCents (c : Case) : Nat :=
  if sectionApplies c then 50000 else 0

/-- Minimum county jail term in days under this section (P01), 30; 0 if the section does not apply. -/
-- "imprisonment in a county jail for not less than 30 days nor more than six months"
def minCountyJailDays (c : Case) : Nat :=
  if sectionApplies c then 30 else 0

#guard sectionApplies ({} : Case) = false
#guard sectionApplies ({ convictedOfSpeedContest := true } : Case) = false
#guard sectionApplies ({ convictedOfSpeedContest := true, injuriesToOthers := [Injury.other] } : Case) = false
#guard sectionApplies ({ convictedOfSpeedContest := true, injuriesToOthers := [Injury.boneFracture] } : Case) = true
#guard sectionApplies ({ convictedOfSpeedContest := true, injuriesToOthers := [Injury.other, Injury.paralysis] } : Case) = true
#guard sectionApplies ({ injuriesToOthers := [Injury.boneFracture] } : Case) = false
#guard sectionApplies ({ convictedOfSpeedContest := true, injuriesToOthers := [Injury.lossOfConsciousness, Injury.concussion, Injury.protractedLossOfFunction, Injury.woundExtensiveSuturing, Injury.seriousDisfigurement, Injury.brainInjury] } : Case) = true
#guard maxFineCents ({ convictedOfSpeedContest := true, injuriesToOthers := [Injury.concussion] } : Case) = 100000
#guard minFineCents ({ convictedOfSpeedContest := true, injuriesToOthers := [Injury.concussion] } : Case) = 50000
#guard minCountyJailDays ({ convictedOfSpeedContest := true, injuriesToOthers := [Injury.concussion] } : Case) = 30
#guard maxFineCents ({} : Case) = 0
#guard minFineCents ({} : Case) = 0
#guard minCountyJailDays ({ convictedOfSpeedContest := true, injuriesToOthers := [Injury.other] } : Case) = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- loss of consciousness (P01 P03): listed (1)
#guard (sectionApplies {convictedOfSpeedContest := true, injuriesToOthers := [Injury.lossOfConsciousness]} == true)

-- concussion (P04): listed (2)
#guard (sectionApplies {convictedOfSpeedContest := true, injuriesToOthers := [Injury.concussion]} == true)

-- bone fracture (P04): listed (3)
#guard (sectionApplies {convictedOfSpeedContest := true, injuriesToOthers := [Injury.boneFracture]} == true)

-- protracted loss of function (P05): listed (4)
#guard (sectionApplies {convictedOfSpeedContest := true, injuriesToOthers := [Injury.protractedLossOfFunction]} == true)

-- extensive suturing (P06): listed (5)
#guard (sectionApplies {convictedOfSpeedContest := true, injuriesToOthers := [Injury.woundExtensiveSuturing]} == true)

-- serious disfigurement (P07): listed (6)
#guard (sectionApplies {convictedOfSpeedContest := true, injuriesToOthers := [Injury.seriousDisfigurement]} == true)

-- brain injury (P08): listed (7)
#guard (sectionApplies {convictedOfSpeedContest := true, injuriesToOthers := [Injury.brainInjury]} == true)

-- paralysis (P08): listed (8)
#guard (sectionApplies {convictedOfSpeedContest := true, injuriesToOthers := [Injury.paralysis]} == true)

-- unlisted injury only (P02): not one of the listed injuries
#guard (sectionApplies {convictedOfSpeedContest := true, injuriesToOthers := [Injury.other]} == false)

-- no injuries (P01): must cause one or more listed injuries
#guard (sectionApplies {convictedOfSpeedContest := true, injuriesToOthers := []} == false)

-- not convicted, fracture (P01): requires conviction
#guard (sectionApplies {convictedOfSpeedContest := false, injuriesToOthers := [Injury.boneFracture]} == false)

-- unlisted plus listed (P01 P02): one or more listed injuries
#guard (sectionApplies {convictedOfSpeedContest := true, injuriesToOthers := [Injury.other, Injury.paralysis]} == true)

-- max fine when applies (P01): $1,000
#guard (maxFineCents {convictedOfSpeedContest := true, injuriesToOthers := [Injury.concussion]} == 100000)

-- min fine when applies (P01): $500
#guard (minFineCents {convictedOfSpeedContest := true, injuriesToOthers := [Injury.concussion]} == 50000)

-- min jail when applies (P01): 30 days
#guard (minCountyJailDays {convictedOfSpeedContest := true, injuriesToOthers := [Injury.concussion]} == 30)

-- max fine 0 when only unlisted injury (P01 P02): section does not apply
#guard (maxFineCents {convictedOfSpeedContest := true, injuriesToOthers := [Injury.other]} == 0)

-- min fine 0 when not convicted (P01): section does not apply
#guard (minFineCents {convictedOfSpeedContest := false, injuriesToOthers := [Injury.brainInjury]} == 0)

-- min jail 0 when no injury (P01): section does not apply
#guard (minCountyJailDays {convictedOfSpeedContest := true} == 0)

-- multiple listed injuries: same fine range (P01): range does not multiply
#guard ((minFineCents {convictedOfSpeedContest := true, injuriesToOthers := [Injury.paralysis, Injury.boneFracture]} == 50000 && maxFineCents {convictedOfSpeedContest := true, injuriesToOthers := [Injury.paralysis, Injury.boneFracture]} == 100000) == true)

end CaliforniaLaw.VEH.S23109_1
