/-!
# Business and Professions Code § 17568

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 52. In force from 1984-01-01.

**P01** Any person violating the provisions of this article is guilty of a misdemeanor and upon conviction thereof shall be punished by a fine of not less than two hundred dollars ($200) nor more than one thousand dollars ($1,000) or by imprisonment of not less than 10 days nor more than six months, or by both such fine and imprisonment.
-/

/-!
## Choices made where the text is open

- The text says "a fine ... or imprisonment ... or both". The minimums (fine $200, 10 days) apply only to the penalty actually imposed. A court may impose only the fine or only the imprisonment. The functions report each minimum as if that penalty were imposed. Please confirm.
- "Violating the provisions of this article" refers to other sections not given here. Only the conviction fact is used.
- The maximum imprisonment of "six months" is returned as 6 months; whether that equals a number of days is not decided.
-/

/-!
## Points a checker marked as unclear or missing

- the model does not say that the sentence may be a fine, imprisonment, or both, or that at least one must be imposed. It only gives the bounds of each, so it cannot check whether a particular sentence combination is valid.
-/

namespace CaliforniaLaw.BPC.S17568

/-- Facts for a violation of the article (BPC 17568). -/
structure Case where
  /-- The person has been convicted of violating the provisions of this article (P01). -/
  convicted : Bool := true
  deriving DecidableEq, Repr

/-- Minimum fine in cents the court may impose on conviction (P01). 0 if not convicted. Does NOT cover whether imprisonment is imposed instead. -/
/- "punished by a fine of not less than two hundred dollars ($200) nor more than one thousand dollars
   ($1,000)": $200 = 20000 cents. -/
def minFineCents (c : Case) : Nat :=
  if c.convicted then 20000 else 0

/-- Maximum fine in cents the court may impose on conviction (P01). 0 if not convicted. -/
/- "nor more than one thousand dollars ($1,000)": 100000 cents. -/
def maxFineCents (c : Case) : Nat :=
  if c.convicted then 100000 else 0

/-- Minimum imprisonment in days on conviction (P01). 0 if not convicted. -/
/- "imprisonment of not less than 10 days" -/
def minImprisonmentDays (c : Case) : Nat :=
  if c.convicted then 10 else 0

/-- Maximum imprisonment in months on conviction (P01, "six months"). 0 if not convicted. -/
/- "nor more than six months" -/
def maxImprisonmentMonths (c : Case) : Nat :=
  if c.convicted then 6 else 0

#guard minFineCents {} = 20000
#guard maxFineCents {} = 100000
#guard minImprisonmentDays {} = 10
#guard maxImprisonmentMonths {} = 6
#guard minFineCents { convicted := false } = 0
#guard maxFineCents { convicted := false } = 0
#guard minImprisonmentDays { convicted := false } = 0
#guard maxImprisonmentMonths { convicted := false } = 0
#guard minFineCents { convicted := true } < maxFineCents { convicted := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- min fine convicted (P01): not less than $200
#guard (minFineCents {} == 20000)

-- max fine convicted (P01): not more than $1,000
#guard (maxFineCents {} == 100000)

-- min imprisonment convicted (P01): not less than 10 days
#guard (minImprisonmentDays {} == 10)

-- max imprisonment convicted (P01): not more than six months
#guard (maxImprisonmentMonths {} == 6)

-- min fine not convicted (P01): punished upon conviction
#guard (minFineCents {convicted := false} == 0)

-- max fine not convicted (P01): upon conviction
#guard (maxFineCents {convicted := false} == 0)

-- min imprisonment not convicted (P01): upon conviction
#guard (minImprisonmentDays {convicted := false} == 0)

-- max imprisonment not convicted (P01): upon conviction
#guard (maxImprisonmentMonths {convicted := false} == 0)

-- min fine explicit convicted (P01): $200
#guard (decide (minFineCents {convicted := true} = 20000))

-- max fine explicit convicted (P01): $1,000
#guard (decide (maxFineCents {convicted := true} = 100000))

-- min days explicit convicted (P01): minimum is 10, not 9
#guard (minImprisonmentDays {convicted := true} != 9)

-- max months explicit convicted (P01): six months
#guard (maxImprisonmentMonths {convicted := true} != 7)

end CaliforniaLaw.BPC.S17568
