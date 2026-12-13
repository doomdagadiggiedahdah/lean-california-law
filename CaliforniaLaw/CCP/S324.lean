/-!
# Code of Civil Procedure § 324

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Where it appears that there has been an actual continued occupation of land, under a claim of title, exclusive of any other right, but not founded upon a written instrument, judgment, or decree, the land so actually occupied, and no other, is deemed to have been held adversely.
-/

/-!
## Choices made where the text is open

- "but not founded upon a written instrument, judgment, or decree" is read as applying to the whole claim of title (if it is so founded, nothing is deemed adverse under this section).
- "Where it appears" is read as a plain condition on the facts; whether it is a rebuttable presumption is left to a court.
- If actual occupation exceeds the claimed area, the rule still returns the occupied area; the section says "the land so actually occupied".
-/

namespace CaliforniaLaw.CCP.S324

/-- Facts about land occupied under claim of title without a written instrument (CCP 324). -/
structure Case where
  /-- The land has been actually and continuously occupied (P01). -/
  actualContinuedOccupation : Bool := false
  /-- The occupation is under a claim of title (P01). -/
  underClaimOfTitle : Bool := false
  /-- The claim is exclusive of any other right (P01). -/
  exclusive : Bool := false
  /-- The claim is founded on a written instrument, judgment or decree (P01). -/
  foundedOnInstrument : Bool := false
  /-- Area actually occupied, in square feet (P01). -/
  actuallyOccupiedSqFt : Nat := 0
  /-- Area claimed in total, in square feet; not used for the answer except as context. -/
  claimedSqFt : Nat := 0
  deriving DecidableEq, Repr

/-- Area in square feet deemed held adversely: the area actually occupied and no other, if all conditions are met and the claim is not founded on a written instrument; else 0 (P01). Does not cover duration or other elements of adverse possession. -/
/- "Where it appears that there has been an actual continued occupation of land, under a claim of
title, exclusive of any other right, but not founded upon a written instrument, judgment, or decree,
the land so actually occupied, and no other, is deemed to have been held adversely." -/
def areaDeemedAdverse (c : Case) : Nat :=
  if c.actualContinuedOccupation && c.underClaimOfTitle && c.exclusive && !c.foundedOnInstrument then
    c.actuallyOccupiedSqFt
  else 0

#guard areaDeemedAdverse {} == 0
#guard areaDeemedAdverse { actualContinuedOccupation := true, underClaimOfTitle := true, exclusive := true, actuallyOccupiedSqFt := 500, claimedSqFt := 900 } == 500
#guard areaDeemedAdverse { underClaimOfTitle := true, exclusive := true, actuallyOccupiedSqFt := 500 } == 0
#guard areaDeemedAdverse { actualContinuedOccupation := true, exclusive := true, actuallyOccupiedSqFt := 500 } == 0
#guard areaDeemedAdverse { actualContinuedOccupation := true, underClaimOfTitle := true, actuallyOccupiedSqFt := 500 } == 0
#guard areaDeemedAdverse { actualContinuedOccupation := true, underClaimOfTitle := true, exclusive := true, foundedOnInstrument := true, actuallyOccupiedSqFt := 500 } == 0
#guard areaDeemedAdverse { actualContinuedOccupation := true, underClaimOfTitle := true, exclusive := true, actuallyOccupiedSqFt := 0, claimedSqFt := 900 } == 0
#guard areaDeemedAdverse { actualContinuedOccupation := true, underClaimOfTitle := true, exclusive := true, actuallyOccupiedSqFt := 1000, claimedSqFt := 900 } == 1000

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions, partial occupation (P01): land actually occupied and no other
#guard (areaDeemedAdverse {actualContinuedOccupation := true, underClaimOfTitle := true, exclusive := true, actuallyOccupiedSqFt := 5000, claimedSqFt := 20000} == 5000)

-- occupied equals claimed (P01): all occupied land
#guard (areaDeemedAdverse {actualContinuedOccupation := true, underClaimOfTitle := true, exclusive := true, actuallyOccupiedSqFt := 1000, claimedSqFt := 1000} == 1000)

-- occupied larger than claimed (P01): measure is land actually occupied
#guard (areaDeemedAdverse {actualContinuedOccupation := true, underClaimOfTitle := true, exclusive := true, actuallyOccupiedSqFt := 3000, claimedSqFt := 1000} == 3000)

-- claimed zero (P01): claimed area not used
#guard (areaDeemedAdverse {actualContinuedOccupation := true, underClaimOfTitle := true, exclusive := true, actuallyOccupiedSqFt := 750} == 750)

-- one square foot (P01): only actually occupied land
#guard (areaDeemedAdverse {actualContinuedOccupation := true, underClaimOfTitle := true, exclusive := true, actuallyOccupiedSqFt := 1, claimedSqFt := 100} == 1)

-- zero occupied (P01): nothing actually occupied
#guard (areaDeemedAdverse {actualContinuedOccupation := true, underClaimOfTitle := true, exclusive := true, actuallyOccupiedSqFt := 0, claimedSqFt := 100} == 0)

-- founded on written instrument (P01): applies only where not founded on instrument
#guard (areaDeemedAdverse {actualContinuedOccupation := true, underClaimOfTitle := true, exclusive := true, foundedOnInstrument := true, actuallyOccupiedSqFt := 5000, claimedSqFt := 20000} == 0)

-- no continued occupation (P01): requires actual continued occupation
#guard (areaDeemedAdverse {actualContinuedOccupation := false, underClaimOfTitle := true, exclusive := true, actuallyOccupiedSqFt := 5000} == 0)

-- no claim of title (P01): requires claim of title
#guard (areaDeemedAdverse {actualContinuedOccupation := true, underClaimOfTitle := false, exclusive := true, actuallyOccupiedSqFt := 5000} == 0)

-- not exclusive (P01): must be exclusive of any other right
#guard (areaDeemedAdverse {actualContinuedOccupation := true, underClaimOfTitle := true, exclusive := false, actuallyOccupiedSqFt := 5000} == 0)

-- all defaults (P01): no conditions met
#guard (areaDeemedAdverse {} == 0)

-- instrument and not exclusive (P01): two conditions fail
#guard (areaDeemedAdverse {actualContinuedOccupation := true, underClaimOfTitle := true, foundedOnInstrument := true, actuallyOccupiedSqFt := 400} == 0)

end CaliforniaLaw.CCP.S324
