/-!
# Commercial Code § 7507

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** If a person negotiates or delivers a document of title for value, otherwise than as a mere intermediary under Section 7508, unless otherwise agreed, the transferor, in addition to any warranty made in selling or leasing the goods, warrants to its immediate purchaser only that:

**P02** (1) the document is genuine;

**P03** (2) the transferor does not have knowledge of any fact that would impair the document’s validity or worth; and

**P04** (3) the negotiation or delivery is rightful and fully effective with respect to the title to the document and the goods it represents.
-/

/-!
## Choices made where the text is open

- P01: "unless otherwise agreed" is one flag; a partial agreement displacing only some of the three warranties is not modelled (any agreement removes all three).
- P03: "knowledge" is taken as actual knowledge, as in the header fact; what counts as knowledge is for a court.
- P01: the section does not say who may sue or what remedy follows; not modelled.
-/

/-!
## Points a checker marked as unclear or missing

- P03 warrants only that the transferor lacks knowledge of an impairing fact. The code turns this into one Bool, transferorKnowsImpairingFact, which is a fair reading.
-/

namespace CaliforniaLaw.COM.S7507

/-- Facts about a negotiation or delivery of a document of title (P01-P04). -/
structure Case where
  /-- The person negotiates or delivers a document of title (P01). -/
  negotiatesOrDelivers : Bool := true
  /-- It is done for value (P01). -/
  forValue : Bool := true
  /-- The person acts as a mere intermediary under Section 7508 (P01). -/
  mereIntermediary : Bool := false
  /-- The parties otherwise agreed to displace these warranties (P01). -/
  agreedOtherwise : Bool := false
  /-- The other party is the transferor's immediate purchaser (P01). -/
  isImmediatePurchaser : Bool := true
  /-- The document is genuine (P02). -/
  documentGenuine : Bool := true
  /-- The transferor has knowledge of a fact that would impair the document's validity or worth (P03). -/
  transferorKnowsImpairingFact : Bool := false
  /-- The negotiation or delivery is rightful and fully effective with respect to title to the document and the goods (P04). -/
  rightfulAndFullyEffective : Bool := true
  deriving DecidableEq, Repr

/-- Whether the transferor gives these three warranties to this party (P01). Does not cover warranties made in selling or leasing the goods. -/
/- P01: "If a person negotiates or delivers a document of title for value, otherwise than as a mere intermediary under
   Section 7508, unless otherwise agreed, the transferor, in addition to any warranty made in selling or leasing the
   goods, warrants to its immediate purchaser only that:" All conditions must hold. -/
def warrantiesGiven (c : Case) : Bool :=
  c.negotiatesOrDelivers && c.forValue && !c.mereIntermediary && !c.agreedOtherwise && c.isImmediatePurchaser

/-- Whether any of the three warranties given is untrue (breached) (P02-P04). Is false when no warranty is given. Does not cover remedies. -/
/- P02: "(1) the document is genuine;"
   P03: "(2) the transferor does not have knowledge of any fact that would impair the document's validity or worth; and"
   P04: "(3) the negotiation or delivery is rightful and fully effective with respect to the title to the document and the goods it represents."
   All three are warranted ("and"), so any one untrue is a breach. -/
def warrantyBreached (c : Case) : Bool :=
  warrantiesGiven c && (!c.documentGenuine || c.transferorKnowsImpairingFact || !c.rightfulAndFullyEffective)

#guard warrantiesGiven {} == true
#guard warrantiesGiven { forValue := false } == false
#guard warrantiesGiven { mereIntermediary := true } == false
#guard warrantiesGiven { agreedOtherwise := true } == false
#guard warrantiesGiven { isImmediatePurchaser := false } == false
#guard warrantyBreached {} == false
#guard warrantyBreached { documentGenuine := false } == true
#guard warrantyBreached { transferorKnowsImpairingFact := true } == true
#guard warrantyBreached { rightfulAndFullyEffective := false } == true
#guard warrantyBreached { documentGenuine := false, agreedOtherwise := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary negotiation for value (P01): all conditions met
#guard (warrantiesGiven {} == true)

-- not for value (P01): must be for value
#guard (warrantiesGiven {forValue := false} == false)

-- mere intermediary (P01): otherwise than as mere intermediary
#guard (warrantiesGiven {mereIntermediary := true} == false)

-- agreed otherwise (P01): unless otherwise agreed
#guard (warrantiesGiven {agreedOtherwise := true} == false)

-- not immediate purchaser (P01): immediate purchaser only
#guard (warrantiesGiven {isImmediatePurchaser := false} == false)

-- no negotiation or delivery (P01): no transfer
#guard (warrantiesGiven {negotiatesOrDelivers := false} == false)

-- no breach when all true (P02 P03 P04): all warranties true
#guard (warrantyBreached {} == false)

-- document not genuine (P02): breach of (1)
#guard (warrantyBreached {documentGenuine := false} == true)

-- transferor knows impairing fact (P03): breach of (2)
#guard (warrantyBreached {transferorKnowsImpairingFact := true} == true)

-- not rightful (P04): breach of (3)
#guard (warrantyBreached {rightfulAndFullyEffective := false} == true)

-- forged but intermediary (P01 P02): no warranty given
#guard (warrantyBreached {mereIntermediary := true, documentGenuine := false} == false)

-- forged, remote purchaser (P01 P02): no warranty to remote purchaser
#guard (warrantyBreached {isImmediatePurchaser := false, documentGenuine := false} == false)

-- knows fact, agreed otherwise (P01 P03): warranties displaced
#guard (warrantyBreached {agreedOtherwise := true, transferorKnowsImpairingFact := true} == false)

-- not rightful, not for value (P01 P04): no warranty given
#guard (warrantyBreached {forValue := false, rightfulAndFullyEffective := false} == false)

-- all three broken (P02 P03 P04): breach
#guard (warrantyBreached {documentGenuine := false, transferorKnowsImpairingFact := true, rightfulAndFullyEffective := false} == true)

end CaliforniaLaw.COM.S7507
