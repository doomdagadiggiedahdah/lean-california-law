/-!
# Vehicle Code § 21451

Status: **passed**

## The law

Stats. 2022, Ch. 957, Sec. 1 (AB 2147, 2021-22 session). In force from 2023-01-01.

**P01** (a) A driver facing a circular green signal shall proceed straight through or turn right or left or make a U-turn unless a sign prohibits a U-turn.

**P02** Any driver, including one turning, shall yield the right-of-way to other traffic and to pedestrians lawfully within the intersection or an adjacent crosswalk.

**P03** (b) A driver facing a green arrow signal, shown alone or in combination with another indication, shall enter the intersection only to make the movement indicated by that green arrow or any other movement that is permitted by other indications shown at the same time.

**P04** A driver facing a left green arrow may also make a U-turn unless prohibited by a sign.

**P05** A
driver shall yield the right-of-way to other traffic and to a pedestrian lawfully within the intersection or an adjacent crosswalk.

**P06** (c) A pedestrian facing a circular green signal, unless prohibited by sign or otherwise directed by a pedestrian control signal as provided in Section 21456, may proceed across the roadway within any marked or unmarked crosswalk, but shall yield the right-of-way to vehicles lawfully within the intersection at the time that signal is first shown.

**P07** (d) A pedestrian facing a green arrow turn signal, unless otherwise directed by a pedestrian control signal as provided in Section 21456, shall not enter the roadway.

**P08** (e) (1) A peace officer, as defined in Chapter 4.5 (commencing with
Section 830) of Title 3 of Part 2 of the Penal Code, shall not stop a pedestrian for a violation of subdivision (c) or (d) unless a reasonably careful person would realize there is an immediate danger of a collision with a moving vehicle or other device moving exclusively by human power.

**P09** (2) This subdivision does not relieve a pedestrian from the duty of using due care for their safety.

**P10** (3) This subdivision does not relieve a driver of a vehicle from the duty of exercising due care for the safety of any pedestrian within the roadway.
-/

/-!
## Choices made where the text is open

- Does "lawfully" in P02/P05 also limit "other traffic"? I read it as limiting pedestrians only, so a driver yields to any other traffic in the path, lawful or not.
- P02 ("Any driver, including one turning") and P05 ("A driver") are worded differently. I treated them as the same duty. Is that right?
- With no green indication at all, the section says nothing. I return `some false` for movement permitted. Should it be "not covered" instead?
- Does a U-turn sign also limit a U-turn permitted by "other indications" (P03)? I said no; the section names the sign only in P01 and P04.
- A circular green shown with a green arrow: I add up the permissions (circular green counts as an "other indication"). Confirm.
- For a pedestrian facing both a circular green and a green arrow (P06 and P07), I let the pedestrian signal showing "permits crossing" lift the bar. Confirm.
- If the officer is not a peace officer, P08 does not apply to them; I return `some false` (no power given by this section). Confirm.
- P06's duty to yield to vehicles lawfully in the intersection when the signal first showed, and P09/P10 (due care), are not modelled. The header has no fact for when the signal first showed.
- Header gap: no fact says whether a P06/P07 violation actually occurred, so `officerMayStopPedestrian` covers only the P08 limit.
- P02/P05: whether "lawfully" also qualifies "other traffic". A driver with other traffic in the intersection that is there unlawfully (otherTrafficLawful = false) could go either way for driverMustYield.
- P02/P05: whether the duty to yield applies to a driver who faces neither a circular green nor a green arrow. Each sentence sits under a subdivision about one kind of signal.
- P01/P03: a driver facing no green indication at all. The section grants nothing and forbids nothing, so driverMovementPermitted could be some false or left open.
- P06/P07: a pedestrian facing a green arrow with no circular green, where the pedestrian signal shows WALK. P07 no longer bars entry, but P06 gives no permission without a circular green, and the actual permission sits in Section 21456.
- P06: a pedestrian facing no circular green and no green arrow. The section does not say.
- P08: a person stopping the pedestrian who is not a peace officer (officerIsPeaceOfficer = false). P08 only limits peace officers, so the section doesn't settle what officerMayStopPedestrian should return.
- Role mismatch (e.g. driver functions called with role = pedestrian): the section does not say what the result should be.
-/

/-!
## Points a checker marked as unclear or missing

