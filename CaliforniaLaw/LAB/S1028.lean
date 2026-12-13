/-!
# Labor Code § 1028

Status: **passed**

## The law

Stats. 1984, Ch. 1103, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** An employee may file a complaint with the Labor Commissioner if he or she believes that he or she has been denied reasonable accommodation as required by this chapter.

**P02** Sections 98, 98.1, 98.2, 98.3, 98.4, 98.5, 98.6, and 98.7 shall be applicable to a complaint filed pursuant to this section.
-/

/-!
## Points a checker marked as unclear or missing

- there is no field saying whether the accommodation was one 'required by this chapter' rather than by some other law. The belief field's documentation includes that phrase, so it is covered.
- P02 (Sections 98-98.7 apply to the complaint) is procedural and not modeled. It does not change whether the employee may file.
-/

namespace CaliforniaLaw.LAB.S1028

/-- Facts about a possible complaint to the Labor Commissioner (LAB 1028). -/
structure Case where
  /-- The person is an employee (P01). -/
  isEmployee : Bool := false
  /-- The employee believes they were denied reasonable accommodation as required by this chapter (P01). Belief, not proof, is what counts. -/
  believesDeniedAccommodation : Bool := false
  deriving DecidableEq, Repr

/-- True if the employee may file a complaint with the Labor Commissioner under this section (P01).
Does NOT say whether the complaint succeeds; Sections 98 to 98.7 govern the procedure (P02). -/
-- "An employee may file a complaint with the Labor Commissioner if he or she believes that
-- he or she has been denied reasonable accommodation as required by this chapter."
def mayFileComplaint (c : Case) : Bool :=
  c.isEmployee && c.believesDeniedAccommodation

#guard mayFileComplaint { isEmployee := true, believesDeniedAccommodation := true } == true
#guard mayFileComplaint { isEmployee := true } == false
#guard mayFileComplaint { believesDeniedAccommodation := true } == false
#guard mayFileComplaint {} == false
#guard mayFileComplaint { isEmployee := false, believesDeniedAccommodation := false } == false
#guard mayFileComplaint { isEmployee := true, believesDeniedAccommodation := false } == false
#guard mayFileComplaint { isEmployee := false, believesDeniedAccommodation := true } == false
#guard (!mayFileComplaint { isEmployee := true }) == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- employee who believes denied (P01): employee may file if he or she believes accommodation denied
#guard (mayFileComplaint {isEmployee := true, believesDeniedAccommodation := true} == true)

-- employee who believes (decide) (P01): P01
#guard (decide (mayFileComplaint {isEmployee := true, believesDeniedAccommodation := true} = true))

-- employee who believes (anonymous) (P01): P01
#guard (mayFileComplaint (⟨true, true⟩ : Case) == true)

-- employee who believes (bare) (P01): P01
#guard (mayFileComplaint {believesDeniedAccommodation := true, isEmployee := true})

-- employee without belief (P01): right depends on belief of denial
#guard (mayFileComplaint {isEmployee := true, believesDeniedAccommodation := false} == false)

-- employee without belief (anonymous) (P01): no belief
#guard (mayFileComplaint (⟨true, false⟩ : Case) == false)

-- non-employee who believes (P01): right given to an employee
#guard (mayFileComplaint {isEmployee := false, believesDeniedAccommodation := true} == false)

-- non-employee who believes (anonymous) (P01): not an employee
#guard (mayFileComplaint (⟨false, true⟩ : Case) == false)

-- neither (P01): neither
#guard (mayFileComplaint {} == false)

-- neither (not) (P01): neither
#guard (!mayFileComplaint {isEmployee := false, believesDeniedAccommodation := false})

-- belief flips (P01): belief required
#guard (mayFileComplaint {isEmployee := true, believesDeniedAccommodation := true} != mayFileComplaint {isEmployee := true})

-- employee status flips (P01): must be an employee
#guard (mayFileComplaint {isEmployee := true, believesDeniedAccommodation := true} != mayFileComplaint {believesDeniedAccommodation := true})

end CaliforniaLaw.LAB.S1028
