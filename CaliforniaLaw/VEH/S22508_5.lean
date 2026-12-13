/-!
# Vehicle Code § 22508.5

Status: **passed**

## The law

Stats. 2018, Ch. 92, Sec. 210 (SB 1289, 2017-18 session). In force from 2019-01-01.

**P01** (a) A vehicle may park, for up to the posted time limit, in any parking space that is regulated by an inoperable parking meter or an inoperable parking payment center.

**P02** (b) A vehicle may park without time limit in any parking space that does not have a posted time limit and that is regulated by an inoperable parking meter or inoperable parking payment center, subject to any other applicable regulations regarding parking vehicles.

**P03** (c) A local authority may limit parking to four hours for a parking space that does not have a posted time limit and that is regulated by an inoperable parking meter or an inoperable parking payment center, if the local authority posts signs clearly providing notice of the
time limitation applicable when that parking meter or parking payment center is inoperable.

**P04** (d) If a parking space is regulated by a parking meter or parking payment center that cannot physically accept payment, a local authority shall not issue a citation for nonpayment of parking fees notwithstanding the fact that the parking meter or parking payment center may accept payment by other nonphysical means.

**P05** (e) Except as provided in subdivision (c), a local authority shall not, by ordinance or resolution, prohibit or restrict the parking of vehicles in a space that is regulated by an inoperable parking meter or inoperable parking payment center.

**P06** (f) For purposes of this section:

**P07** (1) “Inoperable parking meter” means a meter located next to and designated
for an individual parking space that has become inoperable and cannot accept payment in any form or cannot register that a payment in any form has been made.

**P08** (2) “Inoperable parking payment center” means an electronic parking meter or pay station serving one or more parking spaces that is closest to the space where a person has parked and that cannot accept payment in any form, cannot register that a payment in any form has been made, or cannot issue a receipt that is required to be displayed in a conspicuous location on or in the vehicle.
-/

/-!
## Choices made where the text is open

- If a space has a posted limit and four-hour signs are also posted, the posted limit was used (the four-hour option in (c) applies only to spaces without a posted limit).
- The four-hour limit was applied whenever signs are posted; whether the local authority actually chose to limit parking is taken to be shown by the signs.
- Subdivision (d) was applied on the single fact that the meter cannot physically accept payment, whether or not the meter is inoperable under (f). Confirm.
- Whether "inoperable" under (f) (meterInoperable) is correctly decided from the (f)(1) and (f)(2) tests is left to the caller; the header has no separate facts for them.
- Meter is inoperable (e.g. cannot register payment) but can still physically accept payment: P04 itself does not bar citation, but P05 may restrict citations; whether `citationForNonpaymentBarred` should be true is unclear.
- A posted time limit of 0 minutes on an inoperable meter.
-/

/-!
## Points a checker marked as unclear or missing

- P07/P08 — the definitions of an inoperable meter and an inoperable payment center are collapsed into the single Bool meterInoperable, so their separate prongs (for example the receipt prong, which applies only to payment centers) cannot be checked.
- P05 — the bar on ordinances or resolutions that restrict parking at inoperable meters is not modeled.
-/

namespace CaliforniaLaw.VEH.S22508_5

/-- Result of the parking-duration question. -/
inductive ParkingLimit where
  /-- The section does not apply (space not regulated by an inoperable meter/payment center). -/
  | notCovered
  /-- Parking permitted without time limit (P02). -/
  | unlimited
  /-- Parking permitted for up to this many minutes (P01, P03). -/
  | upToMinutes (m : Nat)
  deriving DecidableEq, Repr

/-- Facts about one parking space and meter. -/
structure Case where
  /-- The space is regulated by an inoperable parking meter (next to the space, cannot accept payment in any form or cannot register payment) or inoperable payment center (closest pay station that cannot accept payment, cannot register payment, or cannot issue a required receipt) (P01, P07, P08). -/
  meterInoperable : Bool := false
  /-- Posted time limit for the space, in minutes; none if no posted limit (P01, P02). -/
  postedLimitMinutes : Option Nat := none
  /-- The local authority posted signs clearly giving notice of a four-hour limit applicable when the meter is inoperable (P03). -/
  fourHourSignsPosted : Bool := false
  /-- The meter or payment center cannot physically accept payment (even if it can accept nonphysical payment) (P04). -/
  cannotPhysicallyAcceptPayment : Bool := false
  deriving DecidableEq, Repr

