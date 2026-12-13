/-!
# Labor Code § 1205

Status: **passed**

## The law

Stats. 2021, Ch. 124, Sec. 33 (AB 938, 2021-22 session). In force from 2022-01-01.

**P01** (a) As used in this section and in Section 1206:

**P02** (1) “Local jurisdiction” means any city, county, district, or agency, or any subdivision or combination thereof.

**P03** (2) “State agency” means any state office, officer, department, division, bureau, board, commission, or agency, or any subdivision thereof.

**P04** (3) “Labor standards” means any legal requirements regarding wages paid, hours worked, and other conditions of employment.

**P05** (b) Local jurisdictions may enforce state labor standards requirements regarding the payment of wages set forth in Division 2 (commencing with Section
200).

**P06** (c) This part shall not be deemed to restrict the exercise of local police powers in a more stringent manner.

**P07** (d) When a local jurisdiction expends funds that have been provided to it
by a state agency, operates a program that has received assistance from a state agency, or engages in an activity that has received assistance from a state agency, labor standards established by the local jurisdiction through exercise of local police powers or spending powers shall take effect with regard to that expenditure, program, or activity, so long as those labor standards are not in explicit conflict with, or explicitly preempted by, state law.

**P08** A state agency may not require as a condition to the receipt of state funds or assistance that a local jurisdiction refrain from applying labor standards established by the local jurisdiction to expenditures, programs, or activities supported by the state funds or assistance in question.
-/

/-!
## Choices made where the text is open

- Subdivision (c) says "This part shall not be deemed to restrict the exercise of local police powers in a more stringent manner". It is not modelled, and "this part" is unclear. Does it let local jurisdictions go further than state wage law outside subdivision (d)?
- Subdivision (b) is read as allowing enforcement only of wage-payment rules in Division 2; whether it forbids enforcing other state standards is not decided.
- "Not in explicit conflict with, or explicitly preempted by" is read as: neither one may be true.
- The second sentence of (d) (a state agency may not require a local jurisdiction to refrain from applying its standards) is a duty on the state agency and is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P08 (a state agency may not condition funds on the local jurisdiction refraining from applying its standards) and P06 (no restriction on more stringent police powers) are not modeled.
-/

namespace CaliforniaLaw.LAB.S1205

/-- Facts about a labor standard and a local jurisdiction. -/
structure Case where
  /-- P02: the actor is a local jurisdiction (city, county, district, agency, or subdivision/combination). -/
  isLocalJurisdiction : Bool := true
  /-- P05: the state requirement being enforced is a wage-payment requirement in Division 2 (commencing with Section 200) of the Labor Code. -/
  stateRequirementIsDivision2WagePayment : Bool := false
  /-- P07: the local jurisdiction is spending funds provided to it by a state agency. -/
  spendsStateProvidedFunds : Bool := false
  /-- P07: the local jurisdiction operates a program that received assistance from a state agency. -/
  programReceivedStateAssistance : Bool := false
  /-- P07: the local jurisdiction engages in an activity that received assistance from a state agency. -/
  activityReceivedStateAssistance : Bool := false
  /-- P07: the labor standard was established by the local jurisdiction through its local police powers or spending powers. -/
  establishedByLocalPoliceOrSpendingPower : Bool := false
  /-- P07: the local labor standard is in explicit conflict with state law. -/
  explicitConflictWithStateLaw : Bool := false
  /-- P07: the local labor standard is explicitly preempted by state law. -/
  explicitlyPreemptedByStateLaw : Bool := false
  deriving DecidableEq, Repr

/-- Whether the local jurisdiction may enforce the state wage-payment requirement (P05). Does NOT cover other labor standards. -/
/- "(b) Local jurisdictions may enforce state labor standards requirements regarding the payment of wages set forth in Division 2 (commencing with Section 200)." -/
def localMayEnforceStateWageRule (c : Case) : Bool :=
  c.isLocalJurisdiction && c.stateRequirementIsDivision2WagePayment

/-- Whether the local jurisdiction's own labor standard takes effect with regard to the expenditure, program or activity (P07). Does NOT cover standards outside state-funded or state-assisted activity. -/
/- "(d) When a local jurisdiction expends funds that have been provided to it by a state agency, operates a program that has received assistance from a state agency, or engages in an activity that has received assistance from a state agency, labor standards established by the local jurisdiction through exercise of local police powers or spending powers shall take effect with regard to that expenditure, program, or activity, so long as those labor standards are not in explicit conflict with, or explicitly preempted by, state law."
   Reading: any one of the three triggers is enough; the standard must be neither in explicit conflict nor explicitly preempted. -/
