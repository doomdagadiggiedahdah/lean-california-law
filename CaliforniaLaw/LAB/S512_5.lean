/-!
# Labor Code § 512.5

Status: **passed**

## The law

Stats. 2003, Ch. 327, Sec. 1 (AB 98, 2003-04 session). In force from 2004-01-01.

**P01** (a) Notwithstanding any provision of this chapter, if the Industrial Welfare Commission adopts or amends an order that applies to an employee of a public agency who operates a commercial motor vehicle, it may exempt that employee from the application of the provisions of that order which relate to meal periods or rest periods, consistent with the health and welfare of that employee, if he or she is covered by a valid collective bargaining agreement.

**P02** (b) “Commercial motor vehicle” for the purposes of this section has the same meaning as provided in subdivision (b) of Section 15210 of the Vehicle Code.

**P03** (c) “Public agency” for the purposes of this section means the state and any political subdivision of the state, including any city, county, city and county, or special district.
-/

/-!
## Choices made where the text is open

- Does "consistent with the health and welfare of that employee" limit the IWC's power (a required condition) or only describe how it should exercise it? I treated it as a required condition, as the header has a field for it.
- Does "if he or she is covered by a valid collective bargaining agreement" attach to the whole power or only to the exemption? I treated it as required for the exemption.
- Whether the employee operates a "commercial motor vehicle" under Vehicle Code 15210(b) is not in this section, so it is one input field.
-/

namespace CaliforniaLaw.LAB.S512_5

/-- A public agency employee and a possible Industrial Welfare Commission order (LAB 512.5). -/
structure Case where
  /-- P01: the IWC adopts or amends an order applying to the employee. -/
  iwcAdoptsOrAmendsOrder : Bool := false
  /-- P03: employer is the state or a political subdivision (city, county, city and county, special district). -/
  employerIsPublicAgency : Bool := false
  /-- P01, P02: employee operates a commercial motor vehicle (Vehicle Code 15210(b) definition; one yes/no field). -/
  operatesCommercialMotorVehicle : Bool := false
  /-- P01: employee is covered by a valid collective bargaining agreement. -/
  coveredByValidCBA : Bool := false
  /-- P01: the exemption is consistent with the health and welfare of the employee. -/
  consistentWithHealthAndWelfare : Bool := false
  deriving DecidableEq, Repr

/-- True if the IWC may exempt this employee from the order's meal period and rest period provisions (P01-P03). Does not cover whether it actually does. -/
/- "if the Industrial Welfare Commission adopts or amends an order that applies to an employee of a public agency who operates a commercial motor vehicle, it may exempt that employee from the application of the provisions of that order which relate to meal periods or rest periods, consistent with the health and welfare of that employee, if he or she is covered by a valid collective bargaining agreement."
   "Public agency" means the state and any political subdivision of the state. All conditions are required together. -/
def iwcMayExempt (c : Case) : Bool :=
  c.iwcAdoptsOrAmendsOrder && c.employerIsPublicAgency && c.operatesCommercialMotorVehicle
    && c.coveredByValidCBA && c.consistentWithHealthAndWelfare

#guard iwcMayExempt { iwcAdoptsOrAmendsOrder := true, employerIsPublicAgency := true, operatesCommercialMotorVehicle := true, coveredByValidCBA := true, consistentWithHealthAndWelfare := true }
#guard !iwcMayExempt {}
#guard !iwcMayExempt { employerIsPublicAgency := true, operatesCommercialMotorVehicle := true, coveredByValidCBA := true, consistentWithHealthAndWelfare := true }
#guard !iwcMayExempt { iwcAdoptsOrAmendsOrder := true, operatesCommercialMotorVehicle := true, coveredByValidCBA := true, consistentWithHealthAndWelfare := true }
#guard !iwcMayExempt { iwcAdoptsOrAmendsOrder := true, employerIsPublicAgency := true, coveredByValidCBA := true, consistentWithHealthAndWelfare := true }
#guard !iwcMayExempt { iwcAdoptsOrAmendsOrder := true, employerIsPublicAgency := true, operatesCommercialMotorVehicle := true, consistentWithHealthAndWelfare := true }
#guard !iwcMayExempt { iwcAdoptsOrAmendsOrder := true, employerIsPublicAgency := true, operatesCommercialMotorVehicle := true, coveredByValidCBA := true }
#guard !iwcMayExempt { iwcAdoptsOrAmendsOrder := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions (P01 P02 P03): all met
#guard (iwcMayExempt {iwcAdoptsOrAmendsOrder := true, employerIsPublicAgency := true, operatesCommercialMotorVehicle := true, coveredByValidCBA := true, consistentWithHealthAndWelfare := true} == true)

-- nothing (P01): none met
#guard (iwcMayExempt {} == false)

-- no IWC order (P01): needs order adopted or amended
#guard (iwcMayExempt {employerIsPublicAgency := true, operatesCommercialMotorVehicle := true, coveredByValidCBA := true, consistentWithHealthAndWelfare := true} == false)

-- private employer (P01 P03): public agency only
#guard (iwcMayExempt {iwcAdoptsOrAmendsOrder := true, operatesCommercialMotorVehicle := true, coveredByValidCBA := true, consistentWithHealthAndWelfare := true} == false)

-- no commercial vehicle (P01 P02): must operate CMV
#guard (iwcMayExempt {iwcAdoptsOrAmendsOrder := true, employerIsPublicAgency := true, coveredByValidCBA := true, consistentWithHealthAndWelfare := true} == false)

-- no CBA (P01): must have valid CBA
#guard (iwcMayExempt {iwcAdoptsOrAmendsOrder := true, employerIsPublicAgency := true, operatesCommercialMotorVehicle := true, consistentWithHealthAndWelfare := true} == false)

-- not consistent with health (P01): must be consistent with health and welfare
#guard (iwcMayExempt {iwcAdoptsOrAmendsOrder := true, employerIsPublicAgency := true, operatesCommercialMotorVehicle := true, coveredByValidCBA := true} == false)

-- only CBA and health (P01): missing order, agency, CMV
#guard (iwcMayExempt {coveredByValidCBA := true, consistentWithHealthAndWelfare := true} == false)

-- public CMV driver no CBA no health (P01): missing CBA and health
#guard (iwcMayExempt {iwcAdoptsOrAmendsOrder := true, employerIsPublicAgency := true, operatesCommercialMotorVehicle := true} == false)

-- private CMV no CBA (P01): missing agency and CBA
#guard (iwcMayExempt {iwcAdoptsOrAmendsOrder := true, operatesCommercialMotorVehicle := true, consistentWithHealthAndWelfare := true} == false)

-- only order (P01): missing others
#guard (iwcMayExempt {iwcAdoptsOrAmendsOrder := true} == false)

-- all but order and CMV (P01): missing order and CMV
#guard (iwcMayExempt {employerIsPublicAgency := true, coveredByValidCBA := true, consistentWithHealthAndWelfare := true} == false)

end CaliforniaLaw.LAB.S512_5
