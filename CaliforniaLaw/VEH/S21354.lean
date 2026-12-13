/-!
# Vehicle Code § 21354

Status: **passed**

## The law

Stats. 1959, Ch. 3. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Subject to the provisions of Section 21353, a local authority may designate any highway under its jurisdiction as a through highway and may erect stop signs at entrances thereto or may designate any intersection under its exclusive jurisdiction as a stop intersection and erect stop signs at one or more entrances thereto.
-/

/-!
## Choices made where the text is open

- Section 21353 is not in the text I was given; I relied only on the header facts (state-highway stops need Department of Transportation permission). Please confirm the header is complete.
- Whether the authority may still designate when signs are not at entrances: I required signs at entrances (the text only permits signs "at entrances"). For a stop intersection, "one or more entrances" is covered by the single signsAtEntrances fact.
- "Its jurisdiction" (highway) versus "its exclusive jurisdiction" (intersection) are kept as separate header facts.
- Any case with stopsStateHighwayTraffic = true (with or without Department permission): the section only says "subject to the provisions of Section 21353" and does not state what 21353 requires.
-/

/-!
## Points a checker marked as unclear or missing

- P01 grants designation ('may designate') and signs ('may erect stop signs') as separate permissive powers. The code joins them in one Bool and requires signsAtEntrances, so a designation without signs at entrances returns false. The function is named and documented as designation AND signing, so this is a fair choice of question, but the code cannot express designation alone.
- 'one or more entrances' for intersections and 'entrances' for through highways are both reduced to a single signsAtEntrances flag. Nothing in the text turns on the count beyond at least one.
- The section's text does not give the content of Section 21353. The code takes it to mean 'stops on state-highway traffic need Department of Transportation permission'. That cannot be checked against the section's text, and any other limit in 21353 cannot be expressed.
-/

namespace CaliforniaLaw.VEH.S21354

/-- Kind of designation a local authority makes (P01). -/
inductive Designation where
  | throughHighway
  | stopIntersection
  | none
  deriving DecidableEq, Repr

/-- Facts about a local authority's stop signs. -/
structure Case where
  /-- The actor is a local authority (P01). -/
  isLocalAuthority : Bool := true
  /-- Designation attempted (P01). -/
  designation : Designation := Designation.none
  /-- For a through highway: the highway is under the local authority's jurisdiction (P01). -/
  highwayUnderJurisdiction : Bool := false
  /-- For a stop intersection: the intersection is under the authority's exclusive jurisdiction (P01). -/
  intersectionExclusiveJurisdiction : Bool := false
  /-- Stop signs are placed at entrances to the designated highway or intersection (P01). -/
  signsAtEntrances : Bool := true
  /-- The signs would require traffic on a state highway to stop before entering or crossing an intersecting highway or railroad grade crossing (Section 21353, P01). -/
  stopsStateHighwayTraffic : Bool := false
  /-- The Department of Transportation gave permission (Section 21353, P01). -/
  hasDepartmentPermission : Bool := false
  deriving DecidableEq, Repr

/-- True if the local authority may make the designation and erect the stop signs (P01), subject to Section 21353. Does not cover other laws. -/
-- "Subject to the provisions of Section 21353, a local authority may designate any highway
-- under its jurisdiction as a through highway and may erect stop signs at entrances thereto or
-- may designate any intersection under its exclusive jurisdiction as a stop intersection and
-- erect stop signs at one or more entrances thereto."
-- Jurisdiction: "its jurisdiction" for highways, "its exclusive jurisdiction" for intersections.
-- Section 21353 (per the header facts): state-highway stops need Department permission.
-- Reading: signs must be at entrances for the permission to cover them.
def mayDesignateAndSign (c : Case) : Bool :=
  let jurisdictionOk :=
    match c.designation with
    | Designation.throughHighway => c.highwayUnderJurisdiction
    | Designation.stopIntersection => c.intersectionExclusiveJurisdiction
    | Designation.none => false
  let sec21353Ok := !c.stopsStateHighwayTraffic || c.hasDepartmentPermission
  c.isLocalAuthority && jurisdictionOk && c.signsAtEntrances && sec21353Ok

