/-!
# Business and Professions Code § 17550.1

Status: **passed**

## The law

Stats. 2006, Ch. 628, Sec. 1 (SB 263, 2005-06 session). In force from 2007-01-01.

**P01** (a) “Seller of travel” means a person who sells, provides, furnishes, contracts for, arranges, or advertises that he or she can or may arrange, or has arranged, wholesale or retail , either of the following:

**P02** (1) Air or sea transportation either separately or in conjunction with other travel services.

**P03** (2) Land or water vessel transportation, other than sea carriage, either separately or in conjunction with other
travel services if the total charge to the passenger exceeds three hundred dollars ($300).

**P04** (b) Seller of travel does not include any of the following:

**P05** (1) An air carrier.
(2) An ocean carrier.

**P06** (3) A hotel, motel, or similar lodging establishment where in the course of selling, providing, furnishing, contracting for, or arranging transient lodging accommodations and related services for its registered guests, it also arranges for transportation and does not directly or indirectly receive any money or other valuable consideration for arranging or providing that transportation.

**P07** (4) A person or organization certified under Part 5 (commencing with Section 12140) of Division 2 of the Insurance
Code, except such a person or organization shall comply with the registration and fee provisions of Sections 17550.20 and 17550.21 for each location at which air or sea transportation is sold either separately or in conjunction with other travel services.

**P08** (5) A motor or rail carrier or water vessel operator holding the required permit, license, or other authority to operate from a state, federal, or other governmental entity.

**P09** (c) Notwithstanding any other provision of law, a reference in this article or Article 2.7 (commencing with Section 17550.35) to air or sea transportation or to an air or sea carrier, includes land or water vessel transportation, as described in subdivision (a), and a motor carrier or water vessel operator.
-/

/-!
## Choices made where the text is open

- P07: an insurance-certified person is excluded "except" it must comply with registration and fee provisions for each location selling air or sea transportation. Read as: still not a "seller of travel" under this definition, but with registration duties elsewhere. Another reading is that for air/sea sales the person is treated as a seller. A person must decide.
- The $300 threshold in (a)(2) is read as applying only to land/water vessel transportation, not to (a)(1) air or sea.
- "Exceeds $300" is read as strictly more than 30000 cents.
- (b)(5) motor or rail carrier / vessel operator is excluded only when it holds the required authority; the exclusion is not limited to the transportation it itself carries.
- The exclusions are read as removing the person from the definition for all transportation, including air/sea sold by, say, a rail carrier. A court might limit them to the carrier's own services.
- Header may be missing a fact: whether the carrier exclusions in (b)(1), (b)(2) and (b)(5) apply only when the carrier sells its own transportation.
-/

/-!
## Points a checker marked as unclear or missing

- The P07 duty of insurance-certified persons to register and pay fees for each location selling air or sea transport is outside the Bool result. So is the P09 reference extension.
-/

namespace CaliforniaLaw.BPC.S17550_1

/-- One person and what it does in travel (BPC 17550.1). -/
structure Case where
  /-- The person sells, provides, furnishes, contracts for, arranges, or advertises that it can or may arrange, or has arranged, the transportation, wholesale or retail (P01). -/
  doesSellingOrArranging : Bool := false
  /-- The transportation involved is air or sea transportation, separately or with other travel services (P02). -/
  airOrSeaTransportation : Bool := false
  /-- The transportation involved is land or water vessel transportation other than sea carriage, separately or with other travel services (P03). -/
  landOrWaterVesselTransportation : Bool := false
  /-- Total charge to the passenger, in cents, for everything sold to the passenger together with the land or water vessel transportation, including other travel services such as lodging and meals sold in conjunction with it (P03). Not just the transport-only price. -/
  totalChargeCents : Nat := 0
  /-- The person is an air carrier (P05). -/
  isAirCarrier : Bool := false
  /-- The person is an ocean carrier (P05). -/
  isOceanCarrier : Bool := false
  /-- The person is a hotel, motel, or similar lodging establishment arranging transportation in the course of arranging transient lodging and related services for its registered guests (P06). -/
  isLodgingArrangingForRegisteredGuests : Bool := false
  /-- The lodging establishment directly or indirectly receives money or other valuable consideration for arranging or providing that transportation (P06). -/
  lodgingReceivesConsiderationForTransport : Bool := false
  /-- The person or organization is certified under Part 5 (Section 12140 ff) of Division 2 of the Insurance Code (P07). -/
  certifiedUnderInsuranceCodePart5 : Bool := false
  /-- The person is a motor or rail carrier or water vessel operator (P08). -/
  isMotorRailCarrierOrVesselOperator : Bool := false
  /-- That carrier or operator holds the required permit, license, or other authority from a state, federal, or other governmental entity (P08). -/
  holdsRequiredAuthority : Bool := false
  deriving DecidableEq, Repr

