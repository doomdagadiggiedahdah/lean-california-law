/-!
# Vehicle Code § 21375

Status: **passed**

## The law

Stats. 1990, Ch. 635, Sec. 1 (AB 2670, 1989-90 session). In force from 1991-01-01.

**P01** (a) The Department of Transportation shall place and maintain, or cause to be placed and maintained, directional signs on freeways indicating the location of the freeway off ramp which may be used to reach a public or private postsecondary education institution having an enrollment of either 1,000 or more full-time students or the equivalent in part-time students, at the request of the institution.

**P02** No signs shall be erected pursuant to this subdivision until the department has received donations from private sources covering the costs of erecting the signs.

**P03** (b) The
Department of Transportation shall place and maintain, or cause to be placed and maintained, freeway directional signs for any institution described in subdivision (a) for which freeway directional signs had previously been erected and which has, on or after January 1, 1980, moved to another location, if that move was done to contribute to the improvement of the institution, as determined by the department.

**P04** Freeway directional signs erected pursuant to this subdivision shall be at no cost to the institution.

**P05** (c) Subdivision (a) applies to a public or private postsecondary institution which is located within two miles of the freeway in a major metropolitan area, within four miles of the freeway in an urban area, or within five miles of the freeway in a rural area.

**P06** Subdivision (b) applies to a public or private postsecondary education institution which has moved to a location which is within the distances specified in this
subdivision.
-/

/-!
## Choices made where the text is open

- "Within two/four/five miles" read as inclusive (exactly the limit qualifies). Please confirm.
- Subdivision (b) says "any institution described in subdivision (a)"; I read this to include the 1,000 full-time-equivalent enrollment test, but not the request or donation requirements. Please confirm.
- Subdivision (b) uses "shall place" with no request; I assumed none is needed (as the header says).
- Whether the (a) donation condition (P02) is a precondition to the duty or only to erection timing: modelled as a precondition to the duty.
- P03 "as determined by the department": modelled as a given fact (moveImprovesInstitution); a court's review of that determination is not modelled.
- Subdivision (b) for an institution with fewer than 1,000 full-time-equivalent students: "any institution described in subdivision (a)" may or may not carry over the enrollment threshold.
-/

/-!
## Points a checker marked as unclear or missing

- P01 says '1,000 or more full-time students or the equivalent in part-time students'. The code uses one combined full-time-equivalent count, >= 1000. That is a reasonable reading of 'equivalent', though a mix of full-time and part-time students is not literally addressed.
- P02 says no signs may be erected until donations are received. The code makes donationsCoverCost a condition of the (a) duty. That is a fair way to model a precondition on erecting the signs.
- P03 'institution described in subdivision (a)' is read to include the enrollment test and the postsecondary status, but not the request. That is a fair reading.
- P04 (no cost to the institution under (b)) is not modeled. mustPlaceSign does not say who pays, so no answer changes.
-/

namespace CaliforniaLaw.VEH.S21375

/-- Area type around the freeway (P05). -/
inductive AreaKind where
  /-- Major metropolitan area: limit two miles (P05). -/
  | majorMetropolitan
  /-- Urban area: limit four miles (P05). -/
  | urban
  /-- Rural area: limit five miles (P05). -/
  | rural
  deriving DecidableEq, Repr

/-- Facts about a postsecondary institution and a freeway directional sign request. -/
structure Case where
  /-- Whether the institution is a public or private postsecondary education institution (P01, P05). -/
  isPostsecondary : Bool := true
  /-- Full-time-equivalent enrollment: full-time students plus part-time students counted as full-time equivalents (P01). -/
  fullTimeEquivalentEnrollment : Nat := 0
  /-- Area type where the institution is located (P05). -/
  area : AreaKind := AreaKind.urban
  /-- Distance in tenths of a mile from the institution's (current) location to the freeway (P05, P06). -/
  distanceTenthsMile : Nat := 0
  /-- Whether the institution requested the sign (P01). -/
  institutionRequested : Bool := false
  /-- Whether the department has received private donations covering the cost of erecting the signs (P02). -/
  donationsCoverCost : Bool := false
  /-- Whether freeway directional signs had previously been erected for the institution (P03). -/
  hadPriorSigns : Bool := false
  /-- Whether the institution has moved to another location on or after January 1, 1980 (P03). -/
  movedOnOrAfter1980 : Bool := false
  /-- Whether the department determined the move was done to contribute to the improvement of the institution (P03). -/
  moveImprovesInstitution : Bool := false
  deriving DecidableEq, Repr

