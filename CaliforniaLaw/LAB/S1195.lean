/-!
# Labor Code § 1195

Status: **passed**

## The law

Stats. 1979, Ch. 373. In force from between 1979-01-01 and 1981-01-01 (exact day not in files).

**P01** Any person may register with the Division of Labor Standards Enforcement a complaint that the wage paid to an employee for whom a minimum wage has been fixed by the commission is less than that rate.

**P02** The division shall investigate the matter and take all proceedings necessary to enforce the payment of a wage not less than the minimum wage.
-/

/-!
## Points a checker marked as unclear or missing

- P01-P02: the duty is triggered by a complaint that alleges an underpayment, not by an actual underpayment; the code models it that way. That is a fair reading of 'investigate the matter'.
- P01: 'less than that rate' is strict, so a wage equal to the minimum is not a covered complaint. The code takes this as a Bool allegation flag and does not compare amounts, which fits the words.
-/

namespace CaliforniaLaw.LAB.S1195

/-- A wage complaint to the Division of Labor Standards Enforcement. -/
structure Case where
  /-- True if a complaint was registered with the Division by any person (P01). -/
  complaintRegistered : Bool := false
  /-- True if the complaint concerns an employee for whom a minimum wage has been fixed by the commission (P01). -/
  employeeHasFixedMinimumWage : Bool := false
  /-- True if the complaint states that the wage paid is less than that fixed rate (P01). -/
  complaintAllegesBelowMinimum : Bool := false
  deriving DecidableEq, Repr

/-- Whether the Division must investigate and take all proceedings necessary to enforce payment of at least the minimum wage (P02). Does NOT say whether the wage was in fact below minimum. -/
/- P01: "Any person may register with the Division of Labor Standards Enforcement a complaint that the wage paid to an employee for whom a minimum wage has been fixed by the commission is less than that rate."
   P02: "The division shall investigate the matter and take all proceedings necessary to enforce the payment of a wage not less than the minimum wage."
   The duty arises once such a complaint is registered. -/
def divisionMustInvestigate (c : Case) : Bool :=
  c.complaintRegistered && c.employeeHasFixedMinimumWage && c.complaintAllegesBelowMinimum

#guard divisionMustInvestigate { complaintRegistered := true, employeeHasFixedMinimumWage := true, complaintAllegesBelowMinimum := true } = true
#guard divisionMustInvestigate {} = false
#guard divisionMustInvestigate { employeeHasFixedMinimumWage := true, complaintAllegesBelowMinimum := true } = false
#guard divisionMustInvestigate { complaintRegistered := true, complaintAllegesBelowMinimum := true } = false
#guard divisionMustInvestigate { complaintRegistered := true, employeeHasFixedMinimumWage := true } = false
#guard divisionMustInvestigate { complaintRegistered := true } = false
#guard divisionMustInvestigate { complaintAllegesBelowMinimum := true } = false
#guard divisionMustInvestigate { employeeHasFixedMinimumWage := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01 P02): complaint registered, so the division shall investigate
#guard (divisionMustInvestigate {complaintRegistered := true, employeeHasFixedMinimumWage := true, complaintAllegesBelowMinimum := true} == true)

-- no complaint registered (P01 P02): no complaint to investigate
#guard (divisionMustInvestigate {complaintRegistered := false, employeeHasFixedMinimumWage := true, complaintAllegesBelowMinimum := true} == false)

-- no fixed minimum wage (P01): complaint must concern employee with fixed minimum
#guard (divisionMustInvestigate {complaintRegistered := true, employeeHasFixedMinimumWage := false, complaintAllegesBelowMinimum := true} == false)

-- does not allege below minimum (P01): complaint must say wage is less than that rate
#guard (divisionMustInvestigate {complaintRegistered := true, employeeHasFixedMinimumWage := true, complaintAllegesBelowMinimum := false} == false)

-- registered only (P01): other elements missing
#guard (divisionMustInvestigate {complaintRegistered := true} == false)

-- fixed wage only (P01): no complaint
#guard (divisionMustInvestigate {employeeHasFixedMinimumWage := true} == false)

-- allegation only (P01): no complaint
#guard (divisionMustInvestigate {complaintAllegesBelowMinimum := true} == false)

-- nothing (P01): no complaint
#guard (divisionMustInvestigate {complaintRegistered := false, employeeHasFixedMinimumWage := false, complaintAllegesBelowMinimum := false} == false)

-- defaults (P01): all false by default
#guard (divisionMustInvestigate {} == false)

-- all elements, negated form (P02): duty arises
#guard (!(divisionMustInvestigate {complaintRegistered := true, employeeHasFixedMinimumWage := true, complaintAllegesBelowMinimum := true}) == false)

-- registered and below minimum, no fixed wage, decide form (P01): no fixed minimum
#guard (decide (divisionMustInvestigate {complaintRegistered := true, complaintAllegesBelowMinimum := true} = false))

-- fixed wage and allegation, not registered, decide form (P01): not registered
#guard (decide (divisionMustInvestigate {employeeHasFixedMinimumWage := true, complaintAllegesBelowMinimum := true} = false))

end CaliforniaLaw.LAB.S1195
