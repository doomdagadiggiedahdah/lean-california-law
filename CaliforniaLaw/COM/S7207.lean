/-!
# Commercial Code § 7207

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** (a) Unless the warehouse receipt provides otherwise, a warehouse shall keep separate the goods covered by each receipt so as to permit at all times identification and delivery of those goods.

**P02** However, different lots of fungible goods may be commingled.

**P03** (b) If different lots of fungible goods are commingled, the goods are owned in common by the persons entitled thereto and the warehouse is severally liable to each owner for that owner’s share.

**P04** If, because of overissue, a mass of fungible goods is insufficient to meet all the receipts the warehouse has issued against it, the persons entitled include all holders to which overissued receipts have been duly negotiated.
-/

/-!
## Choices made where the text is open

- P02: "may be commingled" is read as permission: no duty to keep separate when the goods are fungible and of different lots. Same-lot fungible goods are still required to be kept separate.
- P04: I read the overissue rule as applying only within the commingled situation of P03 (commingled, fungible, different lots). Does it also apply if the goods are not actually commingled?
- P03: a holder of a receipt for the commingled lot is "entitled"; I do not check whether the receipt is duly negotiated except in the overissue case.
- Whether fungible goods that are not of different lots must be kept separate.
- Whether a holder of a duly negotiated overissued receipt is entitled when the mass is not insufficient.
-/

/-!
## Points a checker marked as unclear or missing

- isEntitledToShare requires commingling of different lots even for the P04 overissue rule. P04 speaks of 'a mass of fungible goods' with receipts issued against it, which could include a single overissued lot. P04's placement in subdivision (b) supports the code's reading.
- the size of each owner's share and the warehouse's several liability (P03) are not computed.
-/

namespace CaliforniaLaw.COM.S7207

/-- Facts about one warehouse, one receipt, and the goods it covers. -/
structure Case where
  /-- The warehouse receipt provides that the goods need not be kept separate (P01 "unless the warehouse receipt provides otherwise"). -/
  receiptProvidesOtherwise : Bool := false
  /-- The goods covered by the receipt are fungible (P02). -/
  goodsFungible : Bool := false
  /-- The goods covered by this receipt are of a different lot than other goods the warehouse holds, i.e. commingling would mix different lots (P02). -/
  differentLots : Bool := false
  /-- The warehouse has in fact commingled the goods of different lots into one mass (P03). -/
  commingled : Bool := false
  /-- The person asking is entitled to goods in the mass because they hold a receipt for one of the commingled lots (P03). -/
  holdsReceiptForCommingledLot : Bool := false
  /-- Because of overissue, the mass of fungible goods is insufficient to meet all receipts issued against it (P04). -/
  massInsufficientDueToOverissue : Bool := false
  /-- The person asking holds an overissued receipt that was duly negotiated to them (P04). -/
  holdsDulyNegotiatedOverissuedReceipt : Bool := false
  deriving DecidableEq, Repr

/-- Whether the warehouse is required to keep the goods covered by this receipt separate so as to permit identification and delivery at all times (P01). False if the receipt provides otherwise, or if the goods are fungible lots that may be commingled. Does not cover the amount of any share. -/
/- P01: "Unless the warehouse receipt provides otherwise, a warehouse shall keep separate the goods covered by each receipt so as to permit at all times identification and delivery of those goods."
   P02: "However, different lots of fungible goods may be commingled." -/
def mustKeepSeparate (c : Case) : Bool :=
  !c.receiptProvidesOtherwise && !(c.goodsFungible && c.differentLots)

/-- Whether the person asking is among the persons entitled to the commingled mass, owning in common and to whom the warehouse is severally liable for their share (P03, P04): the goods are commingled fungible different lots and the person holds a receipt for a lot, or (on overissue shortfall) holds a duly negotiated overissued receipt. Does not compute the size of the share. -/
/- P03: "If different lots of fungible goods are commingled, the goods are owned in common by the persons entitled thereto and the warehouse is severally liable to each owner for that owner's share."
   P04: "If, because of overissue, a mass of fungible goods is insufficient to meet all the receipts ..., the persons entitled include all holders to which overissued receipts have been duly negotiated."
   P04 is read as continuing the commingled situation of P03. -/
