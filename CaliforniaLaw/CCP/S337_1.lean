/-!
# Code of Civil Procedure § 337.1

Status: **passed**

## The law

Stats. 1967, Ch. 1326. In force from between 1967-01-01 and 1969-01-01 (exact day not in files).

**P01** (a) Except as otherwise provided in this section, no action shall be brought to recover damages from any person performing or furnishing the design, specifications, surveying, planning, supervision or observation of construction or construction of an improvement to real property more than four years after the substantial completion of such improvement for any of the following:

**P02** (1) Any patent deficiency in the design, specifications, surveying, planning, supervision or observation of construction or construction of an improvement to, or survey of, real property;

**P03** (2) Injury to property, real or personal, arising out of any such patent deficiency; or

**P04** (3) Injury to the person or for wrongful death arising out of any such patent deficiency.

**P05** (b) If, by reason of such patent deficiency, an injury to property or the person or an injury causing wrongful death occurs during the fourth year after such substantial completion, an action in tort to recover damages for such an injury or wrongful death may be brought within one year after the date on which such injury occurred, irrespective of the date of death, but in no event may such an action be brought more than five years after the substantial completion of construction of such improvement.

**P06** (c) Nothing in this section shall be construed as extending the period prescribed
by the laws of this state for the bringing of any action.

**P07** (d) The limitation prescribed by this section shall not be asserted by way of defense by any person in actual possession or the control, as owner, tenant or otherwise, of such an improvement at the time any deficiency in such an improvement constitutes the proximate cause of the injury or death for which it is proposed to bring an action.

**P08** (e) As used in this section, “patent deficiency” means a deficiency which is apparent by reasonable inspection.

**P09** (f) Subdivisions (a) and (b) shall not apply to any owner-occupied single-unit residence.
-/

/-!
## Choices made where the text is open

- "During the fourth year after such substantial completion": I read it as from the third anniversary of completion (inclusive) to the fourth anniversary (exclusive). An injury exactly on the fourth anniversary is in the fifth year.
- "More than four years after": filing exactly on the fourth anniversary is not barred.
- (b) applies only to injury claims (property or person) with an injury date; a claim for the deficiency itself gets no extension.
- (b) "within one year after the date on which such injury occurred": filing on the first anniversary of the injury is allowed. The five-year cap never binds under my reading.
- Latent (non-patent) deficiencies: this section does not bar them; other limitation periods are not modelled. Is that intended?
- (c) says the section does not extend other periods; (b) could therefore not extend beyond any other shorter period. Not modelled.
- (d): I read the possession-or-control exception as removing the bar entirely.
- Leap-day anniversaries are compared by month and day, so a Feb 29 deadline falls at the end of February in non-leap years.
- Filing exactly on the fourth anniversary of completion (whether that is "more than four years after").
- Filing exactly one year after a fourth-year injury, or an injury exactly on an anniversary date (boundaries of "during the fourth year" and "within one year").
- Effect of defendant possession/control (P07) on a claim for the deficiency itself where no injury occurred.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats the 'fourth year after substantial completion' as running from the 3rd anniversary (inclusive) to the 4th anniversary (exclusive). An injury exactly on the 4th anniversary therefore gets no extension. Counting the year as starting the day after the 3rd anniversary and ending on the 4th is also reasonable.
- Anniversary arithmetic for a Feb 29 date produces Feb 29 in a non-leap year. The lexicographic comparison treats Mar 1 as later, which is a defensible reading of 'one year after'.
-/

namespace CaliforniaLaw.CCP.S337_1

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat
  /-- Month 1-12. -/
  month : Nat
  /-- Day 1-31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- What the action seeks damages for (P02-P04). -/
inductive ClaimKind where
  /-- The patent deficiency itself (P02). -/
  | deficiency
  /-- Injury to real or personal property (P03). -/
  | propertyInjury
  /-- Injury to the person or wrongful death (P04). -/
  | personalInjuryOrDeath
  deriving DecidableEq, Repr

