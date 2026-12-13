/-!
# Labor Code § 1136

Status: **passed**

## The law

Stats. 1983, Ch. 1092, Sec. 204. In force from 1984-01-01.

**P01** Any person, partnership, firm, corporation, association or other entity, or officer or agent thereof, who shall violate any of the provisions of this chapter shall upon conviction thereof be subject to a fine not to exceed one thousand dollars ($1,000), or imprisonment for a period not to exceed 90 days, or both such fine and imprisonment, in the discretion of the court.
-/

/-!
## Choices made where the text is open

- "Fine not to exceed $1,000 or imprisonment not to exceed 90 days, or both": I read these as separate caps that can both apply. The court's discretion to pick less (or only one) is not modelled.
- The text says "this chapter" but the chapter is not identified; whether a violation occurred is taken as a given fact.
-/

namespace CaliforniaLaw.LAB.S1136

/-- Facts about a person or entity charged under Labor Code 1136. -/
structure Case where
  /-- (P01) The person, partnership, firm, corporation, association, other entity, or officer or agent of one, violated a provision of this chapter. -/
  violatedChapter : Bool := false
  /-- (P01) The person was convicted of that violation. -/
  convicted : Bool := false
  deriving DecidableEq, Repr

/-- Maximum fine in cents the court may impose (0 if no conviction for a violation). Does NOT cover the court's discretion to impose less. -/
-- P01: "shall upon conviction thereof be subject to a fine not to exceed one thousand dollars
-- ($1,000)". $1,000 = 100000 cents. Requires both violation and conviction.
def maxFineCents (c : Case) : Nat :=
  if c.violatedChapter && c.convicted then 100000 else 0

/-- Maximum imprisonment in days the court may impose (0 if no conviction for a violation). Fine and imprisonment may be combined. -/
-- P01: "or imprisonment for a period not to exceed 90 days, or both such fine and imprisonment".
def maxImprisonmentDays (c : Case) : Nat :=
  if c.violatedChapter && c.convicted then 90 else 0

#guard maxFineCents { violatedChapter := true, convicted := true } = 100000
#guard maxFineCents { violatedChapter := true, convicted := false } = 0
#guard maxFineCents { violatedChapter := false, convicted := true } = 0
#guard maxFineCents {} = 0
#guard maxImprisonmentDays { violatedChapter := true, convicted := true } = 90
#guard maxImprisonmentDays { violatedChapter := true, convicted := false } = 0
#guard maxImprisonmentDays { violatedChapter := false, convicted := true } = 0
#guard maxImprisonmentDays {} = 0
#guard maxFineCents { violatedChapter := true, convicted := true } + 1 = 100001

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- convicted violator max fine (P01): fine not to exceed $1,000 = 100000 cents
#guard (maxFineCents {violatedChapter := true, convicted := true} == 100000)

-- convicted violator max jail (P01): imprisonment not to exceed 90 days
#guard (maxImprisonmentDays {violatedChapter := true, convicted := true} == 90)

-- both fine and jail available together (P01): or both such fine and imprisonment
#guard (maxFineCents {violatedChapter := true, convicted := true} == 100000 && maxImprisonmentDays {violatedChapter := true, convicted := true} == 90)

-- fine is not 1000 cents (P01): limit is one thousand dollars, in cents 100000
#guard (maxFineCents {violatedChapter := true, convicted := true} != 1000)

-- fine one dollar over not the cap (P01): cap is exactly $1,000
#guard (maxFineCents {violatedChapter := true, convicted := true} != 100100)

-- jail not 91 days (P01): cap is exactly 90 days
#guard (maxImprisonmentDays {violatedChapter := true, convicted := true} != 91)

-- jail not 89 days (P01): cap is exactly 90 days
#guard (maxImprisonmentDays {violatedChapter := true, convicted := true} != 89)

-- violation but no conviction fine (P01): penalty only upon conviction
#guard (maxFineCents {violatedChapter := true, convicted := false} == 0)

-- violation but no conviction jail (P01): penalty only upon conviction
#guard (maxImprisonmentDays {violatedChapter := true, convicted := false} == 0)

-- no violation fine (P01): nothing violated, nobody convicted
#guard (maxFineCents {} == 0)

-- no violation jail (P01): nothing violated, nobody convicted
#guard (maxImprisonmentDays {} == 0)

-- conviction without violation of chapter fine (P01): applies only to one who violates this chapter
#guard (maxFineCents {violatedChapter := false, convicted := true} == 0)

-- conviction without violation of chapter jail (P01): applies only to one who violates this chapter
#guard (maxImprisonmentDays {violatedChapter := false, convicted := true} == 0)

end CaliforniaLaw.LAB.S1136
