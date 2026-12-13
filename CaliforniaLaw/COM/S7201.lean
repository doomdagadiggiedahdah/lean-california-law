/-!
# Commercial Code § 7201

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) A warehouse receipt may be issued by any warehouse.

**P02** (b) If goods, including distilled spirits and agricultural commodities, are stored under a statute requiring a bond against withdrawal or a license for the issuance of receipts in the nature of warehouse receipts, a receipt issued for the goods is deemed to be a warehouse receipt even if issued by a person that is the owner of the goods and is not a warehouse.
-/

/-!
## Choices made where the text is open

- P02 says a receipt is deemed a warehouse receipt "even if issued by a person that is the owner of the goods and is not a warehouse". I read the deeming rule as applying to any issuer when the goods are stored under a bond or license statute, not only owners.
- P01 "may be issued by any warehouse" is read as: a receipt issued by a warehouse is a warehouse receipt.
-/

/-!
## Points a checker marked as unclear or missing

- P02 deeming is applied to a receipt from any issuer, not only the owner. 'Even if issued by ... the owner' widens the rule rather than limiting it, so this is fair.
- P01 says a warehouse 'may' issue a warehouse receipt. The code treats any receipt a warehouse issues as a warehouse receipt, which is a fair reading.
-/

namespace CaliforniaLaw.COM.S7201

/-- Facts about a receipt for stored goods (P01-P02). -/
structure Case where
  /-- The issuer of the receipt is a warehouse (P01). -/
  issuerIsWarehouse : Bool := false
  /-- The issuer of the receipt is the owner of the goods (P02). -/
  issuerIsOwnerOfGoods : Bool := false
  /-- The goods are stored under a statute requiring a bond against withdrawal, or a license for the
  issuance of receipts in the nature of warehouse receipts (P02). -/
  goodsStoredUnderBondOrLicenseStatute : Bool := false
  deriving DecidableEq, Repr

/-- True if the receipt is a warehouse receipt: issued by a warehouse, or issued for goods stored under
a bond or license statute even if the issuer is the owner and not a warehouse (P01-P02). Does NOT cover
the legal effect of a warehouse receipt. -/
/- "(a) A warehouse receipt may be issued by any warehouse. (b) If goods ... are stored under a statute requiring
   a bond against withdrawal or a license for the issuance of receipts in the nature of warehouse receipts, a
   receipt issued for the goods is deemed to be a warehouse receipt even if issued by a person that is the owner
   of the goods and is not a warehouse." The owner fact is not needed: the deeming applies to any issuer. -/
def isWarehouseReceipt (c : Case) : Bool :=
  c.issuerIsWarehouse || c.goodsStoredUnderBondOrLicenseStatute

#guard isWarehouseReceipt { issuerIsWarehouse := true } = true
#guard isWarehouseReceipt {} = false
#guard isWarehouseReceipt { goodsStoredUnderBondOrLicenseStatute := true } = true
#guard isWarehouseReceipt { goodsStoredUnderBondOrLicenseStatute := true, issuerIsOwnerOfGoods := true } = true
#guard isWarehouseReceipt { issuerIsOwnerOfGoods := true } = false
#guard isWarehouseReceipt { issuerIsWarehouse := true, issuerIsOwnerOfGoods := true } = true
#guard isWarehouseReceipt { issuerIsWarehouse := true, goodsStoredUnderBondOrLicenseStatute := true } = true
#guard isWarehouseReceipt { issuerIsOwnerOfGoods := true, goodsStoredUnderBondOrLicenseStatute := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- nothing (P01 P02): not a warehouse and no bond/license statute
#guard (isWarehouseReceipt {} == false)

-- warehouse only (P01): issued by a warehouse
#guard (isWarehouseReceipt {issuerIsWarehouse := true} == true)

-- owner only, no statute (P02): owner, not warehouse, no statute
#guard (isWarehouseReceipt {issuerIsOwnerOfGoods := true} == false)

-- statute only (P02): a receipt issued for goods stored under the statute is deemed a warehouse receipt
#guard (isWarehouseReceipt {goodsStoredUnderBondOrLicenseStatute := true} == true)

-- owner, not warehouse, statute (P02): even if issued by owner who is not a warehouse
#guard (isWarehouseReceipt {issuerIsOwnerOfGoods := true, goodsStoredUnderBondOrLicenseStatute := true} == true)

-- warehouse and owner (P01): any warehouse may issue
#guard (isWarehouseReceipt {issuerIsWarehouse := true, issuerIsOwnerOfGoods := true} == true)

-- warehouse and statute (P01 P02): warehouse
#guard (isWarehouseReceipt {issuerIsWarehouse := true, goodsStoredUnderBondOrLicenseStatute := true} == true)

-- all three (P01 P02): warehouse
#guard (isWarehouseReceipt {issuerIsWarehouse := true, issuerIsOwnerOfGoods := true, goodsStoredUnderBondOrLicenseStatute := true} == true)

-- statute makes the owner's receipt count (P02): statute is decisive for non-warehouse owner
#guard (isWarehouseReceipt {issuerIsOwnerOfGoods := true, goodsStoredUnderBondOrLicenseStatute := true} && !isWarehouseReceipt {issuerIsOwnerOfGoods := true, goodsStoredUnderBondOrLicenseStatute := false})

-- ownership irrelevant to warehouse (P01): any warehouse
#guard (isWarehouseReceipt {issuerIsWarehouse := true, issuerIsOwnerOfGoods := false} == isWarehouseReceipt {issuerIsWarehouse := true, issuerIsOwnerOfGoods := true})

-- explicit all false (P01 P02): neither ground
#guard (isWarehouseReceipt {issuerIsWarehouse := false, issuerIsOwnerOfGoods := false, goodsStoredUnderBondOrLicenseStatute := false} == false)

-- warehouse flips outcome without statute (P01): issuance by warehouse is the P01 ground
#guard (isWarehouseReceipt {issuerIsWarehouse := true} && !isWarehouseReceipt {issuerIsWarehouse := false})

end CaliforniaLaw.COM.S7201
