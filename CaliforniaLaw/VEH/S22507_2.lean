/-!
# Vehicle Code § 22507.2

Status: **passed**

## The law

Stats. 1985, Ch. 45, Sec. 1. In force from between 1985-01-01 and 1987-01-01 (exact day not in files).

**P01** Notwithstanding subdivision (e) of Section 22500, a local authority may, by ordinance, authorize the owner or lessee of property to park a vehicle in front of the owner’s or lessee’s private driveway when the vehicle displays a permit issued pursuant to the ordinance authorizing such parking.

**P02** The local authority may charge a nonrefundable fee to defray the costs of issuing and administering the permits.

**P03** A local ordinance adopted pursuant to this section may not authorize parking on a sidewalk in violation of subdivision (f) of Section 22500.
-/

/-!
## Choices made where the text is open

- "defray the costs" may or may not cap the fee at cost; the header fixes a cap (fee <= cost), which I followed.
- Should a fee be required to be nonrefundable? "may charge a nonrefundable fee" is read as: a refundable fee is not allowed (per header).
- The sidewalk limit (P03) is applied as a bar to authorization; whether the facts of a sidewalk violation under 22500(f) are settled is outside this section.
- Whether a zero fee (no fee charged) counts as an "allowed" fee when it is not marked nonrefundable; the section only permits a fee, it does not require one.
-/

/-!
## Points a checker marked as unclear or missing

- P02 feeAllowed caps the fee at cost (feeCents <= costCents). 'to defray the costs' states the purpose of the fee and does not explicitly cap it; reading it as a cap is a fair reading.
- P02 charging a fee is optional. With no fee (feeCents = 0, feeNonrefundable left false), feeAllowed returns false. That holds only if feeAllowed is read as 'a fee actually charged is allowed'. If it is read as 'the fee arrangement is lawful', zero/no fee should be true.
- parkingAuthorized needs an adopted ordinance. P01 is permissive ('may'), so with no ordinance this section authorizes nothing. That matches the words.
-/

namespace CaliforniaLaw.VEH.S22507_2

/-- Facts about one parked vehicle and one permit program (VEH 22507.2). -/
structure Case where
  /-- P01: a local authority has adopted an ordinance authorizing such parking. -/
  ordinanceAdopted : Bool := false
  /-- P01: the parker is the owner or lessee of the property. -/
  isOwnerOrLessee : Bool := false
  /-- P01: the vehicle is parked in front of that owner's or lessee's own private driveway. -/
  parkedInFrontOfOwnDriveway : Bool := false
  /-- P01: the vehicle displays a permit issued under the ordinance. -/
  displaysPermit : Bool := false
  /-- P03: the parking is on a sidewalk in violation of Sec. 22500(f). -/
  parkedOnSidewalkInViolation : Bool := false
  /-- P02: the fee charged for a permit, in cents. -/
  feeCents : Nat := 0
  /-- P02: the local authority's cost of issuing and administering permits, in cents. -/
  costCents : Nat := 0
  /-- P02: the fee is nonrefundable. -/
  feeNonrefundable : Bool := false
  deriving DecidableEq, Repr

/-- P01, P03: true if parking in front of the private driveway is authorized by the ordinance despite Sec. 22500(e). Does NOT cover other parking rules. -/
-- "a local authority may, by ordinance, authorize the owner or lessee of property to park
-- a vehicle in front of the owner's or lessee's private driveway when the vehicle displays
-- a permit issued pursuant to the ordinance" and "may not authorize parking on a sidewalk
-- in violation of subdivision (f) of Section 22500."
def parkingAuthorized (c : Case) : Bool :=
  c.ordinanceAdopted && c.isOwnerOrLessee && c.parkedInFrontOfOwnDriveway &&
    c.displaysPermit && !c.parkedOnSidewalkInViolation

/-- P02: true if the permit fee is allowed (nonrefundable, not above cost). The cost cap is this reading of "defray the costs". -/
-- "may charge a nonrefundable fee to defray the costs of issuing and administering the permits."
def feeAllowed (c : Case) : Bool :=
  c.feeNonrefundable && decide (c.feeCents ≤ c.costCents)

