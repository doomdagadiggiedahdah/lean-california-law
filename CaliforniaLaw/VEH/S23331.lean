/-!
# Vehicle Code § 23331

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Pedestrians shall not be permitted upon any vehicular crossing, unless unobstructed sidewalks of more than three feet in width are constructed and maintained and signs indicating that pedestrians are permitted are in place.
-/

/-!
## Choices made where the text is open

- Does "unobstructed" modify only "sidewalks" or also the width/maintenance conditions? I required all conditions together.
- Is a sidewalk on only one side enough ("sidewalks" is plural)? The header has one sidewalk, so I did not model this.
-/

/-!
## Points a checker marked as unclear or missing

- width is a whole number of inches (Nat). A sidewalk 36.5 inches wide is 'more than three feet' and should qualify, but it cannot be entered; rounding it down to 36 wrongly gives false.
-/

namespace CaliforniaLaw.VEH.S23331

/-- Facts about one vehicular crossing (P01). -/
structure Case where
  /-- A sidewalk has been constructed at the crossing (P01). -/
  sidewalkConstructed : Bool := false
  /-- The sidewalk is maintained (P01). -/
  sidewalkMaintained : Bool := false
  /-- The sidewalk is unobstructed (P01). -/
  sidewalkUnobstructed : Bool := false
  /-- Width of the sidewalk in inches (P01 requires more than three feet, i.e. more than 36 inches). -/
  sidewalkWidthInches : Nat := 0
  /-- Signs indicating that pedestrians are permitted are in place (P01). -/
  signsInPlace : Bool := false
  deriving DecidableEq, Repr

/-- Whether pedestrians may be permitted upon the vehicular crossing (true) or not (false) under P01. Does not cover penalties or other laws. -/
-- "Pedestrians shall not be permitted upon any vehicular crossing, unless unobstructed
-- sidewalks of more than three feet in width are constructed and maintained and signs
-- indicating that pedestrians are permitted are in place."
-- All conditions must hold; width must be strictly more than 36 inches.
def pedestriansPermitted (c : Case) : Bool :=
  c.sidewalkConstructed && c.sidewalkMaintained && c.sidewalkUnobstructed &&
  decide (c.sidewalkWidthInches > 36) && c.signsInPlace

#guard pedestriansPermitted { sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 37, signsInPlace := true } == true
#guard pedestriansPermitted { sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 36, signsInPlace := true } == false
#guard pedestriansPermitted { sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 35, signsInPlace := true } == false
#guard pedestriansPermitted { sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 100, signsInPlace := false } == false
#guard pedestriansPermitted { sidewalkConstructed := false, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 100, signsInPlace := true } == false
#guard pedestriansPermitted { sidewalkConstructed := true, sidewalkMaintained := false, sidewalkUnobstructed := true, sidewalkWidthInches := 100, signsInPlace := true } == false
#guard pedestriansPermitted { sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := false, sidewalkWidthInches := 100, signsInPlace := true } == false
#guard pedestriansPermitted {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, 37 inches (P01): more than three feet
#guard (pedestriansPermitted {sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 37, signsInPlace := true} == true)

-- exactly 36 inches (P01): three feet is not more than three feet
#guard (pedestriansPermitted {sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 36, signsInPlace := true} == false)

-- 35 inches (P01): under three feet
#guard (pedestriansPermitted {sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 35, signsInPlace := true} == false)

-- 48 inches (P01): four feet is more than three
#guard (pedestriansPermitted {sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 48, signsInPlace := true} == true)

-- not maintained (P01): must be maintained
#guard (pedestriansPermitted {sidewalkConstructed := true, sidewalkMaintained := false, sidewalkUnobstructed := true, sidewalkWidthInches := 48, signsInPlace := true} == false)

-- not constructed (P01): must be constructed
#guard (pedestriansPermitted {sidewalkConstructed := false, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 48, signsInPlace := true} == false)

-- obstructed (P01): must be unobstructed
#guard (pedestriansPermitted {sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := false, sidewalkWidthInches := 48, signsInPlace := true} == false)

-- no signs (P01): signs required
#guard (pedestriansPermitted {sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 48, signsInPlace := false} == false)

-- nothing (P01): no sidewalk
#guard (pedestriansPermitted {} == false)

-- 36 inches and no signs (P01): two failures
#guard (pedestriansPermitted {sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 36, signsInPlace := false} == false)

-- 100 inches (P01): wide enough, all met
#guard (pedestriansPermitted {sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 100, signsInPlace := true} == true)

-- 1000 inches no signs (P01): width does not cure missing signs
#guard (pedestriansPermitted {sidewalkConstructed := true, sidewalkMaintained := true, sidewalkUnobstructed := true, sidewalkWidthInches := 1000, signsInPlace := false} == false)

end CaliforniaLaw.VEH.S23331
