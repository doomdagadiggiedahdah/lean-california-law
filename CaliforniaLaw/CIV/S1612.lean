/-!
# Civil Code § 1612

Status: **passed**

## The law

Stats. 1931, Ch. 1070. In force from between 1931-01-01 and 1933-01-01 (exact day not in files).

**P01** Where a contract provides an exclusive method by which its consideration is to be ascertained, which method is on its face impossible of execution, the entire contract is void; but this section shall not apply to the cases provided for in sections 1729 and 1730 of this code.
-/

/-!
## Choices made where the text is open

- "sections 1729 and 1730": the text says "and"; I treat a case provided for in either section as exempt (header field "1729Or1730"). Sections 1729 and 1730 are not in the source, so their scope is unknown.
- "On its face impossible of execution" is a court question; taken as a given fact.
-/

/-!
## Points a checker marked as unclear or missing

- 'cases provided for in sections 1729 and 1730' is read as a case under either section, which is the natural reading.
-/

namespace CaliforniaLaw.CIV.S1612

/-- Facts about a contract's method of ascertaining consideration (CIV 1612). -/
structure Case where
  /-- P01: the contract provides an exclusive method by which its consideration is to be ascertained. -/
  hasExclusiveMethod : Bool := false
  /-- P01: that method is on its face impossible of execution. -/
  methodImpossibleOnFace : Bool := false
  /-- P01: the case is one provided for in sections 1729 or 1730 of this code. -/
  isSection1729Or1730Case : Bool := false
  deriving DecidableEq, Repr

/-- Whether the entire contract is void under this section (P01). Does NOT cover other grounds of invalidity. -/
-- "Where a contract provides an exclusive method by which its consideration is to be ascertained, which method is on its face impossible of execution, the entire contract is void; but this section shall not apply to the cases provided for in sections 1729 and 1730 of this code."
-- The "but" exception removes the whole section for 1729/1730 cases.
def entireContractVoid (c : Case) : Bool :=
  c.hasExclusiveMethod && c.methodImpossibleOnFace && !c.isSection1729Or1730Case

#guard entireContractVoid {} == false
#guard entireContractVoid { hasExclusiveMethod := true, methodImpossibleOnFace := true } == true
#guard entireContractVoid { hasExclusiveMethod := true } == false
#guard entireContractVoid { methodImpossibleOnFace := true } == false
#guard entireContractVoid { hasExclusiveMethod := true, methodImpossibleOnFace := true, isSection1729Or1730Case := true } == false
#guard entireContractVoid { isSection1729Or1730Case := true } == false
#guard entireContractVoid { hasExclusiveMethod := true, isSection1729Or1730Case := true } == false
#guard entireContractVoid { methodImpossibleOnFace := true, isSection1729Or1730Case := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Exclusive, impossible, no exception (P01): exclusive method impossible on its face
#guard (entireContractVoid {hasExclusiveMethod := true, methodImpossibleOnFace := true} == true)

-- Exclusive, possible (P01): method not impossible
#guard (entireContractVoid {hasExclusiveMethod := true, methodImpossibleOnFace := false} == false)

-- Non-exclusive, impossible (P01): method not exclusive
#guard (entireContractVoid {hasExclusiveMethod := false, methodImpossibleOnFace := true} == false)

-- Exclusive, impossible, 1729/1730 case (P01): section does not apply to 1729/1730 cases
#guard (entireContractVoid {hasExclusiveMethod := true, methodImpossibleOnFace := true, isSection1729Or1730Case := true} == false)

-- Defaults (P01): no exclusive method
#guard (entireContractVoid {} == false)

-- Exclusive, possible, 1729 case (P01): not impossible and excepted
#guard (entireContractVoid {hasExclusiveMethod := true, isSection1729Or1730Case := true} == false)

-- Non-exclusive, impossible, 1729 case (P01): not exclusive and excepted
#guard (entireContractVoid {methodImpossibleOnFace := true, isSection1729Or1730Case := true} == false)

-- Only 1729 case (P01): nothing triggers voidness
#guard (entireContractVoid {isSection1729Or1730Case := true} == false)

-- All explicit, void (P01): all conditions, no exception
#guard (entireContractVoid {hasExclusiveMethod := true, methodImpossibleOnFace := true, isSection1729Or1730Case := false} == true)

-- All false explicit (P01): nothing applies
#guard (entireContractVoid {hasExclusiveMethod := false, methodImpossibleOnFace := false, isSection1729Or1730Case := false} == false)

-- Exclusive only explicit (P01): method possible
#guard (entireContractVoid {hasExclusiveMethod := true, methodImpossibleOnFace := false, isSection1729Or1730Case := false} == false)

-- Impossible only explicit (P01): not exclusive
#guard (entireContractVoid {hasExclusiveMethod := false, methodImpossibleOnFace := true, isSection1729Or1730Case := false} == false)

end CaliforniaLaw.CIV.S1612
