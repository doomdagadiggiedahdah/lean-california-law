/-!
# Vehicle Code § 21107.7

Status: **passed**

## The law

Stats. 2013, Ch. 605, Sec. 49 (SB 752, 2013-14 session). In force from 2014-01-01.

**P01** (a) Any city or county may, by ordinance or resolution, find and declare that there are privately owned and maintained roads as described in the ordinance or resolution within the city or county that are not generally held open for use of the public for purposes of vehicular travel but, by reason of their proximity to or connection with highways, the interests of any residents residing along the roads and the motoring public will best be served by application of the provisions of this code to those roads.

**P02** No ordinance or resolution shall be enacted unless there is first filed with the city or county a petition requesting it by a majority of the owners of any privately owned and maintained road, or by at least a majority of the board of directors of a common interest development, as
defined by Section 4100 or 6534 of the Civil Code, that is responsible for maintaining the road, and without a public hearing thereon and 10 days’ prior written notice to all owners of the road or all of the owners in the development.

**P03** Upon enactment of the ordinance or resolution, the provisions of this code shall apply to the privately owned and maintained road if appropriate signs are erected at the entrance to the road of the size, shape, and color as to be readily legible during daylight hours from a distance of 100 feet, to the effect that the road is subject to the provisions of this code.

**P04** The city or county may impose reasonable conditions and may authorize the owners, or board of directors of the common interest development, to erect traffic signs, signals, markings, and devices which conform to the uniform standards and specifications adopted by the Department of Transportation.

**P05** (b) The department shall not be required to provide
patrol or enforce any provisions of this code on any privately owned and maintained road subjected to the provisions of this code under this section, except those provisions applicable to private property other than by action under this section.

**P06** (c) As used in this section, “privately owned and maintained roads” includes roads owned and maintained by a city, county, or district that are not dedicated to use by the public or are not generally held open for use of the public for purposes of vehicular travel.
-/

/-!
## Choices made where the text is open

- "10 days' prior written notice": read as at least 10 calendar days (not "more than 10", and not business days). Please confirm.
- "readily legible ... from a distance of 100 feet": read as legible at 100 feet or more. The size, shape and color wording is folded into the single "appropriate signs" fact.
- The petition may come from "a majority of the owners" or from a majority of the CID board; read as either one is enough. Whether the CID route applies only when a CID is responsible for the road is left to the facts.
- Whether a notice that reached only some owners counts is left to the fact fields (noticeDays is taken as notice to all owners).
- Does a hearing or notice defect after enactment affect the signs rule? Read as no: all conditions must hold together.
- The list of facts has no fact for whether the sign requirement ("appropriate signs") is satisfied apart from the two sign fields; assumed enough.
-/

/-!
## Points a checker marked as unclear or missing

- P02 '10 days' prior written notice' read as at least 10 days and P03 'from a distance of 100 feet' as at least 100 feet; both are fair readings and the code uses them.
- noticeDays counts notice given to all owners of the road or development; there is no fact for notice that reached only some owners, so the code can't tell full notice from partial notice. The docstring folds 'all owners' into the field.
- P04 (reasonable conditions, owner-erected traffic devices) and P05 (the department need not patrol or enforce, except provisions that apply to private property apart from this section) are not modelled.
-/

namespace CaliforniaLaw.VEH.S21107_7

/-- Facts about one road and the local action taken on it (Vehicle Code 21107.7). -/
structure Case where
  /-- The road is privately owned and maintained, including a road owned and maintained by a city, county or district that is not dedicated to public use or not generally held open for public vehicular travel (P01, P06). -/
  privateRoadWithinDefinition : Bool := false
  /-- The city or county enacted an ordinance or resolution finding and declaring that, by proximity to or connection with highways, the interests of residents and the motoring public are best served by applying the code to the road (P01). -/
  ordinanceEnacted : Bool := false
  /-- A petition requesting it was filed with the city or county before enactment by a majority of the owners of the road (P02). -/
  petitionByMajorityOfOwners : Bool := false
  /-- A petition was filed before enactment by a majority of the board of directors of a common interest development responsible for maintaining the road (P02). -/
  petitionByMajorityOfCIDBoard : Bool := false
  /-- A public hearing was held before enactment (P02). -/
  publicHearingHeld : Bool := false
  /-- Days of prior written notice given to all owners of the road (or all owners in the development) before enactment (P02). -/
  noticeDays : Nat := 0
  /-- Appropriate signs were erected at the entrance to the road saying the road is subject to the Vehicle Code (P03). -/
  signsErectedAtEntrance : Bool := false
  /-- Distance in feet from which the signs are readily legible in daylight (P03). -/
  signLegibleFeet : Nat := 0
  deriving DecidableEq, Repr

/-- Whether the provisions of the Vehicle Code apply to the road under this section (P01-P03, P06). Does NOT cover whether the Department must patrol or enforce (it need not, P05), nor the conditions a city or county may impose (P04). -/
-- P01: "Any city or county may, by ordinance or resolution, find and declare that there are privately owned and maintained roads ..."
-- P02: "No ordinance or resolution shall be enacted unless there is first filed ... a petition requesting it by a majority of the owners ... or by at least a majority of the board of directors of a common interest development ... and without a public hearing thereon and 10 days' prior written notice to all owners"
-- P03: "Upon enactment ... the provisions of this code shall apply ... if appropriate signs are erected at the entrance ... readily legible during daylight hours from a distance of 100 feet"
-- P06: "privately owned and maintained roads includes roads owned and maintained by a city, county, or district that are not dedicated ..."
-- Reading: "10 days" means at least 10; "100 feet" means at least 100 feet. Petition by owners OR by CID board.
def codeAppliesToRoad (c : Case) : Bool :=
  c.privateRoadWithinDefinition
  && c.ordinanceEnacted
  && (c.petitionByMajorityOfOwners || c.petitionByMajorityOfCIDBoard)
  && c.publicHearingHeld
  && decide (c.noticeDays ≥ 10)
  && c.signsErectedAtEntrance
  && decide (c.signLegibleFeet ≥ 100)

