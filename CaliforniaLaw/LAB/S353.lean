/-!
# Labor Code § 353

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Every employer shall keep accurate records of all gratuities received by him, whether received directly from the employee or indirectly by means of deductions from the wages of the employee or otherwise.

**P02** Such records shall be open to inspection at all reasonable hours by the department.
-/

/-!
## Choices made where the text is open

- "At all reasonable hours" is modelled by the header's atReasonableHour flag. What counts as reasonable is left to a court.
- If the employer has received no gratuities, I say there is nothing to inspect (0). The text does not say what happens then.
- The section does not say what "the department" is. That is not modelled.
- An employer that received no gratuities: whether it "must keep records" (vacuously) or not is not settled by the words.
- Inspection when the department has made no request: the function asks about "the time of the request"; the section says records are open at all reasonable hours without reference to a request.
- Inspection request to an employer that received no gratuities.
-/

/-!
## Points a checker marked as unclear or missing

- The section frames inspection as a standing duty ('open to inspection at all reasonable hours'). The code models it as a duty triggered by a department request at a reasonable hour. That is a fair operationalisation.
- The accuracy of the records and whether they cover all gratuities are not represented. Compliance (as opposed to the duty) cannot be evaluated.
-/

namespace CaliforniaLaw.LAB.S353

/-- One employer's situation (P01, P02). -/
structure Case where
  /-- The person is an employer (P01). -/
  isEmployer : Bool := true
  /-- The employer has received gratuities, whether directly from the employee or indirectly through wage deductions or otherwise (P01). -/
  receivedGratuities : Bool := false
  /-- The department asks to inspect the gratuity records (P02). -/
  departmentRequestsInspection : Bool := false
  /-- The request is made at a reasonable hour (P02). -/
  atReasonableHour : Bool := true
  deriving DecidableEq, Repr

/-- Must the employer keep accurate records of gratuities received? 1 = yes, 0 = no. Does NOT cover how long records are kept or any penalty. -/
-- "Every employer shall keep accurate records of all gratuities received by him, whether
-- received directly from the employee or indirectly by means of deductions from the wages of the
-- employee or otherwise."
def mustKeepRecords (c : Case) : Nat :=
  if c.isEmployer && c.receivedGratuities then 1 else 0

/-- Must the employer's gratuity records be open to department inspection at the time of the request? 1 = yes, 0 = no. Does NOT cover penalties. -/
-- "Such records shall be open to inspection at all reasonable hours by the department."
-- Records exist only if the employer must keep them; the request must be at a reasonable hour.
def mustOpenForInspection (c : Case) : Nat :=
  if mustKeepRecords c == 1 && c.departmentRequestsInspection && c.atReasonableHour then 1 else 0

#guard mustKeepRecords {} == 0
#guard mustKeepRecords { receivedGratuities := true } == 1
#guard mustKeepRecords { isEmployer := false, receivedGratuities := true } == 0
#guard mustKeepRecords { isEmployer := true, receivedGratuities := false } == 0
#guard mustOpenForInspection { receivedGratuities := true, departmentRequestsInspection := true } == 1
#guard mustOpenForInspection { receivedGratuities := true, departmentRequestsInspection := true, atReasonableHour := false } == 0
#guard mustOpenForInspection { receivedGratuities := true, departmentRequestsInspection := false } == 0
#guard mustOpenForInspection { receivedGratuities := false, departmentRequestsInspection := true } == 0
#guard mustOpenForInspection { isEmployer := false, receivedGratuities := true, departmentRequestsInspection := true } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employer received gratuities (P01): every employer shall keep records of gratuities received
#guard (mustKeepRecords {isEmployer := true, receivedGratuities := true} == 1)

-- defaults with gratuities (P01): isEmployer defaults true
#guard (mustKeepRecords {receivedGratuities := true} == 1)

-- non-employer received gratuities (P01): duty is on employers
#guard (mustKeepRecords {isEmployer := false, receivedGratuities := true} == 0)

-- non-employer nothing received (P01): duty is on employers
#guard (mustKeepRecords {isEmployer := false} == 0)

-- keep records regardless of request (P01): record duty does not depend on inspection
#guard (mustKeepRecords {receivedGratuities := true, departmentRequestsInspection := true} == 1)

-- keep records, unreasonable hour irrelevant (P01): record duty does not depend on hour
#guard (mustKeepRecords {receivedGratuities := true, atReasonableHour := false} == 1)

-- non-employer with request (P01): duty is on employers
#guard (mustKeepRecords {isEmployer := false, receivedGratuities := true, departmentRequestsInspection := true} == 0)

-- inspection at reasonable hour (P01 P02): open to inspection at all reasonable hours
#guard (mustOpenForInspection {isEmployer := true, receivedGratuities := true, departmentRequestsInspection := true, atReasonableHour := true} == 1)

-- inspection defaults (P02): defaults: employer, reasonable hour
#guard (mustOpenForInspection {receivedGratuities := true, departmentRequestsInspection := true} == 1)

-- inspection at unreasonable hour (P02): only at reasonable hours
#guard (mustOpenForInspection {receivedGratuities := true, departmentRequestsInspection := true, atReasonableHour := false} == 0)

-- non-employer inspection request (P01 P02): records duty only on employers
#guard (mustOpenForInspection {isEmployer := false, receivedGratuities := true, departmentRequestsInspection := true} == 0)

-- non-employer unreasonable hour (P01 P02): not employer, not reasonable hour
#guard (mustOpenForInspection {isEmployer := false, receivedGratuities := true, departmentRequestsInspection := true, atReasonableHour := false} == 0)

end CaliforniaLaw.LAB.S353
