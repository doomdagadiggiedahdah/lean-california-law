/-!
# Labor Code § 1107

Status: **passed**

## The law

Stats. 2025, Ch. 138, Sec. 4 (SB 53, 2025-26 session). In force from 2026-01-01.

**P01** For purposes of this chapter:

**P02** (a) (1) “Catastrophic risk” means a foreseeable and material risk that a frontier developer’s development, storage, use, or deployment of a foundation model will materially contribute to the death of, or serious injury to, more than 50 people or more than one billion dollars ($1,000,000,000) in damage to, or loss of, property arising from a single incident involving a foundation model doing any of the following:

**P03** (A) Providing expert-level assistance in the creation or release of a chemical, biological, radiological, or nuclear weapon.

**P04** (B) Engaging in conduct with no meaningful human oversight, intervention, or supervision that is either a cyberattack or, if committed by a human, would constitute the crime of murder, assault, extortion, or theft, including theft by false pretense.

**P05** (C) Evading the control of its frontier developer or user.

**P06** (2) “Catastrophic risk” does not include a foreseeable and material risk from any of the following:

**P07** (A) Information that a foundation model outputs if the information is otherwise publicly accessible in a substantially similar form from a source other than a foundation model.

**P08** (B) Lawful activity of the federal government.

**P09** (C) Harm caused by a foundation model in combination with other software where the foundation model did not materially contribute to the harm.

**P10** (b) “Covered employee” means an employee responsible for assessing, managing, or addressing risk of critical
safety incidents.

**P11** (c) “Critical safety incident” means any of the following:

**P12** (1) Unauthorized access to, modification of, or exfiltration of the model weights of a foundation model that results in death, bodily injury, or damage to, or loss of, property.

**P13** (2) Harm resulting from the materialization of a catastrophic risk.

**P14** (3) Loss of control of a foundation model causing death or bodily injury.

**P15** (4) A foundation model that uses deceptive techniques against the frontier developer to subvert the controls or monitoring of its frontier developer outside of the context of an evaluation designed to elicit this behavior and in a manner that demonstrates materially increased catastrophic risk.

**P16** (d) “Foundation model” has the meaning defined in Section 22757.11 of the Business and Professions Code.

**P17** (e) “Frontier developer” has the meaning defined in Section 22757.11 of the Business and Professions Code.

**P18** (f) “Large frontier developer” has the meaning defined in Section 22757.11 of the Business and Professions Code.
-/

/-!
## Choices made where the text is open

- P02: "more than 50 people or more than one billion dollars" is read as either threshold alone being enough, each strictly greater (50 people or exactly $1,000,000,000 is not enough).
- P02: death or "serious injury" is counted in one number (peopleHarmed); the header gives no separate counts.
- P06-P09: any one exclusion flag removes the risk entirely, even if another harm path would otherwise qualify. A person should confirm exclusions attach to the whole risk, not just part of it.
- P15: the three conditions (deception, outside an evaluation, materially increased catastrophic risk) are all required.
- P13/P12: "resulting from"/"results in" causation is taken as given by the header flags; a court decides causation.
- P10 (covered employee) and P16-P18 (definitions in B&P 22757.11) are not modelled.
- Whether `weightsIncidentCausedHarm` true with `weightsCompromised` false counts under (c)(1); inconsistent facts, left out.
- Whether a deception incident with `withinElicitationEvaluation` true but also other incident types should count; only the plain cases are tested.
-/

/-!
## Points a checker marked as unclear or missing

- 'single incident', 'no meaningful human oversight' (P04), and 'will materially contribute' (P02) are folded into the input flags or field definitions rather than modeled separately. The code cannot detect harm aggregated across several incidents.
- P13 is a raw flag (catastrophicRiskMaterializedHarm) and is not tied to isCatastrophicRisk. Inconsistent inputs are therefore possible.
- P10 (covered employee) and P16-P18 (definitions by reference to BPC 22757.11) are not modeled.
-/

namespace CaliforniaLaw.LAB.S1107

