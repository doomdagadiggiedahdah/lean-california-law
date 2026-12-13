/-!
# Vehicle Code § 23302

Status: **passed**

## The law

Stats. 2022, Ch. 969, Sec. 3 (AB 2594, 2021-22 session). In force from 2023-01-01.

**P01** (a) (1) It is unlawful for a driver to fail to pay tolls or other charges on any vehicular crossing or toll highway.

**P02** Except as otherwise provided in subdivision (b), (c), or (d), it is prima facie evidence of a violation of this section for a person to drive a vehicle onto any vehicular crossing or toll highway without either lawful money of the United States in the driver’s immediate possession in an amount sufficient to pay the prescribed tolls or other charges due from that driver or a transponder or other electronic toll payment device associated with a valid Automatic Vehicle Identification account with a balance sufficient to pay those tolls.

**P03** (2) Except as specified in paragraph (3), if a transponder or other electronic toll payment
device is used to pay tolls or other charges due, the device shall be located in or on the vehicle in a location so as to be visible for the purpose of enforcement at all times when the vehicle is located on the vehicular crossing or toll highway.

**P04** If required by the operator of a vehicular crossing or toll highway, this requirement applies even if the operator offers free travel or nontoll accounts to certain classes of users.

**P05** (3) If a motorcyclist uses a transponder or other electronic toll payment device to lawfully enter a vehicle crossing or toll highway, the motorcyclist shall use any one of the following methods as long as the transponder or device is able to be read by the toll operator’s detection equipment:

**P06** (A) Place the transponder or other electronic toll payment device in the motorcyclist’s pocket.

**P07** (B) Place the transponder or other electronic toll payment device inside a cycle net that drapes over the gas tank of the motorcycle.

**P08** (C) Mount the transponder or other electronic toll payment device on license plate devices provided by the toll operator, if the toll operator provides those devices.

**P09** (D) Keep the transponder or other electronic toll payment device in the glove or storage compartment of the motorcycle.

**P10** (E) Mount the transponder or other electronic toll payment device on the windshield of the motorcycle.

**P11** (b) For vehicular crossings and toll highways that use electronic toll collection as the only method of paying tolls or other charges, it is prima facie evidence of a violation of this section for a driver to drive a vehicle
onto the vehicular crossing or toll highway without a transponder or other electronic toll payment device associated with a valid Automatic Vehicle Identification account with a balance sufficient to pay those tolls.

**P12** (c) For vehicular crossings and toll highways where the issuing agency, as defined in Section 40250, permits pay-by-plate payment of tolls and other charges, in accordance with policies adopted by the issuing agency, it is prima facie evidence of a violation of this section for a driver to drive a vehicle onto the vehicular crossing or toll highway without at least one of the following:

**P13** (1) Lawful money of the United States in the driver’s immediate possession in an amount sufficient to pay the prescribed tolls or other charges due from that person.

**P14** (2) A transponder or other electronic toll payment
device associated with a valid Automatic Vehicle Identification account with a balance sufficient to pay those tolls.

**P15** (3) Valid vehicle license plates, registered to a vehicle with an up-to-date vehicle registration address pursuant to Section 4159, properly attached pursuant to Section 4850.5 or 5200 to the vehicle in which that driver enters onto the vehicular crossing or toll highway.

**P16** (d) For vehicular crossings and toll highways where the issuing agency, as defined in Section 40250, permits pay-by-plate payment of tolls and other charges in accordance with policies adopted by the issuing agency, and where electronic toll collection is the only other method of paying tolls or other charges, it is prima facie evidence of a violation of this section for a driver to drive a vehicle onto the vehicular crossing or toll highway without either a transponder or other electronic toll
payment device associated with a valid Automatic Vehicle Identification account with a balance sufficient to pay those tolls or valid vehicle license plates, registered to a vehicle with an up-to-date vehicle registration address pursuant to Section 4159, properly attached to the vehicle pursuant to Section 4850.5 or 5200 in which that driver enters onto the vehicular crossing or toll highway.

