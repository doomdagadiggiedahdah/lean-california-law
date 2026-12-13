/-!
# Vehicle Code § 21360

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Local authorities in their respective jurisdictions may, within the reasonable exercise of their police power and subject to Section 21353, place and maintain official traffic control devices to regulate traffic at the intersection of a highway and a private road or driveway.

**P02** Official traffic control devices may be erected at or near such intersection, except no such device shall be erected upon a private road or driveway without consent of the owner thereof.

**P03** When official traffic control devices are installed and in operation, the private road or driveway shall be deemed a highway only for the purpose of determining the existence and location of an
intersection.
-/

/-!
## Choices made where the text is open

- A device placed somewhere other than at or near the intersection or on the private road is treated as not authorised by this section (P02 does not say). Please confirm.
- deemedHighway does not also require that the intersection be one between a highway and a private road. P03 refers to "the private road or driveway", which I read as the one in P01. Please confirm.
- The list of facts has no fact for whether the device is installed under this section. deemedHighway relies on the "installed and operating" flag alone.
- Site `elsewhere` (neither at/near the intersection nor on the private road): P02 permits erection "at or near" the intersection but does not expressly forbid other sites; left out.
- `deemedHighway` when `intersectionOfHighwayAndPrivateRoad` is false but devices are installed and the purpose is intersection determination: P03 presupposes the P01 intersection; left out.
- Whether P03 deeming requires that the devices were lawfully placed under P01/P02; left out.
-/

/-!
## Points a checker marked as unclear or missing

- a site 'elsewhere' (not at or near the intersection) returns false; the section only authorizes at/near placement, so treating it as not authorized by this section is a fair reading.
-/

namespace CaliforniaLaw.VEH.S21360

/-- Where a proposed traffic control device would stand (VEH 21360 P02). -/
inductive DeviceSite where
  /-- At or near the intersection, not on the private road or driveway. -/
  | atOrNearIntersection
  /-- Upon the private road or driveway. -/
  | onPrivateRoadOrDriveway
  /-- Anywhere else. -/
  | elsewhere
  deriving DecidableEq, Repr

/-- Facts about placing an official traffic control device (VEH 21360). -/
structure Case where
  /-- The actor is a local authority acting in its own jurisdiction (P01). -/
  isLocalAuthorityInJurisdiction : Bool := false
  /-- The intersection is between a highway and a private road or driveway (P01). -/
  intersectionOfHighwayAndPrivateRoad : Bool := false
  /-- The placement is within the reasonable exercise of police power (P01). -/
  reasonablePolicePower : Bool := false
  /-- The placement complies with Section 21353 (P01). -/
  complies21353 : Bool := false
  /-- Where the device would be placed (P02). -/
  site : DeviceSite := DeviceSite.atOrNearIntersection
  /-- The owner of the private road or driveway has consented (P02). -/
  ownerConsent : Bool := false
  /-- The devices are installed and in operation (P03). -/
  devicesInstalledAndOperating : Bool := false
  /-- The question asked is whether the private road or driveway counts as a highway for the purpose of determining the existence and location of an intersection (P03). -/
  purposeIsIntersectionDetermination : Bool := false
  deriving DecidableEq, Repr

/-- True if the local authority may place and maintain the device (P01, P02). Does NOT cover other legal limits. -/
-- "Local authorities in their respective jurisdictions may, within the reasonable exercise of
-- their police power and subject to Section 21353, place and maintain official traffic control
-- devices to regulate traffic at the intersection of a highway and a private road or driveway."
-- "Official traffic control devices may be erected at or near such intersection, except no such
-- device shall be erected upon a private road or driveway without consent of the owner thereof."
-- Reading: the "except" attaches to placement on the private road only; a site elsewhere
-- is not authorised by this section.
def mayPlaceDevice (c : Case) : Bool :=
  c.isLocalAuthorityInJurisdiction && c.intersectionOfHighwayAndPrivateRoad
    && c.reasonablePolicePower && c.complies21353
    && (match c.site with
        | DeviceSite.atOrNearIntersection => true
        | DeviceSite.onPrivateRoadOrDriveway => c.ownerConsent
        | DeviceSite.elsewhere => false)

/-- True if the private road or driveway is deemed a highway (P03: only for determining existence and location of an intersection, and only while devices are installed and operating). -/
-- "When official traffic control devices are installed and in operation, the private road or
-- driveway shall be deemed a highway only for the purpose of determining the existence and
-- location of an intersection."
def deemedHighway (c : Case) : Bool :=
  c.devicesInstalledAndOperating && c.purposeIsIntersectionDetermination

def okCase : Case :=
  { isLocalAuthorityInJurisdiction := true, intersectionOfHighwayAndPrivateRoad := true,
    reasonablePolicePower := true, complies21353 := true }

