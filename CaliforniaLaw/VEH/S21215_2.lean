/-!
# Vehicle Code § 21215.2

Status: **passed**

## The law

Stats. 2019, Ch. 280, Sec. 1 (SB 543, 2019-20 session). In force from 2020-01-01.

**P01** (a) If alcoholic beverages are consumed on board the pedicab, a pedicab defined in subdivision (c) of Section 467.5 shall additionally operate subject to all of the following requirements:

**P02** (1) The consumption of alcoholic beverages onboard the pedicab shall be authorized by local ordinance or resolution.

**P03** (2) An onboard safety monitor who is 21 years of age or older shall be present whenever alcohol is being consumed by passengers during the operation of the pedicab.

**P04** The onboard safety monitor shall not be under the influence of any alcoholic beverage and shall be considered as driving the pedicab for purposes of Article 2 (commencing with Section 23152) of Chapter 12 of Division 11 during the
operation of the pedicab.

**P05** (3) Both the operator and safety monitor shall have completed either the Licensee Education on Alcohol and Drugs (LEAD) program implemented by the Department of Alcoholic Beverage Control or a training course utilizing the curriculum components recommended by the Responsible Beverage Service Advisory Board established by the Director of Alcoholic Beverage Control.

**P06** (4) Alcoholic beverages shall not be provided by the operator or onboard safety monitor or any employee or agent of the operator or onboard safety monitor of the pedicab.

**P07** Alcoholic beverages may only be supplied by the passengers of the pedicab.

**P08** All alcoholic beverages supplied by passengers of the pedicab shall be in enclosed, sealed, and unopened containers that have been labeled pursuant to Chapter 13 (commencing with Section 25170) of Division 9 of the Business and Professions Code prior to
their consumption on board the pedicab.

**P09** (5) Alcoholic beverages may be consumed by a passenger of the pedicab only while
the passenger is physically on board and within the pedicab.

**P10** (6) All passengers shall be 21 years of age or older if alcohol is consumed during the operation of the pedicab.

**P11** (7) For purposes of this subdivision, passengers who are pedaling the device are not operators.

**P12** (b) A license or permit from the Department of Alcoholic Beverage Control shall not be required of the operator or onboard safety monitor, so long as neither they, nor their employees or agents sell, serve, or furnish any alcoholic beverage to any passenger.

**P13** (c) For purposes of this section, “alcoholic beverage” has the same meaning as defined in Section 23004 of the Business and Professions Code.
-/

/-!
## Choices made where the text is open

- Requirement (a)(2): the monitor must be present only when passengers drink during operation; if drinking happens while stopped I treat no monitor as no violation, but a present monitor under 21 or under the influence is still counted. Is that right?
- Requirement (a)(3): I require both operator and monitor training in every case, even when drinking is only while stopped and no monitor is required. Should monitor training be required only when a monitor is required?
- Requirement (a)(4) is counted as one violation whether alcohol was provided by the operator side or was not in sealed labeled passenger containers (the text states them as one numbered requirement).
- Requirement (a)(6) is counted only if consumption is during operation; passengers under 21 while stopped are not a violation.
- needsABCLicense: I return 1 exactly when the operator side sells serves or furnishes alcohol. The section only says a license is not required otherwise; whether one is in fact required then depends on other law. Also not gated on the pedicab being a 467.5(c) pedicab.
- "Under the influence" and "physically on board and within" are left as header facts; no definition in the text.
- The text says the monitor is "considered as driving" for Article 2 of Chapter 12 (DUI). That consequence is not modelled.
- Operator side sells, serves, or furnishes alcohol: P12 only removes the exemption; it does not itself say a license is required, so needsABCLicense = 1 is not forced by the words.
- Monitor absent/under 21/under the influence when alcohol is consumed only while the pedicab is stopped: P03 is limited to "during the operation", P04's no-influence rule is less clearly limited.
- Monitor training (P05) when no monitor is present: whether an absent monitor's lack of training is a separate violation.
- providedByOperatorSide true but operatorSideSellsServesFurnishes false (or vice versa) for the license question: "provide" and "furnish" overlap.
-/

/-!
## Points a checker marked as unclear or missing

- requirement (2) also counts a present monitor under 21 when consumption is not during operation (consumedDuringOperation := false, monitorPresent := true, monitorAge := 20 gives 1). P03 only requires a 21+ monitor during operation, but the monitorPresent field is defined as presence while passengers consume during operation, so that fact combination is arguably inconsistent; not counted.
- training (P05) is required of the monitor even when alcohol is consumed only while not operating and no monitor is needed; the text says 'Both the operator and safety monitor' without qualification, so this is a fair reading.
- P04's 'not under the influence' is applied without a during-operation qualifier; the qualifier in the text attaches to the 'considered as driving' clause, so fair.
- P11 (pedaling passengers are not operators) is only reflected in a comment; there is no fact for who pedals, so it cannot change an answer here.
-/

namespace CaliforniaLaw.VEH.S21215_2