def isEntitledToShare (c : Case) : Bool :=
  c.commingled && c.goodsFungible && c.differentLots
    && (c.holdsReceiptForCommingledLot
        || (c.massInsufficientDueToOverissue && c.holdsDulyNegotiatedOverissuedReceipt))

#guard mustKeepSeparate {} == true
#guard mustKeepSeparate { receiptProvidesOtherwise := true } == false
#guard mustKeepSeparate { goodsFungible := true, differentLots := true } == false
#guard mustKeepSeparate { goodsFungible := true } == true
#guard mustKeepSeparate { differentLots := true } == true
#guard isEntitledToShare { commingled := true, goodsFungible := true, differentLots := true, holdsReceiptForCommingledLot := true } == true
#guard isEntitledToShare { goodsFungible := true, differentLots := true, holdsReceiptForCommingledLot := true } == false
#guard isEntitledToShare { commingled := true, goodsFungible := true, differentLots := true } == false
#guard isEntitledToShare { commingled := true, goodsFungible := true, differentLots := true, massInsufficientDueToOverissue := true, holdsDulyNegotiatedOverissuedReceipt := true } == true
#guard isEntitledToShare { commingled := true, goodsFungible := true, differentLots := true, holdsDulyNegotiatedOverissuedReceipt := true } == false
#guard isEntitledToShare { commingled := true, goodsFungible := true, holdsReceiptForCommingledLot := true } == false
#guard isEntitledToShare { commingled := true, differentLots := true, holdsReceiptForCommingledLot := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary goods kept separate (P01): general rule
#guard (mustKeepSeparate {} == true)

-- receipt provides otherwise (P01): unless receipt provides otherwise
#guard (mustKeepSeparate {receiptProvidesOtherwise := true} == false)

-- fungible different lots (P02): may be commingled
#guard (mustKeepSeparate {goodsFungible := true, differentLots := true} == false)

-- non-fungible different lots (P01 P02): only fungible goods may be commingled
#guard (mustKeepSeparate {goodsFungible := false, differentLots := true} == true)

-- receipt otherwise and fungible (P01 P02): both exceptions
#guard (mustKeepSeparate {receiptProvidesOtherwise := true, goodsFungible := true, differentLots := true} == false)

-- commingled holder entitled (P03): owned in common
#guard (isEntitledToShare {goodsFungible := true, differentLots := true, commingled := true, holdsReceiptForCommingledLot := true} == true)

-- not commingled (P03): P03 requires commingling
#guard (isEntitledToShare {goodsFungible := true, differentLots := true, commingled := false, holdsReceiptForCommingledLot := true} == false)

-- non-fungible commingled (P03): P03 covers fungible goods
#guard (isEntitledToShare {goodsFungible := false, differentLots := true, commingled := true, holdsReceiptForCommingledLot := true} == false)

-- commingled, no receipt (P03): not a person entitled
#guard (isEntitledToShare {goodsFungible := true, differentLots := true, commingled := true} == false)

-- overissue holder entitled (P04): includes duly negotiated overissued holders
#guard (isEntitledToShare {goodsFungible := true, differentLots := true, commingled := true, massInsufficientDueToOverissue := true, holdsDulyNegotiatedOverissuedReceipt := true} == true)

-- overissue holder with regular receipt too (P03 P04): entitled either way
#guard (isEntitledToShare {goodsFungible := true, differentLots := true, commingled := true, massInsufficientDueToOverissue := true, holdsDulyNegotiatedOverissuedReceipt := true, holdsReceiptForCommingledLot := true} == true)

-- same lot not commingling of different lots (P03): P03 needs different lots commingled
#guard (isEntitledToShare {goodsFungible := true, differentLots := false, commingled := true, holdsReceiptForCommingledLot := true} == false)

-- defaults (P03): nothing commingled
#guard (isEntitledToShare {} == false)

end CaliforniaLaw.COM.S7207