def localStandardTakesEffect (c : Case) : Bool :=
  c.isLocalJurisdiction
    && (c.spendsStateProvidedFunds || c.programReceivedStateAssistance || c.activityReceivedStateAssistance)
    && c.establishedByLocalPoliceOrSpendingPower
    && !(c.explicitConflictWithStateLaw || c.explicitlyPreemptedByStateLaw)

#guard localMayEnforceStateWageRule { stateRequirementIsDivision2WagePayment := true } = true
#guard localMayEnforceStateWageRule {} = false
#guard localMayEnforceStateWageRule { isLocalJurisdiction := false, stateRequirementIsDivision2WagePayment := true } = false
#guard localStandardTakesEffect { spendsStateProvidedFunds := true, establishedByLocalPoliceOrSpendingPower := true } = true
#guard localStandardTakesEffect { programReceivedStateAssistance := true, establishedByLocalPoliceOrSpendingPower := true } = true
#guard localStandardTakesEffect { activityReceivedStateAssistance := true, establishedByLocalPoliceOrSpendingPower := true } = true
#guard localStandardTakesEffect { establishedByLocalPoliceOrSpendingPower := true } = false
#guard localStandardTakesEffect { spendsStateProvidedFunds := true } = false
#guard localStandardTakesEffect { spendsStateProvidedFunds := true, establishedByLocalPoliceOrSpendingPower := true, explicitConflictWithStateLaw := true } = false
#guard localStandardTakesEffect { spendsStateProvidedFunds := true, establishedByLocalPoliceOrSpendingPower := true, explicitlyPreemptedByStateLaw := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- local enforces Division 2 wage rule (P05): local jurisdictions may enforce Division 2 wage payment requirements
#guard (localMayEnforceStateWageRule {isLocalJurisdiction := true, stateRequirementIsDivision2WagePayment := true} == true)

-- local, not Division 2 wage rule (P05): authority is only for Division 2 wage payment
#guard (localMayEnforceStateWageRule {isLocalJurisdiction := true, stateRequirementIsDivision2WagePayment := false} == false)

-- not local, Division 2 (P02 P05): grant is to local jurisdictions
#guard (localMayEnforceStateWageRule {isLocalJurisdiction := false, stateRequirementIsDivision2WagePayment := true} == false)

-- state funds spent, own standard (P07): expenditure of state funds; no conflict or preemption
#guard (localStandardTakesEffect {spendsStateProvidedFunds := true, establishedByLocalPoliceOrSpendingPower := true} == true)

-- state-assisted program (P07): program received state assistance
#guard (localStandardTakesEffect {programReceivedStateAssistance := true, establishedByLocalPoliceOrSpendingPower := true} == true)

-- state-assisted activity (P07): activity received state assistance
#guard (localStandardTakesEffect {activityReceivedStateAssistance := true, establishedByLocalPoliceOrSpendingPower := true} == true)

-- all three triggers (P07): any trigger suffices
#guard (localStandardTakesEffect {spendsStateProvidedFunds := true, programReceivedStateAssistance := true, activityReceivedStateAssistance := true, establishedByLocalPoliceOrSpendingPower := true} == true)

-- no state funds or assistance (P07): P07 covers only state-funded or assisted expenditure, program, activity
#guard (localStandardTakesEffect {establishedByLocalPoliceOrSpendingPower := true} == false)

-- explicit conflict (P07): not if in explicit conflict
#guard (localStandardTakesEffect {spendsStateProvidedFunds := true, establishedByLocalPoliceOrSpendingPower := true, explicitConflictWithStateLaw := true} == false)

-- explicitly preempted (P07): not if explicitly preempted
#guard (localStandardTakesEffect {spendsStateProvidedFunds := true, establishedByLocalPoliceOrSpendingPower := true, explicitlyPreemptedByStateLaw := true} == false)

-- conflict and preempted (P07): both bars
#guard (localStandardTakesEffect {programReceivedStateAssistance := true, establishedByLocalPoliceOrSpendingPower := true, explicitConflictWithStateLaw := true, explicitlyPreemptedByStateLaw := true} == false)

-- not established by local powers (P07): only standards established through police or spending powers
#guard (localStandardTakesEffect {spendsStateProvidedFunds := true, establishedByLocalPoliceOrSpendingPower := false} == false)

-- not a local jurisdiction (P02 P07): P07 is about local jurisdictions
#guard (localStandardTakesEffect {isLocalJurisdiction := false, spendsStateProvidedFunds := true, establishedByLocalPoliceOrSpendingPower := true} == false)

end CaliforniaLaw.LAB.S1205
