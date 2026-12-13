/-!
# Labor Code § 2804

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** Any contract or agreement, express or implied, made by any employee to waive the benefits of this article or any part thereof, is null and void, and this article shall not deprive any employee or his personal representative of any right or remedy to which he is entitled under the laws of this State.
-/

/-!
## Choices made where the text is open

- The clause that the article does not deprive an employee or personal representative of any right or remedy is not modelled (no remedy fact in the header). Should it be?
- Waivers made by someone other than the employee (for example a representative) are treated as not void under this rule; a person should confirm.
-/

/-!
## Points a checker marked as unclear or missing

- the second clause of P01 (the article does not take away any other right or remedy of the employee or personal representative) is not modelled. It does not change waiverIsVoid.
-/

namespace CaliforniaLaw.LAB.S2804

/-- A contract or agreement involving an employee. -/
structure Case where
  /-- True if made by an employee (P01). -/
  madeByEmployee : Bool := true
  /-- True if it waives the benefits of this article or any part of it (P01). -/
  waivesArticleBenefits : Bool := false
  /-- True if the waiver is express (false means implied) (P01). -/
  isExpress : Bool := true
  deriving DecidableEq, Repr

/-- True if the contract or agreement is null and void under this section. Does NOT cover other contract defects. -/
-- "Any contract or agreement, express or implied, made by any employee to waive the benefits of
-- this article or any part thereof, is null and void"
-- "Express or implied" covers both, so isExpress does not matter.
def waiverIsVoid (c : Case) : Bool :=
  c.madeByEmployee && c.waivesArticleBenefits

#guard waiverIsVoid { waivesArticleBenefits := true } == true
#guard waiverIsVoid { waivesArticleBenefits := true, isExpress := false } == true
#guard waiverIsVoid { waivesArticleBenefits := false } == false
#guard waiverIsVoid { waivesArticleBenefits := true, madeByEmployee := false } == false
#guard waiverIsVoid { waivesArticleBenefits := false, isExpress := false } == false
#guard waiverIsVoid { madeByEmployee := false } == false
#guard waiverIsVoid { waivesArticleBenefits := true, isExpress := true, madeByEmployee := true } == true
#guard waiverIsVoid {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- express waiver by employee (P01): express waiver is void
#guard (waiverIsVoid {madeByEmployee := true, waivesArticleBenefits := true, isExpress := true} == true)

-- implied waiver by employee (P01): express or implied
#guard (waiverIsVoid {madeByEmployee := true, waivesArticleBenefits := true, isExpress := false} == true)

-- no waiver, express (P01): does not waive article benefits
#guard (waiverIsVoid {madeByEmployee := true, waivesArticleBenefits := false, isExpress := true} == false)

-- no waiver, implied (P01): does not waive article benefits
#guard (waiverIsVoid {madeByEmployee := true, waivesArticleBenefits := false, isExpress := false} == false)

-- waiver not made by employee, express (P01): section covers contracts made by an employee
#guard (waiverIsVoid {madeByEmployee := false, waivesArticleBenefits := true, isExpress := true} == false)

-- waiver not made by employee, implied (P01): section covers contracts made by an employee
#guard (waiverIsVoid {madeByEmployee := false, waivesArticleBenefits := true, isExpress := false} == false)

-- neither, express (P01): no element met
#guard (waiverIsVoid {madeByEmployee := false, waivesArticleBenefits := false, isExpress := true} == false)

-- neither, implied (P01): no element met
#guard (waiverIsVoid {madeByEmployee := false, waivesArticleBenefits := false, isExpress := false} == false)

-- defaults (P01): default does not waive
#guard (waiverIsVoid {} == false)

-- waiver with defaults otherwise (P01): employee express waiver
#guard (waiverIsVoid {waivesArticleBenefits := true} == true)

-- implied waiver with default maker (P01): implied waiver by employee is void
#guard (waiverIsVoid {waivesArticleBenefits := true, isExpress := false} == true)

-- non-employee default waiver (P01): no waiver and not employee
#guard (waiverIsVoid {madeByEmployee := false} == false)

end CaliforniaLaw.LAB.S2804
