/-!
# Labor Code § 252

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Upon application of either the employer or the employee, the wages earned in seasonal labor shall be paid in the presence of the Labor Commissioner, or his deputy or agent.
-/

/-!
## Choices made where the text is open

- P01: "seasonal labor" depends on "a period greater than one month". Assumed more than 30 days.
- P01: "either the employer or the employee" is read as: one application from either side is enough, and the other side cannot object.
- P01: the definition of seasonal labor lives in another section; its tests are repeated in this rule from the header facts.
- Whether a period of 29, 30 or 31 days is "greater than one month" for seasonal labor.
-/

/-!
## Points a checker marked as unclear or missing

- The section does not define 'seasonal labor'. The code embeds a definition (hired in state, services outside, more than 30 days, paid in state at termination rather than fixed intervals) that the section's text does not supply. Within this section, seasonality is effectively a given fact, and the embedded test only narrows it.
- 'greater than one month' is taken as more than 30 days in the embedded definition. That is a fair choice when only days are given.
- Who must be present (Commissioner, deputy or agent) is not modeled. The output is only whether the presence requirement applies.
-/

namespace CaliforniaLaw.LAB.S252

/-- Facts about wages for one piece of labor (LAB 252, P01; "seasonal labor" as defined in LAB 250). -/
structure Case where
  /-- The person was hired in California (LAB 250). -/
  hiredInState : Bool := false
  /-- The services are performed outside California (LAB 250). -/
  servicesOutsideState : Bool := false
  /-- Length of the period of the work, in days. The definition requires greater than one month. -/
  periodDays : Nat := 0
  /-- The wages are to be paid in California (LAB 250). -/
  wagesPaidInState : Bool := false
  /-- The wages are to be paid at fixed intervals (LAB 250). -/
  paidAtFixedIntervals : Bool := false
  /-- The wages are to be paid at the termination of the employment (LAB 250). -/
  paidAtTermination : Bool := false
  /-- The employer has applied to have the wages paid before the Labor Commissioner (P01). -/
  employerApplied : Bool := false
  /-- The employee has applied to have the wages paid before the Labor Commissioner (P01). -/
  employeeApplied : Bool := false
  deriving DecidableEq, Repr

/-- True when the wages must be paid in the presence of the Labor Commissioner or the deputy or agent (P01). It does not say who pays or how much. -/
/- "Upon application of either the employer or the employee, the wages earned in seasonal labor shall be paid in the presence of the Labor Commissioner, or his deputy or agent."
   Seasonal labor (LAB 250, copied here, no cross-use): hired in the State, services outside the State, period greater than one month (taken as more than 30 days), wages to be paid in the State, not at fixed intervals but at termination. -/
def mustPayBeforeCommissioner (c : Case) : Bool :=
  let seasonal : Bool :=
    c.hiredInState && c.servicesOutsideState && decide (c.periodDays > 30) &&
      c.wagesPaidInState && !c.paidAtFixedIntervals && c.paidAtTermination
  seasonal && (c.employerApplied || c.employeeApplied)

def tSeasonal : Case :=
  { hiredInState := true, servicesOutsideState := true, periodDays := 31,
    wagesPaidInState := true, paidAtTermination := true }

#guard mustPayBeforeCommissioner { tSeasonal with employerApplied := true } = true
#guard mustPayBeforeCommissioner { tSeasonal with employeeApplied := true } = true
#guard mustPayBeforeCommissioner { tSeasonal with employerApplied := true, employeeApplied := true } = true
#guard mustPayBeforeCommissioner tSeasonal = false
#guard mustPayBeforeCommissioner { tSeasonal with periodDays := 30, employeeApplied := true } = false
#guard mustPayBeforeCommissioner { tSeasonal with periodDays := 29, employeeApplied := true } = false
#guard mustPayBeforeCommissioner { tSeasonal with hiredInState := false, employeeApplied := true } = false
#guard mustPayBeforeCommissioner { tSeasonal with servicesOutsideState := false, employeeApplied := true } = false
#guard mustPayBeforeCommissioner { tSeasonal with wagesPaidInState := false, employerApplied := true } = false
#guard mustPayBeforeCommissioner { tSeasonal with paidAtFixedIntervals := true, employerApplied := true } = false
#guard mustPayBeforeCommissioner { tSeasonal with paidAtTermination := false, employerApplied := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- seasonal, employee applied (P01): application of the employee
#guard (mustPayBeforeCommissioner {hiredInState := true, servicesOutsideState := true, periodDays := 60, wagesPaidInState := true, paidAtTermination := true, employeeApplied := true} == true)

-- seasonal, employer applied (P01): application of the employer
#guard (mustPayBeforeCommissioner {hiredInState := true, servicesOutsideState := true, periodDays := 60, wagesPaidInState := true, paidAtTermination := true, employerApplied := true} == true)

-- seasonal, both applied (P01): either suffices
#guard (mustPayBeforeCommissioner {hiredInState := true, servicesOutsideState := true, periodDays := 60, wagesPaidInState := true, paidAtTermination := true, employerApplied := true, employeeApplied := true} == true)

-- seasonal, no application (P01): only upon application
#guard (mustPayBeforeCommissioner {hiredInState := true, servicesOutsideState := true, periodDays := 60, wagesPaidInState := true, paidAtTermination := true} == false)

-- services in state (P01): not seasonal labor
#guard (mustPayBeforeCommissioner {hiredInState := true, servicesOutsideState := false, periodDays := 60, wagesPaidInState := true, paidAtTermination := true, employeeApplied := true} == false)

-- fixed intervals (P01): not seasonal labor
#guard (mustPayBeforeCommissioner {hiredInState := true, servicesOutsideState := true, periodDays := 60, wagesPaidInState := true, paidAtFixedIntervals := true, paidAtTermination := true, employeeApplied := true} == false)

-- 20 days (P01): not greater than one month
#guard (mustPayBeforeCommissioner {hiredInState := true, servicesOutsideState := true, periodDays := 20, wagesPaidInState := true, paidAtTermination := true, employeeApplied := true} == false)

-- 28 days, employer applied (P01): not greater than one month
#guard (mustPayBeforeCommissioner {hiredInState := true, servicesOutsideState := true, periodDays := 28, wagesPaidInState := true, paidAtTermination := true, employerApplied := true} == false)

-- 32 days (P01): greater than any month
#guard (mustPayBeforeCommissioner {hiredInState := true, servicesOutsideState := true, periodDays := 32, wagesPaidInState := true, paidAtTermination := true, employeeApplied := true} == true)

-- hired out of state (P01): not seasonal labor
#guard (mustPayBeforeCommissioner {hiredInState := false, servicesOutsideState := true, periodDays := 60, wagesPaidInState := true, paidAtTermination := true, employeeApplied := true} == false)

-- wages paid out of state (P01): not seasonal labor
#guard (mustPayBeforeCommissioner {hiredInState := true, servicesOutsideState := true, periodDays := 60, wagesPaidInState := false, paidAtTermination := true, employeeApplied := true} == false)

-- not paid at termination (P01): not seasonal labor
#guard (mustPayBeforeCommissioner {hiredInState := true, servicesOutsideState := true, periodDays := 60, wagesPaidInState := true, employerApplied := true} == false)

end CaliforniaLaw.LAB.S252
