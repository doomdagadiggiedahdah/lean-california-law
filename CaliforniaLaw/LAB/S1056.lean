/-!
# Labor Code § 1056

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 203. In force from 1984-01-01.

**P01** Every public utility corporation violating Section 1055 is guilty of a misdemeanor punishable by a fine of not less than fifty dollars ($50) nor more than two hundred dollars ($200) for each offense, which fine shall be collected by the district attorney of the county in which the public utility corporation has its principal place of business.
-/

/-!
## Choices made where the text is open

- The collection of the fine by the district attorney of the county of the principal place of business is not modelled (no header fact for it).
-/

/-!
## Points a checker marked as unclear or missing

- Collection by the district attorney of the county where the corporation has its principal place of business is not modeled.
-/

namespace CaliforniaLaw.LAB.S1056

/-- Facts about one public utility corporation's violations of Section 1055 (P01). -/
structure Case where
  /-- The corporation is a public utility corporation (P01). -/
  isPublicUtilityCorp : Bool := false
  /-- Number of separate offenses of violating Section 1055 (P01). -/
  offenses : Nat := 0
  deriving DecidableEq, Repr

/-- Is the corporation guilty of a misdemeanor (P01)? True if it is a public utility corporation with at least one offense. -/
-- "Every public utility corporation violating Section 1055 is guilty of a misdemeanor"
def guiltyOfMisdemeanor (c : Case) : Bool :=
  c.isPublicUtilityCorp && decide (c.offenses ≥ 1)

/-- Minimum total fine in cents: $50 for each offense (P01). 0 if not guilty. Does NOT cover collection or other punishment. -/
-- "punishable by a fine of not less than fifty dollars ($50) ... for each offense"
def minFineCents (c : Case) : Nat :=
  if guiltyOfMisdemeanor c then 5000 * c.offenses else 0

/-- Maximum total fine in cents: $200 for each offense (P01). 0 if not guilty. Does NOT cover collection or other punishment. -/
-- "nor more than two hundred dollars ($200) for each offense"
def maxFineCents (c : Case) : Nat :=
  if guiltyOfMisdemeanor c then 20000 * c.offenses else 0

#guard guiltyOfMisdemeanor {} == false
#guard guiltyOfMisdemeanor { isPublicUtilityCorp := true, offenses := 0 } == false
#guard guiltyOfMisdemeanor { isPublicUtilityCorp := true, offenses := 1 } == true
#guard guiltyOfMisdemeanor { isPublicUtilityCorp := false, offenses := 3 } == false
#guard minFineCents { isPublicUtilityCorp := true, offenses := 1 } == 5000
#guard maxFineCents { isPublicUtilityCorp := true, offenses := 1 } == 20000
#guard minFineCents { isPublicUtilityCorp := true, offenses := 3 } == 15000
#guard maxFineCents { isPublicUtilityCorp := true, offenses := 3 } == 60000
#guard minFineCents { isPublicUtilityCorp := false, offenses := 3 } == 0
#guard maxFineCents { isPublicUtilityCorp := true, offenses := 0 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- utility, one offense, guilty (P01): violating 1055 is a misdemeanor
#guard (guiltyOfMisdemeanor {isPublicUtilityCorp := true, offenses := 1} == true)

-- utility, zero offenses (P01): no violation
#guard (guiltyOfMisdemeanor {isPublicUtilityCorp := true, offenses := 0} == false)

-- not utility, one offense (P01): applies to public utility corporations
#guard (guiltyOfMisdemeanor {isPublicUtilityCorp := false, offenses := 1} == false)

-- utility, five offenses guilty (P01): violations
#guard (guiltyOfMisdemeanor {isPublicUtilityCorp := true, offenses := 5} == true)

-- min fine one offense (P01): not less than $50
#guard (minFineCents {isPublicUtilityCorp := true, offenses := 1} == 5000)

-- max fine one offense (P01): not more than $200
#guard (maxFineCents {isPublicUtilityCorp := true, offenses := 1} == 20000)

-- min fine two offenses (P01): $50 for each offense x 2
#guard (minFineCents {isPublicUtilityCorp := true, offenses := 2} == 10000)

-- max fine two offenses (P01): $200 for each offense x 2
#guard (maxFineCents {isPublicUtilityCorp := true, offenses := 2} == 40000)

-- min fine three offenses (P01): 3 x 5000
#guard (minFineCents {isPublicUtilityCorp := true, offenses := 3} == 15000)

-- max fine three offenses (P01): 3 x 20000
#guard (maxFineCents {isPublicUtilityCorp := true, offenses := 3} == 60000)

-- min fine zero offenses (P01): not guilty
#guard (minFineCents {isPublicUtilityCorp := true, offenses := 0} == 0)

-- max fine zero offenses (P01): not guilty
#guard (maxFineCents {isPublicUtilityCorp := true, offenses := 0} == 0)

-- min fine not utility (P01): not a public utility corporation
#guard (minFineCents {isPublicUtilityCorp := false, offenses := 4} == 0)

-- max fine not utility (P01): not a public utility corporation
#guard (maxFineCents {isPublicUtilityCorp := false, offenses := 4} == 0)

-- min fine ten offenses (P01): 10 x 5000
#guard (minFineCents {isPublicUtilityCorp := true, offenses := 10} == 50000)

-- max fine ten offenses (P01): 10 x 20000
#guard (maxFineCents {isPublicUtilityCorp := true, offenses := 10} == 200000)

end CaliforniaLaw.LAB.S1056