/-- Facts about one action against a design/construction professional (P01-P09). -/
structure Case where
  /-- Defendant performed or furnished design, specifications, surveying, planning, supervision/observation of construction, or construction of the improvement (P01). -/
  defendantIsCoveredPerson : Bool := true
  /-- Kind of damages claimed (P02-P04). -/
  claim : ClaimKind := .deficiency
  /-- The deficiency is apparent by reasonable inspection (patent) (P08). -/
  deficiencyIsPatent : Bool := true
  /-- Date of substantial completion of the improvement (P01). -/
  completion : Date := { year := 2000, month := 1, day := 1 }
  /-- Date the injury or death occurred; none if no injury (P05). -/
  injuryDate : Option Date := none
  /-- Date the action is brought (P01, P05). -/
  filingDate : Date := { year := 2000, month := 1, day := 1 }
  /-- The improvement is an owner-occupied single-unit residence (P09). -/
  ownerOccupiedSingleUnitResidence : Bool := false
  /-- The defendant was in actual possession or control, as owner, tenant or otherwise, of the improvement when the deficiency proximately caused the injury or death (P07). -/
  defendantInPossessionOrControl : Bool := false
  deriving DecidableEq, Repr

-- Helpers (not from the law's text).
def dateLt (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (decide (a.year = b.year) &&
      (decide (a.month < b.month) || (decide (a.month = b.month) && decide (a.day < b.day))))

def dateLe (a b : Date) : Bool := !(dateLt b a)

-- Same month and day, n years later (anniversary).
def addYears (d : Date) (n : Nat) : Date := { year := d.year + n, month := d.month, day := d.day }

def claimIsInjury (c : Case) : Bool :=
  match c.claim with
  | .deficiency => false
  | .propertyInjury => true
  | .personalInjuryOrDeath => true

/-- Whether this section bars the action as untimely (true = barred and the defense may be asserted). Does NOT cover other limitation periods or the merits. -/
-- (a) "no action shall be brought ... more than four years after the substantial completion of such improvement" for patent deficiencies.
-- (b) "If ... an injury ... occurs during the fourth year after such substantial completion, an action in tort ... may be brought within one year after
-- the date on which such injury occurred ... but in no event ... more than five years after the substantial completion"
-- (d) "The limitation ... shall not be asserted by way of defense by any person in actual possession or the control ..."
-- (f) "Subdivisions (a) and (b) shall not apply to any owner-occupied single-unit residence."
-- (e) "patent deficiency" means one apparent by reasonable inspection; other deficiencies are not touched by this section.
-- "Fourth year" read as from the third anniversary (inclusive) up to the fourth anniversary (exclusive) of completion.
def isBarred (c : Case) : Bool :=
  if !c.defendantIsCoveredPerson || !c.deficiencyIsPatent || c.ownerOccupiedSingleUnitResidence
      || c.defendantInPossessionOrControl then false
  else
    let within4 := dateLe c.filingDate (addYears c.completion 4)
    let extended :=
      match c.injuryDate with
      | none => false
      | some inj =>
        claimIsInjury c && dateLe (addYears c.completion 3) inj && dateLt inj (addYears c.completion 4) &&
        dateLe c.filingDate (addYears inj 1) && dateLe c.filingDate (addYears c.completion 5)
    !(within4 || extended)

-- Tests
def d (y m dd : Nat) : Date := { year := y, month := m, day := dd }

#guard isBarred { completion := d 2000 1 1, filingDate := d 2004 1 1 } = false
#guard isBarred { completion := d 2000 1 1, filingDate := d 2004 1 2 } = true
#guard isBarred { completion := d 2000 1 1, filingDate := d 2003 12 31 } = false
#guard isBarred { completion := d 2000 1 1, filingDate := d 2004 1 2, ownerOccupiedSingleUnitResidence := true } = false
#guard isBarred { completion := d 2000 1 1, filingDate := d 2004 1 2, defendantInPossessionOrControl := true } = false
#guard isBarred { completion := d 2000 1 1, filingDate := d 2004 1 2, deficiencyIsPatent := false } = false
#guard isBarred { completion := d 2000 1 1, filingDate := d 2004 1 2, defendantIsCoveredPerson := false } = false
#guard isBarred { completion := d 2000 1 1, claim := .personalInjuryOrDeath, injuryDate := some (d 2003 12 31), filingDate := d 2004 12 31 } = false
#guard isBarred { completion := d 2000 1 1, claim := .personalInjuryOrDeath, injuryDate := some (d 2003 12 31), filingDate := d 2005 1 1 } = true
#guard isBarred { completion := d 2000 1 1, claim := .propertyInjury, injuryDate := some (d 2003 1 1), filingDate := d 2004 1 1 } = false
#guard isBarred { completion := d 2000 1 1, claim := .propertyInjury, injuryDate := some (d 2003 6 1), filingDate := d 2004 6 1 } = false
#guard isBarred { completion := d 2000 1 1, claim := .propertyInjury, injuryDate := some (d 2002 12 31), filingDate := d 2004 1 2 } = true
#guard isBarred { completion := d 2000 1 1, claim := .personalInjuryOrDeath, injuryDate := some (d 2004 1 1), filingDate := d 2004 6 1 } = true
#guard isBarred { completion := d 2000 1 1, claim := .deficiency, injuryDate := some (d 2003 6 1), filingDate := d 2004 6 1 } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- filed just under four years (P01): not more than four years after completion
#guard (isBarred {filingDate := ⟨2003, 12, 31⟩} == false)

-- filed just over four years (P01 P02): more than four years
#guard (isBarred {filingDate := ⟨2004, 1, 2⟩} == true)

-- filed ten years later (P01): more than four years
#guard (isBarred {filingDate := ⟨2010, 1, 1⟩} == true)

-- filed six months after (P01): within four years
#guard (isBarred {filingDate := ⟨2000, 6, 1⟩} == false)

-- latent deficiency (P01 P08): section only covers patent deficiencies
#guard (isBarred {deficiencyIsPatent := false, filingDate := ⟨2010, 1, 1⟩} == false)

-- not a covered person (P01): only design/construction persons
#guard (isBarred {defendantIsCoveredPerson := false, filingDate := ⟨2010, 1, 1⟩} == false)

-- owner-occupied residence (P09): (a) and (b) do not apply
#guard (isBarred {ownerOccupiedSingleUnitResidence := true, filingDate := ⟨2010, 1, 1⟩} == false)

-- defendant in possession (P07): possessor may not assert the limitation
#guard (isBarred {claim := .personalInjuryOrDeath, injuryDate := some ⟨2009, 6, 1⟩, filingDate := ⟨2010, 1, 1⟩, defendantInPossessionOrControl := true} == false)

-- same, not in possession (P01 P04): more than four years, injury not in fourth year
#guard (isBarred {claim := .personalInjuryOrDeath, injuryDate := some ⟨2009, 6, 1⟩, filingDate := ⟨2010, 1, 1⟩, defendantInPossessionOrControl := false} == true)

-- fourth-year injury, filed within a year (P05): within one year of injury and five years of completion
#guard (isBarred {claim := .personalInjuryOrDeath, injuryDate := some ⟨2003, 6, 1⟩, filingDate := ⟨2004, 5, 1⟩} == false)

-- fourth-year injury, filed over a year after (P05): more than one year after injury and more than four years
#guard (isBarred {claim := .personalInjuryOrDeath, injuryDate := some ⟨2003, 6, 1⟩, filingDate := ⟨2004, 6, 2⟩} == true)

-- fourth-year property injury (P03 P05): within one year of fourth-year injury
#guard (isBarred {claim := .propertyInjury, injuryDate := some ⟨2003, 12, 15⟩, filingDate := ⟨2004, 12, 1⟩} == false)

-- third-year property injury (P03 P05): extension only for injuries in fourth year
#guard (isBarred {claim := .propertyInjury, injuryDate := some ⟨2002, 6, 1⟩, filingDate := ⟨2004, 3, 1⟩} == true)

-- fifth-year injury (P04 P05): injury not in fourth year; more than four years
#guard (isBarred {claim := .personalInjuryOrDeath, injuryDate := some ⟨2004, 3, 1⟩, filingDate := ⟨2004, 6, 1⟩} == true)

-- deficiency claim with fourth-year injury (P02 P05): extension only for tort actions for injury
#guard (isBarred {claim := .deficiency, injuryDate := some ⟨2003, 6, 1⟩, filingDate := ⟨2004, 3, 1⟩} == true)

-- owner-occupied overrides late fourth-year injury (P05 P09): (a) and (b) do not apply
#guard (isBarred {claim := .personalInjuryOrDeath, injuryDate := some ⟨2003, 6, 1⟩, filingDate := ⟨2004, 6, 2⟩, ownerOccupiedSingleUnitResidence := true} == false)

-- latent property injury late (P03 P08): not a patent deficiency
#guard (isBarred {claim := .propertyInjury, deficiencyIsPatent := false, injuryDate := some ⟨2008, 1, 1⟩, filingDate := ⟨2008, 6, 1⟩} == false)

-- property injury within four years (P01 P03): within four years
#guard (isBarred {claim := .propertyInjury, injuryDate := some ⟨2001, 1, 1⟩, filingDate := ⟨2002, 1, 1⟩} == false)

end CaliforniaLaw.CCP.S337_1