def testBase : Case :=
  { privateRoadWithinDefinition := true, ordinanceEnacted := true,
    petitionByMajorityOfOwners := true, publicHearingHeld := true,
    noticeDays := 10, signsErectedAtEntrance := true, signLegibleFeet := 100 }

#guard codeAppliesToRoad testBase == true
#guard codeAppliesToRoad { testBase with noticeDays := 9 } == false
#guard codeAppliesToRoad { testBase with noticeDays := 11 } == true
#guard codeAppliesToRoad { testBase with signLegibleFeet := 99 } == false
#guard codeAppliesToRoad { testBase with signLegibleFeet := 101 } == true
#guard codeAppliesToRoad { testBase with petitionByMajorityOfOwners := false } == false
#guard codeAppliesToRoad { testBase with petitionByMajorityOfOwners := false, petitionByMajorityOfCIDBoard := true } == true
#guard codeAppliesToRoad { testBase with publicHearingHeld := false } == false
#guard codeAppliesToRoad { testBase with signsErectedAtEntrance := false } == false
#guard codeAppliesToRoad { testBase with ordinanceEnacted := false } == false
#guard codeAppliesToRoad { testBase with privateRoadWithinDefinition := false } == false
#guard codeAppliesToRoad {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions met, notice exactly 10 days, signs legible at exactly 100 feet (P01 P02 P03): ordinance after owner petition, hearing, 10 days' notice, and signs legible from 100 feet
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, ordinanceEnacted := true, petitionByMajorityOfOwners := true, publicHearingHeld := true, noticeDays := 10, signsErectedAtEntrance := true, signLegibleFeet := 100} == true)

-- notice 9 days (P02): 10 days' prior written notice required
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, ordinanceEnacted := true, petitionByMajorityOfOwners := true, publicHearingHeld := true, noticeDays := 9, signsErectedAtEntrance := true, signLegibleFeet := 100} == false)

-- notice 11 days (P02): more than 10 days' notice satisfies the requirement
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, ordinanceEnacted := true, petitionByMajorityOfOwners := true, publicHearingHeld := true, noticeDays := 11, signsErectedAtEntrance := true, signLegibleFeet := 100} == true)

-- signs legible only from 99 feet (P03): signs must be readily legible from 100 feet
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, ordinanceEnacted := true, petitionByMajorityOfOwners := true, publicHearingHeld := true, noticeDays := 10, signsErectedAtEntrance := true, signLegibleFeet := 99} == false)

-- signs legible from 101 feet (P03): legible from farther than 100 feet means legible from 100 feet
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, ordinanceEnacted := true, petitionByMajorityOfOwners := true, publicHearingHeld := true, noticeDays := 10, signsErectedAtEntrance := true, signLegibleFeet := 101} == true)

-- no petition filed (P02): no ordinance may be enacted without a prior petition
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, ordinanceEnacted := true, publicHearingHeld := true, noticeDays := 10, signsErectedAtEntrance := true, signLegibleFeet := 100} == false)

-- petition by majority of CID board only (P02 P03): petition by majority of the CID board is an alternative to owners' petition
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, ordinanceEnacted := true, petitionByMajorityOfCIDBoard := true, publicHearingHeld := true, noticeDays := 10, signsErectedAtEntrance := true, signLegibleFeet := 100} == true)

-- both petitions filed (P02 P03): either petition suffices; both is fine
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, ordinanceEnacted := true, petitionByMajorityOfOwners := true, petitionByMajorityOfCIDBoard := true, publicHearingHeld := true, noticeDays := 15, signsErectedAtEntrance := true, signLegibleFeet := 200} == true)

-- no public hearing (P02): public hearing required before enactment
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, ordinanceEnacted := true, petitionByMajorityOfOwners := true, noticeDays := 10, signsErectedAtEntrance := true, signLegibleFeet := 100} == false)

-- no signs erected (P03): code applies only if signs are erected at the entrance
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, ordinanceEnacted := true, petitionByMajorityOfOwners := true, publicHearingHeld := true, noticeDays := 10, signLegibleFeet := 100} == false)

-- no ordinance enacted (P01 P03): code applies only upon enactment of the ordinance or resolution
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, petitionByMajorityOfOwners := true, publicHearingHeld := true, noticeDays := 10, signsErectedAtEntrance := true, signLegibleFeet := 100} == false)

-- road not within private-road definition (P01 P06): section applies only to privately owned and maintained roads
#guard (codeAppliesToRoad {ordinanceEnacted := true, petitionByMajorityOfOwners := true, publicHearingHeld := true, noticeDays := 10, signsErectedAtEntrance := true, signLegibleFeet := 100} == false)

-- short notice and short sign distance together (P02 P03): both requirements fail
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, ordinanceEnacted := true, petitionByMajorityOfOwners := true, publicHearingHeld := true, noticeDays := 9, signsErectedAtEntrance := true, signLegibleFeet := 99} == false)

-- nothing done (P01): no ordinance, no petition, no signs
#guard (codeAppliesToRoad {} == false)

-- zero notice days, all else met (P02): no prior written notice
#guard (codeAppliesToRoad {privateRoadWithinDefinition := true, ordinanceEnacted := true, petitionByMajorityOfCIDBoard := true, publicHearingHeld := true, noticeDays := 0, signsErectedAtEntrance := true, signLegibleFeet := 300} == false)

end CaliforniaLaw.VEH.S21107_7
