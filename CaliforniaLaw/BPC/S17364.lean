/-!
# Business and Professions Code § 17364

Status: **passed**

## The law

Stats. 1983, Ch. 738, Sec. 2. In force from 1983-11-01.

**P01** Every failure to comply with any provision of this chapter constitutes unfair competition and shall be enforced under Chapter 5 (commencing with Section 17200).
-/

/-!
## Points a checker marked as unclear or missing

- The model cannot tell whether a failure is under 'this chapter' or another one; the caller has to count only failures under this chapter.
-/

namespace CaliforniaLaw.BPC.S17364

/-- Facts about a person's compliance with the chapter (P01). -/
structure Case where
  /-- Number of separate failures to comply with any provision of this chapter (P01). -/
  failuresToComply : Nat := 0
  deriving DecidableEq, Repr

/-- Number of acts of unfair competition, enforceable under Chapter 5 (Section 17200 et seq.), arising from the failures (P01): each failure counts. Does NOT cover remedies or penalties. -/
-- "Every failure to comply with any provision of this chapter constitutes unfair competition and
-- shall be enforced under Chapter 5 (commencing with Section 17200)."
def unfairCompetitionCount (c : Case) : Nat :=
  c.failuresToComply

#guard unfairCompetitionCount {} == 0
#guard unfairCompetitionCount { failuresToComply := 1 } == 1
#guard unfairCompetitionCount { failuresToComply := 2 } == 2
#guard unfairCompetitionCount { failuresToComply := 100 } == 100
#guard unfairCompetitionCount { failuresToComply := 0 } == 0
#guard unfairCompetitionCount { failuresToComply := 7 } == 7
#guard unfairCompetitionCount { failuresToComply := 3 } != 2
#guard unfairCompetitionCount { failuresToComply := 3 } != 4

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no failures (P01): nothing to count
#guard (unfairCompetitionCount {failuresToComply := 0} == 0)

-- defaults (P01): default zero failures
#guard (unfairCompetitionCount {} == 0)

-- one failure (P01): every failure constitutes unfair competition
#guard (unfairCompetitionCount {failuresToComply := 1} == 1)

-- two failures (P01): each counts
#guard (unfairCompetitionCount {failuresToComply := 2} == 2)

-- three failures (P01): each counts
#guard (unfairCompetitionCount {failuresToComply := 3} == 3)

-- four failures (P01): each counts
#guard (unfairCompetitionCount {failuresToComply := 4} == 4)

-- five failures (P01): each counts
#guard (unfairCompetitionCount {failuresToComply := 5} == 5)

-- ten failures (P01): each counts
#guard (unfairCompetitionCount {failuresToComply := 10} == 10)

-- seventeen failures (P01): each counts
#guard (unfairCompetitionCount {failuresToComply := 17} == 17)

-- hundred failures (P01): each counts
#guard (unfairCompetitionCount {failuresToComply := 100} == 100)

-- thousand failures (P01): each counts
#guard (unfairCompetitionCount {failuresToComply := 1000} == 1000)

-- one failure via decide (P01): every failure, no threshold
#guard (decide (unfairCompetitionCount {failuresToComply := 1} = 1))

end CaliforniaLaw.BPC.S17364
