/-!
# Vehicle Code § 22651.08

Status: **passed**

## The law

Stats. 2025, Ch. 168, Sec. 1 (AB 875, 2025-26 session). In force from 2026-01-01.

**P01** (a) A peace officer, as defined in Chapter 4.5 (commencing with Section 830) of Title 3 of Part 2 of the Penal Code, may remove a vehicle located within the territorial limits in which the officer may act, under either of the following circumstances:

**P02** (1) A person is operating a vehicle with fewer than four wheels that does not meet the definition of an electric bicycle set forth in Section 312.5 and is both of the following:

**P03** (A) Powered by an electric motor capable of exclusively propelling the vehicle in excess of 20 miles per hour on a highway.

**P04** (B) Being operated by an operator who is not licensed to operate the vehicle.

**P05** (2) A person is operating a vehicle that is a class 3 electric bicycle in violation of subdivision (a) of Section 21213.

**P06** (b) (1) A city, county, or city and county may adopt at a public meeting a regulation, ordinance, or resolution imposing charges equal to its administrative costs relating to the removal, seizure, and storage costs.

**P07** The charges shall not exceed the actual costs incurred for the expenses directly related to removing, seizing, and storing the vehicle.

**P08** (2) A local jurisdiction that has adopted a regulation, ordinance, or resolution pursuant to paragraph (1) shall publicly and conspicuously post the schedule of charges on their internet website.

**P09** (c) An agency shall release a seized vehicle to the owner, violator, or their agent after a minimum of 48 hours, if both of the following conditions are met:

**P10** (1) The owner, violator, or authorized agent’s request is made during normal business hours.

**P11** (2) The applicable removal, seizure, and storage costs have been paid.

**P12** (d) If a peace officer removes a vehicle pursuant to paragraph (2) of subdivision
(a), an agency may, as a condition of release, require the owner, violator, or the parent or legal guardian of the owner or violator to deliver proof that the violator has completed an electric bicycle safety and training program, as described in Section 894 of the Streets and Highways Code, or a related local bicycle safety course, if one is available, as prescribed by authorities in the local jurisdiction.
-/

/-!
## Choices made where the text is open

- "After a minimum of 48 hours": I read exactly 48 hours held as enough (at least 48).
- Subdivision (d) says proof of a safety program "or a related local bicycle safety course, if one is available". The header has no fact for availability of a course; I treat safetyProofDelivered as covering it. Header may be missing the "course available" fact.
- Subdivision (d) is permissive ("may ... require"); I model it only as: if the agency requires proof and the removal was under (a)(2), release is not mandatory until proof is delivered.
- The release duty in (c) is stated for "a seized vehicle" without limiting it to (a)(2) removals; I apply it to any removal under this section.
- "Charges equal to its administrative costs" plus the cap at "actual costs": I take the maximum charge as the lesser of the adopted charge and actual costs.
- The duty in (b)(2) to post the charge schedule online is not modelled.
- Whether the safety-proof condition (P12) can be imposed when no program or course "is available"; not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P12 safety-course proof as an added release condition on top of P09's 'shall release' — code treats it as a valid additional condition when the agency requires it for an (a)(2) removal; fair reading.
- P12 'if one is available' — no fact for whether a course is available; and the P08 website-posting duty is not modeled.
-/

namespace CaliforniaLaw.VEH.S22651_08

/-- Facts about one vehicle stop and its impoundment. Money in cents; time in whole hours. -/
structure Case where
  /-- P01: the person removing is a peace officer acting within the territorial limits in which they may act, and the vehicle is within those limits. -/
  officerWithinTerritory : Bool := false
  /-- P02: the vehicle has fewer than four wheels. -/
  fewerThanFourWheels : Bool := false
  /-- P02: the vehicle meets the definition of an electric bicycle in Section 312.5. -/
  meetsElectricBicycleDefinition : Bool := false
  /-- P03: powered by an electric motor capable of exclusively propelling it over 20 miles per hour on a highway. -/
  motorExceeds20mph : Bool := false
  /-- P04: the operator is not licensed to operate the vehicle. -/
  operatorUnlicensed : Bool := false
  /-- P05: the vehicle is a class 3 electric bicycle operated in violation of Section 21213(a). -/
  class3ViolatesSection21213a : Bool := false
  /-- P07: the actual costs directly related to removing, seizing and storing the vehicle, in cents. -/
  actualCostsCents : Nat := 0
  /-- P06: the local jurisdiction's charge (equal to its administrative costs), in cents; used only if adoptedAtPublicMeeting. -/
  adoptedChargeCents : Nat := 0
  /-- P06: the charge was adopted by regulation, ordinance, or resolution at a public meeting. -/
  adoptedAtPublicMeeting : Bool := false
  /-- P12: the vehicle was actually removed under paragraph (2) of subdivision (a) (class 3 e-bike), not paragraph (1). -/
  removedUnderParagraph2 : Bool := false
  /-- P12: the agency requires, as a condition of release, proof that the violator completed an e-bike safety and training program or related local course. -/
  agencyRequiresSafetyProof : Bool := false
  /-- P12: that proof was delivered by the owner, violator, or the parent or legal guardian. -/
  safetyProofDelivered : Bool := false
  /-- P09: the person asking for release is the owner, the violator, or an authorized agent. -/
  requesterIsOwnerViolatorOrAgent : Bool := false
  /-- P09: hours the vehicle has been held since seizure. -/
  hoursHeld : Nat := 0
  /-- P10: the release request was made during normal business hours. -/
  requestDuringBusinessHours : Bool := false
  /-- P11: the applicable removal, seizure and storage costs have been paid. -/
  costsPaid : Bool := false
  deriving DecidableEq, Repr

