/-!
# Civil Code § 1954.15

Status: **passed**

## The law

Stats. 2016, Ch. 714, Sec. 5 (SB 944, 2015-16 session). In force from 2017-01-01.

**P01** If a participant has violated an order issued under Section 1954.13, the participant shall be considered to have failed to perform the conditions of the agreement under which the property is held as provided in subsection 3 of Section 1161 of the Code of Civil Procedure, which conditions cannot afterward be performed.
-/

/-!
## Choices made where the text is open

- P01: Section 1954.13 is not in this section's text, so what makes an order valid or violated is taken from the header flag only.
- P01: "which conditions cannot afterward be performed" means no cure is possible; the header has no fact for a cure, so it is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The 'cannot afterward be performed' consequence (no cure) is folded into the single Bool and has no separate output.
-/

namespace CaliforniaLaw.CIV.S1954_15

/-- Facts about one participant. -/
structure Case where
  /-- P01: the participant has violated an order issued under Section 1954.13. -/
  violatedOrder : Bool := false
  deriving DecidableEq, Repr

/-- P01: true if the participant is considered to have failed to perform the conditions of the agreement under which the property is held (CCP 1161(3)), conditions that cannot afterward be performed. Does not cover whether an eviction succeeds. -/
/- P01: "If a participant has violated an order issued under Section 1954.13, the participant shall be considered to have failed to perform the conditions of the agreement under which the property is held as provided in subsection 3 of Section 1161 of the Code of Civil Procedure, which conditions cannot afterward be performed." -/
def conditionsFailed (c : Case) : Bool :=
  c.violatedOrder

#guard conditionsFailed {} == false
#guard conditionsFailed { violatedOrder := true } == true
#guard conditionsFailed { violatedOrder := false } == false
#guard (conditionsFailed { violatedOrder := true }) = true
#guard (conditionsFailed { violatedOrder := false }) = false
#guard conditionsFailed { violatedOrder := true } != conditionsFailed { violatedOrder := false }
#guard !conditionsFailed {}
#guard conditionsFailed { violatedOrder := true } && true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violated order (P01): deemed failure of conditions
#guard (conditionsFailed {violatedOrder := true} == true)

-- no violation (P01): no violation, no deemed failure
#guard (conditionsFailed {violatedOrder := false} == false)

-- default case (P01): default is no violation
#guard (conditionsFailed {} == false)

-- violated, with decide (P01): violation leads to failure
#guard (decide (conditionsFailed {violatedOrder := true} = true))

-- not violated, with decide (P01): no violation
#guard (decide (conditionsFailed {violatedOrder := false} = false))

-- violation differs from none (P01): result depends on violation
#guard (conditionsFailed {violatedOrder := true} != conditionsFailed {violatedOrder := false})

-- both cases as list (P01): true then false
#guard ([({violatedOrder := true} : Case), ({violatedOrder := false} : Case)].map conditionsFailed == [true, false])

-- violated implies failed (P01): violation means conditions failed
#guard (!({violatedOrder := true} : Case).violatedOrder || conditionsFailed {violatedOrder := true})

-- negation of no violation (P01): no violation
#guard (!conditionsFailed {violatedOrder := false})

-- violated equals input (P01): result follows violation
#guard (conditionsFailed {violatedOrder := true} == ({violatedOrder := true} : Case).violatedOrder)

-- not violated equals input (P01): result follows violation
#guard (conditionsFailed {violatedOrder := false} == ({violatedOrder := false} : Case).violatedOrder)

-- violated and conjunction (P01): violation only
#guard (conditionsFailed {violatedOrder := true} && !conditionsFailed {})

end CaliforniaLaw.CIV.S1954_15