/-- Facts about one pedicab trip. Applies to Section 467.5(c) pedicabs (P01). -/
structure Case where
  /-- True if the pedicab is one defined in Section 467.5(c) (P01). -/
  isSubdivisionC : Bool := true
  /-- True if alcoholic beverages (as defined in B&P 23004) are consumed on board (P01, P13). -/
  alcoholConsumedOnBoard : Bool := false
  /-- True if local ordinance or resolution authorizes onboard consumption (P02). -/
  localAuthorizesConsumption : Bool := false
  /-- True if an onboard safety monitor is present while passengers consume alcohol during operation (P03). -/
  monitorPresent : Bool := false
  /-- Age of the safety monitor in years (P03). -/
  monitorAge : Nat := 0
  /-- True if the safety monitor is under the influence of any alcoholic beverage (P04). -/
  monitorUnderInfluence : Bool := false
  /-- True if the operator completed LEAD or an equivalent recommended training course (P05). -/
  operatorTrained : Bool := false
  /-- True if the safety monitor completed LEAD or an equivalent recommended training course (P05). -/
  monitorTrained : Bool := false
  /-- True if the operator, monitor, or an employee or agent of either provided alcohol (P06). -/
  providedByOperatorSide : Bool := false
  /-- True if every alcoholic beverage was supplied by passengers in enclosed, sealed, unopened, properly labeled containers before consumption (P07, P08). -/
  passengerSuppliedSealedLabeled : Bool := true
  /-- True if a passenger consumed alcohol while not physically on board and within the pedicab (P09). -/
  consumedOutsidePedicab : Bool := false
  /-- True if alcohol is consumed during the operation of the pedicab, as opposed to while stopped (P10). -/
  consumedDuringOperation : Bool := true
  /-- True if any passenger is under 21 years of age (P10). Passengers who pedal are passengers, not operators (P11). -/
  anyPassengerUnder21 : Bool := false
  /-- True if the operator or monitor, or their employees or agents, sell, serve, or furnish alcohol to any passenger (P12). -/
  operatorSideSellsServesFurnishes : Bool := false
  deriving DecidableEq, Repr

def b2n (b : Bool) : Nat := if b then 1 else 0

/-- Number of requirements in subdivision (a)(1)-(6) that are violated (each at most once). 0 if the section does not apply (not a 467.5(c) pedicab, or no alcohol consumed on board). Does not cover the Section 21215 requirements. -/
/- "(a) If alcoholic beverages are consumed on board the pedicab, a pedicab defined in subdivision (c)
of Section 467.5 shall additionally operate subject to all of the following requirements:"
(1) "authorized by local ordinance or resolution."
(2) "An onboard safety monitor who is 21 years of age or older shall be present whenever alcohol is
being consumed by passengers during the operation of the pedicab. The onboard safety monitor shall
not be under the influence of any alcoholic beverage..." Violated if consumption during operation
with no monitor present, or a present monitor is under 21 or under the influence.
(3) "Both the operator and safety monitor shall have completed" the training.
(4) "shall not be provided by the operator or onboard safety monitor ... Alcoholic beverages may only
be supplied by the passengers ... in enclosed, sealed, and unopened containers that have been labeled".
(5) "only while the passenger is physically on board and within the pedicab."
(6) "All passengers shall be 21 years of age or older if alcohol is consumed during the operation".
Each of the six counts at most once. -/
def violationCount (c : Case) : Nat :=
  if c.isSubdivisionC && c.alcoholConsumedOnBoard then
    b2n (!c.localAuthorizesConsumption)
    + b2n ((c.consumedDuringOperation && !c.monitorPresent)
           || (c.monitorPresent && (decide (c.monitorAge < 21) || c.monitorUnderInfluence)))
    + b2n (!c.operatorTrained || !c.monitorTrained)
    + b2n (c.providedByOperatorSide || !c.passengerSuppliedSealedLabeled)
    + b2n c.consumedOutsidePedicab
    + b2n (c.consumedDuringOperation && c.anyPassengerUnder21)
  else 0

/-- 1 if the operator or monitor needs a Department of Alcoholic Beverage Control license or permit, else 0 (P12). -/
/- "A license or permit from the Department of Alcoholic Beverage Control shall not be required of
the operator or onboard safety monitor, so long as neither they, nor their employees or agents sell,
serve, or furnish any alcoholic beverage to any passenger."  Needed only when the condition fails. -/
def needsABCLicense (c : Case) : Nat :=
  b2n c.operatorSideSellsServesFurnishes

def okCase : Case :=
  { alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true,
    monitorAge := 21, operatorTrained := true, monitorTrained := true }

#guard violationCount okCase = 0
#guard violationCount {} = 0
#guard violationCount { okCase with isSubdivisionC := false, localAuthorizesConsumption := false } = 0
#guard violationCount { okCase with monitorAge := 20 } = 1
#guard violationCount { okCase with monitorAge := 22 } = 0
#guard violationCount { okCase with monitorUnderInfluence := true } = 1
#guard violationCount { okCase with localAuthorizesConsumption := false } = 1
#guard violationCount { okCase with monitorPresent := false, monitorAge := 0 } = 1
#guard violationCount { okCase with monitorPresent := false, monitorAge := 0, consumedDuringOperation := false } = 0
#guard violationCount { okCase with providedByOperatorSide := true, passengerSuppliedSealedLabeled := false } = 1
#guard violationCount { okCase with anyPassengerUnder21 := true } = 1
#guard violationCount { okCase with anyPassengerUnder21 := true, consumedDuringOperation := false } = 0
#guard violationCount { okCase with operatorTrained := false, monitorTrained := false, consumedOutsidePedicab := true } = 2
#guard needsABCLicense {} = 0
#guard needsABCLicense { operatorSideSellsServesFurnishes := true } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fully compliant, monitor 21 (P01 P02 P03 P05 P06 P08 P09 P10): every requirement met; 21 is 21 or older
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 21, operatorTrained := true, monitorTrained := true} : Case) == 0)

