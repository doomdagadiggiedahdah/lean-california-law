/-!
# Commercial Code § 2107

Status: **passed**

## The law

Stats. 1974, Ch. 997. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** (1) A contract for the sale of minerals or the like (including oil and gas) or a structure or its materials to be removed from realty is a contract for the sale of goods within this division if they are to be severed by the seller but until severance a purported present sale thereof which is not effective as a transfer of an interest in land is effective only as a contract to sell.

**P02** (2) A contract for the sale apart from the land of growing crops or other things attached to realty and capable of severance without material harm thereto but not described in subdivision (1) or of timber to be cut is a contract for the sale of goods within this division whether the subject matter is to be severed by the buyer or by the seller even though it forms part of the realty at the time of contracting, and the parties can by identification effect a present sale before severance.

**P03** (3) The provisions of this section are subject to
any third party rights provided by the law relating to realty records, and the contract for sale may be executed and recorded in the same manner as a document transferring an interest in land and shall then constitute notice to third parties of the buyer’s rights under the contract for sale.
-/

/-!
## Choices made where the text is open

- In P02 the phrase "capable of severance without material harm" could attach to crops and timber too, not only "other things attached". I followed the header: only other attached things need it.
- A mineral or structure to be severed by the buyer is treated as not a goods contract under this section (P01 requires the seller to sever; P02 excludes things described in P01). Confirm.
- P01 does not say "apart from the land"; I did not require it for minerals or structures.
- Minerals or a structure to be severed by the seller when soldApartFromLand is false: P01 has no "apart from the land" words, but a sale of the land with its minerals may not be a contract for things "to be removed from realty".
-/

/-!
## Points a checker marked as unclear or missing

- the material-harm condition is applied only to 'other things attached', not to growing crops; the sentence's grammar supports this reading.
- soldApartFromLand is ignored for minerals/structures; the subject is defined as 'to be removed from realty', so the code's choice is defensible.
- present-sale effects (P01 'only a contract to sell', P02 identification) and recording/third-party notice (P03) are not modeled.
-/

namespace CaliforniaLaw.COM.S2107

/-- What the contract is for (P01, P02). -/
inductive Subject where
  /-- Minerals or the like (including oil and gas), or a structure or its materials, to be removed from realty (P01). -/
  | mineralOrStructure
  /-- Growing crops (P02). -/
  | growingCrop
  /-- Other things attached to realty, not minerals, structures, crops or timber (P02). Only this kind is subject to the material-harm condition. -/
  | otherAttachedThing
  /-- Timber to be cut (P02). -/
  | timber
  /-- Anything else (e.g. the land itself). -/
  | other
  deriving DecidableEq, Repr

/-- Who severs the subject matter from the realty (P01, P02). -/
inductive Severer where
  | seller
  | buyer
  deriving DecidableEq, Repr

/-- A contract involving things attached to realty (P01-P02). -/
structure Case where
  /-- Kind of subject matter (P01, P02). -/
  subject : Subject := Subject.other
  /-- Who is to sever it (P01, P02). -/
  severedBy : Severer := Severer.seller
  /-- The thing is sold apart from the land. False if sold together with the land (for example a farm sold with its crops, or a woodlot with its timber) (P02). -/
  soldApartFromLand : Bool := true
  /-- The thing is capable of severance without material harm to the realty. Relevant only when subject is otherAttachedThing (P02). -/
  severableWithoutMaterialHarm : Bool := false
  deriving DecidableEq, Repr

/-- True if the contract is a contract for the sale of goods within this division (P01, P02): mineralOrStructure to be severed by the seller; or, sold apart from the land, a growingCrop or timber, or an otherAttachedThing that is severable without material harm, severed by either party. Does NOT cover effect against third parties or recording (P03), nor whether a present sale before severance has occurred. -/
/- P01: "A contract for the sale of minerals or the like (including oil and gas) or a structure or its materials to be removed from realty is a contract for the sale of goods within this division if they are to be severed by the seller..."
   P02: "A contract for the sale apart from the land of growing crops or other things attached to realty and capable of severance without material harm thereto but not described in subdivision (1) or of timber to be cut is a contract for the sale of goods within this division whether the subject matter is to be severed by the buyer or by the seller..."
   Reading: the material-harm condition attaches only to "other things attached"; crops and timber need only be sold apart from the land. A mineral or structure severed by the buyer is not covered by (1), and (2) excludes it, so false. -/
