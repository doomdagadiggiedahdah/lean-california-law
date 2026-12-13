/-!
# Vehicle Code § 22507.6

Status: **passed**

## The law

Stats. 1982, Ch. 466, Sec. 115. In force from between 1982-01-01 and 1984-01-01 (exact day not in files).

**P01** Local authorities may, by ordinance or resolution, prohibit or restrict the parking or standing of vehicles on designated streets or highways, or portions thereof, for the purpose of street sweeping.

**P02** No ordinance or resolution relating to the parking or standing of commercial vehicles in a residential district shall be effective with respect to any commercial vehicle making pickups or deliveries of goods, wares, or merchandise from or to any building or structure located on the restricted street or highway, or for the purpose of delivering materials to be used in the repair, alteration, remodeling, or reconstruction of any building or structure for
which a building permit has previously been obtained.

**P03** No such ordinance or resolution shall be effective until the street or highway, or portion thereof, has been sign-posted in accordance with the uniform standards and specifications of the Department of Transportation, or local authorities have caused to be posted in a conspicuous place at each entrance to the street a notice not less than 17 inches by 22 inches in size, with lettering not less than one inch in height, setting forth the day or days and hours parking is prohibited.

**P04** As used in this section, “entrance” means the intersection of any street or streets comprising an area of restricted parking for street-sweeping purposes on the same day or days and hours with another street or highway not subject to such a parking restriction, or subject to parking restrictions on different days and hours.
-/

/-!
## Choices made where the text is open

- An empty entrances list is read as "no notice posted", so the notice alternative fails; a person should confirm that a restricted area with no entrance is not meant to count as vacuously posted.
- P02's second alternative ("or for the purpose of delivering materials ...") is read as also limited to commercial vehicles in a residential district; the text could be read to apply to any vehicle or district.
- The notice size is read as 17 by 22 inches with either side matched to either dimension; lettering at least one inch.
- Whether an entrance is correctly identified under P04 is a fact supplied by the caller; the header has no way to check it.
- No DOT signs and an empty list of entrances: whether a notice "at each entrance" is satisfied vacuously.
- Whether P02 reaches a general street-sweeping ordinance at all (it speaks of ordinances "relating to the parking or standing of commercial vehicles"); tests follow the header, which applies it.
-/

/-!
## Points a checker marked as unclear or missing

- In P02, 'located on the restricted street' could also attach to the building in the permitted-work alternative. The code does not require it, which is a fair reading.
- The code applies P02 to street-sweeping ordinances that cover all vehicles. The text speaks of an ordinance 'relating to the parking or standing of commercial vehicles', and the code's reading is a fair one.
- An empty entrance list counts as no notice posted. If an area truly had no 'entrance' under P04, the outcome is debatable.
- Whether the entrances list really holds every P04 entrance (intersections with unrestricted streets, or streets restricted on different days/hours) is left to the user.
-/

namespace CaliforniaLaw.VEH.S22507_6

/-- One entrance to the restricted street area (P03, P04). An "entrance" is the intersection of a
street in the street-sweeping area (same days and hours) with another street or highway that is not
restricted, or is restricted on different days and hours. -/
structure Entrance where
  /-- A notice is posted at this entrance (P03). -/
  noticePosted : Bool := false
  /-- The notice is in a conspicuous place (P03). -/
  conspicuous : Bool := false
  /-- Notice size, one side, in tenths of an inch (P03: not less than 17 by 22 inches; either side may be matched to either dimension). -/
  noticeSideATenthsInch : Nat := 0
  /-- Notice size, the other side, in tenths of an inch (P03). -/
  noticeSideBTenthsInch : Nat := 0
  /-- Height of the lettering in tenths of an inch (P03: not less than one inch). -/
  letteringHeightTenthsInch : Nat := 0
  /-- The notice sets out the day or days and hours parking is prohibited (P03). -/
  statesDaysAndHours : Bool := false
  deriving DecidableEq, Repr

