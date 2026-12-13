/-!
# Vehicle Code § 21107.6

Status: **passed**

## The law

Stats. 1968, Ch. 514. In force from between 1968-01-01 and 1970-01-01 (exact day not in files).

**P01** (a) Any city or county may, by ordinance, find and declare that there are privately owned and maintained roads as described in such ordinance within the city or county which are generally held open to the public for purposes of vehicular travel to serve commercial establishments.

**P02** Upon enactment by a city or county of such an ordinance, the provisions of this code shall apply to any such privately owned and maintained road.

**P03** No ordinance shall be enacted under this section without a public hearing thereon and 10 days’ prior notice to the owner of the privately owned and maintained road involved.

**P04** (b) Notwithstanding the provisions of subdivision (a) no ordinance enacted thereunder shall apply to any road described therein on which the owner has caused to be erected a notice of such size, shape and color as to be readily legible during daylight hours from a distance of 100 feet, to the effect that the road is privately owned and maintained and that it is not subject to public traffic regulations or control.

**P05** (c) The department shall not be required to provide patrol or enforce any provisions of this code on any privately owned and maintained road subjected to the provisions of this code under this section, except those provisions applicable to private property other than by action under this section.
-/

/-!
## Choices made where the text is open

- "Generally held open to the public ... to serve commercial establishments": I required both facts (held open and serves commercial establishments). It could be read as one combined test.
- The 10 days' notice: header counts days before the hearing. The text says "prior notice" to the owner, without saying prior to the hearing or to enactment. I used the header's measure.
- The (b) owner notice: I required all three facts (erected, legible from 100 feet in daylight, and the right wording). Whether a notice is "readily legible" is for a court. I did not model whether the notice must exist when the ordinance is enacted or any time later.
- Whether a missing hearing or notice makes the ordinance void or only unlawful to enact is not stated. I treat it as not applying.
- P03 says "10 days' prior notice" without saying prior to what (the hearing or the enactment); cases where notice is 10+ days before enactment but fewer before the hearing are not tested.
- P04 does not say whether an owner's notice erected before the ordinance versus after it matters; timing is not tested.
-/

/-!
## Points a checker marked as unclear or missing

- P03 says '10 days' prior notice' without saying what the notice comes before (the hearing or the enactment). The code counts days before the hearing. The section does not require the notice to be written, and the code correctly does not require it.
- There is no fact for whether the road lies within the enacting city or county (P01), or whether the ordinance described the road. The function assumes both.
- P05 (the department's duty to patrol and enforce) is not modelled.
-/

namespace CaliforniaLaw.VEH.S21107_6

/-- Facts about one privately owned and maintained road and a city's or county's ordinance on it (VEH 21107.6). -/
structure Case where
  /-- True if the city or county enacted an ordinance (not a resolution) finding and declaring that the road is a privately owned and maintained road described in it (P01, P02). -/
  ordinanceEnacted : Bool := false
  /-- True if the road is privately owned and maintained (P01). -/
  privatelyOwnedAndMaintained : Bool := false
  /-- True if the road is generally held open to the public for vehicular travel (P01). -/
  heldOpenToPublicVehicularTravel : Bool := false
  /-- True if the road serves commercial establishments (P01). -/
  servesCommercialEstablishments : Bool := false
  /-- True if a public hearing was held before the ordinance was enacted (P03). -/
  publicHearingHeld : Bool := false
  /-- Days of notice the owner of the road received before the hearing (P03). 10 or more is required. -/
  noticeDaysToOwnerBeforeHearing : Nat := 0
  /-- True if the owner has caused a notice to be erected on the road (P04). -/
  ownerErectedNotice : Bool := false
  /-- True if that notice is of a size, shape and color readily legible during daylight hours from 100 feet (P04). -/
  noticeLegibleFrom100FeetInDaylight : Bool := false
  /-- True if that notice says the road is privately owned and maintained and not subject to public traffic regulations or control (P04). -/
  noticeSaysPrivateAndNotSubjectToTrafficControl : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the owner's exempting notice under (b) is in place.
(b) "no ordinance enacted thereunder shall apply to any road described therein on which the owner
has caused to be erected a notice of such size, shape and color as to be readily legible during
daylight hours from a distance of 100 feet, to the effect that the road is privately owned and
maintained and that it is not subject to public traffic regulations or control." -/
def ownerNoticeExempts (c : Case) : Bool :=
  c.ownerErectedNotice && c.noticeLegibleFrom100FeetInDaylight &&
  c.noticeSaysPrivateAndNotSubjectToTrafficControl

/-- True if the Vehicle Code applies to the road because of the ordinance (P01-P04). It does NOT cover whether the department must patrol or enforce (P05). -/
-- P01: "Any city or county may, by ordinance, find and declare that there are privately owned and
-- maintained roads ... which are generally held open to the public for purposes of vehicular travel
-- to serve commercial establishments."
-- P02: "Upon enactment ... the provisions of this code shall apply to any such privately owned and
-- maintained road."
-- P03: "No ordinance shall be enacted under this section without a public hearing thereon and 10
-- days' prior notice to the owner"
-- Reading: "held open ... to serve commercial establishments" needs both flags true.
def vehicleCodeAppliesToRoad (c : Case) : Bool :=
  c.ordinanceEnacted && c.privatelyOwnedAndMaintained &&
  c.heldOpenToPublicVehicularTravel && c.servesCommercialEstablishments &&
  c.publicHearingHeld && decide (c.noticeDaysToOwnerBeforeHearing ≥ 10) &&
  !ownerNoticeExempts c

def base : Case :=
  { ordinanceEnacted := true, privatelyOwnedAndMaintained := true,
    heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true,
    publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 10 }

#guard vehicleCodeAppliesToRoad base == true
#guard vehicleCodeAppliesToRoad { base with noticeDaysToOwnerBeforeHearing := 9 } == false
#guard vehicleCodeAppliesToRoad { base with noticeDaysToOwnerBeforeHearing := 11 } == true
#guard vehicleCodeAppliesToRoad { base with publicHearingHeld := false } == false
#guard vehicleCodeAppliesToRoad { base with ordinanceEnacted := false } == false
#guard vehicleCodeAppliesToRoad { base with servesCommercialEstablishments := false } == false
#guard vehicleCodeAppliesToRoad { base with heldOpenToPublicVehicularTravel := false } == false
#guard vehicleCodeAppliesToRoad { base with privatelyOwnedAndMaintained := false } == false
#guard vehicleCodeAppliesToRoad { base with ownerErectedNotice := true, noticeLegibleFrom100FeetInDaylight := true, noticeSaysPrivateAndNotSubjectToTrafficControl := true } == false
#guard vehicleCodeAppliesToRoad { base with ownerErectedNotice := true, noticeLegibleFrom100FeetInDaylight := false, noticeSaysPrivateAndNotSubjectToTrafficControl := true } == true
#guard vehicleCodeAppliesToRoad { base with ownerErectedNotice := true, noticeLegibleFrom100FeetInDaylight := true, noticeSaysPrivateAndNotSubjectToTrafficControl := false } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all met, 10 days notice (P01 P02 P03): exactly 10 days' notice suffices
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 10} == true)

