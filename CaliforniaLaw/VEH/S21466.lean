/-!
# Vehicle Code § 21466

Status: **passed**

## The law

Stats. 1970, Ch. 968. In force from between 1970-01-01 and 1972-01-01 (exact day not in files).

**P01** No person shall place or maintain or display upon or in view of any highway any light in such position as to prevent the driver of a vehicle from readily recognizing any official traffic control device.
-/

/-!
## Choices made where the text is open

- Whether a light "prevents the driver from readily recognizing" an official device is a judgment left to the finder of fact; it is taken as the given fact preventsRecognizingOfficialDevice.
- "Place or maintain or display" is read as any one of the three acts, folded into one fact.
-/

/-!
## Points a checker marked as unclear or missing

- the code assumes the object is a light (the field name says 'light'). A non-light object cannot be expressed, but under P01 it would never violate this section anyway.
-/

namespace CaliforniaLaw.VEH.S21466

/-- Facts about a light placed, maintained or displayed by a person (Vehicle Code 21466). -/
structure Case where
  /-- The person placed, maintained or displayed the light (P01). -/
  personPlacedMaintainedOrDisplayedLight : Bool := false
  /-- The light is upon or in view of a highway (P01). -/
  lightOnOrInViewOfHighway : Bool := false
  /-- The light is positioned so as to prevent a vehicle driver from readily recognizing an official
      traffic control device (P01). -/
  preventsRecognizingOfficialDevice : Bool := false
  deriving DecidableEq, Repr

/-- True if the person violates this section. Does NOT cover penalties or other laws. -/
-- "No person shall place or maintain or display upon or in view of any highway any light in such
-- position as to prevent the driver of a vehicle from readily recognizing any official traffic
-- control device." All three facts are needed.
def violatesSection (c : Case) : Bool :=
  c.personPlacedMaintainedOrDisplayedLight && c.lightOnOrInViewOfHighway &&
  c.preventsRecognizingOfficialDevice

#guard violatesSection
  { personPlacedMaintainedOrDisplayedLight := true, lightOnOrInViewOfHighway := true,
    preventsRecognizingOfficialDevice := true }
#guard !violatesSection
  { personPlacedMaintainedOrDisplayedLight := false, lightOnOrInViewOfHighway := true,
    preventsRecognizingOfficialDevice := true }
#guard !violatesSection
  { personPlacedMaintainedOrDisplayedLight := true, lightOnOrInViewOfHighway := false,
    preventsRecognizingOfficialDevice := true }
#guard !violatesSection
  { personPlacedMaintainedOrDisplayedLight := true, lightOnOrInViewOfHighway := true,
    preventsRecognizingOfficialDevice := false }
#guard !violatesSection {}
#guard !violatesSection { lightOnOrInViewOfHighway := true }
#guard !violatesSection { preventsRecognizingOfficialDevice := true }
#guard !violatesSection { personPlacedMaintainedOrDisplayedLight := true }

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all elements (P01): all elements met
#guard (violatesSection {personPlacedMaintainedOrDisplayedLight := true, lightOnOrInViewOfHighway := true, preventsRecognizingOfficialDevice := true} == true)

-- not placed by person (P01): person must place, maintain or display
#guard (violatesSection {personPlacedMaintainedOrDisplayedLight := false, lightOnOrInViewOfHighway := true, preventsRecognizingOfficialDevice := true} == false)

-- not near highway (P01): upon or in view of highway
#guard (violatesSection {personPlacedMaintainedOrDisplayedLight := true, lightOnOrInViewOfHighway := false, preventsRecognizingOfficialDevice := true} == false)

-- does not obstruct recognition (P01): position must prevent recognition
#guard (violatesSection {personPlacedMaintainedOrDisplayedLight := true, lightOnOrInViewOfHighway := true, preventsRecognizingOfficialDevice := false} == false)

-- only placed (P01): missing elements
#guard (violatesSection {personPlacedMaintainedOrDisplayedLight := true, lightOnOrInViewOfHighway := false, preventsRecognizingOfficialDevice := false} == false)

-- only highway (P01): missing elements
#guard (violatesSection {personPlacedMaintainedOrDisplayedLight := false, lightOnOrInViewOfHighway := true, preventsRecognizingOfficialDevice := false} == false)

-- only prevents (P01): missing elements
#guard (violatesSection {personPlacedMaintainedOrDisplayedLight := false, lightOnOrInViewOfHighway := false, preventsRecognizingOfficialDevice := true} == false)

-- nothing (P01): no elements
#guard (violatesSection {personPlacedMaintainedOrDisplayedLight := false, lightOnOrInViewOfHighway := false, preventsRecognizingOfficialDevice := false} == false)

-- defaults (P01): no elements
#guard (violatesSection {} == false)

-- all elements, short form (P01): all elements met
#guard (violatesSection {personPlacedMaintainedOrDisplayedLight := true, lightOnOrInViewOfHighway := true, preventsRecognizingOfficialDevice := true} != false)

-- highway and prevents, not person (short) (P01): no person placed it
#guard (violatesSection {lightOnOrInViewOfHighway := true, preventsRecognizingOfficialDevice := true} == false)

-- person and prevents, not highway (short) (P01): not on or in view of highway
#guard (violatesSection {personPlacedMaintainedOrDisplayedLight := true, preventsRecognizingOfficialDevice := true} == false)

end CaliforniaLaw.VEH.S21466