- P02/P05 'yield ... to other traffic and to pedestrians lawfully within the intersection'. The code applies 'lawfully' only to pedestrians, so the driver yields to unlawful other traffic too (otherTrafficLawful is ignored). That is a fair reading.
- P02 sits in (a) (circular green) and P05 in (b) (green arrow). The code applies one yield duty to every driver, even one facing no green. The two provisions are worded the same, so this only matters for a driver facing neither, where the section is arguably silent.
- P08 only limits peace officers and gives no stop power to anyone. The code returns some true for a peace officer when there is danger (meaning 'not barred'), but some false for a non-peace officer (meaning 'no power granted'). These two answers mean different things. A non-peace officer is not barred by P08, so some true would also be defensible.
- otherIndicationMovements containing uTurn is permitted even when uTurnSignProhibits is true. P03 says 'permitted by other indications', and it is unclear whether a prohibiting sign defeats that. The code's choice (the sign limits only P01/P04) is arguable.
- A pedestrian facing only a green arrow, with a pedestrian signal that permits crossing, gets some false. P07's bar is lifted, but this section gives positive permission only under P06 (circular green). Permission from the pedestrian signal itself belongs to Sec. 21456, so the code's answer is a fair reading for this section alone.
- P02/P05 'other traffic and pedestrians lawfully within the intersection or an adjacent crosswalk'. The code applies 'lawfully' to pedestrians only and ignores otherTrafficLawful (driverMustYield {otherTrafficInIntersection := true, otherTrafficLawful := false} == some true). The alternative reading, where 'lawfully within the intersection' qualifies other traffic too, would give some false. Both readings are grammatically available, and the code's choice is stated.
- P02 is in subdivision (a) (circular green) and P05 in (b) (green arrow). driverMustYield returns some true even when the driver faces no green at all. 'Any driver' supports this literally, but the section arguably speaks only of drivers facing green.
- The pedestrian faces both a circular green and a green arrow, with no pedestrian signal. P06 permits and P07 forbids. The code lets P07 win (some false), which is a fair way to resolve the conflict.
- driverMovementPermitted {otherIndicationMovements := [Movement.straight]} with no circular green and no green arrow returns some true. The field is defined as indications shown with a green arrow, so this input does not fit the field's meaning. With no green, the section itself grants nothing.
- A U-turn listed in otherIndicationMovements (or as a U-turn green arrow) is permitted even if uTurnSignProhibits. P01/P04 tie the sign exception only to their own permissions, so the code's choice is defensible.
- officerMayStopPedestrian returns some false for a non-peace officer. P08 only restricts peace officers and grants no power, so 'not permitted by this section' is a fair answer. The section says nothing either way about non-peace officers.
- otherTrafficInIntersection merges traffic 'in or entering the intersection so as to be in the driver's path'. The words say 'within the intersection' (if that phrase qualifies traffic at all). With one Bool, the facts cannot separate traffic that is entering from traffic that is within.
-/

namespace CaliforniaLaw.VEH.S21451

/-- Who the question is about. -/
inductive Role where
  /-- A driver of a vehicle approaching or in the intersection (P01-P05, P10). -/
  | driver
  /-- A pedestrian (P06-P09). -/
  | pedestrian
  deriving DecidableEq, Repr

/-- A movement a driver may make at the intersection (P01, P03, P04). -/
inductive Movement where
  /-- Proceed straight through. -/
  | straight
  /-- Turn left. -/
  | left
  /-- Turn right. -/
  | right
  /-- Make a U-turn. -/
  | uTurn
  deriving DecidableEq, Repr

