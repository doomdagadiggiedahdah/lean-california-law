/-!
# Code of Civil Procedure § 340.8

Status: **passed**

## The law

Stats. 2003, Ch. 873, Sec. 1 (SB 331, 2003-04 session). In force from 2004-01-01.

**P01** (a) In any civil action for injury or illness based upon exposure to a hazardous material or toxic substance, the time for commencement of the action shall be no later than either two years from the date of injury, or two years after the plaintiff becomes aware of, or reasonably should have become aware of, (1) an injury, (2) the physical cause of the injury, and (3) sufficient facts to put a reasonable person on inquiry notice that the injury was caused or contributed to by the wrongful act of another, whichever occurs later.

**P02** (b) In an action for the wrongful death of any plaintiff’s decedent, based upon exposure to a hazardous material or toxic substance, the time for commencement of an action shall be no later than either (1) two years from the date of the death of the plaintiff’s decedent, or (2) two years from the first date on which the plaintiff is aware of, or reasonably should have become aware of, the physical cause of the death and sufficient facts to put a reasonable person on inquiry notice that the death was caused or contributed to by the wrongful act of another, whichever occurs later.

**P03** (c) For purposes of this section:

**P04** (1) A “civil action for injury or illness based upon exposure to a hazardous material or toxic substance” does not include an action subject to Section 340.2 or 340.5.

**P05** (2) Media reports regarding the hazardous material or toxic substance contamination do not, in and of themselves, constitute sufficient facts to put a reasonable person on inquiry notice that the injury or death was caused or contributed to by the wrongful act of another.

**P06** (d) Nothing in this section shall be construed to limit, abrogate, or change the law in effect on the effective date of this section with respect to actions not based upon exposure to a hazardous material or toxic substance.
-/

/-!
## Choices made where the text is open

- "Two years" is applied as the same calendar date two years later; a Feb 29 date is not special-cased.
- Whether media reports alone give inquiry notice (P05) is left to whoever fills in awarenessDate; the rules do not check it.
- The injury and wrongful-death rules give the same formula; the awareness items differ (injury needs three items, death needs two) and that is left to awarenessDate.
- A later date of February 29: two years on there is no February 29.
- Whether the P04 exclusion for Sections 340.2/340.5 also covers wrongful death actions. P04 defines only the "civil action for injury or illness".
-/

/-!
## Points a checker marked as unclear or missing

- P01/P02: two years from Feb 29 gives Feb 29 of a non-leap year, which is not a real date. The section does not say how to roll it over.
- audit 1 case 0: Reading 1: the exclusion defines only the phrase used in (a), and wrongful death actions fall under (b), which uses different words. On that reading (b) applies, and the deadline is two years after the later date, 2021-05-05, so 2023-05-05 and the claim is true. Reading 2: a death is an injury, and (c) is stated 'for purposes of this section', so the carve-out for actions subject to 340.2/340.5 covers this action too. Then the section does not apply and the claim is false.
- P05: the rule that media reports alone do not give inquiry notice is folded into the meaning of the awarenessDate input. The code has no fact for it, so a media-only awareness date cannot be checked.
- P01/P02: awareness is a single input date. The code cannot express that the discovery date is the latest of the three elements in (a), or of the two in (b).
-/

namespace CaliforniaLaw.CCP.S340_8

/-- A calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat
  /-- Month, 1 to 12. -/
  month : Nat
  /-- Day of month. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Which kind of action is being brought. -/
inductive Kind where
  /-- Civil action for injury or illness from exposure to a hazardous material or toxic substance (P01). -/
  | injury
  /-- Wrongful death action based on such exposure (P02). -/
  | wrongfulDeath
  deriving DecidableEq, Repr

/-- Facts about one exposure-based action. -/
structure Case where
  /-- Kind of action (P01, P02). -/
  kind : Kind := Kind.injury
  /-- The action is subject to Section 340.2 or 340.5, so this section does not apply (P04). -/
  subjectTo340_2Or340_5 : Bool := false
  /-- The action is based on exposure to a hazardous material or toxic substance (P01, P06). -/
  basedOnToxicExposure : Bool := true
  /-- Date of injury, or for wrongful death the date of death (P01, P02). -/
  injuryOrDeathDate : Date
  /-- The date the plaintiff became aware, or reasonably should have become aware, of all required items: for injury, the injury, its physical cause, and facts giving inquiry notice of another's wrongful act; for death, the physical cause and such facts (P01, P02). Media reports of contamination alone do not count as those facts (P05). -/
  awarenessDate : Date
  deriving DecidableEq, Repr

/-- Helper: a is on or before b. -/
def dateLe (a b : Date) : Bool :=
  decide (a.year < b.year) ||
    (decide (a.year = b.year) &&
      (decide (a.month < b.month) || (decide (a.month = b.month) && decide (a.day ≤ b.day))))

/-- Last date to commence the action: two years after the later of the injury/death date and the awareness date (P01, P02). None if this section does not apply (P04, P06). Does NOT cover other limitation periods or tolling. -/
/- P01: "no later than either two years from the date of injury, or two years after the plaintiff becomes aware of, or reasonably should have become aware of, (1) an injury, (2) the physical cause of the injury, and (3) sufficient facts ... whichever occurs later."
   P02: the same for wrongful death, from the date of death or from awareness, "whichever occurs later".
   P04: "does not include an action subject to Section 340.2 or 340.5."
   P06: the section does not change the law for actions not based on toxic exposure.
   The same calendar date two years later is used (Feb 29 not special-cased). -/
