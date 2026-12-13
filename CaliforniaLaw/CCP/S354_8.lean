/-!
# Code of Civil Procedure § 354.8

Status: **passed**

## The law

Stats. 2015, Ch. 474, Sec. 2 (AB 15, 2015-16 session). In force from 2016-01-01.

**P01** (a) Notwithstanding any other law, including, but not limited to Section 335.1, the following actions shall be commenced within 10 years:

**P02** (1) An action for assault, battery, or both, where the conduct constituting the assault or battery would also constitute any of the following:

**P03** (A) An act of torture, as described in Section 206 of the
Penal Code.

**P04** (B) An act of genocide, as described in Section 1091(a) of Title 18 of the United States Code.

**P05** (C) A war crime, as defined in Section 2441 of Title 18 of the United States Code.

**P06** (D) An attempted extrajudicial killing, as defined in Section 3(a) of Public Law 102-256.

**P07** (E) (i) Crimes against humanity.

**P08** (ii) For purposes of this paragraph, “crimes against humanity” means any of the following acts as part of a widespread or systematic attack directed against a civil population, with knowledge of the attack:

**P09** (I) Murder.
(II) Extermination.

**P10** (III) Enslavement.
(IV) Forcible transfer of population.

**P11** (V) Arbitrary detention.
(VI) Rape, sexual slavery, enforced prostitution, forced pregnancy, enforced sterilization, or any other form of sexual violence of comparable gravity.

**P12** (VII) Persecution on political, race, national, ethnic, cultural, religious, or gender grounds.

**P13** (VIII) Enforced disappearance of persons.

**P14** (IX) Other inhuman acts of similar character intentionally causing great suffering, serious bodily injury, or serious mental injury.

**P15** (2) An action for wrongful death, where the death arises out of conduct constituting any of the acts described in paragraph (1), or where the death would constitute an extrajudicial killing, as defined in Section 3(a) of Public Law 102-256.

**P16** (3) An action for the taking of property in violation of international law, in which either of the following apply:

**P17** (A) That property, or any property exchanged for such property, is present in the United States in connection with a commercial activity carried on in the United States by a foreign state.

**P18** (B) That property, or any property exchanged for such property, is owned or operated by an agency or instrumentality of a foreign state and that agency or instrumentality is engaged in a commercial activity in the United
States.

**P19** (4) An action seeking benefits under an insurance policy where the insurance claim arises out of any of the conduct described in paragraphs (1) to (3), inclusive.

**P20** (b) An action brought under this section shall not be dismissed for failure to comply with any previously applicable statute of limitations.

**P21** (c) Section 361 shall not apply to an action brought pursuant to this section if all or part of the unlawful act or acts out of which the action arises occurred in this state.

**P22** (d) A prevailing plaintiff may be awarded reasonable attorney’s fees and litigation costs including, but not limited to, expert witness fees and expenses as part of the costs.

**P23** (e) This section shall apply to
all actions commenced concerning an act described in paragraphs (1) to (4), inclusive, of subdivision (a), that occurs on or after January 1, 2016.

**P24** (f) The provisions of this section are severable.

**P25** If any provision of this section or its application is held invalid, that invalidity shall not affect other provisions or applications that can be given effect without the invalid provision or application.
-/

/-!
## Choices made where the text is open

- P23 "all actions commenced concerning an act ... that occurs on or after January 1, 2016": modelled as requiring the act date to be on or after 2016-01-01 for the section to apply at all. Confirm.
- "within 10 years": modelled as inclusive of the tenth anniversary of the accrual date. The section gives no accrual rule, so the accrual date is a supplied fact.
- P20 "shall not be dismissed for failure to comply with any previously applicable statute of limitations" is not modelled.
- P08 "any of the following acts as part of a widespread or systematic attack": "widespread or systematic" is a single fact; "knowledge of the attack" is read as needed for the actor.
- P15: the second branch (death as an extrajudicial killing) is read as independent of paragraph (1).
- P16-P18 do not say which act or party the property conditions attach to beyond the stated facts.
- Action commenced exactly on the 10th anniversary of accrual: whether that is "within 10 years".
-/

/-!
## Points a checker marked as unclear or missing

- the 10-year deadline is computed by adding 10 to the year with the same month/day (inclusive); a Feb 29 accrual maps to a non-existent date, which is an edge the section does not resolve.
- accrual date is not defined by the section and is supplied as an input; subdivisions (b), (c) §361 non-application, and (d) fees are not modelled.
-/

namespace CaliforniaLaw.CCP.S354_8