#guard parkingAuthorized { ordinanceAdopted := true, isOwnerOrLessee := true, parkedInFrontOfOwnDriveway := true, displaysPermit := true } = true
#guard parkingAuthorized { isOwnerOrLessee := true, parkedInFrontOfOwnDriveway := true, displaysPermit := true } = false
#guard parkingAuthorized { ordinanceAdopted := true, parkedInFrontOfOwnDriveway := true, displaysPermit := true } = false
#guard parkingAuthorized { ordinanceAdopted := true, isOwnerOrLessee := true, displaysPermit := true } = false
#guard parkingAuthorized { ordinanceAdopted := true, isOwnerOrLessee := true, parkedInFrontOfOwnDriveway := true } = false
#guard parkingAuthorized { ordinanceAdopted := true, isOwnerOrLessee := true, parkedInFrontOfOwnDriveway := true, displaysPermit := true, parkedOnSidewalkInViolation := true } = false
#guard feeAllowed { feeNonrefundable := true, feeCents := 500, costCents := 500 } = true
#guard feeAllowed { feeNonrefundable := true, feeCents := 501, costCents := 500 } = false
#guard feeAllowed { feeNonrefundable := true, feeCents := 499, costCents := 500 } = true
#guard feeAllowed { feeNonrefundable := false, feeCents := 100, costCents := 500 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met (P01): ordinance, owner/lessee, own driveway, permit displayed
#guard (parkingAuthorized {ordinanceAdopted := true, isOwnerOrLessee := true, parkedInFrontOfOwnDriveway := true, displaysPermit := true} == true)

-- no ordinance (P01): authorization comes only by ordinance
#guard (parkingAuthorized {ordinanceAdopted := false, isOwnerOrLessee := true, parkedInFrontOfOwnDriveway := true, displaysPermit := true} == false)

-- not owner or lessee (P01): only owner or lessee may be authorized
#guard (parkingAuthorized {ordinanceAdopted := true, isOwnerOrLessee := false, parkedInFrontOfOwnDriveway := true, displaysPermit := true} == false)

-- not own driveway (P01): must be in front of owner's or lessee's private driveway
#guard (parkingAuthorized {ordinanceAdopted := true, isOwnerOrLessee := true, parkedInFrontOfOwnDriveway := false, displaysPermit := true} == false)

-- no permit displayed (P01): vehicle must display permit
#guard (parkingAuthorized {ordinanceAdopted := true, isOwnerOrLessee := true, parkedInFrontOfOwnDriveway := true, displaysPermit := false} == false)

-- on sidewalk in violation (P01 P03): ordinance may not authorize sidewalk parking violating 22500(f)
#guard (parkingAuthorized {ordinanceAdopted := true, isOwnerOrLessee := true, parkedInFrontOfOwnDriveway := true, displaysPermit := true, parkedOnSidewalkInViolation := true} == false)

-- nothing true (P01): no conditions met
#guard (parkingAuthorized {} == false)

-- fee below cost nonrefundable (P02): defrays costs, nonrefundable
#guard (feeAllowed {feeCents := 4999, costCents := 5000, feeNonrefundable := true} == true)

-- fee equal to cost (P02): not above cost
#guard (feeAllowed {feeCents := 5000, costCents := 5000, feeNonrefundable := true} == true)

-- fee one cent over cost (P02): above cost exceeds defraying costs
#guard (feeAllowed {feeCents := 5001, costCents := 5000, feeNonrefundable := true} == false)

-- refundable fee (P02): fee authorized is nonrefundable
#guard (feeAllowed {feeCents := 4000, costCents := 5000, feeNonrefundable := false} == false)

-- refundable and over cost (P02): both conditions fail
#guard (feeAllowed {feeCents := 6000, costCents := 5000, feeNonrefundable := false} == false)

end CaliforniaLaw.VEH.S22507_2
