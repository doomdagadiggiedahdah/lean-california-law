/-!
# Vehicle Code § 21376

Status: **passed**

## The law

Stats. 2001, Ch. 300, Sec. 3 (SB 237, 2001-02 session). In force from 2002-01-01.

**P01** The Department of Transportation shall place and maintain on each major state highway entering the state within 500 feet after the state line, a sign that states that the abandonment or dumping of any animal is a crime punishable by a fine of up to one thousand dollars ($1,000) or confinement in a county jail of up to six months, or both.
-/

/-!
## Choices made where the text is open

- Is a sign exactly 500 feet from the state line "within 500 feet"? I assumed yes (inclusive).
- "within 500 feet after the state line" could modify where the sign goes (my reading) or which highways qualify. I read it as the sign location.
- A sign at 0 feet (exactly on the state line): unclear whether that is "after the state line".
-/

/-!
## Points a checker marked as unclear or missing

- Sign content (abandonment/dumping is a crime, fine up to $1,000, up to six months in county jail, or both) and the 'maintain' duty are not modelled.
- Distance is a Nat measured from the line, so a sign on the wrong side of the line (before the state line) cannot be expressed.
-/

namespace CaliforniaLaw.VEH.S21376

/-- A stretch of highway at the state line (VEH-21376). -/
structure Case where
  /-- The highway is a major state highway (P01). -/
  isMajorStateHighway : Bool := false
  /-- The highway enters the state at the point in question (P01). -/
  entersState : Bool := false
  /-- Distance in feet from the state line of a proposed sign location (P01). -/
  signDistanceFeetFromLine : Nat := 0
  deriving DecidableEq, Repr

/-- 1 if the Department of Transportation must place and maintain the animal abandonment/dumping warning sign on this highway, else 0. Does not cover sign wording beyond P01 or whether a given location is acceptable. -/
-- "The Department of Transportation shall place and maintain on each major state
-- highway entering the state within 500 feet after the state line, a sign ..."
-- Reading: required exactly when the highway is a major state highway entering the state.
def signRequired (c : Case) : Nat :=
  if c.isMajorStateHighway && c.entersState then 1 else 0

/-- 1 if a sign at `signDistanceFeetFromLine` is within the 500-foot limit after the state line (P01), else 0. Does not cover whether a sign is required. -/
-- "within 500 feet after the state line"
-- Plainest reading: 500 feet exactly is still within the limit (inclusive).
def locationWithinLimit (c : Case) : Nat :=
  if c.signDistanceFeetFromLine ≤ 500 then 1 else 0

#guard signRequired { isMajorStateHighway := true, entersState := true } == 1
#guard signRequired { isMajorStateHighway := true, entersState := false } == 0
#guard signRequired { isMajorStateHighway := false, entersState := true } == 0
#guard signRequired {} == 0
#guard locationWithinLimit { signDistanceFeetFromLine := 0 } == 1
#guard locationWithinLimit { signDistanceFeetFromLine := 499 } == 1
#guard locationWithinLimit { signDistanceFeetFromLine := 500 } == 1
#guard locationWithinLimit { signDistanceFeetFromLine := 501 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- major highway entering state (P01): each major state highway entering the state gets a sign
#guard (signRequired {isMajorStateHighway := true, entersState := true} == 1)

-- not major (P01): only major state highways
#guard (signRequired {isMajorStateHighway := false, entersState := true} == 0)

-- major but not entering (P01): only highways entering the state
#guard (signRequired {isMajorStateHighway := true, entersState := false} == 0)

-- neither (P01): neither condition met
#guard (signRequired {} == 0)

-- required regardless of proposed distance (P01): duty depends on the highway, not on a proposed location
#guard (signRequired {isMajorStateHighway := true, entersState := true, signDistanceFeetFromLine := 1000} == 1)

-- exactly 500 feet (P01): within 500 feet includes 500
#guard (locationWithinLimit {signDistanceFeetFromLine := 500} == 1)

-- 499 feet (P01): under 500
#guard (locationWithinLimit {signDistanceFeetFromLine := 499} == 1)

-- 501 feet (P01): over 500
#guard (locationWithinLimit {signDistanceFeetFromLine := 501} == 0)

-- 1 foot (P01): well within 500
#guard (locationWithinLimit {signDistanceFeetFromLine := 1} == 1)

-- 1000 feet (P01): over 500
#guard (locationWithinLimit {signDistanceFeetFromLine := 1000} == 0)

-- one mile (P01): over 500
#guard (locationWithinLimit {isMajorStateHighway := true, entersState := true, signDistanceFeetFromLine := 5280} == 0)

-- location check ignores highway type (P01): 100 feet is within 500
#guard (locationWithinLimit {isMajorStateHighway := false, signDistanceFeetFromLine := 100} == 1)

end CaliforniaLaw.VEH.S21376