/-- Whether a peace officer may remove the vehicle under subdivision (a) (P01-P05): 1 yes, 0 no. Does NOT cover charges or release. -/
/- "A peace officer ... may remove a vehicle located within the territorial limits in which the officer may act, under either of the following circumstances: (1) A person is operating a vehicle with fewer than four wheels that does not meet the definition of an electric bicycle ... and is both of the following: (A) Powered by an electric motor capable of exclusively propelling the vehicle in excess of 20 miles per hour on a highway. (B) Being operated by an operator who is not licensed to operate the vehicle. (2) A person is operating a vehicle that is a class 3 electric bicycle in violation of subdivision (a) of Section 21213." -/
def mayRemove (c : Case) : Nat :=
  if c.officerWithinTerritory
      && ((c.fewerThanFourWheels && !c.meetsElectricBicycleDefinition
            && c.motorExceeds20mph && c.operatorUnlicensed)
          || c.class3ViolatesSection21213a)
  then 1 else 0

/-- Maximum charge in cents the local jurisdiction may impose for removal, seizure and storage (P06-P07): the lesser of adopted charge and actual costs; 0 if none adopted at a public meeting. -/
/- "A city, county, or city and county may adopt at a public meeting a regulation, ordinance, or resolution imposing charges equal to its administrative costs ... The charges shall not exceed the actual costs incurred for the expenses directly related to removing, seizing, and storing the vehicle." -/
def maxChargeCents (c : Case) : Nat :=
  if c.adoptedAtPublicMeeting then Nat.min c.adoptedChargeCents c.actualCostsCents else 0

/-- Whether the agency must release the seized vehicle now (P09-P12): 1 yes, 0 no. Requires request by owner/violator/agent in business hours, at least 48 hours held, costs paid; and where the removal was under (a)(2) and the agency requires safety-course proof, that proof delivered. -/
/- "An agency shall release a seized vehicle to the owner, violator, or their agent after a minimum of 48 hours, if both of the following conditions are met: (1) The ... request is made during normal business hours. (2) The applicable removal, seizure, and storage costs have been paid." and (d): "an agency may, as a condition of release, require ... proof that the violator has completed an electric bicycle safety and training program ..." -/
def mustRelease (c : Case) : Nat :=
  if c.requesterIsOwnerViolatorOrAgent
      && decide (48 ≤ c.hoursHeld)
      && c.requestDuringBusinessHours
      && c.costsPaid
      && (!(c.removedUnderParagraph2 && c.agencyRequiresSafetyProof) || c.safetyProofDelivered)
  then 1 else 0

-- Tests
#guard mayRemove { officerWithinTerritory := true, fewerThanFourWheels := true, motorExceeds20mph := true, operatorUnlicensed := true } == 1
#guard mayRemove { officerWithinTerritory := true, fewerThanFourWheels := true, motorExceeds20mph := true, operatorUnlicensed := false } == 0
#guard mayRemove { officerWithinTerritory := true, fewerThanFourWheels := true, meetsElectricBicycleDefinition := true, motorExceeds20mph := true, operatorUnlicensed := true } == 0
#guard mayRemove { officerWithinTerritory := true, fewerThanFourWheels := false, motorExceeds20mph := true, operatorUnlicensed := true } == 0
#guard mayRemove { officerWithinTerritory := true, class3ViolatesSection21213a := true } == 1
#guard mayRemove { officerWithinTerritory := false, class3ViolatesSection21213a := true } == 0
#guard maxChargeCents { adoptedAtPublicMeeting := true, adoptedChargeCents := 5000, actualCostsCents := 4000 } == 4000
#guard maxChargeCents { adoptedAtPublicMeeting := true, adoptedChargeCents := 4000, actualCostsCents := 5000 } == 4000
#guard maxChargeCents { adoptedAtPublicMeeting := true, adoptedChargeCents := 4000, actualCostsCents := 4000 } == 4000
#guard maxChargeCents { adoptedAtPublicMeeting := false, adoptedChargeCents := 4000, actualCostsCents := 5000 } == 0
#guard mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 48, requestDuringBusinessHours := true, costsPaid := true } == 1
#guard mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 47, requestDuringBusinessHours := true, costsPaid := true } == 0
#guard mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 49, requestDuringBusinessHours := false, costsPaid := true } == 0
#guard mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 49, requestDuringBusinessHours := true, costsPaid := false } == 0
#guard mustRelease { requesterIsOwnerViolatorOrAgent := false, hoursHeld := 49, requestDuringBusinessHours := true, costsPaid := true } == 0
#guard mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 60, requestDuringBusinessHours := true, costsPaid := true, removedUnderParagraph2 := true, agencyRequiresSafetyProof := true, safetyProofDelivered := false } == 0
#guard mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 60, requestDuringBusinessHours := true, costsPaid := true, removedUnderParagraph2 := true, agencyRequiresSafetyProof := true, safetyProofDelivered := true } == 1
#guard mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 60, requestDuringBusinessHours := true, costsPaid := true, removedUnderParagraph2 := false, agencyRequiresSafetyProof := true, safetyProofDelivered := false } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- unlicensed fast scooter (P01 P02 P03 P04): all of (a)(1)
#guard (mayRemove { officerWithinTerritory := true, fewerThanFourWheels := true, motorExceeds20mph := true, operatorUnlicensed := true } == 1)

