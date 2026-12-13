/-!
# Vehicle Code § 21210

Status: **passed**

## The law

Stats. 1976, Ch. 751. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** No person shall leave a bicycle lying on its side on any sidewalk, or shall park a bicycle on a sidewalk in any other position, so that there is not an adequate path for pedestrian traffic.

**P02** Local authorities may, by ordinance or resolution, prohibit bicycle parking in designated areas of the public highway, provided that appropriate signs are erected.
-/

/-!
## Choices made where the text is open

- "Adequate path for pedestrian traffic" is left to a court or fact-finder; the header gives it as a yes/no fact.
- "Appropriate signs" is not defined; I treat `signsErected` as meaning appropriate signs were erected.
- P02 says a prohibition is permitted "provided that" signs are erected. I read the signs as a condition of the prohibition being valid, not only of its enforcement.
-/

namespace CaliforniaLaw.VEH.S21210

/-- Facts about a bicycle and local rules (VEH 21210). -/
structure Case where
  /-- The bicycle is on a sidewalk, lying on its side or parked in any other position (P01). -/
  bicycleOnSidewalk : Bool := false
  /-- An adequate path for pedestrian traffic remains (P01). -/
  adequatePedestrianPath : Bool := true
  /-- A local authority has adopted an ordinance or resolution prohibiting bicycle parking in a designated area of the public highway (P02). -/
  localProhibitionAdopted : Bool := false
  /-- Appropriate signs have been erected (P02). -/
  signsErected : Bool := false
  /-- The bicycle is parked in that designated area (P02). -/
  parkedInDesignatedArea : Bool := false
  deriving DecidableEq, Repr

/-- Does the sidewalk bicycle placement violate P01? true = yes. Does NOT cover local rules. -/
/- "No person shall leave a bicycle lying on its side on any sidewalk, or shall park a bicycle on a
   sidewalk in any other position, so that there is not an adequate path for pedestrian traffic."
   Both positions are covered, so the position does not matter; the violation needs a bicycle
   on the sidewalk and no adequate path. -/
def violatesSidewalkRule (c : Case) : Bool :=
  c.bicycleOnSidewalk && !c.adequatePedestrianPath

/-- Is the bicycle parking prohibited by a valid local ordinance under P02? true = yes. -/
/- "Local authorities may, by ordinance or resolution, prohibit bicycle parking in designated areas
   of the public highway, provided that appropriate signs are erected."
   Valid only if signs are erected; applies to a bicycle parked in the designated area. -/
def localProhibitionApplies (c : Case) : Bool :=
  c.localProhibitionAdopted && c.signsErected && c.parkedInDesignatedArea

#guard violatesSidewalkRule { bicycleOnSidewalk := true, adequatePedestrianPath := false } = true
#guard violatesSidewalkRule { bicycleOnSidewalk := true, adequatePedestrianPath := true } = false
#guard violatesSidewalkRule { bicycleOnSidewalk := false, adequatePedestrianPath := false } = false
#guard violatesSidewalkRule {} = false
#guard localProhibitionApplies { localProhibitionAdopted := true, signsErected := true, parkedInDesignatedArea := true } = true
#guard localProhibitionApplies { localProhibitionAdopted := true, signsErected := false, parkedInDesignatedArea := true } = false
#guard localProhibitionApplies { localProhibitionAdopted := false, signsErected := true, parkedInDesignatedArea := true } = false
#guard localProhibitionApplies { localProhibitionAdopted := true, signsErected := true, parkedInDesignatedArea := false } = false
#guard localProhibitionApplies {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- sidewalk blocking path (P01): no adequate path left
#guard (violatesSidewalkRule {bicycleOnSidewalk := true, adequatePedestrianPath := false} == true)

-- sidewalk path adequate (P01): adequate path remains
#guard (violatesSidewalkRule {bicycleOnSidewalk := true, adequatePedestrianPath := true} == false)

-- not on sidewalk, no path (P01): rule only covers sidewalks
#guard (violatesSidewalkRule {bicycleOnSidewalk := false, adequatePedestrianPath := false} == false)

-- defaults sidewalk (P01): not on sidewalk
#guard (violatesSidewalkRule {} == false)

-- sidewalk blocked, local stuff irrelevant (P01 P02): P01 independent of local rules
#guard (violatesSidewalkRule {bicycleOnSidewalk := true, adequatePedestrianPath := false, localProhibitionAdopted := true, signsErected := true, parkedInDesignatedArea := true} == true)

-- sidewalk ok, local prohibition (P01 P02): P01 not violated
#guard (violatesSidewalkRule {bicycleOnSidewalk := true, adequatePedestrianPath := true, localProhibitionAdopted := true, signsErected := true, parkedInDesignatedArea := true} == false)

-- local all met (P02): ordinance, signs, in area
#guard (localProhibitionApplies {localProhibitionAdopted := true, signsErected := true, parkedInDesignatedArea := true} == true)

-- local no signs (P02): signs are a proviso
#guard (localProhibitionApplies {localProhibitionAdopted := true, signsErected := false, parkedInDesignatedArea := true} == false)

-- local no ordinance (P02): no ordinance or resolution
#guard (localProhibitionApplies {localProhibitionAdopted := false, signsErected := true, parkedInDesignatedArea := true} == false)

-- local not in area (P02): prohibition only in designated area
#guard (localProhibitionApplies {localProhibitionAdopted := true, signsErected := true, parkedInDesignatedArea := false} == false)

-- local defaults (P02): nothing adopted
#guard (localProhibitionApplies {} == false)

-- local, sidewalk blocking irrelevant (P01 P02): no local ordinance
#guard (localProhibitionApplies {bicycleOnSidewalk := true, adequatePedestrianPath := false} == false)

-- local only ordinance (P02): no signs, not in area
#guard (localProhibitionApplies {localProhibitionAdopted := true} == false)

end CaliforniaLaw.VEH.S21210
