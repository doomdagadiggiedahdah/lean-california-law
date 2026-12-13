/-!
# Vehicle Code § 21114

Status: **passed**

## The law

Stats. 1963, Ch. 537. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** If a local authority finds that a city street or county road under its jurisdiction adjacent to an airport has been specifically designed and constructed, with the prior approval of the local authority, so as to safely permit the use thereof by regular vehicular traffic and also the taxiing of aircraft thereon between the airport and the place where such aircraft are hangared or tied down, the local authority may by resolution or ordinance designate such street or road or portion thereof for such combined use and prescribe rules and regulations therefor which shall have the force of law.

**P02** No such street or road shall be so designated for a distance of more than one-half mile from the airport, provided, the finding of the local authority in this respect shall be conclusive.

**P03** Upon such designation becoming effective, it shall be the sole responsibility of the local authority to enforce the provisions of the Vehicle Code and all rules and regulations adopted by it upon such street or road.

**P04** Upon such designation becoming effective it shall be lawful to taxi aircraft upon such street or road in accordance with the rules and regulations prescribed as aforesaid and said aircraft need not be licensed under this code or comply with other provisions thereof.
-/

/-!
## Choices made where the text is open

- P02 says the authority's finding on distance is "conclusive". I took distanceFromAirportFeet as that finding, and allowed designation up to and including 2640 feet. Could "conclusive" instead mean the authority's finding that the designated portion is within half a mile cannot be challenged, whatever the true distance?
- P04 says "such designation", so I required only designationEffective plus taxiing in accordance with the rules. I did not re-check mayDesignate. Should an effective designation that did not meet the P01 or P02 conditions still give the exemption?
- "Portion thereof" in P01 and "a distance of more than one-half mile" in P02: I assumed the distance is measured along the road from the airport, as the header says.
- Whether P04's exemption applies when a designation has become effective but the conditions for designating (finding, adjacency, half-mile limit) were not met; such cases are left out.
-/

/-!
## Points a checker marked as unclear or missing

- P02 makes the local authority's distance finding conclusive. The code treats distanceFromAirportFeet as that finding and caps it at 2640 feet inclusive, which matches 'not more than one-half mile'. Distances are whole feet, so fractions of a foot are lost; this cannot matter in practice.
- aircraftExemptFromVehicleCode does not check that the designation was validly made (mayDesignate). It trusts designationEffective. P03 (sole enforcement responsibility) is not modelled.
-/

namespace CaliforniaLaw.VEH.S21114

/-- Facts about a street or road near an airport (Vehicle Code 21114). -/
structure Case where
  /-- True if the road is a city street or county road under the local authority's jurisdiction (P01). -/
  underLocalAuthorityJurisdiction : Bool := true
  /-- True if the road is adjacent to an airport (P01). -/
  adjacentToAirport : Bool := true
  /-- True if the local authority finds the road was specifically designed and constructed, with its prior approval, to safely permit regular vehicular traffic and also taxiing of aircraft between the airport and hangar or tie-down places (P01). -/
  authorityFindsDesignedForCombinedUse : Bool := false
  /-- Length in feet of the portion of road proposed for designation, measured from the airport (P02). One-half mile is 2640 feet. The authority's finding on this distance is conclusive. -/
  distanceFromAirportFeet : Nat := 0
  /-- True if the designation (by resolution or ordinance) has become effective (P03, P04). -/
  designationEffective : Bool := false
  /-- True if the aircraft is taxied on the road in accordance with the authority's rules and regulations (P04). -/
  taxiingInAccordanceWithRules : Bool := false
  deriving DecidableEq, Repr

