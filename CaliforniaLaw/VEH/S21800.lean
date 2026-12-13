/-!
# Vehicle Code § 21800

Status: **passed**

## The law

Stats. 2009, Ch. 200, Sec. 11 (SB 734, 2009-10 session). In force from 2010-01-01.

**P01** (a) The driver of a vehicle approaching an intersection shall yield the right-of-way to any vehicle which has entered the intersection from a different highway.

**P02** (b) (1) When two vehicles enter an intersection from different highways at the same time, the driver of the vehicle on the left shall yield the right-of-way to the vehicle on his or her immediate right, except that the driver of any vehicle on a terminating highway shall yield the right-of-way to any vehicle on the intersecting continuing highway.

**P03** (2) For the purposes of this section, “terminating highway” means a highway which intersects, but does not continue beyond the
intersection, with another highway which does continue beyond the intersection.

**P04** (c) When two vehicles enter an intersection from different highways at the same time and the intersection is controlled from all directions by stop signs, the driver of the vehicle on the left shall yield the right-of-way to the vehicle on his or her immediate right.

**P05** (d) (1) The driver of any vehicle approaching an intersection which has official traffic control signals that are inoperative shall stop at the intersection, and may proceed with caution when it is safe to do so.

**P06** (2) When two vehicles enter an intersection from different highways at the same time, and the official traffic control signals for the intersection are inoperative, the driver of the vehicle on the left shall yield the right-of-way to the
vehicle on his or her immediate right, except that the driver of any vehicle on a terminating highway shall yield the right-of-way to any vehicle on the intersecting continuing highway.

**P07** (e) This section does not apply to any of the following:

**P08** (1) Any intersection controlled by an official traffic control signal or yield right-of-way sign.

**P09** (2) Any intersection controlled by stop signs from less than all directions.

**P10** (3) When vehicles are approaching each other from opposite directions and the driver of one of the vehicles intends to make, or is making, a left turn.
-/

/-!
## Choices made where the text is open