/-- Calendar date. -/
structure Date where
  /-- Year. -/
  year : Nat := 0
  /-- Month 1-12. -/
  month : Nat := 1
  /-- Day of month. -/
  day : Nat := 1
  deriving DecidableEq, Repr

/-- Kind of action (P02, P15, P16, P19). -/
inductive ActionKind where
  /-- Assault, battery, or both (P02). -/
  | assaultBattery
  /-- Wrongful death (P15). -/
  | wrongfulDeath
  /-- Taking of property in violation of international law (P16). -/
  | propertyTaking
  /-- Action seeking insurance policy benefits (P19). -/
  | insuranceBenefits
  /-- Any other action. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about an action under CCP 354.8. -/
structure Case where
  /-- Kind of action. -/
  kind : ActionKind := ActionKind.other
  /-- Conduct would constitute torture under Penal Code 206 (P03). -/
  torture : Bool := false
  /-- Conduct would constitute genocide under 18 USC 1091(a) (P04). -/
  genocide : Bool := false
  /-- Conduct would constitute a war crime under 18 USC 2441 (P05). -/
  warCrime : Bool := false
  /-- Conduct would constitute an attempted extrajudicial killing under Section 3(a) of Public Law 102-256 (P06). -/
  attemptedExtrajudicialKilling : Bool := false
  /-- Conduct is one of the listed acts of crimes against humanity: murder, extermination, enslavement, forcible transfer, arbitrary detention, sexual violence, persecution, enforced disappearance, or similar inhuman acts (P08-P14). -/
  listedCrimeAgainstHumanityAct : Bool := false
  /-- That act was part of a widespread or systematic attack directed against a civil population (P08). -/
  partOfWidespreadOrSystematicAttack : Bool := false
  /-- The actor acted with knowledge of the attack (P08). -/
  knowledgeOfAttack : Bool := false
  /-- For wrongful death: the death would constitute an extrajudicial killing under Section 3(a) of Public Law 102-256 (P15). -/
  deathIsExtrajudicialKilling : Bool := false
  /-- For property taking: the taking violated international law (P16). -/
  takingViolatesInternationalLaw : Bool := false
  /-- The property or property exchanged for it is present in the US in connection with commercial activity in the US by a foreign state (P17). -/
  propertyPresentInUSForeignStateCommercial : Bool := false
  /-- The property or exchanged property is owned or operated by an agency or instrumentality of a foreign state engaged in commercial activity in the US (P18). -/
  propertyOwnedByForeignAgencyCommercial : Bool := false
  /-- For insurance actions: the claim arises out of conduct described in paragraphs (1) to (3) (P19). -/
  insuranceClaimArisesFromCoveredConduct : Bool := false
  /-- Date the act occurred (P23). -/
  actDate : Date := {}
  /-- Date the cause of action accrued, from which the 10 years run (the section does not say when; supplied as a fact). -/
  accrualDate : Date := {}
  /-- Date the action was commenced. -/
  commencedDate : Date := {}
  deriving DecidableEq, Repr

/-- True if the 10-year period of subdivision (a) applies to this action (needs covered conduct and act on or after 2016-01-01, P23). Does not cover whether the claim succeeds. -/
-- P02: "An action for assault, battery, or both, where the conduct ... would also constitute" torture (P03), genocide (P04), war crime (P05), attempted extrajudicial killing (P06), or crimes against humanity (P07-P08: listed acts "as part of a widespread or systematic attack directed against a civil population, with knowledge of the attack").
-- P15: "An action for wrongful death, where the death arises out of conduct constituting any of the acts described in paragraph (1), or where the death would constitute an extrajudicial killing"
-- P16-P18: "An action for the taking of property in violation of international law, in which either of the following apply" (A) or (B).
-- P19: "An action seeking benefits under an insurance policy where the insurance claim arises out of any of the conduct described in paragraphs (1) to (3)"
-- P23: "This section shall apply to all actions commenced concerning an act ... that occurs on or after January 1, 2016."
def sectionApplies (c : Case) : Bool :=
  covered c && decide (c.actDate.year * 10000 + c.actDate.month * 100 + c.actDate.day ≥ 20160101)
where
  conduct1 (c : Case) : Bool :=
    c.torture || c.genocide || c.warCrime || c.attemptedExtrajudicialKilling
      || (c.listedCrimeAgainstHumanityAct && c.partOfWidespreadOrSystematicAttack
          && c.knowledgeOfAttack)
  covered (c : Case) : Bool :=
    match c.kind with
    | ActionKind.assaultBattery => conduct1 c
    | ActionKind.wrongfulDeath => conduct1 c || c.deathIsExtrajudicialKilling
    | ActionKind.propertyTaking =>
        c.takingViolatesInternationalLaw
          && (c.propertyPresentInUSForeignStateCommercial || c.propertyOwnedByForeignAgencyCommercial)
    | ActionKind.insuranceBenefits => c.insuranceClaimArisesFromCoveredConduct
    | ActionKind.other => false

