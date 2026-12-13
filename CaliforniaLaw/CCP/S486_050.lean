/-!
# Code of Civil Procedure § 486.050

Status: **passed**

## The law

Stats. 2008, Ch. 179, Sec. 35 (SB 1498, 2007-08 session). In force from 2009-01-01.

**P01** (a) Except as otherwise provided in Section 486.040, the temporary protective order may prohibit a transfer by the defendant of any of the defendant’s property in this state subject to the levy of the writ of attachment.

**P02** The temporary protective order shall describe the property in a manner adequate to permit the defendant to identify the property subject to the temporary protective order.

**P03** (b) Notwithstanding subdivision (a), if the property is farm products held for sale
or is inventory, the temporary protective order shall not prohibit the defendant from transferring the property in the ordinary course of business, but the temporary protective order may impose appropriate restrictions on the disposition of the proceeds from that type of transfer.
-/

/-!
## Choices made where the text is open

- "farm products held for sale or is inventory": I read "held for sale" as qualifying only farm products, and "inventory" as a separate kind of property. It could be read as qualifying both.
- The order "may" prohibit a transfer in P01. I return true to mean the order is allowed to prohibit it; whether a court should do so is left to the court.
- The restriction on disposing of proceeds in P03 ("appropriate restrictions") is a matter for the court and is not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- what §486.040 actually provides is folded into one flag, excludedBySection486040, which treats it as removing the power completely.
- the P02 duty to describe the property and the P03 power to restrict proceeds are not modeled. They don't change whether the transfer may be prohibited.
-/

namespace CaliforniaLaw.CCP.S486_050

/-- Facts about one item of the defendant's property and a temporary protective order (CCP 486.050). -/
structure Case where
  /-- The property is the defendant's property located in this state and subject to levy of the writ of attachment (P01). -/
  inStateSubjectToLevy : Bool := true
  /-- Section 486.040 provides otherwise for this property, so P01's power does not apply as written (P01 "Except as otherwise provided in Section 486.040"). -/
  excludedBySection486040 : Bool := false
  /-- The property is farm products held for sale (P03). -/
  isFarmProductsHeldForSale : Bool := false
  /-- The property is inventory (P03). -/
  isInventory : Bool := false
  /-- The proposed transfer is a transfer in the ordinary course of business (P03). -/
  transferInOrdinaryCourse : Bool := false
  deriving DecidableEq, Repr

/-- Whether the temporary protective order may prohibit the defendant from making this transfer of this property
(true = the order may prohibit it; false = it may not). Does NOT cover restrictions on disposing of proceeds,
or what the order must say to describe the property (P02). -/
/- "(a) Except as otherwise provided in Section 486.040, the temporary protective order may prohibit a
   transfer by the defendant of any of the defendant's property in this state subject to the levy of the
   writ of attachment."
   "(b) Notwithstanding subdivision (a), if the property is farm products held for sale or is inventory,
   the temporary protective order shall not prohibit the defendant from transferring the property in the
   ordinary course of business ..."
   "or" in (b) joins the two kinds of property; the ordinary-course condition applies to both. -/
def mayProhibitTransfer (c : Case) : Bool :=
  c.inStateSubjectToLevy && !c.excludedBySection486040 &&
    !((c.isFarmProductsHeldForSale || c.isInventory) && c.transferInOrdinaryCourse)

#guard mayProhibitTransfer {} = true
#guard mayProhibitTransfer { inStateSubjectToLevy := false } = false
#guard mayProhibitTransfer { excludedBySection486040 := true } = false
#guard mayProhibitTransfer { isInventory := true, transferInOrdinaryCourse := true } = false
#guard mayProhibitTransfer { isInventory := true, transferInOrdinaryCourse := false } = true
#guard mayProhibitTransfer { isFarmProductsHeldForSale := true, transferInOrdinaryCourse := true } = false
#guard mayProhibitTransfer { isFarmProductsHeldForSale := true } = true
#guard mayProhibitTransfer { transferInOrdinaryCourse := true } = true
#guard mayProhibitTransfer { isInventory := true, isFarmProductsHeldForSale := true, transferInOrdinaryCourse := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary property (P01): may prohibit transfer of property in state subject to levy
#guard (mayProhibitTransfer {} == true)

-- not subject to levy (P01): only property subject to levy in this state
#guard (mayProhibitTransfer {inStateSubjectToLevy := false} == false)

-- excluded by 486.040 (P01): except as provided in 486.040
#guard (mayProhibitTransfer {excludedBySection486040 := true} == false)

-- farm products, ordinary course (P03): shall not prohibit ordinary-course transfer
#guard (mayProhibitTransfer {isFarmProductsHeldForSale := true, transferInOrdinaryCourse := true} == false)

-- farm products, not ordinary course (P01 P03): only ordinary-course transfers protected
#guard (mayProhibitTransfer {isFarmProductsHeldForSale := true} == true)

-- inventory, ordinary course (P03): inventory exception
#guard (mayProhibitTransfer {isInventory := true, transferInOrdinaryCourse := true} == false)

-- inventory, not ordinary course (P01 P03): outside ordinary course
#guard (mayProhibitTransfer {isInventory := true, transferInOrdinaryCourse := false} == true)

-- other property, ordinary course (P01 P03): exception only for farm products or inventory
#guard (mayProhibitTransfer {transferInOrdinaryCourse := true} == true)

-- both farm and inventory, ordinary course (P03): exception applies
#guard (mayProhibitTransfer {isFarmProductsHeldForSale := true, isInventory := true, transferInOrdinaryCourse := true} == false)

-- inventory ordinary course, not in state (P01 P03): neither branch allows
#guard (mayProhibitTransfer {inStateSubjectToLevy := false, isInventory := true, transferInOrdinaryCourse := true} == false)

-- farm not ordinary, excluded (P01 P03): 486.040 exclusion
#guard (mayProhibitTransfer {excludedBySection486040 := true, isFarmProductsHeldForSale := true} == false)

-- not in state, ordinary course (P01): not property subject to levy in state
#guard (mayProhibitTransfer {inStateSubjectToLevy := false, transferInOrdinaryCourse := true} == false)

end CaliforniaLaw.CCP.S486_050
