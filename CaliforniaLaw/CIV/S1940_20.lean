/-!
# Civil Code § 1940.20

Status: **passed**

## The law

Stats. 2015, Ch. 602, Sec. 1 (AB 1448, 2015-16 session). In force from 2016-01-01.

**P01** (a) For purposes of this section, the following definitions shall apply:

**P02** (1) “Clothesline” includes a cord, rope, or wire from which laundered items may be hung to dry or air.

**P03** A balcony, railing, awning, or other part of a structure or building shall not qualify as a clothesline.

**P04** (2) “Drying rack” means an apparatus from which
laundered items may be hung to dry or air.

**P05** A balcony, railing, awning, or other part of a structure or building shall not qualify as a drying rack.

**P06** (3) “Private area” means an outdoor area or an area in the tenant’s premises enclosed by a wall or fence with access from a door of the premises.

**P07** (b) A tenant may utilize a clothesline or drying rack in the tenant’s private area if all of the following conditions are met:

**P08** (1) The clothesline or drying rack will not interfere with the maintenance of the rental property.

**P09** (2) The clothesline or drying rack will not create a health or safety hazard, block doorways, or interfere with walkways or utility service equipment.

**P10** (3) The tenant seeks the
landlord’s consent before affixing a clothesline to a building.

**P11** (4) Use of the clothesline or drying rack does not violate reasonable time or location restrictions imposed by the landlord.

**P12** (5) The tenant has received approval of the clothesline or drying rack, or the type of clothesline or drying rack, from the landlord.
-/

/-!
## Choices made where the text is open

- Condition (3) says the tenant "seeks" consent before affixing a clothesline; I read it as required only when a clothesline is affixed to a building, and as met by seeking (not receiving) consent. Is that right?
- Condition (5) requires landlord approval of the item or its type; I treat approval as always required, which makes it much stricter than (3). Is that intended?
- Whether a landlord's time or location restriction is "reasonable" is for a court; the header gives one yes/no field (violatesLandlordRestriction) and I trust it to mean a reasonable restriction was violated.
- The header does not say whether the "private area" is the tenant's own area for a balcony-type space; I rely on inPrivateArea as given.
- A drying rack affixed to a building without seeking consent: P10 names only a clothesline, but a function might apply it to both items.
-/

/-!
## Points a checker marked as unclear or missing

- P10 only requires that the tenant 'seeks' the landlord's consent before affixing a clothesline to a building, not that consent is granted. The code needs only consentSought, which matches. Drying racks and unaffixed clotheslines are exempt from P10, which also matches.
- P11 only counts 'reasonable' time or location restrictions. The single flag violatesLandlordRestriction expects the caller to decide whether the restriction is reasonable.
- false from tenantMayUse means only that the P07 permission does not apply. The section does not say use is forbidden otherwise.
-/

namespace CaliforniaLaw.CIV.S1940_20

/-- Which kind of item the tenant wants to use (P02, P04). -/
inductive Item where
  | clothesline
  | dryingRack
  deriving DecidableEq, Repr

/-- Facts about a tenant's proposed use of a clothesline or drying rack (CIV 1940.20). -/
structure Case where
  /-- Which item is proposed (P02, P04). -/
  item : Item := Item.clothesline
  /-- True if the "item" is only a balcony, railing, awning, or other part of a structure or building; such a thing is not a clothesline or drying rack at all (P03, P05). -/
  isPartOfStructure : Bool := false
  /-- True if the use would be in the tenant's private area: an outdoor area, or an area in the premises enclosed by a wall or fence with access from a door of the premises (P06, P07). -/
  inPrivateArea : Bool := true
  /-- True if it would interfere with maintenance of the rental property (P08). -/
  interferesWithMaintenance : Bool := false
  /-- True if it would create a health or safety hazard, block doorways, or interfere with walkways or utility service equipment (P09). -/
  createsHazardOrObstruction : Bool := false
  /-- True if a clothesline would be affixed to a building (P10). -/
  affixedToBuilding : Bool := false
  /-- True if the tenant sought the landlord's consent before affixing to a building (P10). -/
  consentSought : Bool := false
  /-- True if the use violates reasonable time or location restrictions imposed by the landlord (P11). -/
  violatesLandlordRestriction : Bool := false
  /-- True if the tenant has received the landlord's approval of the item or of its type (P12). -/
  landlordApproved : Bool := false
  deriving DecidableEq, Repr

/-- Condition (3): consent need only be sought when a clothesline is affixed to a building. -/
def consentConditionMet (c : Case) : Bool :=
  !(c.item == Item.clothesline && c.affixedToBuilding) || c.consentSought