/-- Number of years allowed to commence the action under this section: 10 if it applies, otherwise 0 (meaning this section gives no period). -/
-- P01: "the following actions shall be commenced within 10 years"
def yearsAllowed (c : Case) : Nat := if sectionApplies c then 10 else 0

/-- True if the section applies and the action was commenced within 10 years of the accrual date. Does not cover other limitation law. -/
-- P01: "commenced within 10 years"; the last day is the tenth anniversary of accrual (inclusive; see questions).
def timelyUnderSection (c : Case) : Bool :=
  sectionApplies c
    && decide (c.commencedDate.year * 10000 + c.commencedDate.month * 100 + c.commencedDate.day
        ≤ (c.accrualDate.year + yearsAllowed c) * 10000 + c.accrualDate.month * 100 + c.accrualDate.day)

def d16 : Date := { year := 2016, month := 1, day := 1 }
def ab : Case := { kind := ActionKind.assaultBattery, torture := true, actDate := d16, accrualDate := { year := 2016, month := 3, day := 1 }, commencedDate := { year := 2026, month := 3, day := 1 } }

#guard sectionApplies ab = true
#guard sectionApplies { ab with actDate := { year := 2015, month := 12, day := 31 } } = false
#guard sectionApplies { ab with torture := false } = false
#guard sectionApplies { ab with torture := false, listedCrimeAgainstHumanityAct := true, partOfWidespreadOrSystematicAttack := true, knowledgeOfAttack := true } = true
#guard sectionApplies { ab with torture := false, listedCrimeAgainstHumanityAct := true, partOfWidespreadOrSystematicAttack := true } = false
#guard sectionApplies { ab with kind := ActionKind.wrongfulDeath, torture := false, deathIsExtrajudicialKilling := true } = true
#guard sectionApplies { ab with kind := ActionKind.propertyTaking, torture := false, takingViolatesInternationalLaw := true, propertyOwnedByForeignAgencyCommercial := true } = true
#guard sectionApplies { ab with kind := ActionKind.propertyTaking, torture := false, takingViolatesInternationalLaw := true } = false
#guard sectionApplies { ab with kind := ActionKind.insuranceBenefits, torture := false, insuranceClaimArisesFromCoveredConduct := true } = true
#guard sectionApplies { ab with kind := ActionKind.other } = false
#guard yearsAllowed ab = 10
#guard yearsAllowed { ab with kind := ActionKind.other } = 0
#guard timelyUnderSection ab = true
#guard timelyUnderSection { ab with commencedDate := { year := 2026, month := 3, day := 2 } } = false
#guard timelyUnderSection { ab with commencedDate := { year := 2026, month := 2, day := 28 } } = true
#guard timelyUnderSection { ab with kind := ActionKind.other } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- torture assault on 2016-01-01 (P02 P03 P23): covered conduct on or after Jan 1 2016
#guard (sectionApplies {kind := ActionKind.assaultBattery, torture := true, actDate := {year := 2016, month := 1, day := 1}} == true)

-- torture assault on 2015-12-31 (P23): act before Jan 1 2016
#guard (sectionApplies {kind := ActionKind.assaultBattery, torture := true, actDate := {year := 2015, month := 12, day := 31}} == false)

-- assault with no listed conduct (P02): plain assault not covered
#guard (sectionApplies {kind := ActionKind.assaultBattery, actDate := {year := 2017, month := 1, day := 1}} == false)

-- genocide assault (P04): genocide
#guard (sectionApplies {kind := ActionKind.assaultBattery, genocide := true, actDate := {year := 2017, month := 1, day := 1}} == true)

-- war crime and attempted killing (P05 P06): listed conduct
#guard (sectionApplies {kind := ActionKind.assaultBattery, warCrime := true, actDate := {year := 2017, month := 1, day := 1}} == true && sectionApplies {kind := ActionKind.assaultBattery, attemptedExtrajudicialKilling := true, actDate := {year := 2017, month := 1, day := 1}} == true)

-- crime against humanity, all elements (P07 P08): listed act, attack, knowledge
#guard (sectionApplies {kind := ActionKind.assaultBattery, listedCrimeAgainstHumanityAct := true, partOfWidespreadOrSystematicAttack := true, knowledgeOfAttack := true, actDate := {year := 2017, month := 1, day := 1}} == true)

