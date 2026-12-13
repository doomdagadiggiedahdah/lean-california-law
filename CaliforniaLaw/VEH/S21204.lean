/-!
# Vehicle Code § 21204

Status: **passed**

## The law

Stats. 2009, Ch. 594, Sec. 1 (SB 527, 2009-10 session). In force from 2010-01-01.

**P01** (a) A person operating a bicycle upon a highway shall not ride other than upon or astride a permanent and regular seat attached thereto, unless the bicycle was designed by the manufacturer to be ridden without a seat.

**P02** (b)
An
operator shall not allow a person riding as a passenger, and a person shall not ride as a passenger, on a bicycle upon a highway other than upon or astride a separate seat attached thereto.

**P03** If the passenger is four years of age or younger, or weighs 40 pounds or less, the seat shall have adequate provision for retaining the passenger in place and for protecting the passenger from the moving parts of the bicycle.
-/

/-!
## Choices made where the text is open

- P03: "four years of age or younger" is read as age in whole years at most 4 (a child who has turned 5 is outside it).
- P03: "adequate provision" for retaining and protecting is a judgment left to a court; it is taken as the two yes/no header fields, and both must be true.
- P03 applies "the seat" rule to a young or light passenger; a young or light passenger not on a separate seat is already a violation under P02.
-/

/-!
## Points a checker marked as unclear or missing

- age is a whole number of years, so 4 years 11 months counts as 4. That fits 'four years of age or younger'.
-/

namespace CaliforniaLaw.VEH.S21204

/-- A passenger on a bicycle (P02, P03). -/
structure Passenger where
  /-- Passenger rides upon or astride a separate seat attached to the bicycle (P02). -/
  onSeparateSeat : Bool := false
  /-- Passenger's age in years (P03). -/
  ageYears : Nat := 10
  /-- Passenger's weight in pounds (P03). -/
  weightPounds : Nat := 100
  /-- The seat has adequate provision for retaining the passenger in place (P03). -/
  seatRetainsPassenger : Bool := false
  /-- The seat has adequate provision for protecting the passenger from the moving parts of the bicycle (P03). -/
  seatProtectsFromMovingParts : Bool := false
  deriving DecidableEq, Repr

/-- Facts about one bicycle ride (P01-P03). -/
structure Case where
  /-- The ride is upon a highway (P01, P02). -/
  onHighway : Bool := true
  /-- Operator rides upon or astride a permanent and regular seat attached to the bicycle (P01). -/
  operatorOnPermanentSeat : Bool := true
  /-- The manufacturer designed the bicycle to be ridden without a seat (P01). -/
  designedWithoutSeat : Bool := false
  /-- Passengers on the bicycle (P02). -/
  passengers : List Passenger := []
  deriving DecidableEq, Repr

/-- True if the operator violates subdivision (a) (seat for the operator). -/
/- P01: "A person operating a bicycle upon a highway shall not ride other than upon or astride a
   permanent and regular seat attached thereto, unless the bicycle was designed by the manufacturer
   to be ridden without a seat." -/
def operatorSeatViolation (c : Case) : Bool :=
  c.onHighway && !c.operatorOnPermanentSeat && !c.designedWithoutSeat

/-- True if any passenger arrangement violates subdivision (b) and P03: passenger not on a separate seat, or a passenger aged 4 or younger or weighing 40 pounds or less whose seat lacks retention or protection. Covers both operator allowing and passenger riding; does not say who is liable. -/
/- P02: "An operator shall not allow a person riding as a passenger, and a person shall not ride as a
   passenger, on a bicycle upon a highway other than upon or astride a separate seat attached
   thereto."
   P03: "If the passenger is four years of age or younger, or weighs 40 pounds or less, the seat
   shall have adequate provision for retaining the passenger in place and for protecting the
   passenger from the moving parts of the bicycle."
   Young or light (either one) needs BOTH retention and protection. Age 4 or less, weight 40 or less. -/
def passengerViolation (c : Case) : Bool :=
  c.onHighway && c.passengers.any (fun p =>
    !p.onSeparateSeat
      || ((decide (p.ageYears ≤ 4) || decide (p.weightPounds ≤ 40))
          && !(p.seatRetainsPassenger && p.seatProtectsFromMovingParts)))

