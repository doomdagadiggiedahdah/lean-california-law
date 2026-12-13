/-!
# Civil Code § 1784.31

Status: **passed**

## The law

Stats. 2025, Ch. 354, Sec. 1 (SB 766, 2025-26 session). In force from 2026-10-01.

**P01** The following definitions apply for purposes of this title:

**P02** (a) “Add-on” or “add-on product or service” means any product or service not provided to the purchaser or lessee or installed on the vehicle by the vehicle manufacturer and for which the dealer, directly or indirectly, charges a purchaser or lessee in connection with a vehicle sale, lease, or financing transaction.

**P03** (b) “Auction” means a sale transaction conducted by means of oral, written, or electronic exchanges whereby offers are solicited from one or more potential purchasers in the form of bids in an effort to advance the amount of the bids to obtain the highest
and most favorable offer.

**P04** (c) “Dealer” means a licensed California motor vehicle dealer or a dealer as defined in Section 285 of the Vehicle Code.

**P05** (d) “GAP agreement” means an agreement for either of the following:

**P06** (1) To indemnify a vehicle purchaser or lessee for the difference between the actual cash value of the vehicle in the event of an unrecovered theft or total loss and the amount owed on the vehicle pursuant to the terms of a loan, lease agreement, or installment sales contract used to purchase or lease the vehicle.

**P07** (2) To waive the unpaid difference between money received from the purchaser’s or lessee’s vehicle insurer and some or all of the
amount owed on the vehicle at the time of the unrecovered theft or total loss, including products or services titled “guaranteed automobile protection agreement,” “guaranteed asset protection agreement,” “GAP insurance,” or “GAP waiver.”

**P08** (e) “Material” or “materially” means likely to affect a person’s choice of, or conduct regarding, goods or services.

**P09** (f) (1) “Motor vehicle” or “vehicle” means a motor vehicle as defined by Section 415 of the Vehicle Code.

**P10** (2) Notwithstanding paragraph (1), “motor vehicle” or “vehicle” does not include any of the following:

**P11** (A) Vehicles that are sold wholesale.

**P12** For purposes of this subparagraph, “wholesale”
means sale of a vehicle that does not constitute a retail sale, as defined in Section 6007 of the Revenue and Taxation Code.

**P13** (B) Vehicles that are not required to be registered under the Vehicle Code.

**P14** (C) Fleet sale transactions.

**P15** For purposes of this subparagraph, “fleet sale” means the sale of more than one vehicle as part of a single transaction for use primarily for business or commercial purposes.

**P16** (D) Sales to commercial purchasers.

**P17** For the purposes of this subparagraph, “commercial purchasers” means a person that purchases five or more vehicles from the dealer per year for use primarily for business or commercial purposes.

**P18** (E) A vehicle that
has a gross vehicle weight rating of 10,000 pounds or more.

**P19** (g) “Restocking fee” means the following fees that the dealer may charge a buyer or lessee who exercises the three-day right to cancel:

**P20** (1) (A) One and one-half percent of the sale price of the vehicle, but not less than two hundred dollars ($200) and not more than six hundred dollars ($600).

**P21** (B) In lieu of the fee in subparagraph (A), a dealer that charged the buyer or lessee a shipping fee for transporting
the vehicle may retain the cost the dealer actually incurred for shipping, provided that the amount retained does not exceed the amount that would otherwise be permitted under subparagraph (A).

**P22** The dealer shall refund to the buyer or lessee the balance, if any, between the amounts charged and retained.

**P23** (2) If the vehicle has been driven over 250 miles, the dealer may also charge the buyer or lessee an additional one dollar ($1) for each mile over 250 miles, but this amount shall not exceed one hundred fifty dollars ($150).

**P24** (h) “Service contract” includes products that provide consumers with some type of benefit or payment for repair, maintenance, or service on the vehicle purchased or leased.

**P25** (i) (1) “Three-day,” as used in the phrase “three-day right to cancel,” means the period in which a buyer or lessee of a used vehicle may exercise the right to cancel the purchase or lease as provided in Section 1784.43.

**P26** Except as provided in paragraph (2), this period consists of the three calendar day period commencing the calendar day after the purchase or lease is executed.

**P27** (2) If the third day in the three calendar day period described in paragraph (1) falls on a day the dealership is closed to the public, the three-day right to cancel period extends to the next day the dealership is open to the public.