- P02/P06: when exactly one highway is terminating, I read the "except" as replacing the left/right test (the continuing-highway driver does not yield even if the terminating vehicle is on their right). Please confirm.
- P04 vs P02: at an all-way stop I applied only the left/right rule (no terminating-highway exception), because otherwise P04 would be redundant. Should the terminating exception also apply there?
- P08: I treated inoperative signals as NOT "controlled by an official traffic control signal", so the section still applies. A yield sign excepts the section even if signals are inoperative.
- P05/P10: the stop duty is switched off by the P07-P10 exceptions (as the list of facts describes). Whether an all-way stop sign plus inoperative signals changes the P05 stop duty is not addressed.
- P01 "approaching" vs P02 "enter": I treated P01 as applying only when the other vehicle has already entered from a different highway (header's otherAlreadyEntered); the subject's own entry timing is not modelled.
- P10: "approaching from opposite directions" is taken from the case flag; header has no field for whether the left-turning vehicle is the subject or the other (either counts).
- All-way stop (P04) at a T-intersection where the terminating/continuing exception of P02 conflicts with P04's left-yields-to-right rule: P04 has no terminating-highway exception, and the section does not say whether P02's exception also governs all-way-stop intersections.
- Two vehicles entering at the same time where the subject is "approaching" and the other is "entering": whether P01 alone (yield to any vehicle that has entered from a different highway) puts a duty on the subject on the right is not settled; the cases above rely on P02 giving the right of way to the vehicle on the right.
- Inoperative signals plus a yield sign or all-way stop signs: whether the intersection still counts as "controlled by" a yield sign (P08), or whether P05 and P04 both apply, depends on how the signs and dead signals interact; left out.
- Operative signals: whether the P08 exclusion turns off only the yield duty, or whether mustStop is false just because the signals are not inoperative (either way it is false, so that case is included); whether P08 covers a signal that is partly working is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- All-way stop (P04) vs P02's terminating-highway exception at a T with no signals. P02's words cover every simultaneous entry from different highways, so a vehicle on the terminating highway would still have to yield to a vehicle on its left on the continuing highway. But if P02 kept applying at all-way stops, P04 would add nothing, since it would just repeat P02's right-hand rule. So treating P04 as replacing the exception at all-way stops is a fair reading. The code does this, and I have not counted it as a counterexample.
- P02/P06 'except that' is read as replacing the right-hand rule. A vehicle on the continuing highway therefore does not yield to a vehicle on a terminating highway on its immediate right. The alternative is that both duties stack and each vehicle owes the other the right-of-way, which makes no sense, so the code's reading is fair.
- P08 'controlled by an official traffic control signal' is read as operating signals only, so inoperative signals stay within P05/P06. Otherwise (d) would never apply, so this is fair.
- P02/P04 interaction at an all-way stop. The code applies both duties together: mustYield {stopSigns := .allDirections, subjectHighway := .continuing, otherHighway := .terminating, otherOnSubjectImmediateRight := true} is true (P04), while the terminating vehicle also must yield (P02). So both drivers must yield to each other. Another reading treats P04 as the specific rule for all-way stops that displaces P02's terminating exception. Under that reading a terminating subject with the continuing vehicle on its left would NOT yield, but the code says true. The text does not settle which reading is right.
- In P02/P06 the code reads the terminating-highway 'except' as removing the continuing vehicle's left/right duty (continuing subject with terminating vehicle on its right -> false). This is the natural reading of 'except', but the clause could also be read as only adding a duty for the terminating vehicle.
- The code treats inoperative signals as not 'controlled by an official traffic control signal' (P08). Any other reading would make P05/P06 dead letters, so this choice is reasonable.
- The code applies the P10 exclusion (opposite directions with a left turn) to the P05 stop duty as well. This follows the literal 'This section does not apply'.
- Whether the subject is actually 'approaching' the intersection (P01, P05) is not a field; the code assumes it is. HighwayKind combinations that P03 rules out (for example terminating vs. neither) fall back to the left/right rule, and nothing checks that the facts are consistent.
-/

namespace CaliforniaLaw.VEH.S21800

/-- Status of official traffic control signals at the intersection (P05, P06, P08). -/
inductive SignalStatus where
  /-- No official traffic control signals at the intersection. -/
  | none
  /-- Signals are present and operating; the intersection is controlled by an official traffic control signal (P08). -/
  | operative
  /-- Signals are present but inoperative (P05, P06). -/
  | inoperative
  deriving DecidableEq, Repr

/-- Stop sign control at the intersection (P04, P09). -/
inductive StopSigns where
  /-- No stop signs control the intersection. -/
  | none
  /-- Stop signs control some but not all directions (P09). -/
  | someDirections
  /-- Stop signs control all directions (P04). -/
  | allDirections
  deriving DecidableEq, Repr

/-- When the other vehicle entered the intersection relative to the subject vehicle (P01, P02). -/
inductive EntryTiming where
  /-- The other vehicle had already entered the intersection before the subject vehicle's driver (who is still approaching) (P01). -/
  | otherAlreadyEntered
  /-- Both vehicles entered at the same time (P02, P04, P06). -/
  | sameTime
  /-- Neither of the above (for example the subject vehicle entered first). -/
  | otherNotEarlier
  deriving DecidableEq, Repr

/-- Kind of highway at the intersection (P03). -/
inductive HighwayKind where
  /-- A terminating highway: intersects another highway but does not continue beyond the intersection, while the other highway does (P03). -/
  | terminating
  /-- The intersecting continuing highway: continues beyond the intersection and is met by a terminating highway (P03). -/
  | continuing
  /-- Neither: for example a four-way crossing where both highways continue. -/
  | neither
  deriving DecidableEq, Repr

/-- Date scope: this section version is in force from 2010-01-01. All cases are assumed to concern events on or after
that date; no date field is recorded, and events before it are out of scope.

A two-vehicle situation at one intersection. The "subject" vehicle is the one whose driver's duty is asked about;
the "other" vehicle is the second vehicle. -/
structure Case where
  /-- Signals at the intersection (P05, P06, P08). -/
  signals : SignalStatus := .none
  /-- True if the intersection is controlled by a yield right-of-way sign (P08). -/
  yieldSign : Bool := false
  /-- Stop sign control at the intersection (P04, P09). -/
  stopSigns : StopSigns := .none
  /-- True if the two vehicles approach/enter from different highways (P01, P02). False if the same highway. -/
  differentHighways : Bool := true
  /-- Entry timing of the other vehicle relative to the subject vehicle (P01, P02). -/
  timing : EntryTiming := .sameTime
  /-- True if the other vehicle is on the subject vehicle's immediate right (so the subject is on the left) (P02, P04, P06). -/
  otherOnSubjectImmediateRight : Bool := false
  /-- Kind of highway the subject vehicle is on (P02, P03, P06). -/
  subjectHighway : HighwayKind := .neither
  /-- Kind of highway the other vehicle is on (P02, P03, P06). For a T-intersection, one vehicle is
  `.terminating` and the other `.continuing`. -/
  otherHighway : HighwayKind := .neither
  /-- True if the two vehicles are approaching each other from opposite directions (P10). -/
  oppositeDirections : Bool := false
  /-- True if the driver of either vehicle intends to make, or is making, a left turn (P10). -/
  eitherTurningLeft : Bool := false
  deriving DecidableEq, Repr

/-- Must the subject vehicle's driver yield the right-of-way to the other vehicle under this section (P01, P02, P04, P06, P07-P10)?
True means the section requires yielding. False means this section does not require it (including when the section does not apply).
Does NOT cover other duties such as the stop requirement of P05, other sections, or comparative fault. -/
-- P07-P10: "This section does not apply to any of the following: (1) Any intersection
-- controlled by an official traffic control signal or yield right-of-way sign. (2) Any
-- intersection controlled by stop signs from less than all directions. (3) When vehicles are
-- approaching each other from opposite directions and the driver of one of the vehicles
-- intends to make, or is making, a left turn."
-- (Inoperative signals are not "controlled by" a signal: P05/P06 cover them.)
-- P01: "The driver of a vehicle approaching an intersection shall yield the right-of-way to any
-- vehicle which has entered the intersection from a different highway."
-- P02/P06: "When two vehicles enter an intersection from different highways at the same time,
-- the driver of the vehicle on the left shall yield the right-of-way to the vehicle on his or her
-- immediate right, except that the driver of any vehicle on a terminating highway shall yield
-- the right-of-way to any vehicle on the intersecting continuing highway."
-- Plainest reading: the "except" replaces the left/right test when exactly one highway is
-- terminating: the terminating one yields, the continuing one does not (even if the other is
-- on its right).
-- P04: "...controlled from all directions by stop signs, the driver of the vehicle on the left
-- shall yield the right-of-way to the vehicle on his or her immediate right." This adds a
-- left/right duty with no terminating-highway exception; it does not displace P02/P06.
-- P03: terminating/continuing come from the highway kinds in the case.
def mustYield (c : Case) : Bool :=
  let excepted :=
    c.signals == .operative || c.yieldSign || c.stopSigns == .someDirections ||
    (c.oppositeDirections && c.eitherTurningLeft)
  let p01 := c.differentHighways && c.timing == .otherAlreadyEntered
  let sameTimeDiff := c.differentHighways && c.timing == .sameTime
  let rightRule := c.otherOnSubjectImmediateRight
  let terminatingRule :=
    if c.subjectHighway == .terminating && c.otherHighway == .continuing then true
    else if c.subjectHighway == .continuing && c.otherHighway == .terminating then false
    else rightRule
  -- P02 and P06 apply whenever their conditions are met (nothing in (e) removes them
  -- at an all-way stop or with dark signals); P04 is a separate, additional duty.
  -- The duties are cumulative: the subject must yield if ANY of them applies.
  let p04 := c.stopSigns == .allDirections && rightRule
  !excepted && (p01 || (sameTimeDiff && (terminatingRule || p04)))

/-- Must the subject vehicle's driver stop at the intersection because the signals are inoperative (P05)?
True means a stop is required (the driver may then proceed with caution when safe). False means this section does not require a stop (including when exceptions in P07-P10 apply).
Does NOT cover who must yield afterwards. -/
-- P05: "The driver of any vehicle approaching an intersection which has official traffic control
-- signals that are inoperative shall stop at the intersection, and may proceed with caution when
-- it is safe to do so." Subject to the P07-P10 exceptions quoted above (a yield sign, stop
-- signs from some directions, or an opposite-direction left turn switch the duty off).
def mustStop (c : Case) : Bool :=
  let excepted :=
    c.signals == .operative || c.yieldSign || c.stopSigns == .someDirections ||
    (c.oppositeDirections && c.eitherTurningLeft)
  c.signals == .inoperative && !excepted