/-- The facts of one street-sweeping parking restriction and one vehicle. -/
structure Case where
  /-- The restriction was adopted by a local authority by ordinance or resolution (P01). -/
  adoptedByLocalAuthority : Bool := false
  /-- The restriction is for the purpose of street sweeping on designated streets or highways (P01). -/
  forStreetSweeping : Bool := false
  /-- The street or portion has been sign-posted per the uniform standards and specifications of the Department of Transportation (P03). -/
  signPostedToDotStandards : Bool := false
  /-- Every entrance to the restricted street area (P03, P04). Used only for the notice alternative. -/
  entrances : List Entrance := []
  /-- The vehicle in question is a commercial vehicle (P02). -/
  isCommercialVehicle : Bool := false
  /-- The restricted street is in a residential district (P02). -/
  inResidentialDistrict : Bool := false
  /-- The vehicle is making pickups or deliveries of goods, wares or merchandise from or to a building or structure on the restricted street or highway (P02). -/
  makingPickupOrDeliveryAtBuildingOnStreet : Bool := false
  /-- The vehicle is delivering materials for repair, alteration, remodeling or reconstruction of a building or structure for which a building permit was previously obtained (P02). -/
  deliveringMaterialsForPermittedWork : Bool := false
  deriving DecidableEq, Repr

-- "a notice not less than 17 inches by 22 inches in size, with lettering not less than one inch in
-- height, setting forth the day or days and hours parking is prohibited" posted "in a conspicuous
-- place". Sizes in tenths of an inch: 170 by 220, either side matching either dimension.
def entranceOk (e : Entrance) : Bool :=
  e.noticePosted && e.conspicuous &&
  ((decide (170 ≤ e.noticeSideATenthsInch) && decide (220 ≤ e.noticeSideBTenthsInch)) ||
   (decide (220 ≤ e.noticeSideATenthsInch) && decide (170 ≤ e.noticeSideBTenthsInch))) &&
  decide (10 ≤ e.letteringHeightTenthsInch) && e.statesDaysAndHours

/-- Whether the restriction has become effective at all (P01, P03): adopted for street sweeping and
either sign-posted to DOT standards or a compliant notice posted at each entrance. Does NOT cover the
commercial-vehicle exception, nor whether any vehicle actually violated it. -/
-- "Local authorities may, by ordinance or resolution, prohibit or restrict the parking or standing of
-- vehicles on designated streets or highways ... for the purpose of street sweeping."
-- "No such ordinance or resolution shall be effective until the street or highway, or portion
-- thereof, has been sign-posted in accordance with the uniform standards and specifications of the
-- Department of Transportation, or local authorities have caused to be posted in a conspicuous place
-- at each entrance to the street a notice ..."
-- An empty entrance list is read as no notice posted anywhere (not vacuously true).
def restrictionEffective (c : Case) : Bool :=
  c.adoptedByLocalAuthority && c.forStreetSweeping &&
  (c.signPostedToDotStandards || (!c.entrances.isEmpty && c.entrances.all entranceOk))

/-- Whether the restriction is effective against this vehicle: `restrictionEffective` and the P02
commercial-vehicle exception (residential district delivery/pickup or permitted-work materials) does not
apply. Does NOT cover penalties or fines. -/
-- "No ordinance or resolution relating to the parking or standing of commercial vehicles in a
-- residential district shall be effective with respect to any commercial vehicle making pickups or
-- deliveries of goods, wares, or merchandise from or to any building or structure located on the
-- restricted street or highway, or for the purpose of delivering materials to be used in the repair,
-- alteration, remodeling, or reconstruction of any building or structure for which a building permit
-- has previously been obtained."
-- Both alternatives are read as limited to commercial vehicles in a residential district.
def effectiveAgainstVehicle (c : Case) : Bool :=
  restrictionEffective c &&
  !(c.isCommercialVehicle && c.inResidentialDistrict &&
    (c.makingPickupOrDeliveryAtBuildingOnStreet || c.deliveringMaterialsForPermittedWork))

def goodEntrance : Entrance :=
  { noticePosted := true, conspicuous := true, noticeSideATenthsInch := 170,
    noticeSideBTenthsInch := 220, letteringHeightTenthsInch := 10, statesDaysAndHours := true }

def swept : Case := { adoptedByLocalAuthority := true, forStreetSweeping := true }

