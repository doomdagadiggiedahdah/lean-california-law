/-!
# Code of Civil Procedure § 316

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** No action can be brought for or in respect to real property by any person claiming under letters patent or grants from this State, unless the same might have been commenced by the people as herein specified, in case such patent had not been issued or grant made.
-/

/-!
## Choices made where the text is open

- Whether "the people might have commenced" the action is decided by other sections ("as herein specified") not given here; it is taken as one yes/no input.
-/

/-!
## Points a checker marked as unclear or missing

- Whether the people could have commenced the action depends on other sections. It is reduced to a single flag.
-/

namespace CaliforniaLaw.CCP.S316

/-- An action concerning real property. -/
structure Case where
  /-- True if the action is for or in respect to real property (P01). -/
  aboutRealProperty : Bool := true
  /-- True if the plaintiff claims under letters patent or a grant from this State (P01). -/
  claimsUnderStatePatentOrGrant : Bool := false
  /-- True if the people could have commenced the action as specified in the surrounding provisions had the patent not issued or grant not been made. This is decided by other sections; one yes/no field (P01). -/
  peopleCouldHaveCommenced : Bool := false
  deriving DecidableEq, Repr

/-- True if the action may be brought under this section (not barred by it). Does NOT cover other bars or merits. -/
-- "No action can be brought for or in respect to real property by any person claiming under
-- letters patent or grants from this State, unless the same might have been commenced by the
-- people as herein specified, in case such patent had not been issued or grant made."
-- Barred only when all three: real property, claim under State patent/grant, and the people
-- could not have commenced it.
def actionNotBarred (c : Case) : Bool :=
  !(c.aboutRealProperty && c.claimsUnderStatePatentOrGrant && !c.peopleCouldHaveCommenced)

#guard actionNotBarred { claimsUnderStatePatentOrGrant := true, peopleCouldHaveCommenced := false } = false
#guard actionNotBarred { claimsUnderStatePatentOrGrant := true, peopleCouldHaveCommenced := true } = true
#guard actionNotBarred { claimsUnderStatePatentOrGrant := false, peopleCouldHaveCommenced := false } = true
#guard actionNotBarred { aboutRealProperty := false, claimsUnderStatePatentOrGrant := true } = true
#guard actionNotBarred {} = true
#guard actionNotBarred { aboutRealProperty := false } = true
#guard actionNotBarred { claimsUnderStatePatentOrGrant := true, peopleCouldHaveCommenced := true, aboutRealProperty := false } = true
#guard actionNotBarred { claimsUnderStatePatentOrGrant := false, peopleCouldHaveCommenced := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- patent claimant, people could have sued (P01): condition satisfied
#guard (actionNotBarred {aboutRealProperty := true, claimsUnderStatePatentOrGrant := true, peopleCouldHaveCommenced := true} == true)

-- patent claimant, people could not have sued (P01): barred
#guard (actionNotBarred {aboutRealProperty := true, claimsUnderStatePatentOrGrant := true, peopleCouldHaveCommenced := false} == false)

-- not a patent claimant (P01): section only restricts patent/grant claimants
#guard (actionNotBarred {aboutRealProperty := true, claimsUnderStatePatentOrGrant := false, peopleCouldHaveCommenced := false} == true)

-- not real property, patent claimant (P01): only actions about real property
#guard (actionNotBarred {aboutRealProperty := false, claimsUnderStatePatentOrGrant := true, peopleCouldHaveCommenced := false} == true)

-- not real property, not claimant (P01): section does not apply
#guard (actionNotBarred {aboutRealProperty := false, claimsUnderStatePatentOrGrant := false} == true)

-- not real property, claimant, people could (P01): not barred
#guard (actionNotBarred {aboutRealProperty := false, claimsUnderStatePatentOrGrant := true, peopleCouldHaveCommenced := true} == true)

-- real property, not claimant, people could (P01): not barred
#guard (actionNotBarred {aboutRealProperty := true, claimsUnderStatePatentOrGrant := false, peopleCouldHaveCommenced := true} == true)

-- defaults (P01): default not a patent claimant
#guard (actionNotBarred {} == true)

-- claimant only (defaults otherwise) (P01): real property default true, people could not
#guard (actionNotBarred {claimsUnderStatePatentOrGrant := true} == false)

-- claimant and people could (defaults) (P01): condition met
#guard (actionNotBarred {claimsUnderStatePatentOrGrant := true, peopleCouldHaveCommenced := true} == true)

-- barred via decide (P01): barred
#guard (decide (actionNotBarred {aboutRealProperty := true, claimsUnderStatePatentOrGrant := true} = false))

-- allowed via decide (P01): allowed
#guard (decide (actionNotBarred {aboutRealProperty := true, claimsUnderStatePatentOrGrant := true, peopleCouldHaveCommenced := true} = true))

end CaliforniaLaw.CCP.S316
