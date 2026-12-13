/-!
# Vehicle Code § 23215

Status: **passed**

## The law

Stats. 1981, Ch. 940, Sec. 32. In force from between 1981-01-01 and 1983-01-01 (exact day not in files).

**P01** The department may, but shall not be required to, provide patrol or enforce the provisions of Section 23152 for offenses which occur other than upon a highway.
-/

/-!
## Points a checker marked as unclear or missing

- For offenses on a highway the code returns false. The section neither grants nor denies authority there. The function's doc limits its meaning to 'permitted by this section', so false is a fair answer.
- The 'shall not be required to' half of P01 (no duty) has no output; the model only gives permission.
-/

namespace CaliforniaLaw.VEH.S23215

/-- An offense asked about under this section (P01). -/
structure Case where
  /-- The offense is a violation of Section 23152 (P01). -/
  isSection23152Offense : Bool := false
  /-- The offense occurred upon a highway (P01). -/
  occurredOnHighway : Bool := false
  deriving DecidableEq, Repr

/-- Whether the department is permitted by this section to patrol or enforce Section 23152 for the offense: true only for a Section 23152 offense off a highway. It is permissive only, never required. Does NOT say whether it actually does so, or its authority on highways. -/
/- "The department may, but shall not be required to, provide patrol or enforce the provisions of
   Section 23152 for offenses which occur other than upon a highway." -/
def departmentMayPatrolOrEnforce (c : Case) : Bool :=
  c.isSection23152Offense && !c.occurredOnHighway

/- Tests -/
#guard departmentMayPatrolOrEnforce {} = false
#guard departmentMayPatrolOrEnforce { isSection23152Offense := true } = true
#guard departmentMayPatrolOrEnforce { isSection23152Offense := true, occurredOnHighway := true } = false
#guard departmentMayPatrolOrEnforce { occurredOnHighway := true } = false
#guard departmentMayPatrolOrEnforce { isSection23152Offense := true, occurredOnHighway := false } = true
#guard departmentMayPatrolOrEnforce { isSection23152Offense := false, occurredOnHighway := false } = false
#guard departmentMayPatrolOrEnforce { isSection23152Offense := false, occurredOnHighway := true } = false
#guard departmentMayPatrolOrEnforce { isSection23152Offense := true, occurredOnHighway := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- 23152 off highway (P01): may enforce off highway
#guard (departmentMayPatrolOrEnforce {isSection23152Offense := true, occurredOnHighway := false} == true)

-- 23152 on highway (P01): section covers only off-highway
#guard (departmentMayPatrolOrEnforce {isSection23152Offense := true, occurredOnHighway := true} == false)

-- other offense off highway (P01): only 23152
#guard (departmentMayPatrolOrEnforce {isSection23152Offense := false, occurredOnHighway := false} == false)

-- other offense on highway (P01): neither
#guard (departmentMayPatrolOrEnforce {isSection23152Offense := false, occurredOnHighway := true} == false)

-- defaults (P01): not a 23152 offense
#guard (departmentMayPatrolOrEnforce {} == false)

-- 23152 with default off-highway (P01): off highway by default
#guard (departmentMayPatrolOrEnforce {isSection23152Offense := true} == true)

-- highway only (P01): not 23152, and on highway
#guard (departmentMayPatrolOrEnforce {occurredOnHighway := true} == false)

-- off highway only flag (P01): not 23152
#guard (departmentMayPatrolOrEnforce {occurredOnHighway := false} == false)

-- highway flips result (P01): permission only off highway
#guard (departmentMayPatrolOrEnforce {isSection23152Offense := true, occurredOnHighway := false} != departmentMayPatrolOrEnforce {isSection23152Offense := true, occurredOnHighway := true})

-- 23152 flag flips result off highway (P01): only 23152 offenses
#guard (departmentMayPatrolOrEnforce {isSection23152Offense := true} != departmentMayPatrolOrEnforce {isSection23152Offense := false})

-- negated on-highway (P01): on highway not within section
#guard (!departmentMayPatrolOrEnforce {isSection23152Offense := true, occurredOnHighway := true})

-- both off-highway cases differ (P01): only 23152
#guard (decide (departmentMayPatrolOrEnforce {isSection23152Offense := false, occurredOnHighway := false} = false))

end CaliforniaLaw.VEH.S23215