-- crime against humanity, no knowledge (P08): knowledge required
#guard (sectionApplies {kind := ActionKind.assaultBattery, listedCrimeAgainstHumanityAct := true, partOfWidespreadOrSystematicAttack := true, knowledgeOfAttack := false, actDate := {year := 2017, month := 1, day := 1}} == false)

-- crime against humanity, no attack (P08): widespread or systematic attack required
#guard (sectionApplies {kind := ActionKind.assaultBattery, listedCrimeAgainstHumanityAct := true, partOfWidespreadOrSystematicAttack := false, knowledgeOfAttack := true, actDate := {year := 2017, month := 1, day := 1}} == false)

-- assault where only completed extrajudicial killing flag (P02 P06): (1) lists only attempted killing
#guard (sectionApplies {kind := ActionKind.assaultBattery, deathIsExtrajudicialKilling := true, actDate := {year := 2017, month := 1, day := 1}} == false)

-- wrongful death by extrajudicial killing (P15): death is extrajudicial killing
#guard (sectionApplies {kind := ActionKind.wrongfulDeath, deathIsExtrajudicialKilling := true, actDate := {year := 2017, month := 1, day := 1}} == true)

-- wrongful death from war crime (P15): death from paragraph (1) conduct
#guard (sectionApplies {kind := ActionKind.wrongfulDeath, warCrime := true, actDate := {year := 2017, month := 1, day := 1}} == true)

-- wrongful death, no conduct (P15): ordinary wrongful death
#guard (sectionApplies {kind := ActionKind.wrongfulDeath, actDate := {year := 2017, month := 1, day := 1}} == false)

-- taking, property present in US (P16 P17): (A) applies
#guard (sectionApplies {kind := ActionKind.propertyTaking, takingViolatesInternationalLaw := true, propertyPresentInUSForeignStateCommercial := true, actDate := {year := 2017, month := 1, day := 1}} == true)

-- taking, owned by foreign agency (P16 P18): (B) applies
#guard (sectionApplies {kind := ActionKind.propertyTaking, takingViolatesInternationalLaw := true, propertyOwnedByForeignAgencyCommercial := true, actDate := {year := 2017, month := 1, day := 1}} == true)

-- taking, neither (A) nor (B) (P16): one of (A)/(B) needed
#guard (sectionApplies {kind := ActionKind.propertyTaking, takingViolatesInternationalLaw := true, actDate := {year := 2017, month := 1, day := 1}} == false)

-- taking not violating international law (P16): must violate international law
#guard (sectionApplies {kind := ActionKind.propertyTaking, takingViolatesInternationalLaw := false, propertyPresentInUSForeignStateCommercial := true, actDate := {year := 2017, month := 1, day := 1}} == false)

-- insurance from covered conduct (P19): claim must arise from (1)-(3) conduct
#guard (sectionApplies {kind := ActionKind.insuranceBenefits, insuranceClaimArisesFromCoveredConduct := true, actDate := {year := 2017, month := 1, day := 1}} == true && sectionApplies {kind := ActionKind.insuranceBenefits, actDate := {year := 2017, month := 1, day := 1}} == false)

-- other action with torture (P01): not a listed action kind
#guard (sectionApplies {kind := ActionKind.other, torture := true, actDate := {year := 2017, month := 1, day := 1}} == false)

-- years allowed when applies (P01): 10 years
#guard (yearsAllowed {kind := ActionKind.assaultBattery, torture := true, actDate := {year := 2016, month := 1, day := 1}} == 10)

-- years allowed when pre-2016 (P23): section does not apply
#guard (yearsAllowed {kind := ActionKind.assaultBattery, torture := true, actDate := {year := 2015, month := 12, day := 31}} == 0)

-- commenced one day before 10 years (P01): within 10 years
#guard (timelyUnderSection {kind := ActionKind.assaultBattery, torture := true, actDate := {year := 2016, month := 1, day := 1}, accrualDate := {year := 2016, month := 3, day := 1}, commencedDate := {year := 2026, month := 2, day := 28}} == true)

-- commenced one day after 10 years (P01): beyond 10 years
#guard (timelyUnderSection {kind := ActionKind.assaultBattery, torture := true, actDate := {year := 2016, month := 1, day := 1}, accrualDate := {year := 2016, month := 3, day := 1}, commencedDate := {year := 2026, month := 3, day := 2}} == false)

-- timely but section does not apply (P23): section must apply
#guard (timelyUnderSection {kind := ActionKind.assaultBattery, torture := true, actDate := {year := 2015, month := 6, day := 1}, accrualDate := {year := 2015, month := 6, day := 1}, commencedDate := {year := 2016, month := 1, day := 1}} == false)

end CaliforniaLaw.CCP.S354_8
