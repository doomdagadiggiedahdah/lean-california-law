/-!
# Vehicle Code § 21001

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** The provisions of this division refer exclusively to the operation of vehicles upon the highways, unless a different place is specifically referred to.
-/

/-!
## Points a checker marked as unclear or missing

- provisionNamesThisPlace combines two facts: the provision refers to a different place, and the operation happened in that place. The code applies the division on a highway OR in the specially named place, which matches P01.
-/

namespace CaliforniaLaw.VEH.S21001

/-- Where an operation of a vehicle took place (VEH 21001). -/
inductive Place where
  /-- On a highway. -/
  | highway
  /-- Somewhere other than a highway. -/
  | other
  deriving DecidableEq, Repr

/-- One situation in which someone asks whether a provision of this division applies. -/
structure Case where
  /-- P01: where the vehicle operation occurred. -/
  place : Place := Place.highway
  /-- P01: the provision in question specifically refers to a different place (such as off-highway or a parking facility) than highways, and this place is that place. -/
  provisionNamesThisPlace : Bool := false
  deriving DecidableEq, Repr

/-- Whether the provisions of this division apply to the operation (P01): true if on a highway, or if the provision specifically refers to the place where it occurred. Does NOT cover whether the conduct violates any provision. -/
/- "The provisions of this division refer exclusively to the operation of vehicles upon the highways, unless a different
   place is specifically referred to." -/
def divisionApplies (c : Case) : Bool :=
  c.place == Place.highway || c.provisionNamesThisPlace

/- Tests -/
#guard divisionApplies {}
#guard divisionApplies { place := Place.highway }
#guard divisionApplies { place := Place.highway, provisionNamesThisPlace := true }
#guard !divisionApplies { place := Place.other }
#guard !divisionApplies { place := Place.other, provisionNamesThisPlace := false }
#guard divisionApplies { place := Place.other, provisionNamesThisPlace := true }
#guard divisionApplies { provisionNamesThisPlace := true }
#guard !divisionApplies { place := Place.other, provisionNamesThisPlace := false }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- on highway (P01): division refers to operation on highways
#guard (divisionApplies {place := Place.highway} == true)

-- default case is highway (P01): default place is highway
#guard (divisionApplies {} == true)

-- on highway, explicit no specific reference (P01): highway operation is covered without any special reference
#guard (divisionApplies {place := Place.highway, provisionNamesThisPlace := false} == true)

-- highway, provision names place too (P01): on highway
#guard (divisionApplies {place := Place.highway, provisionNamesThisPlace := true} == true)

-- off highway, no specific reference (P01): exclusively highways unless a different place is specifically referred to
#guard (divisionApplies {place := Place.other, provisionNamesThisPlace := false} == false)

-- off highway, default flag (P01): no specific reference to a different place
#guard (divisionApplies {place := Place.other} == false)

-- off highway, provision names the place (P01): different place specifically referred to
#guard (divisionApplies {place := Place.other, provisionNamesThisPlace := true} == true)

-- off highway decided with decide (P01): exclusively highways
#guard (decide (divisionApplies {place := Place.other} = false))

-- named place decided with decide (P01): specific reference to a different place
#guard (decide (divisionApplies {place := Place.other, provisionNamesThisPlace := true} = true))

-- specific reference changes the off-highway result (P01): the exception is what makes the difference off highway
#guard (divisionApplies {place := Place.other, provisionNamesThisPlace := true} != divisionApplies {place := Place.other, provisionNamesThisPlace := false})

-- specific reference irrelevant on highway (P01): highway operation covered either way
#guard (divisionApplies {place := Place.highway, provisionNamesThisPlace := true} == divisionApplies {place := Place.highway, provisionNamesThisPlace := false})

-- highway versus other place without reference (P01): only highways are covered by default
#guard (divisionApplies {place := Place.highway} != divisionApplies {place := Place.other})

end CaliforniaLaw.VEH.S21001