#guard operatorSeatViolation { operatorOnPermanentSeat := false } == true
#guard operatorSeatViolation { operatorOnPermanentSeat := false, designedWithoutSeat := true } == false
#guard operatorSeatViolation {} == false
#guard operatorSeatViolation { operatorOnPermanentSeat := false, onHighway := false } == false
#guard passengerViolation {} == false
#guard passengerViolation { passengers := [{ onSeparateSeat := false }] } == true
#guard passengerViolation { passengers := [{ onSeparateSeat := true }] } == false
#guard passengerViolation { passengers := [{ onSeparateSeat := true, ageYears := 4 }] } == true
#guard passengerViolation { passengers := [{ onSeparateSeat := true, ageYears := 5 }] } == false
#guard passengerViolation { passengers := [{ onSeparateSeat := true, weightPounds := 40 }] } == true
#guard passengerViolation { passengers := [{ onSeparateSeat := true, weightPounds := 41 }] } == false
#guard passengerViolation { passengers := [{ onSeparateSeat := true, ageYears := 3, seatRetainsPassenger := true, seatProtectsFromMovingParts := true }] } == false
#guard passengerViolation { passengers := [{ onSeparateSeat := true, ageYears := 3, seatRetainsPassenger := true, seatProtectsFromMovingParts := false }] } == true
#guard passengerViolation { onHighway := false, passengers := [{ onSeparateSeat := false }] } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- operator off seat on highway (P01): shall not ride other than upon a permanent and regular seat
#guard (operatorSeatViolation {operatorOnPermanentSeat := false} == true)

-- operator on seat (P01): riding on the seat
#guard (operatorSeatViolation {operatorOnPermanentSeat := true} == false)

-- operator off seat, bike designed without seat (P01): manufacturer exception
#guard (operatorSeatViolation {operatorOnPermanentSeat := false, designedWithoutSeat := true} == false)

-- operator off seat, not on highway (P01): rule applies upon a highway
#guard (operatorSeatViolation {onHighway := false, operatorOnPermanentSeat := false} == false)

-- no passengers (P02): no passenger
#guard (passengerViolation {} == false)

-- passenger not on separate seat (P02): passenger must be on a separate seat
#guard (passengerViolation {passengers := [{onSeparateSeat := false}]} == true)

-- adult passenger on separate seat (P02 P03): over 4 and over 40 lb; no extra seat requirement
#guard (passengerViolation {passengers := [{onSeparateSeat := true, ageYears := 10, weightPounds := 100}]} == false)

-- age 4, heavy, seat lacks retention (P03): four or younger at the limit; retention required
#guard (passengerViolation {passengers := [{onSeparateSeat := true, ageYears := 4, weightPounds := 100, seatRetainsPassenger := false, seatProtectsFromMovingParts := true}]} == true)

-- age 4 with full provisions (P03): both provisions present
#guard (passengerViolation {passengers := [{onSeparateSeat := true, ageYears := 4, weightPounds := 100, seatRetainsPassenger := true, seatProtectsFromMovingParts := true}]} == false)

-- age 3 lacking protection (P03): under four; protection required
#guard (passengerViolation {passengers := [{onSeparateSeat := true, ageYears := 3, weightPounds := 100, seatRetainsPassenger := true, seatProtectsFromMovingParts := false}]} == true)

-- age 5, 41 lb, no provisions (P03): one over each limit; no extra seat requirement
#guard (passengerViolation {passengers := [{onSeparateSeat := true, ageYears := 5, weightPounds := 41}]} == false)

-- age 10, 40 lb, lacks protection (P03): 40 pounds or less at the limit
#guard (passengerViolation {passengers := [{onSeparateSeat := true, ageYears := 10, weightPounds := 40, seatRetainsPassenger := true, seatProtectsFromMovingParts := false}]} == true)

-- age 10, 39 lb, no provisions (P03): under 40 lb
#guard (passengerViolation {passengers := [{onSeparateSeat := true, ageYears := 10, weightPounds := 39}]} == true)

-- age 3, 30 lb, full provisions (P03): both triggers, both provisions present
#guard (passengerViolation {passengers := [{onSeparateSeat := true, ageYears := 3, weightPounds := 30, seatRetainsPassenger := true, seatProtectsFromMovingParts := true}]} == false)

-- two passengers, one off seat (P02): any passenger not on a separate seat
#guard (passengerViolation {passengers := [{onSeparateSeat := true, ageYears := 10, weightPounds := 100}, {onSeparateSeat := false, ageYears := 12, weightPounds := 90}]} == true)

-- two passengers, both fine (P02 P03): both compliant
#guard (passengerViolation {passengers := [{onSeparateSeat := true, ageYears := 10, weightPounds := 100}, {onSeparateSeat := true, ageYears := 2, weightPounds := 25, seatRetainsPassenger := true, seatProtectsFromMovingParts := true}]} == false)

-- passenger off seat, not on highway (P02): rule applies on a bicycle upon a highway
#guard (passengerViolation {onHighway := false, passengers := [{onSeparateSeat := false}]} == false)

-- operator rule independent of passenger (P01 P02): operator is on seat; passenger issue is subdivision (b)
#guard (operatorSeatViolation {operatorOnPermanentSeat := true, passengers := [{onSeparateSeat := false}]} == false)

end CaliforniaLaw.VEH.S21204
