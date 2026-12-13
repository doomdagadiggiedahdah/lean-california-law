/-!
# Vehicle Code § 23270

Status: **passed**

## The law

Stats. 1990, Ch. 216, Sec. 119 (SB 2510, 1989-90 session). In force from 1991-01-01.

**P01** (a) No person shall commence to tow any vehicle or other object on any vehicular crossing unless authorized to do so by the Department of Transportation and unless the towing is done by means of a tow truck as defined in Section 615.

**P02** No person, other than a member of the California Highway Patrol or an employee of the Department of Transportation, shall, by means of pushing with another vehicle, propel any vehicle or object on a vehicular crossing.

**P03** No person, other than an employee of the Department of Transportation, shall, on any vehicular crossing, tow any vehicle or other object except a vehicle or object constructed and designed to be towed by a vehicle of a type similar to that being used for this purpose.

**P04** (b) The California Transportation Commission shall, by regulation, establish the maximum towing fee which may be charged by any person authorized to tow a vehicle pursuant to subdivision (a).

**P05** No authorized person shall charge a fee for towing a vehicle which is in excess of the maximum fee established by the California Transportation Commission.

**P06** (c) The Director of Transportation may grant a special permit to any person to tow any vehicle or object over and completely across any vehicular crossing when in his or her judgment the towing vehicle is so constructed and equipped that the vehicle or object can be towed across the vehicular crossing without endangering persons or property and without interrupting the orderly traffic across the vehicular crossing.

**P07** (d) The prohibitions of this section shall apply only on those vehicular crossings upon which a towing service is maintained by the Department of Transportation.
-/

/-!
## Choices made where the text is open

- Does a special permit under P06 excuse the whole set of towing prohibitions (authorization, tow truck, and design limit), or only the authorization requirement? I treated it as excusing all towing prohibitions for a tow across the crossing.
- Does P01 (authorization and tow truck) apply to a DOT employee or CHP member too? The text says "No person", so I applied it to everyone.
- Does P07 ("the prohibitions of this section") also limit the fee rule in P05? I said yes: no excess fee where DOT does not maintain a towing service.
- The fee rule applies only to an "authorized person"; I return 0 when the actor is not authorized by DOT.
- The tow truck definition in Section 615 and the fee regulation are not in this section; they come in as facts (usesTowTruck, maxFeeCents).
- Holder of a Director's special permit (P06) towing across without DOT authorization, tow truck, or a designed-to-be-towed object: P06 grants a permit but does not say which prohibitions of (a) it lifts.
- DOT employee towing without DOT authorization or without a tow truck: unclear whether a DOT employee is inherently "authorized" by DOT under P01.
- Fee excess for a person not authorized to tow: P05 limits only "authorized" persons.
-/

/-!
## Points a checker marked as unclear or missing

- P06 grants a special permit but does not say expressly that it exempts the holder from P01/P03. The code treats a permit for towing over and completely across as excusing all towing prohibitions, which is a fair reading of the permit's purpose.
- P01 'commence to tow' is modelled by the same towing Bool as P03 'tow'. The two can only differ for a tow begun off the crossing, which the facts cannot express.
-/

namespace CaliforniaLaw.VEH.S23270

/-- Who the actor is (P02, P03). -/
inductive Actor where
  | privatePerson
  | chpMember
  | dotEmployee
  deriving DecidableEq, Repr