/-- How long a vehicle may park in the space under this section: posted limit if any; otherwise four hours (240 minutes) if the local authority posted four-hour signs; otherwise unlimited; `notCovered` if the meter is not inoperable. Not covered: other parking regulations (P02). -/
/- P01: "A vehicle may park, for up to the posted time limit, in any parking space that is regulated by an inoperable parking meter..."
   P02: "A vehicle may park without time limit in any parking space that does not have a posted time limit..."
   P03: "A local authority may limit parking to four hours for a parking space that does not have a posted time limit ... if the local authority posts signs clearly providing notice..." -/
def parkingLimit (c : Case) : ParkingLimit :=
  if c.meterInoperable then
    match c.postedLimitMinutes with
    | some n => ParkingLimit.upToMinutes n
    | none => if c.fourHourSignsPosted then ParkingLimit.upToMinutes 240 else ParkingLimit.unlimited
  else ParkingLimit.notCovered

/-- Whether a local authority is barred from citing for nonpayment of parking fees because the meter or payment center cannot physically accept payment (P04). Not covered: other citations. -/
/- P04: "If a parking space is regulated by a parking meter or parking payment center that cannot physically accept payment, a local authority shall not issue a citation for nonpayment of parking fees notwithstanding the fact that the parking meter ... may accept payment by other nonphysical means." -/
def citationForNonpaymentBarred (c : Case) : Bool :=
  c.cannotPhysicallyAcceptPayment

#guard parkingLimit { meterInoperable := true, postedLimitMinutes := some 120 } = ParkingLimit.upToMinutes 120
#guard parkingLimit { meterInoperable := true, postedLimitMinutes := some 120, fourHourSignsPosted := true } = ParkingLimit.upToMinutes 120
#guard parkingLimit { meterInoperable := true } = ParkingLimit.unlimited
#guard parkingLimit { meterInoperable := true, fourHourSignsPosted := true } = ParkingLimit.upToMinutes 240
#guard parkingLimit { meterInoperable := false, postedLimitMinutes := some 60 } = ParkingLimit.notCovered
#guard parkingLimit { meterInoperable := true, postedLimitMinutes := some 0 } = ParkingLimit.upToMinutes 0
#guard citationForNonpaymentBarred { cannotPhysicallyAcceptPayment := true } = true
#guard citationForNonpaymentBarred { cannotPhysicallyAcceptPayment := false, meterInoperable := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- working meter (P01 P02): section only covers inoperable meters
#guard (parkingLimit {meterInoperable := false} == ParkingLimit.notCovered)

-- working meter with posted limit (P01): not inoperable
#guard (parkingLimit {meterInoperable := false, postedLimitMinutes := some 120} == ParkingLimit.notCovered)

-- working meter with four-hour signs (P03): not inoperable
#guard (parkingLimit {meterInoperable := false, fourHourSignsPosted := true} == ParkingLimit.notCovered)

-- broken meter, posted 2 hours (P01): up to posted time limit
#guard (parkingLimit {meterInoperable := true, postedLimitMinutes := some 120} == ParkingLimit.upToMinutes 120)

-- broken meter, posted 30 min (P01): up to posted time limit
#guard (parkingLimit {meterInoperable := true, postedLimitMinutes := some 30} == ParkingLimit.upToMinutes 30)

-- broken meter, no posted limit, no signs (P02): no posted limit means no time limit
#guard (parkingLimit {meterInoperable := true} == ParkingLimit.unlimited)

-- broken meter, no posted limit, four-hour signs (P03): local authority may limit to four hours with signs
#guard (parkingLimit {meterInoperable := true, fourHourSignsPosted := true} == ParkingLimit.upToMinutes 240)

-- broken meter, posted 2 hours, four-hour signs (P01 P03): P03 only for spaces without posted limit; posted limit governs
#guard (parkingLimit {meterInoperable := true, postedLimitMinutes := some 120, fourHourSignsPosted := true} == ParkingLimit.upToMinutes 120)

-- broken meter, posted 8 hours, four-hour signs (P01 P03): P03 only for spaces without posted limit
#guard (parkingLimit {meterInoperable := true, postedLimitMinutes := some 480, fourHourSignsPosted := true} == ParkingLimit.upToMinutes 480)

-- cannot physically accept payment (P04): no citation for nonpayment even if app payment possible
#guard (citationForNonpaymentBarred {cannotPhysicallyAcceptPayment := true} == true)

-- cannot physically accept, also inoperable (P04): cannot physically accept payment
#guard (citationForNonpaymentBarred {meterInoperable := true, cannotPhysicallyAcceptPayment := true} == true)

-- meter accepts physical payment (P04): P04 does not apply
#guard (citationForNonpaymentBarred {cannotPhysicallyAcceptPayment := false} == false)

end CaliforniaLaw.VEH.S22508_5
