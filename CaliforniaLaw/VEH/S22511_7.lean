/-!
# Vehicle Code § 22511.7

Status: **passed**

## The law

Stats. 2009, Ch. 200, Sec. 13 (SB 734, 2009-10 session). In force from 2010-01-01.

**P01** (a) In addition to Section 22511.8 for offstreet parking, a local authority may, by ordinance or resolution, designate onstreet parking spaces for the exclusive use of a vehicle that displays either a special identification license plate issued pursuant to Section 5007 or a distinguishing placard issued pursuant to Section 22511.55 or 22511.59.

**P02** (b) (1) Whenever a local authority so designates a parking space, it shall be indicated by blue paint on the curb or edge of the paved portion of the street adjacent to the space.

**P03** In addition, the local authority shall post immediately adjacent to and visible from the space a sign consisting of a profile view of a wheelchair with occupant in white on a blue background.

**P04** (2) The sign required pursuant to paragraph (1) shall clearly and conspicuously state the following: “Minimum Fine $250.” This paragraph applies only to signs for parking spaces constructed on or after July 1, 2008, and signs that are replaced on or after July 1, 2008.

**P05** (3) If the loading and unloading area of the pavement adjacent to a parking stall or space designated for disabled persons or disabled veterans is to be marked by a border and hatched lines, the border shall be
painted blue and the hatched lines shall be painted a suitable contrasting color to the parking space.

**P06** Blue or white paint is preferred.

**P07** In addition, within the border the words “No Parking” shall be painted in white letters no less than 12 inches high.

**P08** This paragraph applies only to parking spaces constructed on or after July 1, 2008, and painting that is done on or after July 1, 2008.

**P09** (c) This section does not restrict the privilege granted to disabled persons and disabled veterans by Section 22511.5.
-/

/-!
## Choices made where the text is open

- Is the whole of paragraph (3) (border blue, hatched lines contrasting, "No Parking" words) limited to post-July-1-2008 work, or only the "No Parking" sentence? I followed the header note and limited all of it, per P08.
- The loading-area rules are applied only if an area is marked; the section does not say a loading area is required.
- "Blue or white paint is preferred" is not a requirement and is not modelled.
- A pre-2008 sign that is not replaced is not required to show the minimum fine; mixed cases (old space, new sign) follow the single header flag.
-/

/-!
## Points a checker marked as unclear or missing

- P04/P08: the 'constructed on or after ... and signs replaced / painting done on or after' triggers are collapsed into one Bool each, read as either one triggering. That is a fair reading.
- P05/P08: the code applies the border and hatched-line color rules only to post-July-2008 spaces. P08 says 'This paragraph applies only to...', which covers all of paragraph (3), so this reading holds.
- markingsCompliant returns false for a space that was never designated. The section imposes no marking duty on undesignated spaces, so this is a modeling convention.
-/

namespace CaliforniaLaw.VEH.S22511_7

/-- Facts about one onstreet parking space designated for disabled persons or disabled veterans. -/
structure Case where
  /-- The local authority designated the space by ordinance or resolution (P01). -/
  designatedByLocalAuthority : Bool := true
  /-- The curb or edge of the paved street adjacent to the space is painted blue (P02). -/
  curbPaintedBlue : Bool := false
  /-- A sign is posted immediately adjacent to and visible from the space, showing a profile wheelchair with occupant in white on blue (P03). -/
  signPosted : Bool := false
  /-- The space was constructed on or after July 1, 2008, or the sign was replaced on or after July 1, 2008 (P04). -/
  spaceOrSignNewOnOrAfterJuly2008 : Bool := false
  /-- The sign clearly and conspicuously states "Minimum Fine $250" (P04). -/
  signStatesMinimumFine250 : Bool := false
  /-- The loading and unloading area next to the space is marked by a border and hatched lines (P05). -/
  hasMarkedLoadingArea : Bool := false
  /-- The loading area painting was done, or the space constructed, on or after July 1, 2008 (P08). -/
  loadingAreaNewOnOrAfterJuly2008 : Bool := false
  /-- The border is painted blue (P05). -/
  borderBlue : Bool := false
  /-- The hatched lines are painted a suitable color contrasting to the parking space (P05). -/
  hatchedLinesContrasting : Bool := false
  /-- Height in inches of white "No Parking" letters within the border; 0 if absent (P07). -/
  noParkingLetterHeightInches : Nat := 0
  /-- The "No Parking" letters are white (P07). -/
  noParkingLettersWhite : Bool := false
  deriving DecidableEq, Repr

/-- Whether the designated space meets this section's marking and sign requirements (P02-P08), applying the "Minimum Fine $250" sign rule and the loading-area rules (border blue, contrasting hatching, white "No Parking" letters at least 12 inches high) only to the post-July-1-2008 cases. False if not designated. Does NOT cover who may park there or the Section 22511.5 privilege. -/
/- P02: "Whenever a local authority so designates a parking space, it shall be indicated by blue paint on the curb or edge of the paved portion of the street adjacent to the space."
   P03: "the local authority shall post immediately adjacent to and visible from the space a sign consisting of a profile view of a wheelchair with occupant in white on a blue background."
   P04: "The sign ... shall clearly and conspicuously state ... 'Minimum Fine $250.' This paragraph applies only to signs for parking spaces constructed on or after July 1, 2008, and signs that are replaced on or after July 1, 2008."
   P05: "If the loading and unloading area ... is to be marked by a border and hatched lines, the border shall be painted blue and the hatched lines shall be painted a suitable contrasting color"
   P07: "within the border the words 'No Parking' shall be painted in white letters no less than 12 inches high."
   P08: "This paragraph applies only to parking spaces constructed on or after July 1, 2008, and painting that is done on or after July 1, 2008."
   Reading: all of paragraph (3) (border, hatching, letters) applies only when a loading area is marked AND it is new. -/
