/-!
# Labor Code § 751.5

Status: **passed**

## The law

Stats. 1995, Ch. 903, Sec. 4 (AB 739, 1995-96 session). In force from 1996-01-01.

**P01** Where emergency repairs to, or maintenance or replacement of, machinery or equipment are necessary for the continuous operation thereof, the hours that an employee may be engaged in performing the emergency repairs, maintenance, or replacement, may, during the pendency of the emergency, exceed the period specified in Section 750.
-/

/-!
## Choices made where the text is open

- The text says hours "may" exceed the Section 750 period; read as a permission that applies only while all three facts hold. It sets no upper limit on the extra hours.
- What counts as an "emergency" or as "necessary for the continuous operation" is a judgment not defined in this section; taken from the Case facts.
- The Section 750 period is not in this section, so the rule cannot compare actual hours.
-/

/-!
## Points a checker marked as unclear or missing

- the Section 750 period itself and the split between emergency-work hours and other hours are not modelled.
-/

namespace CaliforniaLaw.LAB.S751_5

/-- Facts about one employee's emergency work (Labor Code 751.5). -/
structure Case where
  /-- Emergency repairs to, or maintenance or replacement of, machinery or equipment are necessary for its continuous operation (P01). -/
  emergencyRepairNecessaryForContinuousOperation : Bool := false
  /-- The emergency is still pending at the time in question (P01). -/
  emergencyPending : Bool := false
  /-- The employee is engaged in performing those emergency repairs, maintenance or replacement (P01). -/
  employeeEngagedInEmergencyWork : Bool := false
  deriving DecidableEq, Repr

/-- Whether the employee's hours of this work may exceed the period specified in Section 750 (P01). Does NOT say what that period is or cover pay. -/
-- P01: "Where emergency repairs to, or maintenance or replacement of, machinery or equipment are necessary for the continuous operation thereof, the hours that an employee may be engaged in performing the emergency repairs, maintenance, or replacement, may, during the pendency of the emergency, exceed the period specified in Section 750."
def mayExceedSection750Period (c : Case) : Bool :=
  c.emergencyRepairNecessaryForContinuousOperation
  && c.emergencyPending
  && c.employeeEngagedInEmergencyWork

#guard mayExceedSection750Period {} == false
#guard mayExceedSection750Period { emergencyRepairNecessaryForContinuousOperation := true, emergencyPending := true, employeeEngagedInEmergencyWork := true } == true
#guard mayExceedSection750Period { emergencyRepairNecessaryForContinuousOperation := true, emergencyPending := true } == false
#guard mayExceedSection750Period { emergencyRepairNecessaryForContinuousOperation := true, employeeEngagedInEmergencyWork := true } == false
#guard mayExceedSection750Period { emergencyPending := true, employeeEngagedInEmergencyWork := true } == false
#guard mayExceedSection750Period { emergencyRepairNecessaryForContinuousOperation := true } == false
#guard mayExceedSection750Period { emergencyPending := true } == false
#guard mayExceedSection750Period { employeeEngagedInEmergencyWork := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three met (P01): emergency work during pendency
#guard (mayExceedSection750Period {emergencyRepairNecessaryForContinuousOperation := true, emergencyPending := true, employeeEngagedInEmergencyWork := true} == true)

-- emergency over (P01): only during the pendency of the emergency
#guard (mayExceedSection750Period {emergencyRepairNecessaryForContinuousOperation := true, employeeEngagedInEmergencyWork := true} == false)

-- employee not doing the emergency work (P01): only hours engaged in the emergency work
#guard (mayExceedSection750Period {emergencyRepairNecessaryForContinuousOperation := true, emergencyPending := true} == false)

-- repairs not necessary for continuous operation (P01): repairs must be necessary for continuous operation
#guard (mayExceedSection750Period {emergencyPending := true, employeeEngagedInEmergencyWork := true} == false)

-- nothing (P01): no emergency
#guard (mayExceedSection750Period {} == false)

-- only necessary repair (P01): not pending, not engaged
#guard (mayExceedSection750Period {emergencyRepairNecessaryForContinuousOperation := true} == false)

-- only pending (P01): no qualifying repair, not engaged
#guard (mayExceedSection750Period {emergencyPending := true} == false)

-- only engaged (P01): no qualifying emergency
#guard (mayExceedSection750Period {employeeEngagedInEmergencyWork := true} == false)

-- ending the emergency changes the answer (P01): pendency is required
#guard ((mayExceedSection750Period {emergencyRepairNecessaryForContinuousOperation := true, emergencyPending := true, employeeEngagedInEmergencyWork := true} && !(mayExceedSection750Period {emergencyRepairNecessaryForContinuousOperation := true, emergencyPending := false, employeeEngagedInEmergencyWork := true})) == true)

-- switching employee off the work changes the answer (P01): engagement in the work is required
#guard ((mayExceedSection750Period {emergencyRepairNecessaryForContinuousOperation := true, emergencyPending := true, employeeEngagedInEmergencyWork := true} && !(mayExceedSection750Period {emergencyRepairNecessaryForContinuousOperation := true, emergencyPending := true, employeeEngagedInEmergencyWork := false})) == true)

-- removing necessity changes the answer (P01): necessity for continuous operation is required
#guard ((mayExceedSection750Period {emergencyRepairNecessaryForContinuousOperation := true, emergencyPending := true, employeeEngagedInEmergencyWork := true} && !(mayExceedSection750Period {emergencyRepairNecessaryForContinuousOperation := false, emergencyPending := true, employeeEngagedInEmergencyWork := true})) == true)

-- all three explicit via decide (P01): all conditions met
#guard (decide (mayExceedSection750Period {emergencyRepairNecessaryForContinuousOperation := true, emergencyPending := true, employeeEngagedInEmergencyWork := true} = true))

end CaliforniaLaw.LAB.S751_5
