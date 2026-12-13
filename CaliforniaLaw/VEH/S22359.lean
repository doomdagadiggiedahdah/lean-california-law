/-!
# Vehicle Code § 22359

Status: **passed**

## The law

Stats. 1963, Ch. 209. In force from between 1963-01-01 and 1965-01-01 (exact day not in files).

**P01** With respect to boundary line streets and highways where portions thereof are within different jurisdictions, no ordinance adopted under Sections 22357 and 22358 shall be effective as to any such portion until all authorities having jurisdiction of the portions of the street concerned have approved the same.

**P02** This section shall not apply in the case of boundary line streets consisting of separate roadways within different jurisdictions.
-/

/-!
## Choices made where the text is open

- Reading chosen: "adopted under Sections 22357 and 22358" means adopted under either one (matches the header field name).
- Reading chosen: "all authorities having jurisdiction" means every authority over any portion of the street. The header has only one yes/no field for it.
-/

/-!
## Points a checker marked as unclear or missing

- 'Sections 22357 and 22358' is read as either section. That is the natural reading.
-/

namespace CaliforniaLaw.VEH.S22359

/-- Facts about a local speed ordinance on a boundary street (Vehicle Code 22359). -/
structure Case where
  /-- The ordinance was adopted under Section 22357 or 22358 (P01). -/
  adoptedUnder22357Or22358 : Bool := true
  /-- The street or highway is a boundary line street with portions within different jurisdictions (P01). -/
  boundaryLineStreet : Bool := false
  /-- The boundary line street consists of separate roadways within different jurisdictions (P02). -/
  separateRoadwaysInDifferentJurisdictions : Bool := false
  /-- All authorities having jurisdiction of the portions of the street concerned have approved the
      ordinance (P01). -/
  allAuthoritiesApproved : Bool := false
  deriving DecidableEq, Repr

/-- True if this section currently prevents the ordinance from being effective on the street (boundary
    street, not separate roadways, not yet approved by all authorities). Does NOT cover other
    requirements for effectiveness such as signs or surveys. -/
/- "With respect to boundary line streets and highways where portions thereof are within different jurisdictions, no ordinance
   adopted under Sections 22357 and 22358 shall be effective as to any such portion until all authorities having jurisdiction
   of the portions of the street concerned have approved the same."
   "This section shall not apply in the case of boundary line streets consisting of separate roadways within different jurisdictions."
   Reading: "22357 and 22358" is taken as "either". -/
def ordinanceBlocked (c : Case) : Bool :=
  c.adoptedUnder22357Or22358 && c.boundaryLineStreet
    && !c.separateRoadwaysInDifferentJurisdictions && !c.allAuthoritiesApproved

#guard ordinanceBlocked { boundaryLineStreet := true } = true
#guard ordinanceBlocked { boundaryLineStreet := true, allAuthoritiesApproved := true } = false
#guard ordinanceBlocked { boundaryLineStreet := true, separateRoadwaysInDifferentJurisdictions := true } = false
#guard ordinanceBlocked { boundaryLineStreet := false } = false
#guard ordinanceBlocked { boundaryLineStreet := true, adoptedUnder22357Or22358 := false } = false
#guard ordinanceBlocked { } = false
#guard ordinanceBlocked { boundaryLineStreet := true, separateRoadwaysInDifferentJurisdictions := true, allAuthoritiesApproved := true } = false
#guard ordinanceBlocked { boundaryLineStreet := true, allAuthoritiesApproved := false, adoptedUnder22357Or22358 := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- boundary street, not approved (P01): not effective until all authorities approve
#guard (ordinanceBlocked {boundaryLineStreet := true} == true)

-- boundary street, approved (P01): all approved
#guard (ordinanceBlocked {boundaryLineStreet := true, allAuthoritiesApproved := true} == false)

-- not boundary street (P01): section only covers boundary streets
#guard (ordinanceBlocked {boundaryLineStreet := false} == false)

-- separate roadways, not approved (P02): P02 excludes separate roadways
#guard (ordinanceBlocked {boundaryLineStreet := true, separateRoadwaysInDifferentJurisdictions := true} == false)

-- separate roadways, approved (P02): excluded anyway
#guard (ordinanceBlocked {boundaryLineStreet := true, separateRoadwaysInDifferentJurisdictions := true, allAuthoritiesApproved := true} == false)

-- not boundary, approved (P01): not boundary
#guard (ordinanceBlocked {boundaryLineStreet := false, allAuthoritiesApproved := true} == false)

-- not boundary, separate flag (P01 P02): not boundary
#guard (ordinanceBlocked {boundaryLineStreet := false, separateRoadwaysInDifferentJurisdictions := true} == false)

-- not boundary, separate, approved (P01 P02): not boundary
#guard (ordinanceBlocked {boundaryLineStreet := false, separateRoadwaysInDifferentJurisdictions := true, allAuthoritiesApproved := true} == false)

-- not adopted under 22357/22358 (P01): P01 only covers ordinances under 22357 and 22358
#guard (ordinanceBlocked {adoptedUnder22357Or22358 := false, boundaryLineStreet := true} == false)

-- not adopted under, approved (P01): not covered
#guard (ordinanceBlocked {adoptedUnder22357Or22358 := false, boundaryLineStreet := true, allAuthoritiesApproved := true} == false)

-- not adopted under, not boundary (P01): not covered
#guard (ordinanceBlocked {adoptedUnder22357Or22358 := false} == false)

-- explicit adopted, boundary, not approved (P01): all blocking conditions
#guard (ordinanceBlocked {adoptedUnder22357Or22358 := true, boundaryLineStreet := true, separateRoadwaysInDifferentJurisdictions := false, allAuthoritiesApproved := false} == true)

end CaliforniaLaw.VEH.S22359