/-- Facts about towing/pushing on a vehicular crossing. -/
structure Case where
  /-- P07: the Department of Transportation maintains a towing service on this crossing. -/
  dotMaintainsTowService : Bool := true
  /-- P01-P03: who the actor is. -/
  actor : Actor := Actor.privatePerson
  /-- P01: the actor is authorized by the Department of Transportation to tow. -/
  authorizedByDot : Bool := false
  /-- P01: towing is done by a tow truck as defined in Section 615. -/
  usesTowTruck : Bool := false
  /-- P03: the towed vehicle/object is constructed and designed to be towed by a vehicle of a type similar to the one used. -/
  designedToBeTowedBySimilar : Bool := false
  /-- P02: the actor pushes a vehicle/object with another vehicle to propel it. -/
  pushingWithVehicle : Bool := false
  /-- P01/P03: the actor tows a vehicle or object (not pushing). -/
  towing : Bool := false
  /-- P06: the actor holds a special permit from the Director and the tow is over and completely across the crossing. -/
  hasSpecialPermitAcross : Bool := false
  /-- P04-P05: fee charged for towing, in cents. -/
  feeChargedCents : Nat := 0
  /-- P04-P05: maximum fee set by the California Transportation Commission, in cents. -/
  maxFeeCents : Nat := 0
  deriving DecidableEq, Repr

/-- True if the towing or pushing act violates subdivision (a) (P01-P03, P07). Does NOT cover the fee limit or penalties. -/
-- P01 "No person shall commence to tow any vehicle or other object on any vehicular crossing unless authorized to do so by the Department of Transportation and unless the towing is done by means of a tow truck" (both needed).
-- P02 "No person, other than a member of the California Highway Patrol or an employee of the Department of Transportation, shall, by means of pushing with another vehicle, propel any vehicle or object".
-- P03 "No person, other than an employee of the Department of Transportation, shall ... tow any vehicle or other object except a vehicle or object constructed and designed to be towed by a vehicle of a type similar".
-- P06 special permit to tow across: plainest reading, a permit holder is not caught by the towing prohibitions (see the open points above).
-- P07 "The prohibitions of this section shall apply only on those vehicular crossings upon which a towing service is maintained".
def actProhibited (c : Case) : Bool :=
  let towingBad := c.towing && !c.hasSpecialPermitAcross &&
    (!(c.authorizedByDot && c.usesTowTruck) ||
      (c.actor != Actor.dotEmployee && !c.designedToBeTowedBySimilar))
  let pushingBad := c.pushingWithVehicle && c.actor == Actor.privatePerson
  c.dotMaintainsTowService && (towingBad || pushingBad)

/-- Cents by which the fee charged exceeds the Commission's maximum for an authorized tower (P05); 0 if not over. -/
-- P05 "No authorized person shall charge a fee for towing a vehicle which is in excess of the maximum fee established".
-- Only an authorized person, and (P07) only where DOT maintains a towing service. Natural subtraction gives 0 when not over.
def excessFeeCents (c : Case) : Nat :=
  if c.dotMaintainsTowService && c.authorizedByDot then c.feeChargedCents - c.maxFeeCents else 0

#guard actProhibited {} = false
#guard actProhibited { towing := true } = true
#guard actProhibited { towing := true, authorizedByDot := true, usesTowTruck := true, designedToBeTowedBySimilar := true } = false
#guard actProhibited { towing := true, authorizedByDot := true, usesTowTruck := false, designedToBeTowedBySimilar := true } = true
#guard actProhibited { towing := true, authorizedByDot := true, usesTowTruck := true, designedToBeTowedBySimilar := false } = true
#guard actProhibited { towing := true, authorizedByDot := true, usesTowTruck := true, designedToBeTowedBySimilar := false, actor := Actor.dotEmployee } = false
#guard actProhibited { pushingWithVehicle := true } = true
#guard actProhibited { pushingWithVehicle := true, actor := Actor.chpMember } = false
#guard actProhibited { pushingWithVehicle := true, actor := Actor.dotEmployee } = false
#guard actProhibited { towing := true, dotMaintainsTowService := false } = false
#guard actProhibited { towing := true, hasSpecialPermitAcross := true } = false
#guard excessFeeCents { authorizedByDot := true, feeChargedCents := 5000, maxFeeCents := 5000 } = 0
#guard excessFeeCents { authorizedByDot := true, feeChargedCents := 5001, maxFeeCents := 5000 } = 1
#guard excessFeeCents { authorizedByDot := true, feeChargedCents := 4999, maxFeeCents := 5000 } = 0
#guard excessFeeCents { authorizedByDot := false, feeChargedCents := 9000, maxFeeCents := 5000 } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- private person pushing (P02 P07): only CHP or DOT may push
#guard (actProhibited {actor := Actor.privatePerson, pushingWithVehicle := true} == true)

