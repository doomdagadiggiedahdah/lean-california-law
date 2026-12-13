/-!
# Civil Code § 1676

Status: **passed**

## The law

Stats. 1977, Ch. 198. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** Except as provided in Section 1675, a provision in a contract to purchase and sell real property liquidating the damages to the seller if the buyer fails to complete the purchase of the property is valid if it satisfies the requirements of Section 1677 and the requirements of subdivision (b) of Section 1671.
-/

/-!
## Points a checker marked as unclear or missing

- P01 is a sufficient condition ('valid if'). false means 'not made valid by this section', not 'invalid'; the doc comment says so.
-/

namespace CaliforniaLaw.CIV.S1676

/-- Facts about a liquidated damages provision (CIV 1676). -/
structure Case where
  /-- The contract is one to purchase and sell real property (P01). -/
  isRealPropertyPurchaseContract : Bool := false
  /-- The provision liquidates damages to the seller if the buyer fails to complete the purchase (P01). -/
  liquidatesSellerDamagesForBuyerFailure : Bool := false
  /-- Section 1675 provides otherwise for this contract (the "except as provided in Section 1675" clause); decided under that section (P01). -/
  section1675Applies : Bool := false
  /-- The provision satisfies the requirements of Section 1677; decided under that section (P01). -/
  satisfiesSection1677 : Bool := false
  /-- The provision satisfies the requirements of subdivision (b) of Section 1671; decided under that section (P01). -/
  satisfiesSection1671b : Bool := false
  deriving DecidableEq, Repr

/-- True if the provision is valid under this section (P01). False means this section does not make it valid
(including when Section 1675 governs instead); it does not decide validity under Section 1675. -/
/- "Except as provided in Section 1675, a provision in a contract to purchase and sell real property
liquidating the damages to the seller if the buyer fails to complete the purchase of the property is valid
if it satisfies the requirements of Section 1677 and the requirements of subdivision (b) of Section 1671."
"Except" attaches to the whole rule; "and" joins both requirements (both needed). -/
def provisionValid (c : Case) : Bool :=
  !c.section1675Applies
    && c.isRealPropertyPurchaseContract
    && c.liquidatesSellerDamagesForBuyerFailure
    && c.satisfiesSection1677
    && c.satisfiesSection1671b

private def okCase : Case :=
  { isRealPropertyPurchaseContract := true
    liquidatesSellerDamagesForBuyerFailure := true
    satisfiesSection1677 := true
    satisfiesSection1671b := true }

#guard provisionValid okCase = true
#guard provisionValid { okCase with section1675Applies := true } = false
#guard provisionValid { okCase with satisfiesSection1677 := false } = false
#guard provisionValid { okCase with satisfiesSection1671b := false } = false
#guard provisionValid { okCase with isRealPropertyPurchaseContract := false } = false
#guard provisionValid { okCase with liquidatesSellerDamagesForBuyerFailure := false } = false
#guard provisionValid {} = false
#guard provisionValid { okCase with satisfiesSection1677 := false, satisfiesSection1671b := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all requirements met (P01): real property contract, seller's liquidated damages, 1677 and 1671(b) met, 1675 not applicable
#guard (provisionValid {isRealPropertyPurchaseContract := true, liquidatesSellerDamagesForBuyerFailure := true, satisfiesSection1677 := true, satisfiesSection1671b := true} == true)

-- 1675 applies (P01): except as provided in Section 1675
#guard (provisionValid {isRealPropertyPurchaseContract := true, liquidatesSellerDamagesForBuyerFailure := true, section1675Applies := true, satisfiesSection1677 := true, satisfiesSection1671b := true} == false)

-- fails 1677 (P01): must satisfy 1677
#guard (provisionValid {isRealPropertyPurchaseContract := true, liquidatesSellerDamagesForBuyerFailure := true, satisfiesSection1677 := false, satisfiesSection1671b := true} == false)

-- fails 1671(b) (P01): must satisfy 1671(b)
#guard (provisionValid {isRealPropertyPurchaseContract := true, liquidatesSellerDamagesForBuyerFailure := true, satisfiesSection1677 := true, satisfiesSection1671b := false} == false)

-- fails both 1677 and 1671(b) (P01): neither requirement met
#guard (provisionValid {isRealPropertyPurchaseContract := true, liquidatesSellerDamagesForBuyerFailure := true} == false)

-- not real property contract (P01): section only covers contracts to purchase and sell real property
#guard (provisionValid {isRealPropertyPurchaseContract := false, liquidatesSellerDamagesForBuyerFailure := true, satisfiesSection1677 := true, satisfiesSection1671b := true} == false)

-- not seller's liquidated damages (P01): section only covers provisions liquidating seller's damages for buyer failure
#guard (provisionValid {isRealPropertyPurchaseContract := true, liquidatesSellerDamagesForBuyerFailure := false, satisfiesSection1677 := true, satisfiesSection1671b := true} == false)

-- nothing (P01): no facts
#guard (provisionValid {} == false)

-- 1675 applies and fails 1677 (P01): 1675 governs and 1677 not met
#guard (provisionValid {isRealPropertyPurchaseContract := true, liquidatesSellerDamagesForBuyerFailure := true, section1675Applies := true, satisfiesSection1671b := true} == false)

-- only 1677 and 1671(b) (P01): not a real property contract provision of this kind
#guard (provisionValid {satisfiesSection1677 := true, satisfiesSection1671b := true} == false)

-- all met (decide) (P01): all requirements
#guard (decide (provisionValid {isRealPropertyPurchaseContract := true, liquidatesSellerDamagesForBuyerFailure := true, section1675Applies := false, satisfiesSection1677 := true, satisfiesSection1671b := true} = true))

-- 1675 flips result (P01): 1675 exception
#guard (provisionValid {isRealPropertyPurchaseContract := true, liquidatesSellerDamagesForBuyerFailure := true, satisfiesSection1677 := true, satisfiesSection1671b := true} != provisionValid {isRealPropertyPurchaseContract := true, liquidatesSellerDamagesForBuyerFailure := true, section1675Applies := true, satisfiesSection1677 := true, satisfiesSection1671b := true})

end CaliforniaLaw.CIV.S1676
