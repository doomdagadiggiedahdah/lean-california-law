/-!
# Civil Code § 1940.10

Status: **passed**

## The law

Stats. 2014, Ch. 584, Sec. 2 (AB 2561, 2013-14 session). In force from 2015-01-01.

**P01** (a) For the purposes of this section, the following definitions shall apply:

**P02** (1) “Private area” means an outdoor backyard area that is on the ground level of the rental unit.

**P03** (2) “Personal agriculture” means a use of land where an individual cultivates edible plant crops for personal use or donation.

**P04** (3) “Plant crop” means any crop in its raw or natural state, which comes from a plant that will bear edible fruits or vegetables.

**P05** It shall not include marijuana or any unlawful crops or substances.

**P06** (b) A landlord shall permit a tenant to participate in personal agriculture in portable containers approved by the landlord in the tenant’s private area if the following conditions are met:

**P07** (1) The tenant regularly removes any dead plant material and weeds, with the exception of straw, mulch, compost, and any other organic materials intended to encourage vegetation and retention of moisture in soil, unless the landlord and tenant have a preexisting or separate agreement regarding garden maintenance where the tenant is not responsible for removing or maintaining plant crop and weeds.

**P08** (2) The plant crop will not interfere with the maintenance of the rental property.

**P09** (3) The placement of the portable containers does not interfere with any tenant’s parking spot.

**P10** (4) The placement and location of the portable containers may be determined by the landlord.

**P11** The portable containers may not create a health and safety hazard, block doorways, or interfere with walkways or utility services or equipment.

**P12** (c) The cultivation of plant crops on the rental property other than that which is contained in portable containers shall be subject to approval from the landlord.

**P13** (d) A landlord may prohibit the use of synthetic chemical herbicides, pesticides, fungicides, rodenticides, insecticides, or
any other synthetic chemical product commonly used in the growing of plant crops.

**P14** (e) A landlord may require the tenant to enter into a written agreement regarding the payment of any excess water and waste collection bills arising from the tenant’s personal agriculture activities.

**P15** (f) Subject to the notice required by Section 1954, a landlord has a right to periodically inspect any area where the tenant is engaging in personal agriculture to ensure compliance with this section.

**P16** (g) This section shall only apply to residential real property that is improved with, or consisting of, a building containing not more than two units that are intended for human habitation.
-/

/-!
## Choices made where the text is open

- P06 "portable containers approved by the landlord": read as a condition, so the landlord must permit only if they approved the containers. This could make the duty circular (the landlord can withhold approval); a person should confirm that reading.
- P07: the "unless" is read as covering the whole duty to remove dead material and weeds (so the tenant meets it by regular removal or by a relieving agreement). The header has no fact for the straw, mulch and compost exception, so that is folded into "regularly removes".
- P11 follows a separate paragraph from the numbered conditions (1)-(4). I read it as an additional condition on the duty in P06, not as part of (4).
- P10 "may be determined by the landlord" is read as a condition that the tenant follows the landlord's placement, as the header does.
- P12: read as applying to any plant crop (edible and lawful) not in portable containers, anywhere on the rental property and whatever the purpose. The text doesn't limit it to the private area or to personal use. A person should confirm.
- P12 and the header: a portable-container case that fails P06 conditions is not "subject to approval" under P12. The text doesn't say what happens in that case.
- P16: "not more than two units" is read as habitableUnits ≤ 2, including 0. A case with 0 habitable units may be meaningless.
- P03 requires "an individual" to cultivate. The header has no fact for that, and I assumed the tenant is an individual.
- Header: no field says whether the tenant's own rental unit contains the area (P02 "the rental unit" vs "the tenant's"), or whether the crop is cultivated by the tenant. I assumed both.
- P10: "placement and location ... may be determined by the landlord" is listed as a condition but worded as a landlord power; unclear whether a tenant ignoring the landlord's placement loses the P06 duty (placementFollowsLandlordDetermination := false).
- P16 with habitableUnits = 0: "a building containing not more than two units that are intended for human habitation" — unclear whether a building with no habitable units is in scope.
- landlordApprovalRequired when P16 fails (3+ units or not residential): the function is described "given the section applies", so the expected result outside scope is not fixed by the words.
- landlordApprovalRequired when the crop is not an edible plant crop or is marijuana/unlawful: P12 speaks only of "plant crops", so it is unclear whether the function should say false (P12 silent) or something else.
-/

