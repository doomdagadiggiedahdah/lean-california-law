/-!
# Business and Professions Code § 17571

Status: **passed**

## The law

Stats. 1977, Ch. 365. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** “Vending machine” means any mechanical device the operation of which depends upon the insertion of a coin or other thing representative of value in the denomination of five cents ($0.05) or more and which dispenses or vends a product, service, or exchange of equal value, other than telephone service furnished under public utility tariffs.

**P02** The term shall not be construed to include any equipment used by a financial institution for the purpose of facilitating financial transactions, whether such equipment is located on the premises of the financial institution or at a location remote therefrom.
-/

/-!
## Choices made where the text is open

- The telephone-service carve-out is read as removing a machine whose service is tariffed telephone service; a machine selling other things as well is not covered by the header.
- "Denomination of five cents or more" is read as at least 5 cents for the thing inserted; for a machine taking several denominations, the header has one number only.
- "Product, service, or exchange of equal value" is a single yes/no; what counts as equal value is left to the person filling in the case.
-/

/-!
## Points a checker marked as unclear or missing

- 'other than telephone service furnished under public utility tariffs' is modeled as excluding the whole device. It could be read as excluding only that service from what the device vends. On the facts available, the two readings give the same result.
-/

namespace CaliforniaLaw.BPC.S17571

/-- A device being considered as a "vending machine" (P01, P02). -/
structure Case where
  /-- True if the device is mechanical (P01). -/
  isMechanical : Bool := true
  /-- True if its operation depends on insertion of a coin or other thing representative of value (P01). -/
  dependsOnCoinOrValue : Bool := true
  /-- Denomination of the coin or thing inserted, in cents (P01). -/
  denominationCents : Nat := 0
  /-- True if it dispenses or vends a product, service, or exchange of equal value (P01). -/
  dispensesEqualValue : Bool := true
  /-- True if the service is telephone service furnished under public utility tariffs (P01). -/
  isUtilityTariffTelephone : Bool := false
  /-- True if it is equipment used by a financial institution to facilitate financial transactions, on or off its premises (P02). -/
  isFinancialInstitutionEquipment : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the device is a "vending machine" under this definition, else 0. -/
-- "'Vending machine' means any mechanical device the operation of which depends upon the insertion of
-- a coin or other thing representative of value in the denomination of five cents ($0.05) or more
-- and which dispenses or vends a product, service, or exchange of equal value, other than telephone
-- service furnished under public utility tariffs. The term shall not be construed to include any
-- equipment used by a financial institution for the purpose of facilitating financial transactions"
def isVendingMachine (c : Case) : Nat :=
  if c.isMechanical && c.dependsOnCoinOrValue && decide (c.denominationCents ≥ 5)
      && c.dispensesEqualValue && !c.isUtilityTariffTelephone && !c.isFinancialInstitutionEquipment
  then 1 else 0

#guard isVendingMachine { denominationCents := 5 } == 1
#guard isVendingMachine { denominationCents := 4 } == 0
#guard isVendingMachine { denominationCents := 6 } == 1
#guard isVendingMachine { denominationCents := 25 } == 1
#guard isVendingMachine { denominationCents := 25, isMechanical := false } == 0
#guard isVendingMachine { denominationCents := 25, dependsOnCoinOrValue := false } == 0
#guard isVendingMachine { denominationCents := 25, dispensesEqualValue := false } == 0
#guard isVendingMachine { denominationCents := 25, isUtilityTariffTelephone := true } == 0
#guard isVendingMachine { denominationCents := 25, isFinancialInstitutionEquipment := true } == 0
#guard isVendingMachine {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- exactly 5 cents (P01): five cents or more
#guard (isVendingMachine {denominationCents := 5} == 1)

-- 4 cents (P01): under five cents
#guard (isVendingMachine {denominationCents := 4} == 0)

-- 6 cents (P01): over five cents
#guard (isVendingMachine {denominationCents := 6} == 1)

-- 0 cents (P01): under five cents
#guard (isVendingMachine {denominationCents := 0} == 0)

-- dollar (P01): five cents or more
#guard (isVendingMachine {denominationCents := 100} == 1)

-- not mechanical (P01): must be a mechanical device
#guard (isVendingMachine {isMechanical := false, denominationCents := 25} == 0)

-- no coin dependence (P01): operation must depend on insertion
#guard (isVendingMachine {dependsOnCoinOrValue := false, denominationCents := 25} == 0)

-- does not dispense equal value (P01): must dispense product, service or exchange
#guard (isVendingMachine {dispensesEqualValue := false, denominationCents := 25} == 0)

-- utility tariff telephone (P01): telephone service under tariffs excluded
#guard (isVendingMachine {isUtilityTariffTelephone := true, denominationCents := 25} == 0)

-- financial institution equipment (P02): financial institution equipment excluded
#guard (isVendingMachine {isFinancialInstitutionEquipment := true, denominationCents := 25} == 0)

-- financial equipment at 5 cents (P01 P02): exclusion applies even if otherwise qualifies
#guard (isVendingMachine {isFinancialInstitutionEquipment := true, denominationCents := 5} == 0)

-- telephone at 4 cents (P01): fails both
#guard (isVendingMachine {isUtilityTariffTelephone := true, denominationCents := 4} == 0)

-- typical 25 cent machine (P01): all elements met
#guard (isVendingMachine {denominationCents := 25} == 1)

end CaliforniaLaw.BPC.S17571