-- meets e-bike definition (P02): excluded e-bikes
#guard (mayRemove { officerWithinTerritory := true, fewerThanFourWheels := true, meetsElectricBicycleDefinition := true, motorExceeds20mph := true, operatorUnlicensed := true } == 0)

-- four or more wheels (P02): needs fewer than four wheels
#guard (mayRemove { officerWithinTerritory := true, fewerThanFourWheels := false, motorExceeds20mph := true, operatorUnlicensed := true } == 0)

-- slow motor (P03): both A and B needed
#guard (mayRemove { officerWithinTerritory := true, fewerThanFourWheels := true, motorExceeds20mph := false, operatorUnlicensed := true } == 0)

-- licensed operator (P04): both A and B needed
#guard (mayRemove { officerWithinTerritory := true, fewerThanFourWheels := true, motorExceeds20mph := true, operatorUnlicensed := false } == 0)

-- class 3 e-bike violation (P05): (a)(2)
#guard (mayRemove { officerWithinTerritory := true, class3ViolatesSection21213a := true } == 1)

-- outside territory (P01): officer must act within territorial limits
#guard (mayRemove { officerWithinTerritory := false, class3ViolatesSection21213a := true } == 0)

-- nothing (P01): no circumstance
#guard (mayRemove { officerWithinTerritory := true } == 0)

-- charge capped by actual costs (P06 P07): not exceed actual costs
#guard (maxChargeCents { adoptedAtPublicMeeting := true, adoptedChargeCents := 50000, actualCostsCents := 30000 } == 30000)

-- charge below actual (P06 P07): adopted charge
#guard (maxChargeCents { adoptedAtPublicMeeting := true, adoptedChargeCents := 20000, actualCostsCents := 30000 } == 20000)

-- charge equal actual (P07): equal is not exceeding
#guard (maxChargeCents { adoptedAtPublicMeeting := true, adoptedChargeCents := 30000, actualCostsCents := 30000 } == 30000)

-- no charge adopted (P06): not adopted at public meeting
#guard (maxChargeCents { adoptedAtPublicMeeting := false, adoptedChargeCents := 20000, actualCostsCents := 30000 } == 0)

-- release at 48 hours (P09 P10 P11): minimum 48 hours met
#guard (mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 48, requestDuringBusinessHours := true, costsPaid := true } == 1)

-- release at 47 hours (P09): under 48
#guard (mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 47, requestDuringBusinessHours := true, costsPaid := true } == 0)

-- release at 49 hours (P09): over 48
#guard (mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 49, requestDuringBusinessHours := true, costsPaid := true } == 1)

-- after hours request (P10): must be business hours
#guard (mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 72, requestDuringBusinessHours := false, costsPaid := true } == 0)

-- costs unpaid (P11): costs must be paid
#guard (mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 72, requestDuringBusinessHours := true, costsPaid := false } == 0)

-- stranger asks (P09): owner, violator or agent only
#guard (mustRelease { requesterIsOwnerViolatorOrAgent := false, hoursHeld := 72, requestDuringBusinessHours := true, costsPaid := true } == 0)

-- class 3 safety proof required missing (P12): condition of release
#guard (mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 72, requestDuringBusinessHours := true, costsPaid := true, removedUnderParagraph2 := true, agencyRequiresSafetyProof := true, safetyProofDelivered := false } == 0)

-- class 3 safety proof delivered (P12): condition met
#guard (mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 72, requestDuringBusinessHours := true, costsPaid := true, removedUnderParagraph2 := true, agencyRequiresSafetyProof := true, safetyProofDelivered := true } == 1)

-- class 3 agency does not require proof (P12): may require, not must
#guard (mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 72, requestDuringBusinessHours := true, costsPaid := true, removedUnderParagraph2 := true, agencyRequiresSafetyProof := false } == 1)

-- paragraph 1 removal proof not applicable (P12): P12 only for (a)(2) removals
#guard (mustRelease { requesterIsOwnerViolatorOrAgent := true, hoursHeld := 72, requestDuringBusinessHours := true, costsPaid := true, removedUnderParagraph2 := false, agencyRequiresSafetyProof := true, safetyProofDelivered := false } == 1)

end CaliforniaLaw.VEH.S22651_08