/-!
## Points a checker marked as unclear or missing

- habitableUnits := 0 is treated as within P16 ('not more than two units'). A building with no habitable units may not be 'residential real property' at all, but isResidentialProperty is a separate fact, and 0 <= 2 is a fair literal reading.
- P10 is a landlord power ('may be determined by the landlord'), not one of the tenant's conditions. The code treats placing containers against the landlord's determination as defeating the duty, and treats no determination as satisfied. That is a fair reading.
- P14 lets the landlord require a written agreement on excess water and waste collection bills. The facts cannot express that the landlord required one and the tenant refused to sign. Whether refusal lets the landlord deny permission could change landlordMustPermit.
- P13 (landlord may prohibit synthetic chemical products) and P15 (inspection right subject to Section 1954 notice) are not modeled. They are landlord powers, and the model cannot express a tenant breaking a P13 prohibition or refusing a P15 inspection, or what that does to the duty.
- P16 counts units in 'a building'. The single habitableUnits field cannot represent a property with several buildings (e.g., two duplexes on one lot).
-/

namespace CaliforniaLaw.CIV.S1940_10

/-- One tenant's proposed garden at a rental unit (Civil Code 1940.10). -/
structure Case where
  /-- P16: number of units in the building that are intended for human habitation. -/
  habitableUnits : Nat := 1
  /-- P16: the property is residential real property (improved with, or consisting of, a building). -/
  isResidentialProperty : Bool := true
  /-- P02: the area is an outdoor backyard area. -/
  areaIsOutdoorBackyard : Bool := true
  /-- P02: the area is on the ground level of the tenant's rental unit. -/
  areaIsGroundLevelOfRentalUnit : Bool := true
  /-- P03, P04: the crop is in its raw or natural state and comes from a plant that will bear edible fruits or vegetables. -/
  cropIsEdibleFruitOrVegetablePlant : Bool := true
  /-- P05: the crop is marijuana or any other unlawful crop or substance. -/
  cropIsMarijuanaOrUnlawful : Bool := false
  /-- P03: the tenant cultivates the crop for personal use or for donation (not for other purposes such as sale). -/
  forPersonalUseOrDonation : Bool := true
  /-- P06: the cultivation is in portable containers. False means it is in the ground or other non-portable setting (P12). -/
  inPortableContainers : Bool := true
  /-- P06: the landlord has approved the portable containers. -/
  containersApprovedByLandlord : Bool := false
  /-- P07: the tenant regularly removes dead plant material and weeds (straw, mulch, compost and similar soil-supporting organic materials excepted). -/
  tenantRegularlyRemovesDeadMaterialAndWeeds : Bool := false
  /-- P07: the landlord and tenant have a preexisting or separate agreement on garden maintenance under which the tenant is not responsible for removing or maintaining plant crop and weeds. -/
  separateMaintenanceAgreementRelievesTenant : Bool := false
  /-- P08: the plant crop will interfere with maintenance of the rental property. -/
  cropInterferesWithPropertyMaintenance : Bool := false
  /-- P09: the placement of the containers interferes with any tenant's parking spot. -/
  containersInterfereWithParking : Bool := false
  /-- P10: the containers are placed where the landlord determined (the landlord may determine placement and location). True if the landlord has not set a location, or the tenant follows it. -/
  placementFollowsLandlordDetermination : Bool := true
  /-- P11: the containers create a health and safety hazard. -/
  containersCreateHealthSafetyHazard : Bool := false
  /-- P11: the containers block doorways. -/
  containersBlockDoorways : Bool := false
  /-- P11: the containers interfere with walkways. -/
  containersInterfereWithWalkways : Bool := false
  /-- P11: the containers interfere with utility services or equipment. -/
  containersInterfereWithUtilities : Bool := false
  deriving DecidableEq, Repr

-- P16: "This section shall only apply to residential real property that is improved with,
-- or consisting of, a building containing not more than two units that are intended for
-- human habitation."
def sectionApplies (c : Case) : Bool :=
  c.isResidentialProperty && decide (c.habitableUnits ≤ 2)