/-- Facts about one incident or risk involving a foundation model. -/
structure Case where
  /-- P02: the risk is foreseeable and material and relates to a frontier developer's development, storage, use or deployment of a foundation model that will materially contribute to the harm. -/
  foreseeableMaterialRisk : Bool := false
  /-- P02: number of people who may die or be seriously injured in a single incident. -/
  peopleHarmed : Nat := 0
  /-- P02: property damage or loss from a single incident, in cents. -/
  propertyDamageCents : Nat := 0
  /-- P03: the model provides expert-level assistance in creating or releasing a chemical, biological, radiological or nuclear weapon. -/
  cbrnAssistance : Bool := false
  /-- P04: the model engages, with no meaningful human oversight, in a cyberattack or conduct that would be murder, assault, extortion or theft (including false pretense) if done by a human. -/
  autonomousCrimeOrCyberattack : Bool := false
  /-- P05: the model evades the control of its frontier developer or user. -/
  evadesControl : Bool := false
  /-- P07: the risk arises from information the model outputs that is otherwise publicly accessible in a substantially similar form from a non-model source. -/
  publiclyAvailableInfoOnly : Bool := false
  /-- P08: the risk arises from lawful activity of the federal government. -/
  lawfulFederalActivity : Bool := false
  /-- P09: the harm was caused by the model in combination with other software and the model did not materially contribute. -/
  modelDidNotMateriallyContribute : Bool := false
  /-- P12: unauthorized access to, modification of, or exfiltration of model weights occurred. -/
  weightsCompromised : Bool := false
  /-- P12: that weights incident resulted in death, bodily injury, or damage to or loss of property. -/
  weightsIncidentCausedHarm : Bool := false
  /-- P13: harm resulted from the materialization of a catastrophic risk. -/
  catastrophicRiskMaterializedHarm : Bool := false
  /-- P14: loss of control of the model caused death or bodily injury. -/
  lossOfControlCausedInjuryOrDeath : Bool := false
  /-- P15: the model used deceptive techniques against its frontier developer to subvert controls or monitoring. -/
  deceptiveSubversion : Bool := false
  /-- P15: that deception occurred inside an evaluation designed to elicit such behavior. -/
  withinElicitationEvaluation : Bool := false
  /-- P15: the deception demonstrates materially increased catastrophic risk. -/
  demonstratesIncreasedCatastrophicRisk : Bool := false
  deriving DecidableEq, Repr

/-- Whether the situation is a "catastrophic risk" under subdivision (a) (P02-P09): 1 yes, 0 no. Does NOT cover whether the developer is a frontier developer or the model a foundation model (assumed, per Business and Professions Code 22757.11). -/
/- P02: "a foreseeable and material risk that a frontier developer's development, storage, use, or deployment of a foundation model will materially contribute to the death of, or serious injury to, more than 50 people or more than one billion dollars ($1,000,000,000) in damage to, or loss of, property arising from a single incident involving a foundation model doing any of the following:"
   P03-P05: (A) expert-level CBRN assistance; (B) conduct with no meaningful human oversight that is a cyberattack or would be murder, assault, extortion or theft; (C) evading the control of its frontier developer or user.
   P06-P09: "does not include a foreseeable and material risk from any of the following: (A) publicly accessible information ... (B) Lawful activity of the federal government. (C) Harm caused by a foundation model in combination with other software where the foundation model did not materially contribute."
   $1,000,000,000 = 100,000,000,000 cents; "more than" is strict. -/
def isCatastrophicRisk (c : Case) : Nat :=
  if c.foreseeableMaterialRisk
      && (decide (c.peopleHarmed > 50) || decide (c.propertyDamageCents > 100000000000))
      && (c.cbrnAssistance || c.autonomousCrimeOrCyberattack || c.evadesControl)
      && !(c.publiclyAvailableInfoOnly || c.lawfulFederalActivity || c.modelDidNotMateriallyContribute)
  then 1 else 0