#guard restrictionEffective { swept with signPostedToDotStandards := true }
#guard !restrictionEffective swept
#guard !restrictionEffective { signPostedToDotStandards := true, forStreetSweeping := true }
#guard !restrictionEffective { signPostedToDotStandards := true, adoptedByLocalAuthority := true }
#guard restrictionEffective { swept with entrances := [goodEntrance] }
#guard restrictionEffective { swept with entrances := [goodEntrance, goodEntrance] }
#guard !restrictionEffective { swept with entrances := [] }
#guard restrictionEffective
  { swept with entrances := [{ goodEntrance with noticeSideATenthsInch := 220, noticeSideBTenthsInch := 170 }] }
#guard !restrictionEffective
  { swept with entrances := [{ goodEntrance with noticeSideATenthsInch := 169 }] }
#guard !restrictionEffective
  { swept with entrances := [{ goodEntrance with noticeSideBTenthsInch := 219 }] }
#guard !restrictionEffective
  { swept with entrances := [{ goodEntrance with letteringHeightTenthsInch := 9 }] }
#guard !restrictionEffective { swept with entrances := [goodEntrance, { goodEntrance with conspicuous := false }] }
#guard !restrictionEffective { swept with entrances := [{ goodEntrance with statesDaysAndHours := false }] }
#guard effectiveAgainstVehicle { swept with signPostedToDotStandards := true }
#guard !effectiveAgainstVehicle
  { swept with signPostedToDotStandards := true, isCommercialVehicle := true,
               inResidentialDistrict := true, makingPickupOrDeliveryAtBuildingOnStreet := true }
#guard !effectiveAgainstVehicle
  { swept with signPostedToDotStandards := true, isCommercialVehicle := true,
               inResidentialDistrict := true, deliveringMaterialsForPermittedWork := true }
#guard effectiveAgainstVehicle
  { swept with signPostedToDotStandards := true, isCommercialVehicle := true,
               makingPickupOrDeliveryAtBuildingOnStreet := true }