**P17** (e) As used in this article, “pay-by-plate toll payment” means an issuing agency’s use of on-road vehicle license plate identification recognition technology to accept payment of tolls in accordance with policies adopted by the issuing agency.

**P18** (f) This section does not require an issuing agency to offer pay-by-plate toll processing as a method for paying tolls.
-/

/-!
## Choices made where the text is open

- P04: "If required by the operator" - the header has no fact for whether the operator requires visible devices, nor for free or nontoll accounts. I applied the visibility rule to every device user. Header may be missing a field.
- P08: operator plate devices only apply "if the toll operator provides those devices"; the header has no fact for whether they are provided. I treated operatorPlateDevice as always acceptable.
- P03/P05: a motorcyclist's device is not required to be visible (P03 says "except as specified in paragraph (3)"); I required only readability plus a listed method. Confirm.
- P02: "prima facie evidence" is modelled as a boolean; its rebuttal effect is not modelled.
- P02 vs P12/P16: the system field is assumed to select exactly one of (a), (b), (c), (d). Header has no fact for a crossing that is electronic-only AND permits pay-by-plate with no cash other than those listed.
- P15: "that driver" and the vehicle in which the driver enters - plates are treated as one boolean from the header.
- Operator plate device (P08) when the toll operator does not provide such devices: the header has no field for whether devices are provided, so not tested.
- Whether P04 (requirement applies even with free/nontoll accounts "if required by the operator") changes compliance for nontoll account holders; no field, not tested.
-/

/-!
## Points a checker marked as unclear or missing

- the code makes (c) and (d) disjoint system types, with (c) described as also accepting cash. The text of (c) covers every pay-by-plate facility, including (d)-type ones. Treating the more specific (d) as controlling is a fair reading.
- the motorcyclist rule requires one of the five P06-P10 methods plus readability, and does not fall back to (a)(2) visibility. This follows the 'Except as specified in paragraph (3)' and 'shall use any one of' wording. P08's 'if the operator provides those devices' is built into the operatorPlateDevice field.
- P04, the operator-required visibility rule for free or nontoll accounts, cannot be expressed. Visibility is checked only when usesDeviceToPay is true, so a device used under a free account the operator requires to be visible is treated as compliant.
-/

namespace CaliforniaLaw.VEH.S23302

/-- Which payment methods the crossing or toll highway accepts. -/
inductive TollSystem where
  /-- Default subdivision (a): cash or transponder; pay-by-plate not permitted (P02). -/
  | cashAndTransponder
  /-- Electronic toll collection is the only method (P11). -/
  | electronicOnly
  /-- Issuing agency permits pay-by-plate, and cash is also accepted (P12). -/
  | payByPlatePermitted
  /-- Issuing agency permits pay-by-plate and electronic collection is the only other method (P16). -/
  | payByPlateAndElectronicOnly
  deriving DecidableEq, Repr

/-- How a motorcyclist carries the device. -/
inductive MotoPlacement where
  /-- In the motorcyclist's pocket (P06). -/
  | pocket
  /-- In a cycle net draped over the gas tank (P07). -/
  | cycleNet
  /-- On license plate devices provided by the operator (P08). -/
  | operatorPlateDevice
  /-- In the glove or storage compartment (P09). -/
  | storageCompartment
  /-- On the windshield (P10). -/
  | windshield
  /-- Any other way. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about one driver entering one crossing or toll highway. -/
structure Case where
  /-- Payment methods the crossing accepts (P02, P11, P12, P16). -/
  system : TollSystem := .cashAndTransponder
  /-- Driver has lawful US money in immediate possession sufficient for the tolls due (P02, P13). -/
  hasSufficientCash : Bool := false
  /-- Driver has a transponder or device tied to a valid Automatic Vehicle Identification account with sufficient balance (P02, P14). -/
  hasFundedTransponder : Bool := false
  /-- Vehicle has valid license plates registered with an up-to-date registration address under Section 4159, properly attached under Section 4850.5 or 5200 (P15). -/
  hasValidAttachedPlates : Bool := false
  /-- A transponder or device is used to pay (P03). -/
  usesDeviceToPay : Bool := false
  /-- The device is located in or on the vehicle so it is visible for enforcement at all times on the crossing (P03). -/
  deviceVisible : Bool := false
  /-- The driver is a motorcyclist (P05). -/
  isMotorcyclist : Bool := false
  /-- The motorcyclist's placement method (P05-P10). -/
  motoPlacement : MotoPlacement := .other
  /-- The toll operator's detection equipment can read the device (P05). -/
  deviceReadable : Bool := true
  deriving DecidableEq, Repr

