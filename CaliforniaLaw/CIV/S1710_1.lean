/-!
# Civil Code § 1710.1

Status: **passed**

## The law

Stats. 1971, Ch. 1713. In force from between 1971-01-01 and 1973-01-01 (exact day not in files).

**P01** Any person who, with intent to defraud, sells or disposes of a radio, piano, phonograph, sewing machine, washing machine, typewriter, adding machine, comptometer, bicycle, firearm, safe, vacuum cleaner, dictaphone, watch, watch movement, watchcase, or any other mechanical or electrical device, appliance, contrivance, material, piece of apparatus or equipment, from which the manufacturer’s nameplate, serial number or any other distinguishing number or identification mark has been removed, defaced, covered, altered or destroyed, is civilly liable to the manufacturer in the sum of five hundred dollars ($500) per transaction and civilly liable to the purchaser for treble the
actual damages sustained by the purchaser.

**P02** This section does not apply to those cases or instances where any of the changes or alterations enumerated in this section have been customarily made or done as an established practice in the ordinary and regular conduct of business by the original manufacturer or his duly appointed direct representative or under specific authorization from the original manufacturer.
-/

/-!
## Choices made where the text is open

- "Treble the actual damages": I read it as three times the actual damages in total (not actual damages plus three times).
- The $500 per transaction is owed to the manufacturer on every transaction counted in the header; whether it is owed when the purchaser has no loss, or whether the manufacturer must show anything, is not stated and not modelled.
- The exception in P02 reads "customarily made ... as an established practice ... by the original manufacturer or his duly appointed direct representative or under specific authorization"; I read the "or" as a single combined fact (changeByOrAuthorizedByManufacturer), as in the header.
- Whether "sells or disposes" reaches a seller who did not alter the mark is not decided; the rule needs only that the mark was altered, not who altered it.
-/

namespace CaliforniaLaw.CIV.S1710_1

/-- Facts about sales of one kind of item by one seller. Money in cents. -/
structure Case where
  /-- The seller sold or disposed of the item with intent to defraud (P01). -/
  intentToDefraud : Bool := false
  /-- The item is a radio, piano, phonograph, sewing machine, washing machine, typewriter, adding machine, comptometer, bicycle, firearm, safe, vacuum cleaner, dictaphone, watch, watch movement, watchcase, or any other mechanical or electrical device, appliance, contrivance, material, piece of apparatus or equipment (P01). -/
  itemIsCoveredKind : Bool := true
  /-- The manufacturer's nameplate, serial number, or other distinguishing number or identification mark was removed, defaced, covered, altered or destroyed (P01). -/
  markRemovedOrAltered : Bool := false
  /-- The change was customarily made as an established practice in the ordinary and regular conduct of business by the original manufacturer or its duly appointed direct representative, or was made under specific authorization from the original manufacturer (P02). -/
  changeByOrAuthorizedByManufacturer : Bool := false
  /-- Number of such transactions (P01: $500 per transaction to the manufacturer). -/
  transactions : Nat := 1
  /-- Actual damages sustained by the purchaser, in cents (P01). -/
  purchaserActualDamagesCents : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the seller is liable under this section: intent to defraud, a covered item with its identification altered, and not the manufacturer-practice exception (P01, P02). -/
/- "Any person who, with intent to defraud, sells or disposes of a radio, piano, ... or any other mechanical or electrical device, appliance, contrivance, material, piece of apparatus or equipment, from which the manufacturer's nameplate, serial number or any other distinguishing number or identification mark has been removed, defaced, covered, altered or destroyed, is civilly liable ..." and "This section does not apply to those cases ... where any of the changes or alterations ... have been customarily made ... by the original manufacturer or his duly appointed direct representative or under specific authorization from the original manufacturer." -/
def isLiable (c : Case) : Bool :=
  c.intentToDefraud && c.itemIsCoveredKind && c.markRemovedOrAltered
    && !c.changeByOrAuthorizedByManufacturer

/-- Civil liability to the manufacturer in cents: $500 (50000 cents) per transaction if liable, else 0 (P01). -/
/- "civilly liable to the manufacturer in the sum of five hundred dollars ($500) per transaction" -/
def liabilityToManufacturerCents (c : Case) : Nat :=
  if isLiable c then 50000 * c.transactions else 0