/-- True if the person is a "seller of travel" under subdivisions (a) and (b): it does the selling/arranging of covered transportation and is not within any (b) exclusion. Does NOT cover registration or fee duties (including those of insurance-certified persons), or subdivision (c)'s extension of references in other articles. -/
-- (a): "'Seller of travel' means a person who sells, provides, furnishes, contracts for, arranges, or
-- advertises that he or she can or may arrange, or has arranged, wholesale or retail, either of the
-- following: (1) Air or sea transportation either separately or in conjunction with other travel
-- services. (2) Land or water vessel transportation, other than sea carriage, either separately or
-- in conjunction with other travel services if the total charge to the passenger exceeds three
-- hundred dollars ($300)."
-- Reading: the $300 condition attaches only to (2). "Exceeds" means strictly more than 30000 cents.
-- (b): "Seller of travel does not include any of the following: (1) An air carrier. (2) An ocean
-- carrier. (3) A hotel, motel, or similar lodging establishment where ... it also arranges for
-- transportation and does not directly or indirectly receive any money or other valuable
-- consideration ... (4) A person or organization certified under Part 5 ... except such a person or
-- organization shall comply with the registration and fee provisions ... (5) A motor or rail carrier
-- or water vessel operator holding the required permit, license, or other authority ..."
-- Reading: the (4) "except" adds registration duties and does not undo the exclusion from the
-- definition; the (3) hotel is excluded only if it receives no consideration; the (5) carrier is
-- excluded only if it holds the authority.
def isSellerOfTravel (c : Case) : Bool :=
  let covered := c.airOrSeaTransportation
    || (c.landOrWaterVesselTransportation && decide (c.totalChargeCents > 30000))
  let excluded := c.isAirCarrier || c.isOceanCarrier
    || (c.isLodgingArrangingForRegisteredGuests && !c.lodgingReceivesConsiderationForTransport)
    || c.certifiedUnderInsuranceCodePart5
    || (c.isMotorRailCarrierOrVesselOperator && c.holdsRequiredAuthority)
  c.doesSellingOrArranging && covered && !excluded

#guard isSellerOfTravel {} = false
#guard isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true } = true
#guard isSellerOfTravel { airOrSeaTransportation := true } = false
-- $300 boundary for land/water vessel
#guard isSellerOfTravel { doesSellingOrArranging := true, landOrWaterVesselTransportation := true,totalChargeCents := 30000 } = false
#guard isSellerOfTravel { doesSellingOrArranging := true, landOrWaterVesselTransportation := true,totalChargeCents := 30001 } = true
#guard isSellerOfTravel { doesSellingOrArranging := true, landOrWaterVesselTransportation := true,totalChargeCents := 29999 } = false
-- $300 limit does not apply to air/sea
#guard isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true,totalChargeCents := 100 } = true
-- exclusions
#guard isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true,isAirCarrier := true } = false
#guard isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true,isOceanCarrier := true } = false
#guard isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true,isLodgingArrangingForRegisteredGuests := true } = false
#guard isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true,isLodgingArrangingForRegisteredGuests := true, lodgingReceivesConsiderationForTransport := true } = true
#guard isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true,certifiedUnderInsuranceCodePart5 := true } = false
#guard isSellerOfTravel { doesSellingOrArranging := true, landOrWaterVesselTransportation := true,totalChargeCents := 50000, isMotorRailCarrierOrVesselOperator := true } = true
#guard isSellerOfTravel { doesSellingOrArranging := true, landOrWaterVesselTransportation := true,totalChargeCents := 50000, isMotorRailCarrierOrVesselOperator := true,holdsRequiredAuthority := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- arranges air travel (P01 P02): air transportation, no threshold
#guard (isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true } == true)

