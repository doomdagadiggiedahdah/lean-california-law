/-!
# Commercial Code § 2322

Status: **passed**

## The law

Stats. 1963, Ch. 819. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** (1) Unless otherwise agreed a term for delivery of goods “ex-ship” (which means from the carrying vessel) or in equivalent language is not restricted to a particular ship and requires delivery from a ship which has reached a place at the named port of destination where goods of the kind are usually discharged.

**P02** (2) Under such a term unless otherwise agreed

**P03** (a) The seller must discharge all liens arising out of the carriage and furnish the buyer with a direction which puts the carrier under a duty to deliver the goods; and

**P04** (b) The risk of loss does not pass to the buyer until the goods leave the ship’s tackle or are otherwise properly unloaded.
-/

/-!
## Choices made where the text is open

- riskPassedToBuyer when the parties agreed otherwise on risk: returns false (this section does not pass the risk). The risk could instead have passed by the agreement; the header gives no way to say when. Please confirm.
- sellerDutiesPerformed when agreed otherwise on duties: returns true (duties not required). Alternative reading is that the question is simply not governed by this section.
- shipQualifies: if a particular ship was agreed, delivery from a different ship fails; if none was agreed, any ship at a usual discharge place qualifies. The header flag deliveryFromDifferentShip is loosely worded; this reading uses it only when a particular ship was agreed.
- "Place ... where goods of the kind are usually discharged" and "properly unloaded" are fact questions for a court; modelled as given flags.
- Whether paragraph (2)(b) applies when the ship does not qualify under P01 is not stated; the rules are independent.
- What sellerDutiesPerformed returns when the parties agreed otherwise on the seller's duties (the agreement's content is unknown).
- What riskPassedToBuyer returns when the parties agreed otherwise on risk.
- Whether risk passes when goods leave the tackle but the ship did not qualify or the seller's duties were not performed ("does not pass until" states only a necessary condition).
-/

/-!
## Points a checker marked as unclear or missing

- P04 when the parties agreed otherwise on risk, riskPassedToBuyer returns false (this paragraph does not pass risk), though the agreement may itself pass risk; the doc says so.
- P01 'unless otherwise agreed' also governs the requirement that the ship reach the usual discharge place at the named port. There is no field for agreeing otherwise on that, so shipQualifies always requires shipAtUsualDischargePlace.
-/

namespace CaliforniaLaw.COM.S2322

/-- Where the goods are in unloading (P04). -/
inductive GoodsPosition where
  /-- Still on the ship, not past the ship's tackle. -/
  | onShip
  /-- Have left the ship's tackle. -/
  | leftTackle
  /-- Otherwise properly unloaded. -/
  | otherwiseProperlyUnloaded
  deriving DecidableEq, Repr

/-- Facts about an "ex-ship" delivery term (Commercial Code 2322). -/
structure Case where
  /-- The ship has reached a place at the named port of destination where goods of the kind are usually discharged (P01). -/
  shipAtUsualDischargePlace : Bool := false
  /-- The parties agreed delivery is restricted to a particular ship (P01). -/
  agreedParticularShip : Bool := false
  /-- The delivering ship is a different ship from some other ship the parties might have had in mind; true if delivery is made from a ship other than one the buyer expected (P01). -/
  deliveryFromDifferentShip : Bool := false
  /-- The seller has discharged all liens arising out of the carriage (P03). -/
  liensDischarged : Bool := false
  /-- The seller furnished the buyer a direction putting the carrier under a duty to deliver the goods (P03). -/
  directionFurnished : Bool := false
  /-- The parties agreed otherwise on the seller's duties (P03). -/
  agreedOtherwiseOnSellerDuties : Bool := false
  /-- Position of the goods (P04). -/
  goodsPosition : GoodsPosition := GoodsPosition.onShip
  /-- The parties agreed otherwise on when risk of loss passes (P04). -/
  agreedOtherwiseOnRisk : Bool := false
  deriving DecidableEq, Repr

/-- True if the delivery is from a ship that qualifies under this term: not restricted to a particular ship unless agreed, and the ship has reached a usual discharge place at the named port (P01). -/
-- P01: "Unless otherwise agreed a term for delivery of goods 'ex-ship' ... is not restricted to a
-- particular ship and requires delivery from a ship which has reached a place at the named port of
-- destination where goods of the kind are usually discharged."
-- If a particular ship was agreed, delivery must be from it; otherwise any ship will do.
def shipQualifies (c : Case) : Bool :=
  c.shipAtUsualDischargePlace && (!c.agreedParticularShip || !c.deliveryFromDifferentShip)

