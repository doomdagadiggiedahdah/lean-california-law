/-!
# Civil Code § 1940.1

Status: **passed**

## The law

Stats. 2004, Ch. 950, Sec. 1 (AB 2867, 2003-04 session). In force from 2005-01-01.

**P01** (a) No person may require an occupant of a residential hotel, as defined in Section 50519 of the Health and Safety Code, to move, or to check out and reregister, before the expiration of 30 days occupancy if a purpose is to have that occupant maintain transient occupancy status pursuant to paragraph (1) of subdivision (b) of Section 1940.

**P02** Evidence that an occupant was required to check out and reregister shall create a rebuttable presumption, which shall affect solely the burden of producing evidence, of the purpose referred to in this
subdivision.

**P03** (b) In addition to any remedies provided by local ordinance, any violation of subdivision (a) is punishable by a civil penalty of five hundred dollars ($500).

**P04** In any action brought pursuant to this section, the prevailing party shall be entitled to reasonable attorney’s fees.

**P05** (c) Nothing in this section shall prevent a local governing body from establishing inspection authority or reporting or recordkeeping requirements to ensure compliance with this section.
-/

/-!
## Choices made where the text is open

- Does "before the expiration of 30 days occupancy" include day 30 itself? I read it as fewer than 30 days occupied, so exactly 30 is not a violation.
- "A purpose" (not "the purpose"): any one purpose among several is enough; I take the header flag as already settled.
- Is the $500 penalty per violation, per occupant, or per day? I applied one $500 penalty per case.
- Exactly 30 days occupied: whether that is "before the expiration of 30 days occupancy" depends on how days are counted.
-/

/-!
## Points a checker marked as unclear or missing

- 'before the expiration of 30 days occupancy' is read as daysOccupied < 30 in whole days, so day 30 is not a violation. That is a fair reading.
- The P02 presumption is not modeled. purposeIsTransientStatus is an input already decided after rebuttal, and requiredCheckoutAndReregister is never used. The code cannot show that checkout/reregister evidence shifts the burden of production.
- requiredCheckoutAndReregister=true with requiredToMoveOrReregister=false is an inconsistent combination of facts. The code ignores the first flag and finds no violation. Under P01, a required checkout-and-reregister would be a violation.
- P04 attorney's fees for the prevailing party, P03 local-ordinance remedies and P05 local inspection authority are not modeled. The code also gives one $500 penalty per case and cannot count several violations.
-/

namespace CaliforniaLaw.CIV.S1940_1

/-- Facts about one occupant of a residential hotel (CIV 1940.1). -/
structure Case where
  /-- The place is a residential hotel as defined in H&S Code 50519 (decided elsewhere; yes/no). P01 -/
  isResidentialHotel : Bool := true
  /-- Days the occupant has occupied the room so far, when required to move or check out and reregister. P01 -/
  daysOccupied : Nat := 0
  /-- The occupant was required to move, or to check out and reregister. P01, P02 -/
  requiredToMoveOrReregister : Bool := false
  /-- It is established (after any presumption from P02 is weighed against rebuttal evidence) that a purpose of the requirement was to have the occupant keep transient occupancy status under Civ. Code 1940(b)(1). P01, P02 -/
  purposeIsTransientStatus : Bool := false
  /-- The court awards no civil penalty-related details here: number of days is irrelevant to this flag. Whether the occupant was required to check out and reregister (as opposed to move) is evidence for P02 only. -/
  requiredCheckoutAndReregister : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the facts show a violation of subdivision (a) (residential hotel, required move/reregister before 30 days occupancy, with the transient-status purpose); 0 otherwise. Does not cover local remedies, fees, or the presumption's procedure. -/
-- "No person may require an occupant of a residential hotel ... to move, or to check out and
-- reregister, before the expiration of 30 days occupancy if a purpose is to have that occupant
-- maintain transient occupancy status".
-- Reading: "before the expiration of 30 days" means fewer than 30 days occupied (30 is not before).
-- The presumption in P02 is already folded into purposeIsTransientStatus (per the header).
def isViolation (c : Case) : Nat :=
  if c.isResidentialHotel = true ∧ c.requiredToMoveOrReregister = true
      ∧ c.daysOccupied < 30 ∧ c.purposeIsTransientStatus = true then 1 else 0

