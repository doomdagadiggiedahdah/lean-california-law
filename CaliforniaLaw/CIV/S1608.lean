/-!
# Civil Code § 1608

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** If any part of a single consideration for one or more objects, or of several considerations for a single object, is unlawful, the entire contract is void.
-/

/-!
## Choices made where the text is open

- Several considerations for several objects: the text does not say whether the contract is void. The rule returns false (as the header says), but a person may want to confirm that is the intended result.
- Several considerations for several objects with one unlawful part: P01 does not cover it; the answer follows the header's statement that the result is false, not P01's own words.
- A single unlawful consideration with objectCount 0: it is unclear whether that is still "one or more objects".
-/

/-!
## Points a checker marked as unclear or missing

- The code treats objectCount = 0 with a single unlawful consideration as void. A contract with zero objects is not a real case, so this is harmless.
-/

namespace CaliforniaLaw.CIV.S1608

/-- One consideration of a contract (P01). -/
structure Consideration where
  /-- True if any part of this consideration is unlawful. P01 -/
  anyPartUnlawful : Bool := false
  deriving DecidableEq, Repr

/-- Facts about a contract (P01). -/
structure Case where
  /-- All the considerations of the contract. One entry means a single consideration; several entries mean several considerations. P01 -/
  considerations : List Consideration := []
  /-- Number of objects the contract's consideration(s) are given for. P01 -/
  objectCount : Nat := 1
  deriving DecidableEq, Repr

/-- Whether the entire contract is void under P01: true when there is a single consideration (for one or more objects) any part of which is unlawful, or several considerations for a single object (objectCount = 1) any of which has an unlawful part. Several considerations for several objects are not covered by P01 (result false). Does NOT cover other grounds of voidness. -/
/- "If any part of a single consideration for one or more objects, or of several
   considerations for a single object, is unlawful, the entire contract is void."
   Two cases: exactly one consideration (any object count), or several considerations
   with exactly one object. Zero considerations: nothing unlawful, so false. -/
def contractIsVoid (c : Case) : Bool :=
  let anyUnlawful := c.considerations.any (fun k => k.anyPartUnlawful)
  match c.considerations with
  | [] => false
  | [_] => anyUnlawful
  | _ => c.objectCount == 1 && anyUnlawful

#guard contractIsVoid { considerations := [{ anyPartUnlawful := true }], objectCount := 1 } == true
#guard contractIsVoid { considerations := [{ anyPartUnlawful := true }], objectCount := 3 } == true
#guard contractIsVoid { considerations := [{ anyPartUnlawful := false }], objectCount := 1 } == false
#guard contractIsVoid { considerations := [{}, { anyPartUnlawful := true }], objectCount := 1 } == true
#guard contractIsVoid { considerations := [{}, { anyPartUnlawful := true }], objectCount := 2 } == false
#guard contractIsVoid { considerations := [{}, {}], objectCount := 1 } == false
#guard contractIsVoid { considerations := [], objectCount := 1 } == false
#guard contractIsVoid { considerations := [{ anyPartUnlawful := true }, { anyPartUnlawful := true }], objectCount := 1 } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- single lawful consideration, one object (P01): nothing unlawful
#guard (contractIsVoid {considerations := [({anyPartUnlawful := false} : Consideration)], objectCount := 1} == false)

-- single unlawful consideration, one object (P01): part of a single consideration unlawful
#guard (contractIsVoid {considerations := [({anyPartUnlawful := true} : Consideration)], objectCount := 1} == true)

-- single unlawful consideration, three objects (P01): single consideration for one or more objects
#guard (contractIsVoid {considerations := [({anyPartUnlawful := true} : Consideration)], objectCount := 3} == true)

-- single unlawful consideration, two objects (P01): single consideration for more than one object
#guard (contractIsVoid {considerations := [({anyPartUnlawful := true} : Consideration)], objectCount := 2} == true)

-- single lawful consideration, five objects (P01): nothing unlawful
#guard (contractIsVoid {considerations := [({anyPartUnlawful := false} : Consideration)], objectCount := 5} == false)

-- two considerations, one unlawful, single object (P01): several considerations for a single object, one unlawful
#guard (contractIsVoid {considerations := [({anyPartUnlawful := false} : Consideration), ({anyPartUnlawful := true} : Consideration)], objectCount := 1} == true)

-- two considerations, both lawful, single object (P01): nothing unlawful
#guard (contractIsVoid {considerations := [({anyPartUnlawful := false} : Consideration), ({anyPartUnlawful := false} : Consideration)], objectCount := 1} == false)

-- two considerations, both unlawful, single object (P01): several considerations for a single object, unlawful
#guard (contractIsVoid {considerations := [({anyPartUnlawful := true} : Consideration), ({anyPartUnlawful := true} : Consideration)], objectCount := 1} == true)

-- three considerations, last unlawful, single object (P01): any part of several considerations for a single object unlawful
#guard (contractIsVoid {considerations := [({anyPartUnlawful := false} : Consideration), ({anyPartUnlawful := false} : Consideration), ({anyPartUnlawful := true} : Consideration)], objectCount := 1} == true)

-- two lawful considerations, two objects (P01): nothing unlawful
#guard (contractIsVoid {considerations := [({anyPartUnlawful := false} : Consideration), ({anyPartUnlawful := false} : Consideration)], objectCount := 2} == false)

-- no considerations listed (P01): no unlawful consideration
#guard (contractIsVoid {considerations := [], objectCount := 1} == false)

-- three considerations all lawful, one object (P01): nothing unlawful
#guard (contractIsVoid {considerations := [({anyPartUnlawful := false} : Consideration), ({anyPartUnlawful := false} : Consideration), ({anyPartUnlawful := false} : Consideration)], objectCount := 1} == false)

end CaliforniaLaw.CIV.S1608