-- CHP member pushing (P02): CHP excepted from pushing ban
#guard (actProhibited {actor := Actor.chpMember, pushingWithVehicle := true} == false)

-- DOT employee pushing (P02): DOT excepted from pushing ban
#guard (actProhibited {actor := Actor.dotEmployee, pushingWithVehicle := true} == false)

-- private pushing, no DOT tow service (P02 P07): prohibitions apply only where DOT maintains tow service
#guard (actProhibited {dotMaintainsTowService := false, actor := Actor.privatePerson, pushingWithVehicle := true} == false)

-- private towing fully compliant (P01 P03): authorized, tow truck, designed to be towed
#guard (actProhibited {towing := true, authorizedByDot := true, usesTowTruck := true, designedToBeTowedBySimilar := true} == false)

-- private towing unauthorized (P01): needs DOT authorization
#guard (actProhibited {towing := true, authorizedByDot := false, usesTowTruck := true, designedToBeTowedBySimilar := true} == true)

-- private towing without tow truck (P01): needs Sec. 615 tow truck
#guard (actProhibited {towing := true, authorizedByDot := true, usesTowTruck := false, designedToBeTowedBySimilar := true} == true)

-- private towing object not designed to be towed (P03): only DOT employees exempt from P03
#guard (actProhibited {towing := true, authorizedByDot := true, usesTowTruck := true, designedToBeTowedBySimilar := false} == true)

-- CHP towing object not designed (P03): CHP not exempt from P03
#guard (actProhibited {actor := Actor.chpMember, towing := true, authorizedByDot := true, usesTowTruck := true, designedToBeTowedBySimilar := false} == true)

-- CHP towing unauthorized (P01): P01 applies to any person
#guard (actProhibited {actor := Actor.chpMember, towing := true, authorizedByDot := false, usesTowTruck := true, designedToBeTowedBySimilar := true} == true)

-- DOT employee authorized tow truck, object not designed (P01 P03): DOT employee exempt from P03, P01 satisfied
#guard (actProhibited {actor := Actor.dotEmployee, towing := true, authorizedByDot := true, usesTowTruck := true, designedToBeTowedBySimilar := false} == false)

-- private towing unauthorized, no tow service (P07): prohibitions do not apply
#guard (actProhibited {dotMaintainsTowService := false, towing := true} == false)

-- nothing done (P01 P02 P03): no towing or pushing
#guard (actProhibited {} == false)

-- compliant tow but also private pushing (P02): pushing by private person prohibited
#guard (actProhibited {towing := true, authorizedByDot := true, usesTowTruck := true, designedToBeTowedBySimilar := true, pushingWithVehicle := true} == true)

-- fee equal to max (P05): not in excess
#guard (excessFeeCents {authorizedByDot := true, towing := true, usesTowTruck := true, feeChargedCents := 10000, maxFeeCents := 10000} == 0)

-- fee one cent over (P05): 10001 - 10000 = 1
#guard (excessFeeCents {authorizedByDot := true, towing := true, usesTowTruck := true, feeChargedCents := 10001, maxFeeCents := 10000} == 1)

-- fee one cent under (P05): under max
#guard (excessFeeCents {authorizedByDot := true, towing := true, usesTowTruck := true, feeChargedCents := 9999, maxFeeCents := 10000} == 0)

-- fee well over (P05): 15000 - 10000 = 5000
#guard (excessFeeCents {authorizedByDot := true, towing := true, usesTowTruck := true, feeChargedCents := 15000, maxFeeCents := 10000} == 5000)

end CaliforniaLaw.VEH.S23270