-- P04 / P05: "'Plant crop' means any crop in its raw or natural state, which comes from a
-- plant that will bear edible fruits or vegetables. It shall not include marijuana or any
-- unlawful crops or substances."
def isPlantCrop (c : Case) : Bool :=
  c.cropIsEdibleFruitOrVegetablePlant && !c.cropIsMarijuanaOrUnlawful

-- P07: "The tenant regularly removes any dead plant material and weeds ... unless the
-- landlord and tenant have a preexisting or separate agreement regarding garden maintenance
-- where the tenant is not responsible ..." The "unless" is read as an alternative to the
-- whole removal duty: either the tenant removes regularly, or the agreement relieves them.
def maintenanceConditionMet (c : Case) : Bool :=
  c.tenantRegularlyRemovesDeadMaterialAndWeeds || c.separateMaintenanceAgreementRelievesTenant

-- P11: "The portable containers may not create a health and safety hazard, block doorways,
-- or interfere with walkways or utility services or equipment."
def containersSafe (c : Case) : Bool :=
  !c.containersCreateHealthSafetyHazard && !c.containersBlockDoorways
    && !c.containersInterfereWithWalkways && !c.containersInterfereWithUtilities

-- P02: "'Private area' means an outdoor backyard area that is on the ground level of the rental unit."
-- P03: "'Personal agriculture' means a use of land where an individual cultivates edible plant
-- crops for personal use or donation."
-- P06: "A landlord shall permit a tenant to participate in personal agriculture in portable
-- containers approved by the landlord in the tenant's private area if the following conditions
-- are met:" P07 maintenance; P08 "The plant crop will not interfere with the maintenance of the
-- rental property."; P09 "The placement of the portable containers does not interfere with any
-- tenant's parking spot."; P10 "The placement and location of the portable containers may be
-- determined by the landlord."; P11 as above.
-- Plainest reading: "approved by the landlord" is a requirement (containersApprovedByLandlord);
-- listed in the open points above.
def landlordMustPermit (c : Case) : Bool :=
  sectionApplies c
    && c.areaIsOutdoorBackyard && c.areaIsGroundLevelOfRentalUnit
    && isPlantCrop c && c.forPersonalUseOrDonation
    && c.inPortableContainers && c.containersApprovedByLandlord
    && maintenanceConditionMet c
    && !c.cropInterferesWithPropertyMaintenance
    && !c.containersInterfereWithParking
    && c.placementFollowsLandlordDetermination
    && containersSafe c

-- P12: "The cultivation of plant crops on the rental property other than that which is
-- contained in portable containers shall be subject to approval from the landlord."
-- Applies to any plant crop (P04/P05) not in portable containers, wherever on the property
-- and whatever the purpose (the text does not limit it to the private area or personal use).
def landlordApprovalRequired (c : Case) : Bool :=
  sectionApplies c && isPlantCrop c && !c.inPortableContainers

-- Tests
#guard landlordMustPermit { containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true } = true
#guard landlordMustPermit {} = false
#guard landlordMustPermit { containersApprovedByLandlord := true } = false
#guard landlordMustPermit { containersApprovedByLandlord := true, separateMaintenanceAgreementRelievesTenant := true } = true
#guard landlordMustPermit { containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true, habitableUnits := 2 } = true
#guard landlordMustPermit { containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true, habitableUnits := 3 } = false
#guard landlordMustPermit { containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true, habitableUnits := 0 } = true
#guard landlordMustPermit { containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true, containersBlockDoorways := true } = false
#guard landlordMustPermit { containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true, cropIsMarijuanaOrUnlawful := true } = false
#guard landlordMustPermit { containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true, containersInterfereWithParking := true } = false
#guard landlordApprovalRequired { inPortableContainers := false } = true
#guard landlordApprovalRequired {} = false
#guard landlordApprovalRequired { inPortableContainers := false, habitableUnits := 3 } = false
#guard landlordApprovalRequired { inPortableContainers := false, habitableUnits := 2 } = true
#guard landlordApprovalRequired { inPortableContainers := false, cropIsMarijuanaOrUnlawful := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met, 1 unit (P02 P03 P04 P06 P07 P16): every condition of (b) met and building has 1 unit (not more than two)
#guard (landlordMustPermit {containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true} == true)

