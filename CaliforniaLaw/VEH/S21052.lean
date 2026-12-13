/-!
# Vehicle Code § 21052

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** The provisions of this code applicable to the drivers of vehicles upon the highways apply to the drivers of all vehicles while engaged in the course of employment by this State, any political subdivision thereof, any municipal corporation, or any district, including authorized emergency vehicles subject to those exemptions granted such authorized emergency vehicles in this code.
-/

/-!
## Choices made where the text is open

- For a driver employed by someone other than the State, a subdivision, a municipal corporation or a district, this section is silent. I return 0, meaning this section does not make the provisions apply. Other law may still apply them to such drivers. Is 0 the intended output?
- The exemption for emergency vehicles is applied only when the vehicle is an authorized emergency vehicle and the provision grants it an exemption. Whether the exemption is limited to particular conditions is outside this section.
- Driver employed by an "other" (private) employer: this section only extends the provisions to public drivers and is silent on others.
- Public employee not in the course of employment: the section does not address it.
-/

/-!
## Points a checker marked as unclear or missing

- For non-government employers, or outside the course of employment, the code returns 0. This section is silent there, and the code's own docstring says its scope is this section only. That is a fair reading, although the provisions of course apply to those drivers through the code generally.
-/

namespace CaliforniaLaw.VEH.S21052

/-- Who employs the driver (P01). -/
inductive Employer where
  | state
  | politicalSubdivision
  | municipalCorporation
  | district
  | other
  deriving DecidableEq, Repr

/-- One driver on a highway (P01). -/
structure Case where
  /-- Who employs the driver (P01). -/
  employer : Employer := Employer.other
  /-- The driver is engaged in the course of that employment at the time (P01). -/
  inCourseOfEmployment : Bool := false
  /-- The vehicle is an authorized emergency vehicle (P01). -/
  authorizedEmergencyVehicle : Bool := false
  /-- The particular Vehicle Code provision in question grants an exemption to authorized emergency vehicles (P01). -/
  provisionExemptsEmergencyVehicle : Bool := false
  deriving DecidableEq, Repr

/-- "this State, any political subdivision thereof, any municipal corporation, or any district". -/
def isGovernmentEmployer (e : Employer) : Bool :=
  match e with
  | Employer.other => false
  | _ => true

/-- Do the Vehicle Code provisions applicable to drivers on highways apply to this driver? 1 = yes, 0 = no. Does NOT cover what the provisions require. -/
-- "The provisions of this code applicable to the drivers of vehicles upon the highways apply to
-- the drivers of all vehicles while engaged in the course of employment by this State, any
-- political subdivision thereof, any municipal corporation, or any district, including authorized
-- emergency vehicles subject to those exemptions granted such authorized emergency vehicles in
-- this code."
-- Reading: applies for government employees in the course of employment; an emergency vehicle
-- keeps any exemption the provision grants. For other employers this section says nothing, so 0.
def codeAppliesToDriver (c : Case) : Nat :=
  if isGovernmentEmployer c.employer && c.inCourseOfEmployment
      && !(c.authorizedEmergencyVehicle && c.provisionExemptsEmergencyVehicle) then 1 else 0

#guard codeAppliesToDriver {} == 0
#guard codeAppliesToDriver { employer := Employer.state, inCourseOfEmployment := true } == 1
#guard codeAppliesToDriver { employer := Employer.politicalSubdivision, inCourseOfEmployment := true } == 1
#guard codeAppliesToDriver { employer := Employer.municipalCorporation, inCourseOfEmployment := true } == 1
#guard codeAppliesToDriver { employer := Employer.district, inCourseOfEmployment := true } == 1
#guard codeAppliesToDriver { employer := Employer.state, inCourseOfEmployment := false } == 0
#guard codeAppliesToDriver { employer := Employer.other, inCourseOfEmployment := true } == 0
#guard codeAppliesToDriver { employer := Employer.state, inCourseOfEmployment := true, authorizedEmergencyVehicle := true, provisionExemptsEmergencyVehicle := true } == 0
#guard codeAppliesToDriver { employer := Employer.state, inCourseOfEmployment := true, authorizedEmergencyVehicle := true, provisionExemptsEmergencyVehicle := false } == 1
#guard codeAppliesToDriver { employer := Employer.state, inCourseOfEmployment := true, authorizedEmergencyVehicle := false, provisionExemptsEmergencyVehicle := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- state employee on duty (P01): applies to drivers employed by this State
#guard (codeAppliesToDriver {employer := Employer.state, inCourseOfEmployment := true} == 1)

-- political subdivision employee (P01): political subdivision listed
#guard (codeAppliesToDriver {employer := Employer.politicalSubdivision, inCourseOfEmployment := true} == 1)

-- municipal corporation employee (P01): municipal corporation listed
#guard (codeAppliesToDriver {employer := Employer.municipalCorporation, inCourseOfEmployment := true} == 1)

-- district employee (P01): district listed
#guard (codeAppliesToDriver {employer := Employer.district, inCourseOfEmployment := true} == 1)

-- state emergency vehicle, provision exempts (P01): subject to exemptions granted authorized emergency vehicles
#guard (codeAppliesToDriver {employer := Employer.state, inCourseOfEmployment := true, authorizedEmergencyVehicle := true, provisionExemptsEmergencyVehicle := true} == 0)

-- state emergency vehicle, no exemption (P01): emergency vehicles included; no exemption in this provision
#guard (codeAppliesToDriver {employer := Employer.state, inCourseOfEmployment := true, authorizedEmergencyVehicle := true} == 1)

-- state ordinary vehicle, provision exempts emergency (P01): exemption only for authorized emergency vehicles
#guard (codeAppliesToDriver {employer := Employer.state, inCourseOfEmployment := true, provisionExemptsEmergencyVehicle := true} == 1)

-- district emergency vehicle exempt (P01): exemption applies
#guard (codeAppliesToDriver {employer := Employer.district, inCourseOfEmployment := true, authorizedEmergencyVehicle := true, provisionExemptsEmergencyVehicle := true} == 0)

-- municipal emergency vehicle, no exemption (P01): no exemption in provision
#guard (codeAppliesToDriver {employer := Employer.municipalCorporation, inCourseOfEmployment := true, authorizedEmergencyVehicle := true, provisionExemptsEmergencyVehicle := false} == 1)

-- political subdivision emergency exempt (P01): exemption applies
#guard (codeAppliesToDriver {employer := Employer.politicalSubdivision, inCourseOfEmployment := true, authorizedEmergencyVehicle := true, provisionExemptsEmergencyVehicle := true} == 0)

-- municipal ordinary vehicle, provision exempts emergency (P01): not an emergency vehicle
#guard (codeAppliesToDriver {employer := Employer.municipalCorporation, inCourseOfEmployment := true, provisionExemptsEmergencyVehicle := true} == 1)

-- district emergency vehicle, no exemption (P01): no exemption in provision
#guard (codeAppliesToDriver {employer := Employer.district, inCourseOfEmployment := true, authorizedEmergencyVehicle := true} == 1)

end CaliforniaLaw.VEH.S21052
