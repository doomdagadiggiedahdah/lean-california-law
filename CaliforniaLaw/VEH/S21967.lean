/-!
# Vehicle Code § 21967

Status: **passed**

## The law

Stats. 2015, Ch. 777, Sec. 5 (AB 604, 2015-16 session). In force from 2016-01-01.

**P01** Except as provided in Section 21968, a local authority may adopt rules and regulations by ordinance or resolution prohibiting or restricting persons from riding or propelling skateboards, or electrically motorized boards, on highways, sidewalks, or roadways.
-/

/-!
## Points a checker marked as unclear or missing

- the 'Except as provided in Section 21968' clause is a single opaque flag, because Section 21968's contents are not in the files.
-/

namespace CaliforniaLaw.VEH.S21967

/-- Where the riding would be restricted (P01). -/
inductive Place where
  /-- A highway (P01). -/
  | highway
  /-- A sidewalk (P01). -/
  | sidewalk
  /-- A roadway (P01). -/
  | roadway
  /-- Any other place. -/
  | other
  deriving DecidableEq, Repr

/-- What is being ridden or propelled (P01). -/
inductive Device where
  /-- A skateboard (P01). -/
  | skateboard
  /-- An electrically motorized board (P01). -/
  | electricBoard
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- A proposed local restriction (P01). -/
structure Case where
  /-- Where the restriction would apply (P01). -/
  place : Place := Place.other
  /-- What is being ridden or propelled (P01). -/
  device : Device := Device.other
  /-- The matter is one that Section 21968 provides for otherwise (a single yes/no decided by that section) (P01 "Except as provided in Section 21968"). -/
  coveredBySection21968 : Bool := false
  /-- The rule is adopted by ordinance or resolution of a local authority (P01). -/
  byLocalAuthorityOrdinanceOrResolution : Bool := false
  deriving DecidableEq, Repr

/-- True when the local authority may adopt rules prohibiting or restricting this riding under this section.
Does not cover what Section 21968 allows. -/
-- "Except as provided in Section 21968, a local authority may adopt rules and regulations by
-- ordinance or resolution prohibiting or restricting persons from riding or propelling
-- skateboards, or electrically motorized boards, on highways, sidewalks, or roadways."
-- The "Except" removes the whole power when Section 21968 covers the matter.
def mayRestrict (c : Case) : Bool :=
  c.byLocalAuthorityOrdinanceOrResolution
    && !c.coveredBySection21968
    && (c.place = Place.highway || c.place = Place.sidewalk || c.place = Place.roadway)
    && (c.device = Device.skateboard || c.device = Device.electricBoard)

#guard mayRestrict { place := .highway, device := .skateboard, byLocalAuthorityOrdinanceOrResolution := true } == true
#guard mayRestrict { place := .sidewalk, device := .electricBoard, byLocalAuthorityOrdinanceOrResolution := true } == true
#guard mayRestrict { place := .roadway, device := .skateboard, byLocalAuthorityOrdinanceOrResolution := true } == true
#guard mayRestrict { place := .other, device := .skateboard, byLocalAuthorityOrdinanceOrResolution := true } == false
#guard mayRestrict { place := .highway, device := .other, byLocalAuthorityOrdinanceOrResolution := true } == false
#guard mayRestrict { place := .highway, device := .skateboard, byLocalAuthorityOrdinanceOrResolution := false } == false
#guard mayRestrict { place := .highway, device := .skateboard, coveredBySection21968 := true, byLocalAuthorityOrdinanceOrResolution := true } == false
#guard mayRestrict {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- skateboard on highway by ordinance (P01): highways and skateboards are listed
#guard (mayRestrict {place := Place.highway, device := Device.skateboard, byLocalAuthorityOrdinanceOrResolution := true} == true)

-- skateboard on sidewalk (P01): sidewalks are listed
#guard (mayRestrict {place := Place.sidewalk, device := Device.skateboard, byLocalAuthorityOrdinanceOrResolution := true} == true)

-- skateboard on roadway (P01): roadways are listed
#guard (mayRestrict {place := Place.roadway, device := Device.skateboard, byLocalAuthorityOrdinanceOrResolution := true} == true)

-- electric board on highway (P01): electrically motorized boards are listed
#guard (mayRestrict {place := Place.highway, device := Device.electricBoard, byLocalAuthorityOrdinanceOrResolution := true} == true)

-- electric board on sidewalk (P01): listed device and place
#guard (mayRestrict {place := Place.sidewalk, device := Device.electricBoard, byLocalAuthorityOrdinanceOrResolution := true} == true)

-- electric board on roadway (P01): listed device and place
#guard (mayRestrict {place := Place.roadway, device := Device.electricBoard, byLocalAuthorityOrdinanceOrResolution := true} == true)

-- other place (P01): this section only covers highways, sidewalks, roadways
#guard (mayRestrict {place := Place.other, device := Device.skateboard, byLocalAuthorityOrdinanceOrResolution := true} == false)

-- other device (P01): only skateboards and electrically motorized boards
#guard (mayRestrict {place := Place.sidewalk, device := Device.other, byLocalAuthorityOrdinanceOrResolution := true} == false)

-- not by ordinance or resolution (P01): must be adopted by ordinance or resolution of a local authority
#guard (mayRestrict {place := Place.sidewalk, device := Device.skateboard, byLocalAuthorityOrdinanceOrResolution := false} == false)

-- Section 21968 provides otherwise (P01): except as provided in Section 21968
#guard (mayRestrict {place := Place.sidewalk, device := Device.skateboard, byLocalAuthorityOrdinanceOrResolution := true, coveredBySection21968 := true} == false)

-- 21968 with electric board on roadway (P01): exception applies
#guard (mayRestrict {place := Place.roadway, device := Device.electricBoard, byLocalAuthorityOrdinanceOrResolution := true, coveredBySection21968 := true} == false)

-- all defaults (P01): other place, other device, no ordinance
#guard (mayRestrict {} == false)

-- other place and other device (P01): neither listed
#guard (mayRestrict {place := Place.other, device := Device.other, byLocalAuthorityOrdinanceOrResolution := true} == false)

end CaliforniaLaw.VEH.S21967