def filingDeadline (c : Case) : Option Date :=
  if c.subjectTo340_2Or340_5 || !c.basedOnToxicExposure then none
  else
    let later := if dateLe c.injuryOrDeathDate c.awarenessDate then c.awarenessDate else c.injuryOrDeathDate
    some { later with year := later.year + 2 }

#guard filingDeadline { injuryOrDeathDate := Date.mk 2020 3 1, awarenessDate := Date.mk 2021 5 5 } = some (Date.mk 2023 5 5)
#guard filingDeadline { injuryOrDeathDate := Date.mk 2020 3 1, awarenessDate := Date.mk 2019 5 5 } = some (Date.mk 2022 3 1)
#guard filingDeadline { injuryOrDeathDate := Date.mk 2020 3 1, awarenessDate := Date.mk 2020 3 1 } = some (Date.mk 2022 3 1)
#guard filingDeadline { injuryOrDeathDate := Date.mk 2020 3 1, awarenessDate := Date.mk 2020 3 2 } = some (Date.mk 2022 3 2)
#guard filingDeadline { injuryOrDeathDate := Date.mk 2020 3 2, awarenessDate := Date.mk 2020 3 1 } = some (Date.mk 2022 3 2)
#guard filingDeadline { kind := Kind.wrongfulDeath, injuryOrDeathDate := Date.mk 2020 12 31, awarenessDate := Date.mk 2021 1 1 } = some (Date.mk 2023 1 1)
#guard filingDeadline { subjectTo340_2Or340_5 := true, injuryOrDeathDate := Date.mk 2020 3 1, awarenessDate := Date.mk 2021 5 5 } = none
#guard filingDeadline { basedOnToxicExposure := false, injuryOrDeathDate := Date.mk 2020 3 1, awarenessDate := Date.mk 2021 5 5 } = none
#guard filingDeadline { injuryOrDeathDate := Date.mk 2020 2 1, awarenessDate := Date.mk 2021 1 31 } = some (Date.mk 2023 1 31)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- awareness later than injury (P01): two years after awareness, the later
#guard (filingDeadline {injuryOrDeathDate := (⟨2020, 3, 15⟩ : Date), awarenessDate := (⟨2021, 6, 1⟩ : Date)} == some (⟨2023, 6, 1⟩ : Date))

-- injury later than awareness (P01): two years from injury, the later
#guard (filingDeadline {injuryOrDeathDate := (⟨2022, 5, 10⟩ : Date), awarenessDate := (⟨2021, 1, 1⟩ : Date)} == some (⟨2024, 5, 10⟩ : Date))

-- same date (P01): both give the same
#guard (filingDeadline {injuryOrDeathDate := (⟨2019, 7, 4⟩ : Date), awarenessDate := (⟨2019, 7, 4⟩ : Date)} == some (⟨2021, 7, 4⟩ : Date))

-- awareness one day later (P01): later by one day controls
#guard (filingDeadline {injuryOrDeathDate := (⟨2020, 1, 1⟩ : Date), awarenessDate := (⟨2020, 1, 2⟩ : Date)} == some (⟨2022, 1, 2⟩ : Date))

-- injury one day later, across month (P01): injury Dec 1 is later
#guard (filingDeadline {injuryOrDeathDate := (⟨2020, 12, 1⟩ : Date), awarenessDate := (⟨2020, 11, 30⟩ : Date)} == some (⟨2022, 12, 1⟩ : Date))

-- awareness later year, earlier month (P01): 2019 is later than 2018 regardless of month
#guard (filingDeadline {injuryOrDeathDate := (⟨2018, 11, 20⟩ : Date), awarenessDate := (⟨2019, 2, 3⟩ : Date)} == some (⟨2021, 2, 3⟩ : Date))

-- wrongful death, awareness later (P02): two years from awareness
#guard (filingDeadline {kind := Kind.wrongfulDeath, injuryOrDeathDate := (⟨2015, 8, 9⟩ : Date), awarenessDate := (⟨2017, 3, 12⟩ : Date)} == some (⟨2019, 3, 12⟩ : Date))

-- wrongful death, death later (P02): two years from death
#guard (filingDeadline {kind := Kind.wrongfulDeath, injuryOrDeathDate := (⟨2016, 10, 31⟩ : Date), awarenessDate := (⟨2016, 10, 30⟩ : Date)} == some (⟨2018, 10, 31⟩ : Date))

-- injury subject to 340.2/340.5 (P04): excluded
#guard (filingDeadline {subjectTo340_2Or340_5 := true, injuryOrDeathDate := (⟨2020, 3, 15⟩ : Date), awarenessDate := (⟨2021, 6, 1⟩ : Date)} == (none : Option Date))

-- injury not toxic exposure (P01 P06): section does not apply
#guard (filingDeadline {basedOnToxicExposure := false, injuryOrDeathDate := (⟨2020, 3, 15⟩ : Date), awarenessDate := (⟨2021, 6, 1⟩ : Date)} == (none : Option Date))

-- wrongful death not toxic exposure (P02 P06): section does not apply
#guard (filingDeadline {kind := Kind.wrongfulDeath, basedOnToxicExposure := false, injuryOrDeathDate := (⟨2020, 3, 15⟩ : Date), awarenessDate := (⟨2021, 6, 1⟩ : Date)} == (none : Option Date))

-- awareness later by one month same day (P01): May later than April
#guard (filingDeadline {injuryOrDeathDate := (⟨2021, 4, 30⟩ : Date), awarenessDate := (⟨2021, 5, 30⟩ : Date)} == some (⟨2023, 5, 30⟩ : Date))

end CaliforniaLaw.CCP.S340_8