/-- True if the seller has performed the duties of paragraph (2)(a): liens discharged and direction furnished (P03). -/
-- P03: "The seller must discharge all liens arising out of the carriage and furnish the buyer with
-- a direction which puts the carrier under a duty to deliver the goods"
-- Both duties ("and") are required unless otherwise agreed.
def sellerDutiesPerformed (c : Case) : Bool :=
  c.agreedOtherwiseOnSellerDuties || (c.liensDischarged && c.directionFurnished)

/-- True if the risk of loss has passed to the buyer under paragraph (2)(b) (P04). -/
-- P04: "The risk of loss does not pass to the buyer until the goods leave the ship's tackle or are
-- otherwise properly unloaded."
-- If otherwise agreed, this paragraph does not pass the risk (see questions).
def riskPassedToBuyer (c : Case) : Bool :=
  !c.agreedOtherwiseOnRisk && c.goodsPosition != GoodsPosition.onShip

#guard shipQualifies ({ shipAtUsualDischargePlace := true } : Case) == true
#guard shipQualifies ({ shipAtUsualDischargePlace := true, deliveryFromDifferentShip := true } : Case) == true
#guard shipQualifies ({ shipAtUsualDischargePlace := true, agreedParticularShip := true, deliveryFromDifferentShip := true } : Case) == false
#guard shipQualifies ({ shipAtUsualDischargePlace := true, agreedParticularShip := true } : Case) == true
#guard shipQualifies ({} : Case) == false
#guard sellerDutiesPerformed ({ liensDischarged := true, directionFurnished := true } : Case) == true
#guard sellerDutiesPerformed ({ liensDischarged := true } : Case) == false
#guard sellerDutiesPerformed ({ directionFurnished := true } : Case) == false
#guard sellerDutiesPerformed ({ agreedOtherwiseOnSellerDuties := true } : Case) == true
#guard sellerDutiesPerformed ({} : Case) == false
#guard riskPassedToBuyer ({} : Case) == false
#guard riskPassedToBuyer ({ goodsPosition := GoodsPosition.leftTackle } : Case) == true
#guard riskPassedToBuyer ({ goodsPosition := GoodsPosition.otherwiseProperlyUnloaded } : Case) == true
#guard riskPassedToBuyer ({ goodsPosition := GoodsPosition.leftTackle, agreedOtherwiseOnRisk := true } : Case) == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ship at usual discharge place (P01): reached usual discharge place at named port
#guard (shipQualifies {shipAtUsualDischargePlace := true} == true)

-- ship not at discharge place (P01): must reach place where goods are usually discharged
#guard (shipQualifies {shipAtUsualDischargePlace := false} == false)

-- different ship, no agreement (P01): not restricted to a particular ship
#guard (shipQualifies {shipAtUsualDischargePlace := true, deliveryFromDifferentShip := true} == true)

-- different ship, agreed particular ship (P01): otherwise agreed restricting to a particular ship
#guard (shipQualifies {shipAtUsualDischargePlace := true, agreedParticularShip := true, deliveryFromDifferentShip := true} == false)

-- agreed particular ship and delivered from it (P01): delivered from the agreed ship at the discharge place
#guard (shipQualifies {shipAtUsualDischargePlace := true, agreedParticularShip := true, deliveryFromDifferentShip := false} == true)

-- different ship not at place (P01): discharge place not reached
#guard (shipQualifies {shipAtUsualDischargePlace := false, deliveryFromDifferentShip := true} == false)

-- liens and direction (P03): both duties performed
#guard (sellerDutiesPerformed {liensDischarged := true, directionFurnished := true} == true)

-- liens only (P03): direction not furnished
#guard (sellerDutiesPerformed {liensDischarged := true, directionFurnished := false} == false)

-- direction only (P03): liens not discharged
#guard (sellerDutiesPerformed {liensDischarged := false, directionFurnished := true} == false)

-- neither duty (P03): nothing done
#guard (sellerDutiesPerformed {} == false)

-- goods on ship (P04): risk does not pass until goods leave tackle
#guard (riskPassedToBuyer {shipAtUsualDischargePlace := true, liensDischarged := true, directionFurnished := true, goodsPosition := GoodsPosition.onShip} == false)

-- goods on ship, defaults (P04): goods still on ship
#guard (riskPassedToBuyer {} == false)

-- left tackle (P04): goods left ship's tackle
#guard (riskPassedToBuyer {shipAtUsualDischargePlace := true, liensDischarged := true, directionFurnished := true, goodsPosition := GoodsPosition.leftTackle} == true)

-- otherwise properly unloaded (P04): otherwise properly unloaded
#guard (riskPassedToBuyer {shipAtUsualDischargePlace := true, liensDischarged := true, directionFurnished := true, goodsPosition := GoodsPosition.otherwiseProperlyUnloaded} == true)

end CaliforniaLaw.COM.S2322
