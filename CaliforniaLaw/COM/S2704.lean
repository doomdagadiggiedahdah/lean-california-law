/-!
# Commercial Code § 2704

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) An aggrieved seller under the preceding section may

**P02** (a) Identify to the contract conforming goods not already identified if at the time he learned of the breach they are in his possession or control;

**P03** (b) Treat as the subject of resale goods which have demonstrably been intended for the particular contract even though those goods are unfinished.

**P04** (2) Where the goods are unfinished an aggrieved seller may in the exercise of reasonable commercial judgment for the purposes of avoiding loss and of effective realization either complete the manufacture and wholly identify the goods to the contract or cease manufacture and resell for scrap or salvage value or proceed in any other reasonable manner.
-/

/-!
## Choices made where the text is open

- Whether goods "demonstrably" were intended for the contract is a fact the header supplies as a count.
- "Reasonable commercial judgment" in P04 is left to a court and is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P04 (completing manufacture, scrapping, or another reasonable course, under reasonable commercial judgment) is not modeled; the docstring says so.
-/

namespace CaliforniaLaw.COM.S2704

/-- Facts about an aggrieved seller's goods after a buyer breach. -/
structure Case where
  /-- The seller is an aggrieved seller under the preceding section (Section 2703) (P01). -/
  aggrievedSeller : Bool := false
  /-- Number of units of conforming goods not yet identified to the contract that were in the seller's possession or control when the seller learned of the breach (P02). -/
  unidentifiedConformingUnits : Nat := 0
  /-- Number of unfinished units demonstrably intended for the particular contract (P03). -/
  unfinishedIntendedUnits : Nat := 0
  deriving DecidableEq, Repr

/-- Number of units the aggrieved seller may identify to the contract (P01, P02). 0 if not an aggrieved seller. Does NOT cover unfinished goods. -/
-- "An aggrieved seller under the preceding section may (a) Identify to the contract conforming goods not already identified if at the time he learned of the breach they are in his possession or control;"
def identifiableUnits (c : Case) : Nat :=
  if c.aggrievedSeller then c.unidentifiedConformingUnits else 0

/-- Number of unfinished units the aggrieved seller may treat as the subject of resale (P01, P03). 0 if not an aggrieved seller. Does NOT cover how to handle them (complete, scrap, etc., P04). -/
-- "(b) Treat as the subject of resale goods which have demonstrably been intended for the particular contract even though those goods are unfinished."
def resalableUnfinishedUnits (c : Case) : Nat :=
  if c.aggrievedSeller then c.unfinishedIntendedUnits else 0

#guard identifiableUnits {} = 0
#guard identifiableUnits { unidentifiedConformingUnits := 5 } = 0
#guard identifiableUnits { aggrievedSeller := true, unidentifiedConformingUnits := 5 } = 5
#guard identifiableUnits { aggrievedSeller := true } = 0
#guard identifiableUnits { aggrievedSeller := true, unidentifiedConformingUnits := 1 } = 1
#guard resalableUnfinishedUnits {} = 0
#guard resalableUnfinishedUnits { unfinishedIntendedUnits := 3 } = 0
#guard resalableUnfinishedUnits { aggrievedSeller := true, unfinishedIntendedUnits := 3 } = 3
#guard resalableUnfinishedUnits { aggrievedSeller := true, unfinishedIntendedUnits := 1, unidentifiedConformingUnits := 9 } = 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- identify 5 units (P01 P02): conforming goods in possession may be identified
#guard (identifiableUnits {aggrievedSeller := true, unidentifiedConformingUnits := 5} == 5)

-- identify 1 unit (P02): goods in possession
#guard (identifiableUnits {aggrievedSeller := true, unidentifiedConformingUnits := 1} == 1)

-- identify 0 units (P02): nothing to identify
#guard (identifiableUnits {aggrievedSeller := true, unidentifiedConformingUnits := 0} == 0)

-- not aggrieved, identify (P01): only aggrieved seller
#guard (identifiableUnits {aggrievedSeller := false, unidentifiedConformingUnits := 5} == 0)

-- identify ignores unfinished (P02 P03): unfinished goods are under (b), not counted
#guard (identifiableUnits {aggrievedSeller := true, unidentifiedConformingUnits := 3, unfinishedIntendedUnits := 7} == 3)

-- resale 4 unfinished (P01 P03): even though unfinished
#guard (resalableUnfinishedUnits {aggrievedSeller := true, unfinishedIntendedUnits := 4} == 4)

-- resale 1 unfinished (P03): demonstrably intended
#guard (resalableUnfinishedUnits {aggrievedSeller := true, unfinishedIntendedUnits := 1} == 1)

-- resale 0 unfinished (P03): none
#guard (resalableUnfinishedUnits {aggrievedSeller := true, unfinishedIntendedUnits := 0} == 0)

-- not aggrieved, resale (P01): only aggrieved seller
#guard (resalableUnfinishedUnits {aggrievedSeller := false, unfinishedIntendedUnits := 4} == 0)

-- resale ignores finished (P02 P03): counts only unfinished units
#guard (resalableUnfinishedUnits {aggrievedSeller := true, unidentifiedConformingUnits := 9, unfinishedIntendedUnits := 2} == 2)

-- defaults identify (P01): not aggrieved
#guard (identifiableUnits ({} : Case) == 0)

-- defaults resale (P01): not aggrieved
#guard (resalableUnfinishedUnits ({} : Case) == 0)

-- not aggrieved both (P01): only aggrieved seller
#guard (identifiableUnits {aggrievedSeller := false, unidentifiedConformingUnits := 10, unfinishedIntendedUnits := 10} == 0 && resalableUnfinishedUnits {aggrievedSeller := false, unidentifiedConformingUnits := 10, unfinishedIntendedUnits := 10} == 0)

-- large count (P02): all conforming goods in possession
#guard (identifiableUnits {aggrievedSeller := true, unidentifiedConformingUnits := 1000} == 1000)

end CaliforniaLaw.COM.S2704
