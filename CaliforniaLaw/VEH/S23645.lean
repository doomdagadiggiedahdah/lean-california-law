/-!
# Vehicle Code § 23645

Status: **passed**

## The law

Stats. 1998, Ch. 118, Sec. 84 (SB 1186, 1997-98 session). In force from 1999-07-01.

**P01** (a) Except as otherwise provided in subdivision (c), any person convicted of a violation of Section 23152 or 23153 shall, in addition to any other fine, assessment, or imprisonment imposed pursuant to law, pay an alcohol abuse education and prevention penalty assessment in an amount not to exceed fifty dollars ($50) for deposit and distribution pursuant to Section 1463.25 of the Penal Code.

**P02** (b) The payment of the
penalty assessment under this section shall be ordered upon conviction of a person of a violation of Section 23152 or 23153 irrespective of any other proceeding and, if probation is granted, the payment of the penalty assessment shall also be ordered as a condition of probation, except in unusual cases that are subject to subdivision (d) of Section 1464 of the Penal Code.

**P03** (c) The court shall determine if the defendant has the ability to pay a penalty assessment.

**P04** If the court determines that the defendant has the ability to pay a penalty assessment, the court may set the amount to be paid and order the defendant to pay that sum to the county in the manner in which the court believes reasonable and compatible with the defendant’s financial ability.

**P05** In making a determination of whether a defendant has the ability to pay, the court shall take into account the amount of any fine imposed upon the defendant and any amount the defendant has been
ordered to pay in restitution.

**P06** If the court determines that the defendant does not have the ability to pay a penalty assessment, the defendant shall not be required to pay a penalty assessment.

**P07** (d) Five percent of the funds allocated to primary prevention programs to the school and the communities pursuant to subdivision (a) of Section 11802 of the Health and Safety Code shall be used to conduct an annual evaluation.

**P08** The annual evaluation shall be conducted by the office of the county superintendent of schools in counties where the program is operating in a single county or in the office of the county superintendent of schools in the county designated as the lead county in counties where the program is operating as a consortium of counties.

**P09** The evaluation shall contain the following:

**P10** (1) A needs assessment evaluation that provides specific data regarding the problem to be
resolved.

**P11** (2) A written report of the planning process outlining the deliberations, considerations, and conclusions following a review of the needs assessment.

**P12** (3) An end of fiscal year accountability evaluation that will indicate the program’s continuing ability to reach appropriate program beneficiaries, deliver the appropriate benefits, and use funds appropriately.

**P13** (4) An impact evaluation charged with the task of assessing the effectiveness of the program.

**P14** Guidelines for the evaluation report format and the timeliness for the submission of the report shall be developed by the State Department of Education.

**P15** Each county shall submit an evaluation report annually to the State Department of Education and the State Department of Education shall write and submit a report to the Legislature and
Governor.
-/

/-!
## Choices made where the text is open

- Subdivision (b) excepts "unusual cases" under Penal Code 1464(d) from the mandatory order; the header has no field for this and that section is not provided, so it is not modelled. Header may be missing a fact.
- Subdivision (a) says "Except as otherwise provided in subdivision (c)": read as meaning a finding of no ability to pay removes the assessment entirely (max 0).
- If the court never made an ability-to-pay determination, the header field is false and the maximum is 0; confirm that is intended.
- The $50 cap is read as a per-defendant total (not per violation).
- P02 "unusual cases subject to subdivision (d) of Section 1464 of the Penal Code" may relieve payment, but there is no field for it and the section does not say what such cases are; not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P02's 'unusual cases' exception under PC 1464(d) is about ordering payment as a condition of probation. The model leaves it out. It does not change the maximum amount the court may require under P01/P06.
- P05's fine and restitution are inputs to the court's ability-to-pay finding (P03). The model treats that finding as a given Bool and does not use fineCents/restitutionCents. That is a fair reading, since the section leaves the weighing to the court.
- The model returns the cap ($50) and not the actual amount set. The section only gives a cap ('not to exceed'), so this matches.
-/

namespace CaliforniaLaw.VEH.S23645

/-- One defendant's situation under VEH 23645. -/
structure Case where
  /-- P01: the person was convicted of a violation of Vehicle Code Section 23152 or 23153. -/
  convicted : Bool := false
  /-- P03-P06: the court determined the defendant has the ability to pay a penalty assessment
  (a court determination, taken as one yes/no field). False means the court found no ability. -/
  courtFoundAbilityToPay : Bool := false
  /-- P05: amount of any fine imposed on the defendant, in cents (considered in the ability-to-pay finding). -/
  fineCents : Nat := 0
  /-- P05: amount the defendant was ordered to pay in restitution, in cents. -/
  restitutionCents : Nat := 0
  deriving DecidableEq, Repr