-- Tests
-- P01: other already entered, different highways
#guard mustYield { timing := .otherAlreadyEntered } == true
-- P01 does not apply on the same highway
#guard mustYield { timing := .otherAlreadyEntered, differentHighways := false } == false
-- subject entered first: no duty
#guard mustYield { timing := .otherNotEarlier, otherOnSubjectImmediateRight := true } == false
-- same time, other on right
#guard mustYield { otherOnSubjectImmediateRight := true } == true
-- same time, other on left
#guard mustYield { otherOnSubjectImmediateRight := false } == false
-- terminating subject yields even when other is on the left
#guard mustYield { subjectHighway := .terminating, otherHighway := .continuing } == true
-- continuing subject does not yield to terminating on its right
#guard mustYield { subjectHighway := .continuing, otherHighway := .terminating, otherOnSubjectImmediateRight := true } == false
-- all-way stop plus dark signals: terminating subject still yields to continuing (P06)
#guard mustYield { signals := .inoperative, stopSigns := .allDirections, subjectHighway := .terminating, otherHighway := .continuing } == true
-- all-way stop: P04 left/right duty also applies to a continuing subject
#guard mustYield { stopSigns := .allDirections, subjectHighway := .continuing, otherHighway := .terminating, otherOnSubjectImmediateRight := true } == true
-- all-way stop: terminating exception still applies without the right-hand test
#guard mustYield { stopSigns := .allDirections, subjectHighway := .terminating, otherHighway := .continuing } == true
-- all-way stop: right rule
#guard mustYield { stopSigns := .allDirections, otherOnSubjectImmediateRight := true } == true
-- stop signs some directions: section does not apply
#guard mustYield { stopSigns := .someDirections, otherOnSubjectImmediateRight := true } == false
-- operative signal / yield sign: does not apply
#guard mustYield { signals := .operative, timing := .otherAlreadyEntered } == false
#guard mustYield { yieldSign := true, timing := .otherAlreadyEntered } == false
-- opposite directions with left turn: does not apply
#guard mustYield { oppositeDirections := true, eitherTurningLeft := true, otherOnSubjectImmediateRight := true } == false
#guard mustYield { oppositeDirections := true, eitherTurningLeft := false, otherOnSubjectImmediateRight := true } == true
-- inoperative signals: P06 same-time rule
#guard mustYield { signals := .inoperative, otherOnSubjectImmediateRight := true } == true
-- stop duty
#guard mustStop { signals := .inoperative } == true
#guard mustStop { signals := .operative } == false
#guard mustStop { signals := .none } == false
#guard mustStop { signals := .inoperative, stopSigns := .someDirections } == false
#guard mustStop { signals := .inoperative, oppositeDirections := true, eitherTurningLeft := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- other already entered from different highway (P01): P01: yield to any vehicle which has entered from a different highway
#guard (mustYield ({ timing := .otherAlreadyEntered } : Case) == true)

