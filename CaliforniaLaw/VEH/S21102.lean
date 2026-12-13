/-!
# Vehicle Code § 21102

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** Local authorities may adopt rules and regulations by ordinance or resolution closing to vehicular traffic that portion of any street or highway crossing or dividing any school ground or grounds when in the opinion of the legislative body having jurisdiction such closing is necessary for the protection of persons attending such school or school grounds.

**P02** The closing to vehicular traffic may be limited to such hours and days as the legislative body may specify.

**P03** No such ordinance or resolution shall be effective until appropriate signs giving notice thereof are posted along the street or highway affected, nor in the case of state highways, until such ordinance or resolution is approved by the Department of Transportation.
-/

/-!
## Choices made where the text is open

- "Appropriate signs" is taken as a single yes/no fact (signsPosted); what makes signs appropriate is left to the caller.
- For state highways both signs and Department of Transportation approval are required (the "nor" is read as adding a second condition, not replacing the first).
- The section has no exact in-force date in the files; no date is modelled.
-/

namespace CaliforniaLaw.VEH.S21102

/-- A local ordinance or resolution closing a street near a school to vehicles (P01-P03). -/
structure Case where
  /-- The street or highway portion crosses or divides a school ground or grounds (P01). -/
  crossesSchoolGround : Bool := false
  /-- The legislative body with jurisdiction is of the opinion the closing is necessary to protect persons attending the school or grounds (P01). -/
  legislativeOpinionNecessary : Bool := false
  /-- The closing was adopted by ordinance or resolution (P01). -/
  adoptedByOrdinanceOrResolution : Bool := false
  /-- Appropriate signs giving notice are posted along the affected street or highway (P03). -/
  signsPosted : Bool := false
  /-- The street is a state highway (P03). -/
  isStateHighway : Bool := false
  /-- The Department of Transportation has approved the ordinance or resolution (P03). -/
  dotApproved : Bool := false
  deriving DecidableEq, Repr

/-- True if the closure is validly authorized and effective under this section (limits on hours and days,
P02, do not change the answer). Does NOT cover the legality of the opinion itself. -/
-- P01: "Local authorities may adopt rules and regulations by ordinance or resolution closing to
-- vehicular traffic that portion of any street or highway crossing or dividing any school ground
-- or grounds when in the opinion of the legislative body having jurisdiction such closing is
-- necessary for the protection of persons attending such school or school grounds."
-- P03: "No such ordinance or resolution shall be effective until appropriate signs giving notice
-- thereof are posted along the street or highway affected, nor in the case of state highways,
-- until such ordinance or resolution is approved by the Department of Transportation."
-- Signs are needed for every street; DOT approval only for state highways ("in the case of").
def closureEffective (c : Case) : Bool :=
  c.crossesSchoolGround && c.legislativeOpinionNecessary && c.adoptedByOrdinanceOrResolution
    && c.signsPosted && (!c.isStateHighway || c.dotApproved)

#guard closureEffective { crossesSchoolGround := true, legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, signsPosted := true }
#guard !closureEffective { crossesSchoolGround := true, legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, signsPosted := true, isStateHighway := true }
#guard closureEffective { crossesSchoolGround := true, legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, signsPosted := true, isStateHighway := true, dotApproved := true }
#guard !closureEffective { crossesSchoolGround := true, legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true }
#guard !closureEffective { crossesSchoolGround := true, adoptedByOrdinanceOrResolution := true, signsPosted := true }
#guard !closureEffective { legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, signsPosted := true }
#guard !closureEffective { crossesSchoolGround := true, legislativeOpinionNecessary := true, signsPosted := true }
#guard !closureEffective {}
#guard !closureEffective { crossesSchoolGround := true, legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, isStateHighway := true, dotApproved := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- ordinary street, all met (P01 P03): all P01 conditions met and signs posted; not a state highway
#guard (closureEffective {crossesSchoolGround := true, legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, signsPosted := true} == true)

-- state highway with DOT approval (P01 P03): state highway needs DOT approval, which was given
#guard (closureEffective {crossesSchoolGround := true, legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, signsPosted := true, isStateHighway := true, dotApproved := true} == true)

-- state highway without DOT approval (P03): not effective on a state highway until DOT approves
#guard (closureEffective {crossesSchoolGround := true, legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, signsPosted := true, isStateHighway := true} == false)

-- no signs posted (P03): not effective until signs posted
#guard (closureEffective {crossesSchoolGround := true, legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true} == false)

-- state highway, DOT approved, no signs (P03): signs still required
#guard (closureEffective {crossesSchoolGround := true, legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, isStateHighway := true, dotApproved := true} == false)

-- state highway, neither signs nor DOT (P03): both conditions missing
#guard (closureEffective {crossesSchoolGround := true, legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, isStateHighway := true} == false)

-- non-state street with DOT approval anyway (P03): DOT approval irrelevant but harmless off state highways
#guard (closureEffective {crossesSchoolGround := true, legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, signsPosted := true, dotApproved := true} == true)

-- street does not cross school ground (P01): power limited to portions crossing or dividing school grounds
#guard (closureEffective {legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, signsPosted := true} == false)

-- no opinion of necessity (P01): requires legislative body opinion that closing is necessary
#guard (closureEffective {crossesSchoolGround := true, adoptedByOrdinanceOrResolution := true, signsPosted := true} == false)

-- not by ordinance or resolution (P01): must be adopted by ordinance or resolution
#guard (closureEffective {crossesSchoolGround := true, legislativeOpinionNecessary := true, signsPosted := true} == false)

-- nothing (P01): no conditions met
#guard (closureEffective {} == false)

-- state highway approved and signed but no school ground (P01 P03): posting and approval do not cure missing school-ground condition
#guard (closureEffective {legislativeOpinionNecessary := true, adoptedByOrdinanceOrResolution := true, signsPosted := true, isStateHighway := true, dotApproved := true} == false)

end CaliforniaLaw.VEH.S21102