**P28** (3) The three-day right to cancel ends at the close of business on the last day of the period described in this subdivision.

**P29** (j) (1) “Total price” means the total sale price of a vehicle, excluding the taxes, fees, and charges described in subdivision (e)
of Section 11713.1 of the Vehicle Code.

**P30** (2) “Total price” includes any dealer price adjustment and the cost of any item installed on the vehicle at the time of the advertisement or communication.

**P31** (3) “Total price” does not include any deduction for a rebate.

**P32** (k) (1) “Used motor vehicle” or “used vehicle” means a vehicle, as defined by subdivision (f), that also satisfies the definition of a “used vehicle” as defined in Section 665 of the Vehicle Code.

**P33** (2) “Used motor vehicle” does not include a motorcycle, as defined in Section 400 of the Vehicle Code.
-/

/-!
## Choices made where the text is open

- Is the 1.5% restocking fee rounded down to a whole cent? I round down.
- When the dealer charged a shipping fee, I take the maximum as the lower of actual shipping cost and the (A) amount. If the shipping cost is below the (A) amount, the text may allow the (A) amount if the dealer does not use (B); a person should confirm.
- The mileage add-on (P23) is added to whichever of (A) or (B) applies, as the header describes.
- "Close of business" (P28) is not modelled; the deadline is a day number only.
- Header fact possibly missing: whether the purchaser's yearly vehicle count includes the current vehicle, and whether a fleet or commercial sale is judged by the same "primarily business" flag; I use the two flags given.
- When shipping was charged and the actual shipping cost is below the P20 amount, P21 lets the dealer retain shipping "in lieu of" the (A) fee; whether the maximum is the shipping cost or still the (A) amount (dealer's option) is not settled by the words.
- Rounding when 1.5% of the sale price is not a whole number of cents.
- Whether the P23 mileage charge counts total odometer miles or miles driven since delivery.
-/

/-!
## Points a checker marked as unclear or missing

- The code rounds 1.5% of the sale price down to the whole cent. The section does not say how to round.
- The code applies the motor-vehicle exclusions (P10-P18) and the used-vehicle test (P32-P33) to a single transaction. That is a reasonable way to model the definitions.
- audit 1 case 0: Under (A), 1.5% of $30,000 is $450. Reading 'may' and 'in lieu of' as giving the dealer a choice, the dealer can still take $450, so the claim is true. On the other side, (B) can never exceed (A), so (B) would do nothing if it were optional. That supports reading it as the limit for a dealer that charged shipping: $300 actual cost, so the claim is false.
- The definitions of add-on, auction, dealer, GAP agreement, material, service contract and total price (P02-P08, P24, P29-P31) are not modeled. No function in the code depends on them.
-/

namespace CaliforniaLaw.CIV.S1784_31

/-- Facts about one vehicle transaction with a California dealer (CIV 1784.31). -/
structure Case where
  /-- P09: the vehicle is a motor vehicle as defined by Vehicle Code 415. -/
  isVcMotorVehicle : Bool := true
  /-- P11-P12: the vehicle is sold wholesale, i.e. the sale is not a retail sale under Rev. & Tax. Code 6007. -/
  soldWholesale : Bool := false
  /-- P13: the vehicle is required to be registered under the Vehicle Code. -/
  requiredToBeRegistered : Bool := true
  /-- P14-P15: number of vehicles sold in this single transaction. -/
  vehiclesInTransaction : Nat := 1
  /-- P15: the vehicles in this transaction are for use primarily for business or commercial purposes. -/
  primarilyBusinessUse : Bool := false
  /-- P16-P17: number of vehicles the purchaser buys from this dealer per year. -/
  purchaserVehiclesPerYear : Nat := 0
  /-- P17: the purchaser buys vehicles primarily for business or commercial use. -/
  purchaserPrimarilyBusiness : Bool := false
  /-- P18: gross vehicle weight rating, in pounds. -/
  gvwrPounds : Nat := 0
  /-- P32: the vehicle is a "used vehicle" as defined in Vehicle Code 665. -/
  isVcUsedVehicle : Bool := true
  /-- P33: the vehicle is a motorcycle as defined in Vehicle Code 400. -/
  isMotorcycle : Bool := false
  /-- P20: sale price of the vehicle, in cents. -/
  salePriceCents : Nat := 0
  /-- P21: the dealer charged the buyer/lessee a shipping fee for transporting the vehicle. -/
  shippingFeeCharged : Bool := false
  /-- P21: the cost the dealer actually incurred for shipping, in cents. -/
  shippingCostActualCents : Nat := 0
  /-- P23: miles the vehicle has been driven. -/
  milesDriven : Nat := 0
  /-- P26: day number (any consistent calendar-day count) on which the purchase or lease was executed. -/
  executedDay : Nat := 0
  /-- P27: day numbers (same scale) on which the dealership is closed to the public. -/
  closedDays : List Nat := []
  deriving DecidableEq, Repr

/-- P09-P18: whether the vehicle is a "motor vehicle" under this title (true = covered; false = excluded by P10-P18 or not a VC 415 vehicle). Does not consider used status. -/
-- "'Motor vehicle' ... means a motor vehicle as defined by Section 415 of the Vehicle Code.
-- Notwithstanding paragraph (1), ... does not include any of the following: (A) Vehicles that are
-- sold wholesale. (B) Vehicles that are not required to be registered ... (C) Fleet sale
-- transactions ... more than one vehicle as part of a single transaction for use primarily for
-- business or commercial purposes. (D) Sales to commercial purchasers ... five or more vehicles
-- from the dealer per year for use primarily for business or commercial purposes. (E) A vehicle
-- that has a gross vehicle weight rating of 10,000 pounds or more."
def isCoveredVehicle (c : Case) : Bool :=
  c.isVcMotorVehicle &&
  !c.soldWholesale &&
  c.requiredToBeRegistered &&
  !(decide (c.vehiclesInTransaction > 1) && c.primarilyBusinessUse) &&
  !(decide (c.purchaserVehiclesPerYear ≥ 5) && c.purchaserPrimarilyBusiness) &&
  decide (c.gvwrPounds < 10000)

/-- P32-P33: whether the vehicle is a "used motor vehicle" (covered vehicle that is used under VC 665 and not a motorcycle). -/
-- "a vehicle, as defined by subdivision (f), that also satisfies the definition of a 'used
-- vehicle' ... Section 665 ... does not include a motorcycle".
def isUsedVehicle (c : Case) : Bool :=
  isCoveredVehicle c && c.isVcUsedVehicle && !c.isMotorcycle

/-- P19-P23: the most, in cents, the dealer may charge/retain as a restocking fee when the buyer exercises the three-day right to cancel: the P20 amount (1.5% of sale price, floored at 20000 and capped at 60000 cents), or if shipping was charged, the shipping cost actually incurred limited to that amount (P21), plus 100 cents per mile over 250 capped at 15000 cents (P23). Does not decide whether the right to cancel applies. -/
-- "(A) One and one-half percent of the sale price of the vehicle, but not less than ... ($200) and
-- not more than ... ($600). (B) In lieu of the fee in subparagraph (A), a dealer that charged the
-- buyer or lessee a shipping fee ... may retain the cost the dealer actually incurred for
-- shipping, provided that the amount retained does not exceed the amount that would otherwise be
-- permitted under subparagraph (A)." "(2) If the vehicle has been driven over 250 miles, the
-- dealer may also charge ... an additional one dollar ($1) for each mile over 250 miles, but this
-- amount shall not exceed ... ($150)."
-- 1.5% is computed as salePriceCents * 3 / 200, rounded down.
def maxRestockingFeeCents (c : Case) : Nat :=
  let pct := c.salePriceCents * 3 / 200
  let base := Nat.min 60000 (Nat.max 20000 pct)
  let first := if c.shippingFeeCharged then Nat.min c.shippingCostActualCents base else base
  let extra := if c.milesDriven > 250 then Nat.min 15000 ((c.milesDriven - 250) * 100) else 0
  first + extra

/-- P26-P28: the day number (same scale as executedDay) on which the three-day right to cancel ends at close of business: executedDay + 3, extended to the next day the dealership is open if that day is in closedDays. Does not cover whether the right exists. -/
-- "this period consists of the three calendar day period commencing the calendar day after the
-- purchase or lease is executed. If the third day ... falls on a day the dealership is closed to
-- the public, the three-day right to cancel period extends to the next day the dealership is open
-- to the public. The three-day right to cancel ends at the close of business on the last day".
def cancelDeadlineDay (c : Case) : Nat :=
  go c.closedDays (c.executedDay + 3) (c.closedDays.length + 1)
where
  go (closed : List Nat) (d : Nat) : Nat → Nat
    | 0 => d
    | n + 1 => if closed.contains d then go closed (d + 1) n else d

#guard isCoveredVehicle {} = true
#guard isCoveredVehicle { isVcMotorVehicle := false } = false
#guard isCoveredVehicle { soldWholesale := true } = false
#guard isCoveredVehicle { requiredToBeRegistered := false } = false
#guard isCoveredVehicle { gvwrPounds := 9999 } = true
#guard isCoveredVehicle { gvwrPounds := 10000 } = false
#guard isCoveredVehicle { vehiclesInTransaction := 2, primarilyBusinessUse := true } = false
#guard isCoveredVehicle { vehiclesInTransaction := 1, primarilyBusinessUse := true } = true
#guard isCoveredVehicle { vehiclesInTransaction := 2, primarilyBusinessUse := false } = true
#guard isCoveredVehicle { purchaserVehiclesPerYear := 5, purchaserPrimarilyBusiness := true } = false
#guard isCoveredVehicle { purchaserVehiclesPerYear := 4, purchaserPrimarilyBusiness := true } = true
#guard isCoveredVehicle { purchaserVehiclesPerYear := 5, purchaserPrimarilyBusiness := false } = true
#guard isUsedVehicle {} = true
#guard isUsedVehicle { isMotorcycle := true } = false
#guard isUsedVehicle { isVcUsedVehicle := false } = false
#guard isUsedVehicle { gvwrPounds := 10000 } = false
#guard maxRestockingFeeCents { salePriceCents := 3000000 } = 45000
#guard maxRestockingFeeCents { salePriceCents := 0 } = 20000
#guard maxRestockingFeeCents { salePriceCents := 100000 } = 20000
#guard maxRestockingFeeCents { salePriceCents := 10000000 } = 60000
#guard maxRestockingFeeCents { salePriceCents := 3000000, milesDriven := 250 } = 45000
#guard maxRestockingFeeCents { salePriceCents := 3000000, milesDriven := 251 } = 45100
#guard maxRestockingFeeCents { salePriceCents := 3000000, milesDriven := 1750 } = 60000
#guard maxRestockingFeeCents { salePriceCents := 3000000, milesDriven := 1751 } = 60000
#guard maxRestockingFeeCents { salePriceCents := 3000000, shippingFeeCharged := true, shippingCostActualCents := 30000 } = 30000
#guard maxRestockingFeeCents { salePriceCents := 3000000, shippingFeeCharged := true, shippingCostActualCents := 90000 } = 45000
#guard cancelDeadlineDay { executedDay := 10 } = 13
#guard cancelDeadlineDay { executedDay := 10, closedDays := [13] } = 14
#guard cancelDeadlineDay { executedDay := 10, closedDays := [13, 14] } = 15
#guard cancelDeadlineDay { executedDay := 10, closedDays := [12] } = 13
#guard cancelDeadlineDay { executedDay := 10, closedDays := [14, 13] } = 15

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary retail used car is covered (P09 P10): VC 415 vehicle with none of the P11-P18 exclusions
#guard (isCoveredVehicle {} == true)

-- not a VC 415 motor vehicle (P09): motor vehicle means a vehicle defined by VC 415
#guard (isCoveredVehicle {isVcMotorVehicle := false} == false)

-- wholesale sale excluded (P11 P12): vehicles sold wholesale are excluded
#guard (isCoveredVehicle {soldWholesale := true} == false)

-- not required to be registered (P13): vehicles not required to be registered are excluded
#guard (isCoveredVehicle {requiredToBeRegistered := false} == false)

-- fleet sale of 2 business vehicles (P14 P15): more than one vehicle in one transaction for business use is a fleet sale
#guard (isCoveredVehicle {vehiclesInTransaction := 2, primarilyBusinessUse := true} == false)

-- 2 vehicles for personal use (P14 P15): fleet sale requires primarily business use
#guard (isCoveredVehicle {vehiclesInTransaction := 2, primarilyBusinessUse := false} == true)

-- 1 business vehicle, not commercial purchaser (P14 P15 P16 P17): fleet sale needs more than one vehicle; commercial purchaser needs five or more per year
#guard (isCoveredVehicle {vehiclesInTransaction := 1, primarilyBusinessUse := true, purchaserVehiclesPerYear := 1, purchaserPrimarilyBusiness := true} == true)

-- commercial purchaser at 5 per year (P16 P17): five or more per year for business use is a commercial purchaser
#guard (isCoveredVehicle {purchaserVehiclesPerYear := 5, purchaserPrimarilyBusiness := true} == false)

-- 4 per year business purchaser (P16 P17): one under five is not a commercial purchaser
#guard (isCoveredVehicle {purchaserVehiclesPerYear := 4, purchaserPrimarilyBusiness := true} == true)

-- 5 per year but personal use (P16 P17): commercial purchaser requires primarily business use
#guard (isCoveredVehicle {purchaserVehiclesPerYear := 5, purchaserPrimarilyBusiness := false} == true)

-- GVWR exactly 10000 (P18): 10,000 pounds or more is excluded
#guard (isCoveredVehicle {gvwrPounds := 10000} == false)

-- GVWR 9999 (P18): under 10,000 pounds is not excluded
#guard (isCoveredVehicle {gvwrPounds := 9999} == true)

-- used vehicle default (P32 P33): covered vehicle, used under VC 665, not a motorcycle
#guard (isUsedVehicle {} == true)

-- motorcycle not used motor vehicle (P33): used motor vehicle does not include a motorcycle
#guard (isUsedVehicle {isMotorcycle := true} == false)

-- not VC 665 used (P32): must satisfy VC 665
#guard (isUsedVehicle {isVcUsedVehicle := false} == false)

-- used but heavy vehicle (P18 P32): must be a vehicle as defined by subdivision (f), which excludes 10,000 lb or more
#guard (isUsedVehicle {gvwrPounds := 12000} == false)

-- restocking 1.5% of $20,000 (P20): 1.5% of 2,000,000 cents = 30,000 cents, between 20,000 and 60,000
#guard (maxRestockingFeeCents {salePriceCents := 2000000} == 30000)

-- restocking floor $200 (P20): 1.5% of 1,000,000 = 15,000, raised to the 20,000 floor
#guard (maxRestockingFeeCents {salePriceCents := 1000000} == 20000)

-- restocking just above floor (P20): 1,333,400 x 0.015 = 20,001
#guard (maxRestockingFeeCents {salePriceCents := 1333400} == 20001)

-- restocking exactly at cap (P20): 4,000,000 x 0.015 = 60,000
#guard (maxRestockingFeeCents {salePriceCents := 4000000} == 60000)

-- restocking just under cap and over cap (P20): 59,997 below cap; 60,003 capped at 60,000
#guard (maxRestockingFeeCents {salePriceCents := 3999800} == 59997 && maxRestockingFeeCents {salePriceCents := 4000200} == 60000)

-- shipping cost above P20 amount limited (P21): retained shipping may not exceed the 30,000 permitted under (A)
#guard (maxRestockingFeeCents {salePriceCents := 2000000, shippingFeeCharged := true, shippingCostActualCents := 50000} == 30000)

-- mileage at 250, 251, 399 (P23): $1 per mile over 250: 0, 1 mile, 149 miles
#guard (maxRestockingFeeCents {salePriceCents := 2000000, milesDriven := 250} == 30000 && maxRestockingFeeCents {salePriceCents := 2000000, milesDriven := 251} == 30100 && maxRestockingFeeCents {salePriceCents := 2000000, milesDriven := 399} == 44900)

-- mileage cap at 400 and 401 with price cap (P20 P23): mileage charge capped at 15,000; 60,000 + 15,000 = 75,000
#guard (maxRestockingFeeCents {salePriceCents := 2000000, milesDriven := 400} == 45000 && maxRestockingFeeCents {salePriceCents := 2000000, milesDriven := 401} == 45000 && maxRestockingFeeCents {salePriceCents := 5000000, milesDriven := 1000} == 75000)

-- cancel deadline plain and extensions (P26 P27 P28): three days starting the day after execution; only a closed third day extends to the next open day
#guard (cancelDeadlineDay {executedDay := 10} == 13 && cancelDeadlineDay {executedDay := 10, closedDays := [13]} == 14 && cancelDeadlineDay {executedDay := 10, closedDays := [13, 14, 15]} == 16 && cancelDeadlineDay {executedDay := 10, closedDays := [11, 12, 14]} == 13)

end CaliforniaLaw.CIV.S1784_31