-- other already entered from same highway (P01): P01 covers only vehicles from a different highway; nothing else in the section applies
#guard (mustYield ({ timing := .otherAlreadyEntered, differentHighways := false } : Case) == false)

-- same time, other on immediate right (P02): P02: vehicle on the left yields to vehicle on immediate right
#guard (mustYield ({ timing := .sameTime, otherOnSubjectImmediateRight := true } : Case) == true)

-- same time, subject on the right (P02): P02 puts the duty on the vehicle on the left, not on the subject
#guard (mustYield ({ timing := .sameTime, otherOnSubjectImmediateRight := false } : Case) == false)

-- subject entered first, other on right (P01 P02): not same time (P02) and other has not already entered (P01)
#guard (mustYield ({ timing := .otherNotEarlier, otherOnSubjectImmediateRight := true } : Case) == false)

-- same time, same highway, other on right (P02): P02 requires different highways
#guard (mustYield ({ timing := .sameTime, differentHighways := false, otherOnSubjectImmediateRight := true } : Case) == false)

-- T: subject terminating, other continuing, subject on right (P02 P03): P02 exception: terminating highway yields to continuing highway
#guard (mustYield ({ timing := .sameTime, subjectHighway := .terminating, otherHighway := .continuing, otherOnSubjectImmediateRight := false } : Case) == true)