/-- Civil liability to the purchaser in cents: treble the purchaser's actual damages if liable, else 0 (P01). Does NOT cover other remedies. -/
/- "civilly liable to the purchaser for treble the actual damages sustained by the purchaser" -/
def liabilityToPurchaserCents (c : Case) : Nat :=
  if isLiable c then 3 * c.purchaserActualDamagesCents else 0

-- Tests
#guard isLiable { intentToDefraud := true, markRemovedOrAltered := true } == true
#guard isLiable { intentToDefraud := false, markRemovedOrAltered := true } == false
#guard isLiable { intentToDefraud := true, markRemovedOrAltered := false } == false
#guard isLiable { intentToDefraud := true, markRemovedOrAltered := true, itemIsCoveredKind := false } == false
#guard isLiable { intentToDefraud := true, markRemovedOrAltered := true, changeByOrAuthorizedByManufacturer := true } == false
#guard liabilityToManufacturerCents { intentToDefraud := true, markRemovedOrAltered := true, transactions := 1 } == 50000
#guard liabilityToManufacturerCents { intentToDefraud := true, markRemovedOrAltered := true, transactions := 3 } == 150000
#guard liabilityToManufacturerCents { intentToDefraud := true, markRemovedOrAltered := true, transactions := 0 } == 0
#guard liabilityToManufacturerCents { intentToDefraud := false, markRemovedOrAltered := true, transactions := 3 } == 0
#guard liabilityToPurchaserCents { intentToDefraud := true, markRemovedOrAltered := true, purchaserActualDamagesCents := 1000 } == 3000
#guard liabilityToPurchaserCents { intentToDefraud := true, markRemovedOrAltered := true, purchaserActualDamagesCents := 0 } == 0
#guard liabilityToPurchaserCents { intentToDefraud := true, markRemovedOrAltered := true, changeByOrAuthorizedByManufacturer := true, purchaserActualDamagesCents := 1000 } == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- fraudulent sale of defaced item (P01): all elements
#guard (isLiable { intentToDefraud := true, markRemovedOrAltered := true } == true)

-- no intent to defraud (P01): intent required
#guard (isLiable { intentToDefraud := false, markRemovedOrAltered := true } == false)

-- mark intact (P01): mark must be removed or altered
#guard (isLiable { intentToDefraud := true, markRemovedOrAltered := false } == false)

-- not a covered item (P01): item kind required
#guard (isLiable { intentToDefraud := true, markRemovedOrAltered := true, itemIsCoveredKind := false } == false)

-- manufacturer practice exception (P02): P02 exception
#guard (isLiable { intentToDefraud := true, markRemovedOrAltered := true, changeByOrAuthorizedByManufacturer := true } == false)

-- one transaction to manufacturer (P01): $500
#guard (liabilityToManufacturerCents { intentToDefraud := true, markRemovedOrAltered := true, transactions := 1 } == 50000)

-- three transactions to manufacturer (P01): 3 x $500
#guard (liabilityToManufacturerCents { intentToDefraud := true, markRemovedOrAltered := true, transactions := 3 } == 150000)

-- manufacturer not liable case (P01 P02): exception
#guard (liabilityToManufacturerCents { intentToDefraud := true, markRemovedOrAltered := true, changeByOrAuthorizedByManufacturer := true, transactions := 3 } == 0)

-- treble damages to purchaser (P01): 3 x 12345
#guard (liabilityToPurchaserCents { intentToDefraud := true, markRemovedOrAltered := true, purchaserActualDamagesCents := 12345 } == 37035)

-- no intent no purchaser liability (P01): not liable
#guard (liabilityToPurchaserCents { intentToDefraud := false, markRemovedOrAltered := true, purchaserActualDamagesCents := 12345 } == 0)

-- purchaser zero damages (P01): treble zero
#guard (liabilityToPurchaserCents { intentToDefraud := true, markRemovedOrAltered := true, purchaserActualDamagesCents := 0 } == 0)

-- purchaser exception (P02): exception
#guard (liabilityToPurchaserCents { intentToDefraud := true, markRemovedOrAltered := true, changeByOrAuthorizedByManufacturer := true, purchaserActualDamagesCents := 1000 } == 0)

end CaliforniaLaw.CIV.S1710_1
