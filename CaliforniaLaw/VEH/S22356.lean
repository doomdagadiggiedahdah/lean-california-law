/-!
# Vehicle Code § 22356

Status: **passed**

## The law

Stats. 1995, Ch. 766, Sec. 27 (SB 726, 1995-96 session). In force from 1996-01-01.

**P01** (a) Whenever the Department of Transportation, after consultation with the Department of the California Highway Patrol, determines upon the basis of an engineering and traffic survey on existing highway segments, or upon the basis of appropriate design standards and projected traffic volumes in the case of newly constructed highway segments, that a speed greater than 65 miles per hour would facilitate the orderly movement of vehicular traffic and would be reasonable and safe upon any state highway, or portion thereof, that is otherwise subject to a maximum speed limit of 65 miles per hour, the Department of Transportation, with the approval of the Department of the California Highway Patrol, may declare a higher maximum speed of 70 miles per hour for vehicles not subject to Section 22406, and shall cause appropriate signs to be erected giving notice thereof.

**P02** The Department of Transportation shall only make a determination under this section that is fully consistent with, and in full compliance with, federal law.

**P03** (b) No person shall drive a vehicle upon that highway at a speed greater than 70 miles per hour, as posted.

**P04** (c) This section shall become operative on the date specified in subdivision (c) of Section 22366.
-/

/-!
## Choices made where the text is open

- The header has no field saying that Caltrans actually made the declaration. I treat an authorized declaration as made. A "declared" fact seems to be missing from the header.
- Signs: the text says Caltrans "shall cause appropriate signs to be erected", which I read as a duty and not a condition of validity. Signs are required only for the driver violation ("as posted"). Confirm.
- Whether "operative date" (P04) has arrived is taken from the input flag; Section 22366(c) is not given.
- The 70 mph limit is read as exceeded only at 71 mph or more ("greater than 70").
- Vehicles subject to Section 22406 are excluded from the driver rule only; the segment declaration is not affected.
- A vehicle subject to Section 22406 driving over 70: P03 says "no person shall drive a vehicle" over 70 on that highway, while the declaration in P01 is only for vehicles not subject to 22406; whether (b) reaches such vehicles is not settled by the words.
- A valid declaration but no signs erected, driver over 70: "as posted" suggests no violation, but it could be read as merely describing the limit.
-/

/-!
## Points a checker marked as unclear or missing

- there is no field for whether Caltrans actually declared 70 mph; the code assumes a declaration whenever one is authorized ('may declare' is discretionary). A segment where every condition is met but no declaration was made would wrongly be treated as a 70 mph highway (in practice signsErected partly stands in for this).
- the operative date in Section 22366(c) is not in the section, so sectionOperative is a bare input.
-/

namespace CaliforniaLaw.VEH.S22356

/-- Facts about a 70 mph declaration and a driver (VEH 22356). -/
structure Case where
  /-- The state highway segment is otherwise subject to a maximum speed limit of 65 mph (P01). -/
  otherwiseMax65 : Bool := false
  /-- Caltrans consulted the California Highway Patrol (P01). -/
  consultedCHP : Bool := false
  /-- Caltrans determined, on an engineering and traffic survey (existing segment) or design standards and projected volumes (new segment), that a speed above 65 would facilitate orderly movement and be reasonable and safe (P01). -/
  determinationMade : Bool := false
  /-- The CHP approved the declaration (P01). -/
  chpApproved : Bool := false
  /-- The determination is fully consistent with and in compliance with federal law (P02). -/
  consistentWithFederalLaw : Bool := false
  /-- The section is operative, i.e. the date specified in Section 22366(c) has arrived (P04). -/
  sectionOperative : Bool := false
  /-- Appropriate signs giving notice of the 70 mph limit have been erected (P01, P03). -/
  signsErected : Bool := false
  /-- The vehicle is one subject to Section 22406 (vehicles with a lower limit, e.g. certain trucks) (P01). -/
  vehicleSubjectTo22406 : Bool := false
  /-- The driver's speed in miles per hour on that highway segment (P03). -/
  driverSpeedMph : Nat := 0
  deriving DecidableEq, Repr

/-- True when Caltrans may validly declare a 70 mph maximum on the segment under this section (P01, P02, P04). It does NOT say whether any driver violated the limit. -/
/- (a) "Whenever the Department of Transportation, after consultation with the Department of the
   California Highway Patrol, determines ... that a speed greater than 65 miles per hour would
   facilitate the orderly movement of vehicular traffic and would be reasonable and safe upon any state
   highway ... otherwise subject to a maximum speed limit of 65 miles per hour, the Department of
   Transportation, with the approval of the Department of the California Highway Patrol, may declare a
   higher maximum speed of 70 miles per hour ... The Department of Transportation shall only make a
   determination under this section that is fully consistent with, and in full compliance with, federal law."
   (c) "This section shall become operative on the date specified in subdivision (c) of Section 22366."
   Reading: erecting signs is a duty after the declaration, not a condition of the authority. -/
def declarationAuthorized (c : Case) : Bool :=
  c.sectionOperative && c.otherwiseMax65 && c.consultedCHP && c.determinationMade &&
    c.chpApproved && c.consistentWithFederalLaw

/-- True when the driver violates subdivision (b): a valid, posted 70 mph declaration applies to the vehicle and the driver exceeded 70 mph. It does NOT cover violations of other speed laws (e.g. the 65 mph limit or Section 22406). -/
/- (b) "No person shall drive a vehicle upon that highway at a speed greater than 70 miles per hour,
   as posted." and (a) "for vehicles not subject to Section 22406".
   Reading: a declaration is assumed made whenever it is authorized (no separate field for it). -/
def exceedsPosted70 (c : Case) : Bool :=
  declarationAuthorized c && c.signsErected && !c.vehicleSubjectTo22406 &&
    decide (c.driverSpeedMph > 70)