-- Maximum alcohol abuse education and prevention penalty assessment the court may
-- require this defendant to pay, in cents. 0 means none may be required
-- (not convicted, or no ability to pay). Does NOT cover the actual amount set by the court
-- (anything from 0 up to the max), other fines, or the evaluation duties in (d).
/-
(a) "any person convicted of a violation of Section 23152 or 23153 shall ... pay an alcohol
abuse education and prevention penalty assessment in an amount not to exceed fifty dollars ($50)"
(c) "If the court determines that the defendant does not have the ability to pay a penalty
assessment, the defendant shall not be required to pay a penalty assessment."
Plainest reading: max is 5000 cents if convicted and the court found ability to pay, else 0.
The "unusual cases" exception in (b) is not modelled (see the open points above).
-/
def maxPenaltyAssessmentCents (c : Case) : Nat :=
  if c.convicted && c.courtFoundAbilityToPay then 5000 else 0

#guard maxPenaltyAssessmentCents ({} : Case) == 0
#guard maxPenaltyAssessmentCents ({ convicted := true, courtFoundAbilityToPay := true } : Case) == 5000
#guard maxPenaltyAssessmentCents ({ convicted := true, courtFoundAbilityToPay := false } : Case) == 0
#guard maxPenaltyAssessmentCents ({ convicted := false, courtFoundAbilityToPay := true } : Case) == 0
#guard maxPenaltyAssessmentCents ({ convicted := true, courtFoundAbilityToPay := true, fineCents := 100000 } : Case) == 5000
#guard maxPenaltyAssessmentCents ({ convicted := true, courtFoundAbilityToPay := true, restitutionCents := 999999 } : Case) == 5000
#guard maxPenaltyAssessmentCents ({ convicted := true, courtFoundAbilityToPay := false, fineCents := 1 } : Case) == 0
#guard maxPenaltyAssessmentCents ({ convicted := false, courtFoundAbilityToPay := false } : Case) == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- convicted, able to pay (P01 P04): not to exceed $50 = 5000 cents
#guard (maxPenaltyAssessmentCents {convicted := true, courtFoundAbilityToPay := true} == 5000)

-- convicted, not able to pay (P01 P06): no ability -> shall not be required to pay
#guard (maxPenaltyAssessmentCents {convicted := true, courtFoundAbilityToPay := false} == 0)

-- not convicted, able (P01): assessment only on conviction of 23152/23153
#guard (maxPenaltyAssessmentCents {convicted := false, courtFoundAbilityToPay := true} == 0)

-- default case (P01): not convicted
#guard (maxPenaltyAssessmentCents {} == 0)

-- convicted, able, large fine (P01 P05): fine only feeds the ability finding; cap stays $50
#guard (maxPenaltyAssessmentCents {convicted := true, courtFoundAbilityToPay := true, fineCents := 100000} == 5000)

-- convicted, able, large restitution (P01 P05): restitution only feeds the ability finding; cap stays $50
#guard (maxPenaltyAssessmentCents {convicted := true, courtFoundAbilityToPay := true, restitutionCents := 500000} == 5000)

-- convicted, able, fine and restitution (P01 P04 P05): cap $50 regardless
#guard (maxPenaltyAssessmentCents {convicted := true, courtFoundAbilityToPay := true, fineCents := 1, restitutionCents := 1} == 5000)

-- convicted, not able, no fine (P06): court found no ability
#guard (maxPenaltyAssessmentCents {convicted := true, fineCents := 0, restitutionCents := 0} == 0)

-- convicted, not able, big fine (P05 P06): no ability -> nothing required
#guard (maxPenaltyAssessmentCents {convicted := true, courtFoundAbilityToPay := false, fineCents := 200000, restitutionCents := 300000} == 0)

-- not convicted, able, with fine (P01): no conviction
#guard (maxPenaltyAssessmentCents {convicted := false, courtFoundAbilityToPay := true, fineCents := 5000} == 0)

-- cap not above 5000 (P01): not to exceed $50
#guard (decide (maxPenaltyAssessmentCents {convicted := true, courtFoundAbilityToPay := true} ≠ 5001))

-- cap not 4999 (P01 P04): maximum is exactly $50
#guard (decide (maxPenaltyAssessmentCents {convicted := true, courtFoundAbilityToPay := true} ≠ 4999))

end CaliforniaLaw.VEH.S23645