/-- Distance limit in tenths of a mile by area kind (P05). -/
-- "within two miles of the freeway in a major metropolitan area, within four miles ... in an urban
-- area, or within five miles ... in a rural area." "Within" read as at most (inclusive).
def distanceLimitTenths (a : AreaKind) : Nat :=
  match a with
  | AreaKind.majorMetropolitan => 20
  | AreaKind.urban => 40
  | AreaKind.rural => 50

/-- Whether the institution is within the distance limit for its area (P05, P06). -/
def withinDistance (c : Case) : Bool :=
  decide (c.distanceTenthsMile ≤ distanceLimitTenths c.area)

/-- Enrollment of 1,000 or more full-time equivalents (P01). -/
def largeEnough (c : Case) : Bool :=
  decide (c.fullTimeEquivalentEnrollment ≥ 1000)

/-- Whether the Department of Transportation must place and maintain a freeway directional sign for the institution under (a) (request, enrollment of 1,000 or more, distance limit, donations received before erecting) or (b) (previously signed, moved on/after 1980-01-01 for improvement, within the distance limit; no donation or request needed). Does not cover cost allocation. -/
-- (a) "shall place and maintain ... directional signs on freeways ... to reach a public or private
-- postsecondary education institution having an enrollment of either 1,000 or more full-time
-- students or the equivalent ..., at the request of the institution." P02: "No signs shall be
-- erected pursuant to this subdivision until the department has received donations ..."
-- (b) "... for any institution described in subdivision (a) for which freeway directional signs had
-- previously been erected and which has, on or after January 1, 1980, moved to another location,
-- if that move was done to contribute to the improvement of the institution, as determined by the
-- department." (c) distance limits apply to (a); P06 to (b) at the new location.
-- Reading: "institution described in subdivision (a)" in (b) includes the enrollment test.
def mustPlaceSign (c : Case) : Bool :=
  let partA := c.isPostsecondary && largeEnough c && c.institutionRequested &&
    withinDistance c && c.donationsCoverCost
  let partB := c.isPostsecondary && largeEnough c && c.hadPriorSigns &&
    c.movedOnOrAfter1980 && c.moveImprovesInstitution && withinDistance c
  partA || partB

#guard mustPlaceSign { fullTimeEquivalentEnrollment := 1000, institutionRequested := true, donationsCoverCost := true } = true
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 999, institutionRequested := true, donationsCoverCost := true } = false
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 1000, institutionRequested := true, donationsCoverCost := false } = false
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 1000, institutionRequested := false, donationsCoverCost := true } = false
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 5000, area := AreaKind.majorMetropolitan, distanceTenthsMile := 20, institutionRequested := true, donationsCoverCost := true } = true
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 5000, area := AreaKind.majorMetropolitan, distanceTenthsMile := 21, institutionRequested := true, donationsCoverCost := true } = false
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 5000, area := AreaKind.urban, distanceTenthsMile := 40, institutionRequested := true, donationsCoverCost := true } = true
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 5000, area := AreaKind.urban, distanceTenthsMile := 41, institutionRequested := true, donationsCoverCost := true } = false
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 5000, area := AreaKind.rural, distanceTenthsMile := 50, institutionRequested := true, donationsCoverCost := true } = true
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 5000, area := AreaKind.rural, distanceTenthsMile := 51, institutionRequested := true, donationsCoverCost := true } = false
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 1500, hadPriorSigns := true, movedOnOrAfter1980 := true, moveImprovesInstitution := true } = true
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 1500, hadPriorSigns := true, movedOnOrAfter1980 := true, moveImprovesInstitution := false } = false
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 1500, hadPriorSigns := true, movedOnOrAfter1980 := true, moveImprovesInstitution := true, distanceTenthsMile := 41 } = false
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 1500, hadPriorSigns := false, movedOnOrAfter1980 := true, moveImprovesInstitution := true } = false
#guard mustPlaceSign { fullTimeEquivalentEnrollment := 5000, isPostsecondary := false, institutionRequested := true, donationsCoverCost := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- (a) 1000 students, urban exactly 4 miles (P01 P02 P05): 1,000 or more, within four miles, requested, donations received
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 1000, institutionRequested := true, donationsCoverCost := true, area := AreaKind.urban, distanceTenthsMile := 40} == true)