#guard effectiveAgainstVehicle
  { swept with signPostedToDotStandards := true, isCommercialVehicle := true, inResidentialDistrict := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- adopted, sweeping, DOT signs (P01 P03): sign-posted to DOT standards satisfies P03
#guard (restrictionEffective {adoptedByLocalAuthority := true, forStreetSweeping := true, signPostedToDotStandards := true} == true)

-- not adopted by local authority (P01): P01 power is for local authorities by ordinance or resolution
#guard (restrictionEffective {adoptedByLocalAuthority := false, forStreetSweeping := true, signPostedToDotStandards := true} == false)

-- not for street sweeping (P01): P01 purpose is street sweeping
#guard (restrictionEffective {adoptedByLocalAuthority := true, forStreetSweeping := false, signPostedToDotStandards := true} == false)

-- notice exactly 17x22, letters 1 inch (P03 P04): not less than 17 by 22 and one inch: exactly at limits passes
#guard (restrictionEffective {adoptedByLocalAuthority := true, forStreetSweeping := true, entrances := [{noticePosted := true, conspicuous := true, noticeSideATenthsInch := 170, noticeSideBTenthsInch := 220, letteringHeightTenthsInch := 10, statesDaysAndHours := true}]} == true)

-- notice 22x17 orientation (P03): same size notice turned around
#guard (restrictionEffective {adoptedByLocalAuthority := true, forStreetSweeping := true, entrances := [{noticePosted := true, conspicuous := true, noticeSideATenthsInch := 220, noticeSideBTenthsInch := 170, letteringHeightTenthsInch := 10, statesDaysAndHours := true}]} == true)

-- notice 16.9x22 (P03): one side under 17 inches
#guard (restrictionEffective {adoptedByLocalAuthority := true, forStreetSweeping := true, entrances := [{noticePosted := true, conspicuous := true, noticeSideATenthsInch := 169, noticeSideBTenthsInch := 220, letteringHeightTenthsInch := 10, statesDaysAndHours := true}]} == false)

-- notice 20x20 (P03): no side reaches 22 inches
#guard (restrictionEffective {adoptedByLocalAuthority := true, forStreetSweeping := true, entrances := [{noticePosted := true, conspicuous := true, noticeSideATenthsInch := 200, noticeSideBTenthsInch := 200, letteringHeightTenthsInch := 10, statesDaysAndHours := true}]} == false)

-- notice 17.1x22.1, letters 1.1 (P03): over all minimums
#guard (restrictionEffective {adoptedByLocalAuthority := true, forStreetSweeping := true, entrances := [{noticePosted := true, conspicuous := true, noticeSideATenthsInch := 171, noticeSideBTenthsInch := 221, letteringHeightTenthsInch := 11, statesDaysAndHours := true}]} == true)

-- lettering 0.9 inch (P03): lettering under one inch
#guard (restrictionEffective {adoptedByLocalAuthority := true, forStreetSweeping := true, entrances := [{noticePosted := true, conspicuous := true, noticeSideATenthsInch := 170, noticeSideBTenthsInch := 220, letteringHeightTenthsInch := 9, statesDaysAndHours := true}]} == false)

-- notice not conspicuous (P03): must be posted in a conspicuous place
#guard (restrictionEffective {adoptedByLocalAuthority := true, forStreetSweeping := true, entrances := [{noticePosted := true, conspicuous := false, noticeSideATenthsInch := 170, noticeSideBTenthsInch := 220, letteringHeightTenthsInch := 10, statesDaysAndHours := true}]} == false)

-- notice omits days and hours (P03): notice must set forth days and hours
#guard (restrictionEffective {adoptedByLocalAuthority := true, forStreetSweeping := true, entrances := [{noticePosted := true, conspicuous := true, noticeSideATenthsInch := 170, noticeSideBTenthsInch := 220, letteringHeightTenthsInch := 10, statesDaysAndHours := false}]} == false)

-- one of two entrances lacks notice (P03 P04): notice required at each entrance
#guard (restrictionEffective {adoptedByLocalAuthority := true, forStreetSweeping := true, entrances := [{noticePosted := true, conspicuous := true, noticeSideATenthsInch := 170, noticeSideBTenthsInch := 220, letteringHeightTenthsInch := 10, statesDaysAndHours := true}, {}]} == false)

-- both entrances have notices (P03 P04): every entrance compliant
#guard (restrictionEffective {adoptedByLocalAuthority := true, forStreetSweeping := true, entrances := [{noticePosted := true, conspicuous := true, noticeSideATenthsInch := 170, noticeSideBTenthsInch := 220, letteringHeightTenthsInch := 10, statesDaysAndHours := true}, {noticePosted := true, conspicuous := true, noticeSideATenthsInch := 300, noticeSideBTenthsInch := 400, letteringHeightTenthsInch := 20, statesDaysAndHours := true}]} == true)

-- commercial residential pickup exempt (P02): P02 not effective against commercial pickups/deliveries in residential district
#guard (effectiveAgainstVehicle {adoptedByLocalAuthority := true, forStreetSweeping := true, signPostedToDotStandards := true, isCommercialVehicle := true, inResidentialDistrict := true, makingPickupOrDeliveryAtBuildingOnStreet := true} == false)

-- commercial residential permitted-work materials exempt (P02): P02 materials for permitted building work
#guard (effectiveAgainstVehicle {adoptedByLocalAuthority := true, forStreetSweeping := true, signPostedToDotStandards := true, isCommercialVehicle := true, inResidentialDistrict := true, deliveringMaterialsForPermittedWork := true} == false)

-- commercial residential no delivery (P02): neither P02 purpose applies
#guard (effectiveAgainstVehicle {adoptedByLocalAuthority := true, forStreetSweeping := true, signPostedToDotStandards := true, isCommercialVehicle := true, inResidentialDistrict := true} == true)

-- non-commercial vehicle delivering (P02): P02 only protects commercial vehicles
#guard (effectiveAgainstVehicle {adoptedByLocalAuthority := true, forStreetSweeping := true, signPostedToDotStandards := true, isCommercialVehicle := false, inResidentialDistrict := true, makingPickupOrDeliveryAtBuildingOnStreet := true} == true)

-- commercial pickup outside residential district (P02): P02 limited to residential district
#guard (effectiveAgainstVehicle {adoptedByLocalAuthority := true, forStreetSweeping := true, signPostedToDotStandards := true, isCommercialVehicle := true, inResidentialDistrict := false, makingPickupOrDeliveryAtBuildingOnStreet := true} == true)

-- restriction not effective at all (P01 P03): no signs and no compliant notice
#guard (effectiveAgainstVehicle {adoptedByLocalAuthority := true, forStreetSweeping := true, signPostedToDotStandards := false, entrances := [{}]} == false)

end CaliforniaLaw.VEH.S22507_6