/-- Whether driving onto the crossing is prima facie evidence of a violation (P02, P11, P12, P16): the driver lacks every means that the crossing's system allows (cash and transponder for cashAndTransponder; transponder for electronicOnly; cash, transponder or plates for payByPlatePermitted; transponder or plates for payByPlateAndElectronicOnly). Does NOT cover whether the tolls were actually paid or any penalty. -/
-- (a) "without either lawful money ... or a transponder ..." ; (b) "without a transponder ..."
-- (c) "without at least one of the following: cash, transponder, plates"
-- (d) "without either a transponder ... or valid vehicle license plates"
-- Each "without either/or" means violation only when every allowed means is lacking.
def primaFacieViolation (c : Case) : Bool :=
  match c.system with
  | .cashAndTransponder => !c.hasSufficientCash && !c.hasFundedTransponder
  | .electronicOnly => !c.hasFundedTransponder
  | .payByPlatePermitted => !c.hasSufficientCash && !c.hasFundedTransponder && !c.hasValidAttachedPlates
  | .payByPlateAndElectronicOnly => !c.hasFundedTransponder && !c.hasValidAttachedPlates

/-- Whether the device placement requirement of (a)(2)-(3) is met: true if no device is used; otherwise a non-motorcyclist's device must be visible; a motorcyclist's device must be readable and placed by one of the five listed methods. -/
-- (a)(2) "the device shall be located in or on the vehicle in a location so as to be visible ... at all times"
-- (a)(3) motorcyclist "shall use any one of the following methods as long as the transponder or device is able to be read"
-- Plainest reading: motorcyclists are exempt from visibility but need readability plus a listed method.
def placementCompliant (c : Case) : Bool :=
  if !c.usesDeviceToPay then true
  else if c.isMotorcyclist then
    c.deviceReadable && (c.motoPlacement != .other)
  else c.deviceVisible

#guard primaFacieViolation {} == true
#guard primaFacieViolation { hasSufficientCash := true } == false
#guard primaFacieViolation { hasFundedTransponder := true } == false
#guard primaFacieViolation { hasValidAttachedPlates := true } == true
#guard primaFacieViolation { system := .electronicOnly, hasSufficientCash := true } == true
#guard primaFacieViolation { system := .electronicOnly, hasFundedTransponder := true } == false
#guard primaFacieViolation { system := .payByPlatePermitted, hasValidAttachedPlates := true } == false
#guard primaFacieViolation { system := .payByPlatePermitted, hasSufficientCash := true } == false
#guard primaFacieViolation { system := .payByPlateAndElectronicOnly, hasSufficientCash := true } == true
#guard primaFacieViolation { system := .payByPlateAndElectronicOnly, hasValidAttachedPlates := true } == false
#guard placementCompliant {} == true
#guard placementCompliant { usesDeviceToPay := true } == false
#guard placementCompliant { usesDeviceToPay := true, deviceVisible := true } == true
#guard placementCompliant { usesDeviceToPay := true, isMotorcyclist := true, motoPlacement := .pocket } == true
#guard placementCompliant { usesDeviceToPay := true, isMotorcyclist := true, motoPlacement := .other } == false
#guard placementCompliant { usesDeviceToPay := true, isMotorcyclist := true, motoPlacement := .windshield, deviceReadable := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- cash system, nothing (P02): neither cash nor transponder
#guard (primaFacieViolation {system := TollSystem.cashAndTransponder} == true)