/-- Civil penalty in cents for the violation under subdivision (b) ($500 = 50000 cents); 0 if no violation. Does NOT cover attorney's fees or local ordinance remedies. -/
-- "any violation of subdivision (a) is punishable by a civil penalty of five hundred dollars ($500)."
def civilPenaltyCents (c : Case) : Nat :=
  if isViolation c = 1 then 50000 else 0

#guard isViolation { requiredToMoveOrReregister := true, daysOccupied := 29, purposeIsTransientStatus := true } == 1
#guard isViolation { requiredToMoveOrReregister := true, daysOccupied := 30, purposeIsTransientStatus := true } == 0
#guard isViolation { requiredToMoveOrReregister := true, daysOccupied := 0, purposeIsTransientStatus := true } == 1
#guard isViolation { requiredToMoveOrReregister := true, daysOccupied := 10, purposeIsTransientStatus := false } == 0
#guard isViolation { requiredToMoveOrReregister := false, daysOccupied := 10, purposeIsTransientStatus := true } == 0
#guard isViolation { isResidentialHotel := false, requiredToMoveOrReregister := true, daysOccupied := 10, purposeIsTransientStatus := true } == 0
#guard civilPenaltyCents { requiredToMoveOrReregister := true, daysOccupied := 29, purposeIsTransientStatus := true } == 50000
#guard civilPenaltyCents { requiredToMoveOrReregister := true, daysOccupied := 30, purposeIsTransientStatus := true } == 0
#guard civilPenaltyCents {} == 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- day 29 with purpose (P01): before 30 days
#guard (isViolation {daysOccupied := 29, requiredToMoveOrReregister := true, purposeIsTransientStatus := true} == 1)

-- day 31 (P01): after 30 days expired
#guard (isViolation {daysOccupied := 31, requiredToMoveOrReregister := true, purposeIsTransientStatus := true} == 0)

-- day 0 (P01): before 30 days
#guard (isViolation {daysOccupied := 0, requiredToMoveOrReregister := true, purposeIsTransientStatus := true} == 1)

-- no purpose (P01): purpose required
#guard (isViolation {daysOccupied := 10, requiredToMoveOrReregister := true, purposeIsTransientStatus := false} == 0)

-- checkout but presumption rebutted (P01 P02): purpose not established
#guard (isViolation {daysOccupied := 10, requiredToMoveOrReregister := true, requiredCheckoutAndReregister := true, purposeIsTransientStatus := false} == 0)

-- not required to move (P01): no requirement
#guard (isViolation {daysOccupied := 10, requiredToMoveOrReregister := false, purposeIsTransientStatus := true} == 0)

-- not residential hotel (P01): must be residential hotel
#guard (isViolation {isResidentialHotel := false, daysOccupied := 10, requiredToMoveOrReregister := true, purposeIsTransientStatus := true} == 0)

-- penalty day 29 (P03): $500
#guard (civilPenaltyCents {daysOccupied := 29, requiredToMoveOrReregister := true, purposeIsTransientStatus := true} == 50000)

-- penalty day 31 (P03): no violation
#guard (civilPenaltyCents {daysOccupied := 31, requiredToMoveOrReregister := true, purposeIsTransientStatus := true} == 0)

-- penalty no purpose (P03): no violation
#guard (civilPenaltyCents {daysOccupied := 5, requiredToMoveOrReregister := true, purposeIsTransientStatus := false} == 0)

-- penalty not residential hotel (P03): no violation
#guard (civilPenaltyCents {isResidentialHotel := false, daysOccupied := 5, requiredToMoveOrReregister := true, purposeIsTransientStatus := true} == 0)

-- penalty with checkout and purpose (P02 P03): $500
#guard (civilPenaltyCents {daysOccupied := 15, requiredToMoveOrReregister := true, requiredCheckoutAndReregister := true, purposeIsTransientStatus := true} == 50000)

-- defaults (P01): nothing required
#guard (isViolation {} == 0)

end CaliforniaLaw.CIV.S1940_1
