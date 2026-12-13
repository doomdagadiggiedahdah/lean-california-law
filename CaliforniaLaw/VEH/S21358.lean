/-!
# Vehicle Code § 21358

Status: **passed with doubts**

## The law

Stats. 1959, Ch. 11. In force from between 1959-01-01 and 1961-01-01 (exact day not in files).

**P01** Where one or more business and residence districts are contiguous, or where, as authorized by this code, speed is to be restricted between two districts, either business or residence, or at the end of either thereof, speed restriction signs affecting traffic on other than state highways as required by Sections 21357 and 21359 need be erected and maintained only at the boundaries of the outside limits of the area in which speed is to be restricted.
-/

/-!
## Doubts

- The doc comment of restrictedBetweenOrAtEndOfDistricts limits it to two districts that are 'both business or both residence'. The section says 'between two districts, either business or residence', which covers each district being of either kind, including a business district paired with a residence district. Following the doc comment wrongly drops the mixed case. For example: A city restricts speed on a non-state street on the stretch between a business district and a residence district that are not contiguous. Under the section, signs are needed only at the outer limits of the restricted area. A reader following the doc comment sets the field to false, and districtsContiguous is also false, so signRequired comes out true at an interior district boundary.
-/

/-!
## Choices made where the text is open

- Reading chosen: "need be erected only at the boundaries" means a sign otherwise required inside the restricted area is not required; the text does not say whether such signs are forbidden.
- "Or" attachment: I read the two "where" conditions (contiguous districts; restriction between two districts or at the end of either) as alternatives, each triggering the boundary-only rule.
- State highway cases: the section does not apply, and nothing says what the function should return then.
- Contiguous or between-district case at the outside boundary where 21357/21359 would not otherwise require a sign at that exact spot: does "need be erected only at the boundaries" impose a sign there, or only limit an existing requirement?
-/

/-!
## Points a checker marked as unclear or missing

- 'need be erected and maintained only at the boundaries' is read as removing the duty at internal boundaries, not as forbidding signs there. The code models only whether a sign is required, which fits that reading.
- 'need be erected ... only at the boundaries' is modeled as no requirement at interior locations. Extra signs are not forbidden, and the code does not forbid them.
-/

namespace CaliforniaLaw.VEH.S21358

/-- A location where a speed restriction sign might be required (P01). -/
structure Case where
  /-- The highway is a state highway (P01 applies only to other than state highways). -/
  stateHighway : Bool := false
  /-- Business and/or residence districts are contiguous (P01). -/
  districtsContiguous : Bool := false
  /-- As authorized by the code, speed is restricted between two districts, or at the end of either. Each district may be a business or a residence district, in any combination, including one of each (P01). -/
  restrictedBetweenOrAtEndOfDistricts : Bool := false
  /-- Sections 21357 and 21359 would otherwise require a sign at this location (P01). Treated as one yes/no. -/
  otherwiseRequiredBy21357And21359 : Bool := false
  /-- The location is at the boundary of the outside limits of the whole area in which speed is to be restricted (P01). -/
  atOutsideBoundary : Bool := false
  deriving DecidableEq, Repr

/-- True if a speed restriction sign must be erected and maintained at this location (P01). Does not cover state highways, where this section does not apply. -/
/- "Where one or more business and residence districts are contiguous, or where, as authorized
   by this code, speed is to be restricted between two districts ... or at the end of either
   thereof, speed restriction signs affecting traffic on other than state highways as required by
   Sections 21357 and 21359 need be erected and maintained only at the boundaries of the outside
   limits of the area in which speed is to be restricted."
   Reading: where contiguous OR restricted between/at end, on a non-state highway, a sign is
   required only at the outside boundary. Otherwise (and on state highways, where this section
   gives no relief) the ordinary requirement of 21357/21359 stands. -/
def signRequired (c : Case) : Bool :=
  if c.stateHighway then c.otherwiseRequiredBy21357And21359
  else if c.districtsContiguous || c.restrictedBetweenOrAtEndOfDistricts then
    c.otherwiseRequiredBy21357And21359 && c.atOutsideBoundary
  else c.otherwiseRequiredBy21357And21359