-- cash system, cash (P02): sufficient cash
#guard (primaFacieViolation {system := TollSystem.cashAndTransponder, hasSufficientCash := true} == false)

-- cash system, transponder (P02): funded transponder
#guard (primaFacieViolation {system := TollSystem.cashAndTransponder, hasFundedTransponder := true} == false)

-- cash system, plates only (P02): plates not a means under (a)
#guard (primaFacieViolation {system := TollSystem.cashAndTransponder, hasValidAttachedPlates := true} == true)

-- electronic only, cash only (P11): only transponder counts
#guard (primaFacieViolation {system := TollSystem.electronicOnly, hasSufficientCash := true} == true)

-- electronic only, transponder (P11): funded transponder
#guard (primaFacieViolation {system := TollSystem.electronicOnly, hasFundedTransponder := true} == false)

-- electronic only, plates (P11): only transponder counts
#guard (primaFacieViolation {system := TollSystem.electronicOnly, hasValidAttachedPlates := true, hasSufficientCash := true} == true)

-- pay-by-plate, plates (P12 P15): at least one means
#guard (primaFacieViolation {system := TollSystem.payByPlatePermitted, hasValidAttachedPlates := true} == false)

-- pay-by-plate, cash (P12 P13): at least one means
#guard (primaFacieViolation {system := TollSystem.payByPlatePermitted, hasSufficientCash := true} == false)

-- pay-by-plate, transponder (P12 P14): at least one means
#guard (primaFacieViolation {system := TollSystem.payByPlatePermitted, hasFundedTransponder := true} == false)

-- pay-by-plate, nothing (P12): none of the three
#guard (primaFacieViolation {system := TollSystem.payByPlatePermitted} == true)

-- plate+electronic, cash only (P16): cash not a means
#guard (primaFacieViolation {system := TollSystem.payByPlateAndElectronicOnly, hasSufficientCash := true} == true)

-- plate+electronic, plates (P16): valid plates
#guard (primaFacieViolation {system := TollSystem.payByPlateAndElectronicOnly, hasValidAttachedPlates := true} == false)

-- plate+electronic, transponder (P16): transponder
#guard (primaFacieViolation {system := TollSystem.payByPlateAndElectronicOnly, hasFundedTransponder := true} == false)

-- no device used (P03): requirement applies only when device used
#guard (placementCompliant {} == true)

-- car device visible (P03): visible
#guard (placementCompliant {usesDeviceToPay := true, deviceVisible := true} == true)

-- car device hidden (P03): must be visible
#guard (placementCompliant {usesDeviceToPay := true} == false)

-- car device visible but unreadable (P03): readability only in (a)(3) for motorcyclists
#guard (placementCompliant {usesDeviceToPay := true, deviceVisible := true, deviceReadable := false} == true)

-- moto pocket readable (P05 P06): listed method
#guard (placementCompliant {usesDeviceToPay := true, isMotorcyclist := true, motoPlacement := MotoPlacement.pocket} == true)

-- moto pocket unreadable (P05): must be readable
#guard (placementCompliant {usesDeviceToPay := true, isMotorcyclist := true, motoPlacement := MotoPlacement.pocket, deviceReadable := false} == false)

-- moto other placement visible (P05): must use a listed method
#guard (placementCompliant {usesDeviceToPay := true, isMotorcyclist := true, motoPlacement := MotoPlacement.other, deviceVisible := true} == false)

-- moto windshield (P10): listed method
#guard (placementCompliant {usesDeviceToPay := true, isMotorcyclist := true, motoPlacement := MotoPlacement.windshield} == true)

-- moto storage compartment (P09): listed method
#guard (placementCompliant {usesDeviceToPay := true, isMotorcyclist := true, motoPlacement := MotoPlacement.storageCompartment} == true)

-- moto cycle net (P07): listed method
#guard (placementCompliant {usesDeviceToPay := true, isMotorcyclist := true, motoPlacement := MotoPlacement.cycleNet} == true)

end CaliforniaLaw.VEH.S23302