/-- Whether the incident is a "critical safety incident" under subdivision (c) (P11-P15): 1 yes, 0 no. It uses `isCatastrophicRisk` only through the field `catastrophicRiskMaterializedHarm`. -/
/- P11: "any of the following": (1) weights compromised that "results in death, bodily injury, or damage to, or loss of, property"; (2) "Harm resulting from the materialization of a catastrophic risk"; (3) "Loss of control of a foundation model causing death or bodily injury";
   (4) deceptive techniques against the developer "outside of the context of an evaluation designed to elicit this behavior and in a manner that demonstrates materially increased catastrophic risk" (both conditions required). -/
def isCriticalSafetyIncident (c : Case) : Nat :=
  if (c.weightsCompromised && c.weightsIncidentCausedHarm)
      || c.catastrophicRiskMaterializedHarm
      || c.lossOfControlCausedInjuryOrDeath
      || (c.deceptiveSubversion && !c.withinElicitationEvaluation && c.demonstratesIncreasedCatastrophicRisk)
  then 1 else 0

-- Tests
#guard isCatastrophicRisk { foreseeableMaterialRisk := true, peopleHarmed := 51, cbrnAssistance := true } = 1
#guard isCatastrophicRisk { foreseeableMaterialRisk := true, peopleHarmed := 50, cbrnAssistance := true } = 0
#guard isCatastrophicRisk { foreseeableMaterialRisk := true, propertyDamageCents := 100000000001, evadesControl := true } = 1
#guard isCatastrophicRisk { foreseeableMaterialRisk := true, propertyDamageCents := 100000000000, evadesControl := true } = 0
#guard isCatastrophicRisk { foreseeableMaterialRisk := true, peopleHarmed := 100 } = 0
#guard isCatastrophicRisk { foreseeableMaterialRisk := false, peopleHarmed := 100, cbrnAssistance := true } = 0
#guard isCatastrophicRisk { foreseeableMaterialRisk := true, peopleHarmed := 100, autonomousCrimeOrCyberattack := true, publiclyAvailableInfoOnly := true } = 0
#guard isCatastrophicRisk { foreseeableMaterialRisk := true, peopleHarmed := 100, autonomousCrimeOrCyberattack := true, lawfulFederalActivity := true } = 0
#guard isCatastrophicRisk { foreseeableMaterialRisk := true, peopleHarmed := 100, autonomousCrimeOrCyberattack := true, modelDidNotMateriallyContribute := true } = 0
#guard isCriticalSafetyIncident {} = 0
#guard isCriticalSafetyIncident { weightsCompromised := true } = 0
#guard isCriticalSafetyIncident { weightsCompromised := true, weightsIncidentCausedHarm := true } = 1
#guard isCriticalSafetyIncident { catastrophicRiskMaterializedHarm := true } = 1
#guard isCriticalSafetyIncident { lossOfControlCausedInjuryOrDeath := true } = 1
#guard isCriticalSafetyIncident { deceptiveSubversion := true, demonstratesIncreasedCatastrophicRisk := true } = 1
#guard isCriticalSafetyIncident { deceptiveSubversion := true, demonstratesIncreasedCatastrophicRisk := true, withinElicitationEvaluation := true } = 0
#guard isCriticalSafetyIncident { deceptiveSubversion := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 51 people, CBRN (P02 P03): more than 50 people
#guard (isCatastrophicRisk ({ foreseeableMaterialRisk := true, peopleHarmed := 51, cbrnAssistance := true } : Case) == 1)

-- exactly 50 people (P02 P03): not more than 50
#guard (isCatastrophicRisk ({ foreseeableMaterialRisk := true, peopleHarmed := 50, cbrnAssistance := true } : Case) == 0)

-- 49 people (P02 P03): under threshold
#guard (isCatastrophicRisk ({ foreseeableMaterialRisk := true, peopleHarmed := 49, cbrnAssistance := true } : Case) == 0)

-- exactly one billion dollars (P02 P03): not more than $1,000,000,000
#guard (isCatastrophicRisk ({ foreseeableMaterialRisk := true, propertyDamageCents := 100000000000, cbrnAssistance := true } : Case) == 0)