-- air travel, small charge (P02): the $300 threshold applies only to land/water vessel
#guard (isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true, totalChargeCents := 10000 } == true)

-- no selling or arranging (P01): must sell, arrange, etc.
#guard (isSellerOfTravel { doesSellingOrArranging := false, airOrSeaTransportation := true } == false)

-- arranges no transportation (P01): neither air/sea nor land/water vessel
#guard (isSellerOfTravel { doesSellingOrArranging := true, totalChargeCents := 100000 } == false)

-- land transport exactly $300 (P03): must exceed $300
#guard (isSellerOfTravel { doesSellingOrArranging := true, landOrWaterVesselTransportation := true, totalChargeCents := 30000 } == false)

-- land transport $300.01 (P03): exceeds $300
#guard (isSellerOfTravel { doesSellingOrArranging := true, landOrWaterVesselTransportation := true, totalChargeCents := 30001 } == true)

-- land transport $299.99 (P03): below threshold
#guard (isSellerOfTravel { doesSellingOrArranging := true, landOrWaterVesselTransportation := true, totalChargeCents := 29999 } == false)

-- land transport $500 (P03): over $300
#guard (isSellerOfTravel { doesSellingOrArranging := true, landOrWaterVesselTransportation := true, totalChargeCents := 50000 } == true)

-- air carrier (P05): air carrier excluded
#guard (isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true, isAirCarrier := true } == false)

-- ocean carrier (P05): ocean carrier excluded
#guard (isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true, isOceanCarrier := true } == false)

-- hotel arranging for guests, no consideration (P06): lodging exclusion
#guard (isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true, isLodgingArrangingForRegisteredGuests := true, lodgingReceivesConsiderationForTransport := false } == false)

-- hotel paid for arranging transport (P06): exclusion requires no consideration
#guard (isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true, isLodgingArrangingForRegisteredGuests := true, lodgingReceivesConsiderationForTransport := true } == true)

-- insurance-certified organization (P07): excluded from definition (registration duty separate)
#guard (isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true, certifiedUnderInsuranceCodePart5 := true } == false)

-- licensed motor carrier (P08): carrier holding required authority excluded
#guard (isSellerOfTravel { doesSellingOrArranging := true, landOrWaterVesselTransportation := true, totalChargeCents := 50000, isMotorRailCarrierOrVesselOperator := true, holdsRequiredAuthority := true } == false)

-- unlicensed motor carrier (P03 P08): exclusion requires required authority
#guard (isSellerOfTravel { doesSellingOrArranging := true, landOrWaterVesselTransportation := true, totalChargeCents := 50000, isMotorRailCarrierOrVesselOperator := true, holdsRequiredAuthority := false } == true)

-- authority but not a carrier (P08): exclusion only for motor/rail carrier or vessel operator
#guard (isSellerOfTravel { doesSellingOrArranging := true, landOrWaterVesselTransportation := true, totalChargeCents := 50000, holdsRequiredAuthority := true } == true)

-- air plus cheap land (P02 P03): air transportation alone qualifies
#guard (isSellerOfTravel { doesSellingOrArranging := true, airOrSeaTransportation := true, landOrWaterVesselTransportation := true, totalChargeCents := 10000 } == true)

end CaliforniaLaw.BPC.S17550_1
