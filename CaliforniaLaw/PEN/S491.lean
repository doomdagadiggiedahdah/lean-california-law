/-!
# Penal Code § 491

Status: **passed**

## The law

Stats. 2022, Ch. 546, Sec. 3 (AB 1290, 2021-22 session). In force from 2023-01-01.

**P01** (a) Companion animals are personal property, and their value is to be ascertained in the same manner as the value of other property.

**P02** (b) (1) For purposes of this section, “companion animal” means an animal, including, but not limited to, a dog or a cat that a person keeps and provides care for as a household pet or
otherwise for the purpose of companionship, emotional support, service, or protection.

**P03** (2) For purposes of this section, “companion animal” excludes feral animals, including, but not limited to, feral cats as defined in Section 31752.5 of the Food and Agricultural Code.
-/

/-!
## Choices made where the text is open

- A feral animal that a person nonetheless keeps and cares for: I read the feral exclusion as winning, so it is not a companion animal. Confirm.
- What makes an animal "feral" is left to the input flag; the text only cites Food and Agricultural Code 31752.5 for feral cats, and that section is not given.
- The header treats P01 (personal property, valued like other property) as covered by the classification only; no value is computed.
-/

/-!
## Points a checker marked as unclear or missing

- the code does not compute the value of the animal (P01). The docstring says so.
-/

namespace CaliforniaLaw.PEN.S491

/-- Facts about an animal (PEN 491). -/
structure Case where
  /-- It is an animal (P02). -/
  isAnimal : Bool := true
  /-- A person keeps and provides care for it as a household pet or otherwise for companionship, emotional support, service, or protection (P02). -/
  keptAsPetOrCompanion : Bool := false
  /-- It is a feral animal, including a feral cat as defined in Food and Agricultural Code 31752.5 (P03). -/
  isFeral : Bool := false
  deriving DecidableEq, Repr

/-- True when the animal is a "companion animal" and so is personal property valued like other property (P01-P03). It does NOT compute the value. -/
/- (b)(1) "“companion animal” means an animal, including, but not limited to, a dog or a cat that a
   person keeps and provides care for as a household pet or otherwise for the purpose of companionship,
   emotional support, service, or protection."
   (b)(2) "“companion animal” excludes feral animals"
   Reading: the feral exclusion wins even if a person keeps the feral animal. -/
def isCompanionAnimal (c : Case) : Bool :=
  c.isAnimal && c.keptAsPetOrCompanion && !c.isFeral

#guard isCompanionAnimal { keptAsPetOrCompanion := true } = true
#guard isCompanionAnimal {} = false
#guard isCompanionAnimal { keptAsPetOrCompanion := true, isFeral := true } = false
#guard isCompanionAnimal { isAnimal := false, keptAsPetOrCompanion := true } = false
#guard isCompanionAnimal { isFeral := true } = false
#guard isCompanionAnimal { keptAsPetOrCompanion := true, isFeral := false } = true
#guard isCompanionAnimal { isAnimal := false } = false
#guard isCompanionAnimal { isAnimal := true, keptAsPetOrCompanion := true, isFeral := false } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- kept pet, not feral (P01 P02): animal kept and cared for as household pet or companion
#guard (isCompanionAnimal {keptAsPetOrCompanion := true} == true)

-- all fields explicit, kept pet (P02): meets the definition, no exclusion
#guard (isCompanionAnimal {isAnimal := true, keptAsPetOrCompanion := true, isFeral := false} == true)

-- kept, feral explicit false (P02 P03): not feral so not excluded
#guard (isCompanionAnimal {isFeral := false, keptAsPetOrCompanion := true} == true)

-- feral but kept (P03): feral animals are excluded
#guard (isCompanionAnimal {keptAsPetOrCompanion := true, isFeral := true} == false)

-- feral, explicit animal, kept (P03): exclusion overrides keeping
#guard (isCompanionAnimal {isAnimal := true, keptAsPetOrCompanion := true, isFeral := true} == false)

-- feral not kept (P02 P03): feral and not kept
#guard (isCompanionAnimal {isFeral := true} == false)

-- defaults: animal not kept (P02): not kept and cared for by a person
#guard (isCompanionAnimal {} == false)

-- animal not kept, explicit (P02): no keeping for companionship etc.
#guard (isCompanionAnimal {isAnimal := true, keptAsPetOrCompanion := false, isFeral := false} == false)

-- not an animal, kept (P02): definition requires an animal
#guard (isCompanionAnimal {isAnimal := false, keptAsPetOrCompanion := true} == false)

-- not an animal, not kept (P02): not an animal
#guard (isCompanionAnimal {isAnimal := false} == false)

-- not an animal, feral, kept (P02 P03): not an animal and feral
#guard (isCompanionAnimal {isAnimal := false, keptAsPetOrCompanion := true, isFeral := true} == false)

-- not an animal, feral, not kept (P02 P03): fails every element
#guard (isCompanionAnimal {isAnimal := false, isFeral := true} == false)

end CaliforniaLaw.PEN.S491
