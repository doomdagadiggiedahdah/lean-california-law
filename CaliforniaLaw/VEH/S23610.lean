/-!
# Vehicle Code § 23610

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** (a) Upon the trial of any criminal action, or preliminary proceeding in a criminal action, arising out of acts alleged to have been committed by any person while driving a vehicle while under the influence of an alcoholic beverage in violation of subdivision (a) of Section 23152 or subdivision (a) of Section 23153, the amount of alcohol in the person’s blood at the time of the test as shown by chemical analysis of that person’s blood, breath, or urine shall give rise to the
following presumptions affecting the burden of proof:

**P02** (1) If there was at that time less than 0.05 percent, by weight, of alcohol in the person’s blood, it shall be presumed that the person was not under the influence of an alcoholic beverage at the time of the alleged offense.

**P03** (2) If there was at that time 0.05 percent or more but less than 0.08 percent, by weight, of alcohol in the person’s blood, that fact shall not give rise to any presumption that the person was or was not under the influence of an alcoholic beverage, but the fact may be considered with other competent evidence in determining whether the person was under the influence of an alcoholic beverage at the time of the alleged offense.

**P04** (3) If there was at that time 0.08 percent or more, by weight, of alcohol in the person’s blood, it shall be presumed
that the person was under the influence of an alcoholic beverage at the time of the alleged offense.

**P05** (b) Percent, by weight, of alcohol in the person’s blood shall be based upon grams of alcohol per 100 milliliters of blood or grams of alcohol per 210 liters of breath.

**P06** (c) This section shall not be construed as limiting the introduction of any other competent evidence bearing upon the question of whether the person ingested any alcoholic beverage or was under the influence of an alcoholic beverage at the time of the alleged offense.
-/

/-!
## Choices made where the text is open

- The header gives alcohol in whole thousandths of a percent, so readings with more decimals (for example 0.0799) cannot be expressed; how should rounding or truncation be handled?
- The text says "at the time of the test", while the offence concerns the time of driving; the section is applied to the test-time value only, as written.
-/

/-!
## Points a checker marked as unclear or missing

- Alcohol is stored in whole thousandths of a percent. Values such as 0.0495 or 0.0799 cannot be expressed, and rounding them could cross the 0.05 or 0.08 line.
- P06 (other evidence not limited) and P03's 'may be considered with other evidence' are not modelled beyond the noPresumption label.
-/

namespace CaliforniaLaw.VEH.S23610

/-- Facts about one chemical test in a criminal proceeding. -/
structure Case where
  /-- The proceeding is the trial of, or a preliminary proceeding in, a criminal action (P01). -/
  isCriminalTrialOrPreliminary : Bool := false
  /-- The charge is driving under the influence of an alcoholic beverage under Section 23152(a) or 23153(a) (P01). -/
  chargedUnder23152aOr23153a : Bool := false
  /-- A chemical analysis of the person's blood, breath, or urine at the time of the test exists (P01). -/
  hasChemicalAnalysis : Bool := false
  /-- Alcohol in the blood at the time of the test, percent by weight, in thousandths of a percent (0.08 percent = 80). Breath results are already converted per P05 (grams per 210 liters of breath equals grams per 100 mL of blood) (P01, P05). -/
  alcoholThousandthsPercent : Nat := 0
  deriving DecidableEq, Repr

/-- The legal effect of the test result. -/
inductive Presumption where
  /-- Presumed NOT under the influence (P02). -/
  | notUnderInfluence
  /-- Presumed under the influence (P04). -/
  | underInfluence
  /-- No presumption either way; the result is only evidence to weigh with other evidence (P03). -/
  | noPresumption
  /-- Section 23610(a) does not apply to this case (P01 conditions unmet). -/
  | notApplicable
  deriving DecidableEq, Repr

/-- Which presumption, affecting the burden of proof, arises from the test result under P01-P04. Under 0.05 percent: not under influence; 0.05 up to but under 0.08: none; 0.08 or more: under influence. Does not cover other evidence admissible under P06. -/
/- "(1) If there was at that time less than 0.05 percent, by weight, of alcohol in the person's blood, it shall be presumed that the person was not under the influence ...
   (2) If there was at that time 0.05 percent or more but less than 0.08 percent ... that fact shall not give rise to any presumption ...
   (3) If there was at that time 0.08 percent or more ... it shall be presumed that the person was under the influence ..." -/
def presumptionFor (c : Case) : Presumption :=
  if c.isCriminalTrialOrPreliminary && c.chargedUnder23152aOr23153a && c.hasChemicalAnalysis then
    if c.alcoholThousandthsPercent < 50 then Presumption.notUnderInfluence
    else if c.alcoholThousandthsPercent < 80 then Presumption.noPresumption
    else Presumption.underInfluence
  else Presumption.notApplicable

#guard presumptionFor { isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 49 } == Presumption.notUnderInfluence
#guard presumptionFor { isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 0 } == Presumption.notUnderInfluence
#guard presumptionFor { isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 50 } == Presumption.noPresumption
#guard presumptionFor { isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 79 } == Presumption.noPresumption
#guard presumptionFor { isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 80 } == Presumption.underInfluence
#guard presumptionFor { isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 81 } == Presumption.underInfluence
#guard presumptionFor { chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 90 } == Presumption.notApplicable
#guard presumptionFor { isCriminalTrialOrPreliminary := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 90 } == Presumption.notApplicable
#guard presumptionFor { isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, alcoholThousandthsPercent := 90 } == Presumption.notApplicable
#guard presumptionFor { } == Presumption.notApplicable

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 0.00 (P02): under 0.05
#guard (presumptionFor {isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 0} == Presumption.notUnderInfluence)

-- 0.049 (P02): under 0.05
#guard (presumptionFor {isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 49} == Presumption.notUnderInfluence)

-- 0.05 exactly (P03): 0.05 or more
#guard (presumptionFor {isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 50} == Presumption.noPresumption)

-- 0.051 (P03): middle band
#guard (presumptionFor {isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 51} == Presumption.noPresumption)

-- 0.079 (P03): less than 0.08
#guard (presumptionFor {isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 79} == Presumption.noPresumption)

-- 0.08 exactly (P04): 0.08 or more
#guard (presumptionFor {isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 80} == Presumption.underInfluence)

-- 0.081 (P04): over 0.08
#guard (presumptionFor {isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 81} == Presumption.underInfluence)

-- 0.20 (P04): well over
#guard (presumptionFor {isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 200} == Presumption.underInfluence)

-- not criminal proceeding (P01): only criminal trial/preliminary
#guard (presumptionFor {chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 100} == Presumption.notApplicable)

-- other charge (P01): only 23152(a)/23153(a)
#guard (presumptionFor {isCriminalTrialOrPreliminary := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 100} == Presumption.notApplicable)

-- no chemical analysis (P01): presumption rests on chemical analysis
#guard (presumptionFor {isCriminalTrialOrPreliminary := true, chargedUnder23152aOr23153a := true, alcoholThousandthsPercent := 100} == Presumption.notApplicable)

-- not criminal, low level (P01): not applicable
#guard (presumptionFor {chargedUnder23152aOr23153a := true, hasChemicalAnalysis := true, alcoholThousandthsPercent := 20} == Presumption.notApplicable)

-- all defaults (P01): no conditions
#guard (presumptionFor {} == Presumption.notApplicable)

end CaliforniaLaw.VEH.S23610