-- exactly 2 units (P06 P16): not more than two units includes two
#guard (landlordMustPermit {habitableUnits := 2, containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true} == true)

-- 3 units (P16): section only applies to buildings with not more than two units
#guard (landlordMustPermit {habitableUnits := 3, containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true} == false)

-- not residential real property (P16): section only applies to residential real property
#guard (landlordMustPermit {isResidentialProperty := false, containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true} == false)

-- not a backyard area (P02 P06): private area must be an outdoor backyard area
#guard (landlordMustPermit {areaIsOutdoorBackyard := false, containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true} == false)

-- not ground level (P02 P06): private area must be on the ground level of the rental unit
#guard (landlordMustPermit {areaIsGroundLevelOfRentalUnit := false, containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true} == false)

-- not an edible plant crop (P03 P04 P06): personal agriculture means cultivating edible plant crops
#guard (landlordMustPermit {cropIsEdibleFruitOrVegetablePlant := false, containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true} == false)

-- marijuana (P05 P06): plant crop does not include marijuana or unlawful crops
#guard (landlordMustPermit {cropIsMarijuanaOrUnlawful := true, containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true} == false)

-- grown for sale (P03 P06): personal agriculture is for personal use or donation only
#guard (landlordMustPermit {forPersonalUseOrDonation := false, containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true} == false)

-- in the ground, not containers (P06 P12): duty to permit covers only portable containers
#guard (landlordMustPermit {inPortableContainers := false, containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true} == false)

-- containers not approved (P06): duty covers portable containers approved by the landlord
#guard (landlordMustPermit {containersApprovedByLandlord := false, tenantRegularlyRemovesDeadMaterialAndWeeds := true} == false)

-- tenant does not remove weeds, no agreement (P07): condition (1) fails
#guard (landlordMustPermit {containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := false} == false)

-- no weeding but agreement relieves tenant, 2 units (P07 P16): the unless-clause excuses removal; 2 units is within scope
#guard (landlordMustPermit {habitableUnits := 2, containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := false, separateMaintenanceAgreementRelievesTenant := true} == true)

-- interferes with maintenance (P08): condition (2) fails
#guard (landlordMustPermit {containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true, cropInterferesWithPropertyMaintenance := true} == false)

-- interferes with parking (P09): condition (3) fails
#guard (landlordMustPermit {containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true, containersInterfereWithParking := true} == false)

-- health and safety hazard (P11): containers may not create a health and safety hazard
#guard (landlordMustPermit {containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true, containersCreateHealthSafetyHazard := true} == false)

-- blocks doorway (P11): containers may not block doorways
#guard (landlordMustPermit {containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true, containersBlockDoorways := true} == false)

-- interferes with walkway (P11): containers may not interfere with walkways
#guard (landlordMustPermit {containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true, containersInterfereWithWalkways := true} == false)

-- interferes with utilities (P11): containers may not interfere with utility services or equipment
#guard (landlordMustPermit {containersApprovedByLandlord := true, tenantRegularlyRemovesDeadMaterialAndWeeds := true, containersInterfereWithUtilities := true} == false)

-- in-ground cultivation, 1 unit (P12 P16): cultivation other than in portable containers is subject to landlord approval
#guard (landlordApprovalRequired {inPortableContainers := false} == true)

-- in-ground cultivation, 2 units (P12 P16): 2 units is within scope; not in containers
#guard (landlordApprovalRequired {habitableUnits := 2, inPortableContainers := false} == true)

-- portable containers (P12): P12 excludes cultivation contained in portable containers
#guard (landlordApprovalRequired {inPortableContainers := true} == false)

-- in-ground, front yard, for sale (P12): P12 covers plant crops anywhere on the rental property, not only the private area or personal agriculture
#guard (landlordApprovalRequired {inPortableContainers := false, areaIsOutdoorBackyard := false, forPersonalUseOrDonation := false} == true)

end CaliforniaLaw.CIV.S1940_10
