/-!
# Civil Code § 1954.092

Status: **passed**

## The law

Stats. 2024, Ch. 209, Sec. 3 (AB 2835, 2023-24 session). In force from 2025-01-01.

**P01** (a) A motel or hotel shall not be designated as a nontransient motel or a nontransient hotel pursuant to Section 310.4 of Chapter 3 (commencing with Section 301.1) of Part 2 of Title 24 (the California Building Standards Code) of the California Code of Regulations solely as a result of a shelter program participant’s occupancy in the motel or hotel beyond a 30-day period.

**P02** (b) Notwithstanding subparagraph (B) of paragraph (2) of subdivision (a) of Section 1954.09, a hotel or motel shall not do either of the following:

**P03** (1) (A) Adopt termination policies specifically for motel or hotel occupants who are shelter program participants that do not apply to other motel or hotel
occupants who are not participating in a shelter program, impose restrictions on the ability of program participants to freely enter or exit the property or access certain areas or amenities of the property that do not apply to other motel or hotel occupants, or levy charges and fees, including fees for room card replacements, that do not apply to other motel or hotel occupants.

**P04** (B) This paragraph sets minimum standards for shelter program terminations and shall not be construed to restrict shelter program operating standards that confer greater rights to participants with regard to shelter program terminations.

**P05** (2) Require shelter program participants to check out and reregister, move out of rooms or between rooms, or from the hotel or motel while actively enrolled in the shelter program for the purposes of preventing an occupant from establishing rights of
tenancy.
-/

/-!
## Choices made where the text is open

- P04: "This paragraph sets minimum standards for shelter program terminations" sits in paragraph (1), which also covers access restrictions and fees. I applied the greater-rights saving only to special termination policies (as the header says). Please confirm.
- P01: "beyond a 30-day period" is read as occupancyDays > 30 (exactly 30 days is not beyond).
- P05: the checkout/move ban is read as needing all of: participant, actively enrolled, required checkout or move, and purpose to prevent tenancy.
- P03/P05: the section protects "shelter program participants"; violatesSubdivisionB returns false for a non-participant.
- A special termination policy that gives participants greater rights: P04 protects "shelter program operating standards" conferring greater rights, which may or may not cover a hotel's own termination policy.
- Designation marked as "solely due to participant occupancy" when occupancy is 30 days or fewer: the facts conflict, since the bar is about occupancy beyond a 30-day period.
- Conduct toward an occupant who is not a shelter program participant.
-/

/-!
## Points a checker marked as unclear or missing

- P04 saves 'shelter program operating standards that confer greater rights to participants with regard to shelter program terminations'. The code reads that as excusing a hotel's participant-specific termination policy that gives participants greater rights, and only for the termination limb of P03. That's a fair reading, but the text speaks of program operating standards, not hotel policies.
- P01 'beyond a 30-day period' is modeled as occupancyDays > 30, so exactly 30 days is not beyond. That's reasonable.
-/

namespace CaliforniaLaw.CIV.S1954_092

/-- Facts about a hotel or motel's dealings with a shelter program participant (CIV 1954.092). -/
structure Case where
  /-- The occupant is a participant in a shelter program (P01, P03, P05). -/
  isShelterParticipant : Bool := true
  /-- The participant is actively enrolled in the shelter program at the time (P05). -/
  activelyEnrolled : Bool := true
  /-- Number of days the participant has occupied the motel or hotel (P01). -/
  occupancyDays : Nat := 0
  /-- The only reason for designating the motel or hotel as nontransient (Title 24 CCR section 310.4) is the participant's occupancy beyond 30 days (P01). False if there is any other reason for the designation. -/
  designationSolelyDueToParticipantOccupancy : Bool := false
  /-- The hotel/motel adopted termination policies specifically for shelter participants that do not apply to other occupants (P03). -/
  specialTerminationPolicy : Bool := false
  /-- That special termination policy confers greater rights on participants than the section's minimum standards (P04). Only meaningful if specialTerminationPolicy is true. -/
  terminationPolicyConfersGreaterRights : Bool := false
  /-- The hotel/motel restricts participants' freedom to enter or exit the property, or access areas or amenities, in a way that does not apply to other occupants (P03). -/
  specialAccessRestrictions : Bool := false
  /-- The hotel/motel levies charges or fees (including room card replacement fees) on participants that do not apply to other occupants (P03). -/
  specialFees : Bool := false
  /-- The hotel/motel required the participant to check out and reregister, move out of or between rooms, or leave the hotel/motel (P05). -/
  requiredCheckoutOrMove : Bool := false
  /-- That requirement was made for the purpose of preventing the occupant from establishing rights of tenancy (P05). -/
  purposeToPreventTenancy : Bool := false
  deriving DecidableEq, Repr

