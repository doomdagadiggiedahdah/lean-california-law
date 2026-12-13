/-!
# Code of Civil Procedure § 481.120

Status: **passed**

## The law

Stats. 1974, Ch. 1516. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** “Inventory” means tangible personal property in the possession of a defendant that (a) is held by the defendant for sale or lease or to be furnished under contracts of service or (b) is raw materials, work in process, or materials used or consumed in his trade, business, or profession.

**P02** Inventory of a person is not to be classified as his equipment.
-/

/-!
## Choices made where the text is open

- P01: "in his trade, business, or profession" is read as the defendant's own, and the "used or consumed" words are taken as one header fact. Confirm.
- P02 (inventory is not equipment) has no output in the header; the header gives no equipment fact, so it is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- The code does not apply 'in his trade, business, or profession' to raw materials or work in process, only to materials used or consumed. Grammatically that is a fair reading.
- P02 (inventory is not equipment) has no function and no equipment classification. The docstring only notes it.
-/

namespace CaliforniaLaw.CCP.S481_120

/-- One item of property (P01, P02). -/
structure Case where
  /-- True if the property is tangible personal property (P01). -/
  tangiblePersonal : Bool := false
  /-- True if it is in the possession of the defendant (P01). -/
  inDefendantPossession : Bool := false
  /-- True if held by the defendant for sale or lease (P01 a). -/
  heldForSaleOrLease : Bool := false
  /-- True if held to be furnished under contracts of service (P01 a). -/
  heldToFurnishUnderServiceContracts : Bool := false
  /-- True if raw materials (P01 b). -/
  rawMaterials : Bool := false
  /-- True if work in process (P01 b). -/
  workInProcess : Bool := false
  /-- True if materials used or consumed in the defendant's trade, business, or profession (P01 b). -/
  materialsUsedOrConsumedInTrade : Bool := false
  deriving DecidableEq, Repr

/-- True if the property is "inventory" under P01. If true it is not classified as equipment (P02); false does not say whether it is equipment. -/
-- "'Inventory' means tangible personal property in the possession of a defendant that (a) is held
-- by the defendant for sale or lease or to be furnished under contracts of service or (b) is raw
-- materials, work in process, or materials used or consumed in his trade, business, or profession."
-- The opening conditions (tangible, possessed) apply to both (a) and (b).
def isInventory (c : Case) : Bool :=
  c.tangiblePersonal && c.inDefendantPossession &&
  (c.heldForSaleOrLease || c.heldToFurnishUnderServiceContracts ||
   c.rawMaterials || c.workInProcess || c.materialsUsedOrConsumedInTrade)

#guard isInventory { tangiblePersonal := true, inDefendantPossession := true, heldForSaleOrLease := true } == true
#guard isInventory { tangiblePersonal := true, inDefendantPossession := true, heldToFurnishUnderServiceContracts := true } == true
#guard isInventory { tangiblePersonal := true, inDefendantPossession := true, rawMaterials := true } == true
#guard isInventory { tangiblePersonal := true, inDefendantPossession := true, workInProcess := true } == true
#guard isInventory { tangiblePersonal := true, inDefendantPossession := true, materialsUsedOrConsumedInTrade := true } == true
#guard isInventory { tangiblePersonal := false, inDefendantPossession := true, heldForSaleOrLease := true } == false
#guard isInventory { tangiblePersonal := true, inDefendantPossession := false, rawMaterials := true } == false
#guard isInventory { tangiblePersonal := true, inDefendantPossession := true } == false
#guard isInventory {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- held for sale (P01): clause (a) sale or lease
#guard (isInventory { tangiblePersonal := true, inDefendantPossession := true, heldForSaleOrLease := true } == true)

-- held for service contracts (P01): clause (a) contracts of service
#guard (isInventory { tangiblePersonal := true, inDefendantPossession := true, heldToFurnishUnderServiceContracts := true } == true)

-- raw materials (P01): clause (b) raw materials
#guard (isInventory { tangiblePersonal := true, inDefendantPossession := true, rawMaterials := true } == true)

-- work in process (P01): clause (b) work in process
#guard (isInventory { tangiblePersonal := true, inDefendantPossession := true, workInProcess := true } == true)

-- materials used in trade (P01): clause (b) materials used or consumed
#guard (isInventory { tangiblePersonal := true, inDefendantPossession := true, materialsUsedOrConsumedInTrade := true } == true)

-- tangible, possessed, no purpose (P01): neither (a) nor (b)
#guard (isInventory { tangiblePersonal := true, inDefendantPossession := true } == false)

-- not tangible (P01): must be tangible personal property
#guard (isInventory { tangiblePersonal := false, inDefendantPossession := true, heldForSaleOrLease := true } == false)

-- not in possession (P01): must be in the defendant's possession
#guard (isInventory { tangiblePersonal := true, inDefendantPossession := false, heldForSaleOrLease := true } == false)

-- raw materials not possessed (P01): must be in the defendant's possession
#guard (isInventory { tangiblePersonal := true, inDefendantPossession := false, rawMaterials := true } == false)

-- raw materials not tangible (P01): must be tangible personal property
#guard (isInventory { tangiblePersonal := false, inDefendantPossession := true, rawMaterials := true } == false)

-- several purposes (P01): either clause suffices
#guard (isInventory { tangiblePersonal := true, inDefendantPossession := true, heldForSaleOrLease := true, workInProcess := true, materialsUsedOrConsumedInTrade := true } == true)

-- defaults (P01): nothing true
#guard (isInventory {} == false)

-- all purposes but neither tangible nor possessed (P01): base conditions missing
#guard (isInventory { heldForSaleOrLease := true, heldToFurnishUnderServiceContracts := true, rawMaterials := true, workInProcess := true, materialsUsedOrConsumedInTrade := true } == false)

end CaliforniaLaw.CCP.S481_120