/-- What a pedestrian control signal (Section 21456) shows the pedestrian (P06, P07). -/
inductive PedSignal where
  /-- No pedestrian control signal is shown or applies. -/
  | none
  /-- A pedestrian control signal directs the pedestrian to cross/enter the roadway (e.g. WALK). -/
  | permitsCrossing
  /-- A pedestrian control signal directs the pedestrian not to cross/enter (e.g. DON'T WALK). -/
  | prohibitsCrossing
  deriving DecidableEq, Repr

/-- A calendar date. -/
structure Date where
  /-- Year, e.g. 2023. -/
  year : Nat
  /-- Month, 1 to 12. -/
  month : Nat
  /-- Day of month, 1 to 31. -/
  day : Nat
  deriving DecidableEq, Repr

/-- All the facts about one situation at a signal-controlled intersection. Questions are about the
person named in `role`; fields about the other role are ignored. -/
structure Case where
  /-- Date of the event in question (the movement, the crossing, or the stop). The section is in
  force only from 2023-01-01 (header). -/
  eventDate : Date := { year := 2023, month := 1, day := 1 }
  /-- Whether the question is about a driver or a pedestrian. -/
  role : Role := Role.driver
  /-- Driver: the driver faces a circular green signal (P01). May be true at the same time as
  `greenArrows` being non-empty (circular green shown together with an arrow). -/
  facingCircularGreen : Bool := false
  /-- Driver: the movements indicated by green arrow signals the driver faces, alone or in
  combination with other indications (P03). Use `left`, `right` or `straight` only. Empty if no
  green arrow is shown. A left green arrow means the list contains `Movement.left` (P04). -/
  greenArrows : List Movement := []
  /-- Driver: movements permitted by indications shown at the same time as a green arrow other than
  a circular green (recorded by `facingCircularGreen`) and other than the green arrows themselves
  (recorded by `greenArrows`). Normally empty. Do not list what a circular green or a left arrow
  permits; the rules derive that (P01, P04). -/
  otherIndicationMovements : List Movement := []
  /-- Driver: the movement the driver wants to make (P01, P03). -/
  movement : Movement := Movement.straight
  /-- A sign prohibits U-turns at this intersection (P01, P04). -/
  uTurnSignProhibits : Bool := false
  /-- Driver: some other traffic (any vehicle or road user, including bicycles) is in or entering
  the intersection so as to be in the driver's path (P02, P05). -/
  otherTrafficInIntersection : Bool := false
  /-- Driver: that other traffic is lawfully within the intersection. Only meaningful when
  `otherTrafficInIntersection` is true. The section's wording may or may not apply "lawfully" to
  other traffic; both facts are recorded so the rules can choose (P02, P05). -/
  otherTrafficLawful : Bool := true
  /-- Driver: a pedestrian is lawfully within the intersection or an adjacent crosswalk (P02, P05). -/
  pedestrianLawfullyInIntersectionOrCrosswalk : Bool := false
  /-- Pedestrian: facing a circular green signal (P06). -/
  pedFacingCircularGreen : Bool := false
  /-- Pedestrian: facing a green arrow turn signal (P07). May also be true with a circular green. -/
  pedFacingGreenArrow : Bool := false
  /-- Pedestrian: a sign prohibits proceeding across the roadway (P06). -/
  pedSignProhibits : Bool := false
  /-- Pedestrian: the pedestrian is crossing within a marked or unmarked crosswalk (P06). -/
  pedInCrosswalk : Bool := true
  /-- Pedestrian: what the pedestrian control signal shows (Section 21456; its rules are left to
  that section) (P06, P07). -/
  pedSignal : PedSignal := PedSignal.none
  /-- Officer: the person who would stop the pedestrian is a peace officer as defined in Penal Code
  Title 3, Part 2, Chapter 4.5 (commencing Section 830). Left to the Penal Code; one yes/no (P08). -/
  officerIsPeaceOfficer : Bool := true
  /-- Officer: a reasonably careful person would realize there is an immediate danger of a collision
  with a moving vehicle or other device moving exclusively by human power. Left to judgment; one
  yes/no (P08). -/
  reasonablyCarefulPersonSeesImmediateCollisionDanger : Bool := false
  deriving DecidableEq, Repr

/-- Helper: the section is in force when the event year is 2023 or later (it starts 2023-01-01,
so any date in 2023 or after qualifies). -/
def inForce (c : Case) : Bool := decide (2023 ≤ c.eventDate.year)

/-- Helper: does a list of movements contain the given movement. -/
def hasMove (l : List Movement) (m : Movement) : Bool := decide (m ∈ l)

/-- `none` if `eventDate` is before 2023-01-01 (section not in force). Otherwise `some true` if the
driver (role = driver) may make `movement` under the signal indications shown: facing a circular
green, straight/left/right, and a U-turn unless a sign prohibits it; facing green arrows, the arrow
movements, movements permitted by other simultaneous indications, and a U-turn if a left arrow is
shown and no sign prohibits it. Does NOT cover the duty to yield or due care (see
`driverMustYield`), nor any other law. -/
-- P01: "A driver facing a circular green signal shall proceed straight through or turn right or
-- left or make a U-turn unless a sign prohibits a U-turn."
-- P03: "...shall enter the intersection only to make the movement indicated by that green arrow or
-- any other movement that is permitted by other indications shown at the same time."
-- P04: "A driver facing a left green arrow may also make a U-turn unless prohibited by a sign."
-- Plainest reading: a circular green shown with an arrow counts as one of the "other indications",
-- so the permissions add up. With no green at all this section permits nothing: `some false`.
-- A U-turn sign limits only P01 and P04, not movements listed in otherIndicationMovements.
def driverMovementPermitted (c : Case) : Option Bool :=
  if inForce c then
    let circular :=
      c.facingCircularGreen &&
        (match c.movement with
         | Movement.uTurn => !c.uTurnSignProhibits
         | _ => true)
    let arrow := hasMove c.greenArrows c.movement
    let leftUTurn :=
      hasMove c.greenArrows Movement.left && c.movement == Movement.uTurn && !c.uTurnSignProhibits
    let other := hasMove c.otherIndicationMovements c.movement
    -- P01, P03, P04 speak only of "a driver"; for a pedestrian no driver movement is permitted.
    some (c.role == Role.driver && (circular || arrow || leftUTurn || other))
  else none

/-- `none` if `eventDate` is before 2023-01-01. Otherwise `some true` if the driver (role = driver)
must yield the right-of-way, whether turning or not, to other traffic or to pedestrians lawfully
within the intersection or an adjacent crosswalk. Does NOT say whether the movement itself is
permitted, and does not cover due care generally. -/
-- P02: "Any driver, including one turning, shall yield the right-of-way to other traffic and to
-- pedestrians lawfully within the intersection or an adjacent crosswalk."
-- P05: "A driver shall yield the right-of-way to other traffic and to a pedestrian lawfully within
-- the intersection or an adjacent crosswalk."
-- Plainest reading: "lawfully" attaches to pedestrians only, so any other traffic in the path must
-- be yielded to, lawful or not. P02 and P05 are treated as the same duty (unclear; see questions).
def driverMustYield (c : Case) : Option Bool :=
  if inForce c then
    some (c.role == Role.driver &&
      (c.otherTrafficInIntersection || c.pedestrianLawfullyInIntersectionOrCrosswalk))
  else none

/-- `none` if `eventDate` is before 2023-01-01. Otherwise `some true` if the pedestrian
(role = pedestrian) may proceed across the roadway: under P06 (circular green, in a crosswalk, no
prohibiting sign, pedestrian signal not directing otherwise) and not barred by P07 (facing a green
arrow turn signal unless a pedestrian control signal directs otherwise). Does NOT cover the duty to
yield to vehicles already in the intersection or due care. -/
-- P06: "A pedestrian facing a circular green signal, unless prohibited by sign or otherwise
-- directed by a pedestrian control signal ..., may proceed across the roadway within any marked or
-- unmarked crosswalk"
-- P07: "A pedestrian facing a green arrow turn signal, unless otherwise directed by a pedestrian
-- control signal ..., shall not enter the roadway."
-- Plainest reading: a pedestrian signal that prohibits crossing removes the P06 permission; a
-- pedestrian signal that permits crossing lifts the P07 bar. Circular green with an arrow: barred
-- unless the pedestrian signal permits crossing.
def pedestrianMayEnterRoadway (c : Case) : Option Bool :=
  if inForce c then
    let p06 := c.pedFacingCircularGreen && c.pedInCrosswalk && !c.pedSignProhibits &&
      c.pedSignal != PedSignal.prohibitsCrossing
    let p07bar := c.pedFacingGreenArrow && c.pedSignal != PedSignal.permitsCrossing
    some (c.role == Role.pedestrian && p06 && !p07bar)
  else none

/-- `none` if `eventDate` is before 2023-01-01. Otherwise `some true` if a peace officer may stop the
pedestrian (role = pedestrian) for a violation of P06 or P07 (the pedestrian signal rules). Does NOT
cover stops for any other reason, nor whether a violation occurred. -/
-- P08: "A peace officer ... shall not stop a pedestrian for a violation of subdivision (c) or (d)
-- unless a reasonably careful person would realize there is an immediate danger of a collision
-- with a moving vehicle or other device moving exclusively by human power."
-- The limit binds only peace officers; a non-peace officer is not given a power by this section,
-- so `some false`.
def officerMayStopPedestrian (c : Case) : Option Bool :=
  if inForce c then
    some (c.role == Role.pedestrian && c.officerIsPeaceOfficer &&
      c.reasonablyCarefulPersonSeesImmediateCollisionDanger)
  else none

-- Tests
#guard driverMovementPermitted { eventDate := { year := 2022, month := 12, day := 31 }, facingCircularGreen := true } == none
#guard driverMovementPermitted { facingCircularGreen := true, movement := Movement.left } == some true
#guard driverMovementPermitted { facingCircularGreen := true, movement := Movement.uTurn } == some true
#guard driverMovementPermitted { facingCircularGreen := true, movement := Movement.uTurn, uTurnSignProhibits := true } == some false
#guard driverMovementPermitted { greenArrows := [Movement.right], movement := Movement.left } == some false
#guard driverMovementPermitted { greenArrows := [Movement.left], movement := Movement.uTurn } == some true
#guard driverMovementPermitted { greenArrows := [Movement.left], movement := Movement.uTurn, uTurnSignProhibits := true } == some false
#guard driverMovementPermitted { greenArrows := [Movement.right], otherIndicationMovements := [Movement.straight], movement := Movement.straight } == some true
#guard driverMovementPermitted { role := Role.pedestrian, facingCircularGreen := true } == some false
#guard driverMovementPermitted { role := Role.pedestrian, greenArrows := [Movement.left], movement := Movement.left } == some false
#guard driverMustYield { role := Role.pedestrian, otherTrafficInIntersection := true } == some false
#guard driverMustYield { otherTrafficInIntersection := true, otherTrafficLawful := false } == some true
#guard driverMustYield {} == some false
#guard driverMustYield { pedestrianLawfullyInIntersectionOrCrosswalk := true } == some true
#guard pedestrianMayEnterRoadway { role := Role.pedestrian, pedFacingCircularGreen := true } == some true
#guard pedestrianMayEnterRoadway { role := Role.pedestrian, pedFacingCircularGreen := true, pedInCrosswalk := false } == some false
#guard pedestrianMayEnterRoadway { role := Role.pedestrian, pedFacingCircularGreen := true, pedSignal := PedSignal.prohibitsCrossing } == some false
#guard pedestrianMayEnterRoadway { role := Role.pedestrian, pedFacingGreenArrow := true } == some false
#guard pedestrianMayEnterRoadway { role := Role.pedestrian, pedFacingCircularGreen := true, pedFacingGreenArrow := true, pedSignal := PedSignal.permitsCrossing } == some true
#guard officerMayStopPedestrian { role := Role.pedestrian } == some false
#guard officerMayStopPedestrian { role := Role.pedestrian, reasonablyCarefulPersonSeesImmediateCollisionDanger := true } == some true
#guard officerMayStopPedestrian { role := Role.pedestrian, officerIsPeaceOfficer := false, reasonablyCarefulPersonSeesImmediateCollisionDanger := true } == some false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- circular green, left, day after start (header P01): after the start date; circular green: may turn left
#guard (driverMovementPermitted { eventDate := { year := 2023, month := 1, day := 2 }, facingCircularGreen := true, movement := Movement.left } == some true)

-- circular green, U-turn, no sign (P01): circular green: U-turn allowed unless a sign prohibits it
#guard (driverMovementPermitted { facingCircularGreen := true, movement := Movement.uTurn } == some true)

-- circular green, U-turn, sign prohibits (P01): sign prohibits U-turn
#guard (driverMovementPermitted { facingCircularGreen := true, movement := Movement.uTurn, uTurnSignProhibits := true } == some false)

-- left arrow only, straight (P03): green arrow: enter only for the indicated movement
#guard (driverMovementPermitted { greenArrows := [Movement.left], movement := Movement.straight } == some false)

-- left arrow, U-turn, no sign (P03 P04): left green arrow also allows a U-turn unless prohibited by sign
#guard (driverMovementPermitted { greenArrows := [Movement.left], movement := Movement.uTurn } == some true)

-- left arrow, U-turn, sign prohibits (P03 P04): U-turn prohibited by sign
#guard (driverMovementPermitted { greenArrows := [Movement.left], movement := Movement.uTurn, uTurnSignProhibits := true } == some false)

-- right arrow only, U-turn (P03 P04): U-turn extension is only for a left green arrow
#guard (driverMovementPermitted { greenArrows := [Movement.right], movement := Movement.uTurn } == some false)

-- right arrow plus other indication permitting straight (P03): movement permitted by other indications shown at the same time
#guard (driverMovementPermitted { greenArrows := [Movement.right], otherIndicationMovements := [Movement.straight], movement := Movement.straight } == some true)

-- circular green with right arrow, left turn (P01 P03): left turn permitted by the circular green shown at the same time as the arrow
#guard (driverMovementPermitted { facingCircularGreen := true, greenArrows := [Movement.right], movement := Movement.left } == some true)

-- movement: day before in force (header): in force only from 2023-01-01
#guard (driverMovementPermitted { eventDate := { year := 2022, month := 12, day := 31 }, facingCircularGreen := true } == (none : Option Bool))

-- movement: first day in force (header P01): exactly on the start date
#guard (driverMovementPermitted { eventDate := { year := 2023, month := 1, day := 1 }, facingCircularGreen := true } == some true)

-- circular green, pedestrian lawfully in crosswalk (P02): must yield to pedestrians lawfully within an adjacent crosswalk
#guard (driverMustYield { facingCircularGreen := true, pedestrianLawfullyInIntersectionOrCrosswalk := true } == some true)

-- circular green, lawful other traffic, turning left (P02): any driver, including one turning, yields to other traffic
#guard (driverMustYield { facingCircularGreen := true, movement := Movement.left, otherTrafficInIntersection := true, otherTrafficLawful := true } == some true)

-- circular green, nobody else (P02): no traffic or pedestrian to yield to
#guard (driverMustYield { facingCircularGreen := true } == some false)

-- left arrow, lawful other traffic (P05): green-arrow driver yields to other traffic
#guard (driverMustYield { greenArrows := [Movement.left], movement := Movement.left, otherTrafficInIntersection := true, otherTrafficLawful := true } == some true)

-- pedestrian circular green, crosswalk (P06): may proceed across within a crosswalk
#guard (pedestrianMayEnterRoadway { role := Role.pedestrian, pedFacingCircularGreen := true } == some true)

-- pedestrian circular green, sign prohibits (P06): unless prohibited by sign
#guard (pedestrianMayEnterRoadway { role := Role.pedestrian, pedFacingCircularGreen := true, pedSignProhibits := true } == some false)

-- pedestrian circular green, not in crosswalk (P06): permission is only within a marked or unmarked crosswalk
#guard (pedestrianMayEnterRoadway { role := Role.pedestrian, pedFacingCircularGreen := true, pedInCrosswalk := false } == some false)

-- pedestrian circular green, DON'T WALK (P06): otherwise directed by a pedestrian control signal
#guard (pedestrianMayEnterRoadway { role := Role.pedestrian, pedFacingCircularGreen := true, pedSignal := PedSignal.prohibitsCrossing } == some false)

-- pedestrian green arrow only (P07): facing green arrow turn signal: shall not enter the roadway
#guard (pedestrianMayEnterRoadway { role := Role.pedestrian, pedFacingGreenArrow := true } == some false)

-- pedestrian circular green plus green arrow, no ped signal (P06 P07): P07 bars entry when facing a green arrow without a pedestrian signal directing otherwise
#guard (pedestrianMayEnterRoadway { role := Role.pedestrian, pedFacingCircularGreen := true, pedFacingGreenArrow := true } == some false)

-- pedestrian circular green plus green arrow, WALK (P06 P07): pedestrian control signal directs otherwise, lifting the P07 bar; P06 permits
#guard (pedestrianMayEnterRoadway { role := Role.pedestrian, pedFacingCircularGreen := true, pedFacingGreenArrow := true, pedSignal := PedSignal.permitsCrossing } == some true)

-- officer, no immediate danger (P08): shall not stop unless immediate danger of collision
#guard (officerMayStopPedestrian { role := Role.pedestrian, officerIsPeaceOfficer := true, reasonablyCarefulPersonSeesImmediateCollisionDanger := false } == some false)

-- officer, immediate danger (P08): exception: reasonably careful person would realize immediate danger
#guard (officerMayStopPedestrian { role := Role.pedestrian, officerIsPeaceOfficer := true, reasonablyCarefulPersonSeesImmediateCollisionDanger := true } == some true)

-- audit 1 case 0 (whole section): P01's permission applies only to 'a driver'; the person here is a pedestrian, whose movement is governed by P06/P07, and the header says the driver-only field facingCircularGreen is ignored when role is pedestrian, so no driver movement is permitted (some false). The other side's argument, that facingCircularGreen = true triggers P01, depends on reading a driver field for a pedestrian, which neither the section nor the header supports, so the answer is not unclear.
#guard (driverMovementPermitted { role := Role.pedestrian, facingCircularGreen := true } == some false)

end CaliforniaLaw.VEH.S21451
