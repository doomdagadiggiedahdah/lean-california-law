/-!
# Labor Code § 1405

Status: **passed**

## The law

Stats. 2002, Ch. 780, Sec. 1 (AB 2957, 2001-02 session). In force from 2003-01-01.

**P01** If the court determines that an employer conducted a reasonable investigation in good faith, and had reasonable grounds to believe that its conduct was not a violation of this chapter, the court may reduce the amount of any penalty imposed against the employer under this chapter.
-/

/-!
## Points a checker marked as unclear or missing

- The amount of any reduction is not specified by the section and is not modeled.
-/

namespace CaliforniaLaw.LAB.S1405

/-- Facts about a penalty imposed on an employer under the chapter (LAB 1405). -/
structure Case where
  /-- A penalty has been imposed against the employer under this chapter (P01). -/
  penalty_imposed : Bool := false
  /-- The court determines that the employer conducted a reasonable investigation in good faith (P01). Left to the court. -/
  court_found_reasonable_investigation_in_good_faith : Bool := false
  /-- The court determines that the employer had reasonable grounds to believe its conduct was not a violation of the chapter (P01). Left to the court. -/
  court_found_reasonable_grounds : Bool := false
  deriving DecidableEq, Repr

/-- Whether the court has power to reduce the penalty (P01): true only if a penalty was imposed and both court determinations were made.
It is discretionary ("may"), so true does not mean the penalty must be reduced. It does NOT give the amount of any reduction. -/
-- "If the court determines that an employer conducted a reasonable investigation in good
-- faith, and had reasonable grounds to believe that its conduct was not a violation of this
-- chapter, the court may reduce the amount of any penalty imposed against the employer."
def court_may_reduce_penalty (c : Case) : Bool :=
  c.penalty_imposed && c.court_found_reasonable_investigation_in_good_faith && c.court_found_reasonable_grounds

#guard court_may_reduce_penalty ({ penalty_imposed := true, court_found_reasonable_investigation_in_good_faith := true, court_found_reasonable_grounds := true } : Case) = true
#guard court_may_reduce_penalty ({ penalty_imposed := false, court_found_reasonable_investigation_in_good_faith := true, court_found_reasonable_grounds := true } : Case) = false
#guard court_may_reduce_penalty ({ penalty_imposed := true, court_found_reasonable_investigation_in_good_faith := false, court_found_reasonable_grounds := true } : Case) = false
#guard court_may_reduce_penalty ({ penalty_imposed := true, court_found_reasonable_investigation_in_good_faith := true, court_found_reasonable_grounds := false } : Case) = false
#guard court_may_reduce_penalty ({ penalty_imposed := true } : Case) = false
#guard court_may_reduce_penalty ({} : Case) = false
#guard court_may_reduce_penalty ({ court_found_reasonable_investigation_in_good_faith := true, court_found_reasonable_grounds := true } : Case) = false
#guard court_may_reduce_penalty ({ penalty_imposed := true, court_found_reasonable_grounds := true } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all three (P01): both findings and a penalty
#guard (court_may_reduce_penalty {penalty_imposed := true, court_found_reasonable_investigation_in_good_faith := true, court_found_reasonable_grounds := true} == true)

-- no investigation finding (P01): both findings required
#guard (court_may_reduce_penalty {penalty_imposed := true, court_found_reasonable_investigation_in_good_faith := false, court_found_reasonable_grounds := true} == false)

-- no grounds finding (P01): both findings required
#guard (court_may_reduce_penalty {penalty_imposed := true, court_found_reasonable_investigation_in_good_faith := true, court_found_reasonable_grounds := false} == false)

-- penalty only (P01): no findings
#guard (court_may_reduce_penalty {penalty_imposed := true} == false)

-- no penalty, both findings (P01): nothing to reduce
#guard (court_may_reduce_penalty {penalty_imposed := false, court_found_reasonable_investigation_in_good_faith := true, court_found_reasonable_grounds := true} == false)

-- no penalty, investigation only (P01): missing
#guard (court_may_reduce_penalty {court_found_reasonable_investigation_in_good_faith := true} == false)

-- no penalty, grounds only (P01): missing
#guard (court_may_reduce_penalty {court_found_reasonable_grounds := true} == false)

-- defaults (P01): nothing
#guard (court_may_reduce_penalty {} == false)

-- all three, decide form (P01): same as all three
#guard (decide (court_may_reduce_penalty {penalty_imposed := true, court_found_reasonable_investigation_in_good_faith := true, court_found_reasonable_grounds := true} = true))

-- findings without penalty negated (P01): no penalty imposed
#guard (!court_may_reduce_penalty {court_found_reasonable_investigation_in_good_faith := true, court_found_reasonable_grounds := true})

-- penalty and investigation only, negated (P01): grounds finding missing
#guard (!court_may_reduce_penalty {penalty_imposed := true, court_found_reasonable_investigation_in_good_faith := true})

-- penalty and grounds only, negated (P01): investigation finding missing
#guard (!court_may_reduce_penalty {penalty_imposed := true, court_found_reasonable_grounds := true})

end CaliforniaLaw.LAB.S1405
