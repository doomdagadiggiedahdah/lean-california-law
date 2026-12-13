/-!
# Vehicle Code § 21107.5

Status: **passed**

## The law

Stats. 1989, Ch. 160, Sec. 1 (AB 1326, 1989-90 session). In force from 1990-01-01.

**P01** (a) Any city or county may, by ordinance or resolution, find and declare that there are privately owned and maintained roads as described in the ordinance or resolution within the city or county that are generally held open for use by the public for vehicular travel and which so connect with highways that the public cannot determine that the roads are not highways.

**P02** Upon enactment by a city or county of the ordinance or resolution, this code shall apply to the privately owned and maintained road, except as provided in subdivision (b).

**P03** (b) No ordinance or resolution enacted under subdivision (a) shall apply to any road on which the owner has erected a notice of a size, shape, and color as to be readily legible during daylight hours from a distance of 100 feet to the effect that the road is privately owned and maintained and that it is not subject to public traffic regulations or control.

**P04** (c) No ordinance or resolution shall be enacted under subdivision (a) without a public hearing after 10 days’ written notice to the owner of the privately owned and maintained road involved.

**P05** (d) The department is not required to provide patrol or enforce any provision of this code on any privately owned and maintained road, except those provisions applicable to private property, other than pursuant to this section.
-/

/-!
## Choices made where the text is open

- (c) says no ordinance "shall be enacted" without a hearing and 10 days' written notice. I read an ordinance enacted without them as not making the Vehicle Code apply. The text does not say whether such an ordinance is void or only unlawful. Please confirm.
- The road conditions in (a), such as being held open to the public, are findings the city makes. I required them to be true in fact as well. Please confirm that a city's finding alone is not enough.
- "10 days' written notice": I read this as 10 or more days before the hearing, as the header says.
- "Readily legible ... from 100 feet" and the notice's wording are left to the caller as facts.
- Whether the code applies when an ordinance was enacted (with hearing and notice) but the road does not in fact meet the description in P01 (not privately owned and maintained, not held open to public vehicular travel, or not connecting so the public cannot tell it is not a highway); P02 applies the code upon enactment, and P01 is the city's finding, so it is unclear whether the facts must independently hold.
-/

/-!
## Points a checker marked as unclear or missing

