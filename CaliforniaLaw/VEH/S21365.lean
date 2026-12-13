/-!
# Vehicle Code § 21365

Status: **passed**

## The law

Stats. 1974, Ch. 545. In force from between 1974-01-01 and 1976-01-01 (exact day not in files).

**P01** The Department of Transportation, with respect to state highways in open range country, and the board of supervisors of each county, with respect to county highways under its jurisdiction, may place and maintain appropriate signs indicating that the territory traversed is open livestock range and warning against the danger of livestock on the highway.
-/

/-!
## Choices made where the text is open

- "in open range country" is attached to state highways in the text. I also required open range for county highways, since the signs say the territory is open livestock range. A person should confirm.
- Board of supervisors on a county highway under its jurisdiction where the territory is not open range: the text does not say "open range country" for county highways, but the signs must indicate the territory is open livestock range; not tested.
-/

/-!
## Points a checker marked as unclear or missing

- One could argue that signs saying the territory is open livestock range are only 'appropriate' where it actually is. But the text deliberately puts 'in open range country' only in the Caltrans limb, and whether a sign is appropriate is already a separate fact (signsAppropriate).
- audit 1 case 0: Reading 1: the words 'in open range country' are attached only to state highways, so a county board may sign any county highway under its jurisdiction, and the claim is true. Reading 2: the signs must indicate 'that the territory traversed is open livestock range', which assumes the territory really is open range, so a county board may not sign non-open-range territory, and the claim is false.
- The section is permissive ('may'). No duty is modeled, which is correct.
-/

namespace CaliforniaLaw.VEH.S21365

/-- Who would place the signs (P01). -/
inductive Authority where
  /-- The Department of Transportation. -/
  | caltrans
  /-- The board of supervisors of a county. -/
  | boardOfSupervisors
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-- Kind of highway (P01). -/
inductive HighwayKind where
  /-- A state highway. -/
  | state
  /-- A county highway. -/
  | county
  /-- Any other road. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about posting open-livestock-range signs (Veh. Code 21365). -/
structure Case where
  /-- Who wants to place the signs (P01). -/
  authority : Authority := Authority.other
  /-- Kind of highway concerned (P01). -/
  highway : HighwayKind := HighwayKind.other
  /-- The territory traversed is open range country (P01). -/
  openRange : Bool := false
  /-- For a county, the highway is under that county board's jurisdiction (P01). -/
  underBoardJurisdiction : Bool := false
  /-- The signs indicate open livestock range and warn of livestock on the highway (P01). -/
  signsAppropriate : Bool := true
  deriving DecidableEq, Repr

/-- Whether the authority is permitted by this section to place and maintain the signs (P01). Does NOT say whether it must. -/
-- P01: "The Department of Transportation, with respect to state highways in open range country, and the board of supervisors of each county, with respect to county highways under its jurisdiction, may place and maintain appropriate signs indicating that the territory traversed is open livestock range and warning against the danger of livestock on the highway."
-- Reading: open range is needed for both authorities (the signs say the territory is open range).
def maySignage (c : Case) : Bool :=
  c.openRange && c.signsAppropriate &&
    ((c.authority == Authority.caltrans && c.highway == HighwayKind.state) ||
     (c.authority == Authority.boardOfSupervisors && c.highway == HighwayKind.county && c.underBoardJurisdiction))

#guard maySignage { authority := Authority.caltrans, highway := HighwayKind.state, openRange := true } == true
#guard maySignage { authority := Authority.caltrans, highway := HighwayKind.state, openRange := false } == false
#guard maySignage { authority := Authority.caltrans, highway := HighwayKind.county, openRange := true } == false
#guard maySignage { authority := Authority.boardOfSupervisors, highway := HighwayKind.county, openRange := true, underBoardJurisdiction := true } == true
#guard maySignage { authority := Authority.boardOfSupervisors, highway := HighwayKind.county, openRange := true, underBoardJurisdiction := false } == false
#guard maySignage { authority := Authority.boardOfSupervisors, highway := HighwayKind.state, openRange := true, underBoardJurisdiction := true } == false
#guard maySignage { authority := Authority.other, highway := HighwayKind.state, openRange := true } == false
#guard maySignage { authority := Authority.caltrans, highway := HighwayKind.state, openRange := true, signsAppropriate := false } == false
#guard maySignage { authority := Authority.boardOfSupervisors, highway := HighwayKind.county, openRange := false, underBoardJurisdiction := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- Caltrans, state highway, open range (P01): DOT may sign state highways in open range country
#guard (maySignage {authority := Authority.caltrans, highway := HighwayKind.state, openRange := true} == true)

-- Caltrans, state highway, not open range (P01): only state highways in open range country
#guard (maySignage {authority := Authority.caltrans, highway := HighwayKind.state, openRange := false} == false)

-- Caltrans, county highway (P01): DOT power is for state highways
#guard (maySignage {authority := Authority.caltrans, highway := HighwayKind.county, openRange := true, underBoardJurisdiction := true} == false)

-- Caltrans, other road (P01): DOT power is for state highways
#guard (maySignage {authority := Authority.caltrans, highway := HighwayKind.other, openRange := true} == false)

-- Caltrans, signs not appropriate (P01): only appropriate open-range warning signs
#guard (maySignage {authority := Authority.caltrans, highway := HighwayKind.state, openRange := true, signsAppropriate := false} == false)

-- Caltrans, jurisdiction flag irrelevant (P01): board jurisdiction flag is for counties
#guard (maySignage {authority := Authority.caltrans, highway := HighwayKind.state, openRange := true, underBoardJurisdiction := true} == true)

-- Board, county highway under jurisdiction (P01): board may sign county highways under its jurisdiction
#guard (maySignage {authority := Authority.boardOfSupervisors, highway := HighwayKind.county, openRange := true, underBoardJurisdiction := true} == true)

-- Board, county highway not its jurisdiction (P01): only highways under its jurisdiction
#guard (maySignage {authority := Authority.boardOfSupervisors, highway := HighwayKind.county, openRange := true, underBoardJurisdiction := false} == false)

-- Board, state highway (P01): board power is for county highways
#guard (maySignage {authority := Authority.boardOfSupervisors, highway := HighwayKind.state, openRange := true, underBoardJurisdiction := true} == false)

-- Board, other road (P01): board power is for county highways
#guard (maySignage {authority := Authority.boardOfSupervisors, highway := HighwayKind.other, openRange := true, underBoardJurisdiction := true} == false)

-- Board, signs not appropriate (P01): only appropriate warning signs
#guard (maySignage {authority := Authority.boardOfSupervisors, highway := HighwayKind.county, openRange := true, underBoardJurisdiction := true, signsAppropriate := false} == false)

-- Other authority, state highway (P01): only DOT and boards are named
#guard (maySignage {authority := Authority.other, highway := HighwayKind.state, openRange := true} == false)

-- Other authority, county highway (P01): only DOT and boards are named
#guard (maySignage {authority := Authority.other, highway := HighwayKind.county, openRange := true, underBoardJurisdiction := true} == false)

-- all defaults (P01): other authority, other road
#guard (maySignage {} == false)

end CaliforniaLaw.VEH.S21365