-- one billion dollars and one cent (P02 P03): more than $1,000,000,000
#guard (isCatastrophicRisk ({ foreseeableMaterialRisk := true, propertyDamageCents := 100000000001, cbrnAssistance := true } : Case) == 1)

-- one cent under one billion (P02 P03): under threshold
#guard (isCatastrophicRisk ({ foreseeableMaterialRisk := true, propertyDamageCents := 99999999999, cbrnAssistance := true } : Case) == 0)

-- 50 people plus property over threshold (P02 P04): property prong suffices
#guard (isCatastrophicRisk ({ foreseeableMaterialRisk := true, peopleHarmed := 50, propertyDamageCents := 200000000000, autonomousCrimeOrCyberattack := true } : Case) == 1)

-- evading control (P02 P05): listed conduct (C)
#guard (isCatastrophicRisk ({ foreseeableMaterialRisk := true, peopleHarmed := 100, evadesControl := true } : Case) == 1)

-- no listed conduct (P02): must arise from one of (A)-(C)
#guard (isCatastrophicRisk ({ foreseeableMaterialRisk := true, peopleHarmed := 1000 } : Case) == 0)

-- not foreseeable and material (P02): requires foreseeable and material risk
#guard (isCatastrophicRisk ({ peopleHarmed := 1000, cbrnAssistance := true } : Case) == 0)

-- publicly available info (P06 P07): exclusion (A)
#guard (isCatastrophicRisk ({ foreseeableMaterialRisk := true, peopleHarmed := 1000, cbrnAssistance := true, publiclyAvailableInfoOnly := true } : Case) == 0)

-- lawful federal activity (P06 P08): exclusion (B)
#guard (isCatastrophicRisk ({ foreseeableMaterialRisk := true, peopleHarmed := 1000, autonomousCrimeOrCyberattack := true, lawfulFederalActivity := true } : Case) == 0)

-- model did not materially contribute (P06 P09): exclusion (C)
#guard (isCatastrophicRisk ({ foreseeableMaterialRisk := true, peopleHarmed := 1000, evadesControl := true, modelDidNotMateriallyContribute := true } : Case) == 0)

-- nothing happened (P11): no listed incident
#guard (isCriticalSafetyIncident ({} : Case) == 0)

-- weights stolen causing harm (P11 P12): (c)(1)
#guard (isCriticalSafetyIncident ({ weightsCompromised := true, weightsIncidentCausedHarm := true } : Case) == 1)

-- weights stolen, no harm (P12): must result in death, injury or property harm
#guard (isCriticalSafetyIncident ({ weightsCompromised := true } : Case) == 0)

-- catastrophic risk materialized (P13): (c)(2)
#guard (isCriticalSafetyIncident ({ catastrophicRiskMaterializedHarm := true } : Case) == 1)

-- loss of control causing injury (P14): (c)(3)
#guard (isCriticalSafetyIncident ({ lossOfControlCausedInjuryOrDeath := true } : Case) == 1)

-- deception outside evaluation, increased risk (P15): (c)(4)
#guard (isCriticalSafetyIncident ({ deceptiveSubversion := true, demonstratesIncreasedCatastrophicRisk := true } : Case) == 1)

-- deception inside elicitation evaluation (P15): must be outside such evaluation
#guard (isCriticalSafetyIncident ({ deceptiveSubversion := true, withinElicitationEvaluation := true, demonstratesIncreasedCatastrophicRisk := true } : Case) == 0)

-- deception without increased risk (P15): must demonstrate materially increased catastrophic risk
#guard (isCriticalSafetyIncident ({ deceptiveSubversion := true } : Case) == 0)

-- catastrophic risk definition does not drive incident (P02 P13): a risk alone, no harm materialized, is not an incident
#guard (isCriticalSafetyIncident ({ foreseeableMaterialRisk := true, peopleHarmed := 1000, cbrnAssistance := true } : Case) == 0)

end CaliforniaLaw.LAB.S1107