def validDeclaration : Case :=
  { otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := true,
    consistentWithFederalLaw := true, sectionOperative := true, signsErected := true }

#guard declarationAuthorized validDeclaration = true
#guard declarationAuthorized {} = false
#guard declarationAuthorized { validDeclaration with consultedCHP := false } = false
#guard declarationAuthorized { validDeclaration with chpApproved := false } = false
#guard declarationAuthorized { validDeclaration with consistentWithFederalLaw := false } = false
#guard declarationAuthorized { validDeclaration with sectionOperative := false } = false
#guard declarationAuthorized { validDeclaration with determinationMade := false } = false
#guard declarationAuthorized { validDeclaration with otherwiseMax65 := false } = false
#guard exceedsPosted70 { validDeclaration with driverSpeedMph := 71 } = true
#guard exceedsPosted70 { validDeclaration with driverSpeedMph := 70 } = false
#guard exceedsPosted70 { validDeclaration with driverSpeedMph := 69 } = false
#guard exceedsPosted70 { validDeclaration with driverSpeedMph := 71, signsErected := false } = false
#guard exceedsPosted70 { validDeclaration with driverSpeedMph := 71, vehicleSubjectTo22406 := true } = false
#guard exceedsPosted70 { validDeclaration with driverSpeedMph := 71, chpApproved := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- all conditions for declaration (P01 P02 P04): every requirement met
#guard (declarationAuthorized {otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := true, consistentWithFederalLaw := true, sectionOperative := true} == true)

-- declaration with signs also erected (P01): every requirement met
#guard (declarationAuthorized {otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := true, consistentWithFederalLaw := true, sectionOperative := true, signsErected := true} == true)

-- segment not otherwise 65 (P01): only highways otherwise subject to 65 mph maximum
#guard (declarationAuthorized {otherwiseMax65 := false, consultedCHP := true, determinationMade := true, chpApproved := true, consistentWithFederalLaw := true, sectionOperative := true} == false)

-- no CHP consultation (P01): determination must follow consultation with CHP
#guard (declarationAuthorized {otherwiseMax65 := true, consultedCHP := false, determinationMade := true, chpApproved := true, consistentWithFederalLaw := true, sectionOperative := true} == false)

-- no determination (P01): needs engineering/design determination
#guard (declarationAuthorized {otherwiseMax65 := true, consultedCHP := true, determinationMade := false, chpApproved := true, consistentWithFederalLaw := true, sectionOperative := true} == false)

-- no CHP approval (P01): declaration needs CHP approval
#guard (declarationAuthorized {otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := false, consistentWithFederalLaw := true, sectionOperative := true} == false)

-- inconsistent with federal law (P02): determination only if fully consistent with federal law
#guard (declarationAuthorized {otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := true, consistentWithFederalLaw := false, sectionOperative := true} == false)

-- section not yet operative (P04): section operative only from 22366(c) date
#guard (declarationAuthorized {otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := true, consistentWithFederalLaw := true, sectionOperative := false} == false)

-- 71 mph on posted 70 highway (P03): greater than 70
#guard (exceedsPosted70 {otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := true, consistentWithFederalLaw := true, sectionOperative := true, signsErected := true, driverSpeedMph := 71} == true)

-- exactly 70 mph (P03): 70 is not greater than 70
#guard (exceedsPosted70 {otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := true, consistentWithFederalLaw := true, sectionOperative := true, signsErected := true, driverSpeedMph := 70} == false)

-- 69 mph (P03): under 70
#guard (exceedsPosted70 {otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := true, consistentWithFederalLaw := true, sectionOperative := true, signsErected := true, driverSpeedMph := 69} == false)

-- 85 mph (P03): well over 70
#guard (exceedsPosted70 {otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := true, consistentWithFederalLaw := true, sectionOperative := true, signsErected := true, driverSpeedMph := 85} == true)

-- 80 mph, no CHP approval (P01 P03): no valid 70 mph declaration, so not 'that highway'
#guard (exceedsPosted70 {otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := false, consistentWithFederalLaw := true, sectionOperative := true, signsErected := true, driverSpeedMph := 80} == false)

-- 80 mph, section not operative (P04 P03): section not operative
#guard (exceedsPosted70 {otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := true, consistentWithFederalLaw := true, sectionOperative := false, signsErected := true, driverSpeedMph := 80} == false)

-- 80 mph, federal inconsistency (P02 P03): no valid declaration
#guard (exceedsPosted70 {otherwiseMax65 := true, consultedCHP := true, determinationMade := true, chpApproved := true, consistentWithFederalLaw := false, sectionOperative := true, signsErected := true, driverSpeedMph := 80} == false)

-- 80 mph, segment not otherwise 65 (P01 P03): no valid declaration on that segment
#guard (exceedsPosted70 {otherwiseMax65 := false, consultedCHP := true, determinationMade := true, chpApproved := true, consistentWithFederalLaw := true, sectionOperative := true, signsErected := true, driverSpeedMph := 80} == false)

-- nothing (P01): no condition met
#guard (declarationAuthorized {} == false)

-- audit 1 case 0 (whole section): The 70 mph declaration covers only vehicles not subject to Section 22406. For a 22406 vehicle there is no posted 70 limit that applies to it, so going 71 is not a breach of subdivision (b) as exceedsPosted70 defines it. The other side would say (b)'s 'No person shall drive a vehicle' covers every vehicle. But '70 miles per hour, as posted' points back to the declaration, and the declaration leaves these vehicles out.
#guard !(exceedsPosted70 { validDeclaration with driverSpeedMph := 71, vehicleSubjectTo22406 := true } == true)

end CaliforniaLaw.VEH.S22356