#guard signRequired { districtsContiguous := true, otherwiseRequiredBy21357And21359 := true, atOutsideBoundary := true } == true
#guard signRequired { districtsContiguous := true, otherwiseRequiredBy21357And21359 := true, atOutsideBoundary := false } == false
#guard signRequired { restrictedBetweenOrAtEndOfDistricts := true, otherwiseRequiredBy21357And21359 := true, atOutsideBoundary := false } == false
#guard signRequired { restrictedBetweenOrAtEndOfDistricts := true, otherwiseRequiredBy21357And21359 := true, atOutsideBoundary := true } == true
#guard signRequired { otherwiseRequiredBy21357And21359 := true } == true
#guard signRequired { otherwiseRequiredBy21357And21359 := false } == false
#guard signRequired { districtsContiguous := true, otherwiseRequiredBy21357And21359 := false, atOutsideBoundary := true } == false
#guard signRequired { stateHighway := true, districtsContiguous := true, otherwiseRequiredBy21357And21359 := true } == true
#guard signRequired { stateHighway := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- contiguous, at outer boundary (P01): signs needed at outside limits
#guard (signRequired {districtsContiguous := true, otherwiseRequiredBy21357And21359 := true, atOutsideBoundary := true} == true)

-- contiguous, interior (P01): need be erected only at outside boundaries
#guard (signRequired {districtsContiguous := true, otherwiseRequiredBy21357And21359 := true, atOutsideBoundary := false} == false)

-- between districts, at outer boundary (P01): signs at outside limits
#guard (signRequired {restrictedBetweenOrAtEndOfDistricts := true, otherwiseRequiredBy21357And21359 := true, atOutsideBoundary := true} == true)

-- between districts, interior (P01): only at outside boundaries
#guard (signRequired {restrictedBetweenOrAtEndOfDistricts := true, otherwiseRequiredBy21357And21359 := true, atOutsideBoundary := false} == false)

-- both conditions, interior (P01): only at outside boundaries
#guard (signRequired {districtsContiguous := true, restrictedBetweenOrAtEndOfDistricts := true, otherwiseRequiredBy21357And21359 := true, atOutsideBoundary := false} == false)

-- both conditions, boundary (P01): outside boundary
#guard (signRequired {districtsContiguous := true, restrictedBetweenOrAtEndOfDistricts := true, otherwiseRequiredBy21357And21359 := true, atOutsideBoundary := true} == true)

-- no condition, otherwise required, interior (P01): section's relief does not apply; 21357/21359 requirement stands
#guard (signRequired {otherwiseRequiredBy21357And21359 := true, atOutsideBoundary := false} == true)

-- no condition, otherwise required, boundary (P01): requirement stands
#guard (signRequired {otherwiseRequiredBy21357And21359 := true, atOutsideBoundary := true} == true)

-- nothing required anywhere (P01): no requirement
#guard (signRequired {} == false)

-- contiguous, not otherwise required, interior (P01): no requirement and not at boundary
#guard (signRequired {districtsContiguous := true, otherwiseRequiredBy21357And21359 := false, atOutsideBoundary := false} == false)

-- between, not otherwise required, interior (P01): no requirement and not at boundary
#guard (signRequired {restrictedBetweenOrAtEndOfDistricts := true, atOutsideBoundary := false} == false)

-- no condition, not required, at boundary (P01): section creates no requirement by itself without contiguity/restriction
#guard (signRequired {atOutsideBoundary := true} == false)

-- audit 1 case 0 (whole section): The only-at-outside-boundaries relief covers signs on roads other than state highways. On a state highway it does not apply, so a sign that Sections 21357 and 21359 otherwise require is still required, even though the location is not at the outside boundary.
#guard (signRequired { stateHighway := true, otherwiseRequiredBy21357And21359 := true, districtsContiguous := true, atOutsideBoundary := false } == true)

end CaliforniaLaw.VEH.S21358