#guard mayPlaceDevice okCase == true
#guard mayPlaceDevice { okCase with site := DeviceSite.onPrivateRoadOrDriveway } == false
#guard mayPlaceDevice { okCase with site := DeviceSite.onPrivateRoadOrDriveway, ownerConsent := true } == true
#guard mayPlaceDevice { okCase with site := DeviceSite.elsewhere, ownerConsent := true } == false
#guard mayPlaceDevice { okCase with complies21353 := false } == false
#guard mayPlaceDevice { okCase with reasonablePolicePower := false } == false
#guard mayPlaceDevice { okCase with isLocalAuthorityInJurisdiction := false } == false
#guard mayPlaceDevice { okCase with intersectionOfHighwayAndPrivateRoad := false } == false
#guard deemedHighway { devicesInstalledAndOperating := true, purposeIsIntersectionDetermination := true } == true
#guard deemedHighway { devicesInstalledAndOperating := true } == false
#guard deemedHighway { purposeIsIntersectionDetermination := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all P01 conditions, device at intersection, no consent needed (P01 P02): local authority may place devices at or near the intersection; consent only needed on the private road
#guard (mayPlaceDevice {isLocalAuthorityInJurisdiction := true, intersectionOfHighwayAndPrivateRoad := true, reasonablePolicePower := true, complies21353 := true, site := DeviceSite.atOrNearIntersection} == true)

-- not a local authority in its jurisdiction (P01): power given to local authorities in their jurisdictions
#guard (mayPlaceDevice {isLocalAuthorityInJurisdiction := false, intersectionOfHighwayAndPrivateRoad := true, reasonablePolicePower := true, complies21353 := true, site := DeviceSite.atOrNearIntersection} == false)

-- not a highway/private road intersection (P01): power is for the intersection of a highway and a private road or driveway
#guard (mayPlaceDevice {isLocalAuthorityInJurisdiction := true, intersectionOfHighwayAndPrivateRoad := false, reasonablePolicePower := true, complies21353 := true, site := DeviceSite.atOrNearIntersection} == false)

-- outside reasonable police power (P01): must be within reasonable exercise of police power
#guard (mayPlaceDevice {isLocalAuthorityInJurisdiction := true, intersectionOfHighwayAndPrivateRoad := true, reasonablePolicePower := false, complies21353 := true, site := DeviceSite.atOrNearIntersection} == false)

-- not complying with 21353 (P01): subject to Section 21353
#guard (mayPlaceDevice {isLocalAuthorityInJurisdiction := true, intersectionOfHighwayAndPrivateRoad := true, reasonablePolicePower := true, complies21353 := false, site := DeviceSite.atOrNearIntersection} == false)

-- on private road without owner consent (P02): no device upon a private road without owner consent
#guard (mayPlaceDevice {isLocalAuthorityInJurisdiction := true, intersectionOfHighwayAndPrivateRoad := true, reasonablePolicePower := true, complies21353 := true, site := DeviceSite.onPrivateRoadOrDriveway, ownerConsent := false} == false)

-- on private road with owner consent (P01 P02): consent removes the exception
#guard (mayPlaceDevice {isLocalAuthorityInJurisdiction := true, intersectionOfHighwayAndPrivateRoad := true, reasonablePolicePower := true, complies21353 := true, site := DeviceSite.onPrivateRoadOrDriveway, ownerConsent := true} == true)

-- at intersection with consent also given (P01 P02): all conditions met
#guard (mayPlaceDevice {isLocalAuthorityInJurisdiction := true, intersectionOfHighwayAndPrivateRoad := true, reasonablePolicePower := true, complies21353 := true, site := DeviceSite.atOrNearIntersection, ownerConsent := true} == true)

-- consent but not local authority (P01 P02): owner consent does not supply the local authority power
#guard (mayPlaceDevice {isLocalAuthorityInJurisdiction := false, intersectionOfHighwayAndPrivateRoad := true, reasonablePolicePower := true, complies21353 := true, site := DeviceSite.onPrivateRoadOrDriveway, ownerConsent := true} == false)

-- deemed highway: installed, operating, intersection purpose (P03): deemed a highway for determining existence and location of intersection
#guard (deemedHighway {intersectionOfHighwayAndPrivateRoad := true, devicesInstalledAndOperating := true, purposeIsIntersectionDetermination := true} == true)

-- installed but other purpose (P03): only for the intersection purpose
#guard (deemedHighway {intersectionOfHighwayAndPrivateRoad := true, devicesInstalledAndOperating := true, purposeIsIntersectionDetermination := false} == false)

-- intersection purpose but devices not installed/operating (P03): only when devices installed and in operation
#guard (deemedHighway {intersectionOfHighwayAndPrivateRoad := true, devicesInstalledAndOperating := false, purposeIsIntersectionDetermination := true} == false)

-- neither installed nor intersection purpose (P03): both conditions missing
#guard (deemedHighway {intersectionOfHighwayAndPrivateRoad := true, devicesInstalledAndOperating := false, purposeIsIntersectionDetermination := false} == false)

end CaliforniaLaw.VEH.S21360
