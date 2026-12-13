/-!
# Labor Code § 971

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 197. In force from 1984-01-01.

**P01** Any person, or agent or officer thereof, who violates Section 970 is guilty of a misdemeanor punishable by a fine of not less than fifty dollars ($50) nor more than one thousand dollars ($1,000) or imprisonment for not more than six months or both.
-/

/-!
## Points a checker marked as unclear or missing

- the code collapses 'person, or agent or officer thereof' into one violation flag. That is a fair reading, because each of them is liable the same way.
- the misdemeanor classification is not modelled. Neither is the rule that some punishment (fine, jail or both) must be imposed; the code exposes only the bounds. Neither changes any value the code returns.
- there is no date fact, so the code cannot express the in-force date of 1984-01-01.
-/

namespace CaliforniaLaw.LAB.S971

/-- Facts about a person charged under Labor Code Section 971. -/
structure Case where
  /-- The person, or an agent or officer of the person, violated Section 970. Decided by that section; one yes/no field (P01). -/
  violatedSection970 : Bool := false
  deriving DecidableEq, Repr

/-- Minimum fine, in cents, for the misdemeanor (P01): 5000 if there was a violation, else 0. Does NOT cover the actual sentence imposed. -/
/- "a fine of not less than fifty dollars ($50)" -/
def minFineCents (c : Case) : Nat :=
  if c.violatedSection970 then 5000 else 0

/-- Maximum fine, in cents, for the misdemeanor (P01): 100000 if there was a violation, else 0. Does NOT cover the actual sentence imposed. -/
/- "nor more than one thousand dollars ($1,000)" -/
def maxFineCents (c : Case) : Nat :=
  if c.violatedSection970 then 100000 else 0

/-- Maximum imprisonment, in months, for the misdemeanor (P01): 6 if there was a violation, else 0. The fine and imprisonment may be imposed together. -/
/- "or imprisonment for not more than six months or both." -/
def maxImprisonmentMonths (c : Case) : Nat :=
  if c.violatedSection970 then 6 else 0

#guard minFineCents {} == 0
#guard maxFineCents {} == 0
#guard maxImprisonmentMonths {} == 0
#guard minFineCents { violatedSection970 := true } == 5000
#guard maxFineCents { violatedSection970 := true } == 100000
#guard maxImprisonmentMonths { violatedSection970 := true } == 6
#guard decide (minFineCents { violatedSection970 := true } < maxFineCents { violatedSection970 := true })
#guard decide (minFineCents { violatedSection970 := true } = 50 * 100)

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- violation min fine $50 (P01): not less than $50 = 5000 cents
#guard (minFineCents {violatedSection970 := true} == 5000)

-- violation max fine $1000 (P01): nor more than $1,000 = 100000 cents
#guard (maxFineCents {violatedSection970 := true} == 100000)

-- violation max jail 6 months (P01): not more than six months
#guard (maxImprisonmentMonths {violatedSection970 := true} == 6)

-- no violation min fine 0 (P01): no violation, no penalty
#guard (minFineCents {violatedSection970 := false} == 0)

-- no violation max fine 0 (P01): no violation, no penalty
#guard (maxFineCents {violatedSection970 := false} == 0)

-- no violation jail 0 (P01): no violation, no penalty
#guard (maxImprisonmentMonths {violatedSection970 := false} == 0)

-- default case no violation (P01): default is no violation
#guard (minFineCents {} == 0 && maxFineCents {} == 0 && maxImprisonmentMonths {} == 0)

-- min fine not 4999 (P01): floor is exactly $50
#guard (minFineCents {violatedSection970 := true} != 4999)

-- min fine not 5001 (P01): floor is exactly $50
#guard (minFineCents {violatedSection970 := true} != 5001)

-- max fine not 100001 (P01): cap is exactly $1,000
#guard (maxFineCents {violatedSection970 := true} != 100001)

-- max fine not 99999 (P01): cap is exactly $1,000
#guard (maxFineCents {violatedSection970 := true} != 99999)

-- jail not 7 or 5 (P01): exactly six months
#guard (maxImprisonmentMonths {violatedSection970 := true} != 7 && maxImprisonmentMonths {violatedSection970 := true} != 5)

-- all three together on violation (P01): fine or imprisonment or both
#guard (minFineCents {violatedSection970 := true} == 5000 && maxFineCents {violatedSection970 := true} == 100000 && maxImprisonmentMonths {violatedSection970 := true} == 6)

-- min below max (P01): $50 < $1,000
#guard (decide (minFineCents {violatedSection970 := true} < maxFineCents {violatedSection970 := true}))

end CaliforniaLaw.LAB.S971
