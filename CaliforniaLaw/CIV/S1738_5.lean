/-!
# Civil Code § 1738.5

Status: **passed**

## The law

Stats. 1975, Ch. 953. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** Notwithstanding any custom, practice or usage of the trade to the contrary, whenever an artist delivers or causes to be delivered a work of fine art of the artist’s own creation to an art dealer in this state for the purpose of exhibition or sale, or both, on a commission, fee or other basis of compensation, the delivery to and acceptance of such work of fine art by the art dealer shall constitute a consignment, unless the delivery to the art dealer is pursuant to an outright sale for which the artist receives or has received full compensation for the work of fine art upon delivery.
-/

/-!
## Choices made where the text is open

- Is a compensation basis a required element (modelled) or does a delivery with no compensation arrangement still count?
- The "unless" exception: does it need both an outright sale and full payment on delivery (modelled via one fact), or does an outright sale alone with partial payment still leave a consignment?
-/

/-!
## Points a checker marked as unclear or missing

- 'outright sale' and 'full compensation upon delivery' are one Bool, so an outright sale with only partial payment cannot be expressed separately. It must be encoded as false, which correctly gives a consignment.
-/

namespace CaliforniaLaw.CIV.S1738_5

/-- Facts about a delivery of art to a dealer (CIV 1738.5). -/
structure Case where
  /-- The work is a work of fine art (P01). -/
  isFineArt : Bool := false
  /-- The work is of the artist's own creation (P01). -/
  ownCreation : Bool := false
  /-- The artist delivered it, or caused it to be delivered (P01). -/
  deliveredByArtist : Bool := false
  /-- The recipient is an art dealer in this state (P01). -/
  dealerInState : Bool := false
  /-- The purpose of delivery is exhibition or sale, or both (P01). -/
  purposeExhibitOrSale : Bool := false
  /-- Compensation is on a commission, fee or other basis (P01). -/
  compensationBasis : Bool := false
  /-- The art dealer accepted the work (P01). -/
  dealerAccepted : Bool := false
  /-- The delivery is under an outright sale for which the artist has received full compensation upon delivery (P01). -/
  outrightSaleFullyPaid : Bool := false
  /-- A contrary custom, practice or usage of the trade exists (P01; it is irrelevant). -/
  contraryTradeCustom : Bool := false
  deriving DecidableEq, Repr

/-- Whether the delivery and acceptance constitute a consignment (P01). Does NOT cover the further rights and duties of consignments. -/
/- P01: "Notwithstanding any custom, practice or usage of the trade to the contrary, whenever an
   artist delivers or causes to be delivered a work of fine art of the artist's own creation to an
   art dealer in this state for the purpose of exhibition or sale, or both, on a commission, fee or
   other basis of compensation, the delivery to and acceptance of such work of fine art by the art
   dealer shall constitute a consignment, unless the delivery to the art dealer is pursuant to an
   outright sale for which the artist receives or has received full compensation ... upon delivery."
   contraryTradeCustom is deliberately ignored ("Notwithstanding"). -/
def is_consignment (c : Case) : Bool :=
  c.isFineArt && c.ownCreation && c.deliveredByArtist && c.dealerInState
    && c.purposeExhibitOrSale && c.compensationBasis && c.dealerAccepted
    && !c.outrightSaleFullyPaid

private def base : Case :=
  { isFineArt := true, ownCreation := true, deliveredByArtist := true, dealerInState := true,
    purposeExhibitOrSale := true, compensationBasis := true, dealerAccepted := true }

#guard is_consignment base = true
#guard is_consignment { base with contraryTradeCustom := true } = true
#guard is_consignment { base with outrightSaleFullyPaid := true } = false
#guard is_consignment { base with isFineArt := false } = false
#guard is_consignment { base with ownCreation := false } = false
#guard is_consignment { base with deliveredByArtist := false } = false
#guard is_consignment { base with dealerInState := false } = false
#guard is_consignment { base with purposeExhibitOrSale := false } = false
#guard is_consignment { base with compensationBasis := false } = false
#guard is_consignment { base with dealerAccepted := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements met (P01): delivery and acceptance constitute a consignment
#guard (is_consignment {isFineArt := true, ownCreation := true, deliveredByArtist := true, dealerInState := true, purposeExhibitOrSale := true, compensationBasis := true, dealerAccepted := true} == true)

-- contrary trade custom irrelevant (P01): notwithstanding any custom, practice or usage of the trade
#guard (is_consignment {isFineArt := true, ownCreation := true, deliveredByArtist := true, dealerInState := true, purposeExhibitOrSale := true, compensationBasis := true, dealerAccepted := true, contraryTradeCustom := true} == true)

-- outright sale fully paid (P01): unless exception
#guard (is_consignment {isFineArt := true, ownCreation := true, deliveredByArtist := true, dealerInState := true, purposeExhibitOrSale := true, compensationBasis := true, dealerAccepted := true, outrightSaleFullyPaid := true} == false)

-- outright sale with contrary custom (P01): exception still applies
#guard (is_consignment {isFineArt := true, ownCreation := true, deliveredByArtist := true, dealerInState := true, purposeExhibitOrSale := true, compensationBasis := true, dealerAccepted := true, outrightSaleFullyPaid := true, contraryTradeCustom := true} == false)

-- not fine art (P01): must be a work of fine art
#guard (is_consignment {isFineArt := false, ownCreation := true, deliveredByArtist := true, dealerInState := true, purposeExhibitOrSale := true, compensationBasis := true, dealerAccepted := true} == false)

-- not own creation (P01): must be of the artist's own creation
#guard (is_consignment {isFineArt := true, ownCreation := false, deliveredByArtist := true, dealerInState := true, purposeExhibitOrSale := true, compensationBasis := true, dealerAccepted := true} == false)

-- not delivered by artist (P01): artist must deliver or cause delivery
#guard (is_consignment {isFineArt := true, ownCreation := true, deliveredByArtist := false, dealerInState := true, purposeExhibitOrSale := true, compensationBasis := true, dealerAccepted := true} == false)

-- dealer out of state (P01): art dealer in this state
#guard (is_consignment {isFineArt := true, ownCreation := true, deliveredByArtist := true, dealerInState := false, purposeExhibitOrSale := true, compensationBasis := true, dealerAccepted := true} == false)

-- other purpose (P01): purpose must be exhibition or sale
#guard (is_consignment {isFineArt := true, ownCreation := true, deliveredByArtist := true, dealerInState := true, purposeExhibitOrSale := false, compensationBasis := true, dealerAccepted := true} == false)

-- no compensation basis (P01): on a commission, fee or other basis of compensation
#guard (is_consignment {isFineArt := true, ownCreation := true, deliveredByArtist := true, dealerInState := true, purposeExhibitOrSale := true, compensationBasis := false, dealerAccepted := true} == false)

-- not accepted (P01): delivery to and acceptance constitute the consignment
#guard (is_consignment {isFineArt := true, ownCreation := true, deliveredByArtist := true, dealerInState := true, purposeExhibitOrSale := true, compensationBasis := true, dealerAccepted := false} == false)

-- nothing (P01): no elements
#guard (is_consignment {} == false)

end CaliforniaLaw.CIV.S1738_5