def markingsCompliant (c : Case) : Bool :=
  c.designatedByLocalAuthority && c.curbPaintedBlue && c.signPosted &&
  (!c.spaceOrSignNewOnOrAfterJuly2008 || c.signStatesMinimumFine250) &&
  (!(c.hasMarkedLoadingArea && c.loadingAreaNewOnOrAfterJuly2008) ||
    (c.borderBlue && c.hatchedLinesContrasting && c.noParkingLettersWhite &&
      decide (12 ≤ c.noParkingLetterHeightInches)))

def good : Case := { curbPaintedBlue := true, signPosted := true }

#guard markingsCompliant good = true
#guard markingsCompliant { good with designatedByLocalAuthority := false } = false
#guard markingsCompliant { good with curbPaintedBlue := false } = false
#guard markingsCompliant { good with signPosted := false } = false
#guard markingsCompliant { good with spaceOrSignNewOnOrAfterJuly2008 := true } = false
#guard markingsCompliant { good with spaceOrSignNewOnOrAfterJuly2008 := true, signStatesMinimumFine250 := true } = true
#guard markingsCompliant { good with signStatesMinimumFine250 := false, hasMarkedLoadingArea := true } = true
#guard markingsCompliant { good with hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true } = false
#guard markingsCompliant { good with hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true, borderBlue := true, hatchedLinesContrasting := true, noParkingLettersWhite := true, noParkingLetterHeightInches := 12 } = true
#guard markingsCompliant { good with hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true, borderBlue := true, hatchedLinesContrasting := true, noParkingLettersWhite := true, noParkingLetterHeightInches := 11 } = false
#guard markingsCompliant { good with hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true, borderBlue := true, hatchedLinesContrasting := true, noParkingLettersWhite := false, noParkingLetterHeightInches := 13 } = false
#guard markingsCompliant { good with loadingAreaNewOnOrAfterJuly2008 := true } = true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- old space, curb and sign (P02 P03): blue curb and sign; fine rule not applicable
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true} == true)

-- not designated (P01): false if not designated
#guard (markingsCompliant {designatedByLocalAuthority := false, curbPaintedBlue := true, signPosted := true} == false)

-- no blue curb (P02): blue paint required
#guard (markingsCompliant {curbPaintedBlue := false, signPosted := true} == false)

-- no sign (P03): sign required
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := false} == false)

-- new space, sign lacks fine (P04): must state Minimum Fine $250
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, spaceOrSignNewOnOrAfterJuly2008 := true, signStatesMinimumFine250 := false} == false)

-- new space, sign states fine (P04): complies
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, spaceOrSignNewOnOrAfterJuly2008 := true, signStatesMinimumFine250 := true} == true)

-- new loading area, 12 inch letters (P05 P07 P08): no less than 12 inches
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true, borderBlue := true, hatchedLinesContrasting := true, noParkingLetterHeightInches := 12, noParkingLettersWhite := true} == true)

-- new loading area, 11 inch letters (P07): under 12 inches
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true, borderBlue := true, hatchedLinesContrasting := true, noParkingLetterHeightInches := 11, noParkingLettersWhite := true} == false)

-- new loading area, 13 inch letters (P07): over 12
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true, borderBlue := true, hatchedLinesContrasting := true, noParkingLetterHeightInches := 13, noParkingLettersWhite := true} == true)

-- new loading area, border not blue (P05): border must be blue
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true, borderBlue := false, hatchedLinesContrasting := true, noParkingLetterHeightInches := 12, noParkingLettersWhite := true} == false)

-- new loading area, hatching not contrasting (P05): contrasting color required
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true, borderBlue := true, hatchedLinesContrasting := false, noParkingLetterHeightInches := 12, noParkingLettersWhite := true} == false)

-- new loading area, letters not white (P07): white letters required
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true, borderBlue := true, hatchedLinesContrasting := true, noParkingLetterHeightInches := 12, noParkingLettersWhite := false} == false)

-- new loading area, no letters (P07): No Parking words required
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true, borderBlue := true, hatchedLinesContrasting := true, noParkingLetterHeightInches := 0, noParkingLettersWhite := false} == false)

-- old loading area, nothing (P08): paragraph applies only to post-July 2008
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := false} == true)

-- no marked loading area, new (P05): loading rules apply only if marked by border and hatching
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, hasMarkedLoadingArea := false, loadingAreaNewOnOrAfterJuly2008 := true} == true)

-- all new, fully compliant (P02 P03 P04 P05 P07 P08): everything met
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, spaceOrSignNewOnOrAfterJuly2008 := true, signStatesMinimumFine250 := true, hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true, borderBlue := true, hatchedLinesContrasting := true, noParkingLetterHeightInches := 12, noParkingLettersWhite := true} == true)

-- all new, loading fine but sign lacks fine (P04): fine statement missing
#guard (markingsCompliant {curbPaintedBlue := true, signPosted := true, spaceOrSignNewOnOrAfterJuly2008 := true, signStatesMinimumFine250 := false, hasMarkedLoadingArea := true, loadingAreaNewOnOrAfterJuly2008 := true, borderBlue := true, hatchedLinesContrasting := true, noParkingLetterHeightInches := 12, noParkingLettersWhite := true} == false)

end CaliforniaLaw.VEH.S22511_7
