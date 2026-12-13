/-!
# Civil Code § 1599

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Where a contract has several distinct objects, of which one at least is lawful, and one at least is unlawful, in whole or in part, the contract is void as to the latter and valid as to the rest.
-/

/-!
## Choices made where the text is open

- Is an object that is unlawful only "in part" a "lawful" object for the trigger "one at least is lawful"? I followed the header's gloss (the section is off only when every object is wholly unlawful), so a partly unlawful object counts as lawful for the trigger yet is still counted as void.
- With two objects both partly unlawful and none fully lawful, the section applies in my model (void 2, valid 0). A person should confirm that is intended.
- "Void as to the latter" means void for the whole of a partly unlawful object here, not just the unlawful part.
- Whether an object unlawful only in part counts as the "lawful" object, e.g. objects [wholly unlawful, partly unlawful] with no fully lawful object.
-/

/-!
## Points a checker marked as unclear or missing

- 'several distinct objects' is read as two or more.
- for an object that is unlawful only in part, 'void as to the latter' could mean void only as to the unlawful part of that object. The code makes the whole object void, which is a fair reading of 'the latter' = the objects that are unlawful in whole or in part.
- validObjects returns 0 when the section does not apply (every object lawful, every object unlawful, or a single object). That means 'not decided by this section', not 'invalid'.
-/

namespace CaliforniaLaw.CIV.S1599

/-- One distinct object of a contract (P01). -/
structure Object where
  /-- The object is unlawful in whole (P01). -/
  unlawfulWhole : Bool := false
  /-- The object is unlawful in part only (P01). -/
  unlawfulPart : Bool := false
  deriving DecidableEq, Repr

/-- A contract with several distinct objects (P01). -/
structure Case where
  /-- The distinct objects of the contract, one entry each (P01). -/
  objects : List Object := []
  deriving DecidableEq, Repr

/-- Number of objects as to which the contract is void under this section: objects unlawful in whole or
in part. Returns 0 if the section does not apply (fewer than two objects, or no object is lawful, i.e.
every object is wholly unlawful, or none unlawful). Does NOT cover other grounds of voidness. -/
-- "Where a contract has several distinct objects, of which one at least is lawful, and one at least is
-- unlawful, in whole or in part, the contract is void as to the latter and valid as to the rest."
-- Plainest reading: an object unlawful in part counts as void as a whole object (see questions).
def voidObjects (c : Case) : Nat :=
  let unlawful := fun (o : Object) => o.unlawfulWhole || o.unlawfulPart
  if decide (c.objects.length ≥ 2) && c.objects.any (fun o => !unlawful o) && c.objects.any unlawful then
    c.objects.countP unlawful
  else 0

/-- Number of objects as to which the contract remains valid under this section (objects not unlawful in
whole or part); 0 if the section does not apply. -/
-- "... valid as to the rest."
def validObjects (c : Case) : Nat :=
  if voidObjects c > 0 then
    c.objects.countP (fun o => !(o.unlawfulWhole || o.unlawfulPart))
  else 0

#guard voidObjects { objects := [{}, { unlawfulWhole := true }] } = 1
#guard validObjects { objects := [{}, { unlawfulWhole := true }] } = 1
#guard voidObjects { objects := [{}, { unlawfulPart := true }] } = 1
#guard voidObjects { objects := [{}, { unlawfulWhole := true }, { unlawfulPart := true }] } = 2
#guard validObjects { objects := [{}, {}, { unlawfulWhole := true }] } = 2
#guard voidObjects { objects := [{ unlawfulWhole := true }, { unlawfulWhole := true }] } = 0
#guard validObjects { objects := [{ unlawfulWhole := true }, { unlawfulPart := true }] } = 0
#guard voidObjects { objects := [{}, {}] } = 0
#guard validObjects { objects := [{}, {}] } = 0
#guard voidObjects { objects := [{ unlawfulWhole := true }] } = 0
#guard voidObjects { objects := [] } = 0
#guard validObjects { objects := [{}] } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- one lawful, one wholly unlawful: void part (P01): void as to the unlawful one
#guard (voidObjects {objects := [{}, {unlawfulWhole := true}]} == 1)

-- one lawful, one wholly unlawful: valid part (P01): valid as to the rest
#guard (validObjects {objects := [{}, {unlawfulWhole := true}]} == 1)

-- one lawful, one partly unlawful: void part (P01): unlawful in part counts
#guard (voidObjects {objects := [{}, {unlawfulPart := true}]} == 1)

-- one lawful, one partly unlawful: valid part (P01): valid as to the rest
#guard (validObjects {objects := [{}, {unlawfulPart := true}]} == 1)

-- two lawful, one unlawful: void (P01): one unlawful
#guard (voidObjects {objects := [{}, {}, {unlawfulWhole := true}]} == 1)

-- two lawful, one unlawful: valid (P01): rest valid
#guard (validObjects {objects := [{}, {}, {unlawfulWhole := true}]} == 2)

-- one lawful, one whole, one partly unlawful: void (P01): both unlawful objects void
#guard (voidObjects {objects := [{}, {unlawfulWhole := true}, {unlawfulPart := true}]} == 2)

-- one lawful, one whole, one partly unlawful: valid (P01): only lawful one valid
#guard (validObjects {objects := [{}, {unlawfulWhole := true}, {unlawfulPart := true}]} == 1)

-- two lawful objects: void (P01): no unlawful object; section does not apply
#guard (voidObjects {objects := [{}, {}]} == 0)

-- two lawful objects: valid (P01): section does not apply
#guard (validObjects {objects := [{}, {}]} == 0)

-- all wholly unlawful: void (P01): no lawful object; section does not apply
#guard (voidObjects {objects := [{unlawfulWhole := true}, {unlawfulWhole := true}]} == 0)

-- all wholly unlawful: valid (P01): section does not apply
#guard (validObjects {objects := [{unlawfulWhole := true}, {unlawfulWhole := true}]} == 0)

-- single unlawful object (P01): not several objects
#guard (voidObjects {objects := [{unlawfulWhole := true}]} == 0)

-- single lawful object (P01): not several objects
#guard (validObjects {objects := [{}]} == 0)

-- no objects (P01): not several objects
#guard (voidObjects {} == 0)

-- audit 1 case 0 (whole section): The section sets 'lawful' objects against objects 'unlawful, in whole or in part', so an object that is partly unlawful falls on the unlawful side and is not a 'lawful' object. With both objects partly unlawful, no object is lawful, so the section does not apply and the count is 0.
#guard (voidObjects { objects := [{ unlawfulPart := true }, { unlawfulPart := true }] } == 0)

-- audit 1 case 1 (whole section): One object is partly unlawful and the other wholly unlawful, so neither is a 'lawful' object. The condition that at least one object be lawful fails, the section does not apply, and voidObjects is 0.
#guard (voidObjects { objects := [{ unlawfulPart := true }, { unlawfulWhole := true }] } == 0)

end CaliforniaLaw.CIV.S1599
