/-!
# Penal Code § 490

Status: **passed**

## The law

Stats. 1976, Ch. 1125. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** Petty theft is punishable by fine not exceeding one thousand dollars ($1,000), or by imprisonment in the county jail not exceeding six months, or both.
-/

/-!
## Points a checker marked as unclear or missing

- The code does not model that the court may impose the fine, the jail term, or both. It also does not record that the jail must be the county jail. Only the maximums are given.
-/

namespace CaliforniaLaw.PEN.S490

/-- A person convicted of an offense. -/
structure Case where
  /-- True if the offense is petty theft (P01). -/
  isPettyTheft : Bool := true
  deriving DecidableEq, Repr

/-- Maximum fine in cents for the offense under this section (P01); 0 if the section does not apply. Does NOT cover penalty assessments. -/
-- "Petty theft is punishable by fine not exceeding one thousand dollars ($1,000), or by
-- imprisonment in the county jail not exceeding six months, or both."
def maxFineCents (c : Case) : Nat :=
  if c.isPettyTheft then 100000 else 0

/-- Maximum county jail imprisonment in months under this section (P01); 0 if the section does not apply. -/
-- "... imprisonment in the county jail not exceeding six months ..."
def maxJailMonths (c : Case) : Nat :=
  if c.isPettyTheft then 6 else 0

#guard maxFineCents {} = 100000
#guard maxFineCents { isPettyTheft := false } = 0
#guard maxJailMonths {} = 6
#guard maxJailMonths { isPettyTheft := false } = 0
#guard maxFineCents { isPettyTheft := true } = 100000
#guard maxJailMonths { isPettyTheft := true } = 6
#guard (maxFineCents {} == 100001) = false
#guard (maxJailMonths {} == 7) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- petty theft max fine (P01): $1,000 = 100000 cents
#guard (maxFineCents {isPettyTheft := true} == 100000)

-- petty theft max jail (P01): six months
#guard (maxJailMonths {isPettyTheft := true} == 6)

-- default fine (P01): default is petty theft
#guard (maxFineCents {} == 100000)

-- default jail (P01): default is petty theft
#guard (maxJailMonths {} == 6)

-- not petty theft fine (P01): section does not apply
#guard (maxFineCents {isPettyTheft := false} == 0)

-- not petty theft jail (P01): section does not apply
#guard (maxJailMonths {isPettyTheft := false} == 0)

-- fine not one dollar off up (P01): exactly $1,000
#guard (maxFineCents {isPettyTheft := true} != 100001)

-- fine not one cent less (P01): exactly $1,000
#guard (maxFineCents {isPettyTheft := true} != 99999)

-- fine not in dollars (P01): unit is cents
#guard (maxFineCents {isPettyTheft := true} != 1000)

-- jail not 7 (P01): six months
#guard (maxJailMonths {isPettyTheft := true} != 7)

-- jail not 5 (P01): six months
#guard (maxJailMonths {isPettyTheft := true} != 5)

-- fine via decide (P01): $1,000
#guard (decide (maxFineCents {isPettyTheft := true} = 100000))

end CaliforniaLaw.PEN.S490