-- T: subject continuing on left, other terminating on right (P02 P03): P02 exception replaces the left-yields rule: the terminating vehicle yields, not the continuing one
#guard (mustYield ({ timing := .sameTime, subjectHighway := .continuing, otherHighway := .terminating, otherOnSubjectImmediateRight := true } : Case) == false)

-- all-way stop, same time, other on right (P04): P04: left yields to immediate right at all-way stop
#guard (mustYield ({ stopSigns := .allDirections, timing := .sameTime, otherOnSubjectImmediateRight := true } : Case) == true)

-- all-way stop, same time, subject on right (P04): P04 puts the duty on the vehicle on the left
#guard (mustYield ({ stopSigns := .allDirections, timing := .sameTime, otherOnSubjectImmediateRight := false } : Case) == false)

-- inoperative signals, same time, other on right (P06): P06: left yields to right when signals inoperative
#guard (mustYield ({ signals := .inoperative, timing := .sameTime, otherOnSubjectImmediateRight := true } : Case) == true)

-- inoperative signals, subject terminating, other continuing (P06 P03): P06 exception: terminating yields to continuing
#guard (mustYield ({ signals := .inoperative, timing := .sameTime, subjectHighway := .terminating, otherHighway := .continuing, otherOnSubjectImmediateRight := false } : Case) == true)

-- operative signal, other already entered (P08 P01): P08: section does not apply at a signal-controlled intersection
#guard (mustYield ({ signals := .operative, timing := .otherAlreadyEntered } : Case) == false)

-- operative signal, same time, other on right (P08 P02): P08 exclusion
#guard (mustYield ({ signals := .operative, timing := .sameTime, otherOnSubjectImmediateRight := true } : Case) == false)

-- yield sign, other already entered (P08 P01): P08: section does not apply at a yield-sign intersection
#guard (mustYield ({ yieldSign := true, timing := .otherAlreadyEntered } : Case) == false)

-- stop signs some directions, other on right (P09 P02): P09: section does not apply with stop signs from less than all directions
#guard (mustYield ({ stopSigns := .someDirections, timing := .sameTime, otherOnSubjectImmediateRight := true } : Case) == false)

-- opposite directions with left turn, other already entered (P10 P01): P10 exclusion needs both opposite directions and a left turn; both present
#guard (mustYield ({ oppositeDirections := true, eitherTurningLeft := true, timing := .otherAlreadyEntered } : Case) == false)

-- opposite directions, no left turn, other already entered (P10 P01): P10 needs a left turn too, so P01 still applies
#guard (mustYield ({ oppositeDirections := true, eitherTurningLeft := false, timing := .otherAlreadyEntered } : Case) == true)

-- left turn, not opposite, other on right (P10 P02): P10 needs opposite directions too, so P02 applies
#guard (mustYield ({ oppositeDirections := false, eitherTurningLeft := true, timing := .sameTime, otherOnSubjectImmediateRight := true } : Case) == true)

-- inoperative signals: stop (P05): P05: stop at intersection with inoperative signals
#guard (mustStop ({ signals := .inoperative } : Case) == true)

-- no signals: no stop (P05): P05 needs signals that are inoperative
#guard (mustStop ({ signals := .none } : Case) == false)

-- operative signals: no stop (P05 P08): signals not inoperative; also P08
#guard (mustStop ({ signals := .operative } : Case) == false)

-- inoperative, opposite directions with left turn (P05 P10): P10 exclusion; header says false when P07-P10 apply
#guard (mustStop ({ signals := .inoperative, oppositeDirections := true, eitherTurningLeft := true } : Case) == false)

-- inoperative, stop signs some directions (P05 P09): P09 exclusion
#guard (mustStop ({ signals := .inoperative, stopSigns := .someDirections } : Case) == false)

-- audit 1 case 0 (whole section): Every condition of (d)(2) is met. None of the exceptions in (e) applies: dark signals do not 'control' the intersection, since (d) itself deals with them, and the stop signs cover all directions. Subsection (c) only puts a duty on the vehicle on the left. It says nothing that removes the terminating-highway driver's separate duty under (d)(2), so the subject must yield. The other side would say that (c), the all-way-stop rule, leaves out the terminating exception on purpose and so displaces it. That needs an exclusivity the words do not state.
#guard (mustYield { signals := .inoperative, stopSigns := .allDirections, subjectHighway := .terminating, otherHighway := .continuing } == true)

end CaliforniaLaw.VEH.S21800
