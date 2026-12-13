/-!
# Labor Code § 1425

Status: **passed**

## The law

Stats. 2019, Ch. 715, Sec. 3 (AB 547, 2019-20 session). In force from 2020-01-01.

**P01** Proof of current and valid registration shall be by an official Division of Labor Standards Enforcement registration form.

**P02** The Division of Labor Standards Enforcement shall issue two types of registrations, one for registrants with employees and one for registrants with no employees.
-/

namespace CaliforniaLaw.LAB.S1425

/-- Facts for LAB 1425. -/
structure Case where
  /-- P02: number of employees the registrant has. -/
  employeeCount : Nat := 0
  /-- P01: the proof offered is an official Division of Labor Standards Enforcement registration form. -/
  proofIsOfficialDLSEForm : Bool := false
  deriving DecidableEq, Repr

/-- P02: the type of registration the Division issues: 1 for a registrant with employees, 2 for a registrant with no employees. -/
-- "one for registrants with employees and one for registrants with no employees."
def registrationTypeCode (c : Case) : Nat :=
  if c.employeeCount = 0 then 2 else 1

/-- P01: 1 if the proof offered is acceptable proof of current and valid registration (an official DLSE registration form); 0 otherwise. Does NOT decide whether the registration is actually current or valid. -/
-- "Proof of current and valid registration shall be by an official Division of
-- Labor Standards Enforcement registration form."
def proofAcceptable (c : Case) : Nat :=
  if c.proofIsOfficialDLSEForm then 1 else 0

#guard registrationTypeCode { employeeCount := 0 } = 2
#guard registrationTypeCode { employeeCount := 1 } = 1
#guard registrationTypeCode { employeeCount := 2 } = 1
#guard registrationTypeCode { employeeCount := 100 } = 1
#guard proofAcceptable { proofIsOfficialDLSEForm := true } = 1
#guard proofAcceptable { proofIsOfficialDLSEForm := false } = 0
#guard proofAcceptable {} = 0
#guard registrationTypeCode {} = 2

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no employees (P02): registration for registrants with no employees
#guard (registrationTypeCode {employeeCount := 0} == 2)

-- one employee (P02): has employees
#guard (registrationTypeCode {employeeCount := 1} == 1)

-- two employees (P02): has employees
#guard (registrationTypeCode {employeeCount := 2} == 1)

-- many employees (P02): has employees
#guard (registrationTypeCode {employeeCount := 500} == 1)

-- defaults (P02): zero employees
#guard (registrationTypeCode {} == 2)

-- type ignores proof form (P02): type depends only on employees
#guard (registrationTypeCode {employeeCount := 0, proofIsOfficialDLSEForm := true} == 2 && registrationTypeCode {employeeCount := 3, proofIsOfficialDLSEForm := true} == 1)

-- official form (P01): proof is by official DLSE form
#guard (proofAcceptable {proofIsOfficialDLSEForm := true} == 1)

-- unofficial proof (P01): only official form
#guard (proofAcceptable {proofIsOfficialDLSEForm := false} == 0)

-- official form, with employees (P01): employees irrelevant
#guard (proofAcceptable {employeeCount := 10, proofIsOfficialDLSEForm := true} == 1)

-- unofficial, with employees (P01): only official form
#guard (proofAcceptable {employeeCount := 10, proofIsOfficialDLSEForm := false} == 0)

-- proof defaults (P01): not official form
#guard (proofAcceptable {} == 0)

-- boundary 0 vs 1 employee (P02): 2 - 1
#guard (registrationTypeCode {employeeCount := 0} - registrationTypeCode {employeeCount := 1} == 1)

end CaliforniaLaw.LAB.S1425