/-- Whether the local authority may designate the road (or portion) for combined vehicle and aircraft taxi use (P01, P02). Does not cover the rules it may make. -/
/- P01: "If a local authority finds that a city street or county road under its jurisdiction
   adjacent to an airport has been specifically designed and constructed, with the prior approval
   of the local authority, so as to safely permit the use thereof by regular vehicular traffic and
   also the taxiing of aircraft ... the local authority may by resolution or ordinance designate
   such street or road or portion thereof for such combined use".
   P02: "No such street or road shall be so designated for a distance of more than one-half mile
   from the airport, provided, the finding of the local authority in this respect shall be
   conclusive."
   Reading chosen: distanceFromAirportFeet is the authority's (conclusive) finding; the limit is
   2640 feet inclusive. -/
def mayDesignate (c : Case) : Bool :=
  c.underLocalAuthorityJurisdiction && c.adjacentToAirport && c.authorityFindsDesignedForCombinedUse
    && decide (c.distanceFromAirportFeet ≤ 2640)

/-- Whether taxiing the aircraft on the road is lawful without the aircraft being licensed under the Vehicle Code or complying with its other provisions (P04). -/
/- P04: "Upon such designation becoming effective it shall be lawful to taxi aircraft upon such
   street or road in accordance with the rules and regulations prescribed as aforesaid and said
   aircraft need not be licensed under this code or comply with other provisions thereof." -/
def aircraftExemptFromVehicleCode (c : Case) : Bool :=
  c.designationEffective && c.taxiingInAccordanceWithRules

#guard mayDesignate { authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 2640 } == true
#guard mayDesignate { authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 2641 } == false
#guard mayDesignate { authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 2639 } == true
#guard mayDesignate { authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 0 } == true
#guard mayDesignate { distanceFromAirportFeet := 100 } == false
#guard mayDesignate { authorityFindsDesignedForCombinedUse := true, adjacentToAirport := false } == false
#guard mayDesignate { authorityFindsDesignedForCombinedUse := true, underLocalAuthorityJurisdiction := false } == false
#guard aircraftExemptFromVehicleCode { designationEffective := true, taxiingInAccordanceWithRules := true } == true
#guard aircraftExemptFromVehicleCode { designationEffective := false, taxiingInAccordanceWithRules := true } == false
#guard aircraftExemptFromVehicleCode { designationEffective := true, taxiingInAccordanceWithRules := false } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- designate at half mile (P01 P02): not more than one-half mile
#guard (mayDesignate {authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 2640} == true)

-- designate one foot over half mile (P02): more than one-half mile
#guard (mayDesignate {authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 2641} == false)

-- designate one foot under (P02): under half mile
#guard (mayDesignate {authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 2639} == true)

-- designate short distance (P01): all conditions met
#guard (mayDesignate {authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 500} == true)

-- designate one mile (P02): over half mile
#guard (mayDesignate {authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 5280} == false)

-- no finding (P01): authority must find road designed for combined use
#guard (mayDesignate {authorityFindsDesignedForCombinedUse := false, distanceFromAirportFeet := 500} == false)

-- not under jurisdiction (P01): street must be under its jurisdiction
#guard (mayDesignate {underLocalAuthorityJurisdiction := false, authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 500} == false)

-- not adjacent to airport (P01): must be adjacent to an airport
#guard (mayDesignate {adjacentToAirport := false, authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 500} == false)

-- exempt when effective and per rules (P04): lawful to taxi, need not be licensed
#guard (aircraftExemptFromVehicleCode {authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 500, designationEffective := true, taxiingInAccordanceWithRules := true} == true)

-- not effective (P04): only upon designation becoming effective
#guard (aircraftExemptFromVehicleCode {authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 500, designationEffective := false, taxiingInAccordanceWithRules := true} == false)

-- not per rules (P04): must be in accordance with the rules
#guard (aircraftExemptFromVehicleCode {authorityFindsDesignedForCombinedUse := true, distanceFromAirportFeet := 500, designationEffective := true, taxiingInAccordanceWithRules := false} == false)

-- neither (P04): no designation
#guard (aircraftExemptFromVehicleCode {} == false)

end CaliforniaLaw.VEH.S21114
