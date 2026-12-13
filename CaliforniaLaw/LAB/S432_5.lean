/-!
# Labor Code § 432.5

Status: **passed**

## The law

Stats. 1963, Ch. 559. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** No employer, or agent, manager, superintendent, or officer thereof, shall require any employee or applicant for employment to agree, in writing, to any term or condition which is known by such employer, or agent, manager, superintendent, or officer thereof to be prohibited by law.
-/

/-!
## Choices made where the text is open

- Employer "knows" a term is prohibited (knownToBeProhibited true) but the term is in fact not prohibited by law (termProhibitedByLaw false): "known ... to be prohibited" could be read as requiring actual prohibition, or as turning only on the employer's belief.
-/

namespace CaliforniaLaw.LAB.S432_5

/-- One requirement an employer placed on an employee or applicant (P01). -/
structure Case where
  /-- The person imposing the requirement is an employer or its agent, manager, superintendent, or officer (P01). -/
  byEmployerOrAgent : Bool := false
  /-- The person required is an employee or applicant for employment (P01). -/
  onEmployeeOrApplicant : Bool := false
  /-- The employee/applicant was required to agree to a term or condition in writing (P01). -/
  requiredWrittenAgreement : Bool := false
  /-- The term or condition is prohibited by law (P01). -/
  termProhibitedByLaw : Bool := false
  /-- The employer or its agent, manager, superintendent, or officer knew the term was prohibited by law (P01). -/
  knownToBeProhibited : Bool := false
  deriving DecidableEq, Repr

/-- True if the requirement is barred by this section. Does not cover penalties or whether the term is actually prohibited elsewhere (that is a given fact). -/
-- "No employer, or agent, manager, superintendent, or officer thereof, shall require any
-- employee or applicant for employment to agree, in writing, to any term or condition
-- which is known by such employer, or agent, manager, superintendent, or officer thereof
-- to be prohibited by law."
-- All five facts must hold.
def isViolation (c : Case) : Bool :=
  c.byEmployerOrAgent && c.onEmployeeOrApplicant && c.requiredWrittenAgreement
    && c.termProhibitedByLaw && c.knownToBeProhibited

#guard isViolation { byEmployerOrAgent := true, onEmployeeOrApplicant := true, requiredWrittenAgreement := true, termProhibitedByLaw := true, knownToBeProhibited := true } = true
#guard isViolation { onEmployeeOrApplicant := true, requiredWrittenAgreement := true, termProhibitedByLaw := true, knownToBeProhibited := true } = false
#guard isViolation { byEmployerOrAgent := true, requiredWrittenAgreement := true, termProhibitedByLaw := true, knownToBeProhibited := true } = false
#guard isViolation { byEmployerOrAgent := true, onEmployeeOrApplicant := true, termProhibitedByLaw := true, knownToBeProhibited := true } = false
#guard isViolation { byEmployerOrAgent := true, onEmployeeOrApplicant := true, requiredWrittenAgreement := true, knownToBeProhibited := true } = false
#guard isViolation { byEmployerOrAgent := true, onEmployeeOrApplicant := true, requiredWrittenAgreement := true, termProhibitedByLaw := true } = false
#guard isViolation {} = false
#guard isViolation { byEmployerOrAgent := true, onEmployeeOrApplicant := true, requiredWrittenAgreement := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): employer requires written agreement to a term known to be prohibited
#guard (isViolation { byEmployerOrAgent := true, onEmployeeOrApplicant := true, requiredWrittenAgreement := true, termProhibitedByLaw := true, knownToBeProhibited := true } == true)

-- not by employer or agent (P01): applies to employers and their agents, managers, superintendents, officers
#guard (isViolation { byEmployerOrAgent := false, onEmployeeOrApplicant := true, requiredWrittenAgreement := true, termProhibitedByLaw := true, knownToBeProhibited := true } == false)

-- not on employee or applicant (P01): must be required of an employee or applicant
#guard (isViolation { byEmployerOrAgent := true, onEmployeeOrApplicant := false, requiredWrittenAgreement := true, termProhibitedByLaw := true, knownToBeProhibited := true } == false)

-- not in writing (P01): must be required to agree in writing
#guard (isViolation { byEmployerOrAgent := true, onEmployeeOrApplicant := true, requiredWrittenAgreement := false, termProhibitedByLaw := true, knownToBeProhibited := true } == false)

-- term not prohibited and not known (P01): term must be prohibited by law and known so
#guard (isViolation { byEmployerOrAgent := true, onEmployeeOrApplicant := true, requiredWrittenAgreement := true, termProhibitedByLaw := false, knownToBeProhibited := false } == false)

-- prohibited but not known (P01): must be known by the employer to be prohibited
#guard (isViolation { byEmployerOrAgent := true, onEmployeeOrApplicant := true, requiredWrittenAgreement := true, termProhibitedByLaw := true, knownToBeProhibited := false } == false)

-- nothing (P01): no element
#guard (isViolation {} == false)

-- only employer element (P01): other elements missing
#guard (isViolation { byEmployerOrAgent := true } == false)

-- oral requirement of known prohibited term (P01): neither in writing nor known
#guard (isViolation { byEmployerOrAgent := true, onEmployeeOrApplicant := true, requiredWrittenAgreement := false, termProhibitedByLaw := true, knownToBeProhibited := false } == false)

-- non-employer and non-employee (P01): wrong parties
#guard (isViolation { byEmployerOrAgent := false, onEmployeeOrApplicant := false, requiredWrittenAgreement := true, termProhibitedByLaw := true, knownToBeProhibited := true } == false)

-- all except writing and parties (P01): missing employer, employee, writing
#guard (isViolation { termProhibitedByLaw := true, knownToBeProhibited := true } == false)

-- all elements via decide (P01): every element present
#guard (decide (isViolation { byEmployerOrAgent := true, onEmployeeOrApplicant := true, requiredWrittenAgreement := true, termProhibitedByLaw := true, knownToBeProhibited := true } = true))

end CaliforniaLaw.LAB.S432_5