#guard mayDesignateAndSign { designation := Designation.throughHighway, highwayUnderJurisdiction := true } = true
#guard mayDesignateAndSign { designation := Designation.stopIntersection, intersectionExclusiveJurisdiction := true } = true
#guard mayDesignateAndSign { designation := Designation.throughHighway } = false
#guard mayDesignateAndSign { designation := Designation.stopIntersection, highwayUnderJurisdiction := true } = false
#guard mayDesignateAndSign { designation := Designation.throughHighway, intersectionExclusiveJurisdiction := true } = false
#guard mayDesignateAndSign {} = false
#guard mayDesignateAndSign { isLocalAuthority := false, designation := Designation.throughHighway, highwayUnderJurisdiction := true } = false
#guard mayDesignateAndSign { designation := Designation.throughHighway, highwayUnderJurisdiction := true, signsAtEntrances := false } = false
#guard mayDesignateAndSign { designation := Designation.throughHighway, highwayUnderJurisdiction := true, stopsStateHighwayTraffic := true } = false
#guard mayDesignateAndSign { designation := Designation.throughHighway, highwayUnderJurisdiction := true, stopsStateHighwayTraffic := true, hasDepartmentPermission := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- through highway under jurisdiction (P01): local authority may designate highway under its jurisdiction and sign entrances
#guard (mayDesignateAndSign {designation := Designation.throughHighway, highwayUnderJurisdiction := true} == true)

-- through highway not under jurisdiction (P01): highway must be under its jurisdiction
#guard (mayDesignateAndSign {designation := Designation.throughHighway, highwayUnderJurisdiction := false} == false)

-- through highway, only intersection jurisdiction (P01): intersection jurisdiction does not satisfy highway requirement
#guard (mayDesignateAndSign {designation := Designation.throughHighway, highwayUnderJurisdiction := false, intersectionExclusiveJurisdiction := true} == false)

-- stop intersection exclusive jurisdiction (P01): intersection under exclusive jurisdiction
#guard (mayDesignateAndSign {designation := Designation.stopIntersection, intersectionExclusiveJurisdiction := true} == true)

-- stop intersection not exclusive (P01): requires exclusive jurisdiction
#guard (mayDesignateAndSign {designation := Designation.stopIntersection, intersectionExclusiveJurisdiction := false} == false)

-- stop intersection, only highway jurisdiction (P01): ordinary jurisdiction over highway is not exclusive jurisdiction over intersection
#guard (mayDesignateAndSign {designation := Designation.stopIntersection, intersectionExclusiveJurisdiction := false, highwayUnderJurisdiction := true} == false)

-- stop intersection with both jurisdictions (P01): exclusive jurisdiction present
#guard (mayDesignateAndSign {designation := Designation.stopIntersection, intersectionExclusiveJurisdiction := true, highwayUnderJurisdiction := true} == true)

-- no designation (P01): signs authorized only for a designated through highway or stop intersection
#guard (mayDesignateAndSign {designation := Designation.none, highwayUnderJurisdiction := true, intersectionExclusiveJurisdiction := true} == false)

-- not a local authority, highway (P01): power is given to a local authority
#guard (mayDesignateAndSign {isLocalAuthority := false, designation := Designation.throughHighway, highwayUnderJurisdiction := true} == false)

-- not a local authority, intersection (P01): power is given to a local authority
#guard (mayDesignateAndSign {isLocalAuthority := false, designation := Designation.stopIntersection, intersectionExclusiveJurisdiction := true} == false)

-- through highway, signs not at entrances (P01): signs authorized at entrances thereto
#guard (mayDesignateAndSign {designation := Designation.throughHighway, highwayUnderJurisdiction := true, signsAtEntrances := false} == false)

-- stop intersection, signs not at entrances (P01): signs authorized at one or more entrances
#guard (mayDesignateAndSign {designation := Designation.stopIntersection, intersectionExclusiveJurisdiction := true, signsAtEntrances := false} == false)

-- defaults (P01): no designation
#guard (mayDesignateAndSign {} == false)

end CaliforniaLaw.VEH.S21354