/-- True if the hotel or motel's conduct breaches subdivision (b): a special termination policy (not more protective), special access restrictions, or special fees for participants (P03); or a checkout/move required of an actively enrolled participant to prevent tenancy rights (P05). Does NOT cover penalties or remedies, and not the designation question in subdivision (a). -/
-- (b)(1)(A) "Adopt termination policies specifically for motel or hotel occupants who are shelter program participants that do not apply to other ... occupants, impose restrictions on the ability of program participants to freely enter or exit ... or levy charges and fees ... that do not apply to other motel or hotel occupants."
-- (B) "shall not be construed to restrict shelter program operating standards that confer greater rights to participants with regard to shelter program terminations."
-- (2) "Require shelter program participants to check out and reregister, move out of rooms or between rooms, or from the hotel or motel while actively enrolled ... for the purposes of preventing an occupant from establishing rights of tenancy."
-- Reading: the greater-rights saving applies only to the termination policy limb.
def violatesSubdivisionB (c : Case) : Bool :=
  c.isShelterParticipant &&
  ((c.specialTerminationPolicy && !c.terminationPolicyConfersGreaterRights) ||
   c.specialAccessRestrictions ||
   c.specialFees ||
   (c.requiredCheckoutOrMove && c.activelyEnrolled && c.purposeToPreventTenancy))

/-- True if the motel or hotel may NOT be designated nontransient on the stated basis, i.e. the designation rests solely on the shelter participant's occupancy beyond 30 days (P01). Does NOT decide whether a designation is otherwise proper under Title 24. -/
-- (a) "A motel or hotel shall not be designated as a nontransient motel or a nontransient hotel ... solely as a result of a shelter program participant's occupancy in the motel or hotel beyond a 30-day period."
def designationBarred (c : Case) : Bool :=
  c.isShelterParticipant && decide (30 < c.occupancyDays) &&
  c.designationSolelyDueToParticipantOccupancy

#guard designationBarred { occupancyDays := 31, designationSolelyDueToParticipantOccupancy := true } = true
#guard designationBarred { occupancyDays := 30, designationSolelyDueToParticipantOccupancy := true } = false
#guard designationBarred { occupancyDays := 29, designationSolelyDueToParticipantOccupancy := true } = false
#guard designationBarred { occupancyDays := 100, designationSolelyDueToParticipantOccupancy := false } = false
#guard designationBarred { isShelterParticipant := false, occupancyDays := 100, designationSolelyDueToParticipantOccupancy := true } = false
#guard violatesSubdivisionB {} = false
#guard violatesSubdivisionB { specialTerminationPolicy := true } = true
#guard violatesSubdivisionB { specialTerminationPolicy := true, terminationPolicyConfersGreaterRights := true } = false
#guard violatesSubdivisionB { specialAccessRestrictions := true } = true
#guard violatesSubdivisionB { specialFees := true } = true
#guard violatesSubdivisionB { requiredCheckoutOrMove := true, purposeToPreventTenancy := true } = true
#guard violatesSubdivisionB { requiredCheckoutOrMove := true, purposeToPreventTenancy := true, activelyEnrolled := false } = false
#guard violatesSubdivisionB { requiredCheckoutOrMove := true, purposeToPreventTenancy := false } = false
#guard violatesSubdivisionB { isShelterParticipant := false, specialFees := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- special termination policy (P03): termination policy only for participants
#guard (violatesSubdivisionB {specialTerminationPolicy := true} == true)

-- special access restrictions (P03): restricting entry/exit or amenities
#guard (violatesSubdivisionB {specialAccessRestrictions := true} == true)

-- special fees (P03): fees not charged to others
#guard (violatesSubdivisionB {specialFees := true} == true)

-- forced move to prevent tenancy (P05): prohibited purpose while enrolled
#guard (violatesSubdivisionB {requiredCheckoutOrMove := true, purposeToPreventTenancy := true, activelyEnrolled := true} == true)

-- forced move without tenancy purpose (P05): purpose element missing
#guard (violatesSubdivisionB {requiredCheckoutOrMove := true, purposeToPreventTenancy := false, activelyEnrolled := true} == false)

-- forced move after enrollment ended (P05): must be actively enrolled
#guard (violatesSubdivisionB {requiredCheckoutOrMove := true, purposeToPreventTenancy := true, activelyEnrolled := false} == false)

-- nothing done (P02): no prohibited act
#guard (violatesSubdivisionB {} == false)

-- fees and forced move (P03 P05): fees alone violate
#guard (violatesSubdivisionB {specialFees := true, requiredCheckoutOrMove := true} == true)

-- designation at 31 days solely (P01): beyond 30 days, sole reason
#guard (designationBarred {occupancyDays := 31, designationSolelyDueToParticipantOccupancy := true} == true)

-- designation at 100 days solely (P01): sole reason
#guard (designationBarred {occupancyDays := 100, designationSolelyDueToParticipantOccupancy := true} == true)

-- designation with other reasons (P01): not solely due to occupancy
#guard (designationBarred {occupancyDays := 45, designationSolelyDueToParticipantOccupancy := false} == false)

-- designation with other reasons, short stay (P01): not solely due to occupancy
#guard (designationBarred {occupancyDays := 10, designationSolelyDueToParticipantOccupancy := false} == false)

end CaliforniaLaw.CIV.S1954_092