/-- Whether the tenant may use the clothesline or drying rack under subdivision (b): true means all conditions are met. Does not cover remedies, other lease terms, or other laws. -/
/- "A tenant may utilize a clothesline or drying rack in the tenant's private area if all of the
   following conditions are met: (1) no interference with maintenance; (2) no health or safety hazard,
   blocked doorways, or interference with walkways or utility service equipment; (3) The tenant seeks the
   landlord's consent before affixing a clothesline to a building; (4) Use does not violate reasonable time
   or location restrictions imposed by the landlord; (5) The tenant has received approval ... from the landlord."
   "A balcony, railing, awning, or other part of a structure or building shall not qualify."
   Reading: all five conditions are required (so approval is always required); (3) is met unless a
   clothesline is affixed to a building without seeking consent. -/
def tenantMayUse (c : Case) : Bool :=
  !c.isPartOfStructure
  && c.inPrivateArea
  && !c.interferesWithMaintenance
  && !c.createsHazardOrObstruction
  && consentConditionMet c
  && !c.violatesLandlordRestriction
  && c.landlordApproved

#guard tenantMayUse { landlordApproved := true }
#guard !(tenantMayUse {})
#guard !(tenantMayUse { landlordApproved := true, isPartOfStructure := true })
#guard !(tenantMayUse { landlordApproved := true, inPrivateArea := false })
#guard !(tenantMayUse { landlordApproved := true, interferesWithMaintenance := true })
#guard !(tenantMayUse { landlordApproved := true, createsHazardOrObstruction := true })
#guard !(tenantMayUse { landlordApproved := true, affixedToBuilding := true })
#guard tenantMayUse { landlordApproved := true, affixedToBuilding := true, consentSought := true }
#guard tenantMayUse { landlordApproved := true, item := Item.dryingRack, affixedToBuilding := true }
#guard !(tenantMayUse { landlordApproved := true, violatesLandlordRestriction := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met, clothesline (P07 P08 P09 P10 P11 P12): private area, no interference, no hazard, not affixed, no restriction violated, approved
#guard (tenantMayUse {landlordApproved := true} == true)

-- no landlord approval (P07 P12): condition (5) approval missing
#guard (tenantMayUse {} == false)

-- not in private area (P06 P07): use only allowed in tenant's private area
#guard (tenantMayUse {inPrivateArea := false, landlordApproved := true} == false)

-- interferes with maintenance (P08): condition (1) fails
#guard (tenantMayUse {interferesWithMaintenance := true, landlordApproved := true} == false)

-- creates hazard (P09): condition (2) fails
#guard (tenantMayUse {createsHazardOrObstruction := true, landlordApproved := true} == false)

-- clothesline affixed without seeking consent (P10): condition (3) fails
#guard (tenantMayUse {affixedToBuilding := true, consentSought := false, landlordApproved := true} == false)

-- clothesline affixed after seeking consent (P10 P12): consent sought, all others met
#guard (tenantMayUse {affixedToBuilding := true, consentSought := true, landlordApproved := true} == true)

-- violates landlord time/location restriction (P11): condition (4) fails
#guard (tenantMayUse {violatesLandlordRestriction := true, landlordApproved := true} == false)

-- railing used as clothesline (P03 P07): part of structure is not a clothesline
#guard (tenantMayUse {isPartOfStructure := true, landlordApproved := true} == false)

-- railing used as drying rack (P05 P07): part of structure is not a drying rack
#guard (tenantMayUse {item := Item.dryingRack, isPartOfStructure := true, landlordApproved := true} == false)

-- drying rack all conditions met (P04 P07 P12): all conditions met
#guard (tenantMayUse {item := Item.dryingRack, landlordApproved := true} == true)

-- drying rack not approved (P12): approval missing
#guard (tenantMayUse {item := Item.dryingRack} == false)

-- drying rack outside private area (P07): not private area
#guard (tenantMayUse {item := Item.dryingRack, inPrivateArea := false, landlordApproved := true} == false)

-- drying rack with hazard (P09): condition (2) fails
#guard (tenantMayUse {item := Item.dryingRack, createsHazardOrObstruction := true, landlordApproved := true} == false)

-- affixed with consent but restriction violated (P10 P11): condition (4) fails
#guard (tenantMayUse {affixedToBuilding := true, consentSought := true, violatesLandlordRestriction := true, landlordApproved := true} == false)

end CaliforniaLaw.CIV.S1940_20