-- monitor age 20 (P03): monitor must be 21 or older
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 20, operatorTrained := true, monitorTrained := true} : Case) == 1)

-- monitor age 22 (P03): over 21
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 22, operatorTrained := true, monitorTrained := true} : Case) == 0)

-- no local authorization (P02): consumption must be authorized by local ordinance
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := false, monitorPresent := true, monitorAge := 30, operatorTrained := true, monitorTrained := true} : Case) == 1)

-- no monitor present (P03): monitor must be present during operation
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := false, monitorAge := 30, operatorTrained := true, monitorTrained := true} : Case) == 1)

-- monitor under influence (P04): monitor shall not be under the influence; part of requirement (2)
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 30, monitorUnderInfluence := true, operatorTrained := true, monitorTrained := true} : Case) == 1)

-- monitor under 21 and under influence (P03 P04): both within requirement (2), counted once
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 19, monitorUnderInfluence := true, operatorTrained := true, monitorTrained := true} : Case) == 1)

-- operator untrained (P05): both must have completed training
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 30, operatorTrained := false, monitorTrained := true} : Case) == 1)

-- monitor untrained (P05): both must have completed training
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 30, operatorTrained := true, monitorTrained := false} : Case) == 1)

-- both untrained (P05): requirement (3) counted once
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 30} : Case) == 1)

-- provided by operator side (P06): operator side shall not provide alcohol
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 30, operatorTrained := true, monitorTrained := true, providedByOperatorSide := true} : Case) == 1)

-- unsealed passenger alcohol (P07 P08): must be sealed, unopened, labeled containers supplied by passengers
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 30, operatorTrained := true, monitorTrained := true, passengerSuppliedSealedLabeled := false} : Case) == 1)

-- provided by operator and unsealed (P06 P07 P08): both within requirement (4), counted once
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 30, operatorTrained := true, monitorTrained := true, providedByOperatorSide := true, passengerSuppliedSealedLabeled := false} : Case) == 1)

-- consumed outside pedicab (P09): consumption only while physically on board
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 30, operatorTrained := true, monitorTrained := true, consumedOutsidePedicab := true} : Case) == 1)

-- passenger under 21 during operation (P10): all passengers must be 21+ if alcohol consumed during operation
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 30, operatorTrained := true, monitorTrained := true, anyPassengerUnder21 := true} : Case) == 1)

-- passenger under 21, not during operation (P10): age rule applies only if alcohol consumed during operation
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 30, operatorTrained := true, monitorTrained := true, anyPassengerUnder21 := true, consumedDuringOperation := false} : Case) == 0)

-- all six violated (P02 P03 P05 P06 P09 P10): each of (1)-(6) violated once
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := false, monitorPresent := false, operatorTrained := false, monitorTrained := false, providedByOperatorSide := true, passengerSuppliedSealedLabeled := false, consumedOutsidePedicab := true, anyPassengerUnder21 := true} : Case) == 6)

-- all violated but not 467.5(c) pedicab (P01): section applies only to 467.5(c) pedicabs
#guard (violationCount ({isSubdivisionC := false, alcoholConsumedOnBoard := true, localAuthorizesConsumption := false, monitorPresent := false, providedByOperatorSide := true, consumedOutsidePedicab := true, anyPassengerUnder21 := true} : Case) == 0)

-- no alcohol consumed (P01): requirements apply only if alcohol consumed on board
#guard (violationCount ({alcoholConsumedOnBoard := false, anyPassengerUnder21 := true} : Case) == 0)

-- authorization and under-21 passenger (P02 P10): two separate requirements violated
#guard (violationCount ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := false, monitorPresent := true, monitorAge := 25, operatorTrained := true, monitorTrained := true, anyPassengerUnder21 := true} : Case) == 2)

-- no ABC license when no sale/serve/furnish (P12): license not required so long as they do not sell, serve, or furnish
#guard (needsABCLicense ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := true, monitorPresent := true, monitorAge := 30, operatorTrained := true, monitorTrained := true} : Case) == 0)

-- no ABC license, defaults (P12): no sale, service, or furnishing
#guard (needsABCLicense ({} : Case) == 0)

-- no ABC license despite other violations (P12): license exemption turns only on selling/serving/furnishing
#guard (needsABCLicense ({alcoholConsumedOnBoard := true, localAuthorizesConsumption := false, anyPassengerUnder21 := true} : Case) == 0)

end CaliforniaLaw.VEH.S21215_2