-- 9 days notice (P03): less than 10 days' prior notice
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 9} == false)

-- 11 days notice (P03): more than 10 days
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 11} == true)

-- 0 days notice (P03): no notice
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 0} == false)

-- no public hearing (P03): public hearing required
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true, publicHearingHeld := false, noticeDaysToOwnerBeforeHearing := 10} == false)

-- no ordinance (P02): code applies only upon enactment of ordinance
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := false, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 10} == false)

-- not private (P01 P02): only privately owned and maintained roads
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := false, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 10} == false)

-- not commercial (P01 P02): 'any such' road must serve commercial establishments
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := false, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 10} == false)

-- not open to public (P01 P02): 'any such' road must be held open to public
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := false, servesCommercialEstablishments := true, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 10} == false)

-- proper owner sign (P04): conforming owner notice defeats ordinance
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 10, ownerErectedNotice := true, noticeLegibleFrom100FeetInDaylight := true, noticeSaysPrivateAndNotSubjectToTrafficControl := true} == false)

-- sign lacks required wording (P04): notice must say road private and not subject to traffic control
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 10, ownerErectedNotice := true, noticeLegibleFrom100FeetInDaylight := true, noticeSaysPrivateAndNotSubjectToTrafficControl := false} == true)

-- sign not legible (P04): notice must be legible from 100 feet
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 10, ownerErectedNotice := true, noticeLegibleFrom100FeetInDaylight := false, noticeSaysPrivateAndNotSubjectToTrafficControl := true} == true)

-- no sign erected by owner (P04): owner must have caused notice to be erected
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 10, ownerErectedNotice := false, noticeLegibleFrom100FeetInDaylight := true, noticeSaysPrivateAndNotSubjectToTrafficControl := true} == true)

-- 9 days and proper sign (P03 P04): both defects
#guard (vehicleCodeAppliesToRoad {ordinanceEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, servesCommercialEstablishments := true, publicHearingHeld := true, noticeDaysToOwnerBeforeHearing := 9, ownerErectedNotice := true, noticeLegibleFrom100FeetInDaylight := true, noticeSaysPrivateAndNotSubjectToTrafficControl := true} == false)

-- defaults (P02): no ordinance
#guard (vehicleCodeAppliesToRoad {} == false)

end CaliforniaLaw.VEH.S21107_6
