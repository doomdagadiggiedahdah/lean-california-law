/-!
# Code of Civil Procedure § 430.60

Status: **passed**

## The law

Stats. 1971, Ch. 244. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** A demurrer shall distinctly specify the grounds upon which any of the objections to the complaint, cross-complaint, or answer are taken.

**P02** Unless it does so, it may be disregarded.
-/

/-!
## Choices made where the text is open

- "may be disregarded" is permissive and left to the court. Modelled as "the court may disregard" whenever grounds are not distinctly specified; whether it actually does is not decided.
- What counts as "distinctly" specifying, and whether specifying some but not all objections suffices, is for a court. The header has one yes/no field for the whole demurrer.
-/

/-!
## Points a checker marked as unclear or missing

- if a demurrer specifies grounds for some objections but not others, the text does not settle whether the whole demurrer or only the unspecified objection may be disregarded. The single Bool field (specifying grounds for each objection) treats any failure as allowing the demurrer to be disregarded.
-/

namespace CaliforniaLaw.CCP.S430_60

/-- A demurrer. -/
structure Case where
  /-- The demurrer distinctly specifies the grounds on which each objection to the
  complaint, cross-complaint, or answer is taken (P01). -/
  distinctlySpecifiesGrounds : Bool := true
  deriving DecidableEq, Repr

/-- True when the court may disregard the demurrer (it does not distinctly specify its
grounds, P02). False means this section gives no basis to disregard it. Does NOT cover
whether the demurrer is sustained. -/
-- P01: "A demurrer shall distinctly specify the grounds upon which any of the objections to
-- the complaint, cross-complaint, or answer are taken."
-- P02: "Unless it does so, it may be disregarded."
-- "Unless" attaches to the whole of P01: if the demurrer does not distinctly specify grounds,
-- it may be disregarded. "may" is permission, so we return "may", not "must".
def mayBeDisregarded (c : Case) : Bool :=
  !c.distinctlySpecifiesGrounds

#guard mayBeDisregarded { distinctlySpecifiesGrounds := false } = true
#guard mayBeDisregarded { distinctlySpecifiesGrounds := true } = false
#guard mayBeDisregarded {} = false
#guard !mayBeDisregarded {}
#guard mayBeDisregarded { distinctlySpecifiesGrounds := false }
#guard (mayBeDisregarded {}) != (mayBeDisregarded { distinctlySpecifiesGrounds := false })
#guard mayBeDisregarded { distinctlySpecifiesGrounds := !true }
#guard !mayBeDisregarded { distinctlySpecifiesGrounds := !false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- grounds specified: not disregarded (P01 P02): complies
#guard (mayBeDisregarded {distinctlySpecifiesGrounds := true} == false)

-- grounds not specified: may be disregarded (P01 P02): unless it does so
#guard (mayBeDisregarded {distinctlySpecifiesGrounds := false} == true)

-- default specifies grounds (P01): default is specifying
#guard (mayBeDisregarded {} == false)

-- decide form, unspecified (P02): may be disregarded
#guard (decide (mayBeDisregarded {distinctlySpecifiesGrounds := false} = true))

-- decide form, specified (P02): no basis
#guard (decide (mayBeDisregarded {distinctlySpecifiesGrounds := true} = false))

-- negation, specified (P01): no basis
#guard (!(mayBeDisregarded {distinctlySpecifiesGrounds := true}))

-- unspecified bool (P02): may be disregarded
#guard (mayBeDisregarded {distinctlySpecifiesGrounds := false})

-- results differ (P01 P02): turns on specifying
#guard (mayBeDisregarded {distinctlySpecifiesGrounds := false} != mayBeDisregarded {distinctlySpecifiesGrounds := true})

-- default negation (P01): default specifies
#guard (!(mayBeDisregarded {}))

-- unspecified not false (P02): may be disregarded
#guard (mayBeDisregarded {distinctlySpecifiesGrounds := false} != false)

-- specified not true (P02): no basis
#guard (mayBeDisregarded {distinctlySpecifiesGrounds := true} != true)

-- default equals specified (P01): default is true
#guard (mayBeDisregarded {} == mayBeDisregarded {distinctlySpecifiesGrounds := true})

end CaliforniaLaw.CCP.S430_60
