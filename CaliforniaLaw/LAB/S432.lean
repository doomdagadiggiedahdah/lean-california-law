/-!
# Labor Code § 432

Status: **passed**

## The law

Stats. 1969, Ch. 714. In force from between 1969-01-01 and 1971-01-01 (exact day not in files).

**P01** If an employee or applicant signs any instrument relating to the obtaining or holding of employment, he shall be given a copy of the instrument upon request.
-/

/-!
## Choices made where the text is open

- The section does not say who must give the copy, how fast, at what cost, or what happens if it is not given. None of this is modelled.
- It is not stated whether the person must be an employee or applicant when signing or when asking. Both are covered by one flag in the header.
-/

/-!
## Points a checker marked as unclear or missing

- the section does not say who must give the copy or when. The code correctly leaves both out.
-/

namespace CaliforniaLaw.LAB.S432

/-- Facts about one request for a copy of a signed instrument (LAB 432, P01). -/
structure Case where
  /-- The person is an employee or an applicant for employment (P01). -/
  isEmployeeOrApplicant : Bool := false
  /-- The person signed an instrument (P01). -/
  signedInstrument : Bool := false
  /-- The instrument relates to obtaining or holding employment (P01). -/
  instrumentRelatesToEmployment : Bool := false
  /-- The person asked for a copy of the instrument (P01). -/
  requestedCopy : Bool := false
  deriving DecidableEq, Repr

/-- True if the person must be given a copy of the instrument on request. It does
NOT cover timing, cost, who must give it, or remedies; those are not in the section. -/
-- "If an employee or applicant signs any instrument relating to the obtaining or holding of
-- employment, he shall be given a copy of the instrument upon request."
def copyMustBeGiven (c : Case) : Bool :=
  c.isEmployeeOrApplicant && c.signedInstrument && c.instrumentRelatesToEmployment
    && c.requestedCopy

#guard copyMustBeGiven
  { isEmployeeOrApplicant := true, signedInstrument := true, instrumentRelatesToEmployment := true,
    requestedCopy := true } == true
#guard copyMustBeGiven
  { isEmployeeOrApplicant := true, signedInstrument := true, instrumentRelatesToEmployment := true,
    requestedCopy := false } == false
#guard copyMustBeGiven
  { isEmployeeOrApplicant := true, signedInstrument := true, instrumentRelatesToEmployment := false,
    requestedCopy := true } == false
#guard copyMustBeGiven
  { isEmployeeOrApplicant := true, signedInstrument := false, instrumentRelatesToEmployment := true,
    requestedCopy := true } == false
#guard copyMustBeGiven
  { isEmployeeOrApplicant := false, signedInstrument := true, instrumentRelatesToEmployment := true,
    requestedCopy := true } == false
#guard copyMustBeGiven {} == false
#guard copyMustBeGiven { requestedCopy := true } == false
#guard copyMustBeGiven { isEmployeeOrApplicant := true, requestedCopy := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): signed employment instrument, copy requested
#guard (copyMustBeGiven {isEmployeeOrApplicant := true, signedInstrument := true, instrumentRelatesToEmployment := true, requestedCopy := true} == true)

-- not employee or applicant (P01): only employees or applicants
#guard (copyMustBeGiven {isEmployeeOrApplicant := false, signedInstrument := true, instrumentRelatesToEmployment := true, requestedCopy := true} == false)

-- did not sign (P01): only instruments the person signed
#guard (copyMustBeGiven {isEmployeeOrApplicant := true, signedInstrument := false, instrumentRelatesToEmployment := true, requestedCopy := true} == false)

-- unrelated instrument (P01): must relate to obtaining or holding employment
#guard (copyMustBeGiven {isEmployeeOrApplicant := true, signedInstrument := true, instrumentRelatesToEmployment := false, requestedCopy := true} == false)

-- no request (P01): copy given upon request
#guard (copyMustBeGiven {isEmployeeOrApplicant := true, signedInstrument := true, instrumentRelatesToEmployment := true, requestedCopy := false} == false)

-- nothing (P01): no condition met
#guard (copyMustBeGiven {} == false)

-- not employee, not signed (P01): two conditions missing
#guard (copyMustBeGiven {instrumentRelatesToEmployment := true, requestedCopy := true} == false)

-- not employee, unrelated (P01): two conditions missing
#guard (copyMustBeGiven {signedInstrument := true, requestedCopy := true} == false)

-- not employee, no request (P01): two conditions missing
#guard (copyMustBeGiven {signedInstrument := true, instrumentRelatesToEmployment := true} == false)

-- not signed, unrelated (P01): two conditions missing
#guard (copyMustBeGiven {isEmployeeOrApplicant := true, requestedCopy := true} == false)

-- not signed, no request (P01): two conditions missing
#guard (copyMustBeGiven {isEmployeeOrApplicant := true, instrumentRelatesToEmployment := true} == false)

-- unrelated, no request (P01): two conditions missing
#guard (copyMustBeGiven {isEmployeeOrApplicant := true, signedInstrument := true} == false)

end CaliforniaLaw.LAB.S432