- The code treats an enactment without the P04 hearing and written notice as having no effect. That is a fair reading of 'No ordinance or resolution shall be enacted ... without'.
- There is no fact for whether the road lies within the enacting city or county (P01). The function assumes it does.
- P05 (the department's duty to patrol and enforce) is not modelled.
-/

namespace CaliforniaLaw.VEH.S21107_5

/-- Facts about one privately owned and maintained road and a city's or county's action on it (VEH 21107.5). -/
structure Case where
  /-- True if the city or county enacted an ordinance or resolution finding and declaring that the road is a privately owned and maintained road described in it (P01, P02). -/
  ordinanceOrResolutionEnacted : Bool := false
  /-- True if the road is privately owned and maintained (P01). -/
  privatelyOwnedAndMaintained : Bool := false
  /-- True if the road is generally held open for use by the public for vehicular travel (P01). -/
  heldOpenToPublicVehicularTravel : Bool := false
  /-- True if the road so connects with highways that the public cannot determine that it is not a highway (P01). -/
  connectsSoPublicCannotTellNotHighway : Bool := false
  /-- True if a public hearing was held before the ordinance or resolution was enacted (P04). -/
  publicHearingHeld : Bool := false
  /-- True if the owner was given written notice of the hearing (P04). -/
  writtenNoticeOfHearingGivenToOwner : Bool := false
  /-- Days of notice the owner received before the hearing (P04). 10 or more is required. -/
  noticeDaysBeforeHearing : Nat := 0
  /-- True if the owner has erected a notice on the road (P03). -/
  ownerErectedNotice : Bool := false
  /-- True if that notice is of a size, shape and color readily legible during daylight hours from 100 feet (P03). -/
  noticeLegibleFrom100FeetInDaylight : Bool := false
  /-- True if that notice says the road is privately owned and maintained and not subject to public traffic regulations or control (P03). -/
  noticeSaysPrivateAndNotSubjectToTrafficControl : Bool := false
  deriving DecidableEq, Repr

-- P04: "No ordinance or resolution shall be enacted under subdivision (a) without a
-- public hearing after 10 days' written notice to the owner".
def hearingOk (c : Case) : Bool :=
  c.publicHearingHeld && c.writtenNoticeOfHearingGivenToOwner && c.noticeDaysBeforeHearing >= 10

-- P03: "No ordinance or resolution ... shall apply to any road on which the owner has
-- erected a notice of a size, shape, and color as to be readily legible during daylight
-- hours from a distance of 100 feet to the effect that the road is privately owned and
-- maintained and that it is not subject to public traffic regulations or control."
def noticeExempts (c : Case) : Bool :=
  c.ownerErectedNotice && c.noticeLegibleFrom100FeetInDaylight &&
    c.noticeSaysPrivateAndNotSubjectToTrafficControl

/-- True if the Vehicle Code applies to the road because of the city's or county's ordinance or resolution (P01-P04). It does NOT cover whether the department must patrol or enforce (P05). -/
-- P01/P02: the road is privately owned and maintained, held open to the public, and so
-- connects with highways that the public cannot tell it is not a highway; "Upon enactment
-- ... this code shall apply to the privately owned and maintained road, except as provided
-- in subdivision (b)."  Plainest reading: an ordinance enacted without the P04 hearing
-- and notice does not count.
def vehicleCodeAppliesToRoad (c : Case) : Bool :=
  c.ordinanceOrResolutionEnacted &&
    c.privatelyOwnedAndMaintained &&
    c.heldOpenToPublicVehicularTravel &&
    c.connectsSoPublicCannotTellNotHighway &&
    hearingOk c &&
    !noticeExempts c

#guard vehicleCodeAppliesToRoad { ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 10 } = true
#guard vehicleCodeAppliesToRoad { ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 9 } = false
#guard vehicleCodeAppliesToRoad { ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 11 } = true
#guard vehicleCodeAppliesToRoad { ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := false, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 20 } = false
#guard vehicleCodeAppliesToRoad { ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := false, noticeDaysBeforeHearing := 20 } = false
#guard vehicleCodeAppliesToRoad { privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 10 } = false
#guard vehicleCodeAppliesToRoad { ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 10, ownerErectedNotice := true, noticeLegibleFrom100FeetInDaylight := true, noticeSaysPrivateAndNotSubjectToTrafficControl := true } = false
#guard vehicleCodeAppliesToRoad { ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 10, ownerErectedNotice := true, noticeLegibleFrom100FeetInDaylight := false, noticeSaysPrivateAndNotSubjectToTrafficControl := true } = true
#guard vehicleCodeAppliesToRoad { ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := false, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 10 } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, 10 days notice (P01 P02 P04): exactly 10 days' written notice and hearing
#guard (vehicleCodeAppliesToRoad {ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 10} == true)

-- 9 days notice (P04): less than 10 days' notice
#guard (vehicleCodeAppliesToRoad {ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 9} == false)

-- 11 days notice (P04): more than 10 days
#guard (vehicleCodeAppliesToRoad {ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 11} == true)

-- no ordinance (P02): code applies only upon enactment
#guard (vehicleCodeAppliesToRoad {privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 15} == false)

-- no public hearing (P04): public hearing required
#guard (vehicleCodeAppliesToRoad {ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 15} == false)

-- no written notice (P04): written notice to owner required
#guard (vehicleCodeAppliesToRoad {ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, noticeDaysBeforeHearing := 15} == false)

-- owner sign meets all requirements (P03): ordinance does not apply to road with compliant notice
#guard (vehicleCodeAppliesToRoad {ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 10, ownerErectedNotice := true, noticeLegibleFrom100FeetInDaylight := true, noticeSaysPrivateAndNotSubjectToTrafficControl := true} == false)

-- owner sign not legible from 100 feet (P03): sign must be readily legible from 100 feet
#guard (vehicleCodeAppliesToRoad {ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 10, ownerErectedNotice := true, noticeSaysPrivateAndNotSubjectToTrafficControl := true} == true)

-- owner sign wrong content (P03): sign must say private and not subject to traffic control
#guard (vehicleCodeAppliesToRoad {ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 10, ownerErectedNotice := true, noticeLegibleFrom100FeetInDaylight := true} == true)

-- no sign erected (P03): owner must have erected the notice
#guard (vehicleCodeAppliesToRoad {ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 10, noticeLegibleFrom100FeetInDaylight := true, noticeSaysPrivateAndNotSubjectToTrafficControl := true} == true)

-- compliant sign but 9 days notice (P03 P04): both defects exclude
#guard (vehicleCodeAppliesToRoad {ordinanceOrResolutionEnacted := true, privatelyOwnedAndMaintained := true, heldOpenToPublicVehicularTravel := true, connectsSoPublicCannotTellNotHighway := true, publicHearingHeld := true, writtenNoticeOfHearingGivenToOwner := true, noticeDaysBeforeHearing := 9, ownerErectedNotice := true, noticeLegibleFrom100FeetInDaylight := true, noticeSaysPrivateAndNotSubjectToTrafficControl := true} == false)

-- nothing (P02): no ordinance
#guard (vehicleCodeAppliesToRoad {} == false)

end CaliforniaLaw.VEH.S21107_5