-- (a) 999 students (P01): below 1,000
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 999, institutionRequested := true, donationsCoverCost := true, area := AreaKind.urban, distanceTenthsMile := 40} == false)

-- (a) 1001 students, urban 3.9 miles (P01 P05): over 1,000 and inside four miles
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 1001, institutionRequested := true, donationsCoverCost := true, area := AreaKind.urban, distanceTenthsMile := 39} == true)

-- (a) urban 4.1 miles (P01 P05): beyond four miles
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 1001, institutionRequested := true, donationsCoverCost := true, area := AreaKind.urban, distanceTenthsMile := 41} == false)

-- (a) metro exactly 2 miles (P01 P05): within two miles
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 5000, institutionRequested := true, donationsCoverCost := true, area := AreaKind.majorMetropolitan, distanceTenthsMile := 20} == true)

-- (a) metro 2.1 miles (P01 P05): beyond two miles
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 5000, institutionRequested := true, donationsCoverCost := true, area := AreaKind.majorMetropolitan, distanceTenthsMile := 21} == false)

-- (a) rural exactly 5 miles (P01 P05): within five miles
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 5000, institutionRequested := true, donationsCoverCost := true, area := AreaKind.rural, distanceTenthsMile := 50} == true)

-- (a) rural 5.1 miles (P01 P05): beyond five miles
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 5000, institutionRequested := true, donationsCoverCost := true, area := AreaKind.rural, distanceTenthsMile := 51} == false)

-- (a) no request (P01): only at the request of the institution
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 5000, institutionRequested := false, donationsCoverCost := true, area := AreaKind.urban, distanceTenthsMile := 10} == false)

-- (a) no donations (P02): no signs until donations cover costs
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 5000, institutionRequested := true, donationsCoverCost := false, area := AreaKind.urban, distanceTenthsMile := 10} == false)

-- (a) not postsecondary (P01): must be a postsecondary institution
#guard (mustPlaceSign {isPostsecondary := false, fullTimeEquivalentEnrollment := 5000, institutionRequested := true, donationsCoverCost := true, area := AreaKind.urban, distanceTenthsMile := 10} == false)

-- (b) moved for improvement, no request or donations, urban 4 miles (P03 P04 P06): (b) has no request or donation condition
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 1000, hadPriorSigns := true, movedOnOrAfter1980 := true, moveImprovesInstitution := true, area := AreaKind.urban, distanceTenthsMile := 40} == true)

-- (b) move not for improvement (P03): department must determine move improves institution; (a) fails for no request/donations
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 1000, hadPriorSigns := true, movedOnOrAfter1980 := true, moveImprovesInstitution := false, area := AreaKind.urban, distanceTenthsMile := 40} == false)

-- (b) not moved on/after 1980 (P03): requires move on or after January 1, 1980
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 1000, hadPriorSigns := true, movedOnOrAfter1980 := false, moveImprovesInstitution := true, area := AreaKind.urban, distanceTenthsMile := 40} == false)

-- (b) no prior signs (P03): signs must have been previously erected
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 1000, hadPriorSigns := false, movedOnOrAfter1980 := true, moveImprovesInstitution := true, area := AreaKind.urban, distanceTenthsMile := 40} == false)

-- (b) rural 5.1 miles (P03 P06): new location must be within the distance
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 1000, hadPriorSigns := true, movedOnOrAfter1980 := true, moveImprovesInstitution := true, area := AreaKind.rural, distanceTenthsMile := 51} == false)

-- (b) metro exactly 2 miles (P03 P06): within two miles
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 1000, hadPriorSigns := true, movedOnOrAfter1980 := true, moveImprovesInstitution := true, area := AreaKind.majorMetropolitan, distanceTenthsMile := 20} == true)

-- (b) metro 2.1 miles (P03 P06): beyond two miles
#guard (mustPlaceSign {fullTimeEquivalentEnrollment := 1000, hadPriorSigns := true, movedOnOrAfter1980 := true, moveImprovesInstitution := true, area := AreaKind.majorMetropolitan, distanceTenthsMile := 21} == false)

-- defaults (P01 P03): no enrollment, request, or prior signs
#guard (mustPlaceSign {} == false)

end CaliforniaLaw.VEH.S21375
