/-!
# Labor Code § 406

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Any property put up by an employee, or applicant as a part of the contract of employment, directly or indirectly, shall be deemed to be put up as a bond and is subject to the provisions of this article whether the property is put up on a note or as a loan or an investment and regardless of the wording of the agreement under which it is put up.
-/

/-!
## Choices made where the text is open

- "Put up by an employee, or applicant as a part of the contract of employment" could mean the contract condition applies to both employee and applicant, or only to the applicant. The plainest reading, applying to both, was used.
- directOrIndirect = false (property put up neither directly nor indirectly) with the other conditions met: the words "directly or indirectly" cover every way of putting up, so it is unclear what a false value means.
-/

namespace CaliforniaLaw.LAB.S406

/-- Facts about property put up in connection with employment (P01). -/
structure Case where
  /-- The property was put up by an employee or an applicant for employment (P01). -/
  putUpByEmployeeOrApplicant : Bool := false
  /-- The property was put up as a part of the contract of employment (P01). -/
  partOfEmploymentContract : Bool := false
  /-- The property was put up directly or indirectly (true if either; P01). -/
  directOrIndirect : Bool := true
  /-- The property was put up on a note, as a loan, or as an investment (does not change the answer; P01). -/
  putUpAsNoteLoanOrInvestment : Bool := false
  /-- The agreement's wording calls it something other than a bond (does not change the answer; P01). -/
  wordingDeniesBond : Bool := false
  deriving DecidableEq, Repr

/-- True when the property is deemed put up as a bond and so is subject to the provisions of this article (P01). Does NOT cover what those provisions require. -/
/- P01: "Any property put up by an employee, or applicant as a part of the contract of employment, directly or indirectly,
   shall be deemed to be put up as a bond and is subject to the provisions of this article whether the property is put
   up on a note or as a loan or an investment and regardless of the wording of the agreement under which it is put up."
   Reading: the note/loan/investment and wording fields are ignored. -/
def deemedBond (c : Case) : Bool :=
  c.putUpByEmployeeOrApplicant && c.partOfEmploymentContract && c.directOrIndirect

#guard deemedBond {} == false
#guard deemedBond { putUpByEmployeeOrApplicant := true, partOfEmploymentContract := true } == true
#guard deemedBond { putUpByEmployeeOrApplicant := true, partOfEmploymentContract := true, wordingDeniesBond := true } == true
#guard deemedBond { putUpByEmployeeOrApplicant := true, partOfEmploymentContract := true, putUpAsNoteLoanOrInvestment := true } == true
#guard deemedBond { putUpByEmployeeOrApplicant := true, partOfEmploymentContract := false } == false
#guard deemedBond { putUpByEmployeeOrApplicant := false, partOfEmploymentContract := true } == false
#guard deemedBond { putUpByEmployeeOrApplicant := true, partOfEmploymentContract := true, directOrIndirect := false } == false
#guard deemedBond { putUpByEmployeeOrApplicant := true, partOfEmploymentContract := true, putUpAsNoteLoanOrInvestment := true, wordingDeniesBond := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employee property under contract (P01): deemed put up as bond
#guard (deemedBond { putUpByEmployeeOrApplicant := true, partOfEmploymentContract := true } == true)

-- as loan (P01): whether on a note, loan or investment
#guard (deemedBond { putUpByEmployeeOrApplicant := true, partOfEmploymentContract := true, putUpAsNoteLoanOrInvestment := true } == true)

-- wording denies bond (P01): regardless of wording
#guard (deemedBond { putUpByEmployeeOrApplicant := true, partOfEmploymentContract := true, wordingDeniesBond := true } == true)

-- loan and wording denies (P01): both irrelevant
#guard (deemedBond { putUpByEmployeeOrApplicant := true, partOfEmploymentContract := true, putUpAsNoteLoanOrInvestment := true, wordingDeniesBond := true } == true)

-- not part of contract (P01): must be part of contract of employment
#guard (deemedBond { putUpByEmployeeOrApplicant := true, partOfEmploymentContract := false } == false)

-- not by employee or applicant (P01): must be put up by employee or applicant
#guard (deemedBond { putUpByEmployeeOrApplicant := false, partOfEmploymentContract := true } == false)

-- defaults (P01): nothing
#guard (deemedBond {} == false)

-- loan but not in contract (P01): not part of contract
#guard (deemedBond { putUpByEmployeeOrApplicant := true, putUpAsNoteLoanOrInvestment := true } == false)

-- wording denies, not by employee (P01): not employee or applicant
#guard (deemedBond { partOfEmploymentContract := true, wordingDeniesBond := true } == false)

-- loan, not by employee (P01): not employee or applicant
#guard (deemedBond { partOfEmploymentContract := true, putUpAsNoteLoanOrInvestment := true } == false)

-- wording denies, not in contract (P01): not part of contract
#guard (deemedBond { putUpByEmployeeOrApplicant := true, wordingDeniesBond := true } == false)

-- explicit direct (P01): directly or indirectly
#guard (decide (deemedBond { putUpByEmployeeOrApplicant := true, partOfEmploymentContract := true, directOrIndirect := true } = true))

-- neither, but loan and wording (P01): core conditions missing
#guard (deemedBond { putUpAsNoteLoanOrInvestment := true, wordingDeniesBond := true } == false)

end CaliforniaLaw.LAB.S406