def isGoodsContract (c : Case) : Bool :=
  match c.subject with
  | Subject.mineralOrStructure => c.severedBy == Severer.seller
  | Subject.growingCrop => c.soldApartFromLand
  | Subject.timber => c.soldApartFromLand
  | Subject.otherAttachedThing => c.soldApartFromLand && c.severableWithoutMaterialHarm
  | Subject.other => false

#guard isGoodsContract { subject := Subject.mineralOrStructure } == true
#guard isGoodsContract { subject := Subject.mineralOrStructure, severedBy := Severer.buyer } == false
#guard isGoodsContract { subject := Subject.mineralOrStructure, soldApartFromLand := false } == true
#guard isGoodsContract { subject := Subject.growingCrop, severedBy := Severer.buyer } == true
#guard isGoodsContract { subject := Subject.growingCrop, soldApartFromLand := false } == false
#guard isGoodsContract { subject := Subject.timber, severedBy := Severer.buyer } == true
#guard isGoodsContract { subject := Subject.timber, soldApartFromLand := false } == false
#guard isGoodsContract { subject := Subject.otherAttachedThing, severableWithoutMaterialHarm := true } == true
#guard isGoodsContract { subject := Subject.otherAttachedThing } == false
#guard isGoodsContract { subject := Subject.otherAttachedThing, severableWithoutMaterialHarm := true, soldApartFromLand := false } == false
#guard isGoodsContract { subject := Subject.other, severableWithoutMaterialHarm := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- minerals severed by seller (P01): to be severed by the seller
#guard (isGoodsContract ({subject := Subject.mineralOrStructure, severedBy := Severer.seller} : Case) == true)

-- minerals severed by buyer (P01 P02): P01 needs seller severance; P02 excludes things in subdivision (1)
#guard (isGoodsContract ({subject := Subject.mineralOrStructure, severedBy := Severer.buyer} : Case) == false)

-- growing crop apart from land, buyer severs (P02): either party may sever
#guard (isGoodsContract ({subject := Subject.growingCrop, severedBy := Severer.buyer, soldApartFromLand := true} : Case) == true)

-- growing crop apart from land, seller severs (P02): either party may sever
#guard (isGoodsContract ({subject := Subject.growingCrop, severedBy := Severer.seller, soldApartFromLand := true} : Case) == true)

-- growing crop sold with land (P02): must be sale apart from the land
#guard (isGoodsContract ({subject := Subject.growingCrop, severedBy := Severer.buyer, soldApartFromLand := false} : Case) == false)

-- growing crop, material-harm flag false (P02): material-harm condition only for other attached things
#guard (isGoodsContract ({subject := Subject.growingCrop, severedBy := Severer.buyer, soldApartFromLand := true, severableWithoutMaterialHarm := false} : Case) == true)

-- timber apart from land, buyer cuts (P02): timber to be cut
#guard (isGoodsContract ({subject := Subject.timber, severedBy := Severer.buyer, soldApartFromLand := true} : Case) == true)

-- timber sold with land (P02): must be sale apart from the land
#guard (isGoodsContract ({subject := Subject.timber, severedBy := Severer.seller, soldApartFromLand := false} : Case) == false)

-- other attached thing severable without harm, buyer (P02): capable of severance without material harm
#guard (isGoodsContract ({subject := Subject.otherAttachedThing, severedBy := Severer.buyer, soldApartFromLand := true, severableWithoutMaterialHarm := true} : Case) == true)

-- other attached thing severable without harm, seller (P02): either party may sever
#guard (isGoodsContract ({subject := Subject.otherAttachedThing, severedBy := Severer.seller, soldApartFromLand := true, severableWithoutMaterialHarm := true} : Case) == true)

-- other attached thing with material harm (P02): not capable of severance without material harm
#guard (isGoodsContract ({subject := Subject.otherAttachedThing, severedBy := Severer.buyer, soldApartFromLand := true, severableWithoutMaterialHarm := false} : Case) == false)

-- other attached thing sold with land (P02): must be sale apart from the land
#guard (isGoodsContract ({subject := Subject.otherAttachedThing, severedBy := Severer.buyer, soldApartFromLand := false, severableWithoutMaterialHarm := true} : Case) == false)

-- the land itself (P01 P02): not covered by either subdivision
#guard (isGoodsContract ({subject := Subject.other, severedBy := Severer.seller, soldApartFromLand := true, severableWithoutMaterialHarm := true} : Case) == false)

end CaliforniaLaw.COM.S2107
